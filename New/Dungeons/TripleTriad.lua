--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Dungeon Farm for TT Cards - A barebones script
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
    description: Turn BossMod AI on for each dungeon and off afterwards. Disable this if you already run BossMod AI.
    default: true

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ManageBossAI = Config.Get("ManageBossAI")
LogPrefix    = "[TripleTriad]"

----------------------------
--    State Management    --
----------------------------

Started         = false
WaitingForEntry = false
BossAIStarted   = false
RotationStarted = false
PreviousMode    = nil
PreviousSync    = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout  = 90
EntryTimeout = 300
DutyTimeout  = 90 * 60
ExitTimeout  = 90
StopTimeout  = 3
PollSeconds  = 1

-------------------
--    Plugins    --
-------------------

RotationStatus = "RotationSolverReborn.AutorotationActive"
BossNavigation = "BossMod.AI.IsNavigating"

--------------------
--    Dungeons    --
--------------------

Dungeons = {
    {
        Name         = "Pharos Sirius (Hard)",
        dutyId       = 510,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 13369,
    },
    {
        Name         = "The Drowned City Of Skalla",
        dutyId       = 1172,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 21184,
    },
    {
        Name         = "The Ghimlyt Dark",
        dutyId       = 1174,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 24872,
    },
    {
        Name         = "The Burn",
        dutyId       = 1173,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23910,
    },
    {
        Name         = "Saint Mocianne's Arboretum (Hard)",
        dutyId       = 788,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23909,
    },
    {
        Name         = "Baelsar's Wall",
        dutyId       = 1114,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 17683,
    },
    {
        Name         = "The Fractal Continuum (Hard)",
        dutyId       = 743,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 22381,
    },
    {
        Name         = "The Swallow's Compass",
        dutyId       = 768,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23047,
    },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopDungeon()
    if Started then
        if AutoDutyIsRunning() or AutoDutyIsNavigating() then
            AutoDutyStop()
        end
        Started = false
    end

    if WaitingForEntry then
        DFCancelQueue()
        WaitingForEntry = false
    end

    if RotationStarted then
        Execute("/rotation off")
        RotationStarted = false
    end

    if BossAIStarted then
        Execute("/bmrai off")
        BossAIStarted = false
    end

    if PreviousMode then
        AutoDutySetConfig("Meta.DutyModeEnum", PreviousMode)
        PreviousMode = nil
    end

    if PreviousSync then
        AutoDutySetConfig("Meta.Unsynced", PreviousSync)
        PreviousSync = nil
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopDungeon()
end

-------------------
--    Prepare    --
-------------------

function PreparePlugins()
    if not AutoDutyGetConfig or not AutoDutySetConfig or not AutoDutyIsNavigating then
        Echo(string.format("Refresh the MoLib dependency in SND before farming cards..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before farming cards..!!", LogPrefix))
        return false
    end

    if not WaitForPlugin("AutoDuty", true, LoadTimeout) or not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) or (ManageBossAI and not WaitForIpc(BossNavigation, { "bool" }, LoadTimeout)) then
        Echo(string.format("Check AutoDuty, RotationSolver and BossModReborn before farming cards..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoDuty, RotationSolver and BossModReborn before farming cards..!!", LogPrefix))
        return false
    end

    return true
end

function IsOutsideDuty()
    return not IsBetweenAreas() and not IsBoundByDuty() and not IsInDutyQueue() and DFGetQueueState() == "None"
end

function CanStartDungeon()
    if IsDead() or not IsOutsideDuty() then
        Echo(string.format("Be alive and outside any duty or queue before farming cards..!!"), LogPrefix)
        LogInfo(string.format("%s Be alive and outside any duty or queue before farming cards..!!", LogPrefix))
        return false
    end

    if AutoDutyIsRunning() or AutoDutyIsNavigating() then
        Echo(string.format("AutoDuty is already active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s AutoDuty is already active. Leaving it running..!!", LogPrefix))
        return false
    end

    if GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Free an inventory slot for the card before continuing..!!"), LogPrefix)
        LogInfo(string.format("%s Free an inventory slot for the card before continuing..!!", LogPrefix))
        return false
    end

    if CallIpc(RotationStatus, { "bool" }) ~= false then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    if ManageBossAI and CallIpc(BossNavigation, { "bool" }) ~= false then
        Echo(string.format("Check that BossMod AI is idle or disable ManageBossAI..!!"), LogPrefix)
        LogInfo(string.format("%s Check that BossMod AI is idle or disable ManageBossAI..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareDungeon(dungeon)
    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Player unavailable before %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    if not CanStartDungeon() then
        return false
    end

    local mode = AutoDutyGetConfig("Meta.DutyModeEnum")
    local sync = AutoDutyGetConfig("Meta.Unsynced")
    if not mode or mode == "" or not sync or (sync:lower() ~= "true" and sync:lower() ~= "false") then
        Echo(string.format("Could not read AutoDuty settings for %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Could not read AutoDuty settings for %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    if sync:lower() ~= dungeon.dutyUnsynced then
        PreviousSync = sync
        AutoDutySetConfig("Meta.Unsynced", dungeon.dutyUnsynced)
    end

    if mode ~= dungeon.dutyMode then
        PreviousMode = mode
        AutoDutySetConfig("Meta.DutyModeEnum", dungeon.dutyMode)
    end

    local appliedSync = AutoDutyGetConfig("Meta.Unsynced")
    if not appliedSync or appliedSync:lower() ~= dungeon.dutyUnsynced or AutoDutyGetConfig("Meta.DutyModeEnum") ~= dungeon.dutyMode then
        Echo(string.format("Could not apply AutoDuty settings for %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Could not apply AutoDuty settings for %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    return true
end

----------------
--    Duty    --
----------------

function WaitForEntry(dungeon)
    local deadline = os.time() + EntryTimeout
    repeat
        if IsBoundByDuty() and not IsBetweenAreas() and IsInZone(dungeon.dutyId) then
            WaitingForEntry = false
            return true
        end
        Wait(PollSeconds)
    until os.time() >= deadline

    Echo(string.format("Timed out entering %s..!!", dungeon.Name), LogPrefix)
    LogInfo(string.format("%s Timed out entering %s..!!", LogPrefix, dungeon.Name))
    return false
end

function WaitForExit(dungeon)
    local deadline = os.time() + DutyTimeout
    local exitDeadline
    repeat
        local active = AutoDutyIsRunning() or AutoDutyIsNavigating()
        if not active and IsOutsideDuty() and not IsInZone(dungeon.dutyId) then
            Started = false
            return true
        end

        if not active and not IsBetweenAreas() and IsInZone(dungeon.dutyId) and AutoDutyIsStopped() then
            exitDeadline = exitDeadline or os.time() + ExitTimeout
            if os.time() >= exitDeadline then
                Echo(string.format("AutoDuty stopped inside %s. Check the duty before restarting Triple Triad..!!", dungeon.Name), LogPrefix)
                LogInfo(string.format("%s AutoDuty stopped inside %s. Check the duty before restarting Triple Triad..!!", LogPrefix, dungeon.Name))
                return false
            end
        else
            exitDeadline = nil
        end

        Wait(PollSeconds)
    until os.time() >= deadline

    Echo(string.format("Timed out leaving %s..!!", dungeon.Name), LogPrefix)
    LogInfo(string.format("%s Timed out leaving %s..!!", LogPrefix, dungeon.Name))
    return false
end

function StopAfterExit()
    local rotation = RotationStarted
    local bossAI   = BossAIStarted
    local deadline = os.time() + StopTimeout
    StopDungeon()

    while rotation or bossAI do
        rotation = rotation and CallIpc(RotationStatus, { "bool" }) ~= false
        bossAI   = bossAI and CallIpc(BossNavigation, { "bool" }) ~= false
        if os.time() >= deadline then
            break
        end
        if rotation or bossAI then
            Wait(PollSeconds)
        end
    end
end

function RunDungeon(dungeon)
    if not PrepareDungeon(dungeon) then
        return false
    end

    Started         = true
    WaitingForEntry = true
    AutoDutyRun(dungeon.dutyId, 1, true)

    if not WaitForEntry(dungeon) then
        return false
    end

    local rotation   = CallIpc(RotationStatus, { "bool" })
    local navigating = ManageBossAI and CallIpc(BossNavigation, { "bool" })
    if rotation == nil or navigating == nil then
        Echo(string.format("Could not check combat plugins inside %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Could not check combat plugins inside %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    if ManageBossAI and not navigating then
        BossAIStarted = true
        Execute("/bmrai on")
    end

    if not rotation then
        RotationStarted = true
        Execute("/rotation auto")
    end

    if not WaitForExit(dungeon) then
        return false
    end

    StopAfterExit()
    if not WaitForPlayer(LoadTimeout) or IsDead() or not IsOutsideDuty() then
        Echo(string.format("Could not confirm player readiness after %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Could not confirm player readiness after %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunTripleTriad()
    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before checking cards..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before checking cards..!!", LogPrefix))
        return false
    end

    for _, dungeon in ipairs(Dungeons) do
        local runs = 0
        while GetItemCount(dungeon.cardId) < 1 do
            if not PreparePlugins() then
                return false
            end

            if not RunDungeon(dungeon) then
                return false
            end

            runs = runs + 1
            LogInfo(string.format("%s Completed run %d of %s..!!", LogPrefix, runs, dungeon.Name))
        end
        LogInfo(string.format("%s Card confirmed for %s..!!", LogPrefix, dungeon.Name))
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Triple Triad script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Triple Triad script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunTripleTriad())

--============================== END =============================--
