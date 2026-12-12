--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.3
description: Dungeon Farm for Levelling - A barebones script
plugin_dependencies:
- AutoDuty
- Automaton
- BossModReborn
- Lifestream
- RotationSolver
- SkipCutscene
- TextAdvance
- vnavmesh
- YesAlready
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  StopAtLevel:
    description: Automatically stops leveling once all selected jobs reach the specified level.
    default: 60
    min: 1
    max: 100
  MaxRunsPerTier:
    description: Runs per job each cycle. Stops if a job exceeds three times this many runs without a level gain.
    default: 10
    min: 1
    max: 100
  UseFood:
    description: Enable eating food for extra experience gain.
    default: false
  Food:
    description: The food item to consume for extra experience gain.
    default: "Apple Juice <hq>"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

StopAtLevel    = Config.Get("StopAtLevel")
MaxRunsPerTier = Config.Get("MaxRunsPerTier")
UseFood        = Config.Get("UseFood")
Food           = Config.Get("Food")
LogPrefix      = "[LevelFarmer]"

----------------------------
--    State Management    --
----------------------------

Started           = false
RotationStarted   = false
RestoreYesAlready = false
FoodItemId        = nil
FoodHq            = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout        = 90
EntryTimeout       = 300
DutyTimeout        = 90 * 60
PollSeconds        = 1
ActionDelay        = 1
PromptTimeout      = 1
PromptDelay        = 0.5
JobTimeout         = 10
GearsetDelay       = 1.5
FoodRefreshSeconds = 1500

----------------
--    Jobs    --
----------------

Jobs = {
    { name = "Paladin"      },
    { name = "Warrior"      },
    { name = "Dark Knight"  },
    { name = "Gunbreaker"   },
    { name = "White Mage"   },
    { name = "Scholar"      },
    { name = "Astrologian"  },
    { name = "Sage"         },
    { name = "Monk"         },
    { name = "Dragoon"      },
    { name = "Ninja"        },
    { name = "Samurai"      },
    { name = "Reaper"       },
    { name = "Viper"        },
    { name = "Bard"         },
    { name = "Machinist"    },
    { name = "Dancer"       },
    { name = "Black Mage"   },
    { name = "Summoner"     },
    { name = "Red Mage"     },
    { name = "Pictomancer"  }
}

--------------------
--    Dungeons    --
--------------------

Dungeons = {
    {
        Name         = "Haukke Manor",
        dutyId       = 1040,
        dutyMode     = "Support",
        dutyLevel    = 28
    },
    {
        Name         = "Brayflox's Longstop",
        dutyId       = 1041,
        dutyMode     = "Support",
        dutyLevel    = 32
    },
    {
        Name         = "The Sunken Temple of Qarn",
        dutyId       = 1267,
        dutyMode     = "Support",
        dutyLevel    = 35
    },
    {
        Name         = "Cutter's Cry",
        dutyId       = 1303,
        dutyMode     = "Support",
        dutyLevel    = 38
    },
    {
        Name         = "The Stone Vigil",
        dutyId       = 1042,
        dutyMode     = "Support",
        dutyLevel    = 41
    },
    {
        Name         = "The Porta Decumana",
        dutyId       = 1048,
        dutyMode     = "Support",
        dutyLevel    = 50
    },
    {
        Name         = "Castrum Abania",
        dutyId       = 1145,
        dutyMode     = "Support",
        dutyLevel    = 69
    },
    {
        Name         = "Holminster Switch",
        dutyId       = 837,
        dutyMode     = "Trust",
        dutyLevel    = 71
    },
    {
        Name         = "The Qitana Ravel",
        dutyId       = 823,
        dutyMode     = "Trust",
        dutyLevel    = 75
    },
    {
        Name         = "Malikah's Well",
        dutyId       = 836,
        dutyMode     = "Trust",
        dutyLevel    = 77
    },
    {
        Name         = "Mt. Gulg",
        dutyId       = 822,
        dutyMode     = "Trust",
        dutyLevel    = 79
    },
    {
        Name         = "The Tower of Zot",
        dutyId       = 952,
        dutyMode     = "Trust",
        dutyLevel    = 81
    },
    {
        Name         = "The Tower of Babil",
        dutyId       = 969,
        dutyMode     = "Trust",
        dutyLevel    = 83
    },
    {
        Name         = "Vanaspati",
        dutyId       = 970,
        dutyMode     = "Trust",
        dutyLevel    = 85
    },
    {
        Name         = "Ktisis Hyperboreia",
        dutyId       = 974,
        dutyMode     = "Trust",
        dutyLevel    = 87
    },
    {
        Name         = "The Aitiascope",
        dutyId       = 978,
        dutyMode     = "Trust",
        dutyLevel    = 89
    },
    {
        Name         = "Ihuykatumu",
        dutyId       = 1167,
        dutyMode     = "Trust",
        dutyLevel    = 91
    },
    {
        Name         = "Worqor Zormor",
        dutyId       = 1193,
        dutyMode     = "Trust",
        dutyLevel    = 93
    },
    {
        Name         = "The Skydeep Cenote",
        dutyId       = 1194,
        dutyMode     = "Trust",
        dutyLevel    = 95
    },
    {
        Name         = "Vanguard",
        dutyId       = 1198,
        dutyMode     = "Trust",
        dutyLevel    = 97
    },
    {
        Name         = "Origenics",
        dutyId       = 1208,
        dutyMode     = "Trust",
        dutyLevel    = 99
    }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopDungeon()
    if Started then
        Started = false
        if AutoDutyIsRunning() then
            AutoDutyStop()
        end
    end

    if RotationStarted then
        RotationStarted = false
        Execute("/rotation off")
    end
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopDungeon()

    if RestoreYesAlready then
        RestoreYesAlready = false
        SetYesAlready(false)
    end
end

-------------------
--    Prepare    --
-------------------

function PrepareLevelFarmer()
    if not FindJobGearset or not EquipGearset or not IsGearsetActive or not SaveGearset then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() then
        Echo(string.format("Player unavailable or a duty is already active..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable or a duty is already active..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Food    --
----------------

function PrepareFood()
    if not UseFood or not Food or Food:match("^%s*$") then
        return
    end

    local name = Food:lower():match("^%s*(.-)%s*$")
    FoodHq = name:match("<hq>$") ~= nil
    name = name:gsub("%s*<hq>$", "")

    local items = Excel.GetSheet("Item")
    if items then
        for id = 1, items.Count - 1 do
            local item = items:GetRow(id)
            if item and tostring(item.Name):lower() == name then
                FoodItemId = item.RowId
                return
            end
        end
    end

    LogInfo(string.format("%s Could not find %s. Skipping food..!!", LogPrefix, Food))
end

function FoodCheck()
    if not FoodItemId or (HasStatusId(48) and GetStatusTimeRemaining(48) >= FoodRefreshSeconds) then
        return
    end

    local count = FoodHq and Inventory.GetHqItemCount(FoodItemId) or Inventory.GetItemCount(FoodItemId)
    if count > 0 then
        LogInfo(string.format("%s Using %s..!!", LogPrefix, Food))
        Execute(string.format("/item %s", Food))
        Wait(ActionDelay)
    end
end

--------------------
--    Gearsets    --
--------------------

function ConfirmGearPrompt()
    if WaitForAddon("SelectYesno", PromptTimeout) then
        Execute("/callback SelectYesno true 0")
        Wait(PromptDelay)
    end
end

function CanPrepareJob()
    return not IsBoundByDuty() and not IsBetweenAreas() and not IsInDutyQueue() and not AutoDutyIsRunning()
end

function UpdateJobGear(job)
    if not CanPrepareJob() then
        return false
    end

    local gearset = FindJobGearset(job.name)
    if not gearset or not EquipGearset(gearset, JobTimeout, ConfirmGearPrompt) then
        return false
    end

    Wait(GearsetDelay)

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() or not IsGearsetActive(gearset) then
        return false
    end

    Execute("/equiprecommended")
    ConfirmGearPrompt()

    if not CanPrepareJob() or not SaveGearset(gearset) then
        return false
    end

    ConfirmGearPrompt()
    Wait(ActionDelay)
    if not IsGearsetActive(gearset) then
        return false
    end

    return gearset
end

-------------------------
--    Job Selection    --
-------------------------

function ScanLevels()
    local levels  = {}
    local minimum = StopAtLevel
    local skipped = {}

    for _, job in ipairs(Jobs) do
        local _, level = FindJobGearset(job.name)
        if not level or level < Dungeons[1].dutyLevel then
            table.insert(skipped, job.name)
        else
            levels[job.name] = level
            minimum = math.min(minimum, level)
        end
    end

    return levels, minimum, skipped
end

function GetDungeon(level)
    local dungeon
    for _, entry in ipairs(Dungeons) do
        if entry.dutyLevel > level then
            return dungeon, math.min(entry.dutyLevel, StopAtLevel)
        end
        dungeon = entry
    end

    return dungeon, StopAtLevel
end

----------------
--    Duty    --
----------------

function WaitForDutyState(inDuty, timeout, zoneId)
    local deadline = os.time() + timeout
    repeat
        if inDuty and IsBoundByDuty() and not IsBetweenAreas() and IsInZone(zoneId) then
            return true
        elseif not inDuty and not IsBoundByDuty() and not AutoDutyIsRunning() and not IsBetweenAreas() then
            return true
        end
        Wait(PollSeconds)
    until os.time() >= deadline

    return false
end

function RunDungeon(dungeon, job)
    local gearset = UpdateJobGear(job)
    if not gearset then
        Echo(string.format("Could not confirm %s gearset..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm %s gearset..!!", LogPrefix, job.name))
        return false
    end

    Repair(20)
    FoodCheck()

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() or not IsGearsetActive(gearset) then
        Echo(string.format("Could not confirm readiness for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm readiness for %s..!!", LogPrefix, job.name))
        return false
    end

    LogInfo(string.format("%s Starting %s on %s..!!", LogPrefix, dungeon.Name, job.name))
    AutoDutySetConfig("Meta.DutyModeEnum", dungeon.dutyMode)
    Started = true
    AutoDutyRun(dungeon.dutyId, 1, true)

    if not WaitForDutyState(true, EntryTimeout, dungeon.dutyId) then
        Echo(string.format("Timed out entering %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Timed out entering %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    RotationStarted = true
    Execute("/rotation auto")

    if not WaitForDutyState(false, DutyTimeout) then
        Echo(string.format("Timed out leaving %s..!!", dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Timed out leaving %s..!!", LogPrefix, dungeon.Name))
        return false
    end

    StopDungeon()
    if not WaitForPlayer(LoadTimeout) or not IsGearsetActive(gearset) then
        Echo(string.format("Could not confirm %s after %s..!!", job.name, dungeon.Name), LogPrefix)
        LogInfo(string.format("%s Could not confirm %s after %s..!!", LogPrefix, job.name, dungeon.Name))
        return false
    end

    return true
end

--------------------
--    Progress    --
--------------------

function TrackJobProgress(progress, jobName, level, current)
    local record = progress[jobName]
    if not record or level > record.level then
        record = { level = level, runs = 0 }
        progress[jobName] = record
    end

    if current > record.level then
        record.level = current
        record.runs  = 0
    else
        record.runs = record.runs + 1
    end

    return record.runs
end

----------------
--    Main    --
----------------

function RunLevelFarmer()
    if not PrepareLevelFarmer() then
        return false
    end

    local progress = {}
    local runLimit = 3 * MaxRunsPerTier

    while true do
        local levels, minimum, skipped = ScanLevels()
        if minimum >= StopAtLevel then
            if not next(levels) then
                Echo(string.format("No runnable jobs. Check the gearsets and minimum dungeon level..!!"), LogPrefix)
                LogInfo(string.format("%s No runnable jobs. Check the gearsets and minimum dungeon level..!!", LogPrefix))
                return false
            end

            return true, skipped
        end

        if not next(progress) then
            PrepareFood()
        end

        if not IsYesAlreadyRunning() then
            RestoreYesAlready = true
            SetYesAlready(true)
            Wait(ActionDelay)
        end

        local _, target = GetDungeon(minimum)
        for _, job in ipairs(Jobs) do
            local level = levels[job.name]
            local runs  = 0
            while level and level < target and runs < MaxRunsPerTier do
                local dungeon = GetDungeon(level)
                if not RunDungeon(dungeon, job) then
                    return false
                end

                runs = runs + 1
                local current = tonumber(Player.Job.Level)
                if not current then
                    Echo(string.format("Could not read the level for %s..!!", job.name), LogPrefix)
                    LogInfo(string.format("%s Could not read the level for %s..!!", LogPrefix, job.name))
                    return false
                end

                LogInfo(string.format("%s %s run %d/%d completed at level %d..!!", LogPrefix, job.name, runs, MaxRunsPerTier, current))
                local stalledRuns = TrackJobProgress(progress, job.name, level, current)
                if stalledRuns > runLimit then
                    Echo(string.format("%s completed %d runs without gaining a level. Check the duty results..!!", job.name, stalledRuns), LogPrefix)
                    LogInfo(string.format("%s %s completed %d runs without gaining a level. Check the duty results..!!", LogPrefix, job.name, stalledRuns))
                    return false
                end

                level = current
            end
        end
    end
end

function Finish(success, skipped)
    if not success then
        return
    end

    local suffix = ""
    if #skipped > 0 then
        suffix = string.format(" Skipped jobs -> %s..!!", table.concat(skipped, ", "))
    end

    Echo(string.format("Level Farmer script completed successfully..!!%s", suffix), LogPrefix)
    LogInfo(string.format("%s Level Farmer script completed successfully..!!%s", LogPrefix, suffix))
end

--=========================== EXECUTION ==========================--

Finish(RunLevelFarmer())

--============================== END =============================--
