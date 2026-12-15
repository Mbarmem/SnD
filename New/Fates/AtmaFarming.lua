--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.4
description: Atma Farming - Secondary script for FateFarming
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
  NumberToFarm:
    description: Number of each Atma to farm.
    default: 1
    min: 1
    max: 99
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
NumberToFarm      = Config.Get("NumberToFarm")
RunTimeoutMinutes = Config.Get("RunTimeoutMinutes")
LogPrefix         = "[AtmaFarming]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 60
StopTimeout     = 5
PollSeconds     = 0.5
ShortRunSeconds = 30
RewardSeconds   = 1
RetrySeconds    = 15

----------------
--    Atma    --
----------------

Atmas = {
    { zoneName = "Middle La Noscea",   zoneId = 134, itemName = "Atma of the Ram",          itemId = 7856 },
    { zoneName = "Lower La Noscea",    zoneId = 135, itemName = "Atma of the Fish",         itemId = 7859 },
    { zoneName = "Western La Noscea",  zoneId = 138, itemName = "Atma of the Crab",         itemId = 7862 },
    { zoneName = "Upper La Noscea",    zoneId = 139, itemName = "Atma of the Water-bearer", itemId = 7853 },
    { zoneName = "Western Thanalan",   zoneId = 140, itemName = "Atma of the Twins",        itemId = 7857 },
    { zoneName = "Central Thanalan",   zoneId = 141, itemName = "Atma of the Scales",       itemId = 7861 },
    { zoneName = "Eastern Thanalan",   zoneId = 145, itemName = "Atma of the Bull",         itemId = 7855 },
    { zoneName = "Southern Thanalan",  zoneId = 146, itemName = "Atma of the Scorpion",     itemId = 7852 },
    { zoneName = "Central Shroud",     zoneId = 148, itemName = "Atma of the Maiden",       itemId = 7851 },
    { zoneName = "East Shroud",        zoneId = 152, itemName = "Atma of the Goat",         itemId = 7854 },
    { zoneName = "North Shroud",       zoneId = 154, itemName = "Atma of the Archer",       itemId = 7860 },
    { zoneName = "Outer La Noscea",    zoneId = 180, itemName = "Atma of the Lion",         itemId = 7858 }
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

function GetNextAtma()
    for _, atma in ipairs(Atmas) do
        if GetItemCount(atma.itemId) < NumberToFarm then
            return atma
        end
    end
end

----------------
--    Move    --
----------------

function OutOfCombat()
    return not IsInCombat()
end

function WaitForAtmaZone()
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

function PrepareAtmaZone(atma)
    if not WaitForAtmaZone() then
        if IsInCombat() and not IsDead() and not IsBetweenAreas() then
            LogInfo(string.format("%s Still in combat. Running %s to clear it..!!", LogPrefix, FateMacro))
            return true
        end

        Echo(string.format("Timed out waiting for the player to be ready..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the player to be ready..!!", LogPrefix))
        return false
    end

    if IsInZone(atma.zoneId) then
        return true
    end

    local aetheryteName = GetAetheryteName(atma.zoneId)
    if not aetheryteName or aetheryteName:match("^%s*$") then
        Echo(string.format("No aetheryte found for %s..!!", atma.zoneName), LogPrefix)
        LogInfo(string.format("%s No aetheryte found for %s..!!", LogPrefix, atma.zoneName))
        return false
    end

    if not TravelWithRetry(aetheryteName, atma.zoneId, LogPrefix, { canContinue = OutOfCombat }) then
        LogInfo(string.format("%s Combat interrupted travel to %s. Running %s to clear it..!!", LogPrefix, atma.zoneName, FateMacro))
    end

    return true
end

----------------------
--    FATE Macro    --
----------------------

function RunFateMacro(atma)
    local countBefore = GetItemCount(atma.itemId)
    if countBefore >= NumberToFarm then
        return true
    end

    LogInfo(string.format("%s Starting macro -> %s in %s for %s..!!", LogPrefix, FateMacro, atma.zoneName, atma.itemName))
    local startTime = os.time()
    local inZone    = IsInZone(atma.zoneId)
    CurrentMacro = FateMacro

    local success, outcome = RunMacroAndWait(FateMacro, { runTimeout = (RunTimeoutMinutes > 0) and RunTimeoutMinutes * 60 or nil })
    CurrentMacro = nil

    if outcome == "RunTimeout" or outcome == "StartTimeout" then
        WaitForFateStop(FateMacro)
    end

    local elapsed = os.time() - startTime
    LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, FateMacro, outcome or "Unknown"))
    if not success then
        Echo(string.format("%s did not complete (%s)..!!", FateMacro, outcome or "Unknown"), LogPrefix)
        LogInfo(string.format("%s %s did not complete (%s)..!!", LogPrefix, FateMacro, outcome or "Unknown"))
        return false
    end

    Wait(RewardSeconds)
    if inZone and elapsed < ShortRunSeconds and GetItemCount(atma.itemId) <= countBefore then
        LogDebug(string.format("%s No qualifying FATE or no %s drop in %s. Retrying in %d seconds..!!", LogPrefix, atma.itemName, atma.zoneName, RetrySeconds))
        Wait(RetrySeconds)
    end

    return true
end

----------------
--    Main    --
----------------

function RunAtmaFarming()
    if not TravelWithRetry then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    local atma = GetNextAtma()
    if not atma then
        return true
    end

    if not FateMacro or FateMacro:match("^%s*$") or FateMacro:lower():match("^%s*all%s*$") then
        Echo(string.format("Choose a valid FATE macro in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid FATE macro in the script settings..!!", LogPrefix))
        return false
    end

    if not CanStartFateMacro() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    while atma do
        if not CanStartFateMacro() then
            return false
        end

        if not PrepareAtmaZone(atma) then
            return false
        end

        if not RunFateMacro(atma) then
            return false
        end

        atma = GetNextAtma()
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("AtmaFarming script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s AtmaFarming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunAtmaFarming())

--============================== END =============================--
