--[=====[
[[SND Metadata]]
author: Mo
version: 0.4.5
description: Blue Leveling - Follow a solo Blue Mage and help after an enemy targets them
plugin_dependencies:
- RotationSolver
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  BluName:
    description: Full character name of the Blue Mage to follow. Both characters should be solo.
    default: ""
  FollowDistance:
    description: Stay within this many yalms of the Blue Mage while idle.
    default: 6
    min: 2
    max: 30
  AttackRange:
    description: Distance in yalms from the edge of the target before enabling manual rotation.
    default: 3
    min: 1
    max: 25
  MaxEngageDistance:
    description: Ignore new targets farther than this many yalms from the Blue Mage.
    default: 40
    min: 10
    max: 60
  DisableAoE:
    description: Disable RotationSolver AoE for this run and restore its previous mode on cleanup. Turn this off to manage AoE yourself.
    default: true
  BluTimeoutSeconds:
    description: Seconds to wait for the Blue Mage to appear or return. Set to 0 for no limit.
    default: 0
    min: 0

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

BluName           = Config.Get("BluName")
FollowDistance    = Config.Get("FollowDistance")
AttackRange       = Config.Get("AttackRange")
MaxEngageDistance = Config.Get("MaxEngageDistance")
DisableAoE        = Config.Get("DisableAoE")
BluTimeoutSeconds = Config.Get("BluTimeoutSeconds")
LogPrefix         = "[BlueLeveling]"

----------------------------
--    State Management    --
----------------------------

LockedTargetId = nil
TargetOwned    = false
RotationState  = { rotation = "off" }
PreviousAoE    = nil
LastPathGoal   = nil
LastPathTime   = nil
MissingSince   = nil
LastStatus     = 0
KillCount      = 0
PathStartUntil = nil
PathStopUntil  = nil
PathDeadline   = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 30
PollSeconds     = 0.2
RepathSeconds   = 1
StatusSeconds   = 10
DismountTimeout = 10
StopTimeout     = 3
PathTimeout     = 60

-------------------
--    Options    --
-------------------

FollowLimits    = { min = 2,  max = 30 }
AttackLimits    = { min = 1,  max = 25 }
EngageLimits    = { min = 10, max = 60 }
RepathMoveDelta = 2
RotationStatus  = "RotationSolverReborn.AutorotationActive"

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopMoving()
    if not LastPathGoal then
        return
    end

    if PathStartUntil or PathfindInProgress() or PathIsRunning() then
        PathStopUntil = os.time() + StopTimeout
        PathStop()
    end

    PathStartUntil = nil
    PathDeadline   = nil
    LastPathGoal   = nil
end

function DisableRotation()
    if not RotationState.rotationPending and RotationState.rotation == "off" then
        return true
    end

    if not RotationSolverSetModeWithState(RotationState, "off", PollSeconds) then
        Echo(string.format("Could not turn off RotationSolver. Check its settings..!!"), LogPrefix)
        LogInfo(string.format("%s Could not turn off RotationSolver. Check its settings..!!", LogPrefix))
        return false
    end

    return true
end

function ReleaseTarget()
    local target = Entity and Entity.Target
    if TargetOwned and not IsBetweenAreas() and target and target.EntityId == LockedTargetId then
        ClearTarget()
    end

    TargetOwned    = false
    LockedTargetId = nil
end

function Disengage()
    StopMoving()
    ReleaseTarget()
    return DisableRotation()
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopMoving()
    ReleaseTarget()

    if RotationState.rotationPending or RotationState.rotation ~= "off" then
        if not RotationSolverSetModeWithState(RotationState, "off", PollSeconds) then
            Echo(string.format("RotationSolver is still active or unavailable after cleanup..!!"), LogPrefix)
            LogInfo(string.format("%s RotationSolver is still active or unavailable after cleanup..!!", LogPrefix))
        end
    end

    if PreviousAoE then
        if RotationSolverSetAoE(PreviousAoE) then
            PreviousAoE = nil
        else
            Echo(string.format("Could not restore RotationSolver AoE to %s after cleanup..!!", PreviousAoE), LogPrefix)
            LogInfo(string.format("%s Could not restore RotationSolver AoE to %s after cleanup..!!", LogPrefix, PreviousAoE))
        end
    end

    if PathStopUntil and not WaitUntil(function() return not PathfindInProgress() and not PathIsRunning() end, StopTimeout, PollSeconds) then
        Echo(string.format("Check vnavmesh. Movement did not stop during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check vnavmesh. Movement did not stop during cleanup..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanAssist()
    if GetPartyCount() > 1 then
        Echo(string.format("Leave the party before assisting the Blue Mage..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the party before assisting the Blue Mage..!!", LogPrefix))
        return false
    end

    if IsBoundByDuty() or IsInDutyQueue() or DFGetQueueState() ~= "None" then
        Echo(string.format("Leave the duty or queue before assisting the Blue Mage..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before assisting the Blue Mage..!!", LogPrefix))
        return false
    end

    local calculating = PathfindInProgress()
    local moving      = PathIsRunning()
    local pathActive  = calculating or moving
    if not pathActive then
        PathStopUntil = nil
    elseif PathStopUntil and os.time() >= PathStopUntil then
        PathStopUntil = nil

        Echo(string.format("Could not confirm that vnavmesh stopped moving..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm that vnavmesh stopped moving..!!", LogPrefix))
        return false
    elseif not LastPathGoal and not PathStopUntil then
        Echo(string.format("A vnavmesh path is still active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s A vnavmesh path is still active. Leaving it running..!!", LogPrefix))
        return false
    end

    if LastPathGoal then
        if pathActive then
            PathStartUntil = nil
        elseif not PathStartUntil then
            LastPathGoal = nil
            PathDeadline = nil
        end

        if (PathStartUntil and os.time() >= PathStartUntil) or (PathDeadline and os.time() >= PathDeadline) then
            Echo(string.format("Timed out waiting for vnavmesh to start or finish the path..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for vnavmesh to start or finish the path..!!", LogPrefix))
            return false
        end
    end

    local active = RotationSolverIsActive()
    if RotationState.rotation == "off" and active ~= false then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    if RotationState.rotation ~= "off" and active ~= true then
        if active == false then
            RotationState.rotation = "off"
        end

        Echo(string.format("RotationSolver stopped responding or its rotation was disabled..!!"), LogPrefix)
        LogInfo(string.format("%s RotationSolver stopped responding or its rotation was disabled..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareBlueLeveling()
    if type(IsPlayerMoving) ~= "function" or type(RotationSolverSetModeWithState) ~= "function" or type(DFGetQueueState) ~= "function" or type(Dismount) ~= "function" or type(VnavmeshIsReady) ~= "function" or type(WaitUntil) ~= "function" or type(RotationSolverChangeMode) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(RotationSolverSetAoE) ~= "function" or type(RotationSolverGetAoE) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    BluName = type(BluName) == "string" and BluName:match("^%s*(.-)%s*$")
    if not BluName or not BluName:match("^%S+ %S+$") or BluName:find("%c") then
        Echo(string.format("Enter the Blue Mage's full name in BluName..!!"), LogPrefix)
        LogInfo(string.format("%s Enter the Blue Mage's full name in BluName..!!", LogPrefix))
        return false
    end

    local function inRange(value, limits)
        return type(value) == "number" and value >= limits.min and value <= limits.max
    end

    if not inRange(FollowDistance, FollowLimits) or not inRange(AttackRange, AttackLimits) or not inRange(MaxEngageDistance, EngageLimits) then
        Echo(string.format("Check FollowDistance, AttackRange and MaxEngageDistance against their allowed ranges..!!"), LogPrefix)
        LogInfo(string.format("%s Check FollowDistance, AttackRange and MaxEngageDistance against their allowed ranges..!!", LogPrefix))
        return false
    end

    if type(DisableAoE) ~= "boolean" or type(BluTimeoutSeconds) ~= "number" or not (BluTimeoutSeconds >= 0 and BluTimeoutSeconds < math.huge) then
        Echo(string.format("Set DisableAoE to true or false and BluTimeoutSeconds to a nonnegative number..!!"), LogPrefix)
        LogInfo(string.format("%s Set DisableAoE to true or false and BluTimeoutSeconds to a nonnegative number..!!", LogPrefix))
        return false
    end

    if not WaitForPlugin("vnavmesh", true, LoadTimeout) or not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) then
        Echo(string.format("Check vnavmesh and the RotationSolver IPC build..!!"), LogPrefix)
        LogInfo(string.format("%s Check vnavmesh and the RotationSolver IPC build..!!", LogPrefix))
        return false
    end

    local character = WaitForPlayer(LoadTimeout) and GetCharacterName()
    if not character or IsDead() or IsBetweenAreas() then
        Echo(string.format("Cannot start Blue Leveling while the helper is unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot start Blue Leveling while the helper is unavailable..!!", LogPrefix))
        return false
    end

    if BluName:lower() == tostring(character):lower() then
        Echo(string.format("Run Blue Leveling on the helper character..!!"), LogPrefix)
        LogInfo(string.format("%s Run Blue Leveling on the helper character..!!", LogPrefix))
        return false
    end

    if not CanAssist() then
        return false
    end

    if DisableAoE then
        local mode = RotationSolverGetAoE()
        if not mode then
            Echo(string.format("Could not read the current RotationSolver AoE mode. Turn AoE off and set DisableAoE to false to manage it manually..!!"), LogPrefix)
            LogInfo(string.format("%s Could not read the current RotationSolver AoE mode. Turn AoE off and set DisableAoE to false to manage it manually..!!", LogPrefix))
            return false
        end

        if mode ~= "Off" then
            if not CanAssist() then
                return false
            end

            PreviousAoE = mode

            if not RotationSolverSetAoE("Off") then
                Echo(string.format("Could not confirm the RotationSolver AoE setting..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm the RotationSolver AoE setting..!!", LogPrefix))
                return false
            end
        end
    end

    return true
end

--------------------
--    Movement    --
--------------------

function MoveToward(goal, distance)
    if GetDistanceToPoint(goal.X, goal.Y, goal.Z) <= distance then
        StopMoving()
        return true
    end

    local now = os.time()
    if PathStartUntil or PathStopUntil or (LastPathTime and now - LastPathTime < RepathSeconds) then
        return true
    end

    if LastPathGoal then
        if GetDistance(LastPathGoal, goal) >= RepathMoveDelta then
            StopMoving()
        end

        return true
    end

    if not CanAssist() then
        return false
    end

    if not VnavmeshIsReady() or not PathfindAndMoveTo(goal.X, goal.Y, goal.Z, false) then
        Echo(string.format("Could not start a vnavmesh path. Check navigation and the destination..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start a vnavmesh path. Check navigation and the destination..!!", LogPrefix))
        return false
    end

    LastPathTime   = now
    LastPathGoal   = goal
    PathStartUntil = now + StopTimeout
    PathDeadline   = now + PathTimeout

    return true
end

function DismountForTarget()
    if not Disengage() then
        return false
    end

    if not PathStopUntil and not Dismount(DismountTimeout) then
        LogDebug(string.format("%s Could not dismount. Checking the target again..!!", LogPrefix))
    end

    return true
end

-------------------
--    Targets    --
-------------------

-- Keep only SND entity wrappers inside a tick and retain IDs between ticks.
function IsAliveHostile(mob)
    return mob and mob.EntityId and mob.EntityId ~= 0 and mob.Position and (mob.CurrentHp or 0) > 0 and mob.IsHostile and mob.IsTargetable
end

function FindTaggedMob(blu)
    local mob = blu.Target
    if not IsAliveHostile(mob) then
        return nil
    end

    local target = mob.Target
    if not target or target.EntityId ~= blu.EntityId then
        return nil
    end

    if GetDistance(mob.Position, blu.Position) > MaxEngageDistance then
        return nil
    end

    return mob
end

function Engage(mob)
    if IsMounted() then
        return DismountForTarget()
    end

    if not LockedTargetId then
        LockedTargetId = mob.EntityId
        LogInfo(string.format("%s Assisting on %s..!!", LogPrefix, tostring(mob.Name)))
    end

    local target = Entity.Target
    if not target or target.EntityId ~= LockedTargetId then
        if not mob.SetAsTarget then
            Echo(string.format("Cannot target the Blue Mage's enemy..!!"), LogPrefix)
            LogInfo(string.format("%s Cannot target the Blue Mage's enemy..!!", LogPrefix))
            return false
        end

        TargetOwned = true
        mob:SetAsTarget()

        target = Entity.Target
    end

    if not target or target.EntityId ~= LockedTargetId or not IsAliveHostile(target) then
        LogDebug(string.format("%s Target changed or became unavailable. Checking again..!!", LogPrefix))
        return Disengage()
    end

    local reach = AttackRange + (target.HitboxRadius or 0)
    if GetDistanceToPoint(target.Position.X, target.Position.Y, target.Position.Z) > reach then
        if RotationState.rotation ~= "off" then
            return DisableRotation()
        end

        return MoveToward(target.Position, reach)
    end

    StopMoving()
    if PathStopUntil or RotationState.rotation == "manual" then
        return true
    end

    if not CanAssist() then
        return false
    end

    if not Entity.Target or Entity.Target.EntityId ~= LockedTargetId or not IsAliveHostile(Entity.Target) then
        return Disengage()
    end

    if not RotationSolverSetModeWithState(RotationState, "manual", PollSeconds) then
        Echo(string.format("Could not enable manual rotation in RotationSolver..!!"), LogPrefix)
        LogInfo(string.format("%s Could not enable manual rotation in RotationSolver..!!", LogPrefix))
        return false
    end

    return true
end

------------------
--    Assist    --
------------------

function AssistBlueMage()
    local following = LastPathGoal and Player and Player.Available and IsPlayerMoving() and PathIsRunning()
    if IsDead() or IsBetweenAreas() or (not following and not IsPlayerAvailable()) or not GetPlayerPosition() then
        if not Disengage() then
            return false
        end

        if not WaitUntil(function() return not IsDead() and not IsBetweenAreas() and IsPlayerAvailable() and GetPlayerPosition() end, LoadTimeout, PollSeconds) then
            Echo(string.format("Timed out waiting for the helper character to become available..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for the helper character to become available..!!", LogPrefix))
            return false
        end
    end

    if not CanAssist() then
        return false
    end

    if PathStopUntil then
        return true
    end

    local blu = Entity.GetEntityByName(BluName)
    if not blu or not blu.Name or tostring(blu.Name):lower() ~= BluName:lower() or not blu.EntityId or blu.EntityId == 0 or not blu.Position or (blu.CurrentHp or 0) <= 0 then
        if not Disengage() then
            return false
        end

        if not MissingSince then
            MissingSince = os.time()
            LogInfo(string.format("%s Waiting for %s to be alive and nearby..!!", LogPrefix, BluName))
        end

        if BluTimeoutSeconds > 0 and os.time() - MissingSince >= BluTimeoutSeconds then
            Echo(string.format("Timed out waiting for %s..!!", BluName), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for %s..!!", LogPrefix, BluName))
            return false
        end

        return true
    end

    MissingSince = nil

    if os.time() - LastStatus >= StatusSeconds then
        LastStatus = os.time()
        LogDebug(string.format("%s Following %s at %.1f yalms, confirmed kills %d..!!", LogPrefix, BluName, GetDistanceToPoint(blu.Position.X, blu.Position.Y, blu.Position.Z), KillCount))
    end

    if LockedTargetId then
        local target = Entity.Target
        if target and target.EntityId == LockedTargetId then
            if IsAliveHostile(target) then
                return Engage(target)
            end

            if target.CurrentHp == 0 then
                KillCount = KillCount + 1
                LogInfo(string.format("%s Target defeated, confirmed kills %d..!!", LogPrefix, KillCount))
            end
        end

        return Disengage()
    end

    local mob = FindTaggedMob(blu)
    if mob then
        return Engage(mob)
    end

    return MoveToward(blu.Position, FollowDistance)
end

----------------
--    Main    --
----------------

function RunBlueLeveling()
    if not PrepareBlueLeveling() then
        return false
    end

    LogInfo(string.format("%s Following %s until you stop Blue Leveling..!!", LogPrefix, BluName))

    while true do
        if not AssistBlueMage() then
            return false
        end

        Wait(PollSeconds)
    end
end

--=========================== EXECUTION ==========================--

RunBlueLeveling()

--============================== END =============================--
