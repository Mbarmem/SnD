--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Fates Macro - Macro for enabling or disabling Fates collection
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

LogPrefix = "[FatesMacro]"

--=========================== EXECUTION ==========================--

Status = ToggleCollection("Fates")

Echo(string.format("|| Fates %s ||", Status), LogPrefix)
LogInfo(string.format("%s Fates collection: %s", LogPrefix, Status))

--============================== END =============================--
