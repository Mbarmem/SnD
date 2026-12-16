--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Poetics Dump - Buy Unidentifiable Ore and exchange it for Grade 3 Thanalan Topsoil in Idyllshire.
plugin_dependencies:
- Lifestream
- TextAdvance
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  MinPoeticsToRun:
    description: Buy ore only when Poetics are at least this amount. Ore you already have is exchanged at any balance.
    default: 1800
    min: 0
    max: 2000
[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

MinPoeticsToRun = Config.Get("MinPoeticsToRun")
LogPrefix       = "[PoeticsDump]"

----------------------------
--    State Management    --
----------------------------

TravelStarted      = false
Moving             = false
TextAdvanceStarted = false
ActiveShop         = nil
OwnedTarget        = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 120
PathStartTimeout = 5
DismountTimeout  = 10
ShopTimeout      = 20
UpdateTimeout    = 10
ActionDelay      = 1
PollSeconds      = 0.2

-----------------
--    Items    --
-----------------

PoeticsItemId = 28
OreItemId     = 13586
TopsoilItemId = 7766
OrePrice      = 150
MaxExchange   = 99

------------------
--    Shops    --
------------------

Idyllshire   = 478
ShopPosition = { x = -12.30, y = 211.00, z = -40.85 }
ArrivalRange = 1
ShopRange    = 5

OreShop     = { name = "Hismena", menu = 6, addon = "ShopExchangeCurrency", prompt = "SelectYesno" }
TopsoilShop = { name = "Bertana", menu = 5, row = 1, addon = "ShopExchangeItem",     prompt = "ShopExchangeItemDialog" }

-- Where the open currency shop window keeps its list
ShopCountValue = 4
ShopCostValue  = 456
ShopItemValue  = 1066
ShopRowValue   = 1310
ShopMaxItems   = 122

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
    if not ActiveShop or not HasTarget(ActiveShop.name) then
        return
    end

    if IsAddonReady(ActiveShop.prompt) then
        Execute(string.format("/callback %s true %d", ActiveShop.prompt, ActiveShop == OreShop and 1 or -1))
    end

    if IsAddonReady(ActiveShop.addon) then
        Execute(string.format("/callback %s true -1", ActiveShop.addon))
    elseif IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true -1")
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

    CloseShop()
    ActiveShop = nil

    if OwnedTarget and HasTarget(OwnedTarget) then
        ClearTarget()
    end
    OwnedTarget = nil

    if TextAdvanceStarted then
        TextAdvanceStarted = false
        Execute("/at n")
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
    return IsAddonReady("SelectIconString") or IsAddonReady(OreShop.addon) or IsAddonReady(TopsoilShop.addon) or IsAddonReady(OreShop.prompt) or IsAddonReady(TopsoilShop.prompt)
end

function CanStart()
    return CanTravel() and not IsBetweenAreas() and not IsPlayerCasting() and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and not ShopOpen()
end

function CanBuyOre(balance)
    return balance >= MinPoeticsToRun and balance >= OrePrice
end

function PreparePoeticsDump()
    if type(MinPoeticsToRun) ~= "number" or MinPoeticsToRun < 0 or MinPoeticsToRun > 2000 or MinPoeticsToRun % 1 ~= 0 then
        Echo(string.format("Set MinPoeticsToRun to a whole number from 0 to 2000..!!"), LogPrefix)
        LogInfo(string.format("%s Set MinPoeticsToRun to a whole number from 0 to 2000..!!", LogPrefix))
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

    return true
end

----------------
--    Move    --
----------------

function TravelToShop(destination)
    TravelStarted = true
    local arrived = Teleport(destination, LoadTimeout)
    TravelStarted = false
    return arrived
end

function AtShops(range)
    return IsInZone(Idyllshire) and not IsBetweenAreas() and GetDistanceToPoint(ShopPosition.x, ShopPosition.y, ShopPosition.z) <= (range or ShopRange)
end

function MoveToShops()
    if not TravelWithRetry("Idyllshire", Idyllshire, LogPrefix, { travel = TravelToShop, canContinue = CanTravel, attempts = 3, readyTimeout = LoadTimeout }) then
        Echo(string.format("Could not reach Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach Idyllshire..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanStart() or not IsInZone(Idyllshire) then
        Echo(string.format("Cannot move to the shops in Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot move to the shops in Idyllshire..!!", LogPrefix))
        return false
    end

    if not AtShops(ArrivalRange) then
        if not IsMounted() and CanMount() then
            Mount()
        end

        local readyBy = os.time() + LoadTimeout
        while not IPC.vnavmesh.IsReady() and os.time() < readyBy and IsInZone(Idyllshire) do
            Wait(PollSeconds)
        end

        if not IPC.vnavmesh.IsReady() or not IsInZone(Idyllshire) or not CanStart() then
            Echo(string.format("Navigation unavailable in Idyllshire..!!"), LogPrefix)
            LogInfo(string.format("%s Navigation unavailable in Idyllshire..!!", LogPrefix))
            return false
        end

        local started  = os.time()
        local deadline = started + MoveTimeout
        Moving = true
        PathfindAndMoveTo(ShopPosition.x, ShopPosition.y, ShopPosition.z, false)
        while os.time() < deadline and CanTravel() and IsInZone(Idyllshire) and not IsBetweenAreas() and not AtShops(ArrivalRange) do
            if os.time() >= started + PathStartTimeout and not PathfindInProgress() and not PathIsRunning() then
                break
            end
            Wait(PollSeconds)
        end
        StopMoving()
    end

    if not AtShops(ArrivalRange) or not CanTravel() then
        Echo(string.format("Could not reach the shops in Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach the shops in Idyllshire..!!", LogPrefix))
        return false
    end

    local deadline = os.time() + DismountTimeout
    while IsMounted() and os.time() < deadline and AtShops() do
        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end

    if IsMounted() or not WaitForPlayer(LoadTimeout) or not AtShops() or not CanStart() then
        Echo(string.format("Could not prepare to trade in Idyllshire..!!"), LogPrefix)
        LogInfo(string.format("%s Could not prepare to trade in Idyllshire..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Shop    --
----------------

function OpenShop(shop)
    if not WaitForPlayer(LoadTimeout) or not AtShops() or not CanStart() then
        Echo(string.format("Cannot open the shop at %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Cannot open the shop at %s..!!", LogPrefix, shop.name))
        return false
    end

    if not HasTarget(shop.name) then
        OwnedTarget = shop.name
    end

    ActiveShop = shop
    if not Interact(shop.name) or not HasTarget(shop.name) then
        Echo(string.format("Could not interact with %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, shop.name))
        return false
    end

    local deadline = os.time() + ShopTimeout
    local retryAt  = os.time() + ActionDelay
    while not IsAddonReady(shop.addon) and not IsAddonReady("SelectIconString") and os.time() < deadline do
        if os.time() >= retryAt and AtShops() and CanStart() and IsPlayerAvailable() and HasTarget(shop.name, false) then
            Interact(shop.name)
            retryAt = os.time() + ActionDelay
        end

        Wait(PollSeconds)
    end

    if not IsAddonReady(shop.addon) and IsAddonReady("SelectIconString") and HasTarget(shop.name) and AtShops() then
        Execute(string.format("/callback SelectIconString true %d", shop.menu))
    end

    if not WaitForAddon(shop.addon, math.max(0, deadline - os.time())) or not HasTarget(shop.name) or not AtShops() then
        Echo(string.format("Could not open the shop at %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Could not open the shop at %s..!!", LogPrefix, shop.name))
        return false
    end

    return true
end

function LeaveShop()
    local shop = ActiveShop
    if not shop then
        return true
    end

    CloseShop()
    local deadline   = os.time() + ShopTimeout
    local closedMenu = false
    while ShopOpen() and os.time() < deadline do
        if not closedMenu and HasTarget(shop.name) and not IsAddonReady(shop.addon) and IsAddonReady("SelectIconString") then
            Execute("/callback SelectIconString true -1")
            closedMenu = true
        end
        Wait(PollSeconds)
    end

    if ShopOpen() then
        Echo(string.format("Could not close the shop at %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Could not close the shop at %s..!!", LogPrefix, shop.name))
        return false
    end

    ActiveShop = nil
    return true
end

function ShopNumber(addon, index)
    local value = addon:GetAtkValue(index)
    return value and tonumber(value.ValueString)
end

-- The game hides items the character has not unlocked, so the row of the ore differs between characters
function FindOreRow()
    local addon = Addons.GetAddon(OreShop.addon)
    if not addon or not addon.Ready then
        return nil
    end

    local count = ShopNumber(addon, ShopCountValue)
    if not count or count < 1 or count > ShopMaxItems then
        return nil
    end

    for i = 0, count - 1 do
        if ShopNumber(addon, ShopItemValue + i) == OreItemId and ShopNumber(addon, ShopCostValue + i) == OrePrice then
            return ShopNumber(addon, ShopRowValue + i)
        end
    end

    return nil
end

function WaitForOreRow()
    local deadline = os.time() + UpdateTimeout
    while IsAddonReady(OreShop.addon) and HasTarget(OreShop.name) and os.time() < deadline do
        local row = FindOreRow()
        if row then
            return row
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not find Unidentifiable Ore in the shop at %s..!!", OreShop.name), LogPrefix)
    LogInfo(string.format("%s Could not find Unidentifiable Ore in the shop at %s..!!", LogPrefix, OreShop.name))
    return nil
end

function TopsoilListed()
    local addon = Addons.GetAddon(TopsoilShop.addon)
    if not addon or not addon.Ready or not addon.AtkValues or not luanet or not luanet.each then
        return false
    end

    for value in luanet.each(addon.AtkValues) do
        if tonumber(value.ValueString) == TopsoilItemId then
            return true
        end
    end

    return false
end

function CheckTopsoilShop()
    if WaitUntil(TopsoilListed, UpdateTimeout, PollSeconds) then
        return true
    end

    Echo(string.format("Could not find Grade 3 Thanalan Topsoil in the shop at %s..!!", TopsoilShop.name), LogPrefix)
    LogInfo(string.format("%s Could not find Grade 3 Thanalan Topsoil in the shop at %s..!!", LogPrefix, TopsoilShop.name))
    return false
end

function PromptPrice()
    local digits = GetNodeText(OreShop.prompt, 1, 2):gsub("%D", "")
    return tonumber(digits)
end

function Trade(shop, quantity, ore, balance)
    if not AtShops() or not CanTravel() or not HasTarget(shop.name) or not IsAddonReady(shop.addon) or IsAddonReady(OreShop.prompt) or IsAddonReady(TopsoilShop.prompt) then
        Echo(string.format("Check the shop and target before trading with %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Check the shop and target before trading with %s..!!", LogPrefix, shop.name))
        return false
    end

    local buying = shop == OreShop
    local row    = shop.row
    if buying then
        row = WaitForOreRow()
        if not row then
            return false
        end
    end

    local topsoil  = GetItemCount(TopsoilItemId)
    local deadline = os.time() + UpdateTimeout
    local accepted = false

    if GetItemCount(OreItemId) ~= ore or (buying and (not CanBuyOre(balance) or balance ~= GetItemCount(PoeticsItemId))) then
        Echo(string.format("Inventory or Poetics changed before trading with %s..!!", shop.name), LogPrefix)
        LogInfo(string.format("%s Inventory or Poetics changed before trading with %s..!!", LogPrefix, shop.name))
        return false
    end

    Execute(string.format("/callback %s true 0 %d %d 0", shop.addon, row, quantity))
    repeat
        Wait(PollSeconds)
        local currentOre = GetItemCount(OreItemId)
        if buying then
            if currentOre == ore + quantity and GetItemCount(PoeticsItemId) == balance - quantity * OrePrice then
                return true
            end
        elseif currentOre == ore - quantity and GetItemCount(TopsoilItemId) == topsoil + quantity then
            return true
        end

        if not AtShops() or not CanTravel() or not HasTarget(shop.name) then
            break
        end

        if not accepted and IsAddonReady(shop.prompt) then
            if currentOre ~= ore or (buying and GetItemCount(PoeticsItemId) ~= balance) then
                break
            end

            if buying and PromptPrice() ~= quantity * OrePrice then
                Echo(string.format("Declined a purchase at %s because the price was not %d Poetics..!!", shop.name, quantity * OrePrice), LogPrefix)
                LogInfo(string.format("%s Declined a purchase at %s because the price was not %d Poetics..!!", LogPrefix, shop.name, quantity * OrePrice))
                return false
            end

            Execute(string.format("/callback %s true 0", shop.prompt))
            accepted = true
        end
    until os.time() >= deadline

    Echo(string.format("Could not confirm the trade with %s. Check inventory and currency..!!", shop.name), LogPrefix)
    LogInfo(string.format("%s Could not confirm the trade with %s. Check inventory and currency..!!", LogPrefix, shop.name))
    return false
end

----------------
--    Main    --
----------------

function RunPoeticsDump()
    if not PreparePoeticsDump() then
        return false
    end

    local buyOre = CanBuyOre(GetItemCount(PoeticsItemId))
    if not buyOre and GetItemCount(OreItemId) == 0 then
        Echo(string.format("No ore to exchange and not enough Poetics to buy more..!!"), LogPrefix)
        LogInfo(string.format("%s No ore to exchange and not enough Poetics to buy more..!!", LogPrefix))
        return true
    end

    if not MoveToShops() then
        return false
    end

    if IPC.TextAdvance.IsEnabled() == false then
        TextAdvanceStarted = true
        Execute("/at y")
    end

    if buyOre then
        if not OpenShop(OreShop) then
            return false
        end

        local balance = GetItemCount(PoeticsItemId)
        if CanBuyOre(balance) and not Trade(OreShop, balance // OrePrice, GetItemCount(OreItemId), balance) then
            return false
        end

        if not LeaveShop() then
            return false
        end
    end

    if GetItemCount(OreItemId) > 0 then
        if not OpenShop(TopsoilShop) or not CheckTopsoilShop() then
            return false
        end

        local ore = GetItemCount(OreItemId)
        while ore > 0 do
            local quantity = math.min(ore, MaxExchange)
            if not Trade(TopsoilShop, quantity, ore) then
                return false
            end
            ore = ore - quantity
        end

        if not LeaveShop() then
            return false
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("PoeticsDump script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s PoeticsDump script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunPoeticsDump())

--============================== END =============================--
