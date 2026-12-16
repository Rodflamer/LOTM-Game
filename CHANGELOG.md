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

## 2026-12-15 · tyrengramm (with Claude) · Peak Martial place v622 (not published)

**What:** Three changes: no passive Qi, hidden secret requirements, and a branching story map.
- **No passive Qi.** Qi now only comes from cultivating (pressing, holding C, the Auto-Cultivate pass, or story loops you start) and from story rewards.
  - The idle "breathing" added in v619 is gone.
  - "While you were away" now gives Spirit Stones only, no Qi.
  - The tutorial and the "Sleep" secret text now say so.
- **Hidden secret requirements.** The Hall of Secrets no longer shows "To unseal: <requirement>". Each sealed page shows a unique hint name instead (e.g. "The Calloused Palm" = cultivate 200 times, "The Second Cradle" = reincarnate once). The real name and the lore appear once you understand it.
- **A branching story map.** Any chapter whose choices all led to the same next chapter now has a detour.
  - One of its choices (an added one where possible) turns onto a side road, built from 12 detour scenes with 3 choices each (good +4 / neutral 0 / dark −4, with small insight, Qi or stone rewards).
  - The side road rejoins the main road. A quarter of the detours are two scenes long, and a few cut past the next chapter when that chapter sets no flags.
  - Result in game: 1,780 chapters, 702 of them detour scenes, and almost no straight runs left.
  - The map now hangs each chapter on its main-road predecessor, so every detour shows as a visible fork that rejoins. Merge curves are drawn brighter.

**Where:**
- `XianNav` `N.tick` (breathing removed).
- `XianPanels` `P.qol` (offline Qi = 0) and the tutorial text.
- `XianTabs` `HINT` table and `T.library`.
- `XianExpand` `E.DETOUR` and `E.branch` (runs after `E.choices` in `E.install`; `E.stats.detours`).
- `XianFlow` `F.layout` (node `det`, the parent rule) and the curve colour.
- Repo copies updated: `new/XianExpand.luau`, `new/XianFlow.luau`, `new/XianNav.luau`, `new/XianPanels.luau`, `new/XianTabs.luau`.

**Check:**
- Stand still on Cultivate: Qi must not move.
- Secrets tab: no requirement text, only hint names.
- Story map → Whole story: forks and rejoins everywhere.
- Pick a choice that says "Turns off onto a side road": you get a detour scene that leads back.

**Watch out:**
- Detour ids are `<chapter>_way` and `<chapter>_way2`, and they are marked `detour = true`.
- A choice that is turned onto a detour keeps its flag and req. Only `leadsTo` changes.
- To keep a chapter straight on purpose, give it two different destinations or mark it `bespoke`.
- Hint names are by position in `SEC`. If you add or reorder secrets, update `HINT` to match.

## 2026-12-15 · tyrengramm (with Claude) · Peak Martial place v620 (not published)

**What:** New intro and title screen, plus a consistency pass.
- The intro is now an ink-mountain night scene with a moon, mist and rising Qi motes. It shows 武道巅峰 / PEAK MARTIAL / A CULTIVATION STORY, can be skipped (click, tap, Space or Enter), and plays once per session.
- The title screen uses the same scenery and title layout, so the intro lifts straight onto it. Returning players see a card with their path, life number, realm, stage and karma, then CONTINUE. New players get one line and BEGIN. After a rebirth, the path cards appear.
- The "While you were away" pop-up now waits until you are past the title screen.
- The sidebar no longer sits under Roblox's top-left buttons.
- Old "Xian: Path of Cultivation" names were removed from script headers and the epilogue title ("The Path Continues").

**Where:** new `ReplicatedStorage.XianTitleArt` (the scenery, used by both screens); `StarterGui.XianIntro` (rewritten); `XianNav` `N.start` (title screen) and the sidebar top padding (14 → 70); `XianPanels` `P.qol`; `XianStory` (header and epilogue title); `XianGame` (header comment only). Repo copies updated: `new/XianTitleArt.luau` (new), `src/XianIntro.luau`, `new/XianNav.luau`, `new/XianPanels.luau`. `XianStory` and `XianGame` are not in the repo as current copies.

**Check:** Play on a test DataStore twice, once as a new save (BEGIN) and once as an existing one (CONTINUE card). Press H in game for How to play.

**Watch out:** The intro waits for `XianGui.XStart` (up to 10 s) before it lifts. If you rename that frame, update the intro too.

## 2026-12-15 · tyrengramm (with Claude) · Peak Martial place v619 (not published)

- **What:**
  - **New prologue.** The player (their Roblox username) is 35, on day one of unemployment, playing a game bought with the last of their money. A voice asks "What is your karmic stance?", they panic, trip and die on the desk corner, then wake in the white room. Xian asks the question again, and **the answer is the path** (Beast / Demon / Human). The old path-card screen before the story is gone for first lives. It still appears after rebirth or Nirvana.
  - **First 10 minutes.**
    - Tabs unlock as you climb (stage 1: Quests, Inventory; 2: Realms, Meridians; 3: Body, Work, Ranks, Arsenal; 5: Abode, Story map; 8: Sect, Secrets; realm 2: Forest, Alchemy; stage 20: Rebirth). Each unlock shows a one-line "NEW" toast.
    - During the prologue only Story shows.
    - Rebirthed players and existing saves past a gate see everything.
    - Idle breathing: about 30% of a press per second while not pressing, so there is no dead start.
    - Cultivate cooldown cut from 1.5 s to 0.9 s.
    - Stage-up pop-up; a realm breakthrough gets a full-screen flash.
    - The NEXT box says "Finish the prologue", then "Cultivate to Stage III", and only points at tabs that are open.
    - Title screen says PEAK MARTIAL (was XIAN), and "Click anywhere to begin" is readable.
  - **Tutorial rewritten**: 8 short cards covering every system. The text was stale (it said 15 stages per realm; there are 10). It now opens after the path choice.
  - **Loops take half as long**: goals halved (min 2), intervals 1.5–2.25 s (were 2.5–4 s; authored ones at most 3 s).
  - **Every chapter has at least 3 choices.**
    - 978 choices added. Each is a good, neutral or dark version of an existing choice: same destination, flags and requirements, with different karma.
    - Linear chapters (no choices, only Continue) now get three choices, which need the same loop goals Continue needed.
  - **Arc endings.**
    - All 83 personal arcs now end in an "After: <arc>" chapter: one more beat with three choices (insight, Qi or stones).
    - The 4 endings that came on an arc's first node are now **BAD ENDINGS**: you die, Xian sends you back, and it costs 1% Qi permanently and 2 karma. They are "Keep walking" (The Net), "Break the stone" and "Carve a fourth arrow" (the waystone), and "Give the coin back" (the coin).
  - Personal arcs can no longer interrupt the prologue.
- **Where:**
  - New `ReplicatedStorage.XianExpand` (prologue, aftermaths, bad endings, choice expansion).
  - `XianStoryX`: install hook, loop timings, `{name}` in text, the `setPath` choice field, no arcs while path-less.
  - `XianNav`: tab gates, toasts, pop-up, breathing, BEGIN screen.
  - `XianPanels`: tutorial and NEXT goals.
  - `StarterGui.XianGui.XianGame`: cooldown.
  - `StarterGui.XianIntro`: title.
- **Check:**
  - Played as a brand-new player on a test DataStore through the whole prologue, the stance choice, the tutorial, idle Qi, two stage-ups, unlock toasts and the stage pop-up. No console errors on client or server.
  - The full story graph was checked in Edit: no choice points at a missing chapter.
  - NOT tested: a realm breakthrough flash, the bad endings and aftermaths in play, the tab gates on a rebirthed save, mobile.
- **Watch out:**
  - `XianExpand.install` runs twice per client (first render, then after the async story merge). It must stay idempotent.
  - New choice field `setPath` (story choices can set the path).
  - New save flags: `G.flags.tabOpen[...]`, `pro_*`, `stance_*`, `<arc>_after_*`, `bad_end_<arc>`, `died_once`. **No save keys changed.**
  - Repo copies updated: `new/XianExpand.luau` (new), `new/XianStoryX.luau`, `new/XianNav.luau`, `new/XianPanels.luau`, `src/XianIntro.luau`. `src/XianGame.luau` is an old export and was NOT updated. Its only change is the cooldown line: `agiCD = math.max(0.2, 0.9 - (agility-1)*0.06)`.

## 2026-12-14 · tyrengramm (with Claude) · Peak Martial place v615 (not published)

- **What:**
  - **Story no longer ends early mid-saga.** In acts 20, 25, 27, 28, 30, 31 and 32, the "rest first" choice dropped the player into `ongoing_cultivation`, and the saga could not be picked up again. Each now goes to a rest camp (cultivate there) with a small companion scene, and from there to the next act. The rest camp's choices set the same act flags as the normal "go on" choice.
  - "Continue south. The Second Archive waits." (`second_archive_begins`) now really leads to the Archives Beyond (`a16_entry`) instead of back to `ongoing_cultivation`.
  - **Less linear.** Six places where every choice led to the same next chapter now branch:
    - the eastern range (`world_aftermath_2`)
    - the voice under the seal (`world_crisis_1`)
    - the cultivator without a sect (`council_assembly`, which can skip ahead to `seventh_cultivator`)
    - the old ring of seven stones (`seven_gaps_identified`)
    - the dreaming village and the abandoned camp (`new_threat_emerges`)
  - 23 new chapters in all; the story now has 984.
- **Where:**
  - New `ReplicatedStorage.XianStory134`. Its source is in this repo at `PeakMartial/new/XianStory134.luau`.
  - `ReplicatedStorage.XianBridges` gained `M.REWIRE` and `M.rewire`, which re-point the old choices by their flag.
- **Check:**
  - All 984 steps load, and no choice points at a missing chapter.
  - All 14 rewires were applied, and every new chapter has a way in.
  - The story map places all 984 steps.
  - NOT play-tested.
- **Watch out:**
  - To add more branches, add steps to `XianStory134` (or a new `XianStoryNNN`) and add a line to `XianBridges.REWIRE`. Don't edit the 300K `XianStory` module.
  - New flags all start with `pm_`.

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
