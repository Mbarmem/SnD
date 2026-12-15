--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.4
description: Zadnor - Automates Bozjan Cluster farming in Zadnor
plugin_dependencies:
- BossModReborn
- Lifestream
- RotationSolver
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LogPrefix = "[ClusterFarm]"

----------------------------
--    State Management    --
----------------------------

CombatState  = { rotation = "off", ai = false }
AtOutpost    = false
AtFarm       = false
Departure    = nil
OwnedTarget  = nil
RetryNoticed = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

ActionDelay = 1
CheckDelay  = 2
RetryDelay  = 15
LoadTimeout = 90

----------------
--    Zone    --
----------------

Zones = {
    Gangos = { Id = 915, Name = "Gangos",               Teleport = "Gangos"      },
    Bozja  = { Id = 920, Name = "Bozja Southern Front", Teleport = "EnterBozja"  },
    Zadnor = { Id = 975, Name = "Zadnor",               Teleport = "EnterZadnor" },
}

FarmPoint     = { x = -228.05629, y = 301.59552, z = -226.71388 }
Outpost       = "Hrmovir Point"
OutpostPoint  = { x = 114, z = -136 }
AetheryteName = "Bozjan Aetheryte"
ShardRange    = 3
OutpostRange  = 40
TravelRange   = 30
FarmRange     = 2

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopCombat()
    local rotation = RotationSolverSetModeWithState(CombatState, "off", ActionDelay)
    local ai       = BossModRebornSetAIWithState(CombatState, false, ActionDelay)
    return rotation and ai
end

function OnCleanup()
    if (CombatState.ai or CombatState.aiPending or CombatState.rotation ~= "off" or CombatState.rotationPending) and not StopCombat() then
        Echo(string.format("Check rotation and AI after cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check rotation and AI after cleanup..!!", LogPrefix))
    end

    if OwnedTarget and HasTarget(AetheryteName, false, OwnedTarget.id, OwnedTarget.position) then
        ClearTarget()
    end
end

----------------
--    Move    --
----------------

function CanEnterZadnor()
    return IsInZone(Zones.Gangos.Id) and IsOutsideDuty() and IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsPlayerCasting() and not LifestreamIsBusy() and not PathIsRunning() and not PathfindInProgress()
end

function EnterZadnor()
    if not StopCombat() or not CanEnterZadnor() then
        return false
    end

    ExecuteStanceAction(ActionDelay, "defiance")
    if not CanEnterZadnor() then
        return false
    end

    return Teleport(Zones.Zadnor.Teleport, nil, Zones.Zadnor.Id)
end

function ReachedOutpost()
    if not Departure or not IsInZone(Zones.Zadnor.Id) or not IsPlayerAvailable() or IsBetweenAreas() or LifestreamIsBusy() then
        return false
    end

    local distance = GetDistanceToPoint(Departure.x, Departure.y, Departure.z)
    local toFarm   = GetDistanceToPoint(FarmPoint.x, FarmPoint.y, FarmPoint.z)
    return distance and distance >= TravelRange and toFarm and toFarm < Departure.toFarm
end

function NearOutpost()
    local position = GetPlayerPosition()
    if not position or not position.X or not position.Z then
        return false
    end

    local x = position.X - OutpostPoint.x
    local z = position.Z - OutpostPoint.z
    return math.sqrt(x * x + z * z) <= OutpostRange
end

function ReachAetheryte()
    local previous = Entity.Target
    local oldName  = previous and previous.Name
    local oldId    = previous and previous.EntityId
    local oldPos   = previous and previous.Position
    if not Target(AetheryteName, nil, nil, false) then
        return false
    end

    local target = Entity.Target
    local id     = target and target.EntityId
    if not id or id == 0 or target.Name ~= AetheryteName then
        return false
    end

    if not oldId or not HasTarget(oldName, false, oldId, oldPos) then
        OwnedTarget = { id = id, position = target.Position }
    end

    local point = target.Position
    if not point or type(point.X) ~= "number" or type(point.Y) ~= "number" or type(point.Z) ~= "number" or not MoveTo(point.X, point.Y, point.Z, ShardRange) then
        return false
    end

    local position = GetPlayerPosition()
    local toFarm   = GetDistanceToPoint(FarmPoint.x, FarmPoint.y, FarmPoint.z)
    if not position or not toFarm or toFarm == math.huge or not IsInZone(Zones.Zadnor.Id) or not HasTarget(AetheryteName, false, id, point) or IsDead() or IsInCombat() or IsBetweenAreas() then
        return false
    end

    Departure = { x = position.X, y = position.Y, z = position.Z, toFarm = toFarm }
    return true
end

function ReachFarm()
    if not WaitForPlayer(LoadTimeout) or not IsInZone(Zones.Zadnor.Id) or IsBetweenAreas() or IsDead() or IsInCombat() or LifestreamIsBusy() or PathIsRunning() or PathfindInProgress() then
        return false
    end

    local distance = GetDistanceToPoint(FarmPoint.x, FarmPoint.y, FarmPoint.z)
    if not distance or distance == math.huge then
        return false
    end

    if distance > FarmRange and not AtOutpost and not NearOutpost() and not ReachedOutpost() then
        if not WaitForNavMesh(LoadTimeout) or not ReachAetheryte() then
            return false
        end

        if not Lifestream(Outpost) and not ReachedOutpost() then
            return false
        end

        if not WaitUntil(ReachedOutpost, LoadTimeout, CheckDelay) then
            return false
        end

        distance = GetDistanceToPoint(FarmPoint.x, FarmPoint.y, FarmPoint.z)
        if not distance or distance == math.huge then
            return false
        end
    end

    AtOutpost = true
    if distance > FarmRange and (not WaitForNavMesh(LoadTimeout) or not Mount() or not IsInZone(Zones.Zadnor.Id) or not MoveTo(FarmPoint.x, FarmPoint.y, FarmPoint.z, FarmRange)) then
        return false
    end

    if not Dismount() or not IsInZone(Zones.Zadnor.Id) or IsBetweenAreas() or IsDead() then
        return false
    end

    distance = GetDistanceToPoint(FarmPoint.x, FarmPoint.y, FarmPoint.z)
    return distance ~= nil and distance <= FarmRange
end

----------------
--    Main    --
----------------

function RunClusterFarm()
    if type(Teleport) ~= "function" or type(WaitUntil) ~= "function" or type(BossModRebornIsAIEnabled) ~= "function" or type(CombatPluginsIdle) ~= "function" or type(ExecuteStanceAction) ~= "function" or type(RotationSolverSetModeWithState) ~= "function" or type(BossModRebornSetAIWithState) ~= "function" or type(IsOutsideDuty) ~= "function" or type(WaitForNavMesh) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if (IsInZone(Zones.Gangos.Id) and not IsOutsideDuty()) or not CombatPluginsIdle() or PathIsRunning() or PathfindInProgress() or LifestreamIsBusy() or (not IsInZone(Zones.Gangos.Id) and not IsInZone(Zones.Zadnor.Id)) then
        Echo(string.format("Start in Gangos or Zadnor with movement, AI and rotation idle..!!"), LogPrefix)
        LogInfo(string.format("%s Start in Gangos or Zadnor with movement, AI and rotation idle..!!", LogPrefix))
        return false
    end

    while true do
        local retry = false
        if IsInZone(Zones.Gangos.Id) and not IsBetweenAreas() then
            AtFarm    = false
            AtOutpost = false
            Departure = nil
            retry     = not EnterZadnor()
        elseif IsInZone(Zones.Zadnor.Id) and not AtFarm then
            if not StopCombat() then
                retry = true
            elseif ReachFarm() and RotationSolverSetModeWithState(CombatState, "auto LowHP", ActionDelay) and BossModRebornSetAIWithState(CombatState, true, ActionDelay) then
                AtFarm = true
            else
                StopCombat()
                retry = true
            end
        elseif not IsBetweenAreas() and not IsInZone(Zones.Zadnor.Id) then
            Echo(string.format("Left the Gangos and Zadnor route..!!"), LogPrefix)
            LogInfo(string.format("%s Left the Gangos and Zadnor route..!!", LogPrefix))
            return false
        end

        if retry and not RetryNoticed then
            Echo(string.format("Could not start farming at Hrmovir Point in Zadnor. Retrying when ready..!!"), LogPrefix)
            LogInfo(string.format("%s Could not start farming at Hrmovir Point in Zadnor. Retrying when ready..!!", LogPrefix))
        end

        RetryNoticed = retry
        Wait(retry and RetryDelay or CheckDelay)
    end
end

--=========================== EXECUTION ==========================--

RunClusterFarm()

--============================== END =============================--
