--[=====[
[[SND Metadata]]
author: Mo
version: 1.1.1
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
    description: Hours before the whale window to arrive and start pre-farming Phallaina. 3h = 2 attempts, 4h = 3, 5h = 4.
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

--------------------
--    Campaign    --
--------------------

WhaleWindowStart     = nil
PhallainaWindowStart = nil
NextSpotIndex        = 1
IdleTeleported       = false
TestCycleDone        = false
Finished             = false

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
QuitRequestedAt  = nil
LastStartAttempt = 0

-------------------
--    Logging    --
-------------------

LoggedFirstChat   = false
LoggedFirstLand   = false
LastWaitKey       = nil
LastWaitAt        = 0
LastSkippedWindow = nil
LoggedDivergence  = {}

--============================ CONSTANT ==========================--

----------------------------
--    State Management    --
----------------------------

CharacterState = {}

------------------
--    Timing    --
------------------

EorzeaDaySeconds       = 4200
WeatherPeriodSeconds   = 1400
PhallainaWindowLength  = 700
MinWindowSeconds       = 120
StartRetrySeconds      = 10
WaitHeartbeatSeconds   = 300
ArrivalTolerance       = 3.0
MountDistanceThreshold = 150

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

TrackedFishItemIds = {
    [FishPhallaina]     = 36521,
    [FishUnbegotten]    = 36520,
    [FishEBE]           = 36519,
    [FishSiderealWhale] = 41412,
}

CatchMarkers         = { "You land", "You catch", "ilms" }
ChatterMarkers       = { "AutoHook", "preset", "Preset", "[SiderealWhale]" }

---------------------
--    Positions    --
---------------------

BaseSpot = {
    name = "Base (island centre)",
    x = 177.90, y = 235.00, z = -218.64,
}

PhallainaSpots = {
    { name = "Phallaina 1 (west)",      x = 116.71, y = 231.36, z = -184.94 },
    { name = "Phallaina 2 (east)",      x = 241.63, y = 234.05, z = -197.32 },
    { name = "Phallaina 3 (northwest)", x = 132.88, y = 233.42, z = -263.78 },
    { name = "Phallaina 4 (south)",     x = 191.09, y = 231.84, z = -138.05 },
}

WhaleSpot = {
    name = "Whale window",
    x = 212.21, y = 233.85, z = -268.79,
}

--=========================== FUNCTIONS ==========================--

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
    LogInfo(string.format(message, ...))
end

function ChangeState(newState, label)
    LastWaitKey = nil
    LastWaitAt  = 0
    State = newState
    LogInfo(string.format("%s State Changed -> %s", LogPrefix, label))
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
        LogInfo(string.format("%s Catch baseline: %s x%d in inventory.", LogPrefix, name, BaselineItems[name]))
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
                LogInfo(string.format("%s NOTE: %s catch signals disagree - chat saw %d, inventory saw %d. Using the higher.", LogPrefix, name, chat, delta))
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
        LogInfo(string.format("%s Fisher's Intuition GAINED (cycle %d). E.B.E.-9318 caught so far: %d.", LogPrefix, IntuitionCycles, GetCatchTotal(FishEBE)))
    else
        local held = IntuitionGainedAt and (os.time() - IntuitionGainedAt) or 0
        IntuitionSeconds  = IntuitionSeconds + held
        IntuitionGainedAt = nil
        LogInfo(string.format("%s Fisher's Intuition EXPIRED after %s.", LogPrefix, FormatDuration(held)))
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
    local current  = GetCurrentWeatherId(ZoneId, periodStart + 60)
    local previous = GetCurrentWeatherId(ZoneId, periodStart - 60)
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

--------------------
--    Movement    --
--------------------

function HasCoordinates(spot)
    return spot ~= nil
        and type(spot.x) == "number"
        and type(spot.y) == "number"
        and type(spot.z) == "number"
end

function MoveToBase()
    if not HasCoordinates(BaseSpot) then
        LogInfo(string.format("%s WARNING: base has no coordinates.", LogPrefix))
        return false
    end

    WaitForNavMesh()

    local playerPos = GetPlayerPosition()
    local target    = Vector3(BaseSpot.x, BaseSpot.y, BaseSpot.z)
    local distance  = playerPos and GetDistance(playerPos, target) or math.huge

    if distance <= ArrivalTolerance then
        return true
    end

    if distance > MountDistanceThreshold and CanMount() then
        Mount()
        Wait(0.3)
        local fly = CanFly()
        LogInfo(string.format("%s %s to %s (%.1f, %.1f), %.0fy away.", LogPrefix, fly and "Flying" or "Riding", BaseSpot.name, BaseSpot.x, BaseSpot.z, distance))
        MoveTo(BaseSpot.x, BaseSpot.y, BaseSpot.z, 0, fly)
        while IsMounted() do
            Dismount()
            Wait(1)
        end
    else
        LogInfo(string.format("%s Walking to %s (%.1f, %.1f), %.0fy away.", LogPrefix, BaseSpot.name, BaseSpot.x, BaseSpot.z, distance))
        MoveTo(BaseSpot.x, BaseSpot.y, BaseSpot.z)
    end

    Wait(0.3)

    local landedPos = GetPlayerPosition()
    if not landedPos or GetDistance(landedPos, target) > ArrivalTolerance then
        LogInfo(string.format("%s Failed to reach %s.", LogPrefix, BaseSpot.name))
        return false
    end

    return true
end

function MoveToCastingSpot(spot)
    if not HasCoordinates(spot) then
        LogInfo(string.format("%s WARNING: %s has no coordinates - cannot move there.", LogPrefix, tostring(spot and spot.name)))
        return false
    end

    WaitForNavMesh()

    local target = Vector3(spot.x, spot.y, spot.z)
    LogInfo(string.format("%s Walking out to %s (%.1f, %.1f).", LogPrefix, spot.name, spot.x, spot.z))

    while IsMounted() do
        Dismount()
        Wait(1)
    end

    MoveTo(spot.x, spot.y, spot.z)
    Wait(0.3)

    local arrivedPos = GetPlayerPosition()
    if not arrivedPos or GetDistance(arrivedPos, target) > ArrivalTolerance then
        LogInfo(string.format("%s Failed to reach %s.", LogPrefix, spot.name))
        return false
    end

    return true
end

---------------------
--    Prechecks    --
---------------------

function ValidateSpots()
    local problems = {}

    if not HasCoordinates(BaseSpot) then
        table.insert(problems, "BaseSpot")
    end
    for index, spot in ipairs(PhallainaSpots) do
        if not HasCoordinates(spot) then
            table.insert(problems, string.format("PhallainaSpots[%d]", index))
        end
    end
    if not HasCoordinates(WhaleSpot) then
        table.insert(problems, "WhaleSpot")
    end

    if #problems > 0 then
        LogInfo(string.format("%s Cannot run: missing coordinates for %s.", LogPrefix, table.concat(problems, ", ")))
        LogInfo(string.format("%s Capture them with BigFishCoordCapture.lua at %s and fill in the tables at the top of this script.", LogPrefix, SpotName))
        return false
    end

    return true
end

function ReportConsumables()
    local baitCount    = GetItemCount(BaitItemId)
    local cordialCount = GetItemCount(CordialItemId)
    local freeSlots    = GetInventoryFreeSlotCount()

    LogInfo(string.format("%s Supplies: Stardust x%d, Hi-Cordial x%d, %d free inventory slots.", LogPrefix, baitCount, cordialCount, freeSlots))

    if baitCount <= 0 then
        LogInfo(string.format("%s WARNING: no Stardust - every preset in the chain force-swaps to it.", LogPrefix))
    end
    if cordialCount <= 0 then
        LogInfo(string.format("%s WARNING: no Hi-Cordial - Patience and Chum will stall on GP.", LogPrefix))
    end
    if freeSlots < MinInventoryFreeSlots then
        LogInfo(string.format("%s WARNING: only %d free inventory slots (want %d) - catches may not register.", LogPrefix, freeSlots, MinInventoryFreeSlots))
    end
end

-------------------
--    Fishing    --
-------------------

function StartSession(presetName, label, endsAt)
    if not IsPlayerAvailable() then
        return false
    end

    LogInfo(string.format("%s Selecting AutoHook preset '%s' (%s), running until %s.", LogPrefix, presetName, label, FormatEorzeaClock(endsAt)))
    ClearAutoHookAnonymousPresets()
    SetAutoHookPreset(presetName)
    SetAutoHookState(true)
    Wait(1)

    SessionActive    = true
    SessionLabel     = label
    SessionEndsAt    = endsAt
    QuitRequestedAt  = nil
    LastStartAttempt = 0

    KeepSessionFishing()
    return true
end

function KeepSessionFishing()
    if not SessionActive or QuitRequestedAt then
        return
    end
    if IsFishing() or IsGathering() or not IsPlayerAvailable() then
        return
    end

    local now = os.time()
    if (now - LastStartAttempt) < StartRetrySeconds then
        return
    end

    LastStartAttempt = now
    Execute("/ahstart")
end

function StopSession(reason)
    if not SessionActive then
        return
    end

    LogInfo(string.format("%s Ending session (%s): %s", LogPrefix, tostring(SessionLabel), reason))
    ReportCatchSignalDivergence()
    SetAutoHookState(false)

    if IsFishing() or IsGathering() then
        ExecuteAction(CharacterAction.Actions.quitFishing)
        Wait(0.3)
    end

    SessionActive   = false
    SessionLabel    = nil
    SessionEndsAt   = nil
    QuitRequestedAt = nil
end

function IsSessionComplete()
    if not SessionActive then
        return true
    end

    if not SessionEndsAt or os.time() < SessionEndsAt then
        return false
    end

    if IsFishing() or IsGathering() then
        if not QuitRequestedAt then
            QuitRequestedAt = os.time()
            LogInfo(string.format("%s Window closed for %s - forcing quit in %ds.", LogPrefix, tostring(SessionLabel), ForceQuitDelaySeconds))
        end
        if os.time() - QuitRequestedAt >= ForceQuitDelaySeconds then
            ExecuteAction(CharacterAction.Actions.quitFishing)
            Wait(0.3)
        end
        return false
    end

    return true
end

function ContainsAny(message, markers)
    for _, marker in ipairs(markers) do
        if message:find(marker, 1, true) then
            return true
        end
    end
    return false
end

function GetCatchCount(message, fishName)
    if ContainsAny(message, ChatterMarkers) then
        return 0
    end
    if not message:lower():find(fishName:lower(), 1, true) then
        return 0
    end
    if not ContainsAny(message, CatchMarkers) then
        return 0
    end

    return tonumber(message:match("[Yy]ou land (%d+)")) or 1
end

function OnChatMessage()
    if not LoggedFirstChat then
        LoggedFirstChat = true
        LogInfo(string.format("%s CHAT PROBE: handler is live. type=%s sender=%s messageType=%s message=%s", LogPrefix, tostring(TriggerData and TriggerData.type), tostring(TriggerData and TriggerData.sender), type(TriggerData and TriggerData.message), tostring(TriggerData and TriggerData.message)))
    end

    local message = TriggerData and TriggerData.message

    if type(message) ~= "string" then
        return
    end

    if not LoggedFirstLand and message:find("land", 1, true) then
        LoggedFirstLand = true
        LogInfo(string.format("%s CHAT PROBE: first 'land' message seen verbatim: [%s]", LogPrefix, message))
    end

    local whale = GetCatchCount(message, FishSiderealWhale)
    if whale > 0 then
        ChatCatches[FishSiderealWhale] = (ChatCatches[FishSiderealWhale] or 0) + whale
        LogInfo(string.format("%s CAUGHT SIDEREAL WHALE: %s", LogPrefix, message))
        return
    end

    local phallaina = GetCatchCount(message, FishPhallaina)
    if phallaina > 0 then
        ChatCatches[FishPhallaina] = (ChatCatches[FishPhallaina] or 0) + phallaina
        LogInfo(string.format("%s Phallaina banked (%d total): %s", LogPrefix, GetCatchTotal(FishPhallaina), message))
        return
    end

    local unbegotten = GetCatchCount(message, FishUnbegotten)
    if unbegotten > 0 then
        ChatCatches[FishUnbegotten] = (ChatCatches[FishUnbegotten] or 0) + unbegotten
        LogInfo(string.format("%s Unbegotten caught (%d total).", LogPrefix, GetCatchTotal(FishUnbegotten)))
        return
    end

    local ebe = GetCatchCount(message, FishEBE)
    if ebe > 0 then
        ChatCatches[FishEBE] = (ChatCatches[FishEBE] or 0) + ebe
        LogInfo(string.format("%s E.B.E.-9318 caught (%d total).", LogPrefix, GetCatchTotal(FishEBE)))
    end
end

------------------
--    States    --
------------------

function CharacterState.awaitingCampaign()
    if TestModeOneCycle then
        LogInfo(string.format("%s TEST MODE: ignoring the whale forecast, running one Phallaina cycle.", LogPrefix))
        BaselineCaptured = false
        ChangeState(CharacterState.travelToZone, "TravelToZone")
        return
    end

    WhaleWindowStart = FindNextWhaleWindow(os.time())

    if not WhaleWindowStart then
        LogWait("nowindow", "%s No Sidereal Whale window found within %d days. Waiting.", LogPrefix, ScanHorizonDays)
        Wait(60)
        return
    end

    if os.time() >= WhaleWindowStart - PrepLeadSeconds then
        local skipped   = WhaleWindowStart
        local nextStart = FindNextWhaleWindow(skipped + WeatherPeriodSeconds)

        if not nextStart then
            LogWait("nowindow", "%s No Sidereal Whale window found within %d days. Waiting.", LogPrefix, ScanHorizonDays)
            Wait(60)
            return
        end

        if LastSkippedWindow ~= skipped then
            LastSkippedWindow = skipped
            LogInfo(string.format("%s A whale window is already open or inside its prep lead - targeting the next one instead.", LogPrefix))
        end

        WhaleWindowStart = nextStart
    end

    local campaignStart  = WhaleWindowStart - (LeadHours * 3600)
    local secondsToStart = campaignStart - os.time()

    if secondsToStart > 0 then
        LogWait("waiting", "%s Next window in %s (%s). Campaign starts in %s, %d Phallaina attempt(s) planned.", LogPrefix, FormatDuration(WhaleWindowStart - os.time()), FormatEorzeaClock(WhaleWindowStart), FormatDuration(secondsToStart), GetPlannedAttemptCount())

        if UseIdleTeleport and not IdleTeleported and IsPlayerAvailable()
            and not IsFishing() and not IsGathering() and not LifestreamIsBusy() then
            IdleTeleported = true
            LogInfo(string.format("%s Parking at the Lifestream idle destination until the campaign starts.", LogPrefix))
            Teleport("auto")
        end

        Wait(10)
        return
    end

    IdleTeleported   = false
    BaselineCaptured = false
    LogInfo(string.format("%s Campaign starting. Window opens in %s.", LogPrefix, FormatDuration(WhaleWindowStart - os.time())))
    ChangeState(CharacterState.travelToZone, "TravelToZone")
end

function CharacterState.travelToZone()
    if not IsInZone(ZoneId) then
        Teleport(Aetheryte)
        Wait(0.3)
        return
    end

    if not IsPlayerAvailable() then
        return
    end

    ReportConsumables()
    CaptureCatchBaseline()
    ChangeState(CharacterState.returnToBase, "ReturnToBase")
end

function CharacterState.returnToBase()
    if not IsInZone(ZoneId) then
        ChangeState(CharacterState.travelToZone, "TravelToZone")
        return
    end

    if not IsPlayerAvailable() then
        return
    end

    if not MoveToBase() then
        Wait(5)
        return
    end

    ChangeState(CharacterState.planning, "Planning")
end

function CharacterState.planning()
    local now = os.time()

    if TestModeOneCycle then
        if TestCycleDone then
            LogInfo(string.format("%s TEST MODE: cycle complete.", LogPrefix))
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

        LogWait("testnext", "%s TEST MODE: now %s. Phallaina window at %s (in %s); moving out in %s.", LogPrefix, FormatEorzeaClock(now), FormatEorzeaClock(windowStart), FormatDuration(windowStart - now), FormatDuration(prepAt - now))
        Wait(10)
        return
    end

    WhaleWindowStart = FindNextWhaleWindow(now)
    if not WhaleWindowStart then
        LogInfo(string.format("%s Lost track of the whale window. Aborting.", LogPrefix))
        ChangeState(CharacterState.abort, "Abort")
        return
    end

    if now >= WhaleWindowStart - PrepLeadSeconds then
        if IsPhallainaBanked() then
            if GetCatchTotal(FishUnbegotten) < 2 then
                LogInfo(string.format("%s WARNING: only %d Unbegotten seen and Intuition needs 2. Proceeding anyway - AutoHook's own counters decide.", LogPrefix, GetCatchTotal(FishUnbegotten)))
            end
            LogInfo(string.format("%s Phallaina banked. Heading to the whale spot.", LogPrefix))
        else
            LogInfo(string.format("%s Whale window opens in %s without Phallaina - fishing fodder inside the window itself.", LogPrefix, FormatDuration(WhaleWindowStart - now)))
        end
        ChangeState(CharacterState.moveToWhaleSpot, "MoveToWhaleSpot")
        return
    end

    if IsPhallainaBanked() then
        LogWait("banked", "%s Phallaina banked. Holding at base for %s until whale prep.", LogPrefix, FormatDuration((WhaleWindowStart - PrepLeadSeconds) - now))
        Wait(10)
        return
    end

    if NextSpotIndex > #PhallainaSpots then
        LogWait("exhausted", "%s Phallaina spot rotation exhausted (%d used). Holding at base until whale prep.", LogPrefix, #PhallainaSpots)
        Wait(10)
        return
    end

    local windowStart = GetNextPhallainaWindowStart(now, MinWindowSeconds)
    local prepAt      = windowStart - PrepLeadSeconds

    if windowStart + PhallainaWindowLength > WhaleWindowStart - PrepLeadSeconds then
        LogWait("nofit", "%s No further Phallaina window fits before whale prep. Holding at base.", LogPrefix)
        Wait(10)
        return
    end

    if now >= prepAt then
        PhallainaWindowStart = windowStart
        ChangeState(CharacterState.moveToPhallainaSpot, "MoveToPhallainaSpot")
        return
    end

    LogWait("next", "%s Next Phallaina window at %s (in %s); moving out in %s. Spot %d/%d.", LogPrefix, FormatEorzeaClock(windowStart), FormatDuration(windowStart - now), FormatDuration(prepAt - now), NextSpotIndex, #PhallainaSpots)

    Wait(10)
end

function CharacterState.moveToPhallainaSpot()
    local spot = PhallainaSpots[NextSpotIndex]

    if not MoveToCastingSpot(spot) then
        LogInfo(string.format("%s Skipping %s and moving on.", LogPrefix, spot.name))
        NextSpotIndex = NextSpotIndex + 1
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    LogInfo(string.format("%s At %s (spot %d/%d).", LogPrefix, spot.name, NextSpotIndex, #PhallainaSpots))
    NextSpotIndex = NextSpotIndex + 1
    ChangeState(CharacterState.prefarm, "Prefarm")
end

function CharacterState.prefarm()
    if not SessionActive then
        local windowEnd = PhallainaWindowStart + PhallainaWindowLength
        if os.time() >= windowEnd then
            LogInfo(string.format("%s Could not start a session before the Phallaina window closed.", LogPrefix))
            ChangeState(CharacterState.returnToBase, "ReturnToBase")
            return
        end
        if not StartSession(PresetPrepJail, "prefarm", windowEnd) then
            Wait(5)
        end
        return
    end

    if IsFodderComplete() then
        StopSession("fodder complete")
        TestCycleDone = true
        LogInfo(string.format("%s Banked: Phallaina %d, Unbegotten %d.", LogPrefix, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten)))
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    if IsSessionComplete() then
        StopSession("Phallaina window closed")
        TestCycleDone = true
        LogInfo(string.format("%s Window over: Phallaina %d, Unbegotten %d.", LogPrefix, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten)))
        ChangeState(CharacterState.returnToBase, "ReturnToBase")
        return
    end

    TrackIntuition()
    KeepSessionFishing()
    Wait(1)
end

function CharacterState.moveToWhaleSpot()
    if not MoveToCastingSpot(WhaleSpot) then
        LogInfo(string.format("%s Could not reach the whale spot - retrying.", LogPrefix))
        Wait(5)
        return
    end

    LogInfo(string.format("%s At %s. Whale window opens in %s.", LogPrefix, WhaleSpot.name, FormatDuration(WhaleWindowStart - os.time())))
    ChangeState(CharacterState.whaleWindow, "WhaleWindow")
end

function CharacterState.whaleWindow()
    if not SessionActive then
        local windowEnd = WhaleWindowStart + WeatherPeriodSeconds
        if os.time() >= windowEnd then
            LogInfo(string.format("%s Could not start a session before the whale window closed.", LogPrefix))
            ChangeState(CharacterState.finish, "Finish")
            return
        end

        -- Without fodder the whale cannot be hooked, so the window opens on the prep preset
        -- and AutoHook carries it through to the whale itself once Intuition is up
        local hasFodder = IsFodderComplete()
        local preset    = hasFodder and PresetPerfectJail or PresetPrepJail

        if not StartSession(preset, hasFodder and "whale window" or "whale window (fodder)", windowEnd) then
            Wait(5)
        end
        return
    end

    if IsWhaleCaught() then
        StopSession("Sidereal Whale caught")
        ChangeState(CharacterState.finish, "Finish")
        return
    end

    if IsSessionComplete() then
        StopSession("whale window closed")
        ChangeState(CharacterState.finish, "Finish")
        return
    end

    TrackIntuition()
    KeepSessionFishing()
    Wait(1)
end

function CharacterState.abort()
    StopSession("aborting")

    if IsInZone(ZoneId) and IsPlayerAvailable() then
        MoveToBase()
    end

    LogInfo(string.format("%s Campaign aborted. Phallaina %d, Unbegotten %d, E.B.E. %d, %s, spots used %d/%d.", LogPrefix, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten), GetCatchTotal(FishEBE), DescribeIntuition(), NextSpotIndex - 1, #PhallainaSpots))
    ChangeState(CharacterState.finish, "Finish")
end

function CharacterState.finish()
    StopSession("finished")

    local outcome = IsWhaleCaught() and "SIDEREAL WHALE CAUGHT" or "Finished without the whale"
    LogInfo(string.format("%s %s. Phallaina %d, Unbegotten %d, E.B.E. %d, %s, spots used %d/%d.", LogPrefix, outcome, GetCatchTotal(FishPhallaina), GetCatchTotal(FishUnbegotten), GetCatchTotal(FishEBE), DescribeIntuition(), NextSpotIndex - 1, #PhallainaSpots))

    if UseIdleTeleport and IsPlayerAvailable() and not IsFishing() and not IsGathering() and not LifestreamIsBusy() then
        LogInfo(string.format("%s Returning to the Lifestream idle destination.", LogPrefix))
        Teleport("auto")
        Wait(3)
    end

    Finished = true
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Target: %s at %s, %s.", LogPrefix, FishSiderealWhale, SpotName, ZoneName))
LogInfo(string.format("%s Lead time %dh, prep lead %ds, %d Phallaina attempt(s) planned across %d spot(s).", LogPrefix, LeadHours, PrepLeadSeconds, GetPlannedAttemptCount(), #PhallainaSpots))

if GetPlannedAttemptCount() < 1 then
    LogInfo(string.format("%s WARNING: LeadHours=%d leaves no room for a Phallaina window before whale prep. Raise it to at least 2.", LogPrefix, LeadHours))
end

if not ValidateSpots() then
    return
end

if not GetClassJobId(18) then
    LogInfo(string.format("%s Switching to Fisher.", LogPrefix))
    Execute("/gs change Fisher")
    Wait(1)
end

ChangeState(CharacterState.awaitingCampaign, "AwaitingCampaign")

while not Finished do
    State()
    Wait(1)
end

LogInfo(string.format("%s Script finished.", LogPrefix))

--============================== END =============================--
