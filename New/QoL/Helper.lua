--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.2
description: Helper - Display target, location and zone information
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  LocationInfo:
    description: Print player coordinates and the class or job ID together.
    default: false
  TargetInfo:
    description: Print the target name, coordinates and distance together.
    default: false
  ZoneInfo:
    description: Print the zone ID and aetheryte name together.
    default: false
  CurrentCoordinates:
    description: Print the current player coordinates.
    default: false
  TargetCoordinates:
    description: Print the current target coordinates.
    default: false
  TargetName:
    description: Print the current target name.
    default: false
  DistanceToTarget:
    description: Print the current distance to the target.
    default: false
  CurrentZoneID:
    description: Print the current zone ID.
    default: false
  ClassJobID:
    description: Print the current class or job ID.
    default: false
  AetheryteName:
    description: Print the current zone aetheryte name.
    default: false

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LocationInfo            = Config.Get("LocationInfo")
TargetInfo              = Config.Get("TargetInfo")
ZoneInfo                = Config.Get("ZoneInfo")
CurrentCoordinates      = Config.Get("CurrentCoordinates")
TargetCoordinates       = Config.Get("TargetCoordinates")
TargetName              = Config.Get("TargetName")
DistanceToTarget        = Config.Get("DistanceToTarget")
CurrentZoneID           = Config.Get("CurrentZoneID")
ClassJobID              = Config.Get("ClassJobID")
AetheryteName           = Config.Get("AetheryteName")
LogPrefix               = "[Helper]"

--=========================== FUNCTIONS ==========================--

-------------------
--    Details    --
-------------------

function IsFiniteNumber(value)
    return type(value) == "number" and value > -math.huge and value < math.huge
end

function HasCoordinates(position)
    return position and IsFiniteNumber(position.X) and IsFiniteNumber(position.Y) and IsFiniteNumber(position.Z)
end

function PrintCurrentCoordinates(position)
    if not HasCoordinates(position) then
        Echo(string.format("Current player position is not available..!!"), LogPrefix)
        LogInfo(string.format("%s Current player position is not available..!!", LogPrefix))
        return false
    end

    Echo(string.format("Current coordinates -> X=%.2f, Y=%.2f, Z=%.2f..!!", position.X, position.Y, position.Z), LogPrefix)
    LogInfo(string.format("%s Current coordinates -> X=%.2f, Y=%.2f, Z=%.2f..!!", LogPrefix, position.X, position.Y, position.Z))
    return true
end

function PrintClassJobId(jobId)
    if type(jobId) ~= "number" or not math.tointeger(jobId) or jobId <= 0 then
        Echo(string.format("Current class or job ID is not available..!!"), LogPrefix)
        LogInfo(string.format("%s Current class or job ID is not available..!!", LogPrefix))
        return false
    end

    Echo(string.format("Current class or job ID -> %d..!!", jobId), LogPrefix)
    LogInfo(string.format("%s Current class or job ID -> %d..!!", LogPrefix, jobId))
    return true
end

function PrintLocationInfo()
    local position = (LocationInfo or CurrentCoordinates) and GetPlayerPosition()
    local jobId = (LocationInfo or ClassJobID) and GetClassJobId()

    if LocationInfo then
        Echo(string.format("Location info..!!"), LogPrefix)
        LogInfo(string.format("%s Location info..!!", LogPrefix))
    end

    local success = true
    if (LocationInfo or CurrentCoordinates) and not PrintCurrentCoordinates(position) then
        success = false
    end

    if (LocationInfo or ClassJobID) and not PrintClassJobId(jobId) then
        success = false
    end

    return success
end

function PrintTargetInfo()
    local target = Entity and Entity.Target
    if not target then
        Echo(string.format("No valid target found..!!"), LogPrefix)
        LogInfo(string.format("%s No valid target found..!!", LogPrefix))
        return false
    end

    local name = (TargetInfo or TargetName or TargetCoordinates) and GetTargetName()
    local position = (TargetInfo or TargetCoordinates) and target.Position
    local distance = (TargetInfo or DistanceToTarget) and GetDistanceToTarget()
    if TargetInfo then
        Echo(string.format("Target info..!!"), LogPrefix)
        LogInfo(string.format("%s Target info..!!", LogPrefix))
    end

    local success = true
    if TargetInfo or TargetName then
        if type(name) == "string" and name:find("%S") then
            Echo(string.format("Target name -> %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Target name -> %s..!!", LogPrefix, name))
        else
            Echo(string.format("Target name is not available..!!"), LogPrefix)
            LogInfo(string.format("%s Target name is not available..!!", LogPrefix))
            success = false
        end
    end

    if TargetInfo or TargetCoordinates then
        if not HasCoordinates(position) then
            Echo(string.format("Target coordinates are not available..!!"), LogPrefix)
            LogInfo(string.format("%s Target coordinates are not available..!!", LogPrefix))
            return false
        end

        if not TargetInfo and not TargetName and type(name) == "string" and name:find("%S") then
            Echo(string.format("Target coordinates [%s] -> X=%.2f, Y=%.2f, Z=%.2f..!!", name, position.X, position.Y, position.Z), LogPrefix)
            LogInfo(string.format("%s Target coordinates [%s] -> X=%.2f, Y=%.2f, Z=%.2f..!!", LogPrefix, name, position.X, position.Y, position.Z))
        else
            Echo(string.format("Target coordinates -> X=%.2f, Y=%.2f, Z=%.2f..!!", position.X, position.Y, position.Z), LogPrefix)
            LogInfo(string.format("%s Target coordinates -> X=%.2f, Y=%.2f, Z=%.2f..!!", LogPrefix, position.X, position.Y, position.Z))
        end
    end

    if TargetInfo or DistanceToTarget then
        if not IsFiniteNumber(distance) or distance < 0 then
            Echo(string.format("Distance to target is not available..!!"), LogPrefix)
            LogInfo(string.format("%s Distance to target is not available..!!", LogPrefix))
            return false
        end

        Echo(string.format("Distance to target -> %.2f..!!", distance), LogPrefix)
        LogInfo(string.format("%s Distance to target -> %.2f..!!", LogPrefix, distance))
    end

    return success
end

function PrintZoneInfo()
    local state = Svc and Svc.ClientState
    local zoneId = state and math.tointeger(state.TerritoryType) and GetZoneID()
    if type(zoneId) ~= "number" or not math.tointeger(zoneId) or zoneId <= 0 then
        Echo(string.format("Current zone ID is not available..!!"), LogPrefix)
        LogInfo(string.format("%s Current zone ID is not available..!!", LogPrefix))
        return false
    end

    local name = (ZoneInfo or AetheryteName) and Excel and Excel.GetRow and GetAetheryteName(zoneId)

    if ZoneInfo then
        Echo(string.format("Zone info..!!"), LogPrefix)
        LogInfo(string.format("%s Zone info..!!", LogPrefix))
    end

    if ZoneInfo or CurrentZoneID then
        Echo(string.format("Current zone ID -> %d..!!", zoneId), LogPrefix)
        LogInfo(string.format("%s Current zone ID -> %d..!!", LogPrefix, zoneId))
    end

    if ZoneInfo or AetheryteName then
        if type(name) ~= "string" or not name:find("%S") or name == "nil" then
            Echo(string.format("Current zone aetheryte name is not available..!!"), LogPrefix)
            LogInfo(string.format("%s Current zone aetheryte name is not available..!!", LogPrefix))
            return false
        end

        Echo(string.format("Current aetheryte name -> %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Current aetheryte name -> %s..!!", LogPrefix, name))
    end

    return true
end

----------------
--    Main    --
----------------

function RunHelper()
    local location = LocationInfo or CurrentCoordinates or ClassJobID
    local target = TargetInfo or TargetName or TargetCoordinates or DistanceToTarget
    local zone = ZoneInfo or CurrentZoneID or AetheryteName
    if not location and not target and not zone then
        Echo(string.format("No helper actions enabled. Script stopped..!!"), LogPrefix)
        LogInfo(string.format("%s No helper actions enabled. Script stopped..!!", LogPrefix))
        return false
    end

    if type(GetPlayerPosition) ~= "function" or type(GetClassJobId) ~= "function" or type(GetTargetName) ~= "function" or type(GetDistanceToTarget) ~= "function" or type(GetZoneID) ~= "function" or type(GetAetheryteName) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    local success = true
    if location and not PrintLocationInfo() then
        success = false
    end

    if target and not PrintTargetInfo() then
        success = false
    end

    if zone and not PrintZoneInfo() then
        success = false
    end

    return success
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Helper script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Helper script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunHelper())

--============================== END =============================--
