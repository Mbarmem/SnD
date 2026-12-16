--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.4
description: MGP - Play Triple Triad in Fortemps Manor until stopped, optionally pausing for retainer ventures.
plugin_dependencies:
- Lifestream
- Saucy
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  DoAutoRetainers:
    description: Check AutoRetainer between matches and visit the summoning bell for ready ventures. Disable to play continuously without AutoRetainer.
    default: true

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

DoAutoRetainers = Config.Get("DoAutoRetainers")
LogPrefix       = "[MGP]"

----------------------------
--    State Management    --
----------------------------

SaucyStarted  = false
PathStarted   = false
TravelStarted = false
BellOpened    = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
TravelTimeout    = 60
TravelRetryDelay = 15
MoveTimeout      = 60
StopTimeout      = 3
ChallengeTimeout = 30
MatchTimeout     = 300
MatchIdleSeconds = 3
RetainerTimeout  = 300
PollSeconds      = 0.5

-----------------
--    Zones    --
-----------------

Foundation = 418
Pillars    = 419
Manor      = 433

-------------------
--    Targets    --
-------------------

Guard          = "House Fortemps Guard"
Opponent       = "House Fortemps Manservant"
ManorExit      = "Manor Exit"
Bell           = "Summoning Bell"
Shard          = "Aethernet Shard"
NpcRange       = 3
ExitRange      = 2
BellRange      = 2
ShardRange     = 5
AetheryteRange = 7

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopTripleTriad()
    if SaucyStarted then
        SaucyStarted = false
        Execute("/saucy tt stop")
    end
end

function StopMGPPath()
    if PathStarted then
        PathStarted = false
        if PathfindInProgress() or PathIsRunning() then
            PathStop()
        end
    end
end

function CloseBell()
    if BellOpened and IsAddonReady("RetainerList") then
        Execute("/callback RetainerList true -1")
    end
end

function OnCleanup()
    StopTripleTriad()
    StopMGPPath()

    if TravelStarted then
        TravelStarted = false
        if LifestreamIsBusy() then
            LifestreamAbort()
        end
    end

    if BellOpened and HasPlugin("AutoRetainer") and ARIsBusy() == false then
        CloseBell()
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartActivity()
    if IsBoundByDuty() or DFGetQueueState() ~= "None" then
        Echo(string.format("Leave the duty or queue before farming MGP..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before farming MGP..!!", LogPrefix))
        return false
    end

    if IsPlayingMiniGame() or IsOccupiedSummoningBell() or IsAddonReady("RetainerList") then
        Echo(string.format("Finish the current minigame or retainer session first..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the current minigame or retainer session first..!!", LogPrefix))
        return false
    end

    if PathfindInProgress() or PathIsRunning() or LifestreamIsBusy() then
        Echo(string.format("Finish the current movement or teleport first..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the current movement or teleport first..!!", LogPrefix))
        return false
    end

    if not IsPlayerAvailable() or IsBetweenAreas() or IsDead() or IsInCombat() then
        Echo(string.format("Player unavailable for MGP farming..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable for MGP farming..!!", LogPrefix))
        return false
    end

    return true
end

function ReadVentures()
    if not DoAutoRetainers then
        return true, false
    end

    if not HasPlugin("AutoRetainer") then
        Echo(string.format("Enable AutoRetainer or turn off DoAutoRetainers..!!"), LogPrefix)
        LogInfo(string.format("%s Enable AutoRetainer or turn off DoAutoRetainers..!!", LogPrefix))
        return false
    end

    local busy = ARIsBusy()
    if busy and BellOpened then
        return true, true
    elseif busy then
        Echo(string.format("AutoRetainer is already busy. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s AutoRetainer is already busy. Leaving it running..!!", LogPrefix))
        return false
    end

    local ready = ARRetainersWaitingToBeProcessed()
    if busy == nil or ready == nil then
        Echo(string.format("Could not read AutoRetainer venture status..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read AutoRetainer venture status..!!", LogPrefix))
        return false
    end

    return true, ready
end

function PrepareMGP()
    if not LifestreamAbort or (DoAutoRetainers and not ARIsBusy) then
        Echo(string.format("Refresh the MoLib dependency in SND before farming MGP..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before farming MGP..!!", LogPrefix))
        return false
    end

    if not CanStartActivity() then
        return false
    end

    if not IsYesAlreadyRunning() then
        Echo(string.format("Enable YesAlready for the manor and Triple Triad prompts..!!"), LogPrefix)
        LogInfo(string.format("%s Enable YesAlready for the manor and Triple Triad prompts..!!", LogPrefix))
        return false
    end

    if not ReadVentures() then
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function Approach(name, range)
    if not CanStartActivity() then
        return false
    end

    if not Target(name) or not Entity.Target or not Entity.Target.Position then
        Echo(string.format("Could not target %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not target %s..!!", LogPrefix, name))
        return false
    end

    local position = Entity.Target.Position
    if not WaitForNavMesh(LoadTimeout) then
        Echo(string.format("Navigation is not ready near %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Navigation is not ready near %s..!!", LogPrefix, name))
        return false
    end

    local deadline = os.time() + MoveTimeout
    while GetDistanceToPoint(position.X, position.Y, position.Z) > range do
        if os.time() >= deadline or IsBetweenAreas() or IsDead() then
            StopMGPPath()
            Echo(string.format("Could not reach %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, name))
            return false
        end

        if not PathStarted then
            if not CanStartActivity() then
                return false
            end

            PathStarted = true
            PathfindAndMoveTo(position.X, position.Y, position.Z, false)
        end

        Wait(PollSeconds)
    end

    StopMGPPath()
    deadline = os.time() + StopTimeout
    while PathIsRunning() or PathfindInProgress() do
        if os.time() >= deadline then
            Echo(string.format("Movement did not stop near %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Movement did not stop near %s..!!", LogPrefix, name))
            return false
        end
        Wait(PollSeconds)
    end

    if not WaitForPlayer(StopTimeout) then
        Echo(string.format("Could not settle near %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not settle near %s..!!", LogPrefix, name))
        return false
    end

    return CanStartActivity()
end

function WaitForArrival(zoneId, target, deadline)
    deadline = deadline or os.time() + LoadTimeout
    while os.time() < deadline do
        if IsInZone(zoneId) and not IsBetweenAreas() and not LifestreamIsBusy() and IsPlayerAvailable() and Entity.GetEntityByName(target) then
            return true
        end

        Wait(PollSeconds)
    end

    return false
end

function TravelTo(destination, zoneId, target)
    local retrying = false
    while true do
        if not retrying or (not LifestreamIsBusy() and not IsBetweenAreas() and IsPlayerAvailable()) then
            if not CanStartActivity() then
                return false
            end

            if IsInZone(zoneId) and Entity.GetEntityByName(target) then
                return true
            end

            LogInfo(string.format("%s Travelling to %s..!!", LogPrefix, destination))
            local deadline = os.time() + TravelTimeout
            TravelStarted = true
            local travelled = Lifestream(destination, TravelTimeout)
            TravelStarted = false
            if travelled and WaitForArrival(zoneId, target, deadline) then
                return true
            end

            if not retrying then
                Echo(string.format("Could not confirm arrival at %s. Retrying when ready..!!", destination), LogPrefix)
                LogInfo(string.format("%s Could not confirm arrival at %s. Retrying when ready..!!", LogPrefix, destination))
                retrying = true
            end
        end

        Wait(TravelRetryDelay)
    end
end

function UseManorDoor(name, zoneId, target, range)
    if not Approach(name, range) then
        return false
    end

    if not Interact(name) then
        Echo(string.format("Could not interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, name))
        return false
    end

    if not WaitForArrival(zoneId, target) then
        Echo(string.format("Could not confirm arrival near %s..!!", target), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival near %s..!!", LogPrefix, target))
        return false
    end

    return true
end

function EnterManor()
    if IsInZone(Manor) then
        return true
    end

    if not IsInZone(Pillars) or not Entity.GetEntityByName(Guard) then
        if IsInZone(Pillars) and Entity.GetEntityByName(Shard) then
            if not Approach(Shard, ShardRange) then
                return false
            end
        else
            if not IsInZone(Foundation) and not TravelTo("Foundation", Foundation, "Aetheryte") then
                return false
            end

            if not Approach("Aetheryte", AetheryteRange) then
                return false
            end
        end

        if not TravelTo("The Last Vigil", Pillars, Guard) then
            return false
        end
    end

    return UseManorDoor(Guard, Manor, Opponent, NpcRange)
end

------------------------
--    Triple Triad    --
------------------------

function PlayMatch()
    if not Approach(Opponent, NpcRange) then
        return false
    end

    LogInfo(string.format("%s Starting Triple Triad..!!", LogPrefix))
    SaucyStarted = true
    Execute("/saucy tt play 1")
    Execute("/saucy tt go")

    if not Interact(Opponent) then
        Echo(string.format("Could not challenge %s..!!", Opponent), LogPrefix)
        LogInfo(string.format("%s Could not challenge %s..!!", LogPrefix, Opponent))
        return false
    end

    local deadline = os.time() + ChallengeTimeout
    while not IsPlayingMiniGame() do
        if os.time() >= deadline or not IsInZone(Manor) then
            Echo(string.format("Triple Triad did not start. Check Saucy and YesAlready..!!"), LogPrefix)
            LogInfo(string.format("%s Triple Triad did not start. Check Saucy and YesAlready..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    deadline = os.time() + MatchTimeout
    local idleSince = nil
    while os.time() < deadline do
        if not IsInZone(Manor) or IsDead() then
            break
        end

        if IsPlayingMiniGame() or IsOccupiedInQuestEvent() or not IsPlayerAvailable() then
            idleSince = nil
        else
            idleSince = idleSince or os.time()
            if os.time() - idleSince >= MatchIdleSeconds then
                StopTripleTriad()
                return true
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm the end of the Triple Triad match..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the end of the Triple Triad match..!!", LogPrefix))
    return false
end

---------------------
--    Retainers    --
---------------------

function ProcessRetainers()
    if not UseManorDoor(ManorExit, Pillars, Shard, ExitRange) or not Approach(Shard, ShardRange) then
        return false
    end

    if not TravelTo("The Jeweled Crozier", Pillars, Bell) or not Approach(Bell, BellRange) then
        return false
    end

    local success, ready = ReadVentures()
    if not success then
        return false
    end

    if not ready then
        return true
    end

    BellOpened = true
    if not Interact(Bell) then
        BellOpened = false
        Echo(string.format("Could not interact with the summoning bell..!!"), LogPrefix)
        LogInfo(string.format("%s Could not interact with the summoning bell..!!", LogPrefix))
        return false
    end

    local deadline = os.time() + RetainerTimeout
    while os.time() < deadline do
        local available, pending = ReadVentures()
        if not available then
            return false
        end

        if not pending then
            CloseBell()
            if not IsOccupiedSummoningBell() and not IsAddonReady("RetainerList") and IsPlayerAvailable() then
                BellOpened = false
                return true
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("AutoRetainer did not finish at the summoning bell..!!"), LogPrefix)
    LogInfo(string.format("%s AutoRetainer did not finish at the summoning bell..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunMGP()
    if not PrepareMGP() then
        return false
    end

    while true do
        if not EnterManor() then
            return false
        end

        local success, ready = ReadVentures()
        if not success then
            return false
        end

        if ready then
            if not ProcessRetainers() then
                return false
            end
        elseif not PlayMatch() then
            return false
        end
    end
end

--=========================== EXECUTION ==========================--

RunMGP()

--============================== END =============================--
