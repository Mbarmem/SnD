--========================= DEPENDENCIES =========================--

import("System")
import("System.Numerics")
import("FFXIVClientStructs.FFXIV.Client.UI.Info")

--=========================== CONSTANT ===========================--

--==============--
--    Action    --
--==============--

--- Defines character action constants
CharacterAction = {
    Actions = {
        defiance           =     48,
        castFishing        =    289,
        quitFishing        =    299,
        feint              =   7549,
        dokumori           =  36957,
        occultReturn       =  41343,
        stellarReturn      =  42149,
    },

    ChocoboRaceAbility = {
        superSprint        =     58,
    },

    GeneralActions = {
        jump               =      2,
        sprint             =      4,
        desynthesis        =      5,
        repair             =      6,
        mount              =      9,
        materiaExtraction  =     14,
        decipher           =     19,
        dig                =     20,
        aetherialReduction =     21,
        dismount           =     23,
        dutyActionI        =     26,
        dutyActionII       =     27,
        phantomActionI     =     31,
        phantomActionII    =     32,
        phantomActionIII   =     33,
        phantomActionIV    =     34,
        phantomActionV     =     35,
    }
}

--=================--
--    Condition    --
--=================--

--- Defines character condition constants
CharacterCondition = {
    normalConditions       =  1,
    dead                   =  2,
    mounted                =  4,
    crafting               =  5,
    gathering              =  6,
    chocoboRacing          = 12,
    playingMiniGame        = 13,
    playingLordOfVerminion = 14,
    occupied               = 25,
    inCombat               = 26,
    casting                = 27,
    occupiedInEvent        = 31,
    occupiedInQuestEvent   = 32,
    boundByDuty            = 34,
    occupiedInCutscene     = 35,
    tradeOpen              = 37,
    occupied39             = 39,
    gathering42            = 42,
    fishing                = 43,
    betweenAreas           = 45,
    occupiedSummoningBell  = 50,
    betweenArea51          = 51,
    boundByDuty56          = 56,
    jumping                = 61,
    beingMoved             = 70,
    inFlight               = 77,
    diving                 = 81,
    inDutyQueue            = 91,
}

--==============--
--    Status    --
--==============--

--- Defines character status IDs
CharacterStatus = {
    defiance = 91,
}

--===============--
--    Inn Room   --
--===============--

InnTerritories = { 177, 178, 179, 429, 629, 843, 990, 1205 }

--=====================--
--    Currency Shop    --
--=====================--

--- Defines value indexes of the ShopExchangeCurrency window shared by all currency exchange NPCs
CurrencyShopIndex = {
    itemCount  = 4,
    maxItems   = 122,
    priceStart = 456,
    itemStart  = 1066,
    rowStart   = 1310,
}

--========================== FUNCTIONS ===========================--

--==============--
--    Player    --
--==============--

--- Wrapper for Player.Available
--- Checks if the player is currently available and not busy
--- @return boolean isAvailable    true if the player is available, false otherwise
function IsPlayerAvailable()
    local isAvailable = Player and Player.Available and not Player.IsBusy
    LogDebug(string.format("[MoLib] IsPlayerAvailable: %s", tostring(isAvailable)))
    return isAvailable
end

--------------------------------------------------------------------

--- Checks if the player is currently dead
--- @return boolean isDead    true if player is dead, false otherwise
function IsDead()
    local isDead = Svc.Condition[CharacterCondition.dead]
    LogDebug(string.format("[MoLib] IsDead: %s", tostring(isDead)))
    return isDead
end

--------------------------------------------------------------------

--- Checks if the player is currently mounted
--- @return boolean isMounted    true if player is mounted, false otherwise
function IsMounted()
    local isMounted = Svc.Condition[CharacterCondition.mounted]
    LogDebug(string.format("[MoLib] IsMounted: %s", tostring(isMounted)))
    return isMounted
end

--------------------------------------------------------------------

--- Checks if the player is currently crafting
--- @return boolean isCrafting    true if player is crafting, false otherwise
function IsCrafting()
    local isCrafting = Svc.Condition[CharacterCondition.crafting]
    LogDebug(string.format("[MoLib] IsCrafting: %s", tostring(isCrafting)))
    return isCrafting
end

--------------------------------------------------------------------

--- Checks if the player is currently gathering
--- @return boolean isGathering    true if player is gathering, false otherwise
function IsGathering()
    local isGathering = Svc.Condition[CharacterCondition.gathering]
    LogDebug(string.format("[MoLib] IsGathering: %s", tostring(isGathering)))
    return isGathering
end

--------------------------------------------------------------------

--- Checks if the player is currently occupied in a mini-game
--- @return boolean isMiniGame    true if player is playing a mini-game, false otherwise
function IsPlayingMiniGame()
    local isMiniGame = Svc.Condition[CharacterCondition.playingMiniGame]
    LogDebug(string.format("[MoLib] IsPlayingMiniGame: %s", tostring(isMiniGame)))
    return isMiniGame
end

--------------------------------------------------------------------

--- Checks if the player is currently playing Lord of Verminion
--- @return boolean isPlaying    true if player is playing Lord of Verminion, false otherwise
function IsPlayingLordOfVerminion()
    local isPlaying = Svc.Condition[CharacterCondition.playingLordOfVerminion]
    LogDebug(string.format("[MoLib] IsPlayingLordOfVerminion: %s", tostring(isPlaying)))
    return isPlaying
end

--------------------------------------------------------------------

--- Checks if the player is currently in an occupied state
--- @return boolean isOccupied    true if player is occupied, false otherwise
function IsOccupied()
    local isOccupied = Svc.Condition[CharacterCondition.occupied] or Svc.Condition[CharacterCondition.occupied39]
    LogDebug(string.format("[MoLib] IsOccupied: %s", tostring(isOccupied)))
    return isOccupied
end

--------------------------------------------------------------------

--- Checks if the player is currently in combat
--- @return boolean isInCombat    true if player is in combat, false otherwise
function IsInCombat()
    local isInCombat = Player and Player.Entity and Player.Entity.IsInCombat or false
    LogDebug(string.format("[MoLib] IsInCombat: %s", tostring(isInCombat)))
    return isInCombat
end

--------------------------------------------------------------------

--- Checks whether the player is casting
--- @return boolean isCasting    true if player is casting, false otherwise
function IsPlayerCasting()
    local isCasting = Player.Entity and Player.Entity.IsCasting
    LogDebug(string.format("[MoLib] IsPlayerCasting: %s", tostring(isCasting)))
    return isCasting
end

--------------------------------------------------------------------

--- Checks whether the player is moving
--- @return boolean isMoving    true if player is moving, false otherwise or if the movement flag is unavailable
function IsPlayerMoving()
    local isMoving = Player and Player.IsMoving or false
    LogDebug(string.format("[MoLib] IsPlayerMoving: %s", tostring(isMoving)))
    return isMoving
end

--------------------------------------------------------------------

--- Checks navigation and Lifestream activity
--- @param strict boolean?    [optional] require explicit false from all three checks (default false)
--- @return boolean idle      true when neither plugin reports movement
--- @overload fun(): boolean
function IsMovementIdle(strict)
    if strict then
        return LifestreamIsBusy() == false and PathIsRunning() == false and PathfindInProgress() == false
    end

    return PathIsIdle() and not LifestreamIsBusy()
end

--------------------------------------------------------------------

--- Checks if the player is currently occupied in a quest event (e.g. cutscene or interactive scene)
--- @return boolean inQuestEvent    true if player is occupied in a quest event, false otherwise
function IsOccupiedInQuestEvent()
    local inQuestEvent = Svc.Condition[CharacterCondition.occupiedInQuestEvent]
    LogDebug(string.format("[MoLib] IsOccupiedInQuestEvent: %s", tostring(inQuestEvent)))
    return inQuestEvent
end

--------------------------------------------------------------------

--- Checks if the player is currently bound by duty
--- @return boolean isBoundByDuty    true if player is bound by duty, false otherwise
function IsBoundByDuty()
    local isBoundByDuty = Svc.Condition[CharacterCondition.boundByDuty] or Svc.Condition[CharacterCondition.boundByDuty56]
    LogDebug(string.format("[MoLib] IsBoundByDuty: %s", tostring(isBoundByDuty)))
    return isBoundByDuty
end

--------------------------------------------------------------------

--- Checks if the player is currently queued for a duty
--- @return boolean inDutyQueue    true if in the duty queue, false otherwise
function IsInDutyQueue()
    local inDutyQueue = Svc.Condition[CharacterCondition.inDutyQueue]
    LogDebug(string.format("[MoLib] IsInDutyQueue: %s", tostring(inDutyQueue)))
    return inDutyQueue
end

--------------------------------------------------------------------

--- Checks if the player is currently occupied in a cutscene
--- @return boolean inCutscene    true if player is occupied in a cutscene, false otherwise
function IsOccupiedInCutScene()
    local inCutscene = Svc.Condition[CharacterCondition.occupiedInCutscene]
    LogDebug(string.format("[MoLib] IsOccupiedInCutScene: %s", tostring(inCutscene)))
    return inCutscene
end

--------------------------------------------------------------------

--- Checks if the player is currently fishing
--- @return boolean isFishing    true if player is fishing, false otherwise
function IsFishing()
    local isFishing = Svc.Condition[CharacterCondition.fishing]
    LogDebug(string.format("[MoLib] IsFishing: %s", tostring(isFishing)))
    return isFishing
end

--------------------------------------------------------------------

--- Checks if the player is currently between areas
--- @return boolean isBetweenAreas    true if player is between areas, false otherwise
function IsBetweenAreas()
    local isBetweenAreas = Svc.Condition[CharacterCondition.betweenAreas]
    LogDebug(string.format("[MoLib] IsBetweenAreas: %s", tostring(isBetweenAreas)))
    return isBetweenAreas
end

--------------------------------------------------------------------

--- Checks that the player is outside all duties, transitions and queues
--- @return boolean outside    true if the player is outside and no duty is queued
function IsOutsideDuty()
    local outside = not IsBetweenAreas() and not IsBoundByDuty() and not IsInDutyQueue() and DFGetQueueState() == "None"
    LogDebug(string.format("[MoLib] IsOutsideDuty: %s", tostring(outside)))
    return outside
end

--------------------------------------------------------------------

--- Checks if the player is currently jumping (e.g. launched by an aetherial lift)
--- @return boolean isJumping    true if player is jumping, false otherwise
function IsJumping()
    local isJumping = Svc.Condition[CharacterCondition.jumping]
    LogDebug(string.format("[MoLib] IsJumping: %s", tostring(isJumping)))
    return isJumping
end

--------------------------------------------------------------------

--- Checks if the player is currently occupied with the summoning bell
--- @return boolean isSummoningBell    true if player is occupied with the summoning bell, false otherwise
function IsOccupiedSummoningBell()
    local isSummoningBell = Svc.Condition[CharacterCondition.occupiedSummoningBell]
    LogDebug(string.format("[MoLib] IsOccupiedSummoningBell: %s", tostring(isSummoningBell)))
    return isSummoningBell
end

--------------------------------------------------------------------

--- Checks whether the player is loaded and idle outside combat and duties
--- A queued duty does not count as busy
--- @return boolean settled    true when travel has finished and nothing else is in progress
function IsSettled()
    return IsPlayerAvailable() and not IsBetweenAreas() and not IsPlayerCasting() and not LifestreamIsBusy() and not IsDead() and not IsInCombat() and not IsBoundByDuty()
end

--------------------------------------------------------------------

--- Returns the current player position from the most reliable SND Lua source
--- @return Vector3|nil position    current player position, or nil if unavailable
function GetPlayerPosition()
    if Player and Player.Entity and Player.Entity.Position then
        return Player.Entity.Position
    end

    if Entity and Entity.Player and Entity.Player.Position then
        return Entity.Player.Position
    end

    return nil
end

--------------------------------------------------------------------

--- Returns the character name of the current player
--- @return string|nil name    the character name, or nil if unavailable
function GetCharacterName()
    local name = Entity and Entity.Player and Entity.Player.Name
    if name then
        LogDebug(string.format("[MoLib] GetCharacterName: %s", tostring(name)))
        return name
    end

    return nil
end

--------------------------------------------------------------------

--- Returns the current class or job ID, or compares it with a given ID
--- @param id number?                    [optional] job ID to compare against
--- @return number|boolean|nil result    job ID if no compare ID is provided, boolean if comparing, or nil if unavailable
--- @overload fun(): number|nil
--- @overload fun(id: number): boolean
function GetClassJobId(id)
    local jobId = Player and Player.Job and Player.Job.Id
    LogDebug(string.format("[MoLib] GetClassJobId: %s", tostring(jobId)))

    if id then
        return jobId == id
    end

    return jobId
end

--------------------------------------------------------------------

--- Checks whether the current gearset or job satisfies the requested name
--- @param name string             the gearset or job name to compare against
--- @param gearsetOnly boolean?    [optional] require a matching gearset name
--- @return boolean isOn           true for a blank request or a matching name
--- @overload fun(name: string): boolean
function IsOnJob(name, gearsetOnly)
    local wanted = tostring(name or ""):match("^%s*(.-)%s*$"):lower()
    if wanted == "" then
        return true
    end

    local gearsetName = Player and Player.Gearset and Player.Gearset.Name
    local jobName     = Player and Player.Job and Player.Job.Name

    local isOn = (gearsetName ~= nil and string.lower(tostring(gearsetName)) == wanted) or (not gearsetOnly and jobName ~= nil and string.lower(tostring(jobName)) == wanted)
    LogDebug(string.format("[MoLib] IsOnJob: '%s' -> %s", tostring(name), tostring(isOn)))
    return isOn
end

--------------------------------------------------------------------

--- Finds a unique gearset for a job, preferring an exact job name over custom names
--- @param jobName string     the job to look up
--- @return table? gearset    the selected wrapper and its original name, job and banner
--- @return number? level     the current job level
function FindJobGearset(jobName)
    if not jobName or not jobName:match("%S") then
        return nil
    end

    local wanted  = jobName:lower()
    local sets    = Player.Gearsets:GetEnumerator()
    local matches = 0
    local exact   = 0
    local selected, level
    while sets:MoveNext() do
        local entry = sets.Current
        if entry.IsValid then
            local job = Player.GetJob(entry.ClassJob)
            if job and job.Name and job.Name:lower() == wanted then
                matches     = matches + 1
                local named = entry.Name and entry.Name:lower() == wanted
                if named then
                    exact = exact + 1
                end

                if named or matches == 1 then
                    selected = entry
                    level    = tonumber(job.Level)
                end
            end
        end
    end

    if exact ~= 1 and matches ~= 1 then
        return nil
    end

    return { entry = selected, name = selected.Name, job = wanted, banner = selected.BannerIndex }, level
end

--------------------------------------------------------------------

--- Checks that a selected gearset still belongs to the same job and remains unambiguous
--- @param gearset table       the selection returned by FindJobGearset
--- @return boolean current    true if the original selection still matches
function IsGearsetCurrent(gearset)
    if not gearset or not gearset.entry or not gearset.entry.IsValid then
        return false
    end

    local entry = gearset.entry
    if entry.Name ~= gearset.name or entry.BannerIndex ~= gearset.banner then
        return false
    end

    local job = Player.GetJob(entry.ClassJob)
    if not job or not job.Name or job.Name:lower() ~= gearset.job then
        return false
    end

    local current = FindJobGearset(gearset.job)
    return current ~= nil and current.name == gearset.name and current.banner == gearset.banner
end

--------------------------------------------------------------------

--- Checks the active gearset and current job against the selected gearset
--- @param gearset table      the selection returned by FindJobGearset
--- @return boolean active    true if the intended gearset is active
function IsGearsetActive(gearset)
    if not gearset or not Player.Job or not Player.Job.Name or Player.Job.Name:lower() ~= gearset.job then
        return false
    end

    local active = Player.Gearset
    if not active or not active.IsValid or active.Name ~= gearset.name or active.BannerIndex ~= gearset.banner then
        return false
    end

    local job = Player.GetJob(active.ClassJob)
    return job ~= nil and job.Name ~= nil and job.Name:lower() == gearset.job and IsGearsetCurrent(gearset)
end

--------------------------------------------------------------------

--- Checks the current target by name and ID, requiring an exact name for an explicit shared ID
--- @param targetName string?      [optional] exact target name unless prefix matching is enabled
--- @param allowPrefix boolean?    [optional] accept a case-insensitive prefix (default false)
--- @param entityId number?        [optional] require a matching ID, 0xE0000000 also requires an exact name
--- @param position Vector3?       [optional] expected position for a shared static ID
--- @return boolean hasTarget      true if the target matches all supplied checks, false otherwise
--- @overload fun(): boolean
--- @overload fun(targetName: string): boolean
--- @overload fun(targetName: string, allowPrefix: boolean): boolean
--- @overload fun(targetName: string, allowPrefix: boolean, entityId: number): boolean
function HasTarget(targetName, allowPrefix, entityId, position)
    local target = Entity and Entity.Target
    if not target or not target.EntityId or target.EntityId == 0 or (entityId ~= nil and target.EntityId ~= entityId) then
        return false
    end

    if entityId == 0xE0000000 then
        return MatchesEntity(target, targetName, entityId, position)
    end

    if targetName == nil then
        return true
    end

    if type(targetName) ~= "string" or not targetName:find("%S") then
        return false
    end

    local matches = target.Name == targetName
    if allowPrefix and not matches then
        matches = StringStartsWithIgnoreCase(target.Name, targetName)
    end

    LogDebug(string.format("[MoLib] HasTarget: '%s' -> %s", targetName, tostring(matches)))
    return matches
end

--------------------------------------------------------------------

--- Checks if the player currently has a status with the specified StatusId
--- @param targetId number       the status ID to check for
--- @return boolean hasStatus    true if the status is found, false otherwise
function HasStatusId(targetId)
    local statusList = Player.Status
    LogDebug(string.format("[MoLib] HasStatusId: checking for StatusId = %d", targetId))

    if not statusList then
        LogDebug("[MoLib] HasStatusId: Player.Status is nil")
        return false
    end

    for i = 0, statusList.Count - 1 do
        local status = statusList:get_Item(i)
        if status and status.StatusId == targetId then
            LogDebug(string.format("[MoLib] HasStatusId: found matching StatusId at index %d", i))
            return true
        end
    end

    LogDebug(string.format("[MoLib] HasStatusId: StatusId %d not found in Player.Status list", targetId))
    return false
end

--------------------------------------------------------------------

--- Checks if the player has a specific status and returns its remaining time
--- @param targetId number           the status ID to check for
--- @return number? remainingTime    remaining time in seconds if the status is found, nil otherwise
function GetStatusTimeRemaining(targetId)
    local statusList = Player.Status
    LogDebug(string.format("[MoLib] GetStatusTimeRemaining: checking remaining time for StatusId = %d", targetId))

    if not statusList then
        LogDebug("[MoLib] GetStatusTimeRemaining: Player.Status is nil")
        return nil
    end

    for i = 0, statusList.Count - 1 do
        local status = statusList:get_Item(i)
        if status and status.StatusId == targetId then
            LogDebug(string.format("[MoLib] GetStatusTimeRemaining: found StatusId %d at index %d with remaining time %.2f seconds", targetId, i, status.RemainingTime))
            return status.RemainingTime
        end
    end

    LogDebug(string.format("[MoLib] GetStatusTimeRemaining: StatusId %d not found in Player.Status list", targetId))
    return nil
end

--------------------------------------------------------------------

--- Checks if the player is currently allowed to mount (false in zones with no mounting at all)
--- @return boolean canMount    true if mounting is currently permitted, false otherwise
function CanMount()
    local canMount = Player and Player.CanMount
    LogDebug(string.format("[MoLib] CanMount: %s", tostring(canMount)))
    return canMount
end

--------------------------------------------------------------------

--- Checks whether the current mount can fly in the current area
--- @return boolean canFly    true if flying is currently permitted, false otherwise
function CanFly()
    if not CanMount() then
        LogDebug("[MoLib] CanFly: false (CanMount is false)")
        return false
    end

    local canFly = Player and Player.CanFly
    LogDebug(string.format("[MoLib] CanFly: %s", tostring(canFly)))
    return canFly
end

--------------------------------------------------------------------

--- Checks whether the player is alive and outside combat, duties and queues
--- @return boolean allowed    true when travel is allowed, false otherwise
function CanTravel()
    local allowed = not IsDead() and not IsInCombat() and not IsBoundByDuty() and DFGetQueueState() == "None"
    LogDebug(string.format("[MoLib] CanTravel: %s", tostring(allowed)))
    return allowed
end

--------------------------------------------------------------------

--- Switches to the given gearset and waits until the gearset or job matches, or until a timeout is reached
--- Does nothing if the name is empty or the player is already on that gearset or job
--- @param name string?            [optional] gearset or job name, blank to keep the current job
--- @param timeout number?         [optional] total seconds for both player waits and the job change (default 10)
--- @param gearsetOnly boolean?    [optional] require a matching gearset name
--- @param onChange function?      [optional] handle a prompt immediately after sending the change command
--- @return boolean success        true for a blank request or a confirmed switch
--- @overload fun(): boolean
--- @overload fun(name: string): boolean
--- @overload fun(name: string, timeout: number): boolean
--- @overload fun(name: string, timeout: number, gearsetOnly: boolean): boolean
function SwitchJob(name, timeout, gearsetOnly, onChange)
    name    = tostring(name or ""):match("^%s*(.-)%s*$")
    timeout = timeout or 10

    if IsOnJob(name, gearsetOnly) then
        return true
    end

    if name:find('[%c"]') or timeout <= 0 then
        return false
    end

    local deadline = os.time() + timeout
    if not WaitForPlayer(timeout) or os.time() >= deadline then
        LogDebug(string.format("[MoLib] SwitchJob: timeout before switching to '%s'", name))
        return false
    end

    if IsOnJob(name, gearsetOnly) then
        return true
    end

    LogDebug(string.format("[MoLib] SwitchJob: switching to '%s' (timeout: %.0fs)", name, timeout))
    Execute(string.format('/gs change "%s"', name))
    if onChange then
        onChange()
    end

    repeat
        if os.time() >= deadline then
            LogDebug(string.format("[MoLib] SwitchJob: timeout while switching to '%s'", name))
            return false
        end

        Wait(0.5)
    until IsOnJob(name, gearsetOnly)

    local remaining = deadline - os.time()
    if remaining <= 0 or not WaitForPlayer(remaining) or os.time() > deadline then
        LogDebug(string.format("[MoLib] SwitchJob: timeout waiting for player after switching to '%s'", name))
        return false
    end

    if not IsOnJob(name, gearsetOnly) then
        LogDebug(string.format("[MoLib] SwitchJob: no longer on '%s' after waiting for player", name))
        return false
    end

    LogDebug(string.format("[MoLib] SwitchJob: now on '%s'", name))
    return true
end

--------------------------------------------------------------------

--- Equips the selected gearset and waits for the active set and job to match
--- @param gearset table         the selection returned by FindJobGearset
--- @param timeout number        maximum wait in seconds
--- @param onPrompt function?    [optional] handle a gear change prompt
--- @return boolean success      true if the selected gearset is active
--- @overload fun(gearset: table, timeout: number): boolean
function EquipGearset(gearset, timeout, onPrompt)
    if not gearset or not timeout or timeout <= 0 or not WaitForPlayer(timeout) then
        return false
    end

    if IsGearsetActive(gearset) then
        return true
    end

    local entry = gearset.entry
    if not IsGearsetCurrent(gearset) or not entry.Equip then
        return false
    end

    local deadline = os.time() + timeout
    entry:Equip()
    if onPrompt then
        onPrompt()
    end

    while not IsGearsetActive(gearset) do
        if os.time() >= deadline then
            return false
        end

        Wait(0.5)
    end

    return true
end

--------------------------------------------------------------------

--- Updates the active gearset with the currently equipped items
--- @param gearset table     the selection returned by FindJobGearset
--- @return boolean saved    true if the update was submitted for the intended active set
function SaveGearset(gearset)
    if not gearset or not gearset.entry or not gearset.entry.Update or not IsGearsetActive(gearset) then
        return false
    end

    gearset.entry:Update()
    return true
end

--------------------------------------------------------------------

--- Attempts to mount by name or uses Mount Roulette for a missing or empty name
--- @param mountName string?    [optional] mount name without quotes or control characters
--- @param timeout number?      [optional] seconds to wait (default 10), nonpositive values only check
--- @return boolean mounted     true if mounted, false otherwise
--- @overload fun(): boolean
--- @overload fun(mountName: string): boolean
function Mount(mountName, timeout)
    if mountName ~= nil and mountName ~= "" and (type(mountName) ~= "string" or not mountName:find("%S") or mountName:find('[%c"]')) then
        LogDebug("[MoLib] Mount: invalid mount name")
        return false
    end

    local deadline = os.time() + (timeout or 10)
    while not IsMounted() do
        local remaining = deadline - os.time()
        if remaining <= 0 then
            LogDebug("[MoLib] Mount: timed out")
            return false
        end

        if mountName and mountName ~= "" then
            Execute(string.format('/mount "%s"', mountName))
        else
            ExecuteGeneralAction(CharacterAction.GeneralActions.mount)
        end

        WaitUntil(IsMounted, math.min(3, remaining), 0.1)
    end

    LogDebug("[MoLib] Mount: mounted")
    return true
end

--------------------------------------------------------------------

--- Dismounts and normally waits for player availability with recovery movement
--- @param timeout number?          [optional] seconds to wait (default 10), nonpositive values fail immediately
--- @param retryDelay number?       [optional] positive seconds between simple attempts without movement or availability checks (default nil for recovery)
--- @param canContinue function?    [optional] guard before each simple attempt (default nil for no guard)
--- @param context any?             [optional] argument passed to the guard (default nil)
--- @return boolean success         true when unmounted and available or simply unmounted in retry mode, false on timeout or cancellation
--- @overload fun(): boolean
--- @overload fun(timeout: number): boolean
--- @overload fun(timeout: number, retryDelay: number): boolean
--- @overload fun(timeout: number, retryDelay: number, canContinue: function): boolean
function Dismount(timeout, retryDelay, canContinue, context)
    timeout = timeout or 10
    if timeout <= 0 then
        LogDebug("[MoLib] Dismount: no time available")
        return false
    end

    local startTime = os.time()
    local deadline  = startTime + timeout
    if retryDelay and retryDelay > 0 then
        while IsMounted() do
            if os.time() >= deadline or (canContinue and not canContinue(context)) then
                return false
            end

            ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
            Wait(retryDelay)
        end

        return true
    end

    local nextMove = startTime + 6
    while true do
        local mounted = IsMounted()
        if mounted == false and IsPlayerAvailable() then
            return true
        end

        local remaining = deadline - os.time()
        if remaining <= 0 then
            break
        end

        if not mounted then
            Wait(0.1)
        elseif os.time() >= nextMove then
            local position = GetPlayerPosition()
            if position and position.X and position.Y and position.Z then
                LogDebug("[MoLib] Dismount: moving slightly before retrying")
                MoveTo(position.X + 1, position.Y, position.Z, 0.5, false, math.min(2, remaining))
            end

            nextMove = os.time() + 6
        else
            ExecuteGeneralAction(CharacterAction.GeneralActions.dismount)
            Wait(math.min(1, remaining))
        end
    end

    LogDebug("[MoLib] Dismount: timed out waiting to dismount or become available")
    return false
end

--------------------------------------------------------------------

--- Waits until the player is available
--- @param timeout number?     [optional] seconds to wait (default 300), nonpositive values check once without waiting
--- @return boolean success    true when available, false on timeout
--- @overload fun(): boolean
function WaitForPlayer(timeout)
    timeout = timeout or 300
    if timeout <= 0 then
        return IsPlayerAvailable() == true
    end

    local deadline = os.time() + timeout
    local ready    = false
    repeat
        Wait(0.1)
        local now       = os.time()
        local available = IsPlayerAvailable()
        if available and (ready or now == deadline) and now <= deadline then
            return true
        end

        ready = available
    until now >= deadline

    LogDebug("[MoLib] WaitForPlayer: timed out waiting for the player")
    return false
end

--============================= IPC ==============================--

--==============--
--    Custom    --
--==============--

--- Short names accepted by GetIpcSubscriber, mapped to .NET type names or reflected types
IpcTypes = {
    bool   = "System.Boolean",
    int    = "System.Int32",
    uint   = "System.UInt32",
    float  = "System.Single",
    double = "System.Double",
    string = "System.String",
    object = "System.Object",
}

--- Subscribers already built, keyed by gate name and type list
IpcSubscribers = {}

--------------------------------------------------------------------

--- Builds a .NET Type[] from a list of type names, a short name may stand for a reflected type
--- @param typeNames string[]    short names from IpcTypes or full .NET names, e.g. { int, bool }
--- @return userdata? types      the Type[] array, or nil if a name could not be resolved
function BuildTypeArray(typeNames)
    local typeType = luanet.ctype(luanet.import_type("System.Type"))
    local array    = luanet.import_type("System.Array").CreateInstance(typeType, #typeNames)

    for i, typeName in ipairs(typeNames) do
        local known = IpcTypes[typeName] or typeName
        if type(known) == "userdata" then
            array:SetValue(known, i - 1)
        else
            local proxy = luanet.import_type(known)
            if not proxy then
                LogDebug(string.format("[MoLib] BuildTypeArray: unknown type '%s'", known))
                return nil
            end

            array:SetValue(luanet.ctype(proxy), i - 1)
        end
    end

    return array
end

--------------------------------------------------------------------

--- Returns a Dalamud IPC subscriber for the call gate of any plugin
--- The type list is the generic arguments of the gate in order: every argument type, then the return type
--- @param name string                         the call gate name, e.g. DeDo.IsRunning
--- @param typeNames string[]                  e.g. { bool } for a Func<bool>, { int, bool } for a Func<int, bool>
--- @return ICallGateSubscriber? subscriber    the ICallGateSubscriber, or nil if it could not be built
function GetIpcSubscriber(name, typeNames)
    local key = name .. "|" .. table.concat(typeNames, ",")
    if IpcSubscribers[key] then
        return IpcSubscribers[key]
    end

    local pluginInterface = Svc.PluginInterface
    local genericMethod

    for method in luanet.each(pluginInterface:GetType():GetMethods()) do
        if method.Name == "GetIpcSubscriber" and method.IsGenericMethodDefinition and method:GetGenericArguments().Length == #typeNames and method:GetParameters().Length == 1 then
            genericMethod = method
            break
        end
    end

    if not genericMethod then
        LogDebug(string.format("[MoLib] GetIpcSubscriber: no overload with %d type arguments", #typeNames))
        return nil
    end

    local types = BuildTypeArray(typeNames)
    if not types then
        return nil
    end

    local objectType = luanet.ctype(luanet.import_type("System.Object"))
    local arguments  = luanet.import_type("System.Array").CreateInstance(objectType, 1)
    arguments:SetValue(name, 0)

    local subscriber = genericMethod:MakeGenericMethod(types):Invoke(pluginInterface, arguments)
    if not subscriber then
        LogDebug(string.format("[MoLib] GetIpcSubscriber: Dalamud returned no subscriber for '%s'", name))
        return nil
    end

    IpcSubscribers[key] = subscriber
    return subscriber
end

--------------------------------------------------------------------

--- Checks if a plugin has registered a call gate function, i.e. it is loaded and calling it is safe
--- @param name string           the call gate name
--- @param typeNames string[]    the generic arguments of the gate, as for GetIpcSubscriber
--- @return boolean isReady      true if the call gate function is registered, false otherwise
function IsIpcReady(name, typeNames)
    local subscriber = GetIpcSubscriber(name, typeNames)
    local isReady    = subscriber ~= nil and subscriber.HasFunction == true
    LogDebug(string.format("[MoLib] IsIpcReady: '%s' -> %s", name, tostring(isReady)))
    return isReady
end

--------------------------------------------------------------------

--- Calls the call gate function of a plugin, checking first that the plugin has registered it
--- @param name string           the call gate name
--- @param typeNames string[]    the generic arguments of the gate, as for GetIpcSubscriber
--- @param ... any               the arguments to pass
--- @return any? result          the result of the function, or nil when the gate is not available
function CallIpc(name, typeNames, ...)
    local subscriber = GetIpcSubscriber(name, typeNames)
    if not subscriber or not subscriber.HasFunction then
        LogDebug(string.format("[MoLib] CallIpc: '%s' is not registered", name))
        return nil
    end

    local result = subscriber:InvokeFunc(...)
    LogDebug(string.format("[MoLib] CallIpc: '%s' -> %s", name, tostring(result)))
    return result
end

--------------------------------------------------------------------

--- Invokes a registered IPC action without expecting a return value
--- @param name string           name of the call gate
--- @param typeNames string[]    argument types, optionally followed by the unused object return type
--- @param ... any               arguments in the order expected by the action
--- @return boolean sent         true when invoked, false when unavailable
function CallIpcAction(name, typeNames, ...)
    local types = typeNames
    if #types == select("#", ...) then
        types = { table.unpack(typeNames) }
        types[#types + 1] = "object"
    elseif #types ~= select("#", ...) + 1 then
        LogDebug(string.format("[MoLib] CallIpcAction: %s argument count mismatch", name))
        return false
    end

    local subscriber = GetIpcSubscriber(name, types)
    if not subscriber or not subscriber.HasAction then
        LogDebug(string.format("[MoLib] CallIpcAction: %s unavailable", name))
        return false
    end

    subscriber:InvokeAction(...)
    LogDebug(string.format("[MoLib] CallIpcAction: %s invoked", name))
    return true
end

--------------------------------------------------------------------

--- Waits until a plugin registers a call gate function, e.g. after its collection was enabled
--- @param name string           the call gate name
--- @param typeNames string[]    the generic arguments of the gate, as for GetIpcSubscriber
--- @param timeout number?       [optional] timeout in seconds (default 60)
--- @return boolean success      true if the call gate was registered within the timeout, false if timed out
--- @overload fun(name: string, typeNames: string[]): boolean
function WaitForIpc(name, typeNames, timeout)
    timeout         = timeout or 60
    local startTime = os.time()
    LogDebug(string.format("[MoLib] WaitForIpc: waiting for IPC '%s' to be registered", name))

    while not IsIpcReady(name, typeNames) do
        if (os.time() - startTime) >= timeout then
            LogDebug(string.format("[MoLib] WaitForIpc: '%s' timed out after %.0f seconds", name, timeout))
            return false
        end

        Wait(1)
    end

    LogDebug(string.format("[MoLib] WaitForIpc: IPC '%s' is registered", name))
    return true
end

--------------------------------------------------------------------

--===============--
--    Artisan    --
--===============--

--- Checks if an Artisan crafting list is currently running
--- @return boolean isRunning    true if Artisan crafting list is running, false otherwise
function ArtisanIsListRunning()
    local isRunning = IPC.Artisan.IsListRunning()
    LogDebug(string.format("[MoLib] ArtisanIsListRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Checks if an Artisan crafting list is currently paused
--- @return boolean isPaused    true if Artisan crafting list is paused, false otherwise
function ArtisanIsListPaused()
    local isPaused = IPC.Artisan.IsListPaused()
    LogDebug(string.format("[MoLib] ArtisanIsListPaused: %s", tostring(isPaused)))
    return isPaused
end

--------------------------------------------------------------------

--- Retrieves the current endurance status from the Artisan system
--- @return boolean status    true if endurance is enabled, false otherwise
function ArtisanGetEnduranceStatus()
    local status = IPC.Artisan.GetEnduranceStatus()
    LogDebug(string.format("[MoLib] ArtisanGetEnduranceStatus: %s", tostring(status)))
    return status
end

--------------------------------------------------------------------

--- Checks that Artisan and the crafting interface are idle
--- @return boolean idle    true when no craft, list or endurance mode is active
function ArtisanIsIdle()
    local idle = ArtisanGetEnduranceStatus() == false and not ArtisanIsListRunning() and not ArtisanIsListPaused() and not IsCrafting() and not IsAddonReady("Synthesis")
    LogDebug(string.format("[MoLib] ArtisanIsIdle: %s", tostring(idle)))
    return idle
end

--------------------------------------------------------------------

--- Sets the endurance status for the Artisan system
--- @param status boolean    the endurance status value to set (true to enable, false to disable)
--- @return nil
function ArtisanSetEnduranceStatus(status)
    LogDebug(string.format("[MoLib] ArtisanSetEnduranceStatus: %s", tostring(status)))
    IPC.Artisan.SetEnduranceStatus(status)
end

--------------------------------------------------------------------

--- Queues a crafting request in Artisan for the specified item and quantity
--- @param itemId number      the recipe ID of the item to craft
--- @param quantity number    the number of items to craft (must be > 0)
--- @return nil
function ArtisanCraftItem(itemId, quantity)
    local id  = tonumber(itemId) or 0
    local qty = math.floor(tonumber(quantity) or 0)
    if id <= 0 then
        LogDebug("[MoLib] ArtisanCraftItem: invalid itemId, ignoring craft request")
        return
    end

    if qty <= 0 then
        LogDebug("[MoLib] ArtisanCraftItem: quantity <= 0, ignoring craft request")
        return
    end

    LogDebug(string.format("[MoLib] ArtisanCraftItem: itemId = %d, quantity = %d", id, qty))
    IPC.Artisan.CraftItem(id, qty)
end

--------------------------------------------------------------------

--================--
--    AutoDuty    --
--================--

--- Reads an AutoDuty configuration value
--- @param key string           the configuration key
--- @return string|nil value    the current value or nil if unavailable
function AutoDutyGetConfig(key)
    local value = IPC.AutoDuty.GetConfig(key)
    LogDebug(string.format("[MoLib] AutoDutyGetConfig: %s = %s", tostring(key), tostring(value)))
    return value
end

--------------------------------------------------------------------

--- Checks if AutoDuty is currently running
--- @return boolean isRunning    true if AutoDuty is running, false otherwise
function AutoDutyIsRunning()
    local isRunning = IPC.AutoDuty.IsLooping() or false
    LogDebug(string.format("[MoLib] AutoDutyIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Checks whether AutoDuty is navigating
--- @return boolean isNavigating    true if AutoDuty is navigating, false otherwise
function AutoDutyIsNavigating()
    local isNavigating = IPC.AutoDuty.IsNavigating() or false
    LogDebug(string.format("[MoLib] AutoDutyIsNavigating: %s", tostring(isNavigating)))
    return isNavigating
end

--------------------------------------------------------------------

--- Checks if AutoDuty is currently stopped
--- @return boolean isStopped    true if AutoDuty is stopped, false otherwise
function AutoDutyIsStopped()
    local isStopped = IPC.AutoDuty.IsStopped() or false
    LogDebug(string.format("[MoLib] AutoDutyIsStopped: %s", tostring(isStopped)))
    return isStopped
end

--------------------------------------------------------------------

--- Checks whether AutoDuty is fully idle: not running, not navigating and stopped
--- @return boolean idle    true when AutoDuty is not running or navigating and reports stopped
function AutoDutyIsIdle()
    return not AutoDutyIsRunning() and not AutoDutyIsNavigating() and AutoDutyIsStopped()
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for AutoDuty via IPC
--- @param key string    the configuration key
--- @param value any     the configuration value
--- @return nil
function AutoDutySetConfig(key, value)
    LogDebug(string.format("[MoLib] AutoDutySetConfig: %s = %s", tostring(key), tostring(value)))
    IPC.AutoDuty.SetConfig(key, value)
end

--------------------------------------------------------------------

--- Applies a duty setting after saving the original value in caller state
--- @param previous table      original values keyed by setting name
--- @param key string          AutoDuty setting name
--- @param value string        requested value
--- @return boolean success    true when the setting matches
function AutoDutyApplySetting(previous, key, value)
    local current = AutoDutyGetConfig(key)
    if not current or current == "" or type(value) ~= "string" or value == "" then
        LogDebug(string.format("[MoLib] AutoDutyApplySetting: missing value for %s", key))
        return false
    end

    if current:lower() == value:lower() then
        return true
    end

    previous[key] = previous[key] or current
    AutoDutySetConfig(key, value)

    local applied = AutoDutyGetConfig(key)
    local success = applied ~= nil and applied:lower() == value:lower()
    LogDebug(string.format("[MoLib] AutoDutyApplySetting: %s -> %s", key, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Starts an AutoDuty run with the specified territory and parameters
--- @param territoryType number    the territory ID to run
--- @param loops number            the number of loops to run
--- @param bareMode boolean        whether to run in bare mode
--- @return nil
function AutoDutyRun(territoryType, loops, bareMode)
    LogDebug(string.format("[MoLib] AutoDutyRun: territoryType = %s, loops = %s, bareMode = %s", tostring(territoryType), tostring(loops), tostring(bareMode)))
    IPC.AutoDuty.Run(territoryType, loops, bareMode)
end

--------------------------------------------------------------------

--- Starts an AutoDuty run with the specified start flag
--- @param startFromZero boolean    whether to start from zero
--- @return nil
function AutoDutyStart(startFromZero)
    LogDebug(string.format("[MoLib] AutoDutyStart: startFromZero = %s", tostring(startFromZero)))
    IPC.AutoDuty.Start(startFromZero)
end

--------------------------------------------------------------------

--- Stops the AutoDuty run
--- @return nil
function AutoDutyStop()
    LogDebug(string.format("[MoLib] AutoDutyStop: stopped"))
    IPC.AutoDuty.Stop()
end

--------------------------------------------------------------------

--- Restores settings changed by the caller and retains failed restores
--- @param previous table      original values keyed by setting name
--- @return boolean success    true if every changed setting was restored
function AutoDutyRestoreSettings(previous)
    for key, value in pairs(previous) do
        AutoDutySetConfig(key, value)
        if AutoDutyGetConfig(key) == value then
            previous[key] = nil
        end
    end

    local success = next(previous) == nil
    LogDebug(string.format("[MoLib] AutoDutyRestoreSettings: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--================--
--    AutoHook    --
--================--

--- @class AutoHookFishingPresets
--- @field DefaultPreset { PresetName: string }         default fishing preset
--- @field CustomPresets { Count: integer }             collection of custom fishing presets
--- @field SelectedGuid string                          empty when no preset is selected
--- @field SelectedPreset { PresetName: string }|nil    selected fishing preset or nil when unavailable

--- Reads the fishing presets from the loaded AutoHook configuration
--- @return AutoHookFishingPresets|nil presets    live fishing presets or nil if the configuration cannot be read
function AutoHookGetFishingPresets()
    local configType = GetLoadedPluginType("AutoHook", "AutoHook.Presets.Config.Configuration")
    --- @cast configType +{ GetProperty: function }
    local property   = configType and configType:GetProperty("C")
    local config     = property and property.CanRead and property.GetMethod and property.GetMethod.IsStatic and property:GetValue(nil)
    local presets    = config and config.HookPresets
    if not presets then
        LogDebug("[MoLib] AutoHookGetFishingPresets: configuration unavailable")
        return nil
    end

    return presets
end

--------------------------------------------------------------------

--- Lists the default AutoHook fishing preset first, followed by custom presets in their original order
--- @return string[]|nil names    exact names including duplicates or nil if the list cannot be read in full
function AutoHookGetPresetNames()
    local presets = AutoHookGetFishingPresets()
    local default = presets and presets.DefaultPreset
    local custom  = presets and presets.CustomPresets
    if not default or type(default.PresetName) ~= "string" or not custom or not luanet or not luanet.each then
        LogDebug("[MoLib] AutoHookGetPresetNames: fishing presets unavailable")
        return nil
    end

    local names = { default.PresetName }

    for preset in luanet.each(custom) do
        if not preset or type(preset.PresetName) ~= "string" then
            LogDebug("[MoLib] AutoHookGetPresetNames: custom preset unavailable")
            return nil
        end

        table.insert(names, preset.PresetName)
    end

    if custom.Count and #names - 1 ~= custom.Count then
        LogDebug("[MoLib] AutoHookGetPresetNames: incomplete preset list")
        return nil
    end

    LogDebug(string.format("[MoLib] AutoHookGetPresetNames: names -> %d", #names))
    return names
end

--------------------------------------------------------------------

--- Reads the selected fishing preset from the loaded AutoHook configuration
--- @return string|nil name    preset name, an empty string if none is selected or nil if the selection cannot be read
function AutoHookGetSelectedPreset()
    local presets  = AutoHookGetFishingPresets()
    local selected = presets and presets.SelectedGuid
    if not presets or type(selected) ~= "string" then
        LogDebug("[MoLib] AutoHookGetSelectedPreset: selection unavailable")
        return nil
    end

    if selected == "" then
        LogDebug("[MoLib] AutoHookGetSelectedPreset: selected -> none")
        return ""
    end

    local preset = presets.SelectedPreset
    local name   = preset and preset.PresetName
    if type(name) ~= "string" or not name:find("%S") then
        LogDebug("[MoLib] AutoHookGetSelectedPreset: selected preset unavailable")
        return nil
    end

    LogDebug(string.format("[MoLib] AutoHookGetSelectedPreset: selected -> %s", name))
    return name
end

--------------------------------------------------------------------

--- Counts exact name matches among the default and custom AutoHook fishing presets
--- @param name string           case-sensitive preset name including any surrounding spaces
--- @return integer|nil count    number of matches, 0 for none or nil if the name or presets cannot be read
function AutoHookCountPresets(name)
    if type(name) ~= "string" then
        LogDebug("[MoLib] AutoHookCountPresets: invalid preset name")
        return nil
    end

    local names = AutoHookGetPresetNames()
    if not names then
        LogDebug("[MoLib] AutoHookCountPresets: fishing presets unavailable")
        return nil
    end

    local count = 0

    for _, presetName in ipairs(names) do
        if presetName == name then
            count = count + 1
        end
    end

    LogDebug(string.format("[MoLib] AutoHookCountPresets: matches -> %d", count))
    return count
end

--------------------------------------------------------------------

--- Reads whether AutoHook is enabled
--- @return boolean|nil enabled    true when enabled, false when disabled or nil if the state is unavailable
function AutoHookIsEnabled()
    local enabled = CallIpc("AutoHook.GetPluginState", { "bool" })
    LogDebug(string.format("[MoLib] AutoHookIsEnabled: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Sets the AutoHook plugin to use a specific preset
--- @param presetName string    the name of the preset to set
--- @return nil
function SetAutoHookPreset(presetName)
    LogDebug(string.format("[MoLib] SetAutoHookPreset: %s", tostring(presetName)))
    IPC.AutoHook.SetPreset(presetName)
end

--------------------------------------------------------------------

--- Creates and selects an anonymous AutoHook preset from an exported preset string
--- @param preset string    the exported AutoHook preset string
--- @return nil
function SetAutoHookAnonymousPreset(preset)
    LogDebug(string.format("[MoLib] SetAutoHookAnonymousPreset: selected %s", tostring(preset)))
    IPC.AutoHook.CreateAndSelectAnonymousPreset(preset)
end

--------------------------------------------------------------------

--- Requests fishing through the AutoHook action gate
--- @return boolean sent    true when sent, the caller must confirm fishing
function AutoHookStartFishing()
    local sent = CallIpcAction("AutoHook.StartFishing", { "object" })
    LogDebug(string.format("[MoLib] AutoHookStartFishing: %s", tostring(sent)))
    return sent
end

--------------------------------------------------------------------

--- Sets the AutoHook plugin state
--- @param state boolean    the desired plugin state (true to enable, false to disable)
--- @return nil
function SetAutoHookState(state)
    LogDebug(string.format("[MoLib] SetAutoHookState: %s", tostring(state)))
    IPC.AutoHook.SetPluginState(state)
end

--------------------------------------------------------------------

--- Disables AutoHook if enabled and records whether to restore it
--- @param state table        caller state with a wasEnabled flag
--- @param timeout number?    [optional] seconds to wait (default 30), nonpositive values check once
--- @param poll number?       [optional] seconds between checks (default 0.2)
--- @return nil
--- @overload fun(state: table)
--- @overload fun(state: table, timeout: number)
function AutoHookDisable(state, timeout, poll)
    if AutoHookIsEnabled() ~= true then
        LogDebug("[MoLib] AutoHookDisable: not enabled -> skipped")
        return
    end

    state.wasEnabled = true
    SetAutoHookState(false)

    local deadline = os.time() + (timeout or 30)
    local delay    = poll and poll > 0 and poll or 0.2
    while AutoHookIsEnabled() ~= false do
        local remaining = deadline - os.time()
        if remaining <= 0 then
            LogDebug("[MoLib] AutoHookDisable: waiting for disabled state -> timed out")
            return
        end

        Wait(math.min(delay, remaining))
        if os.time() > deadline then
            LogDebug("[MoLib] AutoHookDisable: waiting for disabled state -> timed out")
            return
        end
    end

    LogDebug("[MoLib] AutoHookDisable: disabled state -> confirmed")
end

--------------------------------------------------------------------

--- Restores AutoHook if the caller disabled it
--- @param state table    caller state with a wasEnabled flag
--- @return nil
function AutoHookRestore(state)
    if state.wasEnabled then
        state.wasEnabled = false
        SetAutoHookState(true)
        LogDebug("[MoLib] AutoHookRestore: enable request -> sent")
    else
        LogDebug("[MoLib] AutoHookRestore: restoration not needed -> skipped")
    end
end

--------------------------------------------------------------------

--- Deletes all anonymous AutoHook presets
--- @return nil
function ClearAutoHookAnonymousPresets()
    LogDebug("[MoLib] ClearAutoHookAnonymousPresets: cleared AutoHook anonymous presets")
    IPC.AutoHook.DeleteAllAnonymousPresets()
end

--------------------------------------------------------------------

--====================--
--    AutoRetainer    --
--====================--

--- Checks whether AutoRetainer is processing tasks
--- @return boolean busy    true while AutoRetainer is busy, false otherwise
function ARIsBusy()
    local busy = IPC.AutoRetainer.IsBusy()
    LogDebug(string.format("[MoLib] ARIsBusy: %s", tostring(busy)))
    return busy
end

--------------------------------------------------------------------

--- Checks whether any retainers are waiting for processing on the current character
--- @return boolean hasRetainers    true if any retainers are waiting, false otherwise
function ARRetainersWaitingToBeProcessed()
    local hasRetainers = IPC.AutoRetainer.AreAnyRetainersAvailableForCurrentChara()
    LogDebug(string.format("[MoLib] ARRetainersWaitingToBeProcessed: retainers waiting to be processed: %s", tostring(hasRetainers)))
    return hasRetainers
end

--------------------------------------------------------------------

--- Starts pending ventures at a retainer list opened by the caller and confirms completion
--- @param timeout number?     [optional] seconds for the entire visit (default 300), nonpositive values fail
--- @return boolean success    true after processing and leaving the bell, false on failure
--- @overload fun(): boolean
function ARProcessAtBell(timeout)
    timeout        = timeout or 300
    local deadline = os.time() + timeout
    if timeout <= 0 or not WaitUntil(function() return IsAddonReady("RetainerList") or ARIsBusy() == true end, math.min(timeout, 10)) then
        LogDebug("[MoLib] ARProcessAtBell: no retainer session detected")
        return false
    end

    if IsAddonReady("RetainerList") and ARIsBusy() == false and ARRetainersWaitingToBeProcessed() == true and os.time() < deadline then
        Execute("/ays e")
    end

    local success = WaitForAR(true, deadline - os.time(), true)
    LogDebug(string.format("[MoLib] ARProcessAtBell: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--===============--
--    BossMod    --
--===============--

--- Checks whether BossMod AI is enabled
--- @return boolean|nil enabled    true when enabled, false when disabled or nil if unavailable
function BossModIsAIEnabled()
    local enabled = CallIpc("BossMod.AI.IsEnabled", { "bool" })
    LogDebug(string.format("[MoLib] BossModIsAIEnabled: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Reads or writes a boolean AI setting using the configuration gate shared by both BossMod versions
--- @param field string            AIConfig field name
--- @param value boolean?          [optional] value to write, nil reads the current setting
--- @return boolean|nil current    value read from the plugin or nil when unavailable
--- @overload fun(field: string): boolean|nil
function BossModAIConfig(field, value)
    if type(field) ~= "string" or not field:match("^%a+$") or (value ~= nil and type(value) ~= "boolean") then
        LogDebug("[MoLib] BossModAIConfig: invalid setting")
        return nil
    end

    local listType = Type.GetType("System.Collections.Generic.List`1[System.String]")
    if not listType then
        LogDebug("[MoLib] BossModAIConfig: string list type unavailable")
        return nil
    end

    local args  = Activator.CreateInstance(listType)
    local types = { "System.Object", "bool", "System.Object" }
    args:Add("AIConfig")
    args:Add(field)
    if value ~= nil then
        args:Add(tostring(value))
        CallIpc("BossMod.Configuration", types, args, true)
        args:RemoveAt(2)
    end

    local result = CallIpc("BossMod.Configuration", types, args, false)
    local text   = tostring(result):lower():match('^%s*%[%s*"(%a+)"%s*%]')
    if text == "true" or text == "false" then
        LogDebug(string.format("[MoLib] BossModAIConfig: %s -> %s", field, text))
        return text == "true"
    end

    LogDebug(string.format("[MoLib] BossModAIConfig: %s unavailable", field))
    return nil
end

--------------------------------------------------------------------

--- Reads the active BossMod rotation preset
--- @return string|nil name    active preset name or nil if absent or unavailable
function BossModGetPreset()
    local name = CallIpc("BossMod.Presets.GetActive", { "string" })
    LogDebug(string.format("[MoLib] BossModGetPreset: %s", tostring(name)))
    return name
end

--------------------------------------------------------------------

--- Requests BossMod AI and waits for confirmation
--- @param enabled boolean     desired AI state
--- @param timeout number?     [optional] seconds to wait (default 3), nonpositive values only check
--- @return boolean success    true when confirmed, false otherwise
--- @overload fun(enabled: boolean): boolean
function BossModEnableAI(enabled, timeout)
    local current = BossModIsAIEnabled()
    if current == nil or type(enabled) ~= "boolean" then
        return false
    end

    if current == enabled or (timeout or 3) <= 0 then
        return current == enabled
    end

    if BossModAIConfig("Enabled", enabled) == nil and BossModIsAIEnabled() ~= enabled then
        Execute(enabled and "/vbmai on" or "/vbmai off")
    end

    local success = WaitUntil(function() return BossModIsAIEnabled() == enabled end, timeout or 3, 0.1)
    LogDebug(string.format("[MoLib] BossModEnableAI: %s -> %s", tostring(enabled), tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Applies supported AI flags and restores only the flags changed by this run
--- @param state table              previous AI flags saved for this run
--- @param plugin string            VBM for BossMod or BMR for BossModReborn
--- @param enabled boolean          true applies flags, false restores them
--- @param outsideCombat boolean    also follow outside combat with BossModReborn
--- @param forbidActions boolean    prevent BossMod from issuing actions
--- @return boolean success         true when every requested change is confirmed, false otherwise
function BossModFollowSettings(state, plugin, enabled, outsideCombat, forbidActions)
    local flags = {}
    if plugin == "BMR" then
        flags = { "FollowTarget", "FollowDuringCombat" }
        if outsideCombat then
            flags[#flags + 1] = "FollowOutOfCombat"
        end
    elseif plugin == "VBM" and forbidActions then
        flags = { "ForbidActions" }
    end

    local success = true
    for _, field in ipairs(flags) do
        if enabled then
            local current = BossModAIConfig(field)
            if current == false then
                state[field] = current
                if BossModAIConfig(field, true) ~= true then
                    success = false
                end
            elseif current == nil then
                success = false
            end
        elseif state[field] ~= nil then
            if BossModAIConfig(field, state[field]) == state[field] then
                state[field] = nil
            else
                success = false
            end
        end
    end

    LogDebug(string.format("[MoLib] BossModFollowSettings: %s -> %s", plugin, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Selects a BossMod rotation preset or clears the active preset
--- @param name string?        [optional] preset name, nil clears the active preset
--- @return boolean success    true when BossMod accepts the change, false otherwise
--- @overload fun(): boolean
function BossModSetPreset(name)
    local success
    if name == nil then
        success = CallIpc("BossMod.Presets.ClearActive", { "bool" })
    elseif type(name) == "string" and name:find("%S") and not name:find("%c") then
        success = CallIpc("BossMod.Presets.SetActive", { "string", "bool" }, name)
    end

    LogDebug(string.format("[MoLib] BossModSetPreset: %s -> %s", tostring(name), tostring(success)))
    return success == true
end

--------------------------------------------------------------------

--=====================--
--    BossModReborn    --
--=====================--

--- Checks for active BossModReborn AI including when standing still
--- @return boolean|nil enabled    true if following, false when idle, nil if unavailable
function BossModRebornIsAIEnabled()
    local manager  = GetLoadedPluginType("BossModReborn", "BossMod.AI.AIManager")
    local instance = manager and manager:GetField("Instance")
    local behavior = manager and manager:GetField("Beh")
    local current  = instance and instance:GetValue(nil)
    if not current or not behavior then
        LogDebug("[MoLib] BossModRebornIsAIEnabled: manager unavailable")
        return nil
    end

    local enabled = behavior:GetValue(current) ~= nil
    LogDebug(string.format("[MoLib] BossModRebornIsAIEnabled: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Reads the maximum target distance for the current BossModReborn role
--- @return number|nil distance    maximum distance in yalms or nil if unavailable
--- @return string|nil role        role used for the reading or nil if unavailable
function BossModRebornGetDistance()
    local manager = GetLoadedPluginType("BossModReborn", "BossMod.AI.AIManager")
    local enum    = luanet and luanet.import_type and luanet.import_type("System.Enum")
    local flags   = enum and luanet.import_type("System.Reflection.BindingFlags")
    local job     = Player.Job
    if not manager or not enum or not flags or not job then
        LogDebug("[MoLib] BossModRebornGetDistance: role or configuration unavailable")
        return nil
    end

    local binding = enum.Parse(luanet.ctype(flags), "Static,NonPublic")
    local field   = manager:GetField("_config", binding)
    local config  = field and field:GetValue(nil)
    local ranges  = config and config.DistanceThresholds
    local role    = job.IsTank and "Tank" or job.IsHealer and "Healer" or job.IsMeleeDPS and "Melee" or "Ranged"
    local range   = ranges and ranges[role]
    local maximum = range and tonumber(range.Maximum)
    LogDebug(string.format("[MoLib] BossModRebornGetDistance: %s -> %s", role, tostring(maximum)))
    return maximum, role
end

--------------------------------------------------------------------

--- Reads the current AI preset in BossModReborn
--- @return string|nil name    selected preset name or nil if absent or unavailable
function BossModRebornGetPreset()
    local name = CallIpc("BossMod.AI.GetPreset", { "string" })
    LogDebug(string.format("[MoLib] BossModRebornGetPreset: %s", tostring(name)))
    return name
end

--------------------------------------------------------------------

--- Requests BossModReborn AI and verifies the active behavior
--- @param enabled boolean     desired AI state
--- @param timeout number?     [optional] seconds to wait (default 3), nonpositive values only check
--- @return boolean success    true when confirmed, false otherwise
--- @overload fun(enabled: boolean): boolean
function BossModRebornEnableAI(enabled, timeout)
    local current = BossModRebornIsAIEnabled()
    if current == nil or type(enabled) ~= "boolean" then
        LogDebug("[MoLib] BossModRebornEnableAI: state unavailable")
        return false
    end

    if current == enabled or (timeout or 3) <= 0 then
        return current == enabled
    end

    if enabled then
        local name = BossModRebornGetPreset()
        if type(name) == "string" and name:upper():match("^%s*AI%([TMR]%)%s*$") then
            Execute("/bmrai setpresetname null")
        end
    end

    Execute(enabled and "/bmrai on" or "/bmrai off")
    local success = WaitUntil(function() return BossModRebornIsAIEnabled() == enabled end, timeout or 3, 0.1)
    LogDebug(string.format("[MoLib] BossModRebornEnableAI: %s -> %s", tostring(enabled), tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Tracks confirmed BossModReborn AI changes and pending cleanup in caller state
--- @param state table         caller state with ai and aiPending fields
--- @param enabled boolean     desired AI state
--- @param delay number        settling delay in seconds after a change
--- @param timeout number?     [optional] seconds to confirm (default 3), nonpositive values only check
--- @return boolean success    true if confirmed or no change is needed
--- @overload fun(state: table, enabled: boolean, delay: number): boolean
function BossModRebornSetAIWithState(state, enabled, delay, timeout)
    if type(enabled) ~= "boolean" then
        LogDebug("[MoLib] BossModRebornSetAIWithState: invalid state")
        return false
    end

    if state.ai == enabled and not state.aiPending then
        return true
    end

    if enabled and not state.aiPending and BossModRebornIsAIEnabled() ~= false then
        LogDebug("[MoLib] BossModRebornSetAIWithState: AI unavailable or already active")
        return false
    end

    state.aiPending = true
    if not BossModRebornEnableAI(enabled, timeout) then
        LogDebug("[MoLib] BossModRebornSetAIWithState: state unconfirmed")
        return false
    end

    state.ai        = enabled
    state.aiPending = false
    Wait(delay)
    return true
end

--------------------------------------------------------------------

--- Changes the maximum target distance only for the expected BossModReborn role
--- @param distance number     desired maximum in yalms
--- @param role string?        [optional] expected role, defaults to the current role
--- @param timeout number?     [optional] seconds to wait (default 3), nonpositive values only check
--- @return boolean success    true if confirmed, false otherwise
--- @overload fun(distance: number): boolean
--- @overload fun(distance: number, role: string): boolean
function BossModRebornSetDistance(distance, role, timeout)
    local value           = tonumber(distance)
    local current, active = BossModRebornGetDistance()
    if not current or (role and role ~= active) or not value or value < 0 or value > 30 or value ~= value then
        LogDebug("[MoLib] BossModRebornSetDistance: unavailable role or invalid distance")
        return false
    end

    if current == value or (timeout or 3) <= 0 then
        return current == value
    end

    Execute("/bmrai maxdistancetarget " .. value)
    local success = WaitUntil(function()
        local result, observed = BossModRebornGetDistance()
        return active == observed and result and math.abs(result - value) < 0.001
    end, timeout or 3, 0.1)

    LogDebug(string.format("[MoLib] BossModRebornSetDistance: %s -> %s", tostring(value), tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Requests a BossModReborn AI preset and checks the selection
--- @param name string?        [optional] preset name, nil clears the active preset
--- @return boolean success    true when the requested selection is active, false otherwise
--- @overload fun(): boolean
function BossModRebornSetPreset(name)
    if name ~= nil and (type(name) ~= "string" or not name:find("%S") or name:find("%c")) then
        LogDebug("[MoLib] BossModRebornSetPreset: invalid name")
        return false
    end

    if not IsIpcReady("BossMod.AI.GetPreset", { "string" }) or not CallIpcAction("BossMod.AI.SetPreset", { "string" }, name or "") then
        LogDebug("[MoLib] BossModRebornSetPreset: preset IPC unavailable")
        return false
    end

    local current = BossModRebornGetPreset()
    local success = current == (name or "")
    LogDebug(string.format("[MoLib] BossModRebornSetPreset: %s -> %s", tostring(name), tostring(success)))
    return success
end

--------------------------------------------------------------------

--============--
--    BoZo    --
--============--

--- Gets a configuration value from BoZo via IPC
--- @param key string       the configuration key
--- @return string value    the configuration value, or an empty string for an unknown key
function BoZoGetConfig(key)
    local value = CallIpc("BoZo.GetConfig", { "string", "string" }, key) or ""
    LogDebug(string.format("[MoLib] BoZoGetConfig: %s = %s", tostring(key), value))
    return value
end

--------------------------------------------------------------------

--- Checks if a BoZo run is going
--- @return boolean isRunning    true if a run is going, false otherwise
function BoZoIsRunning()
    local isRunning = CallIpc("BoZo.IsRunning", { "bool" }) == true
    LogDebug(string.format("[MoLib] BoZoIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Retrieves the current BoZo activity or last stop reason
--- @return string status    the status line, or an empty string when BoZo is not loaded
function BoZoStatus()
    local status = CallIpc("BoZo.Status", { "string" }) or ""
    LogDebug(string.format("[MoLib] BoZoStatus: %s", status))
    return status
end

--------------------------------------------------------------------

--- Retrieves why the last BoZo run stopped, or why a start was refused
--- @return string reason    the reason, or an empty string while running and before any run
function BoZoStopReason()
    local reason = CallIpc("BoZo.StopReason", { "string" }) or ""
    LogDebug(string.format("[MoLib] BoZoStopReason: %s", reason))
    return reason
end

--------------------------------------------------------------------

--- Retrieves the BoZo state name
--- @return string state    the state name, Idle when stopped, or an empty string when BoZo is not loaded
function BoZoGetState()
    local state = CallIpc("BoZo.GetState", { "string" }) or ""
    LogDebug(string.format("[MoLib] BoZoGetState: %s", state))
    return state
end

--------------------------------------------------------------------

--- Reads the BoZo completion flag
--- @return boolean completed    always false for continuous foray runs
function BoZoCompleted()
    local completed = CallIpc("BoZo.Completed", { "bool" }) == true
    LogDebug(string.format("[MoLib] BoZoCompleted: %s", tostring(completed)))
    return completed
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for BoZo via IPC
--- @param key string          the configuration key, e.g. Rotation, DodgeAi
--- @param value any           the configuration value, e.g. BossModReborn
--- @return boolean success    true if BoZo accepted the value, false if it was refused or BoZo is running
function BoZoConfig(key, value)
    local text    = (math.type(value) == "float" and value == math.floor(value)) and string.format("%d", value) or ToCleanString(value)
    local success = CallIpc("BoZo.SetConfig", { "string", "string", "bool" }, key, text) == true
    LogDebug(string.format("[MoLib] BoZoConfig: %s = %s -> %s", tostring(key), text, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Starts a BoZo run
--- @return boolean success    true if the run started, false if refused (see BoZoStatus)
function BoZoStart()
    local success = CallIpc("BoZo.Start", { "bool" }) == true
    LogDebug(string.format("[MoLib] BoZoStart: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Stops the BoZo run
--- @return boolean success    true if a run was stopped, false if nothing was running
function BoZoStop()
    local success = CallIpc("BoZo.Stop", { "bool" }) == true
    LogDebug(string.format("[MoLib] BoZoStop: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Waits until BoZo is loaded and its IPC is registered, e.g. after its collection was enabled
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if IPC was registered within the timeout, false if timed out
--- @overload fun(): boolean
function WaitForBoZo(timeout)
    return WaitForIpc("BoZo.IsRunning", { "bool" }, timeout)
end

--------------------------------------------------------------------

--============--
--    CaZo    --
--============--

--- Gets a configuration value from CaZo via IPC
--- @param key string       the configuration key
--- @return string value    the configuration value, or an empty string for an unknown key
function CaZoGetConfig(key)
    local value = CallIpc("CaZo.GetConfig", { "string", "string" }, key) or ""
    LogDebug(string.format("[MoLib] CaZoGetConfig: %s = %s", tostring(key), value))
    return value
end

--------------------------------------------------------------------

--- Checks if a CaZo run is going
--- @return boolean isRunning    true if a run is going, false otherwise
function CaZoIsRunning()
    local isRunning = CallIpc("CaZo.IsRunning", { "bool" }) == true
    LogDebug(string.format("[MoLib] CaZoIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Retrieves the CaZo status line, as its window shows it
--- @return string status    the status line, or an empty string when CaZo is not loaded
function CaZoStatus()
    local status = CallIpc("CaZo.Status", { "string" }) or ""
    LogDebug(string.format("[MoLib] CaZoStatus: %s", status))
    return status
end

--------------------------------------------------------------------

--- Retrieves why the last CaZo run stopped, or why a start was refused
--- @return string reason    the reason, or an empty string while running and before any run
function CaZoStopReason()
    local reason = CallIpc("CaZo.StopReason", { "string" }) or ""
    LogDebug(string.format("[MoLib] CaZoStopReason: %s", reason))
    return reason
end

--------------------------------------------------------------------

--- Retrieves the CaZo state name
--- @return string state    the state name, Idle when stopped, or an empty string when CaZo is not loaded
function CaZoGetState()
    local state = CallIpc("CaZo.GetState", { "string" }) or ""
    LogDebug(string.format("[MoLib] CaZoGetState: %s", state))
    return state
end

--------------------------------------------------------------------

--- Checks if the last CaZo run ended with every board asked for played
--- @return boolean completed    true if the run completed, false if it failed or was stopped
function CaZoCompleted()
    local completed = CallIpc("CaZo.Completed", { "bool" }) == true
    LogDebug(string.format("[MoLib] CaZoCompleted: %s", tostring(completed)))
    return completed
end

--------------------------------------------------------------------

--- Retrieves how many boards the Crucible entrance lists
--- @return number count    the number of boards, or 0 when CaZo is not loaded
function CaZoBoardCount()
    local count = CallIpc("CaZo.BoardCount", { "int" }) or 0
    LogDebug(string.format("[MoLib] CaZoBoardCount: %d", count))
    return count
end

--------------------------------------------------------------------

--- Retrieves the name of a board by its place in the entrance list
--- @param position number    the place of the board in the list, from 1
--- @return string name       the name of the board, or an empty string past the end
function CaZoBoardName(position)
    local name = CallIpc("CaZo.BoardName", { "int", "string" }, position) or ""
    LogDebug(string.format("[MoLib] CaZoBoardName: %s -> %s", tostring(position), name))
    return name
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for CaZo via IPC
--- @param key string          the configuration key, e.g. Board, Runs, Team, CrucibleMode, Rotation, DodgeAi
--- @param value any           the configuration value, e.g. 1, Farming, Standard
--- @return boolean success    true if CaZo accepted the value, false if it was refused or CaZo is running
function CaZoConfig(key, value)
    local text    = (math.type(value) == "float" and value == math.floor(value)) and string.format("%d", value) or ToCleanString(value)
    local success = CallIpc("CaZo.SetConfig", { "string", "string", "bool" }, key, text) == true
    LogDebug(string.format("[MoLib] CaZoConfig: %s = %s -> %s", tostring(key), text, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Starts a CaZo run of the configured number of boards
--- @return boolean success    true if the run started, false if refused (see CaZoStatus)
function CaZoStart()
    local success = CallIpc("CaZo.Start", { "bool" }) == true
    LogDebug(string.format("[MoLib] CaZoStart: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Stops the CaZo run
--- @return boolean success    true if a run was stopped, false if nothing was running
function CaZoStop()
    local success = CallIpc("CaZo.Stop", { "bool" }) == true
    LogDebug(string.format("[MoLib] CaZoStop: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Waits until CaZo is loaded and its IPC is registered, e.g. after its collection was enabled
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if IPC was registered within the timeout, false if timed out
--- @overload fun(): boolean
function WaitForCaZo(timeout)
    return WaitForIpc("CaZo.IsRunning", { "bool" }, timeout)
end

--------------------------------------------------------------------

--============--
--    DeDo    --
--============--

--- Gets a configuration value from DeDo via IPC
--- @param key string       the configuration key
--- @return string value    the configuration value, or an empty string for an unknown key
function DeDoGetConfig(key)
    local value = CallIpc("DeDo.GetConfig", { "string", "string" }, key) or ""
    LogDebug(string.format("[MoLib] DeDoGetConfig: %s = %s", tostring(key), value))
    return value
end

--------------------------------------------------------------------

--- Checks if a DeDo run is going
--- @return boolean isRunning    true if a run is going, false otherwise
function DeDoIsRunning()
    local isRunning = CallIpc("DeDo.IsRunning", { "bool" }) == true
    LogDebug(string.format("[MoLib] DeDoIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Retrieves the current DeDo activity or last stop reason
--- @return string status    the status line, or an empty string when DeDo is not loaded
function DeDoStatus()
    local status = CallIpc("DeDo.Status", { "string" }) or ""
    LogDebug(string.format("[MoLib] DeDoStatus: %s", status))
    return status
end

--------------------------------------------------------------------

--- Retrieves the DeDo state name
--- @return string state    the state name, Idle when stopped, or an empty string when DeDo is not loaded
function DeDoGetState()
    local state = CallIpc("DeDo.GetState", { "string" }) or ""
    LogDebug(string.format("[MoLib] DeDoGetState: %s", state))
    return state
end

--------------------------------------------------------------------

--- Retrieves why the last DeDo run stopped, or why a start was refused
--- @return string reason    the reason, or an empty string while running and before any run
function DeDoStopReason()
    local reason = CallIpc("DeDo.StopReason", { "string" }) or ""
    LogDebug(string.format("[MoLib] DeDoStopReason: %s", reason))
    return reason
end

--------------------------------------------------------------------

--- Checks if the last DeDo run stopped done as asked, out after its last floor
--- @return boolean completed    true if the run completed, false if it failed or was stopped
function DeDoCompleted()
    local completed = CallIpc("DeDo.Completed", { "bool" }) == true
    LogDebug(string.format("[MoLib] DeDoCompleted: %s", tostring(completed)))
    return completed
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for DeDo via IPC
--- @param key string          the configuration key, e.g. Dungeon or PilgrimsTraverse.LastFloor
--- @param value any           the configuration value, e.g. PilgrimsTraverse, 70, AtStart, Once
--- @return boolean success    true if DeDo accepted the value, false if it was refused or DeDo is running
function DeDoConfig(key, value)
    local text    = (math.type(value) == "float" and value == math.floor(value)) and string.format("%d", value) or ToCleanString(value)
    local success = CallIpc("DeDo.SetConfig", { "string", "string", "bool" }, key, text) == true
    LogDebug(string.format("[MoLib] DeDoConfig: %s = %s -> %s", tostring(key), text, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Starts a DeDo run with the configured plan
--- @return boolean success    true if the run started, false if refused (see DeDoStopReason)
function DeDoStart()
    local success = CallIpc("DeDo.Start", { "bool" }) == true
    LogDebug(string.format("[MoLib] DeDoStart: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Stops the DeDo run
--- @return boolean success    true if a run was stopped, false if nothing was running
function DeDoStop()
    local success = CallIpc("DeDo.Stop", { "bool" }) == true
    LogDebug(string.format("[MoLib] DeDoStop: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Waits until DeDo is loaded and its IPC is registered, e.g. after its collection was enabled
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if IPC was registered within the timeout, false if timed out
--- @overload fun(): boolean
function WaitForDeDo(timeout)
    return WaitForIpc("DeDo.IsRunning", { "bool" }, timeout)
end

--------------------------------------------------------------------

--===========--
--    ICE    --
--===========--

--- Reads the ICE scheduler state
--- @return boolean|nil running    true while running, false while idle or nil when unavailable
function IceIsRunning()
    local running = CallIpc("ICE.IsRunning", { "bool" })
    LogDebug(string.format("[MoLib] IceIsRunning: %s", tostring(running)))
    return running
end

--------------------------------------------------------------------

--- Starts ICE only from idle and records ownership before invoking the enable action
--- @param state table        caller state with a started flag
--- @param timeout number?    [optional] seconds to wait (default 10), nonpositive values refuse to start
--- @return boolean ready     true when the owned scheduler is running, false otherwise
--- @overload fun(state: table): boolean
function IceStart(state, timeout)
    timeout = timeout or 10
    if timeout <= 0 then
        LogDebug("[MoLib] IceStart: no time available")
        return false
    end

    local running = IceIsRunning()
    if running == nil or (running and not state.started) then
        LogDebug("[MoLib] IceStart: scheduler unavailable or already in use")
        return false
    end

    if running then
        LogDebug("[MoLib] IceStart: owned scheduler already running")
        return true
    end

    state.started = true
    if not CallIpcAction("ICE.Enable", { "object" }) then
        state.started = false
        LogDebug("[MoLib] IceStart: enable action unavailable")
        return false
    end

    local ready = WaitUntil(function() return IceIsRunning() == true end, timeout)
    LogDebug(string.format("[MoLib] IceStart: running -> %s", tostring(ready)))
    return ready
end

--------------------------------------------------------------------

--- Stops only an owned ICE session and retains ownership until idle is confirmed
--- @param state table        caller state passed to IceStart
--- @param timeout number?    [optional] seconds to wait (default 10), nonpositive values check idle only
--- @return boolean idle      true when the scheduler is idle, false otherwise
--- @overload fun(state: table): boolean
function IceStop(state, timeout)
    local running = IceIsRunning()
    if running == false then
        state.started = false
        LogDebug("[MoLib] IceStop: already idle")
        return true
    end

    if not running or not state.started or (timeout or 10) <= 0 then
        LogDebug("[MoLib] IceStop: scheduler unavailable, unowned or no time available")
        return false
    end

    if not CallIpcAction("ICE.Disable", { "object" }) then
        LogDebug("[MoLib] IceStop: disable action unavailable")
        return false
    end

    if not WaitUntil(function() return IceIsRunning() == false end, timeout or 10) then
        LogDebug("[MoLib] IceStop: could not confirm shutdown")
        return false
    end

    state.started = false
    LogDebug("[MoLib] IceStop: stopped")
    return true
end

--------------------------------------------------------------------

--==================--
--    Lifestream    --
--==================--

--- Checks whether Lifestream is currently busy performing a teleport or other action
--- @return boolean busy    true if Lifestream is busy, false otherwise
function LifestreamIsBusy()
    local busy = IPC.Lifestream.IsBusy()
    LogDebug(string.format("[MoLib] LifestreamIsBusy: %s", tostring(busy)))
    return busy
end

--------------------------------------------------------------------

--- Executes a Lifestream command and waits for the plugin and player to become idle
--- Chains an existing OnCleanup to cancel the submitted trip while waiting
--- @param command string      the Lifestream command to execute
--- @param timeout number?     [optional] timeout in seconds (default 300)
--- @return boolean success    true when idle, false if busy, empty or timed out
--- @overload fun(command: string): boolean
function Lifestream(command, timeout)
    if not command or command == "" then
        LogDebug("[MoLib] Lifestream: no command provided")
        return false
    end

    if LifestreamIsBusy() then
        LogDebug("[MoLib] Lifestream: another trip is active")
        return false
    end

    LogDebug(string.format("[MoLib] Lifestream: executing %s", command))
    local previous = OnCleanup
    local function cleanup()
        OnCleanup = previous
        if LifestreamIsBusy() then
            LifestreamAbort()
        end

        if previous then
            previous()
        end
    end

    if previous then
        OnCleanup = cleanup
    end

    IPC.Lifestream.ExecuteCommand(command)
    local ready = WaitForLifestream(timeout, true)
    if OnCleanup == cleanup then
        OnCleanup = previous
    end

    return ready
end

--------------------------------------------------------------------

--- Executes a Lifestream Aethernet teleport and waits for completion
--- @param destination string    the Aethernet destination
--- @param timeout number?       [optional] timeout in seconds (default 300)
--- @return boolean success      true if accepted and idle before timeout, false otherwise
--- @overload fun(destination: string): boolean
function LifestreamAethernet(destination, timeout)
    if not destination or destination == "" then
        LogDebug("[MoLib] LifestreamAethernet: no destination provided")
        return false
    end

    if LifestreamIsBusy() then
        LogDebug("[MoLib] LifestreamAethernet: another trip is active")
        return false
    end

    LogDebug(string.format("[MoLib] LifestreamAethernet: teleporting to %s", destination))
    if not IPC.Lifestream.AethernetTeleport(destination) then
        return false
    end

    return WaitForLifestream(timeout, true)
end

--------------------------------------------------------------------

--- Cancels the current Lifestream operation
--- @return nil
function LifestreamAbort()
    LogDebug("[MoLib] LifestreamAbort: cancelling the current operation")
    IPC.Lifestream.Abort()
end

--------------------------------------------------------------------

--- Waits until Lifestream is idle and the player is available
--- @param timeout number?            [optional] timeout in seconds (default 300)
--- @param abortOnTimeout boolean?    [optional] cancel only a trip started by the caller (default false)
--- @return boolean success           true when ready, false if timed out
--- @overload fun(): boolean
--- @overload fun(timeout: number): boolean
function WaitForLifestream(timeout, abortOnTimeout)
    timeout        = timeout or 300
    local deadline = os.time() + timeout
    LogDebug(string.format("[MoLib] WaitForLifestream: waiting up to %gs", timeout))
    Wait(0.1)

    repeat
        Wait(0.1)
        if not LifestreamIsBusy() and IsPlayerAvailable() then
            return true
        end
    until os.time() >= deadline

    if abortOnTimeout and LifestreamIsBusy() then
        LifestreamAbort()
    end

    LogDebug(string.format("[MoLib] WaitForLifestream: timed out after %gs", timeout))
    return false
end

--------------------------------------------------------------------

--============--
--    PvPo    --
--============--

--- Gets a configuration value from PvPo via IPC
--- @param key string       the configuration key
--- @return string value    the configuration value, or an empty string for an unknown key
function PvPoGetConfig(key)
    local value = CallIpc("PvPo.GetConfig", { "string", "string" }, key) or ""
    LogDebug(string.format("[MoLib] PvPoGetConfig: %s = %s", tostring(key), value))
    return value
end

--------------------------------------------------------------------

--- Checks whether PvPo is running manually or through IPC
--- @return boolean? isRunning    true while active, false when idle, nil if unavailable
function PvPoIsRunning()
    return CallIpc("PvPo.IsRunning", { "bool" })
end

--------------------------------------------------------------------

--- Retrieves the current PvPo activity or last stop reason
--- @return string status    the status line, or an empty string when PvPo is not loaded
function PvPoStatus()
    local status = CallIpc("PvPo.Status", { "string" }) or ""
    LogDebug(string.format("[MoLib] PvPoStatus: %s", status))
    return status
end

--------------------------------------------------------------------

--- Retrieves why the last PvPo run stopped, or why a start was refused
--- @return string reason    the reason, or an empty string while running and before any run
function PvPoStopReason()
    local reason = CallIpc("PvPo.StopReason", { "string" }) or ""
    LogDebug(string.format("[MoLib] PvPoStopReason: %s", reason))
    return reason
end

--------------------------------------------------------------------

--- Retrieves the PvPo state name
--- @return string state    the state name, Idle when stopped, or an empty string when PvPo is not loaded
function PvPoGetState()
    local state = CallIpc("PvPo.GetState", { "string" }) or ""
    LogDebug(string.format("[MoLib] PvPoGetState: %s", state))
    return state
end

--------------------------------------------------------------------

--- Checks if PvPo reached its match count or limit
--- @return boolean completed    true after the final exit at the count or limit
function PvPoCompleted()
    local completed = CallIpc("PvPo.Completed", { "bool" }) == true
    LogDebug(string.format("[MoLib] PvPoCompleted: %s", tostring(completed)))
    return completed
end

--------------------------------------------------------------------

--- Retrieves the number of matches left in the run
--- @return number? remaining    zero on completion, negative if stopped, nil if unavailable
function PvPoRunRemaining()
    return CallIpc("PvPo.RunRemaining", { "int" })
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for PvPo via IPC
--- @param key string          the configuration key, e.g. Rotation, DodgeAi
--- @param value any           the configuration value, e.g. BossModReborn
--- @return boolean success    true if PvPo accepted the value, false if it was refused or PvPo is running
function PvPoConfig(key, value)
    local text    = (math.type(value) == "float" and value == math.floor(value)) and string.format("%d", value) or ToCleanString(value)
    local success = CallIpc("PvPo.SetConfig", { "string", "string", "bool" }, key, text) == true
    LogDebug(string.format("[MoLib] PvPoConfig: %s = %s -> %s", tostring(key), text, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Enables continuous play using saved PvPo settings
--- @return boolean started    false if already active, unavailable or at the manual match limit
function PvPoStart()
    return CallIpc("PvPo.Start", { "bool" }) == true
end

--------------------------------------------------------------------

--- Stops either continuous play or a scripted run
--- @return boolean stopped    true if PvPo stopped, false if idle or unavailable
function PvPoStop()
    return CallIpc("PvPo.Stop", { "bool" }) == true
end

--------------------------------------------------------------------

--- Starts a batch of Casual Crystalline Conflict matches
--- @param matches number      number of matches to play
--- @return boolean started    true if PvPo accepted the run
function PvPoStartMatches(matches)
    return CallIpc("PvPo.StartMatches", { "int", "bool" }, matches) == true
end

--------------------------------------------------------------------

--- Stops only the current scripted PvPo run
--- @return boolean stopped    true if PvPo accepted the stop
function PvPoStopMatches()
    return CallIpc("PvPo.StopMatches", { "bool" }) == true
end

--------------------------------------------------------------------

--- Asks PvPo to stop if progress is unchanged and no match is starting
--- @param remaining number    last observed number of matches left
--- @return boolean stopped    true if PvPo stopped the run
function PvPoTryTimeout(remaining)
    return CallIpc("PvPo.TryTimeout", { "int", "bool" }, remaining) == true
end

--------------------------------------------------------------------

--- Waits for the PvPo build with timeout support
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if the IPC was registered in time
--- @overload fun(): boolean
function WaitForPvPo(timeout)
    return WaitForIpc("PvPo.TryTimeout", { "int", "bool" }, timeout)
end

--------------------------------------------------------------------

--====================--
--    Questionable    --
--====================--

--- Checks whether the Questionable plugin is currently running
--- @return boolean running    true if Questionable is running, false otherwise
function QuestionableIsRunning()
    local running = IPC.Questionable.IsRunning()
    LogDebug(string.format("[MoLib] QuestionableIsRunning: %s", tostring(running)))
    return running
end

--------------------------------------------------------------------

--- Retrieves the current quest ID from Questionable
--- @return string questId    the current quest ID
function QuestionableGetCurrentQuestId()
    local questId = IPC.Questionable.GetCurrentQuestId()
    LogDebug(string.format("[MoLib] QuestionableGetCurrentQuestId: %s", tostring(questId)))
    return questId
end

--------------------------------------------------------------------

--- Checks whether a specific quest is locked in Questionable
--- @param questId string       the ID of the quest to check
--- @return boolean isLocked    true if the quest is locked, false otherwise
function QuestionableIsQuestLocked(questId)
    local isLocked = IPC.Questionable.IsQuestLocked(questId)
    LogDebug(string.format("[MoLib] QuestionableIsQuestLocked: questId = %s, locked = %s", tostring(questId), tostring(isLocked)))
    return isLocked
end

--------------------------------------------------------------------

--- Starts a single quest without changing the priority list
--- @param questId number    quest row ID
--- @return boolean sent     true when Questionable accepted the request
function QuestionableStartSingleQuest(questId)
    local sent = CallIpc("Questionable.StartSingleQuest", { "string", "bool" }, tostring(questId)) == true
    LogDebug(string.format("[MoLib] QuestionableStartSingleQuest: %s -> %s", tostring(questId), tostring(sent)))
    return sent
end

--------------------------------------------------------------------

--- Stops an owned Questionable session and waits for idle
--- @param label string        caller name
--- @param timeout number?     [optional] seconds to wait (default 10), nonpositive values only check
--- @return boolean stopped    true if idle, false otherwise
--- @overload fun(label: string): boolean
function QuestionableStop(label, timeout)
    if QuestionableIsRunning() and (timeout or 10) > 0 then
        CallIpc("Questionable.Stop", { "string", "bool" }, label)
    end

    local stopped = WaitUntil(function() return QuestionableIsRunning() == false end, timeout or 10)
    LogDebug(string.format("[MoLib] QuestionableStop: %s -> %s", label, tostring(stopped)))
    return stopped
end

--------------------------------------------------------------------

--- Adds a quest to the priority list in Questionable
--- @param questId string      the quest ID to prioritize
--- @return boolean success    true if the quest was added, false otherwise
function QuestionableAddQuestPriority(questId)
    local success = IPC.Questionable.AddQuestPriority(questId)
    LogDebug(string.format("[MoLib] QuestionableAddQuestPriority: questId = %s, success = %s", tostring(questId), tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Clears all quest priorities in Questionable
--- @return boolean success    true if priorities were cleared, false otherwise
function QuestionableClearQuestPriority()
    local success = IPC.Questionable.ClearQuestPriority()
    LogDebug(string.format("[MoLib] QuestionableClearQuestPriority: success = %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--======================--
--    RotationSolver    --
--======================--

--- Checks whether RotationSolver autorotation is active
--- @return boolean|nil active    true while active, false when idle or nil when unavailable
function RotationSolverIsActive()
    local active = CallIpc("RotationSolverReborn.AutorotationActive", { "bool" })
    LogDebug(string.format("[MoLib] RotationSolverIsActive: %s", tostring(active)))
    return active
end

--------------------------------------------------------------------

--- Reads the current RotationSolver area targeting mode
--- @return string|nil mode    Off, Cleave or Full, or nil if unavailable
function RotationSolverGetAoE()
    local service  = GetLoadedPluginType("RotationSolver", "RotationSolver.Engine.Service")
    local property = service and service:GetProperty("Config")
    local config   = property and property:GetValue(nil)
    local mode     = config and ToCleanString(config.AoEType)
    if mode ~= "Off" and mode ~= "Cleave" and mode ~= "Full" then
        LogDebug("[MoLib] RotationSolverGetAoE: live mode unavailable")
        return nil
    end

    LogDebug(string.format("[MoLib] RotationSolverGetAoE: %s", mode))
    return mode
end

--------------------------------------------------------------------

--- Requests a rotation mode and verifies whether autorotation is active
--- @param mode string         off, auto, manual, auto LowHP or auto HighHP
--- @param timeout number?     [optional] seconds to wait (default 3), nonpositive values only check activity
--- @return boolean success    true when activity matches, false otherwise
--- @overload fun(mode: string): boolean
function RotationSolverChangeMode(mode, timeout)
    local modes = { off = 0, auto = 1, manual = 3 }
    local value = modes[mode]
    if value == nil and mode ~= "auto LowHP" and mode ~= "auto HighHP" then
        LogDebug(string.format("[MoLib] RotationSolverChangeMode: invalid mode %s", tostring(mode)))
        return false
    end

    local active = mode ~= "off"
    if (timeout or 3) <= 0 then
        return RotationSolverIsActive() == active
    end

    if value == nil or not CallIpcAction("RotationSolverReborn.ChangeOperatingMode", { "int" }, value) then
        Execute(string.format("/rotation %s", mode))
    end

    local success = WaitUntil(function() return RotationSolverIsActive() == active end, timeout or 3, 0.1)
    LogDebug(string.format("[MoLib] RotationSolverChangeMode: %s -> %s", mode, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Tracks confirmed rotation changes and pending cleanup in caller state
--- @param state table         caller state with rotation and rotationPending fields
--- @param mode string         off, auto, manual, auto LowHP or auto HighHP
--- @param delay number        settling delay in seconds after a change
--- @param timeout number?     [optional] seconds to confirm (default 3), nonpositive values only check activity
--- @return boolean success    true if confirmed or no change is needed
--- @overload fun(state: table, mode: string, delay: number): boolean
function RotationSolverSetModeWithState(state, mode, delay, timeout)
    if mode ~= "off" and mode ~= "auto" and mode ~= "manual" and mode ~= "auto LowHP" and mode ~= "auto HighHP" then
        LogDebug(string.format("[MoLib] RotationSolverSetModeWithState: invalid mode %s", tostring(mode)))
        return false
    end

    if state.rotation == mode and not state.rotationPending then
        return true
    end

    if mode ~= "off" and (state.rotation == "off" or not state.rotation) and not state.rotationPending and RotationSolverIsActive() ~= false then
        LogDebug("[MoLib] RotationSolverSetModeWithState: rotation unavailable or already active")
        return false
    end

    state.rotationPending = true
    if not RotationSolverChangeMode(mode, timeout) then
        LogDebug(string.format("[MoLib] RotationSolverSetModeWithState: unconfirmed mode %s", tostring(mode)))
        return false
    end

    state.rotation        = mode
    state.rotationPending = false
    Wait(delay)
    return true
end

--------------------------------------------------------------------

--- Sets the RotationSolver area mode and verifies the live configuration
--- @param mode string         Off, Cleave or Full
--- @param timeout number?     [optional] seconds to wait (default 3), nonpositive values only check
--- @return boolean success    true when confirmed, false otherwise
--- @overload fun(mode: string): boolean
function RotationSolverSetAoE(mode, timeout)
    if mode ~= "Off" and mode ~= "Cleave" and mode ~= "Full" then
        LogDebug("[MoLib] RotationSolverSetAoE: invalid mode")
        return false
    end

    local current = RotationSolverGetAoE()
    if not current or current == mode or (timeout or 3) <= 0 then
        return current == mode
    end

    local function applied()
        return RotationSolverGetAoE() == mode
    end

    local sent    = CallIpcAction("RotationSolverReborn.OtherCommand", { "int", "string" }, 0, "AoEType " .. mode)
    local success = sent and WaitUntil(applied, timeout or 3, 0.1)
    LogDebug(string.format("[MoLib] RotationSolverSetAoE: %s -> %s", mode, tostring(success)))
    return success
end

--------------------------------------------------------------------

--=============--
--    Saucy    --
--=============--

--- Reads the active Triple Triad session flag from Saucy
--- @return boolean|nil enabled    true if enabled, false if idle, nil if unavailable
function SaucyIsTriadEnabled()
    local session = GetLoadedPluginType("Saucy", "Saucy.TripleTriad.TriadRunSession")
    local field   = session and session:GetField("ModuleEnabled")
    if not field then
        LogDebug("[MoLib] SaucyIsTriadEnabled: session unavailable")
        return nil
    end

    local enabled = field:GetValue(nil)
    LogDebug(string.format("[MoLib] SaucyIsTriadEnabled: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Reads the saved module selection in Saucy
--- @param moduleName string       exact module name
--- @return boolean|nil enabled    true if selected, false if absent, nil if unreadable
function SaucyModuleIsEnabled(moduleName)
    local directory = Svc.PluginInterface.ConfigDirectory
    if not directory or not directory.Parent or not io or not io.open then
        LogDebug("[MoLib] SaucyModuleIsEnabled: configuration directory or file access unavailable -> nil")
        return nil
    end

    local file = io.open(tostring(directory.Parent.FullName) .. "/Saucy/DefaultConfig.json", "r")
    if not file then
        LogDebug("[MoLib] SaucyModuleIsEnabled: configuration file unavailable -> nil")
        return nil
    end

    local config = file:read("*a")
    file:close()

    local modules = config and config:match('"EnabledModules"%s*:%s*(%b[])')
    if not modules then
        LogDebug("[MoLib] SaucyModuleIsEnabled: module list unreadable -> nil")
        return nil
    end

    local enabled = modules:find(string.format('"%s"', moduleName), 1, true) ~= nil
    LogDebug(string.format("[MoLib] SaucyModuleIsEnabled: %s -> %s", moduleName, tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Starts a match series or stops an owned Triple Triad session
--- @param matches number      positive match count to start or zero to stop
--- @param timeout number?     [optional] seconds to wait (default 5), nonpositive values only check
--- @return boolean success    true when the requested state is confirmed
--- @overload fun(matches: number): boolean
function SaucySetTriad(matches, timeout)
    if type(matches) ~= "number" or matches < 0 or matches % 1 ~= 0 then
        return false
    end

    local current = SaucyIsTriadEnabled()
    local enabled = matches > 0
    if current == nil or (enabled and current) then
        LogDebug("[MoLib] SaucySetTriad: unavailable or already running")
        return false
    end

    if current == enabled or (timeout or 5) <= 0 then
        return current == enabled
    end

    if enabled then
        Execute(string.format("/saucy tt play %d", matches))
        Execute("/saucy tt go")
    else
        Execute("/saucy tt stop")
    end

    local success = WaitUntil(function() return SaucyIsTriadEnabled() == enabled end, timeout or 5, 0.1)
    LogDebug(string.format("[MoLib] SaucySetTriad: %s -> %s", tostring(enabled), tostring(success)))
    return success
end

--------------------------------------------------------------------

--===================--
--    TextAdvance    --
--===================--

--- Reads the current TextAdvance state
--- @return boolean|nil enabled    true when enabled, false when disabled, nil if unavailable
function TextAdvanceIsEnabled()
    local enabled = IPC.TextAdvance.IsEnabled()
    LogDebug(string.format("[MoLib] TextAdvanceIsEnabled: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Checks whether TextAdvance control is in the requested state
--- @param enabled boolean    true for control held with TextAdvance enabled, false for control free
--- @return boolean ready     true when the state matches
function TextAdvanceControlIs(enabled)
    return IPC.TextAdvance.IsInExternalControl() == enabled and (not enabled or TextAdvanceIsEnabled() == true)
end

--------------------------------------------------------------------

--- Acquires or releases temporary TextAdvance control for a named caller
--- @param owner string        caller identifier
--- @param enabled boolean     true to acquire, false to release
--- @param timeout number?     [optional] seconds to wait (default 5), nonpositive values only check
--- @return boolean success    true when the requested change is confirmed
--- @overload fun(owner: string, enabled: boolean): boolean
function TextAdvanceSetControl(owner, enabled, timeout)
    timeout = timeout or 5
    if timeout <= 0 then
        return TextAdvanceControlIs(enabled)
    end

    if enabled then
        local config = GetLoadedPluginType("SomethingNeedDoing", "SomethingNeedDoing.External.TextAdvance+ExternalTerritoryConfig")
        if not config or IPC.TextAdvance.IsInExternalControl() ~= false then
            LogDebug("[MoLib] TextAdvanceSetControl: request declined")
            return false
        end

        if IpcTypes.advanceConfig ~= config then
            IpcTypes.advanceConfig = config
            IpcSubscribers["TextAdvance.EnableExternalControl|string,advanceConfig,bool"] = nil
        end

        if not CallIpc("TextAdvance.EnableExternalControl", { "string", "advanceConfig", "bool" }, owner, Activator.CreateInstance(config)) then
            LogDebug("[MoLib] TextAdvanceSetControl: request declined")
            return false
        end
    elseif IPC.TextAdvance.IsInExternalControl() and not CallIpc("TextAdvance.DisableExternalControl", { "string", "bool" }, owner) then
        LogDebug("[MoLib] TextAdvanceSetControl: release declined")
        return false
    end

    local deadline = os.time() + timeout
    local success  = TextAdvanceControlIs(enabled)
    while not success and os.time() < deadline do
        Wait(0.1)
        success = TextAdvanceControlIs(enabled)
    end

    LogDebug(string.format("[MoLib] TextAdvanceSetControl: %s -> %s", owner, tostring(success)))
    return success
end

--------------------------------------------------------------------

--============--
--    ToZo    --
--============--

--- Gets a configuration value from ToZo via IPC
--- @param key string       the configuration key
--- @return string value    the configuration value, or an empty string for an unknown key
function ToZoGetConfig(key)
    local value = CallIpc("ToZo.GetConfig", { "string", "string" }, key) or ""
    LogDebug(string.format("[MoLib] ToZoGetConfig: %s = %s", tostring(key), value))
    return value
end

--------------------------------------------------------------------

--- Checks if a ToZo run is going
--- @return boolean isRunning    true if a run is going, false otherwise
function ToZoIsRunning()
    local isRunning = CallIpc("ToZo.IsRunning", { "bool" }) == true
    LogDebug(string.format("[MoLib] ToZoIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Retrieves the current ToZo activity or last stop reason
--- @return string status    the status line, or an empty string when ToZo is not loaded
function ToZoStatus()
    local status = CallIpc("ToZo.Status", { "string" }) or ""
    LogDebug(string.format("[MoLib] ToZoStatus: %s", status))
    return status
end

--------------------------------------------------------------------

--- Retrieves why the last ToZo run stopped, or why a start was refused
--- @return string reason    the reason, or an empty string while running and before any run
function ToZoStopReason()
    local reason = CallIpc("ToZo.StopReason", { "string" }) or ""
    LogDebug(string.format("[MoLib] ToZoStopReason: %s", reason))
    return reason
end

--------------------------------------------------------------------

--- Retrieves the ToZo state name
--- @return string state    the state name, Idle when stopped, or an empty string when ToZo is not loaded
function ToZoGetState()
    local state = CallIpc("ToZo.GetState", { "string" }) or ""
    LogDebug(string.format("[MoLib] ToZoGetState: %s", state))
    return state
end

--------------------------------------------------------------------

--- Checks if ToZo finished the requested work
--- @return boolean completed    true after a natural finish
function ToZoCompleted()
    local completed = CallIpc("ToZo.Completed", { "bool" }) == true
    LogDebug(string.format("[MoLib] ToZoCompleted: %s", tostring(completed)))
    return completed
end

--------------------------------------------------------------------

--- Sets a configuration key-value pair for ToZo via IPC
--- @param key string          the configuration key, e.g. Rotation, DodgeAi
--- @param value any           the configuration value, e.g. BossModReborn
--- @return boolean success    true if ToZo accepted the value, false if it was refused or ToZo is running
function ToZoConfig(key, value)
    local text    = (math.type(value) == "float" and value == math.floor(value)) and string.format("%d", value) or ToCleanString(value)
    local success = CallIpc("ToZo.SetConfig", { "string", "string", "bool" }, key, text) == true
    LogDebug(string.format("[MoLib] ToZoConfig: %s = %s -> %s", tostring(key), text, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Starts a ToZo run
--- @return boolean success    true if the run started, false if refused (see ToZoStatus)
function ToZoStart()
    local success = CallIpc("ToZo.Start", { "bool" }) == true
    LogDebug(string.format("[MoLib] ToZoStart: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Stops the ToZo run
--- @return boolean success    true if a run, pending restart or discard pass was stopped
function ToZoStop()
    local success = CallIpc("ToZo.Stop", { "bool" }) == true
    LogDebug(string.format("[MoLib] ToZoStop: %s", tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Waits until ToZo is loaded and its IPC is registered, e.g. after its collection was enabled
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if IPC was registered within the timeout, false if timed out
--- @overload fun(): boolean
function WaitForToZo(timeout)
    return WaitForIpc("ToZo.IsRunning", { "bool" }, timeout)
end

--------------------------------------------------------------------

--===============--
--    Visland    --
--===============--

--- Checks if the Visland route is currently running
--- @return boolean running    true if the Visland route is running, false otherwise
function IsVislandRouteRunning()
    local running = IPC.visland.IsRouteRunning()
    LogDebug(string.format("[MoLib] IsVislandRouteRunning: %s", tostring(running)))
    return running
end

--------------------------------------------------------------------

--- Checks if the Visland route is currently paused
--- @return boolean paused    true if the Visland route is paused, false otherwise
function IsVislandRoutePaused()
    local paused = IPC.visland.IsRoutePaused()
    LogDebug(string.format("[MoLib] IsVislandRoutePaused: %s", tostring(paused)))
    return paused
end

--------------------------------------------------------------------

--- Starts the specified Visland route, with optional looping
--- @param routeName string    the name of the route to start
--- @param loop boolean?       [optional] whether to loop the route (default false)
--- @return nil
--- @overload fun(routeName: string): nil
function VislandRouteStart(routeName, loop)
    loop = loop or false
    LogDebug(string.format("[MoLib] VislandRouteStart: starting Visland route: %s (loop = %s)", routeName, tostring(loop)))
    IPC.visland.StartRoute(routeName, loop)
end

--------------------------------------------------------------------

--- Stops a running or paused Visland route and confirms both states are clear
--- @param timeout number?      [optional] seconds to wait (default 5), nonpositive values only check
--- @return boolean stopped     true only when Visland reports neither running nor paused
--- @overload fun(): boolean
function VislandRouteStop(timeout)
    timeout = timeout or 5

    if type(timeout) ~= "number" or not (timeout < math.huge) then
        LogDebug("[MoLib] VislandRouteStop: invalid timeout")
        return false
    end

    local deadline = os.time() + timeout
    local running  = IsVislandRouteRunning()
    local paused   = IsVislandRoutePaused()
    local stopped  = running == false and paused == false
    if timeout > 0 and (running or paused) and os.time() < deadline then
        if not CallIpcAction("visland.StopRoute", { "object" }) then
            LogDebug("[MoLib] VislandRouteStop: stop action unavailable")
            return false
        end

        stopped = WaitUntil(function()
            return IsVislandRouteRunning() == false and IsVislandRoutePaused() == false
        end, math.max(0, deadline - os.time())) and os.time() <= deadline
    end

    LogDebug(string.format("[MoLib] VislandRouteStop: stopped -> %s", tostring(stopped)))
    return stopped
end

--------------------------------------------------------------------

--- Sets the Visland route to pause state
--- @param paused boolean    true to pause the route, false to resume
--- @return nil
function VislandSetRoutePaused(paused)
    LogDebug(string.format("[MoLib] VislandSetRoutePaused: setting Visland route paused: %s", tostring(paused)))
    IPC.visland.SetRoutePaused(paused)
end

--------------------------------------------------------------------

--================--
--    Vnavmesh    --
--================--

--- Checks whether a vnavmesh pathfinding operation is currently in progress
--- @return boolean inProgress    true if pathfinding is in progress, false otherwise
function PathfindInProgress()
    local inProgress = IPC.vnavmesh.PathfindInProgress()
    LogDebug(string.format("[MoLib] PathfindInProgress: %s", tostring(inProgress)))
    return inProgress
end

--------------------------------------------------------------------

--- Checks whether the vnavmesh path is currently running
--- @return boolean isRunning    true if the path is running, false otherwise
function PathIsRunning()
    local isRunning = IPC.vnavmesh.IsRunning()
    LogDebug(string.format("[MoLib] PathIsRunning: %s", tostring(isRunning)))
    return isRunning
end

--------------------------------------------------------------------

--- Checks whether navigation and pathfinding are idle
--- @return boolean idle    true when neither operation reports activity
function PathIsIdle()
    return not PathIsRunning() and not PathfindInProgress()
end

--------------------------------------------------------------------

--- Checks whether the navigation mesh is ready without waiting
--- @return boolean ready    true when vnavmesh can accept paths, false otherwise
function VnavmeshIsReady()
    local ready = IPC.vnavmesh.IsReady() == true
    LogDebug(string.format("[MoLib] VnavmeshIsReady: %s", tostring(ready)))
    return ready
end

--------------------------------------------------------------------

--- Queries the nearest point on the navigation mesh floor
--- Supports overloads for either a Vector3 position or x/y/z coordinates
--- @param positionOrX userdata|number    either a Vector3 position or the X coordinate
--- @param y number|boolean               Y coordinate if positionOrX is number, or allowUnlandable if positionOrX is Vector3
--- @param z number                       Z coordinate if positionOrX is number, or halfExtentXZ if positionOrX is Vector3
--- @param allowUnlandable boolean?       [optional] whether to allow unlandable positions
--- @param halfExtentXZ number?           [optional] horizontal search radius
--- @return Vector3 result                the nearest point on the navmesh floor
--- @overload fun(position: userdata): Vector3
--- @overload fun(position: userdata, allowUnlandable: boolean): Vector3
--- @overload fun(position: userdata, allowUnlandable: boolean, halfExtentXZ: number): Vector3
--- @overload fun(x: number, y: number, z: number): Vector3
--- @overload fun(x: number, y: number, z: number, allowUnlandable: boolean): Vector3
function QueryMeshPointOnFloor(positionOrX, y, z, allowUnlandable, halfExtentXZ)
    local position
    local allowUnlandableBool = false
    local halfExtentSafe      = 0

    if type(positionOrX) == "userdata" then
        position            = positionOrX
        allowUnlandableBool = (type(y) == "boolean") and y or false
        halfExtentSafe      = (type(z) == "number") and math.floor(z) or 0
    else
        local xNum          = positionOrX
        local yNum          = (type(y) == "number") and y or 0
        local zNum          = (type(z) == "number") and z or 0
        position            = Vector3(xNum, yNum, zNum)
        allowUnlandableBool = (allowUnlandable == true)
        halfExtentSafe      = (type(halfExtentXZ) == "number") and math.floor(halfExtentXZ) or 0
    end

    LogDebug(string.format("[MoLib] QueryMeshPointOnFloor: called with position: %s, allowUnlandable: %s, halfExtentXZ: %d", tostring(position), tostring(allowUnlandableBool), halfExtentSafe))
    local result = IPC.vnavmesh.PointOnFloor(position, allowUnlandableBool, halfExtentSafe)
    LogDebug(string.format("[MoLib] QueryMeshPointOnFloor: result = %s", tostring(result)))
    return result
end

--------------------------------------------------------------------

--- Initiates pathfinding and movement to the specified 3D coordinates using vnavmesh
--- @param x number         X coordinate
--- @param y number         Y coordinate
--- @param z number         Z coordinate
--- @param fly boolean?     [optional] whether to enable flying movement (default false)
--- @return boolean sent    true if vnavmesh accepted the request, false otherwise
--- @overload fun(x: number, y: number, z: number): boolean
function PathfindAndMoveTo(x, y, z, fly)
    fly               = fly or false
    local destination = Vector3(x, y, z)
    LogDebug(string.format("[MoLib] PathfindAndMoveTo: destination = %s, Fly = %s", tostring(destination), tostring(fly)))
    return IPC.vnavmesh.PathfindAndMoveTo(destination, fly) == true
end

--------------------------------------------------------------------

--- Starts a vnavmesh path to the map flag and confirms it began
--- @param fly boolean      true for a flying path
--- @return boolean sent    true if a path started, false otherwise
function VnavmeshMoveToFlag(fly)
    if PathIsRunning() or PathfindInProgress() then
        LogDebug("[MoLib] VnavmeshMoveToFlag: navigation busy")
        return false
    end

    Execute(fly and "/vnav flyflag" or "/vnav moveflag")

    local sent = WaitUntil(function() return PathfindInProgress() or PathIsRunning() end, 2, 0.1)
    LogDebug(string.format("[MoLib] VnavmeshMoveToFlag: %s", tostring(sent)))
    return sent
end

--------------------------------------------------------------------

--- Initiates movement without pathfinding using vnavmesh
--- Accepts either a single waypoint {x, y, z} or a table of waypoints { {x,y,z}, {x,y,z}, ... }
--- @param coordinates table    a single waypoint {x,y,z} or a list of waypoints
--- @param fly boolean?         [optional] whether to enable flying movement (default false)
--- @return nil
--- @overload fun(coordinates: table): nil
function PathMoveTo(coordinates, fly)
    fly = fly or false

    local vector3ListType = Type.GetType("System.Collections.Generic.List`1[System.Numerics.Vector3]")
    local pathPoints      = Activator.CreateInstance(vector3ListType)

    if type(coordinates[1]) == "number" then
        local vector = Vector3(coordinates[1], coordinates[2], coordinates[3])
        pathPoints:Add(vector)
    else
        for _, coord in ipairs(coordinates) do
            local vector = Vector3(coord[1], coord[2], coord[3])
            pathPoints:Add(vector)
        end
    end

    IPC.vnavmesh.MoveTo(pathPoints, fly)
end

--------------------------------------------------------------------

--- Initiates directional movement using vnavmesh
--- Moves the character relative to the current position using a direction vector
--- @param x number    X-axis direction component
--- @param y number    Y-axis direction component
--- @param z number    Z-axis direction component
--- @return nil
function PathMoveDir(x, y, z)
    local pathMoveDir = string.format("/vnav movedir %.3f %.3f %.3f", x, y, z)
    Execute(pathMoveDir)
end

--------------------------------------------------------------------

--- Stops the current vnavmesh pathfinding movement, if any is active
--- @return nil
function PathStop()
    LogDebug(string.format("[MoLib] PathStop: attempting to stop pathfinding"))
    IPC.vnavmesh.Stop()
end

--------------------------------------------------------------------

--- Stops navigation started by the caller
--- @param started boolean    whether the caller started navigation
--- @param force boolean?     [optional] stop even when idle (default false)
--- @return nil
--- @overload fun(started: boolean)
function PathStopIfStarted(started, force)
    if started and (force or not PathIsIdle()) then
        PathStop()
        LogDebug("[MoLib] PathStopIfStarted: stop request -> sent")
    end
end

--------------------------------------------------------------------

--- Waits until the navigation mesh is ready
--- @param timeout number?     [optional] seconds to wait (default 300), nonpositive values check once
--- @param poll number?        [optional] seconds between checks (default 0.1)
--- @return boolean success    true when ready, false on timeout
--- @overload fun(): boolean
--- @overload fun(timeout: number): boolean
function WaitForNavMesh(timeout, poll)
    local deadline = os.time() + math.max(0, timeout or 300)
    poll           = poll and poll > 0 and poll or 0.1
    while os.time() <= deadline do
        if IPC.vnavmesh.IsReady() then
            return true
        end

        if os.time() >= deadline then
            break
        end

        Wait(poll)
    end

    LogDebug("[MoLib] WaitForNavMesh: timed out waiting for the navigation mesh")
    return false
end

--------------------------------------------------------------------

--- Waits until pathfinding and movement stop
--- @param timeout number?     [optional] seconds to wait (default 300), nonpositive values check once
--- @param poll number?        [optional] seconds between checks (default 0.1)
--- @param idle function?      [optional] idle predicate (default PathIsIdle)
--- @return boolean success    true when idle, false on timeout
--- @overload fun(): boolean
--- @overload fun(timeout: number): boolean
--- @overload fun(timeout: number, poll: number): boolean
function WaitForPathRunning(timeout, poll, idle)
    LogDebug("[MoLib] WaitForPathRunning: waiting for navmesh pathing to complete")
    local deadline = os.time() + (timeout or 300)
    poll           = poll and poll > 0 and poll or 0.1
    idle           = idle or PathIsIdle
    while not idle() do
        if os.time() >= deadline then
            LogDebug("[MoLib] WaitForPathRunning: timeout reached waiting for pathing to complete")
            return false
        end

        Wait(poll)
    end

    LogDebug("[MoLib] WaitForPathRunning: pathing complete")
    return true
end

--------------------------------------------------------------------

--==================--
--    WrathCombo    --
--==================--

--- Starts or stops WrathCombo autorotation with a caller owned lease
--- @param state table           caller state retaining the lease until shutdown succeeds
--- @param enabled boolean       desired autorotation state
--- @param timeout number?       [optional] seconds to wait (default 5), nonpositive values only check
--- @param scriptName string?    [optional] lease owner, defaults to the script name in LogPrefix
--- @return boolean success      true when the requested state is confirmed
--- @overload fun(state: table, enabled: boolean): boolean
--- @overload fun(state: table, enabled: boolean, timeout: number): boolean
function WrathComboSetRotation(state, enabled, timeout, scriptName)
    local function ready()
        return IPC.WrathCombo.GetAutoRotationState() == enabled
    end

    if (timeout or 5) <= 0 then
        return ready()
    end

    if enabled and not state.lease and IPC.WrathCombo.GetAutoRotationState() == false then
        local owner = scriptName or (type(LogPrefix) == "string" and LogPrefix:match("^%[(.+)%]$"))
        if type(owner) ~= "string" or not owner:find("%S") or owner:find("%c") then
            LogDebug("[MoLib] WrathComboSetRotation: invalid lease owner")
            return false
        end

        state.lease = IPC.WrathCombo.RegisterForLease("SomethingNeedDoing", owner)
    end

    if not state.lease then
        LogDebug("[MoLib] WrathComboSetRotation: no owned lease")
        return not enabled
    end

    IPC.WrathCombo.SetAutoRotationState(state.lease, enabled)
    local success = WaitUntil(ready, timeout or 5, 0.1)
    if not enabled and success then
        IPC.WrathCombo.ReleaseControl(state.lease)
        state.lease = nil
    end

    LogDebug(string.format("[MoLib] WrathComboSetRotation: %s -> %s", tostring(enabled), tostring(success)))
    return success
end

--------------------------------------------------------------------

--==================--
--    YesAlready    --
--==================--

--- Checks if the YesAlready plugin is currently enabled
--- @return boolean enabled    true if the plugin is enabled, false otherwise
function IsYesAlreadyRunning()
    local enabled = IPC.YesAlready.IsPluginEnabled()
    LogDebug(string.format("[MoLib] IsYesAlreadyRunning: %s", tostring(enabled)))
    return enabled
end

--------------------------------------------------------------------

--- Enables or disables the YesAlready plugin
--- @param state boolean    true to enable the plugin, false to disable it
--- @return nil
function SetYesAlready(state)
    LogDebug(string.format("[MoLib] SetYesAlready: setting YesAlready plugin enabled state to: %s", tostring(state)))
    IPC.YesAlready.SetPluginEnabled(state)
end

--------------------------------------------------------------------

--- Pauses the YesAlready plugin for the specified duration
--- @param sleepTime number?    [optional] pause duration in milliseconds (default 300000 = 5 minutes)
--- @return nil
--- @overload fun(): nil
function PauseYesAlready(sleepTime)
    sleepTime = sleepTime or 300000
    LogDebug(string.format("[MoLib] PauseYesAlready: YesAlready plugin paused for: %d milliseconds", sleepTime))
    IPC.YesAlready.PausePlugin(sleepTime)
end

--============================= WAIT =============================--

--============--
--    Wait    --
--============--

--- Pauses execution for the specified duration
--- @param time number    the duration to wait in seconds
--- @return nil
function Wait(time)
    yield(string.format("/wait %g", time))
end

--------------------------------------------------------------------

--- Waits for a predicate to become true
--- @param predicate function    returns true when ready
--- @param timeout number?       [optional] seconds to wait (default 30), nonpositive values check once
--- @param interval number?      [optional] seconds between checks (default 0.2)
--- @return boolean success      true when ready, false on timeout
--- @overload fun(predicate: function): boolean
--- @overload fun(predicate: function, timeout: number): boolean
function WaitUntil(predicate, timeout, interval)
    local deadline = os.time() + (timeout or 30)
    local delay    = interval and interval > 0 and interval or 0.2
    local ready    = predicate()
    while not ready do
        local remaining = deadline - os.time()
        if remaining <= 0 then
            LogDebug("[MoLib] WaitUntil: timed out")
            return false
        end

        Wait(math.min(delay, remaining))
        if os.time() > deadline then
            LogDebug("[MoLib] WaitUntil: deadline passed during the wait")
            return false
        end

        ready = predicate()
    end

    LogDebug("[MoLib] WaitUntil: condition met")
    return true
end

--------------------------------------------------------------------

--- Waits for the requested state and uses IsBoundByDuty for BoundByDuty so either duty flag counts
--- @param name string              the name of the condition to wait for (case-insensitive)
--- @param expectedState boolean    if true waits for the condition to become true; if false waits for it to clear
--- @param timeout number?          [optional] seconds to wait (default 300), nonpositive values fail immediately
--- @return boolean success         true if the condition matched before timeout, false if it timed out or was not found
--- @overload fun(name: string, expectedState: boolean): boolean
function WaitForCondition(name, expectedState, timeout)
    timeout = timeout or 300
    LogDebug(string.format("[MoLib] WaitForCondition: waiting for '%s' to become %s (timeout: %.0fs)", tostring(name), tostring(expectedState), timeout))

    local conditionName = string.lower(name)
    local conditionKey

    for k, v in pairs(CharacterCondition) do
        if type(k) == "string" and string.lower(k) == conditionName then
            conditionKey = v
            break
        end
    end

    if not conditionKey then
        LogDebug(string.format("[MoLib] WaitForCondition: unknown condition '%s'", tostring(name)))
        return false
    end

    local function matches()
        if conditionName == "boundbyduty" then
            return IsBoundByDuty() == expectedState
        end

        return Svc.Condition[conditionKey] == expectedState
    end

    local deadline = os.time() + timeout
    repeat
        if os.time() >= deadline then
            LogDebug(string.format("[MoLib] WaitForCondition: timeout while waiting for '%s' to become %s", tostring(name), tostring(expectedState)))
            return false
        end

        Wait(0.1)
    until matches()
    LogDebug(string.format("[MoLib] WaitForCondition: '%s' is now %s", tostring(name), tostring(expectedState)))
    Wait(0.1)
    return true
end

--------------------------------------------------------------------

--- Waits for casting and zoning to finish and optionally verifies arrival
--- Without an arrival check, readiness alone does not prove travel occurred
--- @param timeout number?                    [optional] seconds to wait (default 300), nonpositive values fail immediately
--- @param arrival (number|fun():boolean)?    [optional] destination zone ID or landmark check, nil checks readiness only
--- @return boolean success                   true when ready and any supplied check passes, false on timeout
--- @overload fun(): boolean
--- @overload fun(timeout: number): boolean
function WaitForTeleport(timeout, arrival)
    local deadline = os.time() + (timeout or 300)
    while os.time() < deadline do
        Wait(0.1)
        if os.time() >= deadline then
            break
        end

        if not IsBetweenAreas() and IsPlayerAvailable() and not IsPlayerCasting() then
            if arrival == nil then
                LogDebug("[MoLib] WaitForTeleport: player ready without destination verification")
                return true
            end

            if (type(arrival) == "number" and IsInZone(arrival)) or (type(arrival) == "function" and arrival()) then
                LogDebug("[MoLib] WaitForTeleport: arrival confirmed")
                return true
            end
        end
    end

    LogDebug("[MoLib] WaitForTeleport: timed out waiting for readiness or arrival")
    return false
end

--------------------------------------------------------------------

--- Pauses execution until the player is no longer zoning
--- Prevents issues from mounting or moving while teleporting or loading
--- @param timeout number?     [optional] timeout in seconds (default 300)
--- @return boolean success    true if zoning completed, false if timed out
--- @overload fun(): boolean
function WaitForZoneChange(timeout)
    timeout = timeout or 300
    LogDebug(string.format("[MoLib] WaitForZoneChange: waiting for zoning to start (timeout: %.0fs)", timeout))

    local startTime = os.time()
    repeat
        if (os.time() - startTime) >= timeout then
            LogDebug("[MoLib] WaitForZoneChange: timeout reached while waiting for zoning to start")
            return false
        end

        Wait(0.1)
    until IsBetweenAreas()
    LogDebug("[MoLib] WaitForZoneChange: zoning detected, waiting for zoning to complete")

    repeat
        if (os.time() - startTime) >= timeout then
            LogDebug("[MoLib] WaitForZoneChange: timeout reached while waiting for zoning to complete")
            return false
        end

        Wait(0.1)
    until not IsBetweenAreas() and IsPlayerAvailable()
    LogDebug("[MoLib] WaitForZoneChange: zoning complete, player is available")
    return true
end

--------------------------------------------------------------------

--- Waits for the player to stand still
--- @param timeout number?     [optional] timeout in seconds (default 2), nonpositive values do not wait
--- @return boolean stopped    true if the player stands still or the movement flag is unavailable, false if still moving
--- @overload fun(): boolean
function WaitForStandstill(timeout)
    local deadline = os.time() + (timeout or 2)
    while os.time() < deadline do
        Wait(0.1)
        if not IsPlayerMoving() then
            return true
        end
    end

    if not IsPlayerMoving() then
        return true
    end

    LogDebug("[MoLib] WaitForStandstill: still moving")
    return false
end

--============================= MOVE =============================--

--============--
--    Move    --
--============--

--- Calculates the 3D distance between two Vector3 positions
--- @param pos1 Vector3|nil    the first position
--- @param pos2 Vector3|nil    the second position
--- @return number distance    the distance between the two points, or math.huge if either position is nil
function GetDistance(pos1, pos2)
    if not pos1 or not pos2 then
        LogDebug("[MoLib] GetDistance: one or both positions are nil, returning math.huge")
        return math.huge
    end

    local dx       = pos1.X - pos2.X
    local dy       = pos1.Y - pos2.Y
    local dz       = pos1.Z - pos2.Z
    local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
    LogDebug(string.format("[MoLib] GetDistance: pos1: (%.2f, %.2f, %.2f), pos2: (%.2f, %.2f, %.2f), distance: %.2f", pos1.X, pos1.Y, pos1.Z, pos2.X, pos2.Y, pos2.Z, distance))
    return distance
end

--------------------------------------------------------------------

--- Calculates the 3D Euclidean distance between two coordinate points
--- @param px1 number          X coordinate of the first point
--- @param py1 number          Y coordinate of the first point
--- @param pz1 number          Z coordinate of the first point
--- @param px2 number          X coordinate of the second point
--- @param py2 number          Y coordinate of the second point
--- @param pz2 number          Z coordinate of the second point
--- @return number distance    the distance between the two points
function DistanceBetween(px1, py1, pz1, px2, py2, pz2)
    local dx = px2 - px1
    local dy = py2 - py1
    local dz = pz2 - pz1

    local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
    LogDebug(string.format("[MoLib] DistanceBetween: pos1: (%.2f, %.2f, %.2f), pos2: (%.2f, %.2f, %.2f), distance: %.2f", px1, py1, pz1, px2, py2, pz2, distance))
    return distance
end

--------------------------------------------------------------------

--- Calculates the 3D distance from the player to a given coordinate point
--- @param dX number           destination X coordinate
--- @param dY number           destination Y coordinate
--- @param dZ number           destination Z coordinate
--- @return number distance    the distance to the point, or math.huge if player position is unavailable
function GetDistanceToPoint(dX, dY, dZ)
    local playerPos = GetPlayerPosition()
    if not playerPos then
        LogDebug("[MoLib] GetDistanceToPoint: player position unavailable")
        return math.huge
    end

    local px = playerPos.X
    local py = playerPos.Y
    local pz = playerPos.Z

    local dx = dX - px
    local dy = dY - py
    local dz = dZ - pz

    local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
    LogDebug(string.format("[MoLib] GetDistanceToPoint: from (%.2f, %.2f, %.2f) to (%.2f, %.2f, %.2f) -> %.2f", px, py, pz, dX, dY, dZ, distance))
    return distance
end

--------------------------------------------------------------------

--- Finds the nearest object whose name contains the given substring (case-insensitive)
--- @param targetName string                 substring to search for in object names
--- @return IGameObject|nil closestObject    the nearest matching object, or nil if none found
--- @return number closestDistance           the distance to the nearest object, or math.huge if none found
function FindNearestObjectByName(targetName)
    local playerPos = GetPlayerPosition()
    if not playerPos then
        LogDebug("[MoLib] FindNearestObjectByName: player position unavailable")
        return nil, math.huge
    end

    local closestObject   = nil
    local closestDistance = math.huge

    for i = 0, Svc.Objects.Length - 1 do
        local obj = Svc.Objects[i]
        if obj then
            local name = obj.Name and obj.Name.TextValue
            if name and string.find(string.lower(name), string.lower(targetName)) then
                local distance = GetDistance(obj.Position, playerPos)
                if distance < closestDistance then
                    closestDistance = distance
                    closestObject   = obj
                end
            end
        end
    end

    if closestObject then
        local name = closestObject.Name.TextValue
        local pos  = closestObject.Position

        LogDebug(string.format("[MoLib] FindNearestObjectByName: found nearest '%s': %s (%.2f units) | X: %.3f, Y: %.3f, Z: %.3f", targetName, name, closestDistance, pos.X, pos.Y, pos.Z))
    else
        LogDebug(string.format("[MoLib] FindNearestObjectByName: no object matching '%s' found nearby", targetName))
    end

    return closestObject, closestDistance
end

--------------------------------------------------------------------

--- Checks whether the player is in a supported inn room
--- @return boolean inside    true in a supported inn room
function IsInInn()
    local zone = GetZoneID()
    for _, inn in ipairs(InnTerritories) do
        if zone == inn then
            return true
        end
    end

    return false
end

--------------------------------------------------------------------

--- Moves with vnavmesh under one deadline for pathfinding, movement, one rebuild and arrival
--- After movement, polls every 0.1 seconds for up to 2 seconds within the deadline for the player to stand still
--- Confirmed arrival succeeds even if movement continues or the movement flag is unavailable
--- Leaves existing paths alone and stops its own path on cancellation only if the script defines OnCleanup
--- @param x number                X coordinate
--- @param y number                Y coordinate
--- @param z number                Z coordinate
--- @param stopDistance number?    [optional] arrival radius in yalms, nil or 0 uses one yalm without early stopping
--- @param fly boolean?            [optional] whether to fly (default false)
--- @param timeout number?         [optional] seconds for the entire move (default 120), nonpositive values fail immediately
--- @return boolean success        true on confirmed arrival, false on failure or timeout
--- @overload fun(x: number, y: number, z: number): boolean
--- @overload fun(x: number, y: number, z: number, stopDistance: number): boolean
--- @overload fun(x: number, y: number, z: number, stopDistance: number, fly: boolean): boolean
function MoveTo(x, y, z, stopDistance, fly, timeout)
    timeout      = timeout or 120
    stopDistance = stopDistance or 0
    fly          = fly or false
    if timeout <= 0 then
        LogDebug("[MoLib] MoveTo: no time available")
        return false
    end

    local deadline    = os.time() + timeout
    local destination = Vector3(x, y, z)
    local radius      = stopDistance > 0 and stopDistance or 1
    local lastPos     = GetPlayerPosition()
    if not lastPos then
        LogDebug("[MoLib] MoveTo: player position unavailable")
        return false
    end

    if GetDistance(lastPos, destination) <= radius then
        if IsPlayerMoving() then
            WaitForStandstill(math.min(2, deadline - os.time()))
        end

        LogDebug("[MoLib] MoveTo: already at destination")
        return true
    end

    local previousCleanup = OnCleanup
    local owned           = false

    local function stopPath()
        if owned then
            owned = false

            if PathfindInProgress() or PathIsRunning() then
                PathStop()
            end
        end
    end

    local function cleanup()
        OnCleanup = previousCleanup
        stopPath()

        if previousCleanup then
            previousCleanup()
        end
    end

    local function finish(success, detail)
        if OnCleanup == cleanup then
            OnCleanup = previousCleanup
        end

        stopPath()
        if success then
            WaitForStandstill(math.min(2, deadline - os.time()))
        end

        LogDebug(string.format("[MoLib] MoveTo: %s", detail))
        return success
    end

    local attempt = 0
    while true do
        attempt = attempt + 1
        if os.time() >= deadline then
            return finish(false, "movement timed out")
        end

        if PathfindInProgress() or PathIsRunning() then
            return finish(false, "another path is active")
        end

        if not IPC.vnavmesh.PathfindAndMoveTo(destination, fly) then
            return finish(false, "path request failed")
        end

        owned     = true
        OnCleanup = cleanup

        local startDeadline = math.min(deadline, os.time() + 5)
        local lastMoveTime  = nil
        local acknowledged  = false
        while os.time() < deadline do
            local calculating = PathfindInProgress()
            local running     = PathIsRunning()
            local position    = GetPlayerPosition()
            if not position then
                return finish(false, "player position unavailable during movement")
            end

            local arrived = GetDistance(position, destination) <= radius
            if arrived and (stopDistance > 0 or not (calculating or running)) then
                return finish(true, "arrived at destination")
            end

            if calculating then
                acknowledged = true
            elseif running then
                acknowledged = true

                if not lastMoveTime or GetDistance(position, lastPos) >= 0.05 then
                    lastMoveTime = os.time()
                    lastPos      = position
                elseif os.time() - lastMoveTime >= 6 then
                    break
                end
            elseif acknowledged then
                return finish(false, "path ended outside arrival range")
            elseif os.time() >= startDeadline then
                return finish(false, "path request not acknowledged")
            end

            Wait(0.1)
        end

        if os.time() >= deadline then
            return finish(false, "movement timed out")
        end

        if attempt == 2 then
            return finish(false, "still stuck after rebuilding")
        end

        stopPath()

        local clearDeadline = math.min(deadline, os.time() + 6)
        while PathfindInProgress() or PathIsRunning() do
            if os.time() >= clearDeadline then
                return finish(false, "path did not stop before rebuild")
            end

            Wait(0.1)
        end

        if os.time() >= deadline then
            return finish(false, "timed out before rebuild")
        end

        LogDebug("[MoLib] MoveTo: stuck -> rebuilding navmesh and retrying")
        IPC.vnavmesh.Rebuild()
        Wait(math.max(0, math.min(1, deadline - os.time())))

        if not WaitForNavMesh(deadline - os.time()) then
            return finish(false, "navmesh rebuild timed out")
        end
    end
end

--------------------------------------------------------------------

--- Pathfinds to the nearest entity matching the given name substring
--- Finds the object, gets its position, and calls MoveTo
--- @param targetName string       the name substring to search for (case-insensitive)
--- @param stopDistance number?    [optional] distance to stop short of the object (default 0)
--- @param fly boolean?            [optional] whether to allow flying movement (default false)
--- @return boolean success        true if pathing succeeded, false if object not found or pathing failed
--- @overload fun(targetName: string): boolean
--- @overload fun(targetName: string, stopDistance: number): boolean
function PathToObject(targetName, stopDistance, fly)
    stopDistance = stopDistance or 0.0
    fly          = fly or false

    local obj, dist = FindNearestObjectByName(targetName)
    if obj then
        local name = obj.Name.TextValue
        local pos  = obj.Position
        LogDebug(string.format("[MoLib] PathToObject: pathing to nearest '%s': %s (%.2f units) at X: %.3f, Y: %.3f, Z: %.3f", targetName, name, dist, pos.X, pos.Y, pos.Z))
        return MoveTo(pos.X, pos.Y, pos.Z, stopDistance, fly)
    end

    LogDebug(string.format("[MoLib] PathToObject: could not find '%s' nearby", targetName))
    return false
end

--------------------------------------------------------------------

--- Travels to an inn unless already inside
--- @return boolean success    true if already inside or the command finished
function MoveToInn()
    return IsInInn() or Lifestream("Inn")
end

--=========================== TARGETS ============================--

--===============--
--    Targets    --
--===============--

--- Performs a case-insensitive startsWith comparison between two strings
--- Useful for partial name matching like in-game /target behavior
--- @param fullString string       the full string to check
--- @param partialString string    the prefix to compare against
--- @return boolean matches        true if fullString starts with partialString (case-insensitive), false otherwise
function StringStartsWithIgnoreCase(fullString, partialString)
    if not fullString or not partialString then
        LogDebug("[MoLib] StringStartsWithIgnoreCase: one or both input strings are nil")
        return false
    end

    local fullLower    = string.lower(fullString)
    local partialLower = string.lower(partialString)
    local result       = string.sub(fullLower, 1, #partialLower) == partialLower
    LogDebug(string.format("[MoLib] StringStartsWithIgnoreCase: comparing '%s' with '%s' -> %s", fullString, partialString, tostring(result)))
    return result
end

--------------------------------------------------------------------

--- Matches an exact name and positive ID, allowing at most 0.5 yalms of 3D drift for a supplied static position
--- @param entity EntityWrapper|nil    entity to check, nil never matches
--- @param name string|nil             exact entity name, nil never matches
--- @param entityId number|false|nil   expected ID, including 0xE0000000 for static objects, nil or false never matches
--- @param position Vector3?           [optional] expected static position, nil checks name and ID only
--- @return boolean matches            true if the entity matches
function MatchesEntity(entity, name, entityId, position)
    if not entity or type(name) ~= "string" or not name:find("%S") or entity.Name ~= name or type(entityId) ~= "number" or entityId <= 0 or entityId % 1 ~= 0 or entity.EntityId ~= entityId then
        return false
    end

    if entityId ~= 0xE0000000 or not position then
        return true
    end

    local current = entity.Position
    if not current or type(current.X) ~= "number" or type(current.Y) ~= "number" or type(current.Z) ~= "number" or type(position.X) ~= "number" or type(position.Y) ~= "number" or type(position.Z) ~= "number" then
        return false
    end

    return GetDistance(current, position) <= 0.5
end

--------------------------------------------------------------------

--- Finds the closest targetable object with an exact name, ignoring case
--- @param name string             full object name
--- @param entityId number?        [optional] required ID, nil accepts any nonzero ID
--- @param position Vector3?       [optional] required position of a static object with the ID 0xE0000000, within 0.5 yalms
--- @return IGameObject? object    closest matching game object, nil if none is targetable or the player position is unavailable
--- @overload fun(name: string): IGameObject?
--- @overload fun(name: string, entityId: number): IGameObject?
function FindClosestNamedObject(name, entityId, position)
    local playerPos = GetPlayerPosition()
    if not playerPos or type(name) ~= "string" then
        LogDebug("[MoLib] FindClosestNamedObject: name or player position unavailable")
        return nil
    end

    local wanted          = string.lower(name)
    local closestObject   = nil
    local closestDistance = math.huge
    for i = 0, Svc.Objects.Length - 1 do
        local obj     = Svc.Objects[i]
        local objName = obj and obj.Name and obj.Name.TextValue
        local id      = obj and obj.EntityId
        if objName and string.lower(objName) == wanted and obj.IsTargetable and id and id ~= 0 and (not entityId or id == entityId) then
            local distance = GetDistance(obj.Position, playerPos)
            local expected = not position or id ~= 0xE0000000 or GetDistance(obj.Position, position) <= 0.5
            if expected and distance < closestDistance then
                closestDistance = distance
                closestObject   = obj
            end
        end
    end

    LogDebug(string.format("[MoLib] FindClosestNamedObject: '%s' -> %s", name, closestObject and string.format("%.2f yalms", closestDistance) or "none"))
    return closestObject
end

--------------------------------------------------------------------

--- Gets the name of the current target, if available
--- @return string? name    the name of the current target, or nil if no target exists
function GetTargetName()
    local name = Entity.Target and Entity.Target.Name or nil
    LogDebug(string.format("[MoLib] GetTargetName: current target name -> %s", name or "None"))
    return name
end

--------------------------------------------------------------------

--- Calculates the distance between the player and the current target
--- @return number? distance    the distance in game units, or nil if player or target is unavailable
function GetDistanceToTarget()
    local playerPos = GetPlayerPosition()
    if not playerPos or type(playerPos.X) ~= "number" or type(playerPos.Y) ~= "number" or type(playerPos.Z) ~= "number" then
        LogDebug("[MoLib] GetDistanceToTarget: player coordinates unavailable")
        return nil
    end

    local target   = Entity and Entity.Target
    local position = target and target.Position
    local x        = position and position.X
    local y        = position and position.Y
    local z        = position and position.Z
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        LogDebug("[MoLib] GetDistanceToTarget: target coordinates unavailable")
        return nil
    end

    local dx = playerPos.X - x
    local dy = playerPos.Y - y
    local dz = playerPos.Z - z

    local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
    LogDebug(string.format("[MoLib] GetDistanceToTarget: distance to target -> %.2f", distance))
    return distance
end

--------------------------------------------------------------------

--- Acquires the closest target with the name and verifies its name, ID, targetable state and static position
--- @param name string             target name or prefix
--- @param maxRetries number?      [optional] maximum retry attempts (default 20)
--- @param sleepTime number?       [optional] wait time between retries in seconds (default 0.1)
--- @param allowPrefix boolean?    [optional] accept a case-insensitive prefix (default true), false for an exact name
--- @param expectedId number?      [optional] only accept the object with this ID (default nil, the closest object)
--- @param expectedPos Vector3?    [optional] expected position when expectedId is the shared static ID 0xE0000000
--- @return boolean success        true if the requested target was acquired, false otherwise
--- @overload fun(name: string): boolean
--- @overload fun(name: string, maxRetries: number): boolean
--- @overload fun(name: string, maxRetries: number, sleepTime: number): boolean
--- @overload fun(name: string, maxRetries: number, sleepTime: number, allowPrefix: boolean): boolean
--- @overload fun(name: string, maxRetries: number, sleepTime: number, allowPrefix: boolean, expectedId: number): boolean
function Target(name, maxRetries, sleepTime, allowPrefix, expectedId, expectedPos)
    maxRetries  = maxRetries or 20
    sleepTime   = sleepTime or 0.1
    allowPrefix = allowPrefix ~= false

    if type(name) ~= "string" or not name:find("%S") or name:find("%c") then
        LogDebug("[MoLib] Target: missing target name")
        return false
    end

    local retries      = 0
    local targetEntity = nil
    while retries < maxRetries do
        targetEntity = Entity.GetEntityByName(name)

        if targetEntity then
            break
        end

        Wait(sleepTime)
        retries = retries + 1
    end

    if not targetEntity then
        LogDebug(string.format("[MoLib] Target: no entity found with name matching [%s] after %d retries", name, retries))
        return false
    end

    local resolvedName = targetEntity.Name
    if resolvedName ~= name and (not allowPrefix or not StringStartsWithIgnoreCase(resolvedName, name)) then
        LogDebug(string.format("[MoLib] Target: resolved name does not match '%s'", name))
        return false
    end

    local entityId = expectedId or targetEntity.EntityId
    local position = expectedPos or targetEntity.Position
    if not entityId or entityId == 0 or (entityId == 0xE0000000 and not position) then
        LogDebug("[MoLib] Target: entity ID or static position unavailable")
        return false
    end

    retries          = 0
    local didAttempt = false
    while retries < maxRetries do
        if not didAttempt then
            local closest = FindClosestNamedObject(resolvedName, expectedId, expectedPos)
            if closest then
                entityId           = closest.EntityId
                position           = closest.Position
                Svc.Targets.Target = closest
            elseif targetEntity.SetAsTarget then
                targetEntity:SetAsTarget()
            end

            didAttempt = true
            Wait(sleepTime)
        else
            Execute(string.format("/target %s", name))
            Wait(sleepTime)
            didAttempt = false
        end

        local selected = Entity and Entity.Target
        if MatchesEntity(selected, resolvedName, entityId, position) and selected.IsTargetable then
            LogDebug(string.format("[MoLib] Target: acquired -> %s [word: %s]", resolvedName, name))
            return true
        end

        retries = retries + 1
    end

    LogDebug(string.format("[MoLib] Target: failed to acquire target [%s] after %d retries", name, retries))
    return false
end

--------------------------------------------------------------------

--- Moves the player to a named target entity, stopping within a specified distance
--- @param targetName string            the name of the target entity to move toward
--- @param distanceThreshold number?    [optional] distance at which to stop near the target (default 2.0)
--- @param maxRetries number?           [optional] number of target acquisition retries (default 20)
--- @param sleepTime number?            [optional] wait time between retries in seconds (default 0.1)
--- @param fly boolean?                 [optional] whether to enable flying movement (default false)
--- @return boolean success             true on arrival, false if targeting, coordinates or movement failed
--- @overload fun(targetName: string): boolean
--- @overload fun(targetName: string, distanceThreshold: number): boolean
--- @overload fun(targetName: string, distanceThreshold: number, maxRetries: number): boolean
--- @overload fun(targetName: string, distanceThreshold: number, maxRetries: number, sleepTime: number): boolean
function MoveToTarget(targetName, distanceThreshold, maxRetries, sleepTime, fly)
    distanceThreshold = distanceThreshold or 2.0
    maxRetries        = maxRetries or 20
    sleepTime         = sleepTime or 0.1
    fly               = fly or false

    local success = Target(targetName, maxRetries, sleepTime)
    if not success then
        LogDebug(string.format("[MoLib] MoveToTarget: unable to target [%s]", targetName))
        return false
    end

    local target   = Entity and Entity.Target
    local position = target and target.Position
    local x        = position and position.X
    local y        = position and position.Y
    local z        = position and position.Z
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        LogDebug("[MoLib] MoveToTarget: target coordinates unavailable")
        return false
    end

    LogDebug(string.format("[MoLib] MoveToTarget: moving to target [%s] at (%.2f, %.2f, %.2f) with stop distance -> %.2f", targetName, x, y, z, distanceThreshold))
    return MoveTo(x, y, z, distanceThreshold, fly)
end

--------------------------------------------------------------------

--- Attempts to acquire a target by name and interact with it
--- @param name string           the target name
--- @param maxRetries number?    [optional] max retries for targeting (default 20)
--- @param sleepTime number?     [optional] sleep time between retries (default 0.1)
--- @return boolean success      true if interaction succeeded, false otherwise
--- @overload fun(name: string): boolean
--- @overload fun(name: string, maxRetries: number): boolean
function Interact(name, maxRetries, sleepTime)
    maxRetries = maxRetries or 20
    sleepTime  = sleepTime or 0.1

    local success = Target(name, maxRetries, sleepTime)
    local target  = Entity.Target
    if success and target then
        target:Interact()
        LogDebug(string.format("[MoLib] Interact: interacted with -> %s", target.Name))
        Wait(sleepTime)
        return true
    end

    LogDebug(string.format("[MoLib] Interact: failed to acquire target [%s]", name))
    return false
end

--------------------------------------------------------------------

--- Interacts with the current target without selecting another entity
--- @param name string          exact target name
--- @param entityId number      positive entity ID, including 0xE0000000 for static objects
--- @param range number         maximum distance in yalms, 0 requires the same position
--- @param position Vector3?    [optional] expected static position, defaults to the selected position
--- @return boolean sent        true if the interaction was sent, the caller must confirm the result
--- @overload fun(name: string, entityId: number, range: number): boolean
function InteractTarget(name, entityId, range, position)
    local selected = Entity and Entity.Target
    position       = position or (selected and selected.Position)
    if not MatchesEntity(selected, name, entityId, position) or not selected.IsTargetable then
        LogDebug("[MoLib] InteractTarget: invalid or mismatched target name or entity ID")
        return false
    end

    if type(range) ~= "number" or not (range >= 0 and range < math.huge) then
        LogDebug("[MoLib] InteractTarget: invalid range")
        return false
    end

    local distance = GetDistanceToTarget()
    if not distance or not (distance <= range) then
        LogDebug("[MoLib] InteractTarget: target out of range or position unavailable")
        return false
    end

    local target = Entity and Entity.Target
    if not MatchesEntity(target, name, entityId, position) or not target.IsTargetable then
        LogDebug("[MoLib] InteractTarget: target changed or unavailable")
        return false
    end

    target:Interact()
    LogDebug(string.format("[MoLib] InteractTarget: interaction sent to %s", name))
    return true
end

--------------------------------------------------------------------

--- Clears the current target if one is selected
--- @return nil
function ClearTarget()
    if Entity.Target then
        LogDebug(string.format("[MoLib] ClearTarget: clearing target -> %s", Entity.Target.Name))
        Entity.Target:ClearTarget()
    else
        LogDebug(string.format("[MoLib] ClearTarget: called, but no valid target was selected"))
    end
end

--=========================== ADDONS =============================--

--==============--
--    Addons    --
--==============--

--- Checks if the specified addon is loaded and ready
--- @param name string       the name of the addon to check
--- @return boolean ready    true if the addon exists and is marked as ready, false otherwise
function IsAddonReady(name)
    local addon = Addons.GetAddon(name)

    local ready = addon and addon.Exists and addon.Ready
    LogDebug(string.format("[MoLib] IsAddonReady: '%s' -> %s", name, tostring(ready)))
    return ready
end

--------------------------------------------------------------------

--- Checks if an addon is visible
--- @param name string         the name of the addon to check
--- @return boolean visible    true if the addon is visible (ready), false otherwise
function IsAddonVisible(name)
    local visible = IsAddonReady(name)
    LogDebug(string.format("[MoLib] IsAddonVisible: '%s' -> %s", name, tostring(visible)))
    return visible
end

--------------------------------------------------------------------

--- Returns the visibility of a node within an addon
--- @param addonName string    the name of the addon
--- @param ... any             additional parameters to identify the node (varies by addon)
--- @return boolean visible    true if the node exists and is visible, false otherwise
function IsNodeVisible(addonName, ...)
    if not IsAddonReady(addonName) then
        LogDebug(string.format("[MoLib] IsNodeVisible: addon '%s' is not ready", addonName))
        return false
    end

    local addon   = Addons.GetAddon(addonName)
    local node    = addon and addon:GetNode(...)
    local visible = node and node.IsVisible or false
    LogDebug(string.format("[MoLib] IsNodeVisible: '%s' -> %s", addonName, tostring(visible)))
    return visible
end

--------------------------------------------------------------------

--- Retrieves the text of a node from a ready addon
--- @param addonName string    the name of the addon to query
--- @param ... any             additional parameters passed to addon:GetNode(...)
--- @return string text        the node text or an empty string if the addon, node or text is unavailable
function GetNodeText(addonName, ...)
    if not IsAddonReady(addonName) then
        LogDebug(string.format("[MoLib] GetNodeText: addon '%s' is not ready", addonName))
        return ""
    end

    local addon = Addons.GetAddon(addonName)
    local node  = addon and addon:GetNode(...)
    local value = node and node.Text
    local text  = node and value ~= nil and tostring(value) or ""
    LogDebug(string.format("[MoLib] GetNodeText: '%s' -> '%s'", addonName, text))
    return text
end

--------------------------------------------------------------------

--- Reads every value of an open addon as text, in order
--- @param addonName string    the name of the addon to read
--- @return string[]? texts    value texts, nil if the addon is not ready or its values cannot be read
function GetAddonTexts(addonName)
    local addon = Addons.GetAddon(addonName)
    if not addon or not addon.Exists or not addon.Ready or not luanet or not luanet.import_type then
        return nil
    end

    local values     = addon.AtkValues
    local enumerable = luanet.import_type("System.Collections.IEnumerable")
    local enumerator = luanet.import_type("System.Collections.IEnumerator")
    if not values or not enumerable or not enumerator then
        LogDebug(string.format("[MoLib] GetAddonTexts: values of '%s' unavailable", addonName))
        return nil
    end

    local iterator = luanet.ctype(enumerable):GetMethod("GetEnumerator"):Invoke(values, nil)
    local moveNext = luanet.ctype(enumerator):GetMethod("MoveNext")
    local current  = luanet.ctype(enumerator):GetProperty("Current")
    local texts    = {}

    while moveNext:Invoke(iterator, nil) do
        local value = current:GetValue(iterator)
        table.insert(texts, tostring(value and value.ValueString or ""))
    end

    LogDebug(string.format("[MoLib] GetAddonTexts: '%s' -> %d values", addonName, #texts))
    return texts
end

--------------------------------------------------------------------

--- Closes known blocking addons and waits for the player to become available
--- @param timeout number?     [optional] seconds for all windows (default 60), nonpositive values fail immediately
--- @return boolean success    true when no listed addon is ready and the player is available, false on timeout
--- @overload fun(): boolean
function CloseAddons(timeout)
    local deadline       = os.time() + (timeout or 60)
    local delay          = 0.1
    local closableAddons = {
        "Talk",
        "SelectYesno",
        "SelectString",
        "SelectIconString",
        "ShopExchangeItem",
        "ShopExchangeCurrency",
        "RecipeNote",
        "ContentsInfo",
        "RetainerList",
        "InventoryRetainer"
    }

    while os.time() < deadline do
        Wait(delay)
        delay = 0.5

        local found = false
        for _, addon in ipairs(closableAddons) do
            if IsAddonReady(addon) then
                found = true
                if os.time() >= deadline then
                    break
                end

                LogDebug(string.format("[MoLib] CloseAddons: closing %s", addon))
                Execute(string.format("/callback %s true %d", addon, addon == "Talk" and 0 or -1))
            end
        end

        if not found and os.time() < deadline and IsPlayerAvailable() then
            return true
        end
    end

    LogDebug("[MoLib] CloseAddons: timed out waiting for windows to close and the player to become available")
    return false
end

--------------------------------------------------------------------

--- Waits until the specified addon is ready before continuing execution
--- @param name string         the name of the addon to wait for
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if the addon became ready within the timeout, false if timed out
--- @overload fun(name: string): boolean
function WaitForAddon(name, timeout)
    timeout         = timeout or 60
    local startTime = os.time()
    LogDebug(string.format("[MoLib] WaitForAddon: waiting for addon '%s' to become ready", name))

    while not IsAddonReady(name) do
        if os.time() - startTime >= timeout then
            LogDebug(string.format("[MoLib] WaitForAddon: '%s' timed out after %.1f seconds", name, timeout))
            return false
        end

        Wait(0.1)
    end

    LogDebug(string.format("[MoLib] WaitForAddon: addon '%s' is ready", name))
    return true
end

--------------------------------------------------------------------

--======================--
--    Window Readers    --
--======================--

--- Checks both Cosmic Exploration titles or the specified announcement panel
--- @param panel number?           [optional] 9 for the active timer, 2 for the announcement, nil for both
--- @return boolean|nil visible    true for a red alert, false for other titles, nil if unreadable
--- @overload fun(): boolean|nil
function IsRedAlertVisible(panel)
    local primary   = (not panel or panel == 9) and GetNodeText("WKSAnnounce", 1, 9, 11) or ""
    local secondary = (not panel or panel == 2) and GetNodeText("WKSAnnounce", 1, 2, 4) or ""
    if primary == "" and secondary == "" then
        LogDebug("[MoLib] IsRedAlertVisible: no title available")
        return nil
    end

    local visible = primary:find("RED ALERT", 1, true) ~= nil or secondary:find("RED ALERT", 1, true) ~= nil
    LogDebug(string.format("[MoLib] IsRedAlertVisible: %s", tostring(visible)))
    return visible
end

--------------------------------------------------------------------

--- Reads the status text of a named row in the open Timers window
--- @param rowName string        the name shown on the left of the row
--- @return string|nil status    status text, nil if the window is not ready or has no such row
function GetTimerStatus(rowName)
    if not IsAddonReady("ContentsInfo") then
        return nil
    end

    for index = 0, 14 do
        local row  = index == 0 and 4 or 41000 + index
        local name = GetNodeText("ContentsInfo", 1, 4, row, 6, 7)
        if name:match("^%s*(.-)%s*$") == rowName then
            return GetNodeText("ContentsInfo", 1, 4, row, 6, 8)
        end
    end

    LogDebug(string.format("[MoLib] GetTimerStatus: no row named '%s'", rowName))
    return nil
end

--------------------------------------------------------------------

--- Reads allied society allowances from the open Timers window
--- @param maximum number       highest valid count
--- @param interval number      seconds between checks
--- @param timeout number?      [optional] seconds to wait (default 10), nonpositive values check once
--- @return number|nil count    remaining allowances or nil if unavailable
--- @overload fun(maximum: number, interval: number): number|nil
function ReadAllowances(maximum, interval, timeout)
    local count
    local ready = WaitUntil(function()
        local status = GetTimerStatus("Next Allied Society Daily Quest Allowance")
        count        = status and tonumber(status:match("Allowances:%s*(%d+)%s*$"))
        return count ~= nil and count <= maximum
    end, timeout or 10, interval)

    if ready then
        LogDebug(string.format("[MoLib] ReadAllowances: %d", count))
        return count
    end

    LogDebug("[MoLib] ReadAllowances: count unavailable")
    return nil
end

--------------------------------------------------------------------

--- Reads a numeric value from an addon
--- @param addon AddonWrapper    open addon from Addons.GetAddon
--- @param index number          zero-based value index
--- @return number|nil value     numeric value or nil if unreadable
function GetAtkNumber(addon, index)
    local value = addon:GetAtkValue(index)
    if type(value) == "number" then
        return value
    end

    return value and tonumber(value.ValueString)
end

--------------------------------------------------------------------

--- Finds the callback row matching both an item and its price in a currency shop
--- @param addonName string    shop addon name
--- @param itemId number       required item ID
--- @param price number        required unit price
--- @return number|nil row     callback row or nil if missing or unreadable
function FindCurrencyShopRow(addonName, itemId, price)
    local addon = Addons.GetAddon(addonName)
    if not addon or not addon.Ready then
        LogDebug("[MoLib] FindCurrencyShopRow: shop unavailable -> nil")
        return nil
    end

    local count = GetAtkNumber(addon, CurrencyShopIndex.itemCount)
    if not count or count < 1 or count > CurrencyShopIndex.maxItems then
        LogDebug("[MoLib] FindCurrencyShopRow: invalid item count -> nil")
        return nil
    end

    for i = 0, count - 1 do
        if GetAtkNumber(addon, CurrencyShopIndex.itemStart + i) == itemId and GetAtkNumber(addon, CurrencyShopIndex.priceStart + i) == price then
            local row = GetAtkNumber(addon, CurrencyShopIndex.rowStart + i)
            LogDebug(string.format("[MoLib] FindCurrencyShopRow: matching row -> %s", tostring(row)))
            return row
        end
    end

    LogDebug("[MoLib] FindCurrencyShopRow: no matching item and price -> nil")
    return nil
end

--------------------------------------------------------------------

--- Waits for a verified currency shop row while the caller owns the shop
--- @param addonName string         shop addon name
--- @param itemId number            required item ID
--- @param price number             required unit price
--- @param canRead fun():boolean    caller checks shop readiness and ownership
--- @param timeout number           maximum wait in seconds
--- @param poll number              polling interval in seconds
--- @return number|nil row          callback row or nil on timeout or loss of ownership
function WaitForCurrencyShopRow(addonName, itemId, price, canRead, timeout, poll)
    local deadline = os.time() + timeout
    while canRead() do
        if os.time() >= deadline then
            LogDebug("[MoLib] WaitForCurrencyShopRow: timed out -> nil")
            return nil
        end

        local row = FindCurrencyShopRow(addonName, itemId, price)
        if row then
            LogDebug(string.format("[MoLib] WaitForCurrencyShopRow: found row -> %s", tostring(row)))
            return row
        end

        Wait(poll)
    end

    LogDebug("[MoLib] WaitForCurrencyShopRow: lost shop ownership -> nil")
    return nil
end

--============================= ZONE =============================--

--============--
--    Zone    --
--============--

--- Helper to get the current zone ID
--- @return number zoneId    the current territory (zone) ID
function GetZoneID()
    local zoneId = Svc.ClientState.TerritoryType
    LogDebug(string.format("[MoLib] GetZoneID: current zone ID -> %d", zoneId))
    return zoneId
end

--------------------------------------------------------------------

--- Checks if the player is currently in the specified zone
--- @param zoneId number      the zone ID to check
--- @return boolean inZone    true if the current zone matches zoneId, false otherwise
function IsInZone(zoneId)
    local currentZone = GetZoneID()
    local result      = currentZone == zoneId
    LogDebug(string.format("[MoLib] IsInZone: %d -> %s (current: %d)", zoneId, tostring(result), currentZone))
    return result
end

--------------------------------------------------------------------

--- Retrieves the Territory ID of the currently flagged map
--- @return integer territoryId    the ID of the zone where the current map flag is set
function FlagZoneID()
    local territoryId = Instances.Map.Flag.TerritoryId
    LogDebug(string.format("[MoLib] FlagZoneID: %d", territoryId))
    return territoryId
end

--------------------------------------------------------------------

--- Returns the aetheryte name for a given zone ID
--- @param zoneId number    the ID of the zone
--- @return string? name    the name of the aetheryte, or nil if not found
function GetAetheryteName(zoneId)
    local territoryData = Excel.GetRow("TerritoryType", zoneId)
    if territoryData and territoryData.Aetheryte and territoryData.Aetheryte.PlaceName then
        return tostring(territoryData.Aetheryte.PlaceName.Name)
    else
        LogDebug(string.format("[MoLib] GetAetheryteName: could not resolve aetheryte name for zone ID: %d", zoneId))
        return nil
    end
end

--------------------------------------------------------------------

--- Shares one deadline across Lifestream, casting, zoning and optional arrival verification
--- @param location string                    destination location name
--- @param timeout number?                    [optional] seconds to wait (default 300), nonpositive values fail before travel
--- @param arrival (number|fun():boolean)?    [optional] destination zone ID or landmark check, nil checks readiness only
--- @return boolean success                   true when ready and any supplied check passes, false on refusal or timeout
--- @overload fun(location: string): boolean
--- @overload fun(location: string, timeout: number): boolean
function Teleport(location, timeout, arrival)
    timeout = timeout or 300
    if timeout <= 0 then
        LogDebug("[MoLib] Teleport: no time available")
        return false
    end

    local deadline = os.time() + timeout

    if not Lifestream(location, timeout) then
        return false
    end

    return WaitForTeleport(deadline - os.time(), arrival)
end

--------------------------------------------------------------------

--- Retries travel after 15 seconds and checks for late arrival before each attempt
--- An arrival also counts while a duty is queued
--- @param destination string              destination name
--- @param arrival number|fun():boolean    expected zone ID or destination check
--- @param logPrefix string                script prefix for the first retry notice
--- @param options table?                  [optional] travel and canContinue callbacks, attempts and readyTimeout
---                                        attempts defaults to unlimited, limited runs wait up to readyTimeout seconds for readiness per attempt (default 90)
--- @return boolean success                true on arrival, false on a limit or when the caller defers travel
--- @overload fun(destination: string, arrival: number|fun():boolean, logPrefix: string): boolean
function TravelWithRetry(destination, arrival, logPrefix, options)
    options            = options or {}
    local travel       = options.travel or Teleport
    local retryDelay   = 15
    local attempts     = 0
    local readyTimeout = options.readyTimeout or 90
    local notified     = false

    local function arrived()
        if type(arrival) == "number" then
            return IsInZone(arrival)
        end

        return arrival()
    end

    local function ready()
        return IsSettled() and not IsInDutyQueue()
    end

    while true do
        local deadline = os.time() + readyTimeout
        while not ready() do
            if options.canContinue and not options.canContinue() then
                return false
            end

            if IsSettled() and arrived() then
                return true
            end

            if options.attempts and os.time() >= deadline then
                LogDebug("[MoLib] TravelWithRetry: timed out waiting to travel")
                return false
            end

            Wait(0.5)
        end

        if options.canContinue and not options.canContinue() then
            return false
        end

        if arrived() then
            return true
        end

        if options.attempts and attempts >= options.attempts then
            return false
        end

        if attempts > 0 and not notified then
            Echo(string.format("Could not confirm arrival at %s. Retrying when ready..!!", destination), logPrefix)
            LogInfo(string.format("%s Could not confirm arrival at %s. Retrying when ready..!!", logPrefix, destination))
            notified = true
        end

        attempts = attempts + 1

        if travel(destination) then
            local retryAt = os.time() + retryDelay
            repeat
                if IsSettled() and arrived() then
                    return true
                end

                if options.canContinue and not options.canContinue() then
                    return false
                end

                Wait(0.5)
            until os.time() >= retryAt
        else
            Wait(retryDelay)
        end
    end
end

--------------------------------------------------------------------

--- Confirms the flagged zone with up to three travel attempts while the flag stays in that zone
--- @return boolean success    true in the flagged zone, false if unavailable, changed or unreachable
function TeleportFlagZone()
    local flag = Instances.Map.Flag
    if not flag or not flag.TerritoryId or flag.TerritoryId <= 0 then
        LogDebug("[MoLib] TeleportFlagZone: no map flag")
        return false
    end

    local zone = flag.TerritoryId
    if not IsBetweenAreas() and IsInZone(zone) then
        return true
    end

    local destination = GetAetheryteName(zone)
    if not destination or not destination:find("%S") then
        LogDebug("[MoLib] TeleportFlagZone: no aetheryte for the flagged zone")
        return false
    end

    local function sameFlag()
        local current = Instances.Map.Flag
        return current ~= nil and current.TerritoryId == zone
    end

    local function arrived()
        return sameFlag() and IsInZone(zone)
    end

    return TravelWithRetry(destination, arrived, LogPrefix or "[MoLib]", { attempts = 3, canContinue = sameFlag })
end

--============================ WEATHER ===========================--

--===============--
--    Weather    --
--===============--

--- Weather type names, keyed by Weather sheet row ID
--- Extend as needed; only includes weather currently referenced by EorzeaWeatherRates below
WeatherName = {
    [1]   = "Clear Skies",
    [2]   = "Fair Skies",
    [3]   = "Clouds",
    [4]   = "Fog",
    [5]   = "Wind",
    [6]   = "Gales",
    [7]   = "Rain",
    [8]   = "Showers",
    [9]   = "Thunder",
    [10]  = "Thunderstorms",
    [11]  = "Dust Storms",
    [15]  = "Snow",
    [49]  = "Umbral Wind",
    [50]  = "Umbral Static",
    [149] = "Astromagnetic Storms",
}

--- Maps territory IDs to cumulative weather chances as pairs of weather ID and upper bound
--- Source https://github.com/icykoneko/ff14-fish-tracker-app
EorzeaWeatherRates = {
    [1189] = {{1, 15}, {2, 55}, {3, 70}, {4, 85}, {7, 100}},
    [1188] = {{1, 25}, {2, 60}, {3, 75}, {4, 85}, {7, 95}, {8, 100}},
    [1192] = {{7, 10}, {4, 20}, {3, 40}, {2, 100}},
    [1185] = {{1, 40}, {2, 80}, {3, 85}, {4, 95}, {7, 100}},
    [1191] = {{2, 5}, {3, 25}, {4, 40}, {7, 45}, {10, 50}, {50, 100}},
    [1190] = {{1, 5}, {2, 50}, {3, 70}, {11, 85}, {6, 100}},
    [1187] = {{1, 20}, {2, 50}, {3, 70}, {4, 80}, {5, 90}, {15, 100}},
    [960]  = {{149, 15}, {2, 85}, {49, 100}},
    [958]  = {{15, 45}, {9, 50}, {7, 55}, {4, 60}, {3, 85}, {2, 95}, {1, 100}},
    [957]  = {{4, 10}, {7, 20}, {8, 25}, {1, 40}, {2, 80}, {3, 100}},
}

--------------------------------------------------------------------

--- Returns the current Eorzea hour and minute derived purely from the real-world clock
--- Eorzea time runs at a fixed ratio of real time (1 Eorzea hour = 175 real seconds);
--- no game memory access or external service is required
--- @param unixSeconds number?    [optional] real Unix timestamp to evaluate; defaults to now
--- @return integer hour          the current Eorzea hour (0-23)
--- @return integer minute        the current Eorzea minute (0-59)
--- @overload fun(): integer, integer
function GetEorzeaTime(unixSeconds)
    unixSeconds              = unixSeconds or os.time()
    local eorzeaTotalMinutes = math.floor(unixSeconds * 3600 / 175 / 60)
    local hour               = math.floor(eorzeaTotalMinutes / 60) % 24
    local minute             = eorzeaTotalMinutes % 60
    LogDebug(string.format("[MoLib] GetEorzeaTime: %d -> %02d:%02d", unixSeconds, hour, minute))
    return hour, minute
end

--------------------------------------------------------------------

--- Calculates the forecast target for the eight-hour Eorzea weather period containing the timestamp
--- @param unixSeconds number    real Unix timestamp to evaluate
--- @return integer target       forecast target value, 0-99
function GetWeatherForecastTarget(unixSeconds)
    local bell      = unixSeconds // 175
    local increment = (bell + 8 - (bell % 8)) % 24
    local totalDays = unixSeconds // 4200

    local calcBase = (totalDays * 100 + increment) & 0xFFFFFFFF
    local step1    = ((calcBase << 11) & 0xFFFFFFFF) ~ calcBase
    local step2    = (step1 >> 8) ~ step1

    return step2 % 100
end

--------------------------------------------------------------------

--- Resolves the active Weather ID for a zone at a given time using its cumulative rate table
--- @param territoryId number     the Territory ID of the zone (see EorzeaWeatherRates)
--- @param unixSeconds number?    [optional] real Unix timestamp to evaluate; defaults to now
--- @return integer? weatherId    the row ID of the active weather, or nil if the zone is unknown
--- @overload fun(territoryId: number): integer?
function GetCurrentWeatherId(territoryId, unixSeconds)
    unixSeconds = unixSeconds or os.time()
    local rates = EorzeaWeatherRates[territoryId]
    if not rates then
        LogDebug(string.format("[MoLib] GetCurrentWeatherId: no weather rates for territory %d", territoryId))
        return nil
    end

    local target = GetWeatherForecastTarget(unixSeconds)
    for _, entry in ipairs(rates) do
        local weatherId, cumulativeChance = entry[1], entry[2]
        if target < cumulativeChance then
            return weatherId
        end
    end

    return nil
end

--------------------------------------------------------------------

--- Resolves the display name of the active weather for a zone at a given time
--- @param territoryId number      the Territory ID of the zone (see EorzeaWeatherRates)
--- @param unixSeconds number?     [optional] real Unix timestamp to evaluate; defaults to now
--- @return string? weatherName    the name of the active weather, or nil if unresolvable
--- @overload fun(territoryId: number): string?
function GetCurrentWeatherName(territoryId, unixSeconds)
    local weatherId = GetCurrentWeatherId(territoryId, unixSeconds)
    return weatherId and WeatherName[weatherId] or nil
end

--------------------------------------------------------------------

--- Resolves the weather name from the previous 8-Eorzea-hour period for a zone
--- Useful for fish that require a weather transition (e.g. Rain after Clear Skies)
--- @param territoryId number      the Territory ID of the zone (see EorzeaWeatherRates)
--- @param unixSeconds number?     [optional] real Unix timestamp to evaluate; defaults to now
--- @return string? weatherName    the weather name of the previous period, or nil if unresolvable
--- @overload fun(territoryId: number): string?
function GetPreviousWeatherName(territoryId, unixSeconds)
    unixSeconds = unixSeconds or os.time()
    return GetCurrentWeatherName(territoryId, unixSeconds - 1400)
end

--============================ DUTIES ============================--

--===================--
--    Duty Finder    --
--===================--

--- Reads the current Duty Finder queue state
--- @return string state    None, Pending, Queued, Ready, Accepted, InContent or Unavailable
function DFGetQueueState()
    local df         = Instances and Instances.DutyFinder
    local queueState = df and df.QueueState
    if queueState == nil then
        return "Unavailable"
    end

    local state = ToCleanString(queueState)
    local names = { [0] = "None", "Pending", "Queued", "Ready", "Accepted", "InContent" }
    return names[tonumber(state)] or state
end

--------------------------------------------------------------------

--- Reads the completion flag for the current territory from the duty service
--- @return boolean|nil complete    true on a clear, false while incomplete, nil when unreadable
function DFIsDutyComplete()
    local service = Svc.DutyState
    local enum    = luanet and luanet.import_type and luanet.import_type("System.Enum")
    local flags   = enum and luanet.import_type("System.Reflection.BindingFlags")
    if not service or not enum or not flags then
        LogDebug("[MoLib] DFIsDutyComplete: duty service unavailable")
        return nil
    end

    local instance = enum.Parse(luanet.ctype(flags), "Instance,Public,NonPublic")
    local field    = service:GetType():GetField("dutyStateService", instance)
    local state    = field and field:GetValue(service) or service
    local property = state:GetType():GetProperty("CompletedThisTerritory", instance)
    if not property then
        LogDebug("[MoLib] DFIsDutyComplete: completion flag unavailable")
        return nil
    end

    local complete = property:GetValue(state)
    LogDebug(string.format("[MoLib] DFIsDutyComplete: %s", tostring(complete)))
    return complete
end

--------------------------------------------------------------------

--- Queues a duty through Duty Finder
--- @param dutyId number    the ContentFinderCondition ID
--- @return boolean sent    true if the queue command was sent
function DFQueueDuty(dutyId)
    if not dutyId then
        LogDebug("[MoLib] DFQueueDuty: no dutyId provided")
        return false
    end

    local df = Instances and Instances.DutyFinder
    if not df or not df.QueueDuty then
        LogDebug("[MoLib] DFQueueDuty: Instances.DutyFinder.QueueDuty not available")
        return false
    end

    LogDebug(string.format("[MoLib] DFQueueDuty: requesting dutyId = %s", tostring(dutyId)))
    df:QueueDuty(dutyId)
    return true
end

--------------------------------------------------------------------

--- Queues a roulette through Duty Finder
--- @param dutyId number    the roulette ID
--- @return boolean sent    true if the queue command was sent
function DFQueueRoulette(dutyId)
    if not dutyId then
        LogDebug("[MoLib] DFQueueRoulette: no dutyId provided")
        return false
    end

    local df = Instances and Instances.DutyFinder
    if not df or not df.QueueRoulette then
        LogDebug("[MoLib] DFQueueRoulette: Instances.DutyFinder.QueueRoulette not available")
        return false
    end

    LogDebug(string.format("[MoLib] DFQueueRoulette: requesting dutyId = %s", tostring(dutyId)))
    df:QueueRoulette(dutyId)
    return true
end

--------------------------------------------------------------------

--- Accepts a matching duty offer once and resets the acceptance flag when the window closes
--- @param destination number|string    territory ID or English duty name
--- @param accepted boolean?            [optional] previous result for this queue attempt (default false)
--- @return boolean accepted            true while the accepted offer remains visible, false otherwise
--- @overload fun(destination: number|string): boolean
function DFConfirmDuty(destination, accepted)
    if not IsAddonReady("ContentsFinderConfirm") then
        return false
    end

    if accepted then
        return true
    end

    local name = destination
    if type(destination) == "number" then
        local row = Excel.GetRow("TerritoryType", destination)
        name      = row and row.ContentFinderCondition and row.ContentFinderCondition.Name
    end

    if not name or not tostring(name):find("%S") then
        LogDebug("[MoLib] DFConfirmDuty: expected duty unavailable")
        return false
    end

    local texts = GetAddonTexts("ContentsFinderConfirm")
    if not texts then
        return false
    end

    local expected = tostring(name):lower():match("^%s*(.-)%s*$")
    for _, value in ipairs(texts) do
        local text = value:lower():match("^%s*(.-)%s*$")
        if text == expected and IsAddonReady("ContentsFinderConfirm") then
            LogDebug(string.format("[MoLib] DFConfirmDuty: accepting %s", expected))
            Execute("/click ContentsFinderConfirm Commence")
            return true
        end
    end

    LogDebug(string.format("[MoLib] DFConfirmDuty: no match for %s", expected))
    return false
end

--------------------------------------------------------------------

--- Requests withdrawal from a pending, queued or ready Duty Finder request
--- @return boolean sent    true if the cancellation command was sent
function DFCancelQueue()
    local df = Instances and Instances.DutyFinder
    if not df or not df.CancelQueue or IsBoundByDuty() or IsBetweenAreas() then
        return false
    end

    local state = DFGetQueueState()
    if state ~= "Pending" and state ~= "Queued" and state ~= "Ready" then
        return false
    end

    LogDebug(string.format("[MoLib] DFCancelQueue: withdrawing from %s queue", state))
    df:CancelQueue()
    return true
end

--------------------------------------------------------------------

--=====================--
--    Duty Settings    --
--=====================--

--- Enables or disables Unrestricted Party mode via the global Instances.DutyFinder interface
--- @param enable boolean      whether to enable (true) or disable (false) unrestricted party mode
--- @return boolean success    true if successfully applied, false otherwise
function DFSetUnrestrictedParty(enable)
    local df = Instances and Instances.DutyFinder
    if not df or type(enable) ~= "boolean" then
        LogDebug("[MoLib] DFSetUnrestrictedParty: invalid arguments or DutyFinder unavailable")
        return false
    end

    df.IsUnrestrictedParty = enable
    LogDebug(string.format("[MoLib] DFSetUnrestrictedParty: %s", enable and "Enabled" or "Disabled"))
    return true
end

--------------------------------------------------------------------

--- Enables or disables Level Sync mode via the global Instances.DutyFinder interface
--- @param enable boolean      whether to enable (true) or disable (false) level sync
--- @return boolean success    true if successfully applied, false otherwise
function DFSetLevelSync(enable)
    local df = Instances and Instances.DutyFinder
    if not df or type(enable) ~= "boolean" then
        LogDebug("[MoLib] DFSetLevelSync: invalid arguments or DutyFinder unavailable")
        return false
    end

    df.IsLevelSync = enable
    LogDebug(string.format("[MoLib] DFSetLevelSync: %s", enable and "Enabled" or "Disabled"))
    return true
end

--============================ PARTY =============================--

--=============--
--    Party    --
--=============--

--- Returns the current party size for regular and cross-world parties
--- @return number partyCount    current number of party members
function GetPartyCount()
    local partyCount = 0
    local partyType  = "none"

    if InfoProxyCrossRealm.IsCrossRealmParty() then
        partyCount = tonumber(InfoProxyCrossRealm.GetPartyMemberCount()) or 0
        partyType  = "cross-world"
    elseif Svc and Svc.Party then
        partyCount = tonumber(Svc.Party.Length) or 0
        partyType  = "regular"
    end

    LogDebug(string.format("[MoLib] GetPartyCount: %d (%s)", partyCount, partyType))

    return partyCount
end

--------------------------------------------------------------------

--- Checks whether the current party has exactly the requested number of members
--- @param requiredSize number         exact party size required
--- @return boolean hasRequiredSize    true if the current party size matches
function HasPartySize(requiredSize)
    local required = tonumber(requiredSize)
    if not required then
        LogDebug(string.format("[MoLib] HasPartySize: invalid required size: %s", tostring(requiredSize)))
        return false
    end

    local partyCount      = GetPartyCount()
    local hasRequiredSize = partyCount == required

    LogDebug(string.format("[MoLib] HasPartySize: %d / %d = %s", partyCount, required, tostring(hasRequiredSize)))

    return hasRequiredSize
end

--------------------------------------------------------------------

--- Waits for the exact party size and reports changes with the caller prefix
--- @param required number    required party size
--- @param prefix string      caller log prefix
--- @param interval number    seconds between checks
--- @param timeout number?    [optional] seconds to wait (default 300), nonpositive values check once
--- @return boolean ready     true when the party matches, false on timeout
--- @overload fun(required: number, prefix: string, interval: number): boolean
function WaitForRequiredParty(required, prefix, interval, timeout)
    local lastCount
    local ready = WaitUntil(function()
        local count = GetPartyCount()
        if count == required then
            return true
        end

        if count ~= lastCount then
            LogInfo(string.format("%s Waiting for party: %d/%d..!!", prefix, count, required))
            lastCount = count
        end

        return false
    end, timeout or 300, interval)

    LogDebug(string.format("[MoLib] WaitForRequiredParty: size %d -> %s", required, tostring(ready)))
    return ready
end

--=========================== UTILITIES ==========================--

--=================--
--    Utilities    --
--=================--

--- Converts a .NET value to text without the hash code added by NLua
--- @param value any       .NET userdata or a Lua value
--- @return string text    result of ToString for userdata or tostring for Lua values including nil
function ToCleanString(value)
    if type(value) == "userdata" then
        return value:ToString()
    end

    return tostring(value)
end

--------------------------------------------------------------------

--- Wrapper function to execute content via Engines.Run
--- @param content string    the name or identifier of the content to execute
--- @return nil
function Execute(content)
    LogDebug(string.format("[MoLib] Execute: content: %s", content))
    Engines.Run(content)
end

--------------------------------------------------------------------

--- Wrapper for /echo that safely converts and outputs any message type (string, number, boolean, etc)
--- @param msg any               the message to output
--- @param echoPrefix string?    [optional] prefix to prepend (default [MoLib])
--- @return nil
--- @overload fun(msg: any): nil
function Echo(msg, echoPrefix)
    local prefix  = echoPrefix or "[MoLib]"
    local message = (msg ~= nil) and tostring(msg) or "nil"
    Execute(string.format("/echo %s %s", prefix, message))
end

--------------------------------------------------------------------

--- Releases a key held by the caller
--- @param key string       key name
--- @param held boolean     whether the caller holds the key
--- @return boolean held    false after release, unchanged for an invalid key
function ReleaseHeldKey(key, held)
    if not held or type(key) ~= "string" or not key:match("^[%w_]+$") then
        LogDebug(string.format("[MoLib] ReleaseHeldKey: release skipped, held -> %s", tostring(held)))
        return held
    end

    Execute(string.format("/release %s", key))
    LogDebug(string.format("[MoLib] ReleaseHeldKey: release %s -> sent", key))
    return false
end

--------------------------------------------------------------------

--===============--
--    Plugins    --
--===============--

--- Collections that load a boss plugin, so only one of them should be on at a time
ActivityCollections = {
    "Dailies",
    "Weeklies",
    "Fates",
    "AutoDuty",
    "Crucible",
    "DeepDungeon",
    "FieldOperations",
    "PvP",
    "TreasureMaps",
    "Variant"
}

--------------------------------------------------------------------

--- Checks if a given plugin is installed and loaded
--- @param name string        the internal name of the plugin to check
--- @return boolean loaded    true if the plugin is installed and loaded, false otherwise
function HasPlugin(name)
    for plugin in luanet.each(Svc.PluginInterface.InstalledPlugins) do
        if plugin.InternalName == name and plugin.IsLoaded then
            LogDebug(string.format("[MoLib] HasPlugin: plugin '%s' found in InstalledPlugins", name))
            return true
        end
    end

    LogDebug(string.format("[MoLib] HasPlugin: plugin '%s' not found in InstalledPlugins list", name))
    return false
end

--------------------------------------------------------------------

--- Resolves a type from the assembly currently loaded by Dalamud for this plugin
--- @param assemblyName string       plugin internal name and assembly name
--- @param typeName string           fully qualified type name
--- @return System.Type|nil found    reflected type or nil if missing or ambiguous
function GetLoadedPluginType(assemblyName, typeName)
    local plugins = Svc and Svc.PluginInterface
    if not plugins or not plugins.GetPlugin or not luanet or not luanet.import_type or not luanet.each then
        LogDebug("[MoLib] GetLoadedPluginType: plugin lookup unavailable")
        return nil
    end

    local domain = luanet.import_type("System.AppDomain")
    if not domain then
        return nil
    end

    local current
    for assembly in luanet.each(domain.CurrentDomain:GetAssemblies()) do
        if assembly:GetName().Name == assemblyName then
            local plugin = plugins:GetPlugin(assembly)
            if plugin and plugin.IsLoaded and plugin.InternalName == assemblyName then
                if current then
                    LogDebug(string.format("[MoLib] GetLoadedPluginType: multiple active copies of %s", assemblyName))
                    return nil
                end

                current = assembly
            end
        end
    end

    local found = current and current:GetType(typeName)
    LogDebug(string.format("[MoLib] GetLoadedPluginType: %s -> %s", typeName, tostring(found ~= nil)))
    return found
end

--------------------------------------------------------------------

--- Checks that RotationSolver and BossModReborn AI both report inactivity
--- @return boolean idle    true when both plugins are idle, false otherwise
function CombatPluginsIdle()
    local idle = RotationSolverIsActive() == false and BossModRebornIsAIEnabled() == false
    LogDebug(string.format("[MoLib] CombatPluginsIdle: %s", tostring(idle)))
    return idle
end

--------------------------------------------------------------------

--- Resolves the internal Dalamud ProfileManager through CLR reflection
--- Dalamud does not expose plugin collections to plugins, so the manager is reached through its service container
--- The result is cached in ProfileReader; a failed lookup is cached too and never retried
--- @return table? reader    the manager with the properties needed to read it, or nil if it could not be resolved
function GetProfileReader()
    if ProfileReader or ProfileReaderFailed then
        return ProfileReader
    end

    ProfileReaderFailed = true

    local assembly    = Svc.PluginInterface:GetType().Assembly
    local managerType = assembly:GetType("Dalamud.Plugin.Internal.Profiles.ProfileManager")
    local profileType = assembly:GetType("Dalamud.Plugin.Internal.Profiles.Profile")
    local serviceType = assembly:GetType("Dalamud.Service`1")
    if not managerType or not profileType or not serviceType then
        LogDebug("[MoLib] GetProfileReader: Dalamud types were not found")
        return nil
    end

    local arrayProxy = luanet.import_type("System.Array")
    local typeType   = luanet.ctype(luanet.import_type("System.Type"))
    local objectType = luanet.ctype(luanet.import_type("System.Object"))

    local types = arrayProxy.CreateInstance(typeType, 1)
    types:SetValue(managerType, 0)

    local closedType = serviceType:MakeGenericType(types)
    local getMethod  = closedType and closedType:GetMethod("Get")
    if not getMethod then
        LogDebug("[MoLib] GetProfileReader: Dalamud service has no Get")
        return nil
    end

    local manager = getMethod:Invoke(nil, arrayProxy.CreateInstance(objectType, 0))
    if not manager then
        LogDebug("[MoLib] GetProfileReader: ProfileManager is not available")
        return nil
    end

    local reader = {
        manager  = manager,
        profiles = managerType:GetProperty("Profiles"),
        busy     = managerType:GetProperty("IsBusy"),
        name     = profileType:GetProperty("Name"),
        enabled  = profileType:GetProperty("IsEnabled"),
        default  = profileType:GetProperty("IsDefaultProfile"),
    }

    if not (reader.profiles and reader.busy and reader.name and reader.enabled and reader.default) then
        LogDebug("[MoLib] GetProfileReader: a ProfileManager property is missing")
        return nil
    end

    ProfileReader       = reader
    ProfileReaderFailed = false
    LogDebug("[MoLib] GetProfileReader: resolved Dalamud profile manager")
    return ProfileReader
end

--------------------------------------------------------------------

--- Checks if a plugin collection is on
--- @param collectionName string    the name of the collection
--- @return boolean? isEnabled      true if on, false if off, nil if it does not exist or could not be read
function IsCollectionEnabled(collectionName)
    local reader = GetProfileReader()
    if not reader then
        return nil
    end

    for profile in luanet.each(reader.profiles:GetValue(reader.manager)) do
        if not reader.default:GetValue(profile) and reader.name:GetValue(profile) == collectionName then
            local isEnabled = reader.enabled:GetValue(profile)
            LogDebug(string.format("[MoLib] IsCollectionEnabled: '%s' -> %s", collectionName, tostring(isEnabled)))
            return isEnabled
        end
    end

    LogDebug(string.format("[MoLib] IsCollectionEnabled: '%s' does not exist", collectionName))
    return nil
end

--------------------------------------------------------------------

--- Turns a plugin collection on or off and waits until Dalamud has applied it
--- @param collectionName string    the name of the collection
--- @param enabled boolean          true to turn it on, false to turn it off
--- @param timeout number?          [optional] timeout in seconds (default 90)
--- @return boolean success         true once the collection is in the wanted state, false otherwise
--- @overload fun(collectionName: string, enabled: boolean): boolean
function SetCollection(collectionName, enabled, timeout)
    local current = IsCollectionEnabled(collectionName)
    if current == nil then
        return false
    end

    if current ~= enabled then
        Execute(string.format("/%s %s", enabled and "xlenablecollection" or "xldisablecollection", collectionName))
    end

    timeout = timeout or 90

    local startTime = os.time()
    local reader    = GetProfileReader()
    if not reader then
        LogDebug("[MoLib] SetCollection: profile reader unavailable")
        return false
    end

    while IsCollectionEnabled(collectionName) ~= enabled or reader.busy:GetValue(reader.manager) do
        if (os.time() - startTime) >= timeout then
            LogDebug(string.format("[MoLib] SetCollection: '%s' timed out after %d seconds", collectionName, timeout))
            return false
        end

        Wait(1)
    end

    LogDebug(string.format("[MoLib] SetCollection: collection '%s' is %s", collectionName, enabled and "on" or "off"))
    return true
end

--------------------------------------------------------------------

--- Turns off every other activity collection that is on
--- @param collectionName string    the activity collection to leave alone
--- @param disabled string[]?       [optional] list to record changes before each request
--- @param timeout number?          [optional] seconds allowed per collection (default 90)
--- @return string[] disabled       collections to restore, including any unconfirmed change
--- @return boolean success         true if all requested changes were confirmed
--- @overload fun(collectionName: string): string[], boolean
--- @overload fun(collectionName: string, disabled: string[]): string[], boolean
function DisableOtherActivities(collectionName, disabled, timeout)
    disabled = disabled or {}

    for _, name in ipairs(ActivityCollections) do
        if name ~= collectionName and IsCollectionEnabled(name) then
            table.insert(disabled, name)
            if not SetCollection(name, false, timeout) then
                return disabled, false
            end
        end
    end

    return disabled, true
end

--------------------------------------------------------------------

--- @class StartCollectionOptions
--- @field unload? string       plugin that must not stay loaded, e.g. the other boss plugin
--- @field waitFor? string[]    plugins that must be loaded before it counts as ready
--- @field timeout? number      seconds allowed for each step (default 90)

--- Enables a collection for the current run and records changes for EndCollection
--- Refuses to start while another collection run is active or restoration is pending
--- @param collectionName string           the name of the collection
--- @param opts? StartCollectionOptions    [optional] options table
--- @return boolean success                true once the collection is on and its plugins are loaded
--- @return string reason                  why it failed, or an empty string
--- @overload fun(collectionName: string): boolean, string
function StartCollection(collectionName, opts)
    if RunCollection then
        return false, "call EndCollection before starting another collection"
    end

    opts = opts or {}

    local timeout    = opts.timeout or 90
    local wasEnabled = IsCollectionEnabled(collectionName)
    if wasEnabled == nil then
        return false, string.format("%s does not exist or could not be read", collectionName)
    end

    RunCollection = { name = collectionName, others = {} }

    local _, success = DisableOtherActivities(collectionName, RunCollection.others, timeout)
    if not success then
        return false, "another activity collection did not turn off"
    end

    if opts.unload and not WaitForPlugin(opts.unload, false, timeout) then
        return false, string.format("%s is still loaded by another collection", opts.unload)
    end

    if not wasEnabled then
        RunCollection.restoreTarget = false
    end

    if not SetCollection(collectionName, true, timeout) then
        return false, string.format("%s did not turn on", collectionName)
    end

    for _, plugin in ipairs(opts.waitFor or {}) do
        if not WaitForPlugin(plugin, true, timeout) then
            return false, string.format("%s did not load with %s", plugin, collectionName)
        end
    end

    LogDebug(string.format("[MoLib] StartCollection: '%s' ready", collectionName))
    return true, ""
end

--------------------------------------------------------------------

--- Waits until the collection from StartCollection is the only activity on again and switches back on timeout
--- @param timeout number?     [optional] seconds to wait before switching back (default 120)
--- @return boolean success    true once the collection is on and no other activity is, false otherwise
--- @overload fun(): boolean
function ResumeCollection(timeout)
    if not RunCollection or RunCollection.restoring then
        return false
    end

    timeout = timeout or 120

    local startTime = os.time()
    local reader    = GetProfileReader()
    if not reader then
        LogDebug("[MoLib] ResumeCollection: profile reader unavailable")
        return false
    end

    while (os.time() - startTime) < timeout do
        local ready = IsCollectionEnabled(RunCollection.name) and not reader.busy:GetValue(reader.manager)

        for _, name in ipairs(ActivityCollections) do
            if name ~= RunCollection.name and IsCollectionEnabled(name) then
                ready = false
            end
        end

        if ready then
            return true
        end

        Wait(1)
    end

    LogDebug(string.format("[MoLib] ResumeCollection: switching back to '%s'", RunCollection.name))
    local _, success = DisableOtherActivities(RunCollection.name)
    return success and SetCollection(RunCollection.name, true)
end

--------------------------------------------------------------------

--- @class ToggleOptions
--- @field runAfterEnable? string      nonblank macro name without control characters to run after enabling
--- @field shouldRun? fun():boolean    function to decide whether to run the post-enable macro
--- @field waitFor? string[]           plugins that must be loaded before the post-enable macro runs

--- Toggles a collection and restores the previous collections if the switch or plugin checks fail
--- Refuses to run while a collection run is active or restoration is pending
--- @param collectionName string    the name of the collection to toggle
--- @param opts? ToggleOptions      [optional] options table
--- @return string state            Disabled, Enabled, Running or Failed
--- @overload fun(collectionName: string): string
function ToggleCollection(collectionName, opts)
    if RunCollection then
        LogDebug("[MoLib] ToggleCollection: call EndCollection before toggling another collection")
        return "Failed"
    end

    opts = opts or {}

    local macroName = opts.runAfterEnable
    if macroName ~= nil and (type(macroName) ~= "string" or not macroName:find("%S") or macroName:find("%c")) then
        LogDebug("[MoLib] ToggleCollection: invalid runAfterEnable macro name")
        return "Failed"
    end

    local isEnabled = IsCollectionEnabled(collectionName)
    if isEnabled == nil then
        return "Failed"
    end

    local function rollback(reason)
        LogDebug(string.format("[MoLib] ToggleCollection: %s failed - %s", collectionName, reason))
        if not EndCollection() then
            LogDebug(string.format("[MoLib] ToggleCollection: failed to restore collections after toggling %s", collectionName))
        end

        return "Failed"
    end

    RunCollection = { name = collectionName, others = {} }

    if not isEnabled then
        for _, name in ipairs(ActivityCollections) do
            if name == collectionName then
                local _, success = DisableOtherActivities(collectionName, RunCollection.others)
                if not success then
                    return rollback("another activity did not turn off")
                end

                break
            end
        end
    end

    RunCollection.restoreTarget = isEnabled

    if not SetCollection(collectionName, not isEnabled) then
        return rollback("collection change was not confirmed")
    end

    if isEnabled then
        RunCollection = nil
        return "Disabled"
    end

    for _, plugin in ipairs(opts.waitFor or {}) do
        if not WaitForPlugin(plugin) then
            return rollback(string.format("%s did not load", plugin))
        end
    end

    RunCollection = nil

    if macroName and (type(opts.shouldRun) ~= "function" or opts.shouldRun()) then
        Execute("/snd")
        Wait(1)
        Execute(string.format("/snd run %s", macroName))
        return "Running"
    end

    return "Enabled"
end

--------------------------------------------------------------------

--- Turns a list of collections back on
--- @param collectionNames string[]    the collections returned by DisableOtherActivities
--- @return boolean success            true if all of them are on
--- @return string[] pending           only the collections that still need to be restored
function RestoreCollections(collectionNames)
    local pending = {}

    for _, name in ipairs(collectionNames) do
        if not SetCollection(name, true) then
            table.insert(pending, name)
            LogDebug(string.format("[MoLib] RestoreCollections: could not enable %s", name))
        end
    end

    return #pending == 0, pending
end

--------------------------------------------------------------------

--- Puts collections back as they were before StartCollection and keeps failed steps for the next call
--- @return boolean success    true if every requested change has been restored
function EndCollection()
    local run = RunCollection
    if not run then
        return true
    end

    run.restoring = true

    local targetRestored = run.restoreTarget == nil or SetCollection(run.name, run.restoreTarget)
    if targetRestored then
        run.restoreTarget = nil
    else
        LogDebug(string.format("[MoLib] EndCollection: could not restore %s", run.name))
    end

    local othersRestored, pending = RestoreCollections(run.others)
    local success                 = targetRestored and othersRestored
    run.others                    = pending

    if success then
        RunCollection = nil
    end

    LogDebug(string.format("[MoLib] EndCollection: '%s' -> %s", run.name, tostring(success)))
    return success
end

--------------------------------------------------------------------

--- Waits until a given plugin is loaded, or unloaded, e.g. after toggling a collection
--- @param name string         the internal name of the plugin to wait for
--- @param loaded boolean?     [optional] true waits for the plugin to load, false for it to unload (default true)
--- @param timeout number?     [optional] timeout in seconds (default 60)
--- @return boolean success    true if the plugin reached the state within the timeout, false if timed out
--- @overload fun(name: string): boolean
--- @overload fun(name: string, loaded: boolean): boolean
function WaitForPlugin(name, loaded, timeout)
    if loaded == nil then
        loaded = true
    end

    timeout         = timeout or 60
    local startTime = os.time()
    LogDebug(string.format("[MoLib] WaitForPlugin: waiting for plugin '%s' to be %s", name, loaded and "loaded" or "unloaded"))

    while HasPlugin(name) ~= loaded do
        if (os.time() - startTime) >= timeout then
            LogDebug(string.format("[MoLib] WaitForPlugin: '%s' timed out after %.0f seconds", name, timeout))
            return false
        end

        Wait(1)
    end

    LogDebug(string.format("[MoLib] WaitForPlugin: plugin '%s' is %s", name, loaded and "loaded" or "unloaded"))
    return true
end

--------------------------------------------------------------------

--==============--
--    Macros    --
--==============--

--- Resolves the internal SND IMacroScheduler through CLR reflection
--- SND does not expose the scheduler to Lua, so it is reached through the private service provider of the Plugin singleton
--- The resolved scheduler is cached in MacroScheduler; a failed lookup is cached too and never retried
--- @return IMacroScheduler? scheduler    the IMacroScheduler instance, or nil if it could not be resolved
function GetMacroScheduler()
    if MacroScheduler or MacroSchedulerFailed then
        return MacroScheduler
    end

    MacroSchedulerFailed = true

    luanet.load_assembly("SomethingNeedDoing")

    local enumProxy         = luanet.import_type("System.Enum")
    local pluginProxy       = luanet.import_type("SomethingNeedDoing.Plugin")
    local schedulerProxy    = luanet.import_type("SomethingNeedDoing.Core.Interfaces.IMacroScheduler")
    local bindingFlagsProxy = luanet.import_type("System.Reflection.BindingFlags")
    if not pluginProxy or not schedulerProxy or not bindingFlagsProxy then
        LogDebug("[MoLib] GetMacroScheduler: SND types could not be imported")
        return nil
    end

    local pluginType       = luanet.ctype(pluginProxy)
    local schedulerType    = luanet.ctype(schedulerProxy)
    local bindingFlagsType = luanet.ctype(bindingFlagsProxy)

    local staticNonPublic   = enumProxy.Parse(bindingFlagsType, "Static,NonPublic")
    local instanceNonPublic = enumProxy.Parse(bindingFlagsType, "Instance,NonPublic")

    local pluginField = pluginType:GetField("<P>k__BackingField", staticNonPublic)
    if not pluginField then
        LogDebug("[MoLib] GetMacroScheduler: SND no longer exposes Plugin.P")
        return nil
    end

    local plugin = pluginField:GetValue(nil)
    if not plugin then
        LogDebug("[MoLib] GetMacroScheduler: SND plugin instance is not available")
        return nil
    end

    local configField = pluginType:GetField("<C>k__BackingField", staticNonPublic)
    if configField then
        SndConfig = configField:GetValue(nil)
    else
        LogDebug("[MoLib] GetMacroScheduler: SND no longer exposes Plugin.C")
    end

    local hostField = pluginType:GetField("_host", instanceNonPublic)
    if not hostField then
        LogDebug("[MoLib] GetMacroScheduler: SND no longer exposes _host")
        return nil
    end

    local host = hostField:GetValue(plugin)
    if not host then
        LogDebug("[MoLib] GetMacroScheduler: SND host is not available")
        return nil
    end

    local servicesProperty = hostField.FieldType:GetProperty("Services")
    if not servicesProperty then
        LogDebug("[MoLib] GetMacroScheduler: SND host no longer exposes Services")
        return nil
    end

    local serviceProvider = servicesProperty:GetValue(host)
    if not serviceProvider then
        LogDebug("[MoLib] GetMacroScheduler: SND service provider is not available")
        return nil
    end

    local scheduler = serviceProvider:GetService(schedulerType)
    if not scheduler then
        LogDebug("[MoLib] GetMacroScheduler: SND did not resolve an IMacroScheduler")
        return nil
    end

    MacroScheduler       = scheduler
    MacroSchedulerFailed = false
    LogDebug("[MoLib] GetMacroScheduler: resolved SND macro scheduler")
    return MacroScheduler
end

--------------------------------------------------------------------

--- Returns the names of every macro SND knows about, running or not
--- Reads the SND config, which is the same list the SND window shows, so a name can be checked before running it
--- @return table names    a set of macro names keyed by name; empty when the list could not be read
function GetKnownMacroNames()
    local names = {}

    if not GetMacroScheduler() or not SndConfig then
        LogDebug("[MoLib] GetKnownMacroNames: SND config is not available")
        return names
    end

    local macros
    local configType     = SndConfig:GetType()
    local macrosProperty = configType:GetProperty("Macros")
    if macrosProperty then
        macros = macrosProperty:GetValue(SndConfig)
    else
        local macrosField = configType:GetField("Macros")
        if macrosField then
            macros = macrosField:GetValue(SndConfig)
        end
    end

    if not macros then
        LogDebug("[MoLib] GetKnownMacroNames: SND config does not expose a macro list")
        return names
    end

    local count      = 0
    local enumerator = macros:GetEnumerator()
    while enumerator:MoveNext() do
        local name = enumerator.Current.Name
        if name then
            names[tostring(name)] = true
            count = count + 1
        end
    end

    LogDebug(string.format("[MoLib] GetKnownMacroNames: SND knows %d macros", count))
    return names
end

--------------------------------------------------------------------

--===================--
--    Macro State    --
--===================--

--- Checks whether a macro state is Ready, Running or Paused
--- @param state string       state returned by the SND scheduler
--- @return boolean active    true for Ready, Running or Paused
function IsActiveMacroState(state)
    return state == "Ready" or state == "Running" or state == "Paused"
end

--------------------------------------------------------------------

--- Reads the exact SND state and prefers an active run over a stale terminal entry
--- @param macroName string    exact macro name
--- @return string state       SND state, Missing or Unavailable
--- @return SndMacro? macro    matching scheduler entry
function GetMacroRunState(macroName)
    local scheduler = GetMacroScheduler()
    if not scheduler then
        return "Unavailable"
    end

    local lastState = "Missing"
    local lastMacro = nil
    local macros    = scheduler:GetMacros():GetEnumerator()
    while macros:MoveNext() do
        local macro = macros.Current
        if tostring(macro.Name) == macroName then
            local state = ToCleanString(macro.State)
            if IsActiveMacroState(state) then
                return state, macro
            end

            lastState = state
            lastMacro = macro
        end
    end

    return lastState, lastMacro
end

--------------------------------------------------------------------

--- Checks whether an SND macro with the given name is currently running
--- Matches on the exact macro name, since SND also lists internal helper entries such as Temporary Macro
--- Returns false when the scheduler is unavailable, so check GetMacroScheduler before relying on the result
--- @param macroName string    the exact name of the macro to look for
--- @return boolean running    true if the macro is ready, running or paused
function IsMacroRunning(macroName)
    local state = GetMacroRunState(macroName)
    return IsActiveMacroState(state)
end

--------------------------------------------------------------------

--- @class RunMacroOptions
--- @field startTimeout? number    seconds to wait for startup before stopping a queued child (default 10)
--- @field runTimeout? number      maximum run time in seconds (nil means no limit, 0 stops a new run immediately)
--- @field pollInterval? number    seconds between running checks while waiting (default 1)

--- Starts a macro and waits for an observed terminal state
--- SND can also report Completed for an externally stopped macro
--- @param macroName string         exact nonblank name excluding double quotes, control characters and the reserved name all
--- @param opts? RunMacroOptions    [optional] nil uses 10 seconds for startup, no run limit and 1 second polls
--- @return boolean success         true only when SND reports Completed for the new run
--- @return string outcome          observed state, InvalidName, AlreadyRunning, Unavailable, StartTimeout, RunTimeout or Unknown
--- @overload fun(macroName: string): boolean, string
function RunMacroAndWait(macroName, opts)
    opts               = opts or {}
    local startTimeout = opts.startTimeout or 10
    local startupPoll  = 0.1
    local runTimeout   = opts.runTimeout
    local pollInterval = opts.pollInterval or 1
    if type(macroName) ~= "string" or macroName:find('[%c"]') or not macroName:find("%S") or macroName:lower():match("^%s*all%s*$") then
        return false, "InvalidName"
    end

    local before, previous = GetMacroRunState(macroName)
    if before == "Unavailable" then
        LogDebug(string.format("[MoLib] RunMacroAndWait: scheduler unavailable for %s", macroName))
        return false, before
    end

    if IsActiveMacroState(before) then
        LogDebug(string.format("[MoLib] RunMacroAndWait: %s already running", macroName))
        return false, "AlreadyRunning"
    end

    LogDebug(string.format("[MoLib] RunMacroAndWait: starting %s", macroName))
    Execute(string.format("/snd run %s", macroName))

    local startTime = os.time()
    local runStart  = nil
    local tracked   = nil

    while true do
        local state, macro = GetMacroRunState(macroName)
        if state == "Unavailable" then
            return false, state
        end

        if tracked and macro and macro.Id ~= tracked.Id then
            LogDebug(string.format("[MoLib] RunMacroAndWait: scheduler entry changed for %s", macroName))
            return false, "Unknown"
        end

        if tracked and not macro then
            state = ToCleanString(tracked.State)

            if IsActiveMacroState(state) then
                state = "Unknown"
            end
        end

        if state == "Ready" then
            tracked = macro
        end

        local changed  = macro and (state ~= before or not previous or macro.Id ~= previous.Id)
        local terminal = state ~= "Ready" and state ~= "Unknown"

        if state == "Running" or state == "Paused" then
            tracked  = macro
            runStart = runStart or os.time()

            if runTimeout and os.time() - runStart >= runTimeout then
                LogDebug(string.format("[MoLib] RunMacroAndWait: stopping %s after %gs", macroName, runTimeout))
                StopRunningMacros(macroName)
                return false, "RunTimeout"
            end

            Wait(pollInterval)
        elseif (tracked and state ~= "Ready") or (changed and terminal and os.time() - startTime >= startTimeout) then
            if state == "Completed" then
                LogDebug(string.format("[MoLib] RunMacroAndWait: completed -> %s", macroName))
                return true, state
            end

            LogDebug(string.format("[MoLib] RunMacroAndWait: %s ended with state -> %s", macroName, state))
            return false, state
        elseif os.time() - startTime >= startTimeout then
            if tracked and state == "Ready" then
                LogDebug(string.format("[MoLib] RunMacroAndWait: stopping queued macro %s after %gs", macroName, startTimeout))
                StopRunningMacros(macroName)
            else
                LogDebug(string.format("[MoLib] RunMacroAndWait: no new run observed for %s within %gs", macroName, startTimeout))
            end

            return false, "StartTimeout"
        else
            Wait(startupPoll)
        end
    end
end

--------------------------------------------------------------------

--- Requests a stop for one named macro and ignores invalid or reserved names
--- @param macroName string    macro name excluding blank names, quotes, control characters and the reserved name all
--- @return nil
function StopRunningMacros(macroName)
    if type(macroName) ~= "string" or macroName:find('[%c"]') then
        LogDebug("[MoLib] StopRunningMacros: invalid macro name")
        return
    end

    macroName = macroName:match("^%s*(.-)%s*$")
    if macroName == "" or macroName:lower() == "all" then
        LogDebug("[MoLib] StopRunningMacros: blank or reserved macro name")
        return
    end

    LogDebug(string.format("[MoLib] StopRunningMacros: stopping macro -> %s", macroName))
    Execute(string.format("/snd stop %s", macroName))
end

--------------------------------------------------------------------

--======================--
--    Macro Chainers    --
--======================--

--- Identifies the running chainer by its configured list and skips native SND helpers
--- @param macrosToRun SndMacroList    the MacrosToRun list returned by Config.Get
--- @param defaultName string          fallback when the owning entry cannot be identified
--- @param logPrefix? string           [optional] caller log prefix, defaults to [MoLib]
--- @return string? name               nil if the scheduler is unavailable
--- @overload fun(macrosToRun: SndMacroList, defaultName: string): string?
function GetChainerName(macrosToRun, defaultName, logPrefix)
    logPrefix       = logPrefix or "[MoLib]"
    local scheduler = GetMacroScheduler()
    if not scheduler then
        LogInfo(string.format("%s SND macro scheduler unavailable, cannot track macros. Aborting..!!", logPrefix))
        return
    end

    local macros = scheduler:GetMacros():GetEnumerator()
    while macros:MoveNext() do
        local macro = macros.Current
        local name  = tostring(macro.Name)
        if name ~= "Temporary Macro" and not tostring(macro.Id):find("_native_", 1, true) then
            local configs = macro.Metadata and macro.Metadata.Configs
            if configs and configs:ContainsKey("MacrosToRun") then
                local setting = configs["MacrosToRun"]
                if setting and macrosToRun:Equals(setting.Value) then
                    LogDebug(string.format("[MoLib] GetChainerName: detected name for %s -> %s", logPrefix, name))
                    return name
                end
            end
        end
    end

    LogDebug(string.format("[MoLib] GetChainerName: fallback for %s -> %s", logPrefix, defaultName))
    return defaultName
end

--------------------------------------------------------------------

--- Waits for an existing macro to finish and leaves it running on timeout
--- @param macroName string         exact name of the running macro
--- @param opts? RunMacroOptions    [optional] runTimeout in seconds (nil or 0 unlimited), pollInterval defaults to 1 second
--- @param logPrefix? string        [optional] caller prefix, defaults to [MoLib]
--- @return boolean finished        false if the wait timed out
--- @overload fun(macroName: string): boolean
--- @overload fun(macroName: string, opts: RunMacroOptions): boolean
function WaitForExistingMacro(macroName, opts, logPrefix)
    opts      = opts or {}
    logPrefix = logPrefix or "[MoLib]"

    LogInfo(string.format("%s Waiting for macro already running -> %s..!!", logPrefix, macroName))

    local startTime    = os.time()
    local runTimeout   = opts.runTimeout
    local pollInterval = opts.pollInterval or 1
    while IsMacroRunning(macroName) do
        if runTimeout and runTimeout > 0 and (os.time() - startTime) >= runTimeout then
            LogInfo(string.format("%s Timed out waiting, leaving macro running -> %s..!!", logPrefix, macroName))
            return false
        end

        Wait(pollInterval)
    end

    LogInfo(string.format("%s Macro stopped running -> %s..!!", logPrefix, macroName))
    return true
end

--============================ ACTIONS ===========================--

--===============--
--    Actions    --
--===============--

--- Executes an action based on its ID and type
--- @param actionID number       the ID of the action to execute
--- @param actionType number?    [optional] the type of the action (default ActionType.Action)
--- @return nil
--- @overload fun(actionID: number): nil
function ExecuteAction(actionID, actionType)
    actionType = actionType or ActionType.Action
    LogDebug(string.format("[MoLib] ExecuteAction: ID = %s, type = %s", tostring(actionID), tostring(actionType)))
    Actions.ExecuteAction(actionID, actionType)
end

--------------------------------------------------------------------

--- Executes a general action based on its ID
--- @param actionID number    the ID of the general action to execute
--- @return nil
function ExecuteGeneralAction(actionID)
    LogDebug(string.format("[MoLib] ExecuteGeneralAction: ID = %s", tostring(actionID)))
    Actions.ExecuteGeneralAction(actionID)
end

--------------------------------------------------------------------

--- Turns off an active stance using its matching status and action keys
--- @param delay number      seconds to pause after requesting the action
--- @param stance string?    [optional] shared key in CharacterStatus and CharacterAction.Actions (default defiance)
--- @return nil
--- @overload fun(delay: number): nil
function ExecuteStanceAction(delay, stance)
    if stance == nil then
        stance = "defiance"
    end

    local status = CharacterStatus[stance]
    local action = CharacterAction.Actions[stance]
    if not status or not action then
        LogDebug(string.format("[MoLib] ExecuteStanceAction: unknown stance %s", tostring(stance)))
        return
    end

    if IsPlayerAvailable() and HasStatusId(status) then
        LogDebug(string.format("[MoLib] ExecuteStanceAction: turning off %s", stance))
        ExecuteAction(action)
        Wait(delay)
    end
end

--=========================== INVENTORY ==========================--

--=================--
--    Inventory    --
--=================--

--- Triple Triad card item IDs, filled on the first call to CountTripleTriadCards
TripleTriadCardIds = {}

--------------------------------------------------------------------

--- Returns the number of free inventory slots the player currently has
--- @return number freeSlots    the count of free inventory slots
function GetInventoryFreeSlotCount()
    local freeSlots = Inventory.GetFreeInventorySlots()
    LogDebug(string.format("[MoLib] GetInventoryFreeSlotCount: checked inventory: %d free slots available", freeSlots))
    return freeSlots
end

--------------------------------------------------------------------

--- Totals NQ and HQ items plus collectables rated one or higher
--- Passes encoded and event item IDs directly to SND without querying other qualities
--- @param itemId number    base item ID for a total or a specific encoded or event item ID
--- @return number count    total for a base item ID or the SND count for other IDs
function GetItemCount(itemId)
    local normal = Inventory.GetItemCount(itemId)

    if itemId >= 500000 then
        LogDebug(string.format("[MoLib] GetItemCount: item %d, count = %d", itemId, normal))
        return normal
    end

    local hq          = Inventory.GetHqItemCount(itemId)
    local collectable = Inventory.GetCollectableItemCount(itemId, 1)
    local total       = normal + hq + collectable
    LogDebug(string.format("[MoLib] GetItemCount: item %d, NQ = %d, HQ = %d, collectable = %d, total = %d", itemId, normal, hq, collectable, total))
    return total
end

--------------------------------------------------------------------

--- Counts Triple Triad card items currently held in inventory
--- Caches only item IDs after the first successful scan and reads live counts on every call
--- @return number total    cards in inventory, or zero if the item sheet is unavailable
function CountTripleTriadCards()
    if #TripleTriadCardIds == 0 then
        local itemSheet = Excel.GetSheet("Item")
        if not itemSheet or not itemSheet.Count or itemSheet.Count <= 0 then
            LogDebug("[MoLib] CountTripleTriadCards: item sheet unavailable")
            return 0
        end

        local ids = {}
        for index = 0, itemSheet.Count - 1 do
            local row      = itemSheet:GetRow(index)
            local category = row and row.ItemUICategory
            if category and category.Name == "Triple Triad Card" then
                ids[#ids + 1] = row.RowId
            end

            if index % 500 == 499 then
                Wait(0.01)
            end
        end

        TripleTriadCardIds = ids
        LogDebug(string.format("[MoLib] CountTripleTriadCards: cached item IDs -> %d", #ids))
    end

    local total = 0
    for _, itemId in ipairs(TripleTriadCardIds) do
        total = total + (Inventory.GetItemCount(itemId) or 0)
    end

    LogDebug(string.format("[MoLib] CountTripleTriadCards: inventory total -> %d", total))
    return total
end

--=========================== INSTANCE ===========================--

--================--
--    Instance    --
--================--

--- Checks if the player can leave the current instanced content
--- @return boolean canLeave    true if the player can leave the instance, false otherwise
function CanLeaveInstance()
    local canLeave = InstancedContent.CanLeaveCurrentContent()
    LogDebug(string.format("[MoLib] CanLeaveInstance: %s", tostring(canLeave)))
    return canLeave
end

--------------------------------------------------------------------

--- Attempts to leave the current instanced content if allowed
--- @return boolean success    true if a leave request was issued, false otherwise
function LeaveInstance()
    if CanLeaveInstance() then
        LogDebug("[MoLib] LeaveInstance: leaving instanced content")
        InstancedContent.LeaveCurrentContent()
        return true
    else
        LogDebug("[MoLib] LeaveInstance: cannot leave instance at this time")
        return false
    end
end

--------------------------------------------------------------------

--=====================--
--    Duty Recovery    --
--=====================--

--- Reads the current content identity for a loaded duty
--- @return number? id      positive content ID or nil while unavailable
--- @return string? kind    content type name or nil while unavailable
function ReadDutyContent()
    if not InstancedContent or not InstancedContent.GetCurrentContentId or not InstancedContent.GetCurrentContentType or IsBetweenAreas() or not IsBoundByDuty() then
        return nil, nil
    end

    local id   = InstancedContent.GetCurrentContentId()
    local kind = InstancedContent.GetCurrentContentType()
    if not id or id <= 0 or kind == nil then
        return nil, nil
    end

    return id, ToCleanString(kind)
end

--------------------------------------------------------------------

--- Identifies an expired solo duty that still refuses exit between macros
--- @return string? key    content type and ID, nil when a fresh handoff check is needed
function RefusedDuty()
    local id, kind = ReadDutyContent()
    if not id or InstancedContent.ContentTimeLeft ~= 0 or GetPartyCount() > 1 or IsInCombat() or IsDead() or IsOccupiedInCutScene() or not IsPlayerAvailable() then
        return nil
    end

    if (HasPlugin("AutoDuty") and not AutoDutyIsIdle()) or not InstancedContent.CanLeaveCurrentContent or CanLeaveInstance() then
        return nil
    end

    return string.format("%s:%s", kind, id)
end

--------------------------------------------------------------------

--- @class DutyWatch
--- @field limit? number            fallback minutes, nil reads the instance sheet when applicable and 0 uses 180 minutes
--- @field deadline? number         absolute expiry in epoch seconds, nil until first checked
--- @field measured? boolean        true after a running game clock replaces the fallback
--- @field contentId? number        positive content ID observed in the entry zone, nil until confirmed
--- @field contentType? string      content type paired with the entry ID, nil until confirmed
--- @field sample? table            last positive clock sample with identity and epoch seconds, nil until available
--- @field nextCancel? number       earliest owned entry queue retry in epoch seconds, nil before the first request
--- @field refused? string          expired duty still refusing exit on timeout, nil otherwise
--- @field partyBlocked? boolean    true while a party blocks duty recovery
--- @field ownsQueue? boolean       true only for a queue requested by the caller, otherwise nil or false

--- Matches the entry territory or the same confirmed duty in another territory
--- @param watch DutyWatch        state for one duty
--- @param expectedZone number    territory ID of the duty entrance
--- @return boolean matches       false outside a loaded duty or when the duty identity differs
function MatchesDuty(watch, expectedZone)
    if IsBetweenAreas() or not IsBoundByDuty() then
        return false
    end

    local id, kind = ReadDutyContent()
    if watch.contentId and id then
        return watch.contentId == id and watch.contentType == kind
    end

    if not IsInZone(expectedZone) then
        return false
    end

    if id and (not Svc or not Svc.DutyState or Svc.DutyState.IsDutyStarted) then
        watch.contentId   = id
        watch.contentType = kind
    end

    return true
end

--------------------------------------------------------------------

--- Replaces the fallback once two readings confirm a running clock for the same duty
--- @param watch DutyWatch     state for one duty, initially empty unless fallback or identity is supplied
--- @return number deadline    epoch seconds including a 30 minute margin, with a 180 minute fallback for missing limits
function DutyDeadline(watch)
    local secondsPerMinute = 60
    local marginMinutes    = 30
    local fallbackMinutes  = 180
    local driftSeconds     = 1
    local now              = os.time()

    if watch.measured then
        return watch.deadline
    end

    local id, kind = ReadDutyContent()

    if not watch.deadline then
        local limit = watch.limit
        if not limit and id and kind == "Instance" then
            limit = tonumber(GetAttribute("InstanceContent", id, "TimeLimitmin"))
        end

        watch.deadline = now + ((limit and limit > 0 and limit or fallbackMinutes) + marginMinutes) * secondsPerMinute
    end

    if not id or (watch.contentId and (watch.contentId ~= id or watch.contentType ~= kind)) or (Svc and Svc.DutyState and not Svc.DutyState.IsDutyStarted) then
        watch.sample = nil
        return watch.deadline
    end

    local left = InstancedContent.ContentTimeLeft
    if not left or left <= 0 then
        watch.sample = nil
        return watch.deadline
    end

    local sample = watch.sample
    if sample and sample.id == id and sample.kind == kind and now > sample.at and left < sample.left and math.abs(sample.left - left - (now - sample.at)) <= driftSeconds then
        watch.deadline = now + math.ceil(left) + marginMinutes * secondsPerMinute
        watch.measured = true
        watch.sample   = nil
    elseif not sample or now ~= sample.at or sample.id ~= id or sample.kind ~= kind or left > sample.left then
        watch.sample = { id = id, kind = kind, at = now, left = left }
    end

    return watch.deadline
end

--------------------------------------------------------------------

--- Reports duty handoff progress in chat and the log
--- @param prefix string     caller log prefix
--- @param source string     macro or duty name
--- @param message string    progress text without trailing punctuation
--- @return nil
function DutyReleaseMessage(prefix, source, message)
    Echo(string.format("%s: %s..!!", source, message), prefix)
    LogInfo(string.format("%s %s: %s..!!", prefix, source, message))
end

--------------------------------------------------------------------

--- Waits for a free player and retries permitted solo exits every 10 seconds
--- Between macros waits for AutoDuty to go idle and leaves a subsequent duty alone
--- @param watch DutyWatch         state for one handoff, timing and ownership cleared on success
--- @param source string           macro or duty name for progress reports
--- @param prefix string           caller log prefix
--- @param expectedZone? number    recover this zone immediately, nil waits for the duty cap or 90 idle seconds
--- @param timeout? number         recovery budget in seconds after any grace, default 300, 0 checks readiness only
--- @return boolean released       true once outside and available, false on expiry
--- @overload fun(watch: DutyWatch, source: string, prefix: string): boolean
--- @overload fun(watch: DutyWatch, source: string, prefix: string, expectedZone: number): boolean
function WaitForDutyRelease(watch, source, prefix, expectedZone, timeout)
    local defaultTimeout  = 300
    local recoverySeconds = timeout or defaultTimeout
    local noticeGrace     = 10
    local idleGrace       = 90
    local leaveInterval   = 10
    local queueGrace      = 15
    local queueInterval   = 5
    local pollInterval    = 1
    local started         = os.time()
    local deadline        = started + recoverySeconds
    local nextLeave       = started
    local nextCancel      = started + queueGrace
    local notified        = false
    local recovering      = false
    local cap             = nil
    local released        = false
    local contentId       = nil
    local contentType     = nil
    local idleUntil       = nil

    watch.refused = nil

    while true do
        local now    = os.time()
        local loaded = not IsBetweenAreas()
        local bound  = loaded and IsBoundByDuty()
        local active = loaded and not expectedZone and HasPlugin("AutoDuty") and not AutoDutyIsIdle()

        watch.partyBlocked = recovering and bound and not released and GetPartyCount() > 1

        if not active and IsOutsideDuty() and not IsInCombat() and not IsDead() and IsPlayerAvailable() and not IsOccupiedInCutScene() and (not expectedZone or not IsInZone(expectedZone)) then
            watch.deadline, watch.measured, watch.ownsQueue  = nil, nil, nil
            watch.contentId, watch.contentType, watch.sample = nil, nil, nil

            if notified then
                DutyReleaseMessage(prefix, source, "Player free, continuing")
            end

            return true
        end

        if now >= deadline then
            if recovering and contentId and not released then
                local key = RefusedDuty()
                if key == string.format("%s:%s", contentType, contentId) then
                    watch.refused = key
                end
            end

            return false
        end

        if not notified and now - started >= noticeGrace then
            DutyReleaseMessage(prefix, source, "Player still busy, waiting for a safe handoff")
            notified = true
        end

        if not loaded then
            watch.sample = nil
            idleUntil    = nil
        elseif bound and not expectedZone and not released then
            local id, kind = ReadDutyContent()
            if id then
                released    = contentId ~= nil and (contentId ~= id or contentType ~= kind)
                contentId   = id
                contentType = kind
            end
        elseif not expectedZone and not bound and (cap or active) then
            released = true
        end

        if released then
            deadline = math.min(deadline, now + recoverySeconds)
        elseif bound and not recovering then
            watch.ownsQueue = nil
            cap             = expectedZone and started or DutyDeadline(watch)
            deadline        = cap + recoverySeconds
            idleUntil       = not active and (idleUntil or now + idleGrace) or nil
            if now >= deadline then
                return false
            end

            if now >= cap or (idleUntil and now >= idleUntil) then
                recovering         = true
                deadline           = math.min(deadline, now + recoverySeconds)
                watch.partyBlocked = GetPartyCount() > 1
                if not watch.partyBlocked then
                    local duration = recoverySeconds == defaultTimeout and "five minutes" or string.format("%g seconds", recoverySeconds)
                    DutyReleaseMessage(prefix, source, string.format("Duty recovery started. Retrying permitted exits every %d seconds for up to %s", leaveInterval, duration))
                end
            end
        end

        local mayLeave = recovering and not released and (not active or now >= cap)
        if mayLeave and bound and now >= nextLeave and (not expectedZone or MatchesDuty(watch, expectedZone)) and not watch.partyBlocked and not IsOccupiedInCutScene() then
            local available = InstancedContent and InstancedContent.CanLeaveCurrentContent and InstancedContent.LeaveCurrentContent
            local sent      = available and LeaveInstance()
            LogDebug(string.format("[MoLib] WaitForDutyRelease: duty exit request for %s -> %s", source, sent and "sent" or (available and "not permitted" or "unavailable")))
            nextLeave = now + leaveInterval
        elseif loaded and not bound and watch.ownsQueue then
            if now >= nextCancel and DFGetQueueState() ~= "None" then
                DFCancelQueue()
                nextCancel = now + queueInterval
            end

            if DFGetQueueState() == "None" and not IsInDutyQueue() then
                watch.ownsQueue = nil
            end
        end

        Wait(math.min(pollInterval, deadline - now))
    end
end

--============================ REPAIRS ===========================--

--===============--
--    Repairs    --
--===============--

--- Checks if any items in the inventory of the player need repair below a given durability percentage
--- @param percentage number       the durability threshold to check against (0-100)
--- @return boolean needsRepair    true if any items need repair, false if none or unreadable
function NeedsRepair(percentage)
    local repairList  = Inventory.GetItemsInNeedOfRepairs(percentage)
    local count       = repairList and repairList.Count
    local needsRepair = type(count) == "number" and count > 0
    LogDebug(string.format("[MoLib] NeedsRepair: checked for items below %d%% durability: %s", percentage, needsRepair and "Needs repair" or "None"))
    return needsRepair
end

--------------------------------------------------------------------

--- Repairs gear and checks its condition before returning
--- @param repairThreshold number?    [optional] durability threshold in percent (default 20)
--- @param timeout number?            [optional] seconds for all steps combined (default 60), nonpositive values fail immediately
--- @return boolean success           true if gear needs no further repair and the player is ready, false otherwise
--- @overload fun(): boolean
--- @overload fun(repairThreshold: number): boolean
function Repair(repairThreshold, timeout)
    repairThreshold = repairThreshold or 20
    timeout         = timeout or 60

    local deadline = os.time() + timeout

    if timeout <= 0 or IsAddonReady("Repair") or IsAddonReady("SelectYesno") then
        LogDebug(string.format("[MoLib] Repair: invalid timeout or a repair window or prompt is already open, prompt -> %s", GetNodeText("SelectYesno", 15) or ""))
        return false
    end

    if not WaitForPlayer(timeout) or os.time() >= deadline or IsBetweenAreas() or IsDead() then
        LogDebug("[MoLib] Repair: player unavailable before repair")
        return false
    end

    if not NeedsRepair(repairThreshold) then
        LogDebug("[MoLib] Repair: no gear repairs needed")
        return true
    end

    if IsAddonReady("Repair") or IsAddonReady("SelectYesno") then
        LogDebug(string.format("[MoLib] Repair: another window opened while waiting, prompt -> %s", GetNodeText("SelectYesno", 15) or ""))
        return false
    end

    ExecuteGeneralAction(CharacterAction.GeneralActions.repair)
    if not WaitForAddon("Repair", math.min(3, deadline - os.time())) and os.time() < deadline then
        local window = Addons.GetAddon("Repair")
        if not (window and window.Exists) and not IsAddonReady("SelectYesno") and not IsBetweenAreas() and not IsDead() and not IsOccupied() and IsPlayerAvailable() then
            ExecuteGeneralAction(CharacterAction.GeneralActions.repair)
        end
    end

    if not WaitForAddon("Repair", deadline - os.time()) or os.time() >= deadline or IsBetweenAreas() or IsDead() or IsAddonReady("SelectYesno") then
        LogDebug(string.format("[MoLib] Repair: could not open the repair window safely, prompt -> %s", GetNodeText("SelectYesno", 15) or ""))
        return false
    end

    Execute("/callback Repair true 0")
    local promptDeadline = math.min(deadline, os.time() + 5)
    local confirmed      = false
    local closing        = false
    while os.time() < deadline do
        Wait(0.2)
        if os.time() >= deadline or IsBetweenAreas() or IsDead() then
            break
        end

        local open = IsAddonReady("Repair")
        if IsAddonReady("SelectYesno") then
            if not confirmed and open and not closing and os.time() < promptDeadline then
                confirmed = true
                Execute("/callback SelectYesno true 0")
            end
        elseif not IsOccupied() then
            if not NeedsRepair(repairThreshold) then
                if not open and IsPlayerAvailable() then
                    LogDebug("[MoLib] Repair: gear condition verified")
                    return true
                end

                if open and not closing then
                    closing = true
                    Execute("/callback Repair true -1")
                end
            elseif not open then
                break
            end
        end
    end

    if not closing and not IsBetweenAreas() and not IsDead() and not IsOccupied() and IsAddonReady("Repair") and not IsAddonReady("SelectYesno") then
        Execute("/callback Repair true -1")
    end

    LogDebug(string.format("[MoLib] Repair: could not confirm repair and player readiness within the time limit, prompt -> %s", GetNodeText("SelectYesno", 15) or ""))
    return false
end

--============================ MATERIA ===========================--

--===============--
--    Materia    --
--===============--

--- Counts spiritbonded items in the player inventory
--- @param requireCount boolean?    [optional] true returns nil for missing data, nil or false defaults to zero
--- @return number? count           spiritbonded item count or nil when a required count is unavailable
--- @overload fun(): number
function CanExtractMateria(requireCount)
    local bondedItems = Inventory.GetSpiritbondedItems()
    local count       = bondedItems and bondedItems.Count
    if type(count) ~= "number" then
        LogDebug("[MoLib] CanExtractMateria: inventory count unavailable")
        if requireCount then
            return nil
        end

        return 0
    end

    LogDebug(string.format("[MoLib] CanExtractMateria: found %d spiritbonded items", count))
    return count
end

--------------------------------------------------------------------

--- Extracts materia and verifies fewer spiritbonded items before each new request
--- @param extractMateria boolean?    [optional] nil or false skips extraction
--- @param timeout number?            [optional] seconds for the entire batch (default 60), nonpositive values fail when enabled
--- @param reservedSlots number?      [optional] inventory slots to keep free, extraction stops successfully once only these remain
--- @return boolean success           true if skipped or complete, false on failure or timeout
--- @overload fun(): boolean
--- @overload fun(extractMateria: boolean): boolean
--- @overload fun(extractMateria: boolean, timeout: number): boolean
function MateriaExtraction(extractMateria, timeout, reservedSlots)
    if not extractMateria then
        return true
    end

    timeout = timeout or 60
    if timeout <= 0 or IsAddonReady("Materialize") or IsAddonReady("MaterializeDialog") then
        LogDebug("[MoLib] MateriaExtraction: invalid timeout or extraction already open")
        return false
    end

    local deadline = os.time() + timeout
    if not WaitForPlayer(timeout) or os.time() >= deadline or IsBetweenAreas() or IsDead() or IsOccupied() then
        LogDebug("[MoLib] MateriaExtraction: player unavailable before extraction")
        return false
    end

    local remaining = CanExtractMateria(true)
    if not remaining then
        LogDebug("[MoLib] MateriaExtraction: initial spiritbond count unavailable")
        return false
    end

    if remaining == 0 or (reservedSlots and GetInventoryFreeSlotCount() <= reservedSlots) then
        return true
    end

    if IsAddonReady("Materialize") or IsAddonReady("MaterializeDialog") then
        LogDebug("[MoLib] MateriaExtraction: another extraction opened while waiting")
        return false
    end

    ExecuteGeneralAction(CharacterAction.GeneralActions.materiaExtraction)
    if not WaitForAddon("Materialize", math.min(3, deadline - os.time())) and os.time() < deadline then
        local window = Addons.GetAddon("Materialize")
        if not (window and window.Exists) and not IsAddonReady("MaterializeDialog") and not IsAddonReady("SelectYesno") and not IsBetweenAreas() and not IsDead() and not IsOccupied() and IsPlayerAvailable() then
            ExecuteGeneralAction(CharacterAction.GeneralActions.materiaExtraction)
        end
    end

    if not WaitForAddon("Materialize", deadline - os.time()) then
        LogDebug("[MoLib] MateriaExtraction: could not open the extraction window")
        return false
    end

    local requested = false
    local confirmed = false
    local closing   = false
    while os.time() < deadline do
        if IsDead() or IsBetweenAreas() then
            LogDebug("[MoLib] MateriaExtraction: player died or changed areas")
            return false
        end

        local open = IsAddonReady("Materialize")
        if IsAddonReady("MaterializeDialog") then
            if not requested or not open then
                LogDebug("[MoLib] MateriaExtraction: unexpected confirmation dialog")
                return false
            end

            if not confirmed then
                confirmed = true
                Execute("/callback MaterializeDialog true 0")
            end
        elseif not IsOccupied() then
            local count = CanExtractMateria(true)
            if count and count < remaining then
                remaining = count
                requested = false
                confirmed = false
            end

            local full = reservedSlots and not requested and GetInventoryFreeSlotCount() <= reservedSlots
            if count == 0 or full then
                if not open and IsPlayerAvailable() then
                    return true
                end

                if open and not closing then
                    closing = true
                    Execute("/callback Materialize true -1")
                end
            elseif count and open and not requested and not closing then
                requested = true
                Execute("/callback Materialize true 2")
            elseif not open and not requested then
                LogDebug("[MoLib] MateriaExtraction: window closed before extraction finished")
                return false
            end
        end

        Wait(0.2)
    end

    if not closing and not IsDead() and not IsBetweenAreas() and not IsOccupied() and IsAddonReady("Materialize") and not IsAddonReady("MaterializeDialog") then
        Execute("/callback Materialize true -1")
    end

    LogDebug("[MoLib] MateriaExtraction: timed out waiting for extraction or player readiness")
    return false
end

--=========================== RETAINERS ==========================--

--=================--
--    Retainers    --
--=================--

--- Processes waiting retainers and waits for the summoning bell to clear
--- @param doAutoRetainers boolean?    [optional] nil or false skips processing without touching the UI
--- @param timeout number?             [optional] seconds for the entire visit (default 300), nonpositive values fail when enabled
--- @return boolean success            true if skipped or complete, false on failure or timeout
--- @overload fun(): boolean
--- @overload fun(doAutoRetainers: boolean): boolean
function DoAR(doAutoRetainers, timeout)
    if not doAutoRetainers then
        return true
    end

    timeout = timeout or 300
    if timeout <= 0 or not HasPlugin("AutoRetainer") then
        LogDebug("[MoLib] DoAR: no time available or AutoRetainer unavailable")
        return false
    end

    local deadline = os.time() + timeout

    local function sessionActive()
        return ARIsBusy() ~= false or IsOccupiedSummoningBell() or IsAddonReady("RetainerList")
    end

    if sessionActive() then
        LogDebug("[MoLib] DoAR: summoning bell or AutoRetainer unavailable")
        return false
    end

    local pending = ARRetainersWaitingToBeProcessed()
    if pending == nil then
        LogDebug("[MoLib] DoAR: retainer status unavailable")
        return false
    end

    if not pending then
        return true
    end

    local name      = "Summoning Bell"
    local range     = 3
    local hadTarget = HasTarget(name)
    local targetBy  = math.min(deadline, os.time() + 2)
    while not HasTarget(name) and os.time() < targetBy do
        if Target(name, 1, 0.1, false) then
            break
        end

        Wait(0.1)
    end

    if not HasTarget(name) then
        LogDebug("[MoLib] DoAR: could not target the summoning bell")
        return false
    end

    local bell     = Entity.Target
    local bellId   = bell and bell.EntityId
    local position = bell and bell.Position
    if not bellId or bellId == 0 then
        LogDebug("[MoLib] DoAR: summoning bell ID unavailable")
        return false
    end

    local function finish(success)
        if not hadTarget and HasTarget(name, false, bellId, position) then
            ClearTarget()
        end

        return success
    end

    if not position or not MoveTo(position.X, position.Y, position.Z, range, false, math.min(120, deadline - os.time())) then
        LogDebug("[MoLib] DoAR: could not reach the summoning bell")
        return finish(false)
    end

    if not IsPlayerAvailable() and not WaitForPlayer(math.min(2, deadline - os.time())) then
        LogDebug("[MoLib] DoAR: player unavailable at the summoning bell")
        return finish(false)
    end

    if os.time() >= deadline or not IsPlayerAvailable() or sessionActive() or not InteractTarget(name, bellId, range, position) then
        LogDebug("[MoLib] DoAR: summoning bell unavailable before interaction")
        return finish(false)
    end

    return finish(WaitForAR(true, deadline - os.time(), true))
end

--------------------------------------------------------------------

--- Waits for AutoRetainer and the bell to clear, reserving up to three seconds to close an owned idle list
--- @param doAutoRetainers boolean?    [optional] nil or false skips the wait
--- @param timeout number?             [optional] seconds to wait (default 300), nonpositive values fail when enabled
--- @param closeList boolean?          [optional] true only when the caller opened the list (default false)
--- @return boolean success            true if skipped or ready, false on timeout or missing status
--- @overload fun(): boolean
--- @overload fun(doAutoRetainers: boolean): boolean
--- @overload fun(doAutoRetainers: boolean, timeout: number): boolean
function WaitForAR(doAutoRetainers, timeout, closeList)
    if not doAutoRetainers then
        return true
    end

    timeout         = timeout or 300
    local deadline  = os.time() + timeout
    local cleanupAt = deadline - math.min(3, math.floor(timeout / 2))
    while os.time() < deadline do
        if not HasPlugin("AutoRetainer") then
            LogDebug("[MoLib] WaitForAR: AutoRetainer unavailable")
            return false
        end

        local busy    = ARIsBusy()
        local pending = ARRetainersWaitingToBeProcessed()
        if busy == nil or pending == nil then
            LogDebug("[MoLib] WaitForAR: retainer status unavailable")
            return false
        end

        if not busy then
            if IsAddonReady("RetainerList") then
                if closeList and (not pending or os.time() >= cleanupAt) then
                    closeList = false
                    Execute("/callback RetainerList true -1")
                    if pending then
                        LogDebug("[MoLib] WaitForAR: closing the list with ventures still pending")
                        while os.time() < deadline and (IsAddonReady("RetainerList") or IsOccupiedSummoningBell()) do
                            Wait(0.1)
                        end

                        return false
                    end
                end
            elseif not pending and not IsOccupiedSummoningBell() and IsPlayerAvailable() then
                return true
            end
        end

        Wait(0.5)
    end

    LogDebug("[MoLib] WaitForAR: timed out waiting for the summoning bell")
    return false
end

--============================ SHEETS ============================--

--==============--
--    Sheets    --
--==============--

--- Retrieves a property value from an Excel sheet row by ID
--- @param sheetName string    the Excel sheet name (e.g. ENpcResident, PlaceName)
--- @param id number           the row ID to fetch
--- @param property string     the property/column name to read from the row
--- @return any|nil value      the property value including false, or nil if unavailable
function GetAttribute(sheetName, id, property)
    local sheet = Excel and Excel.GetSheet and Excel.GetSheet(sheetName)
    if not sheet then
        LogDebug(string.format("[MoLib] GetAttribute: sheet '%s' not found", tostring(sheetName)))
        return nil
    end

    local row = sheet:GetRow(id)
    if not row then
        LogDebug(string.format("[MoLib] GetAttribute: row id %s not found in sheet '%s'", tostring(id), tostring(sheetName)))
        return nil
    end

    local value = row:GetProperty(property)
    LogDebug(string.format("[MoLib] GetAttribute: %s[%s].%s = %s", tostring(sheetName), tostring(id), tostring(property), tostring(value)))

    return value
end

--------------------------------------------------------------------

--- Gets the name of an NPC (Singular) from ENpcResident by ID
--- @param id number           the ENpcResident row ID
--- @return string|nil name    the NPC singular name if found, otherwise nil
function GetNPCName(id)
    local name = GetAttribute("ENpcResident", id, "Singular")
    LogDebug(string.format("[MoLib] GetNPCName: %s = %s", tostring(id), tostring(name)))
    return name
end

--------------------------------------------------------------------

--- Gets a place name from PlaceName by ID
--- @param id number           the PlaceName row ID
--- @return string|nil name    the place name if found, otherwise nil
function GetPlaceName(id)
    local name = GetAttribute("PlaceName", id, "Name")
    LogDebug(string.format("[MoLib] GetPlaceName: %s = %s", tostring(id), tostring(name)))
    return name
end

--============================= LOG ==============================--

--===========--
--    Log    --
--===========--

--- Defines available log levels
LogLevel = {
    Info    = "Info",
    Debug   = "Debug",
    Verbose = "Verbose"
}

--------------------------------------------------------------------

--- Logs a formatted message at the selected level
--- @param msg   string     the message format string
--- @param level string?    [optional] log level (Info, Debug, Verbose); default is Info
--- @param ...   any        [optional] arguments to format into the message
--- @return nil
--- @overload fun(msg: string): nil
--- @overload fun(msg: string, level: string): nil
function Log(msg, level, ...)
    level = level or LogLevel.Info

    if select("#", ...) > 0 then
        msg = string.format(msg, ...)
    end

    if level == LogLevel.Info then
        Dalamud.Log(msg)
    elseif level == LogLevel.Debug then
        Dalamud.LogDebug(msg)
    elseif level == LogLevel.Verbose then
        Dalamud.LogVerbose(msg)
    else
        Dalamud.Log("[UNKNOWN LEVEL] " .. msg)
    end
end

--------------------------------------------------------------------

--- Logs a message at the Info level
--- @param msg string    the message format string
--- @param ... any       [optional] arguments to format into the message
--- @return nil
--- @overload fun(msg: string): nil
function LogInfo(msg, ...)
    Log(msg, LogLevel.Info, ...)
end

--------------------------------------------------------------------

--- Logs a message at the Debug level
--- @param msg string    the message format string
--- @param ... any       [optional] arguments to format into the message
--- @return nil
--- @overload fun(msg: string): nil
function LogDebug(msg, ...)
    Log(msg, LogLevel.Debug, ...)
end

--------------------------------------------------------------------

--- Logs a message at the Verbose level
--- @param msg string    the message format string
--- @param ... any       [optional] arguments to format into the message
--- @return nil
--- @overload fun(msg: string): nil
function LogVerbose(msg, ...)
    Log(msg, LogLevel.Verbose, ...)
end

--------------------------------------------------------------------

--- Logs the text of a confirmation still open after cleanup
--- @param logPrefix string    the calling script prefix
function LogPendingPrompt(logPrefix)
    if not IsAddonReady("SelectYesno") then
        return
    end

    local text = GetNodeText("SelectYesno", 15)
    if not text:find("%S") then
        text = GetNodeText("SelectYesno", 1, 2)
    end

    LogInfo(string.format("%s Unanswered prompt %s..!!", logPrefix, text))
end

--------------------------------------------------------------------
