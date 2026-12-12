--[=====[
[[SND Metadata]]
author: Mo
version: 3.1.1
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

MacrosToRun  = Config.Get("MacrosToRun")
StartTimeout = Config.Get("StartTimeout")
RunTimeout   = Config.Get("RunTimeout")
Collection   = "Weeklies"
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

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local success, reason = StartCollection(Collection)
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
    end

    return success
end

function ResumeRunCollection(macroName)
    local success = ResumeCollection()
    if not success then
        Echo(string.format("Could not resume %s after -> %s", Collection, macroName), LogPrefix)
        LogInfo(string.format("%s Could not resume %s after -> %s", LogPrefix, Collection, macroName))
    end

    return success
end

function RestoreRunCollection()
    local success = EndCollection()
    if not success then
        Echo("Could not restore the previous collections..!!", LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end

    return success
end

-- SND runs this when the chainer finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro = nil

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

function GetChainerName()
    local scheduler = GetMacroScheduler()
    if not scheduler then
        LogInfo(string.format("%s SND macro scheduler unavailable, cannot track macros. Aborting..!!", LogPrefix))
        return
    end

    -- SND returns the same list instance through Config.Get and the owning macro's metadata.
    local macros = scheduler:GetMacros():GetEnumerator()
    while macros:MoveNext() do
        local macro = macros.Current
        local name  = tostring(macro.Name)

        -- SND's native helper can appear before its parent with the same settings.
        if name ~= "Temporary Macro" and not tostring(macro.Id):find("_native_", 1, true) then
            local configs = macro.Metadata and macro.Metadata.Configs
            if configs and configs:ContainsKey("MacrosToRun") then
                local setting = configs["MacrosToRun"]
                if setting and MacrosToRun:Equals(setting.Value) then
                    LogDebug(string.format("%s Detected chainer name -> %s", LogPrefix, name))
                    return name
                end
            end
        end
    end

    LogDebug(string.format("%s Could not detect chainer name, using MacroChainer(Weeklies)", LogPrefix))
    return "MacroChainer(Weeklies)"
end

----------------
--    Main    --
----------------

-- RunMacroAndWait starts a new run. This one belongs to someone else.
function WaitForExistingMacro(macroName)
    LogInfo(string.format("%s Waiting for macro already running -> %s", LogPrefix, macroName))

    local startTime  = os.time()
    local runTimeout = MacroOptions.runTimeout

    while IsMacroRunning(macroName) do
        if runTimeout and (os.time() - startTime) >= runTimeout then
            LogInfo(string.format("%s Timed out waiting, leaving macro running -> %s", LogPrefix, macroName))
            return
        end

        Wait(MacroOptions.pollInterval)
    end

    LogInfo(string.format("%s Macro stopped running -> %s", LogPrefix, macroName))
end

function RunWeeklyMacro(macroName)
    -- Empty names and "all" can turn a targeted stop into a global stop.
    if macroName:match("^%s*$") or macroName:lower():match("^%s*all%s*$") then
        LogInfo(string.format("%s Skipping empty or reserved macro name..!!", LogPrefix))
    elseif macroName == ChainerName then
        LogInfo(string.format("%s Skipping the weekly chainer itself..!!", LogPrefix))
    elseif NamesChecked and not KnownMacros[macroName] then
        LogInfo(string.format("%s Macro not found in SND, check the spelling -> %s", LogPrefix, macroName))
    elseif IsMacroRunning(macroName) then
        WaitForExistingMacro(macroName)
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

        return ResumeRunCollection(macroName)
    end

    return true
end

--=========================== EXECUTION ==========================--

if not MacrosToRun or MacrosToRun.Count == 0 then
    LogInfo(string.format("%s No macros configured, add them in the script settings..!!", LogPrefix))
    return
end

ChainerName = GetChainerName()
if not ChainerName then
    return
end

KnownMacros  = GetKnownMacroNames()
NamesChecked = next(KnownMacros) ~= nil

if not EnableRunCollection() then
    return
end

Macros = MacrosToRun:GetEnumerator()

while Macros:MoveNext() do
    local macroName = tostring(Macros.Current)

    if not RunWeeklyMacro(macroName) then
        return
    end

    Wait(1)
end

if not RestoreRunCollection() then
    return
end

Echo("Macro Chainer (Weeklies) script finished..!!", LogPrefix)
LogInfo(string.format("%s Macro Chainer (Weeklies) script finished..!!", LogPrefix))

--============================== END =============================--
