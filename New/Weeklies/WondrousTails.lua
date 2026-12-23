--[=====[
[[SND Metadata]]
author: Mo
version: 2.5.0
description: Wondrous Tails - Complete eligible journal duties and automatically skip failed duties
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  EnableCollection:
    description: Collection with AutoDuty, RotationSolver and BossModReborn to enable during the run.
    default: "Weeklies"
  JournalOnly:
    description: Get or exchange the journal at Khloe without switching jobs or queuing duties.
    default: false
  ApproachDistance:
    description: In solo trials, approach to this many yalms from the enemy hitbox if combat has not started. Set to 0 to disable movement.
    default: 2
    min: 0
    max: 25
  EngageTimeout:
    description: Seconds to allow a solo trial to enter combat before leaving and skipping it.
    default: 60
    min: 20
    max: 300
  WeeklyBlacklist:
    description: Remember failures after duty entry for this character until Tuesday at 08:00 UTC. Disable to skip failures only during this run. Entry timeouts always apply to this run only.
    default: true
  Job:
    description: Job to switch to before the run, by gearset or job name as shown in the game. Leave empty to stay on the current job.
    default: "Warrior"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

EnableCollection = Config.Get("EnableCollection")
JournalOnly      = Config.Get("JournalOnly")
ApproachDistance = Config.Get("ApproachDistance")
EngageTimeout    = Config.Get("EngageTimeout")
WeeklyBlacklist  = Config.Get("WeeklyBlacklist")
Job              = Config.Get("Job")
LogPrefix        = "[WondrousTails]"

----------------------------
--    State Management    --
----------------------------

Started           = false
EntryWatch        = {}
CollectionStarted = false
PreviousSettings  = {}
RotationState     = { rotation = "off" }
KhloeSession      = nil
TrialTargetId     = nil
StartDeadline     = nil
CleanupReported   = false
ApproachTarget    = nil
FailedDuties      = {}
EntryTimeouts     = {}
BlacklistPath     = nil
BlacklistWeek     = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

CleanupTimeout   = 10
QueueRetry       = 5
StartTimeout     = 5
LoadTimeout      = 90
JobTimeout       = 10
TalkTimeout      = 60
EntryTimeout     = 300
PullDelay        = 10
PullInterval     = 5
ApproachPoll     = 0.2
ResetOffsetUtc   = 5 * 86400 + 8 * 3600
SecondsPerWeek   = 7 * 86400
ExitTimeout      = 90
TrialMinutes     = 60
DutyMinutes      = 90
JournalTimeout   = 10
PollSeconds      = 1

---------------
--    Run    --
---------------

TravelAttempts  = 3
KhloeRange      = 5
SupportLevelGap = 20
TrialTypes      = { [0] = true, [7] = true }
RaidTypes       = { [4] = true, [9] = true }
ApproachLimit   = 25
EngageLimits    = { min = 20, max = 300 }
JournalPlugins  = { "Lifestream", "vnavmesh" }
WaitPlugins     = { "AutoDuty", "BossModReborn", "RotationSolver", "SkipCutscene", "TextAdvance", "YesAlready", "Lifestream", "vnavmesh" }
Idyllshire      = 478
Khloe           = { Name = "Khloe Aliapoh", X = -19.97, Y = 211.0, Z = 0.53 }
MaxStickers     = 9
LastEntry       = 12

------------------
--    Duties    --
------------------

WondrousTailsDuties = {
    [0] = { -- extreme trials
        { instanceId = 20010, dutyId = 297,  dutyName = "The Howling Eye (Extreme)",               minLevel = 50 },
        { instanceId = 20009, dutyId = 296,  dutyName = "The Navel (Extreme)",                     minLevel = 50 },
        { instanceId = 20008, dutyId = 295,  dutyName = "The Bowl of Embers (Extreme)",            minLevel = 50 },
        { instanceId = 20012, dutyId = 364,  dutyName = "Thornmarch (Extreme)",                    minLevel = 50 },
        { instanceId = 20018, dutyId = 359,  dutyName = "The Whorleater (Extreme)",                minLevel = 50 },
        { instanceId = 20023, dutyId = 375,  dutyName = "The Striking Tree (Extreme)",             minLevel = 50 },
        { instanceId = 20025, dutyId = 378,  dutyName = "The Akh Afah Amphitheatre (Extreme)",     minLevel = 50 },
        { instanceId = 20013, dutyId = 348,  dutyName = "The Minstrel's Ballad: Ultima's Bane",    minLevel = 50 },
        { instanceId = 20034, dutyId = 447,  dutyName = "The Limitless Blue (Extreme)",            minLevel = 60 },
        { instanceId = 20032, dutyId = 446,  dutyName = "Thok ast Thok (Extreme)",                 minLevel = 60 },
        { instanceId = 20036, dutyId = 448,  dutyName = "The Minstrel's Ballad: Thordan's Reign",  minLevel = 60 },
        { instanceId = 20038, dutyId = 524,  dutyName = "Containment Bay S1T7 (Extreme)",          minLevel = 60 },
        { instanceId = 20040, dutyId = 566,  dutyName = "The Minstrel's Ballad: Nidhogg's Rage",   minLevel = 60 },
        { instanceId = 20042, dutyId = 577,  dutyName = "Containment Bay P1T6 (Extreme)",          minLevel = 60 },
        { instanceId = 20044, dutyId = 638,  dutyName = "Containment Bay Z1T9 (Extreme)",          minLevel = 60 },
        { instanceId = 20049, dutyId = 720,  dutyName = "Emanation (Extreme)",                     minLevel = 70 },
        { instanceId = 20058, dutyId = 811,  dutyName = "Hells' Kier (Extreme)",                   minLevel = 70 },
        { instanceId = 20054, dutyId = 762,  dutyName = "The Great Hunt (Extreme)",                minLevel = 70 },
        { instanceId = 20061, dutyId = 825,  dutyName = "The Wreath of Snakes (Extreme)",          minLevel = 70 },
        { instanceId = 20063, dutyId = 858,  dutyName = "The Dancing Plague (Extreme)",            minLevel = 80 },
        { instanceId = 20065, dutyId = 848,  dutyName = "The Crown of the Immaculate (Extreme)",   minLevel = 80 },
        { instanceId = 20067, dutyId = 885,  dutyName = "The Minstrel's Ballad: Hades's Elegy",    minLevel = 80 },
        { instanceId = 20069, dutyId = 912,  dutyName = "Cinder Drift (Extreme)",                  minLevel = 80 },
        { instanceId = 20070, dutyId = 913,  dutyName = "Memoria Misera (Extreme)",                minLevel = 80 },
        { instanceId = 20072, dutyId = 923,  dutyName = "The Seat of Sacrifice (Extreme)",         minLevel = 80 },
        { instanceId = 20074, dutyId = 935,  dutyName = "Castrum Marinum (Extreme)",               minLevel = 80 },
        { instanceId = 20076, dutyId = 951,  dutyName = "The Cloud Deck (Extreme)",                minLevel = 80 },
        { instanceId = 20078, dutyId = 996,  dutyName = "The Minstrel's Ballad: Hydaelyn's Call",  minLevel = 90 },
        { instanceId = 20081, dutyId = 993,  dutyName = "The Minstrel's Ballad: Zodiark's Fall",   minLevel = 90 },
        { instanceId = 20083, dutyId = 998,  dutyName = "The Minstrel's Ballad: Endsinger's Aria", minLevel = 90 },
        { instanceId = 20085, dutyId = 1072, dutyName = "Storm's Crown (Extreme)",                 minLevel = 90 },
        { instanceId = 20087, dutyId = 1096, dutyName = "Mount Ordeals (Extreme)",                 minLevel = 90 },
        { instanceId = 20090, dutyId = 1141, dutyName = "The Voidcast Dais (Extreme)",             minLevel = 90 },
        { instanceId = 20092, dutyId = 1169, dutyName = "The Abyssal Fracture (Extreme)",          minLevel = 90 }
    },
    [1] = { -- expansion cap dungeons
        { dutyName = "Dungeons (Lv. 100)", dutyId = 1266, minLevel = 100 } -- Underkeep
    },
    [4] = { -- normal raids
        { dutyName = "Binding Coil of Bahamut", dutyId = 241, minLevel = 50 },
        { dutyName = "Second Coil of Bahamut",  dutyId = 355, minLevel = 50 },
        { dutyName = "Final Coil of Bahamut",   dutyId = 193, minLevel = 50 },
        { dutyName = "Alexander: Gordias",      dutyId = 442, minLevel = 60 },
        { dutyName = "Alexander: Midas",        dutyId = 520, minLevel = 60 },
        { dutyName = "Alexander: The Creator",  dutyId = 580, minLevel = 60 },
        { dutyName = "Omega: Deltascape",       dutyId = 693, minLevel = 70 },
        { dutyName = "Omega: Sigmascape",       dutyId = 748, minLevel = 70 },
        { dutyName = "Omega: Alphascape",       dutyId = 798, minLevel = 70 },
        { dutyName = "Eden's Gate",             dutyId = 849, minLevel = 80 },
        { dutyName = "Eden's Verse",            dutyId = 903, minLevel = 80 },
        { dutyName = "Eden's Promise",          dutyId = 943, minLevel = 80 }, -- Eden's Promise: Litany
    },
    [5] = { -- leveling dungeons
        { dutyName = "Leveling Dungeons (Lv. 1-49)",              dutyId = 1331, minLevel = 15 }, -- The Aurum Vale (Duty Support remake, was 172)
        { dutyName = "Leveling Dungeons (Lv. 51-59/61-69/71-79)", dutyId = 1366, minLevel = 51 }, -- The Dusk Vigil (Duty Support remake, was 434)
        { dutyName = "Leveling Dungeons (Lv. 81-89/91-99)",       dutyId = 952,  minLevel = 81 }, -- The Tower of Zot
    },
    [6] = { -- expansion cap dungeons
        { dutyName = "High-level Dungeons (Lv. 50 & 60)", dutyId = 362,  minLevel = 50 },        -- Brayflox Longstop (Hard)
        { dutyName = "High-level Dungeons (Lv. 70 & 80)", dutyId = 1146, minLevel = 70 },        -- Ala Mhigo
        { dutyName = "High-level Dungeons (Lv. 90)",      dutyId = 973,  minLevel = 90 },        -- The Dead Ends
    },
    [7] = { -- ex trials
        { instanceId = 20008, dutyId = 295, dutyName = "Trials (Lv. 50-60)",  minLevel = 50 }, -- Bowl of Embers
        { instanceId = 20049, dutyId = 720, dutyName = "Trials (Lv. 70-100)", minLevel = 70 }  -- Emanation
    },
    [9] = { -- normal raids
        { dutyName = "Normal Raids (Lv. 50-60)",  dutyId = 241, minLevel = 50 },
        { dutyName = "Normal Raids (Lv. 70-100)", dutyId = 693, minLevel = 70 },
    },
}

---------------------
--    Blacklist    --
---------------------

Blacklisted = {
    [0] = {
        [20052] = true, -- The Jade Stoa
        [20047] = true, -- The Pool of Tribute
        [20056] = true, -- Tsukuyomi's Pain
    },
    [3] = { ["Treasure Dungeons"] = true },
    [4] = {
        ["Asphodelos: First to Fourth Circles"]  = true,
        ["Abyssos: Fifth to Eighth Circles"]     = true,
        ["Anabaseios: Ninth to Twelfth Circles"] = true,
    },
    [8] = {
        ["Alliance Raids (A Realm Reborn)"] = true,
        ["Alliance Raids (Heavensward)"]    = true,
        ["Alliance Raids (Stormblood)"]     = true,
        ["Alliance Raids (Shadowbringers)"] = true,
        ["Alliance Raids (Endwalker)"]      = true,
    },
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if RunCollection then
        Echo(string.format("Finish the active collection run before starting Wondrous Tails..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the active collection run before starting Wondrous Tails..!!", LogPrefix))
        return false
    end

    CollectionStarted = true

    local success, reason = StartCollection(EnableCollection, {
        unload  = not JournalOnly and "BossMod" or nil,
        waitFor = JournalOnly and JournalPlugins or WaitPlugins,
        timeout = LoadTimeout,
    })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function StopApproach()
    if ApproachTarget then
        PathStopIfStarted(ApproachTarget ~= nil)

        ApproachTarget = nil
    end
end

function ReleaseKhloe()
    local session = KhloeSession
    if session and session.interacted and IsAddonReady("Talk") then
        local deadline = os.time() + CleanupTimeout
        while os.time() < deadline and not IsBetweenAreas() and IsInZone(Idyllshire) and HasTarget(Khloe.Name, false, session.id) and IsAddonReady("Talk") and not IsAddonReady("SelectYesno") do
            Execute("/callback Talk true 0")
            Wait(PollSeconds)
        end
    end

    if session and not IsBetweenAreas() and IsInZone(Idyllshire) and HasTarget(Khloe.Name, false, session.id) then
        if session.interacted and not IsAddonReady("SelectYesno") and IsAddonReady("SelectString") then
            Execute("/callback SelectString true -1")
        end

        if session.owned and HasTarget(Khloe.Name, false, session.id) then
            ClearTarget()
        end
    end

    KhloeSession = nil
end

--- Checks whether AutoDuty has left idle
--- @return boolean started    true while AutoDuty is not idle
function AutoDutyStarted()
    return not AutoDutyIsIdle()
end

--- Withdraws the owned entry queue until it clears or the cleanup deadline expires
--- @return nil
function WithdrawDutyQueue()
    local deadline = os.time() + CleanupTimeout
    while EntryWatch.ownsQueue do
        local state = DFGetQueueState()
        if IsBoundByDuty() or state == "Accepted" or state == "InContent" or (state == "None" and not IsInDutyQueue()) then
            EntryWatch.ownsQueue = false
            return
        end

        local now = os.time()
        if now >= deadline then
            return
        end

        if now >= (EntryWatch.nextCancel or 0) and not IsBetweenAreas() and (state == "Pending" or state == "Queued" or state == "Ready") then
            EntryWatch.nextCancel = now + QueueRetry
            DFCancelQueue()
        else
            Wait(PollSeconds)
        end
    end
end

function StopDuty()
    StopApproach()

    if TrialTargetId and not IsBetweenAreas() and HasTarget(nil, false, TrialTargetId) then
        ClearTarget()
    end

    TrialTargetId = nil

    if Started then
        local remaining = StartDeadline and StartDeadline - os.time() or 0
        if not AutoDutyIsIdle() or (remaining > 0 and WaitUntil(AutoDutyStarted, remaining, ApproachPoll)) then
            AutoDutyStop()
            Started = not WaitUntil(AutoDutyIsIdle, CleanupTimeout, ApproachPoll)
        else
            Started = false
        end

        StartDeadline = nil
    end

    if EntryWatch.ownsQueue then
        WithdrawDutyQueue()
    end

    local stopped = true
    if RotationState.rotationPending or RotationState.rotation ~= "off" then
        stopped = RotationSolverSetModeWithState(RotationState, "off", ApproachPoll)
    end

    local restored = not next(PreviousSettings) or (AutoDutyIsIdle() and AutoDutyRestoreSettings(PreviousSettings))
    if Started or EntryWatch.ownsQueue or not stopped or not restored then
        if not CleanupReported then
            CleanupReported = true
            Echo(string.format("Could not confirm cleanup. Check AutoDuty, RotationSolver and the duty queue..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm cleanup. Check AutoDuty, RotationSolver and the duty queue..!!", LogPrefix))
        end

        return false
    end

    CleanupReported = false
    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    ReleaseKhloe()
    StopDuty()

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

function DialogueOpen()
    return IsAddonReady("Talk") or IsAddonReady("SelectString") or IsAddonReady("SelectYesno")
end

function CanStartDuty()
    if not CanTravel() or not IsOutsideDuty() or not IsPlayerAvailable() or IsPlayerCasting() or DialogueOpen() or IsAddonReady("ContentsFinderConfirm") or not IsMovementIdle() then
        Echo(string.format("Check player readiness, movement, dialogue and the duty queue..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, movement, dialogue and the duty queue..!!", LogPrefix))
        return false
    end

    if not JournalOnly and (not AutoDutyIsIdle() or RotationSolverIsActive() ~= false) then
        Echo(string.format("Check that AutoDuty and RotationSolver are idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check that AutoDuty and RotationSolver are idle..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareWondrousTails()
    local missingCommon = type(LifestreamAbort) ~= "function" or type(IsMovementIdle) ~= "function" or type(PathIsIdle) ~= "function" or type(IsPlayerMoving) ~= "function" or type(WaitForPlayer) ~= "function" or type(WaitForNavMesh) ~= "function" or type(TravelWithRetry) ~= "function" or type(IsOutsideDuty) ~= "function" or type(CanTravel) ~= "function" or type(InteractTarget) ~= "function" or type(StartCollection) ~= "function" or type(EndCollection) ~= "function" or type(WaitUntil) ~= "function"
    local missingCombat = type(IsOnJob) ~= "function" or type(SwitchJob) ~= "function" or type(RotationSolverChangeMode) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(RotationSolverSetModeWithState) ~= "function" or type(PathfindAndMoveTo) ~= "function" or type(PathStopIfStarted) ~= "function"
    local missingDuty   = type(MatchesDuty) ~= "function" or type(WaitForDutyRelease) ~= "function" or type(DutyDeadline) ~= "function" or type(AutoDutyGetConfig) ~= "function" or type(AutoDutySetConfig) ~= "function" or type(AutoDutyApplySetting) ~= "function" or type(AutoDutyRestoreSettings) ~= "function" or type(AutoDutyIsNavigating) ~= "function" or type(AutoDutyIsRunning) ~= "function" or type(AutoDutyIsIdle) ~= "function" or type(AutoDutyIsStopped) ~= "function" or type(AutoDutyRun) ~= "function" or type(AutoDutyStop) ~= "function" or type(IsInDutyQueue) ~= "function" or type(DFCancelQueue) ~= "function"
    if missingCommon or (not JournalOnly and (missingCombat or missingDuty)) then
        Echo(string.format("Refresh the MoLib dependency in SND before starting Wondrous Tails..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting Wondrous Tails..!!", LogPrefix))
        return false
    end

    if type(EnableCollection) ~= "string" or not EnableCollection:find("%S") or EnableCollection:find("%c") or type(JournalOnly) ~= "boolean" then
        Echo(string.format("Check EnableCollection and JournalOnly before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check EnableCollection and JournalOnly before starting..!!", LogPrefix))
        return false
    end

    if not JournalOnly and (type(WeeklyBlacklist) ~= "boolean" or (Job ~= nil and type(Job) ~= "string") or type(ApproachDistance) ~= "number" or not (ApproachDistance >= 0 and ApproachDistance <= ApproachLimit) or type(EngageTimeout) ~= "number" or not (EngageTimeout >= EngageLimits.min and EngageTimeout <= EngageLimits.max)) then
        Echo(string.format("Check Job, WeeklyBlacklist, ApproachDistance and EngageTimeout..!!"), LogPrefix)
        LogInfo(string.format("%s Check Job, WeeklyBlacklist, ApproachDistance and EngageTimeout..!!", LogPrefix))
        return false
    end

    if not IsOutsideDuty() or not CanTravel() or DialogueOpen() or IsAddonReady("ContentsFinderConfirm") then
        Echo(string.format("Leave any duty or queue and close open dialogue before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Leave any duty or queue and close open dialogue before starting..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before starting Wondrous Tails..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting Wondrous Tails..!!", LogPrefix))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    if JournalOnly or not Job or not Job:find("%S") then
        return true
    end

    if not SwitchJob(Job, JobTimeout) or not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Could not confirm the job for Wondrous Tails. Check the Job setting..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the job for Wondrous Tails. Check the Job setting..!!", LogPrefix))
        return false
    end

    return CanStartDuty()
end

----------------
--    Move    --
----------------

function GoToKhloe()
    if not TravelWithRetry("Idyllshire", Idyllshire, LogPrefix, { attempts = TravelAttempts, readyTimeout = LoadTimeout, canContinue = CanTravel }) then
        Echo(string.format("Could not reach Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach Idyllshire..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not IsInZone(Idyllshire) or not PathIsIdle() then
        Echo(string.format("Player or navigation unavailable before moving to Khloe..!!"), LogPrefix)
        LogInfo(string.format("%s Player or navigation unavailable before moving to Khloe..!!", LogPrefix))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    if not WaitForNavMesh(LoadTimeout) or not IsInZone(Idyllshire) or not CanTravel() or LifestreamIsBusy() or DialogueOpen() or not MoveTo(Khloe.X, Khloe.Y, Khloe.Z) or not WaitForPlayer(LoadTimeout) or not IsInZone(Idyllshire) then
        Echo(string.format("Could not reach Khloe in Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach Khloe in Idyllshire..!!", LogPrefix))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    return true
end

-------------------
--    Journal    --
-------------------

function ReadableJournal(bingo)
    if not bingo or type(bingo.HasWeeklyBingoJournal) ~= "boolean" then
        return false
    end

    if not bingo.HasWeeklyBingoJournal or bingo.IsWeeklyBingoExpired == true then
        return true
    end

    local stickers = bingo.WeeklyBingoNumPlacedStickers
    return bingo.IsWeeklyBingoExpired == false and type(stickers) == "number" and stickers >= 0 and stickers <= MaxStickers and stickers % 1 == 0
end

function JournalReady()
    local bingo = Player and Player.Bingo
    return ReadableJournal(bingo) and bingo.HasWeeklyBingoJournal and not bingo.IsWeeklyBingoExpired and bingo.WeeklyBingoNumPlacedStickers < MaxStickers
end

function PrepareJournal()
    if JournalReady() then
        return true
    end

    if not ReadableJournal(Player and Player.Bingo) or DialogueOpen() then
        Echo(string.format("Check the journal and close any open dialogue before speaking to Khloe..!!"), LogPrefix)
        LogInfo(string.format("%s Check the journal and close any open dialogue before speaking to Khloe..!!", LogPrefix))
        return false
    end

    if not GoToKhloe() then
        return false
    end

    if JournalReady() then
        return true
    end

    local npc = Entity and Entity.GetEntityByName(Khloe.Name)
    local id  = npc and npc.EntityId
    if not npc or npc.Name ~= Khloe.Name or type(id) ~= "number" or id <= 0 or not IsInZone(Idyllshire) then
        Echo(string.format("Could not identify Khloe in Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not identify Khloe in Idyllshire..!!", LogPrefix))
        return false
    end

    KhloeSession = { id = id, owned = not HasTarget(Khloe.Name, false, id) }

    if (KhloeSession.owned and not Target(Khloe.Name, nil, nil, false)) or not HasTarget(Khloe.Name, false, id) or not IsInZone(Idyllshire) then
        Echo(string.format("Could not target Khloe..!!"), LogPrefix)
        LogInfo(string.format("%s Could not target Khloe..!!", LogPrefix))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    KhloeSession.interacted = true

    if not InteractTarget(Khloe.Name, id, KhloeRange) then
        KhloeSession.interacted = false
        Echo(string.format("Could not interact with Khloe..!!"), LogPrefix)
        LogInfo(string.format("%s Could not interact with Khloe..!!", LogPrefix))
        return false
    end

    local deadline  = os.time() + TalkTimeout
    local selected  = false
    local handingIn = false
    repeat
        local bingo = Player and Player.Bingo
        if not CanTravel() or IsBetweenAreas() or not IsInZone(Idyllshire) or IsAddonReady("SelectYesno") or (DialogueOpen() and not HasTarget(Khloe.Name, false, id)) then
            break
        end

        if not IsOccupiedInQuestEvent() and not DialogueOpen() and IsPlayerAvailable() then
            if JournalReady() then
                ReleaseKhloe()
                return true
            end

            if handingIn and bingo and bingo.HasWeeklyBingoJournal == false then
                ReleaseKhloe()
                LogInfo(string.format("%s Handed the completed journal to Khloe..!!", LogPrefix))
                return true, true
            end
        end

        if not selected and ReadableJournal(bingo) and IsAddonReady("SelectString") then
            local expired = bingo.HasWeeklyBingoJournal and bingo.IsWeeklyBingoExpired
            handingIn     = bingo.HasWeeklyBingoJournal and not expired and bingo.WeeklyBingoNumPlacedStickers >= MaxStickers
            Execute(string.format("/callback SelectString true %d", expired and 1 or 0))
            selected = true
        elseif IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
        end

        Wait(PollSeconds)
    until os.time() >= deadline

    Echo(string.format("Could not confirm a usable journal from Khloe. Check the dialogue and rewards..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm a usable journal from Khloe. Check the dialogue and rewards..!!", LogPrefix))
    return false
end

function FindDuty(row)
    if not row or row.Type == nil then
        return nil, false, true
    end

    local taskType = row.Type
    local key      = row.Data
    if taskType ~= 0 then
        local description = row.Text and row.Text.Description
        key               = description and tostring(description)
        if WondrousTailsDuties[taskType] and (not key or not key:find("%S")) then
            return nil, false, true
        end
    elseif key == nil then
        return nil, false, true
    end

    local blocked = Blacklisted[taskType]
    if blocked and blocked[key] then
        return nil, true
    end

    local duties = WondrousTailsDuties[taskType]
    if duties then
        for _, duty in ipairs(duties) do
            if (taskType == 0 and duty.instanceId == key) or (taskType ~= 0 and duty.dutyName == key) then
                return duty
            end
        end
    end

    return nil
end

--------------------
--    Failures    --
--------------------

function LoadFailedDuties()
    if not WeeklyBlacklist then
        return
    end

    local directory = Svc and Svc.PluginInterface and Svc.PluginInterface.ConfigDirectory
    local character = Svc and Svc.PlayerState and Svc.PlayerState.ContentId
    if not directory or not directory.FullName or not tostring(directory.FullName):find("%S") or not character or not tostring(character):match("^%d+$") or tostring(character) == "0" or not io or not io.open then
        Echo(string.format("Weekly blacklist unavailable. Skipping failed duties for this run only..!!"), LogPrefix)
        LogInfo(string.format("%s Weekly blacklist unavailable. Skipping failed duties for this run only..!!", LogPrefix))
        return
    end

    BlacklistWeek = math.floor((os.time() - ResetOffsetUtc) / SecondsPerWeek)
    BlacklistPath = string.format("%s/WondrousTails-%s.txt", directory.FullName, tostring(character))

    local file = io.open(BlacklistPath, "r")
    if not file then
        return
    end

    if tonumber(file:read("*l")) == BlacklistWeek then
        for line in file:lines() do
            local dutyId = tonumber(line)
            if dutyId then
                FailedDuties[dutyId] = true
            end
        end
    end

    file:close()
end

function SaveFailedDuties()
    if not BlacklistPath or math.floor((os.time() - ResetOffsetUtc) / SecondsPerWeek) ~= BlacklistWeek then
        return
    end

    local file = io.open(BlacklistPath, "w")
    if file then
        local lines = { tostring(BlacklistWeek) }
        for dutyId in pairs(FailedDuties) do
            table.insert(lines, tostring(dutyId))
        end

        local saved = file:write(table.concat(lines, "\n"))
        if file:close() and saved then
            return
        end
    end

    BlacklistPath = nil
    Echo(string.format("Could not save the blacklist. Skipping failed duties for this run only..!!"), LogPrefix)
    LogInfo(string.format("%s Could not save the blacklist. Skipping failed duties for this run only..!!", LogPrefix))
end

function BlacklistDuty(duty, reason)
    FailedDuties[duty.dutyId] = true
    SaveFailedDuties()
    Echo(string.format("Skipping %s. %s..!!", duty.dutyName, reason), LogPrefix)
    LogInfo(string.format("%s Skipping %s. %s..!!", LogPrefix, duty.dutyName, reason))
end

-----------------
--    Trial    --
-----------------

function HasCredit(index)
    local bingo = Player and Player.Bingo
    if ReadableJournal(bingo) and bingo.HasWeeklyBingoJournal and not bingo.IsWeeklyBingoExpired then
        local status = bingo:GetWeeklyBingoTaskStatus(index)
        return status == WeeklyBingoTaskStatus.Claimable or status == WeeklyBingoTaskStatus.Claimed
    end

    return false
end

function IsTrialTarget(target)
    return target and target.EntityId and target.EntityId ~= 0 and target.IsHostile and target.IsTargetable and (target.CurrentHp or 0) > 0
end

function GetApproachPoint(position, goal, ratio)
    local x = goal.X + (position.X - goal.X) * ratio
    local y = goal.Y + (position.Y - goal.Y) * ratio
    local z = goal.Z + (position.Z - goal.Z) * ratio
    return x, y, z
end

function ApproachTrialTarget(target)
    if ApproachDistance == 0 or ApproachTarget or not Player or IsPlayerMoving() or not PathIsIdle() then
        return
    end

    local position = GetPlayerPosition()
    local goal     = target.Position
    if not position or not goal or not goal.X or not goal.Y or not goal.Z or not target.EntityId or target.EntityId == 0 then
        return
    end

    local distance = GetDistanceToPoint(goal.X, goal.Y, goal.Z)
    local reach    = ApproachDistance + (target.HitboxRadius or 0)
    if distance <= reach or distance == math.huge then
        return
    end

    local x, y, z = GetApproachPoint(position, goal, reach / distance)
    if PathfindAndMoveTo(x, y, z, false) then
        ApproachTarget = target.EntityId
    end
end

function CheckApproach()
    local target = Entity and Entity.Target
    if not IsTrialTarget(target) or target.EntityId ~= ApproachTarget or not target.Position or not target.Position.X or not target.Position.Y or not target.Position.Z or GetPartyCount() > 1 then
        StopApproach()
        return
    end

    local distance = GetDistanceToPoint(target.Position.X, target.Position.Y, target.Position.Z)
    if distance == math.huge or distance <= ApproachDistance + (target.HitboxRadius or 0) then
        StopApproach()
    elseif PathIsIdle() then
        ApproachTarget = nil
    end
end

function TryEngage()
    local target = Entity and Entity.Target
    if not IsTrialTarget(target) then
        Execute("/targetenemy")
        target = Entity and Entity.Target

        if IsTrialTarget(target) then
            TrialTargetId = target.EntityId
        end
    end

    if not IsTrialTarget(target) or IsInCombat() or GetPartyCount() > 1 then
        return
    end

    local targetId = target.EntityId

    if RotationState.rotation == "off" and not RotationSolverSetModeWithState(RotationState, "auto", ApproachPoll) then
        return "Could not start RotationSolver"
    end

    local current = Entity and Entity.Target
    if IsTrialTarget(current) and current.EntityId == targetId and IsBoundByDuty() and not IsBetweenAreas() and not IsInCombat() and GetPartyCount() <= 1 then
        ApproachTrialTarget(current)
    end
end

function CheckTrial(trial, index)
    if IsInCombat() then
        StopApproach()
        trial.engaged = true
        return
    end

    if trial.engaged or IsDead() or IsOccupiedInCutScene() or not IsPlayerAvailable() or not Svc or not Svc.DutyState or not Svc.DutyState.IsDutyStarted or HasCredit(index) then
        StopApproach()
        trial.readyAt = nil
        return
    end

    if ApproachTarget then
        CheckApproach()
        if not ApproachTarget then
            trial.nextPull = os.time() + PullInterval
        end
    end

    local now     = os.time()
    trial.readyAt = trial.readyAt or now
    if GetPartyCount() <= 1 and now - trial.readyAt >= EngageTimeout then
        return "Combat did not start"
    end

    if now - trial.readyAt >= PullDelay and now >= trial.nextPull and GetPartyCount() <= 1 then
        trial.nextPull = now + PullInterval
        return TryEngage()
    end
end

--------------------
--    Recovery    --
--------------------

function RecoverDuty(index, duty, reason, watch)
    if EntryWatch.ownsQueue then
        EntryTimeouts[duty.dutyId] = true
        Echo(string.format("Entry timed out for %s. Skipping it for this run only..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Entry timed out for %s. Skipping it for this run only..!!", LogPrefix, duty.dutyName))
    elseif not HasCredit(index) then
        BlacklistDuty(duty, reason)
    end

    local stopped = StopDuty()
    if not WaitForDutyRelease(watch or EntryWatch, duty.dutyName, LogPrefix, duty.dutyId) then
        Echo(string.format("Could not confirm a safe exit from %s. Ending Wondrous Tails..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not confirm a safe exit from %s. Ending Wondrous Tails..!!", LogPrefix, duty.dutyName))
        return false
    end

    return stopped or StopDuty()
end

----------------
--    Duty    --
----------------

function GetDutyMode(taskType, duty)
    if TrialTypes[taskType] then
        return "Trial"
    elseif RaidTypes[taskType] then
        return "Raid"
    elseif Player.Job.Level - duty.minLevel < SupportLevelGap then
        return "Support"
    end

    return "Regular"
end

function ConfigureDuty(duty, dutyMode)
    local unsynced = tostring(dutyMode ~= "Support")
    local mode     = AutoDutyGetConfig("Meta.DutyModeEnum")
    local sync     = AutoDutyGetConfig("Meta.Unsynced")
    if type(mode) ~= "string" or not mode:find("%S") or type(sync) ~= "string" or (sync:lower() ~= "true" and sync:lower() ~= "false") then
        Echo(string.format("Could not read AutoDuty settings for %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not read AutoDuty settings for %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    if not AutoDutyApplySetting(PreviousSettings, "Meta.Unsynced", unsynced) then
        Echo(string.format("Could not apply the AutoDuty sync setting for %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not apply the AutoDuty sync setting for %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    if not CanStartDuty() then
        return false
    end

    local applied     = AutoDutyApplySetting(PreviousSettings, "Meta.DutyModeEnum", dutyMode)
    local appliedSync = AutoDutyGetConfig("Meta.Unsynced")
    if not applied or type(appliedSync) ~= "string" or appliedSync:lower() ~= unsynced then
        Echo(string.format("Could not apply AutoDuty settings for %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not apply AutoDuty settings for %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    return true
end

function WaitForEntry(duty)
    local sawDuty  = false
    local deadline = os.time() + EntryTimeout
    while os.time() <= deadline do
        sawDuty = sawDuty or IsBoundByDuty()
        if MatchesDuty(EntryWatch, duty.dutyId) then
            EntryWatch.ownsQueue = false
            StartDeadline        = nil
            return true, true
        end

        if os.time() >= deadline then
            break
        end

        Wait(PollSeconds)
    end

    if sawDuty or IsBoundByDuty() or IsBetweenAreas() then
        if sawDuty or IsBoundByDuty() then
            EntryWatch.ownsQueue = false
        end

        Echo(string.format("Could not confirm entry into %s. Check the current duty..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not confirm entry into %s. Check the current duty..!!", LogPrefix, duty.dutyName))
        return false
    end

    return true, false
end

function WaitForExit(index, duty, dutyMode)
    local watch        = { limit = dutyMode == "Trial" and TrialMinutes or DutyMinutes, contentId = EntryWatch.contentId, contentType = EntryWatch.contentType }
    local trial        = { engaged = false, nextPull = 0 }
    local exitDeadline = nil
    local deadline     = DutyDeadline(watch)

    while true do
        local active = not AutoDutyIsIdle()
        if not active and IsOutsideDuty() and not IsInZone(duty.dutyId) then
            Started = false
            return true
        end

        if os.time() >= deadline then
            return RecoverDuty(index, duty, "Duty time limit and margin expired", watch)
        end

        if MatchesDuty(watch, duty.dutyId) then
            if IsDead() and GetPartyCount() <= 1 and not HasCredit(index) then
                return RecoverDuty(index, duty, "Defeated during the duty", watch)
            end

            if dutyMode == "Trial" then
                local reason = CheckTrial(trial, index)
                if reason then
                    return RecoverDuty(index, duty, reason, watch)
                end
            end

            if not active then
                exitDeadline = exitDeadline or os.time() + ExitTimeout
                if os.time() >= exitDeadline then
                    return RecoverDuty(index, duty, "AutoDuty stopped inside the duty", watch)
                end
            else
                exitDeadline = nil
            end
        else
            StopApproach()
            trial.readyAt = nil
            exitDeadline  = nil
        end

        Wait(ApproachTarget and ApproachPoll or PollSeconds)

        if not watch.measured then
            deadline = DutyDeadline(watch)
        end
    end
end

function ConfirmEntry(index, duty)
    local deadline = os.time() + JournalTimeout
    repeat
        if HasCredit(index) then
            if FailedDuties[duty.dutyId] then
                FailedDuties[duty.dutyId] = nil
                SaveFailedDuties()
            end

            LogInfo(string.format("%s Confirmed entry %d for %s..!!", LogPrefix, index + 1, duty.dutyName))
            return true, true
        end

        Wait(PollSeconds)
    until os.time() >= deadline

    if not JournalReady() or Player.Bingo:GetWeeklyBingoTaskStatus(index) ~= WeeklyBingoTaskStatus.Open then
        Echo(string.format("Could not read journal credit after %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not read journal credit after %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    if not FailedDuties[duty.dutyId] then
        BlacklistDuty(duty, "No journal credit received")
    end

    return true, false
end

function RunDuty(index, taskType, duty)
    if not CanStartDuty() then
        return false
    end

    if not Player or not Player.Job or type(Player.Job.Level) ~= "number" or Player.Job.Level < duty.minLevel or not IsOnJob(Job) then
        Echo(string.format("Check the current job and level before %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Check the current job and level before %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    local dutyMode = GetDutyMode(taskType, duty)
    if not ConfigureDuty(duty, dutyMode) then
        return false
    end

    if not CanStartDuty() then
        return false
    end

    local bingo = Player and Player.Bingo
    local row   = JournalReady() and bingo:GetWeeklyBingoOrderDataRow(index)
    if not IsOnJob(Job) or not row or row.Type ~= taskType or FindDuty(row) ~= duty or bingo:GetWeeklyBingoTaskStatus(index) ~= WeeklyBingoTaskStatus.Open then
        Echo(string.format("Check the job and journal before starting %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Check the job and journal before starting %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    LogInfo(string.format("%s Starting entry %d for %s in %s mode..!!", LogPrefix, index + 1, duty.dutyName, dutyMode))
    StartDeadline   = os.time() + StartTimeout
    Started         = true
    EntryWatch      = { ownsQueue = true }
    AutoDutyRun(duty.dutyId, 1, true)

    local success, entered = WaitForEntry(duty)
    if not success then
        return false
    end

    if not entered then
        if not RecoverDuty(index, duty) then
            return false
        end
    elseif not WaitForExit(index, duty, dutyMode) then
        return false
    end

    if not StopDuty() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or IsDead() or not IsOutsideDuty() then
        Echo(string.format("Could not confirm player readiness after %s..!!", duty.dutyName), LogPrefix)
        LogInfo(string.format("%s Could not confirm player readiness after %s..!!", LogPrefix, duty.dutyName))
        return false
    end

    if not entered then
        return true, false
    end

    return ConfirmEntry(index, duty)
end

-------------------
--    Entries    --
-------------------

function RunEntries()
    local unsupported = 0
    local unresolved  = 0
    local blocked     = 0
    local lowLevel    = 0
    local attempted   = 0
    local confirmed   = 0

    -- Entries 14 to 16 cover raids and PvP outside the solo list.
    for index = 0, LastEntry do
        local bingo = Player and Player.Bingo
        if not ReadableJournal(bingo) or not bingo.HasWeeklyBingoJournal or bingo.IsWeeklyBingoExpired then
            Echo(string.format("The Wondrous Tails journal is missing or expired..!!"), LogPrefix)
            LogInfo(string.format("%s The Wondrous Tails journal is missing or expired..!!", LogPrefix))
            return false
        end

        if bingo.WeeklyBingoNumPlacedStickers >= MaxStickers then
            break
        end

        local status = bingo:GetWeeklyBingoTaskStatus(index)
        if status ~= WeeklyBingoTaskStatus.Open and status ~= WeeklyBingoTaskStatus.Claimed and status ~= WeeklyBingoTaskStatus.Claimable then
            Echo(string.format("Could not read journal entry %d..!!", index + 1), LogPrefix)
            LogInfo(string.format("%s Could not read journal entry %d..!!", LogPrefix, index + 1))
            return false
        end

        if status == WeeklyBingoTaskStatus.Open then
            local row                           = bingo:GetWeeklyBingoOrderDataRow(index)
            local duty, blacklisted, unreadable = FindDuty(row)
            if unreadable then
                unresolved = unresolved + 1
                LogInfo(string.format("%s Could not read the duty for entry %d..!!", LogPrefix, index + 1))
            elseif blacklisted or (duty and (FailedDuties[duty.dutyId] or EntryTimeouts[duty.dutyId])) then
                blocked = blocked + 1
                LogInfo(string.format("%s Skipping blacklisted entry %d..!!", LogPrefix, index + 1))
            elseif not duty then
                unsupported = unsupported + 1
                LogInfo(string.format("%s Unsupported entry %d, type %s, data %s, text %s..!!", LogPrefix, index + 1, tostring(row and row.Type), tostring(row and row.Data), tostring(row and row.Text and row.Text.Description)))
            elseif Player.Job and type(Player.Job.Level) == "number" and Player.Job.Level < duty.minLevel then
                lowLevel = lowLevel + 1
                LogInfo(string.format("%s Skipping %s, requires level %d..!!", LogPrefix, duty.dutyName, duty.minLevel))
            else
                attempted = attempted + 1
                local success, credited = RunDuty(index, row.Type, duty)
                if not success then
                    return false
                end

                if credited then
                    confirmed = confirmed + 1
                end
            end
        end
    end

    if attempted > confirmed then
        Echo(string.format("Confirmed %d of %d duties. Check the skipped duties before retrying..!!", confirmed, attempted), LogPrefix)
        LogInfo(string.format("%s Confirmed %d of %d duties. Check the skipped duties before retrying..!!", LogPrefix, confirmed, attempted))
        return false
    end

    if unresolved > 0 then
        Echo(string.format("Could not resolve %d journal entries. Unsupported %d, blacklisted %d, below level %d..!!", unresolved, unsupported, blocked, lowLevel), LogPrefix)
        LogInfo(string.format("%s Could not resolve %d journal entries. Unsupported %d, blacklisted %d, below level %d..!!", LogPrefix, unresolved, unsupported, blocked, lowLevel))
        return false
    end

    if confirmed == 0 then
        LogInfo(string.format("%s Nothing to do. Unsupported %d, blacklisted %d, below level %d..!!", LogPrefix, unsupported, blocked, lowLevel))
        return true
    end

    LogInfo(string.format("%s Confirmed %d of %d attempts. Unsupported %d, blacklisted %d, below level %d..!!", LogPrefix, confirmed, attempted, unsupported, blocked, lowLevel))
    return true
end

----------------
--    Main    --
----------------

function RunWondrousTails()
    if not PrepareWondrousTails() then
        return false
    end

    local ready, handedIn = PrepareJournal()
    if not ready then
        return false
    end

    if handedIn or JournalOnly then
        return true
    end

    if not WaitForPlayer(LoadTimeout) or not Player or not Player.Job or type(Player.Job.Level) ~= "number" or Player.Job.Level <= 0 then
        Echo(string.format("Could not confirm the current job level..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the current job level..!!", LogPrefix))
        return false
    end

    LoadFailedDuties()
    return RunEntries()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("WondrousTails script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s WondrousTails script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunWondrousTails())

--============================== END =============================--
