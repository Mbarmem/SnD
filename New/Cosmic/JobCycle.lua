--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.2
description: Job Cycle - Run ICE on the current job and rotate crafting and gathering jobs after 120 idle seconds until stopped
plugin_dependencies:
- Artisan
- AutoHook
- ICE
- Lifestream
- vnavmesh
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

LogPrefix = "[JobCycle]"

----------------------------
--    State Management    --
----------------------------

IceState     = { started = false }
StopReported = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

IdleSeconds = 120
LoadTimeout = 90
JobTimeout  = 10
IceTimeout  = 10
PollDelay   = 1

---------------
--    Run    --
---------------

MoveThreshold = 0.02

----------------
--    Jobs    --
----------------

Order = {
    "Carpenter",
    "Blacksmith",
    "Armorer",
    "Goldsmith",
    "Leatherworker",
    "Weaver",
    "Alchemist",
    "Culinarian",
    "Miner",
    "Botanist",
    "Fisher"
}

--------------------
--    Job Keys    --
--------------------

CanonicalByKey = {
    carpenter      = "Carpenter",      crp = "Carpenter",
    blacksmith     = "Blacksmith",     bsm = "Blacksmith",
    armorer        = "Armorer",        arm = "Armorer",
    goldsmith      = "Goldsmith",      gsm = "Goldsmith",
    leatherworker  = "Leatherworker",  ltw = "Leatherworker",
    weaver         = "Weaver",         wvr = "Weaver",
    alchemist      = "Alchemist",      alc = "Alchemist",
    culinarian     = "Culinarian",     cul = "Culinarian",
    miner          = "Miner",          min = "Miner",
    botanist       = "Botanist",       btn = "Botanist",
    fisher         = "Fisher",         fsh = "Fisher",
}

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopOwnedIce()
    if not IceState.started or IceStop(IceState, IceTimeout) then
        return true
    end

    if not StopReported then
        StopReported = true
        Echo(string.format("Could not confirm ICE stopped..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm ICE stopped..!!", LogPrefix))
    end

    return false
end

function OnCleanup()
    StopOwnedIce()
end

-------------------
--    Prepare    --
-------------------

function CanonicalJob(value)
    local key = tostring(value or ""):match("^%s*(.-)%s*$"):lower()
    return CanonicalByKey[key]
end

function CurrentJobName()
    local job = Player and Player.Job
    return job and (CanonicalJob(job.Name) or CanonicalJob(job.Abbreviation))
end

function NextJobIndex()
    local current = CurrentJobName()
    for index, name in ipairs(Order) do
        if current == name then
            return index % #Order + 1
        end
    end

    return 1
end

function PositionAvailable(position)
    return position and type(position.X) == "number" and type(position.Y) == "number" and type(position.Z) == "number" and math.abs(position.X) < math.huge and math.abs(position.Y) < math.huge and math.abs(position.Z) < math.huge
end

function CycleReady()
    return Player and Player.Job and IsPlayerAvailable() and not IsBetweenAreas() and not IsPlayerCasting() and not IsCrafting() and not IsDead() and not IsInCombat()
end

function StartCycleIce()
    if not CycleReady() or IceIsRunning() ~= false then
        Echo(string.format("Check that the player is ready and ICE is idle before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check that the player is ready and ICE is idle before starting..!!", LogPrefix))
        return false
    end

    if not IceStart(IceState, IceTimeout) then
        Echo(string.format("Could not confirm ICE started..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm ICE started..!!", LogPrefix))
        return false
    end

    return true
end

-----------------
--    Cycle    --
-----------------

function SwitchCycleJob(name)
    if not StopOwnedIce() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CycleReady() or IceIsRunning() ~= false then
        Echo(string.format("Cannot switch to %s safely..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot switch to %s safely..!!", LogPrefix, name))
        return false
    end

    LogInfo(string.format("%s Idle for %d seconds. Switching to %s..!!", LogPrefix, IdleSeconds, name))

    if not SwitchJob(name, JobTimeout) or not WaitForPlayer(LoadTimeout) or CurrentJobName() ~= name then
        Echo(string.format("Could not confirm the switch to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not confirm the switch to %s..!!", LogPrefix, name))
        return false
    end

    return StartCycleIce()
end

----------------
--    Main    --
----------------

function RunJobCycle()
    local missingIce = type(IceStart) ~= "function" or type(IceStop) ~= "function" or type(IceIsRunning) ~= "function"
    local missingPlayer = type(SwitchJob) ~= "function" or type(GetPlayerPosition) ~= "function" or type(GetDistance) ~= "function"
    if missingIce or missingPlayer or type(WaitForPlayer) ~= "function" or type(WaitUntil) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before starting JobCycle..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting JobCycle..!!", LogPrefix))
        return false
    end

    if not StartCycleIce() then
        return false
    end

    local index = NextJobIndex()

    LogInfo(string.format("%s Started ICE. Next job: %s..!!", LogPrefix, Order[index]))

    local origin
    local idleAt
    local missingUntil

    while true do
        local running = IceIsRunning()
        if running == nil or (running and not IceState.started) then
            Echo(string.format("ICE status unavailable or another ICE session started..!!"), LogPrefix)
            LogInfo(string.format("%s ICE status unavailable or another ICE session started..!!", LogPrefix))
            return false
        end

        if not running then
            IceState.started = false
        end

        local now = os.time()
        local position = GetPlayerPosition()
        if not Player or not Player.Job or not PositionAvailable(position) or IsBetweenAreas() then
            missingUntil = missingUntil or now + LoadTimeout
            origin = nil
            if now >= missingUntil then
                Echo(string.format("Could not read the current job or player position..!!"), LogPrefix)
                LogInfo(string.format("%s Could not read the current job or player position..!!", LogPrefix))
                return false
            end
        else
            missingUntil = nil
            if not CycleReady() then
                origin = nil
            elseif not origin or GetDistance(origin, position) > MoveThreshold then
                origin = { X = position.X, Y = position.Y, Z = position.Z }
                idleAt = now + IdleSeconds
            elseif now >= idleAt then
                if not SwitchCycleJob(Order[index]) then
                    return false
                end

                index = index % #Order + 1
                origin = nil
            end
        end

        Wait(PollDelay)
    end
end

--=========================== EXECUTION ==========================--

RunJobCycle()

--============================== END =============================--
