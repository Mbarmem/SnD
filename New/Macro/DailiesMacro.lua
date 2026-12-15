--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.1
description: Dailies Macro - Toggle Dailies and start the chainer on enable with 12 allowances
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  RunTimeout:
    description: Whole seconds allowed for the daily chainer after it starts. Set to 0 for no run limit.
    default: 0
    min: 0

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

RunTimeout = Config.Get("RunTimeout")
LogPrefix  = "[DailiesMacro]"

----------------------------
--    State Management    --
----------------------------

CurrentMacro      = nil
OpenedTimers      = false
TimersCloseFailed = false
Switching         = false
PendingCollection = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

ReadTimeout  = 10
CloseTimeout = 5
CloseDelay   = 1
PollDelay    = 0.2
LaunchDelay  = 5

---------------
--    Run    --
---------------

Collection     = "Dailies"
FullAllowances = 12
ChainerName    = "MacroChainer(Dailies)"

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function ToggleDailiesCollection()
    if RunCollection then
        Echo(string.format("Another collection run or restoration is pending..!!"), LogPrefix)
        LogInfo(string.format("%s Another collection run or restoration is pending..!!", LogPrefix))
        return false
    end

    Switching = true

    local status = ToggleCollection(Collection, { waitFor = { "Questionable", "RotationSolver" } })
    if (status ~= "Enabled" and status ~= "Disabled") or RunCollection then
        PendingCollection = RunCollection
        Switching         = type(PendingCollection) == "table" and PendingCollection.name == Collection
        Echo(string.format("Could not toggle the %s collection..!!", Collection), LogPrefix)
        LogInfo(string.format("%s Could not toggle the %s collection..!!", LogPrefix, Collection))
        return false
    end

    Switching = false
    return true, status
end

-------------------
--    Cleanup    --
-------------------

function CloseTimers()
    if not OpenedTimers then
        return true
    end

    local retryAt = 0
    local closed  = WaitUntil(function()
        local timers = Addons.GetAddon("ContentsInfo")
        if not timers or not timers.Exists then
            return true
        end

        if os.time() >= retryAt and IsAddonReady("ContentsInfo") then
            retryAt = os.time() + CloseDelay
            Execute("/callback ContentsInfo true -1")
        end

        return false
    end, CloseTimeout, PollDelay)
    if not closed then
        if not TimersCloseFailed then
            TimersCloseFailed = true
            Echo(string.format("Dailies enabled but the Timers window did not close..!!"), LogPrefix)
            LogInfo(string.format("%s Dailies enabled but the Timers window did not close..!!", LogPrefix))
        end

        return false
    end

    OpenedTimers      = false
    TimersCloseFailed = false
    return true
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    local macroName = CurrentMacro
    CurrentMacro    = nil

    if macroName then
        local outcome = "Unknown"
        if IsMacroRunning(macroName) then
            StopRunningMacros(macroName)
            outcome = "StopRequested"
        end

        LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, macroName, outcome))
    end

    CloseTimers()

    if not Switching or type(RunCollection) ~= "table" or RunCollection.name ~= Collection then
        return
    end

    if PendingCollection and PendingCollection ~= RunCollection then
        return
    end

    PendingCollection = RunCollection
    Switching         = not EndCollection()
    if Switching then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
        return
    end

    PendingCollection = nil
end

-------------------
--    Prepare    --
-------------------

function CheckDailyChainer()
    local state = GetMacroRunState(ChainerName)
    if not state or state == "Unavailable" then
        Echo(string.format("Could not check the daily chainer in SND..!!"), LogPrefix)
        LogInfo(string.format("%s Could not check the daily chainer in SND..!!", LogPrefix))
        return false
    end

    if IsActiveMacroState(state) then
        Echo(string.format("%s is already active. Leaving it running..!!", ChainerName), LogPrefix)
        LogInfo(string.format("%s %s is already active. Leaving it running..!!", LogPrefix, ChainerName))
        return false
    end

    return true
end

function PrepareDailiesMacro()
    local helpers = {
        "ToggleCollection", "EndCollection", "IsCollectionEnabled", "ReadAllowances", "IsAddonReady", "WaitUntil",
        "GetKnownMacroNames", "GetMacroRunState", "IsActiveMacroState", "RunMacroAndWait",
        "IsMacroRunning", "StopRunningMacros"
    }

    for _, name in ipairs(helpers) do
        if type(_ENV[name]) ~= "function" then
            Echo(string.format("Refresh MoLib in SND. Missing helper -> %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Refresh MoLib in SND. Missing helper -> %s..!!", LogPrefix, name))
            return false
        end
    end

    if type(RunTimeout) ~= "number" or RunTimeout < 0 or RunTimeout % 1 ~= 0 then
        Echo(string.format("Set RunTimeout to a nonnegative whole number of seconds..!!"), LogPrefix)
        LogInfo(string.format("%s Set RunTimeout to a nonnegative whole number of seconds..!!", LogPrefix))
        return false
    end

    return CheckDailyChainer()
end

----------------------
--    Allowances    --
----------------------

function ReadDailyCount()
    local timers = Addons.GetAddon("ContentsInfo")
    if not timers or not timers.Exists then
        OpenedTimers = true
        Execute("/timers")
    end

    local count = ReadAllowances(FullAllowances, PollDelay, ReadTimeout)
    if not CloseTimers() then
        return false
    end

    if type(count) ~= "number" or count < 0 or count > FullAllowances or count % 1 ~= 0 then
        Echo(string.format("Dailies enabled but could not read the allowances..!!"), LogPrefix)
        LogInfo(string.format("%s Dailies enabled but could not read the allowances..!!", LogPrefix))
        return false
    end

    return true, count
end

-------------------
--    Chainer    --
-------------------

function RunDailyChainer()
    local known = GetKnownMacroNames()
    if known and next(known) and not known[ChainerName] then
        Echo(string.format("Macro not found in SND -> %s..!!", ChainerName), LogPrefix)
        LogInfo(string.format("%s Macro not found in SND -> %s..!!", LogPrefix, ChainerName))
        return false
    end

    Wait(LaunchDelay)

    if RunCollection or IsCollectionEnabled(Collection) ~= true then
        Echo(string.format("Could not confirm Dailies is still enabled..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm Dailies is still enabled..!!", LogPrefix))
        return false
    end

    if not CheckDailyChainer() then
        return false
    end

    CurrentMacro = ChainerName

    local success, outcome = RunMacroAndWait(ChainerName, { runTimeout = RunTimeout > 0 and RunTimeout or nil })
    CurrentMacro           = nil

    LogInfo(string.format("%s Macro outcome -> %s (%s)..!!", LogPrefix, ChainerName, outcome or "Unknown"))
    if not success or outcome ~= "Completed" then
        Echo(string.format("%s did not complete (%s)..!!", ChainerName, outcome or "Unknown"), LogPrefix)
        LogInfo(string.format("%s %s did not complete (%s)..!!", LogPrefix, ChainerName, outcome or "Unknown"))
        return false
    end

    return true
end

----------------
--    Main    --
----------------

function RunDailiesMacro()
    if not PrepareDailiesMacro() then
        return false
    end

    local toggled, status = ToggleDailiesCollection()
    if not toggled then
        return false
    end

    if status == "Enabled" then
        local counted, count = ReadDailyCount()
        if not counted then
            return false
        end

        if count ~= FullAllowances then
            LogInfo(string.format("%s Skipping the chainer with %d allowances remaining..!!", LogPrefix, count))
        elseif not RunDailyChainer() then
            return false
        end
    end

    Echo(string.format("%s collection status -> %s..!!", Collection, status), LogPrefix)
    LogInfo(string.format("%s %s collection status -> %s..!!", LogPrefix, Collection, status))
    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("DailiesMacro script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s DailiesMacro script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunDailiesMacro())

--============================== END =============================--
