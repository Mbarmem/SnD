--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.8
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

Moving        = false
RotationState = { rotation = "off" }
StopReported  = false
MenuOwner     = nil
MapOpened     = false
OwnedTarget   = nil
TargetId      = nil
TargetPos     = nil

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

TravelAttempts    = 3
MorDhona          = 156
MapVendor         = "Auriana"
VendorDestination = "Revenant's Toll"
VendorRange       = 1
VendorReach       = 5
Auriana           = { X = 63.3, Y = 31.15, Z = -736.3 }
Coffer            = "Treasure Coffer"
InteractRange     = 3
DigRange          = 4
ChestRange        = 15

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopMoving()
    if Moving then
        local owned = Moving
        Moving      = false
        PathStopIfStarted(owned)
    end
end

function StopRotation(cleanup)
    if RotationState.rotationPending or RotationState.rotation ~= "off" then
        if not RotationSolverSetModeWithState(RotationState, "off", PollSeconds) then
            if not cleanup or not StopReported then
                StopReported = true
                Echo(string.format("Could not turn off RotationSolver. Check its settings..!!"), LogPrefix)
                LogInfo(string.format("%s Could not turn off RotationSolver. Check its settings..!!", LogPrefix))
            end

            return false
        end
    end

    return true
end

function CloseMap()
    if MapOpened and IsAddonReady("AreaMap") then
        Execute("/callback AreaMap true -1")
    end

    MapOpened = false
end

function CloseMapMenus()
    if MenuOwner == MapVendor and HasTarget(MapVendor, false, TargetId, TargetPos) and IsAddonReady("Talk") then
        Execute("/callback Talk true 0")
        Wait(PollSeconds)
    end

    if MenuOwner == "Decipher" or (MenuOwner == MapVendor and HasTarget(MapVendor, false, TargetId, TargetPos)) then
        if IsAddonReady("SelectYesno") and MapPrompt() then
            Execute("/callback SelectYesno true 1")
        elseif IsAddonReady("SelectIconString") then
            Execute("/callback SelectIconString true -1")
        end
    elseif MenuOwner == Coffer and HasTarget(Coffer, false, TargetId, TargetPos) and CofferPrompt() then
        Execute("/callback SelectYesno true 1")
    end

    MenuOwner = nil

    CloseMap()
end

function ReleaseTarget()
    if OwnedTarget and not IsBetweenAreas() and HasTarget(OwnedTarget, false, TargetId, TargetPos) then
        ClearTarget()
    end

    OwnedTarget = nil
    TargetId    = nil
    TargetPos   = nil
end

function OnCleanup()
    StopRotation(true)
    StopMoving()

    if MenuOwner or MapOpened then
        CloseMapMenus()
    end

    ReleaseTarget()
end

-------------------
--    Prepare    --
-------------------

function AtDestination(zone)
    return CanTravel() and not IsBetweenAreas() and IsInZone(zone)
end

function MenuOpen()
    return IsAddonReady("Talk") or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno")
end

function Ready()
    return CanTravel() and IsPlayerAvailable() and not IsBetweenAreas() and not IsPlayerCasting() and IsMovementIdle() and not MenuOpen()
end

function PrepareAlexandrite()
    if type(DesiredCount) ~= "number" or DesiredCount < 1 or DesiredCount % 1 ~= 0 then
        Echo(string.format("Set DesiredCount to a positive whole number..!!"), LogPrefix)
        LogInfo(string.format("%s Set DesiredCount to a positive whole number..!!", LogPrefix))
        return false
    end

    if type(RotationSolverSetModeWithState) ~= "function" or type(PathStopIfStarted) ~= "function" or type(IsMovementIdle) ~= "function" or type(PathIsIdle) ~= "function" or type(RotationSolverChangeMode) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(CanTravel) ~= "function" or type(InteractTarget) ~= "function" or type(MatchesEntity) ~= "function" or type(TravelWithRetry) ~= "function" or type(LifestreamAbort) ~= "function" or type(Teleport) ~= "function" or type(Dismount) ~= "function" or type(PathfindAndMoveTo) ~= "function" or type(DFGetQueueState) ~= "function" or type(VnavmeshMoveToFlag) ~= "function" or type(VnavmeshIsReady) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not Ready() or IsAddonReady("AreaMap") then
        Echo(string.format("Close the map and finish any duty, queue, movement or dialogue before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Close the map and finish any duty, queue, movement or dialogue before starting..!!", LogPrefix))
        return false
    end

    if GetItemCount(AlexandriteId) < DesiredCount and RotationSolverIsActive() ~= false then
        Echo(string.format("Check that RotationSolver is loaded and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is loaded and its rotation is off..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function TeleportToMapZone(destination)
    return Ready() and Teleport(destination, LoadTimeout)
end

function ReachZone(zone, destination)
    if type(destination) ~= "string" or not destination:find("%S") or destination:find("%c") then
        Echo(string.format("No aetheryte found for territory %d..!!", zone), LogPrefix)
        LogInfo(string.format("%s No aetheryte found for territory %d..!!", LogPrefix, zone))
        return false
    end

    if not TravelWithRetry(destination, zone, LogPrefix, { travel = TeleportToMapZone, canContinue = CanTravel, attempts = TravelAttempts, readyTimeout = LoadTimeout }) or not WaitForPlayer(LoadTimeout) or not AtDestination(zone) or not Ready() then
        Echo(string.format("Could not reach %s..!!", destination), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, destination))
        return false
    end

    return true
end

function NearPoint(point, range)
    local player = GetPlayerPosition()
    return point and point.X and point.Z and player and GetDistanceToPoint(point.X, point.Y or player.Y, point.Z) <= range
end

function ReachPoint(zone, point, range, name)
    local deadline = os.time() + MoveTimeout
    while AtDestination(zone) and not VnavmeshIsReady() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if os.time() >= deadline or not WaitForPlayer(math.min(LoadTimeout, deadline - os.time())) or not AtDestination(zone) or not Ready() or not VnavmeshIsReady() then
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
        if point.Y then
            Moving = PathfindAndMoveTo(point.X, point.Y, point.Z, IsMounted())
        else
            Moving = VnavmeshMoveToFlag(true)
        end

        if not Moving then
            Echo(string.format("Could not start a path to %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Could not start a path to %s..!!", LogPrefix, name))
            return false
        end

        while os.time() < deadline and AtDestination(zone) and not NearPoint(point, range) do
            if os.time() >= startBy and PathIsIdle() then
                break
            end

            Wait(PollSeconds)
        end

        StopMoving()
    end

    if not NearPoint(point, range) or not WaitForPlayer(LoadTimeout) or not AtDestination(zone) or not Ready() then
        Echo(string.format("Could not reach %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, name))
        return false
    end

    if not Dismount(DismountTimeout) or not AtDestination(zone) or not NearPoint(point, range) or not Ready() then
        Echo(string.format("Cannot act at %s. Check movement and dismounting..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot act at %s. Check movement and dismounting..!!", LogPrefix, name))
        return false
    end

    return true
end

function OpenTarget(name, zone, expectedId, expectedPos)
    local target = HasTarget(name, false, expectedId, expectedPos) and Entity.Target or Entity.GetEntityByName(name)
    local id     = target and target.EntityId
    if type(id) ~= "number" or id <= 0 or target.Name ~= name or (expectedId and not MatchesEntity(target, name, expectedId, expectedPos)) or not AtDestination(zone) or not Ready() then
        Echo(string.format("Could not identify %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not identify %s..!!", LogPrefix, name))
        return false
    end

    if OwnedTarget and not MatchesEntity(target, OwnedTarget, TargetId, TargetPos) then
        ReleaseTarget()
    end

    TargetId  = id
    TargetPos = target.Position

    if not HasTarget(name, false, id, TargetPos) then
        OwnedTarget = name

        if not Target(name, nil, nil, false, id, TargetPos) then
            Echo(string.format("Could not target %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Could not target %s..!!", LogPrefix, name))
            return false
        end
    end

    local range = name == MapVendor and VendorReach or InteractRange
    if not AtDestination(zone) or not Ready() or (name == Coffer and RotationSolverIsActive() ~= false) or not InteractTarget(name, id, range, TargetPos) then
        Echo(string.format("Cannot interact with %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot interact with %s..!!", LogPrefix, name))
        return false
    end

    return true
end

----------------
--    Maps    --
----------------

function CofferPrompt()
    local prompt = GetNodeText("SelectYesno", 1, 2):lower()
    return prompt:gsub("%s+", " "):find("open the treasure coffer?", 1, true) ~= nil
end

function MapPrompt()
    local prompt = GetNodeText("SelectYesno", 1, 2):lower()
    prompt = prompt:gsub("%s+", " ")
    if MenuOwner == "Decipher" then
        return prompt:match("^decipher .*mysterious map%?$") ~= nil
    end

    return prompt:match("^exchange " .. MapPrice .. " .+ for a mysterious map%?$") ~= nil
end

function BuyMap()
    if GetItemCount(Poetics) < MapPrice then
        Echo(string.format("A Mysterious Map costs %d Poetics. You do not have enough..!!", MapPrice), LogPrefix)
        LogInfo(string.format("%s A Mysterious Map costs %d Poetics. You do not have enough..!!", LogPrefix, MapPrice))
        return false
    end

    if not ReachZone(MorDhona, VendorDestination) or not ReachPoint(MorDhona, Auriana, VendorRange, MapVendor) then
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

    if not OpenTarget(MapVendor, MorDhona) then
        return false
    end

    MenuOwner = MapVendor

    local selected  = false
    local confirmed = false
    local deadline  = os.time() + MenuTimeout
    while AtDestination(MorDhona) and os.time() < deadline do
        if GetItemCount(MysteriousMap) > 0 and GetItemCount(Poetics) == balance - MapPrice and Ready() then
            MenuOwner = nil

            ReleaseTarget()
            return true
        end

        if not HasTarget(MapVendor, false, TargetId, TargetPos) then
            break
        end

        if IsAddonReady("SelectYesno") then
            if not confirmed and MapPrompt() and GetItemCount(Poetics) == balance and GetItemCount(MysteriousMap) == 0 and GetItemCount(ActiveMap) == 0 and GetInventoryFreeSlotCount() > 0 then
                confirmed = true
                Execute("/callback SelectYesno true 0")
            end
        elseif IsAddonReady("SelectIconString") and not selected and not confirmed then
            selected = true
            Execute("/callback SelectIconString true 5")
        elseif IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
        end

        Wait(ActionDelay)
    end

    Echo(string.format("Could not confirm the Mysterious Map purchase. Check inventory before retrying..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the Mysterious Map purchase. Check inventory before retrying. Prompt %s..!!", LogPrefix, GetNodeText("SelectYesno", 1, 2)))
    return false
end

function FindMapEntry(menuType)
    local addon = Svc.GameGui:GetAddonByName("SelectIconString", 1)
    if not addon or addon.IsNull or not addon.Address or addon.Address == 0 then
        return nil
    end

    local menu = menuType(addon.Address)
    if not menu or not menu.Entries or not menu.EntryCount or menu.EntryCount < 1 then
        return nil
    end

    for entry in luanet.each(menu.Entries) do
        local text = entry and entry.Text
        if text and tostring(text):lower():match("^%s*mysterious map%s*$") and type(entry.Index) == "number" and entry.Index >= 0 and entry.Index % 1 == 0 then
            return entry.Index
        end
    end

    return nil
end

function SelectMapEntry()
    if luanet and luanet.load_assembly then
        luanet.load_assembly("ECommons")
    end

    local menuType = luanet and luanet.each and luanet.import_type and Svc and Svc.GameGui and luanet.import_type("ECommons.UIHelpers.AddonMasterImplementations.AddonMaster+SelectIconString")
    if not menuType then
        Echo(string.format("Cannot read the Decipher menu with ECommons..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot read the Decipher menu with ECommons..!!", LogPrefix))
        return false
    end

    MenuOwner = "Decipher"

    ExecuteGeneralAction(CharacterAction.GeneralActions.decipher)

    if not WaitForAddon("SelectIconString", MenuTimeout) then
        Echo(string.format("The Decipher menu did not open..!!"), LogPrefix)
        LogInfo(string.format("%s The Decipher menu did not open..!!", LogPrefix))
        return false
    end

    local deadline = os.time() + MenuTimeout
    while CanTravel() and IsAddonReady("SelectIconString") and os.time() < deadline do
        local index = FindMapEntry(menuType)
        if index ~= nil then
            Execute(string.format("/callback SelectIconString true %d", index))
            return true
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not find the Mysterious Map in the Decipher menu..!!"), LogPrefix)
    LogInfo(string.format("%s Could not find the Mysterious Map in the Decipher menu..!!", LogPrefix))
    return false
end

function DecipherMap()
    if GetItemCount(ActiveMap) > 0 then
        return true
    end

    if not Ready() or IsAddonReady("AreaMap") or GetItemCount(MysteriousMap) < 1 then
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

    if not MapPrompt() or not CanTravel() or IsBetweenAreas() or GetItemCount(ActiveMap) > 0 or GetItemCount(MysteriousMap) < 1 then
        Echo(string.format("Check the Decipher prompt. Only a Mysterious Map can be used..!!"), LogPrefix)
        LogInfo(string.format("%s Check the Decipher prompt. Only a Mysterious Map can be used. Prompt %s..!!", LogPrefix, GetNodeText("SelectYesno", 1, 2)))
        return false
    end

    MapOpened = true

    Execute("/callback SelectYesno true 0")

    local deadline = os.time() + MenuTimeout
    repeat
        Wait(PollSeconds)

        if GetItemCount(ActiveMap) > 0 and GetItemCount(MysteriousMap) == 0 and Ready() then
            MenuOwner = nil

            return true
        end
    until os.time() >= deadline or not CanTravel()

    Echo(string.format("Could not confirm the deciphered Alexandrite Map..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the deciphered Alexandrite Map..!!", LogPrefix))
    return false
end

function ReadFlag()
    if not Instances or not Instances.Map or not Instances.Map.IsFlagMarkerSet then
        return nil
    end

    local flag = Instances.Map.Flag
    if not flag or not flag.TerritoryId or flag.TerritoryId == 0 or not flag.XFloat or not flag.YFloat then
        return nil
    end

    return { zone = FlagZoneID(), X = flag.XFloat, Z = flag.YFloat }
end

function ResetFlag()
    if ReadFlag() then
        Instances.Map.Flag:SetFlagMapMarker(MorDhona, 0, 0)
        Wait(PollSeconds)
    end

    return ReadFlag()
end

function SameFlag(first, second)
    return first and second and first.zone == second.zone and first.X == second.X and first.Z == second.Z
end

function LocateMap(previous)
    local current = ReadFlag()
    if not CanTravel() or GetItemCount(ActiveMap) < 1 or (not MapOpened and IsAddonReady("AreaMap")) then
        Echo(string.format("Check the active Alexandrite Map and close any open map window..!!"), LogPrefix)
        LogInfo(string.format("%s Check the active Alexandrite Map and close any open map window..!!", LogPrefix))
        return false
    end

    if not IsAddonReady("AreaMap") or not current or SameFlag(previous, current) then
        MapOpened = true

        Execute("/tmap")
    end

    local deadline = os.time() + MenuTimeout
    local retryAt  = os.time() + ActionDelay
    repeat
        Wait(PollSeconds)

        if os.time() >= retryAt and os.time() < deadline and not IsAddonReady("AreaMap") and GetItemCount(ActiveMap) > 0 and Ready() then
            Execute("/tmap")
            retryAt = os.time() + ActionDelay
        end

        local flag = ReadFlag()
        if CanTravel() and IsAddonReady("AreaMap") and flag and not SameFlag(previous, flag) and GetItemCount(ActiveMap) > 0 then
            CloseMap()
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

    if not WaitForPlayer(LoadTimeout) or not AtDestination(flag.zone) or not Ready() or not SameFlag(flag, ReadFlag()) or GetItemCount(ActiveMap) == 0 then
        Echo(string.format("The active map or flag changed before departure..!!"), LogPrefix)
        LogInfo(string.format("%s The active map or flag changed before departure..!!", LogPrefix))
        return false
    end

    if not NearPoint(flag, DigRange) and (not Mount() or not IsMounted() or not SameFlag(flag, ReadFlag())) then
        Echo(string.format("Could not mount or confirm the map flag..!!"), LogPrefix)
        LogInfo(string.format("%s Could not mount or confirm the map flag..!!", LogPrefix))
        return false
    end

    if not ReachPoint(flag.zone, flag, DigRange, "the map flag") then
        return false
    end

    if not SameFlag(flag, ReadFlag()) or GetItemCount(ActiveMap) == 0 then
        Echo(string.format("The map or flag changed before digging..!!"), LogPrefix)
        LogInfo(string.format("%s The map or flag changed before digging..!!", LogPrefix))
        return false
    end

    local existing    = Entity.GetEntityByName(Coffer)
    local previousId  = existing and existing.Name == Coffer and existing.EntityId
    local previousPos = existing and existing.Position

    ExecuteGeneralAction(CharacterAction.GeneralActions.dig)

    local deadline = os.time() + MenuTimeout
    repeat
        Wait(PollSeconds)

        local chest = Entity.GetEntityByName(Coffer)
        if AtDestination(flag.zone) and chest and chest.EntityId and chest.EntityId ~= 0 and chest.Name == Coffer and not MatchesEntity(chest, Coffer, previousId, previousPos) and chest.IsTargetable and NearPoint(chest.Position, ChestRange) and Ready() then
            return true, chest.EntityId, chest.Position
        end
    until os.time() >= deadline or not AtDestination(flag.zone)

    Echo(string.format("Could not find a Treasure Coffer after digging..!!"), LogPrefix)
    LogInfo(string.format("%s Could not find a Treasure Coffer after digging..!!", LogPrefix))
    return false
end

------------------
--    Coffer    --
------------------

function CollectReward(zone, id, position, before)
    local started  = os.time()
    local deadline = started + RewardTimeout
    local limit    = deadline + CombatTimeout + RewardTimeout
    local fought   = false
    local looted   = false
    while not IsDead() and not IsBetweenAreas() and IsInZone(zone) and not IsBoundByDuty() and DFGetQueueState() == "None" and os.time() < deadline and os.time() < limit do
        if IsInCombat() then
            if not fought or RotationState.rotation == "off" then
                deadline = os.time() + CombatTimeout
                fought   = true
                looted   = false
            end

            if not RotationSolverSetModeWithState(RotationState, "auto", PollSeconds) or not RotationSolverIsActive() then
                Echo(string.format("Could not confirm RotationSolver settings..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm RotationSolver settings..!!", LogPrefix))
                return false
            end
        elseif RotationState.rotation ~= "off" then
            if not StopRotation() then
                return false
            end

            deadline = os.time() + RewardTimeout
        elseif GetItemCount(AlexandriteId) > before and Ready() then
            ReleaseTarget()
            return true
        elseif not looted and (fought or os.time() - started >= ActionDelay) and Ready() then
            local chest = Entity.GetEntityByName(Coffer)
            if MatchesEntity(chest, Coffer, id, position) and chest.IsTargetable and NearPoint(chest.Position, InteractRange) then
                if not OpenTarget(Coffer, zone, id, position) then
                    return false
                end

                looted = true
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm an Alexandrite gain. Check the fight and coffer before retrying..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm an Alexandrite gain. Check the fight and coffer before retrying..!!", LogPrefix))
    return false
end

function OpenCoffer(zone, id, position)
    local chest = Entity.GetEntityByName(Coffer)
    if not position or not MatchesEntity(chest, Coffer, id, position) or not chest.Position or not chest.IsTargetable then
        Echo(string.format("The Treasure Coffer changed before opening..!!"), LogPrefix)
        LogInfo(string.format("%s The Treasure Coffer changed before opening..!!", LogPrefix))
        return false
    end

    if not ReachPoint(zone, chest.Position, InteractRange, Coffer) then
        return false
    end

    if RotationSolverIsActive() ~= false or GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Check inventory space and turn off RotationSolver before opening the coffer..!!"), LogPrefix)
        LogInfo(string.format("%s Check inventory space and turn off RotationSolver before opening the coffer..!!", LogPrefix))
        return false
    end

    if not OpenTarget(Coffer, zone, id, position) then
        return false
    end

    MenuOwner = Coffer

    if not WaitForAddon("SelectYesno", MenuTimeout) or not HasTarget(Coffer, false, id, position) or not AtDestination(zone) or not CofferPrompt() or RotationSolverIsActive() ~= false or GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Could not confirm the Treasure Coffer prompt..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the Treasure Coffer prompt. Prompt %s..!!", LogPrefix, GetNodeText("SelectYesno", 1, 2)))
        return false
    end

    local before = GetItemCount(AlexandriteId)

    Execute("/callback SelectYesno true 0")

    MenuOwner = nil

    return CollectReward(zone, id, position, before)
end

-----------------
--    Cycle    --
-----------------

function RunMap()
    if not Ready() or IsAddonReady("AreaMap") or GetInventoryFreeSlotCount() < 1 or RotationSolverIsActive() ~= false then
        Echo(string.format("Check inventory space, player availability and RotationSolver before the next map..!!"), LogPrefix)
        LogInfo(string.format("%s Check inventory space, player availability and RotationSolver before the next map..!!", LogPrefix))
        return false
    end

    if GetItemCount(ActiveMap) == 0 and GetItemCount(MysteriousMap) == 0 and not BuyMap() then
        return false
    end

    local previous = ResetFlag()

    if not DecipherMap() then
        return false
    end

    local located, flag = LocateMap(previous)
    if not located then
        return false
    end

    local found, id, position = DigAtFlag(flag)
    if not found then
        return false
    end

    return OpenCoffer(flag.zone, id, position)
end

----------------
--    Main    --
----------------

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
