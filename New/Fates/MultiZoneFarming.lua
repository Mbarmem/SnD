--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.3
description: Multi Zone Farming - Secondary script for FateFarming
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  EnableCollection:
    description: Collection to keep enabled between runs and during travel. Use the same name as EnableCollection in FateFarming.
    default: "Fates"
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
FateMacro         = Config.Get("FateMacro")
RunTimeoutMinutes = Config.Get("RunTimeoutMinutes")
LogPrefix         = "[MultiZoneFarming]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout   = 60
StopTimeout   = 5
PollSeconds   = 0.5
RewardSeconds = 1

--------------------
--    Currency    --
--------------------

BicolorGemId = 26807

----------------
--    Zone    --
----------------

ZonesToFarm = {
    { zoneName = "Urqopacha",       zoneId = 1187 },
    { zoneName = "Kozama'uka",      zoneId = 1188 },
    { zoneName = "Yak T'el",        zoneId = 1189 },
    { zoneName = "Shaaloani",       zoneId = 1190 },
    { zoneName = "Heritage Found",  zoneId = 1191 },
    { zoneName = "Living Memory",   zoneId = 1192 }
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

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartFateMacro()
    if IsBoundByDuty() or DFGetQueueState() ~= "None" then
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
    if not FateMacro or FateMacro:match("^%s*$") or FateMacro:lower():match("^%s*all%s*$") then
        Echo(string.format("Choose a valid FATE macro in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid FATE macro in the script settings..!!", LogPrefix))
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

    if not TravelWithRetry(aetheryteName, zone.zoneId, LogPrefix, { canContinue = OutOfCombat }) then
        LogInfo(string.format("%s Combat interrupted travel to %s. Running %s to clear it..!!", LogPrefix, zone.zoneName, FateMacro))
    end

    return true
end

----------------------
--    FATE Macro    --
----------------------

function RunFateMacro(zone)
    LogInfo(string.format("%s Starting macro -> %s in %s..!!", LogPrefix, FateMacro, zone.zoneName))
    local gemsBefore = GetItemCount(BicolorGemId)
    CurrentMacro = FateMacro

    local success, outcome = RunMacroAndWait(FateMacro, { runTimeout = (RunTimeoutMinutes > 0) and RunTimeoutMinutes * 60 or nil })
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

    local index = 1
    while true do
        if not CanStartFateMacro() then
            return false
        end

        local zone = ZonesToFarm[index]
        if not PrepareFarmingZone(zone) then
            return false
        end

        local inZone           = IsInZone(zone.zoneId)
        local success, changed = RunFateMacro(zone)
        if not success then
            return false
        end

        if inZone and not changed then
            index = (index % #ZonesToFarm) + 1
        end
    end
end

--=========================== EXECUTION ==========================--

RunMultiZoneFarming()

--============================== END =============================--
