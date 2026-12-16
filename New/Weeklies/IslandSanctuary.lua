--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.6
description: Island Sanctuary - Visit the workshop, granary, pasture, garden, Furball and exporter
plugin_dependencies:
- Lifestream
- visland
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

LogPrefix = "[IslandSanctuary]"

----------------------------
--    State Management    --
----------------------------

CollectionStarted = false
RestoreReported   = false
ReleaseReported   = false
AdvanceOwned      = false
RouteOwned        = false
RouteReported     = false
MountOwned        = false
MountReported     = false
ActiveNpc         = nil
TargetId          = nil
TargetPosition    = nil
TargetOwned       = false
MenuOwned         = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout       = 90
MoveTimeout       = 120
MountTimeout      = 10
RouteStartTimeout = 10
RouteTimeout      = 120
RouteStopTimeout  = 10
MenuTimeout       = 15
MenuDelay         = 1
RetryDelay        = 4
PollDelay         = 0.2

---------------
--    Run    --
---------------

Collection      = "Weeklies"
WaitPlugins     = { "TextAdvance", "Lifestream", "visland", "vnavmesh" }
IslandCommand   = "Island"
TravelAttempts  = 3
MountRange      = 20
InteractRange   = 5
MoveRange       = 3
SpotRange       = 2

---------------------
--    Locations    --
---------------------

Locations = {
    sanctuary = {
        zoneId = 1055,

        workshop = {
            name      = "Tactful Taskmaster",
            x         = -276.26,
            y         = 39.99,
            z         = 229.72,
            addonName = "MJICraftSchedule",
        },

        granary = {
            name      = "Excitable Explorer",
            x         = -263.72,
            y         = 39.99,
            z         = 234.39,
            addonName = "MJIGatheringHouse",
        },

        ranch = {
            name      = "Creature Comforter",
            x         = -269.83,
            y         = 55.20,
            z         = 134.26,
            addonName = "MJIAnimalManagement",
        },

        garden = {
            name      = "Produce Producer",
            x         = -256.24,
            y         = 55.19,
            z         = 134.87,
            addonName = "MJIFarmManagement",
        },

        furball = {
            name   = "Felicitous Furball",
            x      = -272.83,
            y      = 41.05,
            z      = 210.90,
            option = 2,
        },

        export = {
            name      = "Enterprising Exporter",
            x         = -266.32,
            y         = 41.01,
            z         = 207.90,
            addonName = "MJIDisposeShop",
        },
    },
}

Visits = {
    Locations.sanctuary.workshop,
    Locations.sanctuary.granary,
    Locations.sanctuary.ranch,
    Locations.sanctuary.garden,
    Locations.sanctuary.furball,
    Locations.sanctuary.export,
}

PathToFurball = "H4sIAAAAAAAACu1WTY/TMBD9K5XPIYodO4lzQ2VbFbRL2S0qLOLgEreJlHiK44BWVf874yT7UeDAFbW+eN6TPfM8ebJzIDeq0SQnS+XKyuwmWwvNZK5sYbSdOJjMOrtRdU0CMrfQ7XHlR7PzkS6QmwEUJI8Ccq1Mp+o+XCm7026O+bRdON305Fo97KEyriX5lwNZQlu5CgzJD+QTyV8xIcNMsiQNyGeSCxFSiQPRPckpj8JYCkGPCMHoxRvkIiECcquKqsOEcegFwA/daONIzoL+MNvKoDRnOx2QhXHaqm9uXbnyvU8QnXJjD8gp+5vKyJdBef18388oqS3h5+MmXItytqpuX9TsE9CAXDXg9GNtbMsYvu5XjOBDp1v3Mr7T34f2wmak7xzsp2CKURky76q6nkLnj47oFjqnn88zLZWbQtMo3wxPeL1rVblnoR7NwJ4m9eSqavR1ewKvVn82A5uwaJelMg6ap6T+C5DcdHWNxumtgOZaPexRlpR+ww0U+mm1B29hg+mOwV/cEcmQpVzwviIXYcwzniaDO5IoTGQiL+44X3dkYUoFZYM7WJgyyTgf3JElIac0yy53x7m6I8G7I2JcDO7Akn4M7mAxviw0SsTFHWfsjjiVcTK4g44vO6MY8Zj/86OC4PLL8d8a4+vxFx+sRHEGCwAA"

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if RunCollection then
        Echo(string.format("Finish the active collection run before starting IslandSanctuary..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the active collection run before starting IslandSanctuary..!!", LogPrefix))
        return false
    end

    CollectionStarted = true

    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins, timeout = LoadTimeout })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function OnIsland()
    return not IsBetweenAreas() and IsInZone(Locations.sanctuary.zoneId)
end

function RouteIdle()
    return IsVislandRouteRunning() == false and IsVislandRoutePaused() == false
end

function StopIslandRoute()
    if not RouteOwned then
        return true
    end

    if not RouteIdle() then
        VislandRouteStop()
    end

    if WaitUntil(RouteIdle, RouteStopTimeout, PollDelay) then
        RouteOwned = false
        return true
    end

    if not RouteReported then
        RouteReported = true
        Echo(string.format("Could not confirm the Furball route stopped..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the Furball route stopped..!!", LogPrefix))
    end

    return false
end

function NpcSelected()
    return ActiveNpc and TargetId and OnIsland() and HasTarget(ActiveNpc.name, false, TargetId, TargetPosition)
end

function ReleaseNpc()
    local closed = true

    if MenuOwned and NpcSelected() then
        local deadline = os.time() + MenuTimeout
        while NpcSelected() and not IsAddonReady("SelectYesno") and not IsAddonReady("SelectIconString") do
            local addon = ActiveNpc.addonName
            if not addon or not IsAddonReady(addon) then
                addon = IsAddonReady("SelectString") and "SelectString" or nil
            end

            if not addon and not IsAddonReady("Talk") and not IsOccupiedInQuestEvent() and IsPlayerAvailable() then
                break
            end

            if os.time() >= deadline then
                closed = false
                break
            end

            if addon then
                Execute(string.format("/callback %s true -1", addon))

                if ActiveNpc == Locations.sanctuary.workshop then
                    Wait(MenuDelay)
                elseif not WaitUntil(function() return not NpcSelected() or not IsAddonReady(addon) end, math.max(0, deadline - os.time()), PollDelay) then
                    closed = false
                    break
                end
            elseif IsAddonReady("Talk") then
                Execute("/callback Talk true 0")
            end

            Wait(PollDelay)
        end
    end

    if TargetOwned and ActiveNpc and OnIsland() and HasTarget(ActiveNpc.name) then
        ClearTarget()
    end

    local npc = ActiveNpc

    MenuOwned      = false
    TargetOwned    = false
    TargetId       = nil
    TargetPosition = nil
    ActiveNpc      = nil

    if not closed then
        Echo(string.format("Could not close the menu for %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not close the menu for %s..!!", LogPrefix, npc.name))
        return false
    end

    return true
end

function LeaveMount()
    if Dismount(MountTimeout) then
        MountOwned = false
        return true
    end

    if not MountReported then
        MountReported = true
        Echo(string.format("Could not dismount on the island..!!"), LogPrefix)
        LogInfo(string.format("%s Could not dismount on the island..!!", LogPrefix))
    end

    return false
end

function RestoreRun()
    local restored = true

    if AdvanceOwned then
        AdvanceOwned = not HasPlugin("TextAdvance") or not TextAdvanceSetControl(LogPrefix, false)

        if AdvanceOwned then
            restored = false

            if not ReleaseReported then
                ReleaseReported = true
                Echo(string.format("Could not release TextAdvance control..!!"), LogPrefix)
                LogInfo(string.format("%s Could not release TextAdvance control..!!", LogPrefix))
            end
        end
    end

    if CollectionStarted then
        CollectionStarted = not EndCollection()

        if CollectionStarted then
            restored = false

            if not RestoreReported then
                RestoreReported = true
                Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
                LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
            end
        end
    end

    return restored
end

function OnCleanup()
    StopIslandRoute()
    ReleaseNpc()

    if MountOwned and IsMounted() and not RouteOwned and OnIsland() and not IsDead() and not IsInCombat() and RouteIdle() and not PathIsRunning() and not PathfindInProgress() then
        LeaveMount()
    end

    RestoreRun()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function MovementIdle()
    return RouteIdle() and not PathIsRunning() and not PathfindInProgress() and not LifestreamIsBusy()
end

function MenuOpen()
    if IsOccupiedInQuestEvent() or IsAddonReady("SelectString") or IsAddonReady("SelectYesno") or IsAddonReady("SelectIconString") or IsAddonReady("Talk") then
        return true
    end

    for _, npc in ipairs(Visits) do
        if npc.addonName and IsAddonReady(npc.addonName) then
            return true
        end
    end

    return false
end

function ReadyOnIsland()
    return OnIsland() and IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsPlayerCasting() and MovementIdle() and not MenuOpen()
end

function EnableTextAdvance()
    if type(TextAdvanceIsEnabled) ~= "function" or type(TextAdvanceSetControl) ~= "function" or not HasPlugin("TextAdvance") then
        Echo(string.format("Check TextAdvance and refresh MoLib before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check TextAdvance and refresh MoLib before starting..!!", LogPrefix))
        return false
    end

    local enabled = TextAdvanceIsEnabled()
    if enabled == nil or (not enabled and not TextAdvanceSetControl(LogPrefix, false, 0)) then
        Echo(string.format("TextAdvance is unavailable or already controlled..!!"), LogPrefix)
        LogInfo(string.format("%s TextAdvance is unavailable or already controlled..!!", LogPrefix))
        return false
    end

    if not enabled then
        AdvanceOwned = true

        if not TextAdvanceSetControl(LogPrefix, true) then
            Echo(string.format("Could not acquire TextAdvance control..!!"), LogPrefix)
            LogInfo(string.format("%s Could not acquire TextAdvance control..!!", LogPrefix))
            return false
        end
    end

    return true
end

function CanEnterIsland()
    return CanTravel() and RouteIdle() and not PathIsRunning() and not PathfindInProgress() and not MenuOpen()
end

function EnterIsland()
    if not OnIsland() then
        local options = { attempts = TravelAttempts, readyTimeout = LoadTimeout, canContinue = CanEnterIsland }
        if not TravelWithRetry(IslandCommand, Locations.sanctuary.zoneId, LogPrefix, options) or not OnIsland() then
            Echo(string.format("Could not reach Island Sanctuary..!!"), LogPrefix)
            LogInfo(string.format("%s Could not reach Island Sanctuary..!!", LogPrefix))
            return false
        end
    end

    if not WaitForPlayer(LoadTimeout) or not WaitForNavMesh(LoadTimeout) or not ReadyOnIsland() then
        Echo(string.format("Player or navigation unavailable on Island Sanctuary..!!"), LogPrefix)
        LogInfo(string.format("%s Player or navigation unavailable on Island Sanctuary..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function DistanceToNpc(npc)
    return GetDistanceToPoint(npc.x, npc.y, npc.z)
end

function ApproachFurball(npc)
    if not WaitForPlayer(MountTimeout) or not ReadyOnIsland() or not IsMounted() then
        Echo(string.format("Cannot start the Furball route safely..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot start the Furball route safely..!!", LogPrefix))
        return false
    end

    RouteOwned = true
    VislandRouteStart(PathToFurball, false)

    local deadline = os.time() + RouteTimeout
    local startBy  = os.time() + RouteStartTimeout
    local started  = false
    while os.time() < deadline and OnIsland() and not IsDead() and not IsInCombat() do
        if DistanceToNpc(npc) <= InteractRange then
            break
        end

        if IsVislandRouteRunning() then
            started = true
        elseif started or os.time() >= startBy then
            break
        end

        Wait(PollDelay)
    end

    if not StopIslandRoute() then
        return false
    end

    if not OnIsland() or IsDead() or IsInCombat() or DistanceToNpc(npc) > MountRange then
        Echo(string.format("Could not reach %s with Visland..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s with Visland..!!", LogPrefix, npc.name))
        return false
    end

    return true
end

function ApproachNpc(npc)
    if not WaitForPlayer(LoadTimeout) or not ReadyOnIsland() then
        Echo(string.format("Cannot approach %s safely..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Cannot approach %s safely..!!", LogPrefix, npc.name))
        return false
    end

    if DistanceToNpc(npc) > MountRange then
        if not IsMounted() then
            MountOwned = true

            if not Mount(nil, MountTimeout) then
                Echo(string.format("Could not mount for %s..!!", npc.name), LogPrefix)
                LogInfo(string.format("%s Could not mount for %s..!!", LogPrefix, npc.name))
                return false
            end
        end

        if npc == Locations.sanctuary.furball and not ApproachFurball(npc) then
            return false
        end
    end

    if not WaitUntil(MovementIdle, RouteStopTimeout, PollDelay) or not WaitForPlayer(MountTimeout) or not ReadyOnIsland() then
        Echo(string.format("Movement unavailable near %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Movement unavailable near %s..!!", LogPrefix, npc.name))
        return false
    end

    if DistanceToNpc(npc) > InteractRange and not MoveTo(npc.x, npc.y, npc.z, MoveRange, false, MoveTimeout) then
        Echo(string.format("Could not move to %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not move to %s..!!", LogPrefix, npc.name))
        return false
    end

    if not WaitUntil(MovementIdle, RouteStopTimeout, PollDelay) or not OnIsland() or IsDead() or IsInCombat() or MenuOpen() or DistanceToNpc(npc) > InteractRange then
        Echo(string.format("Could not confirm arrival at %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival at %s..!!", LogPrefix, npc.name))
        return false
    end

    return LeaveMount()
end

------------------
--    Visits    --
------------------

-- The island can hold a second object with the same name, so the NPC must also stand at its known spot
function FindSelectedNpc(npc)
    local selected = Entity and Entity.Target
    if not selected or selected.Name ~= npc.name or not selected.IsTargetable then
        return nil
    end

    local entityId = selected.EntityId
    local position = selected.Position
    if not entityId or entityId == 0 or not position or GetDistance(position, Vector3(npc.x, npc.y, npc.z)) > SpotRange then
        return nil
    end

    return entityId, position
end

function SelectNpc(npc)
    ActiveNpc   = npc
    TargetOwned = FindSelectedNpc(npc) == nil

    local deadline = os.time() + MenuTimeout
    while OnIsland() do
        TargetId, TargetPosition = FindSelectedNpc(npc)
        if TargetId then
            return true
        end

        if os.time() >= deadline then
            return false
        end

        Execute(string.format("/target %s", npc.name))
        Wait(PollDelay)
    end

    return false
end

function StartVisit(npc)
    if not SelectNpc(npc) or not NpcSelected() or not ReadyOnIsland() then
        Echo(string.format("Could not target %s safely..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not target %s safely..!!", LogPrefix, npc.name))
        return false
    end

    MenuOwned = true

    if not InteractTarget(npc.name, TargetId, InteractRange, TargetPosition) then
        MenuOwned = false
        Echo(string.format("Could not interact with %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, npc.name))
        return false
    end

    return true
end

-- The game drops the target when a menu without its own window closes, so that visit ends with the menu
function VisitMenu(npc)
    local selected = false
    local deadline = os.time() + MenuTimeout
    local retryAt  = os.time() + RetryDelay
    while os.time() < deadline and OnIsland() and (NpcSelected() or (selected and not npc.addonName)) and not IsAddonReady("SelectYesno") and not IsAddonReady("SelectIconString") do
        if npc.addonName and IsAddonReady(npc.addonName) then
            Wait(MenuDelay)

            if NpcSelected() and IsAddonReady(npc.addonName) then
                return true
            end

            break
        end

        if MenuOpen() then
            retryAt = nil
        elseif retryAt and os.time() >= retryAt and ReadyOnIsland() then
            if not InteractTarget(npc.name, TargetId, InteractRange, TargetPosition) then
                break
            end

            retryAt = os.time() + RetryDelay
        end

        if not selected and IsAddonReady("SelectString") then
            selected = true
            Execute(string.format("/callback SelectString true %d", npc.option or 0))
        elseif selected and not npc.addonName and not MenuOpen() and IsPlayerAvailable() then
            return true
        end

        Wait(PollDelay)
    end

    Echo(string.format("Could not confirm the visit to %s..!!", npc.name), LogPrefix)
    LogInfo(string.format("%s Could not confirm the visit to %s..!!", LogPrefix, npc.name))
    return false
end

function VisitNpc(npc)
    LogInfo(string.format("%s Visiting %s..!!", LogPrefix, npc.name))

    if not ApproachNpc(npc) or not StartVisit(npc) or not VisitMenu(npc) or not ReleaseNpc() then
        return false
    end

    if not WaitForPlayer(MenuTimeout) or not ReadyOnIsland() then
        Echo(string.format("Could not resume after visiting %s..!!", npc.name), LogPrefix)
        LogInfo(string.format("%s Could not resume after visiting %s..!!", LogPrefix, npc.name))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunIslandSanctuary()
    local missingTravel = type(LifestreamAbort) ~= "function" or type(TravelWithRetry) ~= "function" or type(CanTravel) ~= "function" or type(WaitForPlayer) ~= "function" or type(WaitForNavMesh) ~= "function" or type(WaitUntil) ~= "function" or type(InteractTarget) ~= "function"
    local missingRoute  = type(IsVislandRouteRunning) ~= "function" or type(IsVislandRoutePaused) ~= "function" or type(VislandRouteStart) ~= "function" or type(VislandRouteStop) ~= "function"
    if missingTravel or missingRoute or type(StartCollection) ~= "function" or type(EndCollection) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not MovementIdle() then
        Echo(string.format("Finish active travel and Visland routes before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish active travel and Visland routes before starting..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not MovementIdle() or MenuOpen() or IsDead() or IsInCombat() or IsBetweenAreas() or IsPlayerCasting() then
        Echo(string.format("Check player readiness, movement and open menus before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, movement and open menus before starting..!!", LogPrefix))
        return false
    end

    if not EnableTextAdvance() or not EnterIsland() then
        return false
    end

    for _, npc in ipairs(Visits) do
        if not VisitNpc(npc) then
            return false
        end
    end

    return RestoreRun()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("IslandSanctuary script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s IslandSanctuary script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunIslandSanctuary())

--============================== END =============================--
