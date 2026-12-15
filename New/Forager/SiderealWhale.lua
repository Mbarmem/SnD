--[=====[
[[SND Metadata]]
author: Mo
version: 1.1.6
description: Forager - SiderealWhale - Unattended Sidereal Whale campaign (Ultima Thule, Limne 3-b)
plugin_dependencies:
- AutoHook
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  LeadHours:
    description: Hours before the whale window to arrive and start pre-farming Phallaina. Attempts depend on prep time and remaining windows.
    default: 5
    min: 1
    max: 12
  PrepLeadSeconds:
    description: Seconds before a window opens to move to the spot and start the preset.
    default: 1200
    min: 300
    max: 3600
  ForceQuitDelaySeconds:
    description: Seconds to keep fishing after a window closes before forcing a quit.
    default: 15
    min: 0
    max: 120
  ScanHorizonDays:
    description: Days ahead to scan for the next whale window.
    default: 7
    min: 1
    max: 30
  MinInventoryFreeSlots:
    description: Warn on arrival if fewer than this many inventory slots are free.
    default: 5
    min: 1
    max: 30
  UseIdleTeleport:
    description: Teleport to the Lifestream auto destination while waiting and when finished.
    default: true
  TestModeOneCycle:
    description: Test run. Skips the whale forecast, does one Phallaina cycle at the next ET 0:00, then stops.
    default: false

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LeadHours             = Config.Get("LeadHours")
PrepLeadSeconds       = Config.Get("PrepLeadSeconds")
ForceQuitDelaySeconds = Config.Get("ForceQuitDelaySeconds")
ScanHorizonDays       = Config.Get("ScanHorizonDays")
MinInventoryFreeSlots = Config.Get("MinInventoryFreeSlots")
UseIdleTeleport       = Config.Get("UseIdleTeleport")
TestModeOneCycle      = Config.Get("TestModeOneCycle")
LogPrefix             = "[SiderealWhale]"

----------------------------
--    State Management    --
----------------------------

CharacterState = {}
State          = nil
Finished       = false
Moving         = false
TravelStarted  = false
HookStarted    = false
HookWasEnabled = false
PresetChanged  = false
PreviousPreset = nil
NamedPresets   = {}
IdleRetryAt    = nil

--------------------
--    Campaign    --
--------------------

WhaleWindowStart     = nil
PhallainaWindowStart = nil
NextSpotIndex        = 1
SpotFailures         = 0
IdleTeleported       = false
TestCycleDone        = false

-------------------
--    Catches    --
-------------------

ChatCatches      = {}
BaselineItems    = {}
BaselineCaptured = false

---------------------
--    Intuition    --
---------------------

IntuitionActive   = false
IntuitionGainedAt = nil
IntuitionCycles   = 0
IntuitionSeconds  = 0

-------------------
--    Session    --
-------------------

SessionActive    = false
SessionEndsAt    = nil
SessionLabel     = nil
LastStartAttempt = nil
SessionStarted   = false

-------------------
--    Logging    --
-------------------

LastWaitKey       = nil
LastWaitAt        = 0
LastSkippedWindow = nil
LoggedDivergence  = {}

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout            = 90
JobTimeout             = 10
MoveTimeout            = 120
PathStartTimeout       = 5
DismountTimeout        = 10
QuitTimeout            = 15
PollSeconds            = 0.2
ActionDelay            = 1
RetryDelay             = 5
TravelRetryDelay       = 15
PlanningDelay          = 10
ForecastDelay          = 60
WeatherOffset          = 60
EorzeaDaySeconds       = 4200
WeatherPeriodSeconds   = 1400
PhallainaWindowLength  = 700
MinWindowSeconds       = 120
StartRetrySeconds      = 10
WaitHeartbeatSeconds   = 300
SpotAttempts           = 3

------------------
--    Target    --
------------------

ZoneId               = 960
ZoneName             = "Ultima Thule"
Aetheryte            = "Abode of the Ea"
SpotName             = "Limne 3-b"

WeatherAstromagnetic = 149
WeatherUmbralWind    = 49

BaitItemId           = 36597
CordialItemId        = 12669

PresetPrepJail       = "Sidereal Whale - 1 - Prep Whale Jail"
PresetPerfectJail    = "Sidereal Whale - 4a - Perfect Jail prepped HE + Stacks"

FishPhallaina        = "Phallaina"
FishUnbegotten       = "Unbegotten"
FishEBE              = "E.B.E.-9318"
FishSiderealWhale    = "Sidereal Whale"

StatusIntuition      = 568

FishPluralNames = {
    ["e.b.e.s-9318"]                     = "e.b.e.-9318",
    ["phallainai"]                       = "phallaina",
    ["sidereal whales"]                  = "sidereal whale",
}

TrackedFishItemIds = {
    [FishPhallaina]     = 36521,
    [FishUnbegotten]    = 36520,
    [FishEBE]           = 36519,
    [FishSiderealWhale] = 41412,
}

---------------------
--    Positions    --
---------------------

ArrivalTolerance       = 3.0
MountDistanceThreshold = 150

BaseSpot = {
    name = "Base (island centre)",
    x    = 177.90, y = 235.00, z = -218.64,
}

PhallainaSpots = {
    { name = "Phallaina 1 (west)",      x = 116.71, y = 231.36, z = -184.94 },
    { name = "Phallaina 2 (east)",      x = 241.63, y = 234.05, z = -197.32 },
    { name = "Phallaina 3 (northwest)", x = 132.88, y = 233.42, z = -263.78 },
    { name = "Phallaina 4 (south)",     x = 191.09, y = 231.84, z = -138.05 },
}

WhaleSpot = {
    name = "Whale window",
    x    = 212.21, y = 233.85, z = -268.79,
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopMoving()
    if Moving then
        Moving = false

        if PathfindInProgress() or PathIsRunning() then
            PathStop()
        end
    end
end

function StopFishing()
    if HookStarted then
        HookStarted = false
        SetAutoHookState(false)
    end

    if SessionActive and LastStartAttempt and (IsFishing() or IsGathering()) then
        ExecuteAction(CharacterAction.Actions.quitFishing)
    end

    SessionActive = false

    if PresetChanged and PreviousPreset ~= nil then
        PresetChanged = false
        SetAutoHookPreset(PreviousPreset)
    end
end

function RestoreAutoHook()
    if HookWasEnabled then
        HookWasEnabled = false
        SetAutoHookState(true)
    end
end

function OnCleanup()
    StopMoving()

    if TravelStarted then
        TravelStarted = false

        if LifestreamIsBusy() then
            LifestreamAbort()
        end
    end

    StopFishing()
    RestoreAutoHook()
end

-------------------
--    Prepare    --
-------------------

function CanPrepareFishing()
    return IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsBetweenAreas() and not IsBoundByDuty() and not IsInDutyQueue() and not IsPlayerCasting() and not IsGathering() and not IsFishing() and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning()
end

function HasCoordinates(spot)
    return spot ~= nil and type(spot.x) == "number" and type(spot.y) == "number" and type(spot.z) == "number"
end

function ValidateSpots()
    if not HasCoordinates(BaseSpot) or not HasCoordinates(WhaleSpot) or #PhallainaSpots == 0 then
        Echo(string.format("Check the base and fishing spot coordinates..!!"), LogPrefix)
        LogInfo(string.format("%s Check the base and fishing spot coordinates..!!", LogPrefix))
        return false
    end

    for index, spot in ipairs(PhallainaSpots) do
        if not HasCoordinates(spot) then
            Echo(string.format("Missing coordinates for Phallaina spot %d..!!", index), LogPrefix)
            LogInfo(string.format("%s Missing coordinates for Phallaina spot %d..!!", LogPrefix, index))
            return false
        end
    end

    return true
end

function ReleaseAutoHook()
    if AutoHookIsEnabled() ~= true then
        return
    end

    HookWasEnabled = true
    SetAutoHookState(false)
    WaitUntil(function() return AutoHookIsEnabled() == false end, JobTimeout, PollSeconds)
end

function PrepareSiderealWhale()
    local missingTravel   = type(TravelWithRetry) ~= "function" or type(LifestreamAbort) ~= "function"
    local missingAutoHook = type(AutoHookIsEnabled) ~= "function" or type(AutoHookGetSelectedPreset) ~= "function" or type(AutoHookGetPresetNames) ~= "function"
    if missingTravel or type(IsOnJob) ~= "function" or missingAutoHook then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanPrepareFishing() then
        Echo(string.format("Finish any duty, queue, gathering or travel before starting SiderealWhale..!!"), LogPrefix)
        LogInfo(string.format("%s Finish any duty, queue, gathering or travel before starting SiderealWhale..!!", LogPrefix))
        return false
    end

    ReleaseAutoHook()

    if AutoHookIsEnabled() ~= false then
        Echo(string.format("Check that AutoHook is available and switched off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that AutoHook is available and switched off..!!", LogPrefix))
        return false
    end

    PreviousPreset = AutoHookGetSelectedPreset()

    local names = PreviousPreset ~= nil and AutoHookGetPresetNames()
    if not names then
        Echo(string.format("Could not read the current AutoHook preset..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the current AutoHook preset..!!", LogPrefix))
        return false
    end

    for _, name in ipairs(names) do
        NamedPresets[name] = true
    end

    if not ValidateSpots() then
        return false
    end

    for _, name in ipairs({ PresetPrepJail, PresetPerfectJail }) do
        if not NamedPresets[name] and (name == PresetPrepJail or not TestModeOneCycle) then
            Echo(string.format("Missing AutoHook preset %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Missing AutoHook preset %s..!!", LogPrefix, name))
            return false
        end
    end

    if not SwitchJob("Fisher", JobTimeout) then
        Echo(string.format("Could not switch to Fisher. Check your gearset..!!"), LogPrefix)
        LogInfo(string.format("%s Could not switch to Fisher. Check your gearset..!!", LogPrefix))
        return false
    end

    return true
end

-------------------
--    Utility    --
-------------------

function LogWait(key, message, ...)
    local now = os.time()
    if LastWaitKey == key and (now - LastWaitAt) < WaitHeartbeatSeconds then
        return
    end

    LastWaitKey = key
    LastWaitAt  = now
    LogDebug(string.format(message, ...))
end

function ChangeState(newState, label)
    LastWaitKey = nil
    LastWaitAt  = 0
    State       = newState
    LogDebug(string.format("%s State -> %s..!!", LogPrefix, label))
end

function FormatDuration(seconds)
    if not seconds then
        return "unknown"
    end

    seconds = math.max(0, math.floor(seconds))
    return string.format("%dh%02dm%02ds", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end

function FormatEorzeaClock(unixSeconds)
    local hour, minute = GetEorzeaTime(unixSeconds)
    return string.format("ET %02d:%02d", hour, minute)
end

--------------------------
--    Catch counting    --
--------------------------

function ReportConsumables()
    local baitCount    = GetItemCount(BaitItemId)
    local cordialCount = GetItemCount(CordialItemId)
    local freeSlots    = GetInventoryFreeSlotCount()

    LogInfo(string.format("%s Supplies: Stardust x%d, Hi-Cordial x%d, %d free inventory slots..!!", LogPrefix, baitCount, cordialCount, freeSlots))

    if baitCount <= 0 then
        LogInfo(string.format("%s WARNING: no Stardust - every preset in the chain force-swaps to it..!!", LogPrefix))
    end

    if cordialCount <= 0 then
        LogInfo(string.format("%s WARNING: no Hi-Cordial - Patience and Chum will stall on GP..!!", LogPrefix))
    end

    if freeSlots < MinInventoryFreeSlots then
        LogInfo(string.format("%s WARNING: only %d free inventory slots (want %d) - catches may not register..!!", LogPrefix, freeSlots, MinInventoryFreeSlots))
    end
end

function GetTotalItemCount(itemId)
    local normal = Inventory.GetItemCount(itemId) or 0
    local hq     = Inventory.GetHqItemCount(itemId) or 0
    return normal + hq
end

function CaptureCatchBaseline()
    if BaselineCaptured then
        return
    end

    BaselineCaptured = true

    for name, itemId in pairs(TrackedFishItemIds) do
        ChatCatches[name]   = 0
        BaselineItems[name] = GetTotalItemCount(itemId)
        LogInfo(string.format("%s Catch baseline: %s x%d in inventory..!!", LogPrefix, name, BaselineItems[name]))
    end
end

function GetCatchTotal(name)
    local chat   = ChatCatches[name] or 0
    local itemId = TrackedFishItemIds[name]
    local base   = BaselineItems[name]
    if not itemId or not base then
        return chat
    end

    local delta = math.max(0, GetTotalItemCount(itemId) - base)
    return math.max(chat, delta)
end

function IsWhaleCaught()
    return GetCatchTotal(FishSiderealWhale) >= 1
end

function ReportCatchSignalDivergence()
    for name, itemId in pairs(TrackedFishItemIds) do
        local base = BaselineItems[name]
        if base and not LoggedDivergence[name] then
            local chat  = ChatCatches[name] or 0
            local delta = math.max(0, GetTotalItemCount(itemId) - base)
            if chat ~= delta then
                LoggedDivergence[name] = true
                LogInfo(string.format("%s NOTE: %s catch signals disagree - chat saw %d, inventory saw %d. Using the higher..!!", LogPrefix, name, chat, delta))
            end
        end
    end
end

function TrackIntuition()
    local active = HasStatusId(StatusIntuition) == true
    if active == IntuitionActive then
        return
    end

    IntuitionActive = active

    if active then
        IntuitionGainedAt = os.time()
        IntuitionCycles   = IntuitionCycles + 1
        LogInfo(string.format("%s Fisher's Intuition GAINED (cycle %d). E.B.E.-9318 caught so far: %d..!!", LogPrefix, IntuitionCycles, GetCatchTotal(FishEBE)))
    else
        local held = IntuitionGainedAt and (os.time() - IntuitionGainedAt) or 0
        IntuitionSeconds  = IntuitionSeconds + held
        IntuitionGainedAt = nil
        LogInfo(string.format("%s Fisher's Intuition EXPIRED after %s..!!", LogPrefix, FormatDuration(held)))
    end
end

function DescribeIntuition()
    if IntuitionCycles == 0 then
        return "Intuition never procced"
    end

    local total = IntuitionSeconds
    if IntuitionGainedAt then
        total = total + (os.time() - IntuitionGainedAt)
    end

    return string.format("Intuition %d cycle(s), %s total", IntuitionCycles, FormatDuration(total))
end

function IsPhallainaBanked()
    return GetCatchTotal(FishPhallaina) >= 1
end

function IsFodderComplete()
    return GetCatchTotal(FishPhallaina) >= 1 and GetCatchTotal(FishUnbegotten) >= 2
end

-----------------------
--    Forecasting    --
-----------------------

function GetEorzeaDayStart(unixSeconds)
    return math.floor(unixSeconds / EorzeaDaySeconds) * EorzeaDaySeconds
end

function GetNextPhallainaWindowStart(fromUnix, minRemaining)
    minRemaining = minRemaining or 0
    local dayStart = GetEorzeaDayStart(fromUnix)
    if fromUnix + minRemaining < dayStart + PhallainaWindowLength then
        return dayStart
    end

    return dayStart + EorzeaDaySeconds
end

function IsWhaleWindowStart(periodStart)
    local current  = GetCurrentWeatherId(ZoneId, periodStart + WeatherOffset)
    local previous = GetCurrentWeatherId(ZoneId, periodStart - WeatherOffset)
    return current == WeatherAstromagnetic and previous == WeatherUmbralWind
end

function FindNextWhaleWindow(fromUnix)
    local horizon    = ScanHorizonDays * 86400
    local period     = math.floor(fromUnix / WeatherPeriodSeconds)
    local lastPeriod = math.floor((fromUnix + horizon) / WeatherPeriodSeconds)
    while period <= lastPeriod do
        if period % 3 == 0 then
            local periodStart = period * WeatherPeriodSeconds
            if periodStart + WeatherPeriodSeconds > fromUnix and IsWhaleWindowStart(periodStart) then
                return periodStart
            end
        end

        period = period + 1
    end

    return nil
end

function GetPlannedAttemptCount()
    local usable = math.floor(((LeadHours * 3600) - PrepLeadSeconds) / EorzeaDaySeconds)
    return math.max(0, math.min(usable, #PhallainaSpots))
end

----------------
--    Move    --
----------------

function TravelToFish(destination)
    TravelStarted = true
    local arrived = Teleport(destination)
    TravelStarted = false
    return arrived
end

function ParkWhileIdle()
    if not UseIdleTeleport or IdleTeleported or not CanPrepareFishing() or (IdleRetryAt and os.time() < IdleRetryAt) then
        return
    end

    if TravelToFish("auto") then
        IdleTeleported = true
    else
        IdleRetryAt = os.time() + TravelRetryDelay
        LogDebug(string.format("%s Could not confirm travel to the idle destination..!!", LogPrefix))
    end
end

function AtFishingZone()
    return IsInZone(ZoneId) and not IsBetweenAreas() and not IsDead() and not IsInCombat() and not IsBoundByDuty() and not IsInDutyQueue()
end

function MoveToPoint(x, y, z, fly)
    if not WaitForPlayer(LoadTimeout) or not AtFishingZone() or not CanPrepareFishing() then
        return false
    end

    if GetDistanceToPoint(x, y, z) <= ArrivalTolerance then
        return true
    end

    local started  = os.time()
    local deadline = started + MoveTimeout
    Moving = true
    PathfindAndMoveTo(x, y, z, fly)

    while os.time() < deadline and AtFishingZone() do
        Wait(PollSeconds)

        if GetDistanceToPoint(x, y, z) <= ArrivalTolerance then
            break
        end

        if os.time() >= started + PathStartTimeout and not PathfindInProgress() and not PathIsRunning() then
            break
        end
    end

    StopMoving()
    return AtFishingZone() and GetDistanceToPoint(x, y, z) <= ArrivalTolerance
end

function DismountAtSpot()
    local deadline = os.time() + DismountTimeout
    while IsMounted() do
        if os.time() >= deadline or not AtFishingZone() then
            return false
        end

        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end

    return true
end

function MoveToSpot(spot)
    local deadline = os.time() + LoadTimeout
    while not IPC.vnavmesh.IsReady() do
        if os.time() >= deadline or not AtFishingZone() then
            return false
        end

        Wait(PollSeconds)
    end

    if not AtFishingZone() or not CanPrepareFishing() then
        return false
    end

    if spot ~= BaseSpot then
        if not DismountAtSpot() then
            return false
        end
    elseif GetDistanceToPoint(spot.x, spot.y, spot.z) > MountDistanceThreshold and CanMount() and not IsMounted() then
        Mount()
    end

    local arrived = MoveToPoint(spot.x, spot.y, spot.z, IsMounted() and CanFly())
    return AtFishingZone() and DismountAtSpot() and arrived and GetDistanceToPoint(spot.x, spot.y, spot.z) <= ArrivalTolerance
end

-------------------
--    Fishing    --
-------------------

function StartSession(presetName, label, endsAt)
    if not CanPrepareFishing() or not AtFishingZone() or IsMounted() or os.time() >= endsAt then
        LogDebug(string.format("%s Waiting to start %s..!!", LogPrefix, label))
        return false
    end

    if AutoHookIsEnabled() ~= false then
        Echo(string.format("Check that AutoHook is available and switched off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that AutoHook is available and switched off..!!", LogPrefix))
        State = nil
        return false
    end

    if not IsOnJob("Fisher") then
        Echo(string.format("Switch back to Fisher before fishing..!!"), LogPrefix)
        LogInfo(string.format("%s Switch back to Fisher before fishing..!!", LogPrefix))
        State = nil
        return false
    end

    if AutoHookGetSelectedPreset() ~= presetName then
        PresetChanged = true
        SetAutoHookPreset(presetName)
    end

    HookStarted = true
    SetAutoHookState(true)
    Wait(ActionDelay)

    if AutoHookIsEnabled() ~= true then
        Echo(string.format("Could not enable AutoHook..!!"), LogPrefix)
        LogInfo(string.format("%s Could not enable AutoHook..!!", LogPrefix))
        State = nil
        return false
    end

    if not CanPrepareFishing() or not AtFishingZone() or IsMounted() or os.time() >= endsAt then
        StopFishing()
        LogDebug(string.format("%s Conditions changed before starting %s..!!", LogPrefix, label))
        return false
    end

    SessionActive    = true
    SessionLabel     = label
    SessionEndsAt    = endsAt
    LastStartAttempt = nil
    SessionStarted   = false

    KeepSessionFishing()
    return true
end

function KeepSessionFishing()
    if IsFishing() or IsGathering() then
        SessionStarted = true
        return
    end

    local now = os.time()
    if now >= SessionEndsAt or not CanPrepareFishing() or not AtFishingZone() or (LastStartAttempt and now - LastStartAttempt < StartRetrySeconds) then
        return
    end

    LastStartAttempt = now
    Execute("/ahstart")
end

function StopSession(reason)
    LogInfo(string.format("%s Ending session (%s) - %s..!!", LogPrefix, SessionLabel, reason))
    ReportCatchSignalDivergence()
    SessionStarted = SessionStarted or IsFishing() or IsGathering()
    StopFishing()

    local deadline = os.time() + QuitTimeout
    while IsFishing() or IsGathering() do
        if os.time() >= deadline then
            Echo(string.format("Could not quit fishing. Check AutoHook before restarting..!!"), LogPrefix)
            LogInfo(string.format("%s Could not quit fishing. Check AutoHook before restarting..!!", LogPrefix))
            State = nil
            return false
        end

        Wait(ActionDelay)

        if IsFishing() or IsGathering() then
            ExecuteAction(CharacterAction.Actions.quitFishing)
        end
    end

    if not SessionStarted then
        Echo(string.format("Fishing did not start during %s..!!", SessionLabel), LogPrefix)
        LogInfo(string.format("%s Fishing did not start during %s..!!", LogPrefix, SessionLabel))
        State = nil
        return false
    end

    return true
end

function IsSessionComplete()
    if IsFishing() or IsGathering() then
        SessionStarted = true
        return os.time() >= SessionEndsAt + ForceQuitDelaySeconds
    end

    return os.time() >= SessionEndsAt
end

function OnChatMessage()
    local chatText = TriggerData and TriggerData.message
    if not SessionActive or not LastStartAttempt or type(chatText) ~= "string" or (TriggerData.sender and TriggerData.sender ~= "") then
        return
    end

    chatText = chatText:lower()
    local landed = chatText:match("^you land (.+)$") or chatText:match("^you catch (.+)$")
    if not landed then
        return
    end

    landed = landed:gsub("\2.-\3", ""):gsub("</?link>", ""):gsub("\238[\128-\191][\128-\191]", "")
    landed = landed:gsub("^an? ", ""):gsub("^%d+ ", "")
    landed = landed:gsub(" measuring %d+%.?%d* ilms[!%.]?$", ""):gsub(" %([%d%.]+ ilms%)%.?$", ""):gsub("[%.!]$", "")
    landed = landed:match("^%s*(.-)%s*$")
    landed = FishPluralNames[landed] or landed
    for name in pairs(TrackedFishItemIds) do
        if landed == name:lower() then
            local count = tonumber(chatText:match("^you %a+ (%d+) ")) or 1
            if count > 0 then
                SessionStarted    = true
                ChatCatches[name] = (ChatCatches[name] or 0) + count
                LogInfo(string.format("%s Caught %s (%d total)..!!", LogPrefix, name, GetCatchTotal(name)))
            end

            return
        end
    end
end

------------------
--    States    --
------------------

function CharacterState.awaitingCampaign()
    if TestModeOneCycle then
        LogInfo(string.format("%s TEST MODE: ignoring the whale forecast, running one Phallaina cycle..!!", LogPrefix))
        BaselineCaptured = false
        ChangeState(CharacterState.travelToZone, "TravelToZone")
        return
    end

    WhaleWindowStart = FindNextWhaleWindow(os.time())

    if not WhaleWindowStart then
        LogWait("nowindow", "%s No Sidereal Whale window found within %d days. Waiting..!!", LogPrefix, ScanHorizonDays)
        Wait(ForecastDelay)
        return
    end

    if os.time() >= WhaleWindowStart - PrepLeadSeconds then
        local skipped   = WhaleWindowStart
        local nextStart = FindNextWhaleWindow(skipped + WeatherPeriodSeconds)
        if not nextStart then
            LogWait("nowindow", "%s No Sidereal Whale window found within %d days. Waiting..!!", LogPrefix, ScanHorizonDays)
            Wait(ForecastDelay)
            return
        end

        if LastSkippedWindow ~= skipped then
            LastSkippedWindow = skipped
            LogInfo(string.format("%s A whale window is already open or inside its prep lead - targeting the next one instead..!!", LogPrefix))
        end

        WhaleWindowStart = nextStart
    end

    local campaignStart  = WhaleWindowStart - (LeadHours * 3600)
    local secondsToStart = campaignStart - os.time()
    if secondsToStart > 0 then
        LogWait("waiting", "%s Next window in %s (%s). Campaign starts in %s, %d Phallaina attempt(s) planned..!!", LogPrefix, FormatDuration(WhaleWindowStart - os.time()), FormatEorzeaClock(WhaleWindowStart), FormatDuration(secondsToStart), GetPlannedAttemptCount())

        ParkWhileIdle()
        Wait(PlanningDelay)
        return
    end

    IdleTeleported   = false
    IdleRetryAt      = nil
    BaselineCaptured = false
    LogInfo(string.format("%s Campaign starting. Window opens in %s..!!", LogPrefix, FormatDuration(WhaleWindowStart - os.time())))
    ChangeState(CharacterState.travelToZone, "TravelToZone")
end

function CharacterState.travelToZone()
    if not IsInZone(ZoneId) then
        if not CanPrepareFishing() then
            Wait(RetryDelay)
            return
        end

        local options = { travel = TravelToFish, attempts = 3, readyTimeout = LoadTimeout }
        if not TravelWithRetry(Aetheryte, ZoneId, LogPrefix, options) then
            LogDebug(string.format("%s Could not reach %s. Retrying shortly..!!", LogPrefix, Aetheryte))
            Wait(TravelRetryDelay)
            return
        end
    end

    if not IsPlayerAvailable() or not AtFishingZone() then
        return
    end

    ReportConsumables()
    CaptureCatchBaseline()
    ChangeState(CharacterState.returnToBase, "ReturnToBase")
end

function CharacterState.returnToBase()
    if not IsPlayerAvailable() then
        return
    end

    if not MoveToSpot(BaseSpot) then
        LogDebug(string.format("%s Could not reach the base. Retrying shortly..!!", LogPrefix))
        Wait(RetryDelay)
        return
    end

    ChangeState(CharacterState.planning, "Planning")
end

function CharacterState.planning()
    local now = os.time()

    if TestModeOneCycle then
        if TestCycleDone then
            LogInfo(string.format("%s TEST MODE: cycle complete..!!", LogPrefix))
            ChangeState(CharacterState.finish, "Finish")
            return
        end

        local windowStart = GetNextPhallainaWindowStart(now, MinWindowSeconds)
        local prepAt      = windowStart - PrepLeadSeconds
        if now >= prepAt then
            PhallainaWindowStart = windowStart
            ChangeState(CharacterState.moveToPhallainaSpot, "MoveToPhallainaSpot")
            return
        end

        LogWait("testnext", "%s TEST MODE: now %s. Phallaina window at %s (in %s); moving out in %s..!!", LogPrefix, FormatEorzeaClock(now), FormatEorzeaClock(windowStart), FormatDuration(windowStart - now), FormatDuration(prepAt - now))
        Wait(PlanningDelay)
        return
    end

    WhaleWindowStart = WhaleWindowStart or FindNextWhaleWindow(now)

    if not WhaleWindowStart then
        Echo(string.format("Lost track of the whale window..!!"), LogPrefix)
        LogInfo(string.format("%s Lost track of the whale window..!!", LogPrefix))
        State = nil
        return
    end

    if now >= WhaleWindowStart - PrepLeadSeconds then
        if IsPhallainaBanked() then
            if GetCatchTotal(FishUnbegotten) < 2 then
                LogInfo(string.format("%s WARNING: only %d Unbegotten seen and Intuition needs 2. Proceeding anyway - AutoHook's own counters decide..!!", LogPrefix, GetCatchTotal(FishUnbegotten)))
            end

            LogInfo(string.format("%s Phallaina banked. Heading to the whale spot..!!", LogPrefix))
        else
            LogInfo(string.format("%s Whale window opens in %s without Phallaina - fishing fodder inside the window itself..!!", LogPrefix, FormatDuration(WhaleWindowStart - now)))
        end

        ChangeState(CharacterState.moveToWhaleSpot, "MoveToWhaleSpot")
        return
    end

    if IsPhallainaBanked() then
        LogWait("banked", "%s Phallaina banked. Holding at base for %s until whale prep..!!", LogPrefix, FormatDuration((WhaleWindowStart - PrepLeadSeconds) - now))
        Wait(PlanningDelay)
        return
    end

    if NextSpotIndex > #PhallainaSpots then
        LogWait("exhausted", "%s Phallaina spot rotation exhausted (%d used). Holding at base until whale prep..!!", LogPrefix, #PhallainaSpots)
        Wait(PlanningDelay)
        return
    end

    local windowStart = GetNextPhallainaWindowStart(now, MinWindowSeconds)
    local prepAt      = windowStart - PrepLeadSeconds
    if windowStart + PhallainaWindowLength > WhaleWindowStart - PrepLeadSeconds then
        LogWait("nofit", "%s No further Phallaina window fits before whale prep. Holding at base..!!", LogPrefix)
        Wait(PlanningDelay)
        return
    end

    if now >= prepAt then
        PhallainaWindowStart = windowStart
        ChangeState(CharacterState.moveToPhallainaSpot, "MoveToPhallainaSpot")
        return
    end

    LogWait("next", "%s Next Phallaina window at %s (in %s); moving out in %s. Spot %d/%d..!!", LogPrefix, FormatEorzeaClock(windowStart), FormatDuration(windowStart - now), FormatDuration(prepAt - now), NextSpotIndex, #PhallainaSpots)

    Wait(PlanningDelay)
end

function CharacterState.moveToPhallainaSpot()
    local spot = PhallainaSpots[NextSpotIndex]
    if not MoveToSpot(spot) then
        LogDebug(string.format("%s Could not reach %s. Retrying shortly..!!", LogPrefix, spot.name))
        Wait(RetryDelay)

        SpotFailures = SpotFailures + 1
        if SpotFailures < SpotAttempts and os.time() < PhallainaWindowStart + PhallainaWindowLength then
            return
        end

        SpotFailures = 0

        if TestModeOneCycle then
            Echo(string.format("Could not reach %s..!!", spot.name), LogPrefix)
            LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, spot.name))
            State = nil
            return
        end

        NextSpotIndex = NextSpotIndex + 1
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    LogInfo(string.format("%s At %s (spot %d/%d)..!!", LogPrefix, spot.name, NextSpotIndex, #PhallainaSpots))
    SpotFailures  = 0
    NextSpotIndex = NextSpotIndex + 1
    ChangeState(CharacterState.prefarm, "Prefarm")
end

function CharacterState.prefarm()
    if not SessionActive then
        local windowEnd = PhallainaWindowStart + PhallainaWindowLength
        if os.time() >= windowEnd then
            if TestModeOneCycle then
                Echo(string.format("The Phallaina window closed before fishing started..!!"), LogPrefix)
                LogInfo(string.format("%s The Phallaina window closed before fishing started..!!", LogPrefix))
                State = nil
                return
            end

            LogInfo(string.format("%s Could not start a session before the Phallaina window closed..!!", LogPrefix))
            ChangeState(CharacterState.returnToBase, "ReturnToBase")
            return
        end

        if not StartSession(PresetPrepJail, "prefarm", windowEnd) and State then
            Wait(RetryDelay)
        end

        return
    end

    if IsFodderComplete() then
        if not StopSession("fodder complete") then
            return
        end

        TestCycleDone = true
        LogInfo(string.format("%s Banked: Phallaina %d, Unbegotten %d..!!", LogPrefix, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten)))
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    if IsSessionComplete() then
        if not StopSession("Phallaina window closed") then
            return
        end

        TestCycleDone = true
        LogInfo(string.format("%s Window over: Phallaina %d, Unbegotten %d..!!", LogPrefix, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten)))
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    TrackIntuition()
    KeepSessionFishing()
    Wait(ActionDelay)
end

function CharacterState.moveToWhaleSpot()
    if not MoveToSpot(WhaleSpot) then
        LogDebug(string.format("%s Could not reach the whale spot - retrying..!!", LogPrefix))
        Wait(RetryDelay)
        return
    end

    LogInfo(string.format("%s At %s. Whale window opens in %s..!!", LogPrefix, WhaleSpot.name, FormatDuration(WhaleWindowStart - os.time())))
    ChangeState(CharacterState.whaleWindow, "WhaleWindow")
end

function CharacterState.whaleWindow()
    if not SessionActive then
        local windowEnd = WhaleWindowStart + WeatherPeriodSeconds
        if os.time() >= windowEnd then
            Echo(string.format("The whale window closed before fishing started..!!"), LogPrefix)
            LogInfo(string.format("%s The whale window closed before fishing started..!!", LogPrefix))
            State = nil
            return
        end

        -- Without fodder the whale cannot be hooked, so the window opens on the prep preset
        -- and AutoHook carries it through to the whale itself once Intuition is up
        local hasFodder = IsFodderComplete()
        local preset    = hasFodder and PresetPerfectJail or PresetPrepJail
        if not StartSession(preset, hasFodder and "whale window" or "whale window (fodder)", windowEnd) and State then
            Wait(RetryDelay)
        end

        return
    end

    if IsWhaleCaught() then
        if not StopSession("Sidereal Whale caught") then
            return
        end

        ChangeState(CharacterState.finish, "Finish")
        return
    end

    if IsSessionComplete() then
        if not StopSession("whale window closed") then
            return
        end

        ChangeState(CharacterState.finish, "Finish")
        return
    end

    TrackIntuition()
    KeepSessionFishing()
    Wait(ActionDelay)
end

function CharacterState.finish()
    local outcome = IsWhaleCaught() and "SIDEREAL WHALE CAUGHT" or "Finished without the whale"
    LogInfo(string.format("%s %s. Phallaina %d, Unbegotten %d, E.B.E. %d, %s, spots used %d/%d..!!", LogPrefix, outcome, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten), GetCatchTotal(FishEBE), DescribeIntuition(), NextSpotIndex - 1, #PhallainaSpots))

    ParkWhileIdle()
    Finished = true
end

----------------
--    Main    --
----------------

function RunSiderealWhale()
    if not PrepareSiderealWhale() then
        return false
    end

    LogInfo(string.format("%s Fishing for %s at %s in %s..!!", LogPrefix, FishSiderealWhale, SpotName, ZoneName))
    ChangeState(CharacterState.awaitingCampaign, "AwaitingCampaign")

    while State and not Finished do
        if IsDead() or IsInCombat() or IsBoundByDuty() or IsInDutyQueue() then
            Echo(string.format("Cannot continue while dead, in combat, in a duty or queued..!!"), LogPrefix)
            LogInfo(string.format("%s Cannot continue while dead, in combat, in a duty or queued..!!", LogPrefix))
            return false
        end

        if SessionActive and not AtFishingZone() then
            Echo(string.format("Left the fishing zone during a session..!!"), LogPrefix)
            LogInfo(string.format("%s Left the fishing zone during a session..!!", LogPrefix))
            return false
        end

        if not TestModeOneCycle and WhaleWindowStart and State ~= CharacterState.awaitingCampaign and State ~= CharacterState.finish and not SessionActive and os.time() >= WhaleWindowStart + WeatherPeriodSeconds then
            Echo(string.format("The whale window closed before fishing started..!!"), LogPrefix)
            LogInfo(string.format("%s The whale window closed before fishing started..!!", LogPrefix))
            return false
        end

        if not SessionActive and State ~= CharacterState.awaitingCampaign and State ~= CharacterState.travelToZone and State ~= CharacterState.finish and not IsInZone(ZoneId) then
            ChangeState(CharacterState.travelToZone, "TravelToZone")
        end

        State()

        if State and not Finished then
            Wait(ActionDelay)
        end
    end

    return Finished
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("SiderealWhale script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s SiderealWhale script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunSiderealWhale())

--============================== END =============================--
