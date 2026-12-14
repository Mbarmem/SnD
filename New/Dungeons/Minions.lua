--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.3
description: Dungeon Farm - Repeat each dungeon until its minion item is in inventory
plugin_dependencies:
- AutoDuty
- Automaton
- BossModReborn
- Lifestream
- RotationSolver
- SkipCutscene
- TextAdvance
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  ManageBossAI:
    description: Enable idle BossModReborn AI during each duty and stop it afterwards. Disable to leave AI unchanged.
    default: true

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ManageBossAI = Config.Get("ManageBossAI")
LogPrefix    = "[Minions]"

----------------------------
--    State Management    --
----------------------------

Started          = false
StartDeadline    = 0
WaitingForEntry  = false
BossAIStarted    = false
RotationStarted  = false
PreviousSettings = {}

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout  = 90
EntryTimeout = 300
DutyTimeout  = 90 * 60
ExitTimeout  = 90
StopTimeout  = 3
StartGrace   = 2
PollDelay    = 0.25

-------------------
--    Plugins    --
-------------------

RotationStatus = "RotationSolverReborn.AutorotationActive"
DutyModeKey    = "Meta.DutyModeEnum"
UnsyncedKey    = "Meta.Unsynced"

--------------------
--    Dungeons    --
--------------------

Dungeons = {
    {
        name         = "The Grand Cosmos",
        dutyId       = 884,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 28626,
    },
    {
        name         = "Anamnesis Anyder",
        dutyId       = 898,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 30096,
    },
    {
        name         = "Paglth'an",
        dutyId       = 938,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 33693,
    },
    {
        name         = "Matoya's Relict",
        dutyId       = 933,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 32856,
    },
    {
        name         = "The Antitower",
        dutyId       = 1111,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 14099,
    },
    {
        name         = "Dohn Mheg",
        dutyId       = 821,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 26801,
    },
    {
        name         = "The Heroes' Gauntlet",
        dutyId       = 916,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        minionId     = 30872,
    },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function DutyStopped()
    return not AutoDutyIsRunning() and not AutoDutyIsNavigating() and AutoDutyIsStopped()
end

function StopDungeon()
    if Started then
        local remaining = StartDeadline - os.time()
        if not DutyStopped() or (remaining > 0 and WaitUntil(function() return not DutyStopped() end, remaining, PollDelay)) then
            AutoDutyStop()
        end
    end

    if WaitingForEntry then
        local state = DFGetQueueState()
        if not IsBetweenAreas() and not IsBoundByDuty() and (state == "Pending" or state == "Queued" or state == "Ready") then
            DFCancelQueue()

            local withdrawn = WaitUntil(function() return DFGetQueueState() == "None" or IsBetweenAreas() or IsBoundByDuty() end, StopTimeout, PollDelay)
            if not withdrawn then
                Echo(string.format("Could not confirm withdrawal from the duty queue..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm withdrawal from the duty queue..!!", LogPrefix))
            end
        end

        WaitingForEntry = false
    end

    if Started then
        Started = not WaitUntil(DutyStopped, StopTimeout, PollDelay)
    end

    if RotationStarted then
        RotationStarted = not RotationSolverChangeMode("off")
    end

    if BossAIStarted then
        BossAIStarted = not BossModRebornEnableAI(false)
    end

    if next(PreviousSettings) then
        AutoDutyRestoreSettings(PreviousSettings)
    end
end

function OnCleanup()
    StopDungeon()

    if Started then
        Echo(string.format("Could not stop AutoDuty during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Could not stop AutoDuty during cleanup..!!", LogPrefix))
    end

    if RotationStarted or BossAIStarted then
        Echo(string.format("Could not stop the combat plugins during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Could not stop the combat plugins during cleanup..!!", LogPrefix))
    end

    if next(PreviousSettings) then
        Echo(string.format("Could not restore the previous AutoDuty settings during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous AutoDuty settings during cleanup..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function PreparePlugins()
    local missingPlugin = type(WaitForPlugin) ~= "function" or type(WaitForIpc) ~= "function"
    local missingDuty   = type(IsOutsideDuty) ~= "function" or type(DFGetQueueState) ~= "function" or type(DFCancelQueue) ~= "function" or type(DFIsDutyComplete) ~= "function" or type(WaitUntil) ~= "function"
    local missingRun    = type(AutoDutyIsRunning) ~= "function" or type(AutoDutyIsNavigating) ~= "function" or type(AutoDutyIsStopped) ~= "function" or type(AutoDutyRun) ~= "function" or type(AutoDutyStop) ~= "function"
    local missingConfig = type(AutoDutyGetConfig) ~= "function" or type(AutoDutySetConfig) ~= "function" or type(AutoDutyApplySetting) ~= "function" or type(AutoDutyRestoreSettings) ~= "function"
    local missingCombat = type(RotationSolverChangeMode) ~= "function" or type(RotationSolverIsActive) ~= "function" or (ManageBossAI and (type(BossModRebornEnableAI) ~= "function" or type(BossModRebornIsAIEnabled) ~= "function"))
    if missingPlugin or missingDuty or missingRun or missingConfig or missingCombat then
        Echo(string.format("Refresh the MoLib dependency in SND before farming minions..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before farming minions..!!", LogPrefix))
        return false
    end

    if not WaitForPlugin("AutoDuty", true, LoadTimeout) or not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) then
        Echo(string.format("Check AutoDuty and RotationSolver before farming minions..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoDuty and RotationSolver before farming minions..!!", LogPrefix))
        return false
    end

    if ManageBossAI and not WaitUntil(function() return BossModRebornIsAIEnabled() ~= nil end, LoadTimeout, PollDelay) then
        Echo(string.format("Could not read the BossModReborn AI state..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the BossModReborn AI state..!!", LogPrefix))
        return false
    end

    return true
end

function CanStartDungeon()
    if IsDead() or not IsOutsideDuty() or IsAddonReady("ContentsFinderConfirm") then
        Echo(string.format("Be alive and outside any duty or queue before farming minions..!!"), LogPrefix)
        LogInfo(string.format("%s Be alive and outside any duty or queue before farming minions..!!", LogPrefix))
        return false
    end

    if not DutyStopped() then
        Echo(string.format("AutoDuty is already active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s AutoDuty is already active. Leaving it running..!!", LogPrefix))
        return false
    end

    local slots = GetInventoryFreeSlotCount()
    if not slots or slots < 1 then
        Echo(string.format("Free an inventory slot for the minion before continuing..!!"), LogPrefix)
        LogInfo(string.format("%s Free an inventory slot for the minion before continuing..!!", LogPrefix))
        return false
    end

    if RotationSolverIsActive() ~= false then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    if ManageBossAI and BossModRebornIsAIEnabled() ~= false then
        Echo(string.format("Check that BossModReborn AI is idle or disable ManageBossAI..!!"), LogPrefix)
        LogInfo(string.format("%s Check that BossModReborn AI is idle or disable ManageBossAI..!!", LogPrefix))
        return false
    end

    return true
end

function ReadMinionCount(dungeon)
    local count = GetItemCount(dungeon.minionId)
    if not count or count < 0 then
        Echo(string.format("Could not check the minion item for %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not check the minion item for %s..!!", LogPrefix, dungeon.name))
        return nil
    end

    return count
end

function PrepareDungeon(dungeon)
    if not PreparePlugins() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Player unavailable before %s..!!", LogPrefix, dungeon.name))
        return false
    end

    return true
end

function ApplySettings(dungeon)
    if not CanStartDungeon() then
        return false
    end

    if DFIsDutyComplete() == nil then
        Echo(string.format("Could not read the duty completion status..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the duty completion status..!!", LogPrefix))
        return false
    end

    local mode = AutoDutyGetConfig(DutyModeKey)
    local sync = AutoDutyGetConfig(UnsyncedKey)
    if type(mode) ~= "string" or mode == "" or type(sync) ~= "string" or (sync:lower() ~= "true" and sync:lower() ~= "false") then
        Echo(string.format("Could not read AutoDuty settings for %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not read AutoDuty settings for %s..!!", LogPrefix, dungeon.name))
        return false
    end

    local applied = AutoDutyApplySetting(PreviousSettings, UnsyncedKey, dungeon.dutyUnsynced) and AutoDutyApplySetting(PreviousSettings, DutyModeKey, dungeon.dutyMode)
    local current = AutoDutyGetConfig(UnsyncedKey)
    local duty    = AutoDutyGetConfig(DutyModeKey)
    if not applied or type(current) ~= "string" or current:lower() ~= dungeon.dutyUnsynced or type(duty) ~= "string" or duty:lower() ~= dungeon.dutyMode:lower() then
        Echo(string.format("Could not apply AutoDuty settings for %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not apply AutoDuty settings for %s..!!", LogPrefix, dungeon.name))
        return false
    end

    return true
end

----------------
--    Duty    --
----------------

function WaitForEntry(dungeon)
    local entered = WaitUntil(function() return IsBoundByDuty() and not IsBetweenAreas() and IsInZone(dungeon.dutyId) end, EntryTimeout, PollDelay)
    if not entered then
        Echo(string.format("Timed out entering %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Timed out entering %s..!!", LogPrefix, dungeon.name))
        return false
    end

    WaitingForEntry = false

    if DutyStopped() then
        Echo(string.format("Could not confirm AutoDuty entry into %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm AutoDuty entry into %s..!!", LogPrefix, dungeon.name))
        return false
    end

    return true
end

function WaitForExit(dungeon)
    local deadline  = os.time() + DutyTimeout
    local completed = false
    local exitDeadline
    while os.time() < deadline do
        local stopped = DutyStopped()
        if not IsBetweenAreas() and IsInZone(dungeon.dutyId) then
            if not completed and DFIsDutyComplete() then
                completed = true
            end

            if stopped then
                exitDeadline = exitDeadline or os.time() + ExitTimeout
                if os.time() >= exitDeadline then
                    Echo(string.format("AutoDuty stopped inside %s. Check the duty before restarting Minions..!!", dungeon.name), LogPrefix)
                    LogInfo(string.format("%s AutoDuty stopped inside %s. Check the duty before restarting Minions..!!", LogPrefix, dungeon.name))
                    return false
                end
            else
                exitDeadline = nil
            end
        elseif not IsBetweenAreas() and IsBoundByDuty() then
            Echo(string.format("Unexpected duty while farming %s..!!", dungeon.name), LogPrefix)
            LogInfo(string.format("%s Unexpected duty while farming %s..!!", LogPrefix, dungeon.name))
            return false
        elseif stopped and IsOutsideDuty() then
            Started = false
            if not completed then
                Echo(string.format("Left %s without confirming duty completion..!!", dungeon.name), LogPrefix)
                LogInfo(string.format("%s Left %s without confirming duty completion..!!", LogPrefix, dungeon.name))
                return false
            end

            return true
        end

        Wait(PollDelay)
    end

    Echo(string.format("Timed out leaving %s..!!", dungeon.name), LogPrefix)
    LogInfo(string.format("%s Timed out leaving %s..!!", LogPrefix, dungeon.name))
    return false
end

function StartCombat(dungeon)
    if RotationSolverIsActive() ~= false or (ManageBossAI and BossModRebornIsAIEnabled() ~= false) then
        Echo(string.format("Check existing combat plugins inside %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Check existing combat plugins inside %s..!!", LogPrefix, dungeon.name))
        return false
    end

    if ManageBossAI then
        BossAIStarted = true
        if not BossModRebornEnableAI(true) then
            Echo(string.format("Could not enable BossModReborn AI..!!"), LogPrefix)
            LogInfo(string.format("%s Could not enable BossModReborn AI..!!", LogPrefix))
            return false
        end
    end

    if RotationSolverIsActive() ~= false or not IsBoundByDuty() or IsBetweenAreas() or not IsInZone(dungeon.dutyId) or DutyStopped() then
        Echo(string.format("Cannot start RotationSolver safely in %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Cannot start RotationSolver safely in %s..!!", LogPrefix, dungeon.name))
        return false
    end

    RotationStarted = true
    if not RotationSolverChangeMode("auto") then
        Echo(string.format("Could not start RotationSolver..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start RotationSolver..!!", LogPrefix))
        return false
    end

    return true
end

function RunDungeon(dungeon)
    if not ApplySettings(dungeon) or not CanStartDungeon() then
        return false
    end

    StartDeadline   = os.time() + StartGrace
    Started         = true
    WaitingForEntry = true
    AutoDutyRun(dungeon.dutyId, 1, true)

    if not WaitForEntry(dungeon) or not StartCombat(dungeon) or not WaitForExit(dungeon) then
        return false
    end

    StopDungeon()

    if RotationStarted or BossAIStarted then
        Echo(string.format("Could not stop dungeon combat plugins..!!"), LogPrefix)
        LogInfo(string.format("%s Could not stop dungeon combat plugins..!!", LogPrefix))
        return false
    end

    if next(PreviousSettings) then
        Echo(string.format("Could not restore AutoDuty settings after %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not restore AutoDuty settings after %s..!!", LogPrefix, dungeon.name))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or IsDead() or not IsOutsideDuty() then
        Echo(string.format("Could not confirm player readiness after %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm player readiness after %s..!!", LogPrefix, dungeon.name))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunMinions()
    if type(GetItemCount) ~= "function" or type(GetInventoryFreeSlotCount) ~= "function" or type(WaitForPlayer) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before farming minions..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before farming minions..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before checking minions..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before checking minions..!!", LogPrefix))
        return false
    end

    for _, dungeon in ipairs(Dungeons) do
        local runs = 0
        while true do
            local count = ReadMinionCount(dungeon)
            if not count then
                return false
            end

            if count > 0 then
                break
            end

            if not PrepareDungeon(dungeon) then
                return false
            end

            count = ReadMinionCount(dungeon)
            if not count then
                return false
            end

            if count > 0 then
                break
            end

            if not RunDungeon(dungeon) then
                return false
            end

            runs = runs + 1
            LogInfo(string.format("%s Completed run %d of %s..!!", LogPrefix, runs, dungeon.name))
        end

        LogInfo(string.format("%s Minion item confirmed for %s..!!", LogPrefix, dungeon.name))
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Minions script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Minions script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunMinions())

--============================== END =============================--
