--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.1
description: Atma Farming - Secondary script for FateFarming
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  FateMacro:
    description: Name of the primary FATE macro. Enable CompanionScriptMode in FateFarming.
    default: "FateFarming"
  NumberToFarm:
    description: Number of each Atma to farm.
    default: 1
    min: 1
    max: 99

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

FateMacro    = Config.Get("FateMacro")
NumberToFarm = Config.Get("NumberToFarm")
LogPrefix    = "[AtmaFarming]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

LoadTimeout     = 60
PollSeconds     = 0.5
ShortRunSeconds = 30
ShortRunLimit   = 3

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

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro = nil

    if macroName and IsMacroRunning(macroName) then
        StopRunningMacros(macroName)
    end
end

-------------------
--    Prepare    --
-------------------

function GetNextAtma()
    for _, atma in ipairs(Atmas) do
        if GetItemCount(atma.itemId) < NumberToFarm then
            return atma
        end
    end
end

function WaitForAtmaZone(zoneId)
    local deadline = os.time() + LoadTimeout

    while os.time() < deadline do
        if not IsPlayerAvailable() and not WaitForPlayer(deadline - os.time()) then
            return false
        end

        if not IsBetweenAreas() and not IsDead() and not IsInCombat() and not IsPlayerCasting() and not LifestreamIsBusy() then
            if not zoneId or IsInZone(zoneId) then
                return true
            end
        end

        Wait(PollSeconds)
    end

    return false
end

function PrepareAtmaZone(atma)
    if not WaitForAtmaZone() then
        return false, "Timed out waiting for the player to be ready."
    end

    if IsInZone(atma.zoneId) then
        return true
    end

    local aetheryteName = GetAetheryteName(atma.zoneId)
    if not aetheryteName or aetheryteName:match("^%s*$") then
        return false, string.format("No aetheryte found for %s.", atma.zoneName)
    end

    LogInfo(string.format("%s Teleporting to %s.", LogPrefix, atma.zoneName))
    Teleport(aetheryteName)

    if not WaitForAtmaZone(atma.zoneId) then
        return false, string.format("Could not confirm arrival in %s.", atma.zoneName)
    end

    return true
end

----------------
--    Main    --
----------------

function RunFateMacro(atma)
    LogInfo(string.format("%s Starting %s in %s for %s.", LogPrefix, FateMacro, atma.zoneName, atma.itemName))
    CurrentMacro = FateMacro

    local success, outcome = RunMacroAndWait(FateMacro)
    CurrentMacro = nil

    LogInfo(string.format("%s Macro outcome -> %s (%s)", LogPrefix, FateMacro, outcome or "Unknown"))
    return success, outcome
end

function RunAtmaFarming()
    local atma = GetNextAtma()
    if not atma then
        return true
    end

    if not FateMacro or FateMacro:match("^%s*$") or FateMacro:lower():match("^%s*all%s*$") then
        return false, "Choose a valid FATE macro in the script settings."
    end

    if not GetMacroScheduler() then
        return false, "SND macro scheduler unavailable."
    end

    local shortRuns = 0
    local lastCount = nil

    while atma do
        if IsMacroRunning(FateMacro) then
            return false, string.format("%s is already active. Leaving it running.", FateMacro)
        end

        local ready, reason = PrepareAtmaZone(atma)
        if not ready then
            return false, reason
        end

        local countBefore = GetItemCount(atma.itemId)
        if countBefore < NumberToFarm then
            if lastCount and countBefore > lastCount then
                shortRuns = 0
            end

            local startTime = os.time()
            local success, outcome = RunFateMacro(atma)
            local elapsed = os.time() - startTime
            if not success then
                return false, string.format("%s did not complete (%s).", FateMacro, outcome or "Unknown")
            end

            Wait(1)
            lastCount = GetItemCount(atma.itemId)
            if elapsed < ShortRunSeconds and lastCount <= countBefore then
                shortRuns = shortRuns + 1
                if shortRuns >= ShortRunLimit then
                    return false, string.format("%s finished %d runs in a row under %d seconds each without gaining %s. Check the zone and FATE filters for %s.", FateMacro, shortRuns, ShortRunSeconds, atma.itemName, atma.zoneName)
                end
            else
                shortRuns = 0
            end
        end

        local nextAtma = GetNextAtma()
        if nextAtma ~= atma then
            shortRuns = 0
            lastCount = nil
        end
        atma = nextAtma
    end

    return true
end

function Finish(success, reason)
    if not success then
        Echo(string.format("Atma Farming stopped: %s", reason), LogPrefix)
        LogInfo(string.format("%s Atma Farming stopped: %s", LogPrefix, reason))
        return
    end

    Echo("Atma Farming script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Atma Farming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunAtmaFarming())

--============================== END =============================--
