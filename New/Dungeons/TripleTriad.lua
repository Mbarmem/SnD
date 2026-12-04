--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.0
description: Dungeon Farm for TT Cards - A barebones script
plugin_dependencies:
- AutoDuty
- Automaton
- BossModReborn
- Lifestream
- RotationSolver
- SkipCutscene
- TextAdvance
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

LogPrefix = "[TTFarmer]"

--============================ CONSTANT ==========================--

--------------------
--    Dungeons    --
--------------------

Dungeons = {
    {
        Name         = "Pharos Sirius (Hard)",
        dutyId       = 510,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 13369,
    },
    {
        Name         = "The Drowned City Of Skalla",
        dutyId       = 1172,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 21184,
    },
    {
        Name         = "The Ghimlyt Dark",
        dutyId       = 1174,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 24872,
    },
    {
        Name         = "The Burn",
        dutyId       = 1173,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23910,
    },
    {
        Name         = "Saint Mocianne's Arboretum (Hard)",
        dutyId       = 788,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23909,
    },
    {
        Name         = "Baelsar's Wall",
        dutyId       = 1114,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 17683,
    },
    {
        Name         = "The Fractal Continuum (Hard)",
        dutyId       = 743,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 22381,
    },
    {
        Name         = "The Swallow's Compass",
        dutyId       = 768,
        dutyMode     = "Regular",
        dutyUnsynced = "true",
        cardId       = 23047,
    },
}

--=========================== EXECUTION ==========================--

for _, cards in ipairs(Dungeons) do
    RunCount = 1
    while GetItemCount(cards.cardId) < 1 do
        LogInfo(string.format("%s [Run: %d] DutyMode: %s - %s", LogPrefix, RunCount, cards.dutyMode, cards.Name))

        AutoDutyConfig("Meta.Unsynced", cards.dutyUnsynced)
        AutoDutyConfig("Meta.DutyModeEnum", cards.dutyMode)
        AutoDutyRun(cards.dutyId, 1, true)

        Execute("/bmrai on")
        Execute("/rotation auto")

        WaitForCondition("BoundByDuty", true)

        repeat
            Wait(1)
        until not AutoDutyIsRunning()

        WaitForPlayer()
        RunCount = RunCount + 1
    end
    LogInfo(string.format("%s %s is done.", LogPrefix, cards.Name))
end

Echo(string.format("Triple Triad Farmer script completed successfully..!!"), LogPrefix)
LogInfo(string.format("%s Triple Triad Farmer script completed successfully..!!", LogPrefix))

--============================== END =============================--
