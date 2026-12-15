--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.6
description: Cosmic Exploration - Hunt red alerts with ICE
plugin_dependencies:
- Artisan
- AutoHook
- ICE
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Sinus Enabled:
    description: Enable Sinus in the zone rotation.
    default: true
  Phaenna Enabled:
    description: Enable Phaenna in the zone rotation.
    default: true
  Oizys Enabled:
    description: Enable Oizys in the zone rotation.
    default: true
  Auxesia Enabled:
    description: Enable Auxesia in the zone rotation.
    default: true
  Zone Wait:
    description: Seconds to scan each enabled zone. Announcements and active alerts can extend the visit.
    default: 180
    min: 10
    max: 3600

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

SinusEnabledConfig   = Config.Get("Sinus Enabled")
PhaennaEnabledConfig = Config.Get("Phaenna Enabled")
OizysEnabledConfig   = Config.Get("Oizys Enabled")
AuxesiaEnabledConfig = Config.Get("Auxesia Enabled")
ZoneWaitConfig       = Config.Get("Zone Wait")
LogPrefix            = "[RAHunter]"

----------------------------
--    State Management    --
----------------------------

TravelBlocked   = false
TravelMenuOwned = false
IceStopReported = false
IceState        = { started = false }

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

MenuTimeout        = 10
DialogueTimeout    = 20
WindowTimeout      = 5
DefaultZoneWait    = 180
MinimumZoneWait    = 10
AlertPollDelay     = 6
ZonePollDelay      = 11
TravelTimeout      = 120
ReturnTimeout      = 60
TargetPollDelay    = 0.2
ReturnStartTimeout = 5
IceTimeout         = 10
AlertReadyTimeout  = 5
TravelRetryDelay   = 15
AlertGrace         = 120
AnnouncementGrace  = 60
CallbackDelay      = 1.5       -- delay after UI callbacks to reduce addon/client instability
TalkAdvanceDelay   = 1.0       -- delay between Talk callbacks
PostInteractDelay  = 2.0       -- allow menu addons time to settle after interacting
AddonPollInterval  = 0.5       -- polling interval for addon readiness/state checks
NodePollInterval   = 1.0       -- polling interval for UI text reads
StartupDelay       = 3.0       -- grace period after pressing Start before doing anything

-------------------
--    General    --
-------------------

UseIce               = true
UseStellarReturn     = true
UseCruisingwayCoords = true
TravelOption         = 0
TravelWindows        = {"SelectYesno", "WKSPlanetSelect", "SelectString", "Talk"}
TargetRetries        = 20
MissingTimerChecks   = 3
InteractRange        = 4
ArrivalRange         = 3
MenuRange            = 6

-----------------
--    Zones    --
-----------------

SinusTerritory   = 1237
PhaennaTerritory = 1291
OizysTerritory   = 1310
AuxesiaTerritory = 1319

ZoneCycle = {
    {
        display     = "Sinus",
        enabled     = SinusEnabledConfig,
        territory   = SinusTerritory,
        cruisingway = { -40.92,  11.89,  -97.29},
        planet      = {0, 1}
    },
    {
        display     = "Phaenna",
        enabled     = PhaennaEnabledConfig,
        territory   = PhaennaTerritory,
        cruisingway = { 278.09,  52.02, -378.46},
        planet      = {1, 1}
    },
    {
        display     = "Oizys",
        enabled     = OizysEnabledConfig,
        territory   = OizysTerritory,
        cruisingway = {-202.93,   0.49,   67.31},
        planet      = {2, 1}
    },
    {
        display     = "Auxesia",
        enabled     = AuxesiaEnabledConfig,
        territory   = AuxesiaTerritory,
        cruisingway = { 364.68, 204.13,  394.90},
        planet      = {3, 1}
    },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function TravelWindow()
    for _, name in ipairs(TravelWindows) do
        if IsAddonReady(name) then
            return name
        end
    end

    return nil
end

function CloseTravelMenu()
    if not TravelMenuOwned then
        return true
    end

    local deadline = os.time() + MenuTimeout
    repeat
        local name = TravelWindow()
        if not name then
            TravelMenuOwned = false
            return true
        end

        Execute(string.format("/callback %s true %d", name, name == "Talk" and 0 or -1))
        Wait(CallbackDelay)
    until os.time() >= deadline

    TravelMenuOwned = TravelWindow() ~= nil
    if TravelMenuOwned and not TravelBlocked then
        TravelBlocked = true
        Echo(string.format("Could not close the Cruisingway menu..!!"), LogPrefix)
        LogInfo(string.format("%s Could not close the Cruisingway menu..!!", LogPrefix))
    end

    return not TravelMenuOwned
end

function StopOwnedIce()
    if IceState.started and not IceStop(IceState, IceTimeout) then
        if not IceStopReported then
            IceStopReported = true
            Echo(string.format("Could not confirm ICE stopped..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm ICE stopped..!!", LogPrefix))
        end

        return false
    end

    return true
end

function OnCleanup()
    StopOwnedIce()
    CloseTravelMenu()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function ZoneByTerritory(territory)
    for _, zone in ipairs(ZoneCycle) do
        if zone.territory == territory then
            return zone
        end
    end

    return nil
end

function ParseCountdown(text)
    if not text or text == "" then
        return nil
    end

    local normalized = tostring(text):gsub("[%z\1-\31]", ""):lower()
    if normalized:find("less than 1m", 1, true) then
        return 59
    end

    local minutes, seconds = normalized:match("(%d+):(%d%d)")
    if minutes and tonumber(seconds) < 60 then
        return tonumber(minutes) * 60 + tonumber(seconds)
    end

    local minutesOnly = normalized:match("(%d+)%s*m")
    if minutesOnly and not normalized:find(":") then
        return tonumber(minutesOnly) * 60
    end

    return nil
end

function RedAlertCountdown()
    if IsRedAlertVisible(9) then
        return ParseCountdown(GetNodeText("WKSAnnounce", 1, 9, 19))
    end

    return nil
end

function RedAlertAnnouncementCountdown()
    if IsRedAlertVisible(2) then
        return ParseCountdown(GetNodeText("WKSAnnounce", 1, 2, 6))
    end

    return nil
end

------------------
--    Travel    --
------------------

function MoveToCruisingway(zone, target)
    local moved
    if UseCruisingwayCoords and zone.cruisingway then
        local x, y, z = table.unpack(zone.cruisingway)
        if GetDistanceToPoint(x, y, z) <= InteractRange then
            return true
        end

        moved = MoveTo(x, y, z, ArrivalRange, false)
    else
        moved = MoveToTarget("Cruisingway", InteractRange)
    end

    if not moved then
        Echo(string.format("Could not reach Cruisingway for travel to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Could not reach Cruisingway for travel to %s..!!", LogPrefix, target.display))
        return false
    end

    return true
end

function OpenCruisingwayMenu(target)
    if TravelWindow() then
        Echo(string.format("Close the existing dialogue before travel to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Close the existing dialogue before travel to %s..!!", LogPrefix, target.display))
        return false
    end

    local targeted = Target("Cruisingway", TargetRetries, TargetPollDelay, false)
    local npc      = targeted and Entity.Target
    if not npc or TravelWindow() or not IsPlayerAvailable() then
        Echo(string.format("Could not target Cruisingway for travel to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Could not target Cruisingway for travel to %s..!!", LogPrefix, target.display))
        return false
    end

    TravelMenuOwned = true
    if not InteractTarget("Cruisingway", npc.EntityId, MenuRange) then
        TravelMenuOwned = false
        Echo(string.format("Could not interact with Cruisingway for travel to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Could not interact with Cruisingway for travel to %s..!!", LogPrefix, target.display))
        return false
    end

    Wait(PostInteractDelay)

    local deadline = os.time() + DialogueTimeout
    local selected = false
    local talked   = false
    while os.time() < deadline do
        if IsAddonReady("SelectYesno") then
            break
        elseif IsAddonReady("WKSPlanetSelect") then
            return true
        elseif IsAddonReady("SelectString") and not selected then
            selected = true
            Execute(string.format("/callback SelectString true %d", TravelOption))
            Wait(CallbackDelay)
            deadline = os.time() + WindowTimeout + MenuTimeout
        elseif IsAddonReady("Talk") then
            if not talked and not selected then
                talked   = true
                deadline = os.time() + DialogueTimeout
            end

            Execute("/callback Talk true 0")
            Wait(TalkAdvanceDelay)
        else
            Wait(AddonPollInterval)
        end
    end

    Echo(string.format("Could not open planet selection for %s..!!", target.display), LogPrefix)
    LogInfo(string.format("%s Could not open planet selection for %s..!!", LogPrefix, target.display))
    return false
end

function SelectDestinationPlanet(target)
    Execute(string.format("/callback WKSPlanetSelect true 11 %d %d", target.planet[1], target.planet[2]))
    Wait(CallbackDelay)

    if not WaitForAddon("SelectYesno", MenuTimeout) then
        Echo(string.format("Travel confirmation for %s did not appear..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Travel confirmation for %s did not appear..!!", LogPrefix, target.display))
        return false
    end

    Execute("/callback SelectYesno true 0")
    Wait(CallbackDelay)

    if not WaitUntil(function() return not IsAddonReady("SelectYesno") end, WindowTimeout, AddonPollInterval) then
        Echo(string.format("Travel confirmation for %s did not close..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Travel confirmation for %s did not close..!!", LogPrefix, target.display))
        return false
    end

    return true
end

function TravelViaCruisingway(target)
    if TravelWindow() or not WaitForPlayer() then
        Echo(string.format("Player unavailable for travel to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Player unavailable for travel to %s..!!", LogPrefix, target.display))
        return false
    end

    if IsInZone(target.territory) then
        return true
    end

    local here = ZoneByTerritory(GetZoneID())
    if not here then
        Echo(string.format("Enter a Cosmic Exploration sector before travelling to %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Enter a Cosmic Exploration sector before travelling to %s..!!", LogPrefix, target.display))
        return false
    end

    LogInfo(string.format("%s Travelling from %s to %s..!!", LogPrefix, here.display, target.display))
    if not MoveToCruisingway(here, target) then
        return false
    end

    if not WaitForPlayer() or not IsInZone(here.territory) then
        Echo(string.format("Cannot start travel to %s from %s..!!", target.display, here.display), LogPrefix)
        LogInfo(string.format("%s Cannot start travel to %s from %s..!!", LogPrefix, target.display, here.display))
        return false
    end

    if not OpenCruisingwayMenu(target) or not SelectDestinationPlanet(target) then
        CloseTravelMenu()
        return false
    end

    if not CloseTravelMenu() then
        return false
    end

    local arrived = WaitUntil(function()
        return IsInZone(target.territory) and not IsBetweenAreas() and IsPlayerAvailable()
    end, TravelTimeout, NodePollInterval)
    if not arrived then
        Echo(string.format("Could not confirm arrival in %s..!!", target.display), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival in %s..!!", LogPrefix, target.display))
        return false
    end

    return true
end

------------------
--    Alerts    --
------------------

function StellarReturn(zone)
    if not UseStellarReturn then
        return true
    end

    if not WaitForPlayer(ReturnTimeout) or not IsInZone(zone.territory) then
        Echo(string.format("Cannot use Stellar Return in %s right now..!!", zone.display), LogPrefix)
        LogInfo(string.format("%s Cannot use Stellar Return in %s right now..!!", LogPrefix, zone.display))
        return false
    end

    local x, y, z = table.unpack(zone.cruisingway)
    if GetDistanceToPoint(x, y, z) <= InteractRange then
        return true
    end

    LogInfo(string.format("%s Stellar Return..!!", LogPrefix))
    ExecuteAction(CharacterAction.Actions.stellarReturn)

    local started  = WaitUntil(function()
        return IsBetweenAreas() or IsPlayerCasting() or GetDistanceToPoint(x, y, z) <= InteractRange
    end, ReturnStartTimeout, TargetPollDelay)
    local finished = started and WaitUntil(function()
        return not IsBetweenAreas() and not IsPlayerCasting() and IsInZone(zone.territory) and IsPlayerAvailable()
    end, ReturnTimeout, AddonPollInterval)
    if not finished then
        Echo(string.format("Could not confirm Stellar Return in %s..!!", zone.display), LogPrefix)
        LogInfo(string.format("%s Could not confirm Stellar Return in %s..!!", LogPrefix, zone.display))
        return false
    end

    return true
end

function ReadyForAlert(zone)
    return not IsBetweenAreas() and IsInZone(zone.territory) and IsPlayerAvailable() and not IsPlayerCasting() and not TravelWindow()
end

function HandleRedAlert(zone, seconds)
    if not ReadyForAlert(zone) then
        if not WaitUntil(function() return ReadyForAlert(zone) end, AlertReadyTimeout, AddonPollInterval) then
            LogInfo(string.format("%s Player unavailable for the red alert in %s. Skipping this visit..!!", LogPrefix, zone.display))
            return true
        end

        seconds = RedAlertCountdown()
        if not seconds or seconds <= 0 then
            LogInfo(string.format("%s Red alert timer no longer active in %s. Skipping this visit..!!", LogPrefix, zone.display))
            return true
        end
    end

    LogInfo(string.format("%s RED ALERT active in %s - %d:%02d remaining..!!", LogPrefix, zone.display, math.floor(seconds / 60), seconds % 60))

    local deadline = os.time() + seconds + AlertGrace

    if UseIce and not IceStart(IceState, IceTimeout) then
        Echo(string.format("Could not confirm ICE started..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm ICE started..!!", LogPrefix))
        return false
    end

    local missing = 0
    local ended   = false
    while os.time() < deadline do
        local remaining = RedAlertCountdown()
        if remaining == nil then
            missing = missing + 1
        else
            missing = 0
        end

        if remaining == 0 or (missing >= MissingTimerChecks and (IsRedAlertVisible(9) == false or not IsAddonReady("WKSAnnounce"))) then
            ended = true
            break
        end

        Wait(math.max(0, math.min(AlertPollDelay, deadline - os.time())))
    end

    if not StopOwnedIce() then
        return false
    end

    if not ended then
        Echo(string.format("Timed out waiting for the red alert in %s to end..!!", zone.display), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the red alert in %s to end..!!", LogPrefix, zone.display))
        return false
    end

    LogInfo(string.format("%s %s alert ended..!!", LogPrefix, zone.display))
    if not StellarReturn(zone) then
        Wait(TravelRetryDelay)
    end

    return true
end

function ScanZone(zone)
    local zoneWait  = math.max(MinimumZoneWait, ZoneWaitConfig or DefaultZoneWait)
    local deadline  = os.time() + zoneWait
    local announced = false
    while os.time() < deadline and IsInZone(zone.territory) do
        local seconds = RedAlertCountdown()
        if seconds and seconds > 0 then
            return HandleRedAlert(zone, seconds)
        end

        if not announced then
            local countdown = RedAlertAnnouncementCountdown()
            if countdown and countdown > 0 then
                announced = true
                deadline  = math.max(deadline, os.time() + countdown + AnnouncementGrace)
                LogInfo(string.format("%s RED ALERT announcement in %s - %d:%02d remaining..!!", LogPrefix, zone.display, math.floor(countdown / 60), countdown % 60))
            end
        end

        local delay = announced and NodePollInterval or ZonePollDelay
        Wait(math.max(0, math.min(delay, deadline - os.time())))
    end

    return true
end

----------------
--    Main    --
----------------

function RunRAHunter()
    if type(InteractTarget) ~= "function" or type(WaitUntil) ~= "function" or type(IceIsRunning) ~= "function" or type(IceStart) ~= "function" or type(IceStop) ~= "function" or type(IsRedAlertVisible) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not SinusEnabledConfig and not PhaennaEnabledConfig and not OizysEnabledConfig and not AuxesiaEnabledConfig then
        Echo(string.format("Enable at least one Cosmic Exploration sector..!!"), LogPrefix)
        LogInfo(string.format("%s Enable at least one Cosmic Exploration sector..!!", LogPrefix))
        return false
    end

    Wait(StartupDelay)

    if TravelWindow() or not WaitForPlayer() or not ZoneByTerritory(GetZoneID()) then
        Echo(string.format("Start in a Cosmic Exploration sector with the player available..!!"), LogPrefix)
        LogInfo(string.format("%s Start in a Cosmic Exploration sector with the player available..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Red Alert hunter started..!!", LogPrefix))

    while true do
        for _, zone in ipairs(ZoneCycle) do
            if zone.enabled then
                if UseIce and IceIsRunning() ~= false then
                    Echo(string.format("Check that ICE is idle and available..!!"), LogPrefix)
                    LogInfo(string.format("%s Check that ICE is idle and available..!!", LogPrefix))
                    return false
                end

                if TravelViaCruisingway(zone) then
                    if not ScanZone(zone) then
                        return false
                    end
                elseif TravelBlocked then
                    return false
                else
                    LogDebug(string.format("%s Skipping this visit to %s..!!", LogPrefix, zone.display))
                    Wait(TravelRetryDelay)
                end
            end
        end
    end
end

--=========================== EXECUTION ==========================--

RunRAHunter()

--============================== END =============================--
