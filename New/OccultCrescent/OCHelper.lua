--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Occult Crescent - Automates CE farming in South Horn
plugin_dependencies:
- BOCCHI
- BossModReborn
- Lifestream
- RotationSolver
- visland
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  RunBuffs:
    description: Try buffs before each CE farm. Skip buffs if the crystal approach or dismount fails. Confirm the original phantom job after a buff attempt.
    default: true
  BuffMacro:
    description: The name of the macro used to apply job-specific buffs.
    default: "JobBuffs"
  RunTimeout:
    description: Maximum seconds for the buff macro. Set to 0 for no limit.
    default: 120
    min: 0
  RecoveryTimeout:
    description: Maximum seconds to wait for recovery. Set to 0 for unlimited combat, zoning and movement waits. Revival still has a 600-second limit at 0.
    default: 600
    min: 0
  RunChestsRoute:
    description: Run the Visland chest route after CE farming. Skip chests if conditions are unsafe or the route fails to start or finish.
    default: true
  VislandChestRoute:
    description: Route or path used to farm chests.
    default: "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"
[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

RunBuffs          = Config.Get("RunBuffs")
BuffMacro         = Config.Get("BuffMacro")
RunChestsRoute    = Config.Get("RunChestsRoute")
VislandChestRoute = Config.Get("VislandChestRoute")
LogPrefix         = "[OCHelper]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro    = nil
TravelStarted   = false
PathStarted     = false
RouteStarted    = false
RotationStarted = false
AiStarted       = false
FarmStarted     = false

-------------------
--    Timings    --
-------------------

RunTimeout      = Config.Get("RunTimeout")
RecoveryTimeout = Config.Get("RecoveryTimeout")

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 60
StopTimeout      = 5
StartTimeout     = 10
FarmTimeout      = 7200
RevivalTimeout   = 600
RouteTimeout     = 1200
PollSeconds      = 0.2
ActionDelay      = 1
FarmInterval     = 5
RouteInterval    = 3
TravelRetryDelay = 15

-----------------
--    Zones    --
-----------------

SouthHorn      = 1252
PhantomVillage = 1278
Crystal        = { x = 836.92, y = 73.12, z = -707.14 }
CrystalRange   = 3

----------------
--    Jobs    --
----------------

PhantomStatuses = {
    4242, 4358, 4359, 4360, 4361, 4362, 4363, 4364,
    4365, 4366, 4367, 4368, 4369, 4803, 4804, 4805,
    5328, 5329, 5330, 5331, 5332, 5333, 5334, 5335
}

InquiringMindBuffs = { 4233, 4239, 4244, 4799 }

-------------------
--    Plugins    --
-------------------

RotationStatus = "RotationSolverReborn.AutorotationActive"
BossNavigation = "BossMod.AI.IsNavigating"

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopFarm()
    if FarmStarted then
        Execute("/ochillegal off")
        FarmStarted = false
    end
    if RotationStarted then
        Execute("/rotation off")
        RotationStarted = false
    end
    if AiStarted then
        Execute("/bmrai off")
        AiStarted = false
    end
end

function StopCrystalPath()
    if PathStarted and (PathIsRunning() or PathfindInProgress()) then
        PathStop()
    end
    PathStarted = false
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    if CurrentMacro and IsMacroRunning(CurrentMacro) then
        StopRunningMacros(CurrentMacro)
        WaitForExistingMacro(CurrentMacro, { runTimeout = StopTimeout, pollInterval = PollSeconds }, LogPrefix)
    end
    CurrentMacro = nil

    StopFarm()
    StopCrystalPath()
    if TravelStarted and LifestreamIsBusy() then
        LifestreamAbort()
    end
    TravelStarted = false

    if RouteStarted then
        VislandRouteStop()
        RouteStarted = false
    end
end

-------------------
--    Prepare    --
-------------------

function PlayerReady()
    return IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsBetweenAreas() and not IsPlayerCasting() and DFGetQueueState() == "None" and (not IsBoundByDuty() or IsInZone(SouthHorn))
end

function MovementIdle()
    return not LifestreamIsBusy() and not PathIsRunning() and not PathfindInProgress() and not IsVislandRouteRunning() and not IsVislandRoutePaused()
end

function CombatPluginsIdle()
    return CallIpc(RotationStatus, { "bool" }) == false and CallIpc(BossNavigation, { "bool" }) == false
end

function NeedsRecovery()
    return IsBetweenAreas() or IsDead() or IsInCombat() or PathIsRunning() or PathfindInProgress()
end

function WaitForRecovery()
    if not NeedsRecovery() then
        return true
    end

    local deadline        = RecoveryTimeout > 0 and os.time() + RecoveryTimeout or nil
    local revivalDeadline = nil
    local combatReported  = false
    while NeedsRecovery() do
        if IsDead() then
            if not revivalDeadline then
                Echo(string.format("Waiting for revival before continuing..!!"), LogPrefix)
                LogInfo(string.format("%s Waiting for revival before continuing..!!", LogPrefix))
                revivalDeadline = deadline or os.time() + RevivalTimeout
            end
        elseif FarmStarted then
            return true
        else
            revivalDeadline = nil
            if IsInCombat() and not combatReported then
                Echo(string.format("Waiting for combat to end before continuing..!!"), LogPrefix)
                LogInfo(string.format("%s Waiting for combat to end before continuing..!!", LogPrefix))
                combatReported = true
            end
        end

        local limit = deadline or revivalDeadline
        if limit and os.time() >= limit then
            local timeout = RecoveryTimeout > 0 and RecoveryTimeout or RevivalTimeout
            Echo(string.format("OCHelper recovery timed out after %d seconds..!!", timeout), LogPrefix)
            LogInfo(string.format("%s OCHelper recovery timed out after %d seconds..!!", LogPrefix, timeout))
            return false
        end
        Wait(ActionDelay)
    end
    return true
end

function WaitForReadyPlayer()
    local available
    repeat
        if not WaitForRecovery() then
            return false
        end
        available = WaitForPlayer(LoadTimeout)
    until not NeedsRecovery()

    if not available then
        Echo(string.format("Timed out waiting for the player to become available..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the player to become available..!!", LogPrefix))
        return false
    end
    return true
end

function CanStartActivity()
    if not WaitForReadyPlayer() then
        return false
    end
    if not PlayerReady() then
        Echo(string.format("Leave other duties and queues and make sure the player is ready..!!"), LogPrefix)
        LogInfo(string.format("%s Leave other duties and queues and make sure the player is ready..!!", LogPrefix))
        return false
    end

    if not MovementIdle() then
        Echo(string.format("Finish the current trip or Visland route before starting OCHelper..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the current trip or Visland route before starting OCHelper..!!", LogPrefix))
        return false
    end

    if not CombatPluginsIdle() then
        Echo(string.format("Check that RotationSolver and BossMod AI are available and idle..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver and BossMod AI are available and idle..!!", LogPrefix))
        return false
    end

    if RunBuffs and (GetMacroRunState(BuffMacro) == "Unavailable" or IsMacroRunning(BuffMacro)) then
        Echo(string.format("Check the SND scheduler and make sure %s is idle..!!", BuffMacro), LogPrefix)
        LogInfo(string.format("%s Check the SND scheduler and make sure %s is idle..!!", LogPrefix, BuffMacro))
        return false
    end
    return true
end

function PrepareOCHelper()
    if type(RecoveryTimeout) ~= "number" or RecoveryTimeout < 0 or RecoveryTimeout % 1 ~= 0 then
        Echo(string.format("Set RecoveryTimeout to a whole number of seconds or zero..!!"), LogPrefix)
        LogInfo(string.format("%s Set RecoveryTimeout to a whole number of seconds or zero..!!", LogPrefix))
        return false
    end

    if RunBuffs then
        BuffMacro = type(BuffMacro) == "string" and BuffMacro:match("^%s*(.-)%s*$")
        if not BuffMacro or BuffMacro == "" or BuffMacro:lower() == "all" or BuffMacro:find('[%c"]') then
            Echo(string.format("Set BuffMacro to a valid SND macro name..!!"), LogPrefix)
            LogInfo(string.format("%s Set BuffMacro to a valid SND macro name..!!", LogPrefix))
            return false
        end

        if type(RunTimeout) ~= "number" or RunTimeout < 0 or RunTimeout % 1 ~= 0 then
            Echo(string.format("Set RunTimeout to a whole number of seconds or zero..!!"), LogPrefix)
            LogInfo(string.format("%s Set RunTimeout to a whole number of seconds or zero..!!", LogPrefix))
            return false
        end
    end

    if RunChestsRoute and (type(VislandChestRoute) ~= "string" or not VislandChestRoute:find("%S")) then
        Echo(string.format("Set VislandChestRoute before enabling chest farming..!!"), LogPrefix)
        LogInfo(string.format("%s Set VislandChestRoute before enabling chest farming..!!", LogPrefix))
        return false
    end

    if not TravelWithRetry or (RunBuffs and (not GetMacroRunState or not RunMacroAndWait or not WaitForExistingMacro)) then
        Echo(string.format("Refresh the MoLib dependency in SND before running OCHelper..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before running OCHelper..!!", LogPrefix))
        return false
    end
    return CanStartActivity()
end

----------------
--    Move    --
----------------

function TravelToOC(destination)
    if LifestreamIsBusy() then
        return false
    end

    TravelStarted = true
    local arrived = Teleport(destination)
    TravelStarted = false
    return arrived
end

function MoveToOC()
    while not IsInZone(SouthHorn) do
        if not WaitForRecovery() then
            return false
        end
        if IsInZone(SouthHorn) then
            return true
        end
        local entering    = IsInZone(PhantomVillage)
        local destination = entering and "EnterOC" or "Occult"

        local function arrived()
            return IsInZone(SouthHorn) or (not entering and IsInZone(PhantomVillage))
        end

        local function canContinue()
            return not arrived() and not NeedsRecovery()
        end

        local reached = TravelWithRetry(destination, arrived, LogPrefix, { travel = TravelToOC, canContinue = canContinue, attempts = 3, readyTimeout = LoadTimeout })
        if not reached and not arrived() and not NeedsRecovery() then
            if IsBoundByDuty() or IsInDutyQueue() then
                Echo(string.format("Could not continue travel to %s..!!", destination), LogPrefix)
                LogInfo(string.format("%s Could not continue travel to %s..!!", LogPrefix, destination))
                return false
            end
            LogDebug(string.format("%s Retrying travel to %s..!!", LogPrefix, destination))
            Wait(TravelRetryDelay)
        end
    end
    return true
end

function AtCrystal()
    local position = GetPlayerPosition()
    return position ~= nil and GetDistanceToPoint(Crystal.x, position.Y, Crystal.z) <= CrystalRange
end

function MoveToCrystal()
    local deadline = os.time() + MoveTimeout
    while not AtCrystal() do
        if not IsInZone(SouthHorn) or IsBetweenAreas() or IsDead() or IsInCombat() then
            StopCrystalPath()
            LogInfo(string.format("%s Crystal approach interrupted. Skipping buffs this cycle..!!", LogPrefix))
            return true, false
        end

        if os.time() >= deadline then
            StopCrystalPath()
            Echo(string.format("Timed out reaching the Knowledge Crystal. Skipping buffs this cycle..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out reaching the Knowledge Crystal. Skipping buffs this cycle..!!", LogPrefix))
            return true, false
        end

        if PathStarted and not PathIsRunning() and not PathfindInProgress() then
            PathStarted = false
        end
        if not PathStarted and IPC.vnavmesh.IsReady() then
            if PathIsRunning() or PathfindInProgress() then
                LogInfo(string.format("%s Another path started. Skipping buffs this cycle..!!", LogPrefix))
                return true, false
            end
            PathStarted = true
            PathfindAndMoveTo(Crystal.x, Crystal.y, Crystal.z, false)
            Wait(ActionDelay)
        end
        Wait(PollSeconds)
    end
    StopCrystalPath()

    local dismountDeadline = os.time() + StartTimeout
    while IsMounted() do
        if os.time() >= dismountDeadline or not IsInZone(SouthHorn) or NeedsRecovery() then
            Echo(string.format("Could not dismount at the Knowledge Crystal. Skipping buffs this cycle..!!"), LogPrefix)
            LogInfo(string.format("%s Could not dismount at the Knowledge Crystal. Skipping buffs this cycle..!!", LogPrefix))
            return true, false
        end
        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end
    return true, true
end

-----------------
--    Buffs    --
-----------------

function ReadPhantomJob()
    local current = nil
    for _, status in ipairs(PhantomStatuses) do
        if HasStatusId(status) then
            if current then
                return nil
            end
            current = status
        end
    end
    return current
end

function UseBuffs()
    if not RunBuffs then
        return true
    end
    if not IsInZone(SouthHorn) or NeedsRecovery() then
        return true
    end
    local canContinue, arrived = MoveToCrystal()
    if not canContinue then
        return false
    end
    if not arrived then
        return true
    end
    if not CanStartActivity() then
        return false
    end

    if not IsInZone(SouthHorn) or not AtCrystal() then
        LogInfo(string.format("%s No longer at the Knowledge Crystal. Skipping buffs this cycle..!!", LogPrefix))
        return true
    end
    local original = ReadPhantomJob()
    if not original then
        Echo(string.format("Check the active phantom job..!!"), LogPrefix)
        LogInfo(string.format("%s Check the active phantom job..!!", LogPrefix))
        return false
    end

    local previous = {}
    for _, status in ipairs(InquiringMindBuffs) do
        previous[status] = GetStatusTimeRemaining(status) or 0
    end

    CurrentMacro = BuffMacro
    local success, outcome = RunMacroAndWait(BuffMacro, { runTimeout = RunTimeout > 0 and RunTimeout or nil })
    CurrentMacro = nil
    LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, BuffMacro, outcome or "Unknown"))

    if IsMacroRunning(BuffMacro) then
        WaitForExistingMacro(BuffMacro, { runTimeout = StopTimeout, pollInterval = PollSeconds }, LogPrefix)
    end
    if GetMacroRunState(BuffMacro) == "Unavailable" or IsMacroRunning(BuffMacro) then
        Echo(string.format("Could not confirm that %s stopped. Check it at the Knowledge Crystal..!!", BuffMacro), LogPrefix)
        LogInfo(string.format("%s Could not confirm that %s stopped. Check it at the Knowledge Crystal..!!", LogPrefix, BuffMacro))
        return false
    end

    if not WaitForRecovery() or not MoveToOC() then
        return false
    end
    local deadline = os.time() + LoadTimeout
    while (not IsPlayerAvailable() or ReadPhantomJob() ~= original) and os.time() < deadline do
        if NeedsRecovery() or not IsInZone(SouthHorn) then
            if not WaitForRecovery() or not MoveToOC() then
                return false
            end
        end
        Wait(PollSeconds)
    end
    if not IsInZone(SouthHorn) or IsDead() or not IsPlayerAvailable() or ReadPhantomJob() ~= original then
        Echo(string.format("Check that the original phantom job was restored before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Check that the original phantom job was restored before farming..!!", LogPrefix))
        return false
    end

    if not success or outcome ~= "Completed" then
        Echo(string.format("%s did not complete (%s). Skipping buffs this cycle..!!", BuffMacro, outcome or "Unknown"), LogPrefix)
        LogInfo(string.format("%s %s did not complete (%s). Skipping buffs this cycle..!!", LogPrefix, BuffMacro, outcome or "Unknown"))
        return true
    end

    if BuffMacro:lower() == "jobbuffs" then
        for _, status in ipairs(InquiringMindBuffs) do
            if (GetStatusTimeRemaining(status) or 0) > previous[status] then
                return true
            end
        end
        Echo(string.format("No fresh Inquiring Mind buff detected. Continuing CE farming..!!"), LogPrefix)
        LogInfo(string.format("%s No fresh Inquiring Mind buff detected. Continuing CE farming..!!", LogPrefix))
    end
    return true
end

-------------------
--    Farming    --
-------------------

function StanceOff()
    if IsPlayerAvailable() and HasStatusId(91) then
        ExecuteAction(CharacterAction.Actions.defiance)
        Wait(ActionDelay)
    end
end

function StartFarm()
    if not CanStartActivity() then
        return false
    end
    if not IsInZone(SouthHorn) then
        return true, false
    end

    StanceOff()
    if not UseBuffs() or not CanStartActivity() then
        return false
    end
    if not IsInZone(SouthHorn) then
        return true, false
    end

    RotationStarted = true
    Execute("/rotation auto LowHP")
    AiStarted = true
    Execute("/bmrai on")
    FarmStarted = true
    Execute("/ochillegal on")
    LogInfo(string.format("%s Started CE farming in South Horn..!!", LogPrefix))

    local deadline = os.time() + FarmTimeout
    while IsInZone(SouthHorn) and os.time() < deadline do
        if IsDead() and not WaitForRecovery() then
            StopFarm()
            return false
        end
        if not IsInZone(SouthHorn) or os.time() >= deadline then
            break
        end
        StanceOff()
        Wait(FarmInterval)
    end

    StopFarm()
    Wait(FarmInterval)
    return true, IsInZone(SouthHorn)
end

------------------
--    Chests    --
------------------

function SkipChestRoute()
    VislandRouteStop()
    local deadline = os.time() + StopTimeout
    while IsVislandRouteRunning() or IsVislandRoutePaused() do
        if os.time() >= deadline then
            Echo(string.format("Visland did not stop the chest route. Check it before leaving South Horn..!!"), LogPrefix)
            LogInfo(string.format("%s Visland did not stop the chest route. Check it before leaving South Horn..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end
    RouteStarted = false
    return true
end

function ReadyAfterFarm()
    return PlayerReady() and MovementIdle() and CombatPluginsIdle() and (not RunBuffs or not IsMacroRunning(BuffMacro))
end

function RunVislandRoute()
    if not RunChestsRoute then
        return true
    end

    if not IsInZone(SouthHorn) or not ReadyAfterFarm() then
        Echo(string.format("Not ready for the chest route. Skipping chests this cycle..!!"), LogPrefix)
        LogInfo(string.format("%s Not ready for the chest route. Skipping chests this cycle..!!", LogPrefix))
        return true
    end

    RouteStarted = true
    VislandRouteStart(VislandChestRoute)
    local deadline = os.time() + StartTimeout
    while not IsVislandRouteRunning() do
        if os.time() >= deadline or not IsInZone(SouthHorn) then
            Echo(string.format("Visland did not start the route. Skipping chests this cycle..!!"), LogPrefix)
            LogInfo(string.format("%s Visland did not start the route. Skipping chests this cycle..!!", LogPrefix))
            return SkipChestRoute()
        end
        Wait(PollSeconds)
    end

    LogInfo(string.format("%s Started the Visland chest route..!!", LogPrefix))
    deadline = os.time() + RouteTimeout
    while IsVislandRouteRunning() or IsVislandRoutePaused() do
        if os.time() >= deadline or not IsInZone(SouthHorn) then
            Echo(string.format("Visland did not finish the route. Skipping remaining chests this cycle..!!"), LogPrefix)
            LogInfo(string.format("%s Visland did not finish the route. Skipping remaining chests this cycle..!!", LogPrefix))
            return SkipChestRoute()
        end
        Wait(RouteInterval)
    end
    RouteStarted = false
    return true
end

function FinishInstance()
    if not WaitForReadyPlayer() then
        return false
    end
    if not IsInZone(SouthHorn) then
        return true
    end

    ExecuteAction(CharacterAction.Actions.occultReturn)
    Wait(ActionDelay)
    local deadline = os.time() + LoadTimeout
    while IsPlayerCasting() or IsBetweenAreas() or not IsPlayerAvailable() do
        if NeedsRecovery() then
            if not WaitForRecovery() then
                return false
            end
            deadline = os.time() + LoadTimeout
        end
        if not IsInZone(SouthHorn) then
            return true
        end
        if os.time() >= deadline then
            Echo(string.format("Timed out waiting for Occult Return..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for Occult Return..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    if not IsInZone(SouthHorn) then
        return true
    end
    if not RunVislandRoute() then
        return false
    end

    deadline = os.time() + LoadTimeout
    while IsInZone(SouthHorn) and (not ReadyAfterFarm() or not CanLeaveInstance()) do
        if NeedsRecovery() then
            if not WaitForRecovery() then
                return false
            end
            deadline = os.time() + LoadTimeout
        elseif os.time() >= deadline then
            Echo(string.format("Timed out waiting to leave South Horn safely..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting to leave South Horn safely..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end

    if not IsInZone(SouthHorn) then
        return true
    end
    if not LeaveInstance() then
        Echo(string.format("Could not leave South Horn..!!"), LogPrefix)
        LogInfo(string.format("%s Could not leave South Horn..!!", LogPrefix))
        return false
    end

    deadline = os.time() + LoadTimeout
    while IsInZone(SouthHorn) or IsBetweenAreas() or not IsPlayerAvailable() do
        if NeedsRecovery() then
            if not WaitForRecovery() then
                return false
            end
            deadline = os.time() + LoadTimeout
        elseif os.time() >= deadline then
            Echo(string.format("Timed out leaving South Horn..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out leaving South Horn..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end
    return true
end

----------------
--    Main    --
----------------

function RunOCHelper()
    if not PrepareOCHelper() then
        return false
    end

    while true do
        if not IsInZone(SouthHorn) and not MoveToOC() then
            return false
        end
        local success, finish = StartFarm()
        if not success or (finish and not FinishInstance()) then
            return false
        end
        Wait(ActionDelay)
    end
end

--=========================== EXECUTION ==========================--

RunOCHelper()

--============================== END =============================--
