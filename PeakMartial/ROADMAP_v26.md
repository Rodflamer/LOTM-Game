# Peak Martial roadmap (requested 2026-12-17)

Everything from the owner's request of 2026-12-17, sorted into phases. Each phase ships as its own version, gets its own playtest on a test key, and gets a CHANGELOG entry.
**On hold until the owner says so:** the HARD-mode story map (as large as the main one) and the separate art for every cinematic scene.

## Phase A: bugs and tab cleanup (v26)
1. **Bugs:**
   - Clicking instant actions several times opens several confirmations. Only one should open.
   - Karma sometimes resets on breakthrough.
   - Choices that match your alignment (for example Sinister) are sometimes unclickable.
   - Artifacts don't work with the current systems.
   - A full artifact bag blocks new artifacts. Move artifacts into the inventory.
2. **Choices:**
   - Hide the NPC's reply on the card; show it only in the story text afterwards.
   - "Remembered" only for major choices.
3. **Tabs:**
   - Keep only the six main tabs: Cultivate / Story / Quests / Fortune / Rebirth / Self. Each gets one row of subtabs, and no subtab has tabs inside it.
   - Remove the Meridians subtab and the Sect subtab in Quests ("open my sect" moves elsewhere).
   - Merge subtabs that overlap.
   - Bigger text and spacing everywhere, using the Journey tab's text scale for every tab.
4. **Constitutions:** no longer picked from a list. They are only gained in the story (Phase B).
5. **Balance:** lower the multipliers so story progress slows down.
6. **Story map:**
   - No jumps to nodes that have no line.
   - Tidy the layout.
   - Add "Go to arc" for testing, available to all players, with a warning: your cultivation stays as it is, and dying there resets your story and cultivation.

## Phase B: story (v27 onward, several rounds)
1. **Prologue rewrite:** the "dying in the doorway" part becomes the game that can't be got rid of.
   - Each player gets 5-10 tries (random). Each try is a different way to get rid of it: sell it, smash it, bin it, burn it, give it away, refund it, uninstall it, and so on.
   - Each time, the game comes back, always "suspiciously in view".
   - Using every try angers the game and sets the HARD flag:
     - harder choice requirements,
     - slower cultivation,
     - tougher fights,
     - "the world hates you" story beats.
   - The full HARD story map waits until the owner says go. Until then HARD plays the normal map with the penalties.
2. **No linear stretches:**
   - Arcs that end early (owner's image 1: the Xian Addresses Your Nature fan) become long lines of their own.
   - Roads that rejoin the main line (image 2) branch out instead.
   - Each arc gets more choices, so the map looks like a web.
   - A checker script will flag any node with only one way on, and any branch shorter than N chapters.
3. **Kill choices:**
   - When you meet people you can choose to kill them, which starts a fight (Phase C).
   - The card shows the NPC's cultivation level.
4. **Key NPCs:** NPCs flagged as important.
   - Killing one locks you out of their storylines.
   - Rare meetings elsewhere bring them back in other roles. For example, the princess you didn't rescue turns up in a tavern on a secret mission and becomes a friend instead of a lover or a road to the throne.
5. **Sects by alignment:**
   - Each path has a good, a neutral and an evil sect.
   - Drift too far from a sect's alignment and you are expelled. If you drift very far, the sect hunts you.
6. **Constitution arcs:** major arcs, for example a dimension every cultivator enters where you can find dragon bones and fuse them into a Dragon constitution.
   - Each constitution has a death chance based on its rarity.
   - Higher cultivation lowers that chance.

## Phase C: turn-based combat (v28)
1. A battle screen with Codex art. Each move plays its own animation when clicked.
2. **Moves:**
   - 4 per element, 4 per weapon, and a clan ultimate when your clan specialises in your weapon.
   - Damage depends on the move's rarity and is shown on the move.
3. **Arsenal:** you pick the 4 moves you take into a fight, as in Pokémon.
4. **Where fights happen:**
   - kill choices in the story,
   - quests and sect quests (for example, hunting bandits),
   - a new "Seek battle" in Quests that finds a random NPC.
5. **Who you meet in Seek battle:** higher realms are rare at low levels, so there's danger without random deaths.

## Phase D: alchemy, pets and the forest (v29)
1. **Alchemy:**
   - A Codex cauldron scene. You throw in things gathered in the forest, and each item is shown flying in.
   - The cauldron cooks, and its lid blows off.
   - Success and failure play different animations.
   - Rarer pills get bigger animations, for example a dragon rising out of the cauldron and roaring for a Dragon Essence pill.
2. **Pets:** art for each pet at 4 life stages. Older pets give more.
3. **Forest:** new art.

## Phase E: Codex art for every other screen (alongside A-D)
1. **Painted screens:** loading screen, abode upgrades (animated), forest, rebirth skill tree, story map, Hybrid tab (plus an explanation of hybrid paths), Nirvana, Reincarnate, inventory, and path-choice art for each path.
2. **Gacha results:** art matched to what you rolled, for example a saber for a saber or a ball of water for water.
3. **Cultivate tab:** the painted realm must still show progress as the drawn ones did, for example meridians lighting up one by one. The drawn progress effects go back on top of the painting.
4. **On hold:** art for every cinematic scene.

## Suggested order
A first: it is mostly fixes and makes everything easier to read. Then B (story) and C (combat), which depend on each other. Then D. E runs alongside: Codex paints in the background while the code is written.

## Progress (2026-12-17, stopped at the usage limit)
- **Done in the repo only:** compiles, but is NOT in Studio yet and NOT tested.
  - **Confirmations:** only one can be open at a time (`XianStoryX` confirm).
  - **Karma reset removed:** the reset at the start of a life's opening chapter (`XianStoryX`, the former "karma0_" line).
  - **Alignment needs:** an evil need now means "this or darker", a good one "this or better" (`X.check`).
  - **Artifacts:** Luck, Breakthrough and Stone income now count, through `Core.artB` in `Core.luck`, `Core.incomeMult` and `Core.breakChance`.
- **Next:**
  - Show artifacts in the inventory (`T.inventory` in `XianTabs`) with equip and melt buttons, and raise the bag cap of 40 (`P.forge` in `XianPanels`).
  - Then the rest of Phase A.
