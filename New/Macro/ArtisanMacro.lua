--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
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

local status = ToggleCollection("Artisan")

Echo(string.format("|| Artisan %s ||", status), LogPrefix)
LogInfo(string.format("%s Artisan collection: %s", LogPrefix, status))

--============================== END =============================--
