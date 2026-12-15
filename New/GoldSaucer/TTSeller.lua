--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.2
description: Triple Triad Seller - Sells Triple Triad cards from your inventory
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LogPrefix = "[TTSeller]"

----------------------------
--    State Management    --
----------------------------

TravelStarted = false
Moving        = false
ShopStarted   = false
ShopClosing   = false
SalePending   = false
TargetOwned   = false
TraderId      = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 120
PathStartTimeout = 5
ShopTimeout      = 20
WindowTimeout    = 60
UpdateTimeout    = 10
InventoryPoll    = 1
SettleDelay      = 0.5
PollSeconds      = 0.2

----------------
--    Shop    --
----------------

GoldSaucer   = 144
ArrivalRange = 1
Trader       = { name = "Triple Triad Trader", x = -52.42, y = 1.6, z = 15.77 }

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
    if not ShopStarted or ShopClosing or SalePending or IsBetweenAreas() or not IsInZone(GoldSaucer) or not HasTarget(Trader.name, false, TraderId) then
        return
    end

    if IsAddonReady("ShopCardDialog") or IsAddonReady("SelectYesno") then
        return
    end

    if IsAddonReady("TripleTriadCoinExchange") then
        ShopClosing = true
        Execute("/callback TripleTriadCoinExchange true -1")
    elseif IsAddonReady("SelectIconString") then
        ShopClosing = true
        Execute("/callback SelectIconString true -1")
    end
end

function OnCleanup()
    StopMoving()
    if TravelStarted and LifestreamIsBusy() then
        LifestreamAbort()
    end

    CloseShop()
    if TargetOwned and not SalePending and not IsBetweenAreas() and IsInZone(GoldSaucer) and HasTarget(Trader.name, false, TraderId) then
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
    return IsAddonReady("SelectIconString") or IsAddonReady("TripleTriadCoinExchange") or IsAddonReady("ShopCardDialog") or IsAddonReady("SelectYesno")
end

function CanStart()
    return CanTravel() and not IsBetweenAreas() and not IsPlayerCasting() and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and not ShopOpen()
end

function PrepareTTSeller()
    if not TravelWithRetry or not LifestreamAbort or not DFGetQueueState or not CountTripleTriadCards or not TripleTriadCardIds then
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
    target:Interact()
    local deadline = os.time() + WindowTimeout
    while not ShopOpen() and AtShop() and os.time() < deadline do
        Wait(PollSeconds)
    end

    Wait(SettleDelay)
    if IsAddonReady("SelectIconString") and not IsAddonReady("TripleTriadCoinExchange") and not IsAddonReady("ShopCardDialog") and not IsAddonReady("SelectYesno") and AtShop() then
        Execute("/callback SelectIconString true 1")
        deadline = os.time() + WindowTimeout
    end

    local opened = WaitForAddon("TripleTriadCoinExchange", math.max(0, deadline - os.time()))
    while opened and IsAddonReady("SelectIconString") and AtShop() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if not opened or not ExchangeReady() or IsAddonReady("ShopCardDialog") then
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

    ShopStarted = false
    return true
end

-----------------
--    Sales    --
-----------------

function ExchangeReady()
    return AtShop() and IsAddonReady("TripleTriadCoinExchange") and not IsAddonReady("SelectYesno") and not IsAddonReady("SelectIconString")
end

function ReadQuantity()
    local text = GetNodeText("TripleTriadCoinExchange", 1, 10, 5, 6)
    return tonumber(text:match("^%s*[xX]?%s*(%d+)%s*$"))
end

function WaitForListing()
    local empty    = false
    local deadline = os.time() + UpdateTimeout
    while ExchangeReady() and os.time() < deadline do
        if not IsAddonReady("ShopCardDialog") then
            if IsNodeVisible("TripleTriadCoinExchange", 1, 11) then
                if empty then
                    return true, 0
                end

                empty = true
            else
                empty = false
                local quantity = ReadQuantity()
                if quantity and quantity > 0 then
                    return true, quantity
                end
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("The card exchange closed or the card quantity could not be read..!!"), LogPrefix)
    LogInfo(string.format("%s The card exchange closed or the card quantity could not be read..!!", LogPrefix))
    return false
end

function ListingMatches(quantity)
    return ExchangeReady() and not IsNodeVisible("TripleTriadCoinExchange", 1, 11) and ReadQuantity() == quantity
end

function SellStack(quantity, before)
    Wait(SettleDelay)
    if not before or quantity <= 0 or quantity > before or IsAddonReady("ShopCardDialog") or not ListingMatches(quantity) then
        Echo(string.format("The card listing changed before the sale..!!"), LogPrefix)
        LogInfo(string.format("%s The card listing changed before the sale..!!", LogPrefix))
        return false
    end

    SalePending = true
    Execute("/callback TripleTriadCoinExchange true 0")
    local opened = WaitForAddon("ShopCardDialog", WindowTimeout)
    if opened then
        Wait(SettleDelay)
    end

    if not opened or not IsAddonReady("ShopCardDialog") or not ListingMatches(quantity) then
        Echo(string.format("Sale dialog or listing changed. Check the trader and close any open dialog..!!"), LogPrefix)
        LogInfo(string.format("%s Sale dialog or listing changed. Check the trader and close any open dialog..!!", LogPrefix))
        return false
    end

    Execute(string.format("/callback ShopCardDialog true 0 %d", quantity))
    local deadline = os.time() + UpdateTimeout
    Wait(SettleDelay)
    while ExchangeReady() and os.time() < deadline do
        if not IsAddonReady("ShopCardDialog") then
            local remaining = CountTripleTriadCards()
            if remaining == before - quantity and ExchangeReady() then
                SalePending = false
                LogInfo(string.format("%s Sold %d Triple Triad cards..!!", LogPrefix, quantity))
                return true, remaining
            end

            if remaining ~= before then
                break
            end

            Wait(InventoryPoll)
        else
            Wait(PollSeconds)
        end
    end

    Echo(string.format("Could not confirm the sale of %d cards. Check your inventory before retrying..!!", quantity), LogPrefix)
    LogInfo(string.format("%s Could not confirm the sale of %d cards. Check your inventory before retrying..!!", LogPrefix, quantity))
    return false
end

function SellTTCards()
    local remaining = nil
    while true do
        local ready, quantity = WaitForListing()
        if not ready then
            return false
        end

        if quantity == 0 then
            return LeaveShop()
        end

        if not remaining then
            remaining = CountTripleTriadCards()
        end

        local sold, count = SellStack(quantity, remaining)
        if not sold then
            return false
        end

        remaining = count
        Wait(PollSeconds)
    end
end

----------------
--    Main    --
----------------

function RunTTSeller()
    if not PrepareTTSeller() or not MoveToTrader() or not OpenShop() then
        return false
    end

    return SellTTCards()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("TTSeller script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s TTSeller script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunTTSeller())

--============================== END =============================--
