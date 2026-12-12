--[=====[
[[SND Metadata]]
author: Mo
version: 0.4.2
description: Blue Leveling - Run on the higher-level character to follow a solo Blue Mage and assist after a mob targets them. Stop the script to finish.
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
    description: Disable RotationSolver AoE for this run and restore its saved mode on cleanup. Turn this off to manage AoE yourself.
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
RotationOn     = false
PreviousAoE    = nil
LastPathGoal   = nil
LastPathTime   = 0
MissingSince   = nil
LastStatus     = 0
KillCount      = 0
PathStartUntil = nil
PathStopUntil  = nil
RotationUntil  = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 30
PollSeconds     = 0.2
RepathSeconds   = 1
StatusSeconds   = 10
DismountTimeout = 6
StopTimeout     = 3

-------------------
--    Options    --
-------------------

AoEModes        = { [0] = "Off", "Cleave", "Full" }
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

    if PathfindInProgress() or PathIsRunning() then
        PathStopUntil = os.time() + StopTimeout
        PathStop()
        if not PathfindInProgress() and not PathIsRunning() then
            PathStopUntil = nil
        end
    end

    PathStartUntil = nil
    LastPathGoal   = nil
end

function DisableRotation()
    if RotationOn then
        RotationUntil = os.time() + StopTimeout
        Execute("/rotation off")
        RotationOn = false
    end
end

function Disengage()
    DisableRotation()
    StopMoving()

    local target = Entity.Target
    if TargetOwned and target and target.EntityId == LockedTargetId then
        ClearTarget()
    end

    TargetOwned    = false
    LockedTargetId = nil
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    Disengage()

    if PreviousAoE then
        Execute(string.format("/rotation Settings AoEType %s", AoEModes[PreviousAoE]))
        PreviousAoE = nil
    end
end

-------------------
--    Prepare    --
-------------------

function ReadSavedAoE()
    local directory = Svc.PluginInterface.ConfigDirectory
    if not directory or not directory.Parent or not io or not io.open then
        return nil
    end

    local file = io.open(tostring(directory.Parent.FullName) .. "/RotationSolver.json", "r")
    if not file then
        return nil
    end

    local config = file:read("*a")
    file:close()

    if config then
        return tonumber(config:match('"AoEType"%s*:%s*([012])%s*[,}]'))
    end
end

function CanAssist()
    if GetPartyCount() > 1 then
        Echo(string.format("Leave the party before assisting the Blue Mage..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the party before assisting the Blue Mage..!!", LogPrefix))
        return false
    end

    if IsBoundByDuty() or IsInDutyQueue() then
        Echo(string.format("Leave the duty or queue before assisting the Blue Mage..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before assisting the Blue Mage..!!", LogPrefix))
        return false
    end

    local calculating = PathfindInProgress()
    local moving      = PathIsRunning()
    local pathActive  = calculating or moving

    if not pathActive then
        PathStopUntil = nil
    end

    if LastPathGoal then
        if calculating then
            PathStartUntil = os.time() + StopTimeout
        elseif moving then
            PathStartUntil = nil
        elseif not PathStartUntil or os.time() >= PathStartUntil then
            PathStartUntil = nil
            LastPathGoal   = nil
        end
    end

    if pathActive and not LastPathGoal and (not PathStopUntil or os.time() >= PathStopUntil) then
        Echo(string.format("A vnavmesh path is still active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s A vnavmesh path is still active. Leaving it running..!!", LogPrefix))
        return false
    end

    if not RotationOn and CallIpc(RotationStatus, { "bool" }) == false then
        RotationUntil = nil
    elseif not RotationOn and (not RotationUntil or os.time() >= RotationUntil) then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareBlueLeveling()
    BluName = (BluName or ""):match("^%s*(.-)%s*$")
    if BluName == "" then
        Echo(string.format("Enter the Blue Mage's full name in BluName..!!"), LogPrefix)
        LogInfo(string.format("%s Enter the Blue Mage's full name in BluName..!!", LogPrefix))
        return false
    end

    if not WaitForPlugin("vnavmesh", true, LoadTimeout) or not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) then
        Echo(string.format("Check vnavmesh and the RotationSolver IPC build..!!"), LogPrefix)
        LogInfo(string.format("%s Check vnavmesh and the RotationSolver IPC build..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or IsDead() or IsBetweenAreas() then
        Echo(string.format("Player unavailable, skipping Blue Leveling..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable, skipping Blue Leveling..!!", LogPrefix))
        return false
    end

    if BluName:lower() == tostring(GetCharacterName()):lower() then
        Echo(string.format("Run Blue Leveling on the helper character..!!"), LogPrefix)
        LogInfo(string.format("%s Run Blue Leveling on the helper character..!!", LogPrefix))
        return false
    end

    if not CanAssist() then
        return false
    end

    if DisableAoE then
        local mode = ReadSavedAoE()
        if not mode then
            Echo(string.format("Could not read the saved RotationSolver AoE mode. Turn AoE off and set DisableAoE to false to manage it manually..!!"), LogPrefix)
            LogInfo(string.format("%s Could not read the saved RotationSolver AoE mode. Turn AoE off and set DisableAoE to false to manage it manually..!!", LogPrefix))
            return false
        end

        if mode ~= 0 then
            PreviousAoE = mode
            Execute("/rotation Settings AoEType Off")
        end
    end

    return true
end

--------------------
--    Movement    --
--------------------

function MoveToward(goal, distance)
    if not goal or GetDistanceToPoint(goal.X, goal.Y, goal.Z) <= distance then
        StopMoving()
        return
    end

    local now = os.time()
    if PathStartUntil and not PathfindInProgress() and not PathIsRunning() then
        return
    end

    if LastPathGoal and now - LastPathTime < RepathSeconds then
        return
    end

    if LastPathGoal and GetDistance(LastPathGoal, goal) < RepathMoveDelta and (PathfindInProgress() or PathIsRunning()) then
        return
    end

    StopMoving()
    if PathStopUntil then
        return
    end

    LastPathGoal   = goal
    LastPathTime   = now
    PathStartUntil = now + StopTimeout
    PathfindAndMoveTo(goal.X, goal.Y, goal.Z, false)
end

function DismountForTarget()
    StopMoving()
    ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)

    local deadline = os.time() + DismountTimeout
    while IsMounted() do
        if os.time() >= deadline then
            Disengage()
            LogDebug(string.format("%s Could not dismount. Skipping this target until the next check..!!", LogPrefix))
            return
        end
        Wait(PollSeconds)
    end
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
    if not target or not blu.EntityId or target.EntityId ~= blu.EntityId then
        return nil
    end

    if GetDistance(mob.Position, blu.Position) > MaxEngageDistance then
        return nil
    end

    return mob
end

function Engage(mob)
    if IsMounted() then
        DismountForTarget()
        return true
    end

    if not LockedTargetId then
        LockedTargetId = mob.EntityId
        LogInfo(string.format("%s Assisting on %s..!!", LogPrefix, tostring(mob.Name)))
    end

    local target = Entity.Target
    if not target or target.EntityId ~= LockedTargetId then
        TargetOwned = true
        mob:SetAsTarget()
        target = Entity.Target
    end

    if not target or target.EntityId ~= LockedTargetId or not IsAliveHostile(target) then
        Disengage()
        return true
    end

    local reach = AttackRange + (target.HitboxRadius or 0)
    if GetDistanceToPoint(target.Position.X, target.Position.Y, target.Position.Z) > reach then
        DisableRotation()
        MoveToward(target.Position, reach)
        return true
    end

    StopMoving()
    if not RotationOn then
        RotationOn = true
        Execute("/rotation manual")
    end

    return true
end

------------------
--    Assist    --
------------------

function AssistBlueMage()
    if IsDead() or IsBetweenAreas() or not IsPlayerAvailable() then
        Disengage()
        return true
    end

    if not CanAssist() then
        return false
    end

    if PathStopUntil or RotationUntil then
        return true
    end

    local blu = Entity.GetEntityByName(BluName)
    if not blu or not blu.Position or (blu.CurrentHp or 0) <= 0 then
        Disengage()
        if not MissingSince then
            MissingSince = os.time()
            Echo(string.format("Waiting for %s to be alive and nearby..!!", BluName), LogPrefix)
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
    if not GetPlayerPosition() then
        Disengage()
        return true
    end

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

        Disengage()
        return true
    end

    local mob = FindTaggedMob(blu)
    if mob then
        return Engage(mob)
    end

    MoveToward(blu.Position, FollowDistance)
    return true
end

----------------
--    Main    --
----------------

function RunBlueLeveling()
    if not PrepareBlueLeveling() then
        return false
    end

    Echo(string.format("Following %s until you stop Blue Leveling..!!", BluName), LogPrefix)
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
