--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.4
description: Crucible - Boards 1 to 5 through CaZo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Team:
    description: Team CaZo fields on each board.
    default: "Farming"
    is_choice: true
    choices:
      - "Farming"
      - "Leveling"
      - "Keep"
  Difficulty:
    description: Crucible mode to play.
    default: "Standard"
    is_choice: true
    choices:
      - "Standard"
      - "First Degree"
      - "Second Degree"
      - "Third Degree"
      - "Leave as it is"
  TimeoutMinutes:
    description: Maximum minutes for one board before CaZo is stopped.
    default: 30
    min: 10
    max: 120
  EnableCollection:
    description: Collection holding CaZo, RotationSolver and BossModReborn, enabled for the run.
    default: "Crucible"
  Job:
    description: Job to switch to before the run, by gearset or job name as shown in the game. Leave empty to stay on the current job.
    default: "Beastmaster"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

Team             = Config.Get("Team")
Difficulty       = Config.Get("Difficulty")
TimeoutMinutes   = Config.Get("TimeoutMinutes")
EnableCollection = Config.Get("EnableCollection")
Job              = Config.Get("Job")
LogPrefix        = "[Crucible]"

----------------------------
--    State Management    --
----------------------------

Started = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout       = 90
PollSeconds       = 5
ReturnPollSeconds = 1

---------------
--    Run    --
---------------

FirstBoard    = 1
LastBoard     = 5
Runs          = 1
Rotation      = "RotationSolverReborn"
DodgeAi       = "BossModReborn"
CentralShroud = 148
Aetheryte     = "Bentbranch Meadows"

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(EnableCollection, {
        unload  = "BossMod",
        waitFor = { "RotationSolver", "BossModReborn", "Lifestream" },
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    if not WaitForCaZo(LoadTimeout) then
        Echo(string.format("CaZo IPC not found, is %s using the IPC build..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s CaZo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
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
        if CaZoIsRunning() then
            CaZoStop()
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

function CanStartCrucible()
    if CaZoIsRunning() then
        Echo(string.format("CaZo is already running. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s CaZo is already running. Leaving it running..!!", LogPrefix))
        return false
    end

    if IsBoundByDuty() or IsInDutyQueue() then
        Echo(string.format("Leave the duty or queue before starting Crucible..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before starting Crucible..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function GoToCentralShroud()
    if not TravelWithRetry(Aetheryte, CentralShroud, LogPrefix, { attempts = 3, readyTimeout = LoadTimeout }) then
        Echo(string.format("Could not reach %s..!!", Aetheryte), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, Aetheryte))
        return false
    end

    return true
end

------------------
--    Boards    --
------------------

function ConfigureCaZo()
    local mode     = (Difficulty == "Leave as it is") and "LeaveAsItIs" or (Difficulty:gsub(" ", ""))
    local settings = {
        { "Runs",         Runs     },
        { "Team",         Team     },
        { "CrucibleMode", mode     },
        { "Rotation",     Rotation },
        { "DodgeAi",      DodgeAi  },
    }

    for _, setting in ipairs(settings) do
        if not CaZoConfig(setting[1], setting[2]) then
            Echo(string.format("CaZo refused %s = %s..!!", setting[1], tostring(setting[2])), LogPrefix)
            LogInfo(string.format("%s CaZo refused %s = %s..!!", LogPrefix, setting[1], tostring(setting[2])))
            return false
        end
    end

    return true
end

function PlayBoard(board)
    local name = CaZoBoardName(board)

    local startTime = os.time()
    while not (IsInZone(CentralShroud) and IsPlayerAvailable()) do
        if (os.time() - startTime) >= LoadTimeout then
            Echo(string.format("Not back in Central Shroud before board %d..!!", board), LogPrefix)
            LogInfo(string.format("%s Not back in Central Shroud before board %d..!!", LogPrefix, board))
            return false
        end

        Wait(ReturnPollSeconds)
    end

    if not CanStartCrucible() then
        return false
    end

    if not CaZoConfig("Board", board) then
        Echo(string.format("CaZo refused board %d (%s)..!!", board, name), LogPrefix)
        LogInfo(string.format("%s CaZo refused board %d (%s)..!!", LogPrefix, board, name))
        return false
    end

    LogInfo(string.format("%s Starting board %d: %s..!!", LogPrefix, board, name))
    if not CaZoStart() then
        local status = CaZoStatus()
        Echo(string.format("CaZo did not start board %d: %s..!!", board, status), LogPrefix)
        LogInfo(string.format("%s CaZo did not start board %d: %s..!!", LogPrefix, board, status))
        return false
    end

    Started = true
    local deadline = os.time() + TimeoutMinutes * 60
    while CaZoIsRunning() do
        if os.time() >= deadline then
            Echo(string.format("Board %d timed out after %d minutes..!!", board, TimeoutMinutes), LogPrefix)
            LogInfo(string.format("%s Board %d timed out after %d minutes..!!", LogPrefix, board, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
    end

    Started = false
    if not CaZoCompleted() then
        local status = CaZoStatus()
        Echo(string.format("Board %d did not complete: %s..!!", board, status), LogPrefix)
        LogInfo(string.format("%s Board %d did not complete: %s..!!", LogPrefix, board, status))
        return false
    end

    LogInfo(string.format("%s Board %d completed: %s..!!", LogPrefix, board, name))
    return true
end

function PlayBoards()
    local boardCount = CaZoBoardCount()
    if boardCount < LastBoard then
        Echo(string.format("CaZo knows %d boards, %d needed..!!", boardCount, LastBoard), LogPrefix)
        LogInfo(string.format("%s CaZo knows %d boards, %d needed..!!", LogPrefix, boardCount, LastBoard))
        return false
    end

    if not ConfigureCaZo() then
        return false
    end

    for board = FirstBoard, LastBoard do
        if not PlayBoard(board) then
            return false
        end
    end

    return true
end

----------------
--    Main    --
----------------

function RunCrucible()
    if not TravelWithRetry then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Starting Crucible boards %d-%d..!!", LogPrefix, FirstBoard, LastBoard))

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable, skipping Crucible..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable, skipping Crucible..!!", LogPrefix))
        return false
    end

    if not CanStartCrucible() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not CanStartCrucible() then
        return false
    end

    if not SwitchJob(Job) then
        Echo(string.format("Could not switch to %s, check the Job setting..!!", tostring(Job)), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s, check the Job setting..!!", LogPrefix, tostring(Job)))
        return false
    end

    if not CanStartCrucible() then
        return false
    end

    if not GoToCentralShroud() then
        return false
    end

    if not CanStartCrucible() then
        return false
    end

    return PlayBoards()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Crucible script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Crucible script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunCrucible())

--============================== END =============================--
