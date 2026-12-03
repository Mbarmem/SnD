--[=====[
[[SND Metadata]]
author: Mo
version: 2.1.1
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

Status = ToggleCollection("HuntTrain")

Echo(string.format("|| HuntTrain %s ||", Status), LogPrefix)
LogInfo(string.format("%s HuntTrain collection: %s", LogPrefix, Status))

--============================== END =============================--
