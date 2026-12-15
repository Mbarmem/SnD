--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.3
description: Forasan - Alternate GatherBuddy Reborn gathering with an Artisan list in the FC workshop.
plugin_dependencies:
- Artisan
- GatherBuddyReborn
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  ArtisanList:
    description: Numeric ID of the Artisan list to run in the FC workshop. Required.
    default: ""
  CraftTimeoutMinutes:
    description: Maximum minutes to wait for the list and crafting to finish. Set 0 for no limit.
    default: 180
    min: 0

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ArtisanList         = Config.Get("ArtisanList")
CraftTimeoutMinutes = Config.Get("CraftTimeoutMinutes")
LogPrefix           = "[Forasan]"

----------------------------
--    State Management    --
----------------------------

GatheringStarted = false
GatheringPaused  = false
TravelStarted    = false
ListRetryAt      = nil
WorkshopHandled  = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout    = 90
StartTimeout   = 20
RetryDelay     = 15
ToggleTimeout  = 10
MountedTimeout = 300
IdleTimeout    = 10
SettleSeconds  = 2
PollSeconds    = 1
StartPoll      = 0.2

---------------
--    Run    --
---------------

WorkshopZone    = 342
MovementLimit   = 0.5
GatheringStatus = "GatherBuddyReborn.IsAutoGatherEnabled"
ArtisanListType = "System.Collections.Generic.Dictionary`2[System.Int32,System.String]"

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function OnCleanup()
    if TravelStarted then
        TravelStarted = false
        if LifestreamIsBusy() then
            LifestreamAbort()
        end
    end

    if GatheringStarted then
        GatheringStarted = false
        Execute("/gbr auto off")
    elseif GatheringPaused and not ArtisanBusy() then
        GatheringPaused = false
        Execute("/gbr auto on")
    end
end

-------------------
--    Prepare    --
-------------------

function PrepareForasan()
    local id = tostring(ArtisanList or ""):match("^%s*(%d+)%s*$")
    if not id or tonumber(id) < 1 or tonumber(id) > 2147483647 then
        Echo(string.format("Set ArtisanList to a valid Artisan list ID..!!"), LogPrefix)
        LogInfo(string.format("%s Set ArtisanList to a valid Artisan list ID..!!", LogPrefix))
        return false
    end

    ArtisanList         = tonumber(id)
    CraftTimeoutMinutes = tonumber(CraftTimeoutMinutes)
    if not CraftTimeoutMinutes or CraftTimeoutMinutes < 0 then
        Echo(string.format("Set CraftTimeoutMinutes to zero or more..!!"), LogPrefix)
        LogInfo(string.format("%s Set CraftTimeoutMinutes to zero or more..!!", LogPrefix))
        return false
    end

    if not TravelWithRetry or not LifestreamAbort or not CallIpc then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    local lists = CallIpc("Artisan.GetLists", { ArtisanListType })
    if lists and not lists:ContainsKey(ArtisanList) then
        Echo(string.format("Artisan list %d does not exist. Check ArtisanList..!!", ArtisanList), LogPrefix)
        LogInfo(string.format("%s Artisan list %d does not exist. Check ArtisanList..!!", LogPrefix, ArtisanList))
        return false
    end

    if not lists then
        LogInfo(string.format("%s Could not check Artisan list %d. Waiting for confirmation on start..!!", LogPrefix, ArtisanList))
    end

    if CallIpc(GatheringStatus, { "bool" }) == nil then
        Echo(string.format("Check that GatherBuddy Reborn is available..!!"), LogPrefix)
        LogInfo(string.format("%s Check that GatherBuddy Reborn is available..!!", LogPrefix))
        return false
    end

    if ArtisanBusy() or IsAddonReady("RecipeNote") then
        Echo(string.format("Finish crafting and close the crafting log before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish crafting and close the crafting log before starting..!!", LogPrefix))
        return false
    end

    return true
end

---------------------
--    Gathering    --
---------------------

function SetGathering(enabled)
    local active = CallIpc(GatheringStatus, { "bool" })
    if active == enabled then
        if enabled then
            GatheringPaused = false
        end
        return true
    end

    if active ~= nil then
        if enabled then
            GatheringStarted = not GatheringPaused
            GatheringPaused  = false
            Execute("/gbr auto on")
        else
            GatheringPaused  = not GatheringStarted
            GatheringStarted = false
            Execute("/gbr auto off")
        end

        local deadline = os.time() + ToggleTimeout
        repeat
            Wait(StartPoll)
            if CallIpc(GatheringStatus, { "bool" }) == enabled then
                return true
            end
        until os.time() >= deadline
    end

    Echo(string.format("Could not confirm the GatherBuddy Reborn auto-gather setting..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the GatherBuddy Reborn auto-gather setting..!!", LogPrefix))
    return false
end

function TravelToInn()
    TravelStarted = true
    local arrived = MoveToInn()
    TravelStarted = false
    return arrived
end

function RecoverMount()
    if CallIpc(GatheringStatus, { "bool" }) ~= true or not IsMounted() then
        return true
    end

    if not SetGathering(false) then
        return false
    end

    if not TravelWithRetry("Inn", IsInInn, LogPrefix, { travel = TravelToInn, attempts = 3 }) then
        Echo(string.format("Could not confirm arrival at the inn. Resuming gathering..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival at the inn. Resuming gathering..!!", LogPrefix))
    end

    return SetGathering(true)
end

function LeftWorkshop()
    return not IsBetweenAreas() and IsPlayerAvailable() and GetZoneID() > 0 and not IsInZone(WorkshopZone)
end

function ResumeGathering()
    if not SetGathering(true) then
        return false
    end

    local deadline = os.time() + LoadTimeout
    repeat
        Wait(PollSeconds)
        if LeftWorkshop() then
            return true
        end
    until os.time() >= deadline

    WorkshopHandled = true
    LogInfo(string.format("%s Still in the FC workshop. Waiting for GatherBuddy Reborn to leave..!!", LogPrefix))
    return true
end

--------------------
--    Crafting    --
--------------------

function ListActive()
    return ArtisanIsListRunning() or ArtisanIsListPaused() or IsCrafting() or IsAddonReady("Synthesis")
end

function ArtisanBusy()
    return ListActive() or ArtisanGetEnduranceStatus()
end

function WaitForCraftEnd()
    local deadline = CraftTimeoutMinutes > 0 and os.time() + CraftTimeoutMinutes * 60
    local idleSince
    while true do
        if ArtisanBusy() then
            idleSince = nil
        else
            idleSince = idleSince or os.time()
            if os.time() - idleSince >= SettleSeconds then
                return true
            end
        end

        if deadline and os.time() >= deadline then
            Echo(string.format("Artisan list %d timed out. Check crafting before resuming gathering..!!", ArtisanList), LogPrefix)
            LogInfo(string.format("%s Artisan list %d timed out. Check crafting before resuming gathering..!!", LogPrefix, ArtisanList))
            return false
        end
        Wait(PollSeconds)
    end
end

function FinishArtisanList()
    ListRetryAt = nil
    LogInfo(string.format("%s Artisan list %d started..!!", LogPrefix, ArtisanList))
    if not WaitForCraftEnd() then
        return false
    end

    if IsAddonReady("RecipeNote") then
        Execute("/callback RecipeNote true -1")
    end

    local readyBy = os.time() + LoadTimeout
    while IsAddonReady("RecipeNote") and os.time() < readyBy do
        Wait(StartPoll)
    end

    if IsAddonReady("RecipeNote") or not WaitForPlayer(math.max(0, readyBy - os.time())) or ArtisanBusy() then
        Echo(string.format("Player unavailable after crafting..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable after crafting..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Crafting finished. Resuming gathering..!!", LogPrefix))
    return ResumeGathering()
end

function RunArtisanList()
    if not SetGathering(false) then
        return false
    end

    local ready = WaitForPlayer(LoadTimeout)
    if ListRetryAt and ListActive() then
        return FinishArtisanList()
    end

    if not ready or not IsInZone(WorkshopZone) or IsBetweenAreas() or LifestreamIsBusy() or IsGathering() or IsPlayerCasting() or IsBoundByDuty() or IsInDutyQueue() or IsDead() or IsInCombat() then
        Echo(string.format("Player unavailable in the FC workshop..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable in the FC workshop..!!", LogPrefix))
        return false
    end

    if ArtisanBusy() or IsAddonReady("RecipeNote") then
        Echo(string.format("Artisan or the crafting log is already active..!!"), LogPrefix)
        LogInfo(string.format("%s Artisan or the crafting log is already active..!!", LogPrefix))
        return false
    end

    Execute(string.format("/artisan lists %d start", ArtisanList))
    local deadline = os.time() + StartTimeout
    while not ListActive() do
        if os.time() >= deadline then
            if not ListRetryAt then
                Echo(string.format("Artisan list %d did not start. Retrying in %d seconds..!!", ArtisanList, RetryDelay), LogPrefix)
                LogInfo(string.format("%s Artisan list %d did not start. Retrying in %d seconds..!!", LogPrefix, ArtisanList, RetryDelay))
            end
            ListRetryAt = os.time() + RetryDelay
            return true
        end
        Wait(StartPoll)
    end

    return FinishArtisanList()
end

----------------
--    Idle    --
----------------

function CanMonitor()
    return IsPlayerAvailable() and not IsBetweenAreas() and not LifestreamIsBusy() and not IsDead() and not IsInCombat() and not IsBoundByDuty() and not IsInDutyQueue() and not IsGathering() and not IsPlayerCasting() and not ArtisanBusy()
end

function CheckIdle()
    local start = GetPlayerPosition()
    if not start or not start.X or not start.Y or not start.Z then
        return
    end

    local origin   = { X = start.X, Y = start.Y, Z = start.Z }
    local zone     = GetZoneID()
    local deadline = os.time() + IdleTimeout
    repeat
        Wait(PollSeconds)
        if not CanMonitor() or IsMounted() or IsJumping() or not IsInZone(zone) then
            return
        end

        local position = GetPlayerPosition()
        if not position or not position.X or not position.Y or not position.Z or GetDistance(origin, position) > MovementLimit then
            return
        end
    until os.time() >= deadline

    ExecuteGeneralAction(CharacterAction.GeneralActions.jump)
end

----------------
--    Main    --
----------------

function RunForasan()
    if not PrepareForasan() then
        return false
    end

    local mountedSince
    while true do
        if WorkshopHandled and LeftWorkshop() then
            WorkshopHandled = false
        end

        if ListRetryAt and ListActive() then
            if not FinishArtisanList() then
                return false
            end
        elseif ListRetryAt and LeftWorkshop() then
            ListRetryAt = nil
            if not SetGathering(true) then
                return false
            end
        elseif not CanMonitor() then
            mountedSince = nil
        elseif IsInZone(WorkshopZone) then
            mountedSince = nil
            if not WorkshopHandled and (not ListRetryAt or os.time() >= ListRetryAt) and not RunArtisanList() then
                return false
            end
        elseif IsMounted() then
            mountedSince = mountedSince or os.time()
            if os.time() - mountedSince >= MountedTimeout then
                mountedSince = nil
                if not RecoverMount() then
                    return false
                end
            end
        else
            mountedSince = nil
            CheckIdle()
        end

        Wait(ListRetryAt and StartPoll or PollSeconds)
    end
end

--=========================== EXECUTION ==========================--

RunForasan()

--============================== END =============================--
