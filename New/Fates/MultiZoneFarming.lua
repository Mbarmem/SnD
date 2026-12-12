--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.2
description: Multi Zone Farming - Secondary script for FateFarming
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

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

FateMacro = Config.Get("FateMacro")
LogPrefix = "[MultiZoneFarming]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

LoadTimeout   = 60
PollSeconds   = 0.5
RewardSeconds = 1
BicolorGemId  = 26807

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

function WaitForFarmingZone(zoneId)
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

function PrepareFarmingZone(zone)
    if not WaitForFarmingZone() then
        return false, "Timed out waiting for the player to be ready."
    end

    if IsInZone(zone.zoneId) then
        return true
    end

    local aetheryteName = GetAetheryteName(zone.zoneId)
    if not aetheryteName or aetheryteName:match("^%s*$") then
        return false, string.format("No aetheryte found for %s.", zone.zoneName)
    end

    LogInfo(string.format("%s Teleporting to %s.", LogPrefix, zone.zoneName))
    Teleport(aetheryteName)

    if not WaitForFarmingZone(zone.zoneId) then
        return false, string.format("Could not confirm arrival in %s.", zone.zoneName)
    end

    return true
end

----------------
--    Main    --
----------------

function RunFateMacro(zone)
    LogInfo(string.format("%s Starting macro -> %s in %s.", LogPrefix, FateMacro, zone.zoneName))
    local gemsBefore = GetItemCount(BicolorGemId)
    CurrentMacro = FateMacro

    local success, outcome = RunMacroAndWait(FateMacro)
    CurrentMacro = nil

    LogInfo(string.format("%s Macro outcome -> %s (%s)", LogPrefix, FateMacro, outcome or "Unknown"))
    if not success then
        return false, string.format("%s did not complete (%s).", FateMacro, outcome or "Unknown")
    end

    Wait(RewardSeconds)
    local gemsAfter = GetItemCount(BicolorGemId)
    LogDebug(string.format("%s Bicolor Gemstones in %s -> %d to %d.", LogPrefix, zone.zoneName, gemsBefore, gemsAfter))
    return true, nil, gemsAfter ~= gemsBefore
end

function RunMultiZoneFarming()
    if not FateMacro or FateMacro:match("^%s*$") or FateMacro:lower():match("^%s*all%s*$") then
        return "Choose a valid FATE macro in the script settings."
    end

    local index = 1
    while true do
        local state = GetMacroRunState(FateMacro)
        if state == "Unavailable" then
            return "SND macro scheduler unavailable."
        elseif IsActiveMacroState(state) then
            return string.format("%s is already active. Leaving it running.", FateMacro)
        end

        local zone = ZonesToFarm[index]
        local ready, reason = PrepareFarmingZone(zone)
        if not ready then
            return reason
        end

        local success, runReason, changed = RunFateMacro(zone)
        if not success then
            return runReason
        end

        if not changed then
            index = (index % #ZonesToFarm) + 1
        end
    end
end

function Finish(reason)
    Echo(string.format("Multi Zone Farming stopped: %s", reason), LogPrefix)
    LogInfo(string.format("%s Multi Zone Farming stopped: %s", LogPrefix, reason))
end

--=========================== EXECUTION ==========================--

Finish(RunMultiZoneFarming())

--============================== END =============================--
