--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.0
description: HuntTrain Macro - Macro for enabling or disabling HuntTrain collection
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

LogPrefix = "[HuntTrainMacro]"

--=========================== EXECUTION ==========================--

local status = ToggleCollection("HuntTrain")

Echo(string.format("|| HuntTrain %s ||", status), LogPrefix)
LogInfo(string.format("%s HuntTrain collection: %s", LogPrefix, status))

--============================== END =============================--
