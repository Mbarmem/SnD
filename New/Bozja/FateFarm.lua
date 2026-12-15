--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.4
description: Bozja and Zadnor - Farms skirmishes in selected areas and alerts you to critical engagement triggers
plugin_dependencies:
- BossModReborn
- Lifestream
- RotationSolver
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  ZoneToFarm:
    description: Choose the battlefield to farm. Travel goes through Gangos.
    default: "Bozja"
    is_choice: true
    choices:
      - "Bozja"
      - "Zadnor"
  Zone1:
    description: Farm Southern Entrenchment in Bozja or Southern Plateau in Zadnor.
    default: true
  Zone2:
    description: Farm Old Bozja or the Central Plateau in Zadnor.
    default: true
  Zone3:
    description: Farm the Alermuc Climb in Bozja or Northern Plateau in Zadnor.
    default: true
  UseBlacklist:
    description: Skip the FATEs listed below. Critical engagement alerts still apply.
    default: true
  FateBlacklist:
    description: Enter FATE names or IDs to skip, one per line or separated by commas.
    default:
      - "Seeq and You Will Find"
      - "Breaking the Ice"
      - "When Mages Rage"
      - "Challenge Accepted"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ZoneToFarm    = Config.Get("ZoneToFarm")
UseBlacklist  = Config.Get("UseBlacklist")
DisabledFates = Config.Get("FateBlacklist")
Zone1Fates    = Config.Get("Zone1")
Zone2Fates    = Config.Get("Zone2")
Zone3Fates    = Config.Get("Zone3")
LogPrefix     = "[FateFarm]"

----------------------------
--    State Management    --
----------------------------

TargetZone   = nil
FarmDeadline = nil
NextAdjustAt = 0
ExitingZone  = nil
StopFlag     = false

CombatState = { rotation = "off", ai = false }
PathStarted = false
RetryNotice = nil
TravelRetry = false
IdleStatus  = nil

AllowedFates   = {}
BlacklistIds   = {}
BlacklistNames = {}
AnnouncedFates = {}

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

FastPollDelay = 0.1
PollDelay     = 0.2
StepDelay     = 0.5
CheckDelay    = 1
RetryDelay    = 5
TravelDelay   = 15

TravelTimeout   = 300
FarmTimeout     = 10200
ExitTimeout     = 90
ApproachTimeout = 120
PathTimeout     = 5
MountTimeout    = 10
DismountTimeout = 10
DespawnTimeout  = 2
FateTimeout     = 1800
CombatTimeout   = 60
CombatExitWait  = 120
CombatCheckWait = 2

SwitchInterval = 5
AdjustInterval = 60
LogInterval    = 30

--------------------
--    Movement    --
--------------------

CenterRange     = 3
ReapproachRange = 50
AdjustRange     = 20
AdjustMargin    = 1
DistanceTie     = 10
RetargetGain    = 100

------------------
--    Travel    --
------------------

TravelAttempts = 3

Zones = {
    Gangos = { Id = 915, Name = "Gangos",               Teleport = "Gangos"      },
    Bozja  = { Id = 920, Name = "Bozja Southern Front", Teleport = "EnterBozja"  },
    Zadnor = { Id = 975, Name = "Zadnor",               Teleport = "EnterZadnor" },
}

----------------------
--    Skirmishes    --
----------------------

RunningState     = 4
CompleteProgress = 100

BozjaFates = {
    [1] = { -- Southern Entrenchment
        "All Pets Are Off",            -- Kill It with Fire (CE)
        "Brought to Heal",
        "Can Carnivorous Plants Bloom Even on a Battlefield?",
        "Conflicting with the First Law",
        "More Machine Now than Man",   -- Vigil for the Lost (CE) -> Aces High (Duel)
        "None of Them Knew They Were Robots",
        "Seeq and Destroy",
        "Sneak & Spell",
        "The Beasts Must Die",
        "Unrest for the Wicked",
    },

    [2] = { -- Old Bozja
        "Heavy Boots of Lead",
        "Help Wanted",
        "No Camping Allowed",
        "Parts and Recreation",
        "Pyromancer Supreme",
        "Red (Chocobo) Alert",         -- The Hunt for Red Choctober (CE) -> Beast of Man (Duel)
        "Scavengers of Man's Sorrow",
        "The Element of Supplies",
        "The Monster Mash",
        "Unicorn Flakes",              -- The Final Furlong (CE)
    },

    [3] = { -- The Alermuc Climb
        "Demonstrably Demonic",
        "Desperately Seeking Something",
        "For Absent Friends",          -- Of Steel and Flame -> Metal Fox Chaos (CE) -> And the Flames Went Higher (Duel)
        "I'm a Mechanical Man",        -- Rise of the Robots (CE)
        "Let Slip the Dogs of War",
        "Murder Death Kill",
        "My Family and Other Animals",
        "Of Steel and Flame",          -- Metal Fox Chaos (CE) -> And the Flames Went Higher (Duel)
        "Supplies Party",
        "The War Against the Machines",
        "The Wild Bunch",
        "Waste the Rainbow",
    },
}

ZadnorFates = {
    [1] = { -- Southern Plateau
        "A Wrench in the Reconnaissance Effort",
        "An Immoral Dilemma",          -- On Serpents' Wings (CE)
        "Another Pilot Episode",       -- A Familiar Face (CE) -> The Broken Blade (Duel)
        "Breaking the Ice",
        "Deadly Divination",
        "Meet the Puppetmaster",
        "Of Beasts and Braggadocio",
        "Parts and Parcel",
    },

    [2] = { -- Central Plateau
        "A Just Pursuit",
        "An End to Atrocities",        -- Never Cry Wolf (CE) -> Head of the Snake (Duel)
        "Challenge Accepted",
        "Demented Mentor",
        "Sever the Strings",
        "Supersoldier Rising",
        "Tanking Up",                  -- Here Comes the Cavalry (CE)
        "Th'uban the Terrible",
    },

    [3] = { -- Northern Plateau
        "A Relic Unleashed",
        "Attack of the Machines",
        "Hypertuned Havoc",            -- Attack of the Supersoldiers -> Feeling the Burn (CE) -> Taking the Lyon's Share (Duel)
        "Attack of the Supersoldiers", -- Feeling the Burn (CE) -> Taking the Lyon's Share (Duel)
        "Mean-spirited",
        "Seeq and You Will Find",
        "Still Only Counts as One",
        "The Beasts Are Back",         -- Worn to a Shadow (CE)
        "The Student Becalms the Master",
        "When Mages Rage",
    },
}

------------------
--    Alerts    --
------------------

CriticalEngagements = {
    ["All Pets Are Off"]            = 1,
    ["More Machine Now than Man"]   = 1,
    ["Red (Chocobo) Alert"]         = 2,
    ["Unicorn Flakes"]              = 2,
    ["For Absent Friends"]          = 3,
    ["I'm a Mechanical Man"]        = 3,
    ["Of Steel and Flame"]          = 3,
    ["An Immoral Dilemma"]          = 1,
    ["Another Pilot Episode"]       = 1,
    ["An End to Atrocities"]        = 2,
    ["Tanking Up"]                  = 2,
    ["Hypertuned Havoc"]            = 3,
    ["Attack of the Supersoldiers"] = 3,
    ["The Beasts Are Back"]         = 3,
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopApproach()
    if PathStarted then
        PathStarted = false
        PathStop()
    end
end

function StopCombat()
    local rotation = true
    local ai       = true

    if CombatState.rotation ~= "off" or CombatState.rotationPending then
        rotation = RotationSolverSetModeWithState(CombatState, "off", StepDelay)
    end

    if CombatState.ai or CombatState.aiPending then
        ai = BossModRebornSetAIWithState(CombatState, false, StepDelay)
    end

    return rotation and ai
end

function OnCleanup()
    StopApproach()
    if not StopCombat() then
        Echo(string.format("Check rotation and AI after cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check rotation and AI after cleanup..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function NormalizeFateName(name)
    local value = tostring(name or ""):lower():match("^%s*(.-)%s*$")
    return (value:gsub("%s+", " "))
end

function AddBlacklistEntry(entry)
    for token in tostring(entry or ""):gmatch("[^,\r\n]+") do
        local name = NormalizeFateName(token)
        local id   = tonumber(name)
        if id then
            BlacklistIds[id] = true
        elseif name ~= "" then
            BlacklistNames[name] = true
        end
    end
end

function BuildFateBlacklist(raw)
    BlacklistIds   = {}
    BlacklistNames = {}

    if not UseBlacklist or raw == nil then
        return
    end

    if type(raw) == "userdata" or (type(raw) == "table" and type(raw.Count) == "number") then
        for i = 0, (raw.Count or 0) - 1 do
            AddBlacklistEntry(raw[i])
        end
    elseif type(raw) == "table" then
        for _, entry in pairs(raw) do
            AddBlacklistEntry(entry)
        end
    else
        AddBlacklistEntry(raw)
    end
end

function PrepareSettings()
    if ZoneToFarm ~= "Bozja" and ZoneToFarm ~= "Zadnor" then
        Echo(string.format("Choose Bozja or Zadnor in ZoneToFarm..!!"), LogPrefix)
        LogInfo(string.format("%s Choose Bozja or Zadnor in ZoneToFarm..!!", LogPrefix))
        return false
    end

    if not Zone1Fates and not Zone2Fates and not Zone3Fates then
        Echo(string.format("Enable at least one farming area..!!"), LogPrefix)
        LogInfo(string.format("%s Enable at least one farming area..!!", LogPrefix))
        return false
    end

    TargetZone   = Zones[ZoneToFarm]
    AllowedFates = {}

    local selected = { Zone1Fates, Zone2Fates, Zone3Fates }
    local areas    = ZoneToFarm == "Zadnor" and ZadnorFates or BozjaFates
    for area, names in ipairs(areas) do
        if selected[area] then
            for _, name in ipairs(names) do
                AllowedFates[NormalizeFateName(name)] = true
            end
        end
    end

    BuildFateBlacklist(DisabledFates)
    LogInfo(string.format("%s Farming %s (ID=%d)..!!", LogPrefix, TargetZone.Name, TargetZone.Id))
    return true
end

------------------
--    Travel    --
------------------

function CanTravelToFarm()
    local free = IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsPlayerCasting()
    return free and IsOutsideDuty() and not LifestreamIsBusy() and not PathIsRunning() and not PathfindInProgress()
end

function MoveToZone()
    if IsInZone(TargetZone.Id) then
        return true
    end

    -- Battlefield entry sets the duty flag. Confirm the zone directly after teleporting.
    local destination = IsInZone(Zones.Gangos.Id) and TargetZone or Zones.Gangos
    if CanTravelToFarm() then
        if destination == Zones.Gangos and not TravelRetry then
            -- TravelWithRetry reports its own retry. Later cycles keep the same notice.
            local arrived = TravelWithRetry(destination.Teleport, destination.Id, LogPrefix, {
                attempts    = TravelAttempts,
                canContinue = function() return not IsBoundByDuty() and not IsInDutyQueue() and not IsInZone(TargetZone.Id) end,
            })
            if arrived or IsInZone(destination.Id) or IsInZone(TargetZone.Id) then
                return true
            end

            TravelRetry = true
        elseif Teleport(destination.Teleport, TravelTimeout, destination.Id) or IsInZone(destination.Id) then
            TravelRetry = false
            return true
        end
    end

    if not TravelRetry then
        Echo(string.format("Could not reach %s. Retrying when ready..!!", destination.Name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s. Retrying when ready..!!", LogPrefix, destination.Name))
        TravelRetry = true
    else
        LogDebug(string.format("%s Still waiting to reach %s..!!", LogPrefix, destination.Name))
    end

    return false
end

function ConfirmFarmExit(zoneId)
    if IsInZone(zoneId) and not IsBetweenAreas() and not LeaveInstance() then
        return false
    end

    return WaitUntil(function()
        return not IsBetweenAreas() and not IsInZone(zoneId) and not IsBoundByDuty() and IsPlayerAvailable()
    end, ExitTimeout, CheckDelay)
end

---------------------
--    Selection    --
---------------------

function IsActiveState(state)
    if state == nil then
        return false
    end

    local value = type(state) == "userdata" and state:GetHashCode() or tonumber(state)
    if type(value) == "number" then
        return value == RunningState
    end

    local text = tostring(state)
    return text == "Running" or text == "Active" or tonumber(text:match("(%d+)$")) == RunningState
end

function FateProgress(fate)
    local progress = tonumber(fate.Progress)
    if not progress or progress ~= progress then
        return 0
    end

    return math.floor(math.max(0, math.min(CompleteProgress, progress)))
end

function IsActiveFate(fate)
    return fate and fate.Exists and fate.Id and IsActiveState(fate.State) and FateProgress(fate) < CompleteProgress
end

function FatePosition(fate)
    local point = fate and fate.Location
    if not point or type(point.X) ~= "number" or type(point.Y) ~= "number" or type(point.Z) ~= "number" then
        return nil
    end

    if math.abs(point.X) < math.huge and math.abs(point.Y) < math.huge and math.abs(point.Z) < math.huge then
        return point
    end
end

function FateDistance(fate, position)
    local distance = tonumber(fate.DistanceToPlayer)
    if distance and distance > 0 and distance < math.huge then
        return distance
    end

    return GetDistance(position, FatePosition(fate))
end

function CheckForSpecialFateAlerts(list)
    if not list or not list.Count then
        return
    end

    local visible = {}
    for i = 0, list.Count - 1 do
        local fate = list[i]
        if fate and fate.Exists and fate.Id and CriticalEngagements[fate.Name] and FateProgress(fate) < CompleteProgress then
            local area = CriticalEngagements[fate.Name]
            if not AnnouncedFates[fate.Id] and not visible[fate.Id] then
                Echo(string.format("Zone %d critical engagement trigger: %s <se.6>..!!", area, fate.Name), LogPrefix)
                LogInfo(string.format("%s Zone %d critical engagement trigger: %s <se.6>..!!", LogPrefix, area, fate.Name))
            end

            visible[fate.Id] = true
        end
    end

    AnnouncedFates = visible
end

function PickBestFate()
    local list = Fates.GetActiveFates()
    if not list or not list.Count then
        return nil, false
    end

    CheckForSpecialFateAlerts(list)

    local position = GetPlayerPosition()
    local active   = false
    local best     = nil
    local nearest  = math.huge
    for i = 0, list.Count - 1 do
        local fate = list[i]
        if IsActiveFate(fate) then
            active = true

            local name    = NormalizeFateName(fate.Name)
            local blocked = BlacklistIds[tonumber(fate.Id)] or BlacklistNames[name]
            if AllowedFates[name] and not blocked and FatePosition(fate) then
                local distance = FateDistance(fate, position)
                local tied     = best and math.abs(distance - nearest) <= DistanceTie
                if distance + DistanceTie < nearest or (tied and FateProgress(fate) > FateProgress(best)) then
                    best    = fate
                    nearest = distance
                end
            end
        end
    end

    return best, active
end

--------------------
--    Recovery    --
--------------------

function RetryActivity(action)
    if RetryNotice ~= action then
        Echo(string.format("Could not %s. Retrying shortly..!!", action), LogPrefix)
        LogInfo(string.format("%s Could not %s. Retrying shortly..!!", LogPrefix, action))
        RetryNotice = action
    else
        LogDebug(string.format("%s Still unable to %s..!!", LogPrefix, action))
    end

    return false
end

function FarmActive()
    return not StopFlag and os.time() < FarmDeadline and IsInZone(TargetZone.Id)
end

function CanAct()
    return FarmActive() and not IsBetweenAreas() and not IsDead() and IsPlayerAvailable() and not IsPlayerCasting()
end

function CurrentFate(id, deadline)
    local fate = Fates.GetFateById(id)
    if not fate or not fate.Exists then
        local remaining = math.min(DespawnTimeout, deadline - os.time())
        local found     = WaitUntil(function()
            fate = Fates.GetFateById(id)
            return (fate and fate.Exists) or not FarmActive() or IsDead() or IsBetweenAreas()
        end, remaining, FastPollDelay)
        if not found then
            return nil
        end
    end

    if os.time() < deadline and FarmActive() and not IsDead() and not IsBetweenAreas() and IsActiveFate(fate) then
        return fate
    end
end

------------------
--    Combat    --
------------------

function ReportCombatFailure()
    if not StopFlag then
        Echo(string.format("Could not confirm rotation and AI settings..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm rotation and AI settings..!!", LogPrefix))
    end

    StopFlag = true
    return false
end

function UpdateCombat()
    local target = Entity and Entity.Target
    local enemy  = target and target.IsHostile and target.IsTargetable and (target.CurrentHp or 0) > 0
    local mode   = enemy and "manual" or "auto LowHP"
    if not RotationSolverSetModeWithState(CombatState, mode, StepDelay) then
        return ReportCombatFailure()
    end

    if CanAct() and not BossModRebornSetAIWithState(CombatState, true, StepDelay) then
        return ReportCombatFailure()
    end

    return true
end

function WaitForCombat(timeout)
    local deadline = math.min(FarmDeadline, os.time() + timeout)
    while os.time() < deadline and IsInCombat() and FarmActive() and not IsDead() and not IsBetweenAreas() do
        if CanAct() and not UpdateCombat() then
            return false
        end

        Wait(PollDelay)
    end

    if IsInCombat() and CanAct() then
        LogDebug(string.format("%s Still in combat. Checking again next cycle..!!", LogPrefix))
        return true
    end

    if not StopCombat() then
        return ReportCombatFailure()
    end

    return true
end

function HandleAggroWhileIdle()
    if not IsInCombat() then
        return true
    end

    StopApproach()
    if not Dismount(math.min(DismountTimeout, FarmDeadline - os.time())) then
        return RetryActivity("dismount to clear aggro")
    end

    RetryNotice = nil
    return WaitForCombat(CombatTimeout)
end

--------------------
--    Movement    --
--------------------

function MoveToStart(point)
    if PathIsRunning() or PathfindInProgress() then
        return RetryActivity("start navigation while another path is active")
    end

    PathStarted = PathfindAndMoveTo(point.X, point.Y, point.Z, false)
    if not PathStarted then
        return RetryActivity("start the path to the FATE")
    end

    return true
end

function StayNearFateCenter(fate, deadline)
    local point = FatePosition(fate)
    if not point then
        return RetryActivity("read the FATE location")
    end

    local position = GetPlayerPosition()
    if not position then
        return RetryActivity("read the player position")
    end

    local now      = os.time()
    local distance = GetDistance(position, point)
    if distance <= AdjustRange + AdjustMargin or (distance <= ReapproachRange and now < NextAdjustAt) then
        return true
    end

    local remaining = math.min(ApproachTimeout, deadline - now)
    if not MoveTo(point.X, point.Y, point.Z, CenterRange, false, remaining) then
        return RetryActivity("return to the FATE center")
    end

    NextAdjustAt = os.time() + AdjustInterval
    return true
end

function ApproachFate(fateId)
    local deadline   = math.min(FarmDeadline, os.time() + ApproachTimeout)
    local nextSwitch = os.time() + SwitchInterval
    local idleSince  = nil
    local requested  = false
    local moving     = false

    while os.time() < deadline and FarmActive() and not IsBetweenAreas() and not IsDead() do
        local fate = CurrentFate(fateId, deadline)
        if not fate then
            return true
        end

        local point = FatePosition(fate)
        if not point then
            return RetryActivity("read the FATE location")
        end

        local position = GetPlayerPosition()
        if not position then
            return RetryActivity("read the player position")
        end

        local distance = GetDistance(position, point)
        if fate.InFate and distance <= CenterRange then
            return true, fateId
        end

        if not requested then
            if not CanAct() then
                return RetryActivity("start moving to the FATE")
            end

            if not MoveToStart(point) then
                return false
            end

            requested = true
            moving    = false
            idleSince = os.time()
        else
            local running = PathIsRunning()
            if running or PathfindInProgress() then
                if not PathStarted then
                    return RetryActivity("resume navigation while another path is active")
                end

                moving    = moving or running
                idleSince = nil
            else
                -- Calculation can end a frame before movement starts.
                if moving then
                    PathStarted = false
                end

                idleSince = idleSince or os.time()
                if os.time() - idleSince >= PathTimeout then
                    return RetryActivity("reach the FATE center")
                end
            end
        end

        if os.time() >= nextSwitch then
            nextSwitch = os.time() + SwitchInterval

            local best = PickBestFate()
            if best and best.Id ~= fateId and distance > ReapproachRange and FateDistance(best, position) < distance - RetargetGain then
                LogInfo(string.format("%s Switching from %s to %s..!!", LogPrefix, fate.Name, best.Name))
                StopApproach()
                requested = false
                fateId    = best.Id
            end
        end

        Wait(FastPollDelay)
    end

    if CanAct() then
        return RetryActivity("reach the FATE before the approach timed out")
    end

    return true
end

----------------------
--    Skirmishes    --
----------------------

function FightFate(fateId)
    if not Dismount(math.min(DismountTimeout, FarmDeadline - os.time())) then
        return RetryActivity("dismount at the FATE")
    end

    local active = Fates.GetFateById(fateId)
    if not CanAct() or not IsActiveFate(active) or not active.InFate then
        return true
    end

    ExecuteStanceAction(StepDelay, "defiance")
    NextAdjustAt = 0

    local deadline = math.min(FarmDeadline, os.time() + FateTimeout)
    while os.time() < deadline and FarmActive() and not IsDead() and not IsBetweenAreas() do
        local fate = CurrentFate(fateId, deadline)
        if not fate then
            return true
        end

        CheckForSpecialFateAlerts(Fates.GetActiveFates())
        if CanAct() and not UpdateCombat() then
            return false
        end

        if CanAct() then
            local current = Fates.GetFateById(fateId)
            if IsActiveFate(current) and StayNearFateCenter(current, deadline) then
                RetryNotice = nil
            end
        end

        Wait(StepDelay)
    end

    if FarmActive() and os.time() >= deadline then
        return RetryActivity("finish the FATE before the time limit")
    end

    return true
end

function RunToAndWaitFate(fate)
    local fateId   = fate.Id
    local distance = GetDistance(GetPlayerPosition(), FatePosition(fate))
    LogDebug(string.format("%s Heading to %s (%.0f yalms, %d%%)..!!", LogPrefix, fate.Name, distance, FateProgress(fate)))

    if not fate.InFate or distance > CenterRange then
        if PathIsRunning() or PathfindInProgress() or not WaitForNavMesh(math.min(PathTimeout, FarmDeadline - os.time())) then
            return RetryActivity("start navigation to the FATE")
        end

        if not CanAct() or not IsActiveFate(Fates.GetFateById(fateId)) then
            return true
        end

        if not IsMounted() and not Mount(nil, math.min(MountTimeout, FarmDeadline - os.time())) then
            return RetryActivity("mount for the FATE")
        end
    end

    local reached, selected = ApproachFate(fateId)
    StopApproach()

    if not reached then
        return false
    end

    if not selected then
        return true
    end

    if not WaitUntil(function() return not PathIsRunning() and not PathfindInProgress() and CanAct() end, math.min(PathTimeout, FarmDeadline - os.time()), PollDelay) then
        return RetryActivity("confirm movement stopped at the FATE")
    end

    local current = Fates.GetFateById(selected)
    if not CanAct() or not IsActiveFate(current) or not current.InFate then
        return true
    end

    return FightFate(selected)
end

--------------------
--    Instance    --
--------------------

function WaitForFates(filtered)
    local status = filtered and "filtered" or "waiting"
    if IdleStatus ~= status then
        IdleStatus = status
        if filtered then
            LogInfo(string.format("%s No active FATEs match the selected areas and blacklist..!!", LogPrefix))
        else
            LogInfo(string.format("%s Waiting for a FATE..!!", LogPrefix))
        end
    end

    if not IsMounted() and not Mount(nil, math.min(MountTimeout, FarmDeadline - os.time())) then
        return RetryActivity("mount while waiting for FATEs")
    end

    RetryNotice = nil
    return true
end

function FarmStep()
    if IsDead() or IsBetweenAreas() then
        if not StopCombat() then
            return ReportCombatFailure()
        end

        return true
    end

    if not CanAct() then
        return true
    end

    if IsInCombat() then
        return HandleAggroWhileIdle()
    end

    if not StopCombat() then
        return ReportCombatFailure()
    end

    if not CanAct() or IsInCombat() or PathIsRunning() or PathfindInProgress() or LifestreamIsBusy() then
        return true
    end

    local fate, active = PickBestFate()
    if not fate then
        return WaitForFates(active)
    end

    IdleStatus = nil

    local finished = RunToAndWaitFate(fate)
    if StopFlag then
        return false
    end

    if (CombatState.ai or CombatState.rotation ~= "off") and not WaitForCombat(finished and CombatExitWait or CombatCheckWait) then
        return false
    end

    return finished
end

function StartFarm(zoneId)
    if not IsInZone(zoneId) then
        return true
    end

    FarmDeadline   = os.time() + FarmTimeout
    AnnouncedFates = {}
    IdleStatus     = nil
    RetryNotice    = nil
    TravelRetry    = false
    LogInfo(string.format("%s Starting FATE farming in %s..!!", LogPrefix, TargetZone.Name))

    local nextLog = os.time() + LogInterval
    while FarmActive() do
        local ready = FarmStep()
        if StopFlag then
            return false
        end

        if CanAct() then
            ExecuteStanceAction(StepDelay, "defiance")
        end

        local now = os.time()
        if now >= nextLog and now < FarmDeadline then
            LogDebug(string.format("%s Instance time remaining: %d seconds..!!", LogPrefix, FarmDeadline - now))
            nextLog = now + LogInterval
        end

        if FarmActive() then
            Wait(math.min(ready and CheckDelay or RetryDelay, FarmDeadline - now))
        end
    end

    -- The instance cannot be left during a fight, so finish it first.
    if IsInCombat() and not StopFlag and IsInZone(zoneId) then
        FarmDeadline = os.time() + CombatTimeout
        if not WaitForCombat(CombatTimeout) then
            return false
        end
    end

    if not StopCombat() then
        return ReportCombatFailure()
    end

    ExitingZone = zoneId
    return true
end

----------------
--    Main    --
----------------

function RunFateFarm()
    local missingCombat = type(CombatPluginsIdle) ~= "function" or type(ExecuteStanceAction) ~= "function"
    local missingModes  = type(RotationSolverSetModeWithState) ~= "function" or type(BossModRebornSetAIWithState) ~= "function"
    local missingTravel = type(IsOutsideDuty) ~= "function" or type(TravelWithRetry) ~= "function" or type(Teleport) ~= "function"
    local missingWaits  = type(WaitUntil) ~= "function" or type(WaitForNavMesh) ~= "function"
    if missingCombat or missingModes or missingTravel or missingWaits or type(BossModRebornIsAIEnabled) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not PrepareSettings() then
        return false
    end

    if IsBetweenAreas() or IsInDutyQueue() or (not IsInZone(TargetZone.Id) and not IsOutsideDuty()) then
        Echo(string.format("Start in %s or outside a duty with no active queue..!!", TargetZone.Name), LogPrefix)
        LogInfo(string.format("%s Start in %s or outside a duty with no active queue..!!", LogPrefix, TargetZone.Name))
        return false
    end

    if not CombatPluginsIdle() or PathIsRunning() or PathfindInProgress() or LifestreamIsBusy() then
        Echo(string.format("Start with rotation, AI, navigation and Lifestream idle..!!"), LogPrefix)
        LogInfo(string.format("%s Start with rotation, AI, navigation and Lifestream idle..!!", LogPrefix))
        return false
    end

    while not StopFlag do
        if not WaitForPlayer() then
            Echo(string.format("Player unavailable before the next FATE cycle..!!"), LogPrefix)
            LogInfo(string.format("%s Player unavailable before the next FATE cycle..!!", LogPrefix))
            return false
        end

        if IsBetweenAreas() then
            Wait(CheckDelay)
        elseif ExitingZone then
            if ConfirmFarmExit(ExitingZone) then
                ExitingZone = nil
            else
                LogDebug(string.format("%s Waiting to leave the previous instance..!!", LogPrefix))
                Wait(TravelDelay)
            end
        elseif IsInZone(TargetZone.Id) then
            if not StartFarm(TargetZone.Id) then
                return false
            end
        elseif not MoveToZone() then
            Wait(TravelDelay)
        end
    end

    return false
end

--=========================== EXECUTION ==========================--

RunFateFarm()

--============================== END =============================--
