--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.10
description: Cosmic Exploration - Farm tokens with ICE and optional job cycling
plugin_dependencies:
- Artisan
- ICE
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Jobs:
    description: |
      Enter one crafting or gathering job name or abbreviation per line.
      Name each gearset after its job. Leave blank to use the current job.
      With multiple jobs, advance after 30 idle seconds and stop after the last job.
      Timed missions take priority while their slot is active.
    default: []
  Cosmic Credits Limit:
    description: |
      Pause ICE at this Cosmic Credits balance to play the wheel.
      Match Stop at Credits in ICE and enable Gamba under Gamble Wheel.
      Set to 0 to disable spending. Without TextAdvance, spending is disabled.
    default: 0
    min: 0
    max: 10000
  Report Failed Missions:
    description: |
      Request a report once after 5 idle seconds in a crafting mission notebook.
    default: false
  EX+ 4hr Timed Missions:
    description: |
      Use the current four-hour EX+ crafting job. This takes priority over two-hour mode.
    default: false
  EX+ 2hr Timed Missions:
    description: |
      Use the current two-hour EX+ crafting job where available.
    default: false

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

JobsConfig    = Config.Get("Jobs")
LimitConfig   = Config.Get("Cosmic Credits Limit")
FailedConfig  = Config.Get("Report Failed Missions")
Ex4TimeConfig = Config.Get("EX+ 4hr Timed Missions")
Ex2TimeConfig = Config.Get("EX+ 2hr Timed Missions")
LogPrefix     = "[Tokens]"

----------------------------
--    State Management    --
----------------------------

IceState        = { started = false }
StopReported    = false
TextOwned       = false
ReleaseReported = false
MenuOwned       = false
VendorId        = nil
VendorName      = nil
VendorFailures  = 0
TargetOwned     = false
StartZone       = nil
ActiveZone      = nil
BellPosition    = nil
Positioned      = false
BellFailures    = 0
SpotPos         = {}
LastSpotIndex   = nil
LastTokenCount  = nil
JobNames        = {}
Jobs            = {}
JobIndex        = 0
IdleSince       = nil
MissionSince    = nil
NotebookSince   = nil
ListSince       = nil
ReportSent      = false
TimedJob        = nil
ResumeIce       = false
IceSelfStopped  = false
Completed       = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout     = 90
JobTimeout      = 10
IceTimeout      = 10
MenuTimeout     = 15
CreditTimeout   = 60
MissionTimeout  = 600
MovementTimeout = 5
ReportDelay     = 5
ListDelay       = 5
CycleDelay      = 30
RetryDelay      = 5
PollDelay       = 0.3
FastPollDelay   = 0.1

---------------
--    Run    --
---------------

BellSearchRange = 120
HubSearchRange  = 80
BellRange       = 6
MoveRange       = 3
VendorRange     = 5
ReturnRange     = 75
SpotRadius      = 3
MinRadius       = 0.5
TargetAttempts  = 20
MaxCredits      = 10000
VendorAttempts  = 3
CreditMenuSteps = 2

---------------
--    Hub    --
---------------

BellName       = "Summoning Bell"
HubNames       = { BellName, "Scanningway", "Kaede" }
CreditNodePath = { 1, 15, 17, 3 }

--------------------
--    Job Keys    --
--------------------

JobKeys = {
    [8]  = "CRP",
    [9]  = "BSM",
    [10] = "ARM",
    [11] = "GSM",
    [12] = "LTW",
    [13] = "WVR",
    [14] = "ALC",
    [15] = "CUL",
    [16] = "MIN",
    [17] = "BTN",
    [18] = "FSH",
}

--------------------
--    Missions    --
--------------------

Ex4Hours = 4
Ex2Hours = 2

DefaultEx4 = {
    [0]  = {"ARM"},
    [4]  = {"GSM"},
    [8]  = {"LTW"},
    [12] = {"WVR"},
    [16] = {"CRP"},
    [20] = {"BSM"},
}

DefaultEx2 = {
    [0]  = {"LTW"},
    [4]  = {"WVR"},
    [8]  = {"ALC"},
    [12] = {"CUL"},
    [16] = {"ARM"},
    [20] = {"GSM"},
}

OizysEx2 = {
    [0]  = {"CRP"},
    [2]  = {"CUL"},
    [4]  = {"BSM"},
    [6]  = {"ALC"},
    [8]  = {"ARM"},
    [12] = {"GSM"},
    [16] = {"LTW"},
    [20] = {"WVR"},
}

AuxesiaEx4 = {
    [4]  = {"CUL", "ALC"},
    [12] = {"CRP", "LTW", "WVR"},
    [20] = {"GSM", "BSM", "ARM"},
}

-----------------
--    Zones    --
-----------------

Zones = {
    [1237] = { display = "Sinus",   npcId = 1052612, tokenId = nil,   ex4 = DefaultEx4, ex2 = DefaultEx2 },
    [1291] = { display = "Phaenna", npcId = 1052642, tokenId = 47594, ex4 = DefaultEx4, ex2 = DefaultEx2 },
    [1310] = { display = "Oizys",   npcId = 1052652, tokenId = 49802, ex4 = DefaultEx4, ex2 = OizysEx2   },
    [1319] = { display = "Auxesia", npcId = 1056826, tokenId = 52092, ex4 = AuxesiaEx4, ex2 = {}         },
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

function RestoreTextAdvance()
    if not TextOwned then
        return true
    end

    if HasPlugin("TextAdvance") and TextAdvanceSetControl(LogPrefix, false) then
        TextOwned = false
        return true
    end

    if not ReleaseReported then
        ReleaseReported = true
        Echo(string.format("Could not release TextAdvance control..!!"), LogPrefix)
        LogInfo(string.format("%s Could not release TextAdvance control..!!", LogPrefix))
    end

    return false
end

function ReleaseVendor()
    if VendorId and not IsBetweenAreas() and IsInZone(StartZone) and HasTarget(VendorName, false, VendorId) then
        if MenuOwned and IsAddonReady("SelectString") then
            Execute("/callback SelectString true -1")

            if not WaitUntil(function() return not IsAddonReady("SelectString") end, MenuTimeout, FastPollDelay) then
                Echo(string.format("Could not close the credit menu..!!"), LogPrefix)
                LogInfo(string.format("%s Could not close the credit menu..!!", LogPrefix))
            end
        end

        if TargetOwned and IsInZone(StartZone) and HasTarget(VendorName, false, VendorId) then
            ClearTarget()
        end
    end

    MenuOwned   = false
    TargetOwned = false
    VendorId    = nil
end

function OnCleanup()
    StopOwnedIce()
    RestoreTextAdvance()
    ReleaseVendor()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function InSector()
    return not IsBetweenAreas() and IsInZone(StartZone) and not IsDead() and not IsInCombat()
end

function MissionActive()
    return IsAddonReady("WKSMissionInfomation") or IsAddonReady("WKSRecipeNotebook") or IsAddonReady("WKSReward")
end

function MissionOpen()
    return IsAddonReady("WKSMission") or MissionActive()
end

function CloseMissionList()
    if not IsAddonReady("WKSMission") then
        return true
    end

    if not InSector() or MissionActive() or IceIsRunning() ~= false then
        return false
    end

    Execute("/callback WKSMission true -1")
    return WaitUntil(function() return not IsAddonReady("WKSMission") end, MenuTimeout, FastPollDelay)
end

function ReadyForWork()
    local dialogue = IsAddonReady("SelectString") or IsAddonReady("SelectYesno") or IsAddonReady("Talk")
    return InSector() and IsPlayerAvailable() and Player and Player.Job ~= nil and not IsPlayerCasting() and not MissionOpen() and PathIsIdle() and not dialogue
end

function NormalizeJobText(job)
    return tostring(job or ""):match("^%s*(.-)%s*$"):lower()
end

function LoadJobData()
    local sheet = Excel and Excel.GetSheet and Excel.GetSheet("ClassJob")

    for id, key in pairs(JobKeys) do
        local row  = sheet and sheet:GetRow(id)
        local name = NormalizeJobText(row and row.Name)
        local abbr = NormalizeJobText(row and row.Abbreviation)
        if name == "" or abbr == "" or name:find('[%c"]') then
            Echo(string.format("Could not read crafting and gathering jobs..!!"), LogPrefix)
            LogInfo(string.format("%s Could not read crafting and gathering jobs..!!", LogPrefix))
            return false
        end

        local fullName = name:gsub("^%l", string.upper)

        JobNames[name]        = fullName
        JobNames[abbr]        = fullName
        JobNames[key:lower()] = fullName
    end

    local count = JobsConfig and (JobsConfig.Count or #JobsConfig) or 0
    if count > 0 then
        local first = JobsConfig[0] ~= nil and 0 or 1

        for index = first, first + count - 1 do
            local name = JobNames[NormalizeJobText(JobsConfig[index])]
            if not name then
                Echo(string.format("Check the crafting or gathering job at entry %d..!!", index - first + 1), LogPrefix)
                LogInfo(string.format("%s Check the crafting or gathering job at entry %d..!!", LogPrefix, index - first + 1))
                return false
            end

            table.insert(Jobs, name)
        end
    end

    return true
end

function TrackZoneTokens()
    if not ActiveZone.tokenId then
        return
    end

    local current = GetItemCount(ActiveZone.tokenId)
    if current == nil or current == LastTokenCount then
        return
    end

    if LastTokenCount == nil then
        LogInfo(string.format("%s %s Exploration Token inventory: %d..!!", LogPrefix, ActiveZone.display, current))
    else
        LogInfo(string.format("%s %s Exploration Token inventory: %d -> %d. Change: %d..!!", LogPrefix, ActiveZone.display, LastTokenCount, current, current - LastTokenCount))
    end

    LastTokenCount = current
end

----------------
--    Move    --
----------------

function HubPosition(name, range)
    if not name or name == "" then
        return nil
    end

    local pattern          = name:gsub("(%W)", "%%%1")
    local object, distance = FindNearestObjectByName(pattern)
    if not object or not object.Name or object.Name.TextValue ~= name or not distance or distance > range then
        return nil
    end

    local position = object.Position
    if position then
        return { X = position.X, Y = position.Y, Z = position.Z }
    end

    return nil
end

function GetRandomSpotAround()
    local count = #SpotPos
    if count == 0 then
        return nil
    end

    if count == 1 then
        return SpotPos[1]
    end

    local index

    if LastSpotIndex and LastSpotIndex <= count then
        index = math.random(1, count - 1)

        if index >= LastSpotIndex then
            index = index + 1
        end
    else
        index = math.random(1, count)
    end

    LastSpotIndex = index

    local center   = SpotPos[index]
    local distance = math.sqrt(math.random()) * (SpotRadius - MinRadius) + MinRadius
    local angle    = math.random() * 2 * math.pi

    return { X = center.X + math.cos(angle) * distance, Y = center.Y, Z = center.Z + math.sin(angle) * distance }
end

function MoveNear(position, range, destination, retrying)
    if not ReadyForWork() or IceIsRunning() ~= false or not position or not MoveTo(position.X, position.Y, position.Z, range, false) then
        if retrying then
            LogDebug(string.format("%s Could not reach %s. Retrying approach (%d/%d)..!!", LogPrefix, destination, VendorFailures + 1, VendorAttempts))
        else
            Echo(string.format("Could not reach %s..!!", destination), LogPrefix)
            LogInfo(string.format("%s Could not reach %s..!!", LogPrefix, destination))
        end

        return false
    end

    local stopped = WaitUntil(PathIsIdle, MovementTimeout, FastPollDelay)
    if not stopped or not InSector() or GetDistanceToPoint(position.X, position.Y, position.Z) > range then
        if retrying then
            LogDebug(string.format("%s Could not confirm arrival at %s. Retrying approach (%d/%d)..!!", LogPrefix, destination, VendorFailures + 1, VendorAttempts))
        else
            Echo(string.format("Could not confirm arrival at %s..!!", destination), LogPrefix)
            LogInfo(string.format("%s Could not confirm arrival at %s..!!", LogPrefix, destination))
        end

        return false
    end

    return true
end

function AtHub()
    if not InSector() then
        return false
    end

    BellPosition = HubPosition(BellName, BellSearchRange) or BellPosition
    if not BellPosition then
        return HubPosition(VendorName, HubSearchRange) ~= nil
    end

    return GetDistanceToPoint(BellPosition.X, BellPosition.Y, BellPosition.Z) <= ReturnRange
end

function ReturnToHub()
    LogDebug(string.format("%s Using Stellar Return..!!", LogPrefix))
    ExecuteAction(CharacterAction.Actions.stellarReturn)
    return WaitForTeleport(LoadTimeout, AtHub)
end

function PrePositionAtBell()
    if not AtHub() and not BellPosition and IceIsRunning() == false then
        ReturnToHub()
    end

    if not BellPosition then
        Echo(string.format("Could not locate the %s in %s..!!", BellName, ActiveZone.display), LogPrefix)
        LogInfo(string.format("%s Could not locate the %s in %s..!!", LogPrefix, BellName, ActiveZone.display))
        return false
    end

    if GetDistanceToPoint(BellPosition.X, BellPosition.Y, BellPosition.Z) <= BellRange then
        return true
    end

    return MoveNear(BellPosition, MoveRange, BellName)
end

----------------
--    Jobs    --
----------------

function CurrentTimedJob()
    if not Ex4TimeConfig and not Ex2TimeConfig then
        return nil
    end

    local hour     = GetEorzeaTime()
    local duration = Ex4TimeConfig and Ex4Hours or Ex2Hours
    local schedule = Ex4TimeConfig and ActiveZone.ex4 or ActiveZone.ex2
    local choices  = schedule[math.floor(hour / duration) * duration]
    if not choices then
        return nil
    end

    for _, name in ipairs(Jobs) do
        for _, key in ipairs(choices) do
            if name == JobNames[key:lower()] then
                return name
            end
        end
    end

    return JobNames[choices[1]:lower()]
end

function CurrentJobMatches(name)
    local job = Player and Player.Job
    return job and (NormalizeJobText(job.Name) == name:lower() or JobNames[NormalizeJobText(job.Abbreviation)] == name)
end

function StartIce(expectedJob)
    if not WaitForPlayer(LoadTimeout) or not ReadyForWork() or IceIsRunning() ~= false or (expectedJob and not CurrentJobMatches(expectedJob)) then
        Echo(string.format("Player or ICE unavailable before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Player or ICE unavailable before starting..!!", LogPrefix))
        return false
    end

    if TimedJob and TimedJob ~= CurrentTimedJob() then
        LogDebug(string.format("%s EX+ slot changed before ICE startup. Checking the next slot..!!", LogPrefix))
        return true
    end

    if not IceStart(IceState, IceTimeout) then
        Echo(string.format("Could not confirm ICE started..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm ICE started..!!", LogPrefix))
        return false
    end

    ResumeIce      = false
    IceSelfStopped = false
    return true
end

function SwitchIceJob(name)
    if not StopOwnedIce() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CloseMissionList() or not ReadyForWork() or IceIsRunning() ~= false then
        Echo(string.format("Cannot switch to %s safely..!!", name), LogPrefix)
        LogInfo(string.format("%s Cannot switch to %s safely..!!", LogPrefix, name))
        return false
    end

    if TimedJob and TimedJob ~= CurrentTimedJob() then
        return true
    end

    if not SwitchJob(name, JobTimeout) or not CurrentJobMatches(name) then
        Echo(string.format("Could not switch to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s..!!", LogPrefix, name))
        return false
    end

    IdleSince = nil
    return StartIce(name)
end

function RunJobs()
    local timed = CurrentTimedJob()
    if timed then
        local newSlot = timed ~= TimedJob
        IdleSince = nil
        TimedJob  = timed

        if not CurrentJobMatches(timed) or (IceSelfStopped and newSlot) then
            return SwitchIceJob(timed)
        end
    elseif #Jobs > 0 then
        if JobIndex == 0 or TimedJob or ResumeIce then
            TimedJob = nil

            local index = math.max(1, JobIndex)
            if not SwitchIceJob(Jobs[index]) then
                return false
            end

            JobIndex = index
            return true
        end

        if #Jobs > 1 then
            IdleSince = IdleSince or os.time()

            if os.time() >= IdleSince + CycleDelay then
                if JobIndex == #Jobs then
                    if not StopOwnedIce() then
                        return false
                    end

                    Completed = true
                    return true
                end

                if not SwitchIceJob(Jobs[JobIndex + 1]) then
                    return false
                end

                JobIndex = JobIndex + 1
            end

            return true
        end
    end

    TimedJob = timed

    if not IceState.started and (not IceSelfStopped or ResumeIce) then
        return StartIce(timed or Jobs[JobIndex])
    end

    return true
end

--------------------
--    Missions    --
--------------------

function MonitorMission()
    IdleSince    = nil
    MissionSince = not IceState.started and (MissionSince or os.time()) or nil

    if MissionSince and os.time() >= MissionSince + MissionTimeout then
        Echo(string.format("Timed out waiting for the current mission to close..!!"), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for the current mission to close..!!", LogPrefix))
        return false
    end

    local notebook = IsAddonReady("WKSMissionInfomation") and IsAddonReady("WKSRecipeNotebook")
    local idle     = IsPlayerAvailable() and not IsCrafting() and not IsAddonReady("Synthesis") and not IsAddonReady("SelectYesno") and not IsAddonReady("WKSReward")
    if not IceState.started or not FailedConfig or not Player.Job or not Player.Job.IsCrafter or not notebook or not idle then
        NotebookSince = nil
        return true
    end

    NotebookSince = NotebookSince or os.time()

    if not ReportSent and os.time() >= NotebookSince + ReportDelay and IceIsRunning() == true then
        ReportSent = true
        Execute("/callback WKSMissionInfomation true 11")
        LogInfo(string.format("%s Requested a failed mission report..!!", LogPrefix))
    end

    return true
end

function ListWorkDue()
    if not IceState.started then
        return true
    end

    local balance = LimitConfig > 0 and ReadCredits()
    if balance and balance >= LimitConfig then
        return true
    end

    local wanted = CurrentTimedJob() or (TimedJob and Jobs[math.max(1, JobIndex)])
    return wanted ~= nil and not CurrentJobMatches(wanted)
end

function MonitorMissionList()
    IdleSince = nil
    ListSince = ListSince or os.time()

    if os.time() < ListSince + ListDelay or not IsPlayerAvailable() or not ListWorkDue() then
        return true
    end

    ResumeIce = ResumeIce or IceState.started
    if not StopOwnedIce() then
        return false
    end

    if MissionActive() then
        return IceSelfStopped or IceStart(IceState, IceTimeout)
    end

    if not CloseMissionList() then
        Echo(string.format("Could not close the mission list..!!"), LogPrefix)
        LogInfo(string.format("%s Could not close the mission list..!!", LogPrefix))
        return false
    end

    ListSince = nil
    return true
end

-------------------
--    Credits    --
-------------------

function ReadCredits()
    if not IsAddonReady("WKSHud") then
        return nil
    end

    local text = (GetNodeText("WKSHud", table.unpack(CreditNodePath)) or ""):match("^%s*(.-)%s*$")
    if not text:match("^%d+$") and not text:match("^%d%d?,%d%d%d$") then
        return nil
    end

    local balance = tonumber((text:gsub(",", "")))
    if balance and balance <= MaxCredits then
        return balance
    end

    return nil
end

function ReadCreditMenu()
    local texts = GetAddonTexts("SelectString")
    if not texts then
        return nil
    end

    local choices = {}

    for _, text in ipairs(texts) do
        if text:find("%a%a%a") or text:find("[\128-\255]") then
            table.insert(choices, text)
        end
    end

    if #choices > 0 then
        return table.concat(choices, "|")
    end
end

function AcquireTextAdvance()
    if not HasPlugin("TextAdvance") then
        Echo(string.format("TextAdvance is unavailable for credit exchange..!!"), LogPrefix)
        LogInfo(string.format("%s TextAdvance is unavailable for credit exchange..!!", LogPrefix))
        return false
    end

    local enabled = TextAdvanceIsEnabled()
    if enabled == nil then
        Echo(string.format("Could not read TextAdvance status..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read TextAdvance status..!!", LogPrefix))
        return false
    end

    if not enabled then
        if not TextAdvanceSetControl(LogPrefix, false, 0) then
            Echo(string.format("TextAdvance is already controlled or unavailable..!!"), LogPrefix)
            LogInfo(string.format("%s TextAdvance is already controlled or unavailable..!!", LogPrefix))
            return false
        end

        TextOwned = true

        if not TextAdvanceSetControl(LogPrefix, true) then
            Echo(string.format("Could not acquire TextAdvance control..!!"), LogPrefix)
            LogInfo(string.format("%s Could not acquire TextAdvance control..!!", LogPrefix))
            return false
        end
    end

    return true
end

function ReadyForCredit(balance)
    return InSector() and not MissionOpen() and not IsAddonReady("SelectYesno") and IceIsRunning() == false and ReadCredits() == balance
end

function ApproachVendor(retrying)
    if not AtHub() and not ReturnToHub() then
        if retrying then
            LogDebug(string.format("%s Could not confirm Stellar Return to the %s hub. Retrying approach (%d/%d)..!!", LogPrefix, ActiveZone.display, VendorFailures + 1, VendorAttempts))
        else
            Echo(string.format("Could not confirm Stellar Return to the %s hub..!!", ActiveZone.display), LogPrefix)
            LogInfo(string.format("%s Could not confirm Stellar Return to the %s hub..!!", LogPrefix, ActiveZone.display))
        end

        return false
    end

    local position = HubPosition(VendorName, HubSearchRange)
    if not position then
        if retrying then
            LogDebug(string.format("%s Could not locate %s in %s. Retrying approach (%d/%d)..!!", LogPrefix, VendorName, ActiveZone.display, VendorFailures + 1, VendorAttempts))
        else
            Echo(string.format("Could not locate %s in %s..!!", VendorName, ActiveZone.display), LogPrefix)
            LogInfo(string.format("%s Could not locate %s in %s..!!", LogPrefix, VendorName, ActiveZone.display))
        end

        return false
    end

    SpotPos = { position }

    for _, name in ipairs(HubNames) do
        local spot = HubPosition(name, HubSearchRange)
        if spot then
            table.insert(SpotPos, spot)
        end
    end

    return MoveNear(position, VendorRange, VendorName, retrying)
end

function SelectCreditMenus(balance)
    local point = Entity.GetEntityByName(VendorName)
    if not point or point.Name ~= VendorName or not point.EntityId or point.EntityId == 0 then
        Echo(string.format("Could not identify %s..!!", VendorName), LogPrefix)
        LogInfo(string.format("%s Could not identify %s..!!", LogPrefix, VendorName))
        return false
    end

    VendorId    = point.EntityId
    TargetOwned = not HasTarget(VendorName, false, VendorId)

    local targeted = ReadyForWork() and ReadyForCredit(balance) and Target(VendorName, TargetAttempts, FastPollDelay, false)
    if not targeted or not ReadyForWork() or not ReadyForCredit(balance) then
        Echo(string.format("Could not confirm %s and the current credit balance..!!", VendorName), LogPrefix)
        LogInfo(string.format("%s Could not confirm %s and the current credit balance..!!", LogPrefix, VendorName))
        return false
    end

    MenuOwned = true

    if not InteractTarget(VendorName, VendorId, VendorRange) then
        MenuOwned = false
        Echo(string.format("Could not interact with %s..!!", VendorName), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, VendorName))
        return false
    end

    local previous

    for step = 1, CreditMenuSteps do
        local current
        local debited

        local ready = WaitUntil(function()
            current = ReadCreditMenu()
            if previous and current == nil and InSector() and HasTarget(VendorName, false, VendorId) then
                local after = ReadCredits()
                debited = after ~= nil and after < balance
            end

            return debited or (current ~= nil and current ~= previous)
        end, CreditTimeout, FastPollDelay)
        if debited then
            break
        end

        if not ready or not ReadyForCredit(balance) or not HasTarget(VendorName, false, VendorId) or ReadCreditMenu() ~= current then
            Echo(string.format("Could not verify credit menu %d and the current balance..!!", step), LogPrefix)
            LogInfo(string.format("%s Could not verify credit menu %d and the current balance..!!", LogPrefix, step))
            return false
        end

        previous = current
        Execute("/callback SelectString true 0")
    end

    local confirmed = WaitUntil(function()
        local after = ReadCredits()
        return not InSector() or (after ~= nil and after < balance and not IsOccupiedInQuestEvent() and not IsAddonReady("SelectString") and not IsAddonReady("SelectYesno") and IsPlayerAvailable())
    end, MissionTimeout, PollDelay)
    if not confirmed or not InSector() then
        Echo(string.format("Could not confirm the credit exchange. Check the balance before retrying..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the credit exchange. Check the balance before retrying..!!", LogPrefix))
        return false
    end

    MenuOwned = false
    return true
end

function ExchangeCredits(balance)
    IdleSince = nil

    if not StopOwnedIce() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not CloseMissionList() or not ReadyForWork() or not ReadyForCredit(balance) then
        Echo(string.format("Could not confirm readiness and balance before credit exchange..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm readiness and balance before credit exchange..!!", LogPrefix))
        return false
    end

    VendorName = GetNPCName(ActiveZone.npcId)
    if not VendorName or not tostring(VendorName):find("%S") then
        Echo(string.format("Could not read the credit vendor name for %s..!!", ActiveZone.display), LogPrefix)
        LogInfo(string.format("%s Could not read the credit vendor name for %s..!!", LogPrefix, ActiveZone.display))
        return false
    end

    VendorName = tostring(VendorName)

    if not ApproachVendor(VendorFailures + 1 < VendorAttempts) then
        VendorFailures = VendorFailures + 1

        if VendorFailures >= VendorAttempts then
            return false
        end

        Wait(RetryDelay)
        return true
    end

    if not ReadyForWork() or not ReadyForCredit(balance) then
        Echo(string.format("Credit exchange state changed before interaction..!!"), LogPrefix)
        LogInfo(string.format("%s Credit exchange state changed before interaction..!!", LogPrefix))
        return false
    end

    if not AcquireTextAdvance() then
        return false
    end

    local exchanged = SelectCreditMenus(balance)
    local restored  = RestoreTextAdvance()
    if not exchanged or not restored then
        return false
    end

    VendorFailures = 0
    ReleaseVendor()

    if not ReadyForWork() or IceIsRunning() ~= false then
        Echo(string.format("Could not resume after credit exchange..!!"), LogPrefix)
        LogInfo(string.format("%s Could not resume after credit exchange..!!", LogPrefix))
        return false
    end

    ResumeIce = true

    if Player.Job.IsCrafter then
        local spot = GetRandomSpotAround()
        if not MoveNear(spot, MoveRange, "the crafting spot") then
            Positioned = false
            Wait(RetryDelay)
        end
    end

    return true
end

----------------
--    Main    --
----------------

function RunTokenCycle()
    local running = IceIsRunning()

    if IceSelfStopped and running == true then
        IceState.started = true
        IceSelfStopped   = false
        Echo(string.format("ICE was started again. Continuing..!!"), LogPrefix)
        LogInfo(string.format("%s ICE was started again. Continuing..!!", LogPrefix))
    end

    if running == nil or (running and not IceState.started) then
        Echo(string.format("ICE state unavailable or another ICE session started..!!"), LogPrefix)
        LogInfo(string.format("%s ICE state unavailable or another ICE session started..!!", LogPrefix))
        return false
    end

    if not running and IceState.started then
        IceState.started = false
        IceSelfStopped   = true
        Echo(string.format("ICE stopped by itself. Waiting for a job swap, credit spending or a new EX+ slot..!!"), LogPrefix)
        LogInfo(string.format("%s ICE stopped by itself. Waiting for a job swap, credit spending or a new EX+ slot..!!", LogPrefix))
    end

    if (IsBetweenAreas() and not WaitForTeleport(LoadTimeout, StartZone)) or not InSector() then
        Echo(string.format("Cannot continue token farming in %s..!!", ActiveZone.display), LogPrefix)
        LogInfo(string.format("%s Cannot continue token farming in %s..!!", LogPrefix, ActiveZone.display))
        return false
    end

    TrackZoneTokens()

    if MissionActive() then
        ListSince = nil
        return MonitorMission()
    end

    MissionSince  = nil
    NotebookSince = nil
    ReportSent    = false

    if IsAddonReady("WKSMission") then
        return MonitorMissionList()
    end

    ListSince = nil

    if not ReadyForWork() then
        IdleSince = nil
        return true
    end

    if not Positioned then
        if not PrePositionAtBell() then
            IdleSince    = nil
            BellFailures = BellFailures + 1

            if BellFailures < VendorAttempts then
                Wait(RetryDelay)
                return true
            end

            LogInfo(string.format("%s Continuing without reaching the %s..!!", LogPrefix, BellName))
        end

        BellFailures = 0
        Positioned   = true
    end

    if LimitConfig > 0 then
        local balance = ReadCredits()
        if not balance then
            IdleSince = nil
            LogDebug(string.format("%s Waiting for the current Cosmic Credits balance..!!", LogPrefix))
            Wait(RetryDelay)
            return true
        end

        if balance >= LimitConfig then
            return ExchangeCredits(balance)
        end
    end

    return RunJobs()
end

function RunTokens()
    if type(GetPlayerPosition) ~= "function" or type(PathIsIdle) ~= "function" or type(FindNearestObjectByName) ~= "function" or type(GetNPCName) ~= "function" or type(GetEorzeaTime) ~= "function" or type(IceIsRunning) ~= "function" or type(IceStart) ~= "function" or type(IceStop) ~= "function" or type(SwitchJob) ~= "function" or type(WaitUntil) ~= "function" or type(InteractTarget) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(LimitConfig) ~= "number" or LimitConfig % 1 ~= 0 or LimitConfig < 0 or LimitConfig > MaxCredits then
        Echo(string.format("Set Cosmic Credits Limit to a whole number from 0 to %d..!!", MaxCredits), LogPrefix)
        LogInfo(string.format("%s Set Cosmic Credits Limit to a whole number from 0 to %d..!!", LogPrefix, MaxCredits))
        return false
    end

    if not LoadJobData() then
        return false
    end

    if IceIsRunning() ~= false then
        Echo(string.format("Check that ICE is idle and its connection is available..!!"), LogPrefix)
        LogInfo(string.format("%s Check that ICE is idle and its connection is available..!!", LogPrefix))
        return false
    end

    if not WaitForPlayer(LoadTimeout) then
        Echo(string.format("Player unavailable before starting Tokens..!!"), LogPrefix)
        LogInfo(string.format("%s Player unavailable before starting Tokens..!!", LogPrefix))
        return false
    end

    StartZone  = GetZoneID()
    ActiveZone = Zones[StartZone]
    if not ActiveZone or not ReadyForWork() then
        Echo(string.format("Start in a Cosmic Exploration sector with no active mission, movement or dialogue..!!"), LogPrefix)
        LogInfo(string.format("%s Start in a Cosmic Exploration sector with no active mission, movement or dialogue..!!", LogPrefix))
        return false
    end

    if LimitConfig > 0 and not HasPlugin("TextAdvance") then
        LogInfo(string.format("%s TextAdvance unavailable. Continuing without credit spending..!!", LogPrefix))
        LimitConfig = 0
    end

    if LimitConfig > 0 and (type(TextAdvanceSetControl) ~= "function" or type(TextAdvanceIsEnabled) ~= "function" or type(GetAddonTexts) ~= "function") then
        Echo(string.format("Refresh MoLib before using TextAdvance for credit exchange..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh MoLib before using TextAdvance for credit exchange..!!", LogPrefix))
        return false
    end

    if Ex4TimeConfig and Ex2TimeConfig then
        LogInfo(string.format("%s Both EX+ modes selected. Using four-hour slots..!!", LogPrefix))
        Ex2TimeConfig = false
    end

    if Ex2TimeConfig and not next(ActiveZone.ex2) then
        LogInfo(string.format("%s No two-hour EX+ slots configured in %s..!!", LogPrefix, ActiveZone.display))
    end

    LogInfo(string.format("%s Tokens started in %s..!!", LogPrefix, ActiveZone.display))

    while not Completed do
        if not RunTokenCycle() then
            return false
        end

        Wait(PollDelay)
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Tokens script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Tokens script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunTokens())

--============================== END =============================--
