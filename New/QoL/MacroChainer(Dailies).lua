--[=====[
[[SND Metadata]]
author: Mo
version: 3.0.2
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

MacrosToRun  = Config.Get("MacrosToRun")
StartTimeout = Config.Get("StartTimeout")
RunTimeout   = Config.Get("RunTimeout")
LogPrefix    = "[MacroChainer]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro = nil

--============================ CONSTANT ==========================--

-------------------
--    Options    --
-------------------

MacroOptions = {
    startTimeout = StartTimeout,
    runTimeout   = (RunTimeout > 0) and RunTimeout or nil,
    pollInterval = 1,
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

----------------
--    Main    --
----------------

function RunDailyMacro(macroName)
    -- Empty names and "all" can turn a targeted stop into a global stop.
    if macroName:match("^%s*$") or macroName:lower():match("^%s*all%s*$") then
        LogInfo(string.format("%s Skipping empty or reserved macro name..!!", LogPrefix))
    elseif macroName == ChainerName then
        LogInfo(string.format("%s Skipping the daily chainer itself..!!", LogPrefix))
    elseif NamesChecked and not KnownMacros[macroName] then
        LogInfo(string.format("%s Macro not found in SND, check the spelling -> %s", LogPrefix, macroName))
    elseif IsMacroRunning(macroName) then
        WaitForExistingMacro(macroName, MacroOptions, LogPrefix)
    else
        LogInfo(string.format("%s Starting macro -> %s", LogPrefix, macroName))
        CurrentMacro = macroName

        local finished = RunMacroAndWait(macroName, MacroOptions)
        CurrentMacro = nil

        if finished then
            LogInfo(string.format("%s Macro stopped running -> %s", LogPrefix, macroName))
        else
            LogInfo(string.format("%s Could not confirm macro completion -> %s", LogPrefix, macroName))
        end
    end
end

--=========================== EXECUTION ==========================--

if not MacrosToRun or MacrosToRun.Count == 0 then
    LogInfo(string.format("%s No macros configured, add them in the script settings..!!", LogPrefix))
    return
end

ChainerName = GetChainerName(MacrosToRun, "MacroChainer(Dailies)", LogPrefix)
if not ChainerName then
    return
end

KnownMacros  = GetKnownMacroNames()
NamesChecked = next(KnownMacros) ~= nil

Macros = MacrosToRun:GetEnumerator()

while Macros:MoveNext() do
    local macroName = tostring(Macros.Current)
    RunDailyMacro(macroName)
    Wait(1)
end

Echo("Macro Chainer (Dailies) script finished..!!", LogPrefix)
LogInfo(string.format("%s Macro Chainer (Dailies) script finished..!!", LogPrefix))

--============================== END =============================--
