--[=====[
[[SND Metadata]]
author: Mo
version: 1.0.4
description: Delubrum Reginae - Coordinates party entry, boss fights and recovery after wipes
plugin_dependencies:
- AntiAfkKick-Dalamud
- BossModReborn
- Lifestream
- RotationSolver
- SkipCutscene
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Accounts:
    description: |
      Enter the exact character name of each party member, one per line.
      Include the character running this script.
    default: []
  PrimaryPlayer:
    description: Enable on the account that registers with Sjeros. Other accounts accept the duty offer.
    default: false
  MaxRuns:
    description: Number of clears before the primary stops. Set to 0 for no limit. Stop the other accounts manually.
    default: 0
    min: 0
    max: 100
  RequiredPartySize:
    description: Party size required to register or accept a duty offer.
    default: 5
    min: 1
    max: 8
  PartyWaitMinutes:
    description: Minutes to wait for the full party before each queue. Set to 0 for no limit. A positive limit stops the farm when it expires.
    default: 0
    min: 0
  RepairThreshold:
    description: Repair between duties at this gear condition percentage. Set to 0 to disable repairs.
    default: 40
    min: 0
    max: 100
  DeathWait:
    description: Seconds to wait for a raise after a confirmed boss kill before returning alone.
    default: 180
    min: 0
  LootWait:
    description: Seconds to wait at the final chests before leaving.
    default: 5
    min: 0
  AbortOnStranger:
    description: Leave the duty if a player outside the Accounts list is detected.
    default: true
  StrangerCooldown:
    description: Seconds to wait before requeueing after leaving because of a stranger.
    default: 3600
    min: 60
    max: 7200

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

AccountsConfig    = Config.Get("Accounts")
PrimaryPlayer     = Config.Get("PrimaryPlayer")
MaxRuns           = Config.Get("MaxRuns")
RequiredPartySize = Config.Get("RequiredPartySize")
PartyWaitMinutes  = Config.Get("PartyWaitMinutes")
RepairThreshold   = Config.Get("RepairThreshold")
DeathWait         = Config.Get("DeathWait")
LootWait          = Config.Get("LootWait")
AbortOnStranger   = Config.Get("AbortOnStranger")
StrangerCooldown  = Config.Get("StrangerCooldown")
LogPrefix         = "[DR(Normal)]"

----------------------------
--    State Management    --
----------------------------

RunCount              = 0
StopFlag              = false  -- End this pass through the route.
StopScript            = false  -- End the farm.
StrangerCooldownUntil = nil

QueueRequested = false  -- Only the registering account owns the queue.
OfferAccepted  = false  -- Duty Ready window.
EntryLogged    = false
SealedLogged   = false

EnabledYesAlready = false
CombatState       = { rotation = "off", ai = false }
RoutePathStarted  = false

Wiped             = false
SoloRecovery      = false
WipeLatched       = false
WipeSeenAt        = nil
WipeLatchedAt     = nil
SoloReturnAllowed = false  -- The party defeated the boss while this character was down.

BossKilled         = {}
LootCollected      = {}
LastClearedSegment = nil
ReplayingRoute     = false
RetryCount         = 0

UpcomingBossIndex  = nil
ArenaJoinBossIndex = nil
ArenaJoinSource    = nil
WaypointsMoved     = 0
InTrapPassage      = false

--------------------
--    Accounts    --
--------------------

Accounts  = {}
Whitelist = {}

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

PollDelay   = 0.2
ActionDelay = 0.3
StepDelay   = 0.5
CheckDelay  = 1
MenuDelay   = 1.5
SettleDelay = 2
RetryDelay  = 5

ReadyTimeout      = 300
PromptTimeout     = 5
QueueCheckTimeout = 15
BoundTimeout      = 900  -- Retry entry after a 15-minute muster.
DutyExitTimeout   = 60
EntryWait         = 20

PartyCheckDelay     = 2
PartyWaitWindow     = 300  -- Recheck the party in bounded intervals when no limit is set.
RegroupDelay        = 3
RegroupTimeout      = 300
RetryLogInterval    = 15
CooldownPollDelay   = 10
CooldownLogInterval = 300

SlowStartWait           = 5
WaypointTimeout         = 90
ApproachTimeout         = 20
TransitionTimeout       = 15
LiftTimeout             = 180
TeleportCrystalTimeout  = 30
ArenaTeleportSettleTime = 15

BossEngageTimeout = 30
WalkInGrace       = 20
BossSettleTime    = 4
BossTimeout       = 600   -- Restart combat helpers at this interval.
FightTimeout      = 1800  -- Leave this duty and retry.

RaiseHoldTimeout  = 90
ConvoyTimeout     = 45
RecoveryTimeout   = 300
WipeConfirmWindow = 30
WipeClickDelay    = 5  -- Give all accounts time to see the wipe before the first respawn.

PostBossGatherTimeout = 300
PostBossStableTime    = 10
PostBossReleaseGrace  = 3
CatchUpGatherTimeout  = 30

--------------------
--    Movement    --
--------------------

SlowStartCount = 3  -- Opening waypoints with an extra pause.
StopDistance   = 3
WaypointMargin = 2  -- Extra tolerance when the path ends just short.
NpcRange       = 3
BossRange      = 5
EdgeRange      = 2
PadRange       = 1.5
PadLandingDist = 20

PartyGatherDist     = 20
EntranceConfirmDist = 80
RaiseRange          = 28
ConvoyDist          = 25
ConvoyMargin        = 2

------------------
--    Travel    --
------------------

SealedAreaPrompt        = "Move immediately to sealed area?"
TeleportCrystalName     = "Teleportation Crystal"
TeleportCrystalPrompt   = "Use the crystal to teleport?"
TeleportCrystalApproach = {  0.05, 0.00, 345.51 }
TeleportCrystalPosition = { -9.38, 0.11, 336.69 }
TeleportCrystalMoveDist = 80

--------------------
--    Delubrum    --
--------------------

ZoneID       = 936
Gangos       = 915
HubAetheryte = "Gangos"
EntryNpcId   = 1032080
EntryNpcX    = -29.862
EntryNpcY    = -0.4095392
EntryNpcZ    = -34.3786
MenuPath     = { 1, 0 }

-----------------
--    Route    --
-----------------

Route = {
    {
        Name       = "Trinity Seeker (to launch pad)",
        Waypoints  = {
            {   -2.84,   38.00,  471.59 },
            {   -4.62,   30.00,  438.68 },
            {   -1.81,   30.00,  424.05 },
        },
        PadStart   = {   -0.95,   30.00,  422.36 },
        PadDir     = {       0,       0,      -1 },
        PadLanding = {    0.29,    8.00,  312.97 },
    },
    {
        Name      = "Trinity Seeker",
        Boss      = "Trinity Seeker",
        Waypoints = {
            {    0.29,    8.00,  312.97 },
        },
        Loot      = { {    0.02,    7.98,  258.38 } },
    },
    {
        Name      = "Dahu",
        Boss      = "Dahu",
        TrapPause = true,
        Waypoints = {
            {    0.01,    8.00,  258.54 },
            {    0.48,    8.00,  227.62 },
            {    7.20,    8.00,  215.30 },
            {   78.68,   12.00,  210.47 },
            {   82.32,   12.00,  175.77 },
        },
        Loot      = { {   82.14,   11.98,  114.43 } },
    },
    {
        Name       = "Queen's Guard (to lift)",
        Waypoints  = {
            {   82.45,   12.00,  115.08 },
            -- Short hops keep vnavmesh clear of the north wall.
            {   79.00,   12.00,  107.00 },
            {   73.00,   12.00,   93.00 },
            {   70.47,   12.02,   85.80 },
            {   70.18,   12.00,   44.62 },
            {   90.54,   12.00,   43.56 },
        },
        PadStart   = {   91.57,   12.00,   43.15 },
        PadDir     = {       1,       0,       0 },
        PadLanding = {  202.47,  -72.00,  -20.34 },
    },
    {
        Name             = "Queen's Guard",
        Boss             = "Queen's Knight",
        CombatSettleOnly = true,
        Waypoints        = {
            {  202.47,  -72.00,  -20.34 },
            {  237.20,  -80.00,  -58.15 },
            {  243.73,  -80.00,  -76.56 },
            {  243.85,  -86.78, -129.29 },
        },
        Loot             = { {  244.01,  -86.02, -183.73 } },
    },
    {
        Name      = "Bozjan Phantom",
        Boss      = "Bozjan Phantom",
        Waypoints = {
            {  244.05,  -86.00, -183.58 },
            {  244.06,  -88.00, -247.17 },
            {  202.36,  -96.00, -288.53 },
            {  201.88,  -97.00, -338.27 },
        },
        Loot      = { {  201.98,  -97.00, -396.72 } },
    },
    {
        Name            = "Descend -> portal",
        TrapPause       = true,
        Waypoints       = {
            {  202.03,  -97.00, -396.89 },
            {  213.68,  -95.95, -429.00 },
            {  214.35, -100.00, -463.77 },
            {  208.07, -100.00, -463.57 },
            {  177.50, -100.00, -464.32 },
            {  175.65, -101.44, -448.88 },
            {  159.40, -105.59, -447.28 },
        },
        TransitionStart = {  155.35, -106.89, -449.63 },
        TransitionDir   = {   -0.90,       0,   -0.44 },
    },
    {
        Name      = "Trinity Avowed",
        Boss      = "Trinity Avowed",
        TrapPause = true,
        Waypoints = {
            { -229.70, -171.24,   33.05 },
            { -237.44, -174.00,   18.09 },
            { -271.78, -174.00,   17.23 },
            { -272.17, -182.11,  -46.47 },
        },
        Loot      = { { -272.11, -182.02,  -98.59 } },
    },
    {
        Name       = "Descend to Queen (to lift)",
        Waypoints  = {
            { -271.91, -182.00,  -97.03 },
            { -272.05, -182.00, -136.80 },
        },
        PadStart   = { -271.49, -182.00, -137.71 },
        PadDir     = {       0,       0,      -1 },
        PadLanding = { -295.12, -182.00, -236.44 },
    },
    {
        Name      = "The Queen",
        Boss      = "The Queen",
        WalkIn    = true,
        Waypoints = {
            { -295.12, -182.00, -236.44 },
            { -294.86, -182.00, -261.05 },
            { -272.96, -182.00, -272.06 },
            { -272.52, -175.00, -355.80 },
            { -272.53, -175.00, -372.27 },
            { -272.21, -175.00, -406.66 },
        },
        Loot      = {
            { -274.25, -175.01, -437.22 },
            { -269.67, -175.01, -437.34 },
        },
        Exit      = true,
    },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopRoutePath()
    if RoutePathStarted then
        if PathIsRunning() or PathfindInProgress() then
            PathStop()
        end

        RoutePathStarted = false
    end
end

function StartRoutePath(x, y, z, directional)
    if not IsBoundByDuty() or not IsInZone(ZoneID) or IsBetweenAreas() then
        return AbortRun("Cannot start a route outside Delubrum Reginae")
    end

    if not RoutePathStarted and (PathIsRunning() or PathfindInProgress()) then
        return AbortRun("Another path is already active")
    end

    if directional then
        RoutePathStarted = true
        PathMoveDir(x, y, z)
        return true
    end

    if not PathfindAndMoveTo(x, y, z, false) then
        LogDebug(string.format("%s Route path request declined..!!", LogPrefix))
        return false
    end

    RoutePathStarted = true
    return true
end

function WithdrawQueue()
    if not QueueRequested or IsBoundByDuty() or IsBetweenAreas() then
        return
    end

    if IsOutsideDuty() then
        QueueRequested = false
        return
    end

    if not DFCancelQueue() then
        LogDebug(string.format("%s Queue withdrawal unavailable, keeping the current registration..!!", LogPrefix))
        return
    end

    -- CancelQueue sends a request. Keep ownership until both queue indicators clear.
    QueueRequested = not IsOutsideDuty()
end

function OnCleanup()
    StopRoutePath()
    WithdrawQueue()

    if CombatState.rotation ~= "off" or CombatState.rotationPending then
        RotationSolverSetModeWithState(CombatState, "off", ActionDelay)
    end

    if CombatState.ai or CombatState.aiPending then
        BossModRebornSetAIWithState(CombatState, false, ActionDelay)
    end

    if EnabledYesAlready then
        SetYesAlready(false)
        if WaitUntil(function() return IsYesAlreadyRunning() == false end, PromptTimeout, PollDelay) then
            EnabledYesAlready = false
        else
            Echo(string.format("Check YesAlready after cleanup..!!"), LogPrefix)
            LogInfo(string.format("%s Check YesAlready after cleanup..!!", LogPrefix))
        end
    end

    if CombatState.rotationPending or CombatState.aiPending then
        Echo(string.format("Check rotation and AI after cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check rotation and AI after cleanup..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function PrepareSettings()
    MaxRuns           = tonumber(MaxRuns) or 0
    RequiredPartySize = tonumber(RequiredPartySize) or 5
    PartyWaitMinutes  = tonumber(PartyWaitMinutes) or 0
    RepairThreshold   = tonumber(RepairThreshold) or 40
    DeathWait         = tonumber(DeathWait) or 180
    LootWait          = tonumber(LootWait) or 5
    StrangerCooldown  = tonumber(StrangerCooldown) or 3600
end

function AddConfiguredAccount(name)
    if name == nil then
        return
    end

    name = tostring(name):gsub("^%s+", ""):gsub("%s+$", "")

    local key = name:lower()
    if name ~= "" and not Whitelist[key] then
        Accounts[#Accounts + 1] = name
        Whitelist[key] = true
    end
end

-- SND lists are zero-based. Also accept Lua tables and names separated by commas or lines.
function LoadAccounts()
    local accountCount = type(AccountsConfig) == "userdata" and AccountsConfig.Count
    if type(accountCount) == "number" then
        for i = 0, accountCount - 1 do
            AddConfiguredAccount(AccountsConfig[i])
        end
    elseif type(AccountsConfig) == "table" then
        for _, name in ipairs(AccountsConfig) do
            AddConfiguredAccount(name)
        end
    elseif type(AccountsConfig) == "string" then
        for name in AccountsConfig:gmatch("[^\r\n,]+") do
            AddConfiguredAccount(name)
        end
    end
end

function Setup()
    if not IsOutsideDuty() or PathIsRunning() or PathfindInProgress() or IsAddonReady("ContentsFinderConfirm") or IsAddonReady("SelectYesno") then
        return AbortRun("Start outside a duty with no queue, movement or confirmation open")
    end

    local myName = GetCharacterName()
    if not myName or myName == "" or not Whitelist[myName:lower()] then
        return AbortRun("Accounts must include this character's exact name")
    end

    LogInfo(string.format("%s Checking YesAlready, RotationSolver and BMR AI..!!", LogPrefix))

    local enabled = IsYesAlreadyRunning()
    if enabled == nil or not CombatPluginsIdle() then
        Echo(string.format("Check YesAlready and start with rotation and AI idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check YesAlready and start with rotation and AI idle..!!", LogPrefix))
        return false
    end

    if not enabled then
        EnabledYesAlready = true
        SetYesAlready(true)
        if not WaitUntil(IsYesAlreadyRunning, PromptTimeout, PollDelay) then
            return AbortRun("Could not confirm YesAlready startup")
        end
    end

    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) or not BossModRebornSetAIWithState(CombatState, true, ActionDelay) then
        return AbortRun("Could not confirm rotation and AI startup")
    end

    return true
end

------------------
--    Safety    --
------------------

function FindStranger()
    if not AbortOnStranger or next(Whitelist) == nil then
        return nil
    end

    local len = Svc.Party and Svc.Party.Length
    if len then
        for i = 0, len - 1 do
            local nm = PartyMemberName(Svc.Party[i])
            if nm and nm ~= "" and not Whitelist[nm:lower()] then
                return nm
            end
        end
    end

    local other = Entity.NearestOtherCharacter
    if other then
        local nm = other.Name
        if nm and type(nm) ~= "string" then
            nm = nm.TextValue
        end

        if type(nm) == "string" and nm ~= "" and not Whitelist[nm:lower()] then
            return nm
        end
    end

    return nil
end

function AbandonDuty(reason)
    StopFlag = true
    Echo(string.format("%s. Leaving this duty and retrying after exit..!!", reason), LogPrefix)
    LogInfo(string.format("%s %s. Leaving this duty and retrying after exit..!!", LogPrefix, reason))
    return false
end

function AbortRun(reason)
    if not StopScript then
        Echo(string.format("%s..!!", reason), LogPrefix)
        LogInfo(string.format("%s %s..!!", LogPrefix, reason))
    end

    StopFlag   = true
    StopScript = true
    return false
end

function RequirePlayer(timeout)
    if not WaitForPlayer(timeout or ReadyTimeout) then
        return AbortRun("Timed out waiting for the player")
    end

    return true
end

function LeaveDuty()
    StopRoutePath()

    local function outsideDuty()
        if IsBoundByDuty() or IsBetweenAreas() then
            return false
        end

        local zone = GetZoneID()
        return type(zone) == "number" and zone > 0 and zone ~= ZoneID
    end

    local deadline = os.time() + DutyExitTimeout
    while not StopScript and os.time() < deadline do
        if IsBetweenAreas() then
            Wait(PollDelay)
        elseif IsBoundByDuty() then
            if not IsInZone(ZoneID) then
                return AbortRun("Unexpected duty. Leaving it untouched")
            end

            LeaveInstance()
            Wait(math.max(0, math.min(SettleDelay, deadline - os.time())))
        elseif outsideDuty() then
            if not RequirePlayer(deadline - os.time()) then
                return false
            end

            if outsideDuty() then
                return true
            end
        else
            Wait(PollDelay)
        end
    end

    return AbortRun("Timed out leaving Delubrum Reginae")
end

function CheckStrangerAbort()
    if StrangerCooldownUntil and os.time() < StrangerCooldownUntil then
        return true
    end

    local stranger = FindStranger()
    if stranger then
        LogInfo(string.format("%s Stranger detected: %s -- leaving and cooling down for %d minute(s)..!!", LogPrefix, stranger, math.ceil(StrangerCooldown / 60)))
        if not RotationSolverSetModeWithState(CombatState, "off", ActionDelay) then
            AbortRun("Could not confirm combat plugin settings")
            return true
        end

        if not BossModRebornSetAIWithState(CombatState, false, ActionDelay) then
            AbortRun("Could not confirm combat plugin settings")
            return true
        end

        StopRoutePath()
        if LeaveDuty() then
            StrangerCooldownUntil = os.time() + StrangerCooldown
        end

        StopFlag = true
        return true
    end

    return false
end

function WaitForStrangerCooldown()
    if not StrangerCooldownUntil then
        return
    end

    if not RotationSolverSetModeWithState(CombatState, "off", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    if not BossModRebornSetAIWithState(CombatState, false, ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    StopRoutePath()

    local nextLogAt = 0

    while os.time() < StrangerCooldownUntil and not StopScript do
        if os.time() >= nextLogAt then
            local remaining = StrangerCooldownUntil - os.time()
            LogInfo(string.format("%s Stranger cooldown: %d minute(s) remaining..!!", LogPrefix, math.max(1, math.ceil(remaining / 60))))
            nextLogAt = os.time() + CooldownLogInterval
        end

        Wait(CooldownPollDelay)
    end

    if not StopScript then
        StrangerCooldownUntil = nil
        StopFlag              = false
        if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
            return AbortRun("Could not confirm combat plugin settings")
        end

        if not BossModRebornSetAIWithState(CombatState, true, ActionDelay) then
            return AbortRun("Could not confirm combat plugin settings")
        end

        LogInfo(string.format("%s Stranger cooldown complete -- resuming queue loop..!!", LogPrefix))
    end
end

--------------------
--    Recovery    --
--------------------

function ResetWipeState()
    WipeLatched   = false
    WipeSeenAt    = nil
    WipeLatchedAt = nil
end

function PartyMemberName(member)
    if not member or not member.Name then
        return nil
    end

    return member.Name.TextValue or tostring(member.Name)
end

function PartyMemberHp(member)
    if not member then
        return nil
    end

    if member.CurrentHP ~= nil then
        return tonumber(member.CurrentHP)
    end

    return tonumber(member.CurrentHp)
end

-- Require zero HP for every configured account, including those outside the visible area.
function IsFullWipe()
    local len = Svc.Party and Svc.Party.Length
    if not len or len < 1 then
        return false
    end

    local expected = {}
    for _, accountName in ipairs(Accounts) do
        expected[string.lower(accountName)] = true
    end

    local seen = {}
    for i = 0, len - 1 do
        local member = Svc.Party[i]
        local name   = PartyMemberName(member)
        local lname  = name and string.lower(name) or nil
        if lname and expected[lname] then
            local hp = PartyMemberHp(member)
            if hp == nil or hp > 0 then
                return false
            end

            seen[lname] = true
        end
    end

    -- Use local HP if the roster omits this character.
    local myName = string.lower(GetCharacterName() or "")
    if expected[myName] and not seen[myName] then
        if not IsDead() then
            return false
        end

        seen[myName] = true
    end

    for lname in pairs(expected) do
        if not seen[lname] then
            return false
        end
    end

    return true
end

-- Keep the wipe recorded while the first accounts respawn.
function DetectWipe()
    if WipeLatched then
        return WipeLatchedAt ~= nil and (os.time() - WipeLatchedAt) >= WipeClickDelay
    end

    if IsFullWipe() then
        WipeSeenAt = WipeSeenAt or os.time()
        if (os.time() - WipeSeenAt) >= WipeConfirmWindow then
            WipeLatched   = true
            WipeLatchedAt = os.time()
            LogInfo(string.format("%s Party wipe confirmed -- return begins in %ds..!!", LogPrefix, WipeClickDelay))
        end
    else
        WipeSeenAt = nil
    end

    return false
end

-- Restart the route only after confirming a live player back at the entrance.
function RecoverFromWipe(reason, allowSolo)
    if not IsDead() then
        return false
    end

    if not allowSolo and not WipeLatched then
        return false
    end

    LogInfo(string.format("%s Wipe recovery: %s -- returning to the entrance..!!", LogPrefix, reason))
    StopRoutePath()

    local promptLogged    = false
    local returnRequested = false
    local nextLogAt       = os.time() + RetryLogInterval
    local deadline        = os.time() + RecoveryTimeout
    while IsDead() and IsBoundByDuty() and not StopScript do
        if os.time() >= deadline then
            return AbortRun("Timed out returning to the entrance")
        end

        if IsAddonReady("SelectYesno") then
            local prompt = GetNodeText("SelectYesno", 1, 2)
            if prompt:lower():find("return to the starting point", 1, true) or prompt:lower():find("return to the entrance", 1, true) then
                returnRequested = true
                Execute("/callback SelectYesno true 0")
            elseif not promptLogged and prompt ~= "" then
                promptLogged = true
                LogInfo(string.format("%s Unrecognized return prompt %s..!!", LogPrefix, prompt))
            end
        elseif os.time() >= nextLogAt then
            LogInfo(string.format("%s Waiting for the return-to-entrance prompt..!!", LogPrefix))
            nextLogAt = os.time() + RetryLogInterval
        end

        Wait(StepDelay)
    end

    if IsDead() or not returnRequested then
        if not IsDead() then
            ResetWipeState()
        end

        return false
    end

    if not RequirePlayer() then
        return false
    end

    Wait(SettleDelay)

    local firstWaypoint    = Route[1] and Route[1].Waypoints and Route[1].Waypoints[1]
    local entranceDistance = firstWaypoint and GetDistanceToPoint(firstWaypoint[1], firstWaypoint[2], firstWaypoint[3]) or nil
    if not entranceDistance or entranceDistance > EntranceConfirmDist then
        LogInfo(string.format("%s Revived away from the entrance -- treating it as a raise, not a route retry..!!", LogPrefix))
        SoloReturnAllowed = false
        ResetWipeState()
        if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
            return AbortRun("Could not confirm combat plugin settings")
        end

        return false
    end

    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    Wiped             = true
    SoloRecovery      = allowSolo
    StopFlag          = true
    ReplayingRoute    = true
    SoloReturnAllowed = false
    ResetWipeState()
    return true
end

-- A solo return is safe only after the party has killed the boss.
function HandleDeath()
    if not IsDead() then
        return false
    end

    LogInfo(string.format("%s Died -- waiting for raise..!!", LogPrefix))
    StopRoutePath()

    local deadSince = os.time()
    while IsDead() and not StopFlag and not StopScript and IsBoundByDuty() do
        if os.time() - deadSince >= DeathWait + RecoveryTimeout then
            return AbandonDuty("Timed out waiting for a raise")
        end

        if DetectWipe() then
            if RecoverFromWipe("full party wipe", false) then
                return true
            end
        elseif SoloReturnAllowed and (os.time() - deadSince) >= DeathWait then
            if RecoverFromWipe("boss cleared while down", true) then
                return true
            end
        end

        Wait(CheckDelay)
    end

    if not IsDead() then
        LogInfo(string.format("%s Raised -- resuming..!!", LogPrefix))
        SoloReturnAllowed = false
        ResetWipeState()
        if not RequirePlayer() then
            return false
        end

        Wait(SettleDelay)
        if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
            return AbortRun("Could not confirm combat plugin settings")
        end
    end

    return true
end

-----------------------
--    Checkpoints    --
-----------------------

function TryJoinSealedArea()
    if StopFlag or IsDead() or not UpcomingBossIndex or ArenaJoinBossIndex then
        return false
    end

    if not IsAddonReady("SelectYesno") then
        return false
    end

    local prompt = GetNodeText("SelectYesno", 1, 2)
    if type(prompt) ~= "string" or not string.find(prompt, SealedAreaPrompt, 1, true) then
        if not SealedLogged and prompt and prompt ~= "" and not prompt:find(TeleportCrystalPrompt, 1, true) then
            SealedLogged = true
            LogInfo(string.format("%s Unrecognized sealed area prompt %s..!!", LogPrefix, prompt))
        end

        return false
    end

    local bossSegment = Route[UpcomingBossIndex]
    if not bossSegment or not (bossSegment.Boss or bossSegment.WalkIn) then
        return false
    end

    LogInfo(string.format("%s Sealed-area teleport offered -- joining %s and discarding stale navigation..!!", LogPrefix, bossSegment.Name))
    StopRoutePath()

    local deadline = os.time() + PromptTimeout
    while os.time() < deadline do
        if not IsAddonReady("SelectYesno") then
            break
        end

        local currentPrompt = GetNodeText("SelectYesno", 1, 2)
        if type(currentPrompt) ~= "string" or not string.find(currentPrompt, SealedAreaPrompt, 1, true) then
            break
        end

        Execute("/callback SelectYesno true 0")
        Wait(ActionDelay)
    end

    if IsAddonReady("SelectYesno") then
        local currentPrompt = GetNodeText("SelectYesno", 1, 2)
        if type(currentPrompt) == "string" and string.find(currentPrompt, SealedAreaPrompt, 1, true) then
            LogInfo(string.format("%s Sealed-area callback did not close the prompt -- keeping the current route..!!", LogPrefix))
            return false
        end
    end

    ArenaJoinBossIndex = UpcomingBossIndex
    ArenaJoinSource    = "sealed-area teleport"
    InTrapPassage      = false
    StopRoutePath()

    local settleDeadline = os.time() + ArenaTeleportSettleTime
    while os.time() < settleDeadline and (IsBetweenAreas() or not IsPlayerAvailable()) do
        Wait(PollDelay)
    end

    if not IsPlayerAvailable() then
        LogInfo(string.format("%s Sealed-area teleport still reports busy after %ds -- resuming route control anyway..!!", LogPrefix, ArenaTeleportSettleTime))
    end

    Wait(CheckDelay)
    return true
end

-- Continue on foot if the checkpoint crystal does not transport this character.
function UseTeleportationCrystal()
    LogInfo(string.format("%s Wipe replay: attempting the Teleportation Crystal checkpoint..!!", LogPrefix))
    MoveToWaypoint(TeleportCrystalApproach[1], TeleportCrystalApproach[2], TeleportCrystalApproach[3])
    if StopFlag then
        return false
    end

    if ArenaJoinBossIndex then
        return true
    end

    if not MoveToTarget(TeleportCrystalName, NpcRange) then
        LogInfo(string.format("%s Teleportation Crystal could not be reached -- continuing the full route..!!", LogPrefix))
        return false
    end

    StopRoutePath()
    if not Interact(TeleportCrystalName) then
        LogInfo(string.format("%s Teleportation Crystal interaction failed -- continuing the full route..!!", LogPrefix))
        return false
    end

    local promptLogged = false

    local deadline = os.time() + TeleportCrystalTimeout
    while os.time() < deadline and not StopFlag and IsBoundByDuty() do
        if TryJoinSealedArea() then
            return true
        end

        if IsBetweenAreas() then
            if not RequirePlayer(deadline - os.time()) then
                return false
            end

            Wait(SettleDelay)
        end

        local distance = GetDistanceToPoint(TeleportCrystalPosition[1], TeleportCrystalPosition[2], TeleportCrystalPosition[3])
        if not IsBetweenAreas() and IsInZone(ZoneID) and distance and distance < math.huge and distance >= TeleportCrystalMoveDist then
            if not RequirePlayer(deadline - os.time()) then
                return false
            end

            Wait(SettleDelay)
            LogInfo(string.format("%s Teleportation Crystal transport confirmed by displacement..!!", LogPrefix))
            return true
        end

        if IsAddonReady("SelectYesno") then
            local prompt = GetNodeText("SelectYesno", 1, 2)
            if type(prompt) == "string" and string.find(prompt, TeleportCrystalPrompt, 1, true) then
                Execute("/callback SelectYesno true 0")
            elseif not promptLogged and prompt ~= "" then
                promptLogged = true
                LogInfo(string.format("%s Unrecognized crystal prompt %s..!!", LogPrefix, prompt))
            end
        end

        if CheckStrangerAbort() then
            return false
        end

        Wait(ActionDelay)
    end

    StopRoutePath()
    LogInfo(string.format("%s Teleportation Crystal did not transport within %ds -- continuing the full route..!!", LogPrefix, TeleportCrystalTimeout))
    return false
end

-----------------
--    Party    --
-----------------

function Dist3(ax, ay, az, bx, by, bz)
    local dx, dy, dz = ax - bx, ay - by, az - bz
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function TeammateInfo(lname)
    local pattern   = "^" .. lname:gsub("%W", "%%%0") .. "$"
    local obj, dist = FindNearestObjectByName(pattern)
    if not obj then
        return nil
    end

    return obj.CurrentHp, obj, dist
end

function DeadTeammateNearby(range)
    local me = string.lower(GetCharacterName() or "")
    for lname in pairs(Whitelist) do
        if lname ~= me then
            local hp, _, dist = TeammateInfo(lname)
            if hp ~= nil and hp <= 0 and dist and dist <= range then
                return true
            end
        end
    end

    return false
end

-- A dead character cannot see the encounter end, so read it from the living teammates.
function TeammatesOutOfCombat()
    local me     = string.lower(GetCharacterName() or "")
    local living = false
    for lname in pairs(Whitelist) do
        if lname ~= me then
            local hp, obj = TeammateInfo(lname)
            if hp ~= nil and hp > 0 then
                local teammate = Entity.GetEntityByName(obj.Name.TextValue)
                if not teammate or teammate.IsInCombat ~= false then
                    return false
                end

                living = true
            end
        end
    end

    return living
end

-- Compare distances to the next waypoint so the tank ahead does not hold up the group.
function StragglerBehind(nextWp, gap)
    local me       = string.lower(GetCharacterName() or "")
    local myToNext = GetDistanceToPoint(nextWp[1], nextWp[2], nextWp[3]) or 0
    for lname in pairs(Whitelist) do
        if lname ~= me then
            local hp, obj, distToMe = TeammateInfo(lname)
            if hp ~= nil and hp > 0 and obj and distToMe and distToMe > gap then
                local pos = obj.Position
                if pos and Dist3(pos.X, pos.Y, pos.Z, nextWp[1], nextWp[2], nextWp[3]) > myToNext + ConvoyMargin then
                    return true
                end
            end
        end
    end

    return false
end

-- Stay within raise range while a nearby party member is down.
function WaitForDownedTeammates(range, timeout)
    if not DeadTeammateNearby(range) then
        return
    end

    LogInfo(string.format("%s Teammate down within %dy -- holding for raise..!!", LogPrefix, range))
    StopRoutePath()
    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    local deadline = os.time() + timeout
    while not StopFlag and not ArenaJoinBossIndex and DeadTeammateNearby(range) do
        if TryJoinSealedArea() then
            return
        end

        if IsDead() then
            HandleDeath()
            if StopFlag then
                return
            end
        end

        if CheckStrangerAbort() then
            return
        end

        if os.time() >= deadline then
            LogInfo(string.format("%s Raise wait timed out (%ds) -- proceeding short-handed..!!", LogPrefix, timeout))
            return
        end

        Wait(CheckDelay)
    end

    LogInfo(string.format("%s Teammate(s) back up -- resuming..!!", LogPrefix))
end

function WaitForConvoy(nextWp, gap, timeout)
    if not nextWp then
        return
    end

    local deadline = os.time() + timeout
    while not StopFlag and not ArenaJoinBossIndex and StragglerBehind(nextWp, gap) do
        if TryJoinSealedArea() then
            return
        end

        if IsDead() then
            HandleDeath()
            if StopFlag then
                return
            end
        end

        if CheckStrangerAbort() then
            return
        end

        WaitForDownedTeammates(RaiseRange, RaiseHoldTimeout)
        if ArenaJoinBossIndex then
            return
        end

        if os.time() >= deadline then
            LogInfo(string.format("%s Convoy wait timed out -- advancing..!!", LogPrefix))
            return
        end

        Wait(CheckDelay)
    end
end

----------------------
--    Navigation    --
----------------------

function MoveToWaypoint(x, y, z)
    StartRoutePath(x, y, z, false)

    local t0           = os.time()
    local heldForRaise = false
    while not StopFlag and not ArenaJoinBossIndex do
        if TryJoinSealedArea() then
            return
        end

        if CheckStrangerAbort() then
            return
        end

        if IsDead() then
            HandleDeath()
            if StopFlag then
                return
            end

            StartRoutePath(x, y, z, false)
            t0 = os.time()
        end

        -- Keep a party member within raise range in trap passages.
        local teammateDown = InTrapPassage and not PrimaryPlayer and DeadTeammateNearby(RaiseRange)
        if not teammateDown then
            heldForRaise = false
        elseif not heldForRaise then
            heldForRaise = true
            WaitForDownedTeammates(RaiseRange, RaiseHoldTimeout)
            if StopFlag or ArenaJoinBossIndex then
                return
            end

            StartRoutePath(x, y, z, false)
            t0 = os.time()
        end

        local d = GetDistanceToPoint(x, y, z)
        if d and d <= StopDistance then
            StopRoutePath()
            return
        end

        if not PathIsRunning() and not PathfindInProgress() then
            if d and d <= StopDistance + WaypointMargin then
                StopRoutePath()
                return
            end

            StartRoutePath(x, y, z, false)
        end

        if (os.time() - t0) >= WaypointTimeout then
            LogInfo(string.format("%s Waypoint timeout (%.1f,%.1f,%.1f) -- skipping..!!", LogPrefix, x, y, z))
            StopRoutePath()
            return
        end

        Wait(PollDelay)
    end
end

function WalkWaypoints(waypoints, trapPause)
    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    InTrapPassage = trapPause and true or false
    for i, wp in ipairs(waypoints) do
        if StopFlag or ArenaJoinBossIndex then
            break
        end

        LogInfo(string.format("%s Waypoint %d/%d -> %.1f, %.1f, %.1f..!!", LogPrefix, i, #waypoints, wp[1], wp[2], wp[3]))
        MoveToWaypoint(wp[1], wp[2], wp[3])
        if StopFlag or ArenaJoinBossIndex then
            break
        end

        WaypointsMoved = WaypointsMoved + 1
        if WaypointsMoved <= SlowStartCount then
            LogInfo(string.format("%s Slow-start pause (%d/%d)..!!", LogPrefix, WaypointsMoved, SlowStartCount))
            Wait(SlowStartWait)
        end

        -- The tank leads. Followers wait for raises and for the group to catch up.
        if trapPause and not PrimaryPlayer then
            if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
                return AbortRun("Could not confirm combat plugin settings")
            end

            WaitForDownedTeammates(RaiseRange, RaiseHoldTimeout)
            if ArenaJoinBossIndex then
                break
            end

            WaitForConvoy(waypoints[i + 1], ConvoyDist, ConvoyTimeout)
            if ArenaJoinBossIndex then
                break
            end
        end
    end

    InTrapPassage = false
    StopRoutePath()
end

-----------------------
--    Transitions    --
-----------------------

-- Path to the portal edge, then move straight through it.
function DoTransition(dir, start, destination)
    if not start or not destination then
        return AbortRun("Missing portal edge or destination waypoint")
    end

    local function CrossedPortal()
        if IsBetweenAreas() or not IsBoundByDuty() or not IsInZone(ZoneID) then
            return false
        end

        -- The next waypoint is across the map. A short walk at the edge cannot reach that side.
        local edge = GetDistanceToPoint(start[1], start[2], start[3])
        local exit = GetDistanceToPoint(destination[1], destination[2], destination[3])
        return edge ~= nil and edge < math.huge and exit ~= nil and exit >= 0 and exit < edge
    end

    if not IsBetweenAreas() and not CrossedPortal() then
        LogInfo(string.format("%s Approaching portal edge (%.1f, %.1f, %.1f)..!!", LogPrefix, start[1], start[2], start[3]))

        local deadline = os.time() + TransitionTimeout
        while not StopFlag and not IsBetweenAreas() and IsBoundByDuty() do
            if TryJoinSealedArea() then
                return true
            end

            if IsDead() then
                HandleDeath()
                if StopFlag then
                    return false
                end

                deadline = os.time() + TransitionTimeout
            end

            local distance = GetDistanceToPoint(start[1], start[2], start[3])
            if (distance and distance <= PadRange) or CrossedPortal() or os.time() >= deadline then
                break
            end

            if not PathIsRunning() and not PathfindInProgress() then
                StartRoutePath(start[1], start[2], start[3], false)
            end

            Wait(ActionDelay)
        end

        StopRoutePath()
        if StopFlag or not IsBoundByDuty() then
            return false
        end

        if not IsBetweenAreas() and not CrossedPortal() then
            local distance = GetDistanceToPoint(start[1], start[2], start[3])
            if not distance or distance < 0 or distance > EdgeRange then
                return AbandonDuty("Could not reach the portal edge")
            end
        end
    end

    StopRoutePath()

    local deadline = os.time() + ApproachTimeout
    while not StopFlag and IsBoundByDuty() and not IsBetweenAreas() and not CrossedPortal() do
        if TryJoinSealedArea() then
            return true
        end

        if IsDead() then
            HandleDeath()
            deadline = os.time() + ApproachTimeout
        elseif os.time() >= deadline then
            break
        elseif IsPlayerAvailable() then
            StartRoutePath(dir[1], dir[2], dir[3], true)
        end

        Wait(StepDelay)
    end

    StopRoutePath()
    if StopFlag or not IsBoundByDuty() or not RequirePlayer() then
        return false
    end

    if not WaitUntil(CrossedPortal, TransitionTimeout, PollDelay) then
        return AbandonDuty("Could not confirm the portal crossing")
    end

    Wait(SettleDelay)
    return true
end

-- Walk onto the lift from the last point on the mesh and confirm the landing.
function DoPadTransition(start, dir, landing)
    local deadline = os.time() + LiftTimeout

    local function HasLanded()
        if not landing or IsBetweenAreas() or IsJumping() or not IsBoundByDuty() or not IsInZone(ZoneID) then
            return false
        end

        local distance = GetDistanceToPoint(landing[1], landing[2], landing[3])
        return distance ~= nil and distance <= PadLandingDist
    end

    local function FinishLaunch(attempt)
        StopRoutePath()

        local remaining = math.min(TransitionTimeout, deadline - os.time())
        if not WaitUntil(function() return HasLanded() and IsPlayerAvailable() end, remaining, PollDelay) then
            LogDebug(string.format("%s Landing unconfirmed on attempt %d..!!", LogPrefix, attempt))
            return false
        end

        Wait(math.max(0, math.min(SettleDelay, deadline - os.time())))
        LogInfo(string.format("%s Lift succeeded on attempt %d..!!", LogPrefix, attempt))
        return true
    end

    local attempt = 0
    while not StopFlag and IsBoundByDuty() do
        if os.time() >= deadline then
            StopRoutePath()
            return AbortRun("Timed out reaching the lift")
        end

        if TryJoinSealedArea() then
            return true
        end

        attempt = attempt + 1

        -- Start every retry from the recorded edge to avoid pushing from an unknown position.
        LogInfo(string.format("%s Lift attempt %d: approaching edge (%.1f, %.1f, %.1f)..!!", LogPrefix, attempt, start[1], start[2], start[3]))
        if not IsBetweenAreas() and not IsJumping() and not HasLanded() then
            StartRoutePath(start[1], start[2], start[3], false)
        end

        local approachDeadline = math.min(deadline, os.time() + ApproachTimeout)
        while not StopFlag and IsBoundByDuty() and not IsBetweenAreas() and not IsJumping() do
            if TryJoinSealedArea() then
                return true
            end

            if HasLanded() then
                break
            end

            if IsDead() then
                HandleDeath()
                if StopFlag then
                    return false
                end

                StartRoutePath(start[1], start[2], start[3], false)
                approachDeadline = math.min(deadline, os.time() + ApproachTimeout)
            end

            local distance = GetDistanceToPoint(start[1], start[2], start[3])
            if distance and distance <= PadRange then
                StopRoutePath()
                break
            end

            if os.time() >= approachDeadline then
                break
            end

            if not PathIsRunning() and not PathfindInProgress() then
                StartRoutePath(start[1], start[2], start[3], false)
            end

            Wait(ActionDelay)
        end

        if StopFlag or not IsBoundByDuty() then
            StopRoutePath()
            return false
        end

        local edgeDistance = GetDistanceToPoint(start[1], start[2], start[3])

        if IsBetweenAreas() or IsJumping() or HasLanded() then
            if FinishLaunch(attempt) then
                return true
            end
        elseif not edgeDistance or edgeDistance > EdgeRange then
            StopRoutePath()
            LogInfo(string.format("%s Lift attempt %d could not reach the edge (distance=%s) -- retrying approach..!!", LogPrefix, attempt, tostring(edgeDistance)))
            Wait(CheckDelay)
        else
            LogInfo(string.format("%s Lift attempt %d: PathMoveDir(%.2f, %.2f, %.2f) onto the pad..!!", LogPrefix, attempt, dir[1], dir[2], dir[3]))
            StopRoutePath()

            local launchDeadline = math.min(deadline, os.time() + TransitionTimeout)
            while not StopFlag and IsBoundByDuty() and not IsBetweenAreas() and not IsJumping() do
                if TryJoinSealedArea() then
                    return true
                end

                if HasLanded() then
                    break
                end

                if IsDead() then
                    HandleDeath()
                    if StopFlag then
                        return false
                    end

                    break
                elseif os.time() >= launchDeadline then
                    break
                elseif IsPlayerAvailable() then
                    StartRoutePath(dir[1], dir[2], dir[3], true)
                end

                Wait(ActionDelay)
            end

            StopRoutePath()

            if (IsBetweenAreas() or IsJumping() or HasLanded()) and FinishLaunch(attempt) then
                return true
            end

            if not StopFlag and os.time() < deadline then
                LogInfo(string.format("%s Lift attempt %d did not reach the landing, retrying..!!", LogPrefix, attempt))
                Wait(CheckDelay)
            end
        end
    end

    StopRoutePath()
    return false
end

-------------------
--    Regroup    --
-------------------

-- Give the rest of the party time to cross the traps before pulling.
function WaitForParty(maxDist, timeout)
    timeout = timeout or DutyExitTimeout

    local need = RequiredPartySize - 1
    if need < 1 then
        return true
    end

    local myName   = string.lower(GetCharacterName() or "")
    local deadline = os.time() + timeout

    while not StopFlag do
        if TryJoinSealedArea() then
            return true
        end

        if CheckStrangerAbort() then
            return false
        end

        if IsDead() then
            HandleDeath()
        end

        WaitForDownedTeammates(RaiseRange, RaiseHoldTimeout)

        local near = 0
        for lname in pairs(Whitelist) do
            if lname ~= myName then
                local hp, _, dist = TeammateInfo(lname)
                if hp ~= nil and hp > 0 and dist and dist <= maxDist then
                    near = near + 1
                end
            end
        end

        if near >= need then
            return true
        end

        if os.time() >= deadline then
            LogInfo(string.format("%s Party gather timeout: %d/%d within %dy -- pulling anyway..!!", LogPrefix, near, need, maxDist))
            return false
        end

        Wait(CheckDelay)
    end

    return false
end

function MissingNearbyAccounts(maxDist)
    local myName       = string.lower(GetCharacterName() or "")
    local missing      = {}
    local unsafeNearby = false

    for _, accountName in ipairs(Accounts) do
        local lname = string.lower(accountName)
        if lname ~= myName then
            local hp, obj, dist = TeammateInfo(lname)
            local targetable    = obj ~= nil and obj.IsTargetable == true
            if hp == nil or hp <= 0 or not dist or dist > maxDist or not targetable then
                table.insert(missing, accountName)
                if obj and dist and dist <= maxDist and (hp == nil or hp <= 0 or not targetable) then
                    unsafeNearby = true
                end
            end
        end
    end

    return missing, unsafeNearby
end

-- Leave this duty and retry if the party cannot regroup at the entrance.
function WaitForRetryParty(maxDist)
    local lastMissing = ""
    local nextLogAt   = 0
    local deadline    = os.time() + RegroupTimeout
    while IsBoundByDuty() and not StopScript do
        if os.time() >= deadline then
            return AbandonDuty("Timed out regrouping at the entrance")
        end

        if CheckStrangerAbort() then
            return false
        end

        if IsDead() then
            HandleDeath()
            if StopScript then
                return false
            end
        end

        local missing = MissingNearbyAccounts(maxDist)
        if #missing == 0 then
            LogInfo(string.format("%s All configured accounts assembled at the entrance..!!", LogPrefix))
            return true
        end

        local missingText = table.concat(missing, ", ")
        if missingText ~= lastMissing or os.time() >= nextLogAt then
            LogInfo(string.format("%s Waiting at entrance for: %s..!!", LogPrefix, missingText))
            lastMissing = missingText
            nextLogAt   = os.time() + RetryLogInterval
        end

        Wait(CheckDelay)
    end

    return false
end

-- Allow the group to move on after waiting for a returning account.
function WaitForPostBossParty(maxDist, timeout)
    local deadline    = os.time() + timeout
    local lastMissing = ""
    local nextLogAt   = 0
    local stableSince = nil
    local releaseAt   = nil

    while IsBoundByDuty() and not StopScript and not StopFlag do
        if TryJoinSealedArea() then
            return true
        end

        if CheckStrangerAbort() then
            return false
        end

        if IsDead() then
            stableSince = nil
            releaseAt   = nil
            HandleDeath()
            if StopFlag or StopScript then
                return false
            end
        end

        local missing, unsafeNearby = MissingNearbyAccounts(maxDist)
        if #missing == 0 then
            if not stableSince then
                stableSince = os.time()
                LogInfo(string.format("%s Party assembled -- holding %ds to confirm stability..!!", LogPrefix, PostBossStableTime))
            elseif not releaseAt and (os.time() - stableSince) >= PostBossStableTime then
                releaseAt = os.time() + PostBossReleaseGrace
                LogInfo(string.format("%s Party stable -- releasing in %ds..!!", LogPrefix, PostBossReleaseGrace))
            elseif releaseAt and os.time() >= releaseAt then
                LogInfo(string.format("%s Post-boss checkpoint released..!!", LogPrefix))
                return true
            end
        else
            -- Follow the group once everyone has gathered and the first player moves on.
            if releaseAt and not unsafeNearby then
                LogInfo(string.format("%s Group started moving -- releasing this account to follow..!!", LogPrefix))
                return true
            end

            stableSince = nil
            releaseAt   = nil
        end

        local missingText = table.concat(missing, ", ")

        if os.time() >= deadline then
            if missingText == "" then
                missingText = "stability confirmation"
            end

            LogInfo(string.format("%s Post-boss gather timed out after %ds; continuing without: %s..!!", LogPrefix, timeout, missingText))
            return false
        end

        if missingText ~= "" and (missingText ~= lastMissing or os.time() >= nextLogAt) then
            LogInfo(string.format("%s Post-boss checkpoint waiting for: %s..!!", LogPrefix, missingText))
            lastMissing = missingText
            nextLogAt   = os.time() + RetryLogInterval
        end

        Wait(CheckDelay)
    end

    return false
end

------------------
--    Combat    --
------------------

-- Only the duty completion flag confirms the final boss.
function FightBoss(seg)
    local name = seg.Boss
    LogInfo(string.format("%s Engaging: %s..!!", LogPrefix, tostring(name or "(walk-in)")))
    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
        AbortRun("Could not confirm combat plugin settings")
        return "abort"
    end

    if not seg.WalkIn and name then
        local engageBy = os.time() + BossEngageTimeout
        while not IsInCombat() and os.time() < engageBy and not StopFlag do
            if IsDead() then
                HandleDeath()
            else
                if not MoveToTarget(name, BossRange) then
                    LogInfo(string.format("%s Could not reach %s, checking combat again..!!", LogPrefix, name))
                end
            end

            Wait(CheckDelay)
        end
    else
        local engageBy = os.time() + ApproachTimeout
        while not IsInCombat() and os.time() < engageBy and not StopFlag do
            if seg.Exit and DFIsDutyComplete() then
                break
            end

            if IsDead() then
                HandleDeath()
            end

            Wait(CheckDelay)
        end
    end

    local deadline      = os.time() + BossTimeout
    local combatStarted = false
    local endedAt       = nil
    local groupEndedAt  = nil
    local fightDeadline = os.time() + FightTimeout
    local watchdogCount = 0
    while not StopFlag and IsBoundByDuty() do
        if os.time() >= fightDeadline then
            AbandonDuty("Boss fight timed out")
            return "abort"
        end

        if os.time() >= deadline then
            watchdogCount = watchdogCount + 1
            LogInfo(string.format("%s Boss watchdog %d: restarting combat helpers for %s..!!", LogPrefix, watchdogCount, tostring(name)))
            StopRoutePath()
            if not RotationSolverSetModeWithState(CombatState, "off", ActionDelay) then
                AbortRun("Could not confirm combat plugin settings")
                return "abort"
            end

            if not BossModRebornSetAIWithState(CombatState, false, ActionDelay) then
                AbortRun("Could not confirm combat plugin settings")
                return "abort"
            end

            Wait(CheckDelay)
            if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
                AbortRun("Could not confirm combat plugin settings")
                return "abort"
            end

            if not BossModRebornSetAIWithState(CombatState, true, ActionDelay) then
                AbortRun("Could not confirm combat plugin settings")
                return "abort"
            end

            if not IsDead() and name and not seg.WalkIn then
                if not MoveToTarget(name, BossRange) then
                    LogInfo(string.format("%s Could not reach %s, checking combat again..!!", LogPrefix, name))
                end
            end

            deadline = os.time() + BossTimeout
        end

        if CheckStrangerAbort() then
            break
        end

        local boss        = name and Entity.GetEntityByName(name) or nil
        local bossKilled  = not seg.CombatSettleOnly and name and boss and boss.CurrentHp and boss.CurrentHp <= 0
        local bossPresent = boss ~= nil and not bossKilled

        -- Check for a kill before treating a death as a party wipe.
        if (seg.Exit and DFIsDutyComplete()) or (not seg.Exit and bossKilled) then
            LogInfo(string.format("%s Boss down: %s..!!", LogPrefix, tostring(name)))
            if IsDead() then
                SoloReturnAllowed = true
            end

            return "cleared"
        elseif IsDead() then
            endedAt = nil

            if seg.CombatSettleOnly and combatStarted and TeammatesOutOfCombat() then
                groupEndedAt = groupEndedAt or os.time()
                if os.time() - groupEndedAt >= BossSettleTime then
                    LogInfo(string.format("%s Boss down: %s (the group left combat)..!!", LogPrefix, tostring(name)))
                    SoloReturnAllowed = true
                    return "cleared"
                end
            else
                groupEndedAt = nil
            end

            if DetectWipe() and RecoverFromWipe("full party wipe during " .. tostring(name), false) then
                return "retry"
            end
        elseif IsInCombat() then
            ResetWipeState()
            SoloReturnAllowed = false
            combatStarted     = true
            endedAt           = nil
        elseif seg.Exit then
            if bossPresent and not combatStarted then
                endedAt = nil
            else
                endedAt = endedAt or os.time()
                if os.time() - endedAt >= WalkInGrace then
                    AbandonDuty("Could not confirm Delubrum Reginae completion")
                    return "abort"
                end
            end
        elseif combatStarted then
            endedAt = endedAt or os.time()
            if (os.time() - endedAt) >= BossSettleTime then
                LogInfo(string.format("%s Boss down: %s (combat ended)..!!", LogPrefix, tostring(name or "(walk-in)")))
                return "cleared"
            end
        elseif bossPresent then
            endedAt = nil
            if name and not seg.WalkIn then
                if not MoveToTarget(name, BossRange) then
                    LogInfo(string.format("%s Could not reach %s, checking combat again..!!", LogPrefix, name))
                end
            end
        else
            -- A late arrival can miss a defeated boss. A walk-in boss may still appear.
            endedAt = endedAt or os.time()

            local grace = seg.WalkIn and WalkInGrace or BossSettleTime
            if (os.time() - endedAt) >= grace then
                LogInfo(string.format("%s %s not on field -- advancing..!!", LogPrefix, tostring(name)))
                return "cleared"
            end
        end

        Wait(CheckDelay)
    end

    return Wiped and "retry" or "abort"
end

----------------
--    Loot    --
----------------

function LootSpoils(coffers)
    if not RotationSolverSetModeWithState(CombatState, "auto", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    local collected = true
    for _, c in ipairs(coffers) do
        if StopFlag then
            return false
        end

        MoveToWaypoint(c[1], c[2], c[3])
        if StopFlag or ArenaJoinBossIndex then
            return false
        end

        if Interact("Personal Spoils") then
            Wait(MenuDelay)
        else
            collected = false
            LogInfo(string.format("%s Could not interact with Personal Spoils, leaving the segment unmarked..!!", LogPrefix))
        end
    end

    return collected and not StopFlag
end

function ExitDuty()
    Wait(LootWait)
    if not IsBoundByDuty() or not IsInZone(ZoneID) or not DFIsDutyComplete() then
        return AbandonDuty("Could not verify the clear before leaving")
    end

    return LeaveDuty()
end

-----------------
--    Entry    --
-----------------

function SelectTalkOption(index, timeout, submitsQueue)
    timeout = timeout or PromptTimeout

    local deadline = os.time() + timeout
    while os.time() < deadline do
        local cbAddon
        if IsAddonReady("SelectString") then
            cbAddon = "SelectString"
        elseif IsAddonReady("SelectIconString") then
            cbAddon = "SelectIconString"
        end

        if cbAddon then
            if submitsQueue then
                if not IsOutsideDuty() or not HasPartySize(RequiredPartySize) then
                    return false
                end

                QueueRequested = true
            end

            LogInfo(string.format("%s Menu: /callback %s true %d..!!", LogPrefix, cbAddon, index))
            Execute(string.format("/callback %s true %d", cbAddon, index))
            Wait(CheckDelay)
            return true
        end

        Wait(ActionDelay)
    end

    LogInfo(string.format("%s No talk menu for index %d..!!", LogPrefix, index))
    return false
end

function AcceptEntryConfirms()
    OfferAccepted = DFConfirmDuty("Delubrum Reginae", OfferAccepted)
    if not OfferAccepted and not IsAddonReady("ContentsFinderConfirm") and IsAddonReady("SelectYesno") then
        local prompt = GetNodeText("SelectYesno", 1, 2)
        if prompt:lower():gsub("%s+", " "):find("delubrum reginae", 1, true) and prompt:find("%?%s*$") then
            Execute("/callback SelectYesno true 0")
        elseif not EntryLogged and prompt:find("%S") then
            EntryLogged = true
            LogInfo(string.format("%s Unrecognized entry prompt %s..!!", LogPrefix, prompt))
        end
    end
end

function RegisterForDelubrum()
    if not IsInZone(Gangos) then
        LogInfo(string.format("%s Teleporting to '%s'..!!", LogPrefix, HubAetheryte))
        if not Teleport(HubAetheryte, ReadyTimeout, Gangos) then
            return false
        end
    end

    if not MoveTo(EntryNpcX, EntryNpcY, EntryNpcZ, NpcRange) or not RequirePlayer() then
        return false
    end

    local npcName = GetNPCName(EntryNpcId)
    if not npcName or npcName == "" then
        LogInfo(string.format("%s Could not resolve NPC %d..!!", LogPrefix, EntryNpcId))
        return false
    end

    LogInfo(string.format("%s Interacting with '%s'..!!", LogPrefix, npcName))
    if not MoveToTarget(npcName, NpcRange) or not Interact(npcName) then
        return false
    end

    Wait(CheckDelay)
    for step, idx in ipairs(MenuPath) do
        if not HasPartySize(RequiredPartySize) or not SelectTalkOption(idx, PromptTimeout, step == #MenuPath) then
            return false
        end
    end

    return true
end

function WaitUntilBound(timeout)
    local deadline = os.time() + timeout
    while not IsBoundByDuty() do
        if os.time() >= deadline then
            WithdrawQueue()
            LogInfo(string.format("%s Timed out waiting for duty entry..!!", LogPrefix))
            return false
        end

        if not HasPartySize(RequiredPartySize) then
            WithdrawQueue()
            return false
        end

        if not IsBetweenAreas() then
            AcceptEntryConfirms()
            if QueueRequested and not OfferAccepted and IsOutsideDuty() then
                QueueRequested = false
                return false
            end
        end

        Wait(CheckDelay)
    end

    return true
end

function WaitForQueueParty()
    if PartyWaitMinutes > 0 then
        return WaitForRequiredParty(RequiredPartySize, LogPrefix, PartyCheckDelay, PartyWaitMinutes * 60)
    end

    while not StopScript do
        if WaitForRequiredParty(RequiredPartySize, LogPrefix, PartyCheckDelay, PartyWaitWindow) then
            return true
        end
    end

    return false
end

function EnterDuty()
    EntryLogged  = false
    SealedLogged = false
    if IsBetweenAreas() or not HasPartySize(RequiredPartySize) then
        return false
    end

    if IsBoundByDuty() then
        return true
    end

    if PrimaryPlayer then
        if not IsOutsideDuty() or IsAddonReady("ContentsFinderConfirm") then
            if QueueRequested then
                return WaitUntilBound(BoundTimeout)
            end

            return AbortRun("A duty queue is already active")
        end

        QueueRequested = false
        OfferAccepted  = false

        if not RegisterForDelubrum() then
            return false
        end

        local queued = WaitUntil(function()
            if IsBoundByDuty() then
                return true
            end

            if not IsBetweenAreas() and HasPartySize(RequiredPartySize) then
                AcceptEntryConfirms()
            end

            return IsInDutyQueue() or IsBoundByDuty() or OfferAccepted
        end, QueueCheckTimeout, CheckDelay)
        if not queued then
            if not IsOutsideDuty() then
                return WaitUntilBound(BoundTimeout)
            end

            QueueRequested = false
            LogInfo(string.format("%s Registration didn't queue -- will retry..!!", LogPrefix))
            return false
        end

        LogInfo(string.format("%s Registered (in duty queue)..!!", LogPrefix))
        if not IsBoundByDuty() and not IsBetweenAreas() and not OfferAccepted and IsInDutyQueue() then
            LogInfo(string.format("%s Primary returning to the inn while queued..!!", LogPrefix))
            if not Lifestream("Inn") then
                LogInfo(string.format("%s Inn travel failed, waiting for the duty here..!!", LogPrefix))
            end
        end
    end

    LogInfo(string.format("%s Waiting to be bound..!!", LogPrefix))
    return WaitUntilBound(BoundTimeout)
end

--------------------
--    Instance    --
--------------------

function FindUpcomingBossIndex(startIndex)
    for i = startIndex, #Route do
        if (Route[i].Boss or Route[i].WalkIn) and not BossKilled[Route[i].Name] then
            return i
        end
    end

    return nil
end

-- Replay the route after a wipe, skipping cleared fights and collected spoils.
function RunInstance()
    LogInfo(string.format("%s Inside -- settling %ds before first move..!!", LogPrefix, EntryWait))
    Wait(EntryWait)

    BossKilled         = {}
    LootCollected      = {}
    LastClearedSegment = nil
    ReplayingRoute     = false
    RetryCount         = 0
    SoloReturnAllowed  = false
    UpcomingBossIndex  = nil
    ArenaJoinBossIndex = nil
    ArenaJoinSource    = nil
    ResetWipeState()

    while IsBoundByDuty() and IsInZone(ZoneID) and not StopScript do
        StopFlag       = false
        Wiped          = false
        SoloRecovery   = false
        WaypointsMoved = 0

        local routeIndex = 1
        while routeIndex <= #Route do
            if StopFlag then
                break
            end

            local joinedBoss = false
            local joinSource = nil

            if ArenaJoinBossIndex then
                routeIndex         = ArenaJoinBossIndex
                ArenaJoinBossIndex = nil
                joinedBoss         = true
                joinSource         = ArenaJoinSource
            end

            local seg         = Route[routeIndex]
            UpcomingBossIndex = FindUpcomingBossIndex(routeIndex)

            if joinedBoss then
                LogInfo(string.format("%s Joined %s via %s -- skipping obsolete route waypoints..!!", LogPrefix, seg.Name, joinSource or "route teleport"))
                ArenaJoinSource = nil
                if joinSource == "Teleportation Crystal" and seg.Waypoints and #seg.Waypoints > 0 then
                    local finalWaypoint = seg.Waypoints[#seg.Waypoints]
                    LogInfo(string.format("%s Crystal arrival: moving to %s's final approach waypoint..!!", LogPrefix, seg.Name))
                    MoveToWaypoint(finalWaypoint[1], finalWaypoint[2], finalWaypoint[3])
                end
            else
                LogInfo(string.format("%s Segment: %s..!!", LogPrefix, seg.Name))
                WalkWaypoints(seg.Waypoints, seg.TrapPause)
                if not StopFlag and not ArenaJoinBossIndex and seg.TransitionDir then
                    local nextSegment = Route[routeIndex + 1]
                    local destination = nextSegment and nextSegment.Waypoints and nextSegment.Waypoints[1]
                    if not DoTransition(seg.TransitionDir, seg.TransitionStart, destination) and not StopFlag then
                        return false
                    end
                end

                if not StopFlag and not ArenaJoinBossIndex and seg.PadStart then
                    if not DoPadTransition(seg.PadStart, seg.PadDir, seg.PadLanding) and not StopFlag then
                        return false
                    end
                end

                if ReplayingRoute and routeIndex == 1 and not StopFlag and not ArenaJoinBossIndex then
                    local crystalBossIndex = FindUpcomingBossIndex(routeIndex + 1)
                    if crystalBossIndex and crystalBossIndex > 2 and UseTeleportationCrystal() and not ArenaJoinBossIndex then
                        ArenaJoinBossIndex = crystalBossIndex
                        ArenaJoinSource    = "Teleportation Crystal"
                    end
                end
            end

            if not StopFlag and not ArenaJoinBossIndex and (seg.Boss or seg.WalkIn) then
                if BossKilled[seg.Name] then
                    LogInfo(string.format("%s Already cleared: %s -- skipping fight..!!", LogPrefix, seg.Name))
                else
                    if seg.TrapPause and not joinedBoss then
                        WaitForParty(PartyGatherDist)
                    end

                    -- WaitForParty may itself accept the prompt for this boss.
                    if ArenaJoinBossIndex == routeIndex then
                        ArenaJoinBossIndex = nil
                        ArenaJoinSource    = nil
                        joinedBoss         = true
                    end

                    if not StopFlag and not ArenaJoinBossIndex then
                        if not IsBoundByDuty() or not IsInZone(ZoneID) then
                            return false
                        end

                        local result = FightBoss(seg)
                        if result == "cleared" then
                            BossKilled[seg.Name] = true
                            LastClearedSegment = seg.Name
                            ReplayingRoute     = false
                        elseif result == "retry" then
                            break
                        else
                            return false
                        end
                    end
                end
            end

            -- A prompt during loot or regrouping belongs to the next boss.
            UpcomingBossIndex = FindUpcomingBossIndex(routeIndex + 1)
            if not StopFlag and not ArenaJoinBossIndex and seg.Loot and not LootCollected[seg.Name] then
                if LootSpoils(seg.Loot) then
                    LootCollected[seg.Name] = true
                end
            end

            if not StopFlag and not ArenaJoinBossIndex and LastClearedSegment == seg.Name then
                if ReplayingRoute then
                    LogInfo(string.format("%s Reached catch-up checkpoint: %s..!!", LogPrefix, seg.Name))
                    WaitForPostBossParty(PartyGatherDist, CatchUpGatherTimeout)
                    if not StopFlag then
                        ReplayingRoute = false
                    end
                else
                    WaitForPostBossParty(PartyGatherDist, PostBossGatherTimeout)
                end
            end

            if not StopFlag and not ArenaJoinBossIndex and seg.Exit then
                return ExitDuty()
            end

            if ArenaJoinBossIndex then
                routeIndex = ArenaJoinBossIndex
            else
                routeIndex = routeIndex + 1
            end
        end

        UpcomingBossIndex  = nil
        ArenaJoinBossIndex = nil
        ArenaJoinSource    = nil
        if Wiped and IsBoundByDuty() and not StopScript then
            RetryCount = RetryCount + 1
            LogInfo(string.format("%s Retry %d -- replaying the route from the DR entrance..!!", LogPrefix, RetryCount))
            if not RequirePlayer() then
                return false
            end

            StopFlag = false

            -- After a solo return the group is still at the cleared boss.
            if SoloRecovery then
                LogInfo(string.format("%s Returned alone -- catching up with the group..!!", LogPrefix))
            else
                LogInfo(string.format("%s Regrouping at the entrance before retry %d..!!", LogPrefix, RetryCount))
                if not WaitForRetryParty(PartyGatherDist) then
                    return false
                end
            end

            Wait(RegroupDelay)
        else
            break
        end
    end

    return false
end

----------------
--    Main    --
----------------

function RunDRNormal()
    local missingDuty   = type(DFIsDutyComplete) ~= "function" or type(DFConfirmDuty) ~= "function" or type(GetAddonTexts) ~= "function" or type(IsOutsideDuty) ~= "function"
    local missingWaits  = type(WaitForRequiredParty) ~= "function" or type(WaitUntil) ~= "function"
    local missingCombat = type(CombatPluginsIdle) ~= "function" or type(RotationSolverSetModeWithState) ~= "function"
    local missingAI     = type(BossModRebornIsAIEnabled) ~= "function" or type(BossModRebornSetAIWithState) ~= "function"
    if missingDuty or missingWaits or missingCombat or missingAI then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    PrepareSettings()
    LoadAccounts()

    if #Accounts ~= RequiredPartySize then
        return AbortRun(string.format("Accounts contains %d name(s), but RequiredPartySize is %d", #Accounts, RequiredPartySize))
    end

    if not Setup() then
        return false
    end

    while not StopScript do
        WaitForStrangerCooldown()
        if StopScript then
            break
        end

        -- Only the primary stops at MaxRuns.
        if PrimaryPlayer and MaxRuns > 0 and RunCount >= MaxRuns then
            break
        end

        if not WaitForQueueParty() then
            AbortRun("Timed out waiting for the required party")
            break
        end

        if StopScript then
            break
        end

        local entered = IsBoundByDuty()
        if not entered then
            if RepairThreshold > 0 and IsOutsideDuty() and NeedsRepair(RepairThreshold) then
                if not Repair(RepairThreshold) then
                    AbortRun("Could not confirm repairs")
                    break
                end

                Wait(CheckDelay)
            end

            entered = EnterDuty()
            if StopScript then
                break
            end

            if not entered then
                LogInfo(string.format("%s Entry failed. Retrying..!!", LogPrefix))
            end
        end

        if entered then
            QueueRequested = false
            OfferAccepted  = false

            if not RequirePlayer() then
                break
            end

            if not IsBoundByDuty() or not IsInZone(ZoneID) then
                return AbortRun("Expected Delubrum Reginae. Leaving the current duty untouched")
            end

            LogInfo(string.format("%s Inside zone %d (expected %d)..!!", LogPrefix, GetZoneID(), ZoneID))

            local cleared = RunInstance()

            if not StopScript and (StopFlag or IsBoundByDuty() or GetZoneID() == ZoneID) and not LeaveDuty() then
                break
            end

            if cleared and not StopScript and not StopFlag then
                RunCount = RunCount + 1
                LogInfo(string.format("%s Run finished: %d..!!", LogPrefix, RunCount))
            elseif not StopScript then
                LogInfo(string.format("%s Run ended without a clear -- not counted..!!", LogPrefix))
                StopFlag = false
            end
        end

        Wait(entered and CheckDelay or RetryDelay)
    end

    if not RotationSolverSetModeWithState(CombatState, "off", ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    if not BossModRebornSetAIWithState(CombatState, false, ActionDelay) then
        return AbortRun("Could not confirm combat plugin settings")
    end

    LogInfo(string.format("%s Stopped after %d run(s)..!!", LogPrefix, RunCount))

    return not StopScript and PrimaryPlayer and MaxRuns > 0 and RunCount >= MaxRuns
end

function Finish(success)
    if success then
        Echo(string.format("DR(Normal) script completed successfully..!!"), LogPrefix)
        LogInfo(string.format("%s DR(Normal) script completed successfully..!!", LogPrefix))
    end
end

--=========================== EXECUTION ==========================--

Finish(RunDRNormal())

--============================== END =============================--
