--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.3
description: Materia Infusion - Script for ARR Relic Materia Infusion
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  SphereScroll:
    description: Name of the SphereScroll.
    is_choice: true
    choices:
      - "Curtana"
      - "Sphairai"
      - "Bravura"
      - "Gae Bolg"
      - "Artemis Bow"
      - "Thyrus"
      - "Stardust Rod"
      - "The Veil of Wiyu"
      - "Omnilex"
      - "Holy Shield"
      - "Yoshimitsu"
  FirstMateriaToUse:
    description: Materia to use as a first option.
    is_choice: true
    choices:
      - "Heavens' Eye Materia"
      - "Quickarm Materia"
      - "Savage Aim Materia"
      - "Piety Materia"
      - "Savage Might Materia"
      - "Quicktongue Materia"
      - "Battledance Materia"
  SecondMateriaToUse:
    description: Materia to use as a second option.
    is_choice: true
    choices:
      - "Heavens' Eye Materia"
      - "Quickarm Materia"
      - "Savage Aim Materia"
      - "Piety Materia"
      - "Savage Might Materia"
      - "Quicktongue Materia"
      - "Battledance Materia"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

SphereScroll = Config.Get("SphereScroll")
LogPrefix    = "[MateriaInfuse]"

MateriaToUse = {
    [1] = Config.Get("FirstMateriaToUse"),
    [2] = Config.Get("SecondMateriaToUse")
}

----------------------------
--    State Management    --
----------------------------

ControlHeld = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

ScrollTimeout   = 10
InfusionTimeout = 10
CallbackDelay   = 1
PollSeconds     = 0.1
CountTimeout    = 5

-----------------------
--    Scroll Data    --
-----------------------

ScrollList = {
    { itemName = "Curtana",           itemId = 7873 },
    { itemName = "Sphairai",          itemId = 7874 },
    { itemName = "Bravura",           itemId = 7875 },
    { itemName = "Gae Bolg",          itemId = 7876 },
    { itemName = "Artemis Bow",       itemId = 7877 },
    { itemName = "Thyrus",            itemId = 7878 },
    { itemName = "Stardust Rod",      itemId = 7879 },
    { itemName = "The Veil of Wiyu",  itemId = 7880 },
    { itemName = "Omnilex",           itemId = 7881 },
    { itemName = "Holy Shield",       itemId = 7882 },
    { itemName = "Yoshimitsu",        itemId = 9255 }
}

-------------------------
--    Materia Index    --
-------------------------

ItemIndex = {
    { itemName = "Heavens' Eye Materia I",      itemIndex = 0  },
    { itemName = "Heavens' Eye Materia II",     itemIndex = 1  },
    { itemName = "Heavens' Eye Materia III",    itemIndex = 2  },
    { itemName = "Heavens' Eye Materia IV",     itemIndex = 3  },
    { itemName = "Quickarm Materia I",          itemIndex = 4  },
    { itemName = "Quickarm Materia II",         itemIndex = 5  },
    { itemName = "Quickarm Materia III",        itemIndex = 6  },
    { itemName = "Quickarm Materia IV",         itemIndex = 7  },
    { itemName = "Savage Aim Materia I",        itemIndex = 8  },
    { itemName = "Savage Aim Materia II",       itemIndex = 9  },
    { itemName = "Savage Aim Materia III",      itemIndex = 10 },
    { itemName = "Savage Aim Materia IV",       itemIndex = 11 },
    { itemName = "Piety Materia I",             itemIndex = 12 },
    { itemName = "Piety Materia II",            itemIndex = 13 },
    { itemName = "Piety Materia III",           itemIndex = 14 },
    { itemName = "Piety Materia IV",            itemIndex = 15 },
    { itemName = "Savage Might Materia I",      itemIndex = 16 },
    { itemName = "Savage Might Materia II",     itemIndex = 17 },
    { itemName = "Savage Might Materia III",    itemIndex = 18 },
    { itemName = "Savage Might Materia IV",     itemIndex = 19 },
    { itemName = "Quicktongue Materia I",       itemIndex = 20 },
    { itemName = "Quicktongue Materia II",      itemIndex = 21 },
    { itemName = "Quicktongue Materia III",     itemIndex = 22 },
    { itemName = "Quicktongue Materia IV",      itemIndex = 23 },
    { itemName = "Battledance Materia I",       itemIndex = 24 },
    { itemName = "Battledance Materia II",      itemIndex = 25 },
    { itemName = "Battledance Materia III",     itemIndex = 26 },
    { itemName = "Battledance Materia IV",      itemIndex = 27 }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function ReleaseControl()
    if ControlHeld then
        Execute("/release CONTROL")
        ControlHeld = false
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    ReleaseControl()
end

-------------------
--    Prepare    --
-------------------

function GetScrollId()
    for _, scroll in ipairs(ScrollList) do
        if SphereScroll == scroll.itemName then
            return scroll.itemId
        end
    end
end

-------------------------
--    Sphere Scroll    --
-------------------------

function ReadInfusedCount(scrollId, previousCount)
    if GetItemCount(scrollId) <= 0 then
        Echo(string.format("Selected Sphere Scroll is missing from inventory..!!"), LogPrefix)
        LogInfo(string.format("%s Selected Sphere Scroll is missing from inventory..!!", LogPrefix))
        return nil
    end

    if not IsAddonReady("RelicSphereScroll") then
        ControlHeld = true
        Execute("/hold CONTROL")
        Execute("/send KEY_1")
        ReleaseControl()

        if not WaitForAddon("RelicSphereScroll", ScrollTimeout) then
            Echo(string.format("Timed out opening the Sphere Scroll..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out opening the Sphere Scroll..!!", LogPrefix))
            return nil
        end
    end

    -- The player can become available before the displayed count updates.
    local deadline = os.time() + CountTimeout
    while true do
        local count = tonumber(GetNodeText("RelicSphereScroll", 1, 2, 10))
        if count and count >= 0 and count <= 75 and count % 1 == 0 then
            if not previousCount or count > previousCount then
                return count
            end
        end

        if os.time() > deadline then
            break
        end

        Wait(PollSeconds)
    end

    if previousCount then
        Echo(string.format("Could not confirm infusion progress within %d seconds. Check the scroll before retrying..!!", CountTimeout), LogPrefix)
        LogInfo(string.format("%s Could not confirm infusion progress within %d seconds. Check the scroll before retrying..!!", LogPrefix, CountTimeout))
        return nil
    end

    Echo(string.format("Could not read a valid infusion count..!!"), LogPrefix)
    LogInfo(string.format("%s Could not read a valid infusion count..!!", LogPrefix))
    return nil
end

--------------------
--    Infusion    --
--------------------

function InfuseMateria(scrollId, itemIndexMap)
    local materiaRange = {
        { itemName = MateriaToUse[1] .. " I",   minRange = 0,  maxRange = 11 },
        { itemName = MateriaToUse[1] .. " II",  minRange = 11, maxRange = 22 },
        { itemName = MateriaToUse[1] .. " III", minRange = 22, maxRange = 33 },
        { itemName = MateriaToUse[1] .. " IV",  minRange = 33, maxRange = 44 },
        { itemName = MateriaToUse[2] .. " I",   minRange = 44, maxRange = 55 },
        { itemName = MateriaToUse[2] .. " II",  minRange = 55, maxRange = 66 },
        { itemName = MateriaToUse[2] .. " III", minRange = 66, maxRange = 75 }
    }

    local infusedCount = ReadInfusedCount(scrollId)
    if not infusedCount then
        return false
    end

    for _, materia in ipairs(materiaRange) do
        local itemIndex = itemIndexMap[materia.itemName]

        while infusedCount >= materia.minRange and infusedCount < materia.maxRange do
            LogInfo(string.format("%s Infusing %s (Index %d)..!!", LogPrefix, materia.itemName, itemIndex))

            Execute(string.format("/callback RelicSphereScroll true 1 %d", itemIndex))
            Wait(CallbackDelay)
            Execute("/callback RelicSphereScroll true 2")
            Wait(CallbackDelay)

            if not WaitForPlayer(InfusionTimeout) then
                Echo(string.format("Timed out waiting for infusion to complete..!!"), LogPrefix)
                LogInfo(string.format("%s Timed out waiting for infusion to complete..!!", LogPrefix))
                return false
            end

            infusedCount = ReadInfusedCount(scrollId, infusedCount)
            if not infusedCount then
                return false
            end
        end
    end

    return true
end

----------------
--    Main    --
----------------

function RunInfusion()
    local itemIndexMap = {}
    for _, item in ipairs(ItemIndex) do
        itemIndexMap[item.itemName] = item.itemIndex
    end

    local scrollId = GetScrollId()
    if not scrollId then
        Echo(string.format("Choose a valid Sphere Scroll before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Choose a valid Sphere Scroll before starting..!!", LogPrefix))
        return false
    end

    for i = 1, 2 do
        local name = MateriaToUse[i]
        if type(name) ~= "string" or not itemIndexMap[name .. " I"] then
            Echo(string.format("Choose a valid materia for option %d..!!", i), LogPrefix)
            LogInfo(string.format("%s Choose a valid materia for option %d..!!", LogPrefix, i))
            return false
        end
    end

    return InfuseMateria(scrollId, itemIndexMap)
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Materia Infusion script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Materia Infusion script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunInfusion())

--============================== END =============================--
