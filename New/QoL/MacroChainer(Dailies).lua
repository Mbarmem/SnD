--[=====[
[[SND Metadata]]
author: Mo
version: 3.0.4
description: Macro Chainer - Script for running multiple macros in sequence for daily tasks
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  MacrosToRun:
    description: |
      The macros to run, one after another, in the order listed.
      Enter the exact macro name as it appears in SND and press enter. One macro per line.
      If a macro is already running, wait for it to finish without starting another copy.
    default: []
  StartTimeout:
    description: |
      Seconds to wait for a macro to appear as running before giving up on it.
      A macro that finishes between polls may also reach this timeout.
    default: 10
    min: 1
    max: 120
  RunTimeout:
    description: |
      Maximum seconds to wait for each macro before moving to the next one.
      Only macros started by this chainer are stopped on timeout. An existing run may overlap the next macro.
      Set to 0 for no limit, letting every macro take as long as it needs.
    default: 0
    min: 0
    max: 14400

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

MacrosToRun = Config.Get("MacrosToRun")
LogPrefix   = "[MacroChainer]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil
ChainerName  = nil
KnownMacros  = nil
NamesChecked = false

-------------------
--    Timings    --
-------------------

StartTimeout = Config.Get("StartTimeout")
RunTimeout   = Config.Get("RunTimeout")

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

PollSeconds     = 1
MacroGapSeconds = 1

-------------------
--    Options    --
-------------------

MacroOptions = {
    startTimeout = StartTimeout,
    runTimeout   = (RunTimeout > 0) and RunTimeout or nil,
    pollInterval = PollSeconds,
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the chainer finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro = nil

    if macroName and IsMacroRunning(macroName) then
        StopRunningMacros(macroName)
    end
end

-------------------
--    Prepare    --
-------------------

function PrepareChainer()
    if not MacrosToRun or MacrosToRun.Count == 0 then
        Echo(string.format("No macros configured, add them in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s No macros configured, add them in the script settings..!!", LogPrefix))
        return false
    end

    ChainerName = GetChainerName(MacrosToRun, "MacroChainer(Dailies)", LogPrefix)
    if not ChainerName then
        Echo(string.format("SND macro scheduler unavailable, cannot track macros..!!"), LogPrefix)
        LogInfo(string.format("%s SND macro scheduler unavailable, cannot track macros..!!", LogPrefix))
        return false
    end

    KnownMacros  = GetKnownMacroNames()
    NamesChecked = next(KnownMacros) ~= nil

    return true
end

------------------
--    Macros    --
------------------

function RunDailyMacro(macroName)
    -- Empty names and "all" can turn a targeted stop into a global stop.
    if macroName:match("^%s*$") or macroName:lower():match("^%s*all%s*$") then
        Echo(string.format("Skipping empty or reserved macro name..!!"), LogPrefix)
        LogInfo(string.format("%s Skipping empty or reserved macro name..!!", LogPrefix))
    elseif macroName == ChainerName then
        LogInfo(string.format("%s Skipping the daily chainer itself..!!", LogPrefix))
    elseif NamesChecked and not KnownMacros[macroName] then
        Echo(string.format("Macro not found in SND, check the spelling -> %s..!!", macroName), LogPrefix)
        LogInfo(string.format("%s Macro not found in SND, check the spelling -> %s..!!", LogPrefix, macroName))
    elseif IsMacroRunning(macroName) then
        WaitForExistingMacro(macroName, MacroOptions, LogPrefix)
    else
        LogInfo(string.format("%s Starting macro -> %s..!!", LogPrefix, macroName))
        CurrentMacro = macroName

        local _, outcome = RunMacroAndWait(macroName, MacroOptions)
        CurrentMacro = nil

        LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, macroName, outcome or "Unknown"))
    end
end

----------------
--    Main    --
----------------

function RunDailyChainer()
    if not PrepareChainer() then
        return false
    end

    local macros = MacrosToRun:GetEnumerator()

    while macros:MoveNext() do
        local macroName = tostring(macros.Current)
        RunDailyMacro(macroName)
        Wait(MacroGapSeconds)
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Macro Chainer (Dailies) script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Macro Chainer (Dailies) script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunDailyChainer())

--============================== END =============================--
