--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Chocobo Racing - A barebones script for weeklies
plugin_dependencies:
- SkipCutscene
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  RunsToPlay:
    description: Total number of races, including races already played.
    default: 20
    min: 1
  RunsPlayed:
    description: Races already completed. Cannot exceed RunsToPlay.
    default: 0
    min: 0
  SuperSprint:
    description: Use Super Sprint ability during races.
    default: true

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

RunsToPlay  = Config.Get("RunsToPlay")
RunsPlayed  = Config.Get("RunsPlayed")
SuperSprint = Config.Get("SuperSprint")
Collection  = "Weeklies"
WaitPlugins = { "SkipCutscene" }
LogPrefix   = "[ChocoboRacing]"

----------------------------
--    State Management    --
----------------------------

QueueRequested = false
HoldingA       = false

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

RaceRoulette  = 22 -- Sagolii Road (No Rewards)
SubmitTimeout = 5
QueueTimeout  = 300
ResultTimeout = 500
LoadTimeout   = 60
PollSeconds   = 1

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins })
    if not success then
        return false, string.format("Could not switch to %s: %s..!!", Collection, reason)
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function ReleaseA()
    if HoldingA then
        Execute("/release A")
        HoldingA = false
    end
end

function WithdrawRace()
    if not QueueRequested then
        return
    end

    QueueRequested = false
    if not IsChocoboRacing() and DFCancelQueue() then
        LogInfo(string.format("%s Requested withdrawal from Duty Finder.", LogPrefix))
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    ReleaseA()
    WithdrawRace()

    if not EndCollection() then
        Echo("Could not restore the previous collections..!!", LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function IsChocoboRacing()
    return Svc.Condition[CharacterCondition.chocoboRacing]
end

function CanQueueRace()
    if not WaitForPlayer(LoadTimeout) then
        return false, "Player unavailable, skipping Chocobo Racing..!!"
    end

    if not DFGetQueueState or not DFCancelQueue then
        return false, "Refresh the MoLib dependency before starting Chocobo Racing..!!"
    end

    local state = DFGetQueueState()
    if state == "Unavailable" then
        return false, "Duty Finder queue state unavailable..!!"
    end

    if state ~= "None" or IsBetweenAreas() or IsBoundByDuty() or IsInDutyQueue() or IsChocoboRacing() or IsAddonReady("ContentsFinderConfirm") then
        return false, "Leave the current duty or queue before starting Chocobo Racing..!!"
    end

    if IsAddonReady("RaceChocoboResult") then
        return false, "Close the previous Chocobo Racing result before starting..!!"
    end

    return true
end

----------------
--    Main    --
----------------

function DutyFinder()
    local ready, reason = CanQueueRace()
    if not ready then
        return false, reason
    end

    LogInfo(string.format("%s Starting race %d/%d.", LogPrefix, RunsPlayed + 1, RunsToPlay))
    if DFGetQueueState() ~= "None" or DFQueueRoulette(RaceRoulette) == false then
        return false, "Could not submit the Chocobo Racing queue request..!!"
    end

    QueueRequested = true

    local startTime = os.time()
    local observed  = false
    while not IsChocoboRacing() do
        local state   = DFGetQueueState()
        local elapsed = os.time() - startTime
        if state == "Accepted" or state == "InContent" or IsBetweenAreas() or IsBoundByDuty() then
            QueueRequested = false
        elseif QueueRequested and state == "Unavailable" then
            return false, "Lost the queue status. Check Duty Finder..!!"
        elseif QueueRequested and state == "None" and (observed or elapsed >= SubmitTimeout) then
            QueueRequested = false
            return false, "The Chocobo Racing queue ended before entry..!!"
        elseif state == "Pending" or state == "Queued" or state == "Ready" then
            observed = true
        end

        if elapsed >= QueueTimeout then
            WithdrawRace()
            return false, "Timed out entering Chocobo Racing. Check Duty Finder..!!"
        end

        if QueueRequested and state == "Ready" and IsAddonReady("ContentsFinderConfirm") then
            Execute("/click ContentsFinderConfirm Commence")
        end
        Wait(PollSeconds)
    end

    QueueRequested = false
    return true
end

function CanSendRaceInput()
    return IsChocoboRacing() and not IsBetweenAreas() and not IsOccupiedInCutScene() and not IsAddonReady("RaceChocoboResult")
end

function PlayRace()
    local deadline = os.time() + LoadTimeout
    local readyAt
    while IsChocoboRacing() and not IsAddonReady("RaceChocoboResult") do
        if os.time() >= deadline then
            return false, "Timed out waiting for the race intro..!!"
        end

        if IsBetweenAreas() or IsOccupiedInCutScene() then
            readyAt = nil
        else
            readyAt = readyAt or os.time() + 6
            if os.time() >= readyAt then
                break
            end
        end
        Wait(PollSeconds)
    end

    if SuperSprint and CanSendRaceInput() then
        ExecuteAction(CharacterAction.ChocoboRaceAbility.superSprint, ActionType.ChocoboRaceAbility)
        Wait(3)
    end

    if CanSendRaceInput() then
        HoldingA = true
        Execute("/hold A")
        for _ = 1, 5 do
            Wait(1)
            if not CanSendRaceInput() then
                break
            end
        end
        ReleaseA()
    end

    deadline = os.time() + ResultTimeout
    while CanSendRaceInput() and os.time() < deadline do
        Execute("/send KEY_1")
        Wait(1)
        if not CanSendRaceInput() or os.time() >= deadline then
            break
        end

        Execute("/send KEY_1")
        Wait(math.min(10, deadline - os.time()))
    end

    if not WaitForAddon("RaceChocoboResult", math.max(0, deadline - os.time())) then
        return false, "Timed out waiting for the Chocobo Racing result..!!"
    end

    Execute("/callback RaceChocoboResult true 1")
    return true
end

function EndRace()
    local deadline = os.time() + LoadTimeout
    while IsChocoboRacing() or IsBoundByDuty() or IsBetweenAreas() or IsAddonReady("RaceChocoboResult") do
        if os.time() >= deadline then
            return false, "Timed out leaving Chocobo Racing..!!"
        end
        Wait(PollSeconds)
    end

    if not WaitForPlayer(deadline - os.time()) then
        return false, "Player unavailable after the race..!!"
    end

    RunsPlayed = RunsPlayed + 1
    LogInfo(string.format("%s Races completed -> %d/%d.", LogPrefix, RunsPlayed, RunsToPlay))
    return true
end

function RunChocoboRacing()
    if RunsToPlay < 1 or RunsPlayed < 0 or RunsPlayed > RunsToPlay then
        return false, "Check RunsToPlay and RunsPlayed in the script settings..!!"
    end

    if RunsPlayed == RunsToPlay then
        return true
    end

    local ready, reason = CanQueueRace()
    if not ready then
        return false, reason
    end

    local enabled, collectionReason = EnableRunCollection()
    if not enabled then
        return false, collectionReason
    end

    while RunsPlayed < RunsToPlay do
        local entered, entryReason = DutyFinder()
        if not entered then
            return false, entryReason
        end

        local finished, raceReason = PlayRace()
        if not finished then
            return false, raceReason
        end

        local completed, resultReason = EndRace()
        if not completed then
            return false, resultReason
        end
    end

    return true
end

function Finish(success, reason)
    if not success then
        Echo(reason, LogPrefix)
        LogInfo(string.format("%s Chocobo Racing script failed: %s", LogPrefix, reason))
        return
    end

    Echo("Chocobo Racing script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Chocobo Racing script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunChocoboRacing())

--============================== END =============================--
