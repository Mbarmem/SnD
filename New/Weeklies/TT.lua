--[=====[
[[SND Metadata]]
author: Mo
version: 3.1.9
description: Triple Triad - Play regular or tournament matches in the Battle Hall
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  AutoSelectMode:
    description: Play tournament matches during tournament weeks. Otherwise check for prizes and play regular matches.
    default: true
  TournamentWeekReference:
    description: Date in a tournament week (YYYY-MM-DD). Weekly reset is Tuesday at 08:00 UTC. Invalid dates use 2026-06-23.
    default: "2026-06-23"
  PlayRegular:
    description: Play the regular Triple Triad weekly when AutoSelectMode is disabled.
    default: true
  RegularMatches:
    description: Number of regular matches to play.
    default: 15
    min: 1
  PlayTournament:
    description: Play Triple Triad Tournament matches when AutoSelectMode is disabled.
    default: false
  TournamentMatches:
    description: Number of tournament matches to play.
    default: 20
    min: 1
    max: 20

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
LogPrefix               = "[TT]"

----------------------------
--    State Management    --
----------------------------

ClaimTournamentPrizes = false
CollectionStarted     = false
QueueRequested        = false
OfferVerified         = false
SaucyStarted          = false
StopFailed            = false
DialogueTarget        = nil
OwnedTarget           = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 90
QueueTimeout    = 60
MenuTimeout     = 30
StartTimeout    = 30
ChallengeDelay  = 4
ChallengeTries  = 3
IdleTimeout     = 15
MatchSeconds    = 120
MinimumTimeout  = 1800
PollDelay       = 0.2
MenuDelay       = 1
SettleSeconds   = 2
SubmitTimeout   = 5
WithdrawTimeout = 10
MoveTimeout     = 120

--------------------
--    Schedule    --
--------------------

EpochYear      = 1970
EpochDays      = 719162
DaysPerYear    = 365
LeapInterval   = 4
Century        = 100
LeapCycle      = 400
MonthDays      = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
February       = 2
SecondsPerDay  = 86400
NoonUtc        = 43200
WeeksPerCycle  = 2
SecondsPerWeek = 604800
ResetOffset    = 460800
DefaultDate    = "2026-06-23"
TournamentCap  = 20

------------------
--    Travel    --
------------------

TravelAttempts    = 3
QueueAttempts     = 2
KeeperDestination = "Entrance & Card Squares"
BattleHallDuty    = 195
KeeperRange       = 3
OpponentRange     = 1.5
ChallengeRange    = 2
BattleHallZone    = 579
SaucerZone        = 144

----------------
--    NPCs    --
----------------

Recordkeeper    = "Tournament Recordkeeper"
TournamentNpc   = "Flichoirel the Lordling"
RegularNpc      = "Nell Half-full"
PrizePrompt     = "Accept your prize?"

-------------------
--    Plugins    --
-------------------

Collection  = "Weeklies"
WaitPlugins = { "TextAdvance", "YesAlready", "Lifestream", "Saucy", "vnavmesh" }

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if RunCollection then
        Echo(string.format("Finish the active collection run before starting TT..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the active collection run before starting TT..!!", LogPrefix))
        return false
    end

    CollectionStarted = true

    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins, timeout = LoadTimeout })
    if not success then
        Echo(string.format("Could not switch to Weeklies: %s..!!", reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to Weeklies: %s..!!", LogPrefix, reason))
    end

    return success
end

-------------------
--    Cleanup    --
-------------------

function StopSaucy()
    if SaucyStarted then
        SaucyStarted = not SaucySetTriad(0)

        if SaucyStarted then
            if not StopFailed then
                StopFailed = true
                Echo(string.format("Could not stop the Saucy match session..!!"), LogPrefix)
                LogInfo(string.format("%s Could not stop the Saucy match session..!!", LogPrefix))
            end

            return false
        end
    end

    return true
end

function WithdrawQueue()
    if not QueueRequested then
        return true
    end

    local state = DFGetQueueState()
    if state == "Ready" and IsAddonReady("ContentsFinderConfirm") and not OfferVerified then
        QueueRequested = false
        Echo(string.format("Check the unverified duty offer in Duty Finder..!!"), LogPrefix)
        LogInfo(string.format("%s Check the unverified duty offer in Duty Finder..!!", LogPrefix))
        return false
    end

    if state == "None" or state == "Accepted" or state == "InContent" or IsBoundByDuty() or IsBetweenAreas() then
        QueueRequested = false
        return true
    end

    QueueRequested = false

    if not DFCancelQueue() or not WaitUntil(function() return DFGetQueueState() == "None" end, WithdrawTimeout, PollDelay) then
        Echo(string.format("Could not confirm withdrawal from the Battle Hall queue..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm withdrawal from the Battle Hall queue..!!", LogPrefix))
        return false
    end

    return true
end

function HasNpcDialogue()
    return DialogueTarget and not IsBetweenAreas() and not IsPlayingMiniGame() and HasTarget(DialogueTarget.name, false, DialogueTarget.id)
end

function ReleaseNpc()
    local deadline = os.time() + MenuTimeout
    while HasNpcDialogue() and os.time() < deadline do
        if IsAddonReady("SelectYesno") then
            if DialogueTarget.prompt or (DialogueTarget.ranking and GetNodeText("SelectYesno", 15) == PrizePrompt) then
                Execute("/callback SelectYesno true 1")
            end

            break
        elseif IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
        elseif IsAddonReady("TripleTriadRanking") and DialogueTarget.name == Recordkeeper then
            DialogueTarget.ranking = true
            Execute("/callback TripleTriadRanking true -1")
        elseif IsAddonReady("SelectIconString") and DialogueTarget.name ~= Recordkeeper then
            Execute("/callback SelectIconString true -1")
            break
        elseif IsAddonReady("SelectString") then
            Execute("/callback SelectString true -1")
            break
        else
            break
        end

        Wait(MenuDelay)
    end

    DialogueTarget = nil

    if OwnedTarget and not IsBetweenAreas() and HasTarget(OwnedTarget.name, false, OwnedTarget.id) then
        ClearTarget()
    end

    OwnedTarget = nil
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopSaucy()
    WithdrawQueue()
    ReleaseNpc()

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

function ParseDate(dateText)
    local year, month, day = tostring(dateText):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if not year then
        return nil
    end

    year, month, day = tonumber(year), tonumber(month), tonumber(day)

    local leap = year % LeapInterval == 0 and (year % Century ~= 0 or year % LeapCycle == 0)
    local days = MonthDays[month]
    if leap and month == February then
        days = days + 1
    end

    if year < EpochYear or not days or day < 1 or day > days then
        return nil
    end

    local priorYears = year - 1
    local total      = priorYears * DaysPerYear + priorYears // LeapInterval - priorYears // Century + priorYears // LeapCycle - EpochDays + day - 1
    for index = 1, month - 1 do
        total = total + MonthDays[index]
    end

    if leap and month > February then
        total = total + 1
    end

    return total * SecondsPerDay + NoonUtc
end

function GetTTWeekIndex(seconds)
    return math.floor((seconds - ResetOffset) / SecondsPerWeek)
end

function SelectPlayMode()
    if type(AutoSelectMode) ~= "boolean" or (not AutoSelectMode and (type(PlayTournament) ~= "boolean" or type(PlayRegular) ~= "boolean")) then
        Echo(string.format("Check the Triple Triad mode settings..!!"), LogPrefix)
        LogInfo(string.format("%s Check the Triple Triad mode settings..!!", LogPrefix))
        return false
    end

    if AutoSelectMode then
        local reference = ParseDate(TournamentWeekReference)
        if not reference then
            LogInfo(string.format("%s Invalid TournamentWeekReference. Using %s..!!", LogPrefix, DefaultDate))
            reference = ParseDate(DefaultDate)
        end

        PlayTournament        = (GetTTWeekIndex(os.time()) - GetTTWeekIndex(reference)) % WeeksPerCycle == 0
        PlayRegular           = not PlayTournament
        ClaimTournamentPrizes = PlayRegular
    end

    if not PlayTournament and not PlayRegular then
        Echo(string.format("No Triple Triad mode selected. Skipping..!!"), LogPrefix)
        LogInfo(string.format("%s No Triple Triad mode selected. Skipping..!!", LogPrefix))
        return false
    end

    local function validCount(count, limit)
        return type(count) == "number" and count >= 1 and count <= limit and count % 1 == 0
    end

    if (PlayRegular and not validCount(RegularMatches, (math.maxinteger - os.time()) // MatchSeconds)) or (PlayTournament and not validCount(TournamentMatches, TournamentCap)) then
        Echo(string.format("Check the configured Triple Triad match counts..!!"), LogPrefix)
        LogInfo(string.format("%s Check the configured Triple Triad match counts..!!", LogPrefix))
        return false
    end

    return true
end

----------------------
--    Tournament    --
----------------------

function MenuOpen()
    return IsAddonReady("Talk") or IsAddonReady("SelectString") or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno") or IsAddonReady("TripleTriadRanking")
end

function ReadyForTT()
    return IsPlayerAvailable() and not IsDead() and not IsBetweenAreas() and not IsInCombat() and not IsPlayerCasting() and not IsPlayingMiniGame() and not MenuOpen() and not IsAddonReady("ContentsFinderConfirm") and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and SaucyIsTriadEnabled() == false
end

function InBattleHall()
    return IsInZone(BattleHallZone) and IsBoundByDuty() and not IsBetweenAreas() and not IsDead()
end

function ValidDutyState()
    local state = DFGetQueueState()
    if IsInDutyQueue() then
        return false
    end

    if InBattleHall() then
        return state == "None" or state == "InContent"
    end

    return not IsBoundByDuty() and state == "None"
end

function CanQueue()
    return CanTravel() and not IsInDutyQueue() and ReadyForTT()
end

function NearKeeper()
    local npc = IsInZone(SaucerZone) and Entity.GetEntityByName(Recordkeeper)
    return npc and npc.Name == Recordkeeper and npc.IsTargetable
end

function ApproachNpc(name, range)
    if not WaitForPlayer(LoadTimeout) or not WaitForNavMesh(LoadTimeout) or not ReadyForTT() then
        return nil
    end

    local npc = HasTarget(name, false) and Entity.Target or Entity.GetEntityByName(name)
    local id  = npc and npc.EntityId
    if type(id) ~= "number" or id <= 0 or npc.Name ~= name or not npc.IsTargetable then
        return nil
    end

    if not HasTarget(name, false, id) then
        OwnedTarget = { name = name, id = id }

        if not Target(name, nil, nil, false) then
            return nil
        end
    end

    local pos = HasTarget(name, false, id) and Entity.Target.Position
    if not pos or not pos.X or not pos.Y or not pos.Z or not ReadyForTT() or not MoveTo(pos.X, pos.Y, pos.Z, range, false, MoveTimeout) or not HasTarget(name, false, id) or not ReadyForTT() then
        return nil
    end

    return id
end

function OpenNpc(name, id, range)
    DialogueTarget = { name = name, id = id }
    if not InteractTarget(name, id, range) then
        DialogueTarget = nil
        Echo(string.format("Could not interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, name))
        return false
    end

    return true
end

function VisitRecordkeeper()
    if not TravelWithRetry(KeeperDestination, NearKeeper, LogPrefix, { attempts = TravelAttempts, canContinue = CanTravel, readyTimeout = LoadTimeout }) or not NearKeeper() or not CanQueue() then
        Echo(string.format("Could not reach %s..!!", KeeperDestination), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, KeeperDestination))
        return false
    end

    local id = ApproachNpc(Recordkeeper, KeeperRange)
    if not id or not IsInZone(SaucerZone) or not CanQueue() then
        Echo(string.format("Could not reach the Tournament Recordkeeper..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the Tournament Recordkeeper..!!", LogPrefix))
        return false
    end

    if not OpenNpc(Recordkeeper, id, KeeperRange) then
        return false
    end

    local dismissed = false
    local talked    = false
    local selected  = false
    local confirmed = false
    local claimed   = false
    local ranking   = false
    local idleSince = nil
    local deadline  = os.time() + MenuTimeout
    while IsInZone(SaucerZone) and CanTravel() and not IsBetweenAreas() and os.time() < deadline do
        if MenuOpen() and not HasTarget(Recordkeeper, false, id) then
            break
        end

        if IsAddonReady("SelectYesno") then
            idleSince = nil

            if selected and not confirmed then
                confirmed = true
                Execute("/callback SelectYesno true 0")
                DialogueTarget.prompt = false
            elseif not selected and not claimed and ranking then
                claimed                = true
                DialogueTarget.ranking = false
                Execute("/callback SelectYesno true 0")
            end
        elseif IsAddonReady("Talk") then
            talked    = true
            idleSince = nil
            Execute("/callback Talk true 0")
        elseif IsAddonReady("TripleTriadRanking") then
            idleSince = nil
            Execute(PlayTournament and not ranking and "/callback TripleTriadRanking true -2" or "/callback TripleTriadRanking true -1")
            ranking                = true
            DialogueTarget.ranking = not claimed
        elseif IsAddonReady("SelectString") then
            idleSince = nil

            if not selected then
                selected = true
                DialogueTarget.prompt = true
                Execute("/callback SelectString true 0")
            elseif not dismissed and (ranking or confirmed or ClaimTournamentPrizes) then
                dismissed = true
                Execute(PlayTournament and "/callback SelectString true 3" or "/callback SelectString true -1")
            end
        elseif IsPlayerAvailable() and not MenuOpen() and (confirmed or ranking or (ClaimTournamentPrizes and (selected or talked))) then
            idleSince = idleSince or os.time()
            if os.time() - idleSince >= SettleSeconds then
                ReleaseNpc()
                return true
            end
        else
            idleSince = nil
        end

        Wait(MenuDelay)
    end

    Echo(string.format("Could not confirm the Tournament Recordkeeper dialogue..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the Tournament Recordkeeper dialogue..!!", LogPrefix))
    return false
end

-------------------
--    Matches    --
-------------------

function PlayMatchesAgainst(name, matches, option)
    local id = InBattleHall() and ApproachNpc(name, OpponentRange)
    if not id or not InBattleHall() or not ValidDutyState() or not ReadyForTT() then
        Echo(string.format("Cannot challenge %s. Check the opponent and Saucy..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot challenge %s. Check the opponent and Saucy..!!", LogPrefix, name))
        return false
    end

    SaucyStarted = true

    if not SaucySetTriad(matches) then
        SaucyStarted = false
        Echo(string.format("Could not start Saucy Triple Triad..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start Saucy Triple Triad..!!", LogPrefix))
        return false
    end

    if not InBattleHall() or not IsPlayerAvailable() or SaucyIsTriadEnabled() ~= true or IsPlayingMiniGame() or MenuOpen() then
        Echo(string.format("Could not start a challenge against %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not start a challenge against %s..!!", LogPrefix, name))
        return false
    end

    if not OpenNpc(name, id, ChallengeRange) then
        return false
    end

    local played    = 0
    local playing   = false
    local deadline  = os.time() + math.max(MinimumTimeout, matches * MatchSeconds)
    local idleUntil = os.time() + StartTimeout
    local nextClick = 0
    local retryAt   = os.time() + ChallengeDelay
    local attempts  = 1
    while InBattleHall() and os.time() < deadline do
        local active = IsPlayingMiniGame()
        if active == nil then
            break
        end

        local occupied = IsOccupiedInQuestEvent()
        local menu     = MenuOpen()
        if active or menu or occupied then
            retryAt = nil
        end

        if (occupied or menu) and not IsAddonReady("SelectYesno") and not IsAddonReady("TripleTriadRanking") then
            idleUntil = math.max(idleUntil, os.time() + IdleTimeout)
        end

        if active then
            playing = true

            -- The last dialogue still counts as playing, and Saucy has already stopped by then.
            if IsAddonReady("Talk") and os.time() >= nextClick then
                Execute("/callback Talk true 0")
                nextClick = os.time() + MenuDelay
            end
        elseif playing then
            playing   = false
            played    = played + 1
            idleUntil = os.time() + IdleTimeout

            if played >= matches then
                break
            end
        elseif SaucyIsTriadEnabled() ~= true or os.time() >= idleUntil then
            break
        elseif retryAt and attempts < ChallengeTries and os.time() >= retryAt and IsPlayerAvailable() then
            if not ValidDutyState() or not HasTarget(name, false, id) or not OpenNpc(name, id, ChallengeRange) then
                break
            end

            attempts = attempts + 1
            retryAt  = os.time() + ChallengeDelay
        elseif os.time() >= nextClick then
            if MenuOpen() and not HasTarget(name, false, id) then
                break
            end

            if IsAddonReady("SelectIconString") then
                Execute("/callback SelectIconString true 0")
            elseif IsAddonReady("SelectString") then
                Execute(string.format("/callback SelectString true %d", option))
            elseif IsAddonReady("Talk") then
                Execute("/callback Talk true 0")
            end

            nextClick = os.time() + MenuDelay
        end

        Wait(PollDelay)
    end

    local finished = played == matches or (played > 0 and SaucyIsTriadEnabled() == false)
    if not StopSaucy() then
        return false
    end

    if not finished or not WaitForPlayer(LoadTimeout) or not InBattleHall() or IsPlayingMiniGame() or MenuOpen() then
        Echo(string.format("Could not confirm all matches against %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not confirm all matches against %s..!!", LogPrefix, name))
        return false
    end

    ReleaseNpc()
    return true
end

----------------
--    Duty    --
----------------

function BattleHall()
    for attempt = 1, QueueAttempts do
        if not CanQueue() then
            break
        end

        OfferVerified  = false
        QueueRequested = true
        if not DFQueueDuty(BattleHallDuty) then
            QueueRequested = false
            break
        end

        local observed  = false
        local verifyBy  = nil
        local submitted = os.time()
        local deadline  = submitted + QueueTimeout
        while os.time() < deadline do
            local state = DFGetQueueState()
            if IsBoundByDuty() or IsBetweenAreas() or state == "InContent" then
                QueueRequested = false

                if WaitUntil(InBattleHall, LoadTimeout, PollDelay) and WaitForPlayer(LoadTimeout) and InBattleHall() then
                    return true
                end

                break
            end

            if state == "None" and (observed or os.time() - submitted >= SubmitTimeout) then
                QueueRequested = false
                break
            end

            if state == "Pending" or state == "Queued" or state == "Ready" or state == "Accepted" then
                observed = true
            end

            if state == "Ready" and IsAddonReady("ContentsFinderConfirm") then
                OfferVerified = DFConfirmDuty(BattleHallZone, OfferVerified)
                verifyBy      = verifyBy or os.time() + SubmitTimeout
                if not OfferVerified and os.time() >= verifyBy then
                    QueueRequested = false
                    Echo(string.format("Could not verify the Battle Hall duty offer. Check Duty Finder..!!"), LogPrefix)
                    LogInfo(string.format("%s Could not verify the Battle Hall duty offer. Check Duty Finder..!!", LogPrefix))
                    return false
                end
            else
                OfferVerified = false
                verifyBy      = nil
            end

            Wait(PollDelay)
        end

        if not WithdrawQueue() then
            return false
        end

        if attempt < QueueAttempts and CanQueue() then
            LogDebug(string.format("%s Retrying Battle Hall registration..!!", LogPrefix))
            Wait(MenuDelay)
        else
            break
        end
    end

    Echo(string.format("Could not enter the Battle Hall..!!"), LogPrefix)
    LogInfo(string.format("%s Could not enter the Battle Hall..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunTT()
    if not SelectPlayMode() then
        return false
    end

    local plugins = type(SaucyIsTriadEnabled) == "function" and type(SaucySetTriad) == "function" and type(StartCollection) == "function" and type(EndCollection) == "function"
    local travel  = type(InteractTarget) == "function" and type(TravelWithRetry) == "function" and type(CanTravel) == "function" and type(WaitUntil) == "function"
    local duty    = type(DFConfirmDuty) == "function" and type(GetAddonTexts) == "function" and type(DFGetQueueState) == "function" and type(DFQueueDuty) == "function" and type(DFCancelQueue) == "function"
    if not plugins or not travel or not duty then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or IsDead() or IsBetweenAreas() or IsPlayingMiniGame() or MenuOpen() or IsAddonReady("ContentsFinderConfirm") or not ValidDutyState() or SaucyIsTriadEnabled() then
        Echo(string.format("Check player readiness, Saucy and the duty queue before starting TT..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, Saucy and the duty queue before starting TT..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not ReadyForTT() or not ValidDutyState() then
        Echo(string.format("Check that Saucy, navigation and Duty Finder are idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check that Saucy, navigation and Duty Finder are idle..!!", LogPrefix))
        return false
    end

    local entered = not InBattleHall()
    if entered then
        if (PlayTournament or ClaimTournamentPrizes) and not VisitRecordkeeper() then
            return false
        end

        if not BattleHall() then
            return false
        end
    end

    local completed = not PlayTournament or PlayMatchesAgainst(TournamentNpc, TournamentMatches, 1)
    if PlayRegular and (completed or (InBattleHall() and not SaucyStarted and ReadyForTT() and ValidDutyState())) then
        completed = PlayMatchesAgainst(RegularNpc, RegularMatches, 0) and completed
    end

    if not completed and (not entered or not InBattleHall() or SaucyStarted or not ReadyForTT()) then
        return false
    end

    if not InBattleHall() or not ReadyForTT() or not LeaveInstance() or not WaitForCondition("BoundByDuty", false, LoadTimeout) or not WaitForPlayer(LoadTimeout) or IsInZone(BattleHallZone) or IsBoundByDuty() or IsBetweenAreas() then
        Echo(string.format("Could not confirm leaving the Battle Hall..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm leaving the Battle Hall..!!", LogPrefix))
        return false
    end

    return completed
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("TT script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s TT script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunTT())

--============================== END =============================--
