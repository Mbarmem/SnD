--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.3
description: Occult Crescent - Approach the Forked Tower Teleportation Sigil and interact with it
plugin_dependencies:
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

LogPrefix = "[FTTeleport]"

----------------------------
--    State Management    --
----------------------------

StartZone   = nil
PathStarted = false
OwnedTarget = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout  = 30
MoveTimeout  = 60
StartTimeout = 5
StopTimeout  = 5
PollSeconds  = 0.1

-----------------
--    Sigil    --
-----------------

SigilName  = "Teleportation Sigil"
SigilRange = 3

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopSigilPath()
    if PathStarted and (PathIsRunning() or PathfindInProgress()) then
        PathStop()
    end
    PathStarted = false
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopSigilPath()
    if OwnedTarget and GetTargetName() == SigilName then
        ClearTarget()
    end
    OwnedTarget = false
end

-------------------
--    Prepare    --
-------------------

function CanApproach()
    local approaching = PathStarted and Player and Player.Available and IsPlayerMoving()
    return (IsPlayerAvailable() or approaching) and not IsBetweenAreas() and not IsDead() and not IsInCombat() and IsInZone(StartZone)
end

function PrepareFTTeleport()
    if type(IsPlayerMoving) ~= "function" or not WaitForPlayer(LoadTimeout) or IsBetweenAreas() or IsDead() or IsInCombat() then
        Echo(string.format("Player unavailable before approaching the Teleportation Sigil..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before approaching the Teleportation Sigil..!!", LogPrefix))
        return false
    end

    if PathIsRunning() or PathfindInProgress() then
        Echo(string.format("Finish the current path before approaching the Teleportation Sigil..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the current path before approaching the Teleportation Sigil..!!", LogPrefix))
        return false
    end

    StartZone = GetZoneID()
    if not StartZone or StartZone == 0 then
        Echo(string.format("Could not identify the current zone..!!"), LogPrefix)
        LogInfo(string.format("%s Could not identify the current zone..!!", LogPrefix))
        return false
    end

    if GetTargetName() ~= SigilName then
        OwnedTarget = true
        if not Target(SigilName) or GetTargetName() ~= SigilName then
            Echo(string.format("Could not target the Teleportation Sigil..!!"), LogPrefix)
            LogInfo(string.format("%s Could not target the Teleportation Sigil..!!", LogPrefix))
            return false
        end
    end
    return true
end

----------------
--    Move    --
----------------

function SigilPosition()
    if not CanApproach() or GetTargetName() ~= SigilName then
        return nil
    end

    local position = Entity.Target and Entity.Target.Position
    if not position or not position.X or not position.Y or not position.Z then
        return nil
    end
    return position
end

function AtSigil(position)
    local player = GetPlayerPosition()
    return position ~= nil and player ~= nil and GetDistanceToPoint(position.X, player.Y, position.Z) <= SigilRange
end

function MoveToSigil()
    local deadline      = os.time() + MoveTimeout
    local startDeadline = nil
    while true do
        local position = SigilPosition()
        if not position then
            Echo(string.format("Lost the Teleportation Sigil or cannot approach it safely..!!"), LogPrefix)
            LogInfo(string.format("%s Lost the Teleportation Sigil or cannot approach it safely..!!", LogPrefix))
            return false
        end
        if AtSigil(position) then
            break
        end

        if os.time() >= deadline then
            Echo(string.format("Timed out moving to the Teleportation Sigil..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out moving to the Teleportation Sigil..!!", LogPrefix))
            return false
        end

        local moving = PathIsRunning() or PathfindInProgress()
        if not PathStarted then
            if moving then
                Echo(string.format("Another path started before moving to the Teleportation Sigil..!!"), LogPrefix)
                LogInfo(string.format("%s Another path started before moving to the Teleportation Sigil..!!", LogPrefix))
                return false
            end
            if IPC.vnavmesh.IsReady() then
                PathStarted   = PathfindAndMoveTo(position.X, position.Y, position.Z, false)
                if not PathStarted then
                    Echo(string.format("Could not start the path to the Teleportation Sigil..!!"), LogPrefix)
                    LogInfo(string.format("%s Could not start the path to the Teleportation Sigil..!!", LogPrefix))
                    return false
                end

                startDeadline = os.time() + StartTimeout
            end
        elseif not moving and os.time() >= startDeadline then
            Echo(string.format("The path did not reach the Teleportation Sigil..!!"), LogPrefix)
            LogInfo(string.format("%s The path did not reach the Teleportation Sigil..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    StopSigilPath()
    deadline = os.time() + StopTimeout
    while PathIsRunning() or PathfindInProgress() or not IsPlayerAvailable() do
        if os.time() >= deadline then
            Echo(string.format("Movement did not stop at the Teleportation Sigil..!!"), LogPrefix)
            LogInfo(string.format("%s Movement did not stop at the Teleportation Sigil..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end
    return true
end

----------------
--    Main    --
----------------

function RunFTTeleport()
    if not PrepareFTTeleport() or not MoveToSigil() then
        return false
    end

    if not AtSigil(SigilPosition()) then
        Echo(string.format("Teleportation Sigil unavailable or out of range..!!"), LogPrefix)
        LogInfo(string.format("%s Teleportation Sigil unavailable or out of range..!!", LogPrefix))
        return false
    end
    if not Interact(SigilName, 1, PollSeconds) then
        Echo(string.format("Could not interact with the Teleportation Sigil..!!"), LogPrefix)
        LogInfo(string.format("%s Could not interact with the Teleportation Sigil..!!", LogPrefix))
        return false
    end
    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("FTTeleport script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s FTTeleport script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunFTTeleport())

--============================== END =============================--
