--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.0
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

JournalNeeded = (not Player.Bingo.HasWeeklyBingoJournal)
    or Player.Bingo.IsWeeklyBingoExpired
    or (Player.Bingo.WeeklyBingoNumPlacedStickers == 9)

-- The chainer turns Weeklies on and off itself; left off here so it knows to turn it off again
if JournalNeeded and IsCollectionEnabled("Weeklies") == false then
    Execute("/snd")
    Wait(1)
    Execute("/snd run MacroChainer(Weeklies)")
    Status = "Running"
else
    Status = ToggleCollection("Weeklies")
end

Echo(string.format("|| Weeklies %s ||", Status), LogPrefix)
LogInfo(string.format("%s Weeklies collection: %s", LogPrefix, Status))

--============================== END =============================--
