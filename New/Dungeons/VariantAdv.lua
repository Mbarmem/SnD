--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.13
description: The Merchant's Tale - Abridged farm with role-specific AIV BossMod presets
plugin_dependencies:
- BossMod
- Lifestream
- RotationSolver
- SkipCutscene
- TextAdvance
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  PrimaryPlayer:
    description: Enable on the leader to register the duty and open the route book. Both players vote and use Aetherial Flow.
    default: false
  RepairThreshold:
    description: Repairs gear before queueing for a new run when durability falls below this percentage. Set to 0 to disable.
    default: 20
    min: 0
    max: 100

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

PrimaryPlayer   = Config.Get("PrimaryPlayer")
RepairThreshold = Config.Get("RepairThreshold")
LogPrefix       = "[VariantAdv]"

----------------------------
--    State Management    --
----------------------------

ControlHeld      = false
FinderOpened     = false
LeaveMenuOpened  = false
AbandonRequested = false
CombatState      = { rotation = "off" }
RunsPlayed       = 0
State            = nil
StateStartedAt   = nil
TransitionAt     = nil
DeadStartedAt    = nil
EncounterEndedAt = nil
LootBaseline     = nil
LootFinished     = false
InDutyStates     = nil
QueueRequested   = false
OfferAccepted    = false
PreviousPreset   = nil
SelectedPreset   = nil
QueueInitialized = false
CombatStarted    = false
RouteSelected    = false
CharacterState   = {}

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

AddonTimeout = 3
StepDelay    = 0.5
PollDelay    = 0.2
CheckDelay   = 1
MenuDelay    = 1.5
SettleDelay  = 2
ActionDelay  = 0.3
FinderDelay  = 3

Timeouts = {
    RepairRetry  = 15,
    TravelRetry  = 5,
    Movement     = 120,
    Withdrawal   = 5,
    Home         = 120, -- Lifestream trip to the meeting point
    Queue        = 300, -- meeting the partner, or waiting for the primary to queue
    Enter        = 90,
    Route        = 180,
    Flow         = 10,  -- one Aetherial Flow interaction
    Pull         = 180,
    Fight        = 900,
    Raise        = 30,  -- time left for a raise before returning to the start
    Release      = 60,  -- time dead before leaving even without the return prompt
    EncounterEnd = 15,  -- time left for the chest to spawn once combat ends
    Loot         = 30,
    LootConfirm  = 3,   -- one chest interaction
    LeaveMenu    = 10,  -- time left for LeaveInstance before using the duty menu
    Leave        = 60,
}

-----------------
--    Zones    --
-----------------

MerchantZoneId = 1316

------------------
--    Finder    --
------------------

FinderCommand = "/maincommand 94"
SelectTab     = "/callback VVDFinder true 1 1"
SelectDuty    = "/callback VVDFinder true 7 11 7"
RegisterDuty  = "/callback VVDFinder true 12"
SelectRetries = 3

FinderTabValue   = 3
FinderTitleValue = 129
AdvancedTab      = 1
DutyTitle        = "The Merchant's Tale"
DutyMode         = "(Advanced)"

-------------------
--    Objects    --
-------------------

InteractionRange = 3
PullRange        = 2
TargetRetries    = 10

BookName      = "The Merchant's Tale: Abridged"
FlowName      = "Aetherial Flow"
BossName      = "Pari of Plenty"
ChestName     = "Personal Spoils"
LootItemId    = 50847 -- Corvosi brass, granted by every Personal Spoils
ReturnPrompt  = "Return to the starting point"
RaisePrompt   = "Accept Raise from"
AbandonPrompt = "Abandon duty"

----------------
--    Jobs    --
----------------

TankJobIds = {
    [19] = true, -- Paladin
    [21] = true, -- Warrior
    [32] = true, -- Dark Knight
    [37] = true, -- Gunbreaker
}

MeleeJobIds = {
    [20] = true, -- Monk
    [22] = true, -- Dragoon
    [30] = true, -- Ninja
    [34] = true, -- Samurai
    [39] = true, -- Reaper
    [41] = true, -- Viper
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function WithdrawQueue()
    if not QueueRequested then
        return true
    end

    if IsOutsideDuty() or IsBoundByDuty() or IsBetweenAreas() then
        QueueRequested = false
        return true
    end

    DFCancelQueue()

    local withdrawn = WaitUntil(function() return IsOutsideDuty() or IsBoundByDuty() or IsBetweenAreas() end, Timeouts.Withdrawal, PollDelay)
    if not withdrawn then
        QueueRequested = false
        Echo(string.format("Could not confirm withdrawal from the variant queue..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm withdrawal from the variant queue..!!", LogPrefix))
        return false
    end

    QueueRequested = false
    return true
end

function CloseMenus()
    if FinderOpened and IsAddonReady("VVDFinder") then
        Execute("/callback VVDFinder true -1")
    end

    if LeaveMenuOpened and IsAddonReady("ContentsFinderMenu") and not IsAddonReady("SelectYesno") then
        Execute("/callback ContentsFinderMenu true -1")
    end

    FinderOpened     = false
    LeaveMenuOpened  = false
    AbandonRequested = false
end

function RestorePreset()
    if not SelectedPreset then
        return
    end

    if not IsIpcReady("BossMod.Presets.GetActive", { "string" }) then
        Echo(string.format("Cannot verify the BossMod preset during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot verify the BossMod preset during cleanup..!!", LogPrefix))
        return
    end

    if BossModGetPreset() == SelectedPreset then
        local restored = BossModSetPreset(PreviousPreset)
        if not restored or not WaitUntil(function() return (BossModGetPreset() or "") == (PreviousPreset or "") end, AddonTimeout, PollDelay) then
            Echo(string.format("Could not restore the previous BossMod preset..!!"), LogPrefix)
            LogInfo(string.format("%s Could not restore the previous BossMod preset..!!", LogPrefix))
            return
        end
    end

    SelectedPreset = nil
end

function OnCleanup()
    ControlHeld = ReleaseHeldKey("CONTROL", ControlHeld)

    WithdrawQueue()
    CloseMenus()

    if CombatState.rotation ~= "off" or CombatState.rotationPending then
        if not RotationSolverSetModeWithState(CombatState, "off", StepDelay) then
            Echo(string.format("Could not stop RotationSolver..!!"), LogPrefix)
            LogInfo(string.format("%s Could not stop RotationSolver..!!", LogPrefix))
        end
    end

    RestorePreset()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function GetAIVPreset()
    local jobId = GetClassJobId()
    if not jobId or jobId == 0 then
        LogInfo(string.format("%s Unable to determine job. Leaving the current BossMod preset selected..!!", LogPrefix))
        return nil
    end

    if TankJobIds[jobId] then
        return "AIV(T)"
    end

    if MeleeJobIds[jobId] then
        return "AIV(M)"
    end

    -- Healers, casters and physical ranged jobs use the ranged preset.
    return "AIV(R)"
end

function ApplyJobPreset()
    local preset = GetAIVPreset()
    if preset then
        if not IsIpcReady("BossMod.Presets.GetActive", { "string" }) then
            Echo(string.format("Cannot read the active BossMod preset..!!"), LogPrefix)
            LogInfo(string.format("%s Cannot read the active BossMod preset..!!", LogPrefix))
            return false
        end

        PreviousPreset = BossModGetPreset()
        if PreviousPreset == preset then
            return true
        end

        if PreviousPreset == "" then
            PreviousPreset = nil
        end

        SelectedPreset = preset
        LogInfo(string.format("%s Selecting BossMod preset %s..!!", LogPrefix, preset))

        if not BossModSetPreset(preset) or not WaitUntil(function() return BossModGetPreset() == preset end, AddonTimeout, PollDelay) then
            Echo(string.format("Could not select BossMod preset %s..!!", preset), LogPrefix)
            LogInfo(string.format("%s Could not select BossMod preset %s..!!", LogPrefix, preset))
            return false
        end

        Wait(StepDelay)
    end

    return true
end

function EnableRotation()
    if CombatState.rotation ~= "off" and not CombatState.rotationPending then
        return
    end

    if RotationSolverIsActive() then
        CombatState.rotation        = "auto LowHP"
        CombatState.rotationPending = false
        return
    end

    if not RotationSolverSetModeWithState(CombatState, "auto LowHP", StepDelay) then
        LogInfo(string.format("%s Could not enable rotation. Trying again during the fight..!!", LogPrefix))
    end
end

-----------------
--    State    --
-----------------

function SetState(newState)
    State            = newState
    StateStartedAt   = os.time()
    QueueInitialized = false
    CombatStarted    = false
    DeadStartedAt    = nil
    EncounterEndedAt = nil
    LootBaseline     = nil
    RouteSelected    = false

    LogDebug(string.format("%s State changed -> %s..!!", LogPrefix, GetStateName(newState)))
end

function StateTimedOut(seconds)
    return os.time() - StateStartedAt >= seconds
end

function FailRun(reason)
    LogInfo(string.format("%s %s. Leaving the instance..!!", LogPrefix, reason))

    if State == CharacterState.LootChest then
        LootFinished = true
    end

    SetState(CharacterState.LeaveRun)
end

function GetStateName(state)
    for name, fn in pairs(CharacterState) do
        if fn == state then
            return name
        end
    end

    return tostring(state)
end

function IsPartnerReady()
    local partner = Entity.NearestOtherCharacter
    return partner and partner.CurrentHp and partner.CurrentHp > 0 and partner.IsTargetable
end

function InMerchantDuty()
    return not IsBetweenAreas() and IsBoundByDuty() and IsInZone(MerchantZoneId)
end

function ReadyToQueue()
    return IsOutsideDuty() and CanTravel() and IsPlayerAvailable() and not IsPlayerCasting() and IsMovementIdle() and not IsAddonReady("ContentsFinderConfirm") and not IsAddonReady("SelectYesno")
end

function IsInArena()
    return Entity.GetEntityByName(BossName) ~= nil or Entity.GetEntityByName(ChestName) ~= nil
end

function IsPartnerInCombat()
    local partner = Entity.NearestOtherCharacter
    return partner ~= nil and partner.IsInCombat == true
end

-------------------
--    Prompts    --
-------------------

function GetPromptText()
    local addon = Addons.GetAddon("SelectYesno")
    local value = addon and addon.Exists and addon:GetAtkValue(0)
    local text  = value and value.ValueString or ""
    if text == "" then
        text = GetNodeText("SelectYesno", 1, 2) or ""
    end

    return text:gsub("%s+", " "):match("^%s*(.-)%s*$")
end

function IsPrompt(prefix)
    if not IsAddonReady("SelectYesno") then
        return false
    end

    return GetPromptText():sub(1, #prefix) == prefix
end

function AcceptPrompt(prefix)
    if not InMerchantDuty() or not IsPrompt(prefix) then
        return false
    end

    Execute("/callback SelectYesno true 0")
    Wait(CheckDelay)
    return true
end

function AbandonDuty()
    if IsAddonReady("SelectYesno") then
        if AbandonRequested and AcceptPrompt(AbandonPrompt) then
            AbandonRequested = false
        end

        return
    end

    if not IsAddonReady("ContentsFinderMenu") then
        LeaveMenuOpened = true
        Execute("/dfinder")
        Wait(CheckDelay)
    end

    if LeaveMenuOpened and InMerchantDuty() and IsAddonReady("ContentsFinderMenu") and not IsAddonReady("SelectYesno") then
        AbandonRequested = true
        Execute("/callback ContentsFinderMenu true 0")
        Wait(CheckDelay)

        if AcceptPrompt(AbandonPrompt) then
            AbandonRequested = false
        end
    end
end

------------------
--    Travel    --
------------------

function GoHome()
    if not ReadyToQueue() then
        return false
    end

    if not Lifestream("auto", Timeouts.Home) then
        LogInfo(string.format("%s Could not reach the meeting point. Retrying after a delay..!!", LogPrefix))
        Wait(Timeouts.TravelRetry)
        return false
    end

    return ReadyToQueue()
end

function Approach(name, range, timeout)
    if not InMerchantDuty() or not IsMovementIdle() or not Target(name, TargetRetries, PollDelay, false) then
        return nil
    end

    local target   = Entity.Target
    local id       = target and target.EntityId
    local position = target and target.Position
    if type(id) ~= "number" or id <= 0 or target.Name ~= name or not position or type(position.X) ~= "number" or type(position.Y) ~= "number" or type(position.Z) ~= "number" or not InMerchantDuty() or not IsMovementIdle() then
        return nil
    end

    local remaining = math.min(Timeouts.Movement, timeout - (os.time() - StateStartedAt))
    if remaining <= 0 or not MoveTo(position.X, position.Y, position.Z, range, false, remaining) then
        return nil
    end

    if not InMerchantDuty() or not HasTarget(name, false, id, position) then
        return nil
    end

    return id, position
end

function UseObject(name, timeout)
    local id, position = Approach(name, InteractionRange, timeout)
    if not id then
        return false
    end

    Wait(ActionDelay)
    return InMerchantDuty() and not StateTimedOut(timeout) and IsMovementIdle() and IsPlayerAvailable() and InteractTarget(name, id, InteractionRange, position)
end

----------------
--    Duty    --
----------------

function FinderTab()
    local addon = Addons.GetAddon("VVDFinder")
    if not addon or not addon.Ready then
        return nil
    end

    return GetAtkNumber(addon, FinderTabValue)
end

function MerchantDutySelected()
    local addon = Addons.GetAddon("VVDFinder")
    if not addon or not addon.Ready or GetAtkNumber(addon, FinderTabValue) ~= AdvancedTab then
        return false
    end

    local value = addon:GetAtkValue(FinderTitleValue)
    local title = type(value) ~= "number" and value and tostring(value.ValueString or "") or ""
    return title:find(DutyTitle, 1, true) ~= nil and title:find(DutyMode, 1, true) ~= nil
end

function SelectMerchantDuty()
    for _ = 1, SelectRetries do
        if MerchantDutySelected() then
            return true
        end

        if FinderTab() ~= AdvancedTab then
            Execute(SelectTab)
            Wait(MenuDelay)
        end

        if not MerchantDutySelected() then
            Execute(SelectDuty)
            Wait(MenuDelay)
        end
    end

    return MerchantDutySelected()
end

function CharacterState.QueueForDuty()
    if InMerchantDuty() or (not PrimaryPlayer and IsAddonReady("ContentsFinderConfirm")) then
        SetState(CharacterState.EnterVariant)
        return
    end

    if not ReadyToQueue() then
        return
    end

    if not QueueInitialized then
        if not RotationSolverSetModeWithState(CombatState, "off", StepDelay) then
            LogInfo(string.format("%s Could not stop RotationSolver. Continuing..!!", LogPrefix))
        end

        if RepairThreshold > 0 and not Repair(RepairThreshold) then
            LogInfo(string.format("%s Repair failed. Retrying before queueing..!!", LogPrefix))
            Wait(Timeouts.RepairRetry)
            return
        end

        if not GoHome() then
            return
        end

        QueueInitialized = true
        StateStartedAt   = os.time()
    end

    if StateTimedOut(Timeouts.Queue) then
        LogInfo(string.format("%s Timed out waiting to queue. Returning to the meeting point..!!", LogPrefix))
        CloseMenus()
        SetState(CharacterState.QueueForDuty)
        return
    end

    if not PrimaryPlayer or not IsPartnerReady() then
        return
    end

    if IsAddonReady("VVDFinder") and not FinderOpened then
        return
    end

    if not IsAddonReady("VVDFinder") then
        FinderOpened = true
        Execute(FinderCommand)
        WaitForAddon("VVDFinder", AddonTimeout)
        Wait(FinderDelay)
    end

    if not IsAddonReady("VVDFinder") then
        LogInfo(string.format("%s V&C Dungeon Finder did not open from the main command. Using Ctrl+L..!!", LogPrefix))
        ControlHeld = true
        Execute("/hold CONTROL")

        FinderOpened = true
        Execute("/send L")
        Wait(MenuDelay)
        ControlHeld = ReleaseHeldKey("CONTROL", ControlHeld)
        Wait(CheckDelay)
    end

    if FinderOpened and IsAddonReady("VVDFinder") and ReadyToQueue() and IsPartnerReady() then
        if not SelectMerchantDuty() then
            LogInfo(string.format("%s Could not select %s %s in the V&C Dungeon Finder. Reopening it..!!", LogPrefix, DutyTitle, DutyMode))
            CloseMenus()
            return
        end

        QueueRequested = true
        Execute(RegisterDuty)
        SetState(CharacterState.EnterVariant)
    end
end

function CharacterState.EnterVariant()
    if InMerchantDuty() then
        QueueRequested = false
        OfferAccepted  = false
        LootFinished   = false

        CloseMenus()

        if not IsPlayerAvailable() then
            return
        end

        EnableRotation()
        SetState(CharacterState.StartRoute)
        return
    end

    if QueueRequested and IsOutsideDuty() and not IsAddonReady("ContentsFinderConfirm") and StateTimedOut(Timeouts.Withdrawal) then
        QueueRequested = false
        OfferAccepted  = false

        CloseMenus()
        SetState(CharacterState.QueueForDuty)
        return
    end

    if not IsBetweenAreas() and not IsBoundByDuty() and (QueueRequested or not PrimaryPlayer) then
        local accepted = DFConfirmDuty(MerchantZoneId, OfferAccepted)
        if accepted and not OfferAccepted then
            StateStartedAt = os.time()
        end

        OfferAccepted = accepted
    end

    if StateTimedOut(Timeouts.Enter) and not IsBetweenAreas() and not IsBoundByDuty() then
        if not WithdrawQueue() then
            return false
        end

        OfferAccepted = false
        CloseMenus()
        LogInfo(string.format("%s Timed out entering the instance. Waiting to queue again..!!", LogPrefix))
        SetState(CharacterState.QueueForDuty)
    end
end

function CharacterState.StartRoute()
    if IsInArena() then
        SetState(CharacterState.KillBoss)
        return
    end

    if StateTimedOut(Timeouts.Route) then
        FailRun("Timed out starting the route")
        return
    end

    if not IsMovementIdle() then
        return
    end

    local voting = IsAddonReady("VVDVoteRoute")
    if not RouteSelected or voting then
        if voting then
            RouteSelected = true
            Execute("/callback VVDVoteRoute true 1 1")
            Wait(CheckDelay)
        elseif PrimaryPlayer and IsPartnerReady() and IsPlayerAvailable() and Entity.GetEntityByName(BookName) then
            if not UseObject(BookName, Timeouts.Route) or not WaitForAddon("VVDVoteRoute", AddonTimeout) then
                LogDebug(string.format("%s Waiting for the route book..!!", LogPrefix))
            end
        end

        return
    end

    if IsPlayerAvailable() and not IsAddonReady("VVDVoteRoute") and Entity.GetEntityByName(FlowName) then
        if not UseObject(FlowName, Timeouts.Route) or not WaitUntil(IsInArena, Timeouts.Flow, PollDelay) then
            LogDebug(string.format("%s Waiting for Aetherial Flow..!!", LogPrefix))
        end
    end
end

function CharacterState.KillBoss()
    if IsDead() then
        DeadStartedAt    = DeadStartedAt or os.time()
        EncounterEndedAt = nil

        if os.time() - DeadStartedAt < Timeouts.Release and AcceptPrompt(RaisePrompt) then
            return
        end

        local deadFor = os.time() - DeadStartedAt
        if deadFor >= Timeouts.Release or (deadFor >= Timeouts.Raise and AcceptPrompt(ReturnPrompt)) then
            FailRun("Died without a raise")
        end

        return
    end

    DeadStartedAt = nil
    EnableRotation()

    if IsInCombat() then
        CombatStarted    = true
        EncounterEndedAt = nil

        if StateTimedOut(Timeouts.Fight) then
            FailRun("The fight timed out")
        end

        return
    end

    -- The boss also disappears on a wipe. Wait for the chest.
    if Entity.GetEntityByName(ChestName) then
        SetState(CharacterState.LootChest)
        return
    end

    if CombatStarted then
        -- A raised player is out of combat until they act, while the partner may still be fighting.
        if IsPartnerInCombat() and not StateTimedOut(Timeouts.Fight) then
            EncounterEndedAt = nil
            return
        end

        EncounterEndedAt = EncounterEndedAt or os.time()

        if os.time() - EncounterEndedAt >= Timeouts.EncounterEnd then
            FailRun("Combat ended without Personal Spoils")
        end

        return
    end

    if StateTimedOut(Timeouts.Pull) then
        FailRun("The pull timed out")
        return
    end

    if IsPlayerAvailable() and IsPartnerReady() and IsMovementIdle() then
        if not Approach(BossName, PullRange, Timeouts.Pull) and InMerchantDuty() and not IsInCombat() then
            LogDebug(string.format("%s Waiting to reach the boss..!!", LogPrefix))
        end
    end
end

function IsLooted()
    local count = GetItemCount(LootItemId)
    return count and count > LootBaseline
end

function CharacterState.LootChest()
    if not LootBaseline then
        LootBaseline = GetItemCount(LootItemId)
        if not LootBaseline or LootBaseline < 0 then
            FailRun("Could not read the Corvosi brass count")
            return
        end
    end

    if not IsLooted() then
        if StateTimedOut(Timeouts.Loot) then
            FailRun("Personal Spoils could not be confirmed")
            return
        end

        if not IsPlayerAvailable() or not IsMovementIdle() then
            return
        end

        if not UseObject(ChestName, Timeouts.Loot) or not WaitUntil(IsLooted, Timeouts.LootConfirm, PollDelay) then
            return
        end
    end

    LootFinished = true
    RunsPlayed   = RunsPlayed + 1
    LogInfo(string.format("%s Runs played -> %d..!!", LogPrefix, RunsPlayed))
    SetState(CharacterState.LeaveRun)
end

function CharacterState.LeaveRun()
    if not LootFinished and not IsDead() and not IsInCombat() and Entity.GetEntityByName(ChestName) then
        SetState(CharacterState.LootChest)
        return
    end

    if StateTimedOut(Timeouts.Leave) then
        Echo(string.format("Could not leave The Merchant's Tale. Check the duty menu..!!"), LogPrefix)
        LogInfo(string.format("%s Could not leave The Merchant's Tale. Check the duty menu..!!", LogPrefix))
        return false
    end

    if IsDead() and AcceptPrompt(ReturnPrompt) then
        return
    end

    if IsInCombat() or IsDead() then
        return
    end

    if StateTimedOut(Timeouts.LeaveMenu) then
        AbandonDuty()
    elseif not IsAddonReady("SelectYesno") then
        LeaveInstance()
    end

    Wait(SettleDelay)
end

----------------
--    Main    --
----------------

function RunVariantAdv()
    local missingBoss   = type(BossModSetPreset) ~= "function" or type(BossModGetPreset) ~= "function" or type(IsIpcReady) ~= "function" or type(GetClassJobId) ~= "function"
    local missingCombat = type(RotationSolverSetModeWithState) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(RotationSolverChangeMode) ~= "function"
    local missingTravel = type(CanTravel) ~= "function" or type(Lifestream) ~= "function" or type(LifestreamIsBusy) ~= "function" or type(PathIsRunning) ~= "function" or type(PathfindInProgress) ~= "function" or type(MoveTo) ~= "function"
    local missingDuty   = type(IsOutsideDuty) ~= "function" or type(DFConfirmDuty) ~= "function" or type(GetAddonTexts) ~= "function" or type(DFCancelQueue) ~= "function" or type(DFGetQueueState) ~= "function" or type(LeaveInstance) ~= "function"
    local missingAction = type(GetAtkNumber) ~= "function" or type(ReleaseHeldKey) ~= "function" or type(IsMovementIdle) ~= "function" or type(Target) ~= "function" or type(HasTarget) ~= "function" or type(InteractTarget) ~= "function" or type(WaitUntil) ~= "function" or type(Repair) ~= "function" or type(WaitForPlayer) ~= "function" or type(WaitForAddon) ~= "function" or type(GetItemCount) ~= "function"
    if missingBoss or missingCombat or missingTravel or missingDuty or missingAction then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    InDutyStates = {
        [CharacterState.StartRoute] = true,
        [CharacterState.KillBoss]   = true,
        [CharacterState.LootChest]  = true,
        [CharacterState.LeaveRun]   = true,
    }

    if not WaitForPlayer(Timeouts.Enter) or not ReadyToQueue() or IsAddonReady("VVDFinder") or IsAddonReady("ContentsFinderMenu") or RotationSolverIsActive() ~= false then
        Echo(string.format("Start outside a duty with travel, movement, menus and rotation idle..!!"), LogPrefix)
        LogInfo(string.format("%s Start outside a duty with travel, movement, menus and rotation idle..!!", LogPrefix))
        return false
    end

    if not ApplyJobPreset() then
        return false
    end

    SetState(CharacterState.QueueForDuty)

    while true do
        if not IsBetweenAreas() and IsBoundByDuty() and not IsInZone(MerchantZoneId) then
            Echo(string.format("Entered a different duty. Stopping VariantAdv..!!"), LogPrefix)
            LogInfo(string.format("%s Entered a different duty. Stopping VariantAdv..!!", LogPrefix))
            return false
        end

        if FinderOpened and State == CharacterState.EnterVariant and not IsAddonReady("VVDFinder") then
            FinderOpened = false
        end

        local offered = not PrimaryPlayer and not IsBetweenAreas() and not IsBoundByDuty() and IsAddonReady("ContentsFinderConfirm")
        if InDutyStates[State] and (IsOutsideDuty() or offered) and not IsInZone(MerchantZoneId) then
            TransitionAt = nil
            CloseMenus()
            SetState(CharacterState.QueueForDuty)
        elseif IsBetweenAreas() or (InDutyStates[State] and not InMerchantDuty()) then
            TransitionAt = TransitionAt or os.time()
            if os.time() - TransitionAt >= Timeouts.Enter then
                Echo(string.format("Could not confirm the duty transition..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm the duty transition..!!", LogPrefix))
                return false
            end
        else
            TransitionAt = nil

            if State() == false then
                return false
            end
        end

        Wait(CheckDelay)
    end
end

--=========================== EXECUTION ==========================--

RunVariantAdv()

--============================== END =============================--
