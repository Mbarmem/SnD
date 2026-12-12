--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Lord of Verminion - A barebones script for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  RunsToPlay:
    description: Total number of matches, including matches already played.
    default: 5
    min: 1
  RunsPlayed:
    description: Matches already completed. Cannot exceed RunsToPlay.
    default: 0
    min: 0
  Mode:
    description: Master Battle difficulty against the CPU.
    default: "Normal"
    is_choice: true
    choices:
      - "Normal"
      - "Hard"
      - "Extreme"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

RunsToPlay = Config.Get("RunsToPlay")
RunsPlayed = Config.Get("RunsPlayed")
Mode       = Config.Get("Mode")
Collection = "Weeklies"
LogPrefix  = "[LoV]"

----------------------------
--    State Management    --
----------------------------

QueueRequested = false

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

SubmitTimeout = 5
QueueTimeout  = 300
ResultTimeout = 500
LoadTimeout   = 60
PollSeconds   = 1

----------------
--    Mode    --
----------------

ModeIDs = {
    Normal    = 576,
    Hard      = 577,
    Extreme   = 578
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection)
    if not success then
        return false, string.format("Could not switch to %s: %s..!!", Collection, reason)
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function WithdrawMatch()
    if not QueueRequested then
        return
    end

    QueueRequested = false
    if not IsPlayingLordOfVerminion() and DFCancelQueue() then
        LogInfo(string.format("%s Requested withdrawal from Duty Finder.", LogPrefix))
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    WithdrawMatch()

    if not EndCollection() then
        Echo("Could not restore the previous collections..!!", LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanQueueMatch()
    if not WaitForPlayer(LoadTimeout) then
        return false, "Player unavailable, skipping Lord of Verminion..!!"
    end

    if not DFGetQueueState or not DFCancelQueue then
        return false, "Refresh the MoLib dependency before starting Lord of Verminion..!!"
    end

    local state = DFGetQueueState()
    if state == "Unavailable" then
        return false, "Duty Finder queue state unavailable..!!"
    end

    if state ~= "None" or IsBetweenAreas() or IsBoundByDuty() or IsInDutyQueue() or IsPlayingLordOfVerminion() or IsAddonReady("ContentsFinderConfirm") then
        return false, "Leave the current duty or queue before starting Lord of Verminion..!!"
    end

    if IsAddonReady("LovmResult") then
        return false, "Close the previous Lord of Verminion result before starting..!!"
    end

    return true
end

----------------
--    Main    --
----------------

function DutyFinder(modeId)
    local ready, reason = CanQueueMatch()
    if not ready then
        return false, reason
    end

    if not DFSetUnrestrictedParty(false) or not DFSetLevelSync(false) then
        return false, "Could not configure Duty Finder..!!"
    end

    LogInfo(string.format("%s Starting match %d/%d.", LogPrefix, RunsPlayed + 1, RunsToPlay))
    if DFGetQueueState() ~= "None" or not DFQueueDuty(modeId) then
        return false, "Could not submit the Lord of Verminion queue request..!!"
    end

    QueueRequested = true

    local startTime = os.time()
    local observed  = false
    while not IsPlayingLordOfVerminion() do
        local state   = DFGetQueueState()
        local elapsed = os.time() - startTime
        if state == "Accepted" or state == "InContent" or IsBetweenAreas() or IsBoundByDuty() then
            QueueRequested = false
        elseif QueueRequested and state == "Unavailable" then
            return false, "Lost the queue status. Check Duty Finder..!!"
        elseif QueueRequested and state == "None" and (observed or elapsed >= SubmitTimeout) then
            QueueRequested = false
            return false, "The Lord of Verminion queue ended before entry..!!"
        elseif state == "Pending" or state == "Queued" or state == "Ready" then
            observed = true
        end

        if elapsed >= QueueTimeout then
            WithdrawMatch()
            return false, "Timed out entering Lord of Verminion. Check Duty Finder..!!"
        end

        if QueueRequested and state == "Ready" and IsAddonReady("ContentsFinderConfirm") then
            Execute("/click ContentsFinderConfirm Commence")
        end
        Wait(PollSeconds)
    end

    QueueRequested = false
    return true
end

function EndMatch()
    if not WaitForAddon("LovmResult", ResultTimeout) then
        return false, "Timed out waiting for the Lord of Verminion result..!!"
    end

    Execute("/callback LovmResult false -2")
    Execute("/callback LovmResult true -1")

    if not WaitForAddon("NamePlate", LoadTimeout) then
        return false, "Timed out waiting for the nameplate after the match..!!"
    end

    local deadline = os.time() + LoadTimeout
    while IsPlayingLordOfVerminion() or IsBoundByDuty() or IsBetweenAreas() or IsAddonReady("LovmResult") do
        if os.time() >= deadline then
            return false, "Timed out leaving Lord of Verminion..!!"
        end
        Wait(PollSeconds)
    end

    if not WaitForPlayer(deadline - os.time()) then
        return false, "Player unavailable after the match..!!"
    end

    RunsPlayed = RunsPlayed + 1
    LogInfo(string.format("%s Matches completed -> %d/%d.", LogPrefix, RunsPlayed, RunsToPlay))
    return true
end

function RunLoV()
    if RunsToPlay < 1 or RunsPlayed < 0 or RunsPlayed > RunsToPlay then
        return false, "Check RunsToPlay and RunsPlayed in the script settings..!!"
    end

    if RunsPlayed == RunsToPlay then
        return true
    end

    local modeId = ModeIDs[Mode]
    if not modeId then
        LogInfo(string.format("%s Invalid mode '%s', defaulting to Normal.", LogPrefix, tostring(Mode)))
        modeId = ModeIDs.Normal
    end

    local ready, reason = CanQueueMatch()
    if not ready then
        return false, reason
    end

    local enabled, collectionReason = EnableRunCollection()
    if not enabled then
        return false, collectionReason
    end

    while RunsPlayed < RunsToPlay do
        local entered, entryReason = DutyFinder(modeId)
        if not entered then
            return false, entryReason
        end

        local completed, resultReason = EndMatch()
        if not completed then
            return false, resultReason
        end
    end

    return true
end

function Finish(success, reason)
    if not success then
        Echo(reason, LogPrefix)
        LogInfo(string.format("%s Lord of Verminion script failed: %s", LogPrefix, reason))
        return
    end

    Echo("Lord of Verminion script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Lord of Verminion script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunLoV())

--============================== END =============================--
