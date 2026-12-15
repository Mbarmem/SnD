--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.3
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
    description: Critical mission to repeat during a red alert. Choose a mission before starting.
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
OwnedTarget    = nil
StopReported   = false
ListOwned      = false
NotebookOwned  = false
PromptDeadline = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 90
MenuTimeout     = 60
NotebookTimeout = 30
PromptTimeout   = 5
StartTimeout    = 20
CraftTimeout    = 600
CraftDelay      = 5
StopTimeout     = 5
ReportDelay     = 3
ReportTimeout   = 15
MovementTimeout = 5
NextDelay       = 0.5
PollDelay       = 0.1
EndCheckDelay   = 3
AlertTimeout    = 15

---------------
--    Run    --
---------------

ReportTarget   = "Collection Point"
ReportRange    = 4
TargetAttempts = 20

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
    if not EnduranceOwned then
        return true
    end

    if ArtisanGetEnduranceStatus() ~= false then
        ArtisanSetEnduranceStatus(false)
    end

    if WaitUntil(function() return ArtisanGetEnduranceStatus() == false end, StopTimeout, PollDelay) then
        EnduranceOwned = false
        return true
    end

    if not StopReported then
        StopReported = true
        Echo(string.format("Could not confirm Artisan endurance stopped..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm Artisan endurance stopped..!!", LogPrefix))
    end

    return false
end

function ReleaseTarget()
    if OwnedTarget and IsInZone(StartZone) and HasTarget(ReportTarget, false, OwnedTarget.id, OwnedTarget.position) then
        ClearTarget()
    end

    OwnedTarget = nil
end

function CloseMissionWindows()
    if not StartZone or not CanContinue() or (not ListOwned and not NotebookOwned and not PromptDeadline) then
        return
    end

    if PromptDeadline and os.time() < PromptDeadline and IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true -1")

        if not WaitUntil(function() return not IsAddonReady("SelectYesno") end, StopTimeout, PollDelay) then
            Echo(string.format("Could not close the mission prompt..!!"), LogPrefix)
            LogInfo(string.format("%s Could not close the mission prompt..!!", LogPrefix))
            return
        end
    end

    if IsAddonReady("SelectYesno") or not CanContinue() then
        return
    end

    if NotebookOwned and IsAddonReady("WKSRecipeNotebook") and MissionMatches() and ArtisanIsIdle() then
        Execute("/callback WKSMissionInfomation true 14 1")

        if not WaitUntil(function() return not IsAddonReady("WKSRecipeNotebook") end, StopTimeout, PollDelay) then
            Echo(string.format("Could not close the mission recipe notebook..!!"), LogPrefix)
            LogInfo(string.format("%s Could not close the mission recipe notebook..!!", LogPrefix))
            return
        end
    end

    if ListOwned and CanContinue() and not IsAddonReady("SelectYesno") and IsAddonReady("WKSMission") then
        Execute("/callback WKSMission true -1")

        if not WaitUntil(function() return not IsAddonReady("WKSMission") end, StopTimeout, PollDelay) then
            Echo(string.format("Could not close the mission list..!!"), LogPrefix)
            LogInfo(string.format("%s Could not close the mission list..!!", LogPrefix))
        end
    end
end

function OnCleanup()
    StopEndurance()
    ReleaseTarget()
    CloseMissionWindows()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function CanContinue()
    return not IsBetweenAreas() and IsInZone(StartZone) and not IsDead() and not IsInCombat() and not IsOccupiedInCutScene()
end

function MissionMatches()
    return IsAddonReady("WKSMissionInfomation") and GetNodeText("WKSMissionInfomation", 1, 3):find(MissionName, 1, true) ~= nil
end

function MissionChanged()
    return IsAddonReady("WKSMissionInfomation") and not MissionMatches()
end

function MissionWindowsClear()
    return not IsAddonReady("WKSMissionInfomation") and not IsAddonReady("SelectYesno") and not IsAddonReady("WKSRecipeNotebook") and not IsAddonReady("WKSReward")
end

function CanStartMission()
    if not CanContinue() or not IsPlayerAvailable() or PathIsRunning() or PathfindInProgress() or not MissionWindowsClear() then
        Echo(string.format("Check player readiness, movement and open mission windows..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, movement and open mission windows..!!", LogPrefix))
        return false
    end

    if not ArtisanIsIdle() then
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

        ListOwned = true
        Execute("/callback WKSHud true 11")
    end

    if not WaitForAddon("WKSMission", MenuTimeout) then
        Echo(string.format("Could not open the mission list safely..!!"), LogPrefix)
        LogInfo(string.format("%s Could not open the mission list safely..!!", LogPrefix))
        return false
    end

    if not CanStartMission() then
        return false
    end

    Execute("/callback WKSMission true 12 216 2 1")

    if not IsAddonReady("WKSMission") or not IsRedAlertVisible() or not MissionWindowsClear() or not CanContinue() then
        Echo(string.format("Could not verify the red alert before accepting %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not verify the red alert before accepting %s..!!", LogPrefix, MissionName))
        return false
    end

    PromptDeadline = os.time() + PromptTimeout
    NotebookOwned  = true
    Execute(string.format("/callback WKSMission true 13 %d", Missions[MissionName]))

    local deadline = os.time() + NotebookTimeout
    while CanContinue() and os.time() < deadline do
        if not IsAddonReady("WKSMission") then
            ListOwned = false
        end

        if IsAddonReady("SelectYesno") then
            if PromptDeadline and os.time() < PromptDeadline and not IsAddonReady("WKSRecipeNotebook") and not MissionChanged() and ArtisanIsIdle() then
                PromptDeadline = nil
                Execute("/callback SelectYesno true 0")
            end
        elseif IsAddonReady("WKSRecipeNotebook") and not MissionChanged() then
            PromptDeadline = nil
            return true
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
    local notebookReady = IsAddonReady("WKSRecipeNotebook") and not IsAddonReady("SelectYesno") and not IsAddonReady("WKSReward") and not MissionChanged()
    if not notebookReady or not CanContinue() or PathIsRunning() or PathfindInProgress() or not ArtisanIsIdle() then
        Echo(string.format("Could not start Artisan safely for %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not start Artisan safely for %s..!!", LogPrefix, MissionName))
        return false
    end

    EnduranceOwned = true
    ArtisanSetEnduranceStatus(true)

    local started  = false
    local finished = false
    local startBy  = os.time() + StartTimeout
    local earliest = os.time() + CraftDelay
    local deadline = os.time() + CraftTimeout
    while CanContinue() and os.time() < deadline do
        if not IsAddonReady("WKSRecipeNotebook") then
            NotebookOwned = false
        end

        if IsCrafting() or IsAddonReady("Synthesis") then
            started = true
        elseif not started and os.time() >= startBy then
            break
        elseif started and os.time() >= earliest and IsPlayerAvailable() then
            finished = true
            break
        end

        Wait(PollDelay)
    end

    if not StopEndurance() then
        return false
    end

    if not finished or os.time() >= deadline or not WaitForPlayer(deadline - os.time()) or not CanContinue() or not ArtisanIsIdle() then
        Echo(string.format("Could not confirm crafting finished and Artisan stopped for %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not confirm crafting finished and Artisan stopped for %s..!!", LogPrefix, MissionName))
        return false
    end

    return true
end

------------------
--    Report    --
------------------

function ReadyToReport()
    return CanContinue() and IsPlayerAvailable() and ArtisanIsIdle() and not IsAddonReady("SelectYesno") and not IsAddonReady("WKSReward") and not Svc.Condition[CharacterCondition.occupiedInEvent] and not MissionChanged()
end

function ReportMission()
    if not WaitForNavMesh(LoadTimeout) or not CanContinue() or PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Navigation unavailable for the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Navigation unavailable for the Collection Point..!!", LogPrefix))
        return false
    end

    if not ReadyToReport() then
        Echo(string.format("Check the mission and player state before reporting %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Check the mission and player state before reporting %s..!!", LogPrefix, MissionName))
        return false
    end

    local previous = Entity.Target
    local oldName  = previous and previous.Name
    local oldId    = previous and previous.EntityId
    local oldPos   = previous and previous.Position
    local point    = Entity.GetEntityByName(ReportTarget)
    if point and point.EntityId and point.Name == ReportTarget and point.EntityId ~= 0 and point.Position and not HasTarget(ReportTarget, false, point.EntityId, point.Position) then
        OwnedTarget = { id = point.EntityId, position = point.Position }
    end

    if not Target(ReportTarget, TargetAttempts, PollDelay, false) then
        Echo(string.format("Could not target the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not target the Collection Point..!!", LogPrefix))
        return false
    end

    local target   = Entity.Target
    local targetId = target and target.EntityId
    local position = target and target.Position
    if not targetId or targetId == 0 or not HasTarget(ReportTarget, false, targetId) then
        Echo(string.format("Could not identify the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not identify the Collection Point..!!", LogPrefix))
        return false
    end

    OwnedTarget = (not oldId or not HasTarget(oldName, false, oldId, oldPos)) and { id = targetId, position = position } or nil

    local validPosition = position and type(position.X) == "number" and type(position.Y) == "number" and type(position.Z) == "number"
    if not validPosition or not ReadyToReport() or not MoveTo(position.X, position.Y, position.Z, ReportRange, false) then
        Echo(string.format("Could not reach the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the Collection Point..!!", LogPrefix))
        return false
    end

    local stopped = WaitUntil(function()
        return not PathIsRunning() and not PathfindInProgress()
    end, MovementTimeout, PollDelay)
    if not stopped or not ReadyToReport() or not InteractTarget(ReportTarget, targetId, ReportRange, position) then
        Echo(string.format("Cannot interact with the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot interact with the Collection Point..!!", LogPrefix))
        return false
    end

    local received = WaitUntil(function()
        return IsAddonReady("WKSReward") or Svc.Condition[CharacterCondition.occupiedInEvent] or not CanContinue()
    end, ReportTimeout, PollDelay)
    if not received or not CanContinue() then
        Echo(string.format("Could not confirm the Collection Point received %s..!!", MissionName), LogPrefix)
        LogInfo(string.format("%s Could not confirm the Collection Point received %s..!!", LogPrefix, MissionName))
        return false
    end

    Wait(ReportDelay)

    local closed = WaitUntil(function()
        return not Svc.Condition[CharacterCondition.occupiedInEvent] and MissionWindowsClear() and IsPlayerAvailable()
    end, LoadTimeout, PollDelay)
    if not closed or not CanContinue() then
        Echo(string.format("Check the mission result at the Collection Point..!!"), LogPrefix)
        LogInfo(string.format("%s Check the mission result at the Collection Point..!!", LogPrefix))
        return false
    end

    NotebookOwned = false
    ReleaseTarget()
    Wait(NextDelay)
    return true
end

------------------
--    Alerts    --
------------------

function ReadAlertState(reported)
    local absentSince
    local deadline = os.time() + AlertTimeout
    while CanContinue() and os.time() < deadline and not IsAddonReady("SelectYesno") do
        local visible = IsRedAlertVisible()
        if visible then
            return "Active"
        end

        if reported and (visible == false or not IsAddonReady("WKSAnnounce")) then
            absentSince = absentSince or os.time()
            if os.time() >= absentSince + EndCheckDelay then
                return "Ended"
            end
        else
            absentSince = nil
        end

        Wait(PollDelay)
    end

    return nil
end

----------------
--    Main    --
----------------

function RunRedAlerts()
    if type(WaitUntil) ~= "function" or type(IsRedAlertVisible) ~= "function" or type(ArtisanIsIdle) ~= "function" or type(InteractTarget) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not Missions[MissionName] then
        Echo(string.format("Select a critical mission in MissionName..!!"), LogPrefix)
        LogInfo(string.format("%s Select a critical mission in MissionName..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before starting RedAlerts..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting RedAlerts..!!", LogPrefix))
        return false
    end

    StartZone = GetZoneID()

    local reported = false
    while true do
        local state = ReadAlertState(reported)
        if not state then
            Echo(string.format("Could not confirm the red alert status. Check the announcement and player state..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm the red alert status. Check the announcement and player state..!!", LogPrefix))
            return false
        end

        if state == "Ended" then
            return true
        end

        if not CanStartMission() or not AcceptMission() or not CraftMission() or not ReportMission() then
            return false
        end

        reported = true
    end
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("RedAlerts script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s RedAlerts script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunRedAlerts())

--============================== END =============================--
