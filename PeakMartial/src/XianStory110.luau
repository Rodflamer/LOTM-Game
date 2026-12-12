-- XianStory110: Act 110 — Repairs: Throne Road, Eastern Valley, First Archive (Archives Beyond)
-- =====================================================================
-- REPAIR MODULE.
-- Five node ids were referenced by existing nodes but never authored,
-- leaving dead-ends in the spine. This module supplies them (and a few
-- small "rep_" helper nodes) so the EXISTING story flows correctly.
-- Every authored node keeps its EXACT referenced id; helpers are prefixed
-- "rep_". All terminal links rejoin nodes that already exist:
--   throne_gate, eastern_door_response, eastern_departure,
--   eastern_group_chamber, mechanism_chamber, archive_entrance.
--
-- The five repaired ids:
--   throne_approach        (act 5,  sealed_throne_road) -> throne_gate
--   eastern_decision       (act 9,  eastern_valley, hub-ish convergence)
--                              -> eastern_door_response | eastern_departure
--   eastern_monk_examine   (act 9,  eastern_valley, npc=Shan)
--                              -> eastern_decision | eastern_door_response
--   eastern_archive_partial(act 9,  eastern_valley)
--                              -> eastern_group_chamber | eastern_door_response
--   archivist_activation   (act 10, first_archive, npc=Archivist)
--                              -> mechanism_chamber | archive_entrance
-- =====================================================================

local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- 1) ACT 5 — THE APPROACH TO THE SEALED THRONE
-- Reached after the road decision. Branch: bring the companions, or go
-- ahead alone. Both rejoin the existing node "throne_gate".
-- =====================================================================

S.throne_approach = {
  id="throne_approach", act=5, seq=0, lane=3,
  title="The Last Mile Of The Road",
  branchName="The Approach To The Throne",
  branchDesc="The decision on the road is made and behind you. Ahead the country falls away into the long, deliberate emptiness that surrounds every thing the Architects did not want disturbed — and at its center, the Sealed Throne.",
  desc="The road ends; the warded silence around the Sealed Throne begins. Approach together, or go on alone.",
  logTitle="Where The World Steps Back",
  logText="The road you argued over gives out the way such roads always do — not at a wall, but at a hush. The trees thin, then stop. The wind, which has been with you for days, declines to follow. Even your own footsteps seem to be returned to you a half-beat late, as if the ground here is listening before it agrees to be stepped on."..NL..NL.."Far off, across a plain of pale grass that no animal has cropped, the Sealed Throne stands inside its ring of stillness. It does not look like a chair. It looks like a decision someone made a very long time ago and bound the world to keep. The Warden is somewhere in that quiet, ancient and patient, and the gate to the throne-ground waits between you and it."..NL..NL.."Bai Feng has gone pale and careful. Riv has stopped talking, which from Riv is its own kind of warning. Shan has folded his hands. The last mile is yours to cross, and the only question left is whether you cross it as one body or as one person.",
  location="sealed_throne_road",
  nextStep=nil,
  choices={
    {title="\"We go together. Whatever's at the gate, it meets all of us.\"", desc="Approach as a company; share the weight and the risk.", leadsTo="rep_throne_together", flag="rep_throne_chose_together", karma=6, major=true,
     locksOut={"The Solitary Approach"}, lockFlag="rep_throne_approached",
     recap="You chose to approach the Sealed Throne with your companions at your side, sharing whatever waited at the gate."},
    {title="\"Hold here. If the warding turns hostile, I'd rather it take only me.\"", desc="Go on alone; spare the others the first risk.", leadsTo="rep_throne_alone", flag="rep_throne_chose_alone", karma=4, major=true,
     locksOut={"The Company Approach"}, lockFlag="rep_throne_approached",
     recap="You chose to cross the last mile to the Throne alone, leaving your companions back from the gate."},
    {title="Let Bai Feng read the stillness before anyone moves", desc="Ask the sensitive what the warded silence wants of you.", leadsTo="rep_throne_baifeng", flag="rep_throne_asked_baifeng", karma=2,
     recap="Before approaching, you asked Bai Feng to read the warded stillness around the Throne."},
  },
}

-- Helper: Bai Feng reads the approach, then returns to the decision.
S.rep_throne_baifeng = {
  id="rep_throne_baifeng", act=5, seq=1, lane=1,
  title="What The Stillness Wants",
  branchName="Reading The Warded Quiet",
  branchDesc="Bai Feng lays her attention against the ring of silence the way one lays a palm against a closed door, listening for what waits on the far side.",
  desc="Bai Feng reads the warding before you commit to the approach.",
  logTitle="A Door That Is Also A Question",
  logText="Bai Feng steps to the edge of the hush and stops, eyes half-closed, the way she does when she is reading something the rest of you can only stand inside of. For a long moment she says nothing. The pale grass does not move."..NL..NL.."\"It isn't a trap,\" she says at last, quietly, as if afraid to be overheard by the ground. \"That's the first thing. The Architects didn't ward this to kill what comes. They warded it to slow what comes — to make sure anyone who reaches the gate arrives having meant it.\" She opens her eyes. \"It's reading us already. Our weight, our intent. It can tell the difference between a crowd and a person. I don't think it punishes either choice. I think it remembers which one you made.\"",
  location="sealed_throne_road",
  npc="Bai Feng",
  choices={
    {title="\"Then let it remember us as a company.\"", desc="Decide, with her reading in mind, to approach together.", leadsTo="rep_throne_together", flag="rep_throne_baifeng_together", karma=6, major=true,
     locksOut={"The Solitary Approach"}, lockFlag="rep_throne_approached",
     recap="With Bai Feng's reading, you chose to let the warding remember you as a company, and approached together."},
    {title="\"Then let it remember only me.\"", desc="Decide, with her reading in mind, to go on alone.", leadsTo="rep_throne_alone", flag="rep_throne_baifeng_alone", karma=4, major=true,
     locksOut={"The Company Approach"}, lockFlag="rep_throne_approached",
     recap="With Bai Feng's reading, you chose to let the warding remember only you, and crossed alone."},
  },
}

S.rep_throne_together = {
  id="rep_throne_together", act=5, seq=2, lane=2,
  title="Crossed As One Body",
  branchName="The Company Approach",
  branchDesc="You walk the last mile shoulder to shoulder. The warding lets four shadows fall across the throne-ground where it might have allowed one.",
  desc="You and your companions cross the warded plain together and reach the gate.",
  logTitle="Four Shadows On The Pale Grass",
  logText="You cross together. It is slower this way — the hush thickens around four sets of intentions and seems to weigh each in turn — but no one falls behind. Riv keeps to your off hand, reading the ground out of old habit even where there is nothing to track. Shan walks with his eyes open and his hands still. Bai Feng flinches once, at the midpoint, where the warding presses hardest, and then steadies; you feel her decide to keep going."..NL..NL.."Whatever waits at the throne, it will not be able to pretend you came as a thief in the night, or alone, or unwitnessed. You came as a company, in the open, having meant every step. The ring of stillness gives way reluctantly, and the gate to the throne-ground stands plainly before you all.",
  location="sealed_throne_road",
  nextStep="throne_gate",
}

S.rep_throne_alone = {
  id="rep_throne_alone", act=5, seq=2, lane=4,
  title="Crossed Alone",
  branchName="The Solitary Approach",
  branchDesc="You leave the others at the edge of the hush and walk out under the warding by yourself, so that if the silence turns to teeth it finds only one throat.",
  desc="You cross the warded plain alone while your companions hold at the treeline.",
  logTitle="One Set Of Footsteps",
  logText="You tell them to hold, and to your faint surprise they do — Riv with a flat look that says she will come anyway if it goes wrong, Shan with a nod, Bai Feng with both hands pressed white against each other. Then you turn and walk out alone across the pale grass."..NL..NL.."Alone, the warding does not thicken so much as sharpen. It has only you to read now, and it reads you thoroughly: the modern person who was pulled into all of this, the threads you have already mended, the choices that brought you to the edge of a thing the Architects sealed against the unready. You feel it find no excuse to refuse you. It finds only a single person who walked the last mile knowing the cost, and chose to spend it themselves. The hush parts. The gate to the throne-ground waits, and behind you, far off, your company waits too.",
  location="sealed_throne_road",
  nextStep="throne_gate",
}

-- =====================================================================
-- 2) ACT 9 — THE EASTERN VALLEY DECISION (hub-ish convergence)
-- Reached from several eastern-valley revelations. Branches into four
-- choices leading to existing "eastern_door_response" (open the sealed
-- door) or existing "eastern_departure" (leave for now). Includes a Bai
-- Feng dialogue beat.
-- =====================================================================

S.eastern_decision = {
  id="eastern_decision", act=9, seq=4, lane=3,
  isHub=true,
  title="Before The Sealed Door",
  branchName="The Eastern Valley Decision",
  branchDesc="Everything the valley has shown you converges here, at the foot of the sealed eastern door. What you have learned, you have learned. Now the only thing left is to choose what to do with it.",
  desc="Convergence of the eastern-valley revelations. Open the sealed door, or leave the valley for now. Take counsel first if you wish.",
  logTitle="The Sum Of What The Valley Showed",
  logText="The valley has finished telling you what it knows. The inscriptions on the eastern door, the fragment beneath the floor, the way the air here folds when you are not looking at it directly — all of it has gathered to a single point, and the point is the door, and the door is sealed, and only you may decide whether it stays that way."..NL..NL.."This is one of the Architects' lesser works, or so you believed when you arrived. It no longer feels lesser. Behind that door, if the inscriptions are honest, is an archive — not the Second, not the Third, but a smaller thing the Architects tucked into a fold of the world and forgot, or hid, or left as a step toward the others. Open it, and you learn what it was for. Leave it, and the valley keeps its secret a while longer, and so does the world."..NL..NL.."Your companions have drawn close. This is a choosing-place, and they know it. You can take counsel before you decide, or you can decide now.",
  location="eastern_valley",
  nextStep=nil,
  loops={
    {id="rep_ed_loop_qi", title="Draw From The Folded Air", desc="The valley's warped air holds Qi in its creases; gather it slowly while you think.",
     reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 7, cap) end},
    {id="rep_ed_loop_stones", title="Sift The Threshold Dust", desc="Spirit-bearing grit has settled in the door's carved channels over the long centuries.",
     reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Hear Bai Feng read the door before you choose", desc="Let the sensitive tell you what the sealed door intends.", leadsTo="rep_ed_baifeng", flag="rep_ed_heard_baifeng",
     recap="Before deciding, you asked Bai Feng to read the intent woven into the sealed eastern door."},
    {title="\"Open it. We didn't come this far to leave it sealed.\"", desc="Resolve to break the seal and enter the archive.", leadsTo="eastern_door_response", flag="rep_ed_open_resolute", karma=2, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="You resolved to open the sealed eastern door and enter the archive behind it."},
    {title="\"Open it — gently, and ready to close it again if it's wrong.\"", desc="Open the door, but with care and a way back.", leadsTo="eastern_door_response", flag="rep_ed_open_careful", karma=6, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="You chose to open the eastern door carefully, ready to seal it again if what waited proved wrong."},
    {title="\"Not yet. We leave the valley and come back when we know more.\"", desc="Withdraw; let the door keep its secret for now.", leadsTo="eastern_departure", flag="rep_ed_leave", karma=4, major=true,
     locksOut={"Open The Sealed Door"}, lockFlag="rep_ed_decided",
     recap="You chose to leave the eastern valley with the door still sealed, to return when you understood more."},
  },
}

-- Bai Feng dialogue beat for the eastern decision; returns to the hub.
S.rep_ed_baifeng = {
  id="rep_ed_baifeng", act=9, seq=5, lane=1,
  title="What The Door Means By Being Shut",
  branchName="Bai Feng At The Eastern Door",
  branchDesc="Bai Feng lays her hands against the sealed door and goes very still, reading not the stone but the intention pressed into it by hands a Collapse ago.",
  desc="Bai Feng reads the sealed door's intent before you decide.",
  logTitle="A Seal That Is Also A Sentence",
  logText="Bai Feng kneels and sets both palms flat against the cold door, and for a while she is somewhere else, somewhere behind the stone, reading. When she speaks her voice has the careful flatness it takes on when she is afraid of what she feels."..NL..NL.."\"It's lonely,\" she says. \"That's the wrong word, I know, but it's the true one. Whoever sealed this didn't do it in anger. They did it the way you close the door of a room where someone died — gently, and meaning to come back, and never coming back.\" She swallows. \"There's a warning under it, but it isn't *keep out.* It's closer to *be sure.* As if the danger isn't the archive. The danger is that we'll learn what it's for and not be able to unlearn it.\""..NL..NL.."She lifts her hands and looks at you. \"I can't tell you to open it. I can tell you it won't betray us if we do. It'll just answer us. Whether we can carry the answer — that part is on you. It always is.\"",
  location="eastern_valley",
  npc="Bai Feng",
  choices={
    {title="\"Then we be sure — and we open it.\"", desc="Decide, with her reading, to break the seal.", leadsTo="eastern_door_response", flag="rep_ed_bf_open", karma=4, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="With Bai Feng's reading, you decided you were sure enough, and chose to open the eastern door."},
    {title="\"Then we make sure first — somewhere else, not here.\"", desc="Decide, with her reading, to leave and return prepared.", leadsTo="eastern_departure", flag="rep_ed_bf_leave", karma=5, major=true,
     locksOut={"Open The Sealed Door"}, lockFlag="rep_ed_decided",
     recap="With Bai Feng's reading, you chose to leave the valley and make sure of yourselves before returning."},
    {title="Step back and weigh it at the door a moment longer", desc="Return to the decision without committing.", leadsTo="eastern_decision", flag="rep_ed_bf_return",
     gate=function(G) return G.flags and not G.flags.rep_ed_decided end,
     recap="You stepped back from Bai Feng's reading to weigh the choice at the door a moment longer."},
  },
}

-- =====================================================================
-- 3) ACT 9 — SHAN EXAMINES THE EASTERN DOOR'S INSCRIPTIONS
-- Short dialogue. Leads to eastern_decision or existing
-- eastern_door_response.
-- =====================================================================

S.eastern_monk_examine = {
  id="eastern_monk_examine", act=9, seq=2, lane=2,
  title="Shan Reads The Door",
  branchName="The Inscriptions On The Eastern Door",
  branchDesc="Shan, keeper of the temple records, kneels to the carved face of the sealed door and begins the patient work of reading a hand that has been dead since before his order kept records at all.",
  desc="Shan examines and translates the eastern door's inscriptions.",
  logTitle="A Hand Older Than The Records",
  logText="Shan kneels to the door without being asked, the way he kneels to anything written, and runs two fingers just above the carved lines so as not to touch them. He is quiet a long time. The valley's strange air bends the light across the inscriptions, and they seem to shift while you watch, though Shan does not let that hurry him."..NL..NL.."\"This is older than my order,\" he says finally, softly. \"Older than the order that taught my order. But the shapes are cousins to ones I know.\" He traces the air above a band of glyphs. \"It is not a curse. It is a label, and a courtesy. It says — as near as I can render it — *Here is kept a smaller measure of the work. Opened, it teaches. Teaching, it cannot be made to forget. Enter as one who will answer for the knowing.*\""..NL..NL.."He sits back on his heels and looks up at you, and for once the gentle scholar has no comfort to offer, only the truth. \"The Architects wrote their warnings as manners,\" Shan says. \"This one is asking us to be honest about why we want what is behind it. I find I cannot answer that for you. I can only tell you the door asked.\"",
  location="eastern_valley",
  npc="Shan",
  choices={
    {title="\"Thank you, Shan. Let me weigh it with the others.\"", desc="Take the translation to the convergence and decide there.", leadsTo="eastern_decision", flag="rep_eme_to_decision", karma=3,
     recap="You thanked Shan for the translation and carried it to the wider decision at the door."},
    {title="\"It asked us to be honest. I am — I want it open.\"", desc="Answer the door's question and resolve to enter now.", leadsTo="eastern_door_response", flag="rep_eme_open_now", karma=2, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="You answered the door's question honestly and resolved, then and there, to open it."},
    {title="\"What would your records say we should do?\"", desc="Press Shan for the judgment of the temple's long memory.", leadsTo="rep_eme_records", flag="rep_eme_asked_records", karma=1,
     recap="You asked Shan what the temple's long records would counsel about opening such a door."},
  },
}

-- Helper: Shan answers from the temple's records, then routes onward.
S.rep_eme_records = {
  id="rep_eme_records", act=9, seq=3, lane=1,
  title="What The Records Counsel",
  branchName="The Temple's Long Memory",
  branchDesc="Shan reaches back through everything his order kept written down, looking for the shape of this moment in the record of older ones.",
  desc="Shan offers the counsel of the temple's records.",
  logTitle="The Caution Of Those Who Kept The Books",
  logText="Shan is quiet, gathering it. \"The records do not speak of this door,\" he admits. \"But they speak of doors. My order kept the books through the Collapse and after, and the lesson written across all of them, in a hundred hands, is the same: the catastrophe did not come from knowing too much. It came from eleven who knew enough to act and too little to be sure, and acted anyway.\""..NL..NL.."He rises slowly. \"So the records would not say *open* or *leave.* They would say — *be the thing the Architects were not.* Know enough. Be sure. And if you cannot be sure, do not mistake your curiosity for readiness.\" A faint, tired smile. \"It is easier counsel to keep in a book than to keep at a door. I am sorry I have nothing simpler.\"",
  location="eastern_valley",
  npc="Shan",
  choices={
    {title="\"Then we decide it properly, together.\"", desc="Take the counsel to the convergence.", leadsTo="eastern_decision", flag="rep_eme_records_to_decision", karma=4,
     recap="You took the temple's counsel — be sure, be what the Architects were not — to the wider decision."},
    {title="\"I'm sure enough. Open it.\"", desc="Resolve to open the door despite the caution.", leadsTo="eastern_door_response", flag="rep_eme_records_open", karma=0, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="Despite the records' caution, you judged yourself sure enough and chose to open the door."},
  },
}

-- =====================================================================
-- 4) ACT 9 — A PARTIAL ARCHIVE FRAGMENT BENEATH THE VALLEY
-- Leads to existing "eastern_group_chamber" or "eastern_door_response".
-- =====================================================================

S.eastern_archive_partial = {
  id="eastern_archive_partial", act=9, seq=1, lane=4,
  title="The Fragment Beneath The Floor",
  branchName="A Partial Archive",
  branchDesc="Where the valley floor has cracked and sunk over centuries, something built shows through the earth — not the sealed door's archive, but a broken piece of one, half-swallowed and still faintly answering.",
  desc="A partial archive fragment is uncovered beneath the eastern valley.",
  logTitle="What The Ground Did Not Quite Bury",
  logText="The ground gives a little where Riv sets her weight, and she goes still and then waves you over without a word. Under the broken turf, where the valley has slumped across long ages, there is a curve of made surface — pale, seamless, of a piece with the sealed door but smaller, older, broken. A fragment of an archive that was never finished, or was finished and then shattered, and either way left here to be slowly eaten by the world."..NL..NL.."It is not dead. When your shadow falls across it, faint lines wake along its surface and try to complete a pattern that has been missing most of itself for a Collapse and more. It shows you almost nothing — a few drifting glyphs, a sense of a much larger shape it once belonged to — and then subsides, as if even that small effort has cost it more than it had to spend."..NL..NL.."Riv crouches beside it, frowning. \"This isn't the main thing,\" she says, jerking her chin toward the sealed door. \"This is a piece that fell off something. Question is whether it's a piece worth gathering the others to look at — or whether it's just telling us the real answer's behind that door.\"",
  location="eastern_valley",
  choices={
    {title="\"Gather everyone. A fragment this old is worth all our eyes.\"", desc="Bring the company together over the fragment.", leadsTo="eastern_group_chamber", flag="rep_eap_gather", karma=5,
     recap="You gathered the whole company to study the broken archive fragment beneath the valley floor."},
    {title="\"It's pointing at the door. Let's answer the door instead.\"", desc="Take the fragment as a sign and go to the sealed door.", leadsTo="eastern_door_response", flag="rep_eap_to_door", karma=2, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="You read the fragment as pointing toward the sealed door, and chose to open the door itself."},
    {title="Press your hand to the fragment and let it read you", desc="Risk a closer touch to draw more from the broken piece.", leadsTo="rep_eap_touch", flag="rep_eap_touched", karma=1,
     recap="You pressed your hand to the broken fragment and let it try to read you in return."},
  },
}

-- Helper: a closer reading of the fragment, then routes onward.
S.rep_eap_touch = {
  id="rep_eap_touch", act=9, seq=2, lane=5,
  title="What The Fragment Remembers",
  branchName="Touching The Broken Piece",
  branchDesc="You set your bare hand against the pale, broken surface, and the fragment spends nearly the last of itself trying to tell you what it was.",
  desc="A closer reading of the fragment yields a fragile glimpse.",
  logTitle="An Index With Most Of Its Pages Gone",
  logText="You press your palm flat to the cool surface. The waking lines run up to meet your skin, and for a moment — just one — the fragment manages more than it should. You feel the shape it belonged to: not a vault of knowledge but an *index*, a thing built to point at other things. A finger, not a hand. And the finger was pointing, once, at a constellation of works scattered across the world — south, and hidden, and elsewhere — of which the sealed door's archive is only the nearest."..NL..NL.."Then it is spent. The lines dim and do not wake again, no matter how long you hold there. Whatever else this fragment knew, it has given you the one true thing it had left: that the valley is not an end. It is a signpost, and signposts are only worth anything if you go where they point."..NL..NL.."You take your hand away. The choice has not changed, but it has grown larger.",
  location="eastern_valley",
  npc=nil,
  choices={
    {title="\"It's an index. The others need to see this — all of them.\"", desc="Bring the company together over what you learned.", leadsTo="eastern_group_chamber", flag="rep_eap_touch_gather", karma=5,
     recap="Having learned the fragment was an index to other works, you gathered everyone to see it."},
    {title="\"Then we start where it points — the door.\"", desc="Follow the signpost and open the sealed door.", leadsTo="eastern_door_response", flag="rep_eap_touch_door", karma=2, major=true,
     locksOut={"Leave The Valley For Now"}, lockFlag="rep_ed_decided",
     recap="Reading the fragment as a signpost, you chose to start where it pointed and open the sealed door."},
  },
}

-- =====================================================================
-- 5) ACT 10 — THE ARCHIVIST ACTIVATES A DORMANT MECHANISM
-- Tense dialogue at the First Archive. Leads to existing
-- "mechanism_chamber" or "archive_entrance".
-- =====================================================================

S.archivist_activation = {
  id="archivist_activation", act=10, seq=0, lane=3,
  title="The Archivist Wakes The Mechanism",
  branchName="The Dormant Mechanism Stirs",
  branchDesc="Deep in the First Archive, the Archivist stands before a thing that has not moved since before the Collapse, and tells you, with unusual quiet, that it is time to wake it.",
  desc="The Archivist prepares to activate a long-dormant mechanism in the First Archive.",
  logTitle="A Thing That Was Left Sleeping On Purpose",
  logText="The Archivist leads you to a part of the First Archive you have not been shown before — lower, colder, where the shelves give way to a single closed mechanism the size of a gatehouse, all seamless pale construction and long-stilled motion. The keeper of the First Archive stops before it and does not, for once, immediately begin to explain."..NL..NL.."\"I have known this was here since I took the keeping,\" the Archivist says. \"My predecessor knew. Hers before her. We were taught the same thing, each of us: that it sleeps on purpose, and that waking it is not a thing to do out of curiosity.\" A dry, careful pause. \"You have mended the threads. You have walked to the eastern valley and back. You go now toward the archives the Architects scattered. And this mechanism was built, I have always believed, to be woken by exactly someone like you, at exactly such a moment. It indexes. It points. It will tell us where the other works are — and it will tell them, perhaps, where we are.\""..NL..NL.."The Archivist's hand hovers over the waking-place. \"I will not turn it without your word. Once it wakes, it does not sleep again. Say whether I wake it here and now, in the deep — or whether we step back to the entrance, into the light, and decide in air that has seen the sun.\"",
  location="first_archive",
  npc="Archivist",
  choices={
    {title="\"Wake it. We need to know where the others are.\"", desc="Give the word; let the Archivist activate the mechanism now.", leadsTo="rep_aa_wake", flag="rep_aa_said_wake", karma=2, major=true,
     locksOut={"Withdraw To The Entrance"}, lockFlag="rep_aa_decided",
     recap="You gave the Archivist the word to wake the dormant mechanism in the deep of the First Archive."},
    {title="\"Wait. What does it cost — and what does it tell, that shouldn't be told?\"", desc="Press the Archivist on the danger before committing.", leadsTo="rep_aa_cost", flag="rep_aa_asked_cost", karma=3,
     recap="Before deciding, you pressed the Archivist on what waking the mechanism would cost and reveal."},
    {title="\"Not in the dark. We step back to the entrance first.\"", desc="Withdraw to the archive entrance and decide in the light.", leadsTo="archive_entrance", flag="rep_aa_withdraw", karma=4, major=true,
     locksOut={"Wake It In The Deep"}, lockFlag="rep_aa_decided",
     recap="You chose not to wake the mechanism in the dark, withdrawing to the archive entrance to decide in the light."},
  },
}

-- Helper: the Archivist names the cost; tense beat; routes onward.
S.rep_aa_cost = {
  id="rep_aa_cost", act=10, seq=1, lane=1,
  title="What It Costs To Wake",
  branchName="The Price Of The Index",
  branchDesc="Asked plainly, the Archivist sets down the keeper's careful manners and tells you exactly what the mechanism takes, and what it gives away.",
  desc="The Archivist names the true cost of waking the mechanism.",
  logTitle="A Door That Opens Both Ways",
  logText="The Archivist lowers the hovering hand and meets your eyes. \"You ask the right question, which is more than most who come this far. So: the cost.\""..NL..NL.."\"It draws power to wake — Qi, and worse, the Archive's own long-stored stillness, which we will not get back. That is the small price. Here is the large one.\" The keeper's voice drops. \"It is an index. To find the other works, it must reach toward them. And a thing that reaches can be felt reaching. The Ironwood sect has been hunting exactly this — a way to find what the Architects scattered, so they may unmake it. The moment we wake this, we light a candle in a dark house. We will be able to see the other archives. Anyone watching for such a candle will, in the same instant, be able to see us.\""..NL..NL.."A long silence in the cold. \"I have carried this secret a lifetime so that the candle would never be lit by the wrong hand. If it is to be lit by yours, I would have you light it knowing the whole house turns to look. Now — your word. Wake it here, or carry the question up to the entrance and the daylight.\"",
  location="first_archive",
  npc="Archivist",
  choices={
    {title="\"Light the candle. Better us holding it than Ironwood.\"", desc="Accept the cost; wake the mechanism now.", leadsTo="rep_aa_wake", flag="rep_aa_cost_wake", karma=2, major=true,
     locksOut={"Withdraw To The Entrance"}, lockFlag="rep_aa_decided",
     recap="Knowing it would reveal you to Ironwood, you chose to wake the mechanism rather than let the enemy find the works first."},
    {title="\"Then not down here, blind. Back to the entrance.\"", desc="Carry the decision up into the light.", leadsTo="archive_entrance", flag="rep_aa_cost_withdraw", karma=4, major=true,
     locksOut={"Wake It In The Deep"}, lockFlag="rep_aa_decided",
     recap="Weighing the cost, you refused to wake it blind in the deep and withdrew to the entrance to decide."},
  },
}

S.rep_aa_wake = {
  id="rep_aa_wake", act=10, seq=2, lane=2,
  title="It Wakes In The Deep",
  branchName="Wake It In The Deep",
  branchDesc="The Archivist lays a hand to the waking-place, and the thing that has slept since before the Collapse opens its long attention upon the world — and reaches.",
  desc="The mechanism activates; its reach opens toward the scattered works.",
  logTitle="The Candle, Lit",
  logText="The Archivist lays one hand flat to the pale surface and says something old under their breath, and the mechanism wakes. It does not roar. It *attends* — a vast, cold, patient attention coming awake all at once, and you feel the Archive's long-stored stillness pour out of the air around you and into it, spent and unrecoverable, exactly as you were told."..NL..NL.."Then it reaches. You feel the reaching the way Bai Feng must feel everything, a pressure stretching outward through the world in directions that have no names down here in the dark — south, and hidden, and elsewhere — finding, one by one, the places the Architects left their other works. The map of them assembles in the waking mechanism's regard, and somewhere far off, you are certain, a candle has just been seen to flare in a dark house, and other eyes have turned toward it."..NL..NL.."The Archivist exhales, a lifetime's secret finally and irrevocably spent. \"It is done,\" the keeper says quietly. \"It cannot be undone. Come — the chamber where it shows what it has found is just ahead. Let us see what we have woken, and how little time it has bought us.\"",
  location="first_archive",
  nextStep="mechanism_chamber",
}

M.STEPS = S
return M
