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

## 2026-12-27  v28 part 111: the Story map branches outward (place v1096)

### Bugs
- **The Story map no longer has a long column of one-dot branches.** Every scene that no choice pointed at used to be pinned to the start: 405 branches, 217 of them a single dot. Now fewer than ten branches leave the start. (XianFlow)
- A story you had lived part of used to unfold all its other chapters onto the start as well. They are now one branch after the last chapter you lived. (XianFlow)

### Added
- **Scenes hang where they really happened in your life.** The game notes any step the story takes that no choice had written down, wandering scenes included. (XianStoryX)
- Side scenes run on to the chapter where you rejoin the story. (XianFlow)
- **Stories you haven't lived show how long they are**: up to ten small steps before the diamond, with nothing given away. (XianFlow)
- "On the road": travel scenes with no fixed place are one branch until you meet them. (XianFlow)
- A lasting check for the map, with a real life of 289 chapters in it. (test/map_check.luau, test/map_life.json)

### Polish
- "Every road" leaves out chapters that only another kind of life can reach, and old side scenes nothing leads to any more.

### Checked
- All 33 story checks pass, the new map check among them.
- Live by script on two test saves: a human life of 289 chapters and a beast life of 304. The first one found the unfolding bug, which was then fixed. On the second, every lived chapter was on the map, all 146 noted steps were drawn, 4 branches left the start under "Every road", and there were no errors on the server or the client.
- "My road" and "Every road" both looked at on screen, zoomed in and out.
- Not tested on a phone, and older saves were only tried in the offline check.

### Watch out
- **Save data: `storyFlow.jumps` now holds up to 400 steps instead of 120, and there is a new small field, `storyFlow.genFrom`.** Older saves work without them; the map works out the place from where a scene let you go.
- "Every road" takes about 0.7 of a second to draw after a long life.

---

## 2026-12-27  v28 part 110: the opening pages, painted one by one (place v1093)

### Added
- **All 44 opening pages now have their own painting**: the room and the laptop, every attempt to get rid of the game, the White Room floor opening, the fall, and one landing for each kind of life. 32 had no painting of their own before, and 12 older ones were replaced. (XianArtCh, XianArt)

### Polish
- Five landings looked like the same falling figure, so each was painted again as its own scene: the wolf den, the weaver's loom, the ring of lanterns, the net between four towers, and the ditch by the road. The laptop in the river is now the laptop back in the fridge. (gen_v57.py)

### Checked
- All 44 looked at before uploading, and Roblox approved every one (Story painting 693 to 736).
- Live on a test save: all 44 load, every chapter with its own painting is handed the right one, and no two share a picture. Three were seen on their story pages. No errors on the server or the client.
- All 32 story checks pass.

### Watch out
- 2,651 chapters now have a painting in the chapter list. The rest still show a stand-in until theirs is painted.

---

## 2026-12-27  v28 part 109: 163 paintings, and the painter starts from page one (place v1087)

### Added
- **163 new story paintings in the game**, one chapter each: the first 76 chapters of the newer main stories, the first 60 fork chapters, and 27 others. Roblox approved every one. (XianArtCh)

### Polish
- The painter now works from the first page of the story outwards and skips nothing. The opening pages come first, then every road in order, then the generated side scenes. No scene will share a picture. (gen_art.ps1, gen_v28e.py)
- Thirteen opening pages (the flat, before the fall) now each have their own picture idea. Six of the first ones painted looked too much alike, so they are being painted again. (gen_v57.py)
- Two finished paintings were held back because they came too close to Roblox's rule on violence, and are queued to be painted again without weapons pointed at anyone: sq_pupil_o1 and dm_coup.

### Checked
- All 163 looked at before uploading.
- The game's list holds 2,619 chapter paintings and no two chapters share one. Live on a test save, every one is handed to its own chapter.
- The 138 paintings for the newer main stories and forks were loaded one by one in Studio. One of them was seen on its story page. No errors on the server or the client.
- All 32 story checks pass.

### Watch out
- Most chapters still have no painting of their own yet, so a painting of the place, the act or the story stands in until theirs is done.
- The new opening paintings (in art/out/modern) are painted but not uploaded.

---

## 2026-12-27  v28 part 108: the road that won't have you (place v1086)

### Added
- **A third road out of Stonegate (Act 4): the road that won't have you.** You go on ahead by yourself, and the road up turns you round. It lets the other three past. You stay at the bend until it will let you by. (XianFork21, XianFork22)
- 14 chapters after the question, with four endings: Fair, Later; Nobody Here Knows How; An Ordinary Cold; In the Autumn (the dark one).
- What you are decides what you can do. One chapter is about your element, one about the weapon you picked (you only see your own), and one asks who taught you to breathe.
- Each ending costs you something: your shape, your turn, your cultivation, or everybody you knew.
- Saying nothing is one of the choices, and it is remembered.
- 14 lines that remember what you did before, seven of them about what you said you wanted on the fourth night.
- Three days of afterwards for each ending, and Xian remembers each one in your next life. (XianPast, XianPastT)
- A Will choice written for each of the 14 chapters. (XianWillS)

### Polish
- A story choice can now be shown only to the person it is for. (XianMains)

### Checked
- All 32 story checks pass. The fork check covers 15 ways in, 195 chapters, 44 endings and 112 things that come back, plus every element, weapon and teacher on this road.
- Played live on a test save, by script: all four endings by two different routes each, and the three days after. No errors on the server or the client.
- The choices not taken on those eight routes, and the lines that come back, were checked by the story checks, not live.
- One chapter looked at on screen, with the locked choices greyed out.
- No paintings for these chapters yet. A painting of the place stands in.

### Watch out
- **Save data: new flags starting mf_r_.** Old saves are fine.
- One more road from this question is still to be written.

---

## 2026-12-27  v28 part 107: what do you want? (place v1084)

### Added
- **What do you want?** On the fourth night, by the fire, you are asked once and nobody hears the answer: to be strong, to go home, to know why it was you, for somebody to notice you'd gone, or you don't know. (XianMain7)
- **An offer in Act 16.** Each answer meets its own chapter on the river, where you can have it now, for a price. You can pay, hold on, let it go, or earn it another way. The last one needs who taught you to breathe, your element, or your bare hands.
- **A price that shuts a door.** What you paid with is gone. One choice in Act 25, 32 or 33 stays shut because of it, and says why.
- **The you who got it (Act 29).** You meet yourself with the thing you wanted, and decide if you still want it.
- **Five new endings** from the High Room, one for each answer, open only if you carried it there: The Floor; The Kettle; Would Keep On Asking; All There; No Particular Reason. (XianMain8)
- 18 lines in Acts 4, 22 and 33 that remember your answer and what you did about it.
- Three days of afterwards for each ending, and Xian remembers each one in your next life. (XianPast, XianPastT)
- A Will choice written for each of the 11 chapters. (XianWillS)

### Bugs
- The new way out of the High Room was folded away under "More paths". It now stands with the other endings. (XianMains)

### Checked
- 32 story checks pass, one of them new: 189 things about this storyline.
- Played live on a test save, by script: all five answers, earned and paid, from the fire to the ending and the three days after, plus holding on and letting go for each. No errors on the server or the client.
- The High Room fix was checked with real clicks for one ending (All There).
- A life that was never asked goes straight on, so old saves are not stopped.
- Measured again: main road choices still mostly rejoin within two chapters. This round adds later consequences, it does not change that.
- No paintings for these chapters yet. A painting of the place stands in.

### Watch out
- **Save data: new flags starting want_ and wt_.** Old saves are fine. A save already past the fourth night will not be asked in this life.

---

## 2026-12-27  v28 part 106: the road west, after Yulan (place v1080)

### Added
- **A second road out of Stonegate (Act 4): the road west, after Yulan.** She went up the mountain at twenty-two and came down a month later at eighty, and nobody thought to go after her. Now you can. (XianFork19, XianFork20)
- 13 chapters after the question, with four endings: Over the Lane; Next Door; The Long Afternoon; Yours Ever (the dark one).
- One of the five choices at the split only opens if you helped her brother with the roof.
- Ten things you said or did on the way to Stonegate come back on this road.
- Three days of afterwards for each ending, and Xian remembers each one in your next life (XianPast, XianPastT).
- A Will choice written for the scene in each of the 13 chapters (XianWillS).

### Checked
- All 31 story checks pass. The fork check covers 14 ways in, 177 chapters, 40 endings and 98 things that come back.
- Played live on a test save, by script: all four endings by two different routes each, the hidden choice with and without what it needs, all ten lines that come back, and the three days after each ending. No errors on the server or the client.
- That the ten lines stay hidden when you haven't earned them was checked by the story checks, not live.
- Looked at on screen: two chapters, one with its choices and the locked one greyed out.
- No paintings for these chapters yet. A painting of the place stands in.

### Watch out
- **Save data: new flags starting mf_y_.** Old saves are fine.
- Two more roads from this question are still to be written.

---

## 2026-12-27  v28 part 105: an early fork, and the enquiry at Stonegate (place v1077)

### Added
- **The first real fork early in the story (Act 4, leaving Stonegate).** Stop on the road and look back, and you ask: everybody who ever heard of the mountain went up it, so has nobody tried anything else? (XianFork17, XianFork18)
- **Its first road: the enquiry.** The road east is "closed until it's been looked into", and in 61 years nobody has looked. So you do. 17 chapters after the question, with four endings: Visiting Hours; Closed, With Reasons; Until When; The Correct Height for a Collar.
- It answers something the story had left open: who pays the sects to pretend there's no mountain.
- One of the five findings only opens if you asked Edda what it said when she left.
- Fourteen things you said or did in Stonegate come back on this road. Two answers on the road out come back at the Empty Throne, if you go on and climb.
- Three days of afterwards for each ending, and Xian remembers each one in your next life (XianPast, XianPastT).
- **Will choices written for the scene** on all of this road, and at the Throne question, where "Do not bow" and "I only wondered" didn't suit it (XianWillS).
- A script that prints the main road through any acts (test/road.luau).

### Checked
- All 31 story checks pass. The fork check covers 13 ways in, 160 chapters, 36 endings and 88 things that come back.
- Played live on a test save, by script: the way in from Stonegate, both ways of going on, all four endings by two different routes each, the hidden choice with and without what it needs. No errors on the server or the client.
- Looked at on screen with real clicks: one chapter of the new road and its choices.
- No paintings for these chapters yet. A painting of the place stands in.

### Watch out
- **Save data: new flags starting mf_i_, and stone_left, which shuts the main road behind you.** Old saves are fine.
- Three more roads from this question are still to be written.

---

## 2026-12-27  v28 part 104: the last road from the Throne, going home (place v1075)

### Added
- **The fourth and last road from the Empty Throne: you go home.** Ask "What if there isn't a chair?", then "Couldn't we just go home?". The four of you and the Warden take a small house on Pump Lane, and the weight of the world comes after you and gets into the kitchen table (XianFork15, XianFork16).
- 17 new chapters, with four new endings: A Good Front Door, The Long Table, Not Straight at All, and Stay.
- One of the five choices at the split only opens if you asked next door about the pictures, three chapters earlier.
- Eleven things you did on the way to the Throne come back on this road, and so does the key, if you took it.
- Three days of afterwards for each ending, and Xian remembers each of them in your next life (XianPast, XianPastT).
- **The Empty Throne fork is finished:** four roads, 16 endings. With the Act 21 fork that makes 32 endings on eight roads.
- A script that measures how much the choices really diverge (test/idea.luau).

### Checked
- All 31 story checks pass. The fork check now covers 12 ways in, 143 chapters, 32 endings and 72 things that come back.
- Played live on a test save, by script: all four new roads to their endings, both choices at each ending, the neighbours' choice with and without what it needs, the days after, all six answers to the question. No errors on the server or the client.
- **Looked at on screen, with real clicks:** the title screen, the question chapter, its eight choices (they fit), and the first chapter of the new road.
- No paintings for these chapters yet. A painting of the place stands in.

### Measured
- 376 choice points on the main road through the Acts. 305 of them go different ways. 274 of those (90%) are back on the same road within two chapters.

### Watch out
- **Save data: new flags starting mf_n_.** Old saves are fine. This road sets throne_left, like the other three.
- The Will choices on both forks are general ones. On screen some of them don't suit the scene.

---

## 2026-12-27  v28 part 103: the third road from the Throne, asking the Abyss (place v1072)

### Added
- **The third road from the Empty Throne: you ask the Abyss what it wants.** Nobody ever has. Ask "What if there isn't a chair?", then "Has anybody ever asked them what they're pushing for?", and go down the back stairs. It comes back up with you, in your shadow (XianFork13, XianFork14).
- 16 new chapters, with four new endings: Tuesdays, Shove Up, Ten Minutes, and Wish You Were Here.
- One of the five choices at the split only opens if you went back to bed and left the boy and the thing under it to talk, two chapters earlier.
- Twelve things you did on the way to the Throne come back on this road.
- Three days of afterwards for each ending, and Xian remembers each of them in your next life (XianPast, XianPastT).

### Bugs
- Two old buttons showed stars around a word, as in "Say *valour*". Fixed, and a check now looks for it on every button in the story (XianOaths, XianWillB).

### Checked
- All 31 story checks pass. The fork check now covers 11 ways in, 126 chapters, 28 endings and 60 things that come back.
- Played live on a test save, by script and not by hand: all four roads to their endings, both choices at each ending, the boy's choice with and without what it needs, the days after and side stories starting from them, the way into the other two roads, and turning back. No errors on the server or the client.
- The three button titles were changed after that run. They pass the checks, but were not played again.
- Not looked at on screen, and there are no paintings for these chapters yet.

### Watch out
- **Save data: new flags starting mf_k_.** Old saves are fine. This road sets throne_left, like the other two, so it shuts the road through the Acts for that life.
- One more road is meant to start from the same question.

---

## 2026-12-27  v28 part 102: the second road from the Throne, somebody is in (place v1068)

### Added
- **The second road from the Empty Throne: you tell a lie.** Ask "What if there isn't a chair?", then "We could say that there's somebody in it". You hang your coat on the chair, light a lamp in the window, and tell the world that somebody's in. It works (XianFork11, XianFork12).
- 18 new chapters, with four new endings: The Light at the Top of the Road, Somebody, Rule Nine, and It Might Be You.
- One of the five choices at the split only opens if you gave the letters on the step to whoever came up it next, two chapters earlier.
- Twelve things you did on the way to the Throne come back on this road. None of them is one the first road uses at the same place.
- Three days of afterwards for each ending, and Xian remembers each of them in your next life (XianPast, XianPastT).

### Polish
- Two lines on the first road took the player for a man (a "man on the door", a light to shave by). Both reworded (XianFork9, XianFork10).

### Checked
- All 31 story checks pass. The fork check now covers 10 ways in, 110 chapters, 24 endings and 48 things that come back.
- Played live on a test save, by script and not by hand: all four roads to their endings, both choices at each ending, the letters choice with and without what it needs, the days after and side stories starting from them, turning back from the question, and the way into the first road. No errors on the server or the client.
- Not looked at on screen, and there are no paintings for these chapters yet.

### Watch out
- **Save data: new flags starting mf_e_.** Old saves are fine. This road sets throne_left, like the first, so it shuts the road through the Acts for that life.
- Two more roads are meant to start from the same question.

---

## 2026-12-27  v28 part 101: the second fork, taking the Throne apart (place v1066)

### Added
- **A second fork, at the Empty Throne.** Until now every choice there was about who should sit in the chair. You can now ask "What if there isn't a chair?" (XianFork9, XianFork10).
- **The first road of it:** you take the chair to bits. It's a hundred and twelve pieces, one for everybody who ever sat there, and you give them away to ordinary people. 19 new chapters, and four new endings: Somebody Good, A Splinter Each, Nobody's Holding It, and The Round.
- One of the five choices at the split only opens if you put up a string at Nether Sallow two chapters earlier.
- Twelve things you did on the way to the Throne come back on this road (what you told the gate, what you asked the Warden, the terms you set).
- Three days of afterwards for each ending, and Xian remembers each of them in your next life (XianPast, XianPastT).

### Bugs
- Nothing cuts in between the Throne's last chapters any more. A "you arrive at the palace" scene could land in the middle of the new conversation (XianStoryX).

### Polish
- Any big moment can have a fork now. The lock was written for Act 21 only (XianMains).

### Checked
- All 31 story checks pass. The fork check now covers both forks: 9 ways in, 92 chapters, 20 endings, 36 things that come back.
- Played live on a test save, by script and not by hand: all four roads from the Throne to their endings, the days after, turning back from the question, the old way to the chair, and one way into the Act 21 fork. No errors.
- The string choice was picked live, and is hidden without it in the check.
- Not looked at on screen, and there are no paintings for these chapters yet.

### Watch out
- **Save data: new flags starting mf_t_ and tq_, and throne_left.** Old saves are fine. Taking the chair apart shuts the road through the Acts for that life, as the other fork does.
- Each place offers the question once: at the deliberation, and again at the chapter after it.
- Three more roads are meant to start from the same question.

---

## 2026-12-27  v28 part 100: the new wolf painting (place v1064)

### Added
- A new painting for "The Grey King Falls" (`bt_alpha`, XianArtCh), in place of the one Roblox removed. Calm wolves in snow, with the old king walking away.

### Checked
- Roblox held it for review for a few minutes, then approved it. It went into the game only after that.
- It loads in Studio, and all 31 story checks pass. Not looked at inside the chapter itself.

### Watch out
- No save data is changed. Never put the removed picture back.

---

## 2026-12-27  v28 part 99: 528 new chapter paintings (place v1063)

### Added
- 528 new chapter paintings are in the game, mostly Acts 16 to 22 and the side stories around them (XianArtCh). The list now holds 2,455 paintings. The first 100 went in at v1062, the rest at v1063.

### Checked
- Every painting was looked at against its scene and the Roblox rules before it was sent.
- They were uploaded 20 at a time, and each group was approved by Roblox before the next was sent. 528 of 528 approved.
- The 428 added at v1063 were all loaded in Studio without an error. Of the first 100, three were loaded as a sample.
- Every name belongs to a real chapter, no name is in the list twice, and the painting Roblox removed is not in it.
- All 31 story checks pass.
- Not playtested: nobody has clicked through the chapters to see the new paintings in place.

### Watch out
- No save data is changed.
- The uploaded pictures are called "Story painting N" on Roblox, because the text filter blanked out some chapter names.
- 16 repaints, the new `bt_alpha` and the chapters of the new roads are not uploaded. The repaints and the roads wait for the painter, which has hit its usage limit.

---

## 2026-12-27  Art: 546 finished paintings reviewed (no place change)

**Polish**
- Looked at every finished painting that isn't in the game yet, against its scene and the Roblox rules. 527 passed. 17 were pulled and get safer scenes (`art/gen_v28e.py`, `SAFER`), one belongs to a chapter that no longer exists, and `bt_alpha` has already been repainted without anything violent.
- The painter now does the repaints first, then the chapters of the new roads.

**Watch out**
- Nothing from this batch has been uploaded. The pulled paintings are in `art/out/pulled`.

## 2026-12-27  v28 part 98: the fourth road of the fork, away in the night (place v1061)

### Added
- Road 4 of the Act 21 fork, which finishes it: everybody gets up in the night and goes, with the lamps left lit and a goat ringing the bell. The way in is at the inner gate, or in the talks with Corrin Ash. Six chapters together (a bath on runners, a crown for each pilgrim handed in, villages that wake up as you go by, Corrin Ash chasing you one careful night behind, a line that keeps getting longer), and then it splits in four at the sea (XianFork7, XianFork8).
- Four new endings: "The Good Ship Bath", "A Light at the Back", "At the Pace of the Slowest" and "The Green Door". 22 new endings now, 16 of them from this one siege.
- One choice on it is only open if you told the pilgrims, before the siege, to pack light and run.
- Five late lines from Acts 20 and 21: holding the thread up like washing, Burr's wall, the question by the stream, the wall you built alone, and "look at me instead".
- Each of the four has its own three days in the life afterwards, and Xian remembers each one in your next life (XianMains, XianPast, XianPastT).

### Checked
- All 31 story checks pass: eight ways in, 74 chapters, 16 fork endings that can all be reached, 24 things that come back, and no two roads meet.
- Live on a test save: road 4 was played from the start to all four endings, three times from the gate and once from the talks. The three days after "The Green Door" and the door to another story were played too. No errors from the game. A test script ran the same functions that a click runs.
- 12,257 choice results, none told twice inside a chapter.
- The pack-light choice was checked by the story checks only, not played live.
- **Not looked at on screen:** the PC was locked, so there were no real clicks and no screenshots of roads 2, 3 and 4. The gate now has nine choices; the list scrolls.

### Watch out
- No old save data is changed. **The new road adds its own marks to a save (names starting with mf_s, and mf_night).**
- The new chapters have no paintings yet, so they show the general picture for their place.

---

## 2026-12-27  v28 part 97: the third road of the fork, living under Ironwood (place v1060)

### Added
- Road 3 of the Act 21 fork: you let Ironwood in, and you go on living there. The way in is at the inner gate, or in the talks with Corrin Ash. Six chapters together (nine thousand people wiping their feet, the bell that isn't allowed, hot taps, a soldier called Garrow billeted on you, the soft wool being wound off so that everyone slowly forgets how to be kind), and then it splits in four (XianFork5, XianFork6).
- Four new endings: "Three Hundred and Nine Jumpers", "Very Kind", "The Lodger" and "Six O'Clock". 18 now, past the 15 that were planned.
- One choice on it is only open if you went first, that night by the stream with the man with the kettle.
- Five late lines from Acts 20 and 21: telling the pilgrims to run, the two who argue over the wall, the old man's rug, Nin's "There's a step", and the cellar.
- Each of the four has its own three days in the life afterwards, and Xian remembers each one in your next life (XianMains, XianPast, XianPastT).

### Checked
- All 31 story checks pass: six ways in, 56 chapters, 12 fork endings that can all be reached, 19 things that come back, and no two roads meet.
- Live on a test save: roads 2 and 3 were played from the gate to all eight endings. The three days after "Six O'Clock", the door to another story, and the way in from the talks were played too. No errors from the game. A test script ran the same functions that a click runs.
- 12,203 choice results, none told twice inside a chapter.
- **Not looked at on screen:** the PC was locked, so there were no real clicks and no screenshots of these two roads. The gate now has eight choices; the list scrolls.

### Watch out
- No old save data is changed. **The new road adds its own marks to a save (names starting with mf_l, and mf_gate).**
- The new chapters have no paintings yet, so they show the general picture for their place.
- Road 4 of this fork (slip away at night) is not written yet.

---

## 2026-12-27  v28 part 96: the second road of the fork, holding the wall (place v1059)

### Added
- Road 2 of the Act 21 fork: you stay and hold the wall. At the inner gate, or when you leave the parley with Dawei, you can now shut the gate and stay behind it. Six chapters of siege together (the wall made of somebody's bath, nineteen days of food, the goat's hole that turns into a shop, the warm dark under the hill, Madam Oake and the stream, forty thousand on the way), and then it splits in three (XianFork3, XianFork4).
- Four new endings: "The Longest Siege in the World", "Left Boots", "A Man Shaving" and "Somebody's In". 14 of the 15 or more that are planned.
- One choice on it is only open if you threw the man with the kettle a bun, the night before.
- Five late lines: what you did with the goat queue, the old man on the top step and the faithful in Acts 20 and 21 comes back during the siege.
- Each of the four has its own three days in the life afterwards, and Xian remembers each one in your next life (XianMains, XianPast, XianPastT).

### Checked
- All 31 story checks pass. The fork check now covers both roads: four ways in, 38 chapters, eight endings that can all be reached, 14 things that come back, and the two roads never meet.
- Live on a test save: a test script opened all 17 new chapters, the links lead where they should, 12,150 choice results and none told twice inside a chapter, all five late lines showed up when switched on, no errors from the game.
- **Not done yet: clicking the road through by hand.** The PC was locked during the test, so Studio took no clicks and no screenshots. Road 1 uses the same screens and was clicked through in part 95.

### Watch out
- No old save data is changed. **The new road adds its own marks to a save (names starting with mf_w).**
- The new chapters have no paintings yet, so they show the general picture for their place.
- Roads 3 and 4 of this fork (live under Ironwood, slip away at night) are not written yet.

---

## 2026-12-27  v28 part 95: the first real fork, the grey coat (place v1057)

### Added
- The first real fork. At the inner gate in Act 21 you can ask Ironwood for a grey coat, or offer to come and hold the lamp when you parley. That is a road of its own: six chapters together, and then it splits into three, with four endings: "By Way of One", "The Thin End", "The Good Pan" and "Nine Thousand Pairs of Boots" (XianFork1, XianFork2). It never comes back to the long road in that life. Road 1 of the 4 planned for this siege; 10 new endings of the 15 or more that are planned.
- One choice on it is only open if you asked Corrin Ash a certain question the night before, at the stream.
- A life after each ending: the first day depends on the ending, and after that somebody comes to the door with another saga.
- Late consequences: nine lines that only appear if you did a certain thing earlier. What you did at the gate in Act 21 comes round again in Act 24 and in Act 31.
- Xian remembers each of the four endings in your next life (XianPast, XianPastT).

### Bugs
- On the new road the game could still offer a Will training place that did not fit (a tiger, in a village of cabbages) or cut in with an unrelated story. Neither happens there now (XianWill, XianStoryX).

### Checked
- All 31 story checks pass. One is new (test/fork.luau): the ways in, every ending can be reached, nothing leads back to the old road.
- Live on two test saves: a test script opened every new chapter, 12,101 choice results and none told twice inside a chapter, no errors from the game. Clicked by hand: the way in from the gate, then one whole road from "The Grey Coat" to "Nine Thousand Pairs of Boots", two days of the life after it, and the door, which led to another saga. The last chapters of "By Way of One" were clicked too. "The Thin End" and "The Good Pan" were opened by the script, not clicked through. Three of the nine late lines were switched on live and showed up.

### Watch out
- No old save data is changed. **The new road adds its own marks to a save (names starting with mf_, and forkDay).**
- The new chapters have no paintings yet, so they show the general picture for their place.
- Roads 2 to 4 of this fork (hold the wall, live under Ironwood, slip away at night) are not written yet.

---

## 2026-12-26  v28 part 94: long in the evening, and a longer Act 20 (place v1055)

### Added
- The sixth main story grown from a small one: "The Shadow Peddler" goes on for 12 more chapters after he comes back for his interest. The cart breaks, a hundred shadows get loose, and your own one turns out to have a room, a plant and friends, and no wish to come back. It has a new ending, "Long in the Evening" (XianMain6). The ending changes with thirteen different choices and shows up to four of them. New endings of this kind: 6 of the 15 or more that are planned.
- Act 20: two chapters on the first day out on the hill (the goat, the man on the top step), and two in the five weeks before you leave (a wall with two sides, and how Xian got across the hall).

### Bugs
- All four choices when the peddler comes back used to drop the shadows and go to an unrelated story. They stay with it now.
- The Shadow Peddler and Act 20 no longer go through general side scenes that did not fit (a stranger's silver, a farmer's field, a cliff path). They are still in the files, but these roads do not lead there.

### Checked
- All 30 story checks pass.
- Live on a test save: a test script opened all 16 new chapters, the joins lead where they should, 12,042 choice results and none told twice inside a chapter, no errors from the game. The last three chapters were played by clicking up to the ending, the choices were remembered, and the second of the two ending choices was clicked and led on to another story. The story was not played from its first chapter by hand.

### Watch out
- No save data changed.
- The new chapters have no paintings yet, so they show the general picture for their place.
- A player who refuses to sell at the very start still leaves for a different story, as before.

---

## 2026-12-26  v28 part 93: second post, and a longer Act 19 (place v1054)

### Added
- The fifth main story grown from a small one: "The Mountain God's Offering" goes on for 12 more chapters after the peach, to find out why the river stopped writing to the mountain, and has a new ending, "Second Post" (XianMain5). The ending changes with eleven different choices and shows up to three of them. New endings of this kind: 5 of the 15 or more that are planned.
- Act 19: two chapters in the archive before the Hall of Kept Voices (where Mr Hu lives, the nail with nothing on it), and two on the way up out of it (six hundred steps, something on the stair). The umbrella from Act 18 is picked up again here.

### Bugs
- The last three choices of The Mountain God's Offering, and running away from the shrine, used to drop the mountain and go to an unrelated story. They stay with it now.
- Act 19 no longer goes through general side scenes that did not fit an underground archive (a farewell to a village, a wrong turn, a rainstorm, a patrol). They are still in the files, but this road does not lead there.

### Checked
- All 30 story checks pass.
- Live on a test save: a test script opened all 16 new chapters, the joins lead where they should, 11,991 choice results and none told twice inside a chapter, no errors from the game. The last four chapters were played by clicking up to the ending, the choices were remembered, and the first of the two ending choices was clicked and led on to another story. The story was not played from its first chapter by hand.

### Watch out
- No save data changed.
- The new chapters have no paintings yet, so they show the general picture for their place.
- Act 19 talks about the umbrella whether or not the player picked it up in Act 18; the text is written to fit both.

---

## 2026-12-26  v28 part 92: the loose end, and a longer Act 18 (place v1052)

### Added
- The fourth main story grown from a small one: "The Ghost Bride" goes on for 12 more chapters after the wedding, following the red thread to its other end, and has a new ending, "The Loose End" (XianMain4). The ending changes with ten different choices and shows up to three of them. New endings of this kind: 4 of the 15 or more that are planned.
- Act 18: two chapters between the drowned towers and Mire's Rest (the room with six chairs, the night with the string), and two in the hall before the wall opens (the umbrella, what you'd ask it).

### Bugs
- All three choices after the Ghost Bride's wedding used to drop the red thread and go to an unrelated story. They follow the thread now.
- "Learn their weakness" at the bottom of the lake used to lead to a valley and a village. It stays in the hall now.

### Checked
- All 30 story checks pass.
- Live on a test save: a test script opened all 16 new chapters, the joins lead where they should, 11,941 choice results and none told twice inside a chapter, no errors from the game. The last five chapters were played by clicking up to the ending, and the choices were remembered. The two ending choices were not clicked; both were seen to lead back to the road. The story was not played from its first chapter by hand.

### Watch out
- No save data changed.
- The new chapters have no paintings yet, so they show the general picture for their place.
- The umbrella (flag a18_umbrella) is not picked up again yet; Act 19 should do that.

---

## 2026-12-26  v28 part 91: a hundred new chapter paintings (place v1051)

### Added
- 100 chapter paintings, each on its own chapter: the dragon, fox, phoenix and tiger lives, the elements, the roads to the crossroads, and others (XianArtCh). Uploaded in five batches of 20, each batch approved by Roblox before the next.

### Checked
- All 30 story checks pass.
- Live on a test save: all 100 pictures load, and each one shows on its own chapter. No errors.
- Every painting was looked at first: no blood, bodies or wounds.

### Watch out
- No save data changed.
- op_home was left out: that screen's picture is no longer shown anywhere.
- 247 more finished paintings have no id yet and still need to be looked at.

---

## 2026-12-26  v28 part 90: every chair taken, and a longer Act 17 (place v1050)

### Added
- The third main story grown from a small one: "A Dead Man's Name" now has 12 more chapters after his enemies arrive, and a new ending, "Every Chair Taken" (XianMain3). The ending changes with what you said in the chair and with three other choices. New endings of this kind: 3 of the 15 or more that are planned.
- Act 17: three chapters between the ridge and Heshan Gate (the burnt village, the two sentries under one tree, the queue at the gate), and one on the way out to the salt, where you meet Bo and the mules.
- Abel Rudd's grandson Jory, who was only talked about in Act 16, is met in Act 17.

### Bugs
- "Take the offering coins" at the shrine in Act 17 used to skip the start of Act 18. It goes on with the road now.

### Checked
- All 30 story checks pass.
- Live on a test save: a test script opened all 17 new chapters, the joins lead where they should, 11,891 choice results and none told twice inside a chapter, no errors. The last three chapters and the ending were played by clicking; the choices were remembered and the ending went back to the road. The story was not played from its first chapter by hand.

### Watch out
- No save data changed.
- The new chapters have no paintings yet.

---

## 2026-12-26  v28 part 89: the pig who walked up, and longer roads (place v1049)

### Added
- The second main story grown from a small one: "The Pig That Would Be a Dragon" now has 12 more chapters after the Dragon Gate and a new ending, "The Pig Who Walked Up" (XianMain2). The ending changes with the last choice and with two earlier ones. New endings of this kind: 2 of the 15 or more that are planned.
- Act 21: three chapters on the river road after the siege (what they had in their pockets, the village that's shut, the soldier who sat down).
- Act 26: two chapters on the nine days south, following Shuren to the house in the valley.
- Act 30: two chapters in the Gray before the reckoning (every day seen from where Xian stood, and walking behind Xian for once).
- A main story can now be a side story: it keeps its own name in the story log, and its ending goes back to your own road (XianMains, XianEndsM).

### Bugs
- All three choices at the Dragon Gate used to drop the pig and go to a saga about somebody else. They go on with the pig now. That saga is still reached from the two earlier pig chapters.

### Checked
- All 30 story checks pass. One road pair in test/threads.luau was changed to the new chapter.
- Live on a test save: a test script opened all 20 new chapters, the joins lead where they should, 11,839 choice results and none told twice inside a chapter, no errors. The ending showed the right paragraphs for the choices made, and clicking its first choice went back to the main road. The story was not played from its first chapter by hand.

### Watch out
- No save data changed.
- The new chapters have no paintings yet.

---

## 2026-12-26  v28 part 88: the one who listened, and longer roads (place v1048)

### Added
- A main story grown from a small one: the long night on the Throne, 13 chapters, with a new ending, "The One Who Listened" (XianMain1). Endings of this kind: 1 of the 15 or more that are planned.
- Act 16: three chapters down the river before the war (the old man who shut his door, the tile that asks what's for supper, the barges with no lights).
- Act 22: three chapters down the north face (the giant steps, the tidy camp in the cloud, Dawei at the camels), and a side scene told by hand, "A Coat, a Bit Big".
- XianMains puts these stories into the game, and XianEndsM hands their last chapters to XianEnds. A new story is a new XianMainN file.

### Bugs
- "Tell the Warden what you heard" on the one-night road used to jump over about 37 chapters, to people the player had never met. It now goes to a chapter of its own and then the main road (XianMain1).
- "Listen until dawn" used to lead to a village scene in the middle of the night on the Throne (XianMain1).
- Dawei said they were going only as far as the camels, and was then still there after the desert. It's explained now.

### Checked
- All 30 story checks pass. The road pairs in test/threads.luau were changed to the new chapters.
- New helper: test/roads.luau measures how long each main road is.
- Live on a test save, by a test script: every new chapter opened, the joins lead where they should, 11,779 choice results and none told twice inside a chapter, no errors. The ending was opened from the script, not reached by playing a whole life.

### Watch out
- No save data changed. Six old side chapters after "Listen until dawn" can't be reached any more, but they're still there for anyone saved in one.
- The new chapters have no paintings yet.

---

## 2026-12-26  v28 part 87: side roads told by hand (place v1047)

### Added
- Twelve new side scenes told by hand (XianBeats56), each following from the choice that leads there: Nuan's deaf father minding the window, the couple misled by the milestone you turned round, Old Peng's hair-line crack, the cook who was never coming, a name for the Abyss, what the war was about, a light under a door, the blue window, the boy in your cloak, Mwen's goat, the one voice with nothing to say, and a moth seen very exactly.
- 113 choices written for their own scene, in 45 chapters, in place of stock ones such as "Feed on the fear in the room" (XianBeats52, made from recast/z87_own.txt).

### Polish
- A side road told by hand always plays and goes back to the main road. The generic ones are still skipped indoors (XianStoryX, XianExpand).
- recast/recast.luau: files named zNN_ go into a module of their own, so a new batch leaves the others alone.

### Checked
- All 30 story checks pass, one of them new: test/sides.luau (each side road is reached, has its own text and rejoins the road). New helpers: test/stock.luau lists the stock choices still left, test/dump.luau compares two versions.
- Live on a test save, by a test script: all 12 side roads lead where they should, 113 of 117 new choices are in the running game, 19 chapters opened, no errors. The other 4 (second_archive_begins) are unused: in the running game that chapter has other roads instead of stock choices.

### Watch out
- No save data changed.
- 342 choices in the offline check are still stock lines shared by more than one chapter.

---

## 2026-12-26  v28 part 86: leaving the palace once (place v1046)

### Bugs
- "The Council Begins" had you leave the palace in the rain and part ways, and one choice covered a month of searching. The next page then sent all four of you out of the palace again. You now wait in the gate for the rain to stop, and the parting happens once (XianBeats50, XianBeats51).
- If you asked the Monk to take the Throne, the next page had him in the doorway doing up his sandal. Each choice there now tells how the Warden lets him up.
- Two ends of the "one night on the Throne" scene walked out alone and were then sent out again with the others. Both now say how you come back to the hall.
- The walk to the ravine to ask the shadow for its Qi was never finished. Now nobody is at home, there's a warm stone, and you climb back up.
- 11 chapters wrote an old name (Shan, Riv, Bai Feng) into the player's story log or title. A chapter's new title now goes into the log as well (XianStoryX, one line).

### Checked
- Read four more roads through the first journey, only the chapters not read last time. Not every choice has been read.
- All 29 story checks pass, one of them new: test/old_names.luau (the three old names are in no title, log title, text, choice or result, in 39,317 chapters).
- Live on a test save: 20 chapters opened in the running game by a test script, with every new line in the five rewritten chapters checked, no errors. In the running game no chapter's title, log title or text has an old name.
- The three changed scripts in the place match the repo.

### Watch out
- No save data changed. Lines already in a player's story log keep the old titles.

---

## 2026-12-26  v28 part 85: names, the watch and the last holder (place v1045)

### Polish
- Vesh, Yezi and Halden tell you their names on the palace step. After that the story kept going back to "the Hunter", "the Sect Heir" and "the Monk". It now uses the names in every later chapter (XianBeats50, XianBeats51).

### Bugs
- Ren Shu's teacher had sat in the chair for sixteen years, but the Warden says that nobody has sat in it for two hundred. The teacher is now the last holder, the one who stood up and spent two hundred years writing down what they should've done. The Warden's "it was somebody I liked" and the Returned's story both fit.
- Everybody went home after the palace, and yet somebody was still holding the seal. Halden now sends monks up from his temple, two at a time, to take the watch, and later chapters say it's them.
- The sects were three weeks away, and then took more than three months to arrive. The Copyist now says three months.

### Checked
- Read the first journey as one road, from the crossroads to the First Archive: 51 chapters, one choice in each. The other roads through it were not read this way.
- All 28 story checks pass, one of them new: test/called.luau (nobody goes back to a title after the name). It fails on the old text, as it should. test/journey.luau prints one road through the story in order, for reading.
- Live on a test save: 20 chapters opened in the running game by a test script, 10 of them the changed ones with every new line checked, no errors.
- The two changed scripts in the place match the repo.

### Watch out
- No save data changed.

---

## 2026-12-26  v28 part 84: the right reply to every choice (place v1044)

### Bugs
- 72 choices showed the reply that belonged to the choice next to them. "Break something they will need later" got a polite answer about a different plan. Results are attached by flag, and the added choices borrow a neighbour's flag; they now keep their own line (XianStoryX). Old bug, seen since at least part 76.
- Two hand-written detours had another scene's choices. Sitting at a stranger's fire, you were asked about a farmer's cart. This came in with part 77, when one detour was removed and all the later ones moved up by one. The two are now fixed in place (XianExpand).
- 19 places in the first journey could name a person before anybody had said who they were. Each now has a word of introduction (recast/j2, j3, j4).
- On some routes through the Archive, the others were suddenly there and nobody had sent for them. Now you send word and they come over the ridge.
- "You left Fate for a while, for Fate" is gone (XianWeb).

### Checked
- All 27 story checks pass, two of them new: test/intro.luau (nobody is named before they're introduced) and test/same_result.luau (no two choices in a chapter tell the same result).
- **Correction to parts 81, 82 and 83:** those entries said that all 25 checks passed. One of them, came_check, was printing FAIL. The runner only looked at exit codes. It now counts a printed FAIL as a failure (test/runall.sh).
- Live on a test save: 22 changed chapters opened in the running game by a test script, with no errors. The running game holds 11,712 choice results, and no two in one chapter are the same. They were not played through as a single life.
- Every changed script in the place matches the repo.

### Watch out
- The added choices now show their own short line, which is general rather than written for the scene.

---

## 2026-12-26  v28 part 83: the first journey has its own people (place v1043)

### Added
- The first journey has no fixed companions any more. Each part of it has its own local people, met there and left there (XianBeats50, XianBeats51, made by recast/recast.luau):
  - The crossroads, the long road and the palace gate: Halden (the Monk), Vesh (the Hunter), Yezi (the Sect Heir). They say goodbye on the palace steps, go home, and each sends somebody.
  - The palace: Ivo the Cook, Ninglu the Copyist (Yezi's cousin), Harrow the Scout.
  - The eastern valley and the archive: Oswin the lay brother, Tansy the ratcatcher, Minru the letter-cutter.
  - The north: Bracken the roofer, Ninglu, and Ketta with her handcart. The south you walk alone.
- Four crossroads chapters are told again from the start: the waystone, the Sect Heir's collar, the night, and the morning. Their choices now have proper results.

### Bugs
- The travellers used to tell you their names at the crossroads fire and then again, as if for the first time, on the palace steps. Now nobody gives a name at the fire, and on the steps they give the whole of it.
- The fireside nights and the "on the road" lines stop once the three have gone home (XianThreads).
- The chapter history could name the wrong person you spoke with in acts 16 to 33. It now names the local one (XianStoryX).

### Checked
- All 25 story checks pass. The two that still used the old names (threads, dead_check) were updated, and dead_check now covers nine of the new people. **Correction (part 84): came_check was in fact printing FAIL; 24 passed.**
- Every changed script in the place matches the repo.
- Live on a test save: 40 chapters from all legs were opened in the running game by a test script. No errors, and none of the old names. They were opened one by one, not played through as a single life.

### Watch out
- **Save data: the list of story people a player has killed is stored by name. A save that lists Shan, Riv or Bai Feng no longer affects anyone in the story.**
- Some eastern valley chapters share one painting until the painter makes safe new ones.
- Internal chapter ids still contain the old names (eastern_shan_secret and so on), because saves point to them.

---

## 2026-12-26  v28 part 82: every picture checked for the Roblox rules (place v1042)

### Polish
- Every painting the game uses was looked at after the Roblox warning, 2,374 pictures. 81 were taken out: people lying as if dead, dead animals, a noose-shaped tree, bones, people tied up or caged, and all the red-drop bloodline pictures (XianArt, XianArtCh).
- Pages that lost their picture show the painting of their place until a safe one is painted. The bloodline pictures all share one calm painting.
- Four violent lines are milder: the princess at the bars, the girl at the granary, and the woman with blood on her boots, in two places (XianArcs7, XianArcs9, XianBeats17, XianOpening).
- The painter's old bloodline prompt no longer asks for a drop of blood.

### Checked
- All 25 story checks pass, and every changed script in the place matches the repo. **Correction (part 84): came_check was in fact printing FAIL; 24 passed.**
- Live on a test save: 26 pages (24 of which lost a picture) were opened in the running game by a test script. Each still shows a picture, with no errors.
- The game's scripts now use no picture that was not looked at.

### Watch out
- The removed pictures are still uploaded on the account; the game just doesn't use them any more. Players keep seeing them until the game is published.
- 24 pages need a new, safe painting. The painter picks them up on its next run.

---

## 2026-12-26  v28 part 81: five beasts, and you never choose which (place v1041)

### Added
- Four new beast lives beside the wolf: a dragon, a phoenix, a white tiger and a fox. Each has its own place, people, 10 chapters, 3 or 4 endings, and its own pages for choosing a weapon, learning to breathe and finding an element (XianKin, XianKinA, XianKinB, XianEndsK).
- You don't choose your beast and no roll is shown: you find out by falling. It stays for the whole life, and only reincarnation or nirvana can change it.
- Rarity: wolf Common 45 %, fox Uncommon 25 %, tiger Rare 16 %, phoenix Epic 9 %, dragon Legendary 5 %.
- Rarer beasts start at a higher realm and climb faster in the story (Core.grown in XianCore).
- Each has its own early goal, told by the first person it meets: the dragon brings the river back, the phoenix keeps the last kiln lit until spring, the tiger guards the gate and asks travellers for something true, the fox grants one wish honestly.
- Xian remembers which of them you were in your last life (XianPastT).

### Polish
- The wolf's fight with the old king is told without blood, and the old king walks away (XianBeats11, XianOrigins).
- Seven repainted wolf scenes are in the game (XianArtCh).

### Bugs
- The wolf-only side stories no longer open for other beasts (XianArcs7, XianArcs8).

### Checked
- All 25 story checks pass. **Correction (part 84): came_check was in fact printing FAIL; 24 passed.**
- Live on a test save: every new page (71) was opened in the running game by a test script, with no errors or warnings. Every script in the place matches the repo.
- Live with real clicks: the dragon's landing, its first chapter and its list of questions. The save keeps the beast.
- Simulated only: the chapters from beginning to end, all endings, and the odds.

### Watch out
- **New in the save: flags.kin (dr, ph, tg, fo; bt or nothing means the wolf). Old beast saves stay wolves.**
- The new beast pages have no paintings of their own yet; they show the picture of their place.
- The fighting system was not touched, and what you were born as does not change a fight.

---

## 2026-12-26  v28 part 80: a painting for every weapon, breath and element (place v1039)

### Added
- 46 new paintings: every page where you choose a weapon (11), learn to breathe (13) and find your element (22) now has its own picture instead of one shared by many pages (XianArtCh).

### Bugs
- The painter was never told that you are a wolf in the wolf life, so some wolf scenes show a person. It is told now, and seven of those scenes are being painted again (art/gen_v28e.py).

### Checked
- Roblox moderation approved all 46.
- Live playtest on a test save: all 46 chapters were opened in the running game, each shows its own painting, and every image loads.

### Watch out
- Not in the game yet: the seven wolf repaints. Until they are uploaded, five wolf-life pages keep a wrong picture (bt_alpha, bt_lore, bt_nets, bt_p_pack, bt_end_king), and the water and earth pages of the wolf life keep a shared one.
- **No save data changed.**

---

## 2026-12-26  v28 part 79: nobody walks with you after the Throne (place v1038)

### Added
- From act 16 to the end of the story you walk alone. Shan, Riv, Bai Feng, Yuen and Kessen no longer travel with you: they went home after the Throne, and they write. Each place now has its own people, met there and left there: a bell-founder's daughter in Lanqiao, a smuggler and a customs clerk in the war, an eel-girl and a joiner in the salt town, a goat-girl on the terraces, a scholar who lives in a cupboard, a family with sledges on the salt, and others (XianBeats48, XianBeats49, XianBeats50, 253 edits).
- The night fires from act 16 on are with strangers met once: a postwoman and a man carrying a door, two drovers who argue about salt, a road-mender, an old groom, a family moving house, a schoolmaster with a list of people to thank, and a mapmaker with a bad hip. The last supper is with the people of the salt camp (XianThreads).
- Seven resting places, the gate, the relic and the devouring page changed to match.
- The first friends now appear at the end as letters and cards.

### Bugs
- People in the side stories could be given Shan's or Xian's name by chance. Those names are out of the pool (XianDeep, XianGen).
- Fifteen chapters kept an old companion's name in the title at the top of the page after their text had changed. Found in the live playtest and fixed (XianStoryX).

### Checked
- Live playtest on two test saves: 975 chapters (all of acts 16 to 33, the nights, the rests, the gate) were opened in the running game with no errors, and no old companion is named in the text of acts 16 to 33. After the title fix the game was started again and no old name is left in those titles.
- Played by hand: a choice in the salt town to the next scene, and act 21 into a night fire, its answer, and act 22.
- All 24 offline test suites pass. The scripts in Studio are identical to the ones in the repository.

### Watch out
- The first journey (acts 4 to 15) still has the old companions. That is the next part.
- Most of acts 16 to 33 still share stand-in paintings. The painter was restarted, so new ones are made from the new text.
- The text is made from recast/*.txt by recast/recast.luau. Change those files, not the XianBeats modules.
- **No save data changed.** A player who is already past act 16 meets the new people from their next page on.

---

## 2026-12-26  v28 part 78: 23 scenes get their own painting (place v1035)

### Added
- 23 new paintings, each for a scene that used to share its picture with another: six openings of the Second Archive, the throne road decision, the heretic, the start of Act 16, and fourteen scenes on the roads (XianArtCh).

### Checked
- All 23 passed Roblox moderation and load.
- In a live playtest on a test save, each of the 23 scenes was opened and showed its own painting. One was also checked by screenshot.
- The chapter art list has 1,803 paintings and none is used twice. All 24 offline test suites pass.

### Watch out
- Four paintings from the same batch were left out, because nothing in the game would show them: three for the old title screen (home_realm_0 to 2) and one for a signpost page the player never sees (op_home).
- way_ar_ironveil_arrive and way_hm_ironveil_arrive are different paintings, but both show a lake.

---

## 2026-12-26  v28 part 77: Path of Xi'an: a weapon, real fights, learning to breathe, and an element (place v1034)

### Added
- The game is called Path of Xi'an now, everywhere the story says its name (XianOpening, XianExpand, XianFate, XianIntro).
- You choose a weapon in the story: staff, bare hands, sword or twin daggers. There are eleven versions of the scene, so it fits where you landed: a rack behind a broom cupboard, a wolf's heap of dropped things, a hatch that issues tools, and so on (XianRoot, XianRootArm).
- Every fight in the story is fought in the new fighting system, with the weapon you chose (XianDuel). That's 20,869 choices. Win, and the story goes on. Lose or leave, and you're still in the same chapter and can try again or choose another way. Each loss makes that opponent easier.
- The name of whoever you're fighting is on the bar, and the same person always carries the same weapon.
- You can't cultivate until someone, or something, has shown you how. There are thirteen scenes for it: from a sect, from a teacher, from a book, or by yourself. Breath & Vow opens when you've learned (XianRootLearn, XianNav).
- Everyone has an element: fire, water, wood, metal, earth, wind or lightning. It's random for each person and it never changes. You find it at a sect, on your own, or later on the road if you put it off. It has no effect in fights yet.

### Bugs
- A Will choice now gives what the choice it stands for gives. Before this it would have given no weapon, and it would have skipped the fight (XianWill, XianStoryX, XianDuel).
- Instant actions no longer offer to cultivate or meditate before you know how (XianStoryX).

### Polish
- The painter does the new chapters first, gets the scene's own words, and skips signposts that never show as a page (art/gen_v28e.py, art/gen_art.ps1).

### Checked
- Offline: every suite passes, plus new `test/root_check.luau`: every way into the world gets a weapon and learns to breathe, elements come out even, and Will choices pass on what they should.
- Live on test saves (PMTEST160 and 161): a fight won with real key presses, one lost and one left; lives of 90 chapters on all five paths and in hard mode; 40 chapters from each of the seven wake-ups; an older save. In the long lives the fights were decided by the test, not played.

### Watch out
- **Save data: new flags on G.flags: weapon, armAt, armN, cult, cultAt, askAt, sect, element, elementKnown, elementBy, rootAt, rootOn, duels, duelLost, duelSaid, and arm_*, lrn_*, elm_* once each. No server change.** A save from before this that is 12 chapters in or more keeps its breathing, and is asked about a weapon at the next quiet moment.
- The fighting system (XianFight*, XianInkSpar) was not touched. XianDuel only calls it from outside.
- The title screen still says "Path of Xian". That line is in XianHub, which is Bonkierr's.
- The story-only build of 2026-12-25 was not made here. Modules it removed from the game are now removed from this repo too, with the tests that only covered them. Some Studio-only scripts still have no copy here: XianInk*, XianHub, XianFight*, and the current XianGame, XianServer, XianSelf and XianPanels.
- Not here yet: better weapons from the smith or merchant, and element effects in fights.

---

## 2026-12-23  v28 part 76: past lives remembered, the end of the world, and a new way to begin (place v976)

### Added
- Xian remembers your past lives (new XianPast, XianPastT, XianPastR). It greets you as a friend, someone it knows, someone it can't look at, or someone it's afraid of. That depends on your karma, who you killed, how you treated people and how your last life ended. It also mentions your last ending, a person you killed, and whether you picked the same path.
- Reincarnation and Nirvana have different words. After a rebirth the people don't remember you, but they bolt the door or save you a seat and can't say why. After a Nirvana only Xian remembers.
- The fall into the world changes with how the world sees you, and there are 20 new road scenes, four for each kind of life. They come between acts and on the way back from a side story.
- You can end the world, with a very dark name: "Move your thumb" at the formation, and "undo the last knot" in Act 33. It comes back, and it is afraid of you.
- Hard mode can be lifted inside the story. A world that's afraid of you, or that owes you a kindness, offers to stop. You can refuse.
- A new way to begin: "Look it up first", where the game turns out to have nothing written about it anywhere (XianOpening).

### Bugs
- After asking for a refund, or once the game has answered you, no choice acts surprised that something is odd (XianOpening).
- Coming back to your flat no longer uses the White Room's words (XianStoryX).
- The game inside the story has one name all through the opening, set in one line: M.GAME in XianOpening.

### Checked
- Offline: all suites pass, no dead ends, plus new `test/past.luau` (lives, tones, both ways to end the world, hard mode kept and lifted) and `test/lookup.luau` (every way through the opening).
- Live on test saves (PMTEST156 to 159), through the game's own rebirth and Nirvana functions: all five kinds of greeting, both ways to end the world, hard mode refused and lifted, and the test save keeping past lives and hard mode.
- Live lives of 45 chapters met road scenes after a kind life, a cruel life and a Nirvana. The scenes for an ordinary life and a frightened world did not come up in those runs and are checked offline only.
- The rebirth and Nirvana buttons were not clicked by hand.

### Watch out
- **Save data: new keys inside G.flags (lives, wrecked, rbAt, rbN, rbL, rb_*). The last five lives are kept.** Nothing old is changed or removed.
- **Hard mode now carries over into the next life. Before, a rebirth quietly turned it off.**
- XianSystems was changed in Studio only (newLife and doNirvana call XianPast). The copy in src/ is older.
- The menus and title screen say "Path of Xian" and the story says "Peak Martial". Menus were left alone.
- No UI was changed. The new chapters have no paintings of their own yet.

---

## 2026-12-23  v28 part 75: nights on the road, keepsakes, daily life, and the road east (place v971)

### Added
- Nights on the road: 12 short campfire scenes with Shan, Riv and Bai Feng, three choices each. They bring up what you really did, and who you sit with is remembered (new XianThreads). They come at 7 set points in the main story, and on the way back from a side story to an act's hub. The last one is always the night before the Last Reliquary.
- Keepsakes: 10 small things people give you or that you pick up (a thread, a spoon, a cup, a bucket and so on) turn up again on later roads and in your ending (XianThreads).
- Daily life: a new house, weapon, pet, realm, sect, or enough work, pills or forging in the tabs gets a line in the story (XianThreads).
- Endings add who you were closest to and up to two keepsakes (XianEnds, XianThreads).
- The road east, the three ways to handle the Throne and Xian's thread are rewritten, with a written result for their choices (new XianBeats47).
- More filler choices: 14 of each "how you go on" kind instead of 6, and 9 of each "what you say" kind instead of 3 (XianSense).

### Bugs
- A menace's odds ("Chance: about 50%") no longer show inside the story text (XianStoryX).

### Checked
- Offline: the suites pass, no dead ends, plus a new `test/threads.luau`.
- Live on test saves (PMTEST152 to 155), driven by a bot: about 30 lives from chosen starting points. Every main-story night point fired live except the one before act 23. No story faults in the final code. The repeats the bot reported at realm gates came from the bot reading an old page while the Cultivate tab was open.
- Checked offline only: the last wording fix ("the" before pet and weapon names), and a dead companion keeping the nights away.
- The bot did not replay hard mode, nor one unbroken life from the fall to Act 33.

### Watch out
- **Save data: new keys inside G.flags (nt_*, ntAt, ntN, ntLead, ntSeam, thread, thN, thAt, thSaid, thHad, thLife).** Nothing old is changed or removed.
- No UI was changed. The new scenes have no paintings of their own yet.

---

## 2026-12-23  v28 part 74: arrivals, the first act, and no more side stories cutting in (place v965)

### Added
- New scenes for the first arrival at 14 great places, and for 16 first-act chapters, with a written result for their choices (new XianBeats46).
- The buried-alive side story, the ruins scholar, and two council detours (the long way to the palace, the stranger at the fire) are rewritten (XianBeats46).

### Bugs
- Side stories no longer start between a choice and the scene it leads to, and long ones wait until after the crossroads (XianStoryX).
- The toll-house below the Shattered Waystone now appears before the crossroads (XianStoryX).
- The "easy power" scenes no longer interrupt a conversation in the same place (XianStoryX).
- The buried-alive story no longer skips years, which broke the two-year clock (XianBeats46).
- "Look for the story under this place" no longer shows on arrival pages, where the Will choice kept picking it (XianDeep, XianBeats46).
- Smiths and artifact sellers no longer turn up in the palace, the council cave or the sage's scene (XianBeats46).

### Checked
- Offline: the suites pass, with no dead ends.
- Live on test saves: 14 arrival pages opened, then lives of 7, 10 and 14 chapters ran. The only faults were four repeated wolf paragraphs, caused by the test resetting flags. Parts of the lives were read through, with the toll-house in place.
- The last patch (74B: conversation guard, hidden arrival choice, council detours) passed the offline checks but has NOT been played live.

### Watch out
- Old saves are not touched. No save data changed.
- About 500 main-road choices still have thin one-line results, many of them shared fillers such as "Go on, and trust nobody" (XianSense). `test/thin.luau` lists them. This is part 75.

---

## 2026-12-23  v28 part 73: every mixed-blood road gets its own story (place v962)

### Added
- The 26 mixed-blood roads each have their own three chapters after waking: lying still, letting one blood rise, and holding them all. Before this they shared the same page. Every one has its own place, its own person and its own problem (new XianBeats43, 44, 45).
- Every choice on those pages has a written result (XianBeats43, 44, 45).

### Bugs
- "Let it rule" showed the same line on every road, even where the road had its own (XianEnds).
- "Do nothing" choices ignored their written result (XianStoryX).

### Checked
- Offline suites pass, no dead ends. All 1,085 written results land on exactly one choice, and that check now counts the "do nothing" choices too (test/came_check).
- Live on a test save: all 78 new pages open on the right road, and eight lives of seven chapters ran with no faults. Parts of four of those lives were read through.

### Watch out
- Old saves are not touched. No save data changed.
- The new chapters have no paintings of their own yet.

---

## 2026-12-23  v28 part 72: choices that lead to scenes, and a story in the right order (place v959)

### Added
- About 460 choices between the crossroads and the northern cave now lead to a small written scene instead of one flat line (new XianBeats38, 39, 40).
- Nine side chapters rewritten to fit the road on either side of them: the eastern range, the voice under the seal, the no-sect trail, the old ring of stones, the dreaming village, the camp (new XianBeats42).
- The Ninth Hour and its three roads are told in full, and the way in to the Archive has its own passage with eleven coat pegs (new XianBeats41).

### Bugs
- The formation chapter offered a choice called "Fall" that dropped you out of the sky, back to the start of the game (XianStoryX).
- The Ninth Hour counted eight people when seven had joined, and "Become the thread" jumped past the eighth, the east and the Archive to a world with nine threads. It comes back to the road now (XianCross).
- The seven were used before they had all met, and the companions' names were used before anyone had told you them (XianBeats38, 39, 40).
- The eastern valley could open in front of you for the first time after you had already been standing in it (XianStoryX).
- The Archive showed ladders, sleeping students and a book to read. It is bare walls, so none of that turns up there now (XianBeats41, XianWill, XianDeep).
- The old ring of stones skipped the training that the formation needs. It leads to the training now (XianBeats42).
- Riv and Shuren had two versions of the same thing in different chapters. There is one version now (XianBeats19, 33, 35).
- The walk south offered a town well and a crowded street in the middle of nowhere (XianBeats41).

### Polish
- When what you chose already tells the journey, the general travel lines stay out of it. You can't walk "out of the road by the road" any more (XianStoryX, XianScene).
- Two choice titles with broken quote marks have plain names (XianBeats42).

### Checked
- Offline suites pass, no dead ends. New checks: came_check (every written result lands on exactly one choice), spine, parents, quotes.
- Live on test saves: 30 bot lives of 6 to 14 chapters with no faults, and the Ninth Hour, the Archive door and six side chapters picked by hand. About half of the lives were read through.
- The last five wording fixes (one pronoun, two choice titles, the line before an arrival, the result of setting out south) are checked offline only.

### Watch out
- Old saves are not touched. No save data changed.

---

## 2026-12-23  v28 part 71: mixed-blood endings, plot holes, choices that fit (place v950)

### Added
- The 52 mixed-blood endings are real last chapters now, each with its own final choice that belongs to that road (new XianEndsC, XianEndsC2).

### Bugs
- Coming back from a side road could make a decision for you (the demon seed was swallowed by itself). Nobody pulls you away in the middle of a decision any more (XianSide).
- The demon market story ran out of order: you left, then were still there. It now happens in one night, and nothing says "if you bought" (new XianBeats37, XianStory).
- "Alone on the road" scenes, rumours in empty places and side roads cut into the walk to the Throne with your companions. They stay out until you are through the gate (XianStoryX, XianBraid, XianCross).
- A choice at a crossroads no longer tells you the scene before you read it (XianCross).
- The Throne road is a road again, not a palace room (XianStoryX, XianSpots).

### Polish
- The mixed-road crossroads chapters (three winds, blood, sworn kin) are rewritten (XianBeats37).
- General realm choices fit any scene now instead of always ending a quarrel (XianRealms).
- Alcohol, gambling and execution wording is out of the story text I swept (several scripts).
- Two temptations that wanted a palace, and one promise that wanted a ruin, can turn up in more places, because the walk to the Throne is closed to them now (XianOaths).

### Checked
- All offline suites and dead_check pass. The promise suite failed after the Throne road change and passes after the fix.
- Live on test saves: 52 of 52 mixed-blood endings opened, and 25 bot lives of 12 to 28 chapters with no faults. Seven of those lives were read through in full, one more in part.
- The last promise fix (the peach stone) was made while the final lives were running, so it is checked offline only.

### Watch out
- Old saves are not touched. No save data changed.

---

## 2026-12-23  v28 part 70: 49 endings as real last chapters (place v944)

### Polish
- 49 endings rewritten as the real last chapter of their own novel: the beast, demon, architect, human, halfblood, no-name, watcher and weaver beginnings, the two ways home, and all 20 Will storylines (new XianEnds, XianEndsA, XianEndsA2, XianEndsB). They share one idea, a place kept for you at a table, and each ending turns it its own way. The sad ones have an empty place.
- An ending now remembers what you did on the way there, and says what became of people you met (XianEnds, XianDepth).
- Every ending has its own two ways of going on, with its own result, instead of the same two buttons everywhere.
- The lines about what became of the world are in the same voice as the rest of the story (XianDepth).

### Bugs
- After an ending, the story put a stock travel line on top of its own ("you go before the village can thank you"). The last chapter now leads straight into the next one (XianScene).
- An elder was called he and she in the same life (XianOrigins2).

### Checked
- New suite test/ends_test.luau: 49 last chapters, 0 problems. All other offline suites and dead_check pass.
- Live on a test save: all 49 endings opened, and both ways out of each one, 98 of 98 right. 10 bot lives of 16 chapters starting from endings, no faults.
- The stock travel line fix was made after those lives and is checked offline here; it is played live with part 71.

### Watch out
- Old saves are not touched.
- The 52 mixed-blood endings are still the old ones. They are part 71.

---

## 2026-12-23  v28 part 69: the old side chapters rewritten (place v940)

### Polish
- The old side chapters rewritten: 89 chapters around Stonegate, the mortal world, the eastern valley, the secrets of Riv, Shan and Bai Feng, the First Archive, the clan bloodlines, the council, the good, neutral and evil formation roads, the Warden's last secret and the eighth holder (new XianBeats33, XianBeats34, XianBeats35). Each has a line for what each choice led to and words for coming back.

### Bugs
- A choice in a rewritten chapter told its result twice, in two slightly different ways (XianStoryX).
- Scenes about walking a road could play in the middle of a talk indoors. They now play only when you really travel from one open place to another (XianExpand, XianBraid).
- You could go off to raise a pig, or eat the elders, while somebody was waiting for your answer. Side roads no longer start from a conversation (XianExpand).
- After being told to look for the eighth holder, the story could jump to an unrelated tale. The search now follows directly.
- Long rumour sagas started too early in a life. The first one now waits until chapter 30, and there are 30 chapters between them (XianStoryX).
- Bai Feng's name was used where the Returned was meant, the innkeeper's thirty years were told two ways, and the Archivist was given legs it doesn't have (XianStory, XianStory3, XianRoads).

### Checked
- All offline suites and dead_check pass on the final code.
- Live on test saves: all 89 chapters opened one by one with the right text and choices. 22 bot lives of 25 to 28 chapters from different starting points, no faults.
- The last fix (no side roads from a conversation) was checked offline only, after those lives.

### Watch out
- Old saves are not touched.
- The new chapters have no paintings of their own yet. Codex is back on 26 December.

---

## 2026-12-23  v28 part 68: Acts 19 to 33 rewritten, and twelve new visits (place v935)

### Added
- Twelve new short visits in Acts 20 to 33: lamp-oil with Nin, a stranger with a kettle, one lamp in the King's archive, the cup, Grandmother's chair, washing up with Hobb, an ordinary Tuesday, a cut branch, Queen Sable's hat-box, eleven cups, the green stone, and supper (new XianStory135, XianBeats32). Each opens from its act's hub and leads back to it.
- Things to do on the spot that belong to each place, for the hubs of Acts 20 to 33 (XianSpots). Silent places such as the Veil and the archives have their own quiet set (XianStoryX, XianSense).
- The places in Acts 22 to 33 have their own ground, neighbours and crowds (XianScene).

### Bugs
- Speech quoted inside speech came out with the wrong quote marks: "How do you spell "Ilse"?" (XianStoryX).
- Side stories (a pig for sale, a merchant's heir, a ghost's proposal) offered themselves in the middle of serious talks. From Act 16 on they start only from hubs and from the first and last chapter of an act (XianSide).
- The last page of the story, the final decision and the naming of the seam offered detours (XianFate, XianStory132, XianStory133).
- Coming back to a place could add scenery that belonged somewhere else (XianDepth).
- "Wonder what the throne is singing" still came up long after the throne had gone quiet (XianSpots).
- Some names, pronouns and titles were wrong in Acts 25 to 31 (XianStory125, 127, 130, 131, XianRoads).

### Polish
- Acts 19 to 33 rewritten: every chapter, a line for what each choice led to, words for coming back, and the 14 rest-camp scenes (new XianBeats24 to XianBeats31).
- In a hub, what you haven't done yet stands in front. What you have done waits under "More paths" (XianStoryX).

### Checked
- All offline suites and dead_check pass on the final code.
- Live on test saves: all 289 chapters of Acts 19 to 33 were opened one by one, and each showed its new text. a30_reckoning shows a one-time crossroads page first, as designed.
- Live with the bot: 24 short lives of 24 to 30 chapters on human, demon, beast and no path, with no faults. The last 8 ran on the final code.
- All 12 visits, all four endings, and the go home, devour and hand-over roads were walked by hand-picked choices.
- The bot started each life at the act with a made-up history. Nobody has played one unbroken life from the fall to Act 33. Hard mode was not replayed for this part.

### Watch out
- The new visits have no paintings of their own yet. Codex is back on 26 December.
- About 60 older side chapters earlier in the story (Stonegate, mortal world, clan, Abyss commune, some eastern ones) are still in the old style.
- No save data format changes. New flags only.
- Not published: players get parts 64 to 68 when the place is published and the servers restart.

---

## 2026-12-23  v28 part 67: Act 18 rewritten, and the lake gets its own scenery (place v923)

### Added
- The lake at Mire's Rest and the drowned city have their own scenery, their own sounds and people, and their own ways of getting there (XianDepth, XianScene). They used to borrow bamboo, grassy ridges and mountain streams.

### Bugs
- Walking between two parts of the same place was told as a long journey ("You leave the paths behind") when it was only down the steps. Places next door to each other no longer get a travel line, in Act 18 and in five other sets of places in Acts 16 to 23 (XianScene).
- The drowned city, at the bottom of a lake, could have weather.

### Polish
- Act 18 rewritten, all 14 chapters and 28 choice results: the salt, the town on legs, and four ways down to the drowned city (new XianBeats23). It says why Kessen is there. Eight of its places have their own words for coming back.

### Checked
- All offline suites and dead_check pass. story_check has a new check for places next door to each other.
- Live on test saves with the bot: 17 short lives on human, demon, beast and no path. Every Act 18 chapter and all four ways down were reached, with no errors.
- One life was marked stuck. That was the bot: it was wandering off the road, where every scene shares one id. 42 wandering scenes in a row all offered the way back, and it worked.
- The bot jumped straight to Act 18 with a made-up history. Hard mode was not replayed for this part.

### Watch out
- Acts 19 and later are still in the old, heavier style.
- No save data changes.

---

## 2026-12-23  v28 part 66: Act 17 rewritten, and coming back to a place (place v921)

### Added
- Places can have their own words for when you come back (`B._again` in an XianBeats module, XianStoryX). Each line is said once, in turn. 14 places in Acts 16 and 17 have them.
- 12 new ways to arrive in a town (XianScene). There were 5, and they came round too often.

### Bugs
- Coming back to a hub said its last paragraph over again: the queen's letter was still arriving after you had met her (XianStoryX).
- Scholar Yuen was "she" on arrival and "he" in every later act. It is "he" everywhere now (XianBeats19, XianBeats20, XianStory2).
- After starting a new life without leaving the game, filler lines from the old life could come up again (XianProse).

### Polish
- Act 17 rewritten, all 15 chapters and 27 choice results: Heshan Gate, Queen Sable and the four ways over the Glasswater (new XianBeats22). It says where Shan and Bai Feng go meanwhile, and Wei Lan is the same person you met at the palace.

### Checked
- All offline suites and dead_check pass. story_check has two new checks for coming back to a place.
- Live on test saves with the bot: 34 short lives on human, demon, beast, no path and hard mode. Every Act 17 chapter and all four crossings were reached. The last 5 lives had 0 faults.
- An earlier run found a crash in the new coming-back code. It was fixed before this save.
- The bot jumped straight to Acts 16 and 17 with a made-up history for most of these.

### Watch out
- Acts 18 and later are still in the old, heavier style.
- **New save flag: `againAt` (how often you have come back to a place). Old saves work without it.**

---

## 2026-12-22  v28 part 65: further into the story, and Act 16 rewritten (place v917)

### Bugs
- The countdown at a crossroads kept running after its screen was closed or opened twice, and then picked "Freeze" for you in a later chapter. The clock now stops with the screen and never acts on a chapter you have left (XianCinema).
- The same Will training offer came up in every chapter for a whole stretch. It is asked twice, then rests for 12 chapters (XianWill).
- Side stories no longer cross into hard mode, the hunt or guest scenes, and only start when what they need is true (XianWeb, XianFate, XianBodies, XianArcs, XianArcs2).
- Auctions, tournaments, sieges and plagues happen in real towns instead of on empty roads (XianDeep).
- Two stage notes ("if present") were showing as story text (XianStory).

### Polish
- 31 old chapters rewritten in the game's voice: the road to Stonegate, the village, the first ending, and everything after the ninth thread (new XianBeats20).
- Act 16 rewritten, all 22 chapters and 42 choice results. Xian no longer confesses to an Archive the Warden already told you about, and Riv and Scholar Yuen are accounted for (new XianBeats21, XianRoads).
- A new act used to open by reading your old choices back word for word. It now names the places you came through, in order (XianScene).
- Crossing titles and "in / on / at" read properly, and "Mercy of the strong" only shows where there is a fight to be merciful in (XianWeb, XianScene, XianPower).
- "The Return" now takes place at the palace gate, where it is written (XianStory2).

### Checked
- All offline suites and dead_check pass. market.luau is split in three (same checks), so everything takes 33 seconds.
- Live on test saves with the bot: human, demon, beast, no path, human + demon and hard mode, 20 to 150 chapters each, realms 1 to 23. After the fixes, 0 faults. Read by me: the rewritten chapters, and Acts 16 to 18 in part.
- Live: the crossroads screen closed (nothing 13 seconds later) and left to run out (it still picks "Freeze").
- The bot jumped straight into the late story with a made-up history. Nobody has played one life from the fall to Act 16 on this version.

### Watch out
- Acts 17 and later are still in the old, heavier style. Only Act 16 is done.
- A rewritten chapter can now also set what its choices led to: `B._recaps[flag]` in an XianBeats module (XianStoryX).
- No save data changed except two small flags: `wlTrO`, and the list of travel lines already used.

---

## 2026-12-22  v28 part 64: erase data and the anti-cheat (place v910)

### Added
- Admin > ERASE DATA (XianGame3, XianServer2, XianServer). Pick a player, or type any username or id, so they needn't be online. A card shows who it is, their realm and rebirths; only its second button erases. It removes the save, the daily backup and their places in the Ranks, then sends them out. Passes and donation records stay. Owner only, one player at a time.
- Anti-cheat (XianGuard, new ModuleScript in ServerScriptService; test/guard_check.luau). Every save is checked against the last accepted one: stages per second, rebirths and nirvanas without the realm or lives for them, Spirit Stones faster than anybody could earn, numbers outside the game's caps. An impossible save is refused and the last good one stays. Four in a row over at least a minute sends the player home and tells the admins. Nobody is banned.
- The Ranks are written from accepted saves only. What the client sends to TrackStat is ignored (XianServer).
- Passes in a save are the ones Roblox says the player owns (XianPassServer).

### Bugs
- The old AdminGrant, AdminRevoke and AdminGiveElement remotes went by name, not UserId, and nothing used them. Removed (XianServer).
- One NaN in a save made the data store refuse all of it. Bad numbers are dropped now.

### Checked
- guard_check: honest players at every speed get through, forged saves don't. This part is simulated.
- Live on test saves, as a non-admin: forged realm, stones and rebirths, a fake Ranks claim, admin commands and an erase were all refused; a player who kept forging was sent home after a minute with a clean save.
- Live: erase by name and on myself with real clicks; a save erased from outside while playing isn't written back, and the player is sent out. Two live servers at once was not tested: Studio runs one.

### Watch out
- **All player data was wiped on 2026-12-22 at the owner's request: 13 saves, 6 daily backups, 9 places in the Ranks. Passes and donation records were kept.**
- **All writes of a save go through `writeSave` (XianServer). If a save existed and is gone, it is not put back. Never call UpdateAsync on the save store directly.**
- **The client still runs the game. A cheater can change what their own screen shows, but not their save beyond the limits, nor the Ranks. Flags and story progress are not checked.**
- Admins' own saves aren't judged, and a gift from the admin panel opens a 45 second window for that player.
- Anything new that gives more than about 1M x 2.2^realm Spirit Stones a minute, or more than one stage a second, needs XianGuard's limits raised.

---

## 2026-12-22  v28 part 63: your word, and heavy boots (place v910)

### Added
- Promises (XianOaths, new): people met on the road ask for your word, nine promises in all. You can say no. If you say yes it comes back 6 or more chapters later, at a bad moment. Kept: Will +7 or +9. Broken: -6. An honest no: +1. Offers of easy power: refuse +5, find another way +3, take it -6 but the power is real.
- Training weights (XianLoad, new, on the Breath & Vow page): Qi comes in slower while you wear them, and Will grows as you cultivate.
- Still Pond, a ninth market game (XianMarket, XianMarketRules, XianMarketHelp).
- Hard mode can be asked for in every White Room: "Don't make it easy for me." lists what it does, "Tell it I said please." turns it on (XianStoryX). The old road, trying again and again to refund the game, still works.

### Polish
- Saga fights have 12 victory lines for each kind of fight (XianDeep), and constitution trials deal their texts in order for each life (XianFate), so neither repeats inside a life.

### Checked
- test/oath_check.luau (new) and every other offline check pass.
- Live on test saves, PC and phone size: hard mode both ways, weights, a promise asked and coming back, Still Pond lost and won with real clicks. Bot lives of 80 to 100 chapters, among them a hard-mode, a demon and a beast life, with 0 faults.

### Watch out
- **Save data: promises, weights and the new game keep small entries in `flags`. Old saves work without them.**

---

## 2026-12-22  v28 part 62: breath and vows (place v902)

### Added
- Breath & Vow, a new page under Cultivate, with two ways to build Will without picking a Will choice (XianVows: the rules, XianVowPage: the page, new). It opens from the menu and from two new lines on the Cultivate page (XianNav, XianGame3).
- Breath: press and hold to breathe in, let go to breathe out, and stay inside the moving circle. 10, 25, 45 or 60 seconds give Will +1, +2, +3 or +4. Three sittings a day count, then it is practice. Sittings under 10 seconds don't use one up. Endurance makes slips cost less, and a counted sitting eases a little Strain.
- The daily vow: three small promises on offer each day, eight in all, kept over your next 8 to 20 choices in the story. Kept: Will +6, up to +10 with days in a row. Broken: Will -4. Let go of on purpose: Will -2.
- A choice that would break your vow says so before you press it (XianNow). Here-and-now actions count too (XianStoryX). The Will card mentions the page (XianWill), and What's New has an entry (XianUpdates).

### Checked
- test/vow_check.luau (new): every vow kept, broken, run out and let go; days in a row; three sittings a day; and simulated players. Attentive ones hold for about 45 to 60 seconds, while holding the button down or mashing it fails within 8.
- All other offline checks pass.
- Live on test saves with real presses, PC and phone size: two counted sittings (11 and 16 seconds), choosing a vow and letting one go, the warning on a choice, a vow broken in the story, and all eight vows run through the story by the test bot. Nobody has held the full 60 seconds by hand yet; that is only simulated.

### Watch out
- **Save data: one new small table, `flags.steady` (today's vow, days in a row, sittings, best time). Old saves work without it. It belongs to the life, like Will, so a rebirth clears it.**
- Days change at midnight UTC, like the daily duties.
- Second Thoughts takes back a choice but doesn't mend a broken vow. The page says so.

---

## 2026-12-22  v28 part 61: the first days, instants with their own scenes, and no more dead ends (place v900)

### Added
- The first days: chapters between landing and the first story for every path, stories met on the road between places, and eight more places (XianDays, XianSpots, XianOpening, new and changed).
- Instant actions belong to the place you are in and have their own scene. You think, talk to somebody there, or walk to another part of it (in a market: the smith, the artifact stall, the well). They never leave the chapter (XianSpots, XianNow).
- Will choices are written for the chapter they stand in (XianWillS, XianWill).
- Act one, the First Archive, the Northern Depths and the road people's waiting, resting and parting chapters rewritten at full length (XianBeats17, 18, 19).
- At a realm gate the full text is told once. After that each visit is another day of waiting there (XianGates).

### Bugs
- Killing a companion because of the other voice could lock every way on and end the story for good (Riv's death did it in the northern caves; Shan's in over 600 chapters). The story now goes on without them: they no longer speak, they can't be talked to, and stories about them don't begin (XianMind, XianStoryX).
- A mortal could catch an arrow, and use Qi or an aura on the Unwritten Road. Those choices now need the right realm and say why (XianDays, XianGen).
- Older chapter texts could replace newer ones, depending on load order. The newest now always wins (XianStoryX).
- Phone: long lines ran off both sides of the screen in the mind scenes and the questionnaire (XianMind).
- Detours no longer light campfires in throne rooms and caves, and road people no longer turn up in the middle of a rite (XianExpand).

### Polish
- Far less repeated text: results, scenery, travel lines, aftermaths, constitution trials and the hall's namings all take a telling you haven't had yet (XianStoryX, XianScene, XianDepth, XianProse, XianFate, XianBeats1).

### Checked
- Live on test saves: long lives (up to 260 chapters) on every opening path, two hybrids, later realms, and the hard flag. The last five lives had no repeated line. One flag came from the test bot.
- Instants tried by hand in two scenes: the chapter stayed where it was. Locked arrow and mind scene seen on phone size.
- All offline checks pass. New: test/days_test.luau, test/dead_check.luau. story_check now reads the XianBeats texts too.

### Watch out
- **Save data: new small entries inside `flags`: rdL, wayT, saidL, dpT, dpL, dpE, dpEn, brT, trN, bridgeSeen, fallN, gateN, gateS<act>, againN, goneL, goneN, dp_<id>_hurtS. Old saves work without them.**
- A new XianBeats<number> module replaces the text of any lower number.
- The new chapters and places have no paintings of their own yet.

---

## 2026-12-22  v28 part 60: how to play, for every market game (place v885)

### Added
- How to play for all eight market games: the goal, the steps, how you win, and a tip, in plain words (XianMarketHelp, new).
- Chess has a picture for each of the seven pieces, with green dots for where it may go.
- The first time you choose a game you see its rules before you sit down. After that you go straight to the table.
- "How to play" at the top of the games list opens the rules of any game, and every table has its own "How to play" button (XianMarket).

### Polish
- In chess the board waits while you read, and you come back to the same position. In the other games you start a fresh round after reading, so nothing runs on without you. It costs nothing.
- The lanterns go out behind the rules, so the text is easy to read.

### Checked
- Live on PC size and phone size: all eight pages open, no text is cut off, the first and second visit behave differently as they should, and a chess game survived reading the rules halfway. No errors in the log.
- test/market.luau now checks that every game has rules and that the main numbers and chess pieces in them match the game. market and gate_check pass.

### Watch out
- **Save data: one new number per game in `counters`, `mk_r_<game>` = 1 once its rules have been seen.** Nothing old changes.
- If a number changes in XianMarketRules, change the sentence in XianMarketHelp too.

---

## 2026-12-22  v28 part 59: nine paintings that were left behind (place v883)

### Added
- Nine clean paintings that were finished but never uploaded: seven demon weaver scenes, "Order, at Any Price" and the Ninefold Ferry (XianArtCh).

### Polish
- The nine ferrymen no longer smoke and play dice; the line matches the painting now (XianArrivals).

### Checked
- Each of the nine shows in its own chapter on the real story screen, with no errors in the log. gate_check and return_check pass.

### Watch out
- Still held back: five tea-house `_bm1` paintings (a smoke-like curl; repaint), `sq_pupil_o1` and `hard_price_1`.
- The old versions of these paintings are still on the owner's account, unused. Only the owner can remove them, in Creator Hub.

---

## 2026-12-22  v28 part 58: the Lantern Market (place v881)

### Added
- **The Lantern Market**, a Merchant page beside Rolls, also reached from a gold word on the Rolls page (new modules XianMarket and XianMarketRules, XianNav, XianGame3).
- The stall sells named goods at fixed prices, for Spirit Stones or for market jade won at the games. The Fence buys spare herbs at seven tenths of their worth.
- Eight games: Three Bowls, the Blind Jade-Cutter, Daoist Chess (full xiangqi), Spirit Bones, Sealed Cauldrons, the Egg Altar, the Soul-Lamp and the Tasters.
- Body stats widen the margin in every game: slower bowls, a wider cut, more whispered hints, a wider safe warmth.
- Daoist Chess has four tables. A win pays x1, x2 (with a better grade), x4 and x8, and 1, 2, 3 or 5 market jade.
- Eleven market paintings are queued for when Codex is back (art/gen_v57.py, art/gen_art.ps1).

### Bugs
- "Foundation (30 stages away)" now counts whole realms: "2 realms away" (XianGates).
- "1 milestones reached" reads properly (XianGame3).

### Polish
- Phone: the market's left column no longer runs under the list, the game table is taller, the chess board's lines are thicker, and no rule text is cut off (XianMarket).
- What's new has an entry for this part (XianUpdates).

### Checked
- Every table opened and looked at; buying, selling, a loss, chess moves and a whisper with real mouse input; a win in all eight by an auto-player with an untrained body.
- The hardest chess opponent thinks without a stutter (worst frame 21 ms). Simulated iPhone 7. No errors in the log.
- market (each chess table beats the one below it), gate_check, story_check and v15.

### Watch out
- **New save fields under `flags` for the market (daily stock, daily prizes, market jade). Old saves need no change.**
- **No bets, on purpose.** Roblox bans staking in-game items of value on chance, simulated gambling included. Playing is free, a loss costs nothing and skill decides. Keep it that way when adding games.
- Three full prizes a day for each game; after that a win pays little.

---

## 2026-12-22  v28 part 57: the fall, a harder hard mode, the missing tabs (place v875)

### Added
- **The opening in order.** The first scenes are the modern world. "Refund it" now comes only after the game has done something worth refunding (XianStoryX prologue).
- **The drop.** Xian's questions end with the floor opening: the fall, a view of the whole land, then a landing for each path that leads into its first chapter (new module XianOpening).
- Question lists at the start of each path, so the player learns where they are, and 38 travel chapters (`way_*`) with asking the way before places they have never been (XianOpening).
- Red Lantern: the gifts are real Spirit Stones and items, the lamp-boy Moth answers basic questions about the world, the rite says plainly what it does to the boy, and its instant actions belong to that room (new module XianRed).
- Instant actions sit in a green HERE AND NOW box, with notes on choices for fights, Will odds and realm needs (new module XianNow).
- THE ROAD AHEAD: from two acts before a realm gate the story says what it will ask, and the choice itself shows the realm and how far off you are (XianGates.ahead, XianGates.warn).
- A home painting per realm, separate from the Cultivate tab: slots are in, the 31 paintings are queued (XianNow.HOME).
- **Hard mode is hard.** Qi x0.6, breakthroughs -12% and half the Qi lost on failure, gates one realm higher, foes x1.5, trials x1.75, stones x0.6, prices x1.5. "Settle it with the mortal kingdoms" is a war in chapters with real battles, and losing one ends the life. Will choices can fail; a stronger Will fails less (XianRed, XianWill, XianFate, XianCore).
- Bonuses to cultivation speed matter more without racing past the story (XianCore.USE).

### Bugs
- **Sect, Meridians and Updates had no menu entry, and closed tabs were hidden without a word.** All three are back; a closed tab stays, dimmed, and says what opens it; a new life no longer shuts the tabs you had earned (XianNav, XianNow).
- **The story was installed twice in the live game.** The second pass put filler chapters and double choices back into every chapter, among them a rainy road between the fall and the landing. It runs once now (XianGame).
- **Losing a war in hard mode showed "You died" but the life went on.** The reset crashed. The admin buttons that reset the original and the hard story had the same fault (XianGame3).
- The lost fight said "You are carried home. Nothing is lost." while you died (XianBattle, XianFate).
- A wandering scene could cut into the fall, the landing or the end of a journey (XianStoryX, XianScene).
- Choices that did not belong in their scene are swept out (new module XianSense).
- Calm Mind showed +0% for its half percent (XianTabs).

### Polish
- The bridge line "...decides where you go next, and it is not here" is rewritten (XianScene).
- What's new has an entry for this part (XianUpdates).

### Checked
- On the real story screen: the prologue; the fall and landing for demon, beast, human, architect and no path; the altar gifts (stones went up) and Moth's questions; the rite; a travel chapter and the crossroads.
- Hard: a war battle lost on purpose restarts the life at Mortal Shell with hard still on; Will choices both failed and held.
- All 25 tabs open with content; dimmed tabs explain themselves; simulated iPhone 7; no errors in the log.
- story_check (43,759 chapters), return_check, gate_check, will_test (1, 4, 9), battle, life, v15, speed, music_check and bot.

### Watch out
- **New save fields under `flags` (`op_*`, `o_hw_*`, `way_*`). Old saves need no change and keep their place in the story.**
- **Hard mode saves feel the new numbers at once.**
- **Losing a hard-mode war sets the story back to the start and cultivation to Mortal Shell, on purpose.** Stones, items and rebirths are kept.
- The new paintings, and the refund picture, wait on the Codex limit (26 Dec 2026, 4:01 PM). Until then those scenes use the art they had.

---

## 2026-12-22  v28 part 56: acts ask for a realm, phone fixes (place v867)

### Added
- **Realm gates.** Every second act from Act 16 asks for a cultivation realm: 16 Qi Condensed, 18 Foundation Forged, 20 Meridian Opened, 22 Qi Sea Formed, 24 Golden Core, 26 Nascent Soul, 28 Spirit Refining, 30 Void Tribulation, 32 Immortal Ascension. Hard mode asks one realm more (new module XianGates; hooks in XianStoryX and XianRealms.onBreak).
- Nine waiting chapters, `gate_16` to `gate_32`. While you wait you can cultivate, live a side story or walk an unwritten road. A message says when the road is open.

### Bugs
- Coming back to a finished chapter could show only locked choices: "Go on" was made but never reached the ink screen (XianStoryX).
- **On a phone, Settings could not be closed.** It has a Close word now, and all rows fit (XianMusic).
- On a phone the joystick lay over Continue and Settings. Roblox's touch controls are off now (XianGame3).
- "Hold C" is no longer shown on touch screens (XianPanels).

### Polish
- Quiet music pieces are lifted to the level of the others; one void track was almost silent (XianMusic).
- Shorter Auto Breakthrough text, it was cut off in the Store on a phone (XianPasses).

### Checked
- On the real story screen: all nine gates stop you and open, played on to the last page, no act replayed while waiting, no errors.
- Simulated iPhone 7: title, gate chapter, Cultivate, menu, Store, Settings.
- Two players on one server: a human and a demon life, over 130 chapters each, no game errors.
- Pass: a copy of the server code given a made-up result. Cancelled gives nothing, bought unlocks at once, then a breakthrough happened without a prompt. Roblox's own payment window was not used.
- Music: 60 tracks load and give sound; moods change with the scene; volume, mute and unmute work.
- story_check, return_check, gate_check (new), will_test (1, 4, 9), life, battle, v15, speed, music_check and bot pass.

### Watch out
- **New save fields: `flags.gateR`, `flags.gateAt`, `flags.gateDry`.** Old saves need no change.
- **Old saves already in Act 16 or later meet the next gate too, but are asked for one realm at a time, starting at Qi Condensed.**
- **Lives with no path have no gates, because they cannot cultivate.**
- XianInkViews still says "hold C" in its tutorial on phones (Bonkierr's file, left alone).

---

## 2026-12-22  v28 part 55: no path left out, days after the last page, pass on sale (place v861)

### Bugs
- **Lives with no path never got a single saga.** The "not in the prologue" check shut them out for the whole game (XianStoryX.nextArc).
- After the last page the same day came round forever. The quiet days now last 18, then "Go and see who needs you today" gives you sagas you have not lived yet, until there are none (XianOrigins).
- Walking past the memory of a dead person counted as leaving too early and gave a bad ending (XianArcs7, XianArcs8, XianExpand).
- A person could introduce themselves twice, because Will choices did not move their story on; Will choices could also be a killing choice (XianWill).
- Up to three Will scenes at one chapter. Now one, then none for 6 chapters; "Take the power of the world" at most once in 40 (XianWill).
- Menu text ("A person who can change your road.") and `*stress*` stars leaked into the story (XianStoryX.plainDesc, XianGen, XianProse.truth).
- Broken English in the personality quiz result (XianMind.feels).

### Polish
- **The Auto Breakthrough pass is on sale**: id 2129549184, base price 200 Robux (XianPasses).
- The same person says something different on the 2nd and 3rd meeting, and neutral people stop after 4 trades (XianPeople).
- At most one choice per chapter gets a personality remark (XianMind.voice).
- Detours are dealt in turn, so neighbouring chapters no longer share the same two (XianExpand).

### Checked
- By a test bot on the real story screen: a human life from birth to the Ascension ending, about 720 chapters, fights won for it; a pathless life from birth past the last page, about 720 chapters, no fights won for it; then 693 more chapters after the ending. No errors.
- Store shows the pass as owned for the place owner.
- story_check, return_check, will_test (1, 4, 9), life, battle, v15, speed, music_check and bot (11 lives) pass.
- Not checked: how the music sounds, phones, a second player, a real purchase of the pass.

### Watch out
- **New save fields: `flags.wlSideAt`, `flags.wlWorldAt`, `flags.pp[k].v`.** Old saves need no change.
- **The pass can be bought before this version is published, but only works once it is.**
- The whole story can be finished at the Mortal realm, without cultivating. Realms only open extra choices; no act asks for one. Left as it is: a design decision.

---

## 2026-12-22  v28 part 54: no loops, slower road, old wounds, music for every scene (place v856)

### Bugs
- **The story could loop.** A choice that led back to an older main chapter let you live it (and its rewards) again, for example after beating Wang Shan's brothers. It now takes you on to the nearest chapter you have not lived; a choice with a reward is spent once used; a won fight always goes forward (XianStoryX.onward, X.forward).
- About 900 chapters showed part of a sentence as somebody's name ("You go in sideways:" in the speaker colour, repeated on every page). Text only counts as speech now if a quote follows (XianProse.truth).
- "Your body is still a mortal body" and similar lines are checked against your real realm, and change with it (XianProse.truth).
- Every realm asked and answered with the same lightning message. Each realm now has its own prompt, success, failure and scene (XianBreak, XianPanels).
- The page showed through behind a fight. It is dimmed now (XianBattle).
- Heaven's lightning came back with the same words every time. Three different strikes, then it stops; kind characters may fight it too (XianSoul).
- A wandering scene you walked away from was dealt again word for word (XianStoryX).
- "The arc" and "the saga" are gone from what people say in Acts 16 to 33; "the Golden Scale Merchants's" is fixed; one travel line began without a capital (XianProse, XianDeep, XianScene).

### Polish
- **Music follows the story** (XianMusic): grim, tense, chase, eerie, mystery, sorrow, tender, hope, triumph, heaven and calm scenes, read from each chapter's own words, with about 90 big scenes set by hand; otherwise the place decides. Fights play a duel piece, or an epic one when the foe is far above you or you fall below 35% health. Breakthroughs, wins and losses have their own. All tracks are free Creator Store music by id.
- **Settings: music mute, and a volume line you drag.** Both are saved.
- **Breakthrough choices do something**: body, qi or heart, each with a lasting gain shown before you pick (XianBreak).
- **Auto Breakthrough gamepass**, with an On/Off switch in Settings for owners (XianPasses, XianPanels, XianMusic). It has no Roblox id yet, so the store shows "Soon".
- **Quests > Old wounds**: fight the people who hurt you. Fear makes them up to a quarter stronger than they were (XianWounds, XianNav).
- **Cultivation is slower**: about 13 minutes of pressing for the first realm, 23 for the second, about 50 by the sixth, about 41 hours in all. Multipliers that sped it up were cut (XianCore, XianGame).
- **Will training** inside the story: 7 kinds of place, three steps each, with a safe and a costly way (XianWillT, XianWill).
- Fewer interruptions between main chapters, side sagas at most once every 10 chapters, and a new act opens by recalling your own last choices (XianStoryX, XianScene.recap).

### Checked
- Played by a test bot on the real story screen: Act 31 to the end, and all of the endings "Ascend", "Lay the burden down" and "Set out"; and one new life from birth to Act 24, about 290 chapters. No errors, no quest loops.
- By hand: mute, volume, an extreme fight (epic music) and losing it, the Awakening scene, the Foundation prompt, an old wound fought and closed, the pass breaking through by itself.
- story_check, return_check, will_test, life, battle, v15, speed, bot (3 lives) and the new music_check pass. core_test still fails on line 20, as it did before.
- Not checked: how the music sounds (picked by title and measured loudness), phones, and buying the pass.

### Watch out
- **Save data: all Qi numbers are 100 times bigger. Old saves are converted once, marked by `G.counters.q54`.**
- **New save fields: `flags.bk`, `autoBreakOff`, `cutN`, `actAt`, `actRecap`, `sagaAt`, `woundsOver`, `wltr_*`, `wlTrainAt`, `hvStrikes`; `storyFlow.spent`; `counters.musicPct`, `counters.musicMute`; trauma entries now keep the foe, its realm and your tries.**
- To sell the pass: create it on Roblox and put its id in XianPasses, `key = "autoBreak"`.
- XianGame and the ink part of XianPanels were edited in the place only; the copies in this repo are older. XianStoryX, XianNav, XianPanels, XianDress and XianFate were patched in place, so the ink UI work in them is untouched.
- Will training chapters use their town's picture until they get their own.

---

## 2026-12-22  v28 part 53: played to the last page (place v845)

### Bugs
- **An open question could vanish.** When a training loop finished, the page redrew and wiped "You still have 2 things you could do here", so you had to choose again. The redraw now waits until you answer (XianStoryX: X.asking, X.renderSoon).
- **The story went round in a circle after its last act.** After Act 33 "The Road Continues" sent you to look for the Second Archive again, back in Act 16. There is a new chapter, "The Day After the Last Page": an opening for each of the four last endings, then nine small days, side stories and the Unwritten Road (XianOrigins).
- A detour counted as the main road, so a side trip inside it could lose your place (XianStoryX.isMain).
- Sixty-odd notes to ourselves were read out as story: "Back to the hub", "Excursion: ...", "(This is a hub. Visit the excursions ...)", "the player's own heart", "Act 17" (XianRoads.tidy).
- Old Wound chapters had two full stops: "a roof until you were dead.. It is" (XianSoul).

### Polish
- A chapter you come back to within 15 chapters opens with one short line and its last paragraph, not the whole text again (XianStoryX.short).
- Righteous and Unhinged have 16 lines each, up from 6, and every one is heard before any comes back (XianMind).
- People of the Road: five ways to run into someone, three ways for them to say what you mean to them, two ways to turn up in trouble. All seventy used the same words (XianPeople).
- Four openings for "Ask them what is really wrong" sagas, five endings for detours, five more lines for a road that takes you elsewhere, longer memory for scenery lines (XianDeep, XianExpand, XianScene, XianProse).

### Checked
- By a test bot on the real story screen: one Human life from its trial to the last page ("Tend the World"), 445 chapters through Acts 16 to 33 except 31, with no errors.
- All 110 endings and all 3,317 written chapters opened one by one: no errors. Not included: the generated saga chapters (dp_) and padding variants, which only have the offline tests.
- Demon, Beast, Architect and Weaver played from their first chapter to one ending each. Rootless and Hybrid were played from their first chapter past the Crossroads. For all six, and for The Watcher and the "seek" ending, the road after an ending was followed: all lead on.
- The question box held 8 of 8 times with a wait of 5 seconds.
- story_check (now also looks for our own notes in choices), return_check, Will test at stages 1, 4 and 9, and 190 bot lives pass.

### Watch out
- **Save data: new flags `G.flags.lastIds`, `G.flags.again`, `G.flags.stateSaid`, `G.flags.afterN`; `proseRecent` now holds 110 entries, up from 40.** Old saves load as before.
- "The Day After the Last Page" uses its town's picture until it gets one of its own.
- Test saves: the test key and bot now leave the shared place right after Play starts.

---

## 2026-12-22  v28 part 52: a wolf life, and side trips that lost the main story (place v840)

### Bugs
- **The main story could be skipped.** A side trip taken inside a side story overwrote the way back out of the first one, so you came back to "The Road Continues" (late-game text) instead of your next main chapter. Return points are now kept one inside the other, and if one is ever missing you go on from the last main chapter you stood in (XianStoryX.setRet, popRet, mainNext).
- After a path's own ending (King of the Untamed and the others) the story talked about the Sealed Throne, the seven and the Warden, which that life had never seen. A new chapter, "The Same Dream", now leads to the Crossroads of Three Winds, where the shared story starts (XianOrigins, XianWill).
- A romance scene you left undecided played again a few chapters later. It waits 60 chapters now (XianSoul).
- Wolves were given lines about their hands, sleeves and robes (XianProse).
- "Risky: about 70%", "Costs 20 stones" and "Skips ... and rejoins at ..." were read out as story (XianStoryX.plainDesc).
- "The road goes on to What Came After." and "Wandering: The Caravan of Masks" in the middle of a sentence (XianBraid, XianExpand, XianDeep).

### Polish
- Sagas open in eight different ways and "Let it go" has eight answers. Both had one (XianDeep).
- More lines for the journey between places, and none comes back until the others have been used (XianScene).

### Checked
- A full wolf life from a new save, before and after the fixes: repeated sentences fell from 114 in 70 chapters to 17 in 71. No errors, no dead ends.
- A second run of 116 chapters (45 of them on the Unwritten Road): the main story carried on through crisis, response, the abyss cultivator, the council and the seventh. No errors.
- Three sagas, each declined and then reached again by the same choice: none opened again.
- Unwritten Road: the scenery changes from scene to scene.
- Home and story screens laid out at 812 x 375 (phone size): everything fits and long choice lists scroll. A real phone and touch are still not tested.
- story_check and the new test/return_check.luau pass; Will test at stages 1, 4 and 9: 0 errors; bot: 160 lives.

### Watch out
- **Save data: new flags `G.flags.mainAt` (last main chapter), `G.flags.retStack` (return points, text joined with "|"), `G.flags.romSeen` and `G.flags.bridgeSeen`.** Old saves load as before.
- Set a return point with `X.setRet(G, step, id)`, not by writing `G.flags.arcReturn` inside a side story.
- `ServerStorage.PM_stage` still holds an older XianStoryX. Deploying it would undo parts 51 and 52.

---

## 2026-12-21  v28 part 51: playtest, repeated lines, sagas, places outside the world (place v835)

### Bugs
- A saga you had finished or walked away from could start again. It is not offered twice now (XianStoryX).
- Side stories and events no longer cut in between two beats of a saga's act (XianStoryX.midAct).
- A wound no longer locks the only way out of a saga (XianSoul).
- Wolf chapters offered things only a person can do. They have their own extra choices now (XianSide, XianMix).
- The Threshold, the Archives and the other places outside the world offered wells to dig and a child by a gate, and you walked there "through the trees". They have their own extra choices and arrival lines now (XianSide, XianScene, XianStoryX.APART).
- The path choice at the start was read out as if it were story (XianExpand). "Do nothing:" had a missing space (XianStoryX).

### Polish
- Far fewer repeated sentences: more scenery lines, a longer memory of what you have read, three recaps for each Will choice, ten look-lines per region in the sagas (XianDepth, XianProse, XianWill, XianDeep, XianScene).
- Unwritten Road: each scene counts as its own chapter for the scenery line (XianDepth).
- The Journey tip and the Story tutorial describe the current screen (XianPanels).

### Checked
- On the real story screen with a random bot, on a test save: about 470 chapters across a Demon, a Human and a late-game run (Acts 17, 20, 23, 27, 30, 32). No errors, no dead ends.
- Looked at the hub menu, Cultivator, Story map, Chronicle, Quests, Realms, Body and Inventory.
- story_check passes. Will test at stages 1, 4 and 9: 0 errors. Bot: 300 lives, none stuck in a main chapter.
- Not checked: a real phone, a full wolf life from the start, the repeated scenery on the Unwritten Road and the saga restart after their fixes on screen.

### Watch out
- **Save data: new flag `G.flags.depthSeen` (last 40 scenery lines read), and `G.flags.depthLast` is now a table {id, loc, text}.** Old saves load as before.
- The new ink UI modules were being put in at the same time (from ServerStorage.PM_stage), and are part of v835. `PM_stage` still holds an older XianStoryX and an XianInkStory with test lines marked `--TESTHOOK`; `PM_backup_inkui_v3.XianInkStory` has them too. **Copy both scripts from the live ones before deploying from that folder again**, or the fixes above are undone.
- The ink modules, and the ink parts of XianStoryX, XianPanels and XianMind, are still only in the place.

---

## 2026-12-21  v28 part 50: late story files in the repo, wider offline checks (place v827)

### Bugs
- At the end of Act 20 and in one Act 28 chapter, a realm choice took the road without marking it as taken. It marks it now (XianStoryX.shareLocks).
- Main story Acts 17 to 33 were never in the painting queue, because the queue was built from a chapter list without them. They are included from now on (art/dump_chapters.luau).
- 609 chapters could never be painted: a double quote in the scene text broke the paint command, and the job was marked as failed (art/gen_art.ps1).
- The play-through bot had stopped running after earlier changes; it runs again (test/bot.luau).

### Polish
- XianStory117 to XianStory133 (Acts 17 to 33) are now in the repo, byte for byte the same as Studio. The older repo copies of XianStory, XianStory116 and XianStory134 are up to date too.
- The offline checks load every XianStory file by themselves, and stop with an error if one does not load (test/storyfiles.luau).
- New check, about 2 seconds: `lune run test/story_check.luau` looks for broken links, dead ends, choices that skip a locked road, and writer's notes left in the story.

### Checked
- story_check: 43,345 chapters, passes, all of Acts 16 to 33 present.
- Will test at stages 1, 4 and 9 over 43,238 chapters: 0 errors.
- The same lock check inside Studio: 60 decisions, no choice skips a lock, no broken links.
- Bot: 120 lives, none stuck in a main story chapter. It does not walk Acts 16 to 33, since the road into Act 16 is added by XianGame at start.
- Not played again on screen after this change.

### Watch out
- Save data unchanged.
- Correction to part 49: Act 16 was in the headless tests, in an older version. Only Acts 17 to 33 were missing.
- The ink screen modules (XianInk, XianInkStory, XianInkShell, XianInkSkin, XianInkPages, XianHub) are still only in the place, and the repo's XianStoryX and XianMind lack their ink parts.

---

## 2026-12-21  v28 part 49: late story playtest, Acts 16 to 33 (place v826)

### Bugs
- At the story's big decisions, 26 added choices (realm, personality, "Take notes", "Overwhelming strength") led down one of the roads without closing the others, so a later visit could still take a second ending. Added fillers are gone from those decisions, and written ones now close the other roads too (XianStoryX.shareLocks, XianPower).
- Side stories could cut in between the last decision and the ending. Nothing cuts in after a major choice, or into Acts 32 and 33 (XianStoryX.nextArc).
- Three late chapters showed the writer's raw "Hub: ..." note instead of story text. They have real text now (XianRoads).
- 60 main story chapters only offered generic filler choices. Each now has three of its own (XianRoads, new; XianExpand).
- Story text repeated menu notes ("Leads on: ...", "Dialogue: ...") and sometimes told what you did twice (XianStoryX.plainDesc, XianScene.bridge).
- About 38 late places had no proper name in the travel lines (XianScene).
- Riv was "he" in seven late acts and "she" everywhere else; now always "she". Act 24 switched to "I" and "we"; now "you" (XianStory117 to XianStory134).
- A quoted word inside a choice could get mismatched quote marks (XianStoryX.speech).

### Polish
- The endings show only their own choice plus the Will choice (XianRoads, XianStoryX).
- In sealed places, doors into other storylines wait under "More paths" (XianStoryX.APART).
- Moving between two rooms of the same sealed place is no longer told as a journey (XianScene).
- Major decisions keep their plain wording, without a personality ending (XianMind.voice).

### Checked
- In Studio on a test save: 327 late chapters opened on the real story screen. All showed, each with an open choice, with no raw notes and no errors.
- Clicked from the last decision through each of the four endings and back to free play. This was before the last edit to the decision locks; after it, every chapter was opened again but the endings were not clicked through again.
- All 43,339 chapters loaded in the game: no choice leads to a missing chapter. 26 decisions close roads; no added choice skips the locks.
- Not tested: a real phone.

### Watch out
- Save data unchanged. A save that already took two roads at one decision keeps both.
- XianRoads is a new module in ReplicatedStorage.
- XianStory117 to XianStory133 (main story Acts 17 to 33) exist only in the place, not in this repo, so the Riv and Act 24 fixes are only in place v826.
- The headless tests never loaded main story Acts 16 to 33. Earlier "all chapters" results (parts 46 to 48) left them out.

---
## 2026-12-21  v28 part 48: phone layout, timed crossroads (place v820)

### Bugs
- On phones the story screen, menu and quiz were drawn about half size (choice rows 21 px, menu rows 23 px). Screens under 600 px tall now draw larger: choice rows 38 px, menu rows 39 px (XianInk.makeRoot, XianInkStory, XianHub, XianMind.quizInk).
- The choice list had no working height limit (Roblox's automatic sizing ignores a maximum). It now stops under the title, scrolls, and says "Scroll for more" (XianInkStory).
- The game could turn to portrait, where the text would be unreadable. Locked to landscape (StarterGui.ScreenOrientation).
- Spoken lines written in single quotes got a deed's ending ("...before they arrive.", as gently as you can). They now get a spoken one (XianMind.voice).
- The MAJOR CHOICE label ran off its card on a phone; shortened (XianGame).

### Polish
- "Face the moment" from the story screen goes straight to the clock instead of paging through the chapter you just read (XianCinema, XianInkShell).
- The cinema screen uses the game's own lettering, and its cards fit a phone (XianCinema).
- Will cards that force or commit to a road have a line of description (XianWill).
- Gentle characters' wording rewritten, and left off deeds it does not suit (XianMind).

### Checked
- In Studio on a test save, with the ink screens sized to 844x390: hub, menu, story, quiz and the timed crossroads. 74 chapters at PC, 844x390 and 667x375: nothing overlaps, and "Scroll for more" shows only when there is more. No errors.
- The clock running out at a crossroads leads on to the "do nothing" road.
- Headless Will test over all 42,726 chapters: 0 errors, as before.
- Not tested: a real phone (touch, notch, speed). Choice rows are 37 to 40 px, a little under the usual 44.

### Watch out
- Save data unchanged.
- XianInk, XianInkStory, XianHub and XianInkShell exist only in the place, not in this repo, so their part of this change is only in place v820.

## 2026-12-21  v28 part 47: Will playtest, two fixes (place v815)

### Bugs
- Crossroads had no Will choice. Now Will forces the road that is shut to you there (a righteous player can seize the Throne), or commits to an open one if none is shut (XianWill.choices).
- A gentle character's wording was added to cruel choices ("Make an example of the weakest one, careful not to hurt anyone"). It is now left off choices that go against who you are (XianMind.voice).

### Checked
- Headless: all 42,726 chapters with choices at Will stages 1, 4 and 9, 0 errors. At most 13 have no Will choice: the 9 growth chapters, the title step, choosing your path, choosing one partner, and one realm gate at stage 1 (test/will_test.luau now checks every chapter; add a number to sample).
- Played in hard mode in Studio on a test save: forcing a shut road, ending a side story, being pulled into a storyline, forcing the Throne at a crossroads, and the forced merge, which gives the hard mode move.
- All 140 storyline chapters and endings opened in the running game: title, choices, a Will choice and a way out on every one. 144 other chapters measured: no list outgrows the screen. No errors or warnings.
- Not tested: a real phone or the device emulator. The ink screen scales one 1280x720 layout, so it should look the same in landscape, but choices will be small to tap.

### Watch out
- Save data unchanged.

## 2026-12-21  v28 part 46: Will, 20 Will storylines, folded choices (place v812)

### New
- **Will**: a stat with 10 stages, from A Wish to The Throne Inside. It grows when you act like yourself, face an old wound, come back from high strain (or follow the other voice, if your personality is a dark one), and use Will. Each stage is taken in a short written chapter (XianWill, XianWillB).
- **There is always a Will choice.** Depending on your stage it holds on, forces a road that is shut to you, skips chapters, turns the story, or ends a side story. Exceptions: the chapter where you choose your path, and the title screen step (XianWill.choices).
- **20 Will storylines**, 6 chapters and a Throne ending each: 152 new chapters with the growth and world chapters (XianWillA, XianWillB). Will use strains the world; at 60% a storyline pulls you in. Every storyline chapter has "Let go, and go back to your own road": it costs nothing and your place is kept.
- **Forced merge**: from Will stage 8 you can take the power of the world at any realm (XianWill.takeWorld, XianBodies.wcNeed).
- **Stats page**: a Will card with strength, stage, what it can do, your hold on the world, strain on the world, storylines finished and where you bent the story (XianWill.card, XianTabs).

### Polish
- Long choice lists fold on the ink story screen: the strongest few, then "More paths (N)", which swaps the list for the rest (XianInkShell.onStory, XianStoryX card heads).
- Coming back from a Will chapter never drops you into a roadside event (XianStoryX go).

### Checked
- Headless: 1,706 sampled chapters at Will stages 1, 4 and 9, 0 errors, none without a Will choice; all 20 storylines reach their ending (test/will_test.luau).
- Played in Studio on a test save: folding, growing a stage, being pulled in, letting go, the forced merge, one Throne ending, the Stats card, Story map. No errors or warnings.
- Not tested: phones, hard mode on screen, a crossroads with the Will choice on screen, the other 19 storylines on screen.

### Watch out
- **New save data: `G.flags.will`** (a table: strength, stage, pull, storyline progress). Old saves get it at stage 1 the first time it is read.
- XianInkShell exists only in Studio; the folding edit is not in the repo.
- The new chapters use shared place paintings until their own are made.

## 2026-12-21  v28 part 45: playtest of part 44, six fixes (place v808)

### Bugs
- The same personality choice ("Eat the townsfolk") could appear twice in one chapter: 136 extra copies in 118 chapters, now 0 (XianSoul.inject).
- After a constitution trial or a realm choice, the rules note ("It can kill you", "Uses Will...") was read out as story before the real line. Now only the real line plays (XianStoryX choice note, XianBodies rulesDesc).
- The death chance vanished from a trial if you left the game and came back. It now shows every time (XianBodies.arcFor).

### Polish
- The eight big world-child scenes show only their written choices, without generic filler (XianBodies.installWorldChild, onlyWritten in XianSoul, XianMix, XianWeb).
- No "Buy the truth" or other side actions in the middle of a constitution trial (XianBodies.arcFor).
- Realm choices no longer go on hub chapters (XianRealms.installGeneral), so there are fewer than the 417 listed in part 44.

### Checked
- By hand in hard mode on a test key: died in the Myriad Poison trial and woke on the road; tried again, prepared (44% down to 31%) and won the body; merged with the world-child and got the hard move; took a hard-only realm choice on a main chapter. No errors or warnings in the last run.
- NOT checked: the relic and fight versions of these fixes on screen, normal mode, phones.

### Watch out
- Save data unchanged.
- The ink story screen lists every choice at once (13 on one main chapter). The old screen folded them to about 4 to 6. Not changed here, because the ink screen is someone else's work in progress.
- A chapter with onlyWritten = true gets no filler from XianSoul, XianMix or XianWeb. The story installers seem to run more than once, so mark a chapter instead of only removing choices.

## 2026-12-21  v28 part 44: 25 story constitutions, the world-child's move, realm choices on the main road (place v804)

### Bugs
- Moveset picker: a move kept its blue border after you took it off, so you could not tell what was equipped. Equipped moves now say EQUIPPED (XianBattle.movesetPicker).

### Polish
- 25 new constitutions, three of them poison, each with three ways in (75 arcs): usually two finds you put in your body (a lightning dragon's bone, a serpent king's pearl) and one insight that opens after enough chapters of that element. Same trial rules as before: death chance by rarity, prepare first, harder in hard mode, a bad ending you can come back from (new XianBodies).
- Every new constitution teaches one move you can equip (XianBodies.moves, XianBattle.pool).
- The world-child: merge with her at Nascent Soul and you get "Two Suns Rise". In hard mode it takes one realm more and gives "The Ended World Remembers". Merge too early and she sleeps, then wakes when you reach the realm (XianBodies.installWorldChild).
- Realm choices outside the sagas: 92 on main chapters, 174 more on main chapters that only show in hard mode, and 151 in other hand-written arcs (XianRealms.installGeneral).
- The Ladder of Heaven shows your comprehension of each element (XianRealms.text).

### Checked
- In Play on a test key: all 75 arcs lead somewhere real; death odds are 12.6% for a Legendary body at realm 5, 8.8% prepared, 16.4% in hard mode; world-child tested at 4 realm and mode cases. No console errors.
- By hand on the real screen: took the lightning-dragon bone, prepared, won the body, equipped the hard world-child move and won a fight with it.
- NOT checked: the death ending on screen, the other 24 bodies by hand, the balance of the new moves over a long game, phones.

### Watch out
- **New save flags: con_<new body id>, bx_<id>_<n>_prep, bx_<id>_<n>_died, bx_last (a number), wc_noted, wc_world_move, wc_world_move_hard, wc_world_small, rl_gen_<realm>, rl_hard_<realm>. Moveset ids can now start with body: or wc:. No old value changed.**
- A player who merged with the world-child before this update does not get the move, because it is given in the merge chapter.
- At least 25 chapters pass between two constitution arcs (XianBodies.B.GAP). Comprehension uses the measured share of chapters per element (B.SHARE); measure again if the story grows a lot.
- XianStoryX in Studio has about 16 lines for the new ink story screen (X.inkHook, S._ink) that are not in this repo. They are not from this entry. Whoever made them: please push them.
- The new arcs have no paintings of their own yet; they use the place art.

## 2026-12-21  v28 part 43: high-realm choices for realms 17 to 30 (place v799)

### Polish
- Every saga climax chapter (6,225 of them) gets one choice for a realm from 17 to 30, picked by chapter, with 14 new scenes. Examples: wait the enemy out because time has no hold on you, tear a page out of their Ledger, pick the version of today where nobody died (XianRealms.DEEP, XianRealms.deepChoice, called from XianDeep).
- A choice stays hidden until you are within 3 realms of it, then shows locked until you reach it. It is filled in with the saga's own enemy, treasure, sect and ally.

### Checked
- Play on a test key, sampling 400 climax chapters: each has exactly one, spread evenly over realms 17 to 30. Each leads to a real next chapter. The gate locks realm 20 for a realm-19 player. No errors.

### Watch out
- **New save flags: rl_deep_17 to rl_deep_30, rl_page_torn, rl_before_asked.**

## 2026-12-21  v28 part 42: the Ladder of Heaven (place v798)

New lore for all 31 realms, inspired by star-refining and sin systems in other cultivation stories but written fresh. New module **XianRealms**.

### Polish
- Every realm now says how you reach it in the story, what it means, your lifespan and how the world treats you (XianRealms.LADDER).
- Stars: the 10 minor stages of the star realms are the 7 Northern Dipper stars, their 2 attendants and the Pole Star. Foundation collapses them into one star, Meridian Opened maps the 28 Mansions, Qi Sea is a rite to the Four Symbols, Golden Core burns the map into one sun. Later realms make you a star.
- Elements past the five: Turned Elements (lightning, ice, wind, magma), Moon and Sun, Light and Shade, Fold (space), Weight, Tide (time), Thread (fate), Will, Origin, Nothing. Each unlocks at a realm.
- The Ledger of Heaven: Luck and Sin, read aloud as tribulation. Uses karma.
- 23 realm-gated choices added to main-road chapters (Stonegate to the Horizon, realms 1 to 16). They use the existing req.realm gate (XianRealms.install, called from XianExpand.install).
- Every major breakthrough adds a realm entry to the log (XianGame doBreakthrough calls XianRealms.onBreak).
- "The Ladder of Heaven" button beside "Where am I?" on the story page (XianStoryX).

### Checked
- Play on a test key: all 23 choices install once each, and the gate locks a realm-4 choice for a realm-1 player. No console errors.
- The module in Studio matches the repo copy byte for byte.

### Watch out
- **New save flags: rl_<step id> for each realm choice taken, rl_seen_<realm> per realm reached, rl_ledger_seen, rl_sin_bearer, rl_luck_thief, rl_summon_thread.**
- The Ladder button was not seen on screen: the cinematic story view does not show the "Where am I?" row it sits in.
- Realm 17+ has lore on breakthrough and in the ladder, but no gated choices yet.

## 2026-12-21  v28 part 41: the three loose ends, and 875 new paintings (place v794)

### Bugs
- A finished loop no longer redraws the choice column while the player is reaching for a choice. The redraw waits until the pointer stops moving over the choices or leaves them (8 s cap), so a click mid-redraw can't miss any more (XianStoryX `renderSoon`).
- Xian is "it" all the way through the rebirth arc. Acts 26-30 had slipped into "they" (XianStory116, 120, 129, 130). The ending's "smaller than they have ever been" in XianStory133 stays on purpose: that is where Xian becomes a person.

### Polish
- **The gray place is its own kind of place.** Act 30 (threshold, the memory of the summoning, the echo sanctum, the seam of reality) now gets gray-place loops ("Sit in the gray and listen", "Say your own name", ...), its own scenery lines with no sky, and its own colours, instead of forest herbs and herds (XianStoryX `L.between`, XianDepth `P.between`, XianCinema PAL/FX).
- Place words match longest first, so "archivists_threshold" is an archive, not the gray place (XianStoryX PLACE sort).
- **872 more chapter paintings** (Book Two quests, the bx/dx/ex/gx/hx/nx/og/sq/yx chains), so XianArtCh now holds 1,771. Realms 18 and 21 are repainted, because the first ones were moderated (XianRealmArt). Hard mode has its first own painting, `hard_rain` (XianArt).
- Two images were held back after the contact-sheet review: `sq_pupil_o1` (a sword over a body on the ground, which could read as an execution) and `hard_price_1` (coins on a board, which could read as gambling).

### Checked
- In Play on PMTEST62: the redraw happens at once with the pointer resting on the choices, and waits with it moving (loop done 6.8 s, redraw 9.9 s); a30_entry shows the gray loops and scenery; 0 errors.
- In Play on PMTEST63: yx_mirror_lake puts its new painting id on the story picture; 0 errors. The real key was restored (lines 280 and 410 only).

### Watch out
- **The pictures were NOT seen loading.** During this test Studio failed to fetch any image, old or new (AssetFetchStatus.Failure on all), so the check stops at "the right id is on the picture". Look at a few new chapters in the next playtest.
- **Some steps get different generic loops now** (the gray-place remap and the longest-first sort). Saved progress on an old generic loop title for those steps won't carry over. No new save fields.

## 2026-12-21  v28 part 40: playtest deep into the story, acts 16 to 30 (place v782)

Bugs
- A chapter's own written choices were folded under "Other paths" while road filler ("Gamble everything first", "Gather herbs before you go") took the top slots. Written choices now always show first, up to six, and filler fills what is left (XianStoryX)
- Filler side actions copied the MAJOR mark and road locks of the choice they stood beside, so "Let the stray dog follow you" showed as a MAJOR CHOICE that closes 7 roads at The Approach To The Throne. Filler is no longer added next to major or road-locking choices (XianSide)
- A personal arc could cut into the middle of a conversation (Act 30: you ask Xian "Could I have ever said no?" and wake up in a rebirth arc instead of hearing the answer). Arcs now wait until the conversation with that person ends (XianStoryX)

Polish
- A rebirth "wake" chapter no longer opens with a walk through the scenery ("a woodcutter nods at you"), which did not fit waking in a new body (XianDepth)
- The scenery lines at the top of a chapter never repeat the line from the chapter before (the woodcutter line came up twice in a row) (XianDepth)

Checked (test save, real save untouched)
- Act 16 Xian's confession, Act 20 Archivist, Act 25 Shan and the Vigil hub, the Throne approach, Act 30 What Xian Carried with the Second First Day arc: choices, arcs and the way back all work. Console: no errors.

Watch out
- **Save data: new small flag `G.flags.depthLast` (the last chapter's scenery lines, one step back only, so it never grows).**

---

## 2026-12-20  v28 part 39: playtest of part 38 + new-player run (place v778)

Checked (test save, real save untouched)
- Second Thoughts with the pass: takes back the choice (chapter, choices and karma restored), then shows "used today. Back tomorrow."
- Strain line sits above the Cinematic / Seek battle / Where am I? buttons.
- Stage X tribulation: prompt with chance and failure cost, success into Awakened Body (vitality and attack up), then the inner-demon scene with three answers.
- Fresh save: prologue, White Room, quick tour (5 steps), Xian's questions with skip, first world chapter. No console errors. Hold C cultivates from the Story tab.

Polish
- Exit, Stage Left: the lone choice "..." now reads "Let go." so it reads as a button (XianExpand).

---

## 2026-12-20  v28 part 38: second playtest fixes (place v774)

Bugs
- The Edge of the White: "Choose anyway" opened Xian's questions instead of making the choice. The questions no longer count as an undone instant, and after "Go on" the door choice carries on into the world (XianStoryX, `XianMind.quiz(S, onDone)`).
- Second Thoughts no longer offers to take back the path choice, a blank "..." choice, or anything in the prologue (real world / Void). Its line wraps instead of being cut off (XianStoryX, `G._undo.noUndo`).
- Two chapters were titled "What Is Your Karmic Stance?"; the real-world one is now "A Voice in the Room" (XianExpand).
- Bloodline: Xian now says your lineage is asleep (a new save has none), and "What does my bloodline mean?" gets an answer about it (XianExpand).
- Sidebar Qi showed "21.0 / 56"; now whole numbers (XianNav).
- Event log no longer shows a "#N (latest)" counter that jumped by several per chapter (XianGame).
- Locked choices now use the same double-quote speech style as open ones (XianStoryX).
- Self "About N presses per stage" now uses the real gain (XianTabs).
- Out-of-date tips: Journey no longer promises a middle LOOPS column; the Quests tip says the red dot is on that tab (XianPanels).

Polish
- Choice cards no longer say "Neutral"; a path choice shows "Sets your path: PATH OF THE ..." (XianGame mkChoice, XianStoryX).
- Cinematic mode, Seek battle, Where am I and the Strain line moved below the story's own actions, so "Open your eyes" is on screen (XianStoryX, XianMind).
- "Do nothing: Let it pass" is not offered in the Void or the real world (XianStoryX).
- Many new tabs at once make one toast ("NEW TABS  A, B, C and N more") instead of a stack (XianNav).
- Xian's questions have "Skip: let Xian guess the rest"; the result says "Choices that feel X calm you / Y strain you" (XianMind).
- A question Xian already answered ("what if I walk every path?") is not offered again (XianFate reveal chapters).
- Story map names a saga's beginning only once you reach it (no endgame labels on day one) (XianFlow).
- The "Player sects: under construction" card is hidden while sects are closed (XianTabs).
- **Karma bands:** Neutral is now -4..+4 (was exactly 0); Lawful +5..+9, Wayward -9..-5 (XianCore.ALIGN). Alignment gates shift slightly.

Check: fresh save on test key PMTEST58 from the title screen through the prologue, the path confirm, the quiz (Skip, Go on), Enter the World, Story map, Quests and Self. 0 game errors. Real save key restored (real=1, pmt=0).
Not tested: Second Thoughts with the pass, the Strain line's new place, a stage breakthrough.

---

## 2026-12-20  v28 part 37: playtest fixes and polish (place v769)

Bugs
- NEXT box said "Cultivate to Stage III" at Stage I; now names the real next stage (XianPanels).
- Second Thoughts bar: removed the missing-glyph icon and the doubled quotes around the choice title (XianStoryX).
- Story map hint no longer cut off at "Red diamonds are" (XianFlow).
- GO TO ARC (test) only shows for admins and in Studio (XianFlow; XianGame3 sets ctx.isAdmin on AdminShow).
- Seek battle / Where am I? hidden in the real-world and Void prologue (XianStoryX).
- Hold C at a full bar: retested, breaks through while held (no change needed).
- 102 orphan act 6-7 chapters in three five-act sagas (Red Ledger, Pig That Would Be a Dragon, Forty-Nine Days Underground) crashed when rendered; unreachable by play, now render safely (XianDeep).
- Skip detours could show raw {place}/{who} when the skip memory was missing (e.g. after Second Thoughts); now fall back (XianScene).
- Braid roads no longer read "Tomorrow, After: X" (XianBraid).

Polish
- Tips sit bottom right instead of over the choices (XianPanels).
- Tour: Skip for everyone, and only tabs that are open now; later tabs get their own tip when they open (XianPanels).
- No middle column when a chapter has no loop actions (XianLayout).
- Speech shown in one style: 'Like this.' is drawn as "Like this." in chapter text, choice titles and You chose notes; apostrophes untouched (XianStoryX X.speech).
- Picking a path asks for confirmation once (XianStoryX).
- Cultivate painting veil lightened from 0.18 to 0.5 so the scene reads at Stage I (XianRealmArt).
- NEXT goal title shrinks to fit instead of wrapping out of sight (XianPanels).

Tested on PMTEST56 (reverted, real=1 pmt=0): prologue to path, cultivate and hold C, story map; lint of all 42,600 chapters (0 render errors, 0 placeholders, 0 broken links); 12,650 chapters rendered through the Journey screen with 0 errors.

## v28 part 36b (2026-12-20, place v761)
- Wired 899 imported chapter paintings: new module ReplicatedStorage.XianArtCh (step id -> asset id), merged into Cin.ART.steps by XianCinema (existing art wins). 956 chapters now have a painting.
- 20 of the 919 in the import folder never uploaded (the cxf/cxt seized and stolen variants, og_bt_hunt and its variants, crossroads_heir_revelation); re-import those.
- 15 risky images are still on the account but not wired; the owner should delete them in Creator Hub.

## v28 part 36 (2026-12-19, place v760)
- Roblox warned about smoking and gambling images. Pulled 16 paintings in all: 5 earlier (hanging carcasses, hanged bodies, 3 gambling dens) and 11 now (ferry dice and smoking, 5 smoky tea-house scenes, 4 gambling-den chapters, the Rolls tab fortune wheel).
- Unwired the 2 that were already uploaded: step `hz_demon_weaver_wake` and screen `tab_rolls` (the Rolls tab falls back to the bloodline art).
- gen_v28e.py: a ROBLOX-SAFE rule on every prompt, SAFER scenes for the first 5, and a SCRUB list that takes smoking, dice and gambling out of the scene text itself. Removed chapters are remade on the next art pass.

## v28 part 35 (2026-12-19, place v758)
- All 88 people-saga Book Two beats (XianDeepB3) rewritten with character: a habit in the first line, a want, a gesture, humour, a hidden wrong in Act X, a quiet resolution in Act XII.
- 162 short beat lines (under 40 characters) expanded with sensory detail and voice.
- Voice rules drawn from research on character writing in story-led games (companions who notice, banter, small kept promises): see Obsidian Peak Martial/Story.
- Studio caps a script at 200,000 characters: Book Two beats split into XianDeepB3 (part 1) and the new XianDeepB3b (part 2), merged by XianDeep at load.
- Checks: b3chk B2 98 / B3 98 / bad 0; t30 sagas 259, 40,032 chapters, dangling 0, unfilled 0, stuck 0; tc unchanged. Playtest on test key PMTEST54: 10 dp_ chapters from 8 sagas (both modules) showed the new beats with no unfilled slots; real key restored.

## v28 part 34 (place v753, 2026-12-19)
- Every Book Two beat is now hand-written: new `XianDeepB3` module gives all 98 stub sagas their own beat titles and lines for Acts VIII-XII (5 acts x 5 beats = 2,450 pieces), replacing the shared XianDeepT2 shape text. Branch labels and the place/style lines still come from the shapes.
- `XianDeep`: `beat()` lookup feeds chapter titles (mk) and beat text (words); `M.made.beats` counts sagas with written beats (98).
- Checks: headless 40,032 chapters, 0 dangling, 0 unfilled slots, 259 sagas walked with 0 stuck; chapter-test counts unchanged from before. Studio playtest on a test save: 14 of 14 sampled beat chapters (every act, beat and branch letter across 14 sagas) showed the hand-written text, 0 game errors.

## v28 part 33 (place v750, 2026-12-19): every second book written by hand, and the sagas on the Story map
- **What:** the 98 second books (Act VIII-XII of every stub saga) now open, name and close each act in hand-written text of their own (new module XianDeepB2, keyed by saga title): its own Book Two opening, five act names, five openings and five closes per saga, 1,078 pieces of text, none shared. The 15 beat chapters inside each act still come from the act shapes, with the saga's names filled in.
- **What:** the Story map now shows the sagas. Before, it only listed the 152 authored arcs, so none of the 259 sagas (35,000 chapters) appeared as a branch and every one folded into a single dot: that is why the map showed short 3-4 dot lanes. Each saga now hangs on the chapter whose choice opens it (XianDeep.flowArcs, XianFlow.arcs). Map count went from 1,136 to 42,602 chapters. The fold count is one pass and never builds a saga chapter's choices (view 0.08 s headless).
- **What:** name fix part 2: shortName now cuts at the EARLIEST " the "/" of "/" and ", so "Qiao of the Hundred Pockets" gives "Qiao's Trouble" (was "Qiao of's Trouble"); same for Inspector Gong, Zhen, Sister Qiong, Ruo Xi, Abbess Shen. Those six sagas get new ids (k = hash(title.."|stub")). Crossing text drops arc subtitles ("The Drawing of a House", not "...: the reckoning").
- **Where:** new `ReplicatedStorage.XianDeepB2`; `ReplicatedStorage.XianDeep` (hand(), shortName, flowArcs, written count, xarc); `ReplicatedStorage.XianFlow` (F.arcs, one-pass fold, a.at anchor).
- **Check:** headless: 40,032 chapters, 0 orphans, 98 of 98 second books written, 259 of 259 sagas on the map, all hung on their opening chapter. Playtest on PMTEST52: Guo's "Act VIII: Lanterns That Light Themselves" shows the hand-written opening in the story screen; Story map "Every road" shows Guo's saga as a full branching tree, 42,602 chapters; 0 game errors. NOT tested: every one of the 98 second books by hand in the real screen, mobile layout of the bigger map.
- **Watch out:** save data unchanged. A player who was inside one of the six renamed sagas (old id) keeps their chapter but it no longer links to the new id.

## v28 part 32 (place v746, 2026-12-19): the stubs keep going, 45 new people, the web crosses
- 45 new people of the road (XianPeopleB), 73 in all: a lantern mender, an executioner who smiles, a duck girl, a matchmaker, a smuggler queen, a painted ghost bride, a tomb robber and more. Each has the full road (meet, again, foe, trade, in-arc help or betrayal, sworn kin or the bridge) and a 7-act saga of their own.
- Every stub saga (98 now: the people of the road, arrival towns, romances, short return scenes) gets a SECOND BOOK: 5 more acts (Act VIII-XII) from 15 new act shapes (XianDeepT2): what was left behind, two stories cross, the ally's secret, the price, the end. A new foe inherits the old one's work; the first book's finale now leads into it, and the second book's opening remembers what you did with the first item and the first foe.
- The web: every second book crosses into one or two other sagas from the same kind of country. In the crossing act (and at the very end) you can go with that story's ally into their story ("Go with X into their story").
- Short-name fix: people named "X of the Y" got saga titles like "Qiao of's Trouble"; now "Qiao's Trouble".
- 40,032 chapters headless (was 25,844; +14,188), 259 sagas. In the real Studio engine: 40,623 chapters, 166,809 choices, 0 broken links, 0 errors (10 {slot} texts are filled at play time).
- Playtested on PMTEST51: rendered every new chapter through the game's own story screen (360 people chapters, 20,188 stub-saga chapters, Books One and Two), console watched throughout.


## v28 part 31 (place v743, 2026-12-19): movesets, Heaven that acts, stubs become stories
- Fights are Pokemon-style. Every element you own teaches 4 moves named after it (Molten Vein Palm, Unnamed Avalanche...), and your weapon teaches 4 (its finisher carries the weapon's name). Damage is a % of ATK, scaled by rarity (Common x1.0 to Divine x1.8).
- You carry 5 moves (G.flags.moveset). Basics can fill slots: Strike, Punch (new), Kick (new), Guard, Circulate, Twin Strike, Qi Burst. Pick them in the Arsenal tab (MOVESET card) or before the first blow of a fight; the battle shows only your five, each with its % of ATK.
- Elements with no telling word in the name pick a move family from their first trait.
- Heaven no longer keeps a ledger. It judges you (Watched, Sinner, Opposer, Blessed; a note shows when the verdict changes) and acts: names you a Sinner, sends Heaven's Favoured (Lu Tianming, a lucky young master) to kill you, offers lightning that helps you break through but binds you, and strikes Opposers out of a clear sky. New nodes hv_sinner, hv_chosen, hv_gift, hv_strike. Ledger wording removed from XianSoul, XianDeep and XianDeepT.
- 53 new sagas (7 acts each) where stories still stopped: one per person of the road (28, "Ask X what is really wrong"), one per arrival town (16, "Look for the story under this place"), one per romance ("Ask X what they're afraid of") and the short return scenes. Added as new choices (once each); nothing removed. 214 sagas, 25,844 chapters, 0 dangling.
- Map fix: art/dump_chapters.luau installed XianFate twice, which undid the saga links on trials and cameos, so the story map showed them as dead ends. They already led into sagas in game.
- Playtested on PMTEST50: moveset picker in battle (equip/unequip, save, battle rebuilds), won a fight with element + weapon + basic moves, people/arrival/romance hooks, saga entry, all new Heaven nodes, no console errors.


## Peak Martial v28 part 30b (saga playtest)
- Playtested a saga on a test save (PMTEST49): entry, Act I roads, a hidden-strength fight (won, Close reachable, story moved on), the finale's five major choices, a wound and the later act remembering the enemy's wound and the ally.
- Fix: XianMix was still padding saga chapters at runtime (extra generic choices, and it pushed out the stage-2 fight). It now skips saga chapters.
- Fix: saga chapter headers showed the road name; they now show the chapter title (the road is kept as `road`).


## Peak Martial v28 part 30 (place v738)
- Playtest fixes: unnamed fight enemies are named from the choice, not the arc title; the fight window's Close button is reachable after a defeat.
- XianDeep + XianDeepT: every short arc's ways back to the road now open into a saga (161 sagas). Five acts (seven for arcs of 5 chapters or fewer), each an opening, three roads (bold, sly, kind) of five chapters, and what it cost; a finale of five choices (take, destroy or give the treasure, kill or spare the enemy). 25 story shapes from the genre research (auction, secret realm, ancestral trial, beast tide, tomb, sect war, plague, betrayal, hidden master, second-life memory, sealed god, court, heart demon, the world turning on you, siege, prison, forbidden technique, duel, tribulation, reckoning...). Each saga casts its own enemy, ally, treasure, faction and witness.
- Part-29 systems carry in: hidden-strength fights, personality-only choices, eat (dark minds only), wounds (trauma), Heaven's ledger for cruelty, a nemesis faction after a kill, later acts remembering what you did. Leave at any act.
- XianBraid no longer braids saga chapters. XianDeep installs last in XianStoryX.install.
- Total: 20,294 chapters (was ~5,300), 0 dangling, every random walk ends. Every saga chapter is queued for its own painting (20,239 art jobs, none shared).

## Peak Martial v28 part 29 (place v732): a living world
- **Hidden strength** (XianFate): fights no longer show realms. You get context clues ("the air is heavy", "their hands are shaking"). Mysterious people (old men, beggars, monks, blind, children) roll hidden strength: often a master, sometimes nobody. The real realm shows after the fight. Losing leaves a "defeat" wound.
- **Skips become storylines** (XianScene): walking past an instant that matters to another story leads into that story (Sparrow, the world-child, Wen, the tea-stall master, the Coffin, Huo, Lian, Mo, Kang, the fallen star, Qingyu), with a lead-in line. The old detours stay as a fallback.
- **XianSoul**:
  - Personality-only choices (169 injected): dark, cunning, bright, free, proud and scholar minds each get their own options. "Eat them" (135) appears only for dark minds, insane ones, or a broken mind.
  - Trauma: 7 wounds that lock choices until you face, bury or harden them.
  - Nemeses: killing a loved character sends their avenger after you (Huo for Yue Lian, and others). They ambush you on the road, join enemies inside arcs, and end it in a final showdown.
  - Romance (6 partners × 3 beats), plus harem / choose one / let go / lie, with an exposed lie becoming a nemesis.
  - The Heavens: a sin ledger with Heaven's notice, the Hound, a tribulation and an Envoy; a blessing that becomes a leash.
- **XianWander**: 25 exploration places with side NPCs and side plots linking into storylines, between arcs and inside them.
- **XianPeople**: 28 recurring NPCs (merchants, healers, rivals, thieves, a bounty hunter, an inspector, an assassin, mentors in disguise). Each relationship turns friend, neutral or enemy. They come back on the road and as cameos inside arcs (helping you or siding with your enemy), then reach a final reckoning: sworn kin or a last fight. Some have avengers.
- **XianArcs8**: the Child Who Was a World (merge, bloom, daughter, ruin, devour), the Old Man with the Tea Stall (secret master or nobody), the Coffin Under the Mountain, the Star That Fell, and new cast Lian Shuang, Bai Qingyu and Mo Han.
- **XianArcs9**: a long origin saga for every path.
- **Art**: the job order now goes pre-install chapters first, then arcs in play order.
- **Fix (place v733)**: the new scenes are marked bespoke, so the generic detour and ten-choice padders no longer bury them under unrelated choices ("Let the stray dog follow you" in a merchant scene).
- **Story web**: added sections for the living world and the people of the road, plus legend colours, and refreshed the balance and "still thin" sections. map/build.py turns storymap.json into the page data.


## v28 part 28: the cast (2026-12-19)
- New module XianArcs7 adds 8 people who live in more than one story. Each has their own thread, and who they are to you depends on your path and on what you did to the others:
  - **Princess Yue Lian** (16 chapters):
    - rootless: you rescue her from assassins in a ditch
    - human: she takes you from the Azure Bell as a tithe servant
    - demon: she comes to burn your cult
    - hybrid: she inspects your cage
    - beast: only soldiers searching the forest, which you can ignore and never meet her
    - She can become a friend, an enemy, a hostage, a queen, a girl who gives up her crown, or a corpse. You can also murder her and take the Red Throne yourself.
  - **Captain Huo Ren:** a stranger searching for her, a grateful oath-sworn friend who trains you, her hunter, or a man sworn to kill you if you killed her.
  - **Lady Mei**, the Demon Market fox: you owe her a year, or she offers to sponsor your cult. She wants Sparrow.
  - **Sparrow**, the bell-tower thief: if you sold her to Mei, you find her caged instead.
  - **Tie Shou**, Ironveil's counting man: the collapsed shaft, Master Fu who owns the mountain, and a miners' strike.
  - **Hunter Kang:** hunts you (beast), holds your cage keys (hybrid), or teaches you tracking (others).
  - **Mother Gu**, Kang's sister: heals you, or refuses if you killed her brother. She plants Sparrow's mother's name.
  - **Wen Sheng:** a scholar stealing the Regent's poison ledger, which opens a better choice in the Red Court.
- **Killing is permanent.** Any of them can be killed (always a fight; strengths range from 2 below you to 3 above). A death sets flags.voiceKilled, so every road that needs that person closes. Their thread becomes a memory, and the people tied to them react.
- **The threads are part of the web.** XianWeb now joins the threads to the rest of the story: 516 choices across the map lead into them. They can also interrupt the road like other arcs.
- art/dump_chapters.luau now also writes art/storymap.json, which feeds the story map.
- Synced to Studio (written in Studio, exported, hash checked), saved. Untested in play.

## v28 part 27: arrivals and returning faces (2026-12-19)
- New module XianArrivals. **The first time you reach each of 16 great places, you get a hand-written arrival chapter** before the story goes on: Stonegate, the Sealed Throne, the Shattered Waystone, the Dark Ravine, the northern caves, the great formation, the Cold Peak, the eastern valley, the abandoned village, the sect war, Ironveil, the mountain temple, the First Archive, the Demon Market, the cursed village and the Ninefold Ferry. Each has 3 choices with their own flags (arr_*) and rewards. You skip the arrival if you start in that place.
- **People from part 26's side roads come back** about 8 chapters after you met them:
  - the boy, grown into a cultivator, who asks whether walking past was worth it
  - the stranger in the borrowed coat, now doing well from what you skipped (killing them is a fight)
  - the rival with good boots, who warns you that their sect has your name on a list
- Synced to Studio (hash checked), saved. Untested in play.

## v28 part 26: the story between the story (2026-12-19)
- New module XianScene. **Instant actions now continue the scene.** Every instant action plays out with the people who are actually there: your worshippers in the catacombs, the traders in a market, the miners in Ironveil. It also gives you a thought or plan (buying the truth makes you plan to get more from one of your worshippers). That plan opens a follow-up action in the same chapter, and what you take from it is mentioned when you leave.
- **Skipping things has consequences.** If you leave a chapter with instant actions undone, sometimes (about 1 road in 4, at most once per kind) what you walked past follows you into a 2-chapter detour before you go back to your road. There are four kinds:
  - the person you didn't help
  - a stranger who learned what you didn't
  - a rival who took what you left
  - a thing you didn't finish, which hunts you
- **Every kill is a fight.** Eating, devouring or feeding on someone, and breaking necks or throats, now start a fight. Food such as soup, rice or a god's offering does not. Instant actions that kill also go through the fight. If you lose, nothing happens.
- **Enemy strength comes from who they are.** Sovereigns, immortals, hierophants and patriarchs are 4 stages above you. Elders, masters and captains are 2 above. Clerks, servants and farmers are 2 below.
- **Journeys are explained.** When the story moves you to a different place, a short passage says why you left (from what you chose), how the road went, and what you're carrying. Chapters that already describe the arrival don't get one.
- Names for all 114 locations.
- Grammar: a scan of 62,784 story strings fixed doubled quotes in the "Same road as" hints. No other real errors were found.
- Synced to Studio (hash checked), saved. Untested in play.

## 2026-12-19 Peak Martial v28 part 25: tutorial vs cinematic mode, the voice's kills are real
- Opening the tutorial while cinematic mode is on no longer traps the player: the tutorial closes the cinema screen and pauses cinematic mode until the tour ends (XianPanels cinePause).
- THE OTHER VOICE's choice is now a real fight (story people one realm above you). Win and they die: a remembered NPC is marked dead; a story person (Dao Wei, Bao, Lin Yao, Riv, Shan, Bai Feng, Xian) goes into flags.voiceKilled, every road whose chapter needs them is closed ("X is dead. You killed them, and this road died with them."), and the chapter leaves by a road that does not need them. Lose and nothing happens. No NPC is truly essential: the fallback road keeps the story moving.
- Synced to Studio (hash checked).


## 2026-12-18 Peak Martial v28 part 24: the other voice
- XianMind.otherVoice: a broken mind (unhinged state; Deranged at 40% Strain; Paranoid, Feral, Vengeful at 60%; Hollow at 70%; anyone at 85%) hears a second voice. In about one chapter in four (not the White Room, real world, hubs, crossroads or endings) it adds its own choice, titled THE OTHER VOICE: "...", always pinned on show, usually telling you to kill someone: a named story person or remembered NPC in the chapter (Dao Wei, Bao, Lin Yao, Riv, Shan, Bai Feng...), a role in the scene (the innkeeper, the elder... never a child), or whoever speaks next.
- Obeying it: karma -8, madness +6, light -3, voiceObeyed counter; story people survive (wounded, fleeing, and they remember), a remembered NPC becomes a sworn enemy (att -9) and the world records why. The story then carries on down the chapter's normal road. Ignoring it costs nothing.
- Tested headless on 3,363 chapters: offered in 800 for an unhinged mind (134 naming someone). Synced to Studio (hash checked), saved as place v724; not playtested.


## 2026-12-18 Peak Martial v28 part 23: choices spoken in your personality's voice
- XianMind.voice: once Xian's questions have given you a personality (20 types), some choice titles are reworded to how that person would say or do it: a lead-in before spoken lines ("Giggling: ", "Weighing the price: ") or a manner after deeds (", humming", ", counting every stone"). About 28% of choices; 46% once your mind has tipped righteous or unhinged, which adds its own voice. Wording only: what the choice does is unchanged. Skips short, return and "Let it pass" choices.
- Synced to Studio (hash checked), saved as place v723; not playtested.


## 2026-12-18 Peak Martial v28 part 22: Xian's questions at the end of the White Room
- The questions card now appears in the last White Room chapter (the one whose roads lead to enter_world: xr_ready_2, xr_path_2 and the like), not when you first meet Xian. Text: "Before you go," Xian says, "humour me."
- Choosing to leave for the world without answering: Xian stops you once and opens the questions (flag xianAsked); the next press leaves as normal.
- The Journey reminder only appears after you have left the White Room (visited enter_world).
- Synced to Studio (hash checked), saved as place v722; not playtested.


## 2026-12-18 Peak Martial v28 part 21: admin panel rework, Xian questions fix
- Xian's twenty questions no longer show before the White Room: the Journey prompt only appears after a pm_pro_white* chapter was visited, never on real-world prologue chapters (XianMind.page).
- Admin panel fits any screen (scales to 92% x 84% up to 460x680, scrolls inside, two-column buttons with scaled text, close X).
- Separate story setters: ORIGINAL STORY (jump to chapter / restart, clears flags.hard) and HARD STORY (jump / restart, sets flags.hard).
- Target picker: ALL PLAYERS or any player; every give goes to the picked target (server fans "ALL" out to every client).
- GLOBAL section: announce, luck x2, Qi x2, luck+Qi x3, end server event, heal everyone. Moderation split out.
- Synced to Studio (hashes match), saved as place v721; not playtested yet.


## 2026-12-18 Peak Martial v28 part 20: endings remember your life
- XianDepth.afterword: every good ending (not bad endings, not hard mode) closes with an AFTERWARDS passage of up to four lines: what became of main-road people whose chapters you visited (Bao, Dao Wei, the ruins scholar, the frozen ascetic, the temple nun, the spring stag, Ironveil, the bandits, the silent village, the Stonegate girl, the Archivist, Shan/Riv/Bai Feng), then one friend, one of the dead, one enemy and one debt from G.world by name. Lines are worded to hold whatever you chose.
- Tested on PMTEST47 (hm_end_master, wv_end_free): passage shown with road lines and a remembered friend, 0 game errors; real key restored (real=1 pmt=0 stray=0).


## 2026-12-18 Peak Martial v28 part 19: main road rewritten, tribulation scenes
- 58 main-arc chapters at full length (XianBeats15-16): the opening wilds, temple, ruins, ravine, cursed village, sect war, falling city, demon market, merchant road, Ironveil, the Throne road and gate, the seventh and eighth holders, the formation, Stonegate, the eastern door, the Archive and the Northern Depths. Prologue chapters (loading_screen, sucked_in, enter_world, xian_path_reveal) left as they are.
- Fixed Riv's pronoun in the door trial (she, as in the main arc).
- XianMind: every major breakthrough is a TRIBULATION scene. Four tiers by realm (small bolts, nine bolts, heaven's weight, the Dao's silence), a line for your path, and an inner demon shaped by Righteous / Unhinged / good / evil / neutral. Three answers: face it (+Light, -Madness), laugh (+Madness) or let it pass.
- Tested on PMTEST46: chapters and scene shown, 0 errors; real key restored (real=1 pmt=0 stray=0).


## 2026-12-18 Peak Martial v28 part 18: cultivation-genre research applied to the cross roads
- Researched what readers praise and criticise in cultivation novels and manhwa (Reverend Insanity, Lord of the Mysteries, Shadow Slave, Return of the Blossoming Blade, ORV, web-serial craft, Daoist terms). Notes in Obsidian "Peak Martial/19 Story craft research".
- Applied to 35 chapters (cx_formation/throne/xian, cxf_*, cxt_*, cxw_*, cxx_*, xr_*): companions act on their own, a light beat inside heavy scenes, a hook at each chapter end. Fixed the heir's pronoun in cxw_kin1 (she).
- New module XianBeats14; XianUpdates line added. Tested on PMTEST45, 0 errors; real key restored (real=1 pmt=0 stray=0).
- Chapters under 450 chars: 147 -> 116 (left: the eastern/archive/stonegate main arc and some side roads).


## 2026-12-18 Peak Martial v28 part 17: path sagas and hidden trials rewritten
- 120 chapters at full length: Architect (ar_*), Beast (bt_*), Demon (dm_*), Human (hm_*), No Path (nn_*), Weaver (wv_*), Hybrid (hy_*), the Watcher (wt_*), and the four hidden trials (hb_archive/door/throne/xu, incl. their bad endings). Same events and choices.
- New modules XianBeats11-13. XianUpdates line added.
- Tested on PMTEST44: new text shown, 0 errors; real key restored (real=1 pmt=0 stray=0).
- Chapters under 450 chars: 265 -> 147 (left: cross chapters cx*/xr_*, the eastern/archive main arc, a few side roads).


## 2026-12-18 Peak Martial v28 part 16: hybrid sagas rewritten
- All 26 hybrid sagas (182 chapters, hz_*): the templated "While You Lay Still", "One Blood Rises" and first-harmony chapters now have their own scene per hybrid (figure, place, stakes); wake, reckoning and both endings expanded to full scenes. Same choices.
- New modules XianBeats7-10 (same override path as part 15). XianUpdates line added.
- Tested on PMTEST43: new text shown, 0 errors; real key restored (real=1 pmt=0 stray=0).
- Chapters under 450 chars: 443 -> 265 (left: hb_* body trials, path endings, a few cross chapters).


## 2026-12-18 Peak Martial v28 part 15: arc beats rewritten (place v709)
- All 461 short arc beats (companions, fates, cross-roads, consequence quests, mirror/third-road/gate trials) rewritten by hand as 3-5 paragraph scenes, same events and choices. Avg ~600 chars (was ~200).
- New modules XianBeats1-6 (chapter id -> text). XianStoryX.install applies any RS `XianBeatsN` module over STEPS (logText + `novel` flag); XianProse.wrap skips `novel` steps.
- XianUpdates line added. Tested on PMTEST42: rewritten text shown in game, pager pages long beats, 0 errors; real key restored.
- Not covered: menace_* (dynamic text), hard_* and gen_* (hard mode / generated).


## v28 part 14: the story told like a novel (2026-12-18, place v704)
- New module `XianProse`:
  - Full-length rewrites of the 36 braided-road scenes (`XianBraid` S1/S2), the 12 detours, and 8 "After" chapters (`XianExpand`, up from 6). Same events and same choices, told at 3 to 5 paragraphs instead of 2 sentences. These shared scenes carry about 2,300 of the 3,404 chapters.
  - `P.wrap`, called from `XianDepth.open`, for story beats still under 650 characters (about 550 arc beats). It adds a lead-in that depends on where the beat falls in its story (start, middle or end), sometimes a line on how your body feels at your realm (5 realm bands), a thought in your personality's voice (all 20 types), and sometimes how your karma sits on you (5 karma bands). A line never repeats within 8 chapters, and a chapter reads the same every time it is drawn in a session.
- Measured headlessly: median chapter length 208 to 752 characters before the render-time layers; total story text 0.85M to 2.2M characters.
- `XianUpdates`: a line about the novel-length telling in the v28 part 3 entry.
- Found: Studio has 18 story acts (`XianStory117` to `XianStory134`, about 750 KB) that are not in this repo, and the repo's `src/XianStory116.luau` is older than Studio's (it has a broken string). The place file has them; the repo backup does not.
- Check: PMTEST41 showed the new detour and braid texts and the wrapped arc beats; the existing pager splits long chapters ("Read on, page 2 of 5"); 0 errors.

## v28 part 13: loading screen, White Room questions, update log, chapter paintings started (2026-12-18, place v703)
- The old drawn title scenery no longer flashes between the painted intro and the BEGIN screen. `XianIntro` and `XianNav.start` build the drawn scenery only when there is no painting, and the intro preloads the title painting.
- Xian's twenty questions are now an instant action in the White Room ("Answer Xian's questions"; in hard mode, "Answer what asks you"). They no longer pop up on their own, and the card stays until the questions are answered (`XianStoryX.instants` and `act`, `XianMind.page`).
- In-game update log (`XianUpdates`): a new "v28 part 3: Who You Are" entry covering personality, drift, Righteous and Unhinged, habit echoes, the story web, battles and arsenal, cinematic mode, the new paintings, Where am I?, and Restore.
- Chapter paintings: `art/gen_v28e.py` writes 3,356 jobs (`jobs_v28e.json`), one per chapter that has no painting yet. That covers every story, plus 6 hard-mode chapters with a colder, crueller look. They run in play order: prologue, beginnings, main roads, then arcs. `gen_v28e.ps1` writes to `art/out/chapters/<chapter id>.png` and can be re-run (it skips files that exist).
- Check: PMTEST40 showed only KeyArt behind the title (no drawn frames); the White Room showed the instant card and no popup; clicking it opened "Xian asks"; 0 errors.

## v28 part 12: the last missing paintings (2026-12-18, place v700)
- 151 paintings from the retry run wired into `XianArt` (one `MORE` table merged into the lookup):
  - 61 weapons (`wp_`)
  - 23 clans (`cl_`)
  - 8 spirit woods (`wood_`, also used by the Forest tab)
  - 15 tab backdrops (`tab_`, used by XianDress)
  - 44 story scenes, which also go into `A.STEPS` so the story card and the cinema screen show them: 26 fused-path wakes, the architect and weaver wakes, the throne, council and crossroads chapters
- Check: PMTEST39 showed the Journey backdrop and the cx_xian scene; the crossroads card had its painting; weapon, clan, wood, tab and fused-wake keys all resolve; 0 errors.

## v28 part 11: a painting for every personal arc and trial (2026-12-18, place v699)
- 52 arc paintings wired into `XianArt.ARCS` (arc title -> image id); `XianCinema` copies them into `Cin.ART.arcs`. Every chapter of those 25 personal arcs and 27 body trials now shows its own painting on the story card and the cinema screen, instead of the generic place slideshow.
- Check: all 25 personal arcs matched headlessly (607 chapters); in PMTEST38 the Saint's Bone trial showed its painting; 0 errors.
- Still to import: the item, weapon, story-scene and tab paintings from the retry run (`art/out/items`, `steps`, `screens`).

## v28 part 10: your choices change who you are (2026-12-18, place v698)
- **Personality now moves with your choices** (XianMind):
  - Every choice is counted by its tones (kindness, cruelty, deceit, caution...). The Stats tab shows what you lean on: "You lean on kindness (14 choices). Keep it up and you may become the Gentle."
  - **YOU ARE CHANGING:** when one tone runs well ahead of the rest (12 choices, then 20, 28... for each later change), a scene offers to turn you into the personality that lives on it: kindness becomes the Gentle, cruelty the Vengeful, deceit the Schemer, recklessness the Feral, solitude the Hollow, greed the Glutton, and so on. Let it (Strain drops by 25) or hold on (+15 Strain).
  - **Light and Madness:** two meters under the personality. Kindness, humility and company fill Light; cruelty, recklessness, lies, high Strain and every breakdown (+25) fill Madness.
  - **RIGHTEOUS** at 100 Light: cruelty and lies are locked on ordinary choices (never on major ones) and strain you hard. **UNHINGED** at 100 Madness: caution and humility are locked, cruelty steadies you, and the voice keeps talking even at low Strain. Both come with 6 hand-written lines that open chapters now and then (a dog walks backwards out of the street; the guards straighten out of hope). Fall under 55 and the state leaves you.
- **Fix: playtests on a test key no longer write the real daily backup.** Today's backup had been written from a test save. The backup is now only kept when the real save store is in use.
- **Tested:**
  - **Personality:** the drift scene at 12 kind choices; Righteous and Unhinged both trigger, lock and show on the Journey line and the Stats card.
  - **Arsenal:** works with every weapon type (bad ids dropped; a weapon with no arts falls back to the element's four).
  - **Weapon-soul ultimates:** 160 fights, all won, ults fired.
  - **Crossings:** 400 three-deep chains came back in the right order with the depth cap holding.
  - **Restore:** done end to end on PMTEST37 (the test save was replaced by the backup, the player was sent out, and the leave-save did not overwrite it).
- **Where:** `XianMind`, `XianDepth`, `ServerScriptService.XianServer` (repo copy `PeakMartial/src/XianServer.luau` now matches Studio).

## v28 part 9: habits that follow you, foes with moves, smaller cinematic choices, the missing systems (2026-12-18, place v696)
- **Story:**
  - **The road remembers how you go.** Every approach choice (watch, ask, go alone, pay, bluff, rush, train, pray) is counted. At 3, 6 and 10 of one kind, a later chapter opens with what the habit has made of you, with a small reward or cost: a broker who raises his prices for the one who pays, two of your lies waiting at one table, a ghost who bows to the one who prays. 24 hand-written lines (XianDepth ECHO).
  - The approach choices now carry their tone to XianMind (Strain reads them).
  - The two off-world chapters that still had only two choices get a hand-written third: "Tell someone. Anyone." (the other room) and "Tear the ledger in half" (the White Room). The prologue's linear scenes stay linear on purpose.
  - **Seek Battle foes have a story and a move.** Eight foes, each with a line about who they are and a signature move it telegraphs: Toll of the Pass and Seal of the Dead take your Focus, Hunger Bite and Stolen Technique drink your strength, Family Treasure and the Drunken Old Song break through Guard.
- **Systems:**
  - **Qi breakdown in groups** (Stats): Born with, Trained, Lived, Where you belong, Boosts, each with its own total.
  - **How close you are:** locked choices now show your value next to what they need ("Major realm 5 (you: 3)", alignment, attack, mastery, work, harmony).
  - **Where am I?** on the Journey: the chapter, story, place, the way back (side road or crossing, and how deep), chapters seen.
  - **Restore an earlier save** (Settings): puts back the daily backup the server already keeps (first join of each UTC day), then sends you out to rejoin. Asking first only reads which day it is from.
  - Onboarding was already there (tips on every tab, the tutorial, the analytics funnel), so nothing new was added.
- **Cinematic mode:** choices are smaller (44 px, 15/12 pt text, 46% wide) and sit at the bottom, so the painting stays the scene.
- **Testing:** FateJump (Studio only) now also takes a table of test fields ({ flags, clan, majorRealm, go, seek }).
- **Where:** `XianDepth`, `XianWeb`, `XianMind`, `XianBattle`, `XianStoryX`, `XianTabs`, `XianNav`, `XianCinema`, `XianFate`, `ServerScriptService.XianServer` (XianRestoreBackup; edited in Studio only).
- **Check:** PMTEST36: the "doesn't miss much" habit line opened the Saint's Bone trial (+2 Insight); a Seek battle showed the young master's line, HARD and the Iron Heaven Secret Art; the restore query answered "2026-12-18" (no restore run); Where am I showed the side road back to The Road Continues; cinematic choices compact; Stats groups drawn; 0 errors. Headless: 200 fights, 127 signature moves, drain and rend both fire.
- **Not tested:** an actual restore (it would replace a save), the arsenal picker with a weapon soul.

## v28 part 8: the intro's own painting (2026-12-18, place v694)
- **What:** the cold open now shows its own painting (moonlit peaks, a gold road through the valley) instead of borrowing the title painting.
- **Where:** `ReplicatedStorage.XianArt` (ID.intro = 135471683200605).
- **Check:** PMTEST35: the intro shows the painting, title readable, 0 errors.

## v28 part 7: painted cold open (2026-12-18, place v693)
- **What:** the opening screen no longer shows the old flat vector mountains and moon. Until its own painting (art/out/screens/intro.png) is imported, it uses the title-screen painting, with the same dark band behind the words as the title screen, so it dissolves straight into it.
- **Where:** `StarterGui.XianIntro`.
- **Check:** PMTEST34: the cold open shows the painting, title readable, 0 errors.

## v28 part 6: prologue paintings wired (2026-12-18, place v692)
- **What:** the 14 prologue and wake-up paintings (the five wake-ups, meeting Xian, the pregame and the seven White Room scenes, hard road included) now show on the story card and the cinema screen.
- **Where:** `ReplicatedStorage.XianArt` (A.STEPS; XianCinema reads it as Cin.ART.steps).
- **Check:** PMTEST33: "Day One of Nothing" shows its painting, 0 errors.

## v28 part 5: fights, three ways on, arc art queued (2026-12-18, place v691)
- **What:**
  - **Fights (XianBattle):** 4 arts for each of the 6 element families and each of the 12 weapon types (72 arts: burns, stuns, chills, drains, heals, guard-piercers, multi-hits, guard and Focus arts). You carry 4 (your arsenal), picked on the battle screen before the first blow; by default two element and two weapon arts. Strike, Guard and Circulate are always there. No weapon soul? Your clan's Secret Art is your ultimate. The battle screen is painted (your weapon or element). HARD says so in the fight log.
  - **Seek Battle:** a line on the Journey (outside the prologue) starts a fight with someone on the road, once a minute; win stones and mastery.
  - **Three ways on (XianWeb.widen):** 183 chapters that offered only one or two choices now offer three: approaches to the same road (watch, ask, go alone, pay, bluff, rush, train, pray), each with its own small reward or cost, its own tone for XianMind, and a remembered flag `w_<chapter>_<approach>`. 6 thin chapters remain where no road could be copied.
  - **Art:** jobs_v28d.json queues 52 arc paintings (the path and anyone arcs, the six people, the 25 trials), to run after the Codex retry.
- **Where:** `ReplicatedStorage.XianBattle`, `XianWeb` (widen), `XianStoryX` (Seek Battle line, widen install); art/gen_v28d.py, gen_v28d.ps1.
- **Check:** PMTEST32: 287 approach choices added; Seek battle opened a painted fight with 4 arts, Needle Qi hit, the foe answered, 0 errors. Headless: 200 sim fights with the new arts. Not tested: the arsenal picker with a weapon soul, the clan ultimate in a live fight.
- **Watch out:** new flags `arsenal`, `seekAt`, `w_*` (all in flags, no SAVE_KEYS change).

## v28 part 4: phase C round 1, depth and item art (2026-12-18, place v690)
- **What:**
  - New `XianDepth`: every chapter in the world now opens with its place (what it looks like, smells and sounds like, who is there), picked per chapter from 9 place kinds. The weather follows your alignment (gold mornings when kind, red dusk when cruel, mist when neutral); HARD mode is colder and shorter. No weather indoors. The prologue, the real world and the void are left as written.
  - The six named people (Ash-Mother, Old Huo, Lan Qiu, Brother Nothing, Pebble, Zhou the Third) are described the first time you meet them, in their own arc or an Elsewhere cameo.
  - The 25 body trials, which all shared one opening, each get a line for what that body does to you.
  - Self tab: a new "How you look" section above "Who you are": your body by realm, the marks of your path, your clothes and how people react by alignment, and the HARD-mode chill.
  - Item art: the 193 imported item paintings (elements, demonic elements, bloodlines, clans) are wired into `XianArt` and show on Fortune rolls and the Fortune tab. Weapons and the 14 story pictures are not imported yet.
- **Where:** new `ReplicatedStorage.XianDepth`; `XianStoryX` (chapter body passes through XianDepth.open); `XianMind.card` ("How you look"); `XianArt` (ITEM ids).
- **Check:** PMTEST31: the Beast Blood Awakening trial opens with a cave scene and its body line; Old Huo's cameo opens with the town and his description; the Self tab shows the look; 0 errors. Not tested: HARD mode text, a high-realm look.
- **Watch out:** new flags `seen_<person>` (saved in flags, no SAVE_KEYS change).

## v28 part 3: phase C, the story web (2026-12-18, place v688)
- **What:**
  - New `XianWeb`: every story arc now crosses into at least 2 related arcs (264 crossings over 132 arcs; before, 157 arc groups touched fewer than 2 others, which is why the story map looked like a straight line).
  - A crossing is a choice on an arc's middle chapter ("Follow the rumour of ...", "Buy a guide to ...", 8 tones that XianMind personalities react to). Taking it plays the other arc; when that arc ends you come back to the chapter you left, then your own arc's end returns you to the road as before. Up to 3 deep.
  - Crossings only appear when you could really start that arc there (same path or "any", realm not higher, no missing story flag, not walked before). They always show on the choice list, never folded under "other paths".
  - STORY_BREAKDOWN.md section 9: every arc's premise, what its choices do, how people change things, and its crossings. New WORLD_BIBLE.md: the layered normal world, the cold HARD world, how the world and the player look, what cultivation does to the mind by alignment, how to write NPCs, story structure rules.
- **Where:** new `ReplicatedStorage.XianWeb`; `ReplicatedStorage.XianStoryX` (installs XianWeb last; `__return` pops the web stack first; a choice with `web` pushes it; web choices always on the list).
- **Check:** PMTEST30: crossings built (264, 0 arcs short, 0 errors); took "Follow the rumour of Trial: Beast Blood Awakening" from *Crows*, played it, "Walk out changed" returned to *Crows*. Not tested: a 3-deep chain, a rebirth with a crossing open.
- **Watch out:** new save field `flags.webStack` (a "|"-joined list of chapter ids; saved inside flags, no SAVE_KEYS change). Crossings are chosen in a fixed order (sorted arc ids), so they are the same every session; adding arcs reshuffles some of them.

## v28 part 2: phase B, who you are (2026-12-18, place v685)
- **New `XianMind`: a personality questionnaire.**
  - In the White Room, Xian asks 20 questions drawn from a pool of 60, framed as getting to know you. In HARD mode, the world asks instead.
  - The answers pick one of 20 personalities: Stoic, Zealot, Schemer, Deranged, Gentle, Coward, Glutton for Power, Loyal Hound, Wanderer, Vengeful, Joker, Martyr, Miser, Romantic, Scholar, Paranoid, Proud, Hollow, Feral, Saint-in-Waiting.
  - You also get a second, weaker type ("a little of the Scholar in you too").
  - Players who are already past the White Room see a "Xian has questions for you" line on the Journey.
- **Strain:**
  - Every choice is read for tones (cruelty, kindness, deceit, recklessness, caution, greed, company, pride, humility, curiosity, solitude).
  - Each personality is steadied by some tones (-6 Strain) and strained by others (+9). A choice with no matching tone lets you breathe (-1).
  - Choice cards say "Strains you" or "Steadies you".
  - At 50% Strain, a straining card also shows how you hear yourself, for example "(Your hands are shaking. You hide them.)".
  - At 75%, an intrusive thought line shows on the page, and choices that would strain you are locked: "you can't bring yourself to act with cruelty". Major choices, prepared choices and chapters with fewer than 3 roads are never locked.
  - At 100%, a Breakdown scene plays (Despair, Madness, Paranoia, The Thaw...). "Let it change me" turns you into another personality and resets Strain to 30. "Hold on" keeps you as you are at 80% Strain. Both leave a flag (`brk_<type>` / `held_<type>`) for later storylines.
- **Gift:** each personality has a tone it is good at. Choices with that tone cost a quarter fewer Spirit Stones.
- **Inner voice:** each major breakthrough plays a short monologue that depends on your alignment (doubt for the righteous, hunger for the demonic, emptiness in between) and adds your personality. It also eases Strain by 10.
- **Cultivator tab:** a new "Who you are" section shows your type, what steadies and strains you, your gift, your second type and a Strain meter.
- **Saving:** everything is saved in `G.flags` (`mindType`, `mindSecond`, `mindStrain`, `mindBreaks`), so it goes through the existing save whitelist.
- **Tested on PMTEST29:**
  - The White Room opened the quiz by itself. 20 answers gave "The Schemer" with a little of the Scholar.
  - The Journey showed the Strain line and the card markers. The Cultivator section drew correctly.
  - The lock text, the climb to 100% and the Breakdown scene worked when called with a test state.
  - 0 errors. The real key was restored.
- **Not tested in play:** a real Strain lock or Breakdown reached through choices, and the breakthrough monologue.


## v28 part 1: phase A, painted tabs and cinematic mode (2026-12-18, place v682)
- **Painted tabs (new `XianDress`):** one backdrop sits behind the tab content and follows the open tab.
  - It shows that tab's painting at about a quarter strength, with an ink fade so the text stays readable.
  - On top: a faint vertical brush title (修炼, 道树 and so on), drifting gold motes and a thin gold frame.
  - Each tab tries its own painting first (`tab_<name>`, being painted) and falls back to the closest painting the game already has. The story map keeps its own painting.
  - Panel layouts are not touched, so tabs that rebuild themselves keep working.
- **Forest:** every wood has its own painting key (`wood_whisper` for Whisper Grove through `wood_nameless`). The banner is taller (200 pixels). Until the art is imported, the old forest paintings stay.
- **Cinematic mode:** a toggle line on the Story page.
  - When it is on, each chapter plays once on the big screen, then "WHAT WILL YOU DO?" shows the open choices over the painting.
  - With many choices the list scrolls. A "Back to the page" button and a note about any open instant actions sit at the bottom.
  - Choosing works exactly as on the page, including the instant-action reminder. The timed crossroads still use their own timed screen.
- **Codex:** 23 more paintings (8 woods and 15 tab backdrops) are queued in `art/jobs_v28a.json` / `gen_v28a.ps1`, after the story run.
- **Tested on PMTEST28:**
  - The Path tree backdrop, brush title and motes show.
  - The cinematic toggle, the scene pages, the choice list (scrolling) and picking a choice all worked.
  - 0 errors. The real key was restored.
- **Not done in this part:**
  - The story map "web": the straight lines come from the story itself, so it is part of phase C.
  - Wider card grids on half-empty tabs.


## v28 part 0: instants prepare, smaller Second Thoughts, bigger Cultivate painting, roadmap (2026-12-18, place v682)
- **Second Thoughts** is now one slim line ("take back ... (once a day)"), not a full card. When it is used up, it shows a dim line instead (`XianStoryX` `X.slim`).
- **Cultivate tab:** the realm painting is 420 pixels tall, up from 240 (`XianRealmArt.mount`).
- **ROADMAP_v28.md:** every item of the owner's 2026-12-18 request, sorted into phases:
  - the look of the tabs;
  - personality and Strain;
  - story expansion and the world bible;
  - story art, with time estimates;
  - combat and the systems missed in v26;
  - suggestions for existing systems.
- The instant-versus-choice fix has three options and waits for the owner to pick one.
- **Instant actions vs choices: the owner chose option A, "instants prepare, choices decide"** (`XianStoryX`).
  - An instant action never ends the chapter and never closes a choice (`X.closing` returns nothing).
  - A kind instant prepares the kindest choice and a cruel one the cruellest (`X.preparing`). That choice opens even if you lack its needs, and its card says "Prepared by: ...".
  - Instants that used to move the story on (`leadsTo`) are now shown as choices, with the same needs and cost.
  - If an instant action is still open when you press a choice, a reminder asks first: "Choose anyway" or "Do them first". The timed crossroads skip the reminder.
- **Tested on PMTEST27:** the reminder showed, "Choose anyway" went through, 0 errors. The real save key was restored. A prepared choice has not been tested in play yet.


## 2026-12-18 · tyrengramm (with Claude) · Peak Martial v27 part 4: hard-mode White Room, a painting for every item (place saved, Team Create)
- **What:**
  - **Story:** on the HARD road the White Room is a new chapter, `pm_pro_white_hard`. Xian says plainly that he is not the game or the world; he only keeps its door. The world pulled the player in, the player was rude to it, and it is offended. He then lists every HARD penalty, read from one table (`XianFate.HARD`), so the story says exactly what the code does. Four new choices (flags `pro_hard_*`) lead to meet_xian. Xian's normal lines now agree: "It is not mine. I only keep its door."
  - **HARD penalties, checked:** Qi x0.8 (now named "The world's grudge (HARD)"), story needs +1 realm and +30% attack, foes +25% (forest quick hunts now included: they skipped it before), trial death chance x1.3, and the HARD-only arcs.
  - **Art:** Codex is painting 292 images (`PeakMartial/art/jobs_v27.json`, run `gen_v27.ps1`): one per element (54), demon element (54), bloodline (54), clan (54) and weapon (61); a new painted cold open; and 14 prologue scenes (the 12 from ART_LIST tier 2, plus the angry-screens scene and the hard White Room). Code is ready: `XianArt.rollKey` uses an item's own painting first (`el_/de_/bl_/cl_/wp_<id>`) and falls back to the 21 shared ones; `XianArt.STEPS` feeds `Cin.ART.steps`; `XianIntro` shows the painting `intro` over the drawn cold open and dissolves into the title. All three tables are empty until the images are imported to Creator Hub. Story art groups A, B and C (44 scenes: the Architect, Weaver and 26 hybrid beginnings, 12 shared-world landmarks, 4 crossroads; `art/jobs_v27b.json`, `gen_v27b.ps1`, plan in `art/ARC_ART_PLAN.md`) are queued to paint after the item run, into `out/steps`.
- **Where:** `XianFate`, `XianCore`, `XianForest`, `XianExpand`, `XianArt`, `XianCinema`, `StarterGui.XianIntro` (now in the repo as `new/XianIntro.luau`).
- **Check:** playtest on PMTEST26: the angry road into the new White Room, all five pages and the penalty list read, "Can I say sorry to it?" goes to meet_xian, the save carries `hard = true`, 0 errors. NOT seen: the paintings in game (no ids yet), the renamed Qi line on the breakdown.
- **Watch out:** new step `pm_pro_white_hard`; `pm_pro_white_door` now has a route. Saves that already passed the White Room on HARD do not see the new chapter.

## 2026-12-18 · tyrengramm (with Claude) · Peak Martial v27 part 3: Codex art on every other screen (place v676)
- **What:** Phase E of `PeakMartial/ROADMAP_v26.md` (items 1 and 2). 40 Codex paintings, imported by tyrengramm, wired in through a new module `XianArt`.
  - Loading: a painting shows while the save loads, then dissolves into the title.
  - Abode: pressing BUILD plays a full-screen moment through three paintings (frame, half built, finished) with the new house's name. Click to skip.
  - Forest: a painting per wood depth (edge, deep clearing, heart of the forest); Pets shows the clearing.
  - Rebirth tab: paintings above Reincarnate and Nirvana; Path tree and Inventory get their own.
  - Hybrid: a painting plus a short "How it works" explanation.
  - Story map: the painted silk map lies faintly under the roads.
  - Paths: each path card on the new-life screen shows its painting; taking a path in the prologue plays a full-screen moment with it.
  - Fortune: every roll reveals the painting of what you got (21 paintings: 12 elements matched by name, 7 weapon types, bloodline, clan), and your current one shows above its section.
- **Where:** new `ReplicatedStorage.XianArt`; `XianTabs` (Fortune, Rebirth, Path tree, Inventory), `XianHome` (Abode, Hybrid), `XianForest`, `XianFlow` (story map), `XianNav` (loading, path cards), `XianStoryX` (path moment).
- **Check:** playtest on PMTEST25: all 40 images load, banners built in Inventory/Rebirth/Path tree/Hybrid, Rebirth screen and the Abode build moment looked at, 0 errors. NOT seen in play: a real Fortune roll, Forest, story map, the new-life path cards, the prologue path moment.
- **Watch out:** a one-time "NEW" tip card can sit on top of the full-screen moments. Phase E item 3 (painted realm still showing progress) was done in v25; item 4 (cinematic scene art) stays on hold.

## 2026-12-18 · tyrengramm (with Claude) · Peak Martial v27 part 2b: no more fans, hand-written branches (place v675)
- **What:** Phase B2 of `PeakMartial/ROADMAP_v26.md`.
  - Branch checker `XianFate.check` (Studio only): counts chapters with one way on, "fans" (many choices, one destination) and forks whose roads all meet at the next chapter; the report goes on the player as attribute `FateCheck`.
  - New module `XianBraid`: every fan is split by choice kind. Good, neutral and dark choices each open a road of their own, two chapters long, that cross over before they meet again (24 + 12 new written scene templates). One-exit chapters went from 686 to 37 and fans from 682 to 33 (what is left is the prologue, Xian and key-person scenes, skipped on purpose).
  - Hand-written: "Xian Addresses Your Nature" no longer funnels its four questions into one chapter; each opens a two-chapter conversation with Xian, and the conversations lead into each other.
  - Hand-written branches (new module `XianArcsB`) for the 8 flattest arcs the checker found. Each adds one new choice at the arc's decision chapter that opens a 6-7 chapter branch with its own forks, real rewards (Qi, insight, karma, flags) and a bad ending that sends you back to try again:
    - Reliquary Terraces: "Climb to the ninth shelf" (a living relic; give her a view, or swallow her war).
    - Reliquary siege: "Open the gate and walk out to them" (the siege is families; can skip the Act 21 battle into Act 22).
    - Monastery of Nine Names: "Ask about the tenth name" (become the Tenth, refuse, or steal it).
    - Threshold Between: "Stay in the Gray" (a gray room, Xian explains itself, or shut Xian in).
    - First Archive: "Wake the Archive itself" (its diary; a shortcut north, or it burns).
    - Eastern Valley: "Dig under the door" (the children's schoolroom; take the ninth thread alone and die of it).
    - Sealed Throne: "Sit on the throne for one night only" (listen to the world, pull a river, or become the world).
    - Elder Xu: "Go to Elder Xu yourself, alone" (his wife's plum trees; grieve with him, stop him, or kill him and face his disciples).
  - Studio-only test door: fire `ReplicatedStorage.FateJump` with a step id to jump there (test saves only).
- **Where:** `ReplicatedStorage.XianFate` (check, report, installReveal, FateJump, calls XianArcsB and XianBraid), new `ReplicatedStorage.XianBraid`, new `ReplicatedStorage.XianArcsB`.
- **Check:** playtest on PMTEST22: checker numbers above, the new Xian conversations and a dark braid road ("Crows") played, 0 errors. PMTEST24: all 8 branches installed (4372 chapters), played the tenth-name branch to its bad ending and back to the Convocation, and the siege branch's good exit into Act 22; rewards applied; 0 errors. NOT checked: story map speed with the new chapters, every braid road, the other 6 hand-written branches in play.
- **Watch out:** new step ids `<id>_b[gmd][12]`, `xr_<key>_[12]` and `hb_<branch>_<node>`; new flags hb_<branch>, tenth_name, gray_room, archive_awake, door_school, throne_listened, xu_branch, xu_spared; a save sitting on an old fan still works (only where choices lead changed).

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v27 MAJOR UPDATE part 2: story fate systems (place v669)
- **What:** Phase B of `PeakMartial/ROADMAP_v26.md`, in a new module `XianFate`.
  - Prologue: "Try to refund it" opens a chain of 9 ways to get rid of the game (uninstall, wipe, sell the PC, hammer, dump, neighbour's kid, river, burn, motel). Each player gets 5-10 tries (random); using them all angers the game and sets **HARD** (realm need +1, enemy attack x1.3, battle foes x1.25, Qi x0.8 "Angered game").
  - Kill choices start a fight. The card shows "STARTS A FIGHT: name, realm stage N (stronger/weaker/your equal)". Losing or withdrawing does not take the road.
  - Cameos: a key NPC you turned away (and did not kill) can come back in a rare meeting as a friend.
  - Sects: every sect is tagged good/neutral/evil (two new sects: Penitent Flame, Hollow Crown). Drifting too far from it gets you expelled; very far gets you hunted (a "Hunted" arc: fight, run, pay or kneel). Expelled sects refuse you.
  - Constitutions: now come only from story trials, with a death chance by rarity that falls with your realm. New Dragon Bone body from "The Dragon Graveyard" arc (realm 3+).
  - HARD-only arcs: hard_inn, hard_rain, hard_price.
  - Web: main-road chapters with only one exit get a side-road detour that returns to the original road; `XianFate.audit` counts single-exit chapters.
- **Where:** new `ReplicatedStorage.XianFate`; `XianStoryX` (HARD checks, arc `test`, fight preview, fight-before-choice wrapper, installs XianFate last), `XianCore` (HARD Qi factor), `XianBattle` (HARD foes), `XianTabs` (sect alignment on join cards), `XianGui.XianGame3` (sect drift check every 2s).
- **Check:** playtested on test key PMTEST21: refund chain to the white room, kill card + fight + win carries on, Dragon Graveyard with death %, new trial/hunt arcs listed, 0 game errors. NOT tested: HARD factor in the Qi breakdown (multiplier dropped x6.3 to x5.1 as expected but not read from the breakdown), expulsion/hunt in play, cameos, a trial death, 2nd player.
- **Watch out:** constitutions no longer come from stat tests; old saves keep bodies they already have. New save flags: hard, ridMax, con_<id>, expelled_<sect>, huntedBy. Pacing is slower since v26.

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v26 MAJOR UPDATE part 1: tab cleanup and fixes (place v666)
- **What:** the first part of a major update (whole plan in `PeakMartial/ROADMAP_v26.md`; parts B to E follow).
  - Fixes:
    - Only one confirmation at a time.
    - The karma reset at the start of a life's opening chapter is removed (it fired after breakthroughs).
    - Alignment needs are open-ended: an evil need means "that or darker", a good need "that or better".
    - Artifact Luck, Breakthrough and Stone income now count (`Core.artB`).
    - Artifacts appear in the Inventory with Wear and Melt. The bag holds 120, and past that the weakest spare melts for stones.
  - Choices:
    - Cards no longer show the NPC's reaction. It shows in the story as "YOU CHOSE" after picking.
    - Only `major` choices go into the remembered list.
  - Tabs:
    - Meridians subtab removed.
    - Sect merged into Quests (`T.sectBody`).
    - Every in-tab pill row replaced by stacked sections (Fortune, Quests, Rebirth, Inventory, Alchemy, Ranks, Sect).
    - Text in every tab is scaled by the Journey text size (default 1.15). Subtab buttons are bigger.
  - Constitutions:
    - No Wake/Sleep. Every owned one works, at 60% strength.
    - Locked ones read "Found in the story".
  - Balance: each Qi factor above x1 is raised to `Core.SOFTEN` = 0.85.
  - Story map:
    - Side-arc detours are recorded (`storyFlow.jumps`) and drawn as roads.
    - New GO TO ARC (test) picker with a warning. Losing a battle on a test arc resets story and cultivation (`Shared.arcTestDeath`).
  - In-game update log entry "v26 MAJOR UPDATE, part 1".
- **Where:**
  - `ReplicatedStorage`: `XianStoryX`, `XianCore`, `XianPanels`, `XianTabs`, `XianNav`, `XianLayout`, `XianLife`, `XianHome`, `XianFlow`, `XianBattle`, `XianUpdates`.
  - `StarterGui.XianGui.XianGame3`.
  - Art batch `PeakMartial/art/gen_v26.ps1`.
- **Check:**
  - All 12 scripts installed with matching hashes and compiled.
  - Tested on a fresh save (PMTEST20):
    - The NPC reaction moved into the story.
    - The six tabs.
    - Quests with the sect inline.
    - Artifacts in the Inventory.
    - The softened multiplier list.
    - GO TO ARC jumping into an arc.
    - 0 console errors.
  - Real key restored (real=1, pmt=0).
  - NOT tested:
    - The bag-full melt.
    - Death on a test arc.
    - Detour lines on a long save.
    - The pace of the softened multipliers over many realms.
- **Watch out:**
  - The Qi pace is slower: the press target was not changed for the softened multipliers.
  - New save fields: `storyFlow.jumps` and `flags.arcTest`.
  - Phase E paintings are being made by Codex in `art/out/screens|paths|gacha` and are not uploaded yet.

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v25: story layout, moving pictures, painted realms and houses (place v663)
- **What:**
  - A drag bar between the story column and the rest of the Journey tab, plus A-/A+ text size and Reset layout. An empty loop column shrinks to a strip.
  - Chapter pictures move: a slow pan and zoom, a light layer per place (mist, embers, fireflies, dust, drips), and a slideshow when a place has several paintings.
  - Hooks for painted realms and houses. They show only once image ids are filled in, and keep the old rules: a realm painting is veiled and fills in from the bottom as you cultivate; the yard you build still stands in front of a house.
- **Where:**
  - New module `ReplicatedStorage.XianLayout`, which saves its settings in `G.world.ui`.
  - `XianStoryX`: `X.render` now draws the chapter, then calls XianLayout.
  - `XianCinema`: `picture()`, `drift()` and `life()`. `Cin.ART.places` values can be one id or a list of ids.
  - `XianRealmArt`: `A.IMG[realm]` and `painted()`.
  - `XianPanels`: `P.HOUSE_ART[tier]`.
  - `XianUpdates`: a v25 entry.
- **Art:** `PeakMartial/art/gen_ui.ps1` had Codex paint 59 images into `art/out`: 2 more per place, 10 houses and 31 realms. All 59 are imported (Bulk Import) and wired in: `A.IMG` holds 31 realms, `P.HOUSE_ART` holds 10 houses in tier order, and `Cin.ART.places` holds 3 paintings per place. Two realm uploads got their names filtered to "###" on Creator Hub (r18 and r21); they were matched by picture.
- **Check:** played on test key PMTEST19.
  - The drag bar moved the split from 38% to about 55%.
  - Temple, war and cave strips loaded and animated.
  - A stand-in realm painting was veiled at 15% and at 60%, and a painted house loaded.
  - No errors. The key is back to real (real=1, test=0).
- **Watch out:**
  - Studio's execute_luau cannot fetch from localhost ("private/reserved IP"), so install code with multi_edit.
  - All 59 new images load in a test play, checked with IsLoaded. Images outside the viewport stay unloaded, so shrink them into view before you count.

---

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v24: painted places and title art (place v659)
- **What:** 9 place paintings and a title key art (made with Codex, imported by the owner as Image assets) are wired in. Chapters show the painting for their place kind; real-world and void chapters keep the old painted stand-in. The title screen shows the painting over the drawn scenery, with a soft dark band behind the title and buttons. New v24 entry in the in-game update log.
- **Where:** `ReplicatedStorage.XianCinema` (`Cin.ART.places`, new `Cin.TITLE`, `Cin.art` skips real/void locations), `ReplicatedStorage.XianNav` (`N.start`: KeyArt ImageLabel z215 + Band z220), `ReplicatedStorage.XianUpdates` (v24 entry). Source images: `PeakMartial/art/out/`.
- **Image ids:** town 99384836500181, temple 121575140454085, wild 138322578879922, ruin 85117808190115, war 110533303052398, throne 135426827392681, archive 98011748110958, road 74624505151791, cave 71455682653968, title 129463779815136.
- **Check:** playtest on test key PMTEST18: title painting loads, text readable, all 9 place images load, first chapter renders, 0 errors. Key reverted (real=1, test=0). NOT checked: every place kind inside a live chapter, phone screens.
- **Watch out:** the Assistant can't upload images in this Studio (asset:read/write never reach the place's MCP permissions), so new art has to be imported by hand in the Asset Manager.

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial: in-game update log on the title screen (place v654)
- **New `ReplicatedStorage.XianUpdates`.** It holds the player-facing update log (`U.LOG`, newest first), `U.LATEST`, and `U.show(parent, z)`, a full-screen reader with a scrolling card for each version and the newest marked LATEST.
- **New entries for v17 to v23:** the Unwritten Road, the Road Remembers, Crossroads, Five Beginnings, No Path, Passes and Power, and Every Kind of Choice. The v11 to v16 entries are kept.
- **Title screen:** a "WHAT'S NEW v23" button top-right (XianNav `N.start`) opens the reader before you play. Click X or outside to close.
- **The Updates tab is gone from the Self menu.** XianTabs `T.LOG` now reads `XianUpdates.LOG`, so the old builder still works if anything calls it.
- **To add an update:** put a new line at the top of `U.LOG` in XianUpdates. The button picks up the version number by itself.
- **Tested on PMTEST17:** the button shows, the reader opens with 13 cards and scrolls, no errors. Key reverted (real=1, test=0).

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v23: mixed-karma choices everywhere, optional loop actions (place v653)
- **New module `ReplicatedStorage.XianMix`.** It runs at story install, after XianOrigins and before XianPower. Every chapter that asks for a choice now has at least one good, one neutral and one dark choice, and at least four in all.
  - Added choices come from a 60-line pool (20 good, 20 neutral, 20 dark). Karma is +3 to +6 for good, 0 for neutral, -6 to -3 for dark.
  - Each one walks the same road as the written choice nearest it in karma: same leadsTo, flags, req and return.
  - Result: 487 choices added; 1,644 of 1,651 chapters have all three tones. The other 7 are side scenes that already have 10 varied choices.
- **Cultivation gates.** XianPower now tags 319 choices, up from 254, because the new ones ("Crush the one who stands in your way", "Defend the village…" and so on) can need strength too. Locked choices stay visible and greyed out, with "Cultivation: reach <realm>. You are not strong enough for this yet."
- **Loop actions are optional.**
  - The column header reads "LOOP ACTIONS (optional) n / m done", with a line underneath: "You never have to do these to move on…".
  - Cards show "DONE" or "n / m", never "GOAL REACHED". The log says "Done: <loop>".
  - `X.gateOf` returns 0, so Continue and Do nothing are never locked behind loops.
  - A count requirement (`req.loops`) no longer locks a choice. One specific loop (`req.loop`) can still open a bonus choice. Major choices no longer ask for 2 loops first.
  - The fallback no longer waits for every loop to be done.
- **Text updates.** XianPanels guide text and the daily "Finish %d loop actions" quest, the XianTabs sect duty and the Diligent Hands description no longer mention goals.
- **Watch out:** the Diligent Hands pass description on the Roblox store page still says "when a goal is reached". Only the in-game text was changed.
- **Tested on PMTEST16.** The header, the explanation line, the greyed cultivation choice with its reason, and a mixed spread (+10, -10, 0, 0) all appear, with no errors. Key reverted (real=1, test=0).

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial: the prologue's "turn away" choices get their own roads (place v651)
- **"Try to refund it"** no longer leads straight to installing the game. The refund goes through after forty minutes on hold. You walk to the corner store planning to be responsible (3 choices). At home, a white figure is standing in your apartment. You step back, trip over the box of desk things and hit your head on the doorknob. Then comes the White Room, with its own text and choices ("You were IN MY APARTMENT.", "I got the refund. I was being responsible.").
- **"It's a bug. It's a voice line."** no longer carries on as if you hadn't tried to close the game. You Alt-F4, then pull the plug. The voice says "That will not help." You lock yourself in the bathroom, see something white in the tub in the mirror, slip on the bath mat and hit the tub. Then the White Room ("You were in my BATHTUB.").
- New steps in XianExpand: `pm_pro_refund`, `pm_pro_doorway`, `pm_pro_white_door`, `pm_pro_unplug`, `pm_pro_white_tub`. Each one ends at `meet_xian` and is added to XianOrigins2's PROLOGUE list, so it gives no karma.
- Xian's first speech no longer says "Sweatpants. One sock." (it now fits every road).
- The other prologue choices already continue in a way that fits them (noodles, texting mom, headset, turning around), so they are unchanged.
- Tested on PMTEST15: all 6 scenes render with their choices, no errors. Key reverted (real=1, test=0).

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v22: game passes that work, cultivation shapes the story, reset progress (place v648)
- **Game passes fixed.** Before this, nothing checked who owned a pass, and donations were prompted as developer products, so no purchase did anything. New `XianPassServer` checks ownership on join and on purchase, and tells the client (`XianPassOwned`). New `XianPasses` holds the one pass list.
- **Store:** quality-of-life passes, plus retired passes shown only to owners ("no longer sold, still yours"). Donations now use PromptGamePassPurchase, show "Thank you!" once owned, and give a title (`PassTitle` attribute): Offering-Giver 10, Spirit Donor 50, Benefactor 100, Celestial Patron 500, Immortal Patron 1000.
- **Donor board:** each donation pass counts once per player, ever (an atomic `dp_<user>_<pass>` marker). The game's creator owns every pass automatically and is never counted. A test join had credited the creator 1320 by mistake; that entry was removed.
- **New passes:** Second Thoughts (149: once a day, take back your last story choice or "Do nothing" and choose again) and Diligent Hands (199: loop actions start by themselves and move to the next one at their goal). Auto Cultivate drops to 199. Chosen Talent, Supreme Talent, Spirit Stone Mine and Qi Surge go off sale; owners keep them.
- **On Roblox (done 2026-12-17):** created Second Thoughts 2129930470 (149), Diligent Hands 2129326476 (199), Immortal Patron 2132114365 (1000). Auto Cultivate 500 -> 199. Chosen Talent, Supreme Talent, Spirit Stone Mine and Qi Surge are off sale. The ids are in XianPasses. GetProductInfo shows regional prices, 80% of the default for the creator account.
- **Cultivation shapes the story (`XianPower`):** each chapter gets a tier (its distance from its beginning), and the story expects realm floor(sqrt(tier)). 254 strength choices (fight, break the, hold up, seize, rescue...) need that realm ("Cultivation: reach Awakened Body..."). A weaker road always stays open. If you are 3+ realms above a chapter, you see extra choices: "Overwhelming strength: end it in one breath" and "Mercy of the strong" (+4 karma).
- **Settings > Reset all progress:** a confirmation box needing two clicks. The server deletes the save (the daily backup is kept), blocks any further save, and kicks with a rejoin message (`XianResetData`).
- **Settings > Reset story** (place v650): sends the story back to the first chapter, clearing chapters, choices, endings seen, arcs and story milestones. Realm, items, karma, passes and everything else are kept. It uses the admin `storyreset` (now `Shared.storyReset` in XianGame3) and has the same two-click confirmation. Tested on PMTEST14: realm 5, karma 7 and Spirit Stones kept; story step back to pregame.
- Files: XianPasses, XianPower, XianPassServer (new); XianStoryX, XianHome, XianNav, XianServer. Repo out/XianServer.luau has the v22 edits but is still behind Studio otherwise.
- Tested on PMTEST13: pass ownership and title, no creator credit, weak gate and OP choices at ar_fall, Second Thoughts button and its once-a-day lock, Diligent Hands 0 -> 5 loops with no click, reset erased the test save and kicked. Clicking a choice and then Second Thoughts in the real UI was not tested. Key reverted (real=1, test=0, no PMT scripts).

## 2026-12-17 · tyrengramm (with Claude) · Peak Martial v21: no path, doing nothing, every hybrid its own beginning, 90 endings (place v641)
- **No Path** for new players: a 4th white-room stance ("I don't want anything from you. Not yet."), plus a No Path card on the later-life path screen.
- **Neutral karma:** the prologue gives no karma, and karma resets to 0 once per life when its story begins.
- **Every hybrid has its own beginning:** 26 hybrid sagas (wake, still / rise / harmony, reckoning, unity and power endings), following the same rules as the base paths (XianOrigins2).
- **Architect** (The Unfinished City) and **Weaver** (The Loose Thread) beginnings, 4 endings each.
- **Doing nothing is a choice:** Continue is greyed out ("a choice must be made here") while a choice is owed. Where allowed, a "Do nothing" button follows a road of its own (196 wait roads, new passive chapters for every origin, 9 new passive endings). The Watcher arc comes at 4, 9 and 15 passives, with the ending "The One Who Watched".
- **Story tab:** "Leads to" removed; chapter text types itself out (click to skip); the event log is now a 140px scrolling box with smaller text, keeping the last 40 entries.
- Endings: 25 → 90. Files: XianOrigins2 (new), XianOrigins, XianStoryX, XianFlow, XianNav, XianGui.XianGame (repo copy: PeakMartial/out/XianGame.luau).
- Tested on PMTEST12: Blood Demon wake, karma 37 → 0, Do nothing road, Watcher at 4. Key reverted (real=1, test=0).


## 2026-12-16 · tyrengramm (with Claude) · Peak Martial v20: no main story; five beginnings, 25 true endings (saved in Team Create after v634)
- **New `XianOrigins`**: each path now wakes somewhere of its own after the White Room, with its own saga and endings.
  - Demon, **The Red Lantern**: you wake as the god a hunger cult summoned. 16 chapters, 3 endings.
  - Beast, **The Grey Moon**: you wake as a moon-marked wolf cub. 12 chapters, 3 endings.
  - Human, **The Azure Bell**: you wake as a sect's lowest servant. 11 chapters, 3 endings.
  - Hybrid, **The Twofold Seal**: you wake caged by halfblood hunters. 10 chapters, 2 endings.
  - No path, **The Rootless Road**: you wake as nobody on a refugee road. 10 chapters, 3 endings.
  - That is 59 new chapters. Every beginning also opens doors into the shared world (Three Winds, Throne gate, Ironveil, ravine, temple...) at different points.
  - The old 5-start menu per path is replaced by one "Open your eyes". Every old start chapter is still reachable from at least one beginning.
- **Endings**: 11 existing chapters are marked as endings too: Formation of Eight, the four Formation endings, the four Act 33 endings, and two crossroads roads. That makes **25 endings, all true**.
  - Reaching one logs "ENDING: ..." and records it in `G.world.endings`. This is a new subkey of the existing `world` save key, so no new DataStore key.
  - After an ending, the player chooses to live on (`ongoing_world`) or walk on (`ongoing_cultivation`).
- **`XianStoryX`**: installs XianOrigins, applies the origin variants, records endings in `go()`.
- **`XianFlow`** (story map):
  - New legend: "There is no main road...".
  - Endings are gold stars, and the header shows "N of 25 endings, every one true".
  - Each beginning is labelled, e.g. "DEMON BEGINS | THE RED LANTERN".
  - Other paths' beginnings show only under "All paths".
  - The "Whole story" button is now "Every road".
- **`XianCinema`**: title card shows the saga name, or "AN ENDING, AND A TRUE ONE".
- **`PeakMartial/STORY_BREAKDOWN.md`** rewritten. It covers each beginning chapter by chapter, the doors out, all 25 endings, the shared world, and the crossroads.
- Tested on PMTEST11, then reverted to the real save.
  - Headless check: 0 dangling links, and every path reaches all its own endings.
  - The map lays out per path and for all paths.
  - In Play: the demon "Open your eyes" leads to "Born on the Altar" with cult choices and cave loops. An ending choice gives The Lanterns Go Out, the ending is recorded, and the map shows the gold star and "1 of 25".
  - Not tested by real play: the beast, human, hybrid and rootless beginnings; mobile layout.


## 2026-12-16 · tyrengramm (with Claude) · Peak Martial: Crossroads, cinema screen, story breakdown (place v634)
- **New `XianCinema`** (ReplicatedStorage): a movie screen for any chapter. It has letterbox bars, the chapter's picture (or a painted stand-in in the place's colours), a slow push-in, a title card, and the text a page at a time. Every chapter now shows a small "Watch this chapter on the cinema screen" link; a chapter that has art shows a wide picture you tap to watch.
  - **To add art:** put `rbxassetid://` ids in `Cin.ART` at the top of the module. The most specific match wins: `steps[chapter id]`, then `arcs[arc title]`, then `acts[n]`, then `places[kind]` (town, temple, wild, ruin, war, throne, archive, road, cave). Use images 16:9 or wider, at least 1280 px wide, with the subject in the middle third.
- **New `XianCross`**: 4 timed CROSSROADS with extreme choices (Three Winds, Empty Seat, Ninth Hour, Guide's Throat).
  - Each one takes over its chapter once per life. The player reads the scene, presses FACE THE MOMENT and gets 10 s to choose; waiting counts as Freeze and the story continues as written.
  - Each extreme road is 2 new chapters, skips 2 to 35 chapters, sets a permanent `fate_*` flag and adds an echo. That is 28 new chapters in total.
  - Karma gating still applies: a saint can't strike first, a tyrant can't swear kin, and the neutral option is always open.
- **`XianStoryX`**: the crossroads takeover in `go()`, the cinema link in render, the crossroads card in the choice column, and the crossroads skip the next arc.
- **`XianFlow`** (story map): crossroads are big red diamonds labelled CROSSROADS, fate roads and their edges are red, and the legend is updated.
- No new save keys: the fate flags and `cx_seen_*` live in `G.flags`.
- **`PeakMartial/STORY_BREAKDOWN.md`**: the whole story act by act, every major decision, and what each crossroads does.
- Tested on a test DataStore (then set back to the real one):
  - The takeover, the cinema overlay, the 10 s countdown and karma colouring all work.
  - Timeout gives Freeze and the "You hesitated" note.
  - A real click on "Walk away" goes to the fate road with karma 0.
  - The story map shows the red diamond.
  - The headless check found 0 dangling links.
  - Not tested: the other 3 crossroads by real play, mobile layout.


## 2026-12-16 · tyrengramm (with Claude) · Peak Martial place v632 (not published)

**Research-driven story improvements: visible memory, previews, pacing, choice folding, Chronicle tab, Menaces**
- **Echo tags:** every echo in a chapter is now its own gold card, "REMEMBERED  Because you chose: <choice>" (main-story echoes) or "Because you killed / were good to / wronged <name>" (unwritten-road echoes). Choices that set a flag are recorded in `G.world.why` (flag -> choice title, max 80).
- **Choice previews:** under each choice: "Leads to: <chapter>" (skipped when the card already says it), "Closes N other roads for this life" on major choices, "Remembered: this comes back later" on flagged choices, and "Feeds your Heart Demon / Qi Deviation / Notoriety".
- **Paging:** chapter text over 170 words splits into pages of about 120 words with a "Read on (page 2 of 3)" button. Read state is per session only.
- **Choice folding:** with more than 5 choices, 4 stay on show (all majors, then the kindest, the cruellest and the calmest, never fewer than 2 that can be taken now). The rest go under "+ Other paths (n)". The unwritten road's door and its "Return to your road" are always shown, last.
- **Menaces:** new `ReplicatedStorage.XianMenace`. Three meters (0-10): Heart Demon (cruel choices, killing), Qi Deviation (dark fast Qi, "hunger" deeds, karma- loops), Notoriety (infamy, fear, killing). Every loop action calms them. When one is high, a red line under the chapter banner shows it. At 10 it takes over the next main chapter (never inside an arc or side trip) with its own scene of 4 choices (risk %, costs, outcomes), then returns you to that chapter. Steps `menace_heart`, `menace_dev`, `menace_noto` are installed by `XianStoryX.install`.
- **Chronicle tab:** new `ReplicatedStorage.XianChronicle`, a new Story > Chronicle tab (gate 2, tip and tour line added). It shows the menaces, reputation, the dead, friends, enemies, debts, pending consequences, the last 30 deeds and "Choices that will come back".
- **Where:** `XianStoryX` (render, go, tick, install), `XianGen` (`Gen.echo` returns a tag; new `Gen.label`), `XianNav` (GROUPS/GATE/NEWS), `XianPanels` (TIPS/TOUR), `StarterGui.XianGui.XianGame3` (page + build). New: `XianMenace`, `XianChronicle`.
- **Watch out:** no new save key. Menace state lives in `G.world.men` and remembered choices in `G.world.why`; both are saved with `world`.
- **Check:** headless menace math (6 cruel kills = Heart Demon 10; 30 loop actions take 6 off). In Play on test DataStore PMTEST9 (reverted to `XianPlayerData_v1` and verified): paging, Read on, fold open/close, previews, menace banner, Heart Demon takeover from an arc return, its outcome card and return to the main road, Chronicle tab with all sections, 0 errors. **Not re-checked in Play:** the last fix (at least 2 open choices always on show; arc "__return" choices now count as normal cards), Qi Deviation and Notoriety scenes (same code path as Heart Demon), risk-loss outcomes.

---

## 2026-12-16 · tyrengramm (with Claude) · Peak Martial place v629 (not published)

**The Unwritten Road: a hybrid endless story (hand-written backbone + procedural side roads + deed memory, AI layer OFF)**
- New `ReplicatedStorage.XianGen`: about half of the main chapters now offer "Step off the road for a while". It opens endless generated side scenes (19 scene shapes, such as a stranger in need, an ambush, a ruin, a beast, a dispute, an omen, a bounty, a plea, revenge by a dead man's kin, a debt come due, a rival or a curse). Each scene has 9 choices plus "Return to your road", with risk %, stone costs and insight gates.
- Choices write to a world memory, `G.world`: people met (up to 40, with the forgettable ones pruned first), who died and who they left behind, debts, grudges, followers, reputation (honour / infamy / fear, which fades slowly) and the last 30 facts. These come back later as their own scenes, as rumours, and as one-line echoes in about 1 in 3 hand-written chapters (`Gen.echo`).
- The detour door always returns to the chapter it came from. It is always open, never changes main-story flags and never counts as a way forward (`XianStoryX` gate check skips `genEntry`). `gen_scene` has no loops or instants and is a `side` step, so the story map ignores it.
- `XianStoryX`: render calls `step.regen` (rebuilds the scene from its seed, so a rejoin shows the same scene) and appends `Gen.echo`; the choice handler calls `Gen.act` for `c.gen`. `XianExpand` installs the doors (`E.stats.gen` = door count).
- New `ServerScriptService.XianGenAI`: an optional AI rewrite of the scene prose only. **OFF (`ENABLED = false`), `callModel` is a stub, costs nothing.** The header lists the steps to switch it on (allow HTTP, secret `GEN_AI_KEY`, fill in callModel). The output is text-filtered and rate-limited.
- **Watch out: new save key `world`** (added to the key lists in XianServer and XianGame). Old saves just start with an empty memory.
- Tested on test DataStore PMTEST8 (reverted to `XianPlayerData_v1`): headless 3×300 random scenes with 0 errors; in Play: enter, choose (a risk loss halved vitality), forced follow-up scene, return to the same chapter, 0 console errors or warnings.
- Repo note: `src/XianGame.luau` is still the stale older copy. Only XianServer, XianStoryX, XianExpand, XianGen and XianGenAI were exported.

---

## 2026-12-16 · tyrengramm (with Claude) · Peak Martial place v627 (not published)

**What:** The tutorial is now a forced guided tour of every tab.
- The screen dims and one real button glows. Only that button can be clicked. Each step is one line about the tab.
- It walks all 6 groups and all 23 tabs in order (group button first, then each sub-tab). Tabs that are still locked are shown once and marked "Opens as you grow."
- New players cannot skip it. Skip shows only when it is replayed (H or Settings > How to play) or for players who have been reborn.
- If a button cannot be found for 2.5 s, a NEXT button appears, so the tour can never lock up.
- The old card tutorial is kept as `P.tutorialCards` and is used only if XianNav is missing.
- **Where:** `ReplicatedStorage.XianPanels` (`P.TOUR`, `P.tutorial`, `P.tutorialCards`), `ReplicatedStorage.XianNav` (`N.open` honours `G._tour`; `N.gb`, `N.sr`, `N.redraw` exposed).
- **Check:** Play on test store PMTEST7. Opened with H, clicked all 23 steps, a click on the wrong tab was blocked, the tour closed on BEGIN, tabs locked again afterwards, 0 errors. DataStore reverted to `XianPlayerData_v1` and checked. NOT tested: the first-time run right after the white room (same code, no skip button), mobile, small screens.
- **Watch out:** `G._tour` is a temporary flag (not saved). New saved flag `tourDone`. Overlay positions subtract the ScreenGui's AbsolutePosition because button positions are measured under the top bar.

## 2026-12-15 · tyrengramm (with Claude) · Peak Martial place v625 (not published)

**What:** Essence on every roll, tab tips, a full alchemy rework, people who change your road, strange roads, and ten choices at every decision.
- **Essence.** Every Fortune roll now gives essence for the rarity it landed on (rolls bought with essence too). Turning a roll down and duplicates still give extra. Guaranteed rolls now cost 250 / 1,200 / 4,000 (were 60 / 280 / 900).
- **Tab tips.** The first time a tab opens, a short card (2-3 lines) says what it is for. "Got it" or "No more tips". Skipping or finishing the long tutorial marks the tabs it already covers.
- **Alchemy.**
  - 10 herbs (new: Moon Lotus, Thunder Moss, Blood Ginseng, Star Sand, Phoenix Plume).
  - 23 pills, including 5 secret recipes found by putting 3 herbs together under Experiment.
  - An alchemy rank from xp, success chance by difficulty, and quality (Flawed / Common / Fine / Perfect) that scales the effect.
  - A furnace with 6 levels, and a herb market (buy tiers 1-3, sell any).
  - Story and garden herbs now draw from all 10.
- **People (new module `XianSide`).** Six NPCs: Pebble, Old Huo, Lan Qiu, Zhou the Third, Brother Nothing, Ash-Mother.
  - Each has 3 chapters across a life, opened by realm. The first meeting is always open.
  - What you did last time decides which version of the next chapter you get.
  - Killing one ends their road for this life. The main road shows their choice closed in red, and echoes bring it back later.
  - They are met from hook choices on the main road, and return you to where you were going.
- **Strange roads.** Shadow peddler, ghost bride, 49 days buried, the mountain god's peach, a dead man's name, the pig that would be a dragon, and the Red Ledger (only through killing Pebble for demonic cultivation, or Ash-Mother).
- **Ten choices.** Every decision on the road is topped up to 10: an NPC hook, sometimes a strange road, and side actions.
  - Side actions copy the logic of the real choice they share a destination with (flags, requirements, NPC effects).
  - Some leave marks (debts, false names, vows, a stray dog...) that echoes bring back.
  - Result in game: 1,900 decisions have 10 choices. Not topped up: the prologue, bad endings and the path fork.
- **Self > Cultivator** lists the people you met, with their status, and the marks you carry. **Updates** has a v16 entry.

**Where:**
- New: `ReplicatedStorage.XianSide`.
- Changed:
  - `XianExpand.install` (calls XianSide).
  - `XianStoryX`: router steps in `go`, `c.ret` / `c.npc` in the choice handler, `gateWhy` red closed choices in render, 10 herb kinds in `X.apply`.
  - `XianFlow.edges`: hooks marked `side` are not drawn.
  - `XianTabs`: Fortune essence, alchemy rewrite, Cultivator people/marks, LOG.
  - `XianPanels`: `P.TIPS`, `P.tip`, panel-visible hook, garden herbs.
  - `XianCore.ESSROLL`.
  - `XianServer` and `XianGame` save lists (`npcs`).
- Repo copies: `new/XianSide`, `XianExpand`, `XianFlow`, `XianStoryX`, `XianCore`, `XianTabs`, `XianPanels`, and `src/XianServer`. `src/XianGame.luau` is still stale (its only change here is `"npcs"` in the save list).

**Check:** Played on a test DataStore (PMTEST6), then reverted to `XianPlayerData_v1` and verified.
- 0 errors.
- Ten choices showed on main chapters.
- Meeting Old Huo and Ash-Mother worked, and the return path worked.
- Killing Ash-Mother showed "Dead, by your hand" in People, with the mark.
- A roll gave +5 essence. The Alchemy panel built.
- NOT tested: crafting, experiment or market clicks; NPC stages 2-3 (need higher realms); strange roads past their first scene; echoes appearing; a second player.

**Watch out:** **New save key `npcs`** (added to both save lists; old saves just start empty). Alchemy state gains `xp`, `known`, `furnace`, `failed` and `best` inside the existing `alchemy` key.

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
