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

-------------------
--    Timings    --
-------------------

LoadTimeout = 90
PollSeconds = 5

---------------
--    Run    --
---------------

Dungeon    = "PilgrimsTraverse"
StartFloor = 1
LastFloor  = 70
ResetSave  = "AtStart"
RunMode    = "Once"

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

    Echo(string.format("Pilgrim's Traverse script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Pilgrim's Traverse script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunPilgrimsTraverse())

--============================== END =============================--
