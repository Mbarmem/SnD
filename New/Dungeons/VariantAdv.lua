--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: The Merchant's Tale - Abridged farm with role-specific AIV BossMod presets
plugin_dependencies:
- AutoDuty
- Automaton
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
    description: If true, this character handles route-start interactions while the secondary waits.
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

RunsPlayed          = 0
State               = nil
StateStartedAt      = nil
DeadStartedAt       = nil
EncounterEndedAt    = nil
LootBaseline        = nil
LootFinished        = false
QueueInitialized    = false
CombatStarted       = false
RouteSelected       = false
PrimaryPlayer       = Config.Get("PrimaryPlayer")
RepairThreshold     = Config.Get("RepairThreshold")
LogPrefix           = "[Variant]"

--============================ CONSTANT ==========================--

----------------------------
--    State Management    --
----------------------------

CharacterState = {}

-----------------
--    Zones    --
-----------------

Zones = {
    MerchantTale = {
        Id   = 1316,
        Name = "The Merchant's Tale",
    },
}

-------------------
--    Objects    --
-------------------

BossName      = "Pari of Plenty"
ChestName     = "Personal Spoils"
LootItemId    = 50847 -- Corvosi brass, granted by every Personal Spoils
ReturnPrompt  = "Return to the starting point"
RaisePrompt   = "Accept Raise from"
AbandonPrompt = "Abandon duty"

--------------------
--    Timeouts    --
--------------------

Timeouts = {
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

HealerJobIds = {
    [24] = true, -- White Mage
    [28] = true, -- Scholar
    [33] = true, -- Astrologian
    [40] = true, -- Sage
}

--=========================== FUNCTIONS ==========================--

----------------
--    Misc    --
----------------

function RotationON()
    LogInfo(string.format("%s Setting rotation to Auto mode...", LogPrefix))
    Execute("/rotation auto LowHP")
    Wait(0.5)
end

function GetAIVPreset()
    local jobId = GetClassJobId()

    if not jobId then
        LogInfo(string.format("%s Unable to determine job; leaving the current BossMod preset selected.", LogPrefix))
        return nil
    end

    if TankJobIds[jobId] then
        return "AIV(T)"
    end

    if MeleeJobIds[jobId] then
        return "AIV(M)"
    end

    if HealerJobIds[jobId] then
        return "AIV(R)"
    end

    -- Casters and physical ranged jobs use the ranged preset.
    return "AIV(R)"
end

function AiON()
    local preset = GetAIVPreset()

    if preset then
        LogInfo(string.format("%s Selecting BossMod preset %s...", LogPrefix, preset))
        Execute(string.format("/vbm ar set %s", preset))
        Wait(0.5)
    end

end

function SetState(newState)
    State = newState
    StateStartedAt = os.time()
    QueueInitialized = false
    CombatStarted = false
    DeadStartedAt = nil
    EncounterEndedAt = nil
    LootBaseline = nil
    RouteSelected = false
    LogInfo(string.format("%s State changed -> %s", LogPrefix, GetStateName(newState)))
end

function StateTimedOut(seconds)
    return os.time() - StateStartedAt >= seconds
end

function FailRun(reason)
    LogInfo(string.format("%s %s; leaving the instance.", LogPrefix, reason))
    PathStop()
    SetState(CharacterState.LeaveRun)
end

function WaitUntil(condition, timeout)
    local deadline = os.time() + timeout

    while not condition() do
        if os.time() >= deadline then
            return false
        end
        Wait(0.2)
    end

    return true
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
    if not partner then
        return false
    end

    if partner.CurrentHp <= 0 then
        return false
    end

    if not partner.IsTargetable then
        return false
    end

    return true
end

function IsInArena()
    return Entity.GetEntityByName(BossName) ~= nil or Entity.GetEntityByName(ChestName) ~= nil
end

function IsOutsideInstance()
    return not IsInZone(Zones.MerchantTale.Id) and not IsBetweenAreas()
end

function GetPromptText()
    local addon = Addons.GetAddon("SelectYesno")
    local value = addon and addon.Exists and addon:GetAtkValue(0)
    local text = value and value.ValueString or ""

    if text == "" then
        text = GetNodeText("SelectYesno", 1, 2) or ""
    end

    return (string.gsub(text, "%s+", " "))
end

function IsPrompt(prefix)
    if not IsAddonReady("SelectYesno") then
        return false
    end

    return string.find(GetPromptText(), prefix, 1, true) ~= nil
end

function AcceptPrompt(prefix)
    if not IsPrompt(prefix) then
        return false
    end

    Execute("/callback SelectYesno true 0")
    Wait(1)
    return true
end

function IsPartnerInCombat()
    local partner = Entity.NearestOtherCharacter
    return partner ~= nil and partner.IsInCombat == true
end

--- Leaves through the duty menu, for when the direct leave request is refused.
function AbandonDuty()
    if AcceptPrompt(AbandonPrompt) then
        return
    end

    if not IsAddonReady("ContentsFinderMenu") then
        Execute("/dfinder")
        Wait(1)
    end

    if IsAddonReady("ContentsFinderMenu") then
        Execute("/callback ContentsFinderMenu true 0")
        Wait(1)
        AcceptPrompt(AbandonPrompt)
    end
end

function GoHome()
    IPC.Lifestream.ExecuteCommand("auto")
    Wait(1)

    if WaitUntil(function() return not LifestreamIsBusy() and IsPlayerAvailable() end, Timeouts.Home) then
        return true
    end

    LogInfo(string.format("%s Lifestream did not finish in time; retrying.", LogPrefix))
    Execute("/li stop")
    return false
end

----------------
--    Duty    --
----------------

function CharacterState.QueueForDuty()
    if IsInZone(Zones.MerchantTale.Id) then
        SetState(CharacterState.EnterVariant)
        return
    end

    if not PrimaryPlayer and IsAddonReady("ContentsFinderConfirm") then
        SetState(CharacterState.EnterVariant)
        return
    end

    if not IsPlayerAvailable() then
        return
    end

    if not QueueInitialized then
        if RepairThreshold > 0 then
            Repair(RepairThreshold)
        end

        if not GoHome() then
            return
        end

        QueueInitialized = true
        StateStartedAt = os.time()
    end

    if StateTimedOut(Timeouts.Queue) then
        LogInfo(string.format("%s Timed out waiting to queue; returning to the meeting point.", LogPrefix))
        SetState(CharacterState.QueueForDuty)
        return
    end

    if not PrimaryPlayer then
        if IsBoundByDuty() or IsBetweenAreas() then
            SetState(CharacterState.EnterVariant)
        end
        return
    end

    if not IsPartnerReady() then
        return
    end

    if not IsAddonReady("VVDFinder") then
        Execute("/hold CONTROL")
        Execute("/send L")
        Wait(1.5)
        Execute("/release CONTROL")
        Wait(1)
    end

    if IsAddonReady("VVDFinder") then
        Execute("/callback VVDFinder true 12")
        SetState(CharacterState.EnterVariant)
    end
end

function CharacterState.EnterVariant()
    if IsInZone(Zones.MerchantTale.Id) then
        LootFinished = false
        SetState(CharacterState.StartRoute)
        return
    end

    if WaitForAddon("ContentsFinderConfirm", 3) then
        Execute("/callback ContentsFinderConfirm Commence")
        Wait(2)
        return
    end

    if StateTimedOut(Timeouts.Enter) and IsOutsideInstance() then
        LogInfo(string.format("%s Timed out entering the instance; requeueing.", LogPrefix))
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

    if not IsPlayerAvailable() then
        return
    end

    -- The partner may already have taken the Aetherial Flow once the route is selected.
    if not RouteSelected and not IsPartnerReady() then
        return
    end

    if WaitForAddon("VVDVoteRoute", 3) then
        Execute("/callback VVDVoteRoute true 1 1")
        Wait(1)
        RouteSelected = true
        return
    elseif PrimaryPlayer and MoveToTarget("The Merchant's Tale: Abridged", 3) then
        Wait(0.3)
        Interact("The Merchant's Tale: Abridged")
        return
    end

    if not RouteSelected then
        return
    end

    if MoveToTarget("Aetherial Flow", 3) then
        Wait(0.3)
        Interact("Aetherial Flow")
        WaitUntil(IsInArena, Timeouts.Flow)
    end
end

function CharacterState.KillBoss()
    if IsDead() then
        DeadStartedAt = DeadStartedAt or os.time()
        EncounterEndedAt = nil

        if AcceptPrompt(RaisePrompt) then
            return
        end

        local deadFor = os.time() - DeadStartedAt
        if deadFor >= Timeouts.Release or (deadFor >= Timeouts.Raise and AcceptPrompt(ReturnPrompt)) then
            FailRun("Died without a raise")
        end
        return
    end

    DeadStartedAt = nil

    if IsInCombat() then
        CombatStarted = true
        EncounterEndedAt = nil

        if StateTimedOut(Timeouts.Fight) then
            FailRun("The fight timed out")
        end
        return
    end

    -- Only the chest proves a kill; the boss also disappears on a wipe.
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

    if IsPlayerAvailable() and IsPartnerReady() then
        MoveToTarget(BossName)
    end
end

function CharacterState.LootChest()
    LootBaseline = LootBaseline or GetItemCount(LootItemId)

    local function IsLooted()
        return GetItemCount(LootItemId) > LootBaseline
    end

    if IsPlayerAvailable() and not IsLooted() and MoveToTarget(ChestName, 3) then
        Wait(0.3)
        Interact(ChestName)
        WaitUntil(IsLooted, Timeouts.LootConfirm)
    end

    if IsLooted() then
        LootFinished = true
        RunsPlayed = RunsPlayed + 1
        LogInfo(string.format("%s Runs played: %s", LogPrefix, RunsPlayed))
        SetState(CharacterState.LeaveRun)
        return
    end

    if StateTimedOut(Timeouts.Loot) then
        LootFinished = true
        FailRun("Personal Spoils could not be confirmed")
    end
end

function CharacterState.LeaveRun()
    if IsOutsideInstance() then
        SetState(CharacterState.QueueForDuty)
        return
    end

    if not LootFinished and not IsDead() and not IsInCombat() and Entity.GetEntityByName(ChestName) then
        SetState(CharacterState.LootChest)
        return
    end

    if StateTimedOut(Timeouts.Leave) then
        LogInfo(string.format("%s Still unable to leave the instance; retrying.", LogPrefix))
        SetState(CharacterState.LeaveRun)
        return
    end

    if IsDead() and AcceptPrompt(ReturnPrompt) then
        return
    end

    if IsBetweenAreas() then
        return
    end

    if StateTimedOut(Timeouts.LeaveMenu) and not IsInCombat() then
        LogInfo(string.format("%s Still in the instance; leaving through the duty menu.", LogPrefix))
        AbandonDuty()
    else
        LeaveInstance()
    end

    Wait(2)
end

--=========================== EXECUTION ==========================--

InDutyStates = {
    [CharacterState.StartRoute] = true,
    [CharacterState.KillBoss]   = true,
    [CharacterState.LootChest]  = true,
}

RotationON()
AiON()
SetState(CharacterState.QueueForDuty)

while true do
    if InDutyStates[State] and IsOutsideInstance() then
        LogInfo(string.format("%s No longer in the instance; requeueing.", LogPrefix))
        SetState(CharacterState.QueueForDuty)
    end

    State()
    Wait(1)
end

--============================== END =============================--
