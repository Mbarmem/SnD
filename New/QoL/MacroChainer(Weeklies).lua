--[=====[
[[SND Metadata]]
author: Mo
version: 3.2.0
description: Macro Chainer - Script for running multiple macros in sequence for weekly tasks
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

CollectionStarted = false
RestoreReported   = false
PreviousMacro     = nil
RefusedExit       = nil
CurrentMacro      = nil
ChainerName       = nil
KnownMacros       = nil
NamesChecked      = false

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

ScriptName = "MacroChainer(Weeklies)"
Collection = "Weeklies"

MacroOptions = {
    startTimeout = StartTimeout,
    runTimeout   = (RunTimeout > 0) and RunTimeout or nil,
    pollInterval = PollSeconds,
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if not Collection then
        return true
    end

    CollectionStarted = not RunCollection

    local success, reason = StartCollection(Collection)
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
        return false
    end

    return true
end

function ResumeRunCollection(macroName)
    if not CollectionStarted then
        return true
    end

    local success = ResumeCollection()
    if not success then
        Echo(string.format("Could not resume %s after -> %s..!!", Collection, macroName), LogPrefix)
        LogInfo(string.format("%s Could not resume %s after -> %s..!!", LogPrefix, Collection, macroName))
        return false
    end

    return true
end

function RestoreRunCollection()
    if not CollectionStarted then
        return true
    end

    CollectionStarted = not EndCollection()
    if CollectionStarted then
        if not RestoreReported then
            RestoreReported = true
            Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
            LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
        end

        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the chainer finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro    = nil
    if macroName then
        if IsMacroRunning(macroName) then
            StopRunningMacros(macroName)
        end

        -- Give the child time to finish its own collection cleanup.
        ResumeRunCollection(macroName)
    end

    RestoreRunCollection()
end

-------------------
--    Prepare    --
-------------------

function PrepareChainer()
    if type(WaitForDutyRelease) ~= "function" or type(RefusedDuty) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting the chainer..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting the chainer..!!", LogPrefix))
        return false
    end

    if not MacrosToRun or MacrosToRun.Count == 0 then
        Echo(string.format("No macros configured, add them in the script settings..!!"), LogPrefix)
        LogInfo(string.format("%s No macros configured, add them in the script settings..!!", LogPrefix))
        return false
    end

    ChainerName = GetChainerName(MacrosToRun, ScriptName, LogPrefix)
    if not ChainerName then
        Echo(string.format("SND macro scheduler unavailable, cannot track macros. Aborting..!!"), LogPrefix)
        return false
    end

    KnownMacros  = GetKnownMacroNames()
    NamesChecked = next(KnownMacros) ~= nil

    return EnableRunCollection()
end

------------------
--    Macros    --
------------------

function WaitForHandoff(previousMacro)
    if RefusedExit and RefusedExit == RefusedDuty() then
        return
    end

    RefusedExit = nil

    local watch = {}
    if not WaitForDutyRelease(watch, previousMacro, LogPrefix) then
        RefusedExit = watch.refused
        if watch.partyBlocked then
            Echo(string.format("Still in a party after %s. Skipped leaving the duty. Continuing the chain..!!", previousMacro), LogPrefix)
            LogInfo(string.format("%s Still in a party after %s. Skipped leaving the duty. Continuing the chain..!!", LogPrefix, previousMacro))
        else
            Echo(string.format("Player still busy after %s. Continuing the chain anyway..!!", previousMacro), LogPrefix)
            LogInfo(string.format("%s Player still busy after %s. Continuing the chain anyway..!!", LogPrefix, previousMacro))
        end
    end
end

function RunWeeklyMacro(macroName)
    -- Empty names and "all" can turn a targeted stop into a global stop.
    if macroName:match("^%s*$") or macroName:lower():match("^%s*all%s*$") then
        Echo(string.format("Skipping empty or reserved macro name..!!"), LogPrefix)
        LogInfo(string.format("%s Skipping empty or reserved macro name..!!", LogPrefix))
    elseif macroName == ChainerName then
        LogInfo(string.format("%s Skipping the chainer itself..!!", LogPrefix))
    elseif NamesChecked and not KnownMacros[macroName] then
        Echo(string.format("Macro not found in SND, check the spelling -> %s..!!", macroName), LogPrefix)
        LogInfo(string.format("%s Macro not found in SND, check the spelling -> %s..!!", LogPrefix, macroName))
    else
        local running = IsMacroRunning(macroName)
        if not running and PreviousMacro and not IsMacroRunning(PreviousMacro) then
            WaitForHandoff(PreviousMacro)
        end

        if running or IsMacroRunning(macroName) then
            if not WaitForExistingMacro(macroName, MacroOptions, LogPrefix) then
                Echo(string.format("Timed out waiting, leaving macro running -> %s..!!", macroName), LogPrefix)
            end

            PreviousMacro = macroName
            return ResumeRunCollection(macroName)
        end

        LogInfo(string.format("%s Starting macro -> %s..!!", LogPrefix, macroName))
        CurrentMacro = macroName

        local _, outcome = RunMacroAndWait(macroName, MacroOptions)
        CurrentMacro  = nil
        PreviousMacro = macroName

        if outcome == "RunTimeout" or outcome == "StartTimeout" then
            Echo(string.format("%s: %s. Continuing..!!", macroName, outcome), LogPrefix)
            LogInfo(string.format("%s %s: %s. Continuing..!!", LogPrefix, macroName, outcome))
        end

        LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, macroName, outcome or "Unknown"))

        return ResumeRunCollection(macroName)
    end

    return true
end

----------------
--    Main    --
----------------

function RunWeeklyChainer()
    if not PrepareChainer() then
        return false
    end

    local success = true
    local macros  = MacrosToRun:GetEnumerator()
    while macros:MoveNext() do
        local macroName = tostring(macros.Current)
        if not RunWeeklyMacro(macroName) then
            success = false
        end

        Wait(MacroGapSeconds)
    end

    return RestoreRunCollection() and success
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("%s script completed successfully..!!", ScriptName), LogPrefix)
    LogInfo(string.format("%s %s script completed successfully..!!", LogPrefix, ScriptName))
end

--=========================== EXECUTION ==========================--

Finish(RunWeeklyChainer())

--============================== END =============================--
