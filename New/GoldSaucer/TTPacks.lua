--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.1
description: TT Packs Buying Script - Buys Triple Triad Packs and opens them
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  PackToBuy:
    description: Name of the pack to buy.
    is_choice: true
    choices:
        - "Bronze"
        - "Silver"
        - "Gold"
        - "Mythril"
        - "Imperial"
        - "Dream"
  CardID:
    description: Continues buying packs until this specific card ID is obtained.
    default: 1

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

PackToBuy   = Config.Get("PackToBuy")
CardID      = Config.Get("CardID")
Npc         = { Name = "Triple Triad Trader", Position = { X = -52.42, Y = 1.6, Z = 15.77 } }
LogPrefix   = "[TTPacks]"

--============================ CONSTANT ==========================--

-----------------
--    Packs    --
-----------------

TTPacks = {
    {
        packName        = "Bronze Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 36,
        packId          = 10128
    },
    {
        packName        = "Silver Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 37,
        packId          = 10129
    },
    {
        packName        = "Gold Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 38,
        packId          = 10130
    },
    {
        packName        = "Mythril Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 39,
        packId          = 13380
    },
    {
        packName        = "Imperial Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 40,
        packId          = 17702
    },
    {
        packName        = "Dream Triad Card",
        categoryMenu    = 1,
        subcategoryMenu = 41,
        packId          = 28652
    }
}

--=========================== FUNCTIONS ==========================--

----------------
--    Misc    --
----------------

function DistanceToSeller()
    if IsInZone(144) then -- The Gold Saucer
        Distance_Test = GetDistanceToPoint(Npc.Position.X, Npc.Position.Y, Npc.Position.Z)
        LogInfo(string.format("%s Distance to seller: %.2f", LogPrefix, Distance_Test))
    end
end

function GoToSeller()
    if IsInZone(144) then
        DistanceToSeller()

        if Distance_Test > 0 and Distance_Test < 100 then
            MoveTo(Npc.Position.X, Npc.Position.Y, Npc.Position.Z)
            return
        end
    end

    Teleport("The Gold Saucer")
    MoveTo(Npc.Position.X, Npc.Position.Y, Npc.Position.Z)
end

----------------
--    Main    --
----------------

function Main()
    for _, packs in ipairs(TTPacks) do
        if packs.packName == PackToBuy then
            SelectedPackToBuy = packs
            break
        end
    end

    if not SelectedPackToBuy then
        LogInfo(string.format("%s PackToBuy not found in TTPacks.", LogPrefix))
        return false
    end

    local packCount = GetItemCount(SelectedPackToBuy.packId)
    if packCount > 0 then
        if IsAddonReady("ShopExchangeCurrency") then
            Execute("/callback ShopExchangeCurrency true -1")
        else
            Execute("/item " .. SelectedPackToBuy.packName)
            WaitForPlayer()
            if Inventory.GetItemCount(CardID) > 0 then
                LogInfo(string.format("%s Card obtained, stopping the script.", LogPrefix))
                return false
            end
        end
        return true
    end

    if not HasTarget(Npc.Name) then
        Target(Npc.Name)
        return true
    end

    if IsAddonReady("SelectIconString") then
        Execute("/callback SelectIconString true 0")
        return true
    end

    if IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 0")
        return true
    end

    if IsAddonReady("ShopExchangeCurrency") then
        LogInfo(string.format("%s Buying a new pack: %s.", LogPrefix, SelectedPackToBuy.packName))
        Execute("/callback ShopExchangeCurrency true 0 " .. SelectedPackToBuy.subcategoryMenu .. " 10")
        return true
    end

    Interact(Npc.Name)
end

--=========================== EXECUTION ==========================--

GoToSeller()

while true do
    local executeMain = Main()
    if not executeMain then
        break
    end
    Wait(1)
end

Echo(string.format("Triple Triad Packs script completed successfully..!!"), LogPrefix)
LogInfo(string.format("%s Triple Triad Packs script completed successfully..!!", LogPrefix))

--============================== END =============================--
