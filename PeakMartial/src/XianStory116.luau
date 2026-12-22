-- XianStory116: Act 16 — The Southward Thread (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE: ENTRY
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_entry = {
  id="a16_entry", act=16, seq=0, lane=3,
  title="A String Plucked",
  branchName="The Southward Lean",
  branchDesc="The rebuilt world hums with nine threads — and one harmonic leans south, as if something far away has begun to answer.",
  desc="Xian feels the new weave tug toward the southern kingdoms.",
  logTitle="The Ninth Harmonic Leans",
  logText="The world you helped reweave is quiet now, the way a wound is quiet once it has closed. Nine threads instead of eight, and the north sleeps under them like a child under a heavier blanket. You had let yourself believe the work was finished."..NL..NL.."It is not. Standing on the terraced hill above the temple, you feel it before Xian speaks — a faint, directional pull in the new weave, a lean, the way a plucked string leans toward the one beside it that shares its note. South. Always south, past the edge of every map you have walked."..NL..NL.."\"You feel that,\" Xian says. It is not a question. The guide who pulled you out of your old, ordinary life looks south too, and for the first time since you have known it, Xian looks like someone who has remembered an old debt. \"Something down there is humming back. I did not think it still could.\"",
  location="lanqiao_river_town",
  nextStep="a16_hub",
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- HUB: LANQIAO RIVER-TOWN
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_hub = {
  id="a16_hub", act=16, seq=1, lane=3,
  title="Lanqiao River-Town",
  branchName="The Last Familiar Threshold",
  branchDesc="Lanqiao is the final town that still feels like the healed north — bridge, temple, and ferry-docks, with the mortal kingdoms waiting downriver.",
  desc="The last familiar town before the mortal kingdoms. Rest, gather, and decide how you leave.",
  logTitle="The Town at the Bend",
  logText="Lanqiao sits where the river bends and slows, a town of grey-tiled roofs and a single arching stone bridge that gives the place its name. Pilgrims used to cross here on their way to the temple; now they cross the other way, drawn by rumor toward whatever the south is doing. The water smells of silt and cooking-smoke and, very faintly, of the new weave — a clean, ringing scent, like rain on hot iron."..NL..NL.."This is the last threshold that still belongs to the world you mended. Beyond the docks the river runs down into mortal kingdoms that never heard of Architects or Threads, where your name means nothing and your debts have not yet been written. You can linger here a while. You should. Once you take the ferry south, the north becomes a place you remember rather than a place you can reach."..NL..NL.."Shan keeps the temple records up the hill. Bai Feng has not slept; she sits by the water with her hands open, listening to the lean. Xian waits at the bridge-rail, restless as river-fog. The choice of how you leave is yours, and it is not a small one.",
  location="lanqiao_river_town",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a16_loop_cultivate", title="Cultivate by the slow water", desc="Draw on the clean new weave where the river bends", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 8, cap) end},
    {id="a16_loop_ferry_coin", title="Work the ferry-landing", desc="Haul cargo and tally manifests for the boatmen", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Find Xian at the bridge-rail", desc="Ask the guide what it was never shown", leadsTo="a16_xian_talk", flag="a16_went_to_xian",
     recap="You pressed Xian at the bridge about the works it had hidden from you."},
    {title="Climb to the temple and find Shan", desc="The records — do they leave, or stay sealed?", leadsTo="a16_shan_records", flag="a16_went_to_shan",
     recap="You climbed to the temple to face the question of the records with Shan."},
    {title="Walk down to the Ninefold Ferry docks", desc="See what hulls run south, and who runs them", leadsTo="a16_docks", flag="a16_went_to_docks",
     recap="You went down to the ferry docks to learn what ran south, and who owned it."},
    {title="Sit with Bai Feng by the water", desc="She is listening to the lean already", leadsTo="a16_baifeng_water", flag="a16_went_to_baifeng",
     recap="You sat with Bai Feng by the water as she listened, unbidden, to the southern lean."},
    {title="Leave Lanqiao and commit to the road south", desc="Take whatever you have chosen and go", leadsTo="a16_departure", flag="a16_ready_to_leave", major=true, lockFlag="a16_left",
     recap="You decided you were done lingering, and committed to leaving Lanqiao for the south."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- DIALOGUE: XIAN AT THE BRIDGE
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_xian_talk = {
  id="a16_xian_talk", act=16, seq=2, lane=3,
  title="Works Never Shown",
  branchName="The Guide's Confession",
  branchDesc="Xian admits the Architects left more than you were ever told — and that the guide knew, and kept silent.",
  desc="Xian, restless at the bridge, confesses there are works you were never shown.",
  logTitle="At the Bridge-Rail",
  logText="Xian does not look at you when you come to the rail. The fog moves on the water below, and the guide watches it the way other people watch fire."..NL..NL.."\"When I brought you here,\" Xian says, \"I showed you what I thought you needed. The Collapse. The Threads. The Throne. I let you believe the First Archive was the only one because — \" a pause, rare for Xian, who is usually so sure — \"because I did not want you to look south. The Architects built more than they confessed to, even to me. There is a Second Archive, far down past the mortal kingdoms. And there is talk, old talk, of a Third that no one can find. The lean you feel is the Second, waking to the world you just remade. It feels you, the way a sleeper feels a hand on the door.\"",
  location="lanqiao_river_town",
  npc="Xian",
  choices={
    {title="\"You kept this from me. Why should I trust the rest?\"", desc="Demand the whole shape of what was hidden", leadsTo="a16_xian_why", flag="a16_xian_pressed", karma=-4,
     recap="You confronted Xian for hiding the southern works, and refused to simply trust what came next."},
    {title="\"Then we go and we look. That's what I'm for.\"", desc="Accept the road without flinching", leadsTo="a16_xian_resolve", flag="a16_xian_accept", karma=4,
     recap="You accepted the southern road without recrimination — looking is what you came here to do."},
    {title="\"What did the Architects want the Archives to be?\"", desc="Press the deeper question", leadsTo="a16_xian_intent", flag="a16_asked_intent", karma=2,
     recap="You asked Xian what the Architects had truly intended the Archives to be."},
  },
}

S.a16_xian_why = {
  id="a16_xian_why", act=16, seq=3, lane=2,
  title="The Shape of the Silence",
  branchName="What Was Withheld",
  branchDesc="Xian lays out, without excuse, exactly how much was kept from you and why fear made the choice.",
  desc="Xian explains the withholding — not as defense, but as confession.",
  logTitle="No Excuse, Only Reasons",
  logText="\"You shouldn't trust the rest,\" Xian says simply. \"Not blindly. I won't ask you to.\" The guide finally turns. \"I withheld it because the last person I guided toward the Archives did not come back the same, and I told myself a smaller truth was a kindness. It wasn't. It was fear wearing the mask of mercy. The Architects taught me that mask. They wore it themselves.\""..NL..NL.."The fog thins. Downriver, lanterns are coming on in towns you have never seen. \"So here is the whole shape of it,\" Xian says. \"I do not know what the Second Archive is for. I do not know if finding it heals anything or breaks something that was holding. I only know it is calling, and that you are the one thing in this world strong enough to answer it without being unmade. That is all I have. It is the truth this time.\"",
  location="lanqiao_river_town",
  choices={
    {title="\"Good. The truth is heavier than the kindness was.\"", desc="Accept the burden of knowing", leadsTo="a16_hub", flag="a16_carried_truth", karma=3,
     recap="You told Xian you preferred the heavy truth to the light kindness, and carried it back into the town."},
    {title="Ask, instead, what the Architects wanted", desc="Turn from blame to the deeper question", leadsTo="a16_xian_intent", flag="a16_asked_intent_b",
     gate=function(G) return G.flags and not G.flags.a16_asked_intent end,
     recap="Setting blame aside, you turned to ask what the Architects had truly intended."},
  },
}

S.a16_xian_resolve = {
  id="a16_xian_resolve", act=16, seq=3, lane=3,
  title="That's What I'm For",
  branchName="The Easy Yes",
  branchDesc="You take the road without recrimination, and Xian is unexpectedly steadied by your plainness.",
  desc="You accept the road; Xian steadies, and warns of the cost of leaving home unfinished.",
  logTitle="Plainness as Mercy",
  logText="Something in Xian loosens — relief, maybe, or the particular gratitude of the guilty toward the forgiving. \"That,\" the guide says, \"is more than I deserved.\""..NL..NL.."\"But hear the cost,\" Xian adds, because Xian is constitutionally unable to leave a comfort un-complicated. \"You are about to leave a home that is healed but not finished. The north sleeps under nine threads, and a sleeping thing can be disturbed. When you go south, you take your attention with you — and attention is a kind of holding. Some part of what you mended here will have to hold itself while you are gone. Lanqiao knows this. That is why the temple debates whether to seal its doors. Decide well how you leave. The manner of a departure is not nothing.\"",
  location="lanqiao_river_town",
  choices={
    {title="Return to the town and weigh how to leave", desc="Back to Lanqiao", leadsTo="a16_hub", flag="a16_xian_resolve_done",
     recap="You took Xian's warning back into the town to weigh the manner of your leaving."},
  },
}

S.a16_xian_intent = {
  id="a16_xian_intent", act=16, seq=3, lane=2,
  title="Mercy, Control, or a Test",
  branchName="The Architects' Question",
  branchDesc="Xian offers the three readings of the Architects that the whole arc will turn on — and admits it does not know which is true.",
  desc="Xian names the three possible intents behind the Archives, and chooses none.",
  logTitle="Three Readings of the Dead",
  logText="\"I have had eleven lifetimes to wonder,\" Xian says, \"and I have three answers, and I believe a different one on different mornings.\""..NL..NL.."\"Mercy: the Archives are a gift, a record left so that whoever inherited the ruin could learn to mend it — as you did. Control: they are not a gift but a leash, formations that keep reality docile, and the lean you feel is the leash pulling its slack out of the south. Or a test: the Architects could not decide whether the world deserved to continue, so they left the question to whoever came after, and the Archives are the examination room.\""..NL..NL.."Xian shrugs, and the gesture is very old. \"Mercy, control, or a test. I have stopped pretending I know. But you will go south and you will open a door, and on the other side of that door the question stops being abstract. Be ready for it to cost you an opinion you were fond of.\"",
  location="lanqiao_river_town",
  choices={
    {title="\"I'll judge it when I see it. Not before.\"", desc="Refuse a premature verdict", leadsTo="a16_hub", flag="a16_reserved_judgment", karma=3,
     recap="You refused to judge the Architects before seeing their work with your own eyes."},
    {title="\"If it's a leash, I'll cut it.\"", desc="Stake out a hard stance early", leadsTo="a16_hub", flag="a16_vowed_cut", karma=-2,
     recap="You vowed, perhaps rashly, that if the Archives were a leash you would cut them."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- DIALOGUE: SHAN AND THE RECORDS (branch hub for Carry vs Seal)
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_shan_records = {
  id="a16_shan_records", act=16, seq=2, lane=2,
  title="The Temple Records",
  branchName="Shan's Dilemma",
  branchDesc="Shan keeps the only first-hand records of the Collapse. To carry them south is to risk them; to seal them is to leave them mute.",
  desc="Shan must decide whether the temple's Collapse records leave with you or stay sealed.",
  logTitle="The Keeper's Shelves",
  logText="The temple's record-room smells of old paper and beeswax. Shan moves among the shelves the way a shepherd moves among sheep, touching a spine here, straightening a case there. These are not copies. They are the first-hand accounts — survivors' testimonies of the Collapse, taken down generation by generation, the closest thing this world has to a memory of the wound that nearly killed it."..NL..NL.."\"I have heard the debate in the town,\" Shan says without turning. \"Seal the temple. Wall the shrines. Keep the healed north safe from the southern lean.\" He sets down a scroll-case very gently. \"And I have heard the other voice — that knowledge sealed away is knowledge half-dead, and that whatever you find in the south, you will understand it better with these in your hands.\""..NL..NL.."He looks at you at last, and his gentleness has an edge of real fear in it. \"I have kept these all my life. I do not know whether keeping them means holding them here, or carrying them to where they are needed. Help me decide. I find I cannot do it alone.\"",
  location="lanqiao_river_town",
  npc="Shan",
  choices={
    {title="\"Bring them. The south will mean nothing without them.\"", desc="Persuade Shan to carry the living archive", leadsTo="a16_carry_records", flag="a16_persuade_carry", karma=3, major=true,
     locksOut={"Seal the Temple Behind You"}, lockFlag="a16_records_leave",
     recap="You persuaded Shan that the records had to travel south, even at the risk of losing them."},
    {title="\"Seal them. Let the north keep its memory safe.\"", desc="Protect the records and the town", leadsTo="a16_seal_temple", flag="a16_choose_seal", karma=6, major=true,
     locksOut={"Carry the Records South"}, lockFlag="a16_records_stay",
     recap="You urged Shan to seal the records here, keeping the healed north's memory safe behind walls."},
    {title="\"What do you fear more — losing them, or losing what they could tell us?\"", desc="Make Shan name his fear before choosing", leadsTo="a16_shan_fear", flag="a16_asked_shan_fear", karma=2,
     recap="Before deciding, you made Shan name which loss he feared more."},
  },
}

S.a16_shan_fear = {
  id="a16_shan_fear", act=16, seq=3, lane=2,
  title="Which Loss",
  branchName="The Keeper Names His Fear",
  branchDesc="Pressed, Shan admits the records are not really paper to him — they are the dead, and he is afraid of being the man who lost them either way.",
  desc="Shan confesses what the records truly are to him before the choice is made.",
  logTitle="Not Paper",
  logText="Shan is quiet for a long time. A bird moves in the rafters."..NL..NL.."\"They are not paper to me,\" he says finally. \"Each of these is a person who sat where you are sitting and told a monk what they had survived, so that it would not be forgotten. I am afraid that if I carry them and lose them to a river or a fire or the Ironwood sect, I will have murdered them a second time. And I am afraid that if I seal them and go south blind, and you fail for want of what these could have told you, I will have murdered the living to keep faith with the dead.\""..NL..NL.."He almost smiles. \"You see why I could not choose alone. There is no choice here that is only kind. There is only the loss I can bear to be responsible for. So tell me plainly which one you would have me carry, and I will carry it.\"",
  location="lanqiao_river_town",
  npc="Shan",
  choices={
    {title="\"Carry them. The dead would rather be useful than safe.\"", desc="Choose the living archive", leadsTo="a16_carry_records", flag="a16_persuade_carry_b", karma=4, major=true,
     locksOut={"Seal the Temple Behind You"}, lockFlag="a16_records_leave",
     gate=function(G) return G.flags and not G.flags.a16_records_stay end,
     recap="You told Shan the dead would rather be useful than safe, and chose to carry the records south."},
    {title="\"Seal them. Some faith is keeping, not spending.\"", desc="Choose the sealed memory", leadsTo="a16_seal_temple", flag="a16_choose_seal_b", karma=6, major=true,
     locksOut={"Carry the Records South"}, lockFlag="a16_records_stay",
     gate=function(G) return G.flags and not G.flags.a16_records_leave end,
     recap="You told Shan some faith is in the keeping, not the spending, and chose to seal the records."},
  },
}

-- ── BRANCH 1: CARRY THE RECORDS SOUTH (curiosity) ────────────────────────
S.a16_carry_records = {
  id="a16_carry_records", act=16, seq=5, lane=2,
  title="The Living Archive",
  branchName="Carry the Records South",
  branchDesc="Shan packs the first-hand Collapse records to travel with you — a living archive on the road, and an irreplaceable thing now exposed to every danger between here and the south.",
  desc="Shan brings the temple's Collapse records on the road, gaining knowledge but risking the irreplaceable.",
  logTitle="What Cannot Be Copied",
  logText="It takes Shan the better part of a day to choose what comes. He cannot bring everything; the cases would fill a barge. He selects the oldest testimonies, the ones taken closest to the Collapse, wrapping each in oilcloth and laying them in two stout chests that he will not let out of his sight. By the end his hands are shaking, not from effort but from the enormity of having decided."..NL..NL.."\"Then it is done,\" he says. \"They travel.\" He rests a palm flat on the lid of a chest. \"Understand what we are carrying. There is no second set of these. If a smuggler tips a hull, if the Ironwood sect learns what these are, if I am simply careless on a wet deck — the memory of the Collapse loses its only first voice. We will know more in the south than any other living soul. And we will be the easiest thing in the world to rob.\""..NL..NL.."But there is a light in him now too — the keeper's old, suppressed hunger to see his records matter. Whatever waits in the Second Archive, you will read it with the dead at your shoulder.",
  location="lanqiao_river_town",
  choices={
    {title="Return to Lanqiao to finish preparing", desc="Back to the hub with the records in hand", leadsTo="a16_hub", flag="a16_carry_done",
     recap="With the living archive packed, you returned to Lanqiao to finish preparing for the road."},
  },
}

-- ── BRANCH 2: SEAL THE TEMPLE BEHIND YOU (compassion) ───────────────────
S.a16_seal_temple = {
  id="a16_seal_temple", act=16, seq=5, lane=1,
  title="Wall the Shrines",
  branchName="Seal the Temple Behind You",
  branchDesc="You help Lanqiao wall up its shrines and seal the records against the southern lean — the healed north stays protected, but your own start is slowed and your hands come away raw.",
  desc="You help the town seal its shrines against the lean, protecting home but slowing your departure.",
  logTitle="Stone Against the Pull",
  logText="Sealing a temple is not a metaphor; it is labor. You spend two days at it with the townsfolk and the monks — fitting cut stone across the shrine-mouths, threading binding-talismans into the mortar, teaching Bai Feng's hard-won knowledge of the weave to a mason who has never heard the word formation but understands a true line when he sees one."..NL..NL.."The point, Shan explains as you work, is not to hide the records from thieves but to anchor them against the lean. \"The southern pull will tug at the weave here while your attention is gone,\" he says. \"If the shrines are sealed and bound, they hold themselves. The north stays asleep and safe. We are building a house that does not need its master home.\""..NL..NL.."When the last stone goes in, the lean in the local weave gutters and steadies, like a candle taken out of a draught. The town breathes easier. But you have lost two days you might have spent on the river, and your hands are raw, and you will go south knowing that the work you leave behind is finished — which is its own strange grief. Some part of you wanted an excuse to come back.",
  location="lanqiao_river_town",
  choices={
    {title="Return to Lanqiao, the shrines sealed", desc="Back to the hub, home secured behind you", leadsTo="a16_hub", flag="a16_seal_done",
     recap="With the shrines sealed and the north secured behind you, you returned, hands raw, to the hub."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: NINEFOLD FERRY DOCKS (branch hub for Charter)
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_docks = {
  id="a16_docks", act=16, seq=2, lane=4,
  title="Ninefold Ferry Docks",
  branchName="The Hulls Going South",
  branchDesc="The docks run honest barges and one fast smuggler's hull — and the smuggler is taking on a kind of passenger no honest captain would.",
  desc="At the docks you find honest barges, and a smuggler's fast hull whose price is a debt.",
  logTitle="Boatmen and Smugglers",
  logText="The Ninefold Ferry docks are named for the nine landings that once served the pilgrim trade; six stand empty now, their boards silvered. The honest barges run slow and certain, poling down the river with cargo and the occasional bewildered traveler, taking a tenday to reach the first mortal kingdom."..NL..NL.."And then there is the other hull. It sits low and lean at the furthest landing, black-pitched and rigged for speed, and its captain — a narrow woman named Jeo who does not give a sect or a surname — watches you approach with the flat attention of someone pricing a coat. \"You're the one from up the mountain,\" she says. \"The weave-mender. Word runs faster than my boat.\" She tilts her head south. \"I can have you at the kingdoms in three days. Not ten. Three. But I don't take spirit stones from people like you.\" Her smile has no warmth in it. \"I take favors. Owed forward. You'd arrive fast and arrive owing — to people you haven't met yet, for a thing they'll name later.\"",
  location="ninefold_ferry_docks",
  choices={
    {title="\"What kind of favor, named later, by whom?\"", desc="Try to learn the shape of the debt", leadsTo="a16_jeo_terms", flag="a16_asked_jeo", karma=0,
     recap="You pressed the smuggler Jeo on exactly what debt you would be taking on."},
    {title="Empty your Spirit Stones to force a clean price", desc="Charter the fast hull outright — no favors", leadsTo="a16_charter_hull", flag="a16_force_charter", karma=-3, major=true,
     locksOut={"Seal the Temple Behind You"}, lockFlag="a16_chartered",
     recap="You emptied your Spirit Stones to force a clean charter of the fast hull, refusing to owe favors."},
    {title="Walk the old pilgrim road instead, on foot", desc="Leave the docks and scout the land route", leadsTo="a16_pilgrim_road", flag="a16_to_road",
     recap="You turned from the boats to scout the old pilgrim road and travel south overland."},
    {title="Return up to the town", desc="Back to the hub to think", leadsTo="a16_hub", flag="a16_docks_return",
     recap="You left the docks and climbed back to town to weigh your options."},
  },
}

S.a16_jeo_terms = {
  id="a16_jeo_terms", act=16, seq=3, lane=5,
  title="Owed Forward",
  branchName="The Smuggler's Terms",
  branchDesc="Jeo explains that her speed is bought with a debt to people downriver she won't name — and that this is precisely why it is fast.",
  desc="Jeo lays out the nature of an unnamed, forward-owed debt.",
  logTitle="A Price With No Number",
  logText="Jeo coils a line as she talks, never looking up. \"Honest boats are slow because honest boats stop. Customs landings. Toll-shrines. Questions. My boat doesn't stop, because the people who'd stop me are owed by the people I work for, and a debt is a quieter passport than a coin.\""..NL..NL.."\"So here's the truth of it,\" she says. \"You ride with me, you become one of those owings. Somewhere south there's a house — a family, a syndicate, call it what you like — and one day they send word: the weave-mender owes us a turn. Might be small. Might be the kind of thing that costs you a piece of who you thought you were. I don't know what they'll ask. That's the point. You'd be buying three days with a blank you let someone else fill in.\""..NL..NL.."She finally looks up. \"Most people like you can't stomach it. You like your debts written down. But you're in a hurry, aren't you? You can feel the south pulling. So.\"",
  location="ninefold_ferry_docks",
  choices={
    {title="\"Done. I'll owe the blank. Get me there in three days.\"", desc="Take the debt and the speed", leadsTo="a16_charter_hull", flag="a16_take_debt", karma=-5, major=true,
     locksOut={"Seal the Temple Behind You"}, lockFlag="a16_chartered",
     recap="You agreed to Jeo's blank debt in exchange for arriving south first — fast, and owing."},
    {title="\"No. I won't sign a blank. There are slower honest ways.\"", desc="Refuse the unnamed debt", leadsTo="a16_docks", flag="a16_refused_debt", karma=4,
     gate=function(G) return G.flags and not G.flags.a16_chartered end,
     recap="You refused to owe a blank debt to strangers, and turned back to find an honest way south."},
  },
}

-- ── BRANCH 3: CHARTER THE FASTEST HULL (ambition) ────────────────────────
S.a16_charter_hull = {
  id="a16_charter_hull", act=16, seq=5, lane=5,
  title="The Fast Black Hull",
  branchName="Charter the Fastest Hull",
  branchDesc="You commit to Jeo's smuggler-ferry. You will reach the mortal kingdoms first — and arrive already entangled with people whose claim on you is real and unread.",
  desc="You commit to the fast hull, reaching the kingdoms first but arriving owing a debt you don't yet understand.",
  logTitle="Three Days, Not Ten",
  logText="Whether you bought it with the last of your spirit stones or with a debt you let go unwritten, the bargain is the same in the end: the fast black hull is yours, and Jeo's narrow crew make ready to slip the last landing at dusk. The honest barges will not reach the kingdoms for a tenday. You will be there in three days, ahead of any word, ahead of the Ironwood sect, ahead — for once — of the lean itself."..NL..NL.."It does not feel like victory. It feels like stepping onto a bridge whose far end you cannot see. Bai Feng eyes the black pitch and the unmarked hull and says nothing, which from her is a paragraph. Xian only murmurs, \"Speed is never free. It is borrowed against a future you have not met,\" and steps aboard anyway."..NL..NL.."As the lines come loose and the current takes you, you feel Lanqiao slide away behind — the bridge, the temple, the slow safe water — and ahead, the south opens its mouth. You will arrive first. You will arrive owing. You are not yet sure which of those will matter more.",
  location="ninefold_ferry_docks",
  choices={
    {title="Return to Lanqiao to say what goodbyes you can", desc="Back to the hub before the dusk departure", leadsTo="a16_hub", flag="a16_charter_done",
     gate=function(G) return G.flags and not G.flags.a16_left end,
     recap="Hull chartered, you went back to Lanqiao to make what brief goodbyes you could before dusk."},
    {title="Cast off now and let the south have you", desc="Skip the goodbyes; commit to the river", leadsTo="a16_departure", flag="a16_castoff_now", karma=-2, major=true, lockFlag="a16_left",
     recap="You cast off at once aboard the fast hull, letting the river take you south without looking back."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: OLD PILGRIM ROAD (travel + Bai Feng branch entry)
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_pilgrim_road = {
  id="a16_pilgrim_road", act=16, seq=4, lane=4,
  title="The Old Pilgrim Road",
  branchName="The Road That Leans",
  branchDesc="The disused pilgrim road runs south out of town, and along it the lean is strongest — strong enough that a sensitive could read its exact bearing, if she dared.",
  desc="On the disused road south, the lean is strong enough to read — a temptation aimed at Bai Feng.",
  logTitle="Where the Pull Is Strongest",
  logText="The old pilgrim road climbs out of Lanqiao between dry terraces and then runs south along the ridge, unwalked for years, its flagstones heaved by root and frost. Pilgrims used to take this road to the temple; now it points the other way, toward whatever the south is becoming. You came up here to judge it as a land route — and it is a hard one, slow and exposed, days longer than the river."..NL..NL.."But that is not what stops you. Up here, away from the town's bound shrines, the lean in the weave is no longer faint. It is a steady, directional tension, like walking the length of a drawn bowstring. Bai Feng came with you without being asked. She has gone very still in the middle of the road, her eyes half-closed, her open hands turned toward the south."..NL..NL.."\"It's clearer here,\" she says quietly. \"I could read it. Not just that it leans — where it leans to. The exact bearing of the thing that's answering. I could fix the Second Archive on a map from this spot.\" She swallows. \"You should know that reading it is not free. A thing you read this closely tends to read you back.\"",
  location="old_pilgrim_road",
  npc="Bai Feng",
  choices={
    {title="\"Read it. We need the bearing more than we need you whole.\"", desc="Let Bai Feng trace the lean directly", leadsTo="a16_trace_lean", flag="a16_let_trace", karma=-4, major=true,
     locksOut={"Seal the Temple Behind You"}, lockFlag="a16_traced",
     recap="You asked Bai Feng to read the lean directly, accepting the hook it would sink into her for the bearing."},
    {title="\"Don't. We'll find the bearing another way.\"", desc="Refuse to risk her to the reading", leadsTo="a16_baifeng_spared", flag="a16_spared_baifeng", karma=6,
     recap="You refused to let Bai Feng read the lean, choosing to find the Archive's bearing some safer way."},
    {title="Walk the road's length to judge it as a route", desc="Assess the overland path itself", leadsTo="a16_road_scout", flag="a16_scouted_road", karma=1,
     recap="You set the reading aside and walked the pilgrim road to judge it as a way south."},
  },
}

S.a16_road_scout = {
  id="a16_road_scout", act=16, seq=5, lane=4,
  title="A Hard Way South",
  branchName="The Overland Verdict",
  branchDesc="You judge the pilgrim road honestly: it is slow, exposed, and beautiful, and it would cost you the lead — but it owes no one anything.",
  desc="You assess the land route — slow and exposed, but free of debt and beholden to no one.",
  logTitle="Slow, and Owing Nothing",
  logText="You walk a good mile of it, reading the land the way Riv taught you — where it would funnel an ambush, where water could be found, how many days of this it would take to reach the first kingdom. The answer is: many. The road is slow and brutally exposed along the ridges, and the Ironwood sect, if they wanted, could pick a party off it at leisure. You would arrive last, footsore, and weeks behind the river-traffic."..NL..NL.."And yet. The road owes nothing to any smuggler. It asks no favor and signs no blank debt. It is only distance and effort, honest and dumb. Standing in the wind with the south laid out below you, dry kingdom after dry kingdom fading into haze, you understand the real choice of this whole town: not which path is safest, but which cost you are willing to carry — time, or debt, or the irreplaceable, or a friend's wholeness."..NL..NL.."You file the road away as a true option and turn back. The decision is not made up here. It is made down at the water, where the boats are.",
  location="old_pilgrim_road",
  choices={
    {title="Return to Lanqiao to choose your way", desc="Back to the hub", leadsTo="a16_hub", flag="a16_road_scout_done",
     recap="You filed the overland road as a real but costly option and returned to the hub to choose."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- DIALOGUE: BAI FENG BY THE WATER
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_baifeng_water = {
  id="a16_baifeng_water", act=16, seq=2, lane=4,
  title="Listening Already",
  branchName="The Sensitive by the River",
  branchDesc="Bai Feng has not slept; the lean reaches her even through the town's shrines, and she is afraid of how much she already wants to listen.",
  desc="Bai Feng, sleepless, confesses how strongly the southern lean already calls her.",
  logTitle="Hands Open to the South",
  logText="Bai Feng sits on the lowest step of the river-stair with her hands open in her lap, palms up, the way you have seen her sit when she is reading a formation. Except there is no formation here, only the river and the new weave and the lean threaded through it."..NL..NL.."\"I can't not hear it,\" she says before you have sat down. \"In the throne-deeps I learned to keep things out. Walls. I built good walls. But this isn't pushing at the walls. It's — \" she searches \" — it's calling from inside the room. Like it was always in here and only now started speaking.\" Her hands curl slightly. \"The worst part is that I want to answer it. That's how these things take you. Not by force. By offering you the one thing you most want to understand.\""..NL..NL.."She looks up at you, haunted and clear-eyed at once. \"On the old road south the pull is stronger. If you take me up there, I could read it true — and that's exactly why you shouldn't. Or should. I genuinely don't know which of us I'm warning.\"",
  location="lanqiao_river_town",
  npc="Bai Feng",
  choices={
    {title="\"Then we use it — carefully. Show me the road.\"", desc="Toward the pilgrim road and the reading", leadsTo="a16_pilgrim_road", flag="a16_bf_to_road", karma=-1,
     recap="You took Bai Feng's warning as an offer and headed for the road where the lean could be read."},
    {title="\"Build the wall back. I won't spend you for a map.\"", desc="Protect her from the lean", leadsTo="a16_baifeng_spared", flag="a16_bf_protect", karma=5,
     recap="You told Bai Feng to wall the lean back out — you would not spend her wholeness for a bearing."},
    {title="\"What does it feel like it wants?\"", desc="Ask what the thing in the south intends", leadsTo="a16_bf_wants", flag="a16_asked_bf_wants", karma=1,
     recap="You asked Bai Feng what the southern presence felt like it actually wanted."},
  },
}

S.a16_bf_wants = {
  id="a16_bf_wants", act=16, seq=3, lane=4,
  title="What It Wants",
  branchName="The Shape of the Calling",
  branchDesc="Bai Feng describes the lean's intent as best she can feel it — not hostile, not kind, but patient, and terribly interested in being understood.",
  desc="Bai Feng tries to put words to what the southern presence seems to want.",
  logTitle="Patient, and Interested",
  logText="Bai Feng closes her eyes again, and you watch her reach for it the careful way, just to the edge."..NL..NL.."\"It isn't angry,\" she says slowly. \"People always think these old things are angry. It isn't. It's — interested. Patient the way a mountain is patient. I think it has been waiting a very long time to be understood, and when you mended the weave you made the world able to understand it again, and now it can finally — reach.\" She shivers. \"That's what frightens me. Not malice. Wanting. It wants to be known so badly that being known by it might not leave room for being anything else.\""..NL..NL.."She opens her eyes. \"Whatever the Second Archive is, it is lonely, and it has been lonely since before the Collapse. I don't know if that makes it safer or far, far worse.\"",
  location="lanqiao_river_town",
  choices={
    {title="\"Lonely things can be reasoned with. We go to it.\"", desc="Take her reading as cause for hope", leadsTo="a16_hub", flag="a16_hope_lonely", karma=2,
     recap="You chose to read the Archive's loneliness as something that could be reasoned with."},
    {title="\"Then we don't let it know us first. Guard yourself.\"", desc="Treat the wanting as the danger", leadsTo="a16_baifeng_spared", flag="a16_guard_first", karma=3,
     gate=function(G) return G.flags and not G.flags.a16_traced end,
     recap="You treated the Archive's hunger to be known as the real danger, and told Bai Feng to guard herself."},
  },
}

-- ── BRANCH 4: TRACE THE LEAN YOURSELF (curiosity) ────────────────────────
S.a16_trace_lean = {
  id="a16_trace_lean", act=16, seq=6, lane=2,
  title="The First Hook",
  branchName="Trace the Lean Yourself",
  branchDesc="Bai Feng reads the ninth-harmonic to its source and fixes the Second Archive's bearing on the map — and the reading sinks its first quiet hook into her.",
  desc="Bai Feng reads the lean directly: you gain the Archive's true bearing, and it gets its first hook in her.",
  logTitle="Where It Leans To",
  logText="Bai Feng kneels in the middle of the old road and lets the wall down — not all at once, but like a woman lowering herself into cold water. You see the moment the lean takes hold of her attention: her breath catches, her open hands tremble, and her eyes track something across the southern sky that is not in the sky at all."..NL..NL.."\"South,\" she breathes, \"and west of south. Past three kingdoms — the river one, then the dry one, then a kingdom of salt. It's under water. Drowned. There's a city over it that doesn't know what it's standing on.\" Her voice steadies into something almost not her own. \"I can hold the bearing. I'll know it from anywhere now. It's written in me.\""..NL..NL.."That last sentence is the cost. When she finally surfaces and the wall comes back up, something has changed in her face — a faint, permanent tilt of attention toward the south, like a compass needle that will never again point quite true to anything else. She has the bearing. The bearing has a piece of her. \"It knows my name now,\" she says, trying to make it light and failing. \"Fair's fair. I know its bearing. We just have to reach it before it gets bored of being patient.\"",
  location="old_pilgrim_road",
  choices={
    {title="\"I'm sorry. You won't carry this alone.\"", desc="Promise to share the weight of what she took on", leadsTo="a16_baifeng_after", flag="a16_promise_share", karma=4,
     recap="You apologized to Bai Feng for the hook and swore she would not carry the reading's cost alone."},
    {title="\"Good. Now we have a destination. Back to town.\"", desc="Take the bearing and move on, cost noted", leadsTo="a16_hub", flag="a16_took_bearing", karma=-3,
     gate=function(G) return G.flags and not G.flags.a16_left end,
     recap="You took the hard-won bearing and pressed on, leaving the cost to Bai Feng to bear."},
  },
}

S.a16_baifeng_after = {
  id="a16_baifeng_after", act=16, seq=7, lane=2,
  title="A Piece of Her",
  branchName="The Weight Shared",
  branchDesc="In the aftermath of the reading, you and Bai Feng make a quiet pact about the hook in her — naming it so it cannot grow in the dark.",
  desc="You and Bai Feng make a pact to name and watch the hook the reading left in her.",
  logTitle="Named, So It Cannot Hide",
  logText="You sit with her on the cold flagstones until her breathing is wholly her own again. The south still tugs at her — you can see it in the way her gaze keeps drifting — but it is no longer pulling her under."..NL..NL.."\"Tell me when it gets louder,\" you say. \"Every time. Even when it's embarrassing. Even when it sounds like your own idea.\" She nods, and you both understand the bargain: a hook hidden grows; a hook named can be watched. It is not a cure. It is the only protection you can actually offer — to be a second pair of eyes on her own mind."..NL..NL.."\"It's strange,\" Bai Feng says as you start back down toward the lights of Lanqiao. \"I'm afraid of it, and I've never wanted to reach a place so much in my life. I can't tell anymore where the wanting stops being mine.\" She manages a real smile, small and tired. \"That's the job now, isn't it. You watch me. I'll watch the bearing. And we go south together before the thing that's calling decides patience was a mistake.\"",
  location="lanqiao_river_town",
  choices={
    {title="Return to Lanqiao with the bearing and the pact", desc="Back to the hub", leadsTo="a16_hub", flag="a16_bf_after_done",
     recap="You and Bai Feng returned to Lanqiao bound by a pact to watch the hook, the bearing now yours."},
  },
}

S.a16_baifeng_spared = {
  id="a16_baifeng_spared", act=16, seq=5, lane=4,
  title="The Wall Held",
  branchName="A Friend Kept Whole",
  branchDesc="You refuse to let the lean read Bai Feng. You lose the precise bearing for now, but she comes off the road herself, and that mattered more.",
  desc="You spare Bai Feng the reading — losing the exact bearing, keeping her whole.",
  logTitle="Compass Pointing Home",
  logText="\"Build the wall back,\" you tell her, and you stay with her while she does it — talking about nothing, about the temple cats, about the slow water, anything to give her attention somewhere to be that is not the south. Slowly, the strain leaves her face. The lean is still there, faint and patient, but it is outside her again, on the far side of a door she has shut."..NL..NL.."\"We don't have the exact bearing,\" she admits, almost guilty. \"Only that it's south and far. We'll have to find the Second Archive the slow way, with maps and rumor and Shan's records and our own two feet.\""..NL..NL.."\"Then that's how we'll find it,\" you say, and she lets out a breath she seems to have been holding for days. Whatever the south is, you will go to it with Bai Feng beside you as herself — not as a needle dragged half out of true. It is a slower start. It may cost you in the kingdoms, where every day of lead matters. But she is whole, and on the long road south you suspect that will turn out to have been the wise economy, not the soft one.",
  location="lanqiao_river_town",
  choices={
    {title="Return to Lanqiao, the bearing unread", desc="Back to the hub, your friend intact", leadsTo="a16_hub", flag="a16_spared_done",
     recap="You returned with Bai Feng whole and the bearing unread, trusting the slow way to find the Archive."},
  },
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- CONVERGENCE: DEPARTURE
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_departure = {
  id="a16_departure", act=16, seq=8, lane=3,
  title="Casting Off",
  branchName="Leaving the Healed North",
  branchDesc="However you have chosen to leave, the moment of departure is the same: Lanqiao at your back, the mortal kingdoms ahead, and the lean drawing you on.",
  desc="You leave Lanqiao — by whatever means and at whatever cost you chose — and turn south.",
  logTitle="The Threshold Crossed",
  logText="There is a particular silence to leaving a place you have saved. The town does not cheer. A few people lift a hand from a doorway; a monk rings the temple bell once, low, the way it is rung for travelers and the dead. Whatever you have decided — records carried or records sealed, hull chartered or road chosen, bearing read or friend spared — you carry the weight of that decision down to the water with you, and it changes the shape of the goodbye."..NL..NL.."Shan looks back once at the temple on the hill, and his face is unreadable. Bai Feng faces resolutely south. Xian stands at the prow like a figurehead carved by someone who had seen too much. The current takes the hull, the stone bridge slides astern, and Lanqiao — the last threshold that felt like home — folds into the river-haze behind you."..NL..NL.."\"It was never finished,\" Xian says quietly, to the water more than to you. \"That is the thing no one tells you about saving a world. You do not get to be there for the rest of it. You only get to choose which unfinished thing you leave to go and finish next.\" The river widens. The north releases you. The south, patient and drowned and waiting, draws you on.",
  location="ninefold_ferry_docks",
  nextStep="a16_exit",
}

-- ─────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE: EXIT
-- ─────────────────────────────────────────────────────────────────────────────────────────────
S.a16_exit = {
  id="a16_exit", act=16, seq=9, lane=3,
  title="The Mortal Kingdoms Ahead",
  branchName="Into the South",
  branchDesc="Lanqiao is behind you and the first mortal kingdom rises out of the haze ahead. The Archives Beyond truly begin here.",
  desc="The north is behind you; the mortal kingdoms and the Second Archive lie ahead.",
  logTitle="Downriver",
  logText="By the second day the country has changed. The terraced hills of the north flatten into broad mortal farmland, and the weave thins — out here, away from the temple and the Throne, the world is just the world, made of dirt and weather and people who have never heard the word Architect. The lean is the only thing that still feels like home, and it pulls steady and true toward a horizon you cannot yet see over."..NL..NL.."Somewhere ahead lies the first of the mortal kingdoms, and beyond it the dry kingdom, and beyond that — if Bai Feng's reading holds, or if Shan's records prove out, or simply if the lean does not lie — a kingdom of salt with a drowned city standing unknowing on the roof of the Second Archive. The work you came into this world to do is not over. It has only changed its name and moved south."..NL..NL.."You came here as someone the world needed once and might never need so badly again. You are leaving that comfortable certainty behind on the river with everything else. Whatever the Architects meant — mercy, control, or a test — the next answer is downriver, and you are nearly there.",
  location="ninefold_ferry_docks",
  nextStep="a17_entry",
  choices={
    {title="Press on toward the first mortal kingdom", desc="Continue the journey south into Act 17", leadsTo="a17_entry", flag="a16_into_act17", major=true,
     recap="You pressed on past the edge of the healed north, into the mortal kingdoms and the Archives beyond."},
  },
}

M.STEPS = S
return M
