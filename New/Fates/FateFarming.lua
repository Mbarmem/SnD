--[=====[
[[SND Metadata]]
author: Mo
version: 3.4.1
description: FATE Farming - Farm FATEs in the current zone and optionally exchange Bicolor Gemstones
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  EnableCollection:
    description: Plugin collection to enable while farming. The previous collections are restored when the script ends, including in companion mode.
    default: "Fates"
  Rotation Plugin:
    description: Combat rotation plugin. Any tries Wrath, RotationSolver, BossModReborn and BossMod in order.
    default: "Any"
    is_choice: true
    choices:
      - "Any"
      - "Wrath"
      - "RotationSolver"
      - "BossMod"
      - "BossModReborn"
  Dodging Plugin:
    description: Choose a dodging plugin. A BossMod rotation uses the same plugin for dodging.
    default: "Any"
    is_choice: true
    choices:
      - "Any"
      - "BossMod"
      - "BossModReborn"
      - "None"
  Single Target Rotation:
    description: Single-target preset for Forlorns. Disable automatic targeting in the preset. Leave blank to skip.
    default: ""
  AoE Rotation:
    description: BossMod or BossModReborn AoE preset. Leave blank to skip.
    default: ""
  Hold Buff Rotation:
    description: Progress percentage for the hold buff preset. 0 holds immediately and 100 skips the switch because the FATE has ended.
    default: 65
    min: 0
    max: 100
  Hold Buff Preset:
    description: BossMod or BossModReborn preset for holding burst buffs. Leave blank to disable switching at the threshold.
    default: ""
  Food:
    description: Food name with optional <hq> suffix. Leave blank to skip food.
    default: ""
  Potion:
    description: Potion name with optional <hq> suffix. Leave blank to skip potions.
    default: ""
  Max melee distance:
    description: Maximum distance from the target for melee jobs and tanks in yalms.
    default: 2.5
    min: 0
    max: 30
  Max ranged distance:
    description: Maximum distance from the target for other jobs in yalms.
    default: 20
    min: 0
    max: 30
  Ignore FATE if progress is over (%):
    description: Skip FATEs above this progress percentage.
    default: 80
    min: 0
    max: 100
  Ignore FATE if duration is less than (mins):
    description: Minimum remaining time in minutes for a FATE to qualify.
    default: 3
    min: 0
    max: 100
  Ignore boss FATEs until progress is at least (%):
    description: Minimum progress percentage for boss FATEs.
    default: 0
    min: 0
    max: 100
  Ignore Special FATEs until progress is at least (%):
    description: Minimum progress percentage for special boss FATEs.
    default: 20
    min: 0
    max: 100
  Do collection FATEs?:
    description: Include FATEs that require collecting and handing in items.
    default: true
  Do only bonus FATEs?:
    description: Only consider bonus FATEs.
    default: false
  Forlorns:
    description: Forlorns to attack.
    default: "All"
    is_choice: true
    choices:
      - "All"
      - "Small"
      - "None"
  Change instances if no FATEs?:
    description: Try another instance when no FATE qualifies outside companion mode.
    default: false
  Exchange bicolor gemstones for:
    description: Exchange at 1400 Bicolor Gemstones. Choose None to keep them.
    default: "Turali Bicolor Gemstone Voucher"
    is_choice: true
    choices:
      - "None"
      - "Alexandrian Axe Beak Wing"
      - "Almasty Fur"
      - "Alpaca Fillet"
      - "Amra"
      - "Atrociraptor Skin"
      - "Berkanan Sap"
      - "Bicolor Gemstone Voucher"
      - "Bird of Elpis Breast"
      - "Br'aax Hide"
      - "Branchbearer Fruit"
      - "Cubus Flesh"
      - "Dynamis Crystal"
      - "Dynamite Ash"
      - "Egg of Elpis"
      - "Gaja Hide"
      - "Gargantua Hide"
      - "Gomphotherium Skin"
      - "Green Glider Skin"
      - "Hammerhead Crocodile Skin"
      - "Hamsa Tenderloin"
      - "Hoptrap Leaf"
      - "Hydrozoan Umbrella"
      - "Island Wolf Fang"
      - "Kumbhira Skin"
      - "Lesser Apollyon Shell"
      - "Lorikeet Down"
      - "Lorikeet Egg"
      - "Lunatender Blossom"
      - "Luncheon Toad Skin"
      - "Megamaguey Pineapple"
      - "Mousse Flesh"
      - "Nopalitender Tuna"
      - "Ophiotauros Hide"
      - "Ovibos Milk"
      - "Ovim Fleece"
      - "Ovim Meat"
      - "Petalouda Scales"
      - "Poison Frog Secretions"
      - "Rail Tenderloin"
      - "Rroneek Chuck"
      - "Rroneek Fleece"
      - "Saiga Hide"
      - "Sea Swallow Skin"
      - "Silkmoth Scales"
      - "Silver Lobo Hide"
      - "Smilodon Skin"
      - "Swampmonk Thigh"
      - "Tumbleclaw Weeds"
      - "Turali Bicolor Gemstone Voucher"
      - "Ty'aitya Wingblade"
      - "Ut'ohmu Siderite"
      - "Vampire Cup Vine"
      - "Vampire Vine Sap"
      - "Yakow Chuck"
      - "Zonure Skin"
  Fallback material:
    description: If all sellers are closed, try a material with another seller. None stops the run.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Alexandrian Axe Beak Wing"
      - "Almasty Fur"
      - "Alpaca Fillet"
      - "Amra"
      - "Atrociraptor Skin"
      - "Berkanan Sap"
      - "Bird of Elpis Breast"
      - "Br'aax Hide"
      - "Branchbearer Fruit"
      - "Cubus Flesh"
      - "Dynamis Crystal"
      - "Dynamite Ash"
      - "Egg of Elpis"
      - "Gaja Hide"
      - "Gargantua Hide"
      - "Gomphotherium Skin"
      - "Green Glider Skin"
      - "Hammerhead Crocodile Skin"
      - "Hamsa Tenderloin"
      - "Hoptrap Leaf"
      - "Hydrozoan Umbrella"
      - "Island Wolf Fang"
      - "Kumbhira Skin"
      - "Lesser Apollyon Shell"
      - "Lorikeet Down"
      - "Lorikeet Egg"
      - "Lunatender Blossom"
      - "Luncheon Toad Skin"
      - "Megamaguey Pineapple"
      - "Mousse Flesh"
      - "Nopalitender Tuna"
      - "Ophiotauros Hide"
      - "Ovibos Milk"
      - "Ovim Fleece"
      - "Ovim Meat"
      - "Petalouda Scales"
      - "Poison Frog Secretions"
      - "Rail Tenderloin"
      - "Rroneek Chuck"
      - "Rroneek Fleece"
      - "Saiga Hide"
      - "Sea Swallow Skin"
      - "Silkmoth Scales"
      - "Silver Lobo Hide"
      - "Smilodon Skin"
      - "Swampmonk Thigh"
      - "Tumbleclaw Weeds"
      - "Ty'aitya Wingblade"
      - "Vampire Cup Vine"
      - "Vampire Vine Sap"
      - "Yakow Chuck"
      - "Zonure Skin"
  Chocobo Companion Stance:
    description: Choose None to skip summoning the chocobo.
    default: "Healer"
    is_choice: true
    choices:
      - "Follow"
      - "Free"
      - "Defender"
      - "Healer"
      - "Attacker"
      - "None"
  Buy Gysahl Greens?:
    description: Buy 99 Gysahl Greens in Limsa Lominsa when the companion needs more.
    default: true
  Self repair?:
    description: Repair your own gear or use the Limsa Lominsa mender when disabled.
    default: true
  Pause for retainers?:
    description: Pause to process available retainers through AutoRetainer.
    default: true
  Dump extra gear at GC?:
    description: Request Grand Company turn-ins through AutoRetainer when fewer than five inventory slots remain.
    default: true
  Return on death?:
    description: Accept the return prompt on death. Otherwise wait for revival.
    default: true
  Echo logs:
    description: Choose which farming notifications appear in chat. Errors are always shown.
    default: "Gems"
    is_choice: true
    choices:
      - "All"
      - "Gems"
      - "None"
  CompanionScriptMode:
    description: Return after one FATE or when none qualify, for use with a companion script. Disables instance changes.
    default: true

[[End Metadata]]
--]=====]

import("System.Numerics")

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

EnableCollection    = Config.Get("EnableCollection")
CompanionScriptMode = Config.Get("CompanionScriptMode")
EchoLevel           = Config.Get("Echo logs")
ScriptName          = "FateFarming"
LogPrefix           = "[FateFarming]"

----------------------------
--    State Management    --
----------------------------

MinTimeLeftToIgnoreFate        = nil
IgnoreForlorns                 = false
IgnoreBigForlornOnly           = false
StepDeadline                   = nil
StepName                       = nil
StopScript                     = false
RunFailed                      = false
DidFate                        = false
ChocoboFailures                = 0
ChocoboRetryAt                 = 0
FoodRetryAt                    = 0
PotionRetryAt                  = 0
LastGemCount                   = nil
DeathAnnouncementLock          = false
DeathPromptLogged              = false
MovingAnnouncementLock         = false
SuccessiveInstanceChanges      = 0
LastTeleportTimeStamp          = 0
WaitingForFateRewards          = nil
LastFateEndTime                = os.time()
LastStuckCheckTime             = os.time()
LastStuckCheckPosition         = nil
MainClass                      = nil
EntityWrapper                  = nil
ShouldExchangeBicolorGemstones = false
ShouldSummonChocobo            = false
ActivePreset                   = nil
PathStarted                    = false
PathStopPending                = false
ApproachStalledSince           = nil
LandingApproach                = nil
SkippedFates                   = {}
HasFlownUpYet                  = false
TextAdvanceStarted             = false
PreviousAoE                    = nil
PreviousDistance               = nil
DistanceRole                   = nil
CollectionOwned                = false
FollowOutside                  = false
PendingPreset                  = nil
ShopSession                    = nil
BellOwned                      = false
WrathState                     = {}
CurrentFate                    = nil
NextFate                       = nil
State                          = nil
MoveToMob                      = nil
ForlornMarked                  = false
BicolorGemCount                = nil
SelectedZone                   = nil
SelectedBicolorExchangeData    = nil
ClosedTraders                  = {}
ExchangeActive                 = false
ExchangeDeadline               = nil
ExchangeConfirmed              = false
ExchangeFull                   = false
TraderFailed                   = false
DutyInterrupted                = false
TraderInterruptions            = 0
MultiZoneDomain                = nil
MaxDistance                    = nil
RotationOwned                  = false
RotationPlugin                 = nil
DodgingPlugin                  = nil
CombatModsOn                   = false
AiDodgingOn                    = false
FollowSettings                 = {}
AoesOn                         = false

--------------------
--    Rotation    --
--------------------

ConfigRotationPlugin       = Config.Get("Rotation Plugin")
DodgeConfig                = Config.Get("Dodging Plugin")
RotationSingleTargetPreset = Config.Get("Single Target Rotation")
RotationAoePreset          = Config.Get("AoE Rotation")
RotationHoldBuffPreset     = Config.Get("Hold Buff Preset")
PercentageToHoldBuff       = Config.Get("Hold Buff Rotation")

-----------------------
--    FATE Combat    --
-----------------------

CompletionToIgnoreFate           = Config.Get("Ignore FATE if progress is over (%)")
MinFateMinutes                   = Config.Get("Ignore FATE if duration is less than (mins)")
CompletionToJoinBossFate         = Config.Get("Ignore boss FATEs until progress is at least (%)")
CompletionToJoinSpecialBossFates = Config.Get("Ignore Special FATEs until progress is at least (%)")
JoinCollectionsFates             = Config.Get("Do collection FATEs?")
BonusFatesOnly                   = Config.Get("Do only bonus FATEs?")
MeleeDist                        = Config.Get("Max melee distance")
RangedDist                       = Config.Get("Max ranged distance")
Forlorns                         = Config.Get("Forlorns")
EnableChangeInstance             = Config.Get("Change instances if no FATEs?")

--------------------
--    Supplies    --
--------------------

Food                      = Config.Get("Food")
Potion                    = Config.Get("Potion")
ChocoboStance             = Config.Get("Chocobo Companion Stance")
ShouldAutoBuyGysahlGreens = Config.Get("Buy Gysahl Greens?")
ItemToPurchase            = Config.Get("Exchange bicolor gemstones for")
FallbackMaterial          = Config.Get("Fallback material")
ReturnOnDeath             = Config.Get("Return on death?")
SelfRepair                = Config.Get("Self repair?")
Retainers                 = Config.Get("Pause for retainers?")
ShouldGrandCompanyTurnIn  = Config.Get("Dump extra gear at GC?")

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

PluginTimeout           = 5
PathStopTimeout         = 5
TravelAttempts          = 3
UnstartedDuration       = 900
LoadTimeout             = 120
StepTimeout             = 300
CombatTimeout           = 1800
JobTimeout              = 10
TeleportCooldown        = 5
ContinuationTimeout     = 30
ResummonChocoboTimeLeft = 180
ChocoboAttempts         = 3
ChocoboRetrySeconds     = 300
SupplyRetrySeconds      = 15
MinWait                 = 3
MaxWait                 = 10
PollSeconds             = 0.25
TargetDelay             = 0.1
SelectionDelay          = 0.211
ActionDelay             = 0.5
TravelPollSeconds       = 1
MenuDelay               = 2
RetryDelay              = 3
TraderAttempts          = 3
TraderInterruptLimit    = 3
TraderTimeout           = 30
ExchangeTimeout         = 3600
ShopUpdateTimeout       = 5
PurchaseTimeout         = 15
IdleDelay               = 10
StuckCheckSeconds       = 10
ApproachStallSeconds    = 5
ApproachDelay           = 5.002
CastDelay               = 5.003
MovementDelay           = 5.004
SecondsPerMinute        = 60

-----------------
--    Items    --
-----------------

GysahlGreensId         = 4868
DarkMatterId           = 33916
BicolorGemstoneId      = 26807
MultiZoneResultKey     = "SnD.MultiZoneFarming.FateFarming"
GemstoneCap            = 1500
MaxMaterialPrice       = 3
MaxExchangeLot         = 99
GreensShopIndex        = 5
DarkMatterShopIndex    = 40
SupplyPurchaseQuantity = 99

----------------------
--    Status IDs    --
----------------------

FoodStatusId               = 48
PotionStatusId             = 49
FateBonusStatusId          = 1288
AlternateFateBonusStatusId = 1289

---------------------
--    Locations    --
---------------------

LimsaZoneId    = 129
LimsaAetheryte = "Limsa Lominsa Lower Decks"
HawkersShard   = "Hawkers' Alley"

------------------
--    Limits    --
------------------

MaxCombatDistance  = 30
MaxProgressPercent = 100
MaxFateMinutes     = 100

---------------------
--    Distances    --
---------------------

InteractionRange        = 5
ShopReach               = 9
TraderTravelRange       = 150
CompanyOfficerRange     = 10
InstanceChangeRange     = 10
AetheryteWaitRange      = 20
ShardArrivalTolerance   = 10
FateTargetingRange      = 60
FateArrivalRange        = 5
FateReentryMargin       = 10
DismountMargin          = 5
MinimumTargetRange      = 0.1
TargetStopTolerance     = 0.15
TargetFloorSearchRange  = 1.5
LandingFloorSearchRange = 100
LandingStuckDistance    = 2
TravelStuckDistance     = 3
MinIdleDistance         = 50
MaxIdleDistance         = 75

-------------------
--    Offsets    --
-------------------

HalfTurnsPerCircle    = 2
FatePositionOffset    = 10
LandingPositionOffset = 10
LandingDirections     = 4
StuckClimbHeight      = 10
InitialClimbHeight    = 25
IdleHeightVariation   = 15
IdleHeightSpan        = 30

-------------------------
--    Notifications    --
-------------------------

AlertSound = "<se.3>"

-----------------------
--    Addon Nodes    --
-----------------------

ConfirmationTextNode     = 2
TeleportLocationNode     = 3
TeleportLocationTextNode = 4

-----------------------
--    FATE States    --
-----------------------

BossFateIconId = 60722

FateState = {
    None      = 0,
    Preparing = 1,
    Waiting   = 2,
    Spawning  = 3,
    Running   = 4,
    Ending    = 5,
    Ended     = 6,
    Failed    = 7
}

-------------------
--    Farming    --
-------------------

CollectionTurnInCount          = 7
GemThreshold                   = 1400
TeleportPenalty                = 200
GreensPosition                 = Vector3(-62.1, 18.0, 9.4)
DarkMatterPosition             = Vector3(-257.71, 16.19, 50.11)
MenderPosition                 = Vector3(-246.87, 16.19, 49.83)
HawkersPosition                = Vector3(-213.95, 15.99, 49.35)
BellRange                      = 3
BellPosition                   = Vector3(-122.72, 18.00, 20.39)
BellName                       = "Summoning Bell"
RotationPlugins                = { wrath = "WrathCombo", rotationsolver = "RotationSolver", bossmod = "BossMod", bossmodreborn = "BossModReborn" }
RotationStatus                 = "RotationSolverReborn.AutorotationActive"
MountToUse                     = "mount roulette"
DownTimeWaitAtNearestAetheryte = false
MoveToRandomSpot               = false
InventorySlotsLeft             = 5
WaitIfBonusBuff                = true
NumberOfInstances              = 2
AetheryteRange                 = 40
CompanyOfficers                = { "Storm Personnel Officer", "Serpent Personnel Officer", "Flame Personnel Officer" }
RemainingDurabilityToRepair    = 10
ShouldAutoBuyDarkMatter        = true
ShouldExtractMateria           = true
OccupiedDuringInteraction      = 33

----------------------------
--    Bicolor Exchange    --
----------------------------

ShadowbringersStock = {
    { itemName = "Smilodon Skin",      itemId = 27732, price = 2 },
    { itemName = "Hoptrap Leaf",       itemId = 27763, price = 1 },
    { itemName = "Silkmoth Scales",    itemId = 27764, price = 1 },
    { itemName = "Island Wolf Fang",   itemId = 27798, price = 1 },
    { itemName = "Rail Tenderloin",    itemId = 27850, price = 1 },
    { itemName = "Ovim Meat",          itemId = 27852, price = 1 },
    { itemName = "Zonure Skin",        itemId = 27735, price = 2 },
    { itemName = "Ovim Fleece",        itemId = 27756, price = 2 },
    { itemName = "Green Glider Skin",  itemId = 27733, price = 2 },
    { itemName = "Lorikeet Down",      itemId = 27797, price = 2 },
    { itemName = "Lorikeet Egg",       itemId = 27851, price = 1 },
    { itemName = "Atrociraptor Skin",  itemId = 27734, price = 2 },
    { itemName = "Vampire Cup Vine",   itemId = 27773, price = 1 },
    { itemName = "Vampire Vine Sap",   itemId = 27774, price = 1 },
    { itemName = "Sea Swallow Skin",   itemId = 27736, price = 2 },
    { itemName = "Cubus Flesh",        itemId = 27799, price = 2 },
    { itemName = "Hydrozoan Umbrella", itemId = 27800, price = 2 }
}

EndwalkerStock = {
    { itemName = "Bicolor Gemstone Voucher", itemId = 35833, price = 100 },
    { itemName = "Luncheon Toad Skin",       itemId = 36243, price = 2 },
    { itemName = "Yakow Chuck",              itemId = 36254, price = 2 },
    { itemName = "Berkanan Sap",             itemId = 36261, price = 2 },
    { itemName = "Gaja Hide",                itemId = 36242, price = 2 },
    { itemName = "Kumbhira Skin",            itemId = 36245, price = 2 },
    { itemName = "Hamsa Tenderloin",         itemId = 36253, price = 2 },
    { itemName = "Amra",                     itemId = 36264, price = 2 },
    { itemName = "Almasty Fur",              itemId = 36203, price = 2 },
    { itemName = "Saiga Hide",               itemId = 36244, price = 2 },
    { itemName = "Ovibos Milk",              itemId = 36255, price = 2 },
    { itemName = "Mousse Flesh",             itemId = 36257, price = 2 },
    { itemName = "Lunatender Blossom",       itemId = 36258, price = 2 },
    { itemName = "Dynamite Ash",             itemId = 36259, price = 2 },
    { itemName = "Ophiotauros Hide",         itemId = 36246, price = 2 },
    { itemName = "Egg of Elpis",             itemId = 36256, price = 2 },
    { itemName = "Bird of Elpis Breast",     itemId = 36630, price = 2 },
    { itemName = "Petalouda Scales",         itemId = 36260, price = 2 },
    { itemName = "Dynamis Crystal",          itemId = 36262, price = 2 }
}

DawntrailStock = {
    { itemName = "Turali Bicolor Gemstone Voucher", itemId = 43961, price = 100 },
    { itemName = "Silver Lobo Hide",                itemId = 44053, price = 3 },
    { itemName = "Alpaca Fillet",                   itemId = 44063, price = 3 },
    { itemName = "Megamaguey Pineapple",            itemId = 44067, price = 3 },
    { itemName = "Hammerhead Crocodile Skin",       itemId = 44054, price = 3 },
    { itemName = "Swampmonk Thigh",                 itemId = 44064, price = 3 },
    { itemName = "Poison Frog Secretions",          itemId = 44068, price = 3 },
    { itemName = "Lesser Apollyon Shell",           itemId = 44069, price = 3 },
    { itemName = "Br'aax Hide",                     itemId = 44055, price = 3 },
    { itemName = "Branchbearer Fruit",              itemId = 44065, price = 3 },
    { itemName = "Ty'aitya Wingblade",              itemId = 44070, price = 3 },
    { itemName = "Rroneek Fleece",                  itemId = 44027, price = 3 },
    { itemName = "Rroneek Chuck",                   itemId = 44106, price = 3 },
    { itemName = "Nopalitender Tuna",               itemId = 44066, price = 3 },
    { itemName = "Tumbleclaw Weeds",                itemId = 44071, price = 3 },
    { itemName = "Alexandrian Axe Beak Wing",       itemId = 44072, price = 3 },
    { itemName = "Gomphotherium Skin",              itemId = 44056, price = 3 },
    { itemName = "Gargantua Hide",                  itemId = 44057, price = 3 }
}

-- Regional sellers precede their town alternatives.
BicolorExchangeData = {
    {
        shopKeepName  = "Faezbroes",
        zoneId        = 956,
        aetheryteName = "The Archeion",
        position      = Vector3(423.56, 166.28, -423.98),
        shopItems     = {
            { itemName = "Luncheon Toad Skin", itemId = 36243, price = 2 },
            { itemName = "Yakow Chuck",        itemId = 36254, price = 2 },
            { itemName = "Berkanan Sap",       itemId = 36261, price = 2 }
        }
    },
    {
        shopKeepName  = "Mahveydah",
        zoneId        = 957,
        aetheryteName = "Yedlihmad",
        position      = Vector3(218.65, 4.76, 658.84),
        shopItems     = {
            { itemName = "Gaja Hide",        itemId = 36242, price = 2 },
            { itemName = "Kumbhira Skin",    itemId = 36245, price = 2 },
            { itemName = "Hamsa Tenderloin", itemId = 36253, price = 2 },
            { itemName = "Amra",             itemId = 36264, price = 2 }
        }
    },
    {
        shopKeepName  = "Zawawa",
        zoneId        = 958,
        aetheryteName = "Camp Broken Glass",
        position      = Vector3(-426.86, 22.36, 430.13),
        shopItems     = {
            { itemName = "Almasty Fur", itemId = 36203, price = 2 },
            { itemName = "Saiga Hide",  itemId = 36244, price = 2 },
            { itemName = "Ovibos Milk", itemId = 36255, price = 2 }
        }
    },
    {
        shopKeepName  = "Tradingway",
        zoneId        = 959,
        aetheryteName = "Bestways Burrow",
        position      = Vector3(19.64, -132.95, -460.75),
        shopItems     = {
            { itemName = "Mousse Flesh",       itemId = 36257, price = 2 },
            { itemName = "Lunatender Blossom", itemId = 36258, price = 2 },
            { itemName = "Dynamite Ash",       itemId = 36259, price = 2 }
        }
    },
    {
        shopKeepName  = "Aisara",
        zoneId        = 961,
        aetheryteName = "Anagnorisis",
        position      = Vector3(146.86, 10.39, 100.75),
        shopItems     = {
            { itemName = "Ophiotauros Hide",     itemId = 36246, price = 2 },
            { itemName = "Egg of Elpis",         itemId = 36256, price = 2 },
            { itemName = "Bird of Elpis Breast", itemId = 36630, price = 2 },
            { itemName = "Petalouda Scales",     itemId = 36260, price = 2 }
        }
    },
    {
        shopKeepName  = "N-1499",
        zoneId        = 960,
        aetheryteName = "Base Omicron",
        position      = Vector3(468.98, 437.00, 330.62),
        shopItems     = {
            { itemName = "Dynamis Crystal", itemId = 36262, price = 2 }
        }
    },
    {
        shopKeepName  = "Tepli",
        zoneId        = 1187,
        aetheryteName = "Wachunpelo",
        position      = Vector3(301.50, -172.28, -484.55),
        shopItems     = {
            { itemName = "Silver Lobo Hide",     itemId = 44053, price = 3 },
            { itemName = "Alpaca Fillet",        itemId = 44063, price = 3 },
            { itemName = "Megamaguey Pineapple", itemId = 44067, price = 3 }
        }
    },
    {
        shopKeepName  = "Kunuhali",
        zoneId        = 1188,
        aetheryteName = "Ok'hanu",
        position      = Vector3(-200.34, 6.30, -522.77),
        shopItems     = {
            { itemName = "Hammerhead Crocodile Skin", itemId = 44054, price = 3 },
            { itemName = "Swampmonk Thigh",           itemId = 44064, price = 3 },
            { itemName = "Poison Frog Secretions",    itemId = 44068, price = 3 },
            { itemName = "Lesser Apollyon Shell",     itemId = 44069, price = 3 }
        }
    },
    {
        shopKeepName  = "Rral Wuruq",
        zoneId        = 1189,
        aetheryteName = "Iq Br'aax",
        position      = Vector3(-381.56, 23.54, -436.93),
        shopItems     = {
            { itemName = "Br'aax Hide",        itemId = 44055, price = 3 },
            { itemName = "Branchbearer Fruit", itemId = 44065, price = 3 },
            { itemName = "Ty'aitya Wingblade", itemId = 44070, price = 3 },
            { itemName = "Ut'ohmu Siderite",   itemId = 46852, price = 600 }
        }
    },
    {
        shopKeepName  = "Mitepe",
        zoneId        = 1190,
        aetheryteName = "Hhusatahwi",
        position      = Vector3(357.75, -1.49, 469.42),
        shopItems     = {
            { itemName = "Rroneek Fleece",    itemId = 44027, price = 3 },
            { itemName = "Rroneek Chuck",     itemId = 44106, price = 3 },
            { itemName = "Nopalitender Tuna", itemId = 44066, price = 3 },
            { itemName = "Tumbleclaw Weeds",  itemId = 44071, price = 3 }
        }
    },
    {
        shopKeepName  = "Toashana",
        zoneId        = 1191,
        aetheryteName = "The Outskirts",
        position      = Vector3(-258.37, 30.00, -594.20),
        shopItems     = {
            { itemName = "Alexandrian Axe Beak Wing", itemId = 44072, price = 3 },
            { itemName = "Gomphotherium Skin",        itemId = 44056, price = 3 }
        }
    },
    {
        shopKeepName  = "Clerk PX-0029",
        zoneId        = 1192,
        aetheryteName = "Leynode Mnemo",
        position      = Vector3(30.32, 53.20, 802.79),
        shopItems     = {
            { itemName = "Gargantua Hide", itemId = 44057, price = 3 }
        }
    },
    {
        shopKeepName  = "Siulmet",
        zoneId        = 813,
        aetheryteName = "Fort Jobb",
        position      = Vector3(701.90, 21.80, -45.91),
        shopItems     = {
            { itemName = "Smilodon Skin",   itemId = 27732, price = 2 },
            { itemName = "Hoptrap Leaf",    itemId = 27763, price = 1 },
            { itemName = "Silkmoth Scales", itemId = 27764, price = 1 }
        }
    },
    {
        shopKeepName  = "Zumutt",
        zoneId        = 814,
        aetheryteName = "Tomra",
        position      = Vector3(-482.86, 417.19, -629.04),
        shopItems     = {
            { itemName = "Island Wolf Fang", itemId = 27798, price = 1 },
            { itemName = "Rail Tenderloin",  itemId = 27850, price = 1 }
        }
    },
    {
        shopKeepName  = "Halden",
        zoneId        = 815,
        aetheryteName = "Twine",
        position      = Vector3(-541.65, 45.46, -217.40),
        shopItems     = {
            { itemName = "Ovim Meat",   itemId = 27852, price = 1 },
            { itemName = "Zonure Skin", itemId = 27735, price = 2 },
            { itemName = "Ovim Fleece", itemId = 27756, price = 2 }
        }
    },
    {
        shopKeepName  = "Sul Lad",
        zoneId        = 816,
        aetheryteName = "Lydha Lran",
        position      = Vector3(-253.93, 40.32, 466.05),
        shopItems     = {
            { itemName = "Green Glider Skin", itemId = 27733, price = 2 },
            { itemName = "Lorikeet Down",     itemId = 27797, price = 2 },
            { itemName = "Lorikeet Egg",      itemId = 27851, price = 1 }
        }
    },
    {
        shopKeepName  = "Nacille",
        zoneId        = 817,
        aetheryteName = "Fanow",
        position      = Vector3(323.08, 33.76, -162.04),
        shopItems     = {
            { itemName = "Atrociraptor Skin", itemId = 27734, price = 2 },
            { itemName = "Vampire Cup Vine",  itemId = 27773, price = 1 },
            { itemName = "Vampire Vine Sap",  itemId = 27774, price = 1 }
        }
    },
    {
        shopKeepName  = "Goushs Ooan",
        zoneId        = 818,
        aetheryteName = "The Ondo Cups",
        position      = Vector3(586.61, 348.98, -173.63),
        shopItems     = {
            { itemName = "Sea Swallow Skin",   itemId = 27736, price = 2 },
            { itemName = "Cubus Flesh",        itemId = 27799, price = 2 },
            { itemName = "Hydrozoan Umbrella", itemId = 27800, price = 2 }
        }
    },
    {
        shopKeepName  = "Gadfrid",
        zoneId        = 962,
        aetheryteName = "Old Sharlayan",
        position      = Vector3(78.37, 5.14, -36.78),
        shopItems     = EndwalkerStock
    },
    {
        shopKeepName  = "Sajareen",
        zoneId        = 963,
        aetheryteName = "Radz-at-Han",
        position      = Vector3(-4.76, 0.90, -52.84),
        shopItems     = EndwalkerStock
    },
    {
        shopKeepName  = "Beryl",
        zoneId        = 1186,
        aetheryteName = "Solution Nine",
        position      = Vector3(-198.78, 0.90, -4.33),
        miniAethernet = {
            name     = "Nexus Arcade",
            position = Vector3(-157.74, 0.29, 17.43)
        },
        shopItems     = DawntrailStock
    },
    {
        shopKeepName  = "Kajeel Ja",
        zoneId        = 1185,
        aetheryteName = "Tuliyollal",
        position      = Vector3(-23.90, -10.00, 105.34),
        miniAethernet = {
            name     = "Bayside Bevy Marketplace",
            position = Vector3(-14.98, -10.00, 135.58)
        },
        shopItems     = DawntrailStock
    },
    {
        shopKeepName  = "Gramsol",
        zoneId        = 819,
        aetheryteName = "The Crystarium",
        position      = Vector3(-6.76, -7.70, 118.52),
        miniAethernet = {
            name     = "Musica Universalis Markets",
            position = Vector3(-6.14, -7.71, 148.74)
        },
        shopItems     = ShadowbringersStock
    },
    {
        shopKeepName  = "Pedronille",
        zoneId        = 820,
        aetheryteName = "Eulmore",
        position      = Vector3(-32.82, 84.18, 49.30),
        shopItems     = ShadowbringersStock
    }
}

-----------------
--    FATEs    --
-----------------

FatesData = {
    {
        zoneName  = "Middle La Noscea",
        zoneId    = 134,
        fatesList = {
            collectionsFates = {},
            otherNpcFates    = {
                { fateName = "Thwack-a-Mole",             npcName = "Troubled Tiller" },
                { fateName = "Yellow-bellied Greenbacks", npcName = "Yellowjacket Drill Sergeant" },
                { fateName = "The Orange Boxes",          npcName = "Farmer in Need" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Lower La Noscea",
        zoneId    = 135,
        fatesList = {
            collectionsFates = {},
            otherNpcFates    = {
                { fateName = "Away in a Bilge Hold", npcName = "Yellowjacket Veteran" },
                { fateName = "Fight the Flower",     npcName = "Furious Farmer" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Central Thanalan",
        zoneId    = 141,
        fatesList = {
            collectionsFates = {
                { fateName = "Let them Eat Cactus", npcName = "Hungry Hobbledehoy" },
            },
            otherNpcFates = {
                { fateName = "A Few Arrows Short of a Quiver", npcName = "Crestfallen Merchant" },
                { fateName = "Wrecked Rats",                   npcName = "Coffer & Coffin Heavy" },
                { fateName = "Something to Prove",             npcName = "Cowardly Challenger" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Eastern Thanalan",
        zoneId    = 145,
        fatesList = {
            collectionsFates = {},
            otherNpcFates    = {
                { fateName = "Attack on Highbridge: Denouement", npcName = "Brass Blade" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Southern Thanalan",
        zoneId    = 146,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        },
        flying = false
    },
    {
        zoneName  = "Outer La Noscea",
        zoneId    = 180,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        },
        flying = false
    },
    {
        zoneName  = "Coerthas Central Highlands",
        zoneId    = 155,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            specialFates           = {
                "He Taketh It with His Eyes"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Coerthas Western Highlands",
        zoneId    = 397,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Mor Dhona",
        zoneId    = 156,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Sea of Clouds",
        zoneId    = 401,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Azys Lla",
        zoneId    = 402,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Dravanian Forelands",
        zoneId    = 398,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            specialFates           = {
                "Coeurls Chase Boys Chase Coeurls"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "The Dravanian Hinterlands",
        zoneId    = 399,
        tpZoneId  = 478,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Churning Mists",
        zoneId    = 400,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Fringes",
        zoneId    = 612,
        fatesList = {
            collectionsFates = {
                { fateName = "Showing the Recruits What For", npcName = "Storm Commander Bharbennsyn" },
                { fateName = "Get Sharp",                     npcName = "M Tribe Youth" },
            },
            otherNpcFates = {
                { fateName = "The Mail Must Get Through", npcName = "Storm Herald" },
                { fateName = "The Antlion's Share",       npcName = "M Tribe Ranger" },
                { fateName = "Double Dhara",              npcName = "Resistance Fighter" },
                { fateName = "Keeping the Peace",         npcName = "Resistance Fighter" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Peaks",
        zoneId    = 620,
        fatesList = {
            collectionsFates = {
                { fateName = "Fletching Returns", npcName = "Sorry Sutler" }
            },
            otherNpcFates = {
                { fateName = "Resist, Die, Repeat",       npcName = "Wounded Fighter" },
                { fateName = "And the Bandits Played On", npcName = "Frightened Villager" },
                { fateName = "Forget-me-not",             npcName = "Coldhearth Resident" },
                { fateName = "Of Mice and Men",           npcName = "Furious Farmer" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {
                "The Magitek Is Back", -- Escort FATE
                "A New Leaf" -- Escort FATE
            }
        }
    },
    {
        zoneName  = "The Lochs",
        zoneId    = 621,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {},
            fatesWithContinuations = {},
            specialFates           = {
                "A Horse Outside"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "The Ruby Sea",
        zoneId    = 613,
        fatesList = {
            collectionsFates = {
                { fateName = "Treasure Island",       npcName = "Blue Avenger" },
                { fateName = "The Coral High Ground", npcName = "Busy Beachcomber" }
            },
            otherNpcFates = {
                { fateName = "Another One Bites the Dust", npcName = "Pirate Youth" },
                { fateName = "Ray Band",                   npcName = "Wounded Confederate" },
                { fateName = "Bilge-hold Jin",             npcName = "Green Confederate" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Yanxia",
        zoneId    = 614,
        fatesList = {
            collectionsFates = {
                { fateName = "Rice and Shine", npcName = "Flabbergasted Farmwife" },
                { fateName = "More to Offer",  npcName = "Ginko" }
            },
            otherNpcFates = {
                { fateName = "Freedom Flies",      npcName = "Kinko" },
                { fateName = "A Tisket, a Tasket", npcName = "Gyogun of the Most Bountiful Catch" }
            },
            specialFates = {
                "Foxy Lady"
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Azim Steppe",
        zoneId    = 622,
        fatesList = {
            collectionsFates = {
                { fateName = "The Dataqi Chronicles: Duty", npcName = "Altani" }
            },
            otherNpcFates = {
                { fateName = "Rock for Food",       npcName = "Oroniri Youth" },
                { fateName = "Killing Dzo",         npcName = "Olkund Dzotamer" },
                { fateName = "They Shall Not Want", npcName = "Mol Shepherd" },
                { fateName = "A Good Day to Die",   npcName = "Qestiri Merchant" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Lakeland",
        zoneId    = 813,
        fatesList = {
            collectionsFates = {
                { fateName = "Pick-up Sticks", npcName = "Crystarium Botanist" }
            },
            otherNpcFates = {
                { fateName = "Subtle Nightshade", npcName = "Artless Dodger" },
                { fateName = "Economic Peril",    npcName = "Jobb Guard" }
            },
            fatesWithContinuations = {
                "Toxic Nightshade",
                "Behind Anemone Lines"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Kholusia",
        zoneId    = 814,
        fatesList = {
            collectionsFates = {
                { fateName = "Ironbeard Builders - Rebuilt", npcName = "Tholl Engineer" }
            },
            otherNpcFates = {
                { fateName = "Ironbeard Builders - Resist", npcName = "Tholl Engineer" }
            },
            fatesWithContinuations = {},
            specialFates           = {
                "A Finale Most Formidable"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Amh Araeng",
        zoneId    = 815,
        fatesList = {
            collectionsFates       = {},
            otherNpcFates          = {
                { fateName = "Reptilian Roadblock",  npcName = "Darmal" },
                { fateName = "Armadillo Peccadillo", npcName = "Darmal" }
            },
            fatesWithContinuations = {},
            blacklistedFates       = {
                "Tolba No. 1", -- Unreliable pathing to enemies
            }
        }
    },
    {
        zoneName  = "Il Mheg",
        zoneId    = 816,
        fatesList = {
            collectionsFates = {
                { fateName = "Twice Upon a Time", npcName = "Nectar-seeking Pixie" }
            },
            otherNpcFates = {
                { fateName = "Once Upon a Time", npcName = "Nectar-seeking Pixie" },
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Rak'tika Greatwood",
        zoneId    = 817,
        fatesList = {
            collectionsFates = {
                { fateName = "Picking Up the Pieces", npcName = "Night's Blessed Missionary" },
                { fateName = "Pluck of the Draw",     npcName = "Myalna Bowsing" },
                { fateName = "Monkeying Around",      npcName = "Fanow Warder" }
            },
            otherNpcFates = {
                { fateName = "Queen of the Harpies",  npcName = "Fanow Huntress" },
                { fateName = "Shot Through the Hart", npcName = "Qilmet Redspear" },
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "The Tempest",
        zoneId    = 818,
        fatesList = {
            collectionsFates = {
                { fateName = "Low Coral Fiber", npcName = "Teushs Ooan" },
                { fateName = "Pearls Apart",    npcName = "Ondo Spearfisher" }
            },
            otherNpcFates = {
                { fateName = "Where Has the Dagon",       npcName = "Teushs Ooan" },
                { fateName = "Ondo of Blood",             npcName = "Teushs Ooan" },
                { fateName = "Lookin' Back on the Track", npcName = "Teushs Ooan" },
            },
            fatesWithContinuations = {},
            specialFates           = {
                "The Head, the Tail, the Whole Damned Thing"
            },
            blacklistedFates = {
                "Coral Support", -- Escort FATE
                "The Seashells He Sells", -- Escort FATE
            }
        }
    },
    {
        zoneName  = "Labyrinthos",
        zoneId    = 956,
        fatesList = {
            collectionsFates = {
                { fateName = "Sheaves on the Wind", npcName = "Vexed Researcher" },
                { fateName = "Moisture Farming",    npcName = "Well-moisturized Researcher" }
            },
            otherNpcFates          = {},
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Thavnair",
        zoneId    = 957,
        fatesList = {
            collectionsFates = {
                { fateName = "Full Petal Alchemist: Perilous Pickings", npcName = "Sajabaht" }
            },
            otherNpcFates = {},
            specialFates  = {
                "Devout Pilgrims vs. Daivadipa"
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Garlemald",
        zoneId    = 958,
        fatesList = {
            collectionsFates = {
                { fateName = "Parts Unknown", npcName = "Displaced Engineer" }
            },
            otherNpcFates = {
                { fateName = "Artificial Malevolence: 15 Minutes to Comply",     npcName = "Keltlona" },
                { fateName = "Artificial Malevolence: The Drone Army",           npcName = "Ebrelnaux" },
                { fateName = "Artificial Malevolence: Unmanned Aerial Villains", npcName = "Keltlona" },
                { fateName = "Amazing Crates",                                   npcName = "Hardy Refugee" }
            },
            fatesWithContinuations = {
                "Artificial Malevolence: Unmanned Aerial Villains"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Mare Lamentorum",
        zoneId    = 959,
        fatesList = {
            collectionsFates = {
                { fateName = "What a Thrill", npcName = "Thrillingway" }
            },
            otherNpcFates = {
                { fateName = "Lepus Lamentorum: Dynamite Disaster",   npcName = "Warringway" },
                { fateName = "Lepus Lamentorum: Cleaner Catastrophe", npcName = "Fallingway" },
            },
            fatesWithContinuations = {},
            blacklistedFates       = {
                "Hunger Strikes", -- Rocks obstruct line of sight
            }
        }
    },
    {
        zoneName  = "Ultima Thule",
        zoneId    = 960,
        fatesList = {
            collectionsFates = {
                { fateName = "Omicron Recall: Comms Expansion", npcName = "N-6205" }
            },
            otherNpcFates = {
                { fateName = "Wings of Glory",                    npcName = "Ahl Ein's Kin" },
                { fateName = "Omicron Recall: Secure Connection", npcName = "N-6205" },
                { fateName = "Only Just Begun",                   npcName = "Myhk Nehr" }
            },
            specialFates = {
                "Omicron Recall: Killing Order"
            },
            fatesWithContinuations = {},
            blacklistedFates       = {}
        }
    },
    {
        zoneName  = "Elpis",
        zoneId    = 961,
        fatesList = {
            collectionsFates = {
                { fateName = "So Sorry, Sokles", npcName = "Flora Overseer" }
            },
            otherNpcFates = {
                { fateName = "Grand Designs: Unknown Execution", npcName = "Meletos the Inscrutable" },
                { fateName = "Grand Designs: Aigokeros",         npcName = "Meletos the Inscrutable" },
                { fateName = "Nature's Staunch Protector",       npcName = "Monoceros Monitor" },
            },
            fatesWithContinuations = {
                "Grand Designs: Aigokeros",
                "Grand Designs: Unknown Execution"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Urqopacha",
        zoneId    = 1187,
        fatesList = {
            collectionsFates = {},
            otherNpcFates    = {
                { fateName = "Pasture Expiration Date", npcName = "Tsivli Stoutstrider" },
                { fateName = "Gust Stop Already",       npcName = "Mourning Yok Huy" },
                { fateName = "Lay Off the Horns",       npcName = "Yok Huy Vigilkeeper" },
                { fateName = "Birds Up",                npcName = "Coffee Farmer" },
                { fateName = "Salty Showdown",          npcName = "Chirwagur Sabreur" },
                { fateName = "Fire Suppression",        npcName = "Tsivli Stoutstrider" },
                { fateName = "Panaq Attack",            npcName = "Pelupelu Peddler" }
            },
            fatesWithContinuations = {
                "Gust Stop Already",
                "Salty Showdown"
            },
            blacklistedFates = {
                "Young Volcanoes",
                "Wolf Parade", -- Ambiguous Pelupelu Peddler target
                "Panaq Attack" -- Ambiguous Pelupelu Peddler target
            }
        }
    },
    {
        zoneName  = "Kozama'uka",
        zoneId    = 1188,
        fatesList = {
            collectionsFates = {
                { fateName = "Borne on the Backs of Burrowers", npcName = "Moblin Forager" },
                { fateName = "Combing the Area",                npcName = "Hanuhanu Combmaker" },
            },
            otherNpcFates = {
                { fateName = "There's Always a Bigger Beast", npcName = "Hanuhanu Angler" },
                { fateName = "Toucalibri at That Game",       npcName = "Hanuhanu Windscryer" },
                { fateName = "Putting the Fun in Fungicide",  npcName = "Bagnobrok Craftythoughts" },
                { fateName = "Reeds in Need",                 npcName = "Hanuhanu Farmer" },
                { fateName = "Tax Dodging",                   npcName = "Pelupelu Peddler" },
            },
            fatesWithContinuations = {},
            blacklistedFates       = {
                "Mole Patrol",
                "Tax Dodging" -- Ambiguous Pelupelu Peddler target
            }
        }
    },
    {
        zoneName  = "Yak T'el",
        zoneId    = 1189,
        fatesList = {
            collectionsFates = {
                { fateName = "Escape Shroom", npcName = "Hoobigo Forager" }
            },
            otherNpcFates = {
                { fateName = "Could've Found Something Bigger", npcName = "Xbr'aal Hunter" },
                { fateName = "Stick it to the Mantis",          npcName = "Xbr'aal Sentry" },
                { fateName = "La Selva se lo Llev\u{F3}",       npcName = "Xbr'aal Hunter" },
                { fateName = "Stabbing Gutward",                npcName = "Doppro Spearbrother" },
                { fateName = "Porting Is Such Sweet Sorrow",    npcName = "Hoobigo Porter" }
            },
            fatesWithContinuations = {
                "Stabbing Gutward"
            },
            blacklistedFates = {
                "The Departed"
            }
        }
    },
    {
        zoneName  = "Shaaloani",
        zoneId    = 1190,
        fatesList = {
            collectionsFates = {
                { fateName = "Gonna Have Me Some Fur", npcName = "Tonawawtan Trapper" },
                { fateName = "The Serpentlord Sires",  npcName = "Br'uk Vaw of the Setting Sun" }
            },
            otherNpcFates = {
                { fateName = "The Dead Never Die",       npcName = "Tonawawtan Worker" }, -- 22 boss
                { fateName = "Ain't What I Herd",        npcName = "Hhetsarro Herder" }, -- 23 normal
                { fateName = "Helms off to the Bull",    npcName = "Hhetsarro Herder" }, -- 22 boss
                { fateName = "A Raptor Runs Through It", npcName = "Hhetsarro Angler" }, -- 24 tower defense
                { fateName = "The Serpentlord Suffers",  npcName = "Br'uk Vaw of the Setting Sun" },
                { fateName = "That's Me and the Porter", npcName = "Pelupelu Peddler" },
            },
            fatesWithContinuations = {
                "The Serpentlord Sires"
            },
            specialFates = {
                "The Serpentlord Seethes" -- Special boss FATE
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName  = "Heritage Found",
        zoneId    = 1191,
        fatesList = {
            collectionsFates = {
                { fateName = "License to Dill",      npcName = "Tonawawtan Provider" },
                { fateName = "When It's So Salvage", npcName = "Refined Reforger" }
            },
            otherNpcFates = {
                { fateName = "It's Super Defective",     npcName = "Novice Hunter" },
                { fateName = "Running of the Katobleps", npcName = "Novice Hunter" },
                { fateName = "Ware the Wolves",          npcName = "Imperiled Hunter" },
                { fateName = "Domo Arigato",             npcName = "Perplexed Reforger" },
                { fateName = "Old Stampeding Grounds",   npcName = "Driftdowns Reforger" },
                { fateName = "Pulling the Wool",         npcName = "Panicked Courier" }
            },
            fatesWithContinuations = {
                "Domo Arigato"
            },
            blacklistedFates = {
                "When It's So Salvage", -- Unreliable terrain
                "print('I hate snakes')"
            }
        }
    },
    {
        zoneName  = "Living Memory",
        zoneId    = 1192,
        fatesList = {
            collectionsFates = {
                { fateName = "Seeds of Tomorrow",  npcName = "Unlost Sentry GX" },
                { fateName = "Scattered Memories", npcName = "Unlost Sentry GX" }
            },
            otherNpcFates = {
                { fateName = "Canal Carnage", npcName = "Unlost Sentry GX" },
                { fateName = "Mascot March",  npcName = "The Grand Marshal" }
            },
            fatesWithContinuations = {
                "Plumbers Don't Fear Slimes",
                "Mascot March"
            },
            specialFates = {
                "Mascot Murder"
            },
            blacklistedFates = {
                "Plumbers Don't Fear Slimes", -- Reported script crash
            }
        }
    }
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    local waitFor  = { "Lifestream", "TextAdvance", "vnavmesh" }
    local rotation = RotationPlugins[ConfigRotationPlugin]
    if rotation then
        table.insert(waitFor, rotation)
    end

    if RunCollection then
        Echo(string.format("Another activity collection is already managed by MoLib..!!"), LogPrefix)
        LogInfo(string.format("%s Another activity collection is already managed by MoLib..!!", LogPrefix))
        return false
    end

    CollectionOwned = true

    local success, reason = StartCollection(EnableCollection, {
        waitFor = waitFor,
        timeout = LoadTimeout,
    })

    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", EnableCollection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, EnableCollection, reason))
        return false
    end

    return true
end

-------------------
--    Cleanup    --
-------------------

function StopFatePath()
    ApproachStalledSince = nil
    if not PathStarted then
        return
    end

    local stopped = WaitUntil(function()
        if PathfindInProgress() then
            return false
        end

        PathStopIfStarted(PathStarted)
        return PathIsIdle()
    end, PathStopTimeout, PollSeconds)

    PathStarted     = not stopped
    PathStopPending = not stopped
    if PathStopPending then
        LogDebug(string.format("%s Still waiting for the FATE path to stop..!!", LogPrefix))
    end
end

function ReadFatePreset()
    if RotationPlugin == "BMR" then
        return BossModRebornGetPreset()
    end

    if IsIpcReady("BossMod.Presets.GetActive", { "string" }) then
        return BossModGetPreset() or ""
    end
end

function SetFatePreset(name)
    if RotationPlugin == "BMR" then
        return BossModRebornSetPreset(name)
    end

    return BossModSetPreset(name)
end

function ClearFatePreset()
    if not ActivePreset and not PendingPreset then
        return true
    end

    local current = ReadFatePreset()
    if current == nil then
        return false
    end

    if current == ActivePreset or current == PendingPreset then
        if not SetFatePreset(nil) or not WaitUntil(function() return ReadFatePreset() == "" end, PluginTimeout, PollSeconds) then
            return false
        end
    end

    ActivePreset  = nil
    PendingPreset = nil
    return true
end

function CloseFateShop()
    local session = ShopSession
    if not session then
        return
    end

    if (HasTarget(session.name, false, session.id, session.position) or (session.opened and not Entity.Target)) and not IsAddonReady("SelectYesno") then
        if IsAddonReady(session.addon) then
            Execute(string.format("/callback %s true -1", session.addon))
        elseif not session.opened and IsAddonReady("SelectIconString") then
            Execute("/callback SelectIconString true -1")
        end
    end

    ShopSession = nil
end

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
    StopFatePath()
    if PathStopPending then
        Echo(string.format("Could not confirm the FATE path stopped. Check vnavmesh..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm the FATE path stopped. Check vnavmesh..!!", LogPrefix))
    end

    if not TurnOffCombatMods() and not TurnOffCombatMods() then
        Echo(string.format("Check rotation, presets, AI, follow settings and role distance after cleanup..!!"), LogPrefix)
        LogInfo(string.format("%s Check rotation, presets, AI, follow settings and role distance after cleanup..!!", LogPrefix))
    end

    if PreviousAoE and not RotationSolverSetAoE(PreviousAoE) then
        Echo(string.format("Could not restore the previous AoE setting..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous AoE setting..!!", LogPrefix))
    end

    if BellOwned and IsAddonReady("RetainerList") and ARIsBusy() == false then
        Execute("/callback RetainerList true -1")
    end

    CloseFateShop()

    if TextAdvanceStarted then
        TextAdvanceStarted = not TextAdvanceSetControl(LogPrefix, false)
        if TextAdvanceStarted then
            Echo(string.format("Could not release TextAdvance control..!!"), LogPrefix)
            LogInfo(string.format("%s Could not release TextAdvance control..!!", LogPrefix))
        end
    end

    if CollectionOwned then
        CollectionOwned = not EndCollection()
        if CollectionOwned then
            Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
            LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
        end
    end
end

-------------------
--    Prepare    --
-------------------

function CanStartCombat()
    if RotationPlugin == "RSR" and RotationSolverIsActive() ~= false then
        Echo(string.format("Check that RotationSolver is available and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is available and its rotation is off..!!", LogPrefix))
        return false
    end

    if RotationPlugin == "Wrath" and (not IPC.WrathCombo or not IPC.WrathCombo.IPCReady or not IPC.WrathCombo.RegisterForLease or not IPC.WrathCombo.ReleaseControl or not IPC.WrathCombo.SetAutoRotationState or not IPC.WrathCombo.GetAutoRotationState or not IPC.WrathCombo.IPCReady() or IPC.WrathCombo.GetAutoRotationState() ~= false) then
        Echo(string.format("Check that Wrath is available and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that Wrath is available and its rotation is off..!!", LogPrefix))
        return false
    end

    if DodgingPlugin == "BMR" and BossModRebornIsAIEnabled() ~= false then
        Echo(string.format("Check that BossModReborn AI is available and idle before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Check that BossModReborn AI is available and idle before farming..!!", LogPrefix))
        return false
    end

    if DodgingPlugin == "VBM" and BossModIsAIEnabled() ~= false then
        Echo(string.format("Check that BossMod AI is available and disabled before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Check that BossMod AI is available and disabled before farming..!!", LogPrefix))
        return false
    end

    if RotationAoePreset ~= "" or RotationHoldBuffPreset ~= "" or RotationSingleTargetPreset ~= "" then
        if RotationPlugin == "BMR" and BossModRebornGetPreset() ~= "" then
            Echo(string.format("Check that BossModReborn has no active AI preset..!!"), LogPrefix)
            LogInfo(string.format("%s Check that BossModReborn has no active AI preset..!!", LogPrefix))
            return false
        end

        if RotationPlugin == "VBM" then
            local active = BossModGetPreset()
            if not IsIpcReady("BossMod.Presets.GetActive", { "string" }) or (active and active ~= "") then
                Echo(string.format("Check that BossMod has no active preset..!!"), LogPrefix)
                LogInfo(string.format("%s Check that BossMod has no active preset..!!", LogPrefix))
                return false
            end
        end
    end

    return true
end

function SettingText(value)
    if type(value) ~= "string" then
        return ""
    end

    return value:match("^%s*(.-)%s*$")
end

function CanStartFarming()
    if not Player or not Player.Job or not GetPlayerPosition() or IsDead() then
        Echo(string.format("Wait for the character to load before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Wait for the character to load before farming..!!", LogPrefix))
        return false
    end

    if not IsOutsideDuty() or (HasPlugin("Lifestream") and LifestreamIsBusy()) then
        DutyInterrupted = IsBoundByDuty() or IsInDutyQueue() or DFGetQueueState() ~= "None"
        Echo(string.format("Finish travel and leave the duty or queue before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Finish travel and leave the duty or queue before farming..!!", LogPrefix))
        return false
    end

    if HasPlugin("vnavmesh") and not PathIsIdle() then
        Echo(string.format("Stop the existing vnavmesh path before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Stop the existing vnavmesh path before farming..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareFateFarming()
    local helpers = {
        "TextAdvanceSetControl", "BossModRebornGetDistance", "VnavmeshMoveToFlag", "WrathComboSetRotation",
        "RotationSolverChangeMode", "RotationSolverIsActive", "RotationSolverSetAoE", "BossModRebornEnableAI",
        "BossModRebornIsAIEnabled", "BossModEnableAI", "BossModIsAIEnabled", "BossModRebornGetPreset",
        "BossModRebornSetPreset", "BossModGetPreset", "BossModSetPreset", "BossModRebornSetDistance",
        "BossModFollowSettings", "TravelWithRetry", "RotationSolverGetAoE", "TextAdvanceIsEnabled",
        "PathStopIfStarted", "ARProcessAtBell", "WaitForNavMesh", "InteractTarget", "StartCollection",
        "EndCollection", "IsOutsideDuty", "PathfindAndMoveTo", "PathIsIdle", "CanTravel", "TextAdvanceControlIs", "IsInZone", "WaitUntil",
        "ARIsBusy", "MateriaExtraction", "CanExtractMateria", "Repair", "NeedsRepair", "IsInCombat", "IsOccupiedInQuestEvent",
        "FindCurrencyShopRow", "WaitForCurrencyShopRow", "GetAttribute", "ToCleanString",
    }

    for _, name in ipairs(helpers) do
        if type(_ENV[name]) ~= "function" then
            Echo(string.format("Refresh MoLib in SND. Missing helper -> %s..!!", name), LogPrefix)
            LogInfo(string.format("%s Refresh MoLib in SND. Missing helper -> %s..!!", LogPrefix, name))
            return false
        end
    end

    EnableCollection = SettingText(EnableCollection)
    ItemToPurchase   = SettingText(ItemToPurchase)
    FallbackMaterial = SettingText(FallbackMaterial)
    ChocoboStance    = SettingText(ChocoboStance)

    ShouldExchangeBicolorGemstones = ItemToPurchase ~= "" and ItemToPurchase ~= "None"
    ShouldSummonChocobo            = ChocoboStance ~= "" and ChocoboStance ~= "None"

    EchoLevel                  = SettingText(EchoLevel):lower()
    ConfigRotationPlugin       = SettingText(ConfigRotationPlugin):lower()
    DodgeConfig                = SettingText(DodgeConfig):lower()
    PercentageToHoldBuff       = tonumber(PercentageToHoldBuff)
    Forlorns                   = SettingText(Forlorns):lower()
    IgnoreForlorns             = Forlorns == "none"
    IgnoreBigForlornOnly       = Forlorns == "small"
    EnableChangeInstance       = EnableChangeInstance and not CompanionScriptMode
    RotationSingleTargetPreset = SettingText(RotationSingleTargetPreset)
    RotationAoePreset          = SettingText(RotationAoePreset)
    RotationHoldBuffPreset     = SettingText(RotationHoldBuffPreset)

    if not PercentageToHoldBuff or PercentageToHoldBuff < 0 or PercentageToHoldBuff > MaxProgressPercent or PercentageToHoldBuff % 1 ~= 0 then
        Echo(string.format("Set Hold Buff Rotation to a whole percentage from 0 to %d..!!", MaxProgressPercent), LogPrefix)
        LogInfo(string.format("%s Set Hold Buff Rotation to a whole percentage from 0 to %d..!!", LogPrefix, MaxProgressPercent))
        return false
    end

    if EnableCollection == "" then
        Echo(string.format("Set EnableCollection to a plugin collection name..!!"), LogPrefix)
        LogInfo(string.format("%s Set EnableCollection to a plugin collection name..!!", LogPrefix))
        return false
    end

    local function inRange(value, maximum)
        return type(value) == "number" and value >= 0 and value <= maximum
    end

    if not inRange(MeleeDist, MaxCombatDistance) or not inRange(RangedDist, MaxCombatDistance) then
        Echo(string.format("Set melee and ranged distances between 0 and %d yalms..!!", MaxCombatDistance), LogPrefix)
        LogInfo(string.format("%s Set melee and ranged distances between 0 and %d yalms..!!", LogPrefix, MaxCombatDistance))
        return false
    end

    if not inRange(CompletionToIgnoreFate, MaxProgressPercent) or not inRange(CompletionToJoinBossFate, MaxProgressPercent) or not inRange(CompletionToJoinSpecialBossFates, MaxProgressPercent) then
        Echo(string.format("Set FATE progress thresholds between 0 and %d..!!", MaxProgressPercent), LogPrefix)
        LogInfo(string.format("%s Set FATE progress thresholds between 0 and %d..!!", LogPrefix, MaxProgressPercent))
        return false
    end

    if not inRange(MinFateMinutes, MaxFateMinutes) then
        Echo(string.format("Set a valid minimum FATE duration..!!"), LogPrefix)
        LogInfo(string.format("%s Set a valid minimum FATE duration..!!", LogPrefix))
        return false
    end

    MinTimeLeftToIgnoreFate = MinFateMinutes * SecondsPerMinute

    if not CanStartFarming() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not CanStartFarming() then
        return false
    end

    luanet.load_assembly("SomethingNeedDoing")
    EntityWrapper          = luanet.import_type("SomethingNeedDoing.LuaMacro.Wrappers.EntityWrapper")
    MainClass              = Player.Job
    LastStuckCheckPosition = GetPlayerPosition()

    if ConfigRotationPlugin == "any" then
        if HasPlugin("WrathCombo") then
            RotationPlugin = "Wrath"
        elseif HasPlugin("RotationSolver") then
            RotationPlugin = "RSR"
        elseif HasPlugin("BossModReborn") then
            RotationPlugin = "BMR"
        elseif HasPlugin("BossMod") then
            RotationPlugin = "VBM"
        end
    elseif ConfigRotationPlugin == "wrath" and HasPlugin("WrathCombo") then
        RotationPlugin = "Wrath"
    elseif ConfigRotationPlugin == "rotationsolver" and HasPlugin("RotationSolver") then
        RotationPlugin = "RSR"
    elseif ConfigRotationPlugin == "bossmodreborn" and HasPlugin("BossModReborn") then
        RotationPlugin = "BMR"
    elseif ConfigRotationPlugin == "bossmod" and HasPlugin("BossMod") then
        RotationPlugin = "VBM"
    end

    if not RotationPlugin then
        Echo(string.format("The selected rotation plugin is unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s The selected rotation plugin is unavailable..!!", LogPrefix))
        return false
    end

    if DodgeConfig == "any" then
        if HasPlugin("BossModReborn") then
            DodgingPlugin = "BMR"
        elseif HasPlugin("BossMod") then
            DodgingPlugin = "VBM"
        else
            DodgingPlugin = "None"
        end
    elseif DodgeConfig == "bossmodreborn" and HasPlugin("BossModReborn") then
        DodgingPlugin = "BMR"
    elseif DodgeConfig == "bossmod" and HasPlugin("BossMod") then
        DodgingPlugin = "VBM"
    else
        DodgingPlugin = "None"
    end

    if RotationPlugin == "BMR" then
        DodgingPlugin = "BMR"
    elseif RotationPlugin == "VBM" then
        DodgingPlugin = "VBM"
    elseif DodgingPlugin == "None" and DodgeConfig ~= "none" then
        if HasPlugin("BossModReborn") then
            DodgingPlugin = "BMR"
        elseif HasPlugin("BossMod") then
            DodgingPlugin = "VBM"
        end

        if DodgingPlugin ~= "None" then
            local loaded = DodgingPlugin == "BMR" and "BossModReborn" or "BossMod"
            Echo(string.format("The selected dodging plugin is not loaded. Using %s..!!", loaded), LogPrefix)
            LogInfo(string.format("%s The selected dodging plugin is not loaded. Using %s..!!", LogPrefix, loaded))
        end
    end

    if RotationPlugin == "RSR" and not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) then
        Echo(string.format("RotationSolver IPC did not load with %s..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s RotationSolver IPC did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    if DodgingPlugin == "BMR" and not WaitUntil(function() return BossModRebornIsAIEnabled() ~= nil end, LoadTimeout, PollSeconds) then
        Echo(string.format("BossModReborn IPC did not load with %s..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s BossModReborn IPC did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    if not CanStartCombat() then
        return false
    end

    if DodgingPlugin == "None" then
        Echo(string.format("No dodging plugin is active. Avoid area attacks manually..!!"), LogPrefix)
        LogInfo(string.format("%s No dodging plugin is active. Avoid area attacks manually..!!", LogPrefix))
    end

    if Retainers and not HasPlugin("AutoRetainer") then
        Retainers = false
        Echo(string.format("AutoRetainer is unavailable. Skipping retainers..!!"), LogPrefix)
        LogInfo(string.format("%s AutoRetainer is unavailable. Skipping retainers..!!", LogPrefix))
    end

    if ShouldGrandCompanyTurnIn and not HasPlugin("AutoRetainer") then
        ShouldGrandCompanyTurnIn = false
        Echo(string.format("AutoRetainer is unavailable. Skipping Grand Company turn-ins..!!"), LogPrefix)
        LogInfo(string.format("%s AutoRetainer is unavailable. Skipping Grand Company turn-ins..!!", LogPrefix))
    end

    return true
end

-----------------
--    Utils    --
-----------------

function GetBuddyTimeRemaining()
    local info = Instances.Buddy and Instances.Buddy.CompanionInfo
    return info and info.TimeLeft or 0
end

function SetMapFlag(zoneId, position)
    LogDebug(string.format("%s Setting map flag in zone %s at (%s, %s)..!!", LogPrefix, zoneId, position.X, position.Z))
    Instances.Map.Flag:SetFlagMapMarker(zoneId, position.X, position.Z)
end

function GetZoneInstance()
    return InstancedContent.PublicInstance.InstanceId
end

function AttemptToTargetClosestFateEnemy()
    local closestTarget         = nil
    local closestTargetDistance = math.maxinteger
    for i = 0, Svc.Objects.Length - 1 do
        local obj = Svc.Objects[i]
        if obj and obj.Position and obj.IsTargetable and obj:IsHostile() and not obj.IsDead and CurrentFate and EntityWrapper(obj).FateId == CurrentFate.fateId then
            local dist = DistanceToPosition(obj.Position)
            if dist < closestTargetDistance then
                closestTargetDistance = dist
                closestTarget         = obj
            end
        end
    end

    if closestTarget ~= nil then
        Svc.Targets.Target = closestTarget
    end
end

function Normalize(v)
    local len = v:Length()
    if len == 0 then
        return v
    end

    return v / len
end

function MoveToTargetHitbox()
    if Svc.Targets.Target == nil then
        return
    end

    local playerPos = GetPlayerPosition()
    if not playerPos or not Entity.Target or not Entity.Target.Position then
        return
    end

    local targetPos = Entity.Target.Position
    local distance  = FateTargetDistance()
    if distance == 0 then
        return
    end

    local desiredRange = math.max(MinimumTargetRange, GetTargetHitboxRadius() + GetPlayerHitboxRadius() + MaxDistance)
    if distance <= (desiredRange + TargetStopTolerance) then
        return
    end

    local dir = Normalize(playerPos - targetPos)
    if dir:Length() == 0 then
        return
    end

    local ideal  = targetPos + (dir * desiredRange)
    local newPos = QueryMeshPointOnFloor(ideal.X, ideal.Y, ideal.Z, false, TargetFloorSearchRange) or ideal
    MoveToPosition(newPos, false)
end

-----------------
--    FATEs    --
-----------------

function IsCollectionsFate(fateName)
    for _, collectionsFate in ipairs(SelectedZone.fatesList.collectionsFates) do
        if collectionsFate.fateName == fateName then
            return true
        end
    end

    return false
end

function IsBossFate(fate)
    return fate.IconId == BossFateIconId
end

function IsOtherNpcFate(fateName)
    for _, otherNpcFate in ipairs(SelectedZone.fatesList.otherNpcFates) do
        if otherNpcFate.fateName == fateName then
            return true
        end
    end

    return false
end

function IsSpecialFate(fateName)
    if SelectedZone.fatesList.specialFates == nil then
        return false
    end

    for _, specialFate in ipairs(SelectedZone.fatesList.specialFates) do
        if specialFate == fateName then
            return true
        end
    end

    return false
end

function IsBlacklistedFate(fateName)
    for _, blacklistedFate in ipairs(SelectedZone.fatesList.blacklistedFates) do
        if blacklistedFate == fateName then
            return true
        end
    end

    if not JoinCollectionsFates then
        for _, collectionsFate in ipairs(SelectedZone.fatesList.collectionsFates) do
            if collectionsFate.fateName == fateName then
                return true
            end
        end
    end

    return false
end

function GetFateNpcName(fateName)
    for _, fate in ipairs(SelectedZone.fatesList.otherNpcFates) do
        if fate.fateName == fateName then
            return fate.npcName
        end
    end

    for _, fate in ipairs(SelectedZone.fatesList.collectionsFates) do
        if fate.fateName == fateName then
            return fate.npcName
        end
    end
end

function IsFateActive(fate)
    if not fate or not fate.State or fate.State == FateState.None or SkippedFates[fate.Id] then
        return false
    else
        return fate.State ~= FateState.Ending and fate.State ~= FateState.Ended and fate.State ~= FateState.Failed
    end
end

function InActiveFate()
    local activeFates = Fates.GetActiveFates()
    if not activeFates then
        return false
    end

    for i = 0, activeFates.Count - 1 do
        if IsFateActive(activeFates[i]) and activeFates[i].InFate then
            return true
        end
    end

    return false
end

function SelectNextZone()
    local nextZone   = nil
    local nextZoneId = GetZoneID()

    for _, zone in ipairs(FatesData) do
        if nextZoneId == zone.zoneId then
            nextZone = zone
        end
    end

    if nextZone == nil then
        Echo(string.format("No NPC FATE data for this zone..!!"), LogPrefix)
        LogInfo(string.format("%s No NPC FATE data for this zone..!!", LogPrefix))
        nextZone = {
            zoneName  = "",
            zoneId    = nextZoneId,
            fatesList = {
                collectionsFates       = {},
                otherNpcFates          = {},
                bossFates              = {},
                blacklistedFates       = {},
                fatesWithContinuations = {}
            }
        }
    end

    nextZone.aetheryteList = {}

    local aetherytes = GetAetherytesInZone(nextZone.zoneId)
    for _, aetheryte in ipairs(aetherytes) do
        local position = Instances.Telepo:GetAetherytePosition(aetheryte.AetheryteId)
        local name     = FateAetheryteName(aetheryte)
        if position and name ~= "" then
            table.insert(nextZone.aetheryteList, { aetheryteName = name, position = position })
        end
    end

    if nextZone.flying == nil then
        nextZone.flying = true
    end

    return nextZone
end

function BuildFateTable(fateObj)
    local fateTable = {
        fateObject  = fateObj,
        fateId      = fateObj.Id,
        fateName    = fateObj.Name,
        duration    = fateObj.Duration,
        startTime   = fateObj.StartTimeEpoch,
        position    = fateObj.Location,
        isBonusFate = fateObj.IsBonus == true,
    }

    fateTable.npcName = GetFateNpcName(fateTable.fateName)

    local currentTime = os.time()
    if fateTable.startTime == 0 then
        fateTable.timeLeft = UnstartedDuration
    else
        fateTable.timeElapsed = math.max(0, currentTime - fateTable.startTime)
        fateTable.timeLeft    = fateTable.duration - fateTable.timeElapsed
    end

    fateTable.isCollectionsFate = IsCollectionsFate(fateTable.fateName)
    fateTable.isBossFate        = IsBossFate(fateTable.fateObject)
    fateTable.isOtherNpcFate    = IsOtherNpcFate(fateTable.fateName)
    fateTable.isSpecialFate     = IsSpecialFate(fateTable.fateName)
    fateTable.isBlacklistedFate = IsBlacklistedFate(fateTable.fateName)

    fateTable.hasContinuation = false
    for _, continuationFate in ipairs(SelectedZone.fatesList.fatesWithContinuations) do
        if fateTable.fateName == continuationFate then
            fateTable.hasContinuation = true
        end
    end

    return fateTable
end

function IsEligibleFate(fate)
    local progress = fate.fateObject.Progress
    if SkippedFates[fate.fateId] or fate.isBlacklistedFate or (BonusFatesOnly and not fate.isBonusFate) or progress >= 100 or progress > CompletionToIgnoreFate or fate.timeLeft < MinTimeLeftToIgnoreFate then
        return false
    end

    if fate.isBossFate then
        local minimum = fate.isSpecialFate and CompletionToJoinSpecialBossFates or CompletionToJoinBossFate
        return progress >= minimum
    end

    return fate.duration > 0 or (fate.startTime == 0 and fate.npcName ~= nil)
end

function PreferFate(candidate, selected)
    if not selected then
        return true
    end

    if candidate.isBonusFate ~= selected.isBonusFate then
        return candidate.isBonusFate
    end

    local candidateWaiting = candidate.startTime == 0 and candidate.npcName ~= nil
    local selectedWaiting  = selected.startTime == 0 and selected.npcName ~= nil
    if candidateWaiting ~= selectedWaiting then
        return not candidateWaiting
    end

    if candidate.travelCost ~= selected.travelCost then
        return candidate.travelCost < selected.travelCost
    end

    if candidate.fateObject.Progress ~= selected.fateObject.Progress then
        return candidate.fateObject.Progress > selected.fateObject.Progress
    end

    if candidate.timeLeft ~= selected.timeLeft then
        return candidate.timeLeft > selected.timeLeft
    end

    if candidate.distance ~= selected.distance then
        return candidate.distance < selected.distance
    end

    return candidate.fateId < selected.fateId
end

function SelectNextFate()
    local fates = Fates.GetActiveFates()
    if not fates then
        return nil
    end

    local selected
    for i = 0, fates.Count - 1 do
        local fate     = fates[i]
        local position = fate and fate.Location
        if IsFateActive(fate) and fate.Id and fate.Name and fate.Progress and fate.StartTimeEpoch and fate.Duration and position and (position.X ~= 0 or position.Z ~= 0) then
            local candidate = BuildFateTable(fate)
            local eligible  = IsEligibleFate(candidate)
            local remaining = candidate.startTime == 0 and "unstarted" or string.format("%.0fs", candidate.timeLeft)
            candidate.travelCost, candidate.distance = GetDistanceToPointWithAetheryteTravel(position)
            LogDebug(string.format("%s FATE #%s %s -> bonus=%s, eligible=%s, distance=%.2f, travel cost=%.2f, progress=%s%%, time left=%s..!!",
                LogPrefix, candidate.fateId, candidate.fateName, tostring(candidate.isBonusFate), tostring(eligible),
                candidate.distance, candidate.travelCost, fate.Progress, remaining))

            if eligible and PreferFate(candidate, selected) then
                selected = candidate
            end
        end
    end

    if selected then
        LogDebug(string.format("%s Selected FATE #%s %s..!!", LogPrefix, selected.fateId, selected.fateName))
    else
        LogDebug(string.format("%s No eligible FATEs found..!!", LogPrefix))
    end

    Wait(SelectionDelay)
    return selected
end

function AcceptFatePrompt()
    if not CurrentFate or not CurrentFate.npcName or not HasTarget(CurrentFate.npcName, false) or not IsAddonReady("SelectYesno") then
        return
    end

    local text = GetNodeText("SelectYesno", 1, ConfirmationTextNode)
    if text and text:find("The recommended level for this FATE is", 1, true) then
        Execute("/callback SelectYesno true 0")
    elseif text and text ~= "" and CurrentFate.unknownPrompt ~= text then
        CurrentFate.unknownPrompt = text
        LogInfo(string.format("%s Unrecognized FATE prompt %s..!!", LogPrefix, text))
    end
end

----------------
--    Move    --
----------------

function StartFatePath(flag, fly)
    if not PathIsIdle() then
        return
    end

    PathStarted          = false
    PathStopPending      = false
    ApproachStalledSince = nil

    if flag then
        PathStarted = VnavmeshMoveToFlag(fly)
        if PathStarted then
            LastStuckCheckTime     = os.time()
            LastStuckCheckPosition = GetPlayerPosition()
        end
    else
        local target   = Entity.Target
        local position = target and target.Position
        if position then
            PathStarted = PathfindAndMoveTo(position.X, position.Y, position.Z, fly)
        end
    end
end

function MoveToPosition(position, fly)
    if position and PathIsIdle() then
        PathStopPending      = false
        ApproachStalledSince = nil
        PathStarted          = PathfindAndMoveTo(position.X, position.Y, position.Z, fly)
    end
end

function DistanceBetweenPositions(first, second)
    return DistanceBetween(first.X, first.Y, first.Z, second.X, second.Y, second.Z)
end

function DistanceToPosition(position)
    return GetDistanceToPoint(position.X, position.Y, position.Z)
end

function FateTargetDistance()
    return GetDistanceToTarget() or math.huge
end

function GetDistanceToTargetFlat()
    if Entity.Target and Entity.Target.Position then
        return GetDistanceToPointFlat(Entity.Target.Position)
    else
        return math.maxinteger
    end
end

function GetDistanceToPointFlat(vec3)
    return DistanceBetweenFlat(GetPlayerPosition(), vec3)
end

function DistanceBetweenFlat(pos1, pos2)
    if not pos1 or not pos2 then
        return math.huge
    end

    local dx = pos1.X - pos2.X
    local dz = pos1.Z - pos2.Z
    return math.sqrt(dx * dx + dz * dz)
end

function RandomAdjustCoordinates(position, maxDistance)
    local angle   = math.random() * HalfTurnsPerCircle * math.pi
    local xAdjust = maxDistance * math.random()
    local zAdjust = maxDistance * math.random()

    local randomX = position.X + (xAdjust * math.cos(angle))
    local randomY = position.Y + maxDistance
    local randomZ = position.Z + (zAdjust * math.sin(angle))

    return Vector3(randomX, randomY, randomZ)
end

function GetAetherytesInZone(zoneId)
    local aetherytesInZone = {}
    for _, aetheryte in ipairs(Svc.AetheryteList) do
        if aetheryte.TerritoryId == zoneId then
            table.insert(aetherytesInZone, aetheryte)
        end
    end

    return aetherytesInZone
end

function FateAetheryteName(aetheryte)
    local row   = aetheryte.AetheryteData and aetheryte.AetheryteData.Value
    local place = row and row.PlaceName and row.PlaceName.Value
    return place and place.Name and place.Name:GetText() or ""
end

function GetDistanceToPointWithAetheryteTravel(position)
    local distance = DistanceToPosition(position)
    local cost     = distance
    for _, aetheryte in ipairs(SelectedZone.aetheryteList) do
        cost = math.min(cost, DistanceBetweenPositions(aetheryte.position, position) + TeleportPenalty)
    end

    return cost, distance
end

function GetClosestAetheryte(position, teleportTimePenalty)
    if not position then
        return nil
    end

    local closestAetheryte      = nil
    local closestTravelDistance = math.maxinteger
    for _, aetheryte in ipairs(SelectedZone.aetheryteList) do
        LogDebug(string.format("%s Considering aetheryte %s..!!", LogPrefix, aetheryte.aetheryteName))
        local distanceAetheryteToFate = DistanceBetweenPositions(aetheryte.position, position)
        local comparisonDistance      = distanceAetheryteToFate + teleportTimePenalty
        LogDebug(string.format("%s Travel cost via %s including the teleport penalty is %s..!!", LogPrefix, aetheryte.aetheryteName, tostring(comparisonDistance)))

        if comparisonDistance < closestTravelDistance then
            LogDebug(string.format("%s Updating closest aetheryte to %s..!!", LogPrefix, aetheryte.aetheryteName))
            closestTravelDistance = comparisonDistance
            closestAetheryte      = aetheryte
        end
    end

    return closestAetheryte
end

function GetClosestAetheryteToPoint(position, teleportTimePenalty)
    local directFlightDistance = DistanceToPosition(position)
    LogDebug(string.format("%s Direct flight distance is %s..!!", LogPrefix, directFlightDistance))
    local closestAetheryte = GetClosestAetheryte(position, teleportTimePenalty)
    if closestAetheryte ~= nil then
        local closestAetheryteDistance = DistanceBetweenPositions(position, closestAetheryte.position) + teleportTimePenalty
        if closestAetheryteDistance < directFlightDistance then
            return closestAetheryte
        end
    end

    return nil
end

function TeleportToClosestAetheryteToFate(nextFate)
    local aetheryteForClosestFate = GetClosestAetheryteToPoint(nextFate.position, TeleportPenalty)
    if aetheryteForClosestFate ~= nil then
        return TeleportTo(aetheryteForClosestFate.aetheryteName, SelectedZone.zoneId, aetheryteForClosestFate.position)
    end

    return false
end

function AcceptTeleportOfferLocation(destination)
    if IsAddonReady("_NotificationTelepo") and not IsAddonReady("SelectYesno") then
        local location = GetNodeText("_NotificationTelepo", TeleportLocationNode, TeleportLocationTextNode)
        if location and location ~= "" then
            Execute(string.format("/callback _Notification true 0 16 %s", location))
            Wait(TravelPollSeconds)

            if IsAddonReady("SelectYesno") then
                local text    = GetNodeText("SelectYesno", 1, ConfirmationTextNode)
                local offered = text and text:gsub("%s+", " "):match("^Accept Teleport to (.+)%?%s*$")
                if offered and offered:lower():gsub("^the ", "") == destination:lower():gsub("^the ", "") then
                    Execute("/callback SelectYesno true 0")
                    return true
                end

                LogInfo(string.format("%s Unmatched teleport prompt %s..!!", LogPrefix, text or ""))
            end
        end
    end

    return false
end

function CanContinueFateTravel()
    if StopScript or not CanTravel() or IsInDutyQueue() or not PathIsIdle() or IsAddonReady("SelectYesno") then
        return false
    end

    if State == CharacterState.moveToFate and CurrentFate and IsPlayerAvailable() and not IsBetweenAreas() then
        return IsFateActive(CurrentFate.fateObject)
    end

    return true
end

function TravelForFate(destination, arrived, travel)
    StopFatePath()
    local success = TravelWithRetry(destination, arrived, LogPrefix, {
        travel       = travel,
        attempts     = TravelAttempts,
        readyTimeout = LoadTimeout,
        canContinue  = CanContinueFateTravel
    })

    if not success and CanContinueFateTravel() then
        Echo(string.format("Could not reach %s after repeated travel attempts..!!", destination), LogPrefix)
        LogInfo(string.format("%s Could not reach %s after repeated travel attempts..!!", LogPrefix, destination))
        RunFailed  = true
        StopScript = true
    end

    return success
end

function TeleportTo(aetheryteName, zoneId, position)
    local function arrived()
        return IsInZone(zoneId) and (not position or GetDistanceToPointFlat(position) <= AetheryteRange)
    end

    local function cast(name)
        if AcceptTeleportOfferLocation(name) then
            Wait(TravelPollSeconds)
            return WaitForTeleport(LoadTimeout)
        end

        local remaining = LastTeleportTimeStamp + TeleportCooldown - os.time()
        if remaining > 0 then
            Wait(remaining)
        end

        if not CanContinueFateTravel() or IsBetweenAreas() or not IsPlayerAvailable() then
            return false
        end

        return arrived() or Teleport(string.format("tp %s", name))
    end

    if not TravelForFate(aetheryteName, arrived, cast) then
        return false
    end

    LastTeleportTimeStamp = os.time()
    HasFlownUpYet         = false
    return true
end

function TravelToFateShard(name, zoneId, shard, target)
    local trader = State == CharacterState.exchangingVouchers
    local range  = (trader and DistanceBetweenFlat(shard, target) or DistanceBetweenPositions(shard, target)) + ShardArrivalTolerance
    return TravelForFate(name, function()
        return IsInZone(zoneId) and (trader and GetDistanceToPointFlat(target) or DistanceToPosition(target)) <= range
    end, Lifestream)
end

function ChangeInstance()
    if SuccessiveInstanceChanges >= NumberOfInstances then
        Wait(IdleDelay)
        SuccessiveInstanceChanges = 0
        State                     = CharacterState.ready
        return
    end

    Execute("/target aetheryte")
    Wait(ActionDelay)
    if Svc.Targets.Target == nil or GetTargetName() ~= "aetheryte" then
        LogDebug(string.format("%s Aetheryte not within targetable range..!!", LogPrefix))
        local closestAetheryte = GetClosestAetheryte(GetPlayerPosition(), 0)
        if closestAetheryte ~= nil then
            TeleportTo(closestAetheryte.aetheryteName, SelectedZone.zoneId, closestAetheryte.position)
        end

        return
    end

    if WaitingForFateRewards ~= nil then
        Wait(IdleDelay)
        return
    end

    if FateTargetDistance() > InstanceChangeRange then
        LogDebug(string.format("%s Moving within %d yalms of the aetheryte..!!", LogPrefix, InstanceChangeRange))
        if PathIsIdle() then
            if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                StartFatePath(false, true)
            else
                StartFatePath(false, false)
            end
        elseif FateTargetDistance() > AetheryteWaitRange and not IsMounted() then
            State = CharacterState.mounting
        end

        return
    end

    LogDebug(string.format("%s Within %d yalms of the aetheryte..!!", LogPrefix, InstanceChangeRange))
    if not PathIsIdle() then
        StopFatePath()
        return
    end

    if IsMounted() then
        State = CharacterState.changeInstanceDismount
        return
    end

    LogDebug(string.format("%s Transferring to next instance..!!", LogPrefix))
    local nextInstance = (GetZoneInstance() % NumberOfInstances) + 1
    local function transferred()
        return IsInZone(SelectedZone.zoneId) and GetZoneInstance() == nextInstance
    end

    if not TravelForFate(tostring(nextInstance), transferred, Lifestream) then
        return
    end

    State                     = CharacterState.ready
    SuccessiveInstanceChanges = SuccessiveInstanceChanges + 1
end

function WaitForContinuation()
    if os.time() - LastFateEndTime >= ContinuationTimeout then
        TurnOffCombatMods()
        State   = CharacterState.ready
        DidFate = CurrentFate.fateObject.Progress == 100 or CurrentFate.fateObject.State == FateState.Ended
        return
    end

    if InActiveFate() then
        local nearest = Fates.GetNearestFate()
        if IsFateActive(nearest) and nearest.InFate and nearest.Id ~= CurrentFate.fateId and nearest.Location and nearest.StartTimeEpoch and nearest.Duration then
            CurrentFate = BuildFateTable(nearest)
            State       = CharacterState.doFate
        end
    else
        Wait(TravelPollSeconds)
    end
end

function FlyBackToAetheryte()
    NextFate = SelectNextFate()
    if NextFate ~= nil then
        StopFatePath()
        State = CharacterState.ready
        return
    end

    local closestAetheryte = GetClosestAetheryte(GetPlayerPosition(), 0)
    if closestAetheryte == nil then
        DownTimeWaitAtNearestAetheryte = false
        State                          = CharacterState.ready
        Echo(string.format("No nearby aetheryte found. Disabling the return flight..!!"), LogPrefix)
        LogInfo(string.format("%s No nearby aetheryte found. Disabling the return flight..!!", LogPrefix))
        return
    end

    if IsAddonReady("_TextError") and GetNodeText("_TextError", 1) == "Your mount can fly no higher." then
        StopFatePath()
        TeleportTo(closestAetheryte.aetheryteName, SelectedZone.zoneId, closestAetheryte.position)
        return
    end

    Execute("/target aetheryte")

    if Svc.Targets.Target ~= nil and GetTargetName() == "aetheryte" and FateTargetDistance() <= AetheryteWaitRange then
        if not PathIsIdle() then
            StopFatePath()
        end

        if Svc.Condition[CharacterCondition.inFlight] then
            Execute("/ac dismount")
        elseif IsMounted() then
            State = CharacterState.ready
        else
            if MountToUse == "mount roulette" then
                Execute('/gaction "mount roulette"')
            else
                Execute(string.format('/mount "%s"', MountToUse))
            end
        end

        return
    end

    if PathIsIdle() then
        SetMapFlag(SelectedZone.zoneId, closestAetheryte.position)
        MoveToPosition(closestAetheryte.position, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
    end

    if not IsMounted() then
        MountForFate()
        return
    end
end

function MoveToRandomNearbySpot(minDist, maxDist)
    local playerPos = GetPlayerPosition()
    if not playerPos then
        return
    end

    local angle    = math.random() * HalfTurnsPerCircle * math.pi
    local distance = minDist + math.random() * (maxDist - minDist)
    local dx       = math.cos(angle) * distance
    local dz       = math.sin(angle) * distance
    local yOffset  = 0
    if not HasFlownUpYet then
        yOffset       = InitialClimbHeight + math.random() * IdleHeightVariation
        HasFlownUpYet = true
    else
        yOffset = (math.random() * IdleHeightSpan) - IdleHeightVariation
    end

    local targetPos = playerPos + Vector3(dx, yOffset, dz)
    if not IsMounted() then
        MountForFate()
        Wait(MenuDelay)
    end

    MoveToPosition(targetPos, true)
    LogDebug(string.format("%s Moving to a random location while waiting..!!", LogPrefix))
end

function SwitchFateJob(name)
    if not TurnOffCombatMods() and not TurnOffCombatMods() then
        return CombatChangeFailed()
    end

    if not SwitchJob(name, JobTimeout) then
        RunFailed  = true
        StopScript = true
        Echo(string.format("Could not switch to %s..!!", name), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s..!!", LogPrefix, name))
        return false
    end

    return true
end

function MountForFate()
    if MountToUse == "mount roulette" then
        Execute('/gaction "mount roulette"')
    else
        Execute(string.format('/mount "%s"', MountToUse))
    end

    Wait(TravelPollSeconds)
end

function MountState()
    if IsMounted() then
        Wait(TravelPollSeconds)
        State = CharacterState.moveToFate
    else
        MountForFate()
    end
end

function DismountForFate()
    if Svc.Condition[CharacterCondition.inFlight] then
        Execute("/ac dismount")

        local now = os.time()
        if now - LastStuckCheckTime > TravelPollSeconds then
            if Svc.Condition[CharacterCondition.inFlight] and LastStuckCheckPosition and DistanceToPosition(LastStuckCheckPosition) < LandingStuckDistance then
                LogDebug(string.format("%s Unable to dismount here. Moving to another spot..!!", LogPrefix))
                local position = GetPlayerPosition()
                if not position then
                    return
                end

                local random       = RandomAdjustCoordinates(position, LandingPositionOffset)
                local nearestFloor = QueryMeshPointOnFloor(random.X, random.Y, random.Z, true, LandingFloorSearchRange)
                if nearestFloor ~= nil then
                    MoveToPosition(nearestFloor, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
                    Wait(TravelPollSeconds)
                end
            end

            LastStuckCheckTime     = now
            LastStuckCheckPosition = GetPlayerPosition()
        end
    elseif IsMounted() then
        Execute("/ac dismount")
    end
end

function FindFateLanding(position, attempt)
    for direction = attempt, LandingDirections - 1 do
        local angle = direction * HalfTurnsPerCircle * math.pi / LandingDirections
        local x     = position.X + LandingPositionOffset * math.cos(angle)
        local z     = position.Z + LandingPositionOffset * math.sin(angle)
        local floor = QueryMeshPointOnFloor(x, position.Y + TargetFloorSearchRange, z, false, TargetFloorSearchRange)
        if floor and math.abs(floor.Y - position.Y) <= LandingStuckDistance and DistanceBetweenFlat(position, floor) >= InteractionRange then
            return floor, direction + 1
        end
    end
end

function SkipUnreachableFate()
    local id = CurrentFate.fateId
    SkippedFates[id] = true
    if WaitingForFateRewards and WaitingForFateRewards.fateId == id then
        WaitingForFateRewards = nil
    end

    local target = Entity.Target
    if target and not Svc.Condition[CharacterCondition.inCombat] and (target.FateId == id or (CurrentFate.npcName and HasTarget(CurrentFate.npcName, false))) then
        ClearTarget()
    end

    LogInfo(string.format("%s Could not reach FATE #%s. Skipping it for this run..!!", LogPrefix, id))
    LandingApproach        = nil
    CurrentFate            = nil
    NextFate               = nil
    MovingAnnouncementLock = false
    State                  = CharacterState.ready
end

function ApproachFateTarget(flying)
    local target   = Entity.Target
    local position = target and target.Position
    local player   = GetPlayerPosition()
    if not position or not player then
        return
    end

    if not IsMounted() then
        LandingApproach = nil
        StartFatePath(false, false)
        return
    end

    local now = os.time()
    local run = LandingApproach
    if not run or run.state ~= State or run.fate ~= CurrentFate.fateId then
        run = { state = State, fate = CurrentFate.fateId, anchor = player, since = now, attempt = 0 }
        LandingApproach = run
    end

    if run.landing then
        if not PathIsIdle() then
            return
        end

        local landing = run.landing
        run.landing   = nil
        run.since     = now
        if flying then
            if DistanceBetweenPositions(position, run.target) >= LandingStuckDistance then
                local adjusted, nextAttempt = FindFateLanding(position, run.attempt - 1)
                landing     = adjusted
                run.attempt = nextAttempt or LandingDirections
            end

            run.airborne = true
            MoveToPosition(landing, true)
            return
        end
    end

    if flying then
        run.airborne = true
    elseif run.airborne or DistanceBetweenPositions(player, run.anchor) >= LandingStuckDistance then
        -- Compare grounded positions against the same target, excluding the climb.
        if run.origin then
            local height = math.abs(run.origin.Y - position.Y)
            local closer = DistanceBetweenPositions(run.origin, position) - DistanceBetweenPositions(player, position)
            if closer >= LandingStuckDistance and (height <= DismountMargin or height - math.abs(player.Y - position.Y) >= LandingStuckDistance) then
                run.attempt = 0
                run.origin  = nil
            end
        end

        run.airborne = false
        run.anchor   = player
        run.since    = now
    elseif now - run.since >= ApproachStallSeconds then
        StopFatePath()
        if not PathIsIdle() then
            return
        end

        local floor, nextAttempt = FindFateLanding(position, run.attempt)
        if not floor then
            SkipUnreachableFate()
            return
        end

        LogDebug(string.format("%s Ground approach stalled. Trying another spot near the FATE target..!!", LogPrefix))
        run.origin  = run.origin or player
        run.attempt = nextAttempt
        run.since   = now
        if SelectedZone.flying and Player.CanFly then
            -- vnavmesh jumps only for an uphill flying waypoint.
            run.target  = position
            run.landing = floor
            MoveToPosition(Vector3(player.X, player.Y + StuckClimbHeight, player.Z), true)
        else
            MoveToPosition(floor, false)
        end

        return
    end

    if PathIsIdle() then
        if State == CharacterState.middleOfFateDismount then
            LogDebug(string.format("%s Approaching the target before dismounting..!!", LogPrefix))
        end

        StartFatePath(false, flying and SelectedZone.flying or false)
    end
end

function MiddleOfFateDismount()
    if not CurrentFate or not IsFateActive(CurrentFate.fateObject) then
        StopFatePath()
        State = CharacterState.ready
        return
    end

    local flying = Svc.Condition[CharacterCondition.inFlight]
    if not flying and not IsMounted() then
        LandingApproach = nil
        StopFatePath()
        State = CharacterState.doFate
        return
    end

    if Svc.Targets.Target == nil then
        AttemptToTargetClosestFateEnemy()

        if Svc.Targets.Target == nil and InActiveFate() and PathIsIdle() then
            DismountForFate()
        end

        return
    end

    if FateTargetDistance() > (MaxDistance + GetTargetHitboxRadius() + DismountMargin) then
        ApproachFateTarget(flying)
        return
    end

    LandingApproach = nil
    LogDebug(string.format("%s Dismounting near the FATE target..!!", LogPrefix))
    DismountForFate()
end

function NpcDismount()
    if IsMounted() then
        DismountForFate()
    else
        State = CharacterState.interactWithNpc
    end
end

function ChangeInstanceDismount()
    if IsMounted() then
        DismountForFate()
    else
        State = CharacterState.changingInstances
    end
end

function MoveToFate()
    SuccessiveInstanceChanges = 0

    if not Player.Available or (PathStarted and PathfindInProgress()) then
        return
    end

    if CurrentFate ~= nil and not IsFateActive(CurrentFate.fateObject) then
        LogDebug(string.format("%s The selected FATE ended. Looking for another..!!", LogPrefix))
        StopFatePath()
        MovingAnnouncementLock = false
        State                  = CharacterState.ready
        return
    end

    if CurrentFate and CurrentFate.fateObject.InFate and Svc.Condition[CharacterCondition.inCombat] then
        StopFatePath()
        State = CharacterState.doFate
        return
    end

    NextFate = SelectNextFate()
    if NextFate == nil then
        StopFatePath()
        MovingAnnouncementLock = false
        State                  = CharacterState.ready
        return
    elseif CurrentFate == nil or NextFate.fateId ~= CurrentFate.fateId then
        StopFatePath()
        CurrentFate = NextFate
        SetMapFlag(SelectedZone.zoneId, CurrentFate.position)
        return
    end

    if DistanceToPosition(CurrentFate.position) < FateTargetingRange then
        if Entity.Target and (Entity.Target.FateId == CurrentFate.fateId or (CurrentFate.npcName and HasTarget(CurrentFate.npcName, false))) then
            LogDebug(string.format("%s Found FATE target, immediate rerouting..!!", LogPrefix))
            Wait(TargetDelay)
            local target   = Entity.Target
            local position = target and target.Position
            local player   = GetPlayerPosition()
            if position and player and SelectedZone.flying and Svc.Condition[CharacterCondition.inFlight]
                and player.Y - position.Y > DismountMargin and DistanceBetweenFlat(player, position) < LandingPositionOffset then
                MoveToPosition(FindFateLanding(position, 0) or position, true)
            else
                MoveToTargetHitbox()
            end

            if CurrentFate.isOtherNpcFate or CurrentFate.isCollectionsFate then
                State = CharacterState.interactWithNpc
            else
                State = CharacterState.middleOfFateDismount
            end

            return
        else
            if (CurrentFate.isOtherNpcFate or CurrentFate.isCollectionsFate) and not InActiveFate() then
                Target(CurrentFate.npcName, nil, nil, false)
            else
                AttemptToTargetClosestFateEnemy()
            end

            Wait(ActionDelay)

            local npcPending = (CurrentFate.isOtherNpcFate or CurrentFate.isCollectionsFate) and not InActiveFate()
            if Entity.Target or not PathIsIdle() or (npcPending and DistanceToPosition(CurrentFate.position) <= FateArrivalRange) then
                return
            end
        end
    end

    if not PathIsIdle() and IsMounted() then
        local now = os.time()
        if now - LastStuckCheckTime > StuckCheckSeconds then
            if LastStuckCheckPosition and DistanceToPosition(LastStuckCheckPosition) < TravelStuckDistance then
                StopFatePath()
                Wait(TravelPollSeconds)
                LogDebug(string.format("%s Moving up to clear an obstacle..!!", LogPrefix))
                local position = GetPlayerPosition()
                if position then
                    MoveToPosition(position + Vector3(0, StuckClimbHeight, 0), Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
                end
            end

            LastStuckCheckTime     = now
            LastStuckCheckPosition = GetPlayerPosition()
        end

        return
    end

    if not MovingAnnouncementLock then
        MovingAnnouncementLock = true
        if EchoLevel == "all" then
            Echo(string.format("Moving to FATE #%s %s..!!", CurrentFate.fateId, CurrentFate.fateName), LogPrefix)
        end

        LogInfo(string.format("%s Moving to FATE #%s %s..!!", LogPrefix, CurrentFate.fateId, CurrentFate.fateName))
    end

    if TeleportToClosestAetheryteToFate(CurrentFate) then
        LogDebug(string.format("%s Executed teleport to closer aetheryte..!!", LogPrefix))
        return
    end

    if not CanContinueFateTravel() then
        return
    end

    local nearestFloor = CurrentFate.position
    if not (CurrentFate.isCollectionsFate or CurrentFate.isOtherNpcFate) then
        nearestFloor = RandomAdjustCoordinates(CurrentFate.position, FatePositionOffset)
    end

    if DistanceToPosition(nearestFloor) > FateArrivalRange then
        if not IsMounted() then
            State = CharacterState.mounting
            return
        elseif PathIsIdle() then
            if Player.CanFly and SelectedZone.flying then
                StartFatePath(true, true)
            else
                StartFatePath(true, false)
            end
        end
    else
        State = CharacterState.middleOfFateDismount
    end
end

function InteractWithFateNpc()
    if not CurrentFate or not IsFateActive(CurrentFate.fateObject) or not CurrentFate.npcName then
        StopFatePath()
        State = CharacterState.ready
        return
    end

    if CurrentFate.fateObject.InFate or CurrentFate.fateObject.StartTimeEpoch > 0 then
        StopFatePath()
        State = CharacterState.doFate
        Wait(TravelPollSeconds)
        return
    end

    local name = CurrentFate.npcName
    if not HasTarget(name, false) then
        Target(name, nil, nil, false)
        return
    end

    if FateTargetDistance() > InteractionRange then
        ApproachFateTarget(Svc.Condition[CharacterCondition.inFlight])
        return
    end

    LandingApproach = nil
    StopFatePath()
    if IsMounted() then
        State = CharacterState.npcDismount
        return
    end

    if IsAddonReady("SelectYesno") then
        AcceptFatePrompt()
        return
    end

    local target = Entity.Target
    if target and not Svc.Condition[OccupiedDuringInteraction] then
        InteractTarget(name, target.EntityId, InteractionRange)
    end
end

function CollectionsFateTurnIn()
    if not CurrentFate then
        State = CharacterState.ready
        return
    end

    local fate = CurrentFate.fateObject
    if not IsFateActive(fate) or fate.Progress == 100 then
        State = CharacterState.doFate
        return
    end

    if not TurnOffCombatMods() then
        return
    end

    if not HasTarget(CurrentFate.npcName, false) then
        if not Target(CurrentFate.npcName, nil, nil, false) then
            MoveToPosition(CurrentFate.position, false)
        end

        return
    end

    if FateTargetDistance() > InteractionRange then
        StartFatePath(false, false)
        return
    end

    StopFatePath()

    if IsAddonReady("SelectYesno") then
        AcceptFatePrompt()
        return
    end

    local item = fate.EventItem
    if not item or item <= 0 then
        return
    end

    local count = GetItemCount(item)
    if count < CollectionTurnInCount then
        State = CharacterState.doFate
        return
    end

    local target = Entity.Target
    if target and target.EntityId and InteractTarget(CurrentFate.npcName, target.EntityId, InteractionRange) then
        Wait(RetryDelay)

        if GetItemCount(item) < count or fate.Progress == 100 then
            if HasTarget(CurrentFate.npcName, false, target.EntityId) then
                ClearTarget()
            end

            State = CharacterState.doFate
        end
    end
end

------------------
--    Combat    --
------------------

function SummonChocobo()
    if IsMounted() then
        DismountForFate()
        return
    end

    if ShouldSummonChocobo and GetBuddyTimeRemaining() <= ResummonChocoboTimeLeft then
        if GetItemCount(GysahlGreensId) > 0 then
            Execute("/item Gysahl Greens")
            Wait(RetryDelay)
            Execute('/cac "' .. ChocoboStance .. ' stance"')

            if GetBuddyTimeRemaining() > ResummonChocoboTimeLeft then
                ChocoboFailures = 0
            else
                ChocoboFailures = ChocoboFailures + 1
            end

            if ChocoboFailures >= ChocoboAttempts then
                ChocoboFailures = 0
                ChocoboRetryAt  = os.time() + ChocoboRetrySeconds
                LogInfo(string.format("%s Could not summon the chocobo. Trying again in %d seconds..!!", LogPrefix, ChocoboRetrySeconds))
            end
        elseif ShouldAutoBuyGysahlGreens then
            State = CharacterState.autoBuyGysahlGreens
            return
        end
    end

    State = CharacterState.ready
end

function AutoBuyGysahlGreens()
    if GetItemCount(GysahlGreensId) > 0 then
        CloseFateShop()
        State = CharacterState.ready
        return
    end

    if not IsInZone(LimsaZoneId) and not TeleportTo(LimsaAetheryte, LimsaZoneId) then
        return
    end

    VisitFateShop("Bango Zango", GreensPosition, "Shop", "Gysahl Greens", GreensShopIndex, SupplyPurchaseQuantity)
end

function GetTargetHitboxRadius()
    if Svc.Targets.Target ~= nil then
        return Svc.Targets.Target.HitboxRadius or 0
    else
        return 0
    end
end

function GetPlayerHitboxRadius()
    if Player and Player.Entity ~= nil then
        return Player.Entity.HitboxRadius or 0
    else
        return 0
    end
end

function ApplyFatePreset(preset)
    if RotationPlugin ~= "BMR" and RotationPlugin ~= "VBM" then
        return
    end

    if not preset or preset == "" then
        if not ClearFatePreset() then
            CombatChangeFailed()
        end

        return
    end

    local current = ReadFatePreset()
    if current == nil or (current ~= "" and current ~= ActivePreset) then
        CombatChangeFailed()
        return
    end

    if current == preset then
        return
    end

    PendingPreset = preset

    if not SetFatePreset(preset) or not WaitUntil(function() return ReadFatePreset() == preset end, PluginTimeout, PollSeconds) then
        Echo(string.format("Could not select preset %s..!!", preset), LogPrefix)
        LogInfo(string.format("%s Could not select preset %s..!!", LogPrefix, preset))
        StopScript = true
        RunFailed  = true
        return
    end

    ActivePreset  = preset
    PendingPreset = nil
end

function UpdateFatePreset(progress)
    if not AoesOn and SettingText(RotationSingleTargetPreset) ~= "" then
        ApplyFatePreset(RotationSingleTargetPreset)
    elseif RotationHoldBuffPreset ~= "" and progress and progress >= PercentageToHoldBuff and progress < 100 then
        ApplyFatePreset(RotationHoldBuffPreset)
    else
        ApplyFatePreset(RotationAoePreset)
    end
end

function TurnOnAoes()
    if not AoesOn then
        if RotationPlugin == "RSR" then
            if not RotationSolverChangeMode("off") then
                return CombatChangeFailed()
            end

            Wait(ActionDelay)
            if not RotationSolverChangeMode("auto LowHP") then
                return CombatChangeFailed()
            end

            LogDebug(string.format("%s Resuming automatic rotation..!!", LogPrefix))

            if PreviousAoE and not RotationSolverSetAoE("Full") then
                return CombatChangeFailed()
            end
        end

        AoesOn = true
    end
end

function TurnOffAoes()
    if AoesOn then
        if RotationPlugin == "RSR" then
            if PreviousAoE and not RotationSolverSetAoE("Cleave") then
                return CombatChangeFailed()
            end

            if not RotationSolverChangeMode("manual") then
                return CombatChangeFailed()
            end

            LogDebug(string.format("%s Switching to manual rotation for the Forlorn..!!", LogPrefix))
        end

        AoesOn = false
    end
end

function SetMaxDistance()
    if Player.Job and (Player.Job.IsMeleeDPS or Player.Job.IsTank) then
        MaxDistance = MeleeDist
        MoveToMob   = true
        LogDebug(string.format("%s Setting max distance to %s (melee/tank)..!!", LogPrefix, tostring(MeleeDist)))
    else
        MoveToMob   = false
        MaxDistance = RangedDist
        LogDebug(string.format("%s Setting max distance to %s (ranged/caster)..!!", LogPrefix, tostring(RangedDist)))
    end
end

function CombatChangeFailed()
    Echo(string.format("Could not confirm combat plugin settings..!!"), LogPrefix)
    LogInfo(string.format("%s Could not confirm combat plugin settings..!!", LogPrefix))
    StopScript = true
    RunFailed  = true
    return false
end

function TurnOnCombatMods(rotationMode)
    if not CombatModsOn and not TurnOffCombatMods() then
        return CombatChangeFailed()
    end

    if not CombatModsOn then
        if not CanStartCombat() then
            StopScript = true
            RunFailed  = true
            return false
        end

        if RotationPlugin == "RSR" and not PreviousAoE then
            PreviousAoE = RotationSolverGetAoE()
            if not PreviousAoE then
                LogDebug(string.format("%s Could not read the current RotationSolver AoE mode. Leaving it unchanged..!!", LogPrefix))
            end
        end

        CombatModsOn = true
        AoesOn       = false

        local applyPreset = false
        if RotationPlugin == "RSR" then
            RotationOwned = true
            if rotationMode == "manual" then
                if not RotationSolverChangeMode("manual") then
                    return CombatChangeFailed()
                end

                LogDebug(string.format("%s Starting manual rotation..!!", LogPrefix))
            else
                if not RotationSolverChangeMode("auto LowHP") then
                    return CombatChangeFailed()
                end

                AoesOn = true
                if PreviousAoE and not RotationSolverSetAoE("Full") then
                    return CombatChangeFailed()
                end

                LogDebug(string.format("%s Starting automatic rotation..!!", LogPrefix))
            end
        elseif RotationPlugin == "BMR" or RotationPlugin == "VBM" then
            AoesOn      = true
            applyPreset = State ~= CharacterState.doFate
        elseif RotationPlugin == "Wrath" then
            RotationOwned = true
            if not WrathComboSetRotation(WrathState, true, nil, ScriptName) then
                return CombatChangeFailed()
            end
        end

        if not AiDodgingOn and DodgingPlugin ~= "None" then
            if (DodgingPlugin == "BMR" and BossModRebornIsAIEnabled() ~= false) or (DodgingPlugin == "VBM" and BossModIsAIEnabled() ~= false) then
                return CombatChangeFailed()
            end

            SetMaxDistance()
            FollowOutside = MoveToMob
            AiDodgingOn   = true
            if DodgingPlugin == "BMR" then
                if not BossModRebornEnableAI(true) then
                    return CombatChangeFailed()
                end

                PreviousDistance, DistanceRole = BossModRebornGetDistance()
                if not PreviousDistance or not BossModRebornSetDistance(MaxDistance, DistanceRole) then
                    return CombatChangeFailed()
                end
            elseif DodgingPlugin == "VBM" and not BossModEnableAI(true) then
                Echo(string.format("Could not confirm BossMod AI started..!!"), LogPrefix)
                LogInfo(string.format("%s Could not confirm BossMod AI started..!!", LogPrefix))
                StopScript = true
                RunFailed  = true
                return false
            end

            if not BossModFollowSettings(FollowSettings, DodgingPlugin, true, FollowOutside, RotationPlugin ~= "VBM") then
                return CombatChangeFailed()
            end
        end

        -- Selecting a BossModReborn preset also starts its AI, so it has to come last.
        if applyPreset then
            ApplyFatePreset(RotationAoePreset)
            if RunFailed then
                return false
            end
        end
    end

    return true
end

function TurnOffCombatMods()
    if RotationOwned then
        if RotationPlugin == "RSR" then
            RotationOwned = not RotationSolverChangeMode("off")
        elseif RotationPlugin == "Wrath" then
            RotationOwned = not WrathComboSetRotation(WrathState, false)
        end
    end

    local cleared = ClearFatePreset()
    if AiDodgingOn then
        if DodgingPlugin == "BMR" then
            AiDodgingOn = not BossModRebornEnableAI(false)
        elseif DodgingPlugin == "VBM" then
            AiDodgingOn = not BossModEnableAI(false)
        end
    end

    if PreviousDistance and BossModRebornSetDistance(PreviousDistance, DistanceRole) then
        PreviousDistance = nil
        DistanceRole     = nil
    end

    if next(FollowSettings) then
        BossModFollowSettings(FollowSettings, DodgingPlugin, false, FollowOutside, RotationPlugin ~= "VBM")
    end

    CombatModsOn = false
    AoesOn       = false
    return not RotationOwned and not AiDodgingOn and not PreviousDistance and not next(FollowSettings) and cleared
end

function HandleUnexpectedCombat()
    if IsMounted() or Svc.Condition[CharacterCondition.inFlight] then
        LogDebug(string.format("%s Dismounting during unexpected combat..!!", LogPrefix))
        DismountForFate()
        return
    end

    if not TurnOnCombatMods("manual") then
        return
    end

    local nearestFate = Fates.GetNearestFate()
    local candidate
    if IsFateActive(nearestFate) and nearestFate.InFate and nearestFate.Progress and nearestFate.Progress < 100 and nearestFate.Location and nearestFate.StartTimeEpoch and nearestFate.Duration then
        candidate = BuildFateTable(nearestFate)
    end

    if candidate and not candidate.isBlacklistedFate and (candidate.isBonusFate or not BonusFatesOnly) then
        CurrentFate = candidate
        State       = CharacterState.doFate
        return
    elseif not Svc.Condition[CharacterCondition.inCombat] then
        StopFatePath()
        ClearTarget()
        TurnOffCombatMods()
        State            = CharacterState.ready
        local randomWait = math.random(MinWait, MaxWait)
        Wait(randomWait)
        return
    end

    if Svc.Targets.Target == nil then
        Execute("/battletarget")
    end

    if Svc.Targets.Target ~= nil then
        if GetDistanceToTargetFlat() > (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius()) then
            if PathIsIdle() then
                if Player.CanFly and SelectedZone.flying then
                    StartFatePath(false, true)
                else
                    MoveToTargetHitbox()
                end
            end
        else
            if not PathIsIdle() then
                StopFatePath()
            elseif not Svc.Condition[CharacterCondition.inCombat] then
                if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                    StartFatePath(false, true)
                else
                    MoveToTargetHitbox()
                end

                Wait(RetryDelay)
            end
        end
    end

    Wait(TravelPollSeconds)
end

function DoFate()
    if not CurrentFate or not CurrentFate.fateObject then
        State = CharacterState.ready
        return
    end

    if WaitingForFateRewards == nil or WaitingForFateRewards.fateId ~= CurrentFate.fateId then
        WaitingForFateRewards = CurrentFate
    end

    if IsFateActive(CurrentFate.fateObject) and CurrentFate.fateObject.Progress ~= 100 and InActiveFate() and CurrentFate.fateObject.MaxLevel and CurrentFate.fateObject.MaxLevel < Player.Job.Level and not Player.IsLevelSynced then
        Execute("/lsync")
        Wait(ActionDelay)
    elseif IsFateActive(CurrentFate.fateObject) and not InActiveFate() and CurrentFate.fateObject.Progress ~= nil and CurrentFate.fateObject.Progress < 100 and (DistanceToPosition(CurrentFate.position) < CurrentFate.fateObject.Radius + FateReentryMargin) and not IsMounted() and PathIsIdle() then
        StopFatePath()
        Wait(TravelPollSeconds)
        LogDebug(string.format("%s Returning to the FATE area..!!", LogPrefix))
        MoveToPosition(CurrentFate.position, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
        return
    elseif not IsFateActive(CurrentFate.fateObject) or CurrentFate.fateObject.Progress == 100 then
        StopFatePath()
        ClearTarget()
        if CurrentFate.hasContinuation and CurrentFate.fateObject.State ~= FateState.Failed then
            LastFateEndTime = os.time()
            State           = CharacterState.waitForContinuation
            return
        else
            DidFate = CurrentFate.fateObject.Progress == 100 or CurrentFate.fateObject.State == FateState.Ended
            LogDebug(string.format("%s No continuation for %s..!!", LogPrefix, CurrentFate.fateName))
            local randomWait = math.random(MinWait, MaxWait)
            Wait(randomWait)
            TurnOffCombatMods()
            ForlornMarked          = false
            MovingAnnouncementLock = false
            State                  = CharacterState.ready
        end

        return
    elseif IsMounted() then
        State = CharacterState.middleOfFateDismount
        return
    elseif CurrentFate.isCollectionsFate then
        Wait(TravelPollSeconds)
        if CurrentFate.fateObject.EventItem and CurrentFate.fateObject.EventItem > 0 and GetItemCount(CurrentFate.fateObject.EventItem) >= CollectionTurnInCount then
            StopFatePath()
            State = CharacterState.collectionsFateTurnIn
            return
        end
    end

    if CurrentFate.npcName ~= nil and GetTargetName() == CurrentFate.npcName then
        LogDebug(string.format("%s Attempting to clear target..!!", LogPrefix))
        ClearTarget()
        Wait(TravelPollSeconds)
    end

    if not TurnOnCombatMods("auto") then
        return
    end

    if not IgnoreForlorns then
        Execute("/target Forlorn Maiden")
        if not IgnoreBigForlornOnly then
            Execute("/target The Forlorn")
        end
    end

    if (GetTargetName() == "Forlorn Maiden" or GetTargetName() == "The Forlorn") then
        if IgnoreForlorns or (IgnoreBigForlornOnly and GetTargetName() == "The Forlorn") then
            ClearTarget()
        elseif Svc.Targets.Target and not Svc.Targets.Target.IsDead then
            if not ForlornMarked then
                Execute("/enemysign attack1")
                if EchoLevel == "all" then
                    Echo(string.format("Found Forlorn! %s..!!", AlertSound), LogPrefix)
                end

                LogInfo(string.format("%s Found Forlorn! %s..!!", LogPrefix, AlertSound))

                ForlornMarked = true
            end

            TurnOffAoes()
        else
            ClearTarget()
            TurnOnAoes()
        end
    else
        TurnOnAoes()
    end

    if StopScript then
        return
    end

    UpdateFatePreset(CurrentFate.fateObject.Progress)
    if StopScript then
        return
    end

    if Entity.Target == nil then
        Execute("/battletarget")
    end

    if Entity.Target ~= nil and Entity.Target.FateId ~= CurrentFate.fateId and not Entity.Target.IsInCombat then
        ClearTarget()
    end

    if Svc.Condition[CharacterCondition.casting] then
        return
    end

    if not Svc.Condition[CharacterCondition.inCombat] then
        if Svc.Targets.Target ~= nil then
            if GetDistanceToTargetFlat() <= (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius()) then
                if not PathIsIdle() then
                    StopFatePath()
                    Wait(ApproachDelay)
                elseif (GetDistanceToTargetFlat() > (1 + GetTargetHitboxRadius() + GetPlayerHitboxRadius())) and not Svc.Condition[CharacterCondition.casting] then
                    StartFatePath(false, false)
                    Wait(TravelPollSeconds)
                end
            elseif PathIsIdle() then
                Wait(CastDelay)
                if (Svc.Targets.Target ~= nil and not Svc.Condition[CharacterCondition.inCombat]) and not Svc.Condition[CharacterCondition.casting] then
                    MoveToTargetHitbox()
                end
            end

            return
        else
            AttemptToTargetClosestFateEnemy()
            Wait(TravelPollSeconds)
            if (Svc.Targets.Target == nil) and not Svc.Condition[CharacterCondition.casting] then
                MoveToPosition(CurrentFate.position, false)
            end
        end
    else
        if Svc.Targets.Target ~= nil and (GetDistanceToTargetFlat() <= (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius())) then
            if not PathIsIdle() then
                StopFatePath()
            end
        elseif not CurrentFate.isBossFate then
            if PathIsIdle() then
                Wait(MovementDelay)
                if Svc.Targets.Target ~= nil and not Svc.Condition[CharacterCondition.casting] then
                    if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                        StartFatePath(false, true)
                    else
                        MoveToTargetHitbox()
                    end
                end
            end
        end
    end
end

-----------------------
--    Transitions    --
-----------------------

function Ready()
    if SelectedZone == nil or SelectedZone.zoneId == nil then
        RunFailed  = true
        StopScript = true
        Echo(string.format("Could not determine the farming zone..!!"), LogPrefix)
        LogInfo(string.format("%s Could not determine the farming zone..!!", LogPrefix))
        return
    end

    if StopScript then
        return
    end

    if not TurnOffCombatMods() and not TurnOffCombatMods() then
        CombatChangeFailed()
        return
    end

    FoodCheck()
    PotionCheck()

    local shouldWaitForBonusBuff = WaitIfBonusBuff and (HasStatusId(FateBonusStatusId) or HasStatusId(AlternateFateBonusStatusId))
    local needsRepair            = NeedsRepair(RemainingDurabilityToRepair)
    local spiritbonded           = CanExtractMateria()
    local announceGems           = BicolorGemCount ~= LastGemCount and (LastGemCount ~= nil or not CompanionScriptMode or BicolorGemCount >= GemstoneCap)
    LastGemCount                 = BicolorGemCount
    if announceGems then
        if BicolorGemCount >= GemThreshold then
            if EchoLevel == "all" or EchoLevel == "gems" then
                Echo(string.format("You're almost capped with %s/%d gems! %s..!!", tostring(BicolorGemCount), GemstoneCap, AlertSound), LogPrefix)
            end

            LogInfo(string.format("%s You're almost capped with %s/%d gems! %s..!!", LogPrefix, tostring(BicolorGemCount), GemstoneCap, AlertSound))
        else
            if EchoLevel == "all" or EchoLevel == "gems" then
                Echo(string.format("Gems: %s/%d..!!", tostring(BicolorGemCount), GemstoneCap), LogPrefix)
            end

            LogInfo(string.format("%s Gems: %s/%d..!!", LogPrefix, tostring(BicolorGemCount), GemstoneCap))
        end
    end

    if ExchangeActive or (BicolorGemCount >= GemThreshold and ShouldExchangeBicolorGemstones and not shouldWaitForBonusBuff and not Player.IsLevelSynced) then
        State = CharacterState.exchangingVouchers
        return
    end

    if RemainingDurabilityToRepair > 0 and needsRepair and (not shouldWaitForBonusBuff or (SelfRepair and GetItemCount(DarkMatterId) > 0)) then
        State = CharacterState.repair
        return
    end

    if ShouldExtractMateria and spiritbonded > 0 and GetInventoryFreeSlotCount() > 1 then
        State = CharacterState.extractMateria
        return
    end

    if WaitingForFateRewards == nil and Retainers and ARRetainersWaitingToBeProcessed() and GetInventoryFreeSlotCount() > 1 and not shouldWaitForBonusBuff then
        State = CharacterState.processRetainers
        return
    end

    if ShouldGrandCompanyTurnIn and GetInventoryFreeSlotCount() < InventorySlotsLeft and not shouldWaitForBonusBuff then
        State = CharacterState.gcTurnIn
        return
    end

    if not IsInZone(SelectedZone.zoneId) then
        if not SelectedZone.aetheryteList or not SelectedZone.aetheryteList[1] then
            RunFailed  = true
            StopScript = true
            Echo(string.format("No usable aetheryte was found in the farming zone..!!"), LogPrefix)
            LogInfo(string.format("%s No usable aetheryte was found in the farming zone..!!", LogPrefix))
            return
        end

        TeleportTo(SelectedZone.aetheryteList[1].aetheryteName, SelectedZone.zoneId)
        return
    end

    if ShouldSummonChocobo and os.time() >= ChocoboRetryAt and GetBuddyTimeRemaining() <= ResummonChocoboTimeLeft and (GetItemCount(GysahlGreensId) > 0 or (not shouldWaitForBonusBuff and ShouldAutoBuyGysahlGreens)) then
        State = CharacterState.summonChocobo
        return
    end

    NextFate = SelectNextFate()
    if CurrentFate ~= nil and not IsFateActive(CurrentFate.fateObject) then
        CurrentFate = nil
    end

    if NextFate == nil then
        if EnableChangeInstance and GetZoneInstance() > 0 and not shouldWaitForBonusBuff then
            if WaitingForFateRewards == nil then
                State = CharacterState.changingInstances
            end

            return
        end

        if CompanionScriptMode and not shouldWaitForBonusBuff then
            if WaitingForFateRewards == nil then
                StopScript = true
            else
                LogDebug(string.format("%s Waiting for FATE rewards..!!", LogPrefix))
            end

            return
        end

        if DownTimeWaitAtNearestAetheryte and (Svc.Targets.Target == nil or GetTargetName() ~= "aetheryte" or FateTargetDistance() > AetheryteWaitRange) then
            State = CharacterState.flyBackToAetheryte
            return
        end

        if MoveToRandomSpot then
            MoveToRandomNearbySpot(MinIdleDistance, MaxIdleDistance)
            Wait(IdleDelay)
        end

        return
    end

    if CompanionScriptMode and DidFate and not shouldWaitForBonusBuff then
        if WaitingForFateRewards == nil then
            StopScript = true
        else
            LogDebug(string.format("%s Waiting for FATE rewards..!!", LogPrefix))
        end

        return
    end

    if not Player.Available then
        return
    end

    CurrentFate   = NextFate
    HasFlownUpYet = false
    SetMapFlag(SelectedZone.zoneId, CurrentFate.position)
    State = CharacterState.moveToFate
end

function HandleDeath()
    CurrentFate = nil

    if CombatModsOn then
        TurnOffCombatMods()
    end

    if not PathIsIdle() then
        StopFatePath()
    end

    if IsDead() then
        if ReturnOnDeath then
            if not DeathAnnouncementLock then
                DeathAnnouncementLock = true
                if EchoLevel == "all" then
                    Echo(string.format("You have died. Returning to home aetheryte..!!"), LogPrefix)
                end

                LogInfo(string.format("%s You have died. Returning to home aetheryte..!!", LogPrefix))
            end

            if IsAddonReady("SelectYesno") and (GetNodeText("SelectYesno", 1, ConfirmationTextNode) or ""):find("Return to", 1, true) then
                Execute("/callback SelectYesno true 0")
                Wait(TargetDelay)
            elseif not DeathPromptLogged and IsAddonReady("SelectYesno") then
                DeathPromptLogged = true
                LogInfo(string.format("%s Unrecognized return prompt %s..!!", LogPrefix, GetNodeText("SelectYesno", 1, ConfirmationTextNode)))
            end
        else
            if not DeathAnnouncementLock then
                DeathAnnouncementLock = true
                if EchoLevel == "all" then
                    Echo(string.format("Waiting for revival..!!"), LogPrefix)
                end

                LogInfo(string.format("%s Waiting for revival..!!", LogPrefix))
            end

            Wait(TravelPollSeconds)
        end
    else
        State                 = CharacterState.ready
        DeathAnnouncementLock = false
        DeathPromptLogged     = false
        HasFlownUpYet         = false
    end
end

function StartFateShop(name, position, addon)
    if IsAddonReady(addon) or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno") then
        return
    end

    if DistanceToPosition(position) > InteractionRange then
        MoveToPosition(position, false)
        return
    end

    StopFatePath()

    if PathStopPending then
        return
    end

    if addon == "ShopExchangeCurrency" and IsMounted() then
        DismountForFate()
        return
    end

    if not HasTarget(name, false) and not Target(name, nil, nil, false) then
        return
    end

    local target = Entity.Target
    if not target or not target.EntityId or not HasTarget(name, false, target.EntityId) or IsAddonReady(addon) or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno") or Svc.Condition[OccupiedDuringInteraction] then
        return
    end

    ShopSession = { name = name, id = target.EntityId, addon = addon, position = target.Position, retryAt = os.time() + RetryDelay }

    if (addon == "ShopExchangeCurrency" and TraderInCombat()) or not InteractTarget(name, target.EntityId, ShopReach) then
        ShopSession = nil
    end
end

function VisitFateShop(name, position, addon, item, index, quantity)
    if not ShopSession then
        StartFateShop(name, position, addon)
        return
    end

    local session = ShopSession
    if session.name ~= name or session.addon ~= addon or not HasTarget(name, false, session.id) then
        return
    end

    if IsAddonReady("SelectYesno") then
        local text = GetNodeText("SelectYesno", 1, ConfirmationTextNode) or ""
        if session.requested and not session.confirmed and text:lower():find(item:lower(), 1, true) then
            session.confirmed = true
            Execute("/callback SelectYesno true 0")
        elseif not session.confirmed and text ~= "" and session.unknownPrompt ~= text then
            session.unknownPrompt = text
            LogInfo(string.format("%s Unrecognized shop prompt %s..!!", LogPrefix, text))
        end

        return
    end

    if not session.menu and name == "Bango Zango" and IsAddonReady("SelectIconString") then
        session.menu = true
        Execute("/callback SelectIconString true 0")
        return
    end

    if not session.requested and IsAddonReady(addon) then
        session.requested = true
        if addon == "Repair" then
            Execute("/callback Repair true 0")
        elseif addon == "Shop" then
            Execute(string.format("/callback Shop true 0 %d %d", index, quantity))
        end
    elseif not session.requested and not session.menu and session.position and os.time() >= session.retryAt and not IsAddonReady("SelectIconString") and not Svc.Condition[OccupiedDuringInteraction] and IsPlayerAvailable() then
        session.retryAt = os.time() + RetryDelay
        InteractTarget(name, session.id, ShopReach, session.position)
    end
end

function BicolorShopItem(shop, name)
    for _, item in ipairs(shop.shopItems) do
        if item.itemName == name then
            return item
        end
    end
end

function FindBicolorExchange(itemName, available, excludeItem)
    for _, shop in ipairs(BicolorExchangeData) do
        local item = BicolorShopItem(shop, itemName)
        if item and (not available or not ClosedTraders[shop.shopKeepName]) and (not excludeItem or not BicolorShopItem(shop, excludeItem)) then
            return {
                shopKeepName  = shop.shopKeepName,
                zoneId        = shop.zoneId,
                aetheryteName = shop.aetheryteName,
                miniAethernet = shop.miniAethernet,
                position      = shop.position,
                item          = item
            }
        end
    end
end

function PrepareBicolorExchange()
    if not FindBicolorExchange(ItemToPurchase) then
        Echo(string.format("Unknown Bicolor Gemstone exchange item -> %s..!!", ItemToPurchase), LogPrefix)
        LogInfo(string.format("%s Unknown Bicolor Gemstone exchange item -> %s..!!", LogPrefix, ItemToPurchase))
        return false
    end

    if FallbackMaterial ~= "" and FallbackMaterial ~= "None" then
        local fallback = FindBicolorExchange(FallbackMaterial, false, ItemToPurchase)
        if not fallback or fallback.item.price > MaxMaterialPrice then
            Echo(string.format("Choose a fallback material with another seller or select None..!!"), LogPrefix)
            LogInfo(string.format("%s Choose a fallback material with another seller or select None..!!", LogPrefix))
            return false
        end
    end

    SelectedBicolorExchangeData = FindBicolorExchange(ItemToPurchase, true) or FindBicolorExchange(FallbackMaterial, true)
    if not SelectedBicolorExchangeData then
        Echo(string.format("No gemstone trader remains available for this run..!!"), LogPrefix)
        LogInfo(string.format("%s No gemstone trader remains available for this run..!!", LogPrefix))
        return false
    end

    return true
end

function StopBicolorExchange(reason)
    TraderFailed = true
    RunFailed    = true
    StopScript   = true
    Echo(string.format("%s..!!", reason), LogPrefix)
    LogInfo(string.format("%s %s..!!", LogPrefix, reason))
end

function SkipBicolorTrader(name)
    CloseFateShop()
    ClosedTraders[name] = true
    local shop = FindBicolorExchange(ItemToPurchase, true) or FindBicolorExchange(FallbackMaterial, true)
    if not shop then
        StopBicolorExchange(string.format("%s did not open a shop after %d attempts. Check Shared FATE access or select a different trader", name, TraderAttempts))
        return
    end

    SelectedBicolorExchangeData = shop
    StepName                    = nil
    Echo(string.format("%s did not open a shop. Trying %s from %s..!!", name, shop.item.itemName, shop.shopKeepName), LogPrefix)
    LogInfo(string.format("%s %s did not open a shop. Trying %s from %s..!!", LogPrefix, name, shop.item.itemName, shop.shopKeepName))
end

function TraderInCombat()
    return IsDead() or IsInCombat() or Svc.Condition[CharacterCondition.inCombat]
end

function InterruptTrader()
    if TraderInCombat() then
        State = CharacterState.unexpectedCombat
    end

    if not ShopSession then
        return
    end

    CloseFateShop()
    StepName            = nil
    TraderInterruptions = TraderInterruptions + 1
    if TraderInterruptions >= TraderInterruptLimit then
        StopBicolorExchange("Too many interruptions while visiting gemstone traders")
    end
end

function HasExchangeSpace(itemId, quantity)
    if (GetInventoryFreeSlotCount() or 0) > 0 then
        return true
    end

    local stack = Inventory and Inventory.GetInventoryItem and Inventory.GetInventoryItem(itemId)
    if not stack or stack.ItemId ~= itemId or stack.IsHighQuality ~= false or stack.IsCollectable ~= false or not stack.Count then
        return false
    end

    local limit = tonumber(GetAttribute("Item", itemId, "StackSize"))
    return limit and stack.Count + quantity <= limit
end

function TraderMenuIndex()
    if luanet and luanet.load_assembly then
        luanet.load_assembly("ECommons")
    end

    local menuType = luanet and luanet.each and luanet.import_type and Svc.GameGui and luanet.import_type("ECommons.UIHelpers.AddonMasterImplementations.AddonMaster+SelectIconString")
    local addon    = menuType and Svc.GameGui:GetAddonByName("SelectIconString", 1)
    if not addon or addon.IsNull or not addon.Address or addon.Address == 0 then
        return nil
    end

    local menu = menuType(addon.Address)
    if not menu or not menu.Entries or not menu.EntryCount or menu.EntryCount < 1 then
        return nil
    end

    for entry in luanet.each(menu.Entries) do
        local text = entry and entry.Text and ToCleanString(entry.Text)
        if text and text:match("^%s*Gemstone Trader%s*$") and type(entry.Index) == "number" and entry.Index >= 0 and entry.Index % 1 == 0 then
            return entry.Index
        end
    end

    return false
end

function CanReadBicolorShop()
    local session = ShopSession
    local shop    = SelectedBicolorExchangeData
    return session and session.name == shop.shopKeepName and session.addon == "ShopExchangeCurrency" and IsInZone(shop.zoneId) and HasTarget(session.name, false, session.id, session.position) and IsAddonReady(session.addon) and not TraderInCombat()
end

function BuyBicolorItem(session, item)
    local addon = session.addon
    local row   = WaitForCurrencyShopRow(addon, item.itemId, item.price, CanReadBicolorShop, ShopUpdateTimeout, PollSeconds)
    if TraderInCombat() or not HasTarget(session.name, false, session.id, session.position) then
        InterruptTrader()
        return
    end

    if not row or row < 0 or row % 1 ~= 0 or not CanReadBicolorShop() or IsAddonReady("SelectYesno") then
        StopBicolorExchange(string.format("Could not verify %s at %d gems from %s", item.itemName, item.price, session.name))
        return
    end

    local balance  = GetItemCount(BicolorGemstoneId)
    local owned    = GetItemCount(item.itemId)
    local quantity = math.min(MaxExchangeLot, balance // item.price)
    if quantity < 1 then
        StopBicolorExchange("Could not verify the gemstone balance")
        return
    end

    if not HasExchangeSpace(item.itemId, quantity) then
        if not ExchangeConfirmed then
            StopBicolorExchange("Leave a free inventory slot before exchanging")
            return
        end

        Echo(string.format("Inventory full. Stopping after the confirmed purchases..!!"), LogPrefix)
        LogInfo(string.format("%s Inventory full. Stopping after the confirmed purchases..!!", LogPrefix))
        CloseFateShop()
        ExchangeFull = true
        StopScript   = true
        return
    end

    if not CanReadBicolorShop() or IsAddonReady("SelectYesno") then
        InterruptTrader()
        return
    end

    local cost     = quantity * item.price
    local deadline = os.time() + PurchaseTimeout
    local accepted = false
    Execute(string.format("/callback ShopExchangeCurrency false 0 %d %d", row, quantity))

    while os.time() < deadline do
        local gems  = GetItemCount(BicolorGemstoneId)
        local count = GetItemCount(item.itemId)
        if gems == balance - cost and count == owned + quantity and not IsAddonReady("SelectYesno") then
            LogInfo(string.format("%s Purchased %d %s for %d gems from %s..!!", LogPrefix, quantity, item.itemName, cost, session.name))
            ExchangeConfirmed   = true
            TraderInterruptions = 0
            session.deadline    = os.time() + TraderTimeout
            if gems < item.price then
                CloseFateShop()
                ExchangeActive = false
                State          = CharacterState.ready
            end

            return
        end

        if not accepted and gems == balance and count == owned and IsAddonReady("SelectYesno") and CanReadBicolorShop() then
            local text       = (GetNodeText("SelectYesno", 1, ConfirmationTextNode) or ""):lower():gsub(",", "")
            local promptCost = tonumber(text:match("(%d+)%s+bicolor gemstone"))
            local matches    = text:find(item.itemName:lower(), 1, true) or (item.itemName == "Egg of Elpis" and text:find("eggs of elpis", 1, true))
            local exchange   = text:find("bicolor gemstone", 1, true) and text:find("for the following item", 1, true)
            if (matches or exchange) and promptCost == cost and FindCurrencyShopRow(addon, item.itemId, item.price) == row then
                accepted = true
                Execute("/callback SelectYesno true 0")
            end
        end

        Wait(PollSeconds)
    end

    StopBicolorExchange(string.format("Could not confirm receiving %d %s and spending %d gems. Check inventory before retrying", quantity, item.itemName, cost))
end

function VisitBicolorTrader(shop)
    if not ShopSession then
        StartFateShop(shop.shopKeepName, shop.position, "ShopExchangeCurrency")
        if ShopSession then
            ShopSession.attempts = 1
            ShopSession.deadline = os.time() + TraderTimeout
        end

        return
    end

    local session = ShopSession
    if not HasTarget(session.name, false, session.id, session.position) and (session.opened or IsAddonReady(session.addon) or Entity.Target) then
        InterruptTrader()
        return
    end

    if session.name ~= shop.shopKeepName or not session.deadline or os.time() >= session.deadline then
        StopBicolorExchange(string.format("Could not complete the interaction with %s. Check the open windows", shop.shopKeepName))
        return
    end

    if IsAddonReady("Talk") then
        return
    end

    if IsAddonReady("SelectIconString") then
        if session.menuHandled then
            return
        end

        local index = TraderMenuIndex()
        if index ~= nil and HasTarget(session.name, false, session.id, session.position) and not TraderInCombat() then
            session.menuHandled = true
            session.retryAt     = os.time() + RetryDelay
            Execute(string.format("/callback SelectIconString true %d", index or -1))
        end

        return
    end

    if IsAddonReady(session.addon) then
        session.opened = true
        BuyBicolorItem(session, shop.item)
        return
    end

    if os.time() < session.retryAt or IsOccupiedInQuestEvent() or IsAddonReady("Talk") or IsAddonReady("SelectIconString") or IsAddonReady("SelectYesno") or Svc.Condition[OccupiedDuringInteraction] or not IsPlayerAvailable() then
        return
    end

    if Entity.Target and not HasTarget(session.name, false, session.id, session.position) then
        return
    end

    if session.attempts >= TraderAttempts then
        SkipBicolorTrader(session.name)
        return
    end

    session.retryAt = os.time() + RetryDelay
    if not Entity.Target and not Target(session.name, nil, nil, false) then
        return
    end

    if not TraderInCombat() and not IsAddonReady(session.addon) and not IsAddonReady("SelectYesno") and InteractTarget(session.name, session.id, ShopReach, session.position) then
        session.attempts    = session.attempts + 1
        session.menuHandled = false
    end
end

function ExecuteBicolorExchange()
    CurrentFate = nil

    if not ExchangeActive then
        if BicolorGemCount < GemThreshold then
            State = CharacterState.ready
            return
        end

        ExchangeActive      = true
        ExchangeDeadline    = os.time() + ExchangeTimeout
        ExchangeConfirmed   = false
        TraderInterruptions = 0
    end

    if TraderInCombat() then
        InterruptTrader()
        return
    end

    local shop = SelectedBicolorExchangeData
    if not IsInZone(shop.zoneId) then
        if not TeleportTo(shop.aetheryteName, shop.zoneId) then
            return
        end
    elseif not shop.miniAethernet and DistanceToPosition(shop.position) > TraderTravelRange then
        for _, aetheryte in ipairs(GetAetherytesInZone(shop.zoneId)) do
            if FateAetheryteName(aetheryte) == shop.aetheryteName then
                local position = Instances.Telepo:GetAetherytePosition(aetheryte.AetheryteId)
                if position and GetDistanceToPointFlat(position) > AetheryteRange and not TeleportTo(shop.aetheryteName, shop.zoneId, position) then
                    return
                end

                break
            end
        end
    end

    local shard = shop.miniAethernet
    if shard and GetDistanceToPointFlat(shop.position) > DistanceBetweenFlat(shard.position, shop.position) + ShardArrivalTolerance then
        if not TravelToFateShard(shard.name, shop.zoneId, shard.position, shop.position) then
            return
        end
    end

    VisitBicolorTrader(shop)
end

function ProcessRetainers()
    CurrentFate = nil

    if ARRetainersWaitingToBeProcessed() and GetInventoryFreeSlotCount() > 1 then
        if not PathIsIdle() then
            return
        end

        if not IsInZone(LimsaZoneId) then
            StopFatePath()
            TeleportTo(LimsaAetheryte, LimsaZoneId)
            return
        end

        if DistanceToPosition(BellPosition) > BellRange then
            MoveToPosition(BellPosition, false)
            return
        end

        if ARIsBusy() ~= false or IsOccupiedSummoningBell() or IsAddonReady("RetainerList") then
            return
        end

        if not HasTarget(BellName) and not Target(BellName, nil, nil, false) then
            return
        end

        local target = Entity.Target
        if not target or not target.EntityId or not HasTarget(BellName, false, target.EntityId) or ARIsBusy() ~= false or IsOccupiedSummoningBell() or IsAddonReady("RetainerList") then
            return
        end

        local id, position = target.EntityId, target.Position
        BellOwned = true
        if not InteractTarget(BellName, id, InteractionRange, position) then
            BellOwned = false
            return
        end

        local opened = WaitUntil(function() return IsAddonReady("RetainerList") or ARIsBusy() == true end, RetryDelay, PollSeconds)
        if not opened and position and ARIsBusy() == false and not IsOccupiedSummoningBell() and IsPlayerAvailable() and not IsAddonReady("RetainerList") and not IsAddonReady("SelectYesno") then
            InteractTarget(BellName, id, InteractionRange, position)
        end

        if EchoLevel == "all" then
            Echo(string.format("Processing retainers..!!"), LogPrefix)
        end

        LogInfo(string.format("%s Processing retainers..!!", LogPrefix))

        if not ARProcessAtBell(StepTimeout) then
            Echo(string.format("Could not confirm retainer processing at the bell..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm retainer processing at the bell..!!", LogPrefix))
            StopScript = true
            RunFailed  = true
            return
        end

        BellOwned = false
    end

    State = CharacterState.ready
end

function AtCompanyOfficer()
    for _, name in ipairs(CompanyOfficers) do
        local officer = Entity.GetEntityByName(name)
        if officer and officer.Position and DistanceToPosition(officer.Position) <= CompanyOfficerRange then
            return true
        end
    end

    return false
end

function TravelToCompany()
    return Lifestream("gc")
end

function GrandCompanyTurnIn()
    if GetInventoryFreeSlotCount() >= InventorySlotsLeft then
        State = CharacterState.ready
        return
    end

    if not TravelForFate("Grand Company", AtCompanyOfficer, TravelToCompany) then
        return
    end

    if not IPC.AutoRetainer or not IPC.AutoRetainer.EnqueueInitiation then
        Echo(string.format("AutoRetainer turn-in control is unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s AutoRetainer turn-in control is unavailable..!!", LogPrefix))
        RunFailed  = true
        StopScript = true
        return
    end

    if ARIsBusy() ~= false or not AtCompanyOfficer() then
        return
    end

    IPC.AutoRetainer.EnqueueInitiation()

    local finished = WaitUntil(function() return ARIsBusy() == false and GetInventoryFreeSlotCount() >= InventorySlotsLeft end, StepTimeout, PollSeconds)
    if not finished then
        Echo(string.format("Could not confirm free inventory space after Grand Company turn-ins..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm free inventory space after Grand Company turn-ins..!!", LogPrefix))
        RunFailed  = true
        StopScript = true
        return
    end

    State = CharacterState.ready
end

function RepairFateGear()
    if not NeedsRepair(RemainingDurabilityToRepair) then
        CloseFateShop()
        State = CharacterState.ready
        return
    end

    if SelfRepair and GetItemCount(DarkMatterId) > 0 then
        CloseFateShop()

        if IsMounted() then
            DismountForFate()
            return
        end

        if not Repair(RemainingDurabilityToRepair, LoadTimeout) then
            if IsDead() then
                State = CharacterState.dead
                return
            end

            Echo(string.format("Could not confirm gear repairs..!!"), LogPrefix)
            LogInfo(string.format("%s Could not confirm gear repairs..!!", LogPrefix))
            RunFailed  = true
            StopScript = true
            return
        end

        State = CharacterState.ready
        return
    end

    if not IsInZone(LimsaZoneId) and not TeleportTo(LimsaAetheryte, LimsaZoneId) then
        return
    end

    local buy      = SelfRepair and ShouldAutoBuyDarkMatter
    local position = buy and DarkMatterPosition or MenderPosition
    if DistanceToPosition(position) > DistanceBetweenPositions(HawkersPosition, position) + ShardArrivalTolerance then
        if not TravelToFateShard(HawkersShard, LimsaZoneId, HawkersPosition, position) then
            return
        end
    end

    if buy then
        VisitFateShop("Unsynrael", position, "Shop", "Dark Matter", DarkMatterShopIndex, SupplyPurchaseQuantity)
    else
        VisitFateShop("Alistair", position, "Repair", "repair")
    end
end

function ExtractMateria()
    if IsMounted() then
        DismountForFate()
        return
    end

    if not MateriaExtraction(true, LoadTimeout, 1) then
        if IsDead() then
            State = CharacterState.dead
            return
        end

        Echo(string.format("Could not confirm materia extraction..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm materia extraction..!!", LogPrefix))
        RunFailed  = true
        StopScript = true
        return
    end

    State = CharacterState.ready
end

--------------------
--    Supplies    --
--------------------

function FoodCheck()
    local name = SettingText(Food)
    if name ~= "" and os.time() >= FoodRetryAt and not HasStatusId(FoodStatusId) then
        FoodRetryAt = os.time() + SupplyRetrySeconds
        Execute(string.format("/item %s", name))
    end
end

function PotionCheck()
    local name = SettingText(Potion)
    if name ~= "" and os.time() >= PotionRetryAt and not HasStatusId(PotionStatusId) then
        PotionRetryAt = os.time() + SupplyRetrySeconds
        Execute(string.format("/item %s", name))
    end
end

----------------------------
--    State Management    --
----------------------------

CharacterState = {
    ready                  = Ready,
    dead                   = HandleDeath,
    unexpectedCombat       = HandleUnexpectedCombat,
    mounting               = MountState,
    npcDismount            = NpcDismount,
    middleOfFateDismount   = MiddleOfFateDismount,
    moveToFate             = MoveToFate,
    interactWithNpc        = InteractWithFateNpc,
    collectionsFateTurnIn  = CollectionsFateTurnIn,
    doFate                 = DoFate,
    waitForContinuation    = WaitForContinuation,
    changingInstances      = ChangeInstance,
    changeInstanceDismount = ChangeInstanceDismount,
    flyBackToAetheryte     = FlyBackToAetheryte,
    extractMateria         = ExtractMateria,
    repair                 = RepairFateGear,
    exchangingVouchers     = ExecuteBicolorExchange,
    processRetainers       = ProcessRetainers,
    gcTurnIn               = GrandCompanyTurnIn,
    summonChocobo          = SummonChocobo,
    autoBuyGysahlGreens    = AutoBuyGysahlGreens
}

----------------
--    Main    --
----------------

function CheckFateApproach(blocked, moving)
    local approaching = State == CharacterState.middleOfFateDismount or State == CharacterState.interactWithNpc or (State == CharacterState.doFate and not Svc.Condition[CharacterCondition.inCombat])
    if blocked or not PathStarted or not approaching or moving or Svc.Condition[CharacterCondition.casting] then
        ApproachStalledSince = nil
        return
    end

    local now = os.time()
    if not ApproachStalledSince then
        ApproachStalledSince = now
    elseif now - ApproachStalledSince >= ApproachStallSeconds then
        LogDebug(string.format("%s No movement for %d seconds. Clearing the stalled FATE approach..!!", LogPrefix, ApproachStallSeconds))
        StopFatePath()
    end
end

function CheckFarmingStep(blocked)
    if ExchangeActive and os.time() >= ExchangeDeadline then
        StopBicolorExchange("Timed out completing the gemstone exchange")
        return false
    end

    local step    = nil
    local timeout = StepTimeout
    if blocked then
        step    = "travel or loading"
        timeout = LoadTimeout
    elseif State == CharacterState.ready then
        if not SelectedZone or not IsInZone(SelectedZone.zoneId) then
            step = "return to the farming zone"
        elseif WaitingForFateRewards then
            step    = "FATE rewards"
            timeout = LoadTimeout
        elseif not Player.Available then
            step = "player availability"
        end
    else
        for name, handler in pairs(CharacterState) do
            if handler == State then
                step = name
                break
            end
        end

        if State == CharacterState.doFate or State == CharacterState.unexpectedCombat then
            timeout = CombatTimeout
        end
    end

    if step ~= StepName then
        StepName     = step
        StepDeadline = step and os.time() + timeout or nil
    elseif StepDeadline and os.time() >= StepDeadline and step == "FATE rewards" then
        LogInfo(string.format("%s No rewards from FATE %s after %d seconds. Moving on..!!", LogPrefix, tostring(WaitingForFateRewards.fateId), timeout))
        WaitingForFateRewards = nil
        StepName              = nil
        StepDeadline          = nil
    elseif StepDeadline and os.time() >= StepDeadline then
        Echo(string.format("Timed out waiting for %s..!!", step), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for %s..!!", LogPrefix, step))
        return false
    end

    return true
end

function ReceiveMultiZoneRun()
    local domain  = luanet and luanet.import_type("System.AppDomain")
    local current = domain and domain.CurrentDomain
    local request = current and current:GetData(MultiZoneResultKey)
    local skipped = request and request:match("^Run|(.*)$")
    if skipped then
        MultiZoneDomain = current
        for name in skipped:gmatch("[^|]+") do
            ClosedTraders[name] = true
        end

        current:SetData(MultiZoneResultKey, "Started")
    end
end

function RunFateFarming()
    LandingApproach = nil
    SkippedFates    = {}
    ReceiveMultiZoneRun()

    if not PrepareFateFarming() then
        return false
    end

    SetMaxDistance()

    SelectedZone = SelectNextZone()
    if SelectedZone.zoneName ~= "" then
        if EchoLevel == "all" then
            Echo(string.format("Farming %s..!!", SelectedZone.zoneName), LogPrefix)
        end

        LogInfo(string.format("%s Farming %s..!!", LogPrefix, SelectedZone.zoneName))
    end

    if ShouldExchangeBicolorGemstones and not PrepareBicolorExchange() then
        TraderFailed = true
        return false
    end

    if not HasPlugin("TextAdvance") or not IPC.TextAdvance or not IPC.TextAdvance.IsInExternalControl then
        Echo(string.format("TextAdvance control is unavailable..!!"), LogPrefix)
        LogInfo(string.format("%s TextAdvance control is unavailable..!!", LogPrefix))
        return false
    end

    local advance = TextAdvanceIsEnabled()
    if advance == nil then
        Echo(string.format("Could not read TextAdvance status..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read TextAdvance status..!!", LogPrefix))
        return false
    end

    if not advance then
        if not TextAdvanceControlIs(false) then
            Echo(string.format("TextAdvance is already controlled or unavailable..!!"), LogPrefix)
            LogInfo(string.format("%s TextAdvance is already controlled or unavailable..!!", LogPrefix))
            return false
        end

        TextAdvanceStarted = true
        if not TextAdvanceSetControl(LogPrefix, true) then
            Echo(string.format("Could not acquire TextAdvance control..!!"), LogPrefix)
            LogInfo(string.format("%s Could not acquire TextAdvance control..!!", LogPrefix))
            return false
        end
    end

    if ShouldSummonChocobo and GetBuddyTimeRemaining() > 0 then
        Execute('/cac "' .. ChocoboStance .. ' stance"')
    end

    State       = CharacterState.ready
    CurrentFate = nil

    while not StopScript do
        if IsBoundByDuty() or IsInDutyQueue() or DFGetQueueState() ~= "None" then
            DutyInterrupted = true
            Echo(string.format("A duty or queue started. Stopping FATE farming..!!"), LogPrefix)
            LogInfo(string.format("%s A duty or queue started. Stopping FATE farming..!!", LogPrefix))
            return false
        end

        if not WaitForNavMesh(LoadTimeout) then
            Echo(string.format("Timed out waiting for vnavmesh..!!"), LogPrefix)
            LogInfo(string.format("%s Timed out waiting for vnavmesh..!!", LogPrefix))
            return false
        end

        if PathStopPending then
            if not PathfindInProgress() then
                StopFatePath()
            end
        elseif PathStarted and PathIsIdle() then
            PathStarted = false
        end

        local nearestFate = Fates.GetNearestFate()
        local moving      = IsPlayerMoving()
        if ExchangeActive and State == CharacterState.exchangingVouchers and TraderInCombat() then
            InterruptTrader()
            if StopScript then
                break
            end
        end

        if IsDead() then
            State = CharacterState.dead
        elseif State ~= CharacterState.dead and Player and not moving then
            if State ~= CharacterState.unexpectedCombat and State ~= CharacterState.doFate and State ~= CharacterState.waitForContinuation and State ~= CharacterState.collectionsFateTurnIn and Svc.Condition[CharacterCondition.inCombat] and (not InActiveFate() or (nearestFate and IsCollectionsFate(nearestFate.Name) and nearestFate.Progress == 100)) then
                State = CharacterState.unexpectedCombat
            end
        end

        BicolorGemCount = GetItemCount(BicolorGemstoneId)

        if WaitingForFateRewards ~= nil then
            local state = WaitingForFateRewards.fateObject and WaitingForFateRewards.fateObject.State or nil
            if not state or state == FateState.None or state == FateState.Ended or state == FateState.Failed then
                LogDebug(string.format("%s Finished waiting for rewards from FATE %s..!!", LogPrefix, WaitingForFateRewards.fateId))
                if state == FateState.Ended and not WaitingForFateRewards.hasContinuation then
                    DidFate = true
                end

                WaitingForFateRewards = nil
            else
                LogDebug(string.format("%s Waiting for rewards from FATE %s..!!", LogPrefix, WaitingForFateRewards.fateId))
            end
        end

        local blocked = IsBetweenAreas() or Svc.Condition[CharacterCondition.occupied39] or LifestreamIsBusy() or not Player or not Player.Job or not GetPlayerPosition() or (not PathStarted and not PathIsIdle())
        if not CheckFarmingStep(blocked) then
            return false
        end

        if LandingApproach and (blocked or State ~= LandingApproach.state or not IsMounted()) then
            LandingApproach = nil
        end

        CheckFateApproach(blocked or PathStopPending, moving)
        if not blocked and not PathStopPending then
            State()
        end

        Wait(PollSeconds)
    end

    if RunFailed then
        return false
    end

    if not Player or not Player.Job then
        Echo(string.format("Could not verify the current job..!!"), LogPrefix)
        LogInfo(string.format("%s Could not verify the current job..!!", LogPrefix))
        return false
    end

    if Player.Job.Id ~= MainClass.Id and not SwitchFateJob(MainClass.Name) then
        return false
    end

    return true
end

function Finish(success)
    if MultiZoneDomain and MultiZoneDomain:GetData(MultiZoneResultKey) == "Started" then
        local names = {}
        for _, shop in ipairs(BicolorExchangeData) do
            if ClosedTraders[shop.shopKeepName] then
                table.insert(names, shop.shopKeepName)
            end
        end

        local outcome = success and "Success" or "Failed"
        if DutyInterrupted then
            outcome = "Duty"
        elseif success and ExchangeFull then
            outcome = "Full"
        elseif TraderFailed or ExchangeActive or State == CharacterState.exchangingVouchers then
            outcome = "TraderFailed"
        end

        MultiZoneDomain:SetData(MultiZoneResultKey, outcome .. "|" .. table.concat(names, "|"))
    end

    if not success or CompanionScriptMode then
        return
    end

    Echo(string.format("FateFarming script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s FateFarming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunFateFarming())

--============================== END =============================--
