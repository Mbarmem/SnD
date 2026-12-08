--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.0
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

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

FirstBoard    = 1
LastBoard     = 5
Runs          = 1
Rotation      = "RotationSolverReborn"
DodgeAi       = "BossModReborn"
JobTimeout    = 10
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
        waitFor = { "BossModReborn" },
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    if not WaitForCaZo(LoadTimeout) then
        LogInfo(string.format("%s CaZo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    if CaZoIsRunning() then
        CaZoStop()
    end

    EndCollection()
end

---------------
--    Job    --
---------------

function IsOnJob(name)
    local wanted = name:lower()

    if Player.Gearset and Player.Gearset.Name and tostring(Player.Gearset.Name):lower() == wanted then
        return true
    end

    if Player.Job and Player.Job.Name and tostring(Player.Job.Name):lower() == wanted then
        return true
    end

    return false
end

function SwitchJob()
    if Job == nil or Job == "" or IsOnJob(Job) then
        return true
    end

    WaitForPlayer()
    LogInfo(string.format("%s Switching to %s.", LogPrefix, Job))
    Execute(string.format("/gs change %s", Job))

    local start = os.time()
    repeat
        Wait(0.5)
    until IsOnJob(Job) or (os.time() - start) >= JobTimeout

    if not IsOnJob(Job) then
        LogInfo(string.format("%s Could not switch to %s, check the Job name..!!", LogPrefix, Job))
        return false
    end

    WaitForPlayer()
    return true
end

-------------------
--    Prepare    --
-------------------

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

function ConfigureCaZo()
    local settings = {
        { "Runs",         Runs                       },
        { "Team",         Team                       },
        { "CrucibleMode", (Difficulty:gsub(" ", "")) },
        { "Rotation",     Rotation                   },
        { "DodgeAi",      DodgeAi                    },
    }

    for _, setting in ipairs(settings) do
        if not CaZoConfig(setting[1], setting[2]) then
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
            LogInfo(string.format("%s Not back in Central Shroud before board %d..!!", LogPrefix, board))
            return false
        end

        Wait(1)
    end

    if not CaZoConfig("Board", board) then
        LogInfo(string.format("%s CaZo refused board %d (%s)..!!", LogPrefix, board, name))
        return false
    end

    LogInfo(string.format("%s Starting board %d: %s.", LogPrefix, board, name))
    if not CaZoStart() then
        LogInfo(string.format("%s CaZo did not start board %d: %s..!!", LogPrefix, board, CaZoStatus()))
        return false
    end

    local elapsed = 0
    while CaZoIsRunning() do
        if elapsed >= TimeoutMinutes * 60 then
            LogInfo(string.format("%s Board %d timed out after %d minutes..!!", LogPrefix, board, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
        elapsed = elapsed + PollSeconds
    end

    if not CaZoCompleted() then
        LogInfo(string.format("%s Board %d did not complete: %s..!!", LogPrefix, board, CaZoStatus()))
        return false
    end

    LogInfo(string.format("%s Board %d completed: %s.", LogPrefix, board, name))
    return true
end

function PlayBoards()
    local boardCount = CaZoBoardCount()
    if boardCount < LastBoard then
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

function Finish(success)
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

if not SwitchJob() then
    Finish(false)
    return
end

if not GoToCentralShroud() then
    Finish(false)
    return
end

Finish(PlayBoards())

--============================== END =============================--
