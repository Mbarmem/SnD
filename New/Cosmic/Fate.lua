--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.5
description: Cosmic Exploration - Repeat three FATE interactions until stopped
plugin_dependencies:
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  FirstTarget:
    description: Name of the first interactable target.
    default: "Mini Rover"
  SecondTarget:
    description: Name of the second interactable target.
    default: "Charging Module"
  ThirdTarget:
    description: Name of the third interactable target.
    default: "Depleted Mini Rover"
  Move:
    description: Move to the configured coordinates before interacting.
    default: false
  Move Coordinates:
    description: Waypoint before the first and third targets when Move is enabled. Use x, y, z with decimal points.
    default: "0, 0, 0"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

FirstTarget  = Config.Get("FirstTarget")
SecondTarget = Config.Get("SecondTarget")
ThirdTarget  = Config.Get("ThirdTarget")
Move         = Config.Get("Move")
MoveCoords   = Config.Get("Move Coordinates")
LogPrefix    = "[CosmicFate]"

----------------------------
--    State Management    --
----------------------------

StartZone   = nil
Waypoint    = nil
OwnedTarget = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 90
MoveTimeout     = 120
TargetAttempts  = 20
PollDelay       = 0.1
ResponseTimeout = 10
HandInDelay     = 1
ChargeDelay     = 8

---------------
--    Run    --
---------------

WaypointRange = 1
TargetRange   = 2

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function OnCleanup()
    if OwnedTarget and IsInZone(StartZone) and HasTarget(OwnedTarget.name, false, OwnedTarget.id, OwnedTarget.position) then
        ClearTarget()
    end

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function ValidTargetName(name)
    return type(name) == "string" and name:find("%S") ~= nil and not name:find("%c") and not name:find('"')
end

function PrepareFate()
    if type(InteractTarget) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not ValidTargetName(FirstTarget) or not ValidTargetName(SecondTarget) or not ValidTargetName(ThirdTarget) then
        Echo(string.format("Check all three target names..!!"), LogPrefix)
        LogInfo(string.format("%s Check all three target names..!!", LogPrefix))
        return false
    end

    if Move then
        local x, y, z = tostring(MoveCoords or ""):match("^%s*([%-]?%d+%.?%d*)%s*,%s*([%-]?%d+%.?%d*)%s*,%s*([%-]?%d+%.?%d*)%s*$")
        if not x or not y or not z then
            Echo(string.format("Set Move Coordinates to x, y, z using decimal points..!!"), LogPrefix)
            LogInfo(string.format("%s Set Move Coordinates to x, y, z using decimal points..!!", LogPrefix))
            return false
        end

        Waypoint = { x = tonumber(x), y = tonumber(y), z = tonumber(z) }
    end

    if not WaitForPlayer(LoadTimeout) or IsBetweenAreas() or IsDead() or IsInCombat() or PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Check player readiness and stop any active path before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness and stop any active path before starting..!!", LogPrefix))
        return false
    end

    StartZone = GetZoneID()
    return true
end

----------------
--    Move    --
----------------

function CanContinue()
    return not IsBetweenAreas() and not IsOccupiedInCutScene() and IsInZone(StartZone) and not IsDead() and not IsInCombat()
end

function ApproachTarget(name, useWaypoint, allowBusy)
    if not WaitForNavMesh(LoadTimeout) or not CanContinue() or IsPlayerCasting() or (not allowBusy and not IsPlayerAvailable()) or PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Player or navigation unavailable before moving to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Player or navigation unavailable before moving to %s..!!", LogPrefix, name))
        return false
    end

    if useWaypoint and Waypoint and not MoveTo(Waypoint.x, Waypoint.y, Waypoint.z, WaypointRange, false, MoveTimeout) then
        Echo(string.format("Could not reach the waypoint before %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not reach the waypoint before %s..!!", LogPrefix, name))
        return false
    end

    local previous = Entity.Target
    local oldName  = previous and previous.Name
    local oldId    = previous and previous.EntityId
    local oldPos   = previous and previous.Position
    if not CanContinue() or not Target(name, TargetAttempts, PollDelay, false) or not HasTarget(name) then
        Echo(string.format("Could not target %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not target %s..!!", LogPrefix, name))
        return false
    end

    local target = Entity.Target
    local id     = target and target.EntityId
    if not id or id == 0 then
        Echo(string.format("Could not identify %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not identify %s..!!", LogPrefix, name))
        return false
    end

    if not oldId or not HasTarget(oldName, false, oldId, oldPos) then
        OwnedTarget = { name = name, id = id, position = target.Position }
    end

    local position = target.Position
    if not position or type(position.X) ~= "number" or type(position.Y) ~= "number" or type(position.Z) ~= "number" or not target.IsTargetable or not CanContinue() or not MoveTo(position.X, position.Y, position.Z, TargetRange, false, MoveTimeout) then
        Echo(string.format("Could not reach %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, name))
        return false
    end

    return true, id, position
end

-----------------------
--    Interaction    --
-----------------------

function UseTarget(name, step, carrying)
    local charging  = step == "Charge"
    local allowBusy = step == "HandIn" and carrying

    local reached, id, position = ApproachTarget(name, not charging, allowBusy)
    if not reached then
        return false
    end

    if (not allowBusy and not WaitForPlayer(LoadTimeout)) or not CanContinue() or IsPlayerCasting() or PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Player or movement state changed before interacting with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Player or movement state changed before interacting with %s..!!", LogPrefix, name))
        return false
    end

    local wasBusy = not IsPlayerAvailable()
    if not InteractTarget(name, id, TargetRange, position) then
        Echo(string.format("%s is out of reach or unavailable..!!", name), LogPrefix)
        LogInfo(string.format("%s %s is out of reach or unavailable..!!", LogPrefix, name))
        return false
    end

    local deadline = os.time() + ResponseTimeout
    local retryAt  = allowBusy and os.time() + HandInDelay
    repeat
        if not CanContinue() then
            break
        end

        if wasBusy then
            if IsPlayerAvailable() and not IsPlayerCasting() then
                return true
            end

            if IsPlayerCasting() or IsOccupiedInQuestEvent() or IsAddonReady("Talk") or IsAddonReady("SelectYesno") or IsAddonReady("SelectString") or IsAddonReady("SelectIconString") then
                retryAt = nil
            elseif retryAt and os.time() >= retryAt and not PathIsRunning() and not PathfindInProgress() then
                if not InteractTarget(name, id, TargetRange, position) then
                    break
                end

                retryAt = os.time() + HandInDelay
            end
        elseif IsPlayerCasting() or not IsPlayerAvailable() or (HasTarget(name, false, id, position) and not Entity.Target.IsTargetable) then
            if charging then
                Wait(ChargeDelay)
            end

            local readyBy = os.time() + LoadTimeout
            while CanContinue() and os.time() < readyBy and IsPlayerCasting() do
                Wait(PollDelay)
            end

            local remaining = readyBy - os.time()
            if remaining <= 0 or not CanContinue() or IsPlayerCasting() then
                break
            end

            if charging then
                return true, not IsPlayerAvailable()
            end

            if WaitForPlayer(remaining) and CanContinue() and not IsPlayerCasting() then
                return true
            end

            break
        end

        Wait(PollDelay)
    until os.time() >= deadline

    Echo(string.format("Could not confirm interaction with %s..!!", name), LogPrefix)
    LogInfo(string.format("%s Could not confirm interaction with %s..!!", LogPrefix, name))
    return false
end

----------------
--    Main    --
----------------

function RunFate()
    if not PrepareFate() then
        return
    end

    while true do
        if not UseTarget(FirstTarget, "Collect") then
            return
        end

        local charged, carrying = UseTarget(SecondTarget, "Charge")
        if not charged or not UseTarget(ThirdTarget, "HandIn", carrying) then
            return
        end
    end
end

--=========================== EXECUTION ==========================--

RunFate()

--============================== END =============================--
