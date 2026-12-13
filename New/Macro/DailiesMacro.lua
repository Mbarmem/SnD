--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Dailies Macro - Toggle Dailies and start the chainer on enable with 12 allowances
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

LogPrefix = "[DailiesMacro]"

----------------------------
--    State Management    --
----------------------------

OpenedTimers = false
CheckFailed  = false
Switching    = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

ReadTimeout  = 10
CloseTimeout = 5
PollDelay    = 0.2
LaunchDelay  = 5

---------------
--    Run    --
---------------

FullAllowances = 12

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function CloseTimers()
    if OpenedTimers and IsAddonReady("ContentsInfo") then
        OpenedTimers = false
        Execute("/callback ContentsInfo true -1")
    end
end

function OnCleanup()
    CloseTimers()

    if Switching then
        EndCollection()
    end
end

----------------------
--    Allowances    --
----------------------

function ReadAllowances()
    local timers = Addons.GetAddon("ContentsInfo")
    if not timers or not timers.Exists then
        OpenedTimers = true
        Execute("/timers")
    end

    local deadline = os.time() + ReadTimeout
    if not WaitForAddon("ContentsInfo", ReadTimeout) then
        return nil
    end

    repeat
        local text  = tostring(GetNodeText("ContentsInfo", 1, 4, 41009, 6, 8) or "")
        local count = tonumber(text:match("^[^%d%-]*(%d+)%s*$"))
        if count and count <= FullAllowances then
            return count
        end

        Wait(PollDelay)
    until os.time() >= deadline

    return nil
end

function ShouldRunDailies()
    local count = ReadAllowances()

    if OpenedTimers then
        CloseTimers()

        local deadline = os.time() + CloseTimeout
        while IsAddonReady("ContentsInfo") and os.time() < deadline do
            Wait(PollDelay)
        end

        if IsAddonReady("ContentsInfo") then
            CheckFailed = true
            Echo(string.format("Dailies enabled but the Timers window did not close..!!"), LogPrefix)
            LogInfo(string.format("%s Dailies enabled but the Timers window did not close..!!", LogPrefix))
            return false
        end

        OpenedTimers = false
    end

    if count == nil then
        CheckFailed = true
        Echo(string.format("Dailies enabled but could not read the allowances..!!"), LogPrefix)
        LogInfo(string.format("%s Dailies enabled but could not read the allowances..!!", LogPrefix))
        return false
    end

    if count ~= FullAllowances then
        LogInfo(string.format("%s Skipping the chainer with %d allowances remaining..!!", LogPrefix, count))
        return false
    end

    Wait(LaunchDelay)
    return true
end

----------------
--    Main    --
----------------

function RunDailiesMacro()
    Switching = true

    local status = ToggleCollection("Dailies", {
        runAfterEnable = "MacroChainer(Dailies)",
        waitFor        = { "Questionable", "RotationSolver" },
        shouldRun      = ShouldRunDailies
    })

    Switching = false

    if status == "Failed" then
        Echo(string.format("Could not toggle the Dailies collection..!!"), LogPrefix)
        LogInfo(string.format("%s Could not toggle the Dailies collection..!!", LogPrefix))
        return false
    end

    if CheckFailed then
        return false
    end

    Echo(string.format("Dailies collection status -> %s..!!", status), LogPrefix)
    LogInfo(string.format("%s Dailies collection status -> %s..!!", LogPrefix, status))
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
