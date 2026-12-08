--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.1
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
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    if not WaitForDeDo(LoadTimeout) then
        LogInfo(string.format("%s DeDo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    if DeDoIsRunning() then
        DeDoStop()
    end

    EndCollection()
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
        LogInfo(string.format("%s DeDo did not start: %s..!!", LogPrefix, DeDoStopReason()))
        return false
    end

    local elapsed = 0
    while DeDoIsRunning() do
        if elapsed >= TimeoutMinutes * 60 then
            LogInfo(string.format("%s Timed out after %d minutes..!!", LogPrefix, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
        elapsed = elapsed + PollSeconds
    end

    if not DeDoCompleted() then
        LogInfo(string.format("%s DeDo stopped: %s..!!", LogPrefix, DeDoStopReason()))
        return false
    end

    return true
end

function Finish(success)
    if not success then
        LogInfo(string.format("%s Pilgrim's Traverse script failed..!!", LogPrefix))
        return
    end

    Echo("Pilgrim's Traverse script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Pilgrim's Traverse script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting Pilgrim's Traverse floors %d-%d.", LogPrefix, StartFloor, LastFloor))

if not EnableRunCollection() then
    Finish(false)
    return
end

if not SwitchJob(Job) then
    LogInfo(string.format("%s Could not switch to %s, check the Job setting..!!", LogPrefix, tostring(Job)))
    Finish(false)
    return
end

WaitForPlayer()
Finish(RunDeDo())

--============================== END =============================--
