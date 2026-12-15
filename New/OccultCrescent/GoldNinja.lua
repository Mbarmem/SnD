--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.3
description: Occult Crescent - Request Dokumori and Phantom Actions I to III on Ninja, then assist until combat ends
plugin_dependencies:
- BossModReborn
- RotationSolver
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

LogPrefix = "[GoldNinja]"

----------------------------
--    State Management    --
----------------------------

CombatState   = { rotation = "off", ai = false }
OwnedTargetId = nil
StartZone     = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

TargetTimeout = 2
PollDelay     = 0.1
ActionDelay   = 2
CombatTimeout = 300

-------------------
--    Actions    --
-------------------

SamuraiStatus = 4362

JobActions     = CharacterAction and CharacterAction.Actions or {}
PhantomActions = CharacterAction and CharacterAction.GeneralActions or {}

Action = {
    [1] = { id = JobActions.dokumori,             name = "Dokumori" },
    [2] = { id = PhantomActions.phantomActionI,   name = "Phantom Action I" },
    [3] = { id = PhantomActions.phantomActionII,  name = "Phantom Action II", selfStatus = SamuraiStatus },
    [4] = { id = PhantomActions.phantomActionIII, name = "Phantom Action III" }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopCombatAssist()
    local rotation = RotationSolverSetModeWithState(CombatState, "off", PollDelay)
    local ai       = BossModRebornSetAIWithState(CombatState, false, PollDelay)
    return rotation and ai
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    if CombatState.rotationPending or CombatState.rotation ~= "off" or CombatState.aiPending or CombatState.ai then
        if not StopCombatAssist() and not StopCombatAssist() then
            Echo(string.format("Check RotationSolver and BossModReborn AI after cleanup..!!"), LogPrefix)
            LogInfo(string.format("%s Check RotationSolver and BossModReborn AI after cleanup..!!", LogPrefix))
        end
    end

    if OwnedTargetId and not IsBetweenAreas() and IsInZone(StartZone) and HasTarget(nil, false, OwnedTargetId) then
        ClearTarget()
    end

    OwnedTargetId = nil
end

-------------------
--    Prepare    --
-------------------

function CanAct(assisting)
    local active = assisting and Player and Player.Available
    return (IsPlayerAvailable() or active) and Player.Entity and Player.Job and not IsDead() and not IsBetweenAreas() and IsInZone(StartZone) and not IsOccupiedInCutScene() and IsOnJob("Ninja")
end

function PrepareGoldNinja()
    local helpers = {
        "CombatPluginsIdle", "RotationSolverIsActive", "BossModRebornIsAIEnabled",
        "RotationSolverSetModeWithState", "BossModRebornSetAIWithState", "WaitUntil",
        "RotationSolverChangeMode", "BossModRebornEnableAI", "ExecuteAction", "ExecuteGeneralAction",
        "HasStatusId", "IsOnJob", "IsPlayerAvailable", "IsInCombat", "IsOccupiedInCutScene",
        "IsDead", "IsBetweenAreas", "GetZoneID", "IsInZone", "HasTarget", "ClearTarget", "Wait", "Execute"
    }

    for _, name in ipairs(helpers) do
        if type(_ENV[name]) ~= "function" then
            Echo(string.format("Refresh MoLib in SND. Missing helper -> %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Refresh MoLib in SND. Missing helper -> %s..!!", LogPrefix, name))
            return false
        end
    end

    for _, action in ipairs(Action) do
        if type(action.id) ~= "number" or action.id <= 0 then
            Echo(string.format("Refresh MoLib in SND. Missing action -> %s..!!", action.name), LogPrefix)
            LogInfo(string.format("%s Refresh MoLib in SND. Missing action -> %s..!!", LogPrefix, action.name))
            return false
        end
    end

    StartZone = GetZoneID()
    if type(StartZone) ~= "number" or StartZone <= 0 or not CanAct() then
        Echo(string.format("Check that your character is available and on Ninja..!!"), LogPrefix)
        LogInfo(string.format("%s Check that your character is available and on Ninja..!!", LogPrefix))
        return false
    end

    if not CombatPluginsIdle() then
        Echo(string.format("Check that RotationSolver and BossModReborn AI are available and idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver and BossModReborn AI are available and idle..!!", LogPrefix))
        return false
    end

    return true
end

------------------
--    Target    --
------------------

function IsEnemyTarget(target)
    local id = target and target.EntityId
    return type(id) == "number" and id > 0 and target.IsHostile and target.IsTargetable and (target.CurrentHp or 0) > 0
end

function AcquireEnemy()
    local current = Entity.Target
    if OwnedTargetId and (not current or current.EntityId ~= OwnedTargetId) then
        OwnedTargetId = nil
    end

    if IsEnemyTarget(current) or (current and not current.IsHostile) then
        return
    end

    local previousId = current and current.EntityId

    Execute("/targetenemy")
    WaitUntil(function()
        local target = Entity.Target
        if IsEnemyTarget(target) then
            if target.EntityId ~= previousId and IsInZone(StartZone) and not IsBetweenAreas() then
                OwnedTargetId = target.EntityId
            end

            return true
        end

        return not CanAct() or (target and not target.IsHostile)
    end, TargetTimeout, PollDelay)
end

-------------------
--    Actions    --
-------------------

function UseActions()
    local skipped = 0
    for index, action in ipairs(Action) do
        if CanAct() and (not action.selfStatus or not HasStatusId(action.selfStatus)) and CombatPluginsIdle() then
            AcquireEnemy()
        end

        if not CanAct() or not CombatPluginsIdle() then
            Echo(string.format("Player or combat plugin state changed before %s..!!", action.name), LogPrefix)
            LogInfo(string.format("%s Player or combat plugin state changed before %s..!!", LogPrefix, action.name))
            return false
        end

        local selfAction = action.selfStatus and HasStatusId(action.selfStatus)
        if selfAction or IsEnemyTarget(Entity.Target) then
            if index == 1 then
                ExecuteAction(action.id)
            else
                ExecuteGeneralAction(action.id)
            end

            LogInfo(string.format("%s Sent %s request..!!", LogPrefix, action.name))
        else
            skipped = skipped + 1
            LogDebug(string.format("%s Skipped %s without a live enemy..!!", LogPrefix, action.name))
        end

        Wait(ActionDelay)
    end

    return true, skipped
end

------------------
--    Combat    --
------------------

function AssistCombat()
    if not CanAct() or not CombatPluginsIdle() then
        Echo(string.format("Player or combat plugin state changed after the action requests..!!"), LogPrefix)
        LogInfo(string.format("%s Player or combat plugin state changed after the action requests..!!", LogPrefix))
        return false
    end

    if not IsInCombat() then
        return true
    end

    if not RotationSolverSetModeWithState(CombatState, "auto HighHP", PollDelay) then
        Echo(string.format("Could not confirm RotationSolver started..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm RotationSolver started..!!", LogPrefix))
        return false
    end

    if not CanAct(true) then
        Echo(string.format("Player unavailable or zone changed while starting combat assistance..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable or zone changed while starting combat assistance..!!", LogPrefix))
        return false
    end

    if not IsInCombat() then
        return true
    end

    if not BossModRebornSetAIWithState(CombatState, true, PollDelay) then
        Echo(string.format("Could not enable BossModReborn AI..!!"), LogPrefix)
        LogInfo(string.format("%s Could not enable BossModReborn AI..!!", LogPrefix))
        return false
    end

    local finished = WaitUntil(function() return not CanAct(true) or not IsInCombat() end, CombatTimeout, PollDelay)
    if not finished or not CanAct(true) or IsInCombat() then
        Echo(string.format("Could not confirm the end of combat..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the end of combat..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunGoldNinja()
    if not PrepareGoldNinja() then
        return false
    end

    local success, skipped = UseActions()
    if not success or not AssistCombat() then
        return false
    end

    if skipped > 0 then
        Echo(string.format("Skipped %d of %d actions without a live enemy..!!", skipped, #Action), LogPrefix)
        LogInfo(string.format("%s Skipped %d of %d actions without a live enemy..!!", LogPrefix, skipped, #Action))
        return false
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("GoldNinja script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s GoldNinja script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunGoldNinja())

--============================== END =============================--
