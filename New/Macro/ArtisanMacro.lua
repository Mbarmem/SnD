--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Artisan Macro - Macro for enabling or disabling Artisan collection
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

LogPrefix = "[ArtisanMacro]"

--=========================== EXECUTION ==========================--

Status = ToggleCollection("Artisan")

Echo(string.format("|| Artisan %s ||", Status), LogPrefix)
LogInfo(string.format("%s Artisan collection: %s", LogPrefix, Status))

--============================== END =============================--
