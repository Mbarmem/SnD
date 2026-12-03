--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Jumbo Cactpot - A barebones script for weeklies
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

Collection  = "Weeklies"
WaitPlugins = { "TextAdvance" }
LogPrefix   = "[JumboCactpot]"

--============================ CONSTANT ==========================--

----------------------------
--    State Management    --
----------------------------

CharacterState = {}

RewardClaimed    = false
TicketsPurchased = false
StopFlag         = false

--=========================== FUNCTIONS ==========================--

----------------------
--    Collection    --
----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
    end

    return success
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    EndCollection()
end

----------------
--    Main    --
----------------

function CharacterState.startJumboCactpot()
    WaitForPlayer()
    LogInfo(string.format("%s Teleporting to Gold Saucer...", LogPrefix))
    Teleport("Gold Saucer")

    MoveToTarget("Aetheryte", 6)
    Teleport("Cactpot Board")

    MoveToTarget("Cactpot Cashier", 5)
    Wait(1)

    State = CharacterState.claimPrize
    LogInfo(string.format("%s State changed to: ClaimPrize", LogPrefix))
end

function CharacterState.claimPrize()
    if IsAddonReady("LotteryWeeklyRewardList") then
        Execute("/callback LotteryWeeklyRewardList true -1")

    elseif IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 0")

    elseif RewardClaimed and not IsOccupiedInQuestEvent() then
        State = CharacterState.purchaseNewTickets
        LogInfo(string.format("%s State changed to: PurchaseNewTickets", LogPrefix))

    else
        Interact("Cactpot Cashier")
        LogInfo(string.format("%s Interacting with Cactpot Cashier to claim prize...", LogPrefix))
        RewardClaimed = true
        Wait(1)
    end
end

function CharacterState.purchaseNewTickets()
    if IsAddonReady("LotteryWeeklyRewardList") then
        Execute("/callback LotteryWeeklyRewardList true -1")
        State = CharacterState.endJumboCactpot
        LogInfo(string.format("%s State changed to: EndJumboCactpot", LogPrefix))

    elseif IsAddonReady("SelectString") then
        Execute("/callback SelectString true 0")

    elseif IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 0")

    elseif IsAddonReady("LotteryWeeklyInput") then
        Wait(1)
        local number = math.random(9999)
        Execute(string.format("/callback LotteryWeeklyInput true %d", number))

    elseif TicketsPurchased and not IsOccupiedInQuestEvent() then
        State = CharacterState.endJumboCactpot
        LogInfo(string.format("%s State changed to: EndJumboCactpot", LogPrefix))

    elseif not HasTarget("Jumbo Cactpot Broker") or GetDistanceToTarget() > 7 then
        MoveToTarget("Jumbo Cactpot Broker", 4)

    else
        Interact("Jumbo Cactpot Broker")
        TicketsPurchased = true
        Wait(1)
    end
end

function CharacterState.endJumboCactpot()
    CloseAddons()
    StopFlag = true
end

--=========================== EXECUTION ==========================--

if not EnableRunCollection() then
    return
end

Execute("/at y")
State = CharacterState.startJumboCactpot
LogInfo(string.format("%s State changed to: StartJumboCactpot", LogPrefix))

while not StopFlag do
    if State then
        State()
    end
    Wait(1)
end

Echo(string.format("Jumbo Cactpot script completed successfully..!!"), LogPrefix)
LogInfo(string.format("%s Jumbo Cactpot script completed successfully..!!", LogPrefix))

--============================== END =============================--
