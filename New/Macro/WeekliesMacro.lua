--[=====[
[[SND Metadata]]
author: Mo
version: 2.3.0
description: Weeklies Macro - Toggle Weeklies or run the weekly chainer for a missing, expired or full journal
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  RunTimeout:
    description: Maximum seconds to run the entire weekly chainer. Set to 0 for no limit.
    default: 0
    min: 0

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

RunTimeout = Config.Get("RunTimeout")
LogPrefix  = "[WeekliesMacro]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil
Switching    = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

StartTimeout = 10
PollSeconds  = 1

---------------
--    Run    --
---------------

Collection  = "Weeklies"
Chainer     = "MacroChainer(Weeklies)"
MaxStickers = 9

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro = nil

    if macroName and IsMacroRunning(macroName) then
        StopRunningMacros(macroName)
    end

    if Switching then
        EndCollection()
    end
end

-------------------
--    Prepare    --
-------------------

function NeedsJournal()
    local bingo = Player and Player.Bingo
    if not bingo or bingo.HasWeeklyBingoJournal == nil then
        return nil
    end

    if not bingo.HasWeeklyBingoJournal or bingo.IsWeeklyBingoExpired then
        return true
    end

    local stickers = bingo.WeeklyBingoNumPlacedStickers
    if bingo.IsWeeklyBingoExpired == nil or type(stickers) ~= "number" or stickers < 0 or stickers > MaxStickers or stickers % 1 ~= 0 then
        return nil
    end

    return stickers == MaxStickers
end

-------------------
--    Chainer    --
-------------------

function RunWeeklyChainer()
    if type(RunTimeout) ~= "number" or RunTimeout < 0 or RunTimeout % 1 ~= 0 then
        Echo(string.format("Set RunTimeout to a whole number of seconds or 0 for no limit..!!"), LogPrefix)
        LogInfo(string.format("%s Set RunTimeout to a whole number of seconds or 0 for no limit..!!", LogPrefix))
        return false
    end

    CurrentMacro = Chainer

    local success, outcome = RunMacroAndWait(Chainer, {
        startTimeout = StartTimeout,
        runTimeout   = RunTimeout > 0 and RunTimeout or nil,
        pollInterval = PollSeconds
    })

    CurrentMacro = nil
    LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, Chainer, outcome or "Unknown"))

    if not success then
        Echo(string.format("%s did not complete (%s)..!!", Chainer, outcome or "Unknown"), LogPrefix)
        LogInfo(string.format("%s %s did not complete (%s)..!!", LogPrefix, Chainer, outcome or "Unknown"))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunWeekliesMacro()
    local state = GetMacroRunState(Chainer)
    if state == "Unavailable" then
        Echo(string.format("Could not check the weekly chainer in SND..!!"), LogPrefix)
        LogInfo(string.format("%s Could not check the weekly chainer in SND..!!", LogPrefix))
        return false
    end

    if IsActiveMacroState(state) then
        Echo(string.format("%s is already active. Leaving it running..!!", Chainer), LogPrefix)
        LogInfo(string.format("%s %s is already active. Leaving it running..!!", LogPrefix, Chainer))
        return false
    end

    local enabled = IsCollectionEnabled(Collection)
    if enabled == nil then
        Echo(string.format("Could not read the Weeklies collection..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the Weeklies collection..!!", LogPrefix))
        return false
    end

    if not enabled then
        local needed = NeedsJournal()
        if needed == nil then
            Echo(string.format("Could not read the Wondrous Tails journal..!!"), LogPrefix)
            LogInfo(string.format("%s Could not read the Wondrous Tails journal..!!", LogPrefix))
            return false
        end

        if needed then
            return RunWeeklyChainer()
        end
    end

    Switching = true

    local status = ToggleCollection(Collection)

    Switching = false

    if status == "Failed" then
        Echo(string.format("Could not toggle the Weeklies collection..!!"), LogPrefix)
        LogInfo(string.format("%s Could not toggle the Weeklies collection..!!", LogPrefix))
        return false
    end

    Echo(string.format("Weeklies collection status -> %s..!!", status), LogPrefix)
    LogInfo(string.format("%s Weeklies collection status -> %s..!!", LogPrefix, status))
    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("WeekliesMacro script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s WeekliesMacro script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunWeekliesMacro())

--============================== END =============================--
