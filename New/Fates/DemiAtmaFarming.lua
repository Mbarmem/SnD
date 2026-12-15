--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.4
description: Occult Demiatma Farming - Secondary script for FateFarming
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
    description: Number of each DemiAtma to farm.
    default: 1
    min: 1
    max: 99
  WaitBeforeLoop:
    description: Seconds to wait after a full pass without a Demiatma or gemstone gain.
    default: 10
    min: 1
    max: 60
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
WaitBeforeLoop    = Config.Get("WaitBeforeLoop")
RunTimeoutMinutes = Config.Get("RunTimeoutMinutes")
LogPrefix         = "[DemiAtmaFarming]"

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
--    Atma    --
----------------

Atmas = {
    { zoneName = "Urqopacha",       zoneId = 1187, itemName = "Azurite Demiatma",          itemId = 47744 },
    { zoneName = "Kozama'uka",      zoneId = 1188, itemName = "Verdigris Demiatma",        itemId = 47745 },
    { zoneName = "Yak T'el",        zoneId = 1189, itemName = "Malachite Demiatma",        itemId = 47746 },
    { zoneName = "Shaaloani",       zoneId = 1190, itemName = "Realgar Demiatma",          itemId = 47747 },
    { zoneName = "Heritage Found",  zoneId = 1191, itemName = "Caput Mortuum Demiatma",    itemId = 47748 },
    { zoneName = "Living Memory",   zoneId = 1192, itemName = "Orpiment Demiatma",         itemId = 47749 }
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

function GetNextAtma(startIndex)
    for index = startIndex, #Atmas do
        local atma = Atmas[index]
        if GetItemCount(atma.itemId) < NumberToFarm then
            return atma, index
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
        return true, false
    end

    LogInfo(string.format("%s Starting macro -> %s in %s for %s..!!", LogPrefix, FateMacro, atma.zoneName, atma.itemName))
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
    local gained = GetItemCount(atma.itemId) > countBefore or GetItemCount(BicolorGemId) > gemsBefore
    return true, gained
end

----------------
--    Main    --
----------------

function RunDemiAtmaFarming()
    if not TravelWithRetry then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    local atma, index = GetNextAtma(1)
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

    local gainedOnPass = false
    while atma do
        if not CanStartFateMacro() then
            return false
        end

        if not PrepareAtmaZone(atma) then
            return false
        end

        local inZone          = IsInZone(atma.zoneId)
        local success, gained = RunFateMacro(atma)
        if not success then
            return false
        end

        if gained then
            gainedOnPass = gainedOnPass or inZone
        elseif inZone then
            index = index + 1
        end

        atma, index = GetNextAtma(index)
        if not atma then
            atma, index = GetNextAtma(1)
            if atma and not gainedOnPass then
                LogDebug(string.format("%s No Demiatma or gemstone gain this pass. Retrying in %d seconds..!!", LogPrefix, WaitBeforeLoop))
                Wait(WaitBeforeLoop)
                atma, index = GetNextAtma(1)
            end
            gainedOnPass = false
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("DemiAtmaFarming script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s DemiAtmaFarming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunDemiAtmaFarming())

--============================== END =============================--
