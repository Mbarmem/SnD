--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.3
description: Jumbo Cactpot - Claim prizes and buy weekly tickets with Saucy
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  EnableCollection:
    description: Activity collection for the run. Wait for Lifestream, Saucy and vnavmesh.
    default: "Weeklies"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

EnableCollection = Config.Get("EnableCollection")
LogPrefix        = "[JumboCactpot]"

----------------------------
--    State Management    --
----------------------------

Moving        = false
TravelStarted = false
OwnedTarget   = nil
TargetId      = nil
ActiveNpc     = nil
NoPrize       = false
PrizeSeen     = false
BrokerStarted = false
StalledWindow = nil
StalledAt     = nil
EarlyDrawing  = false
DrawingClosed = false
PurchaseSeen  = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 60
PathStartTimeout = 5
TicketTimeout    = 120
RewardDelay      = 4
BrokerDelay      = 2
PollSeconds      = 0.2

-----------------------
--    Gold Saucer    --
-----------------------

GoldSaucer = 144
ModuleName = "JumboCactpot"
NpcRange   = 3
BoardRange = 30
Broker     = "Jumbo Cactpot Broker"
Cashier    = "Cactpot Cashier"

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(EnableCollection, { waitFor = { "Lifestream", "Saucy", "vnavmesh" }, timeout = LoadTimeout })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    return true
end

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

function OnCleanup()
    ActiveNpc = nil
    StopMoving()
    if TravelStarted and LifestreamIsBusy() then
        TravelStarted = false
        LifestreamAbort()
    end

    if OwnedTarget and not IsBetweenAreas() and IsInZone(GoldSaucer) and HasTarget(OwnedTarget, false, TargetId) then
        ClearTarget()
    end

    if not EndCollection() then
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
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

function InSaucer()
    return IsInZone(GoldSaucer) and not IsBetweenAreas() and CanTravel()
end

function DialogueOpen()
    return IsOccupiedInQuestEvent() or IsAddonReady("Talk") or IsAddonReady("SelectYesno") or IsAddonReady("SelectIconString") or IsAddonReady("SelectString") or IsAddonReady("LotteryDaily") or IsAddonReady("LotteryWeeklyInput") or IsAddonReady("LotteryWeeklyRewardList")
end

function CanStart()
    return CanTravel() and IsPlayerAvailable() and not IsBetweenAreas() and not IsPlayerCasting() and not DialogueOpen() and not PathfindInProgress() and not PathIsRunning() and not LifestreamIsBusy()
end

function SaucyEnabled()
    local directory = Svc.PluginInterface.ConfigDirectory
    if not directory or not directory.Parent or not io or not io.open then
        return nil
    end

    local file = io.open(tostring(directory.Parent.FullName) .. "/Saucy/DefaultConfig.json", "r")
    if not file then
        return nil
    end

    local config = file:read("*a")
    file:close()

    local modules = config and config:match('"EnabledModules"%s*:%s*(%b[])')
    if not modules then
        return nil
    end

    return modules:find(string.format('"%s"', ModuleName), 1, true) ~= nil
end

function PrepareCactpot()
    if not TravelWithRetry or not LifestreamAbort or not DFGetQueueState then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not CanTravel() or DialogueOpen() or not WaitForPlayer(LoadTimeout) or not CanStart() then
        Echo(string.format("Finish any duty, queue, movement or dialogue before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish any duty, queue, movement or dialogue before starting..!!", LogPrefix))
        return false
    end

    local enabled = SaucyEnabled()
    if enabled == nil then
        Echo(string.format("Could not read the enabled modules in Saucy..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the enabled modules in Saucy..!!", LogPrefix))
        return false
    end

    if not enabled then
        Echo(string.format("Enable %s in Saucy before starting..!!", ModuleName), LogPrefix)
        LogInfo(string.format("%s Enable %s in Saucy before starting..!!", LogPrefix, ModuleName))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function TravelToSaucer(destination)
    TravelStarted = true
    local arrived = Teleport(destination, LoadTimeout)
    TravelStarted = false
    return arrived
end

function ReachDestination(destination, arrival)
    if not TravelWithRetry(destination, arrival, LogPrefix, { travel = TravelToSaucer, canContinue = CanTravel, attempts = 3, readyTimeout = LoadTimeout }) or not WaitForPlayer(LoadTimeout) or not InSaucer() or not CanStart() then
        Echo(string.format("Could not reach %s..!!", destination), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, destination))
        return false
    end

    return true
end

function NpcPosition(name)
    local npc = Entity.GetEntityByName(name)
    if npc and npc.Name == name then
        return npc.Position
    end

    return nil
end

function AtNpc(name)
    local position = NpcPosition(name)
    return position and GetDistanceToPoint(position.X, position.Y, position.Z) <= NpcRange
end

function MoveToNpc(name)
    if not InSaucer() or not CanStart() then
        Echo(string.format("Cannot start moving to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot start moving to %s..!!", LogPrefix, name))
        return false
    end

    if AtNpc(name) then
        return true
    end

    local deadline = os.time() + MoveTimeout
    local position = NpcPosition(name)
    while InSaucer() and CanStart() and os.time() < deadline and (not position or not IPC.vnavmesh.IsReady()) do
        Wait(PollSeconds)
        position = NpcPosition(name)
    end

    if not position or not InSaucer() or not CanStart() or not IPC.vnavmesh.IsReady() or os.time() >= deadline then
        Echo(string.format("Cannot find %s or navigation is unavailable..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot find %s or navigation is unavailable..!!", LogPrefix, name))
        return false
    end

    local startBy = os.time() + PathStartTimeout
    Moving = true
    PathfindAndMoveTo(position.X, position.Y, position.Z, false)
    while InSaucer() and os.time() < deadline and not AtNpc(name) do
        if name == Broker and BrokerStarted then
            break
        end

        if os.time() >= startBy and not PathfindInProgress() and not PathIsRunning() then
            break
        end

        Wait(PollSeconds)
    end

    StopMoving()

    -- Saucy can start the broker dialogue as soon as the character is in range.
    if name == Broker then
        local readyBy = os.time() + LoadTimeout
        while InSaucer() and AtNpc(name) and not BrokerStarted and not DialogueOpen() and not IsPlayerAvailable() and os.time() < readyBy do
            Wait(PollSeconds)
        end

        if BrokerStarted or (InSaucer() and AtNpc(name) and (DialogueOpen() or IsPlayerAvailable())) then
            return true
        end
    end

    if not InSaucer() or not AtNpc(name) or not WaitForPlayer(LoadTimeout) or not CanStart() then
        Echo(string.format("Could not reach %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, name))
        return false
    end

    return true
end

--------------------
--    Dialogue    --
--------------------

function StartDialogue(name)
    if not HasTarget(name) then
        if not Target(name, nil, nil, false) then
            Echo(string.format("Could not target %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Could not target %s..!!", LogPrefix, name))
            return false
        end

        OwnedTarget = name
        TargetId    = Entity.Target and Entity.Target.EntityId
    end

    local id = Entity.Target and Entity.Target.EntityId
    if not id or not InSaucer() or not CanStart() or not AtNpc(name) or not HasTarget(name, false, id) then
        Echo(string.format("Cannot interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot interact with %s..!!", LogPrefix, name))
        return false
    end

    ActiveNpc = name
    if not Interact(name) then
        Echo(string.format("Could not interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, name))
        return false
    end

    return true
end

-- Saucy leaves the broker menu open when there is no ticket left to buy.
function CloseStalledDialogue()
    local window = (IsAddonReady("Talk") and "Talk") or (IsAddonReady("SelectString") and "SelectString") or nil
    if window ~= StalledWindow then
        StalledWindow = window
        StalledAt     = os.time()
    elseif window and os.time() - StalledAt >= RewardDelay then
        Execute(string.format("/callback %s true %d", window, window == "Talk" and 0 or -1))
        StalledAt = os.time()
    end
end

-------------------
--    Tickets    --
-------------------

function AtBoard()
    local position = InSaucer() and NpcPosition(Cashier)
    return position and GetDistanceToPoint(position.X, position.Y, position.Z) <= BoardRange
end

function OnChatMessage()
    if not ActiveNpc or not TriggerData or type(TriggerData.message) ~= "string" then
        return
    end

    local sender  = TriggerData.sender
    local message = TriggerData.message
    if ActiveNpc == Cashier and sender == Cashier then
        if message:find("Where is your Jumbo Cactpot ticket", 1, true) or message:find("winning number has yet to be announced", 1, true) or message:find("can no longer claim prizes", 1, true) then
            NoPrize = true
        elseif message:find("please accept this consolation prize", 1, true) or message:find("Congratulations! You have won", 1, true) then
            PrizeSeen = true
        end
    elseif sender == Broker then
        BrokerStarted = true
        if message:find("early for the drawing", 1, true) then
            EarlyDrawing = true
        elseif message:find("wait till we announce the winning number", 1, true) then
            DrawingClosed = true
        end
    elseif (ActiveNpc == Broker or BrokerStarted) and (not sender or sender == "") and message:match("^You use %d+ MGP to purchase a Jumbo Cactpot ticket with the numbers %d%d%d%d%.") then
        PurchaseSeen = true
    end
end

function ClaimPrize()
    if not StartDialogue(Cashier) then
        return false
    end

    local deadline = os.time() + TicketTimeout
    local idleAt   = nil
    local listAt   = nil
    while InSaucer() and os.time() < deadline do
        if BrokerStarted and (PrizeSeen or NoPrize) then
            return true
        end

        if not IsAddonReady("LotteryWeeklyRewardList") then
            listAt = nil
        elseif not listAt then
            listAt = os.time()
        elseif os.time() - listAt >= RewardDelay then
            Execute("/callback LotteryWeeklyRewardList true -1")
            listAt = nil
        end

        if (PrizeSeen or NoPrize) and not DialogueOpen() and IsPlayerAvailable() then
            idleAt = idleAt or os.time()
            if os.time() - idleAt >= RewardDelay then
                return true
            end
        else
            idleAt = nil
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm the Cactpot Cashier result..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the Cactpot Cashier result..!!", LogPrefix))
    return false
end

function PurchaseTickets()
    if not BrokerStarted and not MoveToNpc(Broker) then
        return false
    end

    if not BrokerStarted then
        Wait(BrokerDelay)
    end

    if not BrokerStarted and not DialogueOpen() and not StartDialogue(Broker) then
        return false
    end

    local deadline = os.time() + TicketTimeout
    while InSaucer() and os.time() < deadline do
        CloseStalledDialogue()

        if not DialogueOpen() and IsPlayerAvailable() then
            if PurchaseSeen and DrawingClosed then
                return true
            end

            if EarlyDrawing and not PurchaseSeen then
                Echo(string.format("Jumbo Cactpot tickets are already awaiting the drawing..!!"), LogPrefix)
                LogInfo(string.format("%s Jumbo Cactpot tickets are already awaiting the drawing..!!", LogPrefix))
                return true
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm Jumbo Cactpot purchases. Check the tickets before retrying..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm Jumbo Cactpot purchases. Check the tickets before retrying..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunJumboCactpot()
    if not DFGetQueueState or not CanTravel() or IsBetweenAreas() or DialogueOpen() then
        Echo(string.format("Finish any duty, queue or dialogue before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish any duty, queue or dialogue before starting..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not PrepareCactpot() or not ReachDestination("The Gold Saucer", GoldSaucer) then
        return false
    end

    if not ReachDestination("Cactpot Board", AtBoard) or not MoveToNpc(Cashier) or not ClaimPrize() then
        return false
    end

    return PurchaseTickets()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("JumboCactpot script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s JumboCactpot script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunJumboCactpot())

--============================== END =============================--
