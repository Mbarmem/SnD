--[=====[
[[SND Metadata]]
author: Mo
version: 2.0.1
description: Occult Crescent FT Teleportation Helper
plugin_dependencies:
- vnavmesh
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

LogPrefix = "[FTTeleport]"

--=========================== EXECUTION ==========================--

LogInfo(string.format("%s Moving to the Teleportation Sigil...", LogPrefix))
MoveToTarget("Teleportation Sigil")
Interact("Teleportation Sigil")

--============================== END =============================--
