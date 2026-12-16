--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.0
description: Allied Societies - Pick up and complete daily quests with Questionable
plugin_dependencies:
- Lifestream
- vnavmesh
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  ManualQuestPickup:
    description: Select the first quest at the giver instead of using Questionable for pickup. Questionable completes quests in both modes.
    default: false
  FirstAlliedSociety:
    description: The first society and rank to visit. Select None to skip this slot.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Yok Huy [DoH]"
      - "Mamool Ja [DoL]"
      - "Pelupelu [DoW/DoM]"
      - "Omicrons [DoL]"
      - "Loporrits [DoH]"
      - "Arkasodara [DoW/DoM]"
      - "Dwarves [DoH]"
      - "Qitari [DoL]"
      - "Pixies [DoW/DoM]"
      - "Namazu [DoH/DoL]"
      - "Ananta [DoW/DoM]"
      - "Kojin [DoW/DoM]"
      - "Moogles [DoH]"
      - "Vath [DoW/DoM]"
      - "Vanu Vanu [DoW/DoM]"
      - "Ixal (Neutral) [DoH]"
      - "Ixal (Recognized) [DoH]"
      - "Ixal (Friendly) [DoH]"
      - "Ixal (Trusted) [DoH]"
      - "Ixal (Respected) [DoH]"
      - "Ixal (Honored) [DoH]"
      - "Sahagin (Neutral) [DoW/DoM]"
      - "Sahagin (Recognized) [DoW/DoM]"
      - "Sahagin (Friendly) [DoW/DoM]"
      - "Kobolds (Neutral) [DoW/DoM]"
      - "Kobolds (Recognized) [DoW/DoM]"
      - "Kobolds (Friendly) [DoW/DoM]"
      - "Sylphs (Neutral) [DoW/DoM]"
      - "Sylphs (Recognized) [DoW/DoM]"
      - "Sylphs (Friendly) [DoW/DoM]"
      - "Amalj'aa (Neutral) [DoW/DoM]"
      - "Amalj'aa (Recognized) [DoW/DoM]"
      - "Amalj'aa (Friendly) [DoW/DoM]"
  FirstClass:
    description: Job for the first society. Select a matching job when a society is enabled.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Machinist"
      - "Carpenter"
      - "Miner"
  SecondAlliedSociety:
    description: The second society and rank to visit. Select None to skip this slot.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Yok Huy [DoH]"
      - "Mamool Ja [DoL]"
      - "Pelupelu [DoW/DoM]"
      - "Omicrons [DoL]"
      - "Loporrits [DoH]"
      - "Arkasodara [DoW/DoM]"
      - "Dwarves [DoH]"
      - "Qitari [DoL]"
      - "Pixies [DoW/DoM]"
      - "Namazu [DoH/DoL]"
      - "Ananta [DoW/DoM]"
      - "Kojin [DoW/DoM]"
      - "Moogles [DoH]"
      - "Vath [DoW/DoM]"
      - "Vanu Vanu [DoW/DoM]"
      - "Ixal (Neutral) [DoH]"
      - "Ixal (Recognized) [DoH]"
      - "Ixal (Friendly) [DoH]"
      - "Ixal (Trusted) [DoH]"
      - "Ixal (Respected) [DoH]"
      - "Ixal (Honored) [DoH]"
      - "Sahagin (Neutral) [DoW/DoM]"
      - "Sahagin (Recognized) [DoW/DoM]"
      - "Sahagin (Friendly) [DoW/DoM]"
      - "Kobolds (Neutral) [DoW/DoM]"
      - "Kobolds (Recognized) [DoW/DoM]"
      - "Kobolds (Friendly) [DoW/DoM]"
      - "Sylphs (Neutral) [DoW/DoM]"
      - "Sylphs (Recognized) [DoW/DoM]"
      - "Sylphs (Friendly) [DoW/DoM]"
      - "Amalj'aa (Neutral) [DoW/DoM]"
      - "Amalj'aa (Recognized) [DoW/DoM]"
      - "Amalj'aa (Friendly) [DoW/DoM]"
  SecondClass:
    description: Job for the second society. Select a matching job when a society is enabled.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Machinist"
      - "Carpenter"
      - "Miner"
  ThirdAlliedSociety:
    description: The third society and rank to visit. Select None to skip this slot.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Yok Huy [DoH]"
      - "Mamool Ja [DoL]"
      - "Pelupelu [DoW/DoM]"
      - "Omicrons [DoL]"
      - "Loporrits [DoH]"
      - "Arkasodara [DoW/DoM]"
      - "Dwarves [DoH]"
      - "Qitari [DoL]"
      - "Pixies [DoW/DoM]"
      - "Namazu [DoH/DoL]"
      - "Ananta [DoW/DoM]"
      - "Kojin [DoW/DoM]"
      - "Moogles [DoH]"
      - "Vath [DoW/DoM]"
      - "Vanu Vanu [DoW/DoM]"
      - "Ixal (Neutral) [DoH]"
      - "Ixal (Recognized) [DoH]"
      - "Ixal (Friendly) [DoH]"
      - "Ixal (Trusted) [DoH]"
      - "Ixal (Respected) [DoH]"
      - "Ixal (Honored) [DoH]"
      - "Sahagin (Neutral) [DoW/DoM]"
      - "Sahagin (Recognized) [DoW/DoM]"
      - "Sahagin (Friendly) [DoW/DoM]"
      - "Kobolds (Neutral) [DoW/DoM]"
      - "Kobolds (Recognized) [DoW/DoM]"
      - "Kobolds (Friendly) [DoW/DoM]"
      - "Sylphs (Neutral) [DoW/DoM]"
      - "Sylphs (Recognized) [DoW/DoM]"
      - "Sylphs (Friendly) [DoW/DoM]"
      - "Amalj'aa (Neutral) [DoW/DoM]"
      - "Amalj'aa (Recognized) [DoW/DoM]"
      - "Amalj'aa (Friendly) [DoW/DoM]"
  ThirdClass:
    description: Job for the third society. Select a matching job when a society is enabled.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Machinist"
      - "Carpenter"
      - "Miner"
  FourthAlliedSociety:
    description: The fourth society and rank to visit. Select None to skip this slot.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Yok Huy [DoH]"
      - "Mamool Ja [DoL]"
      - "Pelupelu [DoW/DoM]"
      - "Omicrons [DoL]"
      - "Loporrits [DoH]"
      - "Arkasodara [DoW/DoM]"
      - "Dwarves [DoH]"
      - "Qitari [DoL]"
      - "Pixies [DoW/DoM]"
      - "Namazu [DoH/DoL]"
      - "Ananta [DoW/DoM]"
      - "Kojin [DoW/DoM]"
      - "Moogles [DoH]"
      - "Vath [DoW/DoM]"
      - "Vanu Vanu [DoW/DoM]"
      - "Ixal (Neutral) [DoH]"
      - "Ixal (Recognized) [DoH]"
      - "Ixal (Friendly) [DoH]"
      - "Ixal (Trusted) [DoH]"
      - "Ixal (Respected) [DoH]"
      - "Ixal (Honored) [DoH]"
      - "Sahagin (Neutral) [DoW/DoM]"
      - "Sahagin (Recognized) [DoW/DoM]"
      - "Sahagin (Friendly) [DoW/DoM]"
      - "Kobolds (Neutral) [DoW/DoM]"
      - "Kobolds (Recognized) [DoW/DoM]"
      - "Kobolds (Friendly) [DoW/DoM]"
      - "Sylphs (Neutral) [DoW/DoM]"
      - "Sylphs (Recognized) [DoW/DoM]"
      - "Sylphs (Friendly) [DoW/DoM]"
      - "Amalj'aa (Neutral) [DoW/DoM]"
      - "Amalj'aa (Recognized) [DoW/DoM]"
      - "Amalj'aa (Friendly) [DoW/DoM]"
  FourthClass:
    description: Job for the fourth society. Select a matching job when a society is enabled.
    default: "None"
    is_choice: true
    choices:
      - "None"
      - "Machinist"
      - "Carpenter"
      - "Miner"

[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

ManualQuestPickup = Config.Get("ManualQuestPickup")
LogPrefix         = "[AlliedSocietiesQuests]"

----------------------------
--    State Management    --
----------------------------

CollectionStarted = false
RestoreReported   = false
ToDoList          = {}
TimersOpened      = false
AdvanceStarted    = false
OwnedQuestId      = nil
StopReported      = false
ReleaseReported   = false
TimersReported    = false
GiverTarget       = nil
MenuOpened        = false
MountOwned        = false
MountReported     = false
Remaining         = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout   = 90
JobTimeout    = 10
MenuTimeout   = 10
PickupTimeout = 60
QuestTimeout  = 1800
RetryDelay    = 2
PollDelay     = 0.2

---------------
--    Run    --
---------------

Collection  = "Dailies"
WaitPlugins = { "Artisan", "Questionable", "RotationSolver", "TextAdvance" }

-----------------------
--    Allied Data    --
-----------------------

FullAllowances  = 12
SocietyLimit    = 3
GiverRange      = 2
InteractRange   = 7
TravelAttempts  = 3
TargetAttempts  = 20
QuestRowOffset  = 65536

if type(GetNPCName) ~= "function" or type(GetPlaceName) ~= "function" then
    if type(Echo) ~= "function" or type(LogInfo) ~= "function" then
        error(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
    end

    Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
    LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
    return
end

AlliedSocietiesTable = {
    amaljaa_neutral = {
        alliedSocietyName = "Amalj'aa",
        configName        = "Amalj'aa (Neutral)",
        questGiver        = GetNPCName(1005550), -- "Fibubb Gah"
        mainQuests        = { first = 1217, last = 1221 },
        dailyQuests       = { first = 1222, last = 1231 },
        x                 = 103.12,
        y                 = 15.05,
        z                 = -359.51,
        zoneId            = 146,
        aetheryteName     = GetPlaceName(313), -- "Little Ala Mhigo"
        expac             = "A Realm Reborn"
    },
    amaljaa_recognized = {
        alliedSocietyName = "Amalj'aa",
        configName        = "Amalj'aa (Recognized)",
        questGiver        = GetNPCName(1005551), -- "Narujj Boh"
        mainQuests        = { first = 1217, last = 1221 },
        dailyQuests       = { first = 1232, last = 1241 },
        x                 = 96.38,
        y                 = 15.29,
        z                 = -353.32,
        zoneId            = 146,
        aetheryteName     = GetPlaceName(313), -- "Little Ala Mhigo"
        expac             = "A Realm Reborn"
    },
    amaljaa_friendly = {
        alliedSocietyName = "Amalj'aa",
        configName        = "Amalj'aa (Friendly)",
        questGiver        = GetNPCName(1005552), -- "Yadovv Gah"
        mainQuests        = { first = 1217, last = 1221 },
        dailyQuests       = { first = 1242, last = 1251, blacklist = { [1245] = true, [1250] = true } },
        x                 = 89.26,
        y                 = 15.23,
        z                 = -355.76,
        zoneId            = 146,
        aetheryteName     = GetPlaceName(313), -- "Little Ala Mhigo"
        expac             = "A Realm Reborn"
    },
    sylphs_neutral = {
        alliedSocietyName = "Sylphs",
        configName        = "Sylphs (Neutral)",
        questGiver        = GetNPCName(1005561), -- "Tonaxia"
        mainQuests        = { first = 1252, last = 1256 },
        dailyQuests       = { first = 1257, last = 1266, blacklist = { [1264] = true } },
        x                 = 46.41,
        y                 = 6.07,
        z                 = 252.91,
        zoneId            = 152,
        aetheryteName     = GetPlaceName(107), -- "The Hawthorne Hut"
        expac             = "A Realm Reborn"
    },
    sylphs_recognized = {
        alliedSocietyName = "Sylphs",
        configName        = "Sylphs (Recognized)",
        questGiver        = GetNPCName(1005562), -- "Ponnixia"
        mainQuests        = { first = 1252, last = 1256 },
        dailyQuests       = { first = 1267, last = 1276 },
        x                 = 35.69,
        y                 = -5.11,
        z                 = 249.86,
        zoneId            = 152,
        aetheryteName     = GetPlaceName(107), -- "The Hawthorne Hut"
        expac             = "A Realm Reborn"
    },
    sylphs_friendly = {
        alliedSocietyName = "Sylphs",
        configName        = "Sylphs (Friendly)",
        questGiver        = GetNPCName(1005563), -- "Moxia"
        mainQuests        = { first = 1252, last = 1256 },
        dailyQuests       = { first = 1277, last = 1286, blacklist = { [1284] = true } },
        x                 = 47.18,
        y                 = 6.07,
        z                 = 250.81,
        zoneId            = 152,
        aetheryteName     = GetPlaceName(107), -- "The Hawthorne Hut"
        expac             = "A Realm Reborn"
    },
    kobolds_neutral = {
        alliedSocietyName = "Kobolds",
        configName        = "Kobolds (Neutral)",
        questGiver        = GetNPCName(1005928), -- "789th Order Dustman Bo Zu"
        mainQuests        = { first = 1320, last = 1324 },
        dailyQuests       = { first = 1325, last = 1334 },
        x                 = 11.13,
        y                 = 16.16,
        z                 = -187.70,
        zoneId            = 180,
        aetheryteName     = GetPlaceName(237), -- "Camp Overlook"
        expac             = "A Realm Reborn"
    },
    kobolds_recognized = {
        alliedSocietyName = "Kobolds",
        configName        = "Kobolds (Recognized)",
        questGiver        = GetNPCName(1005929), -- "789th Order Craftsman Bo Gu"
        mainQuests        = { first = 1320, last = 1324 },
        dailyQuests       = { first = 1335, last = 1344, blacklist = { [1336] = true } },
        x                 = 18.71,
        y                 = 16.16,
        z                 = -184.34,
        zoneId            = 180,
        aetheryteName     = GetPlaceName(237), -- "Camp Overlook"
        expac             = "A Realm Reborn"
    },
    kobolds_friendly = {
        alliedSocietyName = "Kobolds",
        configName        = "Kobolds (Friendly)",
        questGiver        = GetNPCName(1005930), -- "789th Order Dustman Bo Bu"
        mainQuests        = { first = 1320, last = 1324 },
        dailyQuests       = { first = 1364, last = 1373, blacklist = { [1364] = true, [1372] = true } },
        x                 = 12.24,
        y                 = 16.16,
        z                 = -179.64,
        zoneId            = 180,
        aetheryteName     = GetPlaceName(237), -- "Camp Overlook"
        expac             = "A Realm Reborn"
    },
    sahagin_neutral = {
        alliedSocietyName = "Sahagin",
        configName        = "Sahagin (Neutral)",
        questGiver        = GetNPCName(1005938), -- "Fyuu"
        mainQuests        = { first = 1374, last = 1378 },
        dailyQuests       = { first = 1379, last = 1388, blacklist = { [1379] = true } },
        x                 = -221.98,
        y                 = -40.86,
        z                 = 35.61,
        zoneId            = 138,
        aetheryteName     = GetPlaceName(223), -- "Aleport"
        expac             = "A Realm Reborn"
    },
    sahagin_recognized = {
        alliedSocietyName = "Sahagin",
        configName        = "Sahagin (Recognized)",
        questGiver        = GetNPCName(1005939), -- "Houu"
        mainQuests        = { first = 1374, last = 1378 },
        dailyQuests       = { first = 1390, last = 1399, blacklist = { [1396] = true } },
        x                 = -244.53,
        y                 = -41.46,
        z                 = 52.75,
        zoneId            = 138,
        aetheryteName     = GetPlaceName(223), -- "Aleport"
        expac             = "A Realm Reborn"
    },
    sahagin_friendly = {
        alliedSocietyName = "Sahagin",
        configName        = "Sahagin (Friendly)",
        questGiver        = GetNPCName(1005940), -- "Seww"
        mainQuests        = { first = 1374, last = 1378 },
        dailyQuests       = { first = 1400, last = 1409, blacklist = { [1409] = true } },
        x                 = -229.13,
        y                 = -40.48,
        z                 = 55.17,
        zoneId            = 138,
        aetheryteName     = GetPlaceName(223), -- "Aleport"
        expac             = "A Realm Reborn"
    },
    ixal_neutral = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Neutral)",
        questGiver        = GetNPCName(1009211), -- "Yazel Ahuatan the Able"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1494, last = 1497 },
        x                 = 155.02,
        y                 = -9.35,
        z                 = 79.24,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    ixal_recognized = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Recognized)",
        questGiver        = GetNPCName(1009212), -- "Methuli Cattlan the Hard"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1504, last = 1508 },
        x                 = 153.60,
        y                 = -9.94,
        z                 = 80.95,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    ixal_friendly = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Friendly)",
        questGiver        = GetNPCName(1009213), -- "Rozol Cattlan the Prudent"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1514, last = 1518 },
        x                 = 162.86,
        y                 = -4.69,
        z                 = 63.50,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    ixal_trusted = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Trusted)",
        questGiver        = GetNPCName(1009214), -- "Tazel Meyean the Lettered"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1498, last = 1503 },
        x                 = 161.57,
        y                 = -6.53,
        z                 = 70.51,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    ixal_respected = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Respected)",
        questGiver        = GetNPCName(1009215), -- "Duzal Meyean the Steady"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1509, last = 1513 },
        x                 = 166.90,
        y                 = -13.60,
        z                 = 106.83,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    ixal_honored = {
        alliedSocietyName = "Ixal",
        configName        = "Ixal (Honored)",
        questGiver        = GetNPCName(1009216), -- "Jezul Ahuatan the Second"
        mainQuests        = { first = 1486, last = 1493 },
        dailyQuests       = { first = 1519, last = 1523 },
        x                 = 161.42,
        y                 = -22.79,
        z                 = 115.27,
        zoneId            = 154,
        aetheryteName     = GetPlaceName(140), -- "Fallgourd Float"
        expac             = "A Realm Reborn"
    },
    vanuvanu = {
        alliedSocietyName = "Vanu Vanu",
        questGiver        = GetNPCName(1016089), -- "Muna Vanu"
        mainQuests        = { first = 2164, last = 2225 },
        dailyQuests       = { first = 2171, last = 2200 },
        x                 = -796.3722,
        y                 = -133.27,
        z                 = -404.35,
        zoneId            = 401,
        aetheryteName     = GetPlaceName(2123), -- "Ok' Zundu"
        expac             = "Heavensward"
    },
    vath = {
        alliedSocietyName = "Vath",
        questGiver        = GetNPCName(1016803), -- "Vath Keeneye"
        mainQuests        = { first = 2255, last = 2260 },
        dailyQuests       = { first = 2261, last = 2280 },
        x                 = 58.80,
        y                 = -48.00,
        z                 = -171.64,
        zoneId            = 398,
        aetheryteName     = GetPlaceName(2018), -- "Tailfeather"
        expac             = "Heavensward"
    },
    moogles = {
        alliedSocietyName = "Moogles",
        questGiver        = GetNPCName(1017171), -- "Mogek the Marvelous"
        mainQuests        = { first = 2320, last = 2327 },
        dailyQuests       = { first = 2290, last = 2319 },
        x                 = -335.28,
        y                 = 58.94,
        z                 = 316.30,
        zoneId            = 400,
        aetheryteName     = GetPlaceName(2046), -- "Zenith"
        expac             = "Heavensward"
    },
    kojin = {
        alliedSocietyName = "Kojin",
        questGiver        = GetNPCName(1024217), -- "Zukin"
        mainQuests        = { first = 2973, last = 2978 },
        dailyQuests       = { first = 2979, last = 3002 },
        x                 = 391.22,
        y                 = -119.59,
        z                 = -234.92,
        zoneId            = 613,
        aetheryteName     = GetPlaceName(2512), -- "Tamamizu"
        expac             = "Stormblood"
    },
    ananta = {
        alliedSocietyName = "Ananta",
        questGiver        = GetNPCName(1024773), -- "Eshana"
        mainQuests        = { first = 3036, last = 3041 },
        dailyQuests       = { first = 3043, last = 3069 },
        x                 = -26.91,
        y                 = 56.12,
        z                 = 233.53,
        zoneId            = 612,
        aetheryteName     = GetPlaceName(2634), -- "The Peering Stones"
        expac             = "Stormblood"
    },
    namazu = {
        alliedSocietyName = "Namazu",
        questGiver        = GetNPCName(1025602), -- "Seigetsu the Enlightened"
        mainQuests        = { first = 3096, last = 3102 },
        dailyQuests       = { first = 3103, last = 3129 },
        x                 = -777.72,
        y                 = 127.81,
        z                 = 98.76,
        zoneId            = 622,
        aetheryteName     = GetPlaceName(2850), -- "Dhoro Iloh"
        expac             = "Stormblood"
    },
    pixies = {
        alliedSocietyName = "Pixies",
        questGiver        = GetNPCName(1031809), -- "Uin Nee"
        mainQuests        = { first = 3683, last = 3688 },
        dailyQuests       = { first = 3689, last = 3716 },
        x                 = -453.69,
        y                 = 71.21,
        z                 = 573.54,
        zoneId            = 816,
        aetheryteName     = GetPlaceName(3147), -- "Lydha Lran"
        expac             = "Shadowbringers"
    },
    qitari = {
        alliedSocietyName = "Qitari",
        questGiver        = GetNPCName(1032643), -- "Qhoterl Pasol"
        mainQuests        = { first = 3794, last = 3805 },
        dailyQuests       = { first = 3806, last = 3833 },
        x                 = 786.83,
        y                 = -45.82,
        z                 = -214.51,
        zoneId            = 817,
        aetheryteName     = GetPlaceName(3179), -- "Fanow"
        expac             = "Shadowbringers"
    },
    dwarves = {
        alliedSocietyName = "Dwarves",
        questGiver        = GetNPCName(1033712), -- "Regitt"
        mainQuests        = { first = 3896, last = 3901 },
        dailyQuests       = { first = 3902, last = 3929 },
        x                 = -615.48,
        y                 = 65.60,
        z                 = -423.82,
        zoneId            = 813,
        aetheryteName     = GetPlaceName(3057), -- "The Ostall Imperative"
        expac             = "Shadowbringers"
    },
    arkasodara = {
        alliedSocietyName = "Arkasodara",
        questGiver        = GetNPCName(1042257), -- "Maru"
        mainQuests        = { first = 4545, last = 4550 },
        dailyQuests       = { first = 4551, last = 4578 },
        x                 = -68.21,
        y                 = 39.99,
        z                 = 323.31,
        zoneId            = 957,
        aetheryteName     = GetPlaceName(3880), -- "Yedlihmad"
        expac             = "Endwalker"
    },
    loporrits = {
        alliedSocietyName = "Loporrits",
        questGiver        = GetNPCName(1044403), -- "Managingway"
        mainQuests        = { first = 4681, last = 4686 },
        dailyQuests       = { first = 4687, last = 4714 },
        x                 = -201.27,
        y                 = -49.15,
        z                 = -273.8,
        zoneId            = 959,
        aetheryteName     = GetPlaceName(3966), -- "Bestways Burrow"
        expac             = "Endwalker"
    },
    omicrons = {
        alliedSocietyName = "Omicrons",
        questGiver        = GetNPCName(1041898), -- "Stigma-4"
        mainQuests        = { first = 4601, last = 4606 },
        dailyQuests       = { first = 4607, last = 4634 },
        x                 = 315.84,
        y                 = 481.99,
        z                 = 152.08,
        zoneId            = 960,
        aetheryteName     = GetPlaceName(3983), -- "Base Omicron"
        expac             = "Endwalker"
    },
    pelupelu = {
        alliedSocietyName = "Pelupelu",
        questGiver        = GetNPCName(1051643), -- "Yubli"
        mainQuests        = { first = 5193, last = 5198 },
        dailyQuests       = { first = 5199, last = 5226 },
        x                 = 770.89954,
        y                 = 12.846571,
        z                 = -261.0889,
        zoneId            = 1188,
        aetheryteName     = GetPlaceName(4595), -- "Dock Poga"
        expac             = "Dawntrail"
    },
    mamoolja = {
        alliedSocietyName = "Mamool Ja",
        questGiver        = GetNPCName(1052560), -- "Kageel Ja"
        mainQuests        = { first = 5255, last = 5260 },
        dailyQuests       = { first = 5261, last = 5288 },
        x                 = 589.3,
        y                 = -142.9,
        z                 = 730.5,
        zoneId            = 1189,
        aetheryteName     = GetPlaceName(4625), -- "Mamook"
        expac             = "Dawntrail"
    },
    yokhuy = {
        alliedSocietyName = "Yok Huy",
        questGiver        = GetNPCName(1054635), -- "Vuyargur"
        mainQuests        = { first = 5330, last = 5335 },
        dailyQuests       = { first = 5336, last = 5363 },
        x                 = 495.40,
        y                 = 142.24,
        z                 = 784.53,
        zoneId            = 1187,
        aetheryteName     = GetPlaceName(4562), -- "Worlar's Echo"
        expac             = "Dawntrail"
    }
}

-------------------
--    Configs    --
-------------------

JobRoles = {
    Machinist = { role = "DoW", jobId = 31 },
    Carpenter = { role = "DoH", jobId =  8 },
    Miner     = { role = "DoL", jobId = 16 }
}

SocietyConfigKeys = {
    { societyKey = "FirstAlliedSociety",  classKey = "FirstClass"  },
    { societyKey = "SecondAlliedSociety", classKey = "SecondClass" },
    { societyKey = "ThirdAlliedSociety",  classKey = "ThirdClass"  },
    { societyKey = "FourthAlliedSociety", classKey = "FourthClass" }
}

--=========================== FUNCTIONS ==========================--

-----------------------
--    Collections    --
-----------------------

function EnableRunCollection()
    if RunCollection then
        Echo(string.format("Finish the active collection run before starting AlliedSocietiesQuests..!!"), LogPrefix)
        LogInfo(string.format("%s Finish the active collection run before starting AlliedSocietiesQuests..!!", LogPrefix))
        return false
    end

    CollectionStarted = true

    local success, reason = StartCollection(Collection, { waitFor = WaitPlugins, timeout = LoadTimeout })
    if not success then
        Echo(string.format("Could not switch to %s: %s..!!", Collection, reason), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s: %s..!!", LogPrefix, Collection, reason))
        return false
    end

    return true
end

function RestoreCollection()
    if not CollectionStarted then
        return true
    end

    if RunCollection and RunCollection.restoreTarget == false and not OwnedQuestId and HasPlugin("Questionable") and QuestionableIsRunning() then
        RunCollection.restoreTarget = nil
        Echo(string.format("Leaving %s on for the active Questionable quest..!!", Collection), LogPrefix)
        LogInfo(string.format("%s Leaving %s on for the active Questionable quest..!!", LogPrefix, Collection))
    end

    CollectionStarted = not EndCollection()

    if CollectionStarted and not RestoreReported then
        RestoreReported = true
        Echo(string.format("Could not restore the previous collections..!!"), LogPrefix)
        LogInfo(string.format("%s Could not restore the previous collections..!!", LogPrefix))
    end

    return not CollectionStarted
end

-------------------
--    Cleanup    --
-------------------

function QuestChanged()
    local current = QuestionableGetCurrentQuestId()
    return current and tostring(current) ~= "" and tostring(current) ~= "0" and tostring(current) ~= tostring(OwnedQuestId)
end

function StopQuest()
    if not OwnedQuestId then
        return true
    end

    if QuestionableIsRunning() and QuestChanged() then
        OwnedQuestId = nil
        Echo(string.format("Another Questionable quest is active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s Another Questionable quest is active. Leaving it running..!!", LogPrefix))
        return false
    end

    if QuestionableStop(LogPrefix, MenuTimeout) then
        OwnedQuestId = nil
        return true
    end

    if not StopReported then
        StopReported = true
        Echo(string.format("Could not confirm Questionable stopped..!!"), LogPrefix)
        LogInfo(string.format("%s Could not confirm Questionable stopped..!!", LogPrefix))
    end

    return false
end

function CloseTimers()
    if not TimersOpened then
        return true
    end

    if IsAddonReady("ContentsInfo") then
        Execute("/callback ContentsInfo true -1")

        if not WaitUntil(function() return not IsAddonReady("ContentsInfo") end, MenuTimeout, PollDelay) then
            if not TimersReported then
                TimersReported = true
                Echo(string.format("Could not close the Timers window..!!"), LogPrefix)
                LogInfo(string.format("%s Could not close the Timers window..!!", LogPrefix))
            end

            return false
        end
    end

    TimersOpened = false
    return true
end

function GiverSelected()
    return GiverTarget and not IsBetweenAreas() and IsInZone(GiverTarget.zoneId) and HasTarget(GiverTarget.name, false, GiverTarget.id)
end

function ReleaseGiver()
    local deadline = os.time() + MenuTimeout
    local closed   = true

    while MenuOpened and GiverSelected() do
        local menu

        if IsAddonReady("SelectIconString") then
            menu = "SelectIconString"
        elseif IsAddonReady("SelectString") then
            menu = "SelectString"
        elseif IsAddonReady("Talk") and not IsAddonReady("SelectYesno") then
            menu = "Talk"
        else
            break
        end

        if os.time() >= deadline then
            closed = false
            break
        end

        if menu == "Talk" then
            Execute("/callback Talk true 0")
            Wait(PollDelay)
        else
            Execute(string.format("/callback %s true -1", menu))

            if not WaitUntil(function() return not GiverSelected() or not IsAddonReady(menu) end, math.max(0, deadline - os.time()), PollDelay) then
                closed = false
                break
            end
        end
    end

    if GiverSelected() and GiverTarget.owned then
        ClearTarget()
    end

    MenuOpened  = false
    GiverTarget = nil

    if not closed then
        Echo(string.format("Could not close the quest giver menu..!!"), LogPrefix)
        LogInfo(string.format("%s Could not close the quest giver menu..!!", LogPrefix))
        return false
    end

    return true
end

function RestoreTextAdvance()
    if not AdvanceStarted or not HasPlugin("TextAdvance") or TextAdvanceSetControl(LogPrefix, false) then
        AdvanceStarted = false
        return true
    end

    if not ReleaseReported then
        ReleaseReported = true
        Echo(string.format("Could not release TextAdvance control..!!"), LogPrefix)
        LogInfo(string.format("%s Could not release TextAdvance control..!!", LogPrefix))
    end

    return false
end

function OnCleanup()
    StopQuest()
    CloseTimers()
    ReleaseGiver()

    if MountOwned and not IsBetweenAreas() then
        MountOwned = IsMounted() and not Dismount(MenuTimeout)

        if MountOwned and not MountReported then
            MountReported = true
            Echo(string.format("Could not dismount after travel..!!"), LogPrefix)
            LogInfo(string.format("%s Could not dismount after travel..!!", LogPrefix))
        end
    end

    RestoreTextAdvance()
    RestoreCollection()

    if type(LogPendingPrompt) == "function" then
        LogPendingPrompt(LogPrefix)
    end
end

-------------------
--    Prepare    --
-------------------

function FindSociety(name)
    for _, society in pairs(AlliedSocietiesTable) do
        if (society.configName or society.alliedSocietyName) == name then
            return society
        end
    end

    return nil
end

function LoadSocieties()
    for _, entry in ipairs(SocietyConfigKeys) do
        local choice = Config.Get(entry.societyKey)
        if choice and choice ~= "None" then
            local name    = choice:gsub("%s*%b[]%s*$", ""):match("^%s*(.-)%s*$")
            local society = FindSociety(name)
            local job     = Config.Get(entry.classKey)
            local role    = choice:match("%[([^%]]+)%]%s*$")
            local kind    = JobRoles[job]
            if not society or not kind or not role or not role:find(kind.role, 1, true) then
                Echo(string.format("Check the society and job for %s..!!", entry.societyKey), LogPrefix)
                LogInfo(string.format("%s Check the society and job for %s..!!", LogPrefix, entry.societyKey))
                return false
            end

            local destination = society.aetheryteName
            local giver       = society.questGiver
            if not destination or not tostring(destination):find("%S") or (ManualQuestPickup and (not giver or not tostring(giver):find("%S"))) then
                Echo(string.format("Could not resolve the travel or quest giver data for %s..!!", name), LogPrefix)
                LogInfo(string.format("%s Could not resolve the travel or quest giver data for %s..!!", LogPrefix, name))
                return false
            end

            table.insert(ToDoList, { name = name, society = society, job = job, jobId = kind.jobId, destination = tostring(destination), giver = giver and tostring(giver) })
        end
    end

    if #ToDoList == 0 then
        Echo(string.format("Select at least one allied society and job..!!"), LogPrefix)
        LogInfo(string.format("%s Select at least one allied society and job..!!", LogPrefix))
        return false
    end

    return true
end

function IdleForTravel()
    return not IsBetweenAreas() and CanTravel() and QuestionableIsRunning() == false and not PathIsRunning() and not PathfindInProgress() and not LifestreamIsBusy()
end

function DialogueOpen()
    return IsAddonReady("SelectIconString") or IsAddonReady("SelectString") or IsAddonReady("SelectYesno") or IsAddonReady("Talk")
end

function PrepareQuests()
    if type(ReadAllowances) ~= "function" or type(WaitUntil) ~= "function" or type(TravelWithRetry) ~= "function" or type(CanTravel) ~= "function" or type(SwitchJob) ~= "function" or type(GetClassJobId) ~= "function" or type(StartCollection) ~= "function" or type(EndCollection) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(QuestionableStartSingleQuest) ~= "function" or type(QuestionableGetCurrentQuestId) ~= "function" or type(QuestionableIsRunning) ~= "function" or type(QuestionableStop) ~= "function" or type(QuestionableIsQuestLocked) ~= "function" then
        Echo(string.format("Refresh MoLib before using Questionable..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh MoLib before using Questionable..!!", LogPrefix))
        return false
    end

    if type(TextAdvanceSetControl) ~= "function" or type(TextAdvanceIsEnabled) ~= "function" or (ManualQuestPickup and (type(InteractTarget) ~= "function" or type(GetAttribute) ~= "function")) then
        Echo(string.format("Refresh MoLib before using TextAdvance or the quest giver..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh MoLib before using TextAdvance or the quest giver..!!", LogPrefix))
        return false
    end

    if not LoadSocieties() then
        return false
    end

    if PathIsRunning() or PathfindInProgress() or LifestreamIsBusy() then
        Echo(string.format("Finish active travel before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Finish active travel before starting..!!", LogPrefix))
        return false
    end

    if HasPlugin("Questionable") and QuestionableIsRunning() then
        Echo(string.format("Another Questionable quest is active. Leaving it running..!!"), LogPrefix)
        LogInfo(string.format("%s Another Questionable quest is active. Leaving it running..!!", LogPrefix))
        return false
    end

    if not EnableRunCollection() then
        return false
    end

    if not WaitForPlayer(LoadTimeout) or not IdleForTravel() or DialogueOpen() then
        Echo(string.format("Check player readiness, movement, queues and Questionable before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Check player readiness, movement, queues and Questionable before starting..!!", LogPrefix))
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

        AdvanceStarted = true

        if not TextAdvanceSetControl(LogPrefix, true) then
            Echo(string.format("Could not acquire TextAdvance control..!!"), LogPrefix)
            LogInfo(string.format("%s Could not acquire TextAdvance control..!!", LogPrefix))
            return false
        end
    end

    return true
end

----------------------
--    Allowances    --
----------------------

function CheckAllowances()
    local timers = Addons.GetAddon("ContentsInfo")
    if not IsAddonReady("ContentsInfo") and not (timers and timers.Exists) then
        TimersOpened = true
        Execute("/timers")
    end

    local count = ReadAllowances(FullAllowances, PollDelay, MenuTimeout)

    if not CloseTimers() then
        return false
    end

    if count == nil then
        Echo(string.format("Could not read the daily quest allowances in Timers..!!"), LogPrefix)
        LogInfo(string.format("%s Could not read the daily quest allowances in Timers..!!", LogPrefix))
        return false
    end

    Remaining = math.min(Remaining or FullAllowances, count)
    LogInfo(string.format("%s Remaining daily quest allowances: %d..!!", LogPrefix, Remaining))
    return true
end

function ReadDailyQuests(entry)
    if IsBetweenAreas() then
        return nil
    end

    local quests  = entry.society.dailyQuests
    local pending = {}
    for id = quests.first, quests.last do
        local accepted = Quests.IsQuestAccepted(id)
        if accepted == nil then
            return nil
        end

        if accepted then
            table.insert(pending, id)
        end
    end

    return pending
end

function PendingQuests(entry)
    local pending
    local ready = WaitUntil(function()
        pending = ReadDailyQuests(entry)
        return pending ~= nil
    end, MenuTimeout, PollDelay)
    if not ready then
        Echo(string.format("Cannot read quests for %s..!!", entry.name), LogPrefix)
        LogInfo(string.format("%s Cannot read quests for %s..!!", LogPrefix, entry.name))
        return nil
    end

    return pending
end

------------------
--    Travel    --
------------------

function TravelToSociety(entry)
    local society = entry.society
    local options = { attempts = TravelAttempts, readyTimeout = LoadTimeout, canContinue = IdleForTravel }
    if not TravelWithRetry(entry.destination, society.zoneId, LogPrefix, options) or not IsInZone(society.zoneId) or not IdleForTravel() or DialogueOpen() then
        Echo(string.format("Could not reach %s for %s..!!", entry.destination, entry.name), LogPrefix)
        LogInfo(string.format("%s Could not reach %s for %s..!!", LogPrefix, entry.destination, entry.name))
        return false
    end

    if GetDistanceToPoint(society.x, society.y, society.z) > GiverRange then
        MountOwned = not IsMounted()

        if not Mount(nil, MenuTimeout) or not IsInZone(society.zoneId) or not IdleForTravel() or not MoveTo(society.x, society.y, society.z, GiverRange, true) then
            Echo(string.format("Could not reach the quest giver for %s..!!", entry.name), LogPrefix)
            LogInfo(string.format("%s Could not reach the quest giver for %s..!!", LogPrefix, entry.name))
            return false
        end
    end

    if not Dismount(MenuTimeout) then
        MountReported = true
        Echo(string.format("Could not dismount at %s..!!", entry.name), LogPrefix)
        LogInfo(string.format("%s Could not dismount at %s..!!", LogPrefix, entry.name))
        return false
    end

    MountOwned = false

    local stopped = WaitUntil(function() return not PathIsRunning() and not PathfindInProgress() end, MenuTimeout, PollDelay)
    if not stopped or not IsInZone(society.zoneId) or not IdleForTravel() or GetDistanceToPoint(society.x, society.y, society.z) > InteractRange then
        Echo(string.format("Could not confirm arrival at the quest giver for %s..!!", entry.name), LogPrefix)
        LogInfo(string.format("%s Could not confirm arrival at the quest giver for %s..!!", LogPrefix, entry.name))
        return false
    end

    if not SwitchJob(entry.job, JobTimeout) or not IsInZone(society.zoneId) or not IdleForTravel() or not GetClassJobId(entry.jobId) then
        Echo(string.format("Could not switch to %s for %s..!!", entry.job, entry.name), LogPrefix)
        LogInfo(string.format("%s Could not switch to %s for %s..!!", LogPrefix, entry.job, entry.name))
        return false
    end

    return true
end

------------------
--    Pickup    --
------------------

function FindDailyOption(entry, pending)
    if not entry.menuType then
        if luanet and luanet.load_assembly then
            luanet.load_assembly("ECommons")
        end

        entry.menuType = luanet and luanet.each and luanet.import_type and Svc and Svc.GameGui and luanet.import_type("ECommons.UIHelpers.AddonMaster+SelectIconString")
    end

    local addon = entry.menuType and Svc.GameGui:GetAddonByName("SelectIconString", 1)
    if not addon or addon.IsNull or not addon.Address or addon.Address == 0 then
        return nil
    end

    local menu = entry.menuType(addon.Address)
    if menu and menu.EntryCount == 0 then
        return false
    end

    if not menu or not menu.EntryCount or not menu.Entries then
        return nil
    end

    if not entry.titles then
        local quests = entry.society.dailyQuests
        local titles = {}

        for id = quests.first, quests.last do
            local title = GetAttribute("Quest", QuestRowOffset + id, "Name")
            if not title or not tostring(title):find("%S") then
                return nil
            end

            titles[tostring(title):lower()] = id
        end

        entry.titles = titles
    end

    local accepted = {}

    for _, id in ipairs(pending) do
        accepted[id] = true
    end

    local count = 0

    for option in luanet.each(menu.Entries) do
        local text = option and option.Text and tostring(option.Text):match("^%s*(.-)%s*$")
        if not text or text == "" then
            return nil
        end

        local id = entry.titles[text:lower()]
        if id and not accepted[id] then
            if type(option.Index) ~= "number" or option.Index < 0 or option.Index % 1 ~= 0 then
                return nil
            end

            return option.Index
        end

        count = count + 1
    end

    if count == menu.EntryCount then
        return false
    end
end

function ManualPickup(entry, before)
    local giver = Entity.GetEntityByName(entry.giver)
    if not giver or giver.Name ~= entry.giver or not giver.EntityId or giver.EntityId == 0 then
        Echo(string.format("Could not identify %s..!!", entry.giver), LogPrefix)
        LogInfo(string.format("%s Could not identify %s..!!", LogPrefix, entry.giver))
        return false
    end

    local id = giver.EntityId

    GiverTarget = { name = entry.giver, id = id, zoneId = entry.society.zoneId, owned = not HasTarget(entry.giver, false, id) }

    if not Target(entry.giver, TargetAttempts, PollDelay, false) or not GiverSelected() or not IdleForTravel() or not IsPlayerAvailable() or DialogueOpen() then
        Echo(string.format("Could not target %s safely..!!", entry.giver), LogPrefix)
        LogInfo(string.format("%s Could not target %s safely..!!", LogPrefix, entry.giver))
        return false
    end

    MenuOpened = true

    if not InteractTarget(entry.giver, id, InteractRange) then
        MenuOpened = false
        Echo(string.format("Could not interact with %s..!!", entry.giver), LogPrefix)
        LogInfo(string.format("%s Could not interact with %s..!!", LogPrefix, entry.giver))
        return false
    end

    local selected = false
    local opened   = false
    local retried  = false
    local menuBy   = os.time() + MenuTimeout
    local deadline = os.time() + PickupTimeout
    while os.time() < deadline and not IsBetweenAreas() and IsInZone(entry.society.zoneId) and QuestionableIsRunning() == false do
        local pending = ReadDailyQuests(entry)
        if pending and #pending > before and IsPlayerAvailable() and not DialogueOpen() then
            MenuOpened = false
            ReleaseGiver()
            return true, true
        end

        if (not selected and not GiverSelected()) or IsAddonReady("SelectYesno") then
            break
        end

        opened = opened or DialogueOpen()

        if GiverSelected() and IsAddonReady("Talk") and (selected or os.time() < menuBy) then
            Execute("/callback Talk true 0")
        elseif not selected and pending and #pending == before then
            local option = false

            if IsAddonReady("SelectIconString") then
                option = FindDailyOption(entry, pending)
            end

            if option == nil and os.time() >= menuBy then
                LogDebug(string.format("%s Could not read the quest menu for %s. Selecting option 0..!!", LogPrefix, entry.name))
                option = 0
            end

            if option == false and not opened and not retried and os.time() >= menuBy and IdleForTravel() and IsPlayerAvailable() then
                retried = true
                menuBy  = os.time() + MenuTimeout

                if not InteractTarget(entry.giver, id, InteractRange) then
                    break
                end
            elseif option then
                selected = true
                Execute(string.format("/callback SelectIconString true %d", option))
            elseif option == false and os.time() >= menuBy and (DialogueOpen() or (IdleForTravel() and IsPlayerAvailable())) then
                if not ReleaseGiver() then
                    return false
                end

                if not WaitForPlayer(MenuTimeout) or DialogueOpen() or not IdleForTravel() or not IsInZone(entry.society.zoneId) then
                    break
                end

                pending = ReadDailyQuests(entry)

                if pending and #pending == before then
                    LogInfo(string.format("%s No more eligible quests for %s..!!", LogPrefix, entry.name))
                    return true, false
                end

                if pending and #pending > before then
                    return true, true
                end

                break
            end
        end

        Wait(PollDelay)
    end

    Echo(string.format("Could not confirm quest pickup from %s..!!", entry.giver), LogPrefix)
    LogInfo(string.format("%s Could not confirm quest pickup from %s..!!", LogPrefix, entry.giver))
    return false
end

------------------
--    Quests    --
------------------

function ReportQuestTimeout(pending)
    Echo(string.format("Quest timeout. Remaining IDs %s..!!", table.concat(pending, ", ")), LogPrefix)
    LogInfo(string.format("%s Quest timeout. Remaining IDs %s..!!", LogPrefix, table.concat(pending, ", ")))
    return false
end

function RunQuest(id, pickup, deadline, pending)
    local retryAt = 0
    while os.time() < deadline do
        local accepted = Quests.IsQuestAccepted(id)
        if accepted == pickup and not IsBetweenAreas() then
            break
        end

        local running = QuestionableIsRunning()
        if running == nil then
            Echo(string.format("Could not read Questionable status for quest %d..!!", id), LogPrefix)
            LogInfo(string.format("%s Could not read Questionable status for quest %d..!!", LogPrefix, id))
            return false
        end

        if running then
            if not OwnedQuestId or QuestChanged() then
                OwnedQuestId = nil
                Echo(string.format("Another Questionable quest is active. Leaving it running..!!"), LogPrefix)
                LogInfo(string.format("%s Another Questionable quest is active. Leaving it running..!!", LogPrefix))
                return false
            end
        else
            OwnedQuestId = nil

            if accepted ~= nil and os.time() >= retryAt and IdleForTravel() and IsPlayerAvailable() and not DialogueOpen() then
                OwnedQuestId = id

                if not QuestionableStartSingleQuest(id) then
                    OwnedQuestId = nil
                    LogDebug(string.format("%s Questionable declined quest %d. Retrying..!!", LogPrefix, id))
                end

                retryAt = os.time() + RetryDelay
            end
        end

        Wait(PollDelay)
    end

    if not StopQuest() then
        return false
    end

    local accepted
    local readable = WaitUntil(function()
        if not IsBetweenAreas() then
            accepted = Quests.IsQuestAccepted(id)
        end

        return accepted ~= nil
    end, math.max(0, math.min(MenuTimeout, deadline - os.time())), PollDelay)
    if not readable then
        Echo(string.format("Cannot read quests after running quest %d..!!", id), LogPrefix)
        LogInfo(string.format("%s Cannot read quests after running quest %d..!!", LogPrefix, id))
        return false
    end

    if accepted ~= pickup then
        if pickup then
            Echo(string.format("Could not accept quest %d..!!", id), LogPrefix)
            LogInfo(string.format("%s Could not accept quest %d..!!", LogPrefix, id))
            return false
        end

        return ReportQuestTimeout(pending)
    end

    if not WaitForPlayer(LoadTimeout) or not IdleForTravel() then
        Echo(string.format("Player or Questionable unavailable after quest %d..!!", id), LogPrefix)
        LogInfo(string.format("%s Player or Questionable unavailable after quest %d..!!", LogPrefix, id))
        return false
    end

    return true
end

function PickupQuests(entry, pending)
    local quests = entry.society.dailyQuests
    local limit  = math.min(SocietyLimit, #pending + Remaining)
    local nextId = quests.first
    while #pending < limit do
        if not IsInZone(entry.society.zoneId) or not IdleForTravel() or not IsPlayerAvailable() or DialogueOpen() then
            Echo(string.format("Cannot start quest pickup for %s safely..!!", entry.name), LogPrefix)
            LogInfo(string.format("%s Cannot start quest pickup for %s safely..!!", LogPrefix, entry.name))
            return false
        end

        if ManualQuestPickup then
            local success, pickedUp = ManualPickup(entry, #pending)
            if not success then
                return false
            end

            if not pickedUp then
                break
            end
        else
            local candidate
            while nextId <= quests.last do
                local id       = nextId
                local accepted = Quests.IsQuestAccepted(id)
                if accepted == nil then
                    Echo(string.format("Cannot read quest %d before pickup..!!", id), LogPrefix)
                    LogInfo(string.format("%s Cannot read quest %d before pickup..!!", LogPrefix, id))
                    return false
                end

                nextId = nextId + 1

                if not accepted and not (quests.blacklist and quests.blacklist[id]) then
                    local locked = QuestionableIsQuestLocked(tostring(id))
                    if locked == nil then
                        Echo(string.format("Could not check the lock status of quest %d..!!", id), LogPrefix)
                        LogInfo(string.format("%s Could not check the lock status of quest %d..!!", LogPrefix, id))
                        return false
                    end

                    if not locked then
                        candidate = id
                        break
                    end
                end
            end

            if not candidate then
                LogInfo(string.format("%s No more eligible quests for %s..!!", LogPrefix, entry.name))
                break
            end

            if not RunQuest(candidate, true, os.time() + PickupTimeout) then
                return false
            end
        end

        local updated = PendingQuests(entry)
        if not updated then
            return false
        end

        if #updated <= #pending then
            Echo(string.format("Could not confirm a new daily quest for %s..!!", entry.name), LogPrefix)
            LogInfo(string.format("%s Could not confirm a new daily quest for %s..!!", LogPrefix, entry.name))
            return false
        end

        Remaining = math.max(0, Remaining - (#updated - #pending))
        pending   = updated
    end

    return true
end

function CompleteQuests(entry)
    local deadline = os.time() + QuestTimeout
    local pending  = PendingQuests(entry)
    while pending and #pending > 0 and os.time() < deadline do
        if not RunQuest(pending[1], false, deadline, pending) then
            return false
        end

        pending = PendingQuests(entry)
    end

    if not pending then
        return false
    end

    if #pending > 0 then
        return ReportQuestTimeout(pending)
    end

    return true
end

----------------
--    Main    --
----------------

function RunAlliedSocietiesQuests()
    if not PrepareQuests() then
        return false
    end

    for _, entry in ipairs(ToDoList) do
        if not CheckAllowances() then
            return false
        end

        local pending = PendingQuests(entry)
        if not pending then
            return false
        end

        if Remaining > 0 or #pending > 0 then
            if not TravelToSociety(entry) then
                return false
            end

            local current = PendingQuests(entry)
            if not current then
                return false
            end

            Remaining = math.max(0, Remaining - math.max(0, #current - #pending))

            if not PickupQuests(entry, current) or not CompleteQuests(entry) then
                return false
            end
        end
    end

    return RestoreTextAdvance() and RestoreCollection()
end

function Finish(success)
    if not success then
        return
    end

    Echo(string.format("AlliedSocietiesQuests script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s AlliedSocietiesQuests script completed successfully..!!", LogPrefix))
end

--=========================== EXECUTION ==========================--

Finish(RunAlliedSocietiesQuests())

--============================== END =============================--
