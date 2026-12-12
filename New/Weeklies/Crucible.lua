--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.2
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
LoadTimeout   = 90
PollSeconds   = 5

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(EnableCollection, {
        unload  = "BossMod",
        waitFor = { "RotationSolver", "BossModReborn" },
        timeout = LoadTimeout,
    })

    if not success then
        return false, string.format("Could not switch to %s: %s..!!", EnableCollection, reason)
    end

    if not WaitForCaZo(LoadTimeout) then
        return false, string.format("CaZo IPC not found, is %s using the IPC build..!!", EnableCollection)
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
        Echo("Could not restore the previous collections..!!", LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartCrucible()
    if CaZoIsRunning() then
        return false, "CaZo is already running. Leaving it running..!!"
    end

    if IsBoundByDuty() or IsInDutyQueue() then
        return false, "Leave the duty or queue before starting Crucible..!!"
    end

    return true
end

function GoToCentralShroud()
    if not IsInZone(CentralShroud) then
        Teleport(Aetheryte)
    end

    if not IsInZone(CentralShroud) then
        return false, string.format("Could not teleport to %s..!!", Aetheryte)
    end

    return true
end

----------------
--    Main    --
----------------

function ConfigureCaZo()
    local settings = {
        { "Runs",     Runs     },
        { "Team",     Team     },
        { "Rotation", Rotation },
        { "DodgeAi",  DodgeAi  },
    }

    if Difficulty ~= "Leave as it is" then
        table.insert(settings, 3, { "CrucibleMode", (Difficulty:gsub(" ", "")) })
    end

    for _, setting in ipairs(settings) do
        if not CaZoConfig(setting[1], setting[2]) then
            return false, string.format("CaZo refused %s = %s..!!", setting[1], tostring(setting[2]))
        end
    end

    return true
end

function PlayBoard(board)
    local name = CaZoBoardName(board)

    local startTime = os.time()
    while not (IsInZone(CentralShroud) and IsPlayerAvailable()) do
        if (os.time() - startTime) >= LoadTimeout then
            return false, string.format("Not back in Central Shroud before board %d..!!", board)
        end

        Wait(1)
    end

    local ready, reason = CanStartCrucible()
    if not ready then
        return false, reason
    end

    if not CaZoConfig("Board", board) then
        return false, string.format("CaZo refused board %d (%s)..!!", board, name)
    end

    LogInfo(string.format("%s Starting board %d: %s.", LogPrefix, board, name))
    if not CaZoStart() then
        return false, string.format("CaZo did not start board %d: %s..!!", board, CaZoStatus())
    end

    Started = true
    local deadline = os.time() + TimeoutMinutes * 60
    while CaZoIsRunning() do
        if os.time() >= deadline then
            return false, string.format("Board %d timed out after %d minutes..!!", board, TimeoutMinutes)
        end

        Wait(PollSeconds)
    end

    Started = false
    if not CaZoCompleted() then
        return false, string.format("Board %d did not complete: %s..!!", board, CaZoStatus())
    end

    LogInfo(string.format("%s Board %d completed: %s.", LogPrefix, board, name))
    return true
end

function PlayBoards()
    local boardCount = CaZoBoardCount()
    if boardCount < LastBoard then
        return false, string.format("CaZo knows %d boards, %d needed..!!", boardCount, LastBoard)
    end

    local configured, reason = ConfigureCaZo()
    if not configured then
        return false, reason
    end

    for board = FirstBoard, LastBoard do
        local success, boardReason = PlayBoard(board)
        if not success then
            return false, boardReason
        end
    end

    return true
end

function RunCrucible()
    if not WaitForPlayer(LoadTimeout) then
        return false, "Player unavailable, skipping Crucible..!!"
    end

    local ready, reason = CanStartCrucible()
    if not ready then
        return false, reason
    end

    local enabled, collectionReason = EnableRunCollection()
    if not enabled then
        return false, collectionReason
    end

    ready, reason = CanStartCrucible()
    if not ready then
        return false, reason
    end

    if not SwitchJob(Job) then
        return false, string.format("Could not switch to %s, check the Job setting..!!", tostring(Job))
    end

    ready, reason = CanStartCrucible()
    if not ready then
        return false, reason
    end

    local arrived, travelReason = GoToCentralShroud()
    if not arrived then
        return false, travelReason
    end

    ready, reason = CanStartCrucible()
    if not ready then
        return false, reason
    end

    return PlayBoards()
end

function Finish(success, reason)
    if not success then
        Echo(reason, LogPrefix)
        LogInfo(string.format("%s Crucible script failed: %s", LogPrefix, reason))
        return
    end

    Echo("Crucible script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Crucible script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting Crucible boards %d-%d.", LogPrefix, FirstBoard, LastBoard))
Finish(RunCrucible())

--============================== END =============================--
