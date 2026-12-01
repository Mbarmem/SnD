--[=====[
[[SND Metadata]]
author: Mo
version: 1.0.0
description: Pilgrim's Traverse - Floors 1 to 70 through DeDo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  SaveSlot:
    description: DeDo save slot used for the run. It is reset once before floor 1.
    default: 1
    min: 1
    max: 2
  TimeoutMinutes:
    description: Maximum minutes for the whole run before DeDo is stopped.
    default: 360
    min: 90
    max: 720
  EnableCollection:
    description: Collection holding DeDo and BossMod, enabled for the run.
    default: "DeepDungeon"
  DisableCollection:
    description: Collection holding BossModReborn, disabled for the run. Leave empty to skip.
    default: "Weeklies"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

SaveSlot          = Config.Get("SaveSlot")
TimeoutMinutes    = Config.Get("TimeoutMinutes")
EnableCollection  = Config.Get("EnableCollection")
DisableCollection = Config.Get("DisableCollection")
LogPrefix         = "[PilgrimsTraverse]"

--=========================== CONSTANTS ==========================--

---------------
--    Run    --
---------------

Dungeon         = 4 -- DeepDungeonId.PilgrimsTraverse
StartFloor      = 1
LeaveAfterFloor = 70
StartFresh      = true
FreshOnce       = true
StartOver       = false
LoadTimeout     = 90
PollSeconds     = 5

---------------
--    IPC    --
---------------

DeDoGates = {
    ConfigureRun     = { "int", "int", "int", "int", "bool", "bool", "bool", "bool" },
    StartRun         = { "bool" },
    StopRun          = { "bool" },
    IsRunning        = { "bool" },
    LastStopReason   = { "string" },
    LastRunCompleted = { "bool" },
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Helpers    --
-------------------

function DeDo(gate, ...)
    return CallIpc("DeDo." .. gate, DeDoGates[gate], ...)
end

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if DisableCollection and DisableCollection ~= "" then
        Execute(string.format("/xldisablecollection %s", DisableCollection))

        if not WaitForPlugin("BossModReborn", false, LoadTimeout) then
            LogInfo(string.format("%s BossModReborn is still loaded after disabling %s..!!", LogPrefix, DisableCollection))
            return false
        end
    end

    Execute(string.format("/xlenablecollection %s", EnableCollection))

    if not WaitForIpc("DeDo.IsRunning", DeDoGates.IsRunning, LoadTimeout) then
        LogInfo(string.format("%s DeDo IPC not found, is %s using the IPC build..!!", LogPrefix, EnableCollection))
        return false
    end

    if not WaitForPlugin("BossMod", true, LoadTimeout) then
        LogInfo(string.format("%s BossMod did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    return true
end

function RestoreCollections()
    Execute(string.format("/xldisablecollection %s", EnableCollection))
    WaitForPlugin("BossMod", false, LoadTimeout)

    if DisableCollection and DisableCollection ~= "" then
        Execute(string.format("/xlenablecollection %s", DisableCollection))
    end
end

----------------
--    Main    --
----------------

function RunDeDo()
    if DeDo("ConfigureRun", Dungeon, SaveSlot, StartFloor, LeaveAfterFloor, StartFresh, FreshOnce, StartOver) ~= true then
        LogInfo(string.format("%s DeDo rejected the run settings..!!", LogPrefix))
        return false
    end

    if DeDo("StartRun") ~= true then
        LogInfo(string.format("%s DeDo did not start: %s..!!", LogPrefix, tostring(DeDo("LastStopReason"))))
        return false
    end

    local elapsed = 0
    while DeDo("IsRunning") == true do
        if elapsed >= TimeoutMinutes * 60 then
            LogInfo(string.format("%s Timed out after %d minutes..!!", LogPrefix, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
        elapsed = elapsed + PollSeconds
    end

    if DeDo("LastRunCompleted") ~= true then
        LogInfo(string.format("%s DeDo stopped: %s..!!", LogPrefix, tostring(DeDo("LastStopReason"))))
        return false
    end

    return true
end

function Finish(success)
    if DeDo("IsRunning") == true then
        DeDo("StopRun")
    end

    RestoreCollections()

    if not success then
        LogInfo(string.format("%s Pilgrim's Traverse script failed..!!", LogPrefix))
        return
    end

    Echo("Pilgrim's Traverse script completed successfully..!!", LogPrefix)
    LogInfo(string.format("%s Pilgrim's Traverse script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Starting Pilgrim's Traverse floors %d-%d.", LogPrefix, StartFloor, LeaveAfterFloor))

if not EnableRunCollection() then
    Finish(false)
    return
end

WaitForPlayer()
Finish(RunDeDo())

--============================== END =============================--
