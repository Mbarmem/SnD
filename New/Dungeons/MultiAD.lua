--[=====[
[[SND Metadata]]
author: Mo
version: 1.0.3
description: Multi-account AutoDuty - Lead dungeon runs or monitor party offers until stopped
plugin_dependencies:
- AutoDuty
- Automaton
- BossModReborn
- Lifestream
- RotationSolver
- SkipCutscene
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  PrimaryPlayer:
    description: Enable this only on the primary/leader account.
    default: false
  ZoneID:
    description: Dungeon territory ID to run or accept on both accounts.
    default: 1044
    min: 1
  MaxRuns:
    description: Number of runs to complete (primary role only). Set to 0 for infinite.
    default: 0
    min: 0
    max: 100
  Unsynced:
    description: Run duty unsynced (primary role only).
    default: false
  DutyMode:
    description: AutoDuty duty mode (primary role only).
    default: "Regular"
    is_choice: true
    choices:
      - "Regular"
      - "Duty Support"
      - "Trust"
      - "Scenario"
      - "Variant"
  MaxTime:
    description: Maximum seconds in the dungeon before requesting an exit (secondary only).
    default: 1800
    min: 1
  RepairThreshold:
    description: Repair below this durability percentage before queueing or after secondary duty exit. Set to 0 to disable.
    default: 20
    min: 0
    max: 100
  RequiredPartySize:
    description: Required number of party members before queueing or accepting a duty.
    default: 4
    min: 1
    max: 8

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

PrimaryPlayer     = Config.Get("PrimaryPlayer")
ZoneID            = Config.Get("ZoneID")
MaxRuns           = Config.Get("MaxRuns")
Unsynced          = Config.Get("Unsynced")
DutyMode          = Config.Get("DutyMode")
MaxTime           = Config.Get("MaxTime")
RepairThreshold   = Config.Get("RepairThreshold")
RequiredPartySize = Config.Get("RequiredPartySize")
LogPrefix         = "[MultiAD]"

----------------------------
--    State Management    --
----------------------------

YesAlreadyPaused = false
PreviousSettings = {}
DutyStarted      = false
StartDeadline    = 0
QueueRequested   = false
CombatState      = { rotation = "off", ai = false }

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

DeathWarningDelay = 120
CheckDelay        = 1
StartTimeout      = 15
PollDelay         = 0.2
RetryDelay        = 5
PartyTimeout      = 300
BoundTimeout      = 60
RunTimeout        = 1800
PartyCheckDelay   = 2
StartGrace        = 2
PluginTimeout     = 5

-------------------
--    Plugins    --
-------------------

DutyModeKey = "Meta.DutyModeEnum"
UnsyncedKey = "Meta.Unsynced"

-------------------
--    Prompts    --
-------------------

RaisePrompt = "Accept Raise from"

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function DutyStopped()
    return not AutoDutyIsRunning() and not AutoDutyIsNavigating() and AutoDutyIsStopped()
end

function RestoreYesAlready()
    if YesAlreadyPaused then
        SetYesAlready(true)
        YesAlreadyPaused = not WaitUntil(IsYesAlreadyRunning, PluginTimeout, PollDelay)
    end

    return not YesAlreadyPaused
end

function StopOwnedDuty()
    if DutyStarted then
        local remaining = StartDeadline - os.time()
        if not DutyStopped() or (remaining > 0 and WaitUntil(function() return not DutyStopped() end, remaining, PollDelay)) then
            AutoDutyStop()
        end
    end

    if QueueRequested then
        local state = DFGetQueueState()
        if not IsBoundByDuty() and not IsBetweenAreas() and (state == "Pending" or state == "Queued" or state == "Ready") then
            DFCancelQueue()
            QueueRequested = not WaitUntil(function() return DFGetQueueState() == "None" or IsBetweenAreas() or IsBoundByDuty() end, PluginTimeout, PollDelay)
        else
            QueueRequested = false
        end
    end

    if DutyStarted then
        DutyStarted = not WaitUntil(DutyStopped, StartTimeout, PollDelay)
    end

    local rotation = RotationSolverSetModeWithState(CombatState, "off", PollDelay)
    local ai       = BossModRebornSetAIWithState(CombatState, false, PollDelay)
    return not DutyStarted and not QueueRequested and rotation and ai
end

function OnCleanup()
    local owned    = DutyStarted or QueueRequested or CombatState.ai or CombatState.aiPending or CombatState.rotation ~= "off" or CombatState.rotationPending
    local stopped  = not owned or StopOwnedDuty()
    local restored = not next(PreviousSettings) or AutoDutyRestoreSettings(PreviousSettings)
    local enabled  = RestoreYesAlready()
    if not stopped or not restored or not enabled then
        Echo(string.format("Check AutoDuty, the queue, rotation, AI and YesAlready after cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoDuty, the queue, rotation, AI and YesAlready after cleanup..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function RunsText()
    if MaxRuns == 0 then
        return "Infinite"
    end

    return tostring(MaxRuns)
end

function ReadyToQueue()
    return IsOutsideDuty() and not IsDead() and DutyStopped() and CombatPluginsIdle() and not IsAddonReady("ContentsFinderConfirm")
end

function InConfiguredDuty()
    return IsBoundByDuty() and not IsBetweenAreas() and IsInZone(ZoneID)
end

function StartCombat()
    if not InConfiguredDuty() or not CombatPluginsIdle() or (not PrimaryPlayer and not DutyStopped()) then
        return false
    end

    if not BossModRebornSetAIWithState(CombatState, true, PollDelay) or not InConfiguredDuty() or (not PrimaryPlayer and not DutyStopped()) then
        return false
    end

    return RotationSolverSetModeWithState(CombatState, "auto", PollDelay)
end

function OfferPending()
    if IsBetweenAreas() or IsBoundByDuty() then
        return false
    end

    local state = DFGetQueueState()
    return IsAddonReady("ContentsFinderConfirm") or state == "Pending" or state == "Queued" or state == "Ready"
end

-- The primary can queue again while a secondary is still loading out.
function ConfirmExit()
    local requested = false
    local deadline  = os.time() + BoundTimeout
    while os.time() < deadline do
        if not PrimaryPlayer and not IsInZone(ZoneID) and OfferPending() then
            return not IsDead()
        end

        if IsOutsideDuty() and not IsInZone(ZoneID) then
            return WaitForPlayer(deadline - os.time()) and IsOutsideDuty() and not IsDead() and not IsInZone(ZoneID)
        end

        if not requested and InConfiguredDuty() and CanLeaveInstance() then
            requested = LeaveInstance()
        end

        Wait(CheckDelay)
    end

    return false
end

-------------------
--    Primary    --
-------------------

function PreparePrimary()
    if not WaitForRequiredParty(RequiredPartySize, LogPrefix, PartyCheckDelay, PartyTimeout) then
        Echo(string.format("Timed out waiting for %d party members..!!", RequiredPartySize), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for %d party members..!!", LogPrefix, RequiredPartySize))
        return false
    end

    if not WaitForPlayer(BoundTimeout) or not ReadyToQueue() then
        Echo(string.format("Check player readiness, duty status and combat plugins before queueing..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, duty status and combat plugins before queueing..!!", LogPrefix))
        return false
    end

    if RepairThreshold > 0 and NeedsRepair(RepairThreshold) and not Repair(RepairThreshold) then
        Echo(string.format("Could not repair equipment before queueing..!!"), LogPrefix)
        LogInfo(string.format("%s Could not repair equipment before queueing..!!", LogPrefix))
        return false
    end

    if not ReadyToQueue() or DFIsDutyComplete() == nil then
        Echo(string.format("Check the duty state and plugins after repairs..!!"), LogPrefix)
        LogInfo(string.format("%s Check the duty state and plugins after repairs..!!", LogPrefix))
        return false
    end

    if not HasPartySize(RequiredPartySize) then
        return true, false
    end

    local mode     = DutyMode == "Duty Support" and "Support" or DutyMode
    local unsynced = tostring(Unsynced)
    local applied  = AutoDutyApplySetting(PreviousSettings, UnsyncedKey, unsynced) and ReadyToQueue() and AutoDutyApplySetting(PreviousSettings, DutyModeKey, mode)
    local sync     = AutoDutyGetConfig(UnsyncedKey)
    local current  = AutoDutyGetConfig(DutyModeKey)
    if not applied or type(sync) ~= "string" or sync:lower() ~= unsynced or type(current) ~= "string" or current:lower() ~= mode:lower() or not ReadyToQueue() then
        Echo(string.format("Check AutoDuty settings, queue and combat plugins..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoDuty settings, queue and combat plugins..!!", LogPrefix))
        return false
    end

    return true, true
end

function EnterConfiguredDuty()
    local deadline = os.time() + BoundTimeout
    while os.time() < deadline or (os.time() < deadline + BoundTimeout and (IsBetweenAreas() or IsBoundByDuty())) do
        if InConfiguredDuty() then
            QueueRequested = false
            return true
        end

        if not IsBetweenAreas() and not IsBoundByDuty() and not HasPartySize(RequiredPartySize) then
            return false
        end

        Wait(PollDelay)
    end

    return false
end

function MonitorPrimary()
    local completed = false
    local deadline  = os.time() + RunTimeout
    while os.time() < deadline and IsBoundByDuty() do
        if not IsBetweenAreas() then
            if not IsInZone(ZoneID) then
                return false
            end

            if DFIsDutyComplete() then
                completed = true
            end
        end

        if DutyStopped() and not IsBetweenAreas() then
            break
        end

        Wait(PollDelay)
    end

    return completed
end

function RunPrimaryDuty()
    StartDeadline  = os.time() + StartGrace
    DutyStarted    = true
    QueueRequested = true
    AutoDutyRun(ZoneID, 1, true)

    local started   = WaitUntil(function() return not DutyStopped() or InConfiguredDuty() or not HasPartySize(RequiredPartySize) end, StartTimeout, PollDelay)
    local entered   = started and EnterConfiguredDuty()
    local combat    = entered and not DutyStopped() and StartCombat()
    local completed = combat and MonitorPrimary()
    local stopped   = StopOwnedDuty()
    if not stopped or not ConfirmExit() then
        Echo(string.format("Could not confirm AutoDuty shutdown, queue withdrawal and duty exit..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm AutoDuty shutdown, queue withdrawal and duty exit..!!", LogPrefix))
        return false
    end

    if entered and not combat then
        Echo(string.format("Could not start AutoDuty and combat plugins in the configured duty..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start AutoDuty and combat plugins in the configured duty..!!", LogPrefix))
        return false
    end

    return true, completed
end

function RunPrimary()
    LogInfo(string.format("%s Primary mode for zone %d, mode %s, unsynced %s, party size %d..!!", LogPrefix, ZoneID, DutyMode, tostring(Unsynced), RequiredPartySize))

    local runCount = 0
    while MaxRuns == 0 or runCount < MaxRuns do
        local ready, configured = PreparePrimary()
        if not ready then
            return false
        end

        if configured and HasPartySize(RequiredPartySize) and ReadyToQueue() then
            LogInfo(string.format("%s Preparing run %d / %s..!!", LogPrefix, runCount + 1, RunsText()))

            local success, completed = RunPrimaryDuty()
            if not success then
                return false
            end

            if completed then
                runCount = runCount + 1
                LogInfo(string.format("%s Run finished %d / %s..!!", LogPrefix, runCount, RunsText()))
            else
                LogInfo(string.format("%s Duty did not complete. Retrying after exit..!!", LogPrefix))
            end
        end

        if MaxRuns == 0 or runCount < MaxRuns then
            Wait(RetryDelay)
        end
    end

    if next(PreviousSettings) and not AutoDutyRestoreSettings(PreviousSettings) then
        Echo(string.format("Could not restore AutoDuty settings after the final run..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore AutoDuty settings after the final run..!!", LogPrefix))
        return false
    end

    return true
end

---------------------
--    Secondary    --
---------------------

function DisableYesAlready()
    local enabled = IsYesAlreadyRunning()
    if enabled == false then
        return true
    end

    if enabled then
        YesAlreadyPaused = true
        SetYesAlready(false)

        if WaitUntil(function() return IsYesAlreadyRunning() == false end, PluginTimeout, PollDelay) then
            return true
        end
    end

    Echo(string.format("Could not confirm YesAlready is paused..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm YesAlready is paused..!!", LogPrefix))
    return false
end

function AcceptRaise()
    if not IsAddonReady("SelectYesno") then
        return
    end

    local text = GetNodeText("SelectYesno", 1, 2) or ""
    text = text:gsub("%s+", " "):match("^%s*(.-)%s*$")
    if text:sub(1, #RaisePrompt) == RaisePrompt then
        Execute("/callback SelectYesno true 0")
    end
end

function MonitorSecondary()
    local deadAt
    local deadline = os.time() + MaxTime
    local warned   = false
    local gearFine = true
    while os.time() < deadline and (IsBoundByDuty() or IsBetweenAreas()) do
        if not IsBetweenAreas() then
            if not IsInZone(ZoneID) or not DutyStopped() then
                Echo(string.format("The duty changed or another AutoDuty run started..!!"), LogPrefix)
                LogInfo(string.format("%s The duty changed or another AutoDuty run started..!!", LogPrefix))
                return false
            end

            if IsDead() then
                deadAt = deadAt or os.time()
                AcceptRaise()

                if not warned and os.time() >= deadAt + DeathWarningDelay then
                    warned = true
                    LogInfo(string.format("%s Player has been dead for two minutes..!!", LogPrefix))
                end
            else
                deadAt = nil
                warned = false

                if gearFine and RepairThreshold > 0 and IsPlayerAvailable() and NeedsRepair(RepairThreshold) then
                    if not DisableYesAlready() then
                        return false
                    end

                    gearFine = false
                end
            end
        end

        Wait(CheckDelay)
    end

    return true
end

function RunSecondaryDuty()
    if not StartCombat() then
        Echo(string.format("Could not start combat plugins in the configured duty..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start combat plugins in the configured duty..!!", LogPrefix))
        return false
    end

    if not MonitorSecondary() then
        return false
    end

    if not StopOwnedDuty() or not ConfirmExit() then
        Echo(string.format("Could not confirm secondary combat shutdown and duty exit..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm secondary combat shutdown and duty exit..!!", LogPrefix))
        return false
    end

    if not RestoreYesAlready() then
        Echo(string.format("Could not restore YesAlready after duty..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore YesAlready after duty..!!", LogPrefix))
        return false
    end

    if RepairThreshold > 0 and not OfferPending() and (not ReadyToQueue() or not Repair(RepairThreshold)) and not OfferPending() then
        Echo(string.format("Could not confirm repairs after duty..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm repairs after duty..!!", LogPrefix))
        return false
    end

    return true
end

function RunSecondary()
    LogInfo(string.format("%s Monitoring offers for zone %d with party size %d..!!", LogPrefix, ZoneID, RequiredPartySize))

    local deadline
    local accepted = false
    while true do
        if InConfiguredDuty() then
            if not RunSecondaryDuty() then
                return false
            end

            accepted = false
            deadline = nil
        elseif not IsBetweenAreas() and IsBoundByDuty() then
            Echo(string.format("Entered a different duty. Check ZoneID..!!"), LogPrefix)
            LogInfo(string.format("%s Entered a different duty. Check ZoneID..!!", LogPrefix))
            return false
        else
            if not IsAddonReady("ContentsFinderConfirm") then
                accepted = false
                if IsOutsideDuty() then
                    deadline = nil
                end
            elseif not accepted and not IsBetweenAreas() and not IsBoundByDuty() and not IsDead() and HasPartySize(RequiredPartySize) then
                if not DutyStopped() or not CombatPluginsIdle() then
                    Echo(string.format("Check AutoDuty and combat plugins before accepting a duty..!!"), LogPrefix)
                    LogInfo(string.format("%s Check AutoDuty and combat plugins before accepting a duty..!!", LogPrefix))
                    return false
                end

                accepted = DFConfirmDuty(ZoneID, false)
                if accepted then
                    deadline = os.time() + BoundTimeout
                end
            end

            if deadline and os.time() >= deadline then
                Echo(string.format("Could not confirm entry into the configured duty..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm entry into the configured duty..!!", LogPrefix))
                return false
            end
        end

        Wait(PollDelay)
    end
end

----------------
--    Main    --
----------------

function RunMultiAD()
    local missingPlayer = type(WaitForPlayer) ~= "function" or type(Repair) ~= "function" or type(NeedsRepair) ~= "function" or type(LeaveInstance) ~= "function" or type(CanLeaveInstance) ~= "function"
    local missingDuty   = type(WaitUntil) ~= "function" or type(IsOutsideDuty) ~= "function" or type(DFGetQueueState) ~= "function" or type(HasPartySize) ~= "function" or type(AutoDutyIsNavigating) ~= "function" or type(AutoDutyIsStopped) ~= "function" or type(AutoDutyIsRunning) ~= "function"
    local missingCombat = type(RotationSolverSetModeWithState) ~= "function" or type(BossModRebornSetAIWithState) ~= "function" or type(BossModRebornIsAIEnabled) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(CombatPluginsIdle) ~= "function"
    local missingLeader = PrimaryPlayer and (type(WaitForRequiredParty) ~= "function" or type(DFIsDutyComplete) ~= "function" or type(DFCancelQueue) ~= "function" or type(AutoDutyRun) ~= "function" or type(AutoDutyStop) ~= "function" or type(AutoDutyApplySetting) ~= "function" or type(AutoDutyRestoreSettings) ~= "function" or type(AutoDutyGetConfig) ~= "function" or type(AutoDutySetConfig) ~= "function")
    local missingMember = not PrimaryPlayer and (type(DFConfirmDuty) ~= "function" or type(GetAddonTexts) ~= "function" or type(IsYesAlreadyRunning) ~= "function" or type(SetYesAlready) ~= "function")
    if missingPlayer or missingDuty or missingCombat or missingLeader or missingMember then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    local invalidDuty = type(ZoneID) ~= "number" or ZoneID < 1 or ZoneID % 1 ~= 0 or type(RequiredPartySize) ~= "number" or RequiredPartySize < 1 or RequiredPartySize > 8 or RequiredPartySize % 1 ~= 0
    local invalidGear = type(RepairThreshold) ~= "number" or RepairThreshold < 0 or RepairThreshold > 100
    local invalidRuns = PrimaryPlayer and (type(MaxRuns) ~= "number" or MaxRuns < 0 or MaxRuns > 100 or MaxRuns % 1 ~= 0 or type(DutyMode) ~= "string" or not DutyMode:match("%S") or type(Unsynced) ~= "boolean")
    local invalidTime = not PrimaryPlayer and (type(MaxTime) ~= "number" or MaxTime < 1)
    if invalidDuty or invalidGear or invalidRuns or invalidTime or type(PrimaryPlayer) ~= "boolean" then
        Echo(string.format("Check the duty, party size, repair threshold and run limits in MultiAD settings..!!"), LogPrefix)
        LogInfo(string.format("%s Check the duty, party size, repair threshold and run limits in MultiAD settings..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(BoundTimeout) or not ReadyToQueue() or (PrimaryPlayer and DFIsDutyComplete() == nil) then
        Echo(string.format("Check duty state and start with AutoDuty, rotation and AI idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check duty state and start with AutoDuty, rotation and AI idle..!!", LogPrefix))
        return false
    end

    if PrimaryPlayer then
        return RunPrimary()
    end

    return RunSecondary()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("MultiAD script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s MultiAD script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunMultiAD())

--============================== END =============================--
