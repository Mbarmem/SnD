--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.0
description: Multi Zone Farming - Secondary script for FateFarming
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  EnableCollection:
    description: Collection to keep enabled between runs and during travel. Use the same name as EnableCollection in FateFarming.
    default: "Fates"
  Expansion:
    description: Farm the six Shared FATE zones in this expansion. Move to the next zone when a run leaves the gemstone count unchanged.
    default: "Dawntrail"
    is_choice: true
    choices:
      - "Dawntrail"
      - "Endwalker"
      - "Shadowbringers"
  FateMacro:
    description: Name of the primary FATE macro. Enable CompanionScriptMode in FateFarming.
    default: "FateFarming"
  RunTimeoutMinutes:
    description: Maximum minutes for one FateFarming run before it is stopped and this script stops. Set to 0 for no limit.
    default: 60
    min: 0
    max: 240

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

EnableCollection  = Config.Get("EnableCollection")
Expansion         = Config.Get("Expansion")
FateMacro         = Config.Get("FateMacro")
RunTimeoutMinutes = Config.Get("RunTimeoutMinutes")
LogPrefix         = "[MultiZoneFarming]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro    = nil
ZonesToFarm     = nil
ClosedTraders   = ""
MultiZoneDomain = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout    = 60
StopTimeout    = 5
PollSeconds    = 0.5
RewardSeconds  = 1
TravelAttempts = 3
FailureLimit   = 3
RetryDelay     = 5

--------------------
--    Currency    --
--------------------

BicolorGemId       = 26807
MultiZoneResultKey = "SnD.MultiZoneFarming.FateFarming"

----------------
--    Zone    --
----------------

ZonesByExpansion = {
    Dawntrail = {
        { zoneName = "Urqopacha",      zoneId = 1187 },
        { zoneName = "Kozama'uka",     zoneId = 1188 },
        { zoneName = "Yak T'el",       zoneId = 1189 },
        { zoneName = "Shaaloani",      zoneId = 1190 },
        { zoneName = "Heritage Found", zoneId = 1191 },
        { zoneName = "Living Memory",  zoneId = 1192 }
    },
    Endwalker = {
        { zoneName = "Labyrinthos",     zoneId = 956 },
        { zoneName = "Thavnair",        zoneId = 957 },
        { zoneName = "Garlemald",       zoneId = 958 },
        { zoneName = "Mare Lamentorum", zoneId = 959 },
        { zoneName = "Elpis",           zoneId = 961 },
        { zoneName = "Ultima Thule",    zoneId = 960 }
    },
    Shadowbringers = {
        { zoneName = "Lakeland",               zoneId = 813 },
        { zoneName = "Kholusia",               zoneId = 814 },
        { zoneName = "Amh Araeng",             zoneId = 815 },
        { zoneName = "Il Mheg",                zoneId = 816 },
        { zoneName = "The Rak'tika Greatwood", zoneId = 817 },
        { zoneName = "The Tempest",            zoneId = 818 }
    }
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if not EnableCollection or not EnableCollection:match("%S") then
        Echo(string.format("Set EnableCollection to a plugin collection name..!!"), LogPrefix)
        LogInfo(string.format("%s Set EnableCollection to a plugin collection name..!!", LogPrefix))
        return false
    end

    local success, reason = StartCollection(EnableCollection, {
        waitFor = { "Lifestream", "vnavmesh" },
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function WaitForFateStop(macroName)
    if IsMacroRunning(macroName) then
        WaitForExistingMacro(macroName, { runTimeout = StopTimeout, pollInterval = PollSeconds }, LogPrefix)
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro = nil

    if macroName and IsMacroRunning(macroName) then
        StopRunningMacros(macroName)
        WaitForFateStop(macroName)
    end

    if macroName and MultiZoneDomain then
        MultiZoneDomain:SetData(MultiZoneResultKey, nil)
    end

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartFateMacro()
    if IsBoundByDuty() or IsInDutyQueue() or DFGetQueueState() ~= "None" then
        Echo(string.format("Leave the duty or queue before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before farming..!!", LogPrefix))
        return false
    end

    local state = GetMacroRunState(FateMacro)
    if state == "Unavailable" then
        Echo(string.format("SND macro scheduler unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s SND macro scheduler unavailable..!!", LogPrefix))
        return false
    elseif IsActiveMacroState(state) then
        Echo(string.format("%s is already active. Leaving it running..!!", FateMacro), LogPrefix)
        LogInfo(string.format("%s %s is already active. Leaving it running..!!", LogPrefix, FateMacro))
        return false
    end

    return true
end

function PrepareFarming()
    ZonesToFarm = ZonesByExpansion[Expansion]
    if not ZonesToFarm then
        Echo(string.format("Choose a valid expansion in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid expansion in the script settings..!!", LogPrefix))
        return false
    end

    if not FateMacro or FateMacro:match("^%s*$") or FateMacro:lower():match("^%s*all%s*$") then
        Echo(string.format("Choose a valid FATE macro in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid FATE macro in the script settings..!!", LogPrefix))
        return false
    end

    local domain    = luanet and luanet.import_type("System.AppDomain")
    MultiZoneDomain = domain and domain.CurrentDomain
    if not MultiZoneDomain then
        Echo(string.format("Cannot receive FateFarming results in this client..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot receive FateFarming results in this client..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function OutOfCombat()
    return not IsInCombat()
end

function WaitForFarmingZone()
    local deadline = os.time() + LoadTimeout

    while os.time() < deadline do
        if not IsPlayerAvailable() and not WaitForPlayer(deadline - os.time()) then
            return false
        end

        if not IsBetweenAreas() and not IsDead() and not IsInCombat() and not IsPlayerCasting() and not LifestreamIsBusy() then
            return true
        end

        Wait(PollSeconds)
    end

    return false
end

function PrepareFarmingZone(zone)
    if not WaitForFarmingZone() then
        if IsInCombat() and not IsDead() and not IsBetweenAreas() then
            LogInfo(string.format("%s Still in combat. Running %s to clear it..!!", LogPrefix, FateMacro))
            return true
        end

        Echo(string.format("Timed out waiting for the player to be ready..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the player to be ready..!!", LogPrefix))
        return false
    end

    if IsInZone(zone.zoneId) then
        return true
    end

    local aetheryteName = GetAetheryteName(zone.zoneId)
    if not aetheryteName or aetheryteName:match("^%s*$") then
        Echo(string.format("No aetheryte found for %s..!!", zone.zoneName), LogPrefix)
        LogInfo(string.format("%s No aetheryte found for %s..!!", LogPrefix, zone.zoneName))
        return false
    end

    if not TravelWithRetry(aetheryteName, zone.zoneId, LogPrefix, { canContinue = OutOfCombat, attempts = TravelAttempts, readyTimeout = LoadTimeout }) then
        if not IsInCombat() or IsDead() or IsBetweenAreas() then
            Echo(string.format("Could not reach %s. Check that %s is unlocked..!!", zone.zoneName, aetheryteName), LogPrefix)
            LogInfo(string.format("%s Could not reach %s. Check that %s is unlocked..!!", LogPrefix, zone.zoneName, aetheryteName))
            return false
        end

        LogInfo(string.format("%s Combat interrupted travel to %s. Running %s to clear it..!!", LogPrefix, zone.zoneName, FateMacro))
    end

    return true
end

----------------------
--    FATE Macro    --
----------------------

function RunFateMacro(zone)
    LogInfo(string.format("%s Starting macro -> %s in %s..!!", LogPrefix, FateMacro, zone.zoneName))
    local domain     = MultiZoneDomain
    local gemsBefore = GetItemCount(BicolorGemId)
    CurrentMacro     = FateMacro
    domain:SetData(MultiZoneResultKey, "Run|" .. ClosedTraders)

    local success, outcome = RunMacroAndWait(FateMacro, { runTimeout = (RunTimeoutMinutes > 0) and RunTimeoutMinutes * 60 or nil })
    local result           = domain:GetData(MultiZoneResultKey)
    domain:SetData(MultiZoneResultKey, nil)
    CurrentMacro = nil

    if outcome == "RunTimeout" or outcome == "StartTimeout" then
        WaitForFateStop(FateMacro)
    end

    LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, FateMacro, outcome or "Unknown"))
    if not success then
        Echo(string.format("%s did not complete (%s)..!!", FateMacro, outcome or "Unknown"), LogPrefix)
        LogInfo(string.format("%s %s did not complete (%s)..!!", LogPrefix, FateMacro, outcome or "Unknown"))
        return false
    end

    -- SND reports Completed even when the child returns after a failed step.
    local status, closed
    if result then
        status, closed = result:match("^(%a+)|(.*)$")
    end

    if status == "Duty" then
        return false
    elseif status == "TraderFailed" then
        Echo(string.format("%s reported a trader failure. Stopping the rotation..!!", FateMacro), LogPrefix)
        LogInfo(string.format("%s %s reported a trader failure. Stopping the rotation..!!", LogPrefix, FateMacro))
        return false
    end

    if status ~= "Success" and status ~= "Failed" and status ~= "Full" then
        Echo(string.format("Missing result from %s. Check that FateFarming is 3.4.0 or newer..!!", FateMacro), LogPrefix)
        LogInfo(string.format("%s Missing result from %s. Check that FateFarming is 3.4.0 or newer..!!", LogPrefix, FateMacro))
        return false
    end

    ClosedTraders = closed
    if status ~= "Success" then
        return true, nil, status
    end

    Wait(RewardSeconds)
    local gemsAfter = GetItemCount(BicolorGemId)
    LogDebug(string.format("%s Bicolor Gemstones in %s -> %d to %d..!!", LogPrefix, zone.zoneName, gemsBefore, gemsAfter))
    return true, gemsAfter ~= gemsBefore
end

----------------
--    Main    --
----------------

function RunMultiZoneFarming()
    if not TravelWithRetry then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not PrepareFarming() then
        return false
    end

    if not CanStartFateMacro() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    LogInfo(string.format("%s Farming Shared FATEs in %s..!!", LogPrefix, Expansion))
    local index    = 1
    local failures = 0
    while true do
        if not CanStartFateMacro() then
            return false
        end

        local zone = ZonesToFarm[index]
        if not PrepareFarmingZone(zone) then
            return false
        end

        local inZone                   = IsInZone(zone.zoneId)
        local success, changed, status = RunFateMacro(zone)
        if not success then
            return false
        elseif status == "Full" then
            return true
        elseif status == "Failed" then
            failures = failures + 1
            if failures >= FailureLimit then
                Echo(string.format("%s reported %d consecutive failures. Stopping the rotation..!!", FateMacro, failures), LogPrefix)
                LogInfo(string.format("%s %s reported %d consecutive failures. Stopping the rotation..!!", LogPrefix, FateMacro, failures))
                return false
            end

            if not CanStartFateMacro() then
                return false
            end

            LogDebug(string.format("%s Retrying %s in %s after failure %d of %d..!!", LogPrefix, FateMacro, zone.zoneName, failures, FailureLimit))
            Wait(RetryDelay)
        else
            failures = 0
            if inZone and not changed then
                index = (index % #ZonesToFarm) + 1
            end
        end
    end
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("MultiZoneFarming script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s MultiZoneFarming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunMultiZoneFarming())

--============================== END =============================--
