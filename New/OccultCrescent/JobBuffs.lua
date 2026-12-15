--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.4
description: Occult Crescent - Apply Inquiring Mind near a Knowledge Crystal and restore the original phantom job.
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  UseSimpleTweaksCommand:
    description: Use Simple Tweaks to switch phantom jobs. Disable to use the in-game phantom job menu.
    default: true
  JobChangeCommand:
    description: Simple Tweaks command for switching phantom jobs, without the job number.
    default: "/phantomjob"
[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

UseSimpleTweaksCommand = Config.Get("UseSimpleTweaksCommand")
JobChangeCommand       = Config.Get("JobChangeCommand")
LogPrefix              = "[JobBuffs]"

----------------------------
--    State Management    --
----------------------------

OriginalJob     = nil
RestorePending  = false
SwitchDeadline  = nil
JobWindowOpened = false
JobListOpened   = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

ReadyTimeout                   = 10
JobTimeout                     = 10
MenuTimeout                    = 5
DismountTimeout                = 10
InquiringMindValidationTimeout = 8
InquiringMindMinimumRemaining  = 29 * 60
ActionDelay                    = 1
PollSeconds                    = 0.2

----------------
--    Zone    --
----------------

KnowledgeCrystalBaseId = 2007457
KnowledgeCrystalRange  = 4.8

----------------
--    Jobs    --
----------------

Jobs = {
    Freelancer   = { id =  0, statusId = 4242 },
    Knight       = { id =  1, statusId = 4358 },
    Berserker    = { id =  2, statusId = 4359 },
    Monk         = { id =  3, statusId = 4360 },
    Ranger       = { id =  4, statusId = 4361 },
    Samurai      = { id =  5, statusId = 4362 },
    Bard         = { id =  6, statusId = 4363 },
    Geomancer    = { id =  7, statusId = 4364 },
    TimeMage     = { id =  8, statusId = 4365 },
    Cannoneer    = { id =  9, statusId = 4366 },
    Chemist      = { id = 10, statusId = 4367 },
    Oracle       = { id = 11, statusId = 4368 },
    Thief        = { id = 12, statusId = 4369 },
    MysticKnight = { id = 13, statusId = 4803 },
    Gladiator    = { id = 14, statusId = 4804 },
    Dancer       = { id = 15, statusId = 4805 },
    Ninja        = { id = 16, statusId = 5328 },
    WhiteMage    = { id = 17, statusId = 5329 },
    BlackMage    = { id = 18, statusId = 5330 },
    Dragoon      = { id = 19, statusId = 5331 },
    Summoner     = { id = 20, statusId = 5332 },
    BlueMage     = { id = 21, statusId = 5333 },
    RedMage      = { id = 22, statusId = 5334 },
    Necromancer  = { id = 23, statusId = 5335 },
}

InquiringMindBuffs = {
    4233, -- Enduring Fortitude
    4239, -- Fleetfooted
    4244, -- Romeo's Ballad
    4799, -- Quicker Step
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function CloseJobWindows()
    if JobListOpened and IsAddonReady("MKDSupportJobList") then
        Execute("/callback MKDSupportJobList true -1")
    end

    if JobWindowOpened and IsAddonReady("MKDSupportJob") then
        Execute("/callback MKDSupportJob true -1")
    end

    JobListOpened   = false
    JobWindowOpened = false
end

function OnCleanup()
    if RestorePending then
        RestoreOriginalJob()
    end
    CloseJobWindows()
end

-------------------
--    Prepare    --
-------------------

function GetCurrentJobName()
    local current
    for name, job in pairs(Jobs) do
        if HasStatusId(job.statusId) then
            if current then
                return nil
            end
            current = name
        end
    end
    return current
end

function IsNearKnowledgeCrystal()
    if not Player or not Player.Entity or not Player.Entity.Position or not Svc or not Svc.Objects or not Svc.Objects.Length then
        return false
    end

    for i = 0, Svc.Objects.Length - 1 do
        local obj = Svc.Objects[i]
        if obj and tonumber(obj.BaseId) == KnowledgeCrystalBaseId and obj.Position then
            if GetDistanceToPoint(obj.Position.X, Player.Entity.Position.Y, obj.Position.Z) <= KnowledgeCrystalRange then
                return true
            end
        end
    end

    return false
end

function CanUseCrystal()
    return Player and not IsDead() and not IsInCombat() and not IsBetweenAreas() and IsNearKnowledgeCrystal()
end

function ReadBuffs()
    local buffs = {}
    for _, statusId in ipairs(InquiringMindBuffs) do
        buffs[statusId] = GetStatusTimeRemaining(statusId) or 0
    end
    return buffs
end

function HasFreshBuff(previous)
    for _, statusId in ipairs(InquiringMindBuffs) do
        local remaining = GetStatusTimeRemaining(statusId) or 0
        if remaining > InquiringMindMinimumRemaining and remaining > previous[statusId] then
            return true
        end
    end
    return false
end

function PrepareJobBuffs()
    if not WaitForPlayer(ReadyTimeout) or not CanUseCrystal() then
        Echo(string.format("Stand near a Knowledge Crystal and leave combat before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Stand near a Knowledge Crystal and leave combat before starting..!!", LogPrefix))
        return false
    end

    OriginalJob = GetCurrentJobName()
    if not OriginalJob then
        Echo(string.format("Could not identify a unique phantom job. No job was changed..!!"), LogPrefix)
        LogInfo(string.format("%s Could not identify a unique phantom job. No job was changed..!!", LogPrefix))
        return false
    end

    if OriginalJob == "Freelancer" then
        return true
    end

    if UseSimpleTweaksCommand then
        JobChangeCommand = type(JobChangeCommand) == "string" and JobChangeCommand:match("^%s*(/%S+)%s*$")
        if not JobChangeCommand or JobChangeCommand:find("[%c]") then
            Echo(string.format("Set JobChangeCommand to a slash command without arguments..!!"), LogPrefix)
            LogInfo(string.format("%s Set JobChangeCommand to a slash command without arguments..!!", LogPrefix))
            return false
        end

        if not HasPlugin("SimpleTweaksPlugin") then
            Echo(string.format("Enable Simple Tweaks or disable UseSimpleTweaksCommand..!!"), LogPrefix)
            LogInfo(string.format("%s Enable Simple Tweaks or disable UseSimpleTweaksCommand..!!", LogPrefix))
            return false
        end
    elseif IsAddonReady("MKDSupportJob") or IsAddonReady("MKDSupportJobList") then
        Echo(string.format("Close the phantom job windows before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Close the phantom job windows before starting..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Jobs    --
----------------

function OpenJobList()
    if IsAddonReady("MKDSupportJobList") then
        return JobListOpened
    end

    if not IsAddonReady("MKDSupportJob") then
        if not WaitForAddon("MKDInfo", MenuTimeout) then
            return false
        end

        local deadline = os.time() + MenuTimeout
        while not IsAddonReady("MKDSupportJob") do
            if os.time() >= deadline or not CanUseCrystal() or IsMounted() then
                return false
            end

            if IsAddonReady("MKDInfo") then
                JobWindowOpened = true
                Execute("/callback MKDInfo true 1 0")
            end

            Wait(ActionDelay)
        end
    elseif not JobWindowOpened then
        return false
    end

    local deadline = os.time() + MenuTimeout
    while not IsAddonReady("MKDSupportJobList") do
        if os.time() >= deadline or not JobWindowOpened or not CanUseCrystal() or IsMounted() then
            return false
        end

        if IsAddonReady("MKDSupportJob") then
            JobListOpened = true
            Execute("/callback MKDSupportJob true 0 0 0")
        end

        Wait(ActionDelay)
    end

    return JobListOpened
end

function WaitForJob(jobName, deadline)
    while Player and (not HasStatusId(Jobs[jobName].statusId) or GetCurrentJobName() ~= jobName) do
        if not CanUseCrystal() or os.time() >= deadline then
            return false
        end
        Wait(PollSeconds)
    end
    return Player ~= nil
end

function ChangeSupportJob(fromJob, toJob)
    if not UseSimpleTweaksCommand and not OpenJobList() then
        Echo(string.format("Could not open the phantom job list to switch to %s..!!", toJob), LogPrefix)
        LogInfo(string.format("%s Could not open the phantom job list to switch to %s..!!", LogPrefix, toJob))
        return false
    end

    if not CanUseCrystal() or IsMounted() or GetCurrentJobName() ~= fromJob then
        Echo(string.format("Cannot switch from %s to %s. Check your phantom job and crystal range..!!", fromJob, toJob), LogPrefix)
        LogInfo(string.format("%s Cannot switch from %s to %s. Check your phantom job and crystal range..!!", LogPrefix, fromJob, toJob))
        return false
    end

    local deadline = os.time() + JobTimeout
    if toJob == "Freelancer" then
        RestorePending = true
        SwitchDeadline = deadline
    end

    while os.time() < deadline and CanUseCrystal() and not IsMounted() and GetCurrentJobName() == fromJob do
        if UseSimpleTweaksCommand then
            Execute(string.format("%s %d", JobChangeCommand, Jobs[toJob].id))
        elseif JobListOpened and IsAddonReady("MKDSupportJobList") then
            Execute(string.format("/callback MKDSupportJobList true 0 %d", Jobs[toJob].id))
        else
            break
        end

        Wait(ActionDelay)
    end

    if not WaitForJob(toJob, deadline) then
        Echo(string.format("Could not confirm the switch to %s within %d seconds..!!", toJob, JobTimeout), LogPrefix)
        LogInfo(string.format("%s Could not confirm the switch to %s within %d seconds..!!", LogPrefix, toJob, JobTimeout))
        return false
    end

    if toJob ~= "Freelancer" then
        RestorePending = false
    end

    SwitchDeadline = nil
    LogInfo(string.format("%s Switched phantom job to %s..!!", LogPrefix, toJob))
    return true
end

function RestoreOriginalJob()
    if not RestorePending then
        return true
    end

    if SwitchDeadline and os.time() < SwitchDeadline then
        WaitForJob("Freelancer", SwitchDeadline)
    end

    if not Player or IsBetweenAreas() then
        Echo(string.format("Could not verify the original phantom job. Check %s before continuing..!!", OriginalJob), LogPrefix)
        LogInfo(string.format("%s Could not verify the original phantom job. Check %s before continuing..!!", LogPrefix, OriginalJob))
        return false
    end

    local current = GetCurrentJobName()
    if current == OriginalJob then
        RestorePending = false
        return true
    end

    if current ~= "Freelancer" then
        Echo(string.format("Phantom job changed or is unknown. Check %s manually..!!", OriginalJob), LogPrefix)
        LogInfo(string.format("%s Phantom job changed or is unknown. Check %s manually..!!", LogPrefix, OriginalJob))
        return false
    end

    if not CanUseCrystal() then
        Echo(string.format("Return to a Knowledge Crystal to restore %s..!!", OriginalJob), LogPrefix)
        LogInfo(string.format("%s Return to a Knowledge Crystal to restore %s..!!", LogPrefix, OriginalJob))
        return false
    end

    return ChangeSupportJob("Freelancer", OriginalJob)
end

-----------------
--    Buffs    --
-----------------

function WaitUntilReady()
    local deadline = os.time() + ReadyTimeout
    while IsPlayerCasting() or IsOccupied() do
        if os.time() >= deadline then
            Echo(string.format("Timed out waiting for casting or interaction to finish..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for casting or interaction to finish..!!", LogPrefix))
            return false
        end
        Wait(PollSeconds)
    end
    return true
end

function DismountAtCrystal()
    local deadline = os.time() + DismountTimeout
    while IsMounted() do
        if os.time() >= deadline or not CanUseCrystal() then
            Echo(string.format("Could not dismount at the Knowledge Crystal..!!"), LogPrefix)
            LogInfo(string.format("%s Could not dismount at the Knowledge Crystal..!!", LogPrefix))
            return false
        end
        ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
        Wait(ActionDelay)
    end
    return true
end

function CastInquiringMind()
    if not WaitUntilReady() then
        return false
    end

    if not CanUseCrystal() or IsMounted() or GetCurrentJobName() ~= "Freelancer" then
        Echo(string.format("Inquiring Mind requires Freelancer near a Knowledge Crystal..!!"), LogPrefix)
        LogInfo(string.format("%s Inquiring Mind requires Freelancer near a Knowledge Crystal..!!", LogPrefix))
        return false
    end

    local previous = ReadBuffs()
    ExecuteGeneralAction(CharacterAction.GeneralActions.phantomActionIII)
    local deadline = os.time() + InquiringMindValidationTimeout
    while Player and not HasFreshBuff(previous) do
        if os.time() >= deadline then
            Echo(string.format("Could not confirm Inquiring Mind within %d seconds..!!", InquiringMindValidationTimeout), LogPrefix)
            LogInfo(string.format("%s Could not confirm Inquiring Mind within %d seconds..!!", LogPrefix, InquiringMindValidationTimeout))
            return false
        end
        Wait(PollSeconds)
    end

    if not Player then
        Echo(string.format("Player unavailable while confirming Inquiring Mind..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable while confirming Inquiring Mind..!!", LogPrefix))
        return false
    end

    LogInfo(string.format("%s Confirmed Inquiring Mind..!!", LogPrefix))
    return true
end

----------------
--    Main    --
----------------

function RunJobBuffs()
    if not PrepareJobBuffs() then
        return false
    end

    if not DismountAtCrystal() or not WaitUntilReady() then
        return false
    end

    if OriginalJob ~= "Freelancer" and not ChangeSupportJob(OriginalJob, "Freelancer") then
        return false
    end

    CloseJobWindows()
    local applied = CastInquiringMind()
    if not RestoreOriginalJob() then
        RestorePending = false
        return false
    end

    return applied
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("JobBuffs script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s JobBuffs script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunJobBuffs())

--============================== END =============================--
