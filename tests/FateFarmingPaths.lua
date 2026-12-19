-- Run from the repository root with Lua 5.4.
local now, stops = 10000, 0
local running, readyAt = false, nil
local nav = {}

function nav.PathfindInProgress()
    return readyAt ~= nil
end

function nav.IsRunning()
    return running
end

function nav.Stop()
    -- vnavmesh clears waypoints. A pending calculation can still start later.
    stops = stops + 1
    running = false
end

function nav.PathfindAndMoveTo()
    running = true
    return true
end

---@type table<string, any>
local env = setmetatable({
    IPC = { vnavmesh = nav },
    Config = { Get = function() end },
    Dalamud = { LogDebug = function() end },
    Entity = { Target = { Position = { X = 1, Y = 2, Z = 3 } } },
    Svc = { Condition = {} },
    Vector3 = function(x, y, z) return { X = x, Y = y, Z = z } end,
    import = function() end,
    os = { time = function() return math.floor(now) end },
}, { __index = _G })

assert(loadfile("New/MoLib/MoLib.lua", "t", env))()
local script <close> = assert(io.open("New/Fates/FateFarming.lua"))
local source = script:read("a")
local execution = assert(source:find("Finish(RunFateFarming())", 1, true))
assert(load(source:sub(1, execution - 1), "@FateFarming.lua", "t", env))()

function env.Wait(seconds)
    now = now + seconds
    if readyAt and now >= readyAt then
        readyAt = nil
        running = true
    end
end

env.CurrentFate = { fateObject = { State = env.FateState.Running } }
env.State = env.CharacterState.middleOfFateDismount
env.PathStarted = true
readyAt = now + 0.12
env.MiddleOfFateDismount()
env.Wait(0.25)
assert(stops == 1 and not running and not env.PathStarted, "flight started after dismount")
assert(env.State == env.CharacterState.doFate)

env.PathStarted = true
env.ApproachStalledSince = env.os.time() - env.ApproachStallSeconds
readyAt = now + env.PathStopTimeout + 1
local start = now
env.CheckFateApproach(false, false)
assert(now - start <= env.PathStopTimeout and stops == 1, "stop must wait only briefly")
assert(env.PathStarted and env.PathStopPending, "lost ownership during calculation")
env.Wait(readyAt - now)
env.StopFatePath()
assert(stops == 2 and not running and not env.PathStarted and not env.PathStopPending)

for _, startPath in ipairs({
    function() env.StartFatePath(false, true) end,
    function() env.MoveToPosition(env.Entity.Target.Position, false) end,
}) do
    env.ApproachStalledSince = env.os.time() - env.ApproachStallSeconds
    startPath()
    assert(env.PathStarted and not env.ApproachStalledSince, "new path inherited the stall timer")
    env.CheckFateApproach(false, false)
    assert(running, "new path cancelled immediately")
    env.StopFatePath()
end

running = true
env.StopFatePath()
assert(running, "stopped another plugin's route")
print("FateFarming path tests passed")
