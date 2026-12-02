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

Dungeon     = "PilgrimsTraverse"
StartFloor  = 1
LastFloor   = 70
ResetSave   = "AtStart"
RunMode     = "Once"
LoadTimeout = 90
PollSeconds = 5

--=========================== FUNCTIONS ==========================--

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

    if not WaitForDeDo(LoadTimeout) then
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

function ConfigureDeDo()
    local settings = {
        { "Dungeon",                 Dungeon    },
        { Dungeon .. ".Save",        SaveSlot   },
        { Dungeon .. ".StartFloor",  StartFloor },
        { Dungeon .. ".LastFloor",   LastFloor  },
        { Dungeon .. ".ResetSave",   ResetSave  },
        { Dungeon .. ".RunMode",     RunMode    },
    }

    for _, setting in ipairs(settings) do
        if not DeDoConfig(setting[1], setting[2]) then
            LogInfo(string.format("%s DeDo refused %s = %s..!!", LogPrefix, setting[1], tostring(setting[2])))
            return false
        end
    end

    return true
end

function RunDeDo()
    if not ConfigureDeDo() then
        return false
    end

    if not DeDoStart() then
        LogInfo(string.format("%s DeDo did not start: %s..!!", LogPrefix, DeDoStopReason()))
        return false
    end

    local elapsed = 0
    while DeDoIsRunning() do
        if elapsed >= TimeoutMinutes * 60 then
            LogInfo(string.format("%s Timed out after %d minutes..!!", LogPrefix, TimeoutMinutes))
            return false
        end

        Wait(PollSeconds)
        elapsed = elapsed + PollSeconds
    end

    if not DeDoCompleted() then
        LogInfo(string.format("%s DeDo stopped: %s..!!", LogPrefix, DeDoStopReason()))
        return false
    end

    return true
end

function Finish(success)
    if DeDoIsRunning() then
        DeDoStop()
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

LogInfo(string.format("%s Starting Pilgrim's Traverse floors %d-%d.", LogPrefix, StartFloor, LastFloor))

if not EnableRunCollection() then
    Finish(false)
    return
end

WaitForPlayer()
Finish(RunDeDo())

--============================== END =============================--
