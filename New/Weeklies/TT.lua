--[=====[
[[SND Metadata]]
author: Mo
version: 3.1.2
description: Triple Triad - A barebones script for weeklies
plugin_dependencies:
- Lifestream
- Saucy
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  AutoSelectMode:
    description: Automatically choose tournament or regular based on the biweekly Triple Triad tournament schedule.
    default: true
  TournamentWeekReference:
    description: Known tournament week date in YYYY-MM-DD format. Default is 2026-06-23.
    default: "2026-06-23"
  PlayRegular:
    description: Play the regular Triple Triad weekly when AutoSelectMode is disabled.
    default: true
  RegularMatches:
    description: Number of regular matches to play.
    default: 15
  PlayTournament:
    description: Play Triple Triad Tournament matches when AutoSelectMode is disabled.
    default: false
  TournamentMatches:
    description: Number of tournament matches to play.
    default: 20

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

AutoSelectMode          = Config.Get("AutoSelectMode")
TournamentWeekReference = Config.Get("TournamentWeekReference")
PlayRegular             = Config.Get("PlayRegular")
RegularMatches          = Config.Get("RegularMatches")
PlayTournament          = Config.Get("PlayTournament")
TournamentMatches       = Config.Get("TournamentMatches")
ClaimTournamentPrizes   = false
Collection              = "Weeklies"
WaitPlugins             = { "TextAdvance", "YesAlready" }
LogPrefix               = "[TT]"

--============================ CONSTANT ==========================--

--------------------
--    Schedule    --
--------------------

SecondsPerWeek          = 7 * 24 * 60 * 60
WeeklyResetOffsetUtc    = (5 * 24 * 60 * 60) + (8 * 60 * 60) -- Tuesday 11:00 AST / 08:00 UTC, relative to Unix epoch Thursday.

--=========================== FUNCTIONS ==========================--

----------------------
--    Collection    --
----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
    end

    return success
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    EndCollection()
end

--------------------
--    Schedule    --
--------------------

function ParseDate(dateText)
    local year, month, day = tostring(dateText):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")

    if not year then
        return nil
    end

    return os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = 12,
        min = 0,
        sec = 0
    })
end

function GetTTWeekIndex(unixSeconds)
    return math.floor((unixSeconds - WeeklyResetOffsetUtc) / SecondsPerWeek)
end

function IsTournamentWeek()
    local referenceTime = ParseDate(TournamentWeekReference)

    if not referenceTime then
        LogInfo(string.format("%s Invalid TournamentWeekReference '%s'. Defaulting to tournament week.", LogPrefix, tostring(TournamentWeekReference)))
        referenceTime = ParseDate("2026-06-23")
    end

    local weeksSinceReference = GetTTWeekIndex(os.time()) - GetTTWeekIndex(referenceTime)
    return weeksSinceReference % 2 == 0
end

function SelectPlayMode()
    if AutoSelectMode == false then
        LogInfo(string.format("%s AutoSelectMode disabled. Using manual config: PlayTournament=%s, PlayRegular=%s.", LogPrefix, tostring(PlayTournament), tostring(PlayRegular)))
        return
    end

    PlayTournament = IsTournamentWeek()
    PlayRegular = not PlayTournament
    ClaimTournamentPrizes = PlayRegular

    if PlayTournament then
        LogInfo(string.format("%s AutoSelectMode selected tournament matches.", LogPrefix))
    else
        LogInfo(string.format("%s AutoSelectMode selected regular matches.", LogPrefix))
    end
end

----------------------
--    Tournament    --
----------------------

function EnrollTournament()
    LogInfo(string.format("%s Enrolling in tournament...", LogPrefix))
    MoveToTarget("Tournament Recordkeeper", 3)
    Interact("Tournament Recordkeeper")

    while not IsAddonReady("SelectString") do
        if IsAddonReady("Talk") then
            Execute("/click Talk Click")
        end
        Wait(1)
    end

    Execute("/callback SelectString true 0")

    local alreadyEnrolled = false
    local start = os.time()
    repeat
        if IsAddonReady("TripleTriadRanking") then
            alreadyEnrolled = true
            break
        end

        if IsAddonReady("SelectYesno") then
            break
        end

        if IsAddonReady("Talk") then
            Execute("/click Talk Click")
        end
        Wait(1)
    until (os.time() - start) >= 30

    if alreadyEnrolled then
        LogInfo(string.format("%s Already enrolled in tournament, closing NPC window...", LogPrefix))
        Execute("/callback TripleTriadRanking true -2")
        Wait(1)

        if IsAddonReady("TripleTriadRanking") then
            Execute("/callback TripleTriadRanking true -1")
            Wait(1)
        end

        if IsAddonReady("SelectString") then
            Execute("/callback SelectString true 3")
        end
    else
        Execute("/callback SelectYesno true 0")

        -- The registered Talk opens a moment after the Yes, so keep clicking until the player is free.
        local talkStart = os.time()
        local freeSince = nil
        repeat
            Wait(1)
            if IsAddonReady("Talk") then
                Execute("/click Talk Click")
                freeSince = nil
            elseif IsPlayerAvailable() then
                freeSince = freeSince or os.time()
            else
                freeSince = nil
            end
        until (freeSince and (os.time() - freeSince) >= 2) or (os.time() - talkStart) >= 20
    end

    WaitForPlayer()
end

function ClaimTournamentRewards()
    LogInfo(string.format("%s Claiming tournament prizes...", LogPrefix))
    MoveToTarget("Tournament Recordkeeper", 3)
    Interact("Tournament Recordkeeper")

    local start = os.time()
    local idleSince = nil
    local sawAddon = false
    local selectedPrizeOption = false
    repeat
        if IsAddonReady("SelectString") then
            sawAddon = true
            idleSince = nil
            if selectedPrizeOption then
                Execute("/callback SelectString true -1")
            else
                Execute("/callback SelectString true 0")
                selectedPrizeOption = true
            end
            Wait(1)
        elseif IsAddonReady("SelectYesno") then
            sawAddon = true
            idleSince = nil
            Execute("/callback SelectYesno true 0")
            Wait(1)
        elseif IsAddonReady("TripleTriadRanking") then
            sawAddon = true
            idleSince = nil
            Execute("/callback TripleTriadRanking true -1")
            Wait(1)
        elseif IsAddonReady("Talk") then
            sawAddon = true
            idleSince = nil
            Execute("/click Talk Click")
            Wait(1)
        else
            idleSince = idleSince or os.time()
            if sawAddon and (os.time() - idleSince) >= 2 then
                break
            end
            Wait(1)
        end
    until (os.time() - start) >= 20

    if IsAddonReady("SelectString") then
        Execute("/callback SelectString true -1")
        Wait(1)
    end

    if IsAddonReady("TripleTriadRanking") then
        Execute("/callback TripleTriadRanking true -1")
        Wait(1)
    end

    while IsAddonReady("Talk") do
        Execute("/click Talk Click")
        Wait(1)
    end

    WaitForPlayer()
end

function DoTournamentMatches()
    LogInfo(string.format("%s Starting tournament matches...", LogPrefix))
    return PlayMatchesAgainst("Flichoirel the Lordling", TournamentMatches, TournamentMatchOption)
end

-----------------
--    Triad    --
-----------------

-- Stopping 3y out leaves the player too far from the NPC. The challenge menu uses
-- SelectIconString, not SelectString, so the script opens and accepts the first one itself.
NpcStopDistance        = 1.5
MatchIdleSeconds       = 15
MatchStartGrace        = 30
MatchMinTimeout        = 30 * 60
MatchSecondsEach       = 120 -- matches ran about 55-60s each on client 2
BattleHallQueueTimeout = 60

-- During a tournament the challenge opens a second SelectString: Normal Match, Tournament, Cancel
NormalMatchOption      = 0
TournamentMatchOption  = 1

function AcceptChallengeMenu(matchOption)
    if IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true 0") -- Triple Triad Challenge
        return true
    end

    if IsAddonReady("SelectString") then
        Execute(string.format("/callback SelectString true %d", matchOption)) -- Normal Match or Tournament
        return true
    end

    return false
end

-- Opens and accepts the first challenge; Saucy plays it and starts the matches after it.
function StartChallenge(npcName, matchOption)
    for attempt = 1, 3 do
        if IsPlayingMiniGame() then
            return true
        end

        Interact(npcName)

        local start = os.time()
        repeat
            -- Without YesAlready, accept the challenge menu ourselves. With it enabled,
            -- YesAlready can consume that menu before this script sees it; the minigame
            -- transition is then the authoritative confirmation that the challenge began.
            if IsPlayingMiniGame() then
                return true
            elseif AcceptChallengeMenu(matchOption) then
                Wait(1)
                return true
            end

            if IsAddonReady("Talk") then
                Execute("/click Talk Click")
            end
            Wait(0.5)
        until (os.time() - start) >= 4

        LogInfo(string.format("%s %s did not open a challenge menu (attempt %d/3).", LogPrefix, npcName, attempt))
    end

    LogInfo(string.format("%s Could not start a challenge with %s; skipping matches.", LogPrefix, npcName))
    return false
end

function PlayMatchesAgainst(npcName, matches, matchOption)
    WaitForPlayer()
    MoveToTarget(npcName, NpcStopDistance)
    Wait(1)

    if not Target(npcName) then
        LogInfo(string.format("%s Could not target %s, skipping matches.", LogPrefix, npcName))
        return false
    end

    -- Enable Saucy before the first challenge: the run that worked had Saucy on before the
    -- deck window opened, and none has shown it taking over a window that was already open.
    Execute("/saucy tt play " .. matches)
    Execute("/saucy tt go")

    if not StartChallenge(npcName, matchOption) then
        Execute("/saucy tt stop")
        return false
    end

    -- Saucy re-challenges between matches, so a short idle gap is not the end; a long one is.
    -- Allow a longer wait before the first match, since nothing may be on screen yet.
    local overallTimeout = math.max(MatchMinTimeout, matches * MatchSecondsEach)
    local matchStart = os.time()
    local lastBusy = os.time() + (MatchStartGrace - MatchIdleSeconds)
    repeat
        if AcceptChallengeMenu(matchOption) then
            lastBusy = os.time()
        elseif IsAddonReady("Talk") then
            Execute("/click Talk Click")
            lastBusy = os.time()
        elseif IsPlayingMiniGame() or IsOccupiedInQuestEvent() then
            lastBusy = os.time()
        end
        Wait(1)
    until (os.time() - lastBusy) >= MatchIdleSeconds or (os.time() - matchStart) >= overallTimeout

    if (os.time() - matchStart) >= overallTimeout then
        LogInfo(string.format("%s Timed out after %d seconds while playing %s; stopping Saucy.", LogPrefix, overallTimeout, npcName))
        Execute("/saucy tt stop") -- otherwise Saucy keeps playing and the leave is refused mid-match
        WaitForPlayer()
        return false
    end

    LogInfo(string.format("%s Matches against %s finished.", LogPrefix, npcName))
    WaitForPlayer()
    return true
end

function DoRegularTT()
    LogInfo(string.format("%s Starting regular Triple Triad...", LogPrefix))
    return PlayMatchesAgainst("Nell Half-full", RegularMatches, NormalMatchOption)
end

----------------
--    Duty    --
----------------

function BattleHall()
    LogInfo(string.format("%s Entering Battle Hall...", LogPrefix))
    for attempt = 1, 2 do
        DFQueueDuty(195) -- The Triple Triad Battlehall
        local queueStart = os.time()

        repeat
            Wait(1)
            if IsAddonReady("ContentsFinderConfirm") then
                Wait(1)
                Execute("/click ContentsFinderConfirm Commence")
            end
        until IsBoundByDuty() or (os.time() - queueStart) >= BattleHallQueueTimeout

        if IsBoundByDuty() then
            return true
        end

        LogInfo(string.format("%s Battle Hall queue attempt %d/2 timed out.", LogPrefix, attempt))
    end

    LogInfo(string.format("%s Could not enter Battle Hall after two queue attempts.", LogPrefix))
    return false
end

--=========================== EXECUTION ==========================--

if not EnableRunCollection() then
    return
end

SelectPlayMode()
Completed = true

if not PlayTournament and not PlayRegular then
    LogInfo(string.format("%s Nothing to do. Enable PlayRegular or PlayTournament.", LogPrefix))
else
    local inBattleHall = IsInZone(579)
    if not inBattleHall then

        if PlayTournament then
            Teleport("Entrance & Card Squares")
            EnrollTournament()
        elseif ClaimTournamentPrizes then
            Teleport("Entrance & Card Squares")
            ClaimTournamentRewards()
        end

        inBattleHall = BattleHall()
    end

    if not inBattleHall then
        Completed = false
    else
        WaitForPlayer()

        if PlayTournament then
            Completed = DoTournamentMatches() and Completed
        end

        if PlayRegular then
            Completed = DoRegularTT() and Completed
        end

        if LeaveInstance() then
            Completed = WaitForCondition("BoundByDuty", false) and Completed
        else
            LogInfo(string.format("%s Could not leave Battle Hall.", LogPrefix))
            Completed = false
        end
        WaitForPlayer()
    end
end

if Completed then
    Echo("Triple Triad script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Triple Triad script completed successfully..!!", LogPrefix))
else
    Echo("Triple Triad script finished with errors or skipped matches.", LogPrefix)
    LogInfo(string.format("%s Triple Triad script finished with errors or skipped matches.", LogPrefix))
end

--============================== END =============================--
