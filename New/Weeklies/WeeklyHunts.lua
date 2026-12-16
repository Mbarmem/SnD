--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.7
description: Weekly Hunts - Collect missing weekly bills and keep existing marks
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LogPrefix = "[WeeklyHunts]"

----------------------------
--    State Management    --
----------------------------

CollectionStarted = false
BoardSession      = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout  = 90
BillTimeout  = 30
AcceptDelay  = 5
CloseTimeout = 5
MoveTimeout  = 5
PollDelay    = 0.1
RetryDelay   = 4

---------------
--    Run    --
---------------

Collection      = "Weeklies"
WaitPlugins     = { "Lifestream", "vnavmesh" }
TravelAttempts  = 3
TargetRetries   = 20
BoardRange      = 3
InteractRange   = 6
ShardMargin     = 20
ReplacePrompt   = "Pursuing a new mark will result in the abandonment of your current one. Proceed?"

-----------------------
--    Hunt Boards    --
-----------------------

HuntBoards = {
    {
        city      = "Ul'dah",
        zoneId    = 130,
        aetheryte = "Ul'dah Aetheryte Plaza",
        boardName = "Hunt Board",
        addon     = "Mobhunt",
        option    = 1,
        bills     = { 2001362 },
        x         = -151,
        y         =    4,
        z         =  -94,
    },
    {
        city          = "Ishgard",
        zoneId        = 418,
        aetheryte     = "Foundation",
        miniAethernet = {
            name = "Forgotten Knight",
            x    =  45,
            y    =  24,
            z    =   0,
        },
        boardName = "Clan Hunt Board",
        addon     = "Mobhunt2",
        option    = 3,
        bills     = { 2001703 },
        x         =  73,
        y         =  24,
        z         =  22,
    },
    {
        city      = "Kugane",
        zoneId    = 628,
        aetheryte = "Kugane",
        boardName = "Clan Hunt Board",
        addon     = "Mobhunt3",
        option    = 3,
        bills     = { 2002116 },
        x         = -32,
        y         =   0,
        z         = -44,
    },
    {
        city          = "Crystarium",
        zoneId        = 819,
        aetheryte     = "The Crystarium",
        miniAethernet = {
            name = "Temenos Rookery",
            x    = -108,
            y    =   -1,
            z    =  -59,
        },
        boardName = "Nuts Board",
        addon     = "Mobhunt4",
        option    = 3,
        bills     = { 2002631 },
        x         =  -84,
        y         =   -1,
        z         =  -91,
    },
    {
        city          = "Old Sharlayan",
        zoneId        = 962,
        aetheryte     = "Old Sharlayan",
        miniAethernet = {
            name = "Scholar's Harbor",
            x    =  16,
            y    = -17,
            z    = 127,
        },
        boardName = "Guildship Hunt Board",
        addon     = "Mobhunt5",
        option    = 3,
        bills     = { 2003093 },
        x         =  29,
        y         = -16,
        z         =  98,
    },
    {
        city          = "Tuliyollal",
        zoneId        = 1185,
        aetheryte     = "Tuliyollal",
        miniAethernet = {
            name = "Bayside Bevy Marketplace",
            x    = -15,
            y    = -11,
            z    = 135,
        },
        boardName = "Hunt Board",
        addon     = "Mobhunt6",
        option    = 3,
        bills     = { 2003512 },
        x         =  25,
        y         = -15,
        z         = 135,
    },
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if RunCollection then
        Echo(string.format("Finish the active collection run before starting WeeklyHunts..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the active collection run before starting WeeklyHunts..!!", LogPrefix))
        return false
    end

    CollectionStarted = true

    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins, timeout = LoadTimeout })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function BoardSelected()
    return BoardSession and not IsBetweenAreas() and IsInZone(BoardSession.board.zoneId) and HasTarget(BoardSession.board.boardName, false, BoardSession.id, BoardSession.position)
end

function ReadyBoard(board)
    if IsAddonReady(board.addon) then
        return board.addon
    end

    if board.addon ~= "Mobhunt" and IsAddonReady("Mobhunt") then
        return "Mobhunt"
    end

    return nil
end

function DeclineReplacement()
    if BoardSession.interacted and not BoardSession.declined and GetNodeText("SelectYesno", 15) == ReplacePrompt then
        BoardSession.declined = true
        Execute("/callback SelectYesno true 1")
    end
end

function CloseBoard()
    if not BoardSession then
        return true
    end

    local session = BoardSession
    local closed  = WaitUntil(function()
        if not session.interacted or not BoardSelected() then
            return true
        end

        local addon = ReadyBoard(session.board)
        if IsAddonReady("SelectYesno") then
            if GetNodeText("SelectYesno", 15) ~= ReplacePrompt then
                return true
            end

            DeclineReplacement()
        elseif addon then
            if not session.closing and (not session.addon or session.addon == addon) then
                session.closing = true
                Execute(string.format("/callback %s true -1", addon))
            end
        elseif IsAddonReady("SelectString") then
            if not session.closingMenu then
                session.closingMenu = true
                Execute("/callback SelectString true -1")
            end
        else
            return true
        end

        return false
    end, CloseTimeout, PollDelay)

    if session.targetOwned and BoardSelected() then
        ClearTarget()
    end

    BoardSession = nil

    if not closed then
        Echo(string.format("Could not close the hunt board in %s..!!", session.board.city), LogPrefix)
        LogInfo(string.format("%s Could not close the hunt board in %s..!!", LogPrefix, session.board.city))
        return false
    end

    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    CloseBoard()

    if CollectionStarted then
        CollectionStarted = not EndCollection()

        if CollectionStarted then
            Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
            LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
        end
    end

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function MenusOpen()
    if IsAddonReady("SelectString") or IsAddonReady("SelectYesno") or IsAddonReady("Talk") then
        return true
    end

    for _, board in ipairs(HuntBoards) do
        if IsAddonReady(board.addon) then
            return true
        end
    end

    return false
end

function CanReachBoard()
    return CanTravel() and not IsInDutyQueue() and not PathIsRunning() and not PathfindInProgress() and not MenusOpen()
end

function PrepareHunts()
    if type(StartCollection) ~= "function" or type(EndCollection) ~= "function" or type(CanTravel) ~= "function" or type(InteractTarget) ~= "function" or type(TravelWithRetry) ~= "function" or type(WaitUntil) ~= "function" or type(LifestreamAbort) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanTravel() or IsBetweenAreas() or IsInDutyQueue() then
        Echo(string.format("Check player readiness and leave any duty or queue..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness and leave any duty or queue..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not IsPlayerAvailable() or IsBetweenAreas() or IsPlayerCasting() or LifestreamIsBusy() or not CanReachBoard() then
        Echo(string.format("Check movement, travel and open menus before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check movement, travel and open menus before starting..!!", LogPrefix))
        return false
    end

    return true
end

------------------
--    Travel    --
------------------

function AtBoard(board)
    return not IsBetweenAreas() and IsInZone(board.zoneId) and GetDistanceToPoint(board.x, board.y, board.z) <= BoardRange
end

function ReachBoard(board)
    local options = { attempts = TravelAttempts, readyTimeout = LoadTimeout, canContinue = CanReachBoard }
    if not TravelWithRetry(board.aetheryte, board.zoneId, LogPrefix, options) or not IsInZone(board.zoneId) or not CanReachBoard() then
        Echo(string.format("Could not reach %s..!!", board.aetheryte), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, board.aetheryte))
        return false
    end

    local shard = board.miniAethernet
    if shard then
        local threshold = DistanceBetween(shard.x, shard.y, shard.z, board.x, board.y, board.z) + ShardMargin
        local nearBoard = function()
            return IsInZone(board.zoneId) and GetDistanceToPoint(board.x, board.y, board.z) <= threshold
        end

        if not nearBoard() then
            options.canContinue = function() return CanReachBoard() and (IsBetweenAreas() or IsInZone(board.zoneId)) end

            if not TravelWithRetry(shard.name, nearBoard, LogPrefix, options) or not nearBoard() or not CanReachBoard() then
                Echo(string.format("Could not reach %s..!!", shard.name), LogPrefix)
                LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, shard.name))
                return false
            end
        end
    end

    if not AtBoard(board) then
        local ready = WaitForNavMesh(LoadTimeout) and WaitForPlayer(LoadTimeout) and CanReachBoard() and not LifestreamIsBusy() and not IsBetweenAreas() and not IsPlayerCasting() and IsInZone(board.zoneId)
        if not ready or not MoveTo(board.x, board.y, board.z, BoardRange, false) then
            Echo(string.format("Could not reach the hunt board in %s..!!", board.city), LogPrefix)
            LogInfo(string.format("%s Could not reach the hunt board in %s..!!", LogPrefix, board.city))
            return false
        end
    end

    local stopped = WaitUntil(function() return not PathIsRunning() and not PathfindInProgress() end, MoveTimeout, PollDelay)
    if not stopped or not AtBoard(board) or not CanReachBoard() or LifestreamIsBusy() then
        Echo(string.format("Could not confirm arrival at the hunt board in %s..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival at the hunt board in %s..!!", LogPrefix, board.city))
        return false
    end

    return true
end

-----------------
--    Bills    --
-----------------

function ReadyToInteract(board)
    return AtBoard(board) and CanReachBoard() and IsPlayerAvailable() and not IsPlayerCasting() and not LifestreamIsBusy()
end

function ReadBillCount(board, billIndex)
    local count = GetItemCount(board.bills[billIndex])
    if type(count) ~= "number" or count < 0 or count % 1 ~= 0 then
        Echo(string.format("Could not read bill %d in %s..!!", billIndex, board.city), LogPrefix)
        LogInfo(string.format("%s Could not read bill %d in %s..!!", LogPrefix, billIndex, board.city))
        return nil
    end

    return count
end

function OpenBoard(board, billIndex)
    if not ReadyToInteract(board) then
        Echo(string.format("Cannot open the hunt board in %s right now..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Cannot open the hunt board in %s right now..!!", LogPrefix, board.city))
        return false
    end

    local target = HasTarget(board.boardName, false) and Entity.Target or (Entity and Entity.GetEntityByName(board.boardName))
    local id     = target and target.EntityId
    if type(id) ~= "number" or id <= 0 or target.Name ~= board.boardName then
        Echo(string.format("Could not identify the hunt board in %s..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Could not identify the hunt board in %s..!!", LogPrefix, board.city))
        return false
    end

    BoardSession = { board = board, id = id, position = target.Position, targetOwned = not HasTarget(board.boardName, false, id, target.Position) }

    if (BoardSession.targetOwned and not Target(board.boardName, TargetRetries, PollDelay, false, id, target.Position)) or not BoardSelected() or not ReadyToInteract(board) then
        Echo(string.format("Could not target the hunt board in %s safely..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Could not target the hunt board in %s safely..!!", LogPrefix, board.city))
        return false
    end

    local count = ReadBillCount(board, billIndex)
    if not count then
        return false
    end

    if count > 0 then
        return true
    end

    BoardSession.interacted = true

    if not InteractTarget(board.boardName, id, InteractRange, BoardSession.position) then
        BoardSession.interacted = false
        Echo(string.format("Could not interact with the hunt board in %s..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Could not interact with the hunt board in %s..!!", LogPrefix, board.city))
        return false
    end

    return true
end

function RequestBill(board, billIndex)
    local session  = BoardSession
    local deadline = os.time() + BillTimeout
    local retryAt  = os.time() + RetryDelay
    while os.time() < deadline and CanTravel() and not IsInDutyQueue() and AtBoard(board) and (session.accepted or BoardSelected()) do
        local count = GetItemCount(board.bills[billIndex])
        if type(count) ~= "number" or count < 0 or count % 1 ~= 0 then
            return nil
        end

        if count > 0 then
            return "Received"
        end

        if session.accepted and os.time() - session.acceptedAt >= AcceptDelay and not IsAddonReady("SelectYesno") then
            return "Not available"
        end

        if not session.interacted or LifestreamIsBusy() or PathIsRunning() or PathfindInProgress() then
            return nil
        end

        if MenusOpen() or IsOccupiedInQuestEvent() then
            retryAt = os.time() + RetryDelay
        elseif not session.selected and os.time() >= retryAt and ReadyToInteract(board) then
            if not InteractTarget(board.boardName, session.id, InteractRange, session.position) then
                return nil
            end

            retryAt = os.time() + RetryDelay
        end

        if IsAddonReady("SelectYesno") then
            DeclineReplacement()

            if session.declined then
                return "Kept"
            end
        elseif not session.selected then
            if IsAddonReady("SelectString") and not ReadyBoard(board) then
                session.selected = true
                Execute(string.format("/callback SelectString true %d", board.option))
            end
        elseif not session.accepted then
            local addon = ReadyBoard(board)
            if addon then
                session.addon      = addon
                session.accepted   = true
                session.acceptedAt = os.time()
                Execute(string.format("/callback %s true 0", addon))
            end
        end

        Wait(PollDelay)
    end

    return nil
end

function CollectBill(board, billIndex)
    local count = ReadBillCount(board, billIndex)
    if not count then
        return false
    end

    if count > 0 then
        return true
    end

    if not OpenBoard(board, billIndex) then
        return false
    end

    local result = RequestBill(board, billIndex)

    if not CloseBoard() then
        return false
    end

    if not result then
        Echo(string.format("Could not confirm bill %d in %s..!!", billIndex, board.city), LogPrefix)
        LogInfo(string.format("%s Could not confirm bill %d in %s..!!", LogPrefix, billIndex, board.city))
        return false
    end

    local ready = WaitUntil(function() return IsPlayerAvailable() and not MenusOpen() end, CloseTimeout, PollDelay)
    if not ready or not ReadyToInteract(board) then
        Echo(string.format("Could not confirm the hunt board closed in %s..!!", board.city), LogPrefix)
        LogInfo(string.format("%s Could not confirm the hunt board closed in %s..!!", LogPrefix, board.city))
        return false
    end

    LogInfo(string.format("%s %s bill %d -> %s..!!", LogPrefix, board.city, billIndex, result))
    return true
end

----------------
--    Main    --
----------------

function RunWeeklyHunts()
    if not PrepareHunts() then
        return false
    end

    for _, board in ipairs(HuntBoards) do
        local arrived = false
        for billIndex in ipairs(board.bills) do
            local count = ReadBillCount(board, billIndex)
            if not count then
                return false
            end

            if count == 0 then
                if not arrived and not ReachBoard(board) then
                    return false
                end

                arrived = true

                if not CollectBill(board, billIndex) then
                    return false
                end
            end
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("WeeklyHunts script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s WeeklyHunts script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunWeeklyHunts())

--============================== END =============================--
