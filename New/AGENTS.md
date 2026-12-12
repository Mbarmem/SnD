# Agent standard for SnD scripts

Every script under `New/` follows this standard. When you add, fix or restyle a
script, make it match. When this file and an older script disagree, this file
wins. Reference scripts: `Weeklies/Crucible.lua` (layout), `Weeklies/LoV.lua`
(queues), `Fates/AtmaFarming.lua` (child macros), `Artisan/CrafterScrips.lua`
(long multi-section script).

## 1. Ground rules

- Use MoLib (`New/MoLib/MoLib.lua`) for anything it already does: waits, travel,
  teleport, collections, Duty Finder, macros, inventory, IPC, logging. Do not
  write a script-local copy of a MoLib helper. If a helper is missing and two
  scripts need it, add it to MoLib.
- Never hard-code gearset slots or verify a switch with a numeric job ID.
  For ordinary switches use MoLib's `SwitchJob(name, timeout)`, for example
  `SwitchJob("Fisher", JobTimeout)`. Check the result and handle failure.
- For equipment changes, use MoLib's `FindJobGearset(jobName)` and keep the
  same selection through `EquipGearset`, `IsGearsetActive` and `SaveGearset`.
  These helpers use the gearset's `Equip()` and `Update()` methods. Confirm
  the intended gearset and job before equipping recommended gear and again
  immediately before saving. Skip ambiguous selections.
- No `pcall`. Guard each risky step with an explicit nil or false check.
- No script-level `local`. Script-level names are PascalCase globals and
  functions are plain `function Name()`. Locals inside functions are fine.
- Never call `/snd stop all` or stop a plugin you did not start (see section 6).
- Every individual wait has a time limit (waiting for a window, the player, a
  zone, a plugin, a queue). A farming loop may run until a target count is
  reached or until the user stops it, when that is the purpose of the script,
  but each step inside it is bounded. The only unlimited wait is one the user
  chose through a setting, such as the MacroChainers `RunTimeout = 0`, and the
  setting description must say that `0` means no limit.
- Do not change behaviour while restyling. Keep restyle and fix commits apart.

## 2. File layout

Sections appear in this order. Big banners use `--====...====--` with the name
centred; sub-banners use the dashed three-line form shown below.

```lua
--[=====[
[[SND Metadata]]
author: Mo
version: 1.3.2
description: Crucible - Boards 1 to 5 through CaZo for weeklies
dependencies:
- source: https://forgejo.mownbox.com/Mo/SnD/raw/branch/main/New/MoLib/MoLib.lua
  name: latest
  type: unknown
configs:
  Team:
    description: Team CaZo fields on each board.
    default: "Farming"
    is_choice: true
    choices:
      - "Farming"
      - "Leveling"
[[End Metadata]]
--]=====]

--=========================== VARIABLES ==========================--

-------------------
--    General    --
-------------------

Team      = Config.Get("Team")
LogPrefix = "[Crucible]"

----------------------------
--    State Management    --
----------------------------

Started = false

--============================ CONSTANT ==========================--

-------------------
--    Timings    --
-------------------

LoadTimeout = 90
PollSeconds = 5

---------------
--    Run    --
---------------

FirstBoard = 1
LastBoard  = 5

--=========================== FUNCTIONS ==========================--

-------------------
--    Cleanup    --
-------------------

-- SND runs this when the script finishes, fails or is stopped
function OnCleanup()
end

-------------------
--    Prepare    --
-------------------

----------------
--    Main    --
----------------

function RunCrucible()
end

function Finish(success)
end

--=========================== EXECUTION ==========================--

Finish(RunCrucible())

--============================== END =============================--
```

Rules for the layout:

- **VARIABLES** holds values that come from settings or change at run time.
  `General` holds the main `Config.Get` values and `LogPrefix`.
  `State Management` holds values the script changes at run time (ownership
  flags, current macro, counters). Larger groups of settings get their own
  heading after these two, never before `State Management` (`Loop`, `Scrips`,
  or `Timings` when the timings are settings, as in the MacroChainers).
- Assign optional strings directly, as in `Food = Config.Get("Food")`.
  Keep defaults in metadata and omit `or ""` from the assignment. Handle
  `nil`, empty strings and whitespace-only values in the function that uses
  the setting.
- **CONSTANT** holds fixed values. `Timings` comes first, then data tables, IDs
  and coordinates in named groups (`Run`, `Items`, `HubCity`...). All fixed
  timeouts and poll intervals live in `Timings`, never as literals inside
  functions.
- **FUNCTIONS:** `Collections` (if used), then `Cleanup`, then `Prepare`, then
  activity sections (`Move`, `Boards`, `Crafting`, `Shop`...), then `Main` last.
  `Main` holds the `Run<Name>()` entry function and `Finish()`.
- **EXECUTION** is one line: `Finish(Run<Name>())`. A script that never ends
  (endless rotation) may call `Run<Name>()` alone.
- Banner names are short nouns (`Move`, `TurnIn`, `Scrip Exchange`). Paired
  scripts (CrafterScrips and FishingScrips, Level and Level(FT), the two
  MacroChainers) keep identical banner names and identical shared functions.
- Align `=` per group, not across the whole block. Align table columns.
- Keep each condition on one line, including boolean expressions in `return` statements.
- 4-space indent, no tabs, no trailing spaces, one blank line between steps.

## 3. Metadata

- Every config has a `description`. Choices are quoted and indented six spaces.
- Numeric configs always give `min`, and give `max` where a real limit exists.
  String defaults are quoted.
- The MoLib dependency always points at the `raw/branch/main` URL above.
- Describe exactly what a setting does, including special values (for example
  `0` meaning no limit, or an empty `Job` meaning stay on the current job).
- Bump `version` on every behaviour change: patch for fixes, minor for new
  behaviour or a changed default. Formatting-only changes do not bump.

## 4. Messages

Every user-facing message is sent twice, to chat and to the log, with the same
text:

```lua
Echo(string.format("Could not teleport to %s..!!", Aetheryte), LogPrefix)
LogInfo(string.format("%s Could not teleport to %s..!!", LogPrefix, Aetheryte))
return false
```

- Build every message with `string.format`, in both `Echo` and `LogInfo`, even
  when nothing is filled in: `Echo(string.format("Leave the duty..!!"), LogPrefix)`.
  Never join message text with `..`. Write a literal percent sign as `%%`.
- Every message ends with `..!!`: chat, `LogInfo` and `LogDebug` alike,
  including progress lines (`"%s Starting board %d: %s..!!"`). Never end with
  `.`, `...` or nothing. When text is appended to a finished message, the
  appended part ends with `..!!` too.
- Progress and diagnostics go to `LogInfo` or `LogDebug` only. Chatty per-loop
  lines (retries, polling) use `LogDebug`.
- Success is always `"<Name> script completed successfully..!!"`.
- Child macro outcomes are logged as `"%s Macro outcome -> %s (%s)..!!"`.
- Messages are ASCII only.

## 5. Failure handling

- A function that can fail returns `true` or `false`. It reports its own failure
  (Echo plus LogInfo) right before `return false`. A caller that receives
  `false` from a function that already reported just returns `false`. A failure
  is reported exactly once and never silently.
- Do not return `false, reason` or build `local message` strings. Extra return
  values are for data (`return true, purchased`), not for error text.
- `Finish(success)` prints the success message and nothing on failure:

```lua
function Finish(success)
    if not success then
        return
    end

    Echo(string.format("Crucible script completed successfully..!!"), LogPrefix)
    LogInfo(string.format("%s Crucible script completed successfully..!!", LogPrefix))
end
```

- `Finish` never calls `OnCleanup()`. SND calls it.
- Count progress (runs, matches, cycles) only after the result is confirmed: the
  result window appeared, the player left the duty and is available again, the
  item count actually changed.

## 6. Ownership and cleanup

- Record ownership before or at the moment you start something: `Started = true`
  once a plugin run begins, `QueueRequested = true` once your queue is sent,
  `CurrentMacro = name` before running a child, `ControlHeld = true` before a
  `/hold`.
- `OnCleanup()` undoes only what this script owns: stop the plugin run it
  started, withdraw its own queue (`DFCancelQueue`), stop its own child
  (`StopRunningMacros(name)` while `IsMacroRunning(name)`), release held keys,
  close windows it opened, restore collections (`EndCollection`).
- Refuse to start if the thing is already running or queued by someone else
  (the plugin is running, `DFGetQueueState() ~= "None"`, the child macro is
  already active, the player is in a duty). Report it and leave it alone.
- Exception: the MacroChainers wait for a listed macro that is already running
  (`WaitForExistingMacro`) without taking ownership. Cleanup never stops a run
  the chainer did not start.
- Plugin settings you change and must restore are captured first and put back in
  cleanup only if you changed them.

## 7. Waits and timing

- Prefer MoLib waits: `WaitForPlayer`, `WaitForAddon`, `WaitForCaZo` and similar.
- Check the result of every travel call, including `Teleport`, `Lifestream` and
  `LifestreamAethernet`. On failure, report the destination and retry
  after a delay or skip the affected task when safe. Keep farming loops active.
  Validate configured destinations at startup where possible so a typo
  cannot trigger endless retries.
  Check for late arrival before retrying. Confirm the zone or a destination
  landmark where possible before moving or interacting.
  The default travel limit is 300 seconds. Pass a shorter limit where needed.
- A hand-written wait uses a real-time deadline from `os.time()`, never a sum of
  requested sleep times:

```lua
local deadline = os.time() + TimeoutMinutes * 60
while CaZoIsRunning() do
    if os.time() >= deadline then
        Echo(...)
        LogInfo(...)
        return false
    end

    Wait(PollSeconds)
end
```

- Check whether the run can still start right before it starts and right before
  you write plugin settings. Something may have changed during travel.

## 8. Child macros

- Run another SND macro with `RunMacroAndWait(name)`. Success means SND reported
  `Completed` for that run. Always log the outcome.
- The script decides what a failed child means. A farming script reports it and
  stops. A chainer logs it and moves on to the next macro in its list.
- Every child run has a limit: pass `runTimeout` from a setting, such as
  `RunTimeoutMinutes` (FATE scripts) or `RunTimeout` (chainers), where `0`
  means no limit and the description says so.
- Set the ownership global before the call, clear it after.
- A child that can end quickly without doing work (FATE downtime) gets a pause
  before relaunching, not a stop condition, unless the user asked for a cap.

## 9. MoLib changes

- Mirror neighbouring functions. Separate functions with the
  `--------------------------------------------------------------------` line.
- Doc lines (`---`) contain no quote characters: no `"` and no `'`. Reword
  possessives (`the name of the board`). No summary line ends in a full stop.
- Give each optional parameter an `@overload` line, and describe every `@param`
  and `@return`.
- No rationale comments in MoLib. Only `---` docs and section banners.
- MoLib keeps its own return style; the script message rules in section 4 do not
  apply inside it. Log with `LogDebug("[MoLib] Function: ...")`.
- Scripts load MoLib from Forgejo. Ship a MoLib change in the same push as the
  scripts that need it, then refresh the SND dependency cache
  (`SomethingNeedDoing\cache\dependencies\`) before testing in game.

## 10. Workflow

- **Audit.md** (repo root, untracked) holds one entry per open finding. Update
  an entry in place, tag remarks with your agent tag (`[Agent 1]`), and remove
  the entry when it is resolved. Pending in-game checks stay as one short line.
  Review history and test results go in chat, not in the file. Write it as
  UTF-8 with LF line endings.
- **Commits:** the subject starts with the emoji for its type, then the
  conventional type and scope:
  `🐛 fix(weeklies): ...`, `♻️ refactor(molib): ...`, `✨ feat(...)`,
  `🎨 style(...)`, `🧹 chore(...)`, `🔖 chore(...)` for releases. Copy from
  `git log --format=%s` if unsure. Check other agents' commits for the prefix
  before pushing.
- Work on one script (or one script pair) at a time. Finish it, get it reviewed
  and committed, and move on to the next only when the user says so.
- Commit and push only when the user asks. One script (or one script pair) per
  fix commit.
- Files are ASCII Lua. CRLF in the working copy is fine; git stores LF.

## 11. Before you hand a script back

- [ ] Layout and banners match section 2; `Timings` leads CONSTANT; `Main` is
      last before EXECUTION.
- [ ] No script-level `local`, no `pcall`, no `/snd stop all`, no tabs.
- [ ] Every `Echo` has a matching `LogInfo` with the same text, built with
      `string.format`. Every message, log-only lines included, ends in `..!!`.
- [ ] Every `return false` is reported once, by itself or its callee.
- [ ] Every wait has a deadline unless a setting makes it unlimited; every
      fixed timeout lives in `Timings`.
- [ ] `OnCleanup` stops only what this script started.
- [ ] Metadata descriptions are accurate and the version is bumped if behaviour
      changed.
- [ ] Paired scripts still match each other.
- [ ] Your test harness passes, and the in-game checks you could not run are
      listed in the Audit.md entry.
