--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.4
description: Gear Synchronizer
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

LogPrefix = "[GearSync]"

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout    = 90
JobTimeout     = 10
PromptTimeout  = 2
PromptDelay    = 0.5
GearsetDelay   = 2.5
RecommendDelay = 1.5
SaveDelay      = 1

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

--=========================== FUNCTIONS ==========================--

-------------------
--    Prepare    --
-------------------

function CanUpdateGear()
    return IsPlayerAvailable() and not IsDead() and not IsInCombat() and not IsBetweenAreas() and not IsBoundByDuty() and not IsInDutyQueue() and DFGetQueueState() == "None" and not IsAddonReady("SelectYesno")
end

function PrepareGearSync()
    if not GetNodeText or not FindJobGearset or not EquipGearset or not IsGearsetActive or not SaveGearset or not DFGetQueueState then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() then
        Echo(string.format("Check player availability, duty status and open prompts before syncing gear..!!"), LogPrefix)
        LogInfo(string.format("%s Check player availability, duty status and open prompts before syncing gear..!!", LogPrefix))
        return false
    end

    return true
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
            elseif not IsBetweenAreas() and not IsBoundByDuty() and DFGetQueueState() == "None" then
                Execute("/callback SelectYesno true 0")
                Wait(PromptDelay)
            end

            return
        end

        Wait(PromptDelay)
    until os.time() >= deadline or not IsAddonReady("SelectYesno")
end

function UpdateJobGear(job, gearset)
    if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() or not EquipGearset(gearset, JobTimeout, ConfirmGearPrompt) then
        Echo(string.format("Could not equip the gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not equip the gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    Wait(GearsetDelay)

    if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() or not IsGearsetActive(gearset) then
        Echo(string.format("Could not confirm the active gearset before equipping recommended gear for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm the active gearset before equipping recommended gear for %s..!!", LogPrefix, job.name))
        return false
    end

    Execute("/equiprecommended")
    Wait(RecommendDelay)

    if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() or not SaveGearset(gearset) then
        Echo(string.format("Could not save the gearset for %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Could not save the gearset for %s..!!", LogPrefix, job.name))
        return false
    end

    Wait(SaveDelay)

    if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() or not IsGearsetActive(gearset) then
        Echo(string.format("Check the active gearset after saving %s..!!", job.name), LogPrefix)
        LogInfo(string.format("%s Check the active gearset after saving %s..!!", LogPrefix, job.name))
        return false
    end

    LogInfo(string.format("%s Updated gear for %s..!!", LogPrefix, job.name))
    return true
end

----------------
--    Main    --
----------------

function RunGearSync()
    if not PrepareGearSync() then
        return false
    end

    local skipped = {}
    local failed  = {}
    for _, job in ipairs(Jobs) do
        local gearset = FindJobGearset(job.name)
        if not gearset then
            table.insert(skipped, job.name)
        elseif not UpdateJobGear(job, gearset) then
            if not WaitForPlayer(LoadTimeout) or not CanUpdateGear() then
                return false
            end

            table.insert(failed, job.name)
        end
    end

    if #skipped == #Jobs then
        Echo(string.format("No unambiguous gearsets found for GearSync..!!"), LogPrefix)
        LogInfo(string.format("%s No unambiguous gearsets found for GearSync..!!", LogPrefix))
        return false
    end

    if #skipped > 0 then
        local names = table.concat(skipped, ", ")
        Echo(string.format("Skipped jobs with missing or ambiguous gearsets: %s..!!", names), LogPrefix)
        LogInfo(string.format("%s Skipped jobs with missing or ambiguous gearsets: %s..!!", LogPrefix, names))
    end

    if #failed > 0 then
        local names = table.concat(failed, ", ")
        Echo(string.format("Could not update gear for: %s..!!", names), LogPrefix)
        LogInfo(string.format("%s Could not update gear for: %s..!!", LogPrefix, names))
        return false
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("GearSync script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s GearSync script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunGearSync())

--============================== END =============================--
