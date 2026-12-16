--[=====[
[[SND Metadata]]
author: Mo
version: 1.0.3
description: BigFishCoordCapture - Log manually adjusted landing and casting coordinates for the listed BigFish spots
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  LandingWaitSeconds:
    description: Seconds to pause after dismounting, before the landing coordinate is recorded - move the character onto safe ground in this window.
    default: 15
    min: 5
    max: 120
  CastWaitSeconds:
    description: Seconds to pause after the landing coordinate is recorded, before the fishing coordinate is recorded - move the character to the actual casting spot, facing the water, in this window.
    default: 5
    min: 5
    max: 120

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LogPrefix          = "[BigFishCoordCapture]"
LandingWaitSeconds = Config.Get("LandingWaitSeconds")
CastWaitSeconds    = Config.Get("CastWaitSeconds")

----------------------------
--    State Management    --
----------------------------

Results       = {}
MountZone     = nil
MountReported = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout   = 90
TravelTimeout = 300
MoveTimeout   = 120
MountTimeout  = 10
StopTimeout   = 5
PollDelay     = 0.2
MinWait       = 5
MaxWait       = 120

---------------
--    Run    --
---------------

TravelAttempts = 3
SearchHeight   = 500
SearchRadius   = 50
ArrivalRange   = 3

---------------------
--    Locations    --
---------------------

Locations = {
    { name = "Moongripper",           zone = "Urqopacha",      zoneId = 1187, aetheryte = "Worlar's Echo", spotName = "Sunken Stars",       worldX = -57.21,  worldZ = 304.67 },
    { name = "Sprouting Perch",       zone = "Heritage Found", zoneId = 1191, aetheryte = "The Outskirts", spotName = "Outskirts Shallows", worldX = -144.75, worldZ = -770.15 },
    { name = "Shin Snuffler",         zone = "Yak T'el",       zoneId = 1189, aetheryte = "Iq Br'aax",     spotName = "Ankledeep",          worldX = -669.03, worldZ = 289.21 },
    { name = "Hwittayoanaan Cichlid", zone = "Shaaloani",      zoneId = 1190, aetheryte = "Mehwahhetsoan", spotName = "Niikwerepi",         worldX = 420.92,  worldZ = -708.28 },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function MovementIdle()
    return not PathfindInProgress() and not PathIsRunning() and not LifestreamIsBusy()
end

function DismountForCapture()
    if Dismount(MountTimeout) then
        MountZone = nil
        return true
    end

    if not MountReported then
        MountReported = true
        Echo(string.format("Could not dismount for coordinate capture..!!"), LogPrefix)
        LogInfo(string.format("%s Could not dismount for coordinate capture..!!", LogPrefix))
    end

    return false
end

function OnCleanup()
    if not MountZone then
        return
    end

    if not IsBetweenAreas() and IsInZone(MountZone) and IsMounted() and MovementIdle() and not IsDead() and not IsInCombat() then
        DismountForCapture()
    end

    MountZone = nil
end

-------------------
--    Prepare    --
-------------------

function ValidWindow(seconds)
    return type(seconds) == "number" and seconds >= MinWait and seconds <= MaxWait
end

function CanApproach()
    return CanTravel() and not PathfindInProgress() and not PathIsRunning()
end

function ReadyAtSpot(loc)
    return not IsBetweenAreas() and IsInZone(loc.zoneId) and IsPlayerAvailable() and not IsPlayerCasting() and CanApproach() and not LifestreamIsBusy()
end

function Coordinate(value)
    local number = tonumber(value)
    if number and math.abs(number) < math.huge then
        return number
    end

    return nil
end

function CapturePosition()
    local position = GetPlayerPosition()
    if not position or (type(position) ~= "userdata" and type(position) ~= "table") then
        return nil
    end

    ---@cast position +Vector3
    local x = Coordinate(position.X)
    local y = Coordinate(position.Y)
    local z = Coordinate(position.Z)
    if not x or not y or not z then
        return nil
    end

    return { x = x, y = y, z = z }
end

------------------
--    Travel    --
------------------

function TravelToZone(loc)
    local named    = loc.aetheryte and loc.aetheryte ~= ""
    local sameZone = IsInZone(loc.zoneId)
    if sameZone and not named and not loc.noMount then
        return true
    end

    local destination = named and loc.aetheryte or GetAetheryteName(loc.zoneId)
    if type(destination) ~= "string" or not destination:find("%S") or destination:find("%c") then
        Echo(string.format("Could not resolve an aetheryte for %s..!!", loc.zone), LogPrefix)
        LogInfo(string.format("%s Could not resolve an aetheryte for %s..!!", LogPrefix, loc.zone))
        return false
    end

    -- A named aetheryte or walking approach needs a fresh trip even in the same zone.
    local confirmed = not sameZone

    local function arrived()
        return confirmed and IsInZone(loc.zoneId)
    end

    local function travel(name)
        local success = Teleport(name, TravelTimeout, loc.zoneId)

        confirmed = confirmed or success
        return success
    end

    LogInfo(string.format("%s Travelling to %s for %s..!!", LogPrefix, destination, loc.spotName))

    local options = { attempts = TravelAttempts, readyTimeout = LoadTimeout, canContinue = CanApproach, travel = travel }
    if not TravelWithRetry(destination, arrived, LogPrefix, options) or not arrived() then
        Echo(string.format("Could not reach %s in %s..!!", destination, loc.zone), LogPrefix)
        LogInfo(string.format("%s Could not reach %s in %s..!!", LogPrefix, destination, loc.zone))
        return false
    end

    return true
end

function FlyToSpot(loc)
    if not WaitForPlayer(LoadTimeout) or IsBetweenAreas() or IsPlayerCasting() or not CanTravel() or not MovementIdle() then
        Echo(string.format("Cannot start travel to %s safely..!!", loc.spotName), LogPrefix)
        LogInfo(string.format("%s Cannot start travel to %s safely..!!", LogPrefix, loc.spotName))
        return false
    end

    if not TravelToZone(loc) then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not ReadyAtSpot(loc) or not WaitForNavMesh(LoadTimeout) or not ReadyAtSpot(loc) then
        Echo(string.format("Player or navigation unavailable in %s..!!", loc.zone), LogPrefix)
        LogInfo(string.format("%s Player or navigation unavailable in %s..!!", LogPrefix, loc.zone))
        return false
    end

    local point   = QueryMeshPointOnFloor(loc.worldX, SearchHeight, loc.worldZ, false, SearchRadius)
    local targetY = (type(point) == "userdata" or type(point) == "table") and Coordinate(point.Y)
    if not targetY then
        Echo(string.format("Could not find a landing height for %s..!!", loc.spotName), LogPrefix)
        LogInfo(string.format("%s Could not find a landing height for %s..!!", LogPrefix, loc.spotName))
        return false
    end

    if loc.noMount then
        if IsMounted() and not DismountForCapture() then
            return false
        end
    elseif not IsMounted() then
        MountZone = loc.zoneId

        if not Mount(nil, MountTimeout) then
            Echo(string.format("Could not mount for %s..!!", loc.spotName), LogPrefix)
            LogInfo(string.format("%s Could not mount for %s..!!", LogPrefix, loc.spotName))
            return false
        end
    end

    LogInfo(string.format("%s %s to %s for %s at (%.2f, %.2f)..!!", LogPrefix, loc.noMount and "Walking" or "Flying", loc.spotName, loc.name, loc.worldX, loc.worldZ))

    if not WaitForPlayer(LoadTimeout) or not ReadyAtSpot(loc) or IsMounted() ~= (not loc.noMount) or not MoveTo(loc.worldX, targetY, loc.worldZ, ArrivalRange, not loc.noMount, MoveTimeout) then
        Echo(string.format("Could not move to %s..!!", loc.spotName), LogPrefix)
        LogInfo(string.format("%s Could not move to %s..!!", LogPrefix, loc.spotName))
        return false
    end

    local stopped  = WaitUntil(MovementIdle, StopTimeout, PollDelay)
    local position = CapturePosition()
    if not stopped or not ReadyAtSpot(loc) or not position or DistanceBetween(position.x, position.y, position.z, loc.worldX, targetY, loc.worldZ) > ArrivalRange then
        Echo(string.format("Could not confirm arrival at %s..!!", loc.spotName), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival at %s..!!", LogPrefix, loc.spotName))
        return false
    end

    if not loc.noMount and not DismountForCapture() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not ReadyAtSpot(loc) or IsMounted() then
        Echo(string.format("Cannot start coordinate capture at %s..!!", loc.spotName), LogPrefix)
        LogInfo(string.format("%s Cannot start coordinate capture at %s..!!", LogPrefix, loc.spotName))
        return false
    end

    return true
end

-------------------
--    Capture    --
-------------------

-- Both adjustments are manual. Copy the logged coordinates into BigFish.lua.
function CaptureSpot(loc)
    Echo(string.format("%s: Move onto safe ground within %g seconds..!!", loc.name, LandingWaitSeconds), LogPrefix)
    LogInfo(string.format("%s %s: Move onto safe ground within %g seconds..!!", LogPrefix, loc.name, LandingWaitSeconds))
    Wait(LandingWaitSeconds)

    local landing = CapturePosition()
    if not landing or IsBetweenAreas() or not IsInZone(loc.zoneId) or IsMounted() then
        Echo(string.format("Could not capture the landing position for %s..!!", loc.name), LogPrefix)
        LogInfo(string.format("%s Could not capture the landing position for %s..!!", LogPrefix, loc.name))
        return false
    end

    LogInfo(string.format("%s Landing coordinate for %s: worldX = %.2f, worldZ = %.2f, worldY = %.2f..!!", LogPrefix, loc.name, landing.x, landing.z, landing.y))

    Echo(string.format("%s: Move to the casting spot and face the water within %g seconds..!!", loc.name, CastWaitSeconds), LogPrefix)
    LogInfo(string.format("%s %s: Move to the casting spot and face the water within %g seconds..!!", LogPrefix, loc.name, CastWaitSeconds))
    Wait(CastWaitSeconds)

    local fishing = CapturePosition()
    if not fishing or IsBetweenAreas() or not IsInZone(loc.zoneId) or IsMounted() then
        Echo(string.format("Could not capture the fishing position for %s..!!", loc.name), LogPrefix)
        LogInfo(string.format("%s Could not capture the fishing position for %s..!!", LogPrefix, loc.name))
        return false
    end

    LogInfo(string.format("%s Fishing coordinate for %s: fishX = %.2f, fishZ = %.2f, fishY = %.2f..!!", LogPrefix, loc.name, fishing.x, fishing.z, fishing.y))

    table.insert(Results, { name = loc.name, landing = landing, fishing = fishing })
    return true
end

----------------
--    Main    --
----------------

function RunBigFishCoordCapture()
    local missingTravel = type(GetAetheryteName) ~= "function" or type(Teleport) ~= "function" or type(TravelWithRetry) ~= "function" or type(CanTravel) ~= "function" or type(LifestreamAbort) ~= "function" or type(WaitForNavMesh) ~= "function"
    local missingMove   = type(GetPlayerPosition) ~= "function" or type(DistanceBetween) ~= "function" or type(QueryMeshPointOnFloor) ~= "function" or type(MoveTo) ~= "function" or type(Mount) ~= "function" or type(Dismount) ~= "function"
    if missingTravel or missingMove or type(WaitForPlayer) ~= "function" or type(WaitUntil) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not ValidWindow(LandingWaitSeconds) or not ValidWindow(CastWaitSeconds) then
        Echo(string.format("Set both capture windows to %d through %d seconds..!!", MinWait, MaxWait), LogPrefix)
        LogInfo(string.format("%s Set both capture windows to %d through %d seconds..!!", LogPrefix, MinWait, MaxWait))
        return false
    end

    for _, loc in ipairs(Locations) do
        if not FlyToSpot(loc) or not CaptureSpot(loc) then
            return false
        end
    end

    LogInfo(string.format("%s Captured %d/%d locations..!!", LogPrefix, #Results, #Locations))

    for _, result in ipairs(Results) do
        local landing = result.landing
        local fishing = result.fishing

        LogInfo(string.format('%s ["%s"] worldX = %.2f, worldZ = %.2f, worldY = %.2f..!!', LogPrefix, result.name, landing.x, landing.z, landing.y))
        LogInfo(string.format('%s ["%s"] fishX = %.2f, fishZ = %.2f, fishY = %.2f..!!', LogPrefix, result.name, fishing.x, fishing.z, fishing.y))
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("BigFishCoordCapture script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s BigFishCoordCapture script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunBigFishCoordCapture())

--============================== END =============================--
