--[=====[
[[SND Metadata]]
author: Mo
version: 1.1.0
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

Team                = Config.Get("Team")
Difficulty          = Config.Get("Difficulty")
TimeoutMinutes      = Config.Get("TimeoutMinutes")
EnableCollection    = Config.Get("EnableCollection")
DisabledCollections = {}
LogPrefix           = "[Crucible]"

--=========================== CONSTANTS ==========================--

---------------
--    Run    --
---------------

FirstBoard     = 1
LastBoard      = 5
Runs           = 1
Rotation       = "RotationSolverReborn"
DodgeAi        = "BossModReborn"
BeastmasterJob = 43
CentralShroud  = 148
Aetheryte      = "Bentbranch Meadows"
LoadTimeout    = 90
PollSeconds    = 5

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success
    WasEnabled = IsCollectionEnabled(EnableCollection)
    DisabledCollections, success = DisableOtherActivities(EnableCollection)

    if WasEnabled == nil or not success then
        LogInfo(string.format("%s Could not switch to the %s collection..!!", LogPrefix, EnableCollection))
        return false
    end

    if not WaitForPlugin("BossMod", false, LoadTimeout) then
        Echo("BossMod is still loaded by another collection, turn it off..!!", LogPrefix)
        LogInfo(string.format("%s BossMod is still loaded by another collection, turn it off..!!", LogPrefix))
        return false
    end

    if not SetCollection(EnableCollection, true, LoadTimeout) then
        LogInfo(string.format("%s %s did not turn on..!!", LogPrefix, EnableCollection))
        return false
    end

    if not WaitForCaZo(LoadTimeout) then
        LogInfo(string.format("%s CaZo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    if not WaitForPlugin("BossModReborn", true, LoadTimeout) then
        LogInfo(string.format("%s BossModReborn did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

function RestoreRunCollections()
    if WasEnabled == false then
        SetCollection(EnableCollection, false, LoadTimeout)
    end

    RestoreCollections(DisabledCollections)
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
    if CaZoIsRunning() then
        CaZoStop()
    end

    RestoreRunCollections()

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
