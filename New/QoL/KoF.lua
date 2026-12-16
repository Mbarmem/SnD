--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.2
description: Kupo of Fortune - Play available cards near Lizbeth in the Firmament. Enable Kupo of Fortune in YesAlready or scratch each card manually.
plugin_dependencies:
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

LogPrefix = "[KoF]"

----------------------------
--    State Management    --
----------------------------

Moving      = false
TargetOwned = false
TargetId    = nil
Talking     = false
Invited     = false
MoreCards   = false
NoCards     = false
PrizeSeen   = false
Pending     = false
CardsPlayed = 0

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

MoveTimeout      = 60
PathStartTimeout = 5
DialogueTimeout  = 30
CardTimeout      = 120
ResultTimeout    = 10
SettleSeconds    = 1
DialogueDelay    = 0.5
PollSeconds      = 0.2

---------------
--    Run    --
---------------

Firmament = 886
NpcName   = "Lizbeth"
NpcRange  = 5
MaxCards  = 10

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

function StopMoving()
    if Moving then
        Moving = false
        if PathfindInProgress() or PathIsRunning() then
            PathStop()
        end
    end
end

function OnCleanup()
    Talking = false
    StopMoving()
    if TargetOwned and not IsBetweenAreas() and IsInZone(Firmament) and HasTarget(NpcName, false, TargetId) then
        ClearTarget()
    end

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function InFirmament()
    return not IsBetweenAreas() and IsInZone(Firmament) and not IsDead() and not IsInCombat() and not IsBoundByDuty() and DFGetQueueState() == "None"
end

function DialogueOpen()
    return IsOccupiedInQuestEvent() or IsAddonReady("Talk") or IsAddonReady("SelectYesno") or IsAddonReady("SelectString") or IsAddonReady("SelectIconString") or IsAddonReady("HWDLottery")
end

function CanStart()
    return InFirmament() and IsPlayerAvailable() and not IsPlayerCasting() and not DialogueOpen() and not PathfindInProgress() and not PathIsRunning()
end

function PrepareKoF()
    if not DFGetQueueState or not WaitForPlayer then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if not CanStart() then
        Echo(string.format("Start near Lizbeth in the Firmament with no duty, queue, dialogue or movement active..!!"), LogPrefix)
        LogInfo(string.format("%s Start near Lizbeth in the Firmament with no duty, queue, dialogue or movement active..!!", LogPrefix))
        return false
    end

    if GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Free an inventory slot for the Kupo of Fortune prize..!!"), LogPrefix)
        LogInfo(string.format("%s Free an inventory slot for the Kupo of Fortune prize..!!", LogPrefix))
        return false
    end

    if not HasTarget(NpcName) then
        if not Target(NpcName, nil, nil, false) then
            Echo(string.format("Could not target Lizbeth. Move closer and try again..!!"), LogPrefix)
            LogInfo(string.format("%s Could not target Lizbeth. Move closer and try again..!!", LogPrefix))
            return false
        end

        TargetOwned = true
    end

    TargetId = Entity.Target and Entity.Target.EntityId
    if not TargetId or not HasTarget(NpcName, false, TargetId) then
        Echo(string.format("Could not confirm Lizbeth as the target..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm Lizbeth as the target..!!", LogPrefix))
        return false
    end

    return true
end

----------------
--    Move    --
----------------

function AtLizbeth()
    local distance = GetDistanceToTarget()
    return HasTarget(NpcName, false, TargetId) and distance and distance <= NpcRange
end

function MoveToLizbeth()
    if AtLizbeth() then
        return true
    end

    local deadline = os.time() + MoveTimeout
    while CanStart() and not IPC.vnavmesh.IsReady() and os.time() < deadline do
        Wait(PollSeconds)
    end

    if not CanStart() or not IPC.vnavmesh.IsReady() or not HasTarget(NpcName, false, TargetId) or os.time() >= deadline then
        Echo(string.format("Cannot start navigation to Lizbeth..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot start navigation to Lizbeth..!!", LogPrefix))
        return false
    end

    local position = Entity.Target.Position
    if not position then
        Echo(string.format("Could not read the position of Lizbeth..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the position of Lizbeth..!!", LogPrefix))
        return false
    end

    local startBy = os.time() + PathStartTimeout
    Moving = true
    PathfindAndMoveTo(position.X, position.Y, position.Z, false)
    while InFirmament() and HasTarget(NpcName, false, TargetId) and not AtLizbeth() and os.time() < deadline do
        if os.time() >= startBy and not PathfindInProgress() and not PathIsRunning() then
            break
        end

        Wait(PollSeconds)
    end

    StopMoving()
    if not AtLizbeth() or not WaitForPlayer(deadline - os.time()) or not AtLizbeth() or not CanStart() then
        Echo(string.format("Could not reach Lizbeth..!!"), LogPrefix)
        LogInfo(string.format("%s Could not reach Lizbeth..!!", LogPrefix))
        return false
    end

    return true
end

-----------------
--    Cards    --
-----------------

function OnChatMessage()
    if not Talking or not TriggerData or type(TriggerData.message) ~= "string" then
        return
    end

    local message = TriggerData.message
    local sender  = TriggerData.sender
    if sender == NpcName then
        if message:find("don't have a kupo voucher", 1, true) then
            NoCards = true
        elseif message:find("Will you be trying your luck today", 1, true) then
            Invited = true
        elseif message:find("you have more vouchers", 1, true) then
            MoreCards = true
        end
    elseif (Pending or Invited) and (not sender or sender == "") and message:match("^You obtain .+ as a Kupo of Fortune prize%.$") then
        PrizeSeen = true
    end
end

function StartDialogue()
    if not CanStart() or not AtLizbeth() then
        Echo(string.format("Cannot start a new conversation with Lizbeth..!!"), LogPrefix)
        LogInfo(string.format("%s Cannot start a new conversation with Lizbeth..!!", LogPrefix))
        return false
    end

    if GetInventoryFreeSlotCount() < 1 then
        Echo(string.format("Free an inventory slot before playing another card..!!"), LogPrefix)
        LogInfo(string.format("%s Free an inventory slot before playing another card..!!", LogPrefix))
        return false
    end

    Invited   = false
    MoreCards = false
    NoCards   = false
    PrizeSeen = false
    Talking   = true
    if not Interact(NpcName) then
        Echo(string.format("Could not interact with Lizbeth..!!"), LogPrefix)
        LogInfo(string.format("%s Could not interact with Lizbeth..!!", LogPrefix))
        return false
    end

    return true
end

function PlayCards()
    local before   = CardsPlayed
    local deadline = os.time() + DialogueTimeout
    local board    = false
    local idleAt   = nil
    while InFirmament() and os.time() < deadline do
        if PrizeSeen and CardsPlayed < MaxCards then
            PrizeSeen   = false
            CardsPlayed = CardsPlayed + 1
            Pending     = false
            Invited     = false
            deadline    = os.time() + DialogueTimeout
            LogInfo(string.format("%s Confirmed Kupo of Fortune prize %d..!!", LogPrefix, CardsPlayed))
        end

        if not DialogueOpen() and IsPlayerAvailable() then
            if not Pending and (NoCards or CardsPlayed >= MaxCards) then
                return true
            end

            idleAt = idleAt or os.time()
            if not Pending and CardsPlayed > before and not MoreCards and os.time() - idleAt > SettleSeconds then
                return true
            end

            if os.time() - idleAt >= ResultTimeout then
                break
            end
        else
            idleAt = nil
        end

        local visible = IsAddonReady("HWDLottery")
        if visible and not board and not Pending and (Invited or MoreCards) then
            Pending   = true
            Invited   = false
            MoreCards = false
            deadline  = os.time() + CardTimeout
        end

        board = visible
        if not visible and HasTarget(NpcName, false, TargetId) and IsAddonReady("SelectYesno") then
            if not Pending and (Invited or (MoreCards and CardsPlayed > before)) and not NoCards then
                if CardsPlayed >= MaxCards or GetInventoryFreeSlotCount() < 1 then
                    Execute("/callback SelectYesno true 1")
                    Echo(string.format("Cannot accept another card. Check the card limit and inventory space..!!"), LogPrefix)
                    LogInfo(string.format("%s Cannot accept another card. Check the card limit and inventory space..!!", LogPrefix))
                    return false
                end

                Pending   = true
                Invited   = false
                MoreCards = false
                deadline  = os.time() + CardTimeout
                Execute("/callback SelectYesno true 0")
            end
        elseif not visible and HasTarget(NpcName, false, TargetId) and IsAddonReady("Talk") then
            Execute("/callback Talk true 0")
            Wait(DialogueDelay)
        end

        Wait(PollSeconds)
    end

    Echo(string.format("Could not confirm a Kupo of Fortune prize or the end of the conversation..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm a Kupo of Fortune prize or the end of the conversation..!!", LogPrefix))
    return false
end

----------------
--    Main    --
----------------

function RunKoF()
    if not PrepareKoF() or not MoveToLizbeth() then
        return false
    end

    while CardsPlayed < MaxCards do
        if not StartDialogue() or not PlayCards() then
            return false
        end

        Talking = false
        if NoCards then
            Echo(string.format("No Kupo of Fortune cards remain..!!"), LogPrefix)
            LogInfo(string.format("%s No Kupo of Fortune cards remain..!!", LogPrefix))
            break
        end
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("KoF script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s KoF script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunKoF())

--============================== END =============================--
