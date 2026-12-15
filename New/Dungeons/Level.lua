--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.6
description: Dungeon Farm - Level jobs with AutoDuty and update their gearsets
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
    description: Stop when all jobs with a unique matching gearset at level 28 or higher reach this level.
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
    description: Food name with optional <hq> suffix. Leave blank to skip food.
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
ScriptName     = "Level"
LogPrefix      = "[Level]"

----------------------------
--    State Management    --
----------------------------

Started           = false
StartDeadline     = 0
PreviousSettings  = {}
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
PromptTimeout      = 2
StartGrace         = 2
PromptDelay        = 0.5
JobTimeout         = 10
GearsetDelay       = 1.5
FoodRefreshSeconds = 1500
CleanupTimeout     = 5
DutyPollDelay      = 0.25

---------------
--    Run    --
---------------

RepairThreshold = 20
FoodStatusId    = 48
StallMultiplier = 3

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
        name      = "Haukke Manor",
        dutyId    = 1040,
        dutyMode  = "Support",
        dutyLevel = 28
    },
    {
        name      = "Brayflox's Longstop",
        dutyId    = 1041,
        dutyMode  = "Support",
        dutyLevel = 32
    },
    {
        name      = "The Sunken Temple of Qarn",
        dutyId    = 1267,
        dutyMode  = "Support",
        dutyLevel = 35
    },
    {
        name      = "Cutter's Cry",
        dutyId    = 1303,
        dutyMode  = "Support",
        dutyLevel = 38
    },
    {
        name      = "The Stone Vigil",
        dutyId    = 1042,
        dutyMode  = "Support",
        dutyLevel = 41
    },
    {
        name      = "The Porta Decumana",
        dutyId    = 1048,
        dutyMode  = "Support",
        dutyLevel = 50
    },
    {
        name      = "Castrum Abania",
        dutyId    = 1145,
        dutyMode  = "Support",
        dutyLevel = 69
    },
    {
        name      = "Holminster Switch",
        dutyId    = 837,
        dutyMode  = "Trust",
        dutyLevel = 71
    },
    {
        name      = "The Qitana Ravel",
        dutyId    = 823,
        dutyMode  = "Trust",
        dutyLevel = 75
    },
    {
        name      = "Malikah's Well",
        dutyId    = 836,
        dutyMode  = "Trust",
        dutyLevel = 77
    },
    {
        name      = "Mt. Gulg",
        dutyId    = 822,
        dutyMode  = "Trust",
        dutyLevel = 79
    },
    {
        name      = "The Tower of Zot",
        dutyId    = 952,
        dutyMode  = "Trust",
        dutyLevel = 81
    },
    {
        name      = "The Tower of Babil",
        dutyId    = 969,
        dutyMode  = "Trust",
        dutyLevel = 83
    },
    {
        name      = "Vanaspati",
        dutyId    = 970,
        dutyMode  = "Trust",
        dutyLevel = 85
    },
    {
        name      = "Ktisis Hyperboreia",
        dutyId    = 974,
        dutyMode  = "Trust",
        dutyLevel = 87
    },
    {
        name      = "The Aitiascope",
        dutyId    = 978,
        dutyMode  = "Trust",
        dutyLevel = 89
    },
    {
        name      = "Ihuykatumu",
        dutyId    = 1167,
        dutyMode  = "Trust",
        dutyLevel = 91
    },
    {
        name      = "Worqor Zormor",
        dutyId    = 1193,
        dutyMode  = "Trust",
        dutyLevel = 93
    },
    {
        name      = "The Skydeep Cenote",
        dutyId    = 1194,
        dutyMode  = "Trust",
        dutyLevel = 95
    },
    {
        name      = "Vanguard",
        dutyId    = 1198,
        dutyMode  = "Trust",
        dutyLevel = 97
    },
    {
        name      = "Origenics",
        dutyId    = 1208,
        dutyMode  = "Trust",
        dutyLevel = 99
    }
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function DutyIdle()
    return not AutoDutyIsRunning() and not AutoDutyIsNavigating()
end

function DutyStopped()
    return DutyIdle() and AutoDutyIsStopped()
end

function StopDungeon()
    if Started then
        local remaining = StartDeadline - os.time()
        if not DutyStopped() or (remaining > 0 and WaitUntil(function() return not DutyStopped() end, remaining, DutyPollDelay)) then
            AutoDutyStop()
            if not WaitUntil(DutyStopped, CleanupTimeout, DutyPollDelay) then
                Echo(string.format("Could not stop AutoDuty..!!"), LogPrefix)
                LogInfo(string.format("%s Could not stop AutoDuty..!!", LogPrefix))
            end
        end

        Started = false
    end

    if RotationStarted then
        RotationStarted = not RotationSolverChangeMode("off")
    end
end

function OnCleanup()
    StopDungeon()

    if RotationStarted then
        Echo(string.format("Could not stop RotationSolver during cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Could not stop RotationSolver during cleanup..!!", LogPrefix))
    end

    if next(PreviousSettings) and not AutoDutyRestoreSettings(PreviousSettings) then
        Echo(string.format("Could not restore the previous AutoDuty settings..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous AutoDuty settings..!!", LogPrefix))
    end

    if RestoreYesAlready then
        SetYesAlready(false)
        RestoreYesAlready = not WaitUntil(function() return IsYesAlreadyRunning() == false end, CleanupTimeout, DutyPollDelay)
        if RestoreYesAlready then
            Echo(string.format("Could not restore YesAlready..!!"), LogPrefix)
            LogInfo(string.format("%s Could not restore YesAlready..!!", LogPrefix))
        end
    end
end

-------------------
--    Prepare    --
-------------------

function CanPrepareJob()
    return IsOutsideDuty() and DutyStopped() and RotationSolverIsActive() == false and not IsAddonReady("SelectYesno") and not IsAddonReady("ContentsFinderConfirm") and not IsAddonReady("Repair")
end

function PrepareLevelFarmer()
    local missingDuty = type(DFGetQueueState) ~= "function" or type(IsOutsideDuty) ~= "function" or type(DFIsDutyComplete) ~= "function" or type(AutoDutyIsStopped) ~= "function" or type(WaitUntil) ~= "function" or type(Repair) ~= "function"
    local missingGear = type(GetNodeText) ~= "function" or type(FindJobGearset) ~= "function" or type(EquipGearset) ~= "function" or type(IsGearsetActive) ~= "function" or type(SaveGearset) ~= "function"
    local missingMode = type(RotationSolverChangeMode) ~= "function" or type(RotationSolverIsActive) ~= "function" or type(IsYesAlreadyRunning) ~= "function" or type(SetYesAlready) ~= "function"
    local missingRun  = type(AutoDutyApplySetting) ~= "function" or type(AutoDutyRestoreSettings) ~= "function" or type(AutoDutyIsNavigating) ~= "function" or type(AutoDutyIsRunning) ~= "function" or type(AutoDutyRun) ~= "function" or type(AutoDutyStop) ~= "function"
    if missingDuty or missingGear or missingMode or missingRun then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(StopAtLevel) ~= "number" or StopAtLevel < 1 or StopAtLevel > 100 or StopAtLevel % 1 ~= 0 or type(MaxRunsPerTier) ~= "number" or MaxRunsPerTier < 1 or MaxRunsPerTier > 100 or MaxRunsPerTier % 1 ~= 0 then
        Echo(string.format("Set StopAtLevel and MaxRunsPerTier to whole numbers from 1 to 100..!!"), LogPrefix)
        LogInfo(string.format("%s Set StopAtLevel and MaxRunsPerTier to whole numbers from 1 to 100..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() then
        Echo(string.format("Check player readiness, duty queues, open prompts, AutoDuty and RotationSolver..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, duty queues, open prompts, AutoDuty and RotationSolver..!!", LogPrefix))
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

    Food   = Food:match("^%s*(.-)%s*$")

    FoodHq = Food:lower():match("<hq>$") ~= nil

    local name = Food:lower():gsub("%s*<hq>$", "")
    if name == "" then
        return
    end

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
    if not FoodItemId or (HasStatusId(FoodStatusId) and (GetStatusTimeRemaining(FoodStatusId) or FoodRefreshSeconds) >= FoodRefreshSeconds) then
        return
    end

    local count = FoodHq and (Inventory.GetHqItemCount(FoodItemId) or 0) or Inventory.GetItemCount(FoodItemId)
    if count and count > 0 then
        LogInfo(string.format("%s Using %s..!!", LogPrefix, Food))
        Execute(string.format("/item %s", Food))
        Wait(ActionDelay)
    end
end

--------------------
--    Gearsets    --
--------------------

function ConfirmGearPrompt()
    local deadline = os.time() + PromptTimeout
    if not WaitForAddon("SelectYesno", PromptTimeout) then
        return
    end

    repeat
        local text = GetNodeText("SelectYesno", 15) or ""
        if not text:find("%S") then
            text = GetNodeText("SelectYesno", 1, 2) or ""
        end

        if text:find("%S") then
            if not text:lower():gsub("%s+", " "):find("registered to this gear set", 1, true) then
                LogInfo(string.format("%s Unrecognized gear prompt %s..!!", LogPrefix, text))
            elseif IsOutsideDuty() and DutyStopped() and RotationSolverIsActive() == false then
                Execute("/callback SelectYesno true 0")
                Wait(PromptDelay)
            end

            return
        end

        Wait(PromptDelay)
    until os.time() >= deadline or not IsAddonReady("SelectYesno")
end

function UpdateJobGear(job, gearset)
    if not CanPrepareJob() or not EquipGearset(gearset, JobTimeout, ConfirmGearPrompt) then
        Echo(string.format("Could not equip the gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not equip the gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    Wait(GearsetDelay)

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() or not IsGearsetActive(gearset) then
        Echo(string.format("Could not confirm the active gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm the active gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    Execute("/equiprecommended")
    Wait(ActionDelay)

    if not CanPrepareJob() or not IsGearsetActive(gearset) or not SaveGearset(gearset) then
        Echo(string.format("Could not save the gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not save the gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    Wait(ActionDelay)

    if not CanPrepareJob() or not IsGearsetActive(gearset) then
        Echo(string.format("Could not verify the saved gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not verify the saved gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    return true
end

-------------------------
--    Job Selection    --
-------------------------

function ScanLevels()
    local levels  = {}
    local minimum = StopAtLevel
    local skipped = {}

    for _, job in ipairs(Jobs) do
        local gearset, level = FindJobGearset(job.name)
        if not gearset or not level or level < Dungeons[1].dutyLevel then
            table.insert(skipped, job.name)
        else
            levels[job.name] = level
            minimum          = math.min(minimum, level)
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

function WaitForDungeon(dungeon)
    local completed = false
    local deadline  = os.time() + DutyTimeout
    while os.time() < deadline do
        if not IsBetweenAreas() and IsBoundByDuty() then
            if not IsInZone(dungeon.dutyId) then
                break
            end

            if DFIsDutyComplete() then
                completed = true
            end
        elseif IsOutsideDuty() and DutyStopped() then
            Started = false
            if completed then
                return true
            end

            break
        end

        Wait(DutyPollDelay)
    end

    Echo(string.format("Could not confirm completion and exit from %s..!!", dungeon.name), LogPrefix)
    LogInfo(string.format("%s Could not confirm completion and exit from %s..!!", LogPrefix, dungeon.name))
    return false
end

function RunDungeon(dungeon, job, gearset)
    if not UpdateJobGear(job, gearset) then
        return false
    end

    if not Repair(RepairThreshold) then
        Echo(string.format("Could not confirm repairs for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm repairs for %s..!!", LogPrefix, job.name))
        return false
    end

    if CanPrepareJob() and IsGearsetActive(gearset) then
        FoodCheck()
    end

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() or not IsGearsetActive(gearset) or DFIsDutyComplete() == nil or not IsYesAlreadyRunning() then
        Echo(string.format("Could not confirm readiness for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm readiness for %s..!!", LogPrefix, job.name))
        return false
    end

    if not AutoDutyApplySetting(PreviousSettings, "Meta.DutyModeEnum", dungeon.dutyMode) or not CanPrepareJob() or not IsGearsetActive(gearset) then
        Echo(string.format("Check rotation and AutoDuty settings before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check rotation and AutoDuty settings before starting..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Starting %s on %s..!!", LogPrefix, dungeon.name, job.name))

    StartDeadline = os.time() + StartGrace
    Started       = true
    AutoDutyRun(dungeon.dutyId, 1, true)

    local entered = WaitUntil(function() return IsBoundByDuty() and not IsBetweenAreas() and IsInZone(dungeon.dutyId) end, EntryTimeout, PollSeconds)
    if not entered then
        Echo(string.format("Timed out entering %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Timed out entering %s..!!", LogPrefix, dungeon.name))
        return false
    end

    if not IsGearsetActive(gearset) or RotationSolverIsActive() ~= false or DutyStopped() then
        Echo(string.format("Check AutoDuty, RotationSolver and the gearset after entry..!!"), LogPrefix)
        LogInfo(string.format("%s Check AutoDuty, RotationSolver and the gearset after entry..!!", LogPrefix))
        return false
    end

    RotationStarted = true
    if not RotationSolverChangeMode("auto") then
        Echo(string.format("Could not start rotation..!!"), LogPrefix)
        LogInfo(string.format("%s Could not start rotation..!!", LogPrefix))
        return false
    end

    if not WaitForDungeon(dungeon) then
        return false
    end

    StopDungeon()

    if RotationStarted then
        Echo(string.format("Could not stop RotationSolver after %s..!!", dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not stop RotationSolver after %s..!!", LogPrefix, dungeon.name))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanPrepareJob() or not IsGearsetActive(gearset) then
        Echo(string.format("Could not confirm %s after %s..!!", job.name, dungeon.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm %s after %s..!!", LogPrefix, job.name, dungeon.name))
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
        record            = { level = level, runs = 0 }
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
    local runLimit = StallMultiplier * MaxRunsPerTier

    while true do
        local levels, minimum, skipped = ScanLevels()
        if minimum >= StopAtLevel then
            if not next(levels) then
                Echo(string.format("No runnable jobs. Check the gearsets and minimum dungeon level..!!"), LogPrefix)
                LogInfo(string.format("%s No runnable jobs. Check the gearsets and minimum dungeon level..!!", LogPrefix))
                return false
            end

            if #skipped > 0 then
                LogInfo(string.format("%s Skipped jobs -> %s..!!", LogPrefix, table.concat(skipped, ", ")))
            end

            return true
        end

        if not next(progress) then
            PrepareFood()
        end

        local enabled = IsYesAlreadyRunning()
        if enabled == false and CanPrepareJob() then
            RestoreYesAlready = true
            SetYesAlready(true)
            enabled = WaitUntil(IsYesAlreadyRunning, CleanupTimeout, DutyPollDelay)
        end

        if not enabled then
            Echo(string.format("Could not confirm YesAlready is enabled..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm YesAlready is enabled..!!", LogPrefix))
            return false
        end

        local _, target = GetDungeon(minimum)
        for _, job in ipairs(Jobs) do
            local gearset
            local runs  = 0
            local level = levels[job.name]
            if level and level < target then
                local expected = level

                gearset, level = FindJobGearset(job.name)
                if not gearset or not level or level < expected or (progress[job.name] and level < progress[job.name].level) then
                    Echo(string.format("Could not refresh the gearset and level for %s..!!", job.name), LogPrefix)
                    LogInfo(string.format("%s Could not refresh the gearset and level for %s..!!", LogPrefix, job.name))
                    return false
                end
            end

            while level and level < target and runs < MaxRunsPerTier do
                local dungeon = GetDungeon(level)
                if not RunDungeon(dungeon, job, gearset) then
                    return false
                end

                local current = Player.Job and tonumber(Player.Job.Level)
                if not current or current < level or current > 100 then
                    Echo(string.format("Could not read the level for %s..!!", job.name), LogPrefix)
                    LogInfo(string.format("%s Could not read the level for %s..!!", LogPrefix, job.name))
                    return false
                end

                runs = runs + 1
                LogInfo(string.format("%s %s run %d/%d completed at level %d..!!", LogPrefix, job.name, runs, MaxRunsPerTier, current))

                local stalledRuns = TrackJobProgress(progress, job.name, level, current)
                if stalledRuns > runLimit then
                    Echo(string.format("%s completed %d runs without gaining a level. Check the duty results..!!", job.name, stalledRuns), LogPrefix)
                    LogInfo(string.format("%s %s completed %d runs without gaining a level. Check the duty results..!!", LogPrefix, job.name, stalledRuns))
                    return false
                end

                level = current
            end

            -- Equip and save the gear earned on the way to the final level.
            if runs > 0 and level >= StopAtLevel then
                UpdateJobGear(job, gearset)
            end
        end
    end
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("%s script completed successfully..!!", ScriptName), LogPrefix)
    LogInfo(string.format("%s %s script completed successfully..!!", LogPrefix, ScriptName))
end

--=========================== EXECUTION ==========================--

Finish(RunLevelFarmer())

--============================== END =============================--
