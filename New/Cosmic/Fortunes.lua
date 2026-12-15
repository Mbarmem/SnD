--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Cosmic Exploration - Play Cosmic Fortunes in the current sector
plugin_dependencies:
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  FullAuto:
    description: Choose and spin automatically. Disable to choose and spin yourself within 120 seconds. Both modes accept affordable repeats.
    default: true
  MinimumCreditsLeft:
    description: Sector credits to keep after each 1000-credit play. An already open wheel can still be finished.
    default: 0
    min: 0
    max: 10000

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

FullAuto           = Config.Get("FullAuto")
MinimumCreditsLeft = Config.Get("MinimumCreditsLeft")
LogPrefix          = "[CosmicFortunes]"

----------------------------
--    State Management    --
----------------------------

Sector      = nil
SectorId    = nil
Moving      = false
TargetOwned = false
TargetId    = nil
CreditLimit = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout      = 60
MoveTimeout      = 90
PathStartTimeout = 5
MenuTimeout      = 30
WheelTimeout     = 30
ManualTimeout    = 120
SelectionDelay   = 1
DialogueDelay    = 0.5
PollSeconds      = 0.1

-------------------
--    Sectors    --
-------------------

NpcName  = "Orbitingway"
NpcRange = 3
PlayCost = 1000
Sectors  = {
    [1237] = { name = "Sinus Ardorum", creditId = 45691 },
    [1291] = { name = "Phaenna",       creditId = 48146 },
    [1310] = { name = "Oizys",         creditId = 48147 },
    [1319] = { name = "Auxesia",       creditId = 48148 }
}

-----------------
--    Items    --
-----------------

ItemsWanted = {
    -- Sinus Ardorum
    [44505] = 200, -- Vacuum Suit Identification Key
    [47937] = 50,  -- Cosmosuit Coffer
    [44509] = 25,  -- Ballroom Etiquette - Personal Perfection
    [47966] = 25,  -- Micro Rover
    [48160] = 5,   -- Loparasol
    [48154] = 5,   -- The Faces We Wear - Tinted Sunglasses

    -- Phaenna
    [47973] = 200, -- Warp Loader Identification Key
    [47095] = 50,  -- Star Pilot Attire Coffer
    [46795] = 25,  -- Ballroom Etiquette - Anticipating Exertion
    [46782] = 25,  -- Model Suit
    [46840] = 5,   -- The Faces We Wear - Scaevan Headgear

    -- Oizys
    [50441] = 200, -- Volatile Gravity Vacuum Suit Identification Key
    [50828] = 50,  -- Powersuit Coffer
    [50323] = 25,  -- Droningway
    [50458] = 5,   -- The Faces We Wear - Holovisor
    [50455] = 5,   -- The Faces We Wear - Holospecs

    -- Auxesia
    [52267] = 200, -- Cosmic Armored Weapon Beta Identification Key
    [52605] = 25,  -- Cosmic Operator's Attire Coffer
    [52275] = 25,  -- Lite-loader
    [52449] = 5    -- The Faces We Wear - Wrap-around Sunglasses
}

------------------
--    Wheels    --
------------------

LeftItemIndex  = 89
RightItemIndex = 138
ItemStride     = 7
WheelSlots     = 7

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

function OnCleanup()
    StopMoving()
    if TargetOwned and not IsBetweenAreas() and IsInZone(SectorId) and HasTarget(NpcName, false, TargetId) then
        ClearTarget()
    end

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function InSector()
    return not IsBetweenAreas() and IsInZone(SectorId) and not IsDead() and not IsInCombat()
end

function LotteryReady()
    return InSector() and IsAddonReady("WKSLottery")
end

function PrepareFortunes()
    if type(FullAuto) ~= "boolean" or type(MinimumCreditsLeft) ~= "number" or MinimumCreditsLeft % 1 ~= 0 or MinimumCreditsLeft < 0 or MinimumCreditsLeft > 10000 then
        Echo(string.format("Check FullAuto and set MinimumCreditsLeft to a whole number from 0 to 10000..!!"), LogPrefix)
        LogInfo(string.format("%s Check FullAuto and set MinimumCreditsLeft to a whole number from 0 to 10000..!!", LogPrefix))
        return false
    end

    SectorId = GetZoneID()
    Sector   = Sectors[SectorId]
    if not Sector or not InSector() then
        Echo(string.format("Start Cosmic Fortunes in Sinus Ardorum, Phaenna, Oizys or Auxesia..!!"), LogPrefix)
        LogInfo(string.format("%s Start Cosmic Fortunes in Sinus Ardorum, Phaenna, Oizys or Auxesia..!!", LogPrefix))
        return false
    end

    if IsAddonReady("SelectYesno") or IsAddonReady("SelectString") or IsAddonReady("Talk") or PathfindInProgress() or PathIsRunning() then
        Echo(string.format("Finish moving and close other dialogue windows before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish moving and close other dialogue windows before starting..!!", LogPrefix))
        return false
    end

    CreditLimit = GetItemCount(Sector.creditId)
    return true
end

function CanPay()
    CreditLimit = math.min(CreditLimit, GetItemCount(Sector.creditId))
    return CreditLimit >= MinimumCreditsLeft + PlayCost
end

----------------
--    Move    --
----------------

function FindOrbitingway()
    local npc = Entity.GetEntityByName(NpcName)
    if npc and npc.Name == NpcName then
        return npc.Position
    end
end

function MoveToOrbitingway()
    if not WaitForPlayer(LoadTimeout) or not InSector() or PathfindInProgress() or PathIsRunning() then
        Echo(string.format("Cannot approach Orbitingway right now..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot approach Orbitingway right now..!!", LogPrefix))
        return false
    end

    local position = FindOrbitingway()
    if not position then
        ExecuteAction(CharacterAction.Actions.stellarReturn)
        local deadline = os.time() + LoadTimeout
        repeat
            Wait(DialogueDelay)
            if not IsBetweenAreas() and not IsInZone(SectorId) then
                break
            end

            if InSector() and IsPlayerAvailable() and not IsPlayerCasting() then
                position = FindOrbitingway()
            end
        until position or os.time() >= deadline
    end

    if not position or not InSector() then
        Echo(string.format("Could not locate Orbitingway in %s. Move closer to the hub and retry..!!", Sector.name), LogPrefix)
        LogInfo(string.format("%s Could not locate Orbitingway in %s. Move closer to the hub and retry..!!", LogPrefix, Sector.name))
        return false
    end

    local x, y, z = position.X, position.Y, position.Z
    if GetDistanceToPoint(x, y, z) > NpcRange then
        local readyBy = os.time() + LoadTimeout
        while InSector() and not IPC.vnavmesh.IsReady() and os.time() < readyBy do
            Wait(PollSeconds)
        end

        if not InSector() or not IPC.vnavmesh.IsReady() or PathfindInProgress() or PathIsRunning() then
            Echo(string.format("Navigation unavailable in %s..!!", Sector.name), LogPrefix)
            LogInfo(string.format("%s Navigation unavailable in %s..!!", LogPrefix, Sector.name))
            return false
        end

        local started  = os.time()
        local deadline = started + MoveTimeout
        Moving = true
        PathfindAndMoveTo(x, y, z, false)
        while InSector() and os.time() < deadline and GetDistanceToPoint(x, y, z) > NpcRange do
            if os.time() >= started + PathStartTimeout and not PathfindInProgress() and not PathIsRunning() then
                break
            end

            Wait(PollSeconds)
        end

        StopMoving()
    end

    if not WaitForPlayer(LoadTimeout) or not InSector() or GetDistanceToPoint(x, y, z) > NpcRange or PathfindInProgress() or PathIsRunning() then
        Echo(string.format("Could not reach Orbitingway in %s..!!", Sector.name), LogPrefix)
        LogInfo(string.format("%s Could not reach Orbitingway in %s..!!", LogPrefix, Sector.name))
        return false
    end

    return true
end

--------------------
--    Dialogue    --
--------------------

function OpenLottery()
    if not HasTarget(NpcName) then
        if not Target(NpcName, nil, nil, false) then
            Echo(string.format("Could not target Orbitingway..!!"), LogPrefix)
            LogInfo(string.format("%s Could not target Orbitingway..!!", LogPrefix))
            return false
        end

        TargetOwned = true
    end

    local target = Entity.Target
    if not target or target.Name ~= NpcName or not InSector() or IsAddonReady("SelectString") or IsAddonReady("Talk") or IsAddonReady("SelectYesno") then
        Echo(string.format("Cannot start a conversation with Orbitingway..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot start a conversation with Orbitingway..!!", LogPrefix))
        return false
    end

    TargetId = target.EntityId
    if not CanPay() then
        return true, false
    end

    target:Interact()
    local deadline = os.time() + MenuTimeout
    local selected = false
    while InSector() and os.time() < deadline do
        if LotteryReady() then
            return true, true
        end

        if not HasTarget(NpcName, false, TargetId) or IsAddonReady("SelectYesno") then
            break
        end

        local menu = IsAddonReady("SelectString")
        if menu and not selected then
            if not CanPay() then
                Execute("/callback SelectString true -1")
                return true, false
            end

            Execute("/callback SelectString true 0")
            selected = true
        elseif not menu and IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
        end

        Wait(DialogueDelay)
    end

    Echo(string.format("Could not open Cosmic Fortunes with Orbitingway..!!"), LogPrefix)
    LogInfo(string.format("%s Could not open Cosmic Fortunes with Orbitingway..!!", LogPrefix))
    return false
end

------------------
--    Wheels    --
------------------

function WheelsVisible()
    return IsNodeVisible("WKSLottery", 1, 30) and IsNodeVisible("WKSLottery", 1, 40)
end

function WheelWeight(addon, startIndex, wheel)
    local total   = 0
    local count   = 0
    local visible = 0
    for slot = 0, WheelSlots - 1 do
        local value  = addon:GetAtkValue(startIndex + slot * ItemStride)
        local itemId = value and tonumber(value.ValueString)
        if not itemId or itemId < 0 or itemId % 1 ~= 0 then
            return nil
        end

        if itemId > 0 then
            total = total + (ItemsWanted[itemId] or 0)
            count = count + 1
        end

        if IsNodeVisible("WKSLottery", 1, wheel, wheel + slot + 1) then
            visible = visible + 1
        end
    end

    return count > 0 and count == visible and total or nil
end

function ReadWheelWeights()
    local addon = Addons.GetAddon("WKSLottery")
    if not addon or not addon.Exists or not addon.Ready then
        return nil
    end

    return WheelWeight(addon, LeftItemIndex, 30), WheelWeight(addon, RightItemIndex, 40)
end

function RecommendWheel()
    local deadline = os.time() + WheelTimeout
    while LotteryReady() and os.time() < deadline do
        if WheelsVisible() then
            local first, second = ReadWheelWeights()
            if first and second and LotteryReady() and WheelsVisible() then
                if first == second then
                    local wheel = math.random(0, 1)
                    Echo(string.format("Both wheels score %d. Random pick is wheel %d..!!", first, wheel + 1), LogPrefix)
                    LogInfo(string.format("%s Both wheels score %d. Random pick is wheel %d..!!", LogPrefix, first, wheel + 1))
                    return true, wheel
                elseif first > second then
                    Echo(string.format("First wheel is better (%d vs %d)..!!", first, second), LogPrefix)
                    LogInfo(string.format("%s First wheel is better (%d vs %d)..!!", LogPrefix, first, second))
                else
                    Echo(string.format("Second wheel is better (%d vs %d)..!!", second, first), LogPrefix)
                    LogInfo(string.format("%s Second wheel is better (%d vs %d)..!!", LogPrefix, second, first))
                end

                return true, second > first and 1 or 0
            end
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not read both Cosmic Fortunes wheels..!!"), LogPrefix)
    LogInfo(string.format("%s Could not read both Cosmic Fortunes wheels..!!", LogPrefix))
    return false
end

function SpinWheel(wheel)
    if not LotteryReady() or not WheelsVisible() then
        Echo(string.format("Cosmic Fortunes closed or the wheels changed before selection..!!"), LogPrefix)
        LogInfo(string.format("%s Cosmic Fortunes closed or the wheels changed before selection..!!", LogPrefix))
        return false
    end

    if FullAuto then
        Execute(string.format("/callback WKSLottery true 0 %d", wheel))
        Wait(SelectionDelay)
        if not LotteryReady() then
            Echo(string.format("Cosmic Fortunes closed before the spin..!!"), LogPrefix)
            LogInfo(string.format("%s Cosmic Fortunes closed before the spin..!!", LogPrefix))
            return false
        end

        Execute("/callback WKSLottery true 1 0")
    end

    local deadline = os.time() + (FullAuto and WheelTimeout or ManualTimeout)
    while LotteryReady() and os.time() < deadline do
        if not IsNodeVisible("WKSLottery", 1, 30) and not IsNodeVisible("WKSLottery", 1, 40) then
            return true
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm the Cosmic Fortunes spin..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the Cosmic Fortunes spin..!!", LogPrefix))
    return false
end

function CollectReward()
    if not FullAuto then
        Wait(SelectionDelay)
    end

    for step = 0, 2 do
        if not LotteryReady() or IsNodeVisible("WKSLottery", 1, 30) or IsNodeVisible("WKSLottery", 1, 40) then
            Echo(string.format("Cosmic Fortunes changed before collecting the reward..!!"), LogPrefix)
            LogInfo(string.format("%s Cosmic Fortunes changed before collecting the reward..!!", LogPrefix))
            return false
        end

        Execute(string.format("/callback WKSLottery true %d 0", step))
        Wait(PollSeconds)
    end

    return true
end

function AskForNextPlay()
    local deadline = os.time() + MenuTimeout
    while InSector() and os.time() < deadline do
        if IsAddonReady("SelectYesno") then
            if not LotteryReady() and not HasTarget(NpcName, false, TargetId) then
                Echo(string.format("Cannot confirm the repeat prompt belongs to Cosmic Fortunes..!!"), LogPrefix)
                LogInfo(string.format("%s Cannot confirm the repeat prompt belongs to Cosmic Fortunes..!!", LogPrefix))
                return false
            end

            local balance = math.min(CreditLimit, GetItemCount(Sector.creditId))
            if balance < MinimumCreditsLeft + PlayCost then
                Execute("/callback SelectYesno true 1")
                return true, false
            end

            CreditLimit = balance - PlayCost
            Execute("/callback SelectYesno true 0")
            while InSector() and os.time() < deadline do
                Wait(PollSeconds)
                if LotteryReady() and not IsAddonReady("SelectYesno") then
                    return true, true
                end
            end

            break
        end

        if not LotteryReady() and IsAddonReady("Talk") and HasTarget(NpcName, false, TargetId) then
            Execute("/callback Talk true 0")
            if not CanPay() then
                while os.time() < deadline do
                    Wait(DialogueDelay)
                    if not InSector() or not HasTarget(NpcName, false, TargetId) or IsAddonReady("SelectYesno") or not IsAddonReady("Talk") then
                        break
                    end

                    Execute("/callback Talk true 0")
                end

                return true, false
            end
        end

        Wait(DialogueDelay)
    end

    Echo(string.format("Could not confirm the next Cosmic Fortunes play..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm the next Cosmic Fortunes play..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunFortunes()
    if not PrepareFortunes() then
        return false
    end

    if not LotteryReady() then
        if not CanPay() then
            Echo(string.format("Keeping your %s credit reserve. No new play is affordable..!!", Sector.name), LogPrefix)
            LogInfo(string.format("%s Keeping your %s credit reserve. No new play is affordable..!!", LogPrefix, Sector.name))
            return true
        end

        if not MoveToOrbitingway() then
            return false
        end

        local success, opened = OpenLottery()
        if not success then
            return false
        end

        if not opened then
            Echo(string.format("Keeping your %s credit reserve. No new play is affordable..!!", Sector.name), LogPrefix)
            LogInfo(string.format("%s Keeping your %s credit reserve. No new play is affordable..!!", LogPrefix, Sector.name))
            return true
        end

        CreditLimit = CreditLimit - PlayCost
    end

    while true do
        local ready, wheel = RecommendWheel()
        if not ready or not SpinWheel(wheel) or not CollectReward() then
            return false
        end

        local success, again = AskForNextPlay()
        if not success then
            return false
        end

        if not again then
            return true
        end
    end
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Fortunes script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Fortunes script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunFortunes())

--============================== END =============================--
