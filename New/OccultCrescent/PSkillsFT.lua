--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Occult Crescent - Request Feint on melee jobs and four rounds of Phantom Actions I to III, including Shirahadori without a target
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

LogPrefix = "[PSkillsFT]"

----------------------------
--    State Management    --
----------------------------

StartZone     = nil
OwnedTargetId = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

TargetTimeout = 1
PollSeconds   = 0.1
FeintCooldown = 1
FeintDelay    = 0.5
ActionDelay   = 2
RoundDelay    = 0.1

-------------------
--    Actions    --
-------------------

RoundCount    = 4
SamuraiStatus = 4362

Action = {
    [1] = { id = CharacterAction.GeneralActions.phantomActionI,   name = "Phantom Action I"   },
    [2] = { id = CharacterAction.GeneralActions.phantomActionII,  name = "Phantom Action II", selfStatus = SamuraiStatus },
    [3] = { id = CharacterAction.GeneralActions.phantomActionIII, name = "Phantom Action III" }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    local target = Entity.Target
    if OwnedTargetId and target and target.EntityId == OwnedTargetId then
        ClearTarget()
    end
    OwnedTargetId = nil
end

-------------------
--    Prepare    --
-------------------

function CanAct()
    return IsPlayerAvailable() and not IsDead() and not IsBetweenAreas() and IsInZone(StartZone)
end

function PreparePSkillsFT()
    StartZone = GetZoneID()
    if not StartZone or StartZone == 0 or not CanAct() then
        Echo(string.format("Player unavailable before starting PSkillsFT..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting PSkillsFT..!!", LogPrefix))
        return false
    end
    return true
end

------------------
--    Target    --
------------------

function IsEnemyTarget(target)
    return target and target.IsHostile and target.IsTargetable and (target.CurrentHp or 0) > 0
end

function AcquireEnemy()
    local current = Entity.Target
    if not CanAct() or IsEnemyTarget(current) or (current and not current.IsHostile) then
        return
    end

    local previousId = current and current.EntityId
    OwnedTargetId = nil
    Execute("/targetenemy")
    local deadline = os.time() + TargetTimeout
    repeat
        Wait(PollSeconds)
        if not CanAct() then
            return
        end

        local target = Entity.Target
        if IsEnemyTarget(target) then
            if target.EntityId ~= previousId then
                OwnedTargetId = target.EntityId
            end
            return
        end
    until os.time() > deadline
end

-------------------
--    Actions    --
-------------------

function TryFeint()
    if not Player or not Player.Job or not Player.Job.IsMeleeDPS or not IsEnemyTarget(Entity.Target) then
        return
    end

    local feint = CharacterAction.Actions.feint
    local info  = Actions.GetActionInfo(feint)
    if not info or not info.SpellCooldown or info.SpellCooldown >= FeintCooldown then
        LogDebug(string.format("%s Skipping Feint because it is unavailable or on cooldown..!!", LogPrefix))
        return
    end

    ExecuteAction(feint)
    LogInfo(string.format("%s Sent Feint request..!!", LogPrefix))
    Wait(FeintDelay)
    return IsPlayerAvailable() or WaitForPlayer(ActionDelay)
end

function RunRound(round)
    local sent = 0
    for _, action in ipairs(Action) do
        local selfAction = action.selfStatus and CanAct() and HasStatusId(action.selfStatus)
        if not selfAction then
            AcquireEnemy()
        end
        if not CanAct() then
            Echo(string.format("Player unavailable or zone changed during round %d..!!", round), LogPrefix)
            LogInfo(string.format("%s Player unavailable or zone changed during round %d..!!", LogPrefix, round))
            return false
        end
        if selfAction or IsEnemyTarget(Entity.Target) then
            ExecuteGeneralAction(action.id)
            sent = sent + 1
            LogInfo(string.format("%s Round %d sent %s request..!!", LogPrefix, round, action.name))
        else
            LogDebug(string.format("%s Round %d skipped %s because no enemy was targeted..!!", LogPrefix, round, action.name))
        end
        Wait(ActionDelay)
    end
    return true, sent
end

----------------
--    Main    --
----------------

function RunPSkillsFT()
    if not PreparePSkillsFT() then
        return false
    end

    if TryFeint() == false then
        Echo(string.format("Still busy after Feint..!!"), LogPrefix)
        LogInfo(string.format("%s Still busy after Feint..!!", LogPrefix))
        return false
    end

    local total         = RoundCount * #Action
    local sent          = 0
    local partialRounds = 0
    for round = 1, RoundCount do
        local success, requests = RunRound(round)
        if not success then
            return false
        end

        sent = sent + requests
        if requests < #Action then
            partialRounds = partialRounds + 1
        end
        Wait(RoundDelay)
    end

    if sent == 0 then
        Echo(string.format("No enemy target acquired. Skipped all %d Phantom Action rounds..!!", RoundCount), LogPrefix)
        LogInfo(string.format("%s No enemy target acquired. Skipped all %d Phantom Action rounds..!!", LogPrefix, RoundCount))
        return false
    end
    if sent < total then
        Echo(string.format("Sent %d of %d Phantom Action requests. Missing targets affected %d rounds..!!", sent, total, partialRounds), LogPrefix)
        LogInfo(string.format("%s Sent %d of %d Phantom Action requests. Missing targets affected %d rounds..!!", LogPrefix, sent, total, partialRounds))
        return false
    end

    LogInfo(string.format("%s Sent all %d Phantom Action requests. Action effects are unconfirmed..!!", LogPrefix, sent))
    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("PSkillsFT script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s PSkillsFT script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunPSkillsFT())

--============================== END =============================--
