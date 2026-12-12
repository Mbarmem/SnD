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
LogPrefix = "[ChocoboRacing]"

----------------------------
--    State Management    --
----------------------------

QueueRequested = false
HoldingA       = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

SubmitTimeout      = 5
QueueTimeout       = 300
ResultTimeout      = 500
LoadTimeout        = 60
PollSeconds        = 1
IntroSettleSeconds = 6
SprintSeconds      = 3
HoldSeconds        = 5
KeyGapSeconds      = 1
KeyRepeatSeconds   = 10

---------------
--    Run    --
---------------

RaceRoulette = 22 -- Sagolii Road (No Rewards)

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins })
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
        LogInfo(string.format("%s Requested withdrawal from Duty Finder..!!", LogPrefix))
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    ReleaseA()
    WithdrawRace()

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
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
        Echo(string.format("Player unavailable, skipping Chocobo Racing..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable, skipping Chocobo Racing..!!", LogPrefix))
        return false
    end

    if not DFGetQueueState or not DFCancelQueue then
        Echo(string.format("Refresh the MoLib dependency before starting Chocobo Racing..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency before starting Chocobo Racing..!!", LogPrefix))
        return false
    end

    local state = DFGetQueueState()
    if state == "Unavailable" then
        Echo(string.format("Duty Finder queue state unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s Duty Finder queue state unavailable..!!", LogPrefix))
        return false
    end

    if state ~= "None" or IsBetweenAreas() or IsBoundByDuty() or IsInDutyQueue() or IsChocoboRacing() or IsAddonReady("ContentsFinderConfirm") then
        Echo(string.format("Leave the current duty or queue before starting Chocobo Racing..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the current duty or queue before starting Chocobo Racing..!!", LogPrefix))
        return false
    end

    if IsAddonReady("RaceChocoboResult") then
        Echo(string.format("Close the previous Chocobo Racing result before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Close the previous Chocobo Racing result before starting..!!", LogPrefix))
        return false
    end

    return true
end

-----------------------
--    Duty Finder    --
-----------------------

function DutyFinder()
    if not CanQueueRace() then
        return false
    end

    LogInfo(string.format("%s Starting race %d/%d..!!", LogPrefix, RunsPlayed + 1, RunsToPlay))
    if DFGetQueueState() ~= "None" or DFQueueRoulette(RaceRoulette) == false then
        Echo(string.format("Could not submit the Chocobo Racing queue request..!!"), LogPrefix)
        LogInfo(string.format("%s Could not submit the Chocobo Racing queue request..!!", LogPrefix))
        return false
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
            Echo(string.format("Lost the queue status. Check Duty Finder..!!"), LogPrefix)
            LogInfo(string.format("%s Lost the queue status. Check Duty Finder..!!", LogPrefix))
            return false
        elseif QueueRequested and state == "None" and (observed or elapsed >= SubmitTimeout) then
            QueueRequested = false
            Echo(string.format("The Chocobo Racing queue ended before entry..!!"), LogPrefix)
            LogInfo(string.format("%s The Chocobo Racing queue ended before entry..!!", LogPrefix))
            return false
        elseif state == "Pending" or state == "Queued" or state == "Ready" then
            observed = true
        end

        if elapsed >= QueueTimeout then
            WithdrawRace()
            Echo(string.format("Timed out entering Chocobo Racing. Check Duty Finder..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out entering Chocobo Racing. Check Duty Finder..!!", LogPrefix))
            return false
        end

        if QueueRequested and state == "Ready" and IsAddonReady("ContentsFinderConfirm") then
            Execute("/click ContentsFinderConfirm Commence")
        end
        Wait(PollSeconds)
    end

    QueueRequested = false
    return true
end

----------------
--    Race    --
----------------

function CanSendRaceInput()
    return IsChocoboRacing() and not IsBetweenAreas() and not IsOccupiedInCutScene() and not IsAddonReady("RaceChocoboResult")
end

function PlayRace()
    local deadline = os.time() + LoadTimeout
    local readyAt
    while IsChocoboRacing() and not IsAddonReady("RaceChocoboResult") do
        if os.time() >= deadline then
            Echo(string.format("Timed out waiting for the race intro..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for the race intro..!!", LogPrefix))
            return false
        end

        if IsBetweenAreas() or IsOccupiedInCutScene() then
            readyAt = nil
        else
            readyAt = readyAt or os.time() + IntroSettleSeconds
            if os.time() >= readyAt then
                break
            end
        end
        Wait(PollSeconds)
    end

    if SuperSprint and CanSendRaceInput() then
        ExecuteAction(CharacterAction.ChocoboRaceAbility.superSprint, ActionType.ChocoboRaceAbility)
        Wait(SprintSeconds)
    end

    if CanSendRaceInput() then
        HoldingA = true
        Execute("/hold A")
        local holdUntil = os.time() + HoldSeconds
        while CanSendRaceInput() and os.time() <= holdUntil do
            Wait(PollSeconds)
        end
        ReleaseA()
    end

    deadline = os.time() + ResultTimeout
    while CanSendRaceInput() and os.time() < deadline do
        Execute("/send KEY_1")
        Wait(KeyGapSeconds)
        if not CanSendRaceInput() or os.time() >= deadline then
            break
        end

        Execute("/send KEY_1")
        Wait(math.min(KeyRepeatSeconds, deadline - os.time()))
    end

    if not WaitForAddon("RaceChocoboResult", math.max(0, deadline - os.time())) then
        Echo(string.format("Timed out waiting for the Chocobo Racing result..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the Chocobo Racing result..!!", LogPrefix))
        return false
    end

    Execute("/callback RaceChocoboResult true 1")
    return true
end

function EndRace()
    local deadline = os.time() + LoadTimeout
    while IsChocoboRacing() or IsBoundByDuty() or IsBetweenAreas() or IsAddonReady("RaceChocoboResult") do
        if os.time() >= deadline then
            Echo(string.format("Timed out leaving Chocobo Racing..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out leaving Chocobo Racing..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    if not WaitForPlayer(deadline - os.time()) then
        Echo(string.format("Player unavailable after the race..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable after the race..!!", LogPrefix))
        return false
    end

    RunsPlayed = RunsPlayed + 1
    LogInfo(string.format("%s Races completed -> %d/%d..!!", LogPrefix, RunsPlayed, RunsToPlay))
    return true
end

----------------
--    Main    --
----------------

function RunChocoboRacing()
    if RunsToPlay < 1 or RunsPlayed < 0 or RunsPlayed > RunsToPlay then
        Echo(string.format("Check RunsToPlay and RunsPlayed in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Check RunsToPlay and RunsPlayed in the script settings..!!", LogPrefix))
        return false
    end

    if RunsPlayed == RunsToPlay then
        return true
    end

    if not CanQueueRace() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    while RunsPlayed < RunsToPlay do
        if not DutyFinder() then
            return false
        end

        if not PlayRace() then
            return false
        end

        if not EndRace() then
            return false
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Chocobo Racing script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Chocobo Racing script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunChocoboRacing())

--============================== END =============================--
