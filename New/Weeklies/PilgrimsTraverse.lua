--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.2
description: Pilgrim's Traverse - Floors 1 to 70 through DeDo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  SaveSlot:
    description: DeDo save slot used for the run. It is reset once before floor 1.
    default: 1
    min: 1
    max: 2
  TimeoutMinutes:
    description: Maximum minutes for the whole run before DeDo is stopped.
    default: 360
    min: 90
    max: 720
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

---------------
--    Run    --
---------------

Dungeon     = "PilgrimsTraverse"
StartFloor  = 1
LastFloor   = 70
ResetSave   = "AtStart"
RunMode     = "Once"
LoadTimeout = 90
PollSeconds = 5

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
        return false, string.format("Could not switch to %s: %s..!!", EnableCollection, reason)
    end

    if not WaitForDeDo(LoadTimeout) then
        return false, string.format("DeDo IPC not found, is %s using the IPC build..!!", EnableCollection)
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
        Echo("Could not restore the previous collections..!!", LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartPilgrimsTraverse()
    if not WaitForPlayer(LoadTimeout) then
        return false, "Player unavailable, skipping Pilgrim's Traverse..!!"
    end

    if DeDoIsRunning() then
        return false, "DeDo is already running. Leaving it running..!!"
    end

    if IsBoundByDuty() or IsInDutyQueue() then
        return false, "Leave the duty or queue before starting Pilgrim's Traverse..!!"
    end

    return true
end

----------------
--    Main    --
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
            return false, string.format("DeDo refused %s = %s..!!", setting[1], tostring(setting[2]))
        end
    end

    return true
end

function RunDeDo()
    local configured, reason = ConfigureDeDo()
    if not configured then
        return false, reason
    end

    if not DeDoStart() then
        return false, string.format("DeDo did not start: %s..!!", DeDoStopReason())
    end

    Started = true
    local deadline = os.time() + TimeoutMinutes * 60
    while DeDoIsRunning() do
        if os.time() >= deadline then
            return false, string.format("Timed out after %d minutes..!!", TimeoutMinutes)
        end

        Wait(PollSeconds)
    end

    Started = false
    if not DeDoCompleted() then
        return false, string.format("DeDo stopped: %s..!!", DeDoStopReason())
    end

    return true
end

function RunPilgrimsTraverse()
    local ready, reason = CanStartPilgrimsTraverse()
    if not ready then
        return false, reason
    end

    local enabled, collectionReason = EnableRunCollection()
    if not enabled then
        return false, collectionReason
    end

    ready, reason = CanStartPilgrimsTraverse()
    if not ready then
        return false, reason
    end

    if not SwitchJob(Job) then
        return false, string.format("Could not switch to %s, check the Job setting..!!", tostring(Job))
    end

    ready, reason = CanStartPilgrimsTraverse()
    if not ready then
        return false, reason
    end

    return RunDeDo()
end

function Finish(success, reason)
    if not success then
        Echo(reason, LogPrefix)
        LogInfo(string.format("%s Pilgrim's Traverse script failed: %s", LogPrefix, reason))
        return
    end

    Echo("Pilgrim's Traverse script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Pilgrim's Traverse script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting Pilgrim's Traverse floors %d-%d.", LogPrefix, StartFloor, LastFloor))
Finish(RunPilgrimsTraverse())

--============================== END =============================--
