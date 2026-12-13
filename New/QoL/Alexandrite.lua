--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Alexandrite - Farm Mysterious Maps for an ARR relic
plugin_dependencies:
- Globetrotter
- Lifestream
- RotationSolver
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  DesiredCount:
    description: Stop once your inventory contains at least this many Alexandrite. Each new map from Auriana costs 75 Poetics.
    default: 75
    min: 1

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

DesiredCount = Config.Get("DesiredCount")
LogPrefix    = "[Alexandrite]"

----------------------------
--    State Management    --
----------------------------

Moving          = false
TravelStarted   = false
RotationStarted = false
OwnedTarget     = nil
TargetId        = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 90
MoveTimeout      = 180
PathStartTimeout = 5
MenuTimeout      = 20
DismountTimeout  = 10
CombatTimeout    = 180
RewardTimeout    = 30
PollSeconds      = 0.2
ActionDelay      = 1

-----------------
--    Items    --
-----------------

AlexandriteId = 7883
MysteriousMap = 7884
ActiveMap     = 2001223
Poetics       = 28
MapPrice      = 75

---------------
--    Map    --
---------------

MorDhona       = 156
Auriana        = { X = 63.3, Y = 31.15, Z = -736.3 }
Coffer         = "Treasure Coffer"
InteractRange  = 3
DigRange       = 4
ChestRange     = 15
RotationStatus = "RotationSolverReborn.AutorotationActive"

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

function StopRotation()
    if RotationStarted then
        RotationStarted = false
        Execute("/rotation off")
    end
end

function ReleaseTarget()
    if OwnedTarget and not IsBetweenAreas() and HasTarget(OwnedTarget, false, TargetId) then
        ClearTarget()
    end

    OwnedTarget = nil
    TargetId    = nil
end

function OnCleanup()
    StopRotation()
    StopMoving()
    if TravelStarted and LifestreamIsBusy() then
        LifestreamAbort()
    end

    ReleaseTarget()
end

-------------------
--    Prepare    --
-------------------

function CanTravel()
    return not IsDead() and not IsInCombat() and not IsBoundByDuty() and DFGetQueueState() == "None"
end

function AtDestination(zone)
    return CanTravel() and not IsBetweenAreas() and IsInZone(zone)
end

function MenuOpen()
    return IsAddonReady("Talk") or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno")
end

function Ready()
    return CanTravel() and IsPlayerAvailable() and not IsBetweenAreas() and not IsPlayerCasting() and not LifestreamIsBusy() and not PathfindInProgress() and not PathIsRunning() and not MenuOpen()
end

function PrepareAlexandrite()
    if type(DesiredCount) ~= "number" or DesiredCount < 1 or DesiredCount % 1 ~= 0 then
        Echo(string.format("Set DesiredCount to a positive whole number..!!"), LogPrefix)
        LogInfo(string.format("%s Set DesiredCount to a positive whole number..!!", LogPrefix))
        return false
    end

    if not TravelWithRetry or not LifestreamAbort or not DFGetQueueState then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not Ready() or IsAddonReady("AreaMap") then
        Echo(string.format("Close the map and finish any duty, queue, movement or dialogue before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Close the map and finish any duty, queue, movement or dialogue before starting..!!", LogPrefix))
        return false
    end

    if GetItemCount(AlexandriteId) < DesiredCount and CallIpc(RotationStatus, { "bool" }) ~= false then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function TravelToZone(destination)
    TravelStarted = true
    local arrived = Teleport(destination, LoadTimeout)
    TravelStarted = false
    return arrived
end

function ReachZone(zone, destination)
    if not destination or destination == "" then
        Echo(string.format("No aetheryte found for territory %d..!!", zone), LogPrefix)
        LogInfo(string.format("%s No aetheryte found for territory %d..!!", LogPrefix, zone))
        return false
    end

    if not TravelWithRetry(destination, zone, LogPrefix, { travel = TravelToZone, canContinue = CanTravel }) or not AtDestination(zone) or not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Could not reach %s..!!", destination), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, destination))
        return false
    end

    return true
end

function NearPoint(point, range)
    local player = GetPlayerPosition()
    return player and GetDistanceToPoint(point.X, point.Y or player.Y, point.Z) <= range
end

function ReachPoint(zone, point, range, name)
    local deadline = os.time() + MoveTimeout
    while AtDestination(zone) and not IPC.vnavmesh.IsReady() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if os.time() >= deadline or not AtDestination(zone) or not Ready() or not IPC.vnavmesh.IsReady() then
        Echo(string.format("Cannot start navigation to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot start navigation to %s..!!", LogPrefix, name))
        return false
    end

    if not point.Y and not SameFlag(point, ReadFlag()) then
        Echo(string.format("The map flag changed during navigation setup..!!"), LogPrefix)
        LogInfo(string.format("%s The map flag changed during navigation setup..!!", LogPrefix))
        return false
    end

    if not NearPoint(point, range) then
        local startBy = os.time() + PathStartTimeout
        Moving = true
        if point.Y then
            PathfindAndMoveTo(point.X, point.Y, point.Z, IsMounted())
        else
            Execute("/vnav flyflag")
        end

        while os.time() < deadline and AtDestination(zone) and not NearPoint(point, range) do
            if os.time() >= startBy and not PathfindInProgress() and not PathIsRunning() then
                break
            end

            Wait(PollSeconds)
        end

        StopMoving()
    end

    if not AtDestination(zone) or not NearPoint(point, range) or not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Could not reach %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, name))
        return false
    end

    local dismountBy = os.time() + DismountTimeout
    while IsMounted() and AtDestination(zone) and os.time() < dismountBy do
        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end

    if IsMounted() or not AtDestination(zone) or not NearPoint(point, range) or not Ready() then
        Echo(string.format("Cannot act at %s. Check movement and dismounting..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot act at %s. Check movement and dismounting..!!", LogPrefix, name))
        return false
    end

    return true
end

function OpenTarget(name, zone, expectedId)
    if not HasTarget(name, false, expectedId) then
        if not Target(name, nil, nil, false) then
            Echo(string.format("Could not target %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Could not target %s..!!", LogPrefix, name))
            return false
        end

        OwnedTarget = name
        TargetId    = Entity.Target and Entity.Target.EntityId
    end

    local distance = GetDistanceToTarget()
    if not AtDestination(zone) or not Ready() or not HasTarget(name, false, expectedId) or not distance or distance > InteractRange then
        Echo(string.format("Cannot interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot interact with %s..!!", LogPrefix, name))
        return false
    end

    Entity.Target:Interact()
    return true
end

----------------
--    Maps    --
----------------

function MapPrompt()
    local prompt = GetNodeText("SelectYesno", 1, 2):lower()
    return prompt:find("mysterious map", 1, true) ~= nil
end

function BuyMap()
    if GetItemCount(Poetics) < MapPrice then
        Echo(string.format("A Mysterious Map costs %d Poetics. You do not have enough..!!", MapPrice), LogPrefix)
        LogInfo(string.format("%s A Mysterious Map costs %d Poetics. You do not have enough..!!", LogPrefix, MapPrice))
        return false
    end

    if not ReachZone(MorDhona, "Revenant's Toll") or not ReachPoint(MorDhona, Auriana, 1, "Auriana") then
        return false
    end

    if GetItemCount(MysteriousMap) > 0 or GetItemCount(ActiveMap) > 0 then
        return true
    end

    local balance = GetItemCount(Poetics)
    if balance < MapPrice or GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Check Poetics and inventory space before buying a Mysterious Map..!!"), LogPrefix)
        LogInfo(string.format("%s Check Poetics and inventory space before buying a Mysterious Map..!!", LogPrefix))
        return false
    end

    if not OpenTarget("Auriana", MorDhona) then
        return false
    end

    local selected  = false
    local confirmed = false
    local deadline  = os.time() + MenuTimeout
    while AtDestination(MorDhona) and os.time() < deadline do
        if GetItemCount(MysteriousMap) > 0 and GetItemCount(Poetics) == balance - MapPrice and not MenuOpen() and IsPlayerAvailable() then
            ReleaseTarget()
            return true
        end

        if not HasTarget("Auriana") then
            break
        end

        if IsAddonReady("SelectYesno") then
            if selected and not confirmed and GetItemCount(Poetics) == balance and GetItemCount(MysteriousMap) == 0 and MapPrompt() then
                confirmed = true
                Execute("/callback SelectYesno true 0")
            end
        elseif IsAddonReady("SelectIconString") and not selected then
            selected = true
            Execute("/callback SelectIconString true 5")
        elseif IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
        end

        Wait(ActionDelay)
    end

    Echo(string.format("Could not confirm the Mysterious Map purchase. Check inventory before retrying..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the Mysterious Map purchase. Check inventory before retrying..!!", LogPrefix))
    return false
end

function FindMapEntry(menuType)
    local addon = Svc.GameGui:GetAddonByName("SelectIconString", 1)
    if not addon or addon.IsNull or not addon.Address then
        return nil
    end

    local menu = menuType(addon.Address)
    if not menu or menu.EntryCount < 1 then
        return nil
    end

    for entry in luanet.each(menu.Entries) do
        local text = entry.Text
        if text and text:lower():find("mysterious map", 1, true) then
            return entry.Index
        end
    end

    return nil
end

function SelectMapEntry()
    luanet.load_assembly("ECommons")
    local menuType = luanet.import_type("ECommons.UIHelpers.AddonMaster+SelectIconString")
    if not menuType then
        Echo(string.format("Cannot read the Decipher menu with ECommons..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot read the Decipher menu with ECommons..!!", LogPrefix))
        return false
    end

    ExecuteGeneralAction(CharacterAction.GeneralActions.decipher)
    local deadline = os.time() + MenuTimeout
    if not WaitForAddon("SelectIconString", MenuTimeout) then
        Echo(string.format("The Decipher menu did not open..!!"), LogPrefix)
        LogInfo(string.format("%s The Decipher menu did not open..!!", LogPrefix))
        return false
    end

    while CanTravel() and IsAddonReady("SelectIconString") and os.time() < deadline do
        local index = FindMapEntry(menuType)
        if index ~= nil then
            Execute(string.format("/callback SelectIconString true %d", index))
            return true
        end

        Wait(PollSeconds)
    end

    if IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true -1")
    end

    Echo(string.format("Could not find the Mysterious Map in the Decipher menu..!!"), LogPrefix)
    LogInfo(string.format("%s Could not find the Mysterious Map in the Decipher menu..!!", LogPrefix))
    return false
end

function DecipherMap()
    if GetItemCount(ActiveMap) > 0 then
        return true
    end

    if not Ready() or GetItemCount(MysteriousMap) < 1 then
        Echo(string.format("Cannot decipher the Mysterious Map..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot decipher the Mysterious Map..!!", LogPrefix))
        return false
    end

    if not SelectMapEntry() then
        return false
    end

    if not WaitForAddon("SelectYesno", MenuTimeout) then
        Echo(string.format("The Decipher prompt did not appear..!!"), LogPrefix)
        LogInfo(string.format("%s The Decipher prompt did not appear..!!", LogPrefix))
        return false
    end

    if not MapPrompt() or not CanTravel() then
        if IsAddonReady("SelectYesno") then
            Execute("/callback SelectYesno true 1")
        end

        Echo(string.format("Check the Decipher prompt. Only a Mysterious Map can be used..!!"), LogPrefix)
        LogInfo(string.format("%s Check the Decipher prompt. Only a Mysterious Map can be used..!!", LogPrefix))
        return false
    end

    Execute("/callback SelectYesno true 0")
    local deadline = os.time() + MenuTimeout
    repeat
        Wait(PollSeconds)
        if GetItemCount(ActiveMap) > 0 and GetItemCount(MysteriousMap) == 0 and Ready() then
            return true
        end
    until os.time() >= deadline or not CanTravel()

    Echo(string.format("Could not confirm the deciphered Alexandrite Map..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the deciphered Alexandrite Map..!!", LogPrefix))
    return false
end

function ReadFlag()
    if not Instances.Map.IsFlagMarkerSet then
        return nil
    end

    local flag = Instances.Map.Flag
    if not flag or not flag.TerritoryId or flag.TerritoryId == 0 or not flag.XFloat or not flag.YFloat then
        return nil
    end

    return { zone = FlagZoneID(), X = flag.XFloat, Z = flag.YFloat }
end

function SameFlag(first, second)
    return first and second and first.zone == second.zone and first.X == second.X and first.Z == second.Z
end

function LocateMap(previous)
    local current = ReadFlag()
    if not IsAddonReady("AreaMap") or not current or SameFlag(previous, current) then
        Execute("/tmap")
    end

    local deadline = os.time() + MenuTimeout
    repeat
        Wait(PollSeconds)
        local flag = ReadFlag()
        if CanTravel() and IsAddonReady("AreaMap") and flag and not SameFlag(previous, flag) and GetItemCount(ActiveMap) > 0 then
            return true, flag
        end
    until os.time() >= deadline or not CanTravel()

    Echo(string.format("Could not confirm a fresh Alexandrite Map flag. Check Globetrotter..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm a fresh Alexandrite Map flag. Check Globetrotter..!!", LogPrefix))
    return false
end

function DigAtFlag(flag)
    if not IsInZone(flag.zone) and not ReachZone(flag.zone, GetAetheryteName(flag.zone)) then
        return false
    end

    if not Ready() or not SameFlag(flag, ReadFlag()) or GetItemCount(ActiveMap) == 0 then
        Echo(string.format("The active map or flag changed before departure..!!"), LogPrefix)
        LogInfo(string.format("%s The active map or flag changed before departure..!!", LogPrefix))
        return false
    end

    if not NearPoint(flag, DigRange) then
        Mount()
        if not IsMounted() or not SameFlag(flag, ReadFlag()) then
            Echo(string.format("Could not mount or confirm the map flag..!!"), LogPrefix)
            LogInfo(string.format("%s Could not mount or confirm the map flag..!!", LogPrefix))
            return false
        end
    end

    if not ReachPoint(flag.zone, flag, DigRange, "the map flag") then
        return false
    end

    if not SameFlag(flag, ReadFlag()) or GetItemCount(ActiveMap) == 0 then
        Echo(string.format("The map or flag changed before digging..!!"), LogPrefix)
        LogInfo(string.format("%s The map or flag changed before digging..!!", LogPrefix))
        return false
    end

    ExecuteGeneralAction(CharacterAction.GeneralActions.dig)
    local deadline = os.time() + MenuTimeout
    repeat
        Wait(PollSeconds)
        local chest = Entity.GetEntityByName(Coffer)
        if chest and chest.Name == Coffer and chest.IsTargetable and NearPoint(chest.Position, ChestRange) and Ready() then
            return true, chest.EntityId
        end
    until os.time() >= deadline or not AtDestination(flag.zone)

    Echo(string.format("Could not find a Treasure Coffer after digging..!!"), LogPrefix)
    LogInfo(string.format("%s Could not find a Treasure Coffer after digging..!!", LogPrefix))
    return false
end

------------------
--    Coffer    --
------------------

function CollectReward(zone, id, before)
    local deadline = os.time() + RewardTimeout
    local limit    = deadline + CombatTimeout + RewardTimeout
    local fought   = false
    local looted   = false
    while not IsDead() and not IsBetweenAreas() and IsInZone(zone) and not IsBoundByDuty() and DFGetQueueState() == "None" and os.time() < deadline and os.time() < limit do
        if IsInCombat() then
            if not fought then
                deadline = os.time() + CombatTimeout
                fought   = true
            end

            if not RotationStarted and CallIpc(RotationStatus, { "bool" }) == false then
                RotationStarted = true
                Execute("/rotation auto")
            end
        elseif RotationStarted then
            StopRotation()
            deadline = os.time() + RewardTimeout
        elseif GetItemCount(AlexandriteId) > before and Ready() then
            ReleaseTarget()
            return true
        elseif fought and not looted and Ready() then
            local chest = Entity.GetEntityByName(Coffer)
            if chest and chest.EntityId == id and chest.IsTargetable and NearPoint(chest.Position, InteractRange) then
                if not OpenTarget(Coffer, zone, id) then
                    return false
                end

                looted = true
            end
        end

        Wait(PollSeconds)
    end

    StopRotation()
    Echo(string.format("Could not confirm an Alexandrite gain. Check the fight and coffer before retrying..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm an Alexandrite gain. Check the fight and coffer before retrying..!!", LogPrefix))
    return false
end

function OpenCoffer(zone, id, before)
    local chest = Entity.GetEntityByName(Coffer)
    if not id or not chest or chest.EntityId ~= id or not chest.IsTargetable then
        Echo(string.format("The Treasure Coffer changed before opening..!!"), LogPrefix)
        LogInfo(string.format("%s The Treasure Coffer changed before opening..!!", LogPrefix))
        return false
    end

    if not ReachPoint(zone, chest.Position, InteractRange, Coffer) or not OpenTarget(Coffer, zone, id) then
        return false
    end

    if not WaitForAddon("SelectYesno", MenuTimeout) or not HasTarget(Coffer, false, id) or not AtDestination(zone) then
        Echo(string.format("Could not confirm the Treasure Coffer prompt..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the Treasure Coffer prompt..!!", LogPrefix))
        return false
    end

    Execute("/callback SelectYesno true 0")
    return CollectReward(zone, id, before)
end

----------------
--    Main    --
----------------

function RunMap()
    if not Ready() or GetInventoryFreeSlotCount() < 1 or CallIpc(RotationStatus, { "bool" }) ~= false then
        Echo(string.format("Check inventory space, player availability and RotationSolver before the next map..!!"), LogPrefix)
        LogInfo(string.format("%s Check inventory space, player availability and RotationSolver before the next map..!!", LogPrefix))
        return false
    end

    local previous = ReadFlag()
    if GetItemCount(ActiveMap) == 0 and GetItemCount(MysteriousMap) == 0 and not BuyMap() then
        return false
    end

    if not DecipherMap() then
        return false
    end

    local located, flag = LocateMap(previous)
    if not located then
        return false
    end

    local before    = GetItemCount(AlexandriteId)
    local found, id = DigAtFlag(flag)
    if not found then
        return false
    end

    return OpenCoffer(flag.zone, id, before)
end

function RunAlexandrite()
    if not PrepareAlexandrite() then
        return false
    end

    while GetItemCount(AlexandriteId) < DesiredCount do
        if not RunMap() then
            return false
        end

        LogInfo(string.format("%s Alexandrite count -> %d / %d..!!", LogPrefix, GetItemCount(AlexandriteId), DesiredCount))
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Alexandrite script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Alexandrite script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunAlexandrite())

--============================== END =============================--
