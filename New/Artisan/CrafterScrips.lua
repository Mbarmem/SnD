--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.1
description: Artisan - Script for Crafting & Turning In
plugin_dependencies:
- Artisan
- AutoRetainer
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  CrafterClass:
    description: Select the crafting class to use for turn-ins and crafting tasks.
    default: "Carpenter"
    is_choice: true
    choices:
      - "Carpenter"
      - "Blacksmith"
      - "Armorer"
      - "Goldsmith"
      - "Leatherworker"
      - "Weaver"
      - "Alchemist"
      - "Culinarian"
  DoScrips:
    description: Turn in collectables before shopping. When disabled, exchange existing scrips only after crafting.
    default: true
  ScripColor:
    description: Type of scrip to use for crafting / purchases.
    default: "Orange"
    is_choice: true
    choices:
      - "Orange"
      - "Purple"
  MinScripExchange:
    description: Minimum number of scrips required before making an exchange.
    default: 2500
    min: 0
    max: 4000
  ScripOvercapLimit:
    description: Scrip amount at which to trigger spending to avoid overcapping.
    default: 3900
    min: 0
    max: 4000
  ItemToBuy:
    description: Name of the item to purchase using scrips.
    default: "Mason's Abrasive"
    is_choice: true
    choices:
      - "Mason's Abrasive"
      - "Condensed Solution"
      - "Craftsman's Competence Materia XII"
      - "Craftsman's Cunning Materia XII"
      - "Craftsman's Command Materia XII"
      - "Craftsman's Competence Materia XI"
      - "Craftsman's Cunning Materia XI"
      - "Craftsman's Command Materia XI"
      - "Craftsman's Cunning Materia IX"
      - "Craftsman's Cunning Materia VII"
      - "Craftsman's Cunning Materia V"
  HubCity:
    description: Main city to use as a hub for turn-ins and purchases.
    default: "Limsa"
    is_choice: true
    choices:
      - "Limsa"
      - "Gridania"
      - "Ul'dah"
      - "Solution Nine"
  MinItemsForTurnIns:
    description: Minimum number of collectible items required before performing turn-ins.
    default: 1
    min: 1
    max: 140
  MinInventoryFreeSlots:
    description: Inventory slots to leave free while crafting.
    default: 5
    min: 0
    max: 140
  RepairThreshold:
    description: Durability percentage at which tools should be repaired.
    default: 20
    min: 0
    max: 100
  DoAutoRetainers:
    description: Automatically interact with retainers for ventures.
    default: true
  ExtractMateria:
    description: Automatically extract materia from fully spiritbonded gear.
    default: true
  Loop:
    description: Next cycle to run, starting at 1.
    default: 1
    min: 1
    max: 99
  HowManyLoops:
    description: Last cycle to run, inclusive (99 for unlimited).
    default: 99
    min: 1
    max: 99

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

CrafterClass          = Config.Get("CrafterClass")
ItemToBuy             = Config.Get("ItemToBuy")
HubCity               = Config.Get("HubCity")
MinItemsForTurnIns    = Config.Get("MinItemsForTurnIns")
MinInventoryFreeSlots = Config.Get("MinInventoryFreeSlots")
RepairThreshold       = Config.Get("RepairThreshold")
DoAutoRetainers       = Config.Get("DoAutoRetainers")
ExtractMateria        = Config.Get("ExtractMateria")
LogPrefix             = "[CrafterScrips]"

----------------------------
--    State Management    --
----------------------------

SelectedRecipe    = nil
SelectedItemToBuy = nil
SelectedHubCity   = nil
CraftRequested    = false
ActiveShop        = nil

----------------
--    Loop    --
----------------

Loop         = Config.Get("Loop")
HowManyLoops = Config.Get("HowManyLoops")

------------------
--    Scrips    --
------------------

DoScrips          = Config.Get("DoScrips")
ScripColor        = Config.Get("ScripColor")
MinScripExchange  = Config.Get("MinScripExchange")
ScripOvercapLimit = Config.Get("ScripOvercapLimit")

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 60
CraftTimeout     = 180
CraftIdleTimeout = 20
ShopTimeout      = 20
UpdateTimeout    = 5
PollSeconds      = 0.3

-----------------
--    Items    --
-----------------

ScripExchangeItems = {
    {
        itemName        = "Mason's Abrasive",
        categoryMenu    = 1,
        subcategoryMenu = 10,
        listIndex       = 0,
        price           = 500
    },
    {
        itemName        = "Condensed Solution",
        categoryMenu    = 1,
        subcategoryMenu = 11,
        listIndex       = 10,
        price           = 125
    },
    {
        itemName        = "Craftsman's Competence Materia XII",
        categoryMenu    = 2,
        subcategoryMenu = 2,
        listIndex       = 0,
        price           = 500
    },
    {
        itemName        = "Craftsman's Cunning Materia XII",
        categoryMenu    = 2,
        subcategoryMenu = 2,
        listIndex       = 1,
        price           = 500
    },
    {
        itemName        = "Craftsman's Command Materia XII",
        categoryMenu    = 2,
        subcategoryMenu = 2,
        listIndex       = 2,
        price           = 500
    },
    {
        itemName        = "Craftsman's Competence Materia XI",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 0,
        price           = 250
    },
    {
        itemName        = "Craftsman's Cunning Materia XI",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 1,
        price           = 250
    },
    {
        itemName        = "Craftsman's Command Materia XI",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 2,
        price           = 250
    },
    {
        itemName        = "Craftsman's Cunning Materia IX",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 7,
        price           = 200
    },
    {
        itemName        = "Craftsman's Cunning Materia VII",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 13,
        price           = 200
    },
    {
        itemName        = "Craftsman's Cunning Materia V",
        categoryMenu    = 2,
        subcategoryMenu = 1,
        listIndex       = 19,
        price           = 200
    }
}

------------------------
--    Collectables    --
------------------------

OrangeScrips = {
    {
        className      = "Carpenter",
        classId        = 8,
        itemName       = "Rarefied Claro Walnut Fishing Rod",
        itemId         = 44190,
        recipeId       = 35787,
        turninRow      = 0,
        turninIndex    = 0,
        turninType     = 15
    },
    {
        className      = "Blacksmith",
        classId        = 9,
        itemName       = "Rarefied Ra'Kaznar Round Knife",
        itemId         = 44196,
        recipeId       = 35793,
        turninRow      = 0,
        turninIndex    = 1,
        turninType     = 15
    },
    {
        className      = "Armorer",
        classId        = 10,
        itemName       = "Rarefied Ra'Kaznar Ring",
        itemId         = 44202,
        recipeId       = 35799,
        turninRow      = 0,
        turninIndex    = 2,
        turninType     = 15
    },
    {
        className      = "Goldsmith",
        classId        = 11,
        itemName       = "Rarefied Black Star Earrings",
        itemId         = 44208,
        recipeId       = 35805,
        turninRow      = 0,
        turninIndex    = 3,
        turninType     = 15
    },
    {
        className      = "Leatherworker",
        classId        = 12,
        itemName       = "Rarefied Gargantuaskin Hat",
        itemId         = 44214,
        recipeId       = 35811,
        turninRow      = 0,
        turninIndex    = 4,
        turninType     = 15
    },
    {
        className      = "Weaver",
        classId        = 13,
        itemName       = "Rarefied Thunderyards Silk Culottes",
        itemId         = 44220,
        recipeId       = 35817,
        turninRow      = 0,
        turninIndex    = 5,
        turninType     = 15
    },
    {
        className      = "Alchemist",
        classId        = 14,
        itemName       = "Rarefied Claro Walnut Flat Brush",
        itemId         = 44226,
        recipeId       = 35823,
        turninRow      = 0,
        turninIndex    = 6,
        turninType     = 15
    },
    {
        className      = "Culinarian",
        classId        = 15,
        itemName       = "Rarefied Tacos de Carne Asada",
        itemId         = 44232,
        recipeId       = 35829,
        turninRow      = 0,
        turninIndex    = 7,
        turninType     = 15
    }
}

PurpleScrips = {
    {
        className      = "Carpenter",
        classId        = 8,
        itemName       = "Rarefied Claro Walnut Grinding Wheel",
        itemId         = 44189,
        recipeId       = 35786,
        turninRow      = 1,
        turninIndex    = 0,
        turninType     = 16
    },
    {
        className      = "Blacksmith",
        classId        = 9,
        itemName       = "Rarefied Ra'Kaznar War Scythe",
        itemId         = 44195,
        recipeId       = 35792,
        turninRow      = 1,
        turninIndex    = 1,
        turninType     = 16
    },
    {
        className      = "Armorer",
        classId        = 10,
        itemName       = "Rarefied Ra'Kaznar Greaves",
        itemId         = 44201,
        recipeId       = 35798,
        turninRow      = 1,
        turninIndex    = 2,
        turninType     = 16
    },
    {
        className      = "Goldsmith",
        classId        = 11,
        itemName       = "Rarefied Ra'Kaznar Orrery",
        itemId         = 44207,
        recipeId       = 35804,
        turninRow      = 1,
        turninIndex    = 3,
        turninType     = 16
    },
    {
        className      = "Leatherworker",
        classId        = 12,
        itemName       = "Rarefied Gargantuaskin Trousers",
        itemId         = 44213,
        recipeId       = 35810,
        turninRow      = 1,
        turninIndex    = 4,
        turninType     = 16
    },
    {
        className      = "Weaver",
        classId        = 13,
        itemName       = "Rarefied Thunderyards Silk Gloves",
        itemId         = 44219,
        recipeId       = 35816,
        turninRow      = 1,
        turninIndex    = 5,
        turninType     = 16
    },
    {
        className      = "Alchemist",
        classId        = 14,
        itemName       = "Rarefied Gemdraught of Vitality",
        itemId         = 44225,
        recipeId       = 35822,
        turninRow      = 1,
        turninIndex    = 6,
        turninType     = 16
    },
    {
        className      = "Culinarian",
        classId        = 15,
        itemName       = "Rarefied Sykon Bavarois",
        itemId         = 36626,
        recipeId       = 34908,
        turninRow      = 6,
        turninIndex    = 7,
        turninType     = 16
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
        retainerBell  = { x = 146.760, y = 4, z = -42.992, requiresAethernet = true },
        scripExchange = { x = 147.73, y = 4, z = -18.19, requiresAethernet = true }
    },
    {
        zoneName      = "Solution Nine",
        zoneId        = 1186,
        aethernet     = { aethernetZoneId = 1186, aethernetName = "Nexus Arcade", x = -161, y = -1, z = 21 },
        retainerBell  = { x = -152.465, y = 0.660, z = -13.557, requiresAethernet = true },
        scripExchange = { x = -158.019, y = 0.922, z = -37.884, requiresAethernet = true }
    }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Prepare    --
-------------------

function PrepareSettings()
    if Loop < 1 or Loop > HowManyLoops or HowManyLoops > 99 then
        local message = "Check Loop and HowManyLoops in the script settings..!!"
        return false, message
    end

    local recipes = { Orange = OrangeScrips, Purple = PurpleScrips }
    for _, recipe in ipairs(recipes[ScripColor] or {}) do
        if recipe.className == CrafterClass then
            SelectedRecipe = recipe
            break
        end
    end

    if not SelectedRecipe then
        local message = "Check CrafterClass and ScripColor in the script settings..!!"
        return false, message
    end

    for _, item in ipairs(ScripExchangeItems) do
        if item.itemName == ItemToBuy then
            SelectedItemToBuy = item
            break
        end
    end

    if not SelectedItemToBuy then
        local message = "Unknown exchange item -> " .. tostring(ItemToBuy)
        return false, message
    end

    for _, city in ipairs(HubCities) do
        if city.zoneName == HubCity then
            SelectedHubCity = city
            break
        end
    end

    if not SelectedHubCity then
        local message = "Unknown hub city -> " .. tostring(HubCity)
        return false, message
    end

    MinItemsForTurnIns = math.max(1, MinItemsForTurnIns)
    return true
end

function EnsureCrafterJob()
    if not WaitForPlayer(LoadTimeout) then
        local message = "Player unavailable before switching jobs..!!"
        return false, message
    end

    if GetClassJobId(SelectedRecipe.classId) then
        return true
    end

    if not SwitchJob(CrafterClass) or not GetClassJobId(SelectedRecipe.classId) then
        local message = "Could not switch to the correct gearset for " .. CrafterClass
        return false, message
    end

    return true
end

----------------
--    Move    --
----------------

function MoveForExchange()
    local shard    = SelectedHubCity.aethernet
    local exchange = SelectedHubCity.scripExchange
    local distance = IsInZone(shard.aethernetZoneId) and GetDistanceToPoint(shard.x, shard.y, shard.z)
    if not distance or distance > 100 then
        Teleport(shard.aethernetName)
    end

    if not WaitForPlayer(LoadTimeout) or not IsInZone(shard.aethernetZoneId) then
        local message = "Could not reach " .. shard.aethernetName
        return false, message
    end

    if not MoveTo(exchange.x, exchange.y, exchange.z, 2) then
        local message = "Could not reach the Scrip Exchange in " .. HubCity
        return false, message
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function StopCrafting()
    if CraftRequested then
        ArtisanSetEnduranceStatus(false)
        CraftRequested = false
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopCrafting()
    CloseShop()
end

--------------------
--    Crafting    --
--------------------

function ArtisanBusy()
    return ArtisanGetEnduranceStatus() or ArtisanIsListRunning() or IsAddonReady("Synthesis")
end

function ArtisanCrafting(quantity)
    if ArtisanBusy() or IsAddonReady("RecipeNote") then
        local message = "Finish the current craft and close the crafting log first..!!"
        return false, message
    end

    if quantity <= 0 then
        return true
    end

    local count    = GetItemCount(SelectedRecipe.itemId)
    local target   = count + quantity
    local deadline = os.time() + CraftTimeout
    local idleSince
    local started  = false
    local stopReason

    LogInfo(string.format("%s Crafting -> %s (%d)", LogPrefix, SelectedRecipe.itemName, quantity))
    CraftRequested = true
    ArtisanCraftItem(SelectedRecipe.recipeId, quantity)

    while count < target do
        Wait(1)
        local current = GetItemCount(SelectedRecipe.itemId)
        if current > count then
            started   = true
            idleSince = nil
            count     = current
            deadline  = os.time() + CraftTimeout

            if GetInventoryFreeSlotCount() <= MinInventoryFreeSlots then
                break
            end
        elseif ArtisanBusy() then
            started   = true
            idleSince = nil
        else
            idleSince = idleSince or os.time()
            if os.time() - idleSince >= CraftIdleTimeout then
                if not started and not IsAddonReady("RecipeNote") then
                    StopCrafting()
                    local message = "Artisan did not start crafting " .. SelectedRecipe.itemName
                    return false, message
                end

                stopReason = "Crafting stopped. Likely out of materials for " .. SelectedRecipe.itemName
                break
            end
        end

        if count < target and os.time() >= deadline then
            StopCrafting()
            local message = "No crafting progress. Check Artisan and materials for " .. SelectedRecipe.itemName
            return false, message
        end
    end

    StopCrafting()
    if not WaitForCraftEnd() then
        local message = "Timed out finishing the current craft..!!"
        return false, message
    end

    return true, stopReason
end

function WaitForCraftEnd()
    local deadline = os.time() + LoadTimeout
    while IsAddonReady("Synthesis") do
        if os.time() >= deadline then
            return false
        end
        Wait(PollSeconds)
    end

    if IsAddonReady("RecipeNote") then
        Execute("/callback RecipeNote true -1")
    end
    return WaitForPlayer(math.max(0, deadline - os.time()))
end

----------------
--    Shop    --
----------------

function OpenShop(name, addon)
    if not WaitForPlayer(LoadTimeout) or IsAddonReady(addon) or IsAddonReady("SelectIconString")
        or IsAddonReady("SelectYesno") or IsAddonReady("ShopExchangeItemDialog") then
        local message = "Close any open windows before visiting " .. name
        return false, message
    end

    local deadline = os.time() + ShopTimeout
    ActiveShop     = addon

    while not IsAddonReady(addon) do
        if os.time() >= deadline then
            local message = "Timed out opening " .. name
            return false, message
        end

        if IsAddonReady("SelectIconString") then
            Execute("/callback SelectIconString true 0")
        else
            Interact(name, 3)
        end
        Wait(PollSeconds)
    end

    return true
end

function CloseShop()
    if not ActiveShop then
        return
    end

    if ActiveShop == "CollectablesShop" and IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 1")
    elseif ActiveShop == "InclusionShop" and IsAddonReady("ShopExchangeItemDialog") then
        Execute("/callback ShopExchangeItemDialog true -1")
    end

    if IsAddonReady(ActiveShop) then
        Execute(string.format("/callback %s true -1", ActiveShop))
    elseif IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true -1")
    end

    ActiveShop = nil
    ClearTarget()
end

function ReadScripBalance(previous)
    local deadline = os.time() + UpdateTimeout
    repeat
        local text
        if ActiveShop == "CollectablesShop" then
            text = GetNodeText(ActiveShop, 1, 14, SelectedRecipe.turninType, 4)
        else
            text = GetNodeText(ActiveShop, 1, 2, 4)
        end

        local value = (text or ""):gsub("[,%s]", "")
        if ActiveShop == "CollectablesShop" then
            value = value:match("^(%d+)/%d+$")
        end

        if value and value:match("^%d+$") and tonumber(value) ~= previous then
            return tonumber(value)
        end
        Wait(PollSeconds)
    until os.time() >= deadline
end

---------------------------------
--    Collectable Appraiser    --
---------------------------------

function CollectableAppraiser()
    local opened, reason = OpenShop("Collectable Appraiser", "CollectablesShop")
    if not opened then
        return false, reason
    end

    local balance = ReadScripBalance()
    if not balance then
        local message = "Could not read the appraiser scrip balance..!!"
        return false, message
    end

    if balance >= ScripOvercapLimit then
        return true
    end

    Execute(string.format("/callback CollectablesShop true 14 %d", SelectedRecipe.turninIndex))
    Wait(PollSeconds)
    Execute(string.format("/callback CollectablesShop true 12 %d", SelectedRecipe.turninRow))
    Wait(PollSeconds)

    local count = GetItemCount(SelectedRecipe.itemId)
    balance     = ReadScripBalance()

    while count > 0 do
        if not balance then
            local message = "Could not read the turn-in balance..!!"
            return false, message
        end

        if balance >= ScripOvercapLimit or IsAddonReady("SelectYesno") then
            break
        end

        Execute("/callback CollectablesShop true 15 0")

        local deadline = os.time() + UpdateTimeout
        local remaining

        repeat
            Wait(PollSeconds)
            if IsAddonReady("SelectYesno") then
                return true
            end

            remaining = GetItemCount(SelectedRecipe.itemId)
        until remaining < count or os.time() >= deadline

        if remaining >= count then
            local message = "Turn-in did not consume " .. SelectedRecipe.itemName
            return false, message
        end

        count = remaining
        if count > 0 then
            balance = ReadScripBalance(balance)
        end
    end

    return true
end

--------------------------
--    Scrip Exchange    --
--------------------------

function ScripExchange()
    local opened, reason = OpenShop("Scrip Exchange", "InclusionShop")
    if not opened then
        return false, reason
    end

    local item = SelectedItemToBuy
    Execute(string.format("/callback InclusionShop true 12 %d", item.categoryMenu))
    Wait(PollSeconds)
    Execute(string.format("/callback InclusionShop true 13 %d", item.subcategoryMenu))
    Wait(PollSeconds)

    local balance = ReadScripBalance()
    if not balance then
        local message = "Could not read the exchange balance..!!"
        return false, message
    end

    local quantity = math.min(balance // item.price, 99)
    if balance < MinScripExchange or quantity < 1 then
        return true, nil, false
    end

    Execute(string.format("/callback InclusionShop true 14 %d %d", item.listIndex, quantity))

    local deadline  = os.time() + UpdateTimeout
    local confirmed = false

    repeat
        Wait(PollSeconds)
        if not confirmed and IsAddonReady("ShopExchangeItemDialog") then
            Execute("/callback ShopExchangeItemDialog true 0")
            confirmed = true
        end

        local current = ReadScripBalance()
        if not current then
            local message = "Could not read the balance after purchase..!!"
            return false, message
        end

        if current < balance then
            return true, nil, true
        end
    until os.time() >= deadline

    local message = "Could not confirm purchase of " .. ItemToBuy
    return false, message
end

------------------
--    TurnIn    --
------------------

function RunShops(canCraft, minimum)
    local previousCount

    repeat
        local count = GetItemCount(SelectedRecipe.itemId)
        if DoScrips then
            if count < minimum then
                break
            end

            local turnedIn, reason = CollectableAppraiser()
            CloseShop()
            if not turnedIn then
                return false, reason
            end

            if previousCount == count and GetItemCount(SelectedRecipe.itemId) >= count then
                local message = "Turn-ins still blocked after spending scrips. Check the currency and limits..!!"
                return false, message
            end
        end

        local exchanged, reason, purchased = ScripExchange()
        CloseShop()
        if not exchanged then
            return false, reason
        end

        if not WaitForPlayer(LoadTimeout) then
            local message = "Timed out leaving the Scrip Exchange..!!"
            return false, message
        end

        if not DoScrips then
            if not canCraft and not purchased then
                local message = "No free crafting slots or affordable exchange available..!!"
                return false, message
            end
            break
        end

        if GetItemCount(SelectedRecipe.itemId) >= count and not purchased then
            local message = "No turn-in or purchase possible. Check the scrip limits and exchange item..!!"
            return false, message
        end

        previousCount = count
    until GetItemCount(SelectedRecipe.itemId) < minimum
    return true
end

----------------
--    Main    --
----------------

function RunCycle()
    if ArtisanBusy() or IsAddonReady("RecipeNote") then
        local message = "Finish the current craft and close the crafting log first..!!"
        return false, message
    end

    if not WaitForPlayer(LoadTimeout) then
        local message = "Player unavailable before moving to the inn..!!"
        return false, message
    end

    MoveToInn()
    if not WaitForPlayer(LoadTimeout) then
        local message = "Player unavailable after moving to the inn..!!"
        return false, message
    end

    if DoAutoRetainers then
        DoAR(true)
        local deadline = os.time() + LoadTimeout
        while IsOccupiedSummoningBell() do
            if os.time() >= deadline then
                local message = "Timed out waiting for the summoning bell..!!"
                return false, message
            end
            Wait(PollSeconds)
        end
    end

    local ready, reason = EnsureCrafterJob()
    if not ready then
        return false, reason
    end

    local quantity  = GetInventoryFreeSlotCount() - MinInventoryFreeSlots
    local canTurnIn = DoScrips and GetItemCount(SelectedRecipe.itemId) >= MinItemsForTurnIns
    if DoScrips and quantity <= 0 and not canTurnIn then
        local message = "Not enough free slots or collectables. Check the inventory limits..!!"
        return false, message
    end

    local crafted, craftReason = ArtisanCrafting(quantity)
    if not crafted then
        return false, craftReason
    end

    Repair(RepairThreshold)
    MateriaExtraction(ExtractMateria)

    local minimum = craftReason and 1 or MinItemsForTurnIns
    if DoScrips and GetItemCount(SelectedRecipe.itemId) < minimum then
        return true, craftReason
    end

    local moved, moveReason = MoveForExchange()
    if not moved then
        return false, moveReason
    end

    local switched, switchReason = EnsureCrafterJob()
    if not switched then
        return false, switchReason
    end

    local completed, shopReason = RunShops(quantity > 0, minimum)
    if not completed then
        return false, shopReason
    end

    return true, craftReason
end

function RunCrafterScrips()
    local ready, reason = PrepareSettings()
    if not ready then
        return false, reason
    end

    while HowManyLoops == 99 or Loop <= HowManyLoops do
        LogInfo(string.format("%s Starting cycle %d.", LogPrefix, Loop))
        local completed, cycleReason = RunCycle()
        if not completed or cycleReason then
            return completed, cycleReason
        end

        Loop = Loop + 1
    end

    return true
end

function Finish(success, reason)
    if not success then
        Echo(reason, LogPrefix)
        LogInfo(string.format("%s CrafterScrips script failed: %s", LogPrefix, reason))
        return
    end

    local message = reason or "CrafterScrips script completed successfully..!!"
    Echo(message, LogPrefix)
    LogInfo(string.format("%s %s", LogPrefix, message))
end

--=========================== EXECUTION ==========================--

Finish(RunCrafterScrips())

--============================== END =============================--
