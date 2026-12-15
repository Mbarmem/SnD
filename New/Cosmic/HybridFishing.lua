--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.4
description: Cosmic Exploration - Fish and craft for missions in Sinus Ardorum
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
  WeatherSelection:
    description: "All finishes when the weather category changes. Normal uses EX: Refined Moon Gel. Moon uses EX+: Eel Rations with your selected AutoHook preset."
    default: "All"
    is_choice: true
    choices:
      - "All"
      - "Normal"
      - "Moon"
  RepairThreshold:
    description: Repair gear below this durability percentage. Set to 0 to disable repairs.
    default: 20
    min: 0
    max: 100
  ExtractMateria:
    description: Automatically extract materia from fully spiritbonded gear.
    default: true

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

WeatherSelection = Config.Get("WeatherSelection")
RepairThreshold  = Config.Get("RepairThreshold")
ExtractMateria   = Config.Get("ExtractMateria")
LogPrefix        = "[HybridFishing]"

----------------------------
--    State Management    --
----------------------------

IceState        = { started = false, reported = false }
HookStarted     = false
HookWasEnabled  = false
FishingStarted  = false
CraftStarted    = false
NotebookOpened  = false
NotebookClosing = false
PresetChanged   = false
SuccessCount    = 0
FailedCatches   = 0
FisherName      = nil
FisherGearset   = nil
Preset          = nil
PreviousPreset  = nil
StartingWeather = nil
Mission         = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout    = 90
IceTimeout     = 10
MissionTimeout = 120
FishingTimeout = 500
CraftTimeout   = 600
StartTimeout   = 20
QuitTimeout    = 15
StartDelay     = 5
PollDelay      = 0.5

---------------
--    Run    --
---------------

SectorId        = 1237
FisherId        = 18
TravelAttempts  = 3
FishingAttempts = 3
CatchLimit      = 3
SecondSpotAt    = 5
ThirdSpotAt     = 10
CycleLength     = 15

-------------------
--    Weather    --
-------------------

MoonWeather   = 148
UmbralWeather = 49

---------------------
--    Waypoints    --
---------------------

Waypoints = {
    Start  = { x =  -89.203, y = -3.337, z =  -27.259 },
    First  = { x = -264.005, y = 22.156, z =  -94.770 },
    Second = { x = -297.165, y = 22.075, z =  -91.238 },
    Turn   = { x = -269.529, y = 26.526, z = -132.304 },
    Third  = { x = -277.559, y = 26.449, z = -134.192 }
}

--------------------
--    Missions    --
--------------------

Missions = {
    Normal = { name = "EX: Refined Moon Gel",  preset = "A-2: Refined Moon Gel", item = 45922, amount = 2 },
    Moon   = { name = "EX+: Eel Rations",      preset = "",                      item = 45934, amount = 2 }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopFishing()
    if HookStarted then
        SetAutoHookState(false)
        HookStarted = not WaitUntil(function() return AutoHookIsEnabled() == false end, QuitTimeout, PollDelay)
    end

    if FishingStarted then
        local deadline = os.time() + QuitTimeout
        while CanContinue() and (IsFishing() or IsGathering()) and os.time() < deadline do
            ExecuteAction(CharacterAction.Actions.quitFishing)
            Wait(PollDelay)
        end

        FishingStarted = IsFishing() or IsGathering()
    end

    if HookStarted or FishingStarted or (PresetChanged and (IsFishing() or IsGathering())) then
        return false
    end

    if PresetChanged then
        SetAutoHookPreset(PreviousPreset)
        PresetChanged = false
    end

    return true
end

function CloseNotebook()
    if not NotebookOpened then
        return true
    end

    if IsAddonReady("WKSRecipeNotebook") and not NotebookClosing then
        if not CanContinue() or not MissionActive() or not ArtisanIsIdle() then
            return false
        end

        NotebookClosing = true
        Execute("/callback WKSMissionInfomation true 14 1")
    end

    if not WaitUntil(function() return not IsAddonReady("WKSRecipeNotebook") end, QuitTimeout, PollDelay) then
        return false
    end

    NotebookOpened  = false
    NotebookClosing = false
    return true
end

function ReleaseIce()
    if not IceState.started or IceStop(IceState, IceTimeout) then
        return true
    end

    if not IceState.reported then
        IceState.reported = true
        Echo(string.format("Could not confirm ICE stopped..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm ICE stopped..!!", LogPrefix))
    end

    return false
end

function RestoreAutoHook()
    if HookWasEnabled then
        HookWasEnabled = false
        SetAutoHookState(true)
    end
end

function OnCleanup()
    ReleaseIce()

    if CraftStarted then
        ArtisanSetEnduranceStatus(false)
        CraftStarted = not WaitUntil(function() return ArtisanGetEnduranceStatus() == false end, QuitTimeout, PollDelay)

        if CraftStarted then
            Echo(string.format("Check Artisan. Endurance may still be on..!!"), LogPrefix)
            LogInfo(string.format("%s Check Artisan. Endurance may still be on..!!", LogPrefix))
        end
    end

    local closing = NotebookClosing
    if not CloseNotebook() and not closing then
        Echo(string.format("Check the mission recipe notebook. It may still be open..!!"), LogPrefix)
        LogInfo(string.format("%s Check the mission recipe notebook. It may still be open..!!", LogPrefix))
    end

    if not StopFishing() then
        Echo(string.format("Check AutoHook, fishing and your selected preset..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoHook, fishing and your selected preset..!!", LogPrefix))
    end

    RestoreAutoHook()
end

-------------------
--    Prepare    --
-------------------

function CanContinue()
    return not IsBetweenAreas() and IsInZone(SectorId) and not IsDead() and not IsInCombat() and not IsOccupiedInCutScene()
end

function PlayerReady()
    return IsPlayerAvailable() and not IsPlayerCasting() and not IsFishing() and not IsGathering()
end

function ReadyToFish()
    return GetClassJobId(FisherId) and PlayerReady()
end

function PluginsReady()
    return not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and ArtisanIsIdle() and AutoHookIsEnabled() == false
end

function MissionWindowsClear()
    return not IsAddonReady("WKSRecipeNotebook") and not IsAddonReady("WKSReward")
end

function CanEnterSector()
    if IsBetweenAreas() or IsDead() or IsInCombat() or IsOccupiedInCutScene() or IsInDutyQueue() then
        return false
    end

    if not IsInZone(SectorId) then
        return IsOutsideDuty()
    end

    local state = DFGetQueueState()
    return state == "None" or state == "InContent"
end

function ReleaseAutoHook()
    if AutoHookIsEnabled() ~= true then
        return
    end

    HookWasEnabled = true
    SetAutoHookState(false)
    WaitUntil(function() return AutoHookIsEnabled() == false end, StartTimeout, PollDelay)
end

function PrepareSettings()
    if WeatherSelection ~= "All" and not Missions[WeatherSelection] then
        Echo(string.format("No mission for weather %s..!!", tostring(WeatherSelection)), LogPrefix)
        LogInfo(string.format("%s No mission for weather %s..!!", LogPrefix, tostring(WeatherSelection)))
        return false
    end

    if type(RepairThreshold) ~= "number" or RepairThreshold < 0 or RepairThreshold > 100 then
        Echo(string.format("Set RepairThreshold between 0 and 100..!!"), LogPrefix)
        LogInfo(string.format("%s Set RepairThreshold between 0 and 100..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanEnterSector() then
        Echo(string.format("Start outside other duties and queues when the player is ready..!!"), LogPrefix)
        LogInfo(string.format("%s Start outside other duties and queues when the player is ready..!!", LogPrefix))
        return false
    end

    ReleaseAutoHook()

    if not ReadyToFish() or not PluginsReady() or IceIsRunning() ~= false then
        Echo(string.format("Start on Fisher with movement, ICE, AutoHook and Artisan idle..!!"), LogPrefix)
        LogInfo(string.format("%s Start on Fisher with movement, ICE, AutoHook and Artisan idle..!!", LogPrefix))
        return false
    end

    FisherGearset = tostring(Player.Gearset and Player.Gearset.Name or ""):match("^%s*(.-)%s*$")
    FisherName    = tostring(Player.Job.Name or ""):match("^%s*(.-)%s*$")
    if FisherName == "" then
        Echo(string.format("Could not read the Fisher job name..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the Fisher job name..!!", LogPrefix))
        return false
    end

    return true
end

-------------------
--    Weather    --
-------------------

function GetWeatherType()
    if WeatherSelection ~= "All" then
        return WeatherSelection
    end

    local manager = Instances and Instances.EnvManager
    local weather = manager and manager.ActiveWeather
    if type(weather) ~= "number" or weather <= 0 or weather % 1 ~= 0 then
        return nil
    end

    if weather == MoonWeather then
        return "Moon"
    elseif weather == UmbralWeather then
        return "Umbral"
    end

    return "Normal"
end

function WeatherChanged()
    local weather = GetWeatherType()
    return CanContinue() and weather ~= nil and weather ~= StartingWeather
end

------------------
--    Travel    --
------------------

function CanTravelToSector()
    return IsBetweenAreas() or (not IsBoundByDuty() and CanEnterSector() and PluginsReady() and IceIsRunning() == false)
end

function EnterSector()
    if not IsInZone(SectorId) then
        local arrived = TravelWithRetry("Cosmic", SectorId, LogPrefix, { attempts = TravelAttempts, canContinue = CanTravelToSector })
        if not arrived and not IsInZone(SectorId) then
            Echo(string.format("Could not reach Sinus Ardorum..!!"), LogPrefix)
            LogInfo(string.format("%s Could not reach Sinus Ardorum..!!", LogPrefix))
            return false
        end
    end

    if not WaitForPlayer(LoadTimeout) or not IsInZone(SectorId) or not CanEnterSector() or not ReadyToFish() or not PluginsReady() or IceIsRunning() ~= false then
        Echo(string.format("Check Fisher, movement and plugin state in Sinus Ardorum..!!"), LogPrefix)
        LogInfo(string.format("%s Check Fisher, movement and plugin state in Sinus Ardorum..!!", LogPrefix))
        return false
    end

    if IsAddonReady("WKSMissionInfomation") or not MissionWindowsClear() then
        Echo(string.format("Finish the current mission and close its windows before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the current mission and close its windows before starting..!!", LogPrefix))
        return false
    end

    return true
end

function MoveToWaypoint(point)
    return CanContinue() and GetWeatherType() == StartingWeather and MoveTo(point.x, point.y, point.z)
end

function MoveToSpot()
    if SuccessCount == 0 then
        if not MoveToWaypoint(Waypoints.Start) then
            return false
        end

        if not CanContinue() or GetWeatherType() ~= StartingWeather or not ReadyToFish() or not PluginsReady() or not MissionWindowsClear() then
            return false
        end

        if not IceState.started and IsAddonReady("WKSMissionInfomation") then
            return false
        end

        if not IceStart(IceState, IceTimeout) then
            return false
        end

        return MoveToWaypoint(Waypoints.First)
    elseif SuccessCount == SecondSpotAt then
        return MoveToWaypoint(Waypoints.Second)
    elseif SuccessCount == ThirdSpotAt then
        return MoveToWaypoint(Waypoints.Turn) and MoveToWaypoint(Waypoints.Third)
    end

    return true
end

-------------------
--    Mission    --
-------------------

function SelectMission()
    StartingWeather = GetWeatherType()
    Mission         = Missions[StartingWeather]

    if not StartingWeather then
        Echo(string.format("Could not read the weather in Sinus Ardorum..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the weather in Sinus Ardorum..!!", LogPrefix))
        return false
    end

    if not Mission then
        Echo(string.format("No mission for weather %s..!!", tostring(StartingWeather)), LogPrefix)
        LogInfo(string.format("%s No mission for weather %s..!!", LogPrefix, tostring(StartingWeather)))
        return false
    end

    Preset = Mission.preset

    if Preset ~= "" then
        PreviousPreset = AutoHookGetSelectedPreset()

        if PreviousPreset == nil or AutoHookCountPresets(Preset) ~= 1 then
            Echo(string.format("Check the AutoHook preset %s and your previous selection..!!", Preset), LogPrefix)
            LogInfo(string.format("%s Check the AutoHook preset %s and your previous selection..!!", LogPrefix, Preset))
            return false
        end
    end

    return true
end

function MissionTitle()
    if IsAddonReady("WKSMissionInfomation") then
        local title = GetNodeText("WKSMissionInfomation", 1, 3)
        return title and title:gsub("^[^:]+:%s*", "")
    end

    return nil
end

function MissionActive()
    return MissionTitle() == Mission.name:gsub("^[^:]+:%s*", "")
end

function MissionChanged()
    local title = MissionTitle()
    return title ~= nil and title ~= "" and title ~= Mission.name:gsub("^[^:]+:%s*", "")
end

function WaitForMission()
    local deadline = os.time() + MissionTimeout
    while os.time() < deadline and CanContinue() and GetWeatherType() == StartingWeather do
        if MissionActive() and IsPlayerAvailable() then
            return true
        end

        Wait(PollDelay)
    end

    return false
end

-------------------
--    Fishing    --
-------------------

function CatchFish()
    if not CanContinue() or not MissionActive() or not ReadyToFish() or not PluginsReady() or not MissionWindowsClear() then
        Echo(string.format("Check Fisher, the active mission and plugins before fishing..!!"), LogPrefix)
        LogInfo(string.format("%s Check Fisher, the active mission and plugins before fishing..!!", LogPrefix))
        return false
    end

    if GetItemCount(Mission.item) >= Mission.amount then
        return true
    end

    if Preset ~= "" and AutoHookGetSelectedPreset() ~= Preset then
        PresetChanged = true
        SetAutoHookPreset(Preset)
    end

    HookStarted = true
    SetAutoHookState(true)

    if not WaitUntil(function() return AutoHookIsEnabled() == true end, StartTimeout, PollDelay) then
        Echo(string.format("Could not confirm AutoHook started..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm AutoHook started..!!", LogPrefix))
        return false
    end

    for attempt = 1, FishingAttempts do
        if FishingStarted and (IsFishing() or IsGathering() or GetItemCount(Mission.item) >= Mission.amount) then
            break
        end

        if not CanContinue() or not MissionActive() or not ReadyToFish() or not ArtisanIsIdle() or AutoHookIsEnabled() ~= true then
            break
        end

        FishingStarted = true

        if not AutoHookStartFishing() then
            FishingStarted = false
            break
        end

        Wait(StartDelay)
    end

    local deadline = os.time() + FishingTimeout
    local idleBy
    while FishingStarted and CanContinue() and os.time() < deadline and GetItemCount(Mission.item) < Mission.amount do
        if MissionChanged() then
            break
        end

        if IsFishing() or IsGathering() then
            idleBy = nil
        else
            idleBy = idleBy or os.time() + StartDelay
            if os.time() >= idleBy then
                break
            end
        end

        Wait(PollDelay)
    end

    if not StopFishing() then
        Echo(string.format("Could not stop AutoHook and fishing after %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not stop AutoHook and fishing after %s..!!", LogPrefix, Mission.name))
        return false
    end

    if not CanContinue() or GetItemCount(Mission.item) < Mission.amount or not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Could not finish fishing for %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not finish fishing for %s..!!", LogPrefix, Mission.name))
        return false
    end

    return true
end

--------------------
--    Crafting    --
--------------------

function OpenMission()
    local requested = false
    local deadline  = os.time() + StartTimeout
    while CanContinue() and os.time() < deadline do
        if MissionActive() then
            return true
        end

        if not requested and not IsAddonReady("WKSMissionInfomation") and IsAddonReady("WKSHud") then
            requested = true
            Execute("/callback WKSHud true 11")
        end

        Wait(PollDelay)
    end

    Echo(string.format("Could not confirm the active mission is %s..!!", Mission.name), LogPrefix)
    LogInfo(string.format("%s Could not confirm the active mission is %s..!!", LogPrefix, Mission.name))
    return false
end

function CraftMission()
    if not OpenMission() then
        return false
    end

    if not ReadyToFish() or not PluginsReady() or not MissionWindowsClear() then
        Echo(string.format("Check Artisan and close existing recipe and reward windows..!!"), LogPrefix)
        LogInfo(string.format("%s Check Artisan and close existing recipe and reward windows..!!", LogPrefix))
        return false
    end

    NotebookOpened = true
    Execute("/callback WKSMissionInfomation true 14 1")

    if not WaitForAddon("WKSRecipeNotebook", StartTimeout) or not CanContinue() or not MissionActive() or not PluginsReady() or IsAddonReady("WKSReward") then
        Echo(string.format("Could not confirm the recipe notebook for %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm the recipe notebook for %s..!!", LogPrefix, Mission.name))
        return false
    end

    CraftStarted = true
    ArtisanSetEnduranceStatus(true)

    local started  = false
    local deadline = os.time() + CraftTimeout
    local startBy  = os.time() + StartTimeout
    while CanContinue() and not MissionChanged() and os.time() < deadline do
        if IsCrafting() or IsAddonReady("Synthesis") then
            started = true
        elseif started and ArtisanIsIdle() then
            CraftStarted = false
            break
        elseif not started and os.time() >= startBy then
            break
        end

        Wait(PollDelay)
    end

    if CraftStarted then
        Echo(string.format("Could not confirm Artisan finished %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm Artisan finished %s..!!", LogPrefix, Mission.name))
        return false
    end

    if not OpenMission() then
        return false
    end

    if not CloseNotebook() then
        Echo(string.format("Could not close the mission recipe notebook..!!"), LogPrefix)
        LogInfo(string.format("%s Could not close the mission recipe notebook..!!", LogPrefix))
        return false
    end

    return true
end

------------------
--    Report    --
------------------

function ReadyToReport()
    return CanContinue() and PlayerReady() and MissionActive() and PluginsReady() and MissionWindowsClear()
end

function SubmitReport()
    local hasGearset = FisherGearset ~= ""
    if not WaitForPlayer(LoadTimeout) or not ReadyToReport() or not SwitchJob(hasGearset and FisherGearset or FisherName, StartTimeout, hasGearset) then
        Echo(string.format("Could not return to Fisher for %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not return to Fisher for %s..!!", LogPrefix, Mission.name))
        return false
    end

    if not ReadyToReport() or not GetClassJobId(FisherId) then
        Echo(string.format("Check Fisher and the mission and reward windows before reporting %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Check Fisher and the mission and reward windows before reporting %s..!!", LogPrefix, Mission.name))
        return false
    end

    Execute("/callback WKSMissionInfomation true 11 1")

    if not WaitForAddon("WKSReward", StartTimeout) or not CanContinue() then
        Echo(string.format("Could not confirm the reward for %s..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm the reward for %s..!!", LogPrefix, Mission.name))
        return false
    end

    local closed = WaitUntil(function()
        return not IsAddonReady("WKSMissionInfomation") and MissionWindowsClear() and IsPlayerAvailable()
    end, LoadTimeout, PollDelay)
    if not closed or not CanContinue() then
        Echo(string.format("Could not confirm %s closed after the reward..!!", Mission.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm %s closed after the reward..!!", LogPrefix, Mission.name))
        return false
    end

    return true
end

function RecoverFromCatch()
    FailedCatches = FailedCatches + 1
    SuccessCount  = 0

    if FailedCatches >= CatchLimit or not CanContinue() or not WaitForPlayer(LoadTimeout) then
        return false
    end

    LogInfo(string.format("%s Catch failed %d / %d. Reporting and starting again..!!", LogPrefix, FailedCatches, CatchLimit))

    if MissionActive() then
        SubmitReport()
    end

    return CanContinue() and ReadyToFish() and PluginsReady() and MissionWindowsClear()
end

----------------
--    Main    --
----------------

function RunHybridFishing()
    local missingIce     = type(IceIsRunning) ~= "function" or type(IceStart) ~= "function" or type(IceStop) ~= "function"
    local missingFishing = type(AutoHookIsEnabled) ~= "function" or type(AutoHookStartFishing) ~= "function" or type(ArtisanIsIdle) ~= "function"
    local missingPresets = type(AutoHookGetSelectedPreset) ~= "function" or type(AutoHookCountPresets) ~= "function"
    local missingTravel  = type(TravelWithRetry) ~= "function" or type(IsOutsideDuty) ~= "function" or type(WaitUntil) ~= "function"
    local missingJobs    = type(GetClassJobId) ~= "function" or type(SwitchJob) ~= "function"
    if missingIce or missingFishing or missingPresets or missingTravel or missingJobs then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not PrepareSettings() then
        return false
    end

    if WeatherSelection ~= "All" and not SelectMission() then
        return false
    end

    if not EnterSector() or (WeatherSelection == "All" and not SelectMission()) then
        return false
    end

    while CanContinue() and GetWeatherType() == StartingWeather do
        if not MoveToSpot() or not WaitForMission() then
            if WeatherChanged() then
                break
            end

            Echo(string.format("Could not reach or confirm %s in the selected weather..!!", Mission.name), LogPrefix)
            LogInfo(string.format("%s Could not reach or confirm %s in the selected weather..!!", LogPrefix, Mission.name))
            return false
        end

        if not CatchFish() then
            if not RecoverFromCatch() then
                return false
            end
        elseif not CraftMission() or not SubmitReport() then
            return false
        else
            FailedCatches = 0
            SuccessCount  = (SuccessCount + 1) % CycleLength
        end

        if (RepairThreshold > 0 and not Repair(RepairThreshold)) or not CanContinue() or not MateriaExtraction(ExtractMateria) then
            Echo(string.format("Could not confirm repairs or extraction..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm repairs or extraction..!!", LogPrefix))
            return false
        end
    end

    if not WeatherChanged() then
        Echo(string.format("Check the player, sector and current weather..!!"), LogPrefix)
        LogInfo(string.format("%s Check the player, sector and current weather..!!", LogPrefix))
        return false
    end

    return ReleaseIce()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("HybridFishing script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s HybridFishing script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunHybridFishing())

--============================== END =============================--
