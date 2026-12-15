# Dev changelog

The game is edited by 4 people. **Every change to the game gets an entry here**, newest first, in the same push as the change.
Read the entries since your last session before you start editing.

## How to write an entry

```
## YYYY-MM-DD · <your name> · <game> place v<version saved>
- **What:** one line per change, in plain words.
- **Where:** the scripts, folders or objects you touched (e.g. `ServerScriptService.XianServer`).
- **Why:** the reason, if it is not obvious.
- **Check:** what you tested, and what you did NOT test.
- **Watch out:** anything another dev must know (save format changed, remote renamed, a key now used, ...).
```

Rules:
- One entry per work session. Group small changes under it.
- Write the place version Studio shows after you save (File > Version History), so a change can be rolled back.
- If you change **save data** (`SAVE_KEYS`, a DataStore name, how a value is stored), say so under **Watch out** in bold. A mistake there loses real players' progress.
- Two people never edit the same script at the same time in Team Create. Say in the group chat which script you are working on.

---

## 2026-12-12 · tyrengramm (with Claude) · Peak Martial place v614 (not published)

- **What:**
  - Save safety. An old auto-save loop wrote the save with `SetAsync` even when the player's save had **failed to load**. That could replace a real save with a blank one. The loop is removed; the safe `UpdateAsync` loop already does the same job.
  - Blank-save guard. If a player loaded with progress and the client then sends a save at realm 0, stage 0, 0 rebirths, 0 nirvanas, the server refuses it and warns in the output.
  - Daily backup. On join, the player's loaded save is copied to the DataStore `XianPlayerBackup_v1` (key `player_<UserId>`, at most once per UTC day), so a broken save can be restored by hand.
  - Onboarding funnel. Brand-new players are logged through 6 steps with `AnalyticsService:LogOnboardingFunnelStepEvent`: 1 Joined, 2 Finished tutorial, 3 First minor stage, 4 First major realm, 5 Third major realm, 6 First rebirth. See it in Creator Dashboard > Analytics > Funnels once the game is published. This shows where new players quit.
- **Where:** `ServerScriptService.XianServer` only (search `v16`).
- **Why:** research on similar games (idle and cultivation games on Roblox, Steam and mobile) found lost saves are the most common complaint, and the Roblox docs say Day 1 retention depends on the first-time experience, which can only be improved if you can see where players drop off.
- **Check:** the script compiles. NOT play-tested yet (Play uses the owner's real save).
- **Watch out:** **Funnel step numbers must never be renumbered.** Add new steps with higher numbers. A restore from `XianPlayerBackup_v1` is manual (copy `data` back into `XianPlayerData_v1` / `player_<UserId>`).

## Before 2026-12-12

Earlier history (v10 to v15) is in the Obsidian notes "Peak Martial/00 Overview" to "07 v15" on the owner's PC, and in git history.
