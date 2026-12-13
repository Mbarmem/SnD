--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Cosmic Exploration - Repeat the selected critical mission and report to the Collection Point
plugin_dependencies:
- Artisan
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  MissionName:
    description: Name of the mission to accept.
    is_choice: true
    default: "Select a mission"
    choices:
      - "Select a mission"
      - "Work Ladders"
      - "Kindling"
      - "Fungal Building Materials"
      - "Meteorite Drills"
      - "Vacuum Muzzles"
      - "Flamethrower Parts"
      - "Spare Vacuum Tanks"
      - "Vehicular Plating"
      - "Gas Tanks"
      - "Lighting Repair Tools"
      - "Intricate Vacuum Parts"
      - "Spare Vehicle Parts"
      - "Impenetrable Gloves"
      - "Reinforced Gas Masks"
      - "Flame-resistant Workboots"
      - "Spare Cloth"
      - "Flame-resistant Work Cloth"
      - "Fungal Cloth"
      - "Aether-resistant Agent"
      - "Gas Poisoning Antidote"
      - "Flamethrower Fuel"
      - "Cured Foodstuffs"
      - "Nutrient Supplement Jelly"
      - "Irregular Spongoi Analysis"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

MissionName = Config.Get("MissionName")
LogPrefix   = "[RedAlerts]"

----------------------------
--    State Management    --
----------------------------

StartZone      = nil
EnduranceOwned = false
OwnedTargetId  = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 90
MenuTimeout     = 15
NotebookTimeout = 30
PromptTimeout   = 5
StartTimeout    = 20
CraftTimeout    = 600
CraftDelay      = 5
StopTimeout     = 5
ReportDelay     = 3
ReportTimeout   = 15
NextDelay       = 0.5
PollDelay       = 0.1
TargetAttempts  = 20

---------------
--    Run    --
---------------

ReportTarget = "Collection Point"
ReportRange  = 4

--------------------
--    Missions    --
--------------------

Missions = {
    ["Work Ladders"]               = 512,
    ["Kindling"]                   = 513,
    ["Fungal Building Materials"]  = 514,
    ["Meteorite Drills"]           = 515,
    ["Vacuum Muzzles"]             = 516,
    ["Flamethrower Parts"]         = 517,
    ["Spare Vacuum Tanks"]         = 518,
    ["Vehicular Plating"]          = 519,
    ["Gas Tanks"]                  = 520,
    ["Lighting Repair Tools"]      = 521,
    ["Intricate Vacuum Parts"]     = 522,
    ["Spare Vehicle Parts"]        = 523,
    ["Impenetrable Gloves"]        = 524,
    ["Reinforced Gas Masks"]       = 525,
    ["Flame-resistant Workboots"]  = 526,
    ["Spare Cloth"]                = 527,
    ["Flame-resistant Work Cloth"] = 528,
    ["Fungal Cloth"]               = 529,
    ["Aether-resistant Agent"]     = 530,
    ["Gas Poisoning Antidote"]     = 531,
    ["Flamethrower Fuel"]          = 532,
    ["Cured Foodstuffs"]           = 533,
    ["Nutrient Supplement Jelly"]  = 534,
    ["Irregular Spongoi Analysis"] = 535,
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopEndurance()
    if EnduranceOwned then
        ArtisanSetEnduranceStatus(false)

        local deadline = os.time() + StopTimeout
        while ArtisanGetEnduranceStatus() ~= false and os.time() < deadline do
            Wait(PollDelay)
        end

        EnduranceOwned = ArtisanGetEnduranceStatus() ~= false
    end
end

function OnCleanup()
    StopEndurance()

    if OwnedTargetId and IsInZone(StartZone) and HasTarget(ReportTarget, false, OwnedTargetId) then
        ClearTarget()
    end
end

-------------------
--    Prepare    --
-------------------

function CanContinue()
    return not IsBetweenAreas() and IsInZone(StartZone) and not IsDead() and not IsInCombat() and not IsOccupiedInCutScene()
end

function ArtisanIdle()
    return ArtisanGetEnduranceStatus() == false and not ArtisanIsListRunning() and not ArtisanIsListPaused() and not IsCrafting() and not IsAddonReady("Synthesis")
end

function CanStartMission()
    if not CanContinue() or not IsPlayerAvailable() or PathIsRunning() or PathfindInProgress() or IsAddonReady("SelectYesno") or IsAddonReady("WKSRecipeNotebook") or IsAddonReady("WKSReward") then
        Echo(string.format("Check player readiness, movement and open mission windows..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, movement and open mission windows..!!", LogPrefix))
        return false
    end

    if not ArtisanIdle() then
        Echo(string.format("Check that Artisan is idle and endurance is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that Artisan is idle and endurance is off..!!", LogPrefix))
        return false
    end

    return true
end

-------------------
--    Mission    --
-------------------

function AcceptMission()
    if not IsAddonReady("WKSMission") then
        if not IsAddonReady("WKSHud") then
            Echo(string.format("Open the Cosmic Exploration HUD before starting..!!"), LogPrefix)
            LogInfo(string.format("%s Open the Cosmic Exploration HUD before starting..!!", LogPrefix))
            return false
        end

        Execute("/callback WKSHud true 11")
    end

    if not WaitForAddon("WKSMission", MenuTimeout) or not CanContinue() or IsAddonReady("SelectYesno") then
        Echo(string.format("Could not open the mission list safely..!!"), LogPrefix)
        LogInfo(string.format("%s Could not open the mission list safely..!!", LogPrefix))
        return false
    end

    Execute("/callback WKSMission true 12 216 2 1")
    Execute(string.format("/callback WKSMission true 13 %d", Missions[MissionName]))

    local confirmed = false
    local started   = os.time()
    while CanContinue() and os.time() < started + NotebookTimeout do
        if IsAddonReady("WKSRecipeNotebook") and not IsAddonReady("SelectYesno") then
            return true
        end

        if not confirmed and os.time() < started + PromptTimeout and IsAddonReady("SelectYesno") then
            confirmed = true
            Execute("/callback SelectYesno true 0")
        end

        Wait(PollDelay)
    end

    Echo(string.format("Could not open the recipe notebook for %s..!!", MissionName), LogPrefix)
    LogInfo(string.format("%s Could not open the recipe notebook for %s..!!", LogPrefix, MissionName))
    return false
end

--------------------
--    Crafting    --
--------------------

function CraftMission()
    if not CanContinue() or not ArtisanIdle() or not IsAddonReady("WKSRecipeNotebook") then
        Echo(string.format("Could not start Artisan safely for %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not start Artisan safely for %s..!!", LogPrefix, MissionName))
        return false
    end

    EnduranceOwned = true
    ArtisanSetEnduranceStatus(true)

    local started  = false
    local startBy  = os.time() + StartTimeout
    local earliest = os.time() + CraftDelay
    local deadline = os.time() + CraftTimeout
    while CanContinue() and os.time() < deadline do
        if IsCrafting() or IsAddonReady("Synthesis") then
            started = true
        elseif not started and os.time() >= startBy then
            break
        end

        if started and os.time() >= earliest and not IsCrafting() and not IsAddonReady("Synthesis") and IsPlayerAvailable() then
            break
        end

        Wait(PollDelay)
    end

    StopEndurance()

    if EnduranceOwned or not started or os.time() >= deadline or not CanContinue() or not WaitForPlayer(deadline - os.time()) or not ArtisanIdle() then
        Echo(string.format("Could not confirm crafting finished and Artisan stopped for %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not confirm crafting finished and Artisan stopped for %s..!!", LogPrefix, MissionName))
        return false
    end

    return true
end

------------------
--    Report    --
------------------

function ReportMission()
    if not WaitForNavMesh(LoadTimeout) or not CanContinue() or PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Navigation unavailable for the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Navigation unavailable for the Collection Point..!!", LogPrefix))
        return false
    end

    local previous = Entity.Target and Entity.Target.EntityId
    if not Target(ReportTarget, TargetAttempts, PollDelay, false) or not HasTarget(ReportTarget) then
        Echo(string.format("Could not target the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not target the Collection Point..!!", LogPrefix))
        return false
    end

    local target   = Entity.Target
    local id       = target and target.EntityId
    local position = target and target.Position
    if not id or id == 0 or id == 0xE0000000 then
        Echo(string.format("Could not identify the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not identify the Collection Point..!!", LogPrefix))
        return false
    end

    if previous ~= id then
        OwnedTargetId = id
    end

    if not position or type(position.X) ~= "number" or type(position.Y) ~= "number" or type(position.Z) ~= "number" or not CanContinue() or not MoveTo(position.X, position.Y, position.Z, ReportRange, false) then
        Echo(string.format("Could not reach the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the Collection Point..!!", LogPrefix))
        return false
    end

    local distance = GetDistanceToTarget()
    if not distance or distance > ReportRange or not CanContinue() or not IsPlayerAvailable() or not HasTarget(ReportTarget, false, id) or not Entity.Target.IsTargetable then
        Echo(string.format("Cannot interact with the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot interact with the Collection Point..!!", LogPrefix))
        return false
    end

    local active   = IsAddonReady("WKSMissionInfomation")
    local received = false
    local deadline = os.time() + ReportTimeout
    Entity.Target:Interact()

    repeat
        if not CanContinue() then
            break
        end

        if IsAddonReady("WKSReward") or not IsPlayerAvailable() or (active and not IsAddonReady("WKSMissionInfomation")) then
            received = true
            break
        end

        Wait(PollDelay)
    until os.time() >= deadline

    if received then
        Wait(ReportDelay)
    end

    if not received or not CanContinue() or not WaitForPlayer(LoadTimeout) or IsAddonReady("WKSMissionInfomation") or IsAddonReady("WKSRecipeNotebook") then
        Echo(string.format("Check the mission result at the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Check the mission result at the Collection Point..!!", LogPrefix))
        return false
    end

    Wait(NextDelay)
    return true
end

----------------
--    Main    --
----------------

function RunRedAlerts()
    if not Missions[MissionName] then
        Echo(string.format("Select a critical mission in MissionName..!!"), LogPrefix)
        LogInfo(string.format("%s Select a critical mission in MissionName..!!", LogPrefix))
        return
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before starting RedAlerts..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting RedAlerts..!!", LogPrefix))
        return
    end

    StartZone = GetZoneID()

    while CanStartMission() do
        if not AcceptMission() or not CraftMission() or not ReportMission() then
            return
        end
    end
end

--=========================== EXECUTION ==========================--

RunRedAlerts()

--============================== END =============================--
