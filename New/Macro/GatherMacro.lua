--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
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

local status = ToggleCollection("Gather")

Echo(string.format("|| Gather %s ||", status), LogPrefix)
LogInfo(string.format("%s Gather collection: %s", LogPrefix, status))

--============================== END =============================--
