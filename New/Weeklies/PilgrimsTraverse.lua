--[=====[
[[SND Metadata]]
author: Mo
version: 1.4.0
description: Pilgrim's Traverse - Floors 1 to 70 through DeDo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  SaveSlot:
    description: DeDo save slot used for the run. It is reset before floor 1. After a KO, or when the 60 minutes of a set of floors run out, DeDo resets it and retries from the nearest open start floor.
    default: 1
    min: 1
    max: 2
  TimeoutMinutes:
    description: Maximum minutes for the whole run. Past it, DeDo is stopped and the character leaves the dungeon.
    default: 720
    min: 90
    max: 1440
  EnableCollection:
    description: Collection holding DeDo and BossMod, enabled for the run.
    default: "DeepDungeon"
  Job:
    description: Job to switch to before the run, by gearset or job name as shown in the game. Leave empty to stay on the current job.
    default: "Warrior"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

SaveSlot         = Config.Get("SaveSlot")
TimeoutMinutes   = Config.Get("TimeoutMinutes")
EnableCollection = Config.Get("EnableCollection")
Job              = Config.Get("Job")
LogPrefix        = "[PilgrimsTraverse]"

----------------------------
--    State Management    --
----------------------------

Started = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout   = 90
LeaveTimeout  = 300
MoveTimeout   = 60
PollSeconds   = 5
OutsideChecks = 4

---------------
--    Run    --
---------------

Dungeon    = "PilgrimsTraverse"
StartFloor = 1
LastFloor  = 70
ResetSave  = "AtStart"
RunMode    = "Once"

----------------
--    Hall    --
----------------

HallZone       = 1280
HallExit       = "exit"
HallExitPrompt = "Exit Pilgrim"
HallNextPrompt = "Proceed to the next traverse stone"
EntryWindows   = { "DeepDungeonSaveData", "DeepDungeonMenu" }

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(EnableCollection, {
        unload  = "BossModReborn",
        waitFor = { "BossMod" },
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    if not WaitForDeDo(LoadTimeout) then
        Echo(string.format("DeDo IPC not found, is %s using the IPC build..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s DeDo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    if Started then
        Started = false
        if DeDoIsRunning() then
            DeDoStop()
        end
    end

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartPilgrimsTraverse()
    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable, skipping Pilgrim's Traverse..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable, skipping Pilgrim's Traverse..!!", LogPrefix))
        return false
    end

    if DeDoIsRunning() then
        Echo(string.format("DeDo is already running. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s DeDo is already running. Leaving it running..!!", LogPrefix))
        return false
    end

    if IsBoundByDuty() or IsInDutyQueue() then
        Echo(string.format("Leave the duty or queue before starting Pilgrim's Traverse..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before starting Pilgrim's Traverse..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    DeDo    --
----------------

function ConfigureDeDo()
    local settings = {
        { "Dungeon",                 Dungeon    },
        { Dungeon .. ".Save",        SaveSlot   },
        { Dungeon .. ".StartFloor",  StartFloor },
        { Dungeon .. ".LastFloor",   LastFloor  },
        { Dungeon .. ".ResetSave",   ResetSave  },
        { Dungeon .. ".RunMode",     RunMode    },
    }

    for _, setting in ipairs(settings) do
        if not DeDoConfig(setting[1], setting[2]) then
            Echo(string.format("DeDo refused %s = %s..!!", setting[1], tostring(setting[2])), LogPrefix)
            LogInfo(string.format("%s DeDo refused %s = %s..!!", LogPrefix, setting[1], tostring(setting[2])))
            return false
        end
    end

    return true
end

function CloseEntryWindows()
    for _, window in ipairs(EntryWindows) do
        if IsAddonReady(window) then
            Execute(string.format("/callback %s true -1", window))
            return true
        end
    end

    return false
end

function LeaveHall(deadline)
    if IsAddonReady("SelectYesno") then
        local prompt = GetNodeText("SelectYesno", 1, 2)
        if prompt:find(HallExitPrompt, 1, true) then
            Execute("/callback SelectYesno true 0")
        elseif prompt:find(HallNextPrompt, 1, true) then
            Execute("/callback SelectYesno true 1")
        end
        return
    end

    if CloseEntryWindows() or not IsPlayerAvailable() then
        return
    end

    local exit = FindNearestObjectByName(HallExit)
    if not exit then
        return
    end

    local name     = exit.Name.TextValue
    local position = exit.Position
    if MoveTo(position.X, position.Y, position.Z, 1, false, math.min(MoveTimeout, deadline - os.time())) then
        Interact(name, 5)
    end
end

function StopAndLeave()
    if DeDoIsRunning() and not DeDoStop() and DeDoIsRunning() then
        Echo(string.format("Could not stop DeDo..!!"), LogPrefix)
        LogInfo(string.format("%s Could not stop DeDo..!!", LogPrefix))
        return false
    end

    Started = false

    -- An entry already accepted can still load in, so outside has to hold for several checks
    local deadline = os.time() + LeaveTimeout
    local outside  = 0
    while os.time() < deadline do
        if IsInZone(HallZone) then
            outside = 0
            LeaveHall(deadline)
        elseif IsBoundByDuty() then
            outside = 0
            if not IsInCombat() and not IsBetweenAreas() then
                LeaveInstance()
            end
        elseif IsOutsideDuty() and IsPlayerAvailable() then
            outside = outside + 1
            if outside >= OutsideChecks then
                return true
            end
        else
            outside = 0
            CloseEntryWindows()
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not leave the dungeon..!!"), LogPrefix)
    LogInfo(string.format("%s Could not leave the dungeon..!!", LogPrefix))
    return false
end

function RunDeDo()
    if not ConfigureDeDo() then
        return false
    end

    if not DeDoStart() then
        local stopReason = DeDoStopReason()
        Echo(string.format("DeDo did not start: %s..!!", stopReason), LogPrefix)
        LogInfo(string.format("%s DeDo did not start: %s..!!", LogPrefix, stopReason))
        return false
    end

    Started = true
    local deadline = os.time() + TimeoutMinutes * 60
    while DeDoIsRunning() do
        if os.time() >= deadline then
            Echo(string.format("Timed out after %d minutes..!!", TimeoutMinutes), LogPrefix)
            LogInfo(string.format("%s Timed out after %d minutes..!!", LogPrefix, TimeoutMinutes))
            StopAndLeave()
            return false
        end

        Wait(PollSeconds)
    end

    Started = false
    if not DeDoCompleted() then
        local stopReason = DeDoStopReason()
        Echo(string.format("DeDo stopped: %s..!!", stopReason), LogPrefix)
        LogInfo(string.format("%s DeDo stopped: %s..!!", LogPrefix, stopReason))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunPilgrimsTraverse()
    LogInfo(string.format("%s Starting Pilgrim's Traverse floors %d-%d..!!", LogPrefix, StartFloor, LastFloor))

    if not CanStartPilgrimsTraverse() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not CanStartPilgrimsTraverse() then
        return false
    end

    if not SwitchJob(Job) then
        Echo(string.format("Could not switch to %s, check the Job setting..!!", tostring(Job)), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s, check the Job setting..!!", LogPrefix, tostring(Job)))
        return false
    end

    if not CanStartPilgrimsTraverse() then
        return false
    end

    return RunDeDo()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("PilgrimsTraverse script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s PilgrimsTraverse script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunPilgrimsTraverse())

--============================== END =============================--
