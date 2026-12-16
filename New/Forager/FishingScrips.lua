--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.8
description: Forager - Script for Fishing Gatherer Scrips
plugin_dependencies:
- AutoHook
- Lifestream
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  ScripColorToFarm:
    default: "Orange"
    description: Type of scrip to farm (Orange, Purple).
    is_choice: true
    choices:
      - "Orange"
      - "Purple"
  ItemToExchange:
    default: "Mount Token"
    description: Name of the item to purchase using scrips.
    is_choice: true
    choices:
      - "Mount Token"
      - "Hi-Cordial"
  Food:
    default: ""
    description: Optional food. Add <hq> after the name for high quality food.
  Potion:
    default: ""
    description: Optional potion. Add <hq> after the name for high quality potions.
  HubCity:
    default: "Limsa"
    description: Main city to use as a hub for turn-ins and purchases (Ul'dah, Limsa, Gridania, or Solution Nine).
    is_choice: true
    choices:
      - "Limsa"
      - "Gridania"
      - "Ul'dah"
      - "Solution Nine"
  MinInventoryFreeSlots:
    description: Turn in fish when free inventory slots fall to this number or lower.
    default: 5
    min: 0
    max: 140
  DoAutoRetainers:
    description: Automatically interact with retainers for ventures.
    default: true
  GrandCompanyTurnIn:
    description: Automatically turn in eligible items to your Grand Company for seals.
    default: false
  SelfRepair:
    description: Repair your own gear when possible. Otherwise visit the mender.
    default: true
  BuyDarkMatter:
    description: Buy Dark Matter when self-repair is enabled and supplies run out.
    default: true
  RepairThreshold:
    description: Repair at this durability percentage. Set to 0 to disable repairs.
    default: 20
    min: 0
    max: 100
  ExtractMateria:
    description: Automatically extract materia from fully spiritbonded gear.
    default: true
  MoveSpotsAfter:
    description: Number of minutes to fish one spot before moving to the next.
    default: 30
    min: 1
  ResetHardAmissAfter:
    description: Minutes in the fishing zone before a trip to the hub and back.
    default: 120
    min: 1

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ScripColorToFarm      = Config.Get("ScripColorToFarm")
ItemToExchange        = Config.Get("ItemToExchange")
Food                  = Config.Get("Food")
Potion                = Config.Get("Potion")
HubCity               = Config.Get("HubCity")
MinInventoryFreeSlots = Config.Get("MinInventoryFreeSlots")
DoAutoRetainers       = Config.Get("DoAutoRetainers")
GrandCompanyTurnIn    = Config.Get("GrandCompanyTurnIn")
SelfRepair            = Config.Get("SelfRepair")
BuyDarkMatter         = Config.Get("BuyDarkMatter")
RepairThreshold       = Config.Get("RepairThreshold")
ExtractMateria        = Config.Get("ExtractMateria")
MoveSpotsAfter        = Config.Get("MoveSpotsAfter")
ResetHardAmissAfter   = Config.Get("ResetHardAmissAfter")
LogPrefix             = "[Forager]"

----------------------------
--    State Management    --
----------------------------

SelectedFish      = nil
SelectedHubCity   = nil ---@type {aethernet: table, zoneId: number, zoneName: string, retainerBell: table, scripExchange: table}
ScripExchangeItem = nil ---@type {itemName: string, price: integer, categoryMenu: integer, subcategoryMenu: integer, listIndex: integer}
GathererScripId   = nil ---@type integer
PreviousPreset    = nil ---@type string?
PresetChanged     = false
HookStarted       = false
HookWasEnabled    = false
FishingStarted    = false
Moving            = false
SpotRetryNotified = false
ActiveShop        = nil
BellOpened        = false
FishAmiss         = false
ResetAt           = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
JobTimeout       = 10
MoveTimeout      = 120
PathStartTimeout = 5
StuckTimeout     = 10
ShopTimeout      = 20
UpdateTimeout    = 5
RetainerTimeout  = 300
FishingTimeout   = 30
StopTimeout      = 10
PollSeconds      = 0.3
ActionDelay      = 1
EnableDelay      = 10
FaceDelay        = 0.5
SpotRetryDelay   = 15

------------------
--    Scrips    --
------------------

OrangeGathererScripId = 41785
PurpleGathererScripId = 33914
ScripOvercapLimit     = 3800

-------------------
--    Fishing    --
-------------------

BellRange    = 5
BaitId       = 29717
DarkMatterId = 33916
AmissText    = "The fish sense something amiss. Perhaps it is time to try another location."

-----------------
--    Items    --
-----------------

ScripExchangeItems = {
    {
        itemName        = "Mount Token",
        categoryMenu    = 4,
        subcategoryMenu = 8,
        listIndex       = 6,
        price           = 1000
    },
    {
        itemName        = "Hi-Cordial",
        categoryMenu    = 4,
        subcategoryMenu = 1,
        listIndex       = 0,
        price           = 20
    }
}

--------------------
--    Merchant    --
--------------------

FishingBaitMerchant = {
    npcName   = "Merchant & Mender",
    x         = -398,
    y         = 3,
    z         = 80,
    zoneId    = 129,
    aetheryte = "Limsa Lominsa",
    aethernet = { name = "Arcanists' Guild", x = -336, y = 12, z = 56 }
}

Mender = {
    npcName   = "Alistair",
    x         = -246.87,
    y         = 16.19,
    z         = 49.83
}

DarkMatterVendor = {
    npcName   = "Unsynrael",
    x         = -257.71,
    y         = 16.19,
    z         = 50.11
}

------------------------
--    Collectables    --
------------------------

FishTable = {
    {
        fishName                    = "Zorgor Condor",
        fishId                      = 43761,
        baitName                    = "Versatile Lure",
        zoneId                      = 1190,
        zoneName                    = "Shaaloani",
        autoHookPreset              = "[SND] Zorgor Condor - Orange Scrips",
        fishingSpots                = {
            maxHeight   = 1024,
            waypoints   = {
                { x =  -4.47, y = -6.85, z =  747.47 },
                { x =  59.27, y = -2.00, z =  735.09 },
                { x = 135.71, y =  6.12, z =  715.00 },
                { x = 212.50, y = 12.20, z =  739.26 }
            },
            pointToFace = { x = 134.07, y = 6.07, z = 10000 }
        },
        scripColor                  = "Orange",
        collectiblesTurnInListIndex = 6
    },
    {
        fishName                    = "Fleeting Brand",
        fishId                      = 36473,
        baitName                    = "Versatile Lure",
        zoneId                      = 959,
        zoneName                    = "Mare Lamentorum",
        autoHookPreset              = "[SND] Fleeting Brand - Purple Scrips",
        fishingSpots                = {
            maxHeight   = 30,
            waypoints   = {
                { x = 10.05, y = 26.89, z = 448.99 },
                { x = 37.71, y = 22.36, z = 481.05 },
                { x = 58.87, y = 22.22, z = 487.95 },
                { x = 71.79, y = 22.39, z = 477.65 }
            },
            pointToFace = { x = 37.71, y = 22.36, z = 1000 }
        },
        scripColor                  = "Purple",
        collectiblesTurnInListIndex = 28
    }
}

-------------------
--    HubCity    --
-------------------

HubCities = {
    {
        zoneName      = "Limsa",
        zoneId        = 129,
        aethernet     = { aethernetZoneId = 129, aethernetName = "Hawkers' Alley", x = -213.61108, y = 16.739136, z = 51.80432 },
        retainerBell  = { x = -124.703, y = 18, z = 19.887, requiresAethernet = false },
        scripExchange = { x = -258.52585, y = 16.2, z = 40.65883, requiresAethernet = true }
    },
    {
        zoneName      = "Gridania",
        zoneId        = 132,
        aethernet     = { aethernetZoneId = 133, aethernetName = "Leatherworkers' Guild & Shaded Bower", x = 101, y = 9, z = -112 },
        retainerBell  = { x = 168.72, y = 15.5, z = -100.06, requiresAethernet = true },
        scripExchange = { x = 142.15, y = 13.74, z = -105.39, requiresAethernet = true }
    },
    {
        zoneName      = "Ul'dah",
        zoneId        = 130,
        aethernet     = { aethernetZoneId = 131, aethernetName = "Sapphire Avenue Exchange", x = 131.9447, y = 4.714966, z = -29.800903 },
        retainerBell  = { x = 148, y = 3, z = -45, requiresAethernet = true },
        scripExchange = { x = 148.39, y = 3.99, z = -18.4, requiresAethernet = true }
    },
    {
        zoneName      = "Solution Nine",
        zoneId        = 1186,
        aethernet     = { aethernetZoneId = 1186, aethernetName = "Nexus Arcade", x = -161, y = -1, z = 21 },
        retainerBell  = { x = -152.465, y = 0.66, z = -13.557, requiresAethernet = true },
        scripExchange = { x = -158.019, y = 0.922, z = -37.884, requiresAethernet = true }
    }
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

    if PresetChanged and PreviousPreset ~= nil then
        SetAutoHookPreset(PreviousPreset)
        PresetChanged = false
    end

    if FishingStarted then
        FishingStarted = false

        if IsGathering() or IsFishing() then
            ExecuteAction(CharacterAction.Actions.quitFishing)
        end
    end
end

function CloseShop()
    if not ActiveShop then
        return
    end

    if IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 1")
    elseif ActiveShop == "InclusionShop" and IsAddonReady("ShopExchangeItemDialog") then
        Execute("/callback ShopExchangeItemDialog true -1")
    elseif ActiveShop == "Materialize" and IsAddonReady("MaterializeDialog") then
        Execute("/callback MaterializeDialog true -1")
    end

    if IsAddonReady(ActiveShop) then
        Execute(string.format("/callback %s true -1", ActiveShop))
    elseif IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true -1")
    end

    ActiveShop = nil
end

function CloseBell()
    if BellOpened and ARIsBusy() == false and IsAddonReady("RetainerList") then
        Execute("/callback RetainerList true -1")
        BellOpened = false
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
    StopFishing()
    RestoreAutoHook()
    CloseShop()
    CloseBell()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function ReleaseAutoHook()
    if AutoHookIsEnabled() ~= true then
        return
    end

    HookWasEnabled = true
    SetAutoHookState(false)
    WaitUntil(function() return AutoHookIsEnabled() == false end, JobTimeout, PollSeconds)
end

function PrepareSettings()
    for _, fish in ipairs(FishTable) do
        if fish.scripColor == ScripColorToFarm then
            SelectedFish    = fish
            GathererScripId = ScripColorToFarm == "Orange" and OrangeGathererScripId or PurpleGathererScripId
            break
        end
    end

    for _, item in ipairs(ScripExchangeItems) do
        if item.itemName == ItemToExchange then
            ScripExchangeItem = item
            break
        end
    end

    for _, city in ipairs(HubCities) do
        if city.zoneName == HubCity then
            SelectedHubCity = city
            break
        end
    end

    if not SelectedFish or not ScripExchangeItem or not SelectedHubCity then
        Echo(string.format("Check the scrip colour, exchange item and hub city settings..!!"), LogPrefix)
        LogInfo(string.format("%s Check the scrip colour, exchange item and hub city settings..!!", LogPrefix))
        return false
    end

    if not MinInventoryFreeSlots or MinInventoryFreeSlots < 0 or MinInventoryFreeSlots > 140 or not RepairThreshold or RepairThreshold < 0 or RepairThreshold > 100 then
        Echo(string.format("Check the inventory and repair limits..!!"), LogPrefix)
        LogInfo(string.format("%s Check the inventory and repair limits..!!", LogPrefix))
        return false
    end

    if not MoveSpotsAfter or MoveSpotsAfter < 1 or not ResetHardAmissAfter or ResetHardAmissAfter < 1 then
        Echo(string.format("Set both fishing timers to at least one minute..!!"), LogPrefix)
        LogInfo(string.format("%s Set both fishing timers to at least one minute..!!", LogPrefix))
        return false
    end

    local missingAutoHook  = type(AutoHookIsEnabled) ~= "function" or type(AutoHookGetSelectedPreset) ~= "function" or type(AutoHookCountPresets) ~= "function"
    local missingRetainers = (DoAutoRetainers or GrandCompanyTurnIn) and type(ARIsBusy) ~= "function"
    if type(TravelWithRetry) ~= "function" or (DoAutoRetainers and type(InteractTarget) ~= "function") or missingAutoHook or missingRetainers then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if (DoAutoRetainers or GrandCompanyTurnIn) and not HasPlugin("AutoRetainer") then
        Echo(string.format("Enable AutoRetainer or disable ventures and Grand Company turn-ins..!!"), LogPrefix)
        LogInfo(string.format("%s Enable AutoRetainer or disable ventures and Grand Company turn-ins..!!", LogPrefix))
        return false
    end

    PreviousPreset = AutoHookGetSelectedPreset()

    local matches = PreviousPreset ~= nil and AutoHookCountPresets(SelectedFish.autoHookPreset)
    if not matches or matches == 0 then
        Echo(string.format("Could not read AutoHook settings or find preset %s..!!", SelectedFish.autoHookPreset), LogPrefix)
        LogInfo(string.format("%s Could not read AutoHook settings or find preset %s..!!", LogPrefix, SelectedFish.autoHookPreset))
        return false
    end

    return true
end

function CanStartFishing()
    if IsBoundByDuty() or DFGetQueueState() ~= "None" or IsDead() or IsInCombat() then
        Echo(string.format("Leave combat, the duty or the queue before fishing..!!"), LogPrefix)
        LogInfo(string.format("%s Leave combat, the duty or the queue before fishing..!!", LogPrefix))
        return false
    end

    if IsFishing() or IsGathering() or IsOccupiedSummoningBell() or IsAddonReady("RetainerList") or PathfindInProgress() or PathIsRunning() or LifestreamIsBusy() then
        Echo(string.format("Finish gathering, movement or retainer activity before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish gathering, movement or retainer activity before starting..!!", LogPrefix))
        return false
    end

    if AutoHookIsEnabled() ~= false then
        Echo(string.format("Check that AutoHook is available and switched off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that AutoHook is available and switched off..!!", LogPrefix))
        return false
    end

    if (DoAutoRetainers or GrandCompanyTurnIn) and ARIsBusy() ~= false then
        Echo(string.format("Wait for AutoRetainer to finish before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Wait for AutoRetainer to finish before starting..!!", LogPrefix))
        return false
    end

    return true
end

function EnsureFisher()
    if not WaitForPlayer(LoadTimeout) or IsBoundByDuty() or DFGetQueueState() ~= "None" or IsDead() or IsInCombat() or IsBetweenAreas() then
        Echo(string.format("Player unavailable for fishing..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable for fishing..!!", LogPrefix))
        return false
    end

    if not SwitchJob("Fisher", JobTimeout) then
        Echo(string.format("Could not switch to Fisher..!!"), LogPrefix)
        LogInfo(string.format("%s Could not switch to Fisher..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function TravelToHub(city, target)
    local shard = city.aethernet
    if not IsInZone(city.zoneId) and not (target.requiresAethernet and IsInZone(shard.aethernetZoneId)) then
        local name = GetAetheryteName(city.zoneId)
        if not name or name:match("^%s*$") then
            Echo(string.format("No aetheryte available for %s..!!", city.zoneName), LogPrefix)
            LogInfo(string.format("%s No aetheryte available for %s..!!", LogPrefix, city.zoneName))
            return false
        end

        if not TravelWithRetry(name, city.zoneId, LogPrefix) then
            return false
        end
    end

    if not target.requiresAethernet then
        return true
    end

    local function atShard()
        return IsInZone(shard.aethernetZoneId) and GetDistanceToPoint(shard.x, shard.y, shard.z) <= 100
    end

    return TravelWithRetry(shard.aethernetName, atShard, LogPrefix)
end

function ReportMovementFailure(reason, retrySpot)
    if not retrySpot then
        Echo(string.format("%s..!!", reason), LogPrefix)
        LogInfo(string.format("%s %s..!!", LogPrefix, reason))
    elseif not SpotRetryNotified then
        SpotRetryNotified = true
        Echo(string.format("%s. Retrying in %d seconds..!!", reason, SpotRetryDelay), LogPrefix)
        LogInfo(string.format("%s %s. Retrying in %d seconds..!!", LogPrefix, reason, SpotRetryDelay))
    else
        LogDebug(string.format("%s %s. Retrying in %d seconds..!!", LogPrefix, reason, SpotRetryDelay))
    end
end

function WalkTo(point, range, fly, retrySpot)
    if not WaitForPlayer(LoadTimeout) or PathfindInProgress() or PathIsRunning() or IsBetweenAreas() or LifestreamIsBusy() then
        ReportMovementFailure("Player or navigation unavailable before moving", retrySpot)
        return false
    end

    if GetDistanceToPoint(point.x, point.y, point.z) <= range then
        return true
    end

    local deadline = os.time() + MoveTimeout
    local started  = os.time()
    local checkAt  = started + StuckTimeout
    local previous = Player and Player.Entity and Player.Entity.Position
    local retried  = false

    Moving = true
    PathfindAndMoveTo(point.x, point.y, point.z, fly)

    while os.time() < deadline do
        Wait(PollSeconds)

        local landing = fly and (PathfindInProgress() or PathIsRunning())
        if not landing and GetDistanceToPoint(point.x, point.y, point.z) <= range then
            StopMoving()
            return true
        end

        if not PathfindInProgress() and not PathIsRunning() and os.time() >= started + PathStartTimeout then
            break
        end

        if os.time() >= checkAt then
            if previous and GetDistanceToPoint(previous.X, previous.Y, previous.Z) < 2 then
                if not fly or retried or PathfindInProgress() then
                    break
                end

                StopMoving()

                if GetDistanceToPoint(point.x, point.y, point.z) <= 10 then
                    return true
                end

                retried = true
                local angle = math.random() * 2 * math.pi
                local shift = math.random(5, 20)
                Moving = true
                PathfindAndMoveTo(previous.X + shift * math.cos(angle), previous.Y + 3, previous.Z + shift * math.sin(angle), true)
                Wait(ActionDelay)
                StopMoving()
                started = os.time()
                Moving  = true
                PathfindAndMoveTo(point.x, point.y, point.z, true)
            end

            previous = Player and Player.Entity and Player.Entity.Position
            checkAt  = os.time() + StuckTimeout
        end
    end

    StopMoving()
    ReportMovementFailure(string.format("Could not reach the destination in %s", tostring(GetZoneID())), retrySpot)
    return false
end

function VisitHub(target)
    if not TravelToHub(SelectedHubCity, target) then
        return false
    end

    return WalkTo(target, 2)
end

----------------
--    Shop    --
----------------

function OpenShop(name, addon, action)
    if not WaitForPlayer(LoadTimeout) or IsAddonReady(addon) or IsAddonReady("SelectIconString") or IsAddonReady("MaterializeDialog") or IsAddonReady("SelectYesno") or IsAddonReady("ShopExchangeItemDialog") then
        Echo(string.format("Close any open windows before visiting %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Close any open windows before visiting %s..!!", LogPrefix, name))
        return false
    end

    local deadline = os.time() + ShopTimeout
    ActiveShop     = addon

    while not IsAddonReady(addon) do
        if os.time() >= deadline then
            Echo(string.format("Timed out opening %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Timed out opening %s..!!", LogPrefix, name))
            return false
        end

        if IsAddonReady("SelectIconString") then
            Execute("/callback SelectIconString true 0")
        elseif action then
            ExecuteGeneralAction(action)
        else
            Interact(name, 3)
        end

        Wait(PollSeconds)
    end

    return true
end

function BuySupplies(vendor, itemId, command)
    if not OpenShop(vendor.npcName, "Shop") then
        return false
    end

    local deadline  = os.time() + ShopTimeout
    local confirmed = false
    Execute(command)

    repeat
        Wait(PollSeconds)

        if not confirmed and IsAddonReady("SelectYesno") then
            Execute("/callback SelectYesno true 0")
            confirmed = true
        end

        if GetItemCount(itemId) > 0 then
            CloseShop()
            return true
        end
    until os.time() >= deadline

    Echo(string.format("Purchase from %s did not add supplies to inventory..!!", vendor.npcName), LogPrefix)
    LogInfo(string.format("%s Purchase from %s did not add supplies to inventory..!!", LogPrefix, vendor.npcName))
    return false
end

function BuyFishingBait()
    local vendor = FishingBaitMerchant
    local shard  = vendor.aethernet
    local function nearMerchant()
        return IsInZone(vendor.zoneId) and GetDistanceToPoint(vendor.x, vendor.y, vendor.z) <= DistanceBetween(shard.x, shard.y, shard.z, vendor.x, vendor.y, vendor.z) + 20
    end

    if not IsInZone(vendor.zoneId) and not TravelWithRetry(vendor.aetheryte, vendor.zoneId, LogPrefix) then
        return false
    end

    if not TravelWithRetry(shard.name, nearMerchant, LogPrefix) or not WalkTo(vendor, 4) then
        return false
    end

    return BuySupplies(vendor, BaitId, "/callback Shop true 0 3 99 0")
end

------------------
--    Repair    --
------------------

function RepairGear()
    local selfRepair = SelfRepair
    if selfRepair and GetItemCount(DarkMatterId) == 0 then
        if BuyDarkMatter and GetInventoryFreeSlotCount() > 0 then
            if not TravelToHub(HubCities[1], HubCities[1].scripExchange) or not WalkTo(DarkMatterVendor, 4) then
                return false
            end

            if not BuySupplies(DarkMatterVendor, DarkMatterId, "/callback Shop true 0 40 99") then
                return false
            end
        else
            selfRepair = false
        end
    end

    if selfRepair then
        if not OpenShop("Self Repair", "Repair", CharacterAction.GeneralActions.repair) then
            return false
        end
    else
        if not TravelToHub(HubCities[1], HubCities[1].scripExchange) or not WalkTo(Mender, 4) then
            return false
        end

        if not OpenShop(Mender.npcName, "Repair") then
            return false
        end
    end

    local deadline  = os.time() + ShopTimeout
    local confirmed = false
    Execute("/callback Repair true 0")

    repeat
        Wait(PollSeconds)

        if not confirmed and IsAddonReady("SelectYesno") then
            Execute("/callback SelectYesno true 0")
            confirmed = true
        end

        if not NeedsRepair(RepairThreshold) then
            CloseShop()
            return true
        end
    until os.time() >= deadline

    Echo(string.format("Could not confirm gear repairs..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm gear repairs..!!", LogPrefix))
    return false
end

-------------------
--    Materia    --
-------------------

function ExtractBondedMateria()
    if not OpenShop("Materia Extraction", "Materialize", CharacterAction.GeneralActions.materiaExtraction) then
        return false
    end

    local before    = CanExtractMateria()
    local deadline  = os.time() + ShopTimeout
    local confirmed = false
    Execute("/callback Materialize true 2")

    repeat
        Wait(PollSeconds)

        if not confirmed and IsAddonReady("MaterializeDialog") then
            Execute("/callback MaterializeDialog true 0")
            confirmed = true
        end

        if CanExtractMateria() < before then
            CloseShop()
            return true
        end
    until os.time() >= deadline

    Echo(string.format("Could not confirm materia extraction..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm materia extraction..!!", LogPrefix))
    return false
end

------------------
--    TurnIn    --
------------------

function CollectableAppraiser()
    if not OpenShop("Collectable Appraiser", "CollectablesShop") then
        return false
    end

    local count = GetItemCount(SelectedFish.fishId)
    while count > 0 and GetItemCount(GathererScripId) < ScripOvercapLimit do
        local balance = GetItemCount(GathererScripId)
        Execute(string.format("/callback CollectablesShop true 12 %d", SelectedFish.collectiblesTurnInListIndex))
        Wait(PollSeconds)
        Execute("/callback CollectablesShop true 15 0")

        local deadline = os.time() + UpdateTimeout
        local remaining
        repeat
            Wait(PollSeconds)
            remaining = GetItemCount(SelectedFish.fishId)
        until (remaining < count and GetItemCount(GathererScripId) > balance) or IsAddonReady("SelectYesno") or os.time() >= deadline

        if remaining >= count then
            if IsAddonReady("SelectYesno") and GetItemCount(GathererScripId) >= ScripExchangeItem.price then
                break
            end

            Echo(string.format("Turn-in did not consume %s..!!", SelectedFish.fishName), LogPrefix)
            LogInfo(string.format("%s Turn-in did not consume %s..!!", LogPrefix, SelectedFish.fishName))
            return false
        end

        count = remaining
    end

    CloseShop()
    return true
end

--------------------------
--    Scrip Exchange    --
--------------------------

function ScripExchange()
    if not OpenShop("Scrip Exchange", "InclusionShop") then
        return false
    end

    local item = ScripExchangeItem
    Execute(string.format("/callback InclusionShop true 12 %d", item.categoryMenu))
    Wait(ActionDelay)
    Execute(string.format("/callback InclusionShop true 13 %d", item.subcategoryMenu))
    Wait(ActionDelay)

    local balance = GetItemCount(GathererScripId)
    while balance >= item.price do
        local quantity = math.min(99, balance // item.price)
        Execute(string.format("/callback InclusionShop true 14 %d %d", item.listIndex, quantity))
        local deadline  = os.time() + ShopTimeout
        local confirmed = false
        local current
        repeat
            Wait(PollSeconds)

            if not confirmed and IsAddonReady("ShopExchangeItemDialog") then
                Execute("/callback ShopExchangeItemDialog true 0")
                confirmed = true
            end

            current = GetItemCount(GathererScripId)
        until current < balance or os.time() >= deadline

        if current >= balance then
            Echo(string.format("Could not confirm purchase of %s. Check the scrip colour and inventory space..!!", item.itemName), LogPrefix)
            LogInfo(string.format("%s Could not confirm purchase of %s. Check the scrip colour and inventory space..!!", LogPrefix, item.itemName))
            return false
        end

        balance = current
    end

    CloseShop()
    return true
end

function RunShops()
    if not VisitHub(SelectedHubCity.scripExchange) then
        return false
    end

    repeat
        local before = GetItemCount(SelectedFish.fishId)
        if before > 0 and GetItemCount(GathererScripId) < ScripOvercapLimit and not CollectableAppraiser() then
            return false
        end

        if GetItemCount(GathererScripId) >= ScripExchangeItem.price then
            if not ScripExchange() then
                return false
            end
        elseif before > 0 and GetItemCount(SelectedFish.fishId) >= before then
            Echo(string.format("No fish were turned in and no purchase is available..!!"), LogPrefix)
            LogInfo(string.format("%s No fish were turned in and no purchase is available..!!", LogPrefix))
            return false
        end
    until GetItemCount(SelectedFish.fishId) == 0

    return true
end

---------------------
--    Retainers    --
---------------------

function ProcessRetainers()
    if not VisitHub(SelectedHubCity.retainerBell) then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or ARIsBusy() ~= false or IsOccupiedSummoningBell() or IsAddonReady("RetainerList") then
        Echo(string.format("The summoning bell is unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s The summoning bell is unavailable..!!", LogPrefix))
        return false
    end

    BellOpened = true

    if not Interact("Summoning Bell") then
        BellOpened = false
        Echo(string.format("Could not interact with the summoning bell..!!"), LogPrefix)
        LogInfo(string.format("%s Could not interact with the summoning bell..!!", LogPrefix))
        return false
    end

    local bell     = Entity.Target
    local id       = bell and bell.EntityId
    local position = bell and bell.Position
    local deadline = os.time() + RetainerTimeout
    local retryAt  = os.time() + ActionDelay
    local enableAt = os.time()
    local started  = false
    repeat
        Wait(PollSeconds)
        local busy  = ARIsBusy()
        local ready = ARRetainersWaitingToBeProcessed()
        if busy == nil or ready == nil then
            Echo(string.format("AutoRetainer status unavailable..!!"), LogPrefix)
            LogInfo(string.format("%s AutoRetainer status unavailable..!!", LogPrefix))
            return false
        end

        if busy then
            started = true
        elseif not ready or GetInventoryFreeSlotCount() <= 1 then
            CloseBell()

            if not IsOccupiedSummoningBell() and not IsAddonReady("RetainerList") and IsPlayerAvailable() then
                BellOpened = false
                return true
            end
        elseif IsAddonReady("RetainerList") and os.time() >= enableAt then
            started  = true
            enableAt = os.time() + EnableDelay
            Execute("/ays e")
        elseif not started and position and os.time() >= retryAt and os.time() < deadline and not IsOccupiedSummoningBell() and IsPlayerAvailable() and not IsAddonReady("SelectYesno") then
            InteractTarget("Summoning Bell", id, BellRange, position)
            retryAt = os.time() + ActionDelay
        end
    until os.time() >= deadline

    Echo(string.format("AutoRetainer did not finish at the summoning bell..!!"), LogPrefix)
    LogInfo(string.format("%s AutoRetainer did not finish at the summoning bell..!!", LogPrefix))
    return false
end

function DeliverGear()
    if ARIsBusy() ~= false then
        Echo(string.format("AutoRetainer is unavailable or already busy..!!"), LogPrefix)
        LogInfo(string.format("%s AutoRetainer is unavailable or already busy..!!", LogPrefix))
        return false
    end

    local before   = GetInventoryFreeSlotCount()
    local deadline = os.time() + RetainerTimeout
    Execute("/ays deliver")

    repeat
        Wait(ActionDelay)

        if ARIsBusy() == false and IsPlayerAvailable() and GetInventoryFreeSlotCount() > before then
            return true
        end
    until os.time() >= deadline

    Echo(string.format("Grand Company delivery did not free inventory space..!!"), LogPrefix)
    LogInfo(string.format("%s Grand Company delivery did not free inventory space..!!", LogPrefix))
    return false
end

-------------------
--    Fishing    --
-------------------

function OnChatMessage()
    local text = TriggerData and TriggerData.message
    if FishingStarted and text and text:find(AmissText, 1, true) then
        FishAmiss = true
    end
end

function SelectFishingSpot()
    local spots     = SelectedFish.fishingSpots
    local waypoints = spots.waypoints
    local lengths   = {}
    local total     = 0

    for index = 1, #waypoints - 1 do
        local first = waypoints[index]
        local last  = waypoints[index + 1]
        lengths[index] = DistanceBetween(first.x, first.y, first.z, last.x, last.y, last.z)
        total = total + lengths[index]
    end

    local remaining = math.random() * total

    for index, length in ipairs(lengths) do
        if length > 0 and remaining <= length then
            local first = waypoints[index]
            local last  = waypoints[index + 1]
            local ratio = remaining / length
            local x     = first.x + ratio * (last.x - first.x)
            local y     = first.y + ratio * (last.y - first.y)
            local z     = first.z + ratio * (last.z - first.z)
            local point = QueryMeshPointOnFloor(x, spots.maxHeight, z, false, 50)
            if point and (point.X - x)^2 + (point.Z - z)^2 <= 9 then
                y = point.Y
            end

            return { x = x, y = y, z = z }
        end

        remaining = remaining - length
    end

    return waypoints[#waypoints]
end

function MoveToFishingSpot()
    if not IsInZone(SelectedFish.zoneId) then
        local name = GetAetheryteName(SelectedFish.zoneId)
        if not name or name:match("^%s*$") then
            Echo(string.format("No aetheryte available for %s..!!", SelectedFish.zoneName), LogPrefix)
            LogInfo(string.format("%s No aetheryte available for %s..!!", LogPrefix, SelectedFish.zoneName))
            return false
        end

        if not TravelWithRetry(name, SelectedFish.zoneId, LogPrefix) then
            return false
        end

        ResetAt = nil
    end

    if not ResetAt then
        ResetAt = os.time() + ResetHardAmissAfter * 60
    end

    local deadline = os.time() + LoadTimeout
    while not IPC.vnavmesh.IsReady() do
        if os.time() >= deadline then
            Echo(string.format("Timed out waiting for vnavmesh..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for vnavmesh..!!", LogPrefix))
            return false
        end

        Wait(PollSeconds)
    end

    local spot = SelectFishingSpot()
    if GetDistanceToPoint(spot.x, spot.y, spot.z) > 10 then
        if not IsMounted() then
            Mount()
        end

        if not IsMounted() then
            ReportMovementFailure("Could not mount for the fishing spot", true)
            return true, false
        end

        if not WalkTo(spot, 3, true, true) then
            return true, false
        end
    end

    deadline = os.time() + StopTimeout

    while IsMounted() do
        if os.time() >= deadline then
            ReportMovementFailure("Could not dismount at the fishing spot", true)
            return true, false
        end

        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end

    if not WaitForPlayer(LoadTimeout) or PathIsRunning() or PathfindInProgress() or not IsInZone(SelectedFish.zoneId) then
        Echo(string.format("Player or navigation unavailable at the fishing spot..!!"), LogPrefix)
        LogInfo(string.format("%s Player or navigation unavailable at the fishing spot..!!", LogPrefix))
        return false
    end

    return true, true
end

function CastTowardWater()
    if not PathfindInProgress() and not PathIsRunning() then
        local point = SelectedFish.fishingSpots.pointToFace
        Moving = true
        PathMoveTo({ point.x, point.y, point.z })
        Wait(FaceDelay)
        return
    end

    ExecuteAction(CharacterAction.Actions.castFishing)
    Wait(FaceDelay)
end

function UseConsumable(name, status)
    if name and name:match("%S") and not HasStatusId(status) then
        Execute(string.format("/item %s", name))
        Wait(ActionDelay)
    end
end

function FishAtSpot()
    local success, arrived = MoveToFishingSpot()
    if not success then
        return false
    end

    if not arrived then
        Wait(SpotRetryDelay)
        return true
    end

    if not EnsureFisher() then
        return false
    end

    UseConsumable(Food, 48)
    UseConsumable(Potion, 49)

    if not CanStartFishing() then
        return false
    end

    if PreviousPreset ~= SelectedFish.autoHookPreset then
        PresetChanged = true
        SetAutoHookPreset(SelectedFish.autoHookPreset)
    end

    HookStarted    = true
    FishingStarted = true
    FishAmiss      = false
    SetAutoHookState(true)
    Wait(ActionDelay)

    if AutoHookIsEnabled() ~= true then
        Echo(string.format("Could not enable AutoHook..!!"), LogPrefix)
        LogInfo(string.format("%s Could not enable AutoHook..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Fishing for %s..!!", LogPrefix, SelectedFish.fishName))
    local moveAt   = os.time() + MoveSpotsAfter * 60
    local deadline = os.time() + FishingTimeout
    local checkAt  = os.time() + StuckTimeout
    local previous = Player.Entity.Position
    while not FishAmiss and os.time() < moveAt and os.time() < ResetAt do
        if GetInventoryFreeSlotCount() <= MinInventoryFreeSlots or GetItemCount(BaitId) == 0 then
            break
        end

        if IsFishing() or IsGathering() then
            StopMoving()
            deadline = os.time() + FishingTimeout
            checkAt  = os.time() + StuckTimeout
            previous = Player.Entity.Position
            Wait(ActionDelay)
        elseif os.time() >= deadline then
            Echo(string.format("Could not start fishing. Check the bait and AutoHook preset..!!"), LogPrefix)
            LogInfo(string.format("%s Could not start fishing. Check the bait and AutoHook preset..!!", LogPrefix))
            return false
        elseif os.time() >= checkAt then
            if GetDistanceToPoint(previous.X, previous.Y, previous.Z) < 2 then
                LogInfo(string.format("%s Could not cast here. Trying another spot..!!", LogPrefix))
                break
            end

            checkAt  = os.time() + StuckTimeout
            previous = Player.Entity.Position
        else
            CastTowardWater()
        end
    end

    StopMoving()
    StopFishing()
    deadline = os.time() + FishingTimeout

    while IsGathering() or IsFishing() do
        if os.time() >= deadline then
            Echo(string.format("Could not stop fishing..!!"), LogPrefix)
            LogInfo(string.format("%s Could not stop fishing..!!", LogPrefix))
            return false
        end

        ExecuteAction(CharacterAction.Actions.quitFishing)
        Wait(ActionDelay)
    end

    return true
end

----------------
--    Main    --
----------------

function RunCycle()
    if not EnsureFisher() then
        return false
    end

    local free = GetInventoryFreeSlotCount()
    if free <= MinInventoryFreeSlots then
        if GetItemCount(SelectedFish.fishId) > 0 then
            return RunShops()
        end

        if GrandCompanyTurnIn then
            return DeliverGear()
        end

        Echo(string.format("Inventory is low and there are no %s to turn in. Free some space before restarting..!!", SelectedFish.fishName), LogPrefix)
        LogInfo(string.format("%s Inventory is low and there are no %s to turn in. Free some space before restarting..!!", LogPrefix, SelectedFish.fishName))
        return false
    end

    if RepairThreshold > 0 and NeedsRepair(RepairThreshold) then
        return RepairGear()
    end

    if ExtractMateria and CanExtractMateria() > 0 and free > 1 then
        return ExtractBondedMateria()
    end

    if DoAutoRetainers and free > 1 then
        local ready = ARRetainersWaitingToBeProcessed()
        if ready == nil then
            Echo(string.format("Could not check retainer ventures..!!"), LogPrefix)
            LogInfo(string.format("%s Could not check retainer ventures..!!", LogPrefix))
            return false
        end

        if ready then
            return ProcessRetainers()
        end
    end

    if ResetAt and os.time() >= ResetAt then
        ResetAt = nil

        if GetItemCount(SelectedFish.fishId) > 0 then
            return RunShops()
        end

        return TravelToHub(SelectedHubCity, SelectedHubCity.scripExchange)
    end

    if GetItemCount(BaitId) == 0 then
        return BuyFishingBait()
    end

    return FishAtSpot()
end

function RunFishingScrips()
    if not PrepareSettings() then
        return false
    end

    ReleaseAutoHook()

    if not CanStartFishing() then
        return false
    end

    while true do
        if not RunCycle() then
            return false
        end

        Wait(PollSeconds)
    end
end

--=========================== EXECUTION ==========================--

RunFishingScrips()

--============================== END =============================--
