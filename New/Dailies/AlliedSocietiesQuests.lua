--[=====[
[[SND Metadata]]
author: Mo
version: 2.2.1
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
QuestsStarted     = false
ReleaseReported   = false
TimersReported    = false
MountOwned        = false
MountReported     = false
Remaining         = nil

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout = 90
JobTimeout  = 10
MenuTimeout = 10
ReloadDelay = 15
PickupDelay = 0.1
ManualDelay = 1
QuestDelay  = 2
PollDelay   = 0.2

---------------
--    Run    --
---------------

Collection  = "Dailies"
WaitPlugins = { "Artisan", "Questionable", "RotationSolver", "TextAdvance" }

-----------------------
--    Allied Data    --
-----------------------

FullAllowances = 12
SocietyLimit   = 3
GiverRange     = 2
InteractRange  = 7
TravelAttempts = 3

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
    if QuestsStarted and HasPlugin("Questionable") then
        Execute("/qst stop")
        QuestionableClearQuestPriority()
        QuestsStarted = false
    end

    CloseTimers()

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
    if type(Echo) ~= "function" or type(LogInfo) ~= "function" then
        error(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
    end

    if type(HasPlugin) ~= "function" or type(GetNPCName) ~= "function" or type(GetPlaceName) ~= "function" or type(Execute) ~= "function" or type(Wait) ~= "function" or type(LogPendingPrompt) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(IsAddonReady) ~= "function" or type(IsBetweenAreas) ~= "function" or type(WaitForPlayer) ~= "function" or type(IsPlayerAvailable) ~= "function" or type(IsPlayerCasting) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(IsInZone) ~= "function" or type(GetDistanceToPoint) ~= "function" or type(IsMounted) ~= "function" or type(Mount) ~= "function" or type(MoveTo) ~= "function" or type(Dismount) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(PathIsRunning) ~= "function" or type(PathfindInProgress) ~= "function" or type(PathStop) ~= "function" or type(LifestreamIsBusy) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(ReadAllowances) ~= "function" or type(WaitUntil) ~= "function" or type(TravelWithRetry) ~= "function" or type(CanTravel) ~= "function" or type(SwitchJob) ~= "function" or type(GetClassJobId) ~= "function" or type(StartCollection) ~= "function" or type(EndCollection) ~= "function" then
        Echo(string.format("Refresh the MoLib dependency in SND before starting..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh the MoLib dependency in SND before starting..!!", LogPrefix))
        return false
    end

    if type(QuestionableIsRunning) ~= "function" or type(QuestionableIsQuestLocked) ~= "function" or type(QuestionableClearQuestPriority) ~= "function" or type(QuestionableAddQuestPriority) ~= "function" then
        Echo(string.format("Refresh MoLib before using Questionable..!!"), LogPrefix)
        LogInfo(string.format("%s Refresh MoLib before using Questionable..!!", LogPrefix))
        return false
    end

    if type(TextAdvanceSetControl) ~= "function" or type(TextAdvanceIsEnabled) ~= "function" or (ManualQuestPickup and (type(Target) ~= "function" or type(Interact) ~= "function")) then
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

    local pending = {}
    for _, society in pairs(AlliedSocietiesTable) do
        if society.alliedSocietyName == entry.society.alliedSocietyName then
            for id = society.dailyQuests.first, society.dailyQuests.last do
                local accepted = Quests.IsQuestAccepted(id)
                if accepted == nil then
                    return nil
                end

                if accepted then
                    table.insert(pending, id)
                end
            end
        end
    end

    table.sort(pending)
    return pending
end

function PendingQuests(entry)
    local pending = ReadDailyQuests(entry)
    while pending == nil do
        Wait(PollDelay)
        pending = ReadDailyQuests(entry)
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

function PickupQuests(entry)
    local maxToAccept = math.min(SocietyLimit, Remaining)

    if ManualQuestPickup then
        for i = 1, maxToAccept do
            local acceptedNow = #PendingQuests(entry)
            if acceptedNow >= SocietyLimit then
                break
            end

            Target(entry.giver)
            Interact(entry.giver)

            local menuStart  = os.time()
            local menuOpened = false

            repeat
                if IsAddonReady("SelectIconString") then
                    menuOpened = true
                    break
                end

                if os.time() - menuStart > MenuTimeout then
                    LogInfo(string.format("%s Timed out waiting for quest window from '%s'..!!", LogPrefix, entry.giver))
                    break
                end

                Wait(ManualDelay)
            until false

            if not menuOpened then
                LogInfo(string.format("%s Skipping manual pickup attempt %d/%d for '%s'..!!", LogPrefix, i, maxToAccept, entry.name))
                break
            end

            Execute("/callback SelectIconString true 0")

            local busyStart = os.time()

            repeat
                if IsPlayerAvailable() then
                    break
                end

                if os.time() - busyStart > MenuTimeout then
                    LogInfo(string.format("%s Timed out waiting for manual quest pickup %d/%d to complete for '%s'..!!", LogPrefix, i, maxToAccept, entry.name))
                    break
                end

                Wait(ManualDelay)
            until false

            acceptedNow = #PendingQuests(entry)
            LogInfo(string.format("%s Accepted %d/%d quest(s) via quest giver..!!", LogPrefix, i, maxToAccept))
        end
    else
        local timeout
        local quests           = entry.society.dailyQuests
        local blacklist        = quests.blacklist or {}
        local acceptedCount    = 0
        local blacklistedCount = 0

        for questId = quests.first, quests.last do
            if acceptedCount >= maxToAccept then
                break
            end

            if not QuestionableIsQuestLocked(tostring(questId)) then
                if blacklist[questId] then
                    blacklistedCount = blacklistedCount + 1
                else
                    QuestsStarted = true
                    QuestionableClearQuestPriority()
                    QuestionableAddQuestPriority(tostring(questId))
                    timeout = os.time()

                    repeat
                        if not QuestionableIsRunning() and not Quests.IsQuestAccepted(questId) then
                            Execute("/qst start")
                        elseif IsPlayerCasting() then
                            Actions.CancelCast()
                        elseif PathIsRunning() then
                            PathStop()
                        elseif os.time() - timeout > ReloadDelay then
                            LogInfo(string.format("%s Took more than %d seconds to pick up the quest. Reloading..!!", LogPrefix, ReloadDelay))
                            Execute("/qst reload")
                            timeout = os.time()
                        end

                        Wait(PickupDelay)
                    until Quests.IsQuestAccepted(questId)

                    Execute("/qst stop")
                    QuestionableClearQuestPriority()

                    if Quests.IsQuestAccepted(questId) then
                        acceptedCount = acceptedCount + 1
                        LogInfo(string.format("%s Accepted %d/%d quest(s) via Questionable..!!", LogPrefix, acceptedCount, maxToAccept))
                    end
                end
            end
        end

        if acceptedCount < maxToAccept and blacklistedCount > 0 then
            LogInfo(string.format("%s %s | Eligible Quest(s): %d/%d | Blacklisted Quest(s): %d..!!", LogPrefix, entry.name, acceptedCount, maxToAccept, blacklistedCount))
        else
            LogInfo(string.format("%s %s | Eligible Quest(s): %d/%d..!!", LogPrefix, entry.name, acceptedCount, maxToAccept))
        end
    end
end

------------------
--    Quests    --
------------------

function CompleteQuests(entry)
    local pending = PendingQuests(entry)
    QuestsStarted = true

    for _, id in ipairs(pending) do
        QuestionableAddQuestPriority(tostring(id))
    end

    repeat
        if not QuestionableIsRunning() then
            Execute("/qst start")
        end

        Wait(QuestDelay)
        pending = ReadDailyQuests(entry)
    until pending ~= nil and #pending == 0

    Execute("/qst stop")
    QuestionableClearQuestPriority()
    QuestsStarted = false
end

----------------
--    Main    --
----------------

function RunAlliedSocietiesQuests()
    if not PrepareQuests() then
        return false
    end

    for _, entry in ipairs(ToDoList) do
        WaitForPlayer()

        if not CheckAllowances() then
            return false
        end

        local pending = PendingQuests(entry)
        if Remaining > 0 or #pending > 0 then
            if not TravelToSociety(entry) then
                return false
            end

            PickupQuests(entry)

            if #PendingQuests(entry) > 0 then
                CompleteQuests(entry)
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
