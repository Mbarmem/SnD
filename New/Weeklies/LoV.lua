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

-------------------
--    Timings    --
-------------------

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
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
        return false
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
        LogInfo(string.format("%s Requested withdrawal from Duty Finder..!!", LogPrefix))
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    WithdrawMatch()

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function CanQueueMatch()
    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable, skipping Lord of Verminion..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable, skipping Lord of Verminion..!!", LogPrefix))
        return false
    end

    if not DFGetQueueState or not DFCancelQueue then
        Echo(string.format("Refresh the MoLib dependency before starting Lord of Verminion..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency before starting Lord of Verminion..!!", LogPrefix))
        return false
    end

    local state = DFGetQueueState()
    if state == "Unavailable" then
        Echo(string.format("Duty Finder queue state unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s Duty Finder queue state unavailable..!!", LogPrefix))
        return false
    end

    if state ~= "None" or IsBetweenAreas() or IsBoundByDuty() or IsInDutyQueue() or IsPlayingLordOfVerminion() or IsAddonReady("ContentsFinderConfirm") then
        Echo(string.format("Leave the current duty or queue before starting Lord of Verminion..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the current duty or queue before starting Lord of Verminion..!!", LogPrefix))
        return false
    end

    if IsAddonReady("LovmResult") then
        Echo(string.format("Close the previous Lord of Verminion result before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Close the previous Lord of Verminion result before starting..!!", LogPrefix))
        return false
    end

    return true
end

-----------------------
--    Duty Finder    --
-----------------------

function DutyFinder(modeId)
    if not CanQueueMatch() then
        return false
    end

    if not DFSetUnrestrictedParty(false) or not DFSetLevelSync(false) then
        Echo(string.format("Could not configure Duty Finder..!!"), LogPrefix)
        LogInfo(string.format("%s Could not configure Duty Finder..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Starting match %d/%d..!!", LogPrefix, RunsPlayed + 1, RunsToPlay))
    if DFGetQueueState() ~= "None" or not DFQueueDuty(modeId) then
        Echo(string.format("Could not submit the Lord of Verminion queue request..!!"), LogPrefix)
        LogInfo(string.format("%s Could not submit the Lord of Verminion queue request..!!", LogPrefix))
        return false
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
            Echo(string.format("Lost the queue status. Check Duty Finder..!!"), LogPrefix)
            LogInfo(string.format("%s Lost the queue status. Check Duty Finder..!!", LogPrefix))
            return false
        elseif QueueRequested and state == "None" and (observed or elapsed >= SubmitTimeout) then
            QueueRequested = false
            Echo(string.format("The Lord of Verminion queue ended before entry..!!"), LogPrefix)
            LogInfo(string.format("%s The Lord of Verminion queue ended before entry..!!", LogPrefix))
            return false
        elseif state == "Pending" or state == "Queued" or state == "Ready" then
            observed = true
        end

        if elapsed >= QueueTimeout then
            WithdrawMatch()
            Echo(string.format("Timed out entering Lord of Verminion. Check Duty Finder..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out entering Lord of Verminion. Check Duty Finder..!!", LogPrefix))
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

------------------------
--    Match Result    --
------------------------

function EndMatch()
    if not WaitForAddon("LovmResult", ResultTimeout) then
        Echo(string.format("Timed out waiting for the Lord of Verminion result..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the Lord of Verminion result..!!", LogPrefix))
        return false
    end

    Execute("/callback LovmResult false -2")
    Execute("/callback LovmResult true -1")

    if not WaitForAddon("NamePlate", LoadTimeout) then
        Echo(string.format("Timed out waiting for the nameplate after the match..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the nameplate after the match..!!", LogPrefix))
        return false
    end

    local deadline = os.time() + LoadTimeout
    while IsPlayingLordOfVerminion() or IsBoundByDuty() or IsBetweenAreas() or IsAddonReady("LovmResult") do
        if os.time() >= deadline then
            Echo(string.format("Timed out leaving Lord of Verminion..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out leaving Lord of Verminion..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    if not WaitForPlayer(deadline - os.time()) then
        Echo(string.format("Player unavailable after the match..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable after the match..!!", LogPrefix))
        return false
    end

    RunsPlayed = RunsPlayed + 1
    LogInfo(string.format("%s Matches completed -> %d/%d..!!", LogPrefix, RunsPlayed, RunsToPlay))
    return true
end

----------------
--    Main    --
----------------

function RunLoV()
    if RunsToPlay < 1 or RunsPlayed < 0 or RunsPlayed > RunsToPlay then
        Echo(string.format("Check RunsToPlay and RunsPlayed in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s Check RunsToPlay and RunsPlayed in the script settings..!!", LogPrefix))
        return false
    end

    if RunsPlayed == RunsToPlay then
        return true
    end

    local modeId = ModeIDs[Mode]
    if not modeId then
        LogInfo(string.format("%s Invalid mode '%s', defaulting to Normal..!!", LogPrefix, tostring(Mode)))
        modeId = ModeIDs.Normal
    end

    if not CanQueueMatch() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    while RunsPlayed < RunsToPlay do
        if not DutyFinder(modeId) then
            return false
        end

        if not EndMatch() then
            return false
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Lord of Verminion script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Lord of Verminion script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunLoV())

--============================== END =============================--
