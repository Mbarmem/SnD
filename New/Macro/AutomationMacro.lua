--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Automation Macro - Toggle the Automation collection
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

LogPrefix = "[AutomationMacro]"

----------------------------
--    State Management    --
----------------------------

Switching         = false
PendingCollection = nil

--============================ CONSTANT ==========================--

---------------
--    Run    --
---------------

Collection = "Automation"

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function CanToggleAutomationCollection()
    if type(ToggleCollection) ~= "function" or type(EndCollection) ~= "function" then
        Echo(string.format("Refresh MoLib in SND. Collection helpers are unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh MoLib in SND. Collection helpers are unavailable..!!", LogPrefix))
        return false
    end

    if RunCollection then
        Echo(string.format("Another collection run or restoration is pending..!!"), LogPrefix)
        LogInfo(string.format("%s Another collection run or restoration is pending..!!", LogPrefix))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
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

----------------
--    Main    --
----------------

function RunAutomationMacro()
    if not CanToggleAutomationCollection() then
        return false
    end

    Switching = true

    local status = ToggleCollection(Collection)
    if (status ~= "Enabled" and status ~= "Disabled") or RunCollection then
        PendingCollection = RunCollection
        Switching         = type(PendingCollection) == "table" and PendingCollection.name == Collection
        Echo(string.format("Could not toggle the %s collection..!!", Collection), LogPrefix)
        LogInfo(string.format("%s Could not toggle the %s collection..!!", LogPrefix, Collection))
        return false
    end

    Switching = false

    Echo(string.format("%s collection status -> %s..!!", Collection, status), LogPrefix)
    LogInfo(string.format("%s %s collection status -> %s..!!", LogPrefix, Collection, status))
    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("AutomationMacro script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s AutomationMacro script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunAutomationMacro())

--============================== END =============================--
