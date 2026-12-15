--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Mini Cactpot - Play remaining daily tickets with Saucy
plugin_dependencies:
- Lifestream
- Saucy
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

LogPrefix = "[MiniCactpot]"

----------------------------
--    State Management    --
----------------------------

Moving        = false
TravelStarted = false
OwnedTarget   = nil
TargetId      = nil
ActiveNpc     = nil
LimitReached  = false
LastTicket    = false
NotEnoughMgp  = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 60
PathStartTimeout = 5
TicketTimeout    = 120
PollSeconds      = 0.2

-----------------------
--    Gold Saucer    --
-----------------------

GoldSaucer = 144
ModuleName = "MiniCactpot"
NpcRange   = 3
Broker     = "Mini Cactpot Broker"
BrokerSpot = { X = -50, Y = 1, Z = 22 }
Aetheryte  = { X = -1, Y = 3, Z = -1 }
JumpRange  = 8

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

function MoveToNpc(name, fallback)
    if not InSaucer() or not CanStart() then
        Echo(string.format("Cannot start moving to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot start moving to %s..!!", LogPrefix, name))
        return false
    end

    if AtNpc(name) then
        return true
    end

    local deadline = os.time() + MoveTimeout
    local position = NpcPosition(name) or fallback
    while InSaucer() and CanStart() and os.time() < deadline and (not position or not IPC.vnavmesh.IsReady()) do
        Wait(PollSeconds)
        position = NpcPosition(name) or fallback
    end

    if not position or not InSaucer() or not CanStart() or not IPC.vnavmesh.IsReady() or os.time() >= deadline then
        Echo(string.format("Cannot find %s or navigation is unavailable..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot find %s or navigation is unavailable..!!", LogPrefix, name))
        return false
    end

    local startBy = os.time() + PathStartTimeout
    local jumped  = false
    Moving = true
    PathfindAndMoveTo(position.X, position.Y, position.Z, false)
    while InSaucer() and os.time() < deadline and not AtNpc(name) do
        if not jumped and PathIsRunning() and GetDistanceToPoint(Aetheryte.X, Aetheryte.Y, Aetheryte.Z) <= JumpRange then
            jumped = true
            ExecuteGeneralAction(CharacterAction.GeneralActions.jump)
        end

        if os.time() >= startBy and not PathfindInProgress() and not PathIsRunning() then
            break
        end

        Wait(PollSeconds)
    end

    StopMoving()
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

-------------------
--    Tickets    --
-------------------

function OnChatMessage()
    if ActiveNpc ~= Broker or not TriggerData or TriggerData.sender ~= Broker or type(TriggerData.message) ~= "string" then
        return
    end

    local message = TriggerData.message
    if message:find("lack the points to play", 1, true) then
        NotEnoughMgp = true
    elseif message:find("only purchase three Mini Cactpot tickets a day", 1, true) then
        LimitReached = true
    elseif message:find("hope to see you again tomorrow", 1, true) or message:find("more to be won on the morrow", 1, true) then
        LastTicket = true
    end
end

function PlayTickets()
    if not StartDialogue(Broker) then
        return false
    end

    local deadline = os.time() + TicketTimeout
    while InSaucer() and os.time() < deadline do
        if NotEnoughMgp then
            Echo(string.format("Not enough MGP to play Mini Cactpot..!!"), LogPrefix)
            LogInfo(string.format("%s Not enough MGP to play Mini Cactpot..!!", LogPrefix))
            return false
        end

        if (LimitReached or LastTicket) and not DialogueOpen() and IsPlayerAvailable() then
            ActiveNpc = nil
            if LimitReached then
                Echo(string.format("No Mini Cactpot tickets left today..!!"), LogPrefix)
                LogInfo(string.format("%s No Mini Cactpot tickets left today..!!", LogPrefix))
            end

            return true
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm the daily limit or final ticket. Check Saucy Mini Cactpot and broker dialogue..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the daily limit or final ticket. Check Saucy Mini Cactpot and broker dialogue..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunMiniCactpot()
    if not PrepareCactpot() or not ReachDestination("The Gold Saucer", GoldSaucer) then
        return false
    end

    if not MoveToNpc(Broker, BrokerSpot) then
        return false
    end

    return PlayTickets()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("MiniCactpot script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s MiniCactpot script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunMiniCactpot())

--============================== END =============================--
