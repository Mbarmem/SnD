--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: Automation Macro - Macro for enabling or disabling Automation collection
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

LogPrefix = "[AutomationMacro]"

--=========================== EXECUTION ==========================--

local status = ToggleCollection("Automation")

Echo(string.format("|| Automation %s ||", status), LogPrefix)
LogInfo(string.format("%s Automation collection: %s", LogPrefix, status))

--============================== END =============================--
