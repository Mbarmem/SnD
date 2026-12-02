--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Weeklies Macro - Macro for enabling or disabling Weeklies collection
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

LogPrefix = "[WeekliesMacro]"

--=========================== EXECUTION ==========================--

local status = ToggleCollection("Weeklies", {
    runAfterEnable = "MacroChainer(Weeklies)",
    waitFor = { "AutoDuty", "RotationSolver" },
    shouldRun = function()
        return (not Player.Bingo.HasWeeklyBingoJournal)
            or Player.Bingo.IsWeeklyBingoExpired
            or (Player.Bingo.WeeklyBingoNumPlacedStickers == 9)
    end
})

Echo(string.format("|| Weeklies %s ||", status), LogPrefix)
LogInfo(string.format("%s Weeklies collection: %s", LogPrefix, status))

--============================== END =============================--
