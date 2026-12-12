--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.0
description: PvPo - Casual Crystalline Conflict matches for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Matches:
    description: Number of Casual Crystalline Conflict matches to play.
    default: 10
    min: 1
  TimeoutMinutes:
    description: Maximum minutes without progress before asking PvPo to stop between matches.
    default: 30
    min: 1
  EnableCollection:
    description: Collection holding PvPo, RotationSolver, BossModReborn and vnavmesh, enabled for the run.
    default: "PvP"
  Job:
    description: Job to switch to before the run, by gearset or job name as shown in the game. Leave empty to stay on the current job.
    default: "Machinist"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

Matches          = Config.Get("Matches")
TimeoutMinutes   = Config.Get("TimeoutMinutes")
EnableCollection = Config.Get("EnableCollection")
Job              = Config.Get("Job")
LogPrefix        = "[PvPo]"

----------------------------
--    State Management    --
----------------------------

Started  = false
RunJobId = nil

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

LoadTimeout = 90
IpcTimeout  = 30
PollSeconds = 3

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(EnableCollection, {
        unload  = "BossMod",
        waitFor = { "PvPo", "RotationSolver", "BossModReborn", "vnavmesh" },
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    if not WaitForPvPo(IpcTimeout) then
        LogInfo(string.format("%s PvPo TryTimeout IPC not found, check the PvPo build in %s..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    -- Older builds lack IsRunning, so still request a stop if the IPC is unavailable.
    if Started and PvPoIsRunning() ~= false then
        PvPoStopMatches()
    end

    EndCollection()
end

----------------
--    Main    --
----------------

function CanSwitchJob()
    if IsBoundByDuty() or (IsInDutyQueue() and Job and Job ~= "" and not IsOnJob(Job)) then
        LogInfo(string.format("%s Leave the duty or queue before switching jobs..!!", LogPrefix))
        return false
    end

    return true
end

function RunPvPo()
    if GetClassJobId() ~= RunJobId or not PvPoStartMatches(Matches) then
        LogInfo(string.format("%s Could not start PvPo, check your job, queue and whether PvPo is already running..!!", LogPrefix))
        return false
    end

    Started = true
    local previous     = Matches
    local lastProgress = os.time()

    while true do
        Wait(PollSeconds)
        local remaining = PvPoRunRemaining()
        if not remaining or remaining < 0 then
            LogInfo(string.format("%s PvPo stopped before the weekly finished..!!", LogPrefix))
            return false
        end

        if remaining < previous then
            LogInfo(string.format("%s %d/%d matches completed.", LogPrefix, Matches - remaining, Matches))
            previous     = remaining
            lastProgress = os.time()
        end

        if remaining == 0 then
            Started = false
            if not WaitForPlayer(LoadTimeout) then
                LogInfo(string.format("%s Matches complete, but the player is still unavailable..!!", LogPrefix))
                return false
            end
            return true
        end

        -- PvPo also checks for a recent Commence before the zoning flags appear.
        if os.time() - lastProgress >= TimeoutMinutes * 60 and not IsBoundByDuty() and not IsBetweenAreas() and PvPoTryTimeout(remaining) then
            Started = false
            LogInfo(string.format("%s No progress for %d minutes at %d/%d. Stopped PvPo..!!", LogPrefix, TimeoutMinutes, Matches - remaining, Matches))
            return false
        end
    end
end

function Finish(success)
    if not success then
        LogInfo(string.format("%s PvPo script failed..!!", LogPrefix))
        return
    end

    Echo("PvPo script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s PvPo script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting %d Casual Crystalline Conflict matches.", LogPrefix, Matches))

if not WaitForPlayer(LoadTimeout) then
    LogInfo(string.format("%s Player unavailable, skipping PvPo..!!", LogPrefix))
    Finish(false)
    return
end

if not CanSwitchJob() or not EnableRunCollection() then
    Finish(false)
    return
end

-- Duty or queue status can change while the collection loads.
if not CanSwitchJob() then
    Finish(false)
    return
end

if not SwitchJob(Job) then
    LogInfo(string.format("%s Could not switch to %s, check the Job setting..!!", LogPrefix, tostring(Job)))
    Finish(false)
    return
end

RunJobId = GetClassJobId()
if not RunJobId then
    Finish(false)
    return
end

Finish(RunPvPo())

--============================== END =============================--
