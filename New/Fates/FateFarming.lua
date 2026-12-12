--[=====[
[[SND Metadata]]
author: Mo
version: 3.2.2
description: FATE Farming - Farm FATEs in the current zone and optionally exchange Bicolor Gemstones.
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
    description: What dodging plugin to use. If your Rotation plugin is BMR or VBM, this will be overriden.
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
    description: Leave blank if you dont want to use any food. If its HQ include <hq> next to the name "Baked Eggplant <hq>"
    default: ""
  Potion:
    description: Leave blank if you dont want to use any potions. If its HQ include <hq> next to the name "Superior Spiritbond Potion <hq>"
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
    description: Choose none if you dont want to spend your bicolors.
    default: "Turali Bicolor Gemstone Voucher"
    is_choice: true
    choices:
      - "None"
      - "Alexandrian Axe Beak Wing"
      - "Alpaca Fillet"
      - "Almasty Fur"
      - "Amra"
      - "Berkanan Sap"
      - "Bicolor Gemstone Voucher"
      - "Bird of Elpis Breast"
      - "Branchbearer Fruit"
      - "Br'aax Hide"
      - "Dynamis Crystal"
      - "Dynamite Ash"
      - "Egg of Elpis"
      - "Gaja Hide"
      - "Gargantua Hide"
      - "Gomphotherium Skin"
      - "Hammerhead Crocodile Skin"
      - "Hamsa Tenderloin"
      - "Kumbhira Skin"
      - "Lesser Apollyon Shell"
      - "Lunatender Blossom"
      - "Luncheon Toad Skin"
      - "Megamaguey Pineapple"
      - "Mousse Flesh"
      - "Nopalitender Tuna"
      - "Ovibos Milk"
      - "Ophiotauros Hide"
      - "Petalouda Scales"
      - "Poison Frog Secretions"
      - "Rroneek Chuck"
      - "Rroneek Fleece"
      - "Saiga Hide"
      - "Silver Lobo Hide"
      - "Swampmonk Thigh"
      - "Tumbleclaw Weeds"
      - "Turali Bicolor Gemstone Voucher"
      - "Ty'aitya Wingblade"
      - "Ut'ohmu Siderite"
  Chocobo Companion Stance:
    description: Will not summon chocobo if set to "None"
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
    description: Automatically buys a 99 stack of Gysahl Greens from the Limsa gil vendor if none in inventory.
    default: true
  Self repair?:
    description: If checked, will attempt to repair your gear. If not checked, will go to Limsa mender.
    default: true
  Pause for retainers?:
    description: Pause to process available retainers through AutoRetainer.
    default: true
  Dump extra gear at GC?:
    description: Used with retainers, in case they come back with too much stuff and clog your inventory.
    default: true
  Return on death?:
    description: Auto accept the box to return to home aetheryte when you die.
    default: true
  Echo logs:
    description: Debug level of logs.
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
LogPrefix           = "[FATE]"

----------------------------
--    State Management    --
----------------------------

MinTimeLeftToIgnoreFate   = nil
IgnoreForlorns            = false
IgnoreBigForlornOnly      = false
StepDeadline              = nil
StepName                  = nil
StopScript                = false
RunFailed                 = false
DidFate                   = false
GemAnnouncementLock       = false
DeathAnnouncementLock     = false
MovingAnnouncementLock    = false
SuccessiveInstanceChanges = 0
LastTeleportTimeStamp     = 0
GotCollectionsFullCredit  = false
WaitingForFateRewards     = nil
LastFateEndTime           = os.time()
LastStuckCheckTime        = os.time()
LastStuckCheckPosition    = nil
MainClass                 = nil ---@type JobWrapper?
BossFatesClass            = nil
ActivePreset              = nil
PathStarted               = false
HasFlownUpYet             = false
TextAdvanceStarted        = false
PreviousAoE               = nil
RotationPlugin            = nil
DodgingPlugin             = nil
CombatModsOn              = false
AiDodgingOn               = false
AoesOn                    = false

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
BonusFatesOnly                   = Config.Get("Do only bonus FATEs?") -- If true, will only do bonus fates and ignore everything else
FatePriority                     = {"DistanceTeleport", "Progress", "Bonus", "TimeLeft", "Distance" }
MeleeDist                        = Config.Get("Max melee distance")
RangedDist                       = Config.Get("Max ranged distance")
Forlorns                         = Config.Get("Forlorns")
EnableChangeInstance             = Config.Get("Change instances if no FATEs?")

--------------------
--    Supplies    --
--------------------

Food                           = Config.Get("Food")
Potion                         = Config.Get("Potion")
ChocoboStance                  = Config.Get("Chocobo Companion Stance")
ShouldSummonChocobo            = ChocoboStance ~= "None"
ShouldAutoBuyGysahlGreens      = Config.Get("Buy Gysahl Greens?")
ItemToPurchase                 = Config.Get("Exchange bicolor gemstones for")
ShouldExchangeBicolorGemstones = ItemToPurchase ~= "None"
ReturnOnDeath                  = Config.Get("Return on death?")
SelfRepair                     = Config.Get("Self repair?")
Retainers                      = Config.Get("Pause for retainers?")
ShouldGrandCompanyTurnIn       = Config.Get("Dump extra gear at GC?")

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout             = 120
StepTimeout             = 300
CombatTimeout           = 1800
JobTimeout              = 10
TeleportCooldown        = 5
ContinuationTimeout     = 30
ResummonChocoboTimeLeft = 180
MinWait                 = 3
MaxWait                 = 10
PollSeconds             = 0.25
TargetDelay             = 0.1
SelectionDelay          = 0.211
ActionDelay             = 0.5
TravelPollSeconds       = 1
MenuDelay               = 2
RetryDelay              = 3
IdleDelay               = 10
StuckCheckSeconds       = 10
ApproachDelay           = 5.002
CastDelay               = 5.003
MovementDelay           = 5.004

-------------------
--    Farming    --
-------------------

RotationPlugins                = { wrath = "WrathCombo", rotationsolver = "RotationSolver", bossmod = "BossMod", bossmodreborn = "BossModReborn" }
AoEModes                       = { [0] = "Off", "Cleave", "Full" }
RotationStatus                 = "RotationSolverReborn.AutorotationActive"
BossNavigation                 = "BossMod.AI.IsNavigating"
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

BicolorExchangeData =
{
    {
        shopKeepName = "Gadfrid",
        zoneName = "Old Sharlayan",
        zoneId = 962,
        aetheryteName = "Old Sharlayan",
        position = Vector3(78, 5, -37),
        shopItems =
        {
            { itemName = "Bicolor Gemstone Voucher", itemIndex = 8, price = 100 },
            { itemName = "Ovibos Milk", itemIndex = 9, price = 2 },
            { itemName = "Hamsa Tenderloin", itemIndex = 10, price = 2 },
            { itemName = "Yakow Chuck", itemIndex = 11, price = 2 },
            { itemName = "Bird of Elpis Breast", itemIndex = 12, price = 2 },
            { itemName = "Egg of Elpis", itemIndex = 13, price = 2 },
            { itemName = "Amra", itemIndex = 14, price = 2 },
            { itemName = "Dynamis Crystal", itemIndex = 15, price = 2 },
            { itemName = "Almasty Fur", itemIndex = 16, price = 2 },
            { itemName = "Gaja Hide", itemIndex = 17, price = 2 },
            { itemName = "Luncheon Toad Skin", itemIndex = 18, price = 2 },
            { itemName = "Saiga Hide", itemIndex = 19, price = 2 },
            { itemName = "Kumbhira Skin", itemIndex = 20, price = 2 },
            { itemName = "Ophiotauros Hide", itemIndex = 21, price = 2 },
            { itemName = "Berkanan Sap", itemIndex = 22, price = 2 },
            { itemName = "Dynamite Ash", itemIndex = 23, price = 2 },
            { itemName = "Lunatender Blossom", itemIndex = 24, price = 2 },
            { itemName = "Mousse Flesh", itemIndex = 25, price = 2 },
            { itemName = "Petalouda Scales", itemIndex = 26, price = 2 },
        }
    },
    {
        shopKeepName = "Beryl",
        zoneName = "Solution Nine",
        zoneId = 1186,
        aetheryteName = "Solution Nine",
        position = Vector3(-198.47, 0.92, -6.95),
        miniAethernet = {
            name = "Nexus Arcade",
            position = Vector3(-157.74, 0.29, 17.43)
        },
        shopItems =
        {
            { itemName = "Turali Bicolor Gemstone Voucher", itemIndex = 6, price = 100 },
            { itemName = "Alpaca Fillet", itemIndex = 7, price = 3 },
            { itemName = "Swampmonk Thigh", itemIndex = 8, price = 3 },
            { itemName = "Rroneek Chuck", itemIndex = 9, price = 3 },
            { itemName = "Megamaguey Pineapple", itemIndex = 10, price = 3 },
            { itemName = "Branchbearer Fruit", itemIndex = 11, price = 3 },
            { itemName = "Nopalitender Tuna", itemIndex = 12, price = 3 },
            { itemName = "Rroneek Fleece", itemIndex = 13, price = 3 },
            { itemName = "Silver Lobo Hide", itemIndex = 14, price = 3 },
            { itemName = "Hammerhead Crocodile Skin", itemIndex = 15, price = 3 },
            { itemName = "Br'aax Hide", itemIndex = 16, price = 3 },
            { itemName = "Gomphotherium Skin", itemIndex = 17, price = 3 },
            { itemName = "Gargantua Hide", itemIndex = 18, price = 3 },
            { itemName = "Ty'aitya Wingblade", itemIndex = 19, price = 3 },
            { itemName = "Poison Frog Secretions", itemIndex = 20, price = 3 },
            { itemName = "Alexandrian Axe Beak Wing", itemIndex = 21, price = 3 },
            { itemName = "Lesser Apollyon Shell", itemIndex = 22, price = 3 },
            { itemName = "Tumbleclaw Weeds", itemIndex = 23, price = 3 },
        }
    },
    {
        shopKeepName = "Rral Wuruq",
        zoneName = "Yak T'el",
        zoneId = 1189,
        aetheryteName = "Iq Br'aax",
        position = Vector3(-381, 23, -436),
        shopItems =
        {
            { itemName = "Ut'ohmu Siderite", itemIndex = 8, price = 600 }
        }
    }
}

-----------------
--    FATEs    --
-----------------

FatesData = {
    {
        zoneName = "Middle La Noscea",
        zoneId = 134,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {
                { fateName = "Thwack-a-Mole" , npcName = "Troubled Tiller" },
                { fateName = "Yellow-bellied Greenbacks", npcName = "Yellowjacket Drill Sergeant"},
                { fateName = "The Orange Boxes", npcName = "Farmer in Need" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Lower La Noscea",
        zoneId = 135,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {
                { fateName = "Away in a Bilge Hold" , npcName = "Yellowjacket Veteran" },
                { fateName = "Fight the Flower", npcName = "Furious Farmer" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Central Thanalan",
        zoneId = 141,
        fatesList = {
            collectionsFates = {
                { fateName = "Let them Eat Cactus", npcName = "Hungry Hobbledehoy"},
            },
            otherNpcFates = {
                { fateName = "A Few Arrows Short of a Quiver" , npcName = "Crestfallen Merchant" },
                { fateName = "Wrecked Rats", npcName = "Coffer & Coffin Heavy" },
                { fateName = "Something to Prove", npcName = "Cowardly Challenger" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Eastern Thanalan",
        zoneId = 145,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {
                { fateName = "Attack on Highbridge: Denouement" , npcName = "Brass Blade" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Southern Thanalan",
        zoneId = 146,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        },
        flying = false
    },
    {
        zoneName = "Outer La Noscea",
        zoneId = 180,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        },
        flying = false
    },
    {
        zoneName = "Coerthas Central Highlands",
        zoneId = 155,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            specialFates = {
                "He Taketh It with His Eyes" -- behemoth
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Coerthas Western Highlands",
        zoneId = 397,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Mor Dhona",
        zoneId = 156,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Sea of Clouds",
        zoneId = 401,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Azys Lla",
        zoneId = 402,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Dravanian Forelands",
        zoneId = 398,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            specialFates = {
                "Coeurls Chase Boys Chase Coeurls" -- coeurlregina
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Dravanian Hinterlands",
        zoneId = 399,
        tpZoneId = 478,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Churning Mists",
        zoneId = 400,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Fringes",
        zoneId = 612,
        fatesList = {
            collectionsFates = {
                { fateName = "Showing The Recruits What For", npcName = "Storm Commander Bharbennsyn" },
                { fateName = "Get Sharp", npcName = "M Tribe Youth" },
            },
            otherNpcFates = {
                { fateName = "The Mail Must Get Through", npcName = "Storm Herald" },
                { fateName = "The Antlion's Share", npcName = "M Tribe Ranger" },
                { fateName = "Double Dhara", npcName = "Resistence Fighter" },
                { fateName = "Keeping the Peace", npcName = "Resistence Fighter" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Peaks",
        zoneId = 620,
        fatesList = {
            collectionsFates = {
                { fateName = "Fletching Returns", npcName = "Sorry Sutler" }
            },
            otherNpcFates = {
                { fateName = "Resist, Die, Repeat", npcName = "Wounded Fighter" },
                { fateName = "And the Bandits Played On", npcName = "Frightened Villager" },
                { fateName = "Forget-me-not", npcName = "Coldhearth Resident" },
                { fateName = "Of Mice and Men", npcName = "Furious Farmer" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {
                "The Magitek Is Back", -- escort
                "A New Leaf" -- escort
            }
        }
    },
    {
        zoneName = "The Lochs",
        zoneId = 621,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            specialFates = {
                "A Horse Outside" -- ixion
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Ruby Sea",
        zoneId = 613,
        fatesList = {
            collectionsFates = {
                { fateName = "Treasure Island", npcName = "Blue Avenger" },
                { fateName = "The Coral High Ground", npcName = "Busy Beachcomber" }
            },
            otherNpcFates = {
                { fateName = "Another One Bites The Dust", npcName = "Pirate Youth" },
                { fateName = "Ray Band", npcName = "Wounded Confederate" },
                { fateName = "Bilge-hold Jin", npcName = "Green Confederate" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Yanxia",
        zoneId = 614,
        fatesList = {
            collectionsFates = {
                { fateName = "Rice and Shine", npcName = "Flabbergasted Farmwife" },
                { fateName = "More to Offer", npcName = "Ginko" }
            },
            otherNpcFates = {
                { fateName = "Freedom Flies", npcName = "Kinko" },
                { fateName = "A Tisket, a Tasket", npcName = "Gyogun of the Most Bountiful Catch" }
            },
            specialFates = {
                "Foxy Lady" -- foxyyy
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Azim Steppe",
        zoneId = 622,
        fatesList = {
            collectionsFates = {
                { fateName = "The Dataqi Chronicles: Duty", npcName = "Altani" }
            },
            otherNpcFates = {
                { fateName = "Rock for Food", npcName = "Oroniri Youth" },
                { fateName = "Killing Dzo", npcName = "Olkund Dzotamer" },
                { fateName = "They Shall Not Want", npcName = "Mol Shepherd" },
                { fateName = "A Good Day to Die", npcName = "Qestiri Merchant" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Lakeland",
        zoneId = 813,
        fatesList = {
            collectionsFates = {
                { fateName = "Pick-up Sticks", npcName = "Crystarium Botanist" }
            },
            otherNpcFates = {
                { fateName = "Subtle Nightshade", npcName = "Artless Dodger" },
                { fateName = "Economic Peril", npcName = "Jobb Guard" }
            },
            fatesWithContinuations = {
                "Behind Anemone Lines"
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Kholusia",
        zoneId = 814,
        fatesList = {
            collectionsFates = {
                { fateName = "Ironbeard Builders - Rebuilt", npcName = "Tholl Engineer" }
            },
            otherNpcFates = {},
            fatesWithContinuations = {},
            specialFates = {
                "A Finale Most Formidable" -- formidable
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Amh Araeng",
        zoneId = 815,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {
                "Tolba No. 1", -- pathing is really bad to enemies
            }
        }
    },
    {
        zoneName = "Il Mheg",
        zoneId = 816,
        fatesList = {
            collectionsFates = {
                { fateName = "Twice Upon a Time", npcName = "Nectar-seeking Pixie" }
            },
            otherNpcFates = {
                { fateName = "Once Upon a Time", npcName = "Nectar-seeking Pixie" },
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Rak'tika Greatwood",
        zoneId = 817,
        fatesList = {
            collectionsFates = {
                { fateName = "Picking up the Pieces", npcName = "Night's Blessed Missionary" },
                { fateName = "Pluck of the Draw", npcName = "Myalna Bowsing" },
                { fateName = "Monkeying Around", npcName = "Fanow Warder" }
            },
            otherNpcFates = {
                { fateName = "Queen of the Harpies", npcName = "Fanow Huntress" },
                { fateName = "Shot Through the Hart", npcName = "Qilmet Redspear" },
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "The Tempest",
        zoneId = 818,
        fatesList = {
            collectionsFates = {
                { fateName = "Low Coral Fiber", npcName = "Teushs Ooan" },
                { fateName = "Pearls Apart", npcName = "Ondo Spearfisher" }
            },
            otherNpcFates = {
                { fateName = "Where has the Dagon", npcName = "Teushs Ooan" },
                { fateName = "Ondo of Blood", npcName = "Teushs Ooan" },
                { fateName = "Lookin' Back on the Track", npcName = "Teushs Ooan" },
            },
            fatesWithContinuations = {},
            specialFates = {
                "The Head, the Tail, the Whole Damned Thing" -- archaeotania
            },
            blacklistedFates = {
                "Coral Support", -- escort fate
                "The Seashells He Sells", -- escort fate
            }
        }
    },
    {
        zoneName = "Labyrinthos",
        zoneId = 956,
        fatesList = {
            collectionsFates = {
                { fateName = "Sheaves on the Wind", npcName = "Vexed Researcher" },
                { fateName = "Moisture Farming", npcName = "Well-moisturized Researcher" }
            },
            otherNpcFates = {},
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Thavnair",
        zoneId = 957,
        fatesList = {
            collectionsFates = {
                { fateName = "Full Petal Alchemist: Perilous Pickings", npcName = "Sajabaht" }
            },
            otherNpcFates = {},
            specialFates = {
                "Devout Pilgrims vs. Daivadipa" -- daveeeeee
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Garlemald",
        zoneId = 958,
        fatesList = {
            collectionsFates = {
                { fateName = "Parts Unknown", npcName = "Displaced Engineer" }
            },
            otherNpcFates = {
                { fateName = "Artificial Malevolence: 15 Minutes to Comply", npcName = "Keltlona" },
                { fateName = "Artificial Malevolence: The Drone Army", npcName = "Ebrelnaux" },
                { fateName = "Artificial Malevolence: Unmanned Aerial Villains", npcName = "Keltlona" },
                { fateName = "Amazing Crates", npcName = "Hardy Refugee" }
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Mare Lamentorum",
        zoneId = 959,
        fatesList = {
            collectionsFates = {
                { fateName = "What a Thrill", npcName = "Thrillingway" }
            },
            otherNpcFates = {
                { fateName = "Lepus Lamentorum: Dynamite Disaster", npcName = "Warringway" },
                { fateName = "Lepus Lamentorum: Cleaner Catastrophe", npcName = "Fallingway" },
            },
            fatesWithContinuations = {},
            blacklistedFates = {
                "Hunger Strikes", -- really bad line of sight with rocks, get stuck not doing anything quite often
            }
        }
    },
    {
        zoneName = "Ultima Thule",
        zoneId = 960,
        fatesList = {
            collectionsFates = {
                { fateName = "Omicron Recall: Comms Expansion", npcName = "N-6205" }
            },
            otherNpcFates = {
                { fateName = "Wings of Glory", npcName = "Ahl Ein's Kin" },
                { fateName = "Omicron Recall: Secure Connection", npcName = "N-6205"},
                { fateName = "Only Just Begun", npcName = "Myhk Nehr" }
            },
            specialFates = {
                "Omicron Recall: Killing Order" -- chi
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Elpis",
        zoneId = 961,
        fatesList = {
            collectionsFates = {
                { fateName = "So Sorry, Sokles", npcName = "Flora Overseer" }
            },
            otherNpcFates = {
                { fateName = "Grand Designs: Unknown Execution", npcName = "Meletos the Inscrutable" },
                { fateName = "Grand Designs: Aigokeros", npcName = "Meletos the Inscrutable" },
                { fateName = "Nature's Staunch Protector", npcName = "Monoceros Monitor" },
            },
            fatesWithContinuations = {},
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Urqopacha",
        zoneId = 1187,
        fatesList = {
            collectionsFates = {},
            otherNpcFates = {
                { fateName = "Pasture Expiration Date", npcName = "Tsivli Stoutstrider" },
                { fateName = "Gust Stop Already", npcName = "Mourning Yok Huy" },
                { fateName = "Lay Off the Horns", npcName = "Yok Huy Vigilkeeper" },
                { fateName = "Birds Up", npcName = "Coffee Farmer" },
                { fateName = "Salty Showdown", npcName = "Chirwagur Sabreur" },
                { fateName = "Fire Suppression", npcName = "Tsivli Stoutstrider"} ,
                { fateName = "Panaq Attack", npcName = "Pelupelu Peddler" }
            },
            fatesWithContinuations = {
                { fateName = "Salty Showdown", continuationIsBoss = true }
            },
            blacklistedFates = {
                "Young Volcanoes",
                "Wolf Parade", -- multiple Pelupelu Peddler npcs, rng whether it tries to talk to the right one
                "Panaq Attack" -- multiple Pelupleu Peddler npcs
            }
        }
    },
    {
        zoneName = "Kozama'uka",
        zoneId = 1188,
        fatesList = {
            collectionsFates = {
                { fateName = "Borne on the Backs of Burrowers", npcName = "Moblin Forager" },
                { fateName = "Combing the Area", npcName = "Hanuhanu Combmaker" },

            },
            otherNpcFates = {
                { fateName = "There's Always a Bigger Beast", npcName = "Hanuhanu Angler" },
                { fateName = "Toucalibri at That Game", npcName = "Hanuhanu Windscryer" },
                { fateName = "Putting the Fun in Fungicide", npcName = "Bagnobrok Craftythoughts" },
                { fateName = "Reeds in Need", npcName = "Hanuhanu Farmer" },
                { fateName = "Tax Dodging", npcName = "Pelupelu Peddler" },

            },
            fatesWithContinuations = {},
            blacklistedFates = {
                "Mole Patrol",
                "Tax Dodging" -- multiple Pelupelu Peddlers
            }
        }
    },
    {
        zoneName = "Yak T'el",
        zoneId = 1189,
        fatesList = {
            collectionsFates = {
                { fateName = "Escape Shroom", npcName = "Hoobigo Forager" }
            },
            otherNpcFates = {
                -- { fateName=, npcName="Xbr'aal Hunter" }, 2 npcs names same thing....
                { fateName = "La Selva se lo Llev\u{F3}", npcName = "Xbr'aal Hunter" },
                { fateName = "Stabbing Gutward", npcName = "Doppro Spearbrother" },
                { fateName = "Porting is Such Sweet Sorrow", npcName = "Hoobigo Porter" }
                -- { fateName="Stick it to the Mantis", npcName="Xbr'aal Sentry" }, -- 2 npcs named same thing.....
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
        zoneName = "Shaaloani",
        zoneId = 1190,
        fatesList = {
            collectionsFates = {
                { fateName = "Gonna Have Me Some Fur", npcName = "Tonawawtan Trapper" },
                { fateName = "The Serpentlord Sires", npcName = "Br'uk Vaw of the Setting Sun" }
            },
            otherNpcFates = {
                { fateName = "The Dead Never Die", npcName = "Tonawawtan Worker" }, -- 22 boss
                { fateName = "Ain't What I Herd", npcName = "Hhetsarro Herder" }, -- 23 normal
                { fateName = "Helms off to the Bull", npcName = "Hhetsarro Herder" }, -- 22 boss
                { fateName = "A Raptor Runs Through It", npcName = "Hhetsarro Angler" }, -- 24 tower defense
                { fateName = "The Serpentlord Suffers", npcName = "Br'uk Vaw of the Setting Sun" },
                { fateName = "That's Me and the Porter", npcName = "Pelupelu Peddler" },
            },
            fatesWithContinuations = {
                "The Serpentlord Sires"
            },
            specialFates = {
                "The Serpentlord Seethes" -- big snake fate
            },
            blacklistedFates = {}
        }
    },
    {
        zoneName = "Heritage Found",
        zoneId = 1191,
        fatesList = {
            collectionsFates = {
                { fateName = "License to Dill", npcName = "Tonawawtan Provider" },
                { fateName = "When It's So Salvage", npcName = "Refined Reforger" }
            },
            otherNpcFates = {
                { fateName = "It's Super Defective", npcName = "Novice Hunter" },
                { fateName = "Running of the Katobleps", npcName = "Novice Hunter" },
                { fateName = "Ware the Wolves", npcName = "Imperiled Hunter" },
                { fateName = "Domo Arigato", npcName = "Perplexed Reforger" },
                { fateName = "Old Stampeding Grounds", npcName = "Driftdowns Reforger" },
                { fateName = "Pulling the Wool", npcName = "Panicked Courier" }
            },
            fatesWithContinuations = {
                { fateName = "Domo Arigato", continuationIsBoss = false }
            },
            blacklistedFates = {
                "When It's So Salvage", -- terrain is terrible
                "print('I hate snakes')"
            }
        }
    },
    {
        zoneName = "Living Memory",
        zoneId = 1192,
        fatesList = {
            collectionsFates = {
                { fateName = "Seeds of Tomorrow", npcName = "Unlost Sentry GX" },
                { fateName = "Scattered Memories", npcName = "Unlost Sentry GX" }
            },
            otherNpcFates = {
                { fateName = "Canal Carnage", npcName = "Unlost Sentry GX" },
                { fateName = "Mascot March", npcName = "The Grand Marshal" }
            },
            fatesWithContinuations =
            {
                { fateName = "Plumbers Don't Fear Slimes", continuationIsBoss = true },
                { fateName = "Mascot March", continuationIsBoss = true }
            },
            specialFates =
            {
                "Mascot Murder"
            },
            blacklistedFates = {
                "Plumbers Don't Fear Slimes", -- Causing Script to crash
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
    local boss     = RotationPlugins[DodgeConfig]
    local unload   = nil

    if rotation == "BossMod" or rotation == "BossModReborn" then
        boss = rotation
    elseif rotation then
        table.insert(waitFor, rotation)
    end

    if boss then
        unload = boss == "BossMod" and "BossModReborn" or "BossMod"
        table.insert(waitFor, boss)
    end

    local success, reason = StartCollection(EnableCollection, {
        unload  = unload,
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
    if PathStarted then
        PathStarted = false
        if PathIsRunning() or PathfindInProgress() then
            PathStop()
        end
    end
end

function ClearFatePreset()
    if not ActivePreset then
        return
    end

    ActivePreset = nil
    if RotationPlugin == "BMR" then
        Execute("/bmrai setpresetname nil")
    elseif RotationPlugin == "VBM" then
        Execute("/vbm ar disable")
    end
end

function OnCleanup()
    StopFatePath()
    TurnOffCombatMods()
    ClearFatePreset()

    if PreviousAoE then
        Execute(string.format("/rotation Settings AoEType %s", PreviousAoE))
        PreviousAoE = nil
    end

    if TextAdvanceStarted then
        TextAdvanceStarted = false
        Execute("/at n")
    end

    if not EndCollection() then
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end
end

-------------------
--    Prepare    --
-------------------

function ReadRotationAoE()
    local directory = Svc.PluginInterface.ConfigDirectory
    if not directory or not directory.Parent or not io or not io.open then
        return nil
    end

    local file = io.open(tostring(directory.Parent.FullName) .. "/RotationSolver.json", "r")
    if not file then
        return nil
    end

    local config = file:read("*a")
    file:close()

    if config then
        return AoEModes[tonumber(config:match('"AoEType"%s*:%s*([012])%s*[,}]'))]
    end
end

function CanStartCombat()
    if RotationPlugin == "RSR" and CallIpc(RotationStatus, { "bool" }) ~= false then
        Echo(string.format("Check that RotationSolver is available and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that RotationSolver is available and its rotation is off..!!", LogPrefix))
        return false
    end

    if RotationPlugin == "Wrath" and (not IPC.WrathCombo.IPCReady() or IPC.WrathCombo.GetAutoRotationState() ~= false) then
        Echo(string.format("Check that Wrath is available and its rotation is off..!!"), LogPrefix)
        LogInfo(string.format("%s Check that Wrath is available and its rotation is off..!!", LogPrefix))
        return false
    end

    if DodgingPlugin == "BMR" and CallIpc(BossNavigation, { "bool" }) ~= false then
        Echo(string.format("Check that BossMod navigation is available and idle before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Check that BossMod navigation is available and idle before farming..!!", LogPrefix))
        return false
    end

    if RotationPlugin == "VBM" and (RotationAoePreset ~= "" or RotationHoldBuffPreset ~= "" or RotationSingleTargetPreset ~= "") then
        local active = IPC.BossMod.GetActive()
        if active and active ~= "" then
            Echo(string.format("Disable the active BossMod preset before farming..!!"), LogPrefix)
            LogInfo(string.format("%s Disable the active BossMod preset before farming..!!", LogPrefix))
            return false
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
    if not Player or not Player.Job or not GetPlayerPosition() then
        Echo(string.format("Wait for the character to load before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Wait for the character to load before farming..!!", LogPrefix))
        return false
    end

    if IsBoundByDuty() or DFGetQueueState() ~= "None" then
        Echo(string.format("Leave the duty or queue before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Leave the duty or queue before farming..!!", LogPrefix))
        return false
    end

    if HasPlugin("vnavmesh") and (PathIsRunning() or PathfindInProgress()) then
        Echo(string.format("Stop the existing vnavmesh path before farming..!!"), LogPrefix)
        LogInfo(string.format("%s Stop the existing vnavmesh path before farming..!!", LogPrefix))
        return false
    end

    return true
end

function PrepareFateFarming()
    if not TravelWithRetry then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    EchoLevel                  = SettingText(EchoLevel):lower()
    ConfigRotationPlugin       = SettingText(ConfigRotationPlugin):lower()
    DodgeConfig                = SettingText(DodgeConfig):lower()
    PercentageToHoldBuff       = tonumber(PercentageToHoldBuff)
    MinTimeLeftToIgnoreFate    = MinFateMinutes * 60
    Forlorns                   = SettingText(Forlorns):lower()
    IgnoreForlorns             = Forlorns == "none"
    IgnoreBigForlornOnly       = Forlorns == "small"
    EnableChangeInstance       = EnableChangeInstance and not CompanionScriptMode
    RotationSingleTargetPreset = SettingText(RotationSingleTargetPreset)
    RotationAoePreset          = SettingText(RotationAoePreset)
    RotationHoldBuffPreset     = SettingText(RotationHoldBuffPreset)

    if not PercentageToHoldBuff or PercentageToHoldBuff < 0 or PercentageToHoldBuff > 100 or PercentageToHoldBuff % 1 ~= 0 then
        Echo(string.format("Set Hold Buff Rotation to a whole percentage from 0 to 100..!!"), LogPrefix)
        LogInfo(string.format("%s Set Hold Buff Rotation to a whole percentage from 0 to 100..!!", LogPrefix))
        return false
    end

    if not EnableCollection or not EnableCollection:match("%S") then
        Echo(string.format("Set EnableCollection to a plugin collection name..!!"), LogPrefix)
        LogInfo(string.format("%s Set EnableCollection to a plugin collection name..!!", LogPrefix))
        return false
    end

    if not CanStartFarming() then
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not CanStartFarming() then
        return false
    end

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

    -- Override if RotationPlugin already uses a dodging plugin
    if RotationPlugin == "BMR" then
        DodgingPlugin = "BMR"
    elseif RotationPlugin == "VBM" then
        DodgingPlugin = "VBM"
    end

    if RotationPlugin == "RSR" and not WaitForIpc(RotationStatus, { "bool" }, LoadTimeout) then
        Echo(string.format("RotationSolver IPC did not load with %s..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s RotationSolver IPC did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    if DodgingPlugin == "BMR" and not WaitForIpc(BossNavigation, { "bool" }, LoadTimeout) then
        Echo(string.format("BossModReborn IPC did not load with %s..!!", EnableCollection), LogPrefix)
        LogInfo(string.format("%s BossModReborn IPC did not load with %s..!!", LogPrefix, EnableCollection))
        return false
    end

    if not CanStartCombat() then
        return false
    end

    -- Final warning if no dodging plugin is active
    if DodgingPlugin == "None" then
        Echo(string.format("Warning: you do not have an AI dodging plugin configured, so your character will stand in AOEs. Please install either Veyn's BossMod or BossMod Reborn..!!"), LogPrefix)
        LogInfo(string.format("%s Warning: you do not have an AI dodging plugin configured, so your character will stand in AOEs. Please install either Veyn's BossMod or BossMod Reborn..!!", LogPrefix))
    end

    if Retainers and not HasPlugin("AutoRetainer") then
        Retainers = false
        Echo(string.format("Warning: you have enabled the feature to process retainers, but you do not have AutoRetainer installed..!!"), LogPrefix)
        LogInfo(string.format("%s Warning: you have enabled the feature to process retainers, but you do not have AutoRetainer installed..!!", LogPrefix))
    end

    if ShouldGrandCompanyTurnIn and not HasPlugin("AutoRetainer") then
        ShouldGrandCompanyTurnIn = false
        Echo(string.format("Warning: you have enabled the feature to process GC turn ins, but you do not have AutoRetainer installed..!!"), LogPrefix)
        LogInfo(string.format("%s Warning: you have enabled the feature to process GC turn ins, but you do not have AutoRetainer installed..!!", LogPrefix))
    end

    return true
end

-----------------
--    Utils    --
-----------------

function MySplit(inputstr)
    for str in string.gmatch(inputstr, "[^%.]+") do
        return str
    end
end

function LoadType(typePath)
    local assembly = MySplit(typePath)
    luanet.load_assembly(assembly)
    return luanet.import_type(typePath)
end

EntityWrapper = LoadType("SomethingNeedDoing.LuaMacro.Wrappers.EntityWrapper")

function GetBuddyTimeRemaining()
    return Instances.Buddy.CompanionInfo.TimeLeft
end

function SetMapFlag(zoneId, position)
    LogInfo(string.format("%s Setting map flag to zone #%s, (X: %s, %s )..!!", LogPrefix, zoneId, position.X, position.Z))
    Instances.Map.Flag:SetFlagMapMarker(zoneId, position.X, position.Z)
end

function GetZoneInstance()
    return InstancedContent.PublicInstance.InstanceId
end

function AttemptToTargetClosestFateEnemy()
    -- Svc.Targets.Target = Svc.Objects.OrderBy(DistanceToObject).FirstOrDefault(o => o.IsTargetable && o.IsHostile() && !o.IsDead && (distance == 0 || DistanceToObject(o) <= distance) && o.Struct()->FateId > 0);
    local closestTarget = nil
    local closestTargetDistance = math.maxinteger
    for i = 0, Svc.Objects.Length-1 do
        local obj = Svc.Objects[i]
        if obj ~= nil and obj.IsTargetable and obj:IsHostile() and not obj.IsDead and EntityWrapper(obj).FateId > 0 then
                local dist = DistanceToPosition(obj.Position)
                if dist < closestTargetDistance then
                    closestTargetDistance = dist
                    closestTarget = obj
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
    -- LogInfo(string.format("%s Move to Target Hit Box..!!", LogPrefix))
    if Svc.Targets.Target == nil then
        return
    end
    local playerPos = GetPlayerPosition()
    if not playerPos or not Entity.Target then
        return
    end
    local targetPos = Entity.Target.Position
    local distance = FateTargetDistance()
    if distance == 0 then
        return
    end
    local desiredRange = math.max(0.1, GetTargetHitboxRadius() + GetPlayerHitboxRadius() + MaxDistance)
    local stopTolerance = 0.15
    if distance <= (desiredRange + stopTolerance) then
        return
    end
    local dir = Normalize(playerPos - targetPos)
    if dir:Length() == 0 then
        return
    end
    local ideal = targetPos + (dir * desiredRange)
    local newPos = QueryMeshPointOnFloor(ideal.X, ideal.Y, ideal.Z, false, 1.5) or ideal
    MoveToPosition(newPos, false)
end

-----------------
--    FATEs    --
-----------------

function IsCollectionsFate(fateName)
    for i, collectionsFate in ipairs(SelectedZone.fatesList.collectionsFates) do
        if collectionsFate.fateName == fateName then
            return true
        end
    end
    return false
end

function IsBossFate(fate)
    return fate.IconId == 60722
end

function IsOtherNpcFate(fateName)
    for i, otherNpcFate in ipairs(SelectedZone.fatesList.otherNpcFates) do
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
    for i, specialFate in ipairs(SelectedZone.fatesList.specialFates) do
        if specialFate == fateName then
            return true
        end
    end
end

function IsBlacklistedFate(fateName)
    for i, blacklistedFate in ipairs(SelectedZone.fatesList.blacklistedFates) do
        if blacklistedFate == fateName then
            return true
        end
    end
    if not JoinCollectionsFates then
        for i, collectionsFate in ipairs(SelectedZone.fatesList.collectionsFates) do
            if collectionsFate.fateName == fateName then
                return true
            end
        end
    end
    return false
end

function GetFateNpcName(fateName)
    for i, fate in ipairs(SelectedZone.fatesList.otherNpcFates) do
        if fate.fateName == fateName then
            return fate.npcName
        end
    end
    for i, fate in ipairs(SelectedZone.fatesList.collectionsFates) do
        if fate.fateName == fateName then
            return fate.npcName
        end
    end
end

function IsFateActive(fate)
    if not fate or fate.State == nil then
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
    for i = 0, activeFates.Count-1 do
        if activeFates[i].InFate == true and IsFateActive(activeFates[i]) then
            return true
        end
    end
    return false
end

function SelectNextZone()
    local nextZone = nil
    local nextZoneId = Svc.ClientState.TerritoryType

    for i, zone in ipairs(FatesData) do
        if nextZoneId == zone.zoneId then
            nextZone = zone
        end
    end
    if nextZone == nil then
        Echo(string.format("Current zone is only partially supported. No data on npc fates..!!"), LogPrefix)
        LogInfo(string.format("%s Current zone is only partially supported. No data on npc fates..!!", LogPrefix))
        nextZone = {
            zoneName = "",
            zoneId = nextZoneId,
            fatesList = {
                collectionsFates = {},
                otherNpcFates = {},
                bossFates = {},
                blacklistedFates = {},
                fatesWithContinuations = {}
            }
        }
    end

    nextZone.zoneName = nextZone.zoneName
    nextZone.aetheryteList = {}
    local aetherytes = GetAetherytesInZone(nextZone.zoneId)
    for _, aetheryte in ipairs(aetherytes) do
        local aetherytePos = Instances.Telepo:GetAetherytePosition(aetheryte.AetheryteId)
        local aetheryteTable = {
            aetheryteName = FateAetheryteName(aetheryte),
            aetheryteId = aetheryte.AetheryteId,
            position = aetherytePos,
            aetheryteObj = aetheryte
        }
        table.insert(nextZone.aetheryteList, aetheryteTable)
    end

    if nextZone.flying == nil then
        nextZone.flying = true
    end

    return nextZone
end

function BuildFateTable(fateObj)
    LogInfo(string.format("%s Enter->BuildFateTable..!!", LogPrefix))
    local fateTable = {
        fateObject = fateObj,
        fateId = fateObj.Id,
        fateName = fateObj.Name,
        duration = fateObj.Duration,
        startTime = fateObj.StartTimeEpoch,
        position = fateObj.Location,
        isBonusFate = fateObj.IsBonus,
    }

    fateTable.npcName = GetFateNpcName(fateTable.fateName)

    local currentTime = EorzeaTimeToUnixTime(Instances.Framework.EorzeaTime)
    if fateTable.startTime == 0 then
        fateTable.timeLeft = 900
    else
        fateTable.timeElapsed = currentTime - fateTable.startTime
        fateTable.timeLeft = fateTable.duration - fateTable.timeElapsed
    end

    fateTable.isCollectionsFate = IsCollectionsFate(fateTable.fateName)
    fateTable.isBossFate = IsBossFate(fateTable.fateObject)
    fateTable.isOtherNpcFate = IsOtherNpcFate(fateTable.fateName)
    fateTable.isSpecialFate = IsSpecialFate(fateTable.fateName)
    fateTable.isBlacklistedFate = IsBlacklistedFate(fateTable.fateName)

    fateTable.continuationIsBoss = false
    fateTable.hasContinuation = false
    for _, continuationFate in ipairs(SelectedZone.fatesList.fatesWithContinuations) do
        if fateTable.fateName == continuationFate.fateName then
            fateTable.hasContinuation = true
            fateTable.continuationIsBoss = continuationFate.continuationIsBoss
        end
    end

    return fateTable
end

--[[
    Selects the better fate based on the priority order defined in FatePriority.
    Default Priority order is "DistanceTeleport" -> "Progress" -> "Bonus" -> "TimeLeft" -> "Distance"
]]

function SelectNextFateHelper(tempFate, nextFate)
    if nextFate == nil then
        LogInfo(string.format("%s nextFate is nil..!!", LogPrefix))
        return tempFate
    elseif BonusFatesOnly then
        LogInfo(string.format("%s only doing bonus fates..!!", LogPrefix))
        -- Check if WaitForBonusIfBonusBuff is true, and have eithe buff, then set BonusFatesOnlyTemp to true
        if not tempFate.isBonusFate and nextFate ~= nil and nextFate.isBonusFate then
            return nextFate
        elseif tempFate.isBonusFate and (nextFate == nil or not nextFate.isBonusFate) then
            return tempFate
        elseif not tempFate.isBonusFate and (nextFate == nil or not nextFate.isBonusFate) then
            return nil
        end
        -- if both are bonus fates, go through the regular fate selection process
    end

    if tempFate.timeLeft < MinTimeLeftToIgnoreFate or tempFate.fateObject.Progress > CompletionToIgnoreFate then
        LogInfo(string.format("%s Ignoring fate #%s due to insufficient time or high completion..!!", LogPrefix, tempFate.fateId))
        return nextFate
    elseif nextFate == nil then
        LogInfo(string.format("%s Selecting #%s because no other options so far..!!", LogPrefix, tempFate.fateId))
        return tempFate
    elseif nextFate.timeLeft < MinTimeLeftToIgnoreFate or nextFate.fateObject.Progress > CompletionToIgnoreFate then
        LogInfo(string.format("%s Ignoring fate #%s due to insufficient time or high completion..!!", LogPrefix, nextFate.fateId))
        return tempFate
    end

    -- Evaluate based on priority (Loop through list return first non-equal priority)
    for _, criteria in ipairs(FatePriority) do
        if criteria == "Progress" then
            LogInfo(string.format("%s Comparing progress: %s vs %s..!!", LogPrefix, tempFate.fateObject.Progress, nextFate.fateObject.Progress))
            if tempFate.fateObject.Progress > nextFate.fateObject.Progress then
                return tempFate
            end
            if tempFate.fateObject.Progress < nextFate.fateObject.Progress then
                return nextFate
            end
        elseif criteria == "Bonus" then
            LogInfo(string.format("%s Checking bonus status: %s vs %s..!!", LogPrefix, tostring(tempFate.isBonusFate), tostring(nextFate.isBonusFate)))
            if tempFate.isBonusFate and not nextFate.isBonusFate then
                return tempFate
            end
            if nextFate.isBonusFate and not tempFate.isBonusFate then
                return nextFate
            end
        elseif criteria == "TimeLeft" then
            LogInfo(string.format("%s Comparing time left: %s vs %s..!!", LogPrefix, tempFate.timeLeft, nextFate.timeLeft))
            if tempFate.timeLeft > nextFate.timeLeft then
                return tempFate
            end
            if tempFate.timeLeft < nextFate.timeLeft then
                return nextFate
            end
        elseif criteria == "Distance" then
            local tempDist = DistanceToPosition(tempFate.position)
            local nextDist = DistanceToPosition(nextFate.position)
            LogInfo(string.format("%s Comparing distance: %s vs %s..!!", LogPrefix, tempDist, nextDist))
            if tempDist < nextDist then
                return tempFate
            end
            if tempDist > nextDist then
                return nextFate
            end
        elseif criteria == "DistanceTeleport" then
            local tempDist = GetDistanceToPointWithAetheryteTravel(tempFate.position)
            local nextDist = GetDistanceToPointWithAetheryteTravel(nextFate.position)
            LogInfo(string.format("%s Comparing distance: %s vs %s..!!", LogPrefix, tempDist, nextDist))
            if tempDist < nextDist then
                return tempFate
            end
            if tempDist > nextDist then
                return nextFate
            end
        end
    end

    -- Fallback: Select fate with the lower ID
    LogInfo(string.format("%s Selecting lower ID fate: %s vs %s..!!", LogPrefix, tempFate.fateId, nextFate.fateId))
    return (tempFate.fateId < nextFate.fateId) and tempFate or nextFate
end

-- Gets the Location of the next Fate. Prioritizes anything with progress above 0, then by shortest time left
function SelectNextFate()
    local fates = Fates.GetActiveFates()
    if fates == nil then
        return
    end

    local nextFate = nil
    for i = 0, fates.Count-1 do
        LogInfo(string.format("%s Building fate table..!!", LogPrefix))
        local tempFate = BuildFateTable(fates[i])
        LogInfo(string.format("%s Considering fate #%s %s..!!", LogPrefix, tempFate.fateId, tempFate.fateName))
        LogInfo(string.format("%s Time left on fate #:%s: %smin, %ss..!!", LogPrefix, tempFate.fateId, math.floor(tempFate.timeLeft//60), math.floor(tempFate.timeLeft%60)))

        if tempFate.fateObject.Progress ~= nil and tempFate.position and not (tempFate.position.X == 0 and tempFate.position.Z == 0) then -- sometimes game doesnt send the correct coords
            if not tempFate.isBlacklistedFate then -- check fate is not blacklisted for any reason
                if tempFate.isBossFate then
                    LogInfo(string.format("%s Is a boss fate..!!", LogPrefix))
                    if (tempFate.isSpecialFate and tempFate.fateObject.Progress >= CompletionToJoinSpecialBossFates) or (not tempFate.isSpecialFate and tempFate.fateObject.Progress >= CompletionToJoinBossFate) then
                        nextFate = SelectNextFateHelper(tempFate, nextFate)
                    else
                        LogInfo(string.format("%s Skipping fate #%s %s due to boss fate with not enough progress..!!", LogPrefix, tempFate.fateId, tempFate.fateName))
                    end
                elseif (tempFate.isOtherNpcFate or tempFate.isCollectionsFate) and tempFate.startTime == 0 then
                    LogInfo(string.format("%s Is not an npc or collections fate..!!", LogPrefix))
                    if nextFate == nil then -- pick this if theres nothing else
                        LogInfo(string.format("%s Selecting this fate because there's nothing else so far..!!", LogPrefix))
                        nextFate = tempFate
                    elseif tempFate.isBonusFate then
                        LogInfo(string.format("%s tempFate.isBonusFate..!!", LogPrefix))
                        nextFate = SelectNextFateHelper(tempFate, nextFate)
                    elseif nextFate.startTime == 0 then -- both fates are unopened npc fates
                        LogInfo(string.format("%s Both fates are unopened npc fates..!!", LogPrefix))
                        nextFate = SelectNextFateHelper(tempFate, nextFate)
                    else
                        LogInfo(string.format("%s else..!!", LogPrefix))
                    end
                elseif tempFate.duration ~= 0 then -- else is normal fate. avoid unlisted talk to npc fates
                    LogInfo(string.format("%s Normal fate..!!", LogPrefix))
                    nextFate = SelectNextFateHelper(tempFate, nextFate)
                else
                    LogInfo(string.format("%s Fate duration was zero..!!", LogPrefix))
                end
                LogInfo(string.format("%s Finished considering fate #%s %s..!!", LogPrefix, tempFate.fateId, tempFate.fateName))
            else
                LogInfo(string.format("%s Skipping fate #%s %s due to blacklist..!!", LogPrefix, tempFate.fateId, tempFate.fateName))
            end
        else
            LogInfo(string.format("%s Missing FATE progress or coordinates..!!", LogPrefix))
        end
    end

    LogInfo(string.format("%s Finished considering all fates..!!", LogPrefix))
    if nextFate == nil then
        if EchoLevel == "all" then
            Echo(string.format("No eligible fates found..!!"), LogPrefix)
            LogInfo(string.format("%s No eligible fates found..!!", LogPrefix))
        end
    else
        LogInfo(string.format("%s Final selected fate #%s %s..!!", LogPrefix, nextFate.fateId, nextFate.fateName))
    end
    Wait(SelectionDelay)
    return nextFate
end

function AcceptNPCFateOrRejectOtherYesno()
    if IsAddonReady("SelectYesno") then
        local dialogBox = GetNodeText("SelectYesno", 1, 2)
        if dialogBox == "" then
            return
        end
        if dialogBox:find("The recommended level for this FATE is") then
            Execute("/callback SelectYesno true 0") -- accept fate
        else
            Execute("/callback SelectYesno true 1") -- decline all other boxes
        end
    end
end

----------------
--    Move    --
----------------

function StartFatePath(command)
    if not PathIsRunning() and not PathfindInProgress() then
        PathStarted = true
        Execute(command)
    end
end

function MoveToPosition(position, fly)
    if not PathIsRunning() and not PathfindInProgress() then
        PathStarted = true
        PathfindAndMoveTo(position.X, position.Y, position.Z, fly)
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
    if Entity.Target then
        return GetDistanceToPointFlat(Entity.Target.Position)
    else
        return math.maxinteger
    end
end

function GetDistanceToPointFlat(vec3)
    return DistanceBetweenFlat(GetPlayerPosition(), vec3)
end

function DistanceBetweenFlat(pos1, pos2)
    local dx = pos1.X - pos2.X
    local dz = pos1.Z - pos2.Z
    return math.sqrt(dx * dx + dz * dz)
end

function RandomAdjustCoordinates(position, maxDistance)
    local angle = math.random() * 2 * math.pi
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
    local name = aetheryte.AetheryteData.Value.PlaceName.Value.Name:GetText()
    if name == nil then
        return ""
    else
        return name
    end
end

function DistanceFromClosestAetheryteToPoint(vec3, teleportTimePenalty)
    local closestAetheryte = nil
    local closestTravelDistance = math.maxinteger
    for _, aetheryte in ipairs(SelectedZone.aetheryteList) do
        local distanceAetheryteToFate = DistanceBetweenPositions(aetheryte.position, vec3)
        local comparisonDistance = distanceAetheryteToFate + teleportTimePenalty
        LogInfo(string.format("%s Distance via %s adjusted for tp penalty is %s..!!", LogPrefix, aetheryte.aetheryteName, tostring(comparisonDistance)))

        if comparisonDistance < closestTravelDistance then
            LogInfo(string.format("%s Updating closest aetheryte to %s..!!", LogPrefix, aetheryte.aetheryteName))
            closestTravelDistance = comparisonDistance
            closestAetheryte = aetheryte
        end
    end

    return closestTravelDistance
end

function GetDistanceToPointWithAetheryteTravel(vec3)
    -- Get the direct flight distance (no aetheryte)
    local directFlightDistance = DistanceToPosition(vec3)
    LogInfo(string.format("%s Direct flight distance is: %s..!!", LogPrefix, directFlightDistance))

    -- Get the distance to the closest aetheryte, including teleportation penalty
    local distanceToAetheryte = DistanceFromClosestAetheryteToPoint(vec3, 200)
    LogInfo(string.format("%s Distance via closest Aetheryte is: %s..!!", LogPrefix, (distanceToAetheryte or "nil")))

    -- Return the minimum distance, either via direct flight or via the closest aetheryte travel
    if distanceToAetheryte == nil then
        return directFlightDistance
    else
        return math.min(directFlightDistance, distanceToAetheryte)
    end
end

function GetClosestAetheryte(position, teleportTimePenalty)
    local closestAetheryte = nil
    local closestTravelDistance = math.maxinteger
    for _, aetheryte in ipairs(SelectedZone.aetheryteList) do
        LogInfo(string.format("%s Considering aetheryte %s..!!", LogPrefix, aetheryte.aetheryteName))
        local distanceAetheryteToFate = DistanceBetweenPositions(aetheryte.position, position)
        local comparisonDistance = distanceAetheryteToFate + teleportTimePenalty
        LogInfo(string.format("%s Distance via %s adjusted for tp penalty is %s..!!", LogPrefix, aetheryte.aetheryteName, tostring(comparisonDistance)))

        if comparisonDistance < closestTravelDistance then
            LogInfo(string.format("%s Updating closest aetheryte to %s..!!", LogPrefix, aetheryte.aetheryteName))
            closestTravelDistance = comparisonDistance
            closestAetheryte = aetheryte
        end
    end
    if closestAetheryte ~= nil then
        LogInfo(string.format("%s Final selected aetheryte is: %s..!!", LogPrefix, closestAetheryte.aetheryteName))
    else
        LogInfo(string.format("%s Closest aetheryte is nil..!!", LogPrefix))
    end

    return closestAetheryte
end

function GetClosestAetheryteToPoint(position, teleportTimePenalty)
    local directFlightDistance = DistanceToPosition(position)
    LogInfo(string.format("%s Direct flight distance is: %s..!!", LogPrefix, directFlightDistance))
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
    local aetheryteForClosestFate = GetClosestAetheryteToPoint(nextFate.position, 200)
    if aetheryteForClosestFate ~= nil then
        return TeleportTo(aetheryteForClosestFate.aetheryteName, SelectedZone.zoneId, aetheryteForClosestFate.position)
    end
    return false
end

function AcceptTeleportOfferLocation(destinationAetheryte)
    if IsAddonReady("_NotificationTelepo") then
        local location = GetNodeText("_NotificationTelepo", 3, 4)
        if location ~= "" then
            Execute("/callback _Notification true 0 16 " .. location)
        end
        Wait(TravelPollSeconds)
    end

    if IsAddonReady("SelectYesno") then
        local teleportOfferMessage = GetNodeText("SelectYesno", 1, 2)
        if teleportOfferMessage ~= "" then
            local teleportOfferLocation = teleportOfferMessage:match("Accept Teleport to (.+)%?")
            if teleportOfferLocation ~= nil then
                if string.lower(teleportOfferLocation) == string.lower(destinationAetheryte) then
                    Execute("/callback SelectYesno true 0") -- accept teleport
                    return true
                else
                    LogInfo(string.format("%s Offer for %s and destination %s are not the same. Declining teleport..!!", LogPrefix, teleportOfferLocation, destinationAetheryte))
                end
            end
            if teleportOfferLocation then
                Execute("/callback SelectYesno true 1")
            end
            return
        end
    end
end

function CanContinueFateTravel()
    if StopScript or IsDead() or IsInCombat() then
        return false
    end

    if State == CharacterState.moveToFate and CurrentFate and IsPlayerAvailable() and not IsBetweenAreas() then
        return IsFateActive(CurrentFate.fateObject)
    end

    return true
end

function TravelForFate(destination, arrived, travel)
    StopFatePath()
    local started = os.time()
    local success = TravelWithRetry(destination, arrived, LogPrefix, {
        travel = travel,
        canContinue = CanContinueFateTravel
    })
    if StepDeadline then
        StepDeadline = StepDeadline + (os.time() - started)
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
    HasFlownUpYet = false
    return true
end

function TravelToFateShard(name, zoneId, shard, target)
    local range = DistanceBetweenPositions(shard, target) + 10
    return TravelForFate(name, function()
        return IsInZone(zoneId) and DistanceToPosition(target) <= range
    end, Lifestream)
end

function ChangeInstance()
    if SuccessiveInstanceChanges >= NumberOfInstances then
        if CompanionScriptMode then
            local shouldWaitForBonusBuff = WaitIfBonusBuff and (HasStatusId(1288) or HasStatusId(1289))
            if WaitingForFateRewards == nil and not shouldWaitForBonusBuff then
                StopScript = true
            else
                LogInfo(string.format("%s Waiting for buff or fate rewards..!!", LogPrefix))
                Wait(RetryDelay)
            end
        else
            Wait(IdleDelay)
            SuccessiveInstanceChanges = 0
        end
        return
    end

    Execute("/target aetheryte") -- search for nearby aetheryte
    Wait(ActionDelay)
    if Svc.Targets.Target == nil or GetTargetName() ~= "aetheryte" then -- if no aetheryte within targeting range, teleport to it
        LogInfo(string.format("%s Aetheryte not within targetable range..!!", LogPrefix))
        local closestAetheryte = nil
        local closestAetheryteDistance = math.maxinteger
        for i, aetheryte in ipairs(SelectedZone.aetheryteList) do
            -- GetDistanceToPoint is implemented with raw distance instead of distance squared
            local distanceToAetheryte = DistanceToPosition(aetheryte.position)
            if distanceToAetheryte < closestAetheryteDistance then
                closestAetheryte = aetheryte
                closestAetheryteDistance = distanceToAetheryte
            end
        end
        if closestAetheryte ~= nil then
            TeleportTo(closestAetheryte.aetheryteName, SelectedZone.zoneId, closestAetheryte.position)
        end
        return
    end

    if WaitingForFateRewards ~= nil then
        Wait(IdleDelay)
        return
    end

    if FateTargetDistance() > 10 then
        LogInfo(string.format("%s Targeting aetheryte, but greater than 10 distance..!!", LogPrefix))
        if not (PathfindInProgress() or PathIsRunning()) then
            if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                StartFatePath("/vnav flytarget")
            else
                StartFatePath("/vnav movetarget")
            end
        elseif FateTargetDistance() > 20 and not Svc.Condition[CharacterCondition.mounted] then
            State = CharacterState.mounting
            LogInfo(string.format("%s State Change: Mounting..!!", LogPrefix))
        end
        return
    end

    LogInfo(string.format("%s Within 10 distance..!!", LogPrefix))
    if PathfindInProgress() or PathIsRunning() then
        StopFatePath()
        return
    end

    if Svc.Condition[CharacterCondition.mounted] then
        State = CharacterState.changeInstanceDismount
        LogInfo(string.format("%s State Change: ChangeInstanceDismount..!!", LogPrefix))
        return
    end

    LogInfo(string.format("%s Transferring to next instance..!!", LogPrefix))
    local nextInstance = (GetZoneInstance() % 2) + 1
    local function transferred()
        return IsInZone(SelectedZone.zoneId) and GetZoneInstance() == nextInstance
    end

    if not TravelForFate(tostring(nextInstance), transferred, Lifestream) then
        return
    end
    State = CharacterState.ready
    SuccessiveInstanceChanges = SuccessiveInstanceChanges + 1
    LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
end

function WaitForContinuation()
    if InActiveFate() then
        LogInfo(string.format("%s WaitForContinuation IsInFate..!!", LogPrefix))
        local nextFateId = Fates.GetNearestFate()
        if nextFateId ~= CurrentFate.fateObject then
            CurrentFate = BuildFateTable(nextFateId)
            State = CharacterState.doFate
            LogInfo(string.format("%s State Change: DoFate..!!", LogPrefix))
        end
    elseif os.time() - LastFateEndTime > ContinuationTimeout then
        LogInfo(string.format("%s WaitForContinuation Abort..!!", LogPrefix))
        LogInfo(string.format("%s Over 30s since end of last fate. Giving up on part 2..!!", LogPrefix))
        TurnOffCombatMods()
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
    else
        LogInfo(string.format("%s WaitForContinuation Else..!!", LogPrefix))
        if BossFatesClass ~= nil then
            local currentClass = Player.Job.Id
            LogInfo(string.format("%s WaitForContinuation %s..!!", LogPrefix, CurrentFate.fateName))
            if not Player.IsPlayerOccupied then
                if CurrentFate.continuationIsBoss and currentClass ~= BossFatesClass.classId then
                    LogInfo(string.format("%s WaitForContinuation SwitchToBoss..!!", LogPrefix))
                    SwitchFateJob(BossFatesClass.className)
                elseif not CurrentFate.continuationIsBoss and currentClass ~= MainClass.Id then
                    LogInfo(string.format("%s WaitForContinuation SwitchToMain..!!", LogPrefix))
                    SwitchFateJob(MainClass.Name)
                end
            end
        end

        Wait(TravelPollSeconds)
    end
end

function FlyBackToAetheryte()
    NextFate = SelectNextFate()
    if NextFate ~= nil then
        StopFatePath()
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    end

    local closestAetheryte = GetClosestAetheryte(GetPlayerPosition(), 0)
    if closestAetheryte == nil then
        DownTimeWaitAtNearestAetheryte = false
        State = CharacterState.ready
        Echo(string.format("Could not find aetheryte in the area. Turning off feature to fly back to aetheryte..!!"), LogPrefix)
        LogInfo(string.format("%s Could not find aetheryte in the area. Turning off feature to fly back to aetheryte..!!", LogPrefix))
        return
    end
    -- if you get any sort of error while flying back, then just abort and tp back
    if IsAddonReady("_TextError") and GetNodeText("_TextError", 1) == "Your mount can fly no higher." then
        StopFatePath()
        TeleportTo(closestAetheryte.aetheryteName, SelectedZone.zoneId, closestAetheryte.position)
        return
    end

    Execute("/target aetheryte")

    if Svc.Targets.Target ~= nil and GetTargetName() == "aetheryte" and FateTargetDistance() <= 20 then
        if PathfindInProgress() or PathIsRunning() then
            StopFatePath()
        end

        if Svc.Condition[CharacterCondition.inFlight] then
            Execute("/ac dismount") -- land but dont actually dismount, to avoid running chocobo timer
        elseif Svc.Condition[CharacterCondition.mounted] then
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        else
            if MountToUse == "mount roulette" then
                Execute('/gaction "mount roulette"')
            else
                Execute(string.format('/mount "%s"', MountToUse))
            end
        end
        return
    end

    if not (PathfindInProgress() or PathIsRunning()) then
        if closestAetheryte ~= nil then
            SetMapFlag(SelectedZone.zoneId, closestAetheryte.position)
            MoveToPosition(closestAetheryte.position, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
        end
    end

    if not Svc.Condition[CharacterCondition.mounted] then
        MountForFate()
        return
    end
end

function MoveToRandomNearbySpot(minDist, maxDist)
    local playerPos = GetPlayerPosition()
    local angle = math.random() * 2 * math.pi
    local distance = minDist + math.random() * (maxDist - minDist)
    local dx = math.cos(angle) * distance
    local dz = math.sin(angle) * distance
    local yOffset = 0
    if not HasFlownUpYet then
        -- Always fly upward significantly the first time
        yOffset = 25 + math.random() * 15  -- +25 to +40
        HasFlownUpYet = true
    else
        yOffset = (math.random() * 30) - 15  -- -15 to +15
    end
    if not playerPos then
        return
    end

    local targetPos = playerPos + Vector3(dx, yOffset, dz)
    if not Svc.Condition[CharacterCondition.mounted] then
        MountForFate()
        Wait(MenuDelay)
    end
    MoveToPosition(targetPos, true)
    Echo(string.format("Moving to a random location while waiting..!!"), LogPrefix)
    LogInfo(string.format("%s Moving to a random location while waiting..!!", LogPrefix))
end

function SwitchFateJob(name)
    if not SwitchJob(name, JobTimeout) then
        RunFailed = true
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
    if Svc.Condition[CharacterCondition.mounted] then
        Wait(TravelPollSeconds) -- wait a second to make sure youre firmly on the mount
        State = CharacterState.moveToFate
        LogInfo(string.format("%s State Change: MoveToFate..!!", LogPrefix))
    else
        MountForFate()
    end
end

function DismountForFate()
    if Svc.Condition[CharacterCondition.inFlight] then
        Execute("/ac dismount")

        local now = os.time()
        if now - LastStuckCheckTime > TravelPollSeconds then

            if Svc.Condition[CharacterCondition.inFlight] and DistanceToPosition(LastStuckCheckPosition) < 2 then
                LogInfo(string.format("%s Unable to dismount here. Moving to another spot..!!", LogPrefix))
                local random = RandomAdjustCoordinates(GetPlayerPosition(), 10)
                local nearestFloor = QueryMeshPointOnFloor(random.X, random.Y, random.Z, true, 100)
                if nearestFloor ~= nil then
                    MoveToPosition(nearestFloor, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
                    Wait(TravelPollSeconds)
                end
            end

            LastStuckCheckTime = now
            LastStuckCheckPosition = GetPlayerPosition()
        end
    elseif Svc.Condition[CharacterCondition.mounted] then
        Execute("/ac dismount")
    end
end

function MiddleOfFateDismount()
    if not IsFateActive(CurrentFate.fateObject) then
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    end

    if Svc.Targets.Target ~= nil then
        if FateTargetDistance() > (MaxDistance + GetTargetHitboxRadius() + 5) then
            if not (PathfindInProgress() or PathIsRunning()) then
                LogDebug(string.format("%s Approaching the target before dismounting..!!", LogPrefix))
                if Svc.Condition[CharacterCondition.inFlight] then
                    StartFatePath("/vnav flytarget")
                else
                    StartFatePath("/vnav movetarget")
                end
            end
        else
            if Svc.Condition[CharacterCondition.mounted] then
                LogInfo(string.format("%s MiddleOfFateDismount DismountForFate()..!!", LogPrefix))
                DismountForFate()
            else
                StopFatePath()
                State = CharacterState.doFate
                LogInfo(string.format("%s State Change: DoFate..!!", LogPrefix))
            end
        end
    else
        AttemptToTargetClosestFateEnemy()
    end
end

function NpcDismount()
    if Svc.Condition[CharacterCondition.mounted] then
        DismountForFate()
    else
        State = CharacterState.interactWithNpc
        LogInfo(string.format("%s State Change: InteractWithFateNpc..!!", LogPrefix))
    end
end

function ChangeInstanceDismount()
    if Svc.Condition[CharacterCondition.mounted] then
        DismountForFate()
    else
        State = CharacterState.changingInstances
        LogInfo(string.format("%s State Change: ChangingInstance..!!", LogPrefix))
    end
end

-- Paths to the Fate NPC Starter
function MoveToNPC()
    Execute("/target " .. CurrentFate.npcName)
    if Svc.Targets.Target ~= nil and GetTargetName() == CurrentFate.npcName then
        if FateTargetDistance() > 5 then
            StartFatePath("/vnav movetarget")
        end
    end
end

-- Paths to the Fate. CurrentFate is set here to allow MovetoFate to change its mind,
-- so CurrentFate is possibly nil.
function MoveToFate()
    SuccessiveInstanceChanges = 0

    if not Player.Available then
        return
    end

    if CurrentFate ~= nil and not IsFateActive(CurrentFate.fateObject) then
        LogInfo(string.format("%s Next Fate is dead, selecting new Fate..!!", LogPrefix))
        StopFatePath()
        MovingAnnouncementLock = false
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    end

    NextFate = SelectNextFate()
    if NextFate == nil then -- when moving to next fate, CurrentFate == NextFate
        StopFatePath()
        MovingAnnouncementLock = false
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    elseif CurrentFate == nil or NextFate.fateId ~= CurrentFate.fateId then
        StopFatePath()
        CurrentFate = NextFate
        SetMapFlag(SelectedZone.zoneId, CurrentFate.position)
        return
    end

    -- change to secondary class if its a boss fate
    if BossFatesClass ~= nil then
        local currentClass = Player.Job.Id
        if CurrentFate.isBossFate and currentClass ~= BossFatesClass.classId then
            SwitchFateJob(BossFatesClass.className)
            return
        elseif not CurrentFate.isBossFate and currentClass ~= MainClass.Id then
            SwitchFateJob(MainClass.Name)
            return
        end
    end

    -- upon approaching fate, pick a target and switch to pathing towards target
    if DistanceToPosition(CurrentFate.position) < 60 then
        if Svc.Targets.Target ~= nil then
            LogInfo(string.format("%s Found FATE target, immediate rerouting..!!", LogPrefix))
            Wait(TargetDelay)
            MoveToTargetHitbox()
            if CurrentFate.isOtherNpcFate or CurrentFate.isCollectionsFate then
                State = CharacterState.interactWithNpc
                LogInfo(string.format("%s State Change: Interact with npc..!!", LogPrefix))
            else
                State = CharacterState.MiddleOfFateDismount
                LogInfo(string.format("%s State Change: MiddleOfFateDismount..!!", LogPrefix))
            end
            return
        else
            if (CurrentFate.isOtherNpcFate or CurrentFate.isCollectionsFate) and not InActiveFate() then
                Execute("/target " .. CurrentFate.npcName)
            else
                AttemptToTargetClosestFateEnemy()
            end
            Wait(ActionDelay) -- give it a moment to make sure the target sticks
            return
        end
    end

    -- check for stuck
    if (PathIsRunning() or PathfindInProgress()) and Svc.Condition[CharacterCondition.mounted] then
        local now = os.time()
        if now - LastStuckCheckTime > StuckCheckSeconds then

            if DistanceToPosition(LastStuckCheckPosition) < 3 then
                StopFatePath()
                Wait(TravelPollSeconds)
                LogInfo(string.format("%s Antistuck..!!", LogPrefix))
                local position = GetPlayerPosition()
                if position then
                    MoveToPosition(position + Vector3(0, 10, 0), Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
                end -- fly up 10 then try again
            end

            LastStuckCheckTime = now
            LastStuckCheckPosition = GetPlayerPosition()
        end
        return
    end

    if not MovingAnnouncementLock then
        MovingAnnouncementLock = true
        if EchoLevel == "all" then
            Echo(string.format("Moving to fate #%s %s..!!", CurrentFate.fateId, CurrentFate.fateName), LogPrefix)
            LogInfo(string.format("%s Moving to fate #%s %s..!!", LogPrefix, CurrentFate.fateId, CurrentFate.fateName))
        end
    end

    if TeleportToClosestAetheryteToFate(CurrentFate) then
        LogInfo(string.format("%s Executed teleport to closer aetheryte..!!", LogPrefix))
        return
    end

    if not CanContinueFateTravel() then
        return
    end

    local nearestFloor = CurrentFate.position
    if not (CurrentFate.isCollectionsFate or CurrentFate.isOtherNpcFate) then
        nearestFloor = RandomAdjustCoordinates(CurrentFate.position, 10)
    end

    if DistanceToPosition(nearestFloor) > 5 then
        if not Svc.Condition[CharacterCondition.mounted] then
            State = CharacterState.mounting
            LogInfo(string.format("%s State Change: Mounting..!!", LogPrefix))
            return
        elseif not PathfindInProgress() and not PathIsRunning() then
            if Player.CanFly and SelectedZone.flying then
                StartFatePath("/vnav flyflag")
            else
                StartFatePath("/vnav moveflag")
            end
        end
    else
        State = CharacterState.MiddleOfFateDismount
    end
end

function InteractWithFateNpc()
    if InActiveFate() or CurrentFate.startTime > 0 then
        StopFatePath()
        State = CharacterState.doFate
        LogInfo(string.format("%s State Change: DoFate..!!", LogPrefix))
        Wait(TravelPollSeconds) -- give the fate a second to register before dofate and lsync
    elseif not IsFateActive(CurrentFate.fateObject) then
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
    elseif PathfindInProgress() or PathIsRunning() then
        if Svc.Targets.Target ~= nil and GetTargetName() == CurrentFate.npcName and FateTargetDistance() < (5*math.random()) then
            StopFatePath()
        end
        return
    else
        -- if target is already selected earlier during pathing, avoids having to target and move again
        if (Svc.Targets.Target == nil or GetTargetName() ~= CurrentFate.npcName) then
            Execute("/target " .. CurrentFate.npcName)
            return
        end

        if Svc.Condition[CharacterCondition.mounted] then
            State = CharacterState.npcDismount
            LogInfo(string.format("%s State Change: NPCDismount..!!", LogPrefix))
            return
        end

        if DistanceToPosition(Entity.Target.Position) > 5 then
            MoveToNPC()
            return
        end

        if IsAddonReady("SelectYesno") then
            AcceptNPCFateOrRejectOtherYesno()
        elseif not Svc.Condition[OccupiedDuringInteraction] then
            Execute("/interact")
        end
    end
end

function CollectionsFateTurnIn()
    AcceptNPCFateOrRejectOtherYesno()

    if CurrentFate ~= nil and not IsFateActive(CurrentFate.fateObject) then
        CurrentFate = nil
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    end

    if (Svc.Targets.Target == nil or GetTargetName() ~= CurrentFate.npcName) then
        TurnOffCombatMods()
        Execute("/target " .. CurrentFate.npcName)
        Wait(TravelPollSeconds)

        -- if too far from npc to target, then head towards center of fate
        if (Svc.Targets.Target == nil or GetTargetName() ~= CurrentFate.npcName and CurrentFate.fateObject.Progress ~= nil and CurrentFate.fateObject.Progress < 100) then
            if not PathfindInProgress() and not PathIsRunning() then
                MoveToPosition(CurrentFate.position, false)
            end
        else
            StopFatePath()
        end
        return
    end

    if FateTargetDistance() > 5 then
        if not (PathfindInProgress() or PathIsRunning()) then
            MoveToNPC()
        end
    else
        if GetItemCount(CurrentFate.fateObject.EventItem) >= 7 then
            GotCollectionsFullCredit = true
        end

        StopFatePath()
        Execute("/interact")
        Wait(RetryDelay)

        if CurrentFate.fateObject.Progress < 100 then
            if not TurnOnCombatMods() then
                return
            end
            State = CharacterState.doFate
            LogInfo(string.format("%s State Change: DoFate..!!", LogPrefix))
        else
            if GotCollectionsFullCredit then
                GotCollectionsFullCredit = false
                State = CharacterState.unexpectedCombat
                LogInfo(string.format("%s State Change: UnexpectedCombat..!!", LogPrefix))
            end
        end

        if CurrentFate ~= nil and CurrentFate.npcName ~= nil and GetTargetName() == CurrentFate.npcName then
            LogInfo(string.format("%s Attempting to clear target..!!", LogPrefix))
            ClearTarget()
            Wait(TravelPollSeconds)
        end
    end
    GotCollectionsFullCredit = false
end

------------------
--    Combat    --
------------------

function SummonChocobo()
    if Svc.Condition[CharacterCondition.mounted] then
        DismountForFate()
        return
    end

    if ShouldSummonChocobo and GetBuddyTimeRemaining() <= ResummonChocoboTimeLeft then
        if GetItemCount(4868) > 0 then
            Execute("/item Gysahl Greens")
            Wait(RetryDelay)
            Execute('/cac "' .. ChocoboStance .. ' stance"')
        elseif ShouldAutoBuyGysahlGreens then
            State = CharacterState.autoBuyGysahlGreens
            LogInfo(string.format("%s State Change: AutoBuyGysahlGreens..!!", LogPrefix))
            return
        end
    end
    State = CharacterState.ready
    LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
end

function AutoBuyGysahlGreens()
    if GetItemCount(4868) > 0 then -- dont need to buy
        if IsAddonReady("Shop") then
            Execute("/callback Shop true -1")
        elseif Svc.ClientState.TerritoryType == SelectedZone.zoneId then
            Execute("/item Gysahl Greens")
        else
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: ready..!!", LogPrefix))
        end
        return
    else
        if Svc.ClientState.TerritoryType ~=  129 then
            StopFatePath()
            TeleportTo("Limsa Lominsa Lower Decks", 129)
            return
        else
            local gysahlGreensVendor = { position = Vector3(-62.1, 18.0, 9.4), npcName = "Bango Zango" }
            if DistanceToPosition(gysahlGreensVendor.position) > 5 then
                if not (PathIsRunning() or PathfindInProgress()) then
                    MoveToPosition(gysahlGreensVendor.position, false)
                end
            elseif Svc.Targets.Target ~= nil and GetTargetName() == gysahlGreensVendor.npcName then
                StopFatePath()
                if IsAddonReady("SelectYesno") then
                    Execute("/callback SelectYesno true 0")
                elseif IsAddonReady("SelectIconString") then
                    Execute("/callback SelectIconString true 0")
                    return
                elseif IsAddonReady("Shop") then
                    Execute("/callback Shop true 0 5 99")
                    return
                elseif not Svc.Condition[OccupiedDuringInteraction] then
                    Execute("/interact")
                    Wait(TravelPollSeconds)
                    return
                end
            else
                StopFatePath()
                Execute("/target " .. gysahlGreensVendor.npcName)
            end
        end
    end
end

function GetTargetHitboxRadius()
    if Svc.Targets.Target ~= nil then
        return Svc.Targets.Target.HitboxRadius
    else
        return 0
    end
end

function GetPlayerHitboxRadius()
    if Player and Player.Entity ~= nil then
        return Player.Entity.HitboxRadius
    else
        return 0
    end
end

function ApplyFatePreset(preset)
    if not preset or preset == "" or preset == ActivePreset then
        return
    end

    if RotationPlugin == "BMR" then
        ActivePreset = preset
        Execute(string.format("/bmrai setpresetname %s", preset))
    elseif RotationPlugin == "VBM" then
        ActivePreset = preset
        Execute(string.format("/vbm ar toggle %s", preset))
    end
end

function UpdateFatePreset(progress)
    if not AoesOn then
        ApplyFatePreset(RotationSingleTargetPreset)
    elseif RotationHoldBuffPreset ~= "" and progress and progress >= PercentageToHoldBuff and progress < 100 then
        ApplyFatePreset(RotationHoldBuffPreset)
    elseif RotationAoePreset ~= "" then
        ApplyFatePreset(RotationAoePreset)
    else
        ClearFatePreset()
    end
end

function TurnOnAoes()
    if not AoesOn then
        if RotationPlugin == "RSR" then
            Execute("/rotation off")
            Wait(ActionDelay)
            Execute("/rotation auto LowHp")
            LogInfo(string.format("%s TurnOnAoes /rotation auto LowHP..!!", LogPrefix))

            if PreviousAoE then
                Execute("/rotation Settings AoEType Full")
            end
        end
        AoesOn = true
    end
end

function TurnOffAoes()
    if AoesOn then
        if RotationPlugin == "RSR" then
            if PreviousAoE then
                Execute("/rotation Settings AoEType Cleave")
            end
            Execute("/rotation manual")
            LogInfo(string.format("%s TurnOffAoes /rotation manual..!!", LogPrefix))
        end
        AoesOn = false
    end
end

function SetMaxDistance()
    -- Check if the current job is a melee DPS or tank.
    if Player.Job and (Player.Job.IsMeleeDPS or Player.Job.IsTank) then
        MaxDistance = MeleeDist
        MoveToMob = true
        LogInfo(string.format("%s Setting max distance to %s (melee/tank)..!!", LogPrefix, tostring(MeleeDist)))
    else
        MoveToMob = false
        MaxDistance = RangedDist
        LogInfo(string.format("%s Setting max distance to %s (ranged/caster)..!!", LogPrefix, tostring(RangedDist)))
    end
end

function TurnOnCombatMods(rotationMode)
    if not CombatModsOn then
        if not CanStartCombat() then
            StopScript = true
            RunFailed = true
            return false
        end

        if RotationPlugin == "RSR" and not PreviousAoE then
            PreviousAoE = ReadRotationAoE()
            if not PreviousAoE then
                LogInfo(string.format("%s Could not read the saved RotationSolver AoE mode. Leaving it unchanged..!!", LogPrefix))
            end
        end

        CombatModsOn = true
        -- turn on RSR in case you have the RSR 30 second out of combat timer set
        if RotationPlugin == "RSR" then
            if rotationMode == "manual" then
                Execute("/rotation manual")
                LogInfo(string.format("%s TurnOnCombatMods /rotation manual..!!", LogPrefix))
            else
                Execute("/rotation auto LowHP")
                AoesOn = true
                if PreviousAoE then
                    Execute("/rotation Settings AoEType Full")
                end
                LogInfo(string.format("%s TurnOnCombatMods /rotation auto LowHP..!!", LogPrefix))
            end
        elseif RotationPlugin == "BMR" or RotationPlugin == "VBM" then
            AoesOn = true
            if State ~= CharacterState.doFate then
                ApplyFatePreset(RotationAoePreset)
            end
        elseif RotationPlugin == "Wrath" then
            Execute("/wrath auto on")
        end

        if not AiDodgingOn and DodgingPlugin ~= "None" then
            SetMaxDistance()
            AiDodgingOn = true

            if DodgingPlugin == "BMR" then
                Execute("/bmrai on")
                Execute("/bmrai followtarget on") -- overrides navmesh path and runs into walls sometimes
                Execute("/bmrai followcombat on")
                Execute("/bmrai maxdistancetarget " .. MaxDistance)
                if MoveToMob == true then
                    Execute("/bmrai followoutofcombat on")
                end
            elseif DodgingPlugin == "VBM" then
                Execute("/vbmai on")
                Execute("/vbmai followtarget on") -- overrides navmesh path and runs into walls sometimes
                Execute("/vbmai followcombat on")
                Execute("/vbmai maxdistancetarget " .. MaxDistance)
                if MoveToMob == true then
                    Execute("/vbmai followoutofcombat on")
                end
                if RotationPlugin ~= "VBM" then
                    Execute("/vbmai ForbidActions on") -- This Disables VBM AI Auto-Target
                end
            end
        end
    end

    return true
end

function TurnOffCombatMods()
    if CombatModsOn then
        LogInfo(string.format("%s Turning off combat mods..!!", LogPrefix))
        CombatModsOn = false

        if RotationPlugin == "RSR" then
            Execute("/rotation off")
            LogInfo(string.format("%s TurnOffCombatMods /rotation off..!!", LogPrefix))
        elseif RotationPlugin == "BMR" or RotationPlugin == "VBM" then
            ClearFatePreset()
        elseif RotationPlugin == "Wrath" then
            Execute("/wrath auto off")
        end

        -- turn off BMR so you dont start following other mobs
        if AiDodgingOn then
            if DodgingPlugin == "BMR" then
                Execute("/bmrai off")
                Execute("/bmrai followtarget off")
                Execute("/bmrai followcombat off")
                if MoveToMob then
                    Execute("/bmrai followoutofcombat off")
                end
            elseif DodgingPlugin == "VBM" then
                Execute("/vbmai off")
                Execute("/vbmai followtarget off")
                Execute("/vbmai followcombat off")
                if MoveToMob then
                    Execute("/vbmai followoutofcombat off")
                end
                if RotationPlugin ~= "VBM" then
                    Execute("/vbmai ForbidActions off") -- This Enables VBM AI Auto-Target
                end
            end
            AiDodgingOn = false
        end
    end
end

function HandleUnexpectedCombat()
    if Svc.Condition[CharacterCondition.mounted] or Svc.Condition[CharacterCondition.inFlight] then
        LogInfo(string.format("%s UnexpectedCombat: Dismounting due to combat..!!", LogPrefix))
        DismountForFate()
        return
    end
    if not TurnOnCombatMods("manual") then
        return
    end

    local nearestFate = Fates.GetNearestFate()
    if InActiveFate() and nearestFate.Progress < 100 then
        CurrentFate = BuildFateTable(nearestFate)
        State = CharacterState.doFate
        LogInfo(string.format("%s State Change: DoFate..!!", LogPrefix))
        return
    elseif not Svc.Condition[CharacterCondition.inCombat] then
        StopFatePath()
        ClearTarget()
        TurnOffCombatMods()
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        local randomWait = (math.floor(math.random()*MaxWait * 1000)/1000) + MinWait -- truncated to 3 decimal places
        Wait(randomWait)
        return
    end

    -- if Svc.Condition[CharacterCondition.mounted] then
    --     if not (PathfindInProgress() or PathIsRunning()) then
    --         MoveToPosition(Svc.ClientState.Location, true)
    --     end
    --     Wait(IdleDelay)
    --     return
    -- end

    -- targets whatever is trying to kill you
    if Svc.Targets.Target == nil then
        Execute("/battletarget")
    end

    -- pathfind closer if enemies are too far
    if Svc.Targets.Target ~= nil then
        if GetDistanceToTargetFlat() > (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius()) then
            if not (PathfindInProgress() or PathIsRunning()) then
                if Player.CanFly and SelectedZone.flying then
                    StartFatePath("/vnav flytarget")
                else
                    MoveToTargetHitbox()
                end
            end
        else
            if PathfindInProgress() or PathIsRunning() then
                StopFatePath()
            elseif not Svc.Condition[CharacterCondition.inCombat] then
                -- inch closer 3 seconds
                if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                    StartFatePath("/vnav flytarget")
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
    LogInfo(string.format("%s DoFate..!!", LogPrefix))
    if WaitingForFateRewards == nil or WaitingForFateRewards.fateId ~= CurrentFate.fateId then
        WaitingForFateRewards = CurrentFate
        LogInfo(string.format("%s WaitingForFateRewards DoFate: %s..!!", LogPrefix, tostring(WaitingForFateRewards.fateId)))
    end
    local currentClass = Player.Job.Id
    -- switch classes (mostly for continutation fates that pop you directly into the next one)
    if CurrentFate.isBossFate and BossFatesClass ~= nil and currentClass ~= BossFatesClass.classId and not Player.IsBusy then
        TurnOffCombatMods()
        SwitchFateJob(BossFatesClass.className)
        Wait(TravelPollSeconds)
        return
    elseif not CurrentFate.isBossFate and BossFatesClass ~= nil and currentClass ~= MainClass.Id and not Player.IsBusy then
        TurnOffCombatMods()
        SwitchFateJob(MainClass.Name)
        Wait(TravelPollSeconds)
        return
    elseif InActiveFate() and (CurrentFate.fateObject.MaxLevel < Player.Job.Level) and not Player.IsLevelSynced then
        Execute("/lsync")
        Wait(ActionDelay) -- give it a second to register
    elseif IsFateActive(CurrentFate.fateObject) and not InActiveFate() and CurrentFate.fateObject.Progress ~= nil and CurrentFate.fateObject.Progress < 100 and (DistanceToPosition(CurrentFate.position) < CurrentFate.fateObject.Radius + 10) and not Svc.Condition[CharacterCondition.mounted] and not (PathIsRunning() or PathfindInProgress()) then -- got pushed out of fate. go back
        StopFatePath()
        Wait(TravelPollSeconds)
        LogInfo(string.format("%s pushed out of fate going back..!!", LogPrefix))
        MoveToPosition(CurrentFate.position, Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying)
        return
    elseif not IsFateActive(CurrentFate.fateObject) or CurrentFate.fateObject.Progress == 100 then
        StopFatePath()
        ClearTarget()
        if CurrentFate.hasContinuation then
            LastFateEndTime = os.time()
            State = CharacterState.waitForContinuation
            LogInfo(string.format("%s State Change: WaitForContinuation..!!", LogPrefix))
            return
        else
            DidFate = true
            LogInfo(string.format("%s No continuation for %s..!!", LogPrefix, CurrentFate.fateName))
            local randomWait = (math.floor(math.random() * (math.max(0, MaxWait - MinWait)) * 1000)/1000) + MinWait -- truncated to 3 decimal places
            Wait(randomWait)
            TurnOffCombatMods()
            ForlornMarked = false
            MovingAnnouncementLock = false
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        end
        return
    elseif Svc.Condition[CharacterCondition.mounted] then
        State = CharacterState.MiddleOfFateDismount
        LogInfo(string.format("%s State Change: MiddleOfFateDismount..!!", LogPrefix))
        return
    elseif CurrentFate.isCollectionsFate then
        Wait(TravelPollSeconds) -- needs a moment after start of fate for GetFateEventItem to populate
        if GetItemCount(CurrentFate.fateObject.EventItem) >= 7 or (GotCollectionsFullCredit and CurrentFate.fateObject.Progress == 100) then
            StopFatePath()
            State = CharacterState.collectionsFateTurnIn
            LogInfo(string.format("%s State Change: CollectionsFatesTurnIn..!!", LogPrefix))
        end
    end

    LogInfo(string.format("%s DoFate->Finished transition checks..!!", LogPrefix))

    -- do not target fate npc during combat
    if CurrentFate.npcName ~= nil and GetTargetName() == CurrentFate.npcName then
        LogInfo(string.format("%s Attempting to clear target..!!", LogPrefix))
        ClearTarget()
        Wait(TravelPollSeconds)
    end

    if not TurnOnCombatMods("auto") then
        return
    end

    GemAnnouncementLock = false

    -- switches to targeting forlorns for bonus (if present)
    if not IgnoreForlorns then
        Execute("/target Forlorn Maiden")
        if not IgnoreBigForlornOnly then
            Execute("/target The Forlorn")
        end
    end

    if (GetTargetName() == "Forlorn Maiden" or GetTargetName() == "The Forlorn") then
        if IgnoreForlorns or (IgnoreBigForlornOnly and GetTargetName() == "The Forlorn") then
            ClearTarget()
        elseif not Svc.Targets.Target.IsDead then
            if not ForlornMarked then
                Execute("/enemysign attack1")
                if EchoLevel == "all" then
                    Echo(string.format("Found Forlorn! <se.3>..!!"), LogPrefix)
                    LogInfo(string.format("%s Found Forlorn! <se.3>..!!", LogPrefix))
                end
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

    UpdateFatePreset(CurrentFate.fateObject.Progress)

    -- targets whatever is trying to kill you
    if Entity.Target == nil then
        Execute("/battletarget")
    end

    -- clears target
    if Entity.Target ~= nil and Entity.Target.FateId ~= CurrentFate.fateId and not Entity.Target.IsInCombat then
        ClearTarget()
    end

    -- do not interrupt casts to path towards enemies
    if Svc.Condition[CharacterCondition.casting] then
        return
    end

    -- pathfind closer if enemies are too far
    if not Svc.Condition[CharacterCondition.inCombat] then
        if Svc.Targets.Target ~= nil then
            if GetDistanceToTargetFlat() <= (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius()) then
                if PathfindInProgress() or PathIsRunning() then
                    StopFatePath()
                    Wait(ApproachDelay) -- wait 5s before inching any closer
                elseif (GetDistanceToTargetFlat() > (1 + GetTargetHitboxRadius() + GetPlayerHitboxRadius())) and not Svc.Condition[CharacterCondition.casting] then -- never move into hitbox
                    StartFatePath("/vnav movetarget")
                    Wait(TravelPollSeconds) -- inch closer by 1s
                end
            elseif not (PathfindInProgress() or PathIsRunning()) then
                Wait(CastDelay) -- give 5s for enemy AoE casts to go off before attempting to move closer
                if (Svc.Targets.Target ~= nil and not Svc.Condition[CharacterCondition.inCombat]) and not Svc.Condition[CharacterCondition.casting] then
                    MoveToTargetHitbox()
                end
            end
            return
        else
            AttemptToTargetClosestFateEnemy()
            Wait(TravelPollSeconds) -- wait in case target doesnt stick
            if (Svc.Targets.Target == nil) and not Svc.Condition[CharacterCondition.casting] then
                MoveToPosition(CurrentFate.position, false)
            end
        end
    else
        if Svc.Targets.Target ~= nil and (GetDistanceToTargetFlat() <= (MaxDistance + GetTargetHitboxRadius() + GetPlayerHitboxRadius())) then
            if PathfindInProgress() or PathIsRunning() then
                StopFatePath()
            end
        elseif not CurrentFate.isBossFate then
            if not (PathfindInProgress() or PathIsRunning()) then
                Wait(MovementDelay)
                if Svc.Targets.Target ~= nil and not Svc.Condition[CharacterCondition.casting] then
                    if Svc.Condition[CharacterCondition.inFlight] and SelectedZone.flying then
                        StartFatePath("/vnav flytarget")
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
        RunFailed = true
        StopScript = true
        Echo(string.format("ERROR: SelectedZone is not set! Aborting..!!"), LogPrefix)
        LogInfo(string.format("%s ERROR: SelectedZone is not set! Aborting..!!", LogPrefix))
        return
    end
    -- Early exit before running ready checks.
    if StopScript then
        return
    end

    FoodCheck()
    PotionCheck()

    TurnOffCombatMods()

    local shouldWaitForBonusBuff = WaitIfBonusBuff and (HasStatusId(1288) or HasStatusId(1289))
    local needsRepair = Inventory.GetItemsInNeedOfRepairs(RemainingDurabilityToRepair)
    local spiritbonded = Inventory.GetSpiritbondedItems()

    if not GemAnnouncementLock and (EchoLevel == "all" or EchoLevel == "gems") then
        GemAnnouncementLock = true
        if BicolorGemCount >= 1400 then
            Echo(string.format("You're almost capped with %s/1500 gems! <se.3>..!!", tostring(BicolorGemCount)), LogPrefix)
            LogInfo(string.format("%s You're almost capped with %s/1500 gems! <se.3>..!!", LogPrefix, tostring(BicolorGemCount)))
            if ShouldExchangeBicolorGemstones and not shouldWaitForBonusBuff and Player.IsLevelSynced ~= true then
                State = CharacterState.exchangingVouchers
                LogInfo(string.format("%s State Change: ExchangingVouchers..!!", LogPrefix))
                return
            end
        else
            Echo(string.format("Gems: %s/1500..!!", tostring(BicolorGemCount)), LogPrefix)
            LogInfo(string.format("%s Gems: %s/1500..!!", LogPrefix, tostring(BicolorGemCount)))
        end
    end

    if RemainingDurabilityToRepair > 0 and needsRepair.Count > 0 and (not shouldWaitForBonusBuff or (SelfRepair and GetItemCount(33916) > 0)) then
        State = CharacterState.repair
        LogInfo(string.format("%s State Change: Repair..!!", LogPrefix))
        return
    end

    if ShouldExtractMateria and spiritbonded.Count > 0 and GetInventoryFreeSlotCount() > 1 then
        State = CharacterState.extractMateria
        LogInfo(string.format("%s State Change: ExtractMateria..!!", LogPrefix))
        return
    end

    if WaitingForFateRewards == nil and Retainers and HasCompletedVentures() and GetInventoryFreeSlotCount() > 1 and not shouldWaitForBonusBuff then
        State = CharacterState.processRetainers
        LogInfo(string.format("%s State Change: ProcessingRetainers..!!", LogPrefix))
        return
    end

    if ShouldGrandCompanyTurnIn and GetInventoryFreeSlotCount() < InventorySlotsLeft and not shouldWaitForBonusBuff then
        State = CharacterState.gcTurnIn
        LogInfo(string.format("%s State Change: GCTurnIn..!!", LogPrefix))
        return
    end

    if Svc.ClientState.TerritoryType ~= SelectedZone.zoneId then
        if not SelectedZone or not SelectedZone.aetheryteList or not SelectedZone.aetheryteList[1] then
            RunFailed = true
            StopScript = true
            Echo(string.format("ERROR: No aetheryte found for selected zone. Cannot teleport. Stopping script..!!"), LogPrefix)
            LogInfo(string.format("%s ERROR: No aetheryte found for selected zone. Cannot teleport. Stopping script..!!", LogPrefix))
            return
        end
        if not TeleportTo(SelectedZone.aetheryteList[1].aetheryteName, SelectedZone.zoneId) then
            return
        end
        LogInfo(string.format("%s Teleport Back to Farming Zone..!!", LogPrefix))
        return
    end

    if ShouldSummonChocobo and GetBuddyTimeRemaining() <= ResummonChocoboTimeLeft and (not shouldWaitForBonusBuff or GetItemCount(4868) > 0) then
        State = CharacterState.summonChocobo
        LogInfo(string.format("%s State Change: summonChocobo..!!", LogPrefix))
        return
    end

    NextFate = SelectNextFate()
    if CurrentFate ~= nil and not IsFateActive(CurrentFate.fateObject) then
        CurrentFate = nil
    end

    if NextFate == nil then
        if EnableChangeInstance and GetZoneInstance() > 0 and not shouldWaitForBonusBuff then
            State = CharacterState.changingInstances
            LogInfo(string.format("%s State Change: ChangingInstances..!!", LogPrefix))
            return
        end
        if CompanionScriptMode and not shouldWaitForBonusBuff then
            if WaitingForFateRewards == nil then
                StopScript = true
                LogInfo(string.format("%s StopScript: Ready..!!", LogPrefix))
            else
                LogDebug(string.format("%s Waiting for fate rewards..!!", LogPrefix))
            end
            return
        end
        if DownTimeWaitAtNearestAetheryte and (Svc.Targets.Target == nil or GetTargetName() ~= "aetheryte" or FateTargetDistance() > 20) then
            State = CharacterState.flyBackToAetheryte
            LogInfo(string.format("%s State Change: FlyBackToAetheryte..!!", LogPrefix))
            return
        end
        if MoveToRandomSpot then
            MoveToRandomNearbySpot(50, 75)
            Wait(IdleDelay)
        end
        return
    end

    if NextFate == nil and shouldWaitForBonusBuff and DownTimeWaitAtNearestAetheryte then
        if Svc.Targets.Target == nil or GetTargetName() ~= "aetheryte" or FateTargetDistance() > 20 then
            State = CharacterState.flyBackToAetheryte
            LogInfo(string.format("%s State Change: FlyBackToAetheryte..!!", LogPrefix))
        else
            Wait(IdleDelay)
        end
        return
    end

    if CompanionScriptMode and DidFate and not shouldWaitForBonusBuff then
        if WaitingForFateRewards == nil then
            StopScript = true
            LogInfo(string.format("%s StopScript: DidFate..!!", LogPrefix))
        else
            LogDebug(string.format("%s Waiting for fate rewards..!!", LogPrefix))
        end
        return
    end

    if not Player.Available then
        return
    end

    CurrentFate = NextFate
    HasFlownUpYet = false
    SetMapFlag(SelectedZone.zoneId, CurrentFate.position)
    State = CharacterState.moveToFate
    LogInfo(string.format("%s State Change: MovingtoFate %s..!!", LogPrefix, CurrentFate.fateName))
end

function HandleDeath()
    CurrentFate = nil

    if CombatModsOn then
        TurnOffCombatMods()
    end

    if PathfindInProgress() or PathIsRunning() then
        StopFatePath()
    end

    if Svc.Condition[CharacterCondition.dead] then -- Condition Dead
        if ReturnOnDeath then
            if EchoLevel and not DeathAnnouncementLock then
                DeathAnnouncementLock = true
                if EchoLevel == "all" then
                    Echo(string.format("You have died. Returning to home aetheryte..!!"), LogPrefix)
                    LogInfo(string.format("%s You have died. Returning to home aetheryte..!!", LogPrefix))
                end
            end

            if IsAddonReady("SelectYesno") then -- rez addon yes
                Execute("/callback SelectYesno true 0")
                Wait(TargetDelay)
            end
        else
            if EchoLevel and not DeathAnnouncementLock then
                DeathAnnouncementLock = true
                if EchoLevel == "all" then
                    Echo(string.format("You have died. Waiting until script detects you're alive again..!!"), LogPrefix)
                    LogInfo(string.format("%s You have died. Waiting until script detects you're alive again..!!", LogPrefix))
                end
            end
            Wait(TravelPollSeconds)
        end
    else
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        DeathAnnouncementLock = false
        HasFlownUpYet = false
    end
end

function ExecuteBicolorExchange()
    CurrentFate = nil

    if BicolorGemCount >= 1400 then
        if IsAddonReady("SelectYesno") then
            Execute("/callback SelectYesno true 0")
            return
        end

        if IsAddonReady("ShopExchangeCurrency") then
            Execute("/callback ShopExchangeCurrency false 0 " .. SelectedBicolorExchangeData.item.itemIndex .. " " .. (BicolorGemCount//SelectedBicolorExchangeData.item.price))
            return
        end

        if Svc.ClientState.TerritoryType ~=  SelectedBicolorExchangeData.zoneId then
            TeleportTo(SelectedBicolorExchangeData.aetheryteName, SelectedBicolorExchangeData.zoneId)
            return
        end

        if SelectedBicolorExchangeData.miniAethernet ~= nil and DistanceToPosition(SelectedBicolorExchangeData.position) > (DistanceBetweenPositions(SelectedBicolorExchangeData.miniAethernet.position, SelectedBicolorExchangeData.position) + 10) then
            LogInfo(string.format("%s Distance to shopkeep is too far. Using mini aetheryte..!!", LogPrefix))
            local shard = SelectedBicolorExchangeData.miniAethernet
            TravelToFateShard(shard.name, SelectedBicolorExchangeData.zoneId, shard.position, SelectedBicolorExchangeData.position)
            return
        elseif IsAddonReady("TelepotTown") then
            LogInfo(string.format("%s TelepotTown open..!!", LogPrefix))
            Execute("/callback TelepotTown false -1")
        elseif DistanceToPosition(SelectedBicolorExchangeData.position) > 5 then
            LogInfo(string.format("%s Distance to shopkeep is too far. Walking there..!!", LogPrefix))
            if not (PathfindInProgress() or PathIsRunning()) then
                LogInfo(string.format("%s Path not running..!!", LogPrefix))
                MoveToPosition(SelectedBicolorExchangeData.position, false)
            end
        else
            LogInfo(string.format("%s Arrived at Shopkeep..!!", LogPrefix))
            if PathfindInProgress() or PathIsRunning() then
                StopFatePath()
            end

            if Svc.Targets.Target == nil or GetTargetName() ~= SelectedBicolorExchangeData.shopKeepName then
                Execute("/target " .. SelectedBicolorExchangeData.shopKeepName)
            elseif not Svc.Condition[CharacterCondition.occupiedInQuestEvent] then
                Execute("/interact")
            end
        end
    else
        if IsAddonReady("ShopExchangeCurrency") then
            LogInfo(string.format("%s Attemping to close shop window..!!", LogPrefix))
            Execute("/callback ShopExchangeCurrency true -1")
            return
        elseif Svc.Condition[CharacterCondition.occupiedInEvent] then
            LogInfo(string.format("%s Character still occupied talking to shopkeeper..!!", LogPrefix))
            Wait(ActionDelay)
            return
        end

        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        return
    end
end

function ProcessRetainers()
    CurrentFate = nil

    LogInfo(string.format("%s Handling retainers..!!", LogPrefix))
    if HasCompletedVentures() and GetInventoryFreeSlotCount() > 1 then

        if PathfindInProgress() or PathIsRunning() then
            return
        end

        if Svc.ClientState.TerritoryType ~=  129 then
            StopFatePath()
            TeleportTo("Limsa Lominsa Lower Decks", 129)
            return
        end

        local summoningBell = {
            name = "Summoning Bell",
            position = Vector3(-122.72, 18.00, 20.39)
        }
        if DistanceToPosition(summoningBell.position) > 4.5 then
            MoveToPosition(summoningBell.position, false)
            return
        end

        if Svc.Targets.Target == nil or GetTargetName() ~= summoningBell.name then
            Execute("/target " .. summoningBell.name)
            return
        end

        if not Svc.Condition[CharacterCondition.occupiedSummoningBell] then
            Execute("/interact")
            if IsAddonReady("RetainerList") then
                Execute("/ays e")
                if EchoLevel == "all" then
                    Echo(string.format("Processing retainers..!!"), LogPrefix)
                    LogInfo(string.format("%s Processing retainers..!!", LogPrefix))
                end
                Wait(TravelPollSeconds)
            end
        end
    else
        if IsAddonReady("RetainerList") then
            Execute("/callback RetainerList true -1")
        elseif not Svc.Condition[CharacterCondition.occupiedSummoningBell] then
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        end
    end
end

function AtCompanyOfficer()
    for _, name in ipairs(CompanyOfficers) do
        local officer = Entity.GetEntityByName(name)
        if officer and officer.Position and DistanceToPosition(officer.Position) <= 10 then
            return true
        end
    end
    return false
end

function TravelToCompany()
    return Lifestream("gc")
end

function GrandCompanyTurnIn()
    if GetInventoryFreeSlotCount() <= InventorySlotsLeft then
        if not TravelForFate("Grand Company", AtCompanyOfficer, TravelToCompany) then
            return
        end

        if IPC.AutoRetainer and IPC.AutoRetainer.EnqueueInitiation then
            IPC.AutoRetainer.EnqueueInitiation()
            LogInfo(string.format("%s Called AutoRetainer.EnqueueInitiation() for GC handin..!!", LogPrefix))
        else
            RunFailed = true
            StopScript = true
            Echo(string.format("AutoRetainer IPC not available! Cannot process GC turnin..!!"), LogPrefix)
            LogInfo(string.format("%s AutoRetainer IPC not available! Cannot process GC turnin..!!", LogPrefix))
        end
    else
        State = CharacterState.ready
        LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
    end
end

function RepairFateGear()
    local needsRepair = Inventory.GetItemsInNeedOfRepairs(RemainingDurabilityToRepair)
    if IsAddonReady("SelectYesno") then
        Execute("/callback SelectYesno true 0")
        return
    end

    if IsAddonReady("Repair") then
        if needsRepair.Count == nil or needsRepair.Count == 0 then
            Execute("/callback Repair true -1") -- if you dont need repair anymore, close the menu
        else
            Execute("/callback Repair true 0") -- select repair
        end
        return
    end

    -- if occupied by repair, then just wait
    if Svc.Condition[CharacterCondition.occupied39] then
        LogInfo(string.format("%s Repairing..!!", LogPrefix))
        Wait(TravelPollSeconds)
        return
    end

    local hawkersAlleyAethernetShard = {position = Vector3(-213.95, 15.99, 49.35)}
    if SelfRepair then
        if GetItemCount(33916) > 0 then
            if IsAddonReady("Shop") then
                Execute("/callback Shop true -1")
                return
            end

            if Svc.ClientState.TerritoryType ~=  SelectedZone.zoneId then
                TeleportTo(SelectedZone.aetheryteList[1].aetheryteName, SelectedZone.zoneId)
                return
            end

            if Svc.Condition[CharacterCondition.mounted] then
                DismountForFate()
                LogInfo(string.format("%s State Change: Dismounting..!!", LogPrefix))
                return
            end

            if needsRepair.Count > 0 then
                if not IsAddonReady("Repair") then
                    LogInfo(string.format("%s Opening repair menu..!!", LogPrefix))
                    Execute("/generalaction repair")
                end
            else
                State = CharacterState.ready
                LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
            end
        elseif ShouldAutoBuyDarkMatter then
            if Svc.ClientState.TerritoryType ~=  129 then
                if EchoLevel == "all" then
                    Echo(string.format("Out of Dark Matter! Purchasing more from Limsa Lominsa..!!"), LogPrefix)
                    LogInfo(string.format("%s Out of Dark Matter! Purchasing more from Limsa Lominsa..!!", LogPrefix))
                end
                TeleportTo("Limsa Lominsa Lower Decks", 129)
                return
            end

            local darkMatterVendor = {npcName = "Unsynrael", position = Vector3(-257.71, 16.19, 50.11), wait = 0.08}
            if DistanceToPosition(darkMatterVendor.position) > (DistanceBetweenPositions(hawkersAlleyAethernetShard.position, darkMatterVendor.position) + 10) then
                TravelToFateShard("Hawkers' Alley", 129, hawkersAlleyAethernetShard.position, darkMatterVendor.position)
            elseif IsAddonReady("TelepotTown") then
                Execute("/callback TelepotTown false -1")
            elseif DistanceToPosition(darkMatterVendor.position) > 5 then
                if not (PathfindInProgress() or PathIsRunning()) then
                    MoveToPosition(darkMatterVendor.position, false)
                end
            else
                if Svc.Targets.Target == nil or GetTargetName() ~= darkMatterVendor.npcName then
                    Execute("/target " .. darkMatterVendor.npcName)
                elseif not Svc.Condition[CharacterCondition.occupiedInQuestEvent] then
                    Execute("/interact")
                elseif IsAddonReady("SelectYesno") then
                    Execute("/callback SelectYesno true 0")
                elseif Addons.GetAddon("Shop") then
                    Execute("/callback Shop true 0 40 99")
                end
            end
        else
            if EchoLevel == "all" then
                Echo(string.format("Out of Dark Matter and ShouldAutoBuyDarkMatter is false. Switching to Limsa mender..!!"), LogPrefix)
                LogInfo(string.format("%s Out of Dark Matter and ShouldAutoBuyDarkMatter is false. Switching to Limsa mender..!!", LogPrefix))
            end
            SelfRepair = false
        end
    else
        if needsRepair.Count > 0 then
            if Svc.ClientState.TerritoryType ~= 129 then
                TeleportTo("Limsa Lominsa Lower Decks", 129)
                return
            end

            local mender = { npcName = "Alistair", position = Vector3(-246.87, 16.19, 49.83)}
            if DistanceToPosition(mender.position) > (DistanceBetweenPositions(hawkersAlleyAethernetShard.position, mender.position) + 10) then
                TravelToFateShard("Hawkers' Alley", 129, hawkersAlleyAethernetShard.position, mender.position)
            elseif IsAddonReady("TelepotTown") then
                Execute("/callback TelepotTown false -1")
            elseif DistanceToPosition(mender.position) > 5 then
                if not (PathfindInProgress() or PathIsRunning()) then
                    MoveToPosition(mender.position, false)
                end
            else
                if Svc.Targets.Target == nil or GetTargetName() ~= mender.npcName then
                    Execute("/target " .. mender.npcName)
                elseif not Svc.Condition[CharacterCondition.occupiedInQuestEvent] then
                    Execute("/interact")
                end
            end
        else
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        end
    end
end

function ExtractMateria()
    if Svc.Condition[CharacterCondition.mounted] then
        DismountForFate()
        LogInfo(string.format("%s State Change: Dismounting..!!", LogPrefix))
        return
    end

    if Svc.Condition[CharacterCondition.occupied39] then
        return
    end

    if Inventory.GetSpiritbondedItems().Count > 0 and GetInventoryFreeSlotCount() > 1 then
        if not IsAddonReady("Materialize") then
            Execute("/generalaction \"Materia Extraction\"")
            Wait(PollSeconds)
            return
        end

        LogInfo(string.format("%s Extracting materia..!!", LogPrefix))

        if IsAddonReady("MaterializeDialog") then
            Execute("/callback MaterializeDialog true 0")
            Wait(PollSeconds)
        else
            Execute("/callback Materialize true 2 0")
            Wait(PollSeconds)
        end
    else
        if IsAddonReady("Materialize") then
            Execute("/callback Materialize true -1")
            Wait(PollSeconds)
        else
            State = CharacterState.ready
            LogInfo(string.format("%s State Change: Ready..!!", LogPrefix))
        end
    end
end

--------------------
--    Supplies    --
--------------------

function EorzeaTimeToUnixTime(eorzeaTime)
    return eorzeaTime/(144/7) -- 24h Eorzea Time equals 70min IRL
end

function FoodCheck()
    -- food usage
    local name = SettingText(Food)
    if name ~= "" and not HasStatusId(48) then
        Execute(string.format("/item %s", name))
    end
end

function PotionCheck()
    -- pot usage
    local name = SettingText(Potion)
    if name ~= "" and not HasStatusId(49) then
        Execute(string.format("/item %s", name))
    end
end

function HasCompletedVentures()
    local offlineCharacterData = IPC.AutoRetainer.GetOfflineCharacterData(Svc.ClientState.LocalContentId)
    if not offlineCharacterData or not offlineCharacterData.RetainerData then
        return false
    end

    for i = 0, offlineCharacterData.RetainerData.Count-1 do
        local retainer = offlineCharacterData.RetainerData[i]
        if retainer.HasVenture and retainer.VentureEndsAt <= os.time() then
            return true
        end
    end
    return false
end

----------------------------
--    State Management    --
----------------------------

CharacterState = {
    ready                   = Ready,
    dead                    = HandleDeath,
    unexpectedCombat        = HandleUnexpectedCombat,
    mounting                = MountState,
    npcDismount             = NpcDismount,
    MiddleOfFateDismount    = MiddleOfFateDismount,
    moveToFate              = MoveToFate,
    interactWithNpc         = InteractWithFateNpc,
    collectionsFateTurnIn   = CollectionsFateTurnIn,
    doFate                  = DoFate,
    waitForContinuation     = WaitForContinuation,
    changingInstances       = ChangeInstance,
    changeInstanceDismount  = ChangeInstanceDismount,
    flyBackToAetheryte      = FlyBackToAetheryte,
    extractMateria          = ExtractMateria,
    repair                  = RepairFateGear,
    exchangingVouchers      = ExecuteBicolorExchange,
    processRetainers        = ProcessRetainers,
    gcTurnIn                = GrandCompanyTurnIn,
    summonChocobo           = SummonChocobo,
    autoBuyGysahlGreens     = AutoBuyGysahlGreens
}

--- Fate state enum mapping (values confirmed from FFXIV SND)
FateState = {
    None       = 0,  -- no state / unknown
    Preparing  = 1,  -- fate is setting up
    Waiting    = 2,  -- waiting before spawn
    Spawning   = 3,  -- mobs/NPCs spawning
    Running    = 4,  -- fate active and in progress
    Ending     = 5,  -- fate nearing completion
    Ended      = 6,  -- fate finished successfully
    Failed     = 7   -- fate failed
}

----------------
--    Main    --
----------------

function CheckFarmingStep(blocked)
    local step = nil
    local timeout = StepTimeout

    if blocked then
        step = "travel or loading"
        timeout = LoadTimeout
    elseif State == CharacterState.ready then
        if WaitingForFateRewards then
            step = "FATE rewards"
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
        StepName = step
        StepDeadline = step and os.time() + timeout or nil
    elseif StepDeadline and os.time() >= StepDeadline then
        Echo(string.format("Timed out waiting for %s..!!", step), LogPrefix)
        LogInfo(string.format("%s Timed out waiting for %s..!!", LogPrefix, step))
        return false
    end

    return true
end

function RunFateFarming()
    if not PrepareFateFarming() then
        return false
    end

    -- Set combat max distance
    SetMaxDistance()

    -- Set selected zone
    SelectedZone = SelectNextZone()
    if SelectedZone.zoneName ~= "" and EchoLevel == "all" then
        Echo(string.format("Farming %s..!!", SelectedZone.zoneName), LogPrefix)
        LogInfo(string.format("%s Farming %s..!!", LogPrefix, SelectedZone.zoneName))
    end

    LogInfo(string.format("%s Farming Start for %s..!!", LogPrefix, SelectedZone.zoneName))

    if ShouldExchangeBicolorGemstones ~= false then
        for _, shop in ipairs(BicolorExchangeData) do
            for _, item in ipairs(shop.shopItems) do
                if item.itemName == ItemToPurchase then
                    SelectedBicolorExchangeData = {
                        shopKeepName = shop.shopKeepName,
                        zoneId = shop.zoneId,
                        aetheryteName = shop.aetheryteName,
                        miniAethernet = shop.miniAethernet,
                        position = shop.position,
                        item = item
                    }
                end
            end
        end
        if SelectedBicolorExchangeData == nil then
            Echo(string.format("Cannot recognize bicolor shop item %s! Please make sure it's in the BicolorExchangeData table..!!", ItemToPurchase), LogPrefix)
            LogInfo(string.format("%s Cannot recognize bicolor shop item %s! Please make sure it's in the BicolorExchangeData table..!!", LogPrefix, ItemToPurchase))
            return false
        end
    end

    if IPC.TextAdvance.IsEnabled() == false then
        TextAdvanceStarted = true
        Execute("/at y")
    end

    if ShouldSummonChocobo and GetBuddyTimeRemaining() > 0 then
        Execute('/cac "' .. ChocoboStance .. ' stance"')
    end

    LogInfo(string.format("%s Starting fate farming script..!!", LogPrefix))

    State       = CharacterState.ready
    CurrentFate = nil

    while not StopScript do
        if not IPC.vnavmesh.IsReady() then
            local deadline = os.time() + LoadTimeout
            while not IPC.vnavmesh.IsReady() do
                if os.time() >= deadline then
                    Echo(string.format("Timed out waiting for vnavmesh..!!"), LogPrefix)
                    LogInfo(string.format("%s Timed out waiting for vnavmesh..!!", LogPrefix))
                    return false
                end
                Wait(TravelPollSeconds)
            end
        end

        if PathStarted and not PathIsRunning() and not PathfindInProgress() then
            PathStarted = false
        end

        local nearestFate = Fates.GetNearestFate()
        if State ~= CharacterState.dead and Svc.Condition[CharacterCondition.dead] then
            State = CharacterState.dead
            LogInfo(string.format("%s State Change: Dead..!!", LogPrefix))
        elseif not Player.IsMoving then
            if State ~= CharacterState.unexpectedCombat and State ~= CharacterState.doFate and State ~= CharacterState.waitForContinuation and State ~= CharacterState.collectionsFateTurnIn and Svc.Condition[CharacterCondition.inCombat] and (not InActiveFate() or (nearestFate and IsCollectionsFate(nearestFate.Name) and nearestFate.Progress == 100)) then
                State = CharacterState.unexpectedCombat
                LogInfo(string.format("%s State Change: UnexpectedCombat..!!", LogPrefix))
            end
        end

        BicolorGemCount = GetItemCount(26807)

        if WaitingForFateRewards ~= nil then
            local state = WaitingForFateRewards.fateObject and WaitingForFateRewards.fateObject.State or nil
            if WaitingForFateRewards.fateObject == nil or state == nil or state == FateState.Ended or state == FateState.Failed then
                LogInfo(string.format("%s Finished waiting for rewards from FATE %s..!!", LogPrefix, WaitingForFateRewards.fateId))
                WaitingForFateRewards = nil
            else
                LogDebug(string.format("%s Waiting for rewards from FATE %s..!!", LogPrefix, WaitingForFateRewards.fateId))
            end
        end
        local blocked = Svc.Condition[CharacterCondition.betweenAreas] or Svc.Condition[CharacterCondition.occupied39] or LifestreamIsBusy() or not GetPlayerPosition()
        if not CheckFarmingStep(blocked) then
            return false
        end

        if not blocked then
            State()
        end

        Wait(PollSeconds)
    end

    if RunFailed then
        return false
    end

    if Player.Job.Id ~= MainClass.Id and not SwitchFateJob(MainClass.Name) then
        return false
    end

    return true
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("FateFarming script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s FateFarming script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunFateFarming())

--============================== END =============================--
