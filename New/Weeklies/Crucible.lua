--[=====[
[[SND Metadata]]
author: Mo
version: 1.0.0
description: Crucible - Boards 1 to 5 through CaZo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Team:
    description: Team CaZo fields on each board.
    is_choice: true
    choices:
      - "Farming"
      - "Leveling"
      - "Keep"
  Difficulty:
    description: Crucible mode to play.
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
LogPrefix        = "[Crucible]"

--=========================== CONSTANTS ==========================--

---------------
--    Run    --
---------------

FirstBoard     = 1
LastBoard      = 5
BoardsPerRun   = 1
Rotation       = 1 -- RotationPlugin.RotationSolverReborn
Ai             = 1 -- DodgeAi.BossModReborn
BeastmasterJob = 43
CentralShroud  = 148
Aetheryte      = "Bentbranch Meadows"
LoadTimeout    = 90
PollSeconds    = 5

-------------------
--    Choices    --
-------------------

TeamIDs = {
    Keep     = 0,
    Leveling = 1,
    Farming  = 2,
}

DifficultyIDs = {
    ["Leave as it is"] = -1,
    ["Standard"]       =  0,
    ["First Degree"]   =  1,
    ["Second Degree"]  =  2,
    ["Third Degree"]   =  3,
}

---------------
--    IPC    --
---------------

CaZoGates = {
    ConfigureRun     = { "int", "int", "int", "int", "int", "int", "bool" },
    StartRun         = { "int", "bool" },
    StopRun          = { "bool" },
    IsRunning        = { "bool" },
    BoardCount       = { "int" },
    BoardName        = { "int", "string" },
    Status           = { "string" },
    LastRunCompleted = { "bool" },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Helpers    --
-------------------

function CaZo(gate, ...)
    return CallIpc("CaZo." .. gate, CaZoGates[gate], ...)
end

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    Execute(string.format("/xlenablecollection %s", EnableCollection))

    if not WaitForIpc("CaZo.IsRunning", CaZoGates.IsRunning, LoadTimeout) then
        LogInfo(string.format("%s CaZo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

function DisableRunCollection()
    Execute(string.format("/xldisablecollection %s", EnableCollection))
end

-------------------
--    Prepare    --
-------------------

function SwitchToBeastmaster()
    if not GetClassJobId(BeastmasterJob) then
        LogInfo(string.format("%s Switching to Beastmaster.", LogPrefix))
        Execute("/gs change Beastmaster")
        Wait(1)
    end
end

function GoToCentralShroud()
    if not IsInZone(CentralShroud) then
        Teleport(Aetheryte)
    end

    if not IsInZone(CentralShroud) then
        LogInfo(string.format("%s Could not teleport to %s..!!", LogPrefix, Aetheryte))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function PlayBoard(board, teamId, difficultyId)
    local name = tostring(CaZo("BoardName", board))

    local startTime = os.time()
    while not (IsInZone(CentralShroud) and IsPlayerAvailable()) do
        if (os.time() - startTime) >= LoadTimeout then
            LogInfo(string.format("%s Not back in Central Shroud before board %d..!!", LogPrefix, board))
            return false
        end

        Wait(1)
    end

    if CaZo("ConfigureRun", board, BoardsPerRun, teamId, difficultyId, Rotation, Ai) ~= true then
        LogInfo(string.format("%s CaZo rejected the settings for board %d (%s)..!!", LogPrefix, board, name))
        return false
    end

    LogInfo(string.format("%s Starting board %d: %s.", LogPrefix, board, name))
    if CaZo("StartRun", BoardsPerRun) ~= true then
        LogInfo(string.format("%s CaZo did not start board %d: %s..!!", LogPrefix, board, tostring(CaZo("Status"))))
        return false
    end

    local elapsed = 0
    while CaZo("IsRunning") == true do
        if elapsed >= TimeoutMinutes * 60 then
            LogInfo(string.format("%s Board %d timed out after %d minutes..!!", LogPrefix, board, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
        elapsed = elapsed + PollSeconds
    end

    if CaZo("LastRunCompleted") ~= true then
        LogInfo(string.format("%s Board %d did not complete: %s..!!", LogPrefix, board, tostring(CaZo("Status"))))
        return false
    end

    LogInfo(string.format("%s Board %d completed: %s.", LogPrefix, board, name))
    return true
end

function PlayBoards()
    local teamId = TeamIDs[Team]
    if not teamId then
        LogInfo(string.format("%s Invalid team '%s' - defaulting to Farming.", LogPrefix, tostring(Team)))
        teamId = TeamIDs.Farming
    end

    local difficultyId = DifficultyIDs[Difficulty]
    if not difficultyId then
        LogInfo(string.format("%s Invalid difficulty '%s' - defaulting to Standard.", LogPrefix, tostring(Difficulty)))
        difficultyId = DifficultyIDs["Standard"]
    end

    local boardCount = CaZo("BoardCount") or 0
    if boardCount < LastBoard then
        LogInfo(string.format("%s CaZo knows %d boards, %d needed..!!", LogPrefix, boardCount, LastBoard))
        return false
    end

    for board = FirstBoard, LastBoard do
        if not PlayBoard(board, teamId, difficultyId) then
            return false
        end
    end

    return true
end

function Finish(success)
    if CaZo("IsRunning") == true then
        CaZo("StopRun")
    end

    DisableRunCollection()

    if not success then
        LogInfo(string.format("%s Crucible script failed..!!", LogPrefix))
        return
    end

    Echo("Crucible script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Crucible script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting Crucible boards %d-%d.", LogPrefix, FirstBoard, LastBoard))

if not EnableRunCollection() then
    Finish(false)
    return
end

SwitchToBeastmaster()

if not GoToCentralShroud() then
    Finish(false)
    return
end

Finish(PlayBoards())

--============================== END =============================--
