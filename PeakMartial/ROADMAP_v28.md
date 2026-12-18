# Peak Martial roadmap v28 (requested 2026-12-18)

Everything from the owner's request of 2026-12-18, sorted into phases. Each phase ships as its own version, is playtested on a test key, gets a CHANGELOG entry, and is noted in Obsidian. Anything left over from ROADMAP_v26 (combat, alchemy, pets, forest art) is carried over here as phase F.

## Done already (2026-12-18)
- v27 part 4 is saved in Studio and pushed (LOTM-Game bd7a769, RobloxNotes bd6c4c7).
- **Second Thoughts** is now one slim 24-pixel line, not a full card (`XianStoryX` `X.slim`).
- **The Cultivate painting** is 420 pixels tall instead of 240 (`XianRealmArt.mount`).
- Both of these are installed in Studio but not playtested yet.

## Decided: instant actions vs choices (owner chose A, built 2026-12-18)
**The problem:** a chapter has two kinds of button. Instant actions can close a choice, and some move the story on (`leadsTo`). Choices always move the story on. So pressing one can throw away the other, and the player can't use both.

**Option A (recommended): instants prepare, choices decide.**
- An instant never moves the story on, and never closes a choice.
- Instead, it changes the choices: it unlocks a new choice, makes one easier, or adds a bonus. For example, "Bribe the guard" adds a choice "Walk in through the open gate".
- When you press a choice, any instants you haven't used are shown first ("You still have 2 things you could do here"), with "Do them first" or "Choose anyway".
- The 300 or so instants that move the story on today become choices.

**Option B: one action per chapter.**
- Instants and choices merge into one list.
- You pick one and the chapter ends.
- This is simpler, but there is less to do in each chapter.

**Option C: instants inside choices.**
- Each choice card gets optional add-ons ("…and take the map", "…and kill the witness").
- You pick a choice plus any add-ons, then confirm.
- This is the most flexible option, but the cards get crowded.

## Phase A: look and feel (v28)
1. **One art style everywhere, like a painted novel:** dark ink-wash, gold and jade light, paper-grain edges, chapter-heading type. Every tab gets a painted backdrop and framed panels instead of flat dark boxes.
2. **Fill the empty space:**
   - Path tree, Story map, Quests, Self, Fortune and Rebirth each get a header painting.
   - Each also gets a side panel showing your realm, alignment and personality, plus a "what's next" card.
   - The tab content gets bigger, so no tab is mostly blank.
3. **Whisper Grove:** a new painted scene in the ink-wash style, with its own soft moving lights. The other forest areas get the same treatment.
4. **Story map as a web:**
   - Nodes are laid out by act, as stars on a scroll.
   - Lines cross between arcs, and the arcs you've visited glow.
   - The long straight runs (owner's screenshot 1) are split up by phase C.
5. **Cinematic mode:**
   - A full-screen reader with the scene's painting behind the text, which types out like a novel page.
   - Choices fade in over the art.
   - It has a toggle, auto-advance, and a "panel" view that shows 2-3 comic panels per scene once that art exists.

## Phase B: who you are (v29)
1. **Personality questionnaire:**
   - In the White Room, Xian asks 20 questions, framed as getting to know you: "What would you do with a found purse?" "Which do you fear more: being forgotten or being hated?"
   - The questions are drawn from a pool of about 60, so two players rarely get the same 20.
   - The answers score 20 personalities.
2. **The 20 personalities:** Stoic, Zealot, Schemer, Deranged, Gentle, Coward, Glutton for Power, Loyal Hound, Wanderer, Vengeful, Joker, Martyr, Miser, Romantic, Scholar, Paranoid, Proud, Hollow, Feral, Saint-in-Waiting.
3. **Strain (mental state):**
   - Every choice has a tone: cruel, kind, cowardly, reckless, deceitful, and so on.
   - Each personality reacts to tones. Some raise its Strain, some calm it, and some it craves.
   - For example, a Deranged player who keeps doing evil climbs toward Madness. A Gentle player who keeps doing evil cracks.
4. **What Strain does:**
   - At 50% Strain, some choice text changes: you hear yourself say it differently.
   - At 75%, "intrusive" choices appear, and some normal choices lock ("You can't bring yourself to").
   - At 100%, a Breakdown arc starts for your personality: Madness, Despair, Zealotry, or something else. It can change your personality, and it opens storylines of its own.
5. **Inclinations:** some personalities get easier requirements on choices that match them. For example, a Schemer pays less to lie.
6. **A Personality section on the Self tab:** your type, your traits, your Strain meter, and what calms or harms you.
7. **Mental effects of cultivation and alignment:** each realm breakthrough adds a short inner-monologue scene that differs by alignment, so a demonic cultivator hears hunger and a righteous one hears doubt.

## Phase C: the story, much bigger and much deeper (v30 onward, many rounds)
1. **About "100x":**
   - The game has about 2,350 chapters today. 100x would be 235,000, which no one can write or check.
   - The realistic target is about 3 to 5 times as much story, reached in rounds of about 300 to 500 chapters, focused where the map is straightest.
   - The web shape comes from structure, not raw count. The plan uses **branch and bottleneck** (stories split, then meet again at big beats) plus **state**: what you did changes the later text and choices, without copying whole branches.
2. **Rules for every arc:**
   - At least 3 real choices per decision.
   - No run of more than 2 chapters with a single way on.
   - Every arc crosses into at least 2 other arcs.
   - Every key NPC appears in at least 3 arcs, in different roles depending on what you did to them.
   - The branch checker (`XianBraid`) enforces all of this.
3. **Depth (novel quality):**
   - Every chapter opens with the place: what it looks like, smells like, who is there.
   - Every named NPC gets a description: face, clothes, cultivation aura, how they talk, what they want.
   - The player is described: your body, your clothes, your aura at your realm, the marks your path left on you.
   - Unclear chapters get rewritten. Every choice says plainly what you are doing.
4. **World bible** (a new document; the game's own world, no names or plots copied from other books):
   - **The normal world** is inspired by the layered mystery of *Shadow Slave*. It starts as a familiar cultivation world, then reveals older layers: lost dynasties, a Spell-like rule that pulled you in, regions where the laws themselves differ, and gods ranked and forgotten. Questions are answered slowly and some are never answered.
   - **HARD mode** is inspired by *Reverend Insanity*. The world is cold and selfish, everyone bargains, kindness is rare and costly, and cleverness beats power. HARD gets its own darker version of key scenes and its own map (the roadmap v26 hold, now unblocked).
   - **More research:** the classic cultivation novels (*Coiling Dragon*, *I Shall Seal the Heavens*, *Lord of the Mysteries* for the mystery structure) for realm logic, sect politics, the economy of pills and treasures, and how a slow reveal keeps readers going.
5. **STORY_BREAKDOWN update:** for every arc, its premise, what its choices do, and how the NPCs you meet change you and the story.

## Phase D: art for the story (alongside C)
- **For every scene, the comic-book feel:** 1 establishing painting plus 1 to 2 action panels per chapter.
- **Estimate for all current arcs** (about 2,350 chapters, at about 35 seconds per Codex image):

| Scope | Images | Codex time |
|---|---|---|
| One painting per chapter | about 2,350 | about 23 hours |
| One painting + 1 panel per chapter | about 4,700 | about 46 hours |
| One painting + 2 panels per chapter | about 7,050 | about 69 hours |
| Beginnings only, every chapter in the first act of all 33 beginnings | about 600 | about 6 hours |

- Codex also has usage limits, so in practice this is about **1 to 2 weeks** of overnight runs for one image per chapter.
- Then you import the images in batches. Creator Hub takes about 50 per upload, so 2,350 images is about 47 uploads.
- The order is beginnings first (you asked for these), then landmarks, then the rest by how often players reach them.

## Phase E: fights and missed systems (carried over from v26)
1. **Turn-based combat (v26 phase C):** a painted battle screen, 4 moves per element and per weapon, a clan ultimate, an arsenal of 4, kill choices that start fights, and Seek Battle.
2. **Alchemy, pets, forest art (v26 phase D).**
3. **Leftovers from v26 phase A:** artifacts in the inventory with equip and melt buttons, a bigger bag, and a "Go to arc" warning.

## Suggestions for existing systems
- **Too many currencies and multipliers:**
  - The Qi breakdown has more than 20 factors. Group them into 5 headings (Body, Path, Gear, World, Story).
  - Show one "why is my Qi this" line on the Cultivate tab.
- **Choice requirements:** show the closest requirement you are missing ("needs Sinister 2, you are Sinister 1"), not the whole list.
- **The story is hard to find again:** add a "Where am I" button on the map that centres on your chapter and shows the last 5 choices you made.
- **Hard mode feedback:**
  - Show a small HARD badge on the HUD.
  - Mark every penalty where it applies, with "+25% (HARD)" on foes.
- **Save safety:**
  - Make a backup of the save before every breakthrough and rebirth.
  - Add a "restore yesterday" button in Settings for players who lose progress.
- **Onboarding:** the first 10 minutes throw many tabs at once. Open tabs one at a time as the story reaches them.
- **Fortune (gacha):** add a pity counter and show the odds on the roll screen.

## Suggested order
Owner picks the instant/choice option, then: A (look) -> B (personality) -> C round 1 (beginnings, deepened + branched) with D beginnings art -> E combat -> further C rounds.
