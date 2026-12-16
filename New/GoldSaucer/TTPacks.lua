--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Triple Triad - Open packs until the target card is in your inventory
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  PackToBuy:
    description: Pack to open and buy from the Triple Triad Trader.
    default: "Bronze"
    is_choice: true
    choices:
      - "Bronze"
      - "Silver"
      - "Gold"
      - "Mythril"
      - "Imperial"
      - "Dream"
  CardID:
    description: Enter the inventory item ID of an unregistered Triple Triad card. Only inventory is checked. Registered cards cannot be detected.
    default: 0
    min: 0
    max: 499999
  MaxPacks:
    description: Maximum packs to buy this run in batches of up to 10. Existing packs do not count toward this limit.
    default: 10
    min: 1
    max: 999

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

PackToBuy = Config.Get("PackToBuy")
CardID    = Config.Get("CardID")
MaxPacks  = Config.Get("MaxPacks")
LogPrefix = "[TTPacks]"

----------------------------
--    State Management    --
----------------------------

SelectedPack    = nil
TravelStarted   = false
Moving          = false
ShopStarted     = false
PurchasePending = false
TargetOwned     = false
TraderId        = nil
PacksBought     = 0

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 120
PathStartTimeout = 5
ShopTimeout      = 20
RetryDelay       = 4
UpdateTimeout    = 10
RewardDelay      = 1
PollSeconds      = 0.2

----------------
--    Shop    --
----------------

MgpItemId    = 29
BatchSize    = 10
GoldSaucer   = 144
ArrivalRange = 1
Trader       = { name = "Triple Triad Trader", x = -52.42, y = 1.6, z = 15.77 }

---------------------
--    Shop List    --
---------------------

ShopCountValue = 4
ShopMaxItems   = 122
ShopCostValue  = 456
ShopItemValue  = 1066
ShopRowValue   = 1310

-----------------
--    Packs    --
-----------------

TTPacks = {
    Bronze   = { name = "Bronze Triad Card",   id = 10128, price =  520 },
    Silver   = { name = "Silver Triad Card",   id = 10129, price = 1150 },
    Gold     = { name = "Gold Triad Card",     id = 10130, price = 2160 },
    Mythril  = { name = "Mythril Triad Card",  id = 13380, price = 8000 },
    Imperial = { name = "Imperial Triad Card", id = 17702, price = 2160 },
    Dream    = { name = "Dream Triad Card",    id = 28652, price = 3240 }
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

function CloseShop()
    if not ShopStarted or not HasTarget(Trader.name, false, TraderId) then
        return
    end

    if PurchasePending and IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 1")
    end

    if IsAddonReady("ShopExchangeCurrency") then
        Execute("/callback ShopExchangeCurrency true -1")
    elseif IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true -1")
    end
end

function OnCleanup()
    StopMoving()
    if TravelStarted and LifestreamIsBusy() then
        LifestreamAbort()
    end

    CloseShop()
    if TargetOwned and HasTarget(Trader.name, false, TraderId) then
        ClearTarget()
    end

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function CanTravel()
    return not IsDead() and not IsInCombat() and not IsBoundByDuty() and DFGetQueueState() == "None"
end

function ShopOpen()
    return IsAddonReady("SelectIconString") or IsAddonReady("ShopExchangeCurrency") or IsAddonReady("SelectYesno")
end

function CanStart()
    return CanTravel() and not IsBetweenAreas() and not IsPlayerCasting() and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and not ShopOpen()
end

function PrepareTTPacks()
    SelectedPack = TTPacks[PackToBuy]
    if not SelectedPack then
        Echo(string.format("Choose a valid Triple Triad pack..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid Triple Triad pack..!!", LogPrefix))
        return false
    end

    if type(CardID) ~= "number" or CardID <= 1 or CardID > 499999 or CardID % 1 ~= 0 then
        Echo(string.format("Set CardID to the inventory item ID of a Triple Triad card..!!"), LogPrefix)
        LogInfo(string.format("%s Set CardID to the inventory item ID of a Triple Triad card..!!", LogPrefix))
        return false
    end

    if type(MaxPacks) ~= "number" or MaxPacks < 1 or MaxPacks > 999 or MaxPacks % 1 ~= 0 then
        Echo(string.format("Set MaxPacks to a whole number from 1 to 999..!!"), LogPrefix)
        LogInfo(string.format("%s Set MaxPacks to a whole number from 1 to 999..!!", LogPrefix))
        return false
    end

    if not TravelWithRetry or not LifestreamAbort or not DFGetQueueState then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanStart() then
        Echo(string.format("Finish any duty, queue or travel and close open shops before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish any duty, queue or travel and close open shops before starting..!!", LogPrefix))
        return false
    end

    local items = Excel.GetSheet("Item")
    local card  = items and items:GetRow(CardID)
    if not card or not card.ItemUICategory or tostring(card.ItemUICategory.Name) ~= "Triple Triad Card" then
        Echo(string.format("Item %d is not a Triple Triad card..!!", CardID), LogPrefix)
        LogInfo(string.format("%s Item %d is not a Triple Triad card..!!", LogPrefix, CardID))
        return false
    end

    return true
end

function HaveCard()
    return GetItemCount(CardID) > 0
end

----------------
--    Move    --
----------------

function TravelToTrader(destination)
    TravelStarted = true
    local arrived = Teleport(destination, LoadTimeout)
    TravelStarted = false
    return arrived
end

function AtTrader()
    return IsInZone(GoldSaucer) and not IsBetweenAreas() and GetDistanceToPoint(Trader.x, Trader.y, Trader.z) <= ArrivalRange
end

function MoveToTrader()
    if not TravelWithRetry("The Gold Saucer", GoldSaucer, LogPrefix, { travel = TravelToTrader, canContinue = CanTravel, attempts = 3, readyTimeout = LoadTimeout }) then
        Echo(string.format("Could not reach the Gold Saucer..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the Gold Saucer..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not IsInZone(GoldSaucer) or not CanStart() then
        Echo(string.format("Cannot move to the Triple Triad Trader..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot move to the Triple Triad Trader..!!", LogPrefix))
        return false
    end

    if AtTrader() then
        return true
    end

    local readyBy = os.time() + LoadTimeout
    while not IPC.vnavmesh.IsReady() and os.time() < readyBy and CanStart() and IsInZone(GoldSaucer) do
        Wait(PollSeconds)
    end

    if not IPC.vnavmesh.IsReady() or not CanStart() or not IsInZone(GoldSaucer) then
        Echo(string.format("Navigation unavailable in the Gold Saucer..!!"), LogPrefix)
        LogInfo(string.format("%s Navigation unavailable in the Gold Saucer..!!", LogPrefix))
        return false
    end

    local started  = os.time()
    local deadline = started + MoveTimeout
    Moving = true
    PathfindAndMoveTo(Trader.x, Trader.y, Trader.z, false)
    while os.time() < deadline and CanTravel() and IsInZone(GoldSaucer) and not IsBetweenAreas() and not AtTrader() do
        if os.time() >= started + PathStartTimeout and not PathfindInProgress() and not PathIsRunning() then
            break
        end

        Wait(PollSeconds)
    end

    StopMoving()
    if not AtTrader() or not WaitForPlayer(LoadTimeout) or not CanStart() then
        Echo(string.format("Could not reach the Triple Triad Trader..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the Triple Triad Trader..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Shop    --
----------------

function AtShop()
    return CanTravel() and AtTrader() and HasTarget(Trader.name, false, TraderId)
end

function OpenShop()
    if not AtTrader() or not CanStart() then
        Echo(string.format("Close any open menus before trading..!!"), LogPrefix)
        LogInfo(string.format("%s Close any open menus before trading..!!", LogPrefix))
        return false
    end

    if not HasTarget(Trader.name) then
        if not Target(Trader.name, nil, nil, false) then
            Echo(string.format("Could not target the Triple Triad Trader..!!"), LogPrefix)
            LogInfo(string.format("%s Could not target the Triple Triad Trader..!!", LogPrefix))
            return false
        end

        TargetOwned = true
    end

    local target = Entity.Target
    if not target or target.Name ~= Trader.name or not AtTrader() or not CanTravel() or ShopOpen() then
        Echo(string.format("Cannot interact with the Triple Triad Trader..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot interact with the Triple Triad Trader..!!", LogPrefix))
        return false
    end

    TraderId    = target.EntityId
    ShopStarted = true
    local position = target.Position
    target:Interact()
    local deadline = os.time() + ShopTimeout
    local retryAt  = os.time() + RetryDelay
    while not ShopOpen() and AtShop() and os.time() < deadline do
        if IsOccupiedInQuestEvent() or IsAddonReady("Talk") then
            retryAt = nil
        elseif retryAt and os.time() >= retryAt and IsPlayerAvailable() and CanStart() then
            local selected = Entity.Target
            if not position or not selected or not selected.IsTargetable or not HasTarget(Trader.name, false, TraderId, position) then
                break
            end

            selected:Interact()
            retryAt = os.time() + RetryDelay
        end

        Wait(PollSeconds)
    end

    if IsAddonReady("SelectIconString") and not IsAddonReady("ShopExchangeCurrency") and not IsAddonReady("SelectYesno") and AtShop() then
        Execute("/callback SelectIconString true 0")
    end

    if not WaitForAddon("ShopExchangeCurrency", math.max(0, deadline - os.time())) or not AtShop() or IsAddonReady("SelectYesno") then
        Echo(string.format("Could not open the Triple Triad Trader shop..!!"), LogPrefix)
        LogInfo(string.format("%s Could not open the Triple Triad Trader shop..!!", LogPrefix))
        return false
    end

    return true
end

function LeaveShop()
    CloseShop()
    local deadline = os.time() + ShopTimeout
    while ShopOpen() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if ShopOpen() or not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Could not close the Triple Triad Trader shop..!!"), LogPrefix)
        LogInfo(string.format("%s Could not close the Triple Triad Trader shop..!!", LogPrefix))
        return false
    end

    ShopStarted     = false
    PurchasePending = false
    return true
end

function ShopNumber(addon, index)
    local value = addon:GetAtkValue(index)
    return value and tonumber(value.ValueString)
end

-- New cards and locked cards move the packs, so read the row from the open shop
function FindPackRow()
    local addon = Addons.GetAddon("ShopExchangeCurrency")
    if not addon or not addon.Ready then
        return nil
    end

    local count = ShopNumber(addon, ShopCountValue)
    if not count or count < 1 or count > ShopMaxItems then
        return nil
    end

    for i = 0, count - 1 do
        if ShopNumber(addon, ShopItemValue + i) == SelectedPack.id and ShopNumber(addon, ShopCostValue + i) == SelectedPack.price then
            return ShopNumber(addon, ShopRowValue + i)
        end
    end

    return nil
end

function WaitForPackRow()
    local deadline = os.time() + UpdateTimeout
    while AtShop() and IsAddonReady("ShopExchangeCurrency") and os.time() < deadline do
        local row = FindPackRow()
        if row then
            return row
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not find %s in the shop..!!", SelectedPack.name), LogPrefix)
    LogInfo(string.format("%s Could not find %s in the shop..!!", LogPrefix, SelectedPack.name))
    return nil
end

function BuyPacks()
    local quantity = math.min(BatchSize, MaxPacks - PacksBought)
    if quantity <= 0 then
        Echo(string.format("Reached the purchase limit of %d packs without finding card item %d..!!", MaxPacks, CardID), LogPrefix)
        LogInfo(string.format("%s Reached the purchase limit of %d packs without finding card item %d..!!", LogPrefix, MaxPacks, CardID))
        return false
    end

    local cost = quantity * SelectedPack.price
    if GetItemCount(MgpItemId) < cost then
        Echo(string.format("Not enough MGP to buy %d packs. Need %d MGP..!!", quantity, cost), LogPrefix)
        LogInfo(string.format("%s Not enough MGP to buy %d packs. Need %d MGP..!!", LogPrefix, quantity, cost))
        return false
    end

    if GetInventoryFreeSlotCount() < 2 then
        Echo(string.format("Leave two inventory slots free for packs and cards..!!"), LogPrefix)
        LogInfo(string.format("%s Leave two inventory slots free for packs and cards..!!", LogPrefix))
        return false
    end

    if not MoveToTrader() then
        return false
    end

    if HaveCard() or GetItemCount(SelectedPack.id) > 0 then
        return true
    end

    if not OpenShop() then
        return false
    end

    if HaveCard() or GetItemCount(SelectedPack.id) > 0 then
        return LeaveShop()
    end

    if GetInventoryFreeSlotCount() < 2 or not AtShop() or not IsAddonReady("ShopExchangeCurrency") then
        Echo(string.format("Check the trader and leave two inventory slots free for packs and cards..!!"), LogPrefix)
        LogInfo(string.format("%s Check the trader and leave two inventory slots free for packs and cards..!!", LogPrefix))
        return false
    end

    local row = WaitForPackRow()
    if not row then
        return false
    end

    local balance = GetItemCount(MgpItemId)
    if balance < cost then
        Echo(string.format("Not enough MGP to buy %d packs. Need %d MGP..!!", quantity, cost), LogPrefix)
        LogInfo(string.format("%s Not enough MGP to buy %d packs. Need %d MGP..!!", LogPrefix, quantity, cost))
        return false
    end

    PurchasePending = true
    Execute(string.format("/callback ShopExchangeCurrency true 0 %d %d", row, quantity))
    local deadline  = os.time() + ShopTimeout
    local confirmed = false
    while os.time() < deadline and AtShop() do
        local packs = GetItemCount(SelectedPack.id)
        local mgp   = GetItemCount(MgpItemId)
        if packs == quantity and mgp == balance - cost then
            PurchasePending = false
            PacksBought     = PacksBought + quantity
            LogInfo(string.format("%s Purchased %d %s packs for %d MGP (%d/%d)..!!", LogPrefix, quantity, PackToBuy, cost, PacksBought, MaxPacks))
            return LeaveShop()
        end

        if not confirmed and packs == 0 and mgp == balance and IsAddonReady("SelectYesno") and IsAddonReady("ShopExchangeCurrency") then
            if HaveCard() then
                return LeaveShop()
            end

            confirmed = true
            Execute("/callback SelectYesno true 0")
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm both %d new packs and a deduction of %d MGP. Check inventory before retrying..!!", quantity, cost), LogPrefix)
    LogInfo(string.format("%s Could not confirm both %d new packs and a deduction of %d MGP. Check inventory before retrying..!!", LogPrefix, quantity, cost))
    return false
end

-----------------
--    Packs    --
-----------------

function OpenPack()
    if not WaitForPlayer(LoadTimeout) or not CanStart() then
        Echo(string.format("Cannot open a Triple Triad pack right now..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot open a Triple Triad pack right now..!!", LogPrefix))
        return false
    end

    if HaveCard() then
        return true
    end

    local count = GetItemCount(SelectedPack.id)
    if count < 1 or GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Check the pack count and free inventory space before opening a pack..!!"), LogPrefix)
        LogInfo(string.format("%s Check the pack count and free inventory space before opening a pack..!!", LogPrefix))
        return false
    end

    Execute(string.format("/item %s", SelectedPack.name))
    local deadline = os.time() + UpdateTimeout
    while GetItemCount(SelectedPack.id) == count and not HaveCard() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if not HaveCard() and GetItemCount(SelectedPack.id) ~= count - 1 then
        Echo(string.format("Could not confirm opening %s..!!", SelectedPack.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm opening %s..!!", LogPrefix, SelectedPack.name))
        return false
    end

    Wait(RewardDelay)
    return true
end

----------------
--    Main    --
----------------

function RunTTPacks()
    if not PrepareTTPacks() then
        return false
    end

    while not HaveCard() do
        if GetInventoryFreeSlotCount() < 1 then
            Echo(string.format("Free an inventory slot before opening more packs..!!"), LogPrefix)
            LogInfo(string.format("%s Free an inventory slot before opening more packs..!!", LogPrefix))
            return false
        end

        if GetItemCount(SelectedPack.id) > 0 then
            if not OpenPack() then
                return false
            end
        elseif not BuyPacks() then
            return false
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Card item %d is in your inventory after buying %d packs..!!", CardID, PacksBought), LogPrefix)
    LogInfo(string.format("%s Card item %d is in your inventory after buying %d packs..!!", LogPrefix, CardID, PacksBought))
    Echo(string.format("TTPacks script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s TTPacks script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunTTPacks())

--============================== END =============================--
