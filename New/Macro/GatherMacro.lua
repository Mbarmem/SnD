--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
description: Gather Macro - Macro for enabling or disabling Gather collection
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

LogPrefix = "[GatherMacro]"

--=========================== EXECUTION ==========================--

Status = ToggleCollection("Gather")

Echo(string.format("|| Gather %s ||", Status), LogPrefix)
LogInfo(string.format("%s Gather collection: %s", LogPrefix, Status))

--============================== END =============================--
