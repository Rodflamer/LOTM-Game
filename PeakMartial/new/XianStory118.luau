-- XianStory118: Act 18 — The Drowned Approach (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 18 — THE DROWNED APPROACH
-- The Thread descends into a flooded basin where an Architect-era city
-- sank when the Collapse cracked the watershed. The Second Archive's
-- outer shell lies beneath black water. Riv's tracking fails; the beasts
-- of the drowned land remember an order older than instinct. Hub: Mire's
-- Rest, a stilt-built salvage settlement above the ruins.
-- Four divergent descents: free the beasts (compassion), loot the shell
-- (ambition), hire the relic-cult (pragmatism), listen to what the
-- beasts remember (curiosity).
-- =====================================================================

S.a18_entry = {
  id="a18_entry", act=18, seq=0, lane=3,
  title="The Watershed Crack",
  branchName="The Watershed Crack",
  branchDesc="The Thread you have followed since the river-towns tips downward off a broken shelf of land and points, unmistakably, into black water with no far shore.",
  desc="The Thread bends downward into a flooded basin.",
  logTitle="Where The Ground Gives Out",
  logText="For nine days the second Thread had run ahead of you like a wire drawn taut between worlds, south and south again, through reed country where the kingdoms thin into marsh. Now it bends. It does not bend gently. At the lip of a broken shelf of limestone the Thread tips downward off the edge of the dry world and points, with the patience of a thing that has pointed the same way for an age, into black water that has no far shore you can see."..NL..NL.."\"The watershed cracked here,\" Bai Feng says behind you, one hand pressed flat against the air as if against a window. \"When the Collapse came, the spine of the land split, and everything that used to drain east now drains here, into the wound. There was a city.\" She swallows. \"There still is a city. It is only underneath.\"",
  location="black_water_basin",
  nextStep="a18_descent_road",
}

S.a18_descent_road = {
  id="a18_descent_road", act=18, seq=1, lane=3,
  title="The Drowned Approach",
  branchName="The Drowned Approach",
  branchDesc="You follow the only path down — a causeway of fallen towers — while Riv discovers, for the first time in her life, that the wild will not speak to her.",
  desc="The way down is a causeway of drowned towers; Riv's tracking fails.",
  logTitle="The Wild Keeps A Secret",
  logText="There is a way down, of a kind: a causeway that was never built as one — the toppled spires of a sunken skyline laid end to end under a skin of water, so that to descend is to walk the rooftops of a city from its tallest tower to its lowest street. The water is warm and black and tastes of old iron. Things move in it that are too large and too unhurried to fear you."..NL..NL.."Riv stops on the third tower. She crouches, reads the silt, the scrape-marks, the bubbled trails — and her face does something it has never done in front of you. It goes uncertain. \"They're all going the wrong way,\" she says. \"A wounded thing runs from what hurt it. A hungry thing runs toward food. These—\" she gestures at the converging tracks, every animal in the basin moving inward, toward the deep heart of the drowned city, \"—these go toward something that isn't food and isn't safe, in a straight line, like they were told. The wild's keeping a secret from me. First time in my life it ever has.\"",
  location="black_water_basin",
  nextStep="a18_hub",
}

-- ---------------------------------------------------------------------
-- HUB — Mire's Rest
-- ---------------------------------------------------------------------
S.a18_hub = {
  id="a18_hub", act=18, seq=2, lane=3,
  title="Mire's Rest",
  branchName="Mire's Rest",
  branchDesc="A salvage settlement on stilts above the drowned city. Divers, relic-thieves, and people who worship what lies below. From here you learn the basin and choose how to reach the Outer Shell of the Second Archive.",
  desc="Stilt-town hub: talk, trade, scout, and choose your descent.",
  logTitle="The Town That Floats On Drowned Towers",
  logText="Mire's Rest is nailed to the basin like a scab. It stands on a forest of stilts — some honest pilings, most of them the spires of the dead city driven up through their own rooftops — and it is roofed in tarpaulin and salvaged bronze and the hammered-flat hulls of boats that did not come back. Lanterns burn fish-oil green. The people here are three kinds: divers with ruined lungs and steady hands, relic-thieves who would sell you your own teeth, and the quiet ones who tie offerings to the pilings and pray downward, to the Archive they call the Drowned Saint."..NL..NL.."Kessen leans on a rail at the town's edge, looking down through the green water as though daring it to look back. \"Four ways down that I can count,\" the hybrid says, not turning. \"Free the things that guide the beasts, and lose the guides. Pry the relics loose, and pry loose what's holding the deep water out. Buy the cult, and owe the cult. Or sit very still and listen to what the animals were taught.\" Kessen finally looks at you. \"None of them are free. That's the only honest thing this town has told me.\"",
  location="stilt_salvage_camp",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a18_loop_salvage", title="Pan the shallows for relic-shards", desc="Sift the silt under the stilts for sellable fragments.", reward="+Spirit Stones every 5s", interval=5,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
    {id="a18_loop_breathe", title="Cultivate on the diving-platform", desc="Match your breathing to the slow pull of the deep water.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 7, cap) end},
  },
  choices={
    {title="Sit at Riv's fire on the outer platform", desc="Riv is rattled; the wild kept a secret from her.", leadsTo="a18_riv_fire", flag="a18_to_riv",
     recap="You went to Riv, who had never before been refused by the wild."},
    {title="Walk to the cult's pile-shrine with Kessen", desc="Meet the divers who worship the Drowned Saint.", leadsTo="a18_cult_shrine", flag="a18_to_cult",
     recap="You walked to the relic-cult's shrine, Kessen wary at your shoulder."},
    {title="Find Bai Feng at the water's edge", desc="She has been reading the formation beneath the basin.", leadsTo="a18_bai_reading", flag="a18_to_bai",
     recap="You sought out Bai Feng, who could feel the submerged formation."},
    {title="Outfit at the salvage-market", desc="Buy air and rope; press the brokers for lore.", leadsTo="a18_market", flag="a18_to_market",
     recap="You went to the salvage-market to outfit and to listen."},
    {title="Stand at the rail and choose the descent", desc="You have learned enough. Commit to a way down.", leadsTo="a18_crossroads", flag="a18_leave_hub", major=true, lockFlag="a18_left",
     locksOut={"Mire's Rest"},
     recap="You stopped gathering and went to the rail to choose how you would go down."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE 1 — Riv's fire (the wild that wouldn't speak)
-- Three player lines → three distinct follow-ups.
-- ---------------------------------------------------------------------
S.a18_riv_fire = {
  id="a18_riv_fire", act=18, seq=3, lane=1,
  title="Riv's Fire",
  branchName="The Wild That Wouldn't Speak",
  branchDesc="Riv sits apart from the town, shaken in a way you have never seen. The basin's beasts obey an order she cannot read, and it has cracked something in how she sees the world.",
  desc="A conversation with Riv, who has lost her certainty in the wild.",
  logTitle="Riv's Fire",
  logText="Riv has built her fire on the furthest platform, away from the green lanterns, as if she needs to see real dark to think. She does not look up when you sit. She is turning a fish-bone over and over in her fingers — a small basin-fish, ordinary, except that she killed it an hour ago and it is still, faintly, trying to swim toward the deep."..NL..NL.."\"I've tracked a wounded leopard across three provinces by the way it favored a paw,\" she says. \"Read a hawk's whole morning out of one feather. The wild doesn't lie — that's the thing people never understand. It can't. It just is what it did. But down there—\" she nods at the black water, \"—the wild's doing something it didn't choose. Something put a word in every animal in this basin before my grandfather was born, and they're all still obeying it. And I can't hear the word.\" She finally looks at you, and there is something raw under the blunt face. \"What do I do with that?\"",
  location="stilt_salvage_camp",
  npc="Riv",
  choices={
    {title="\"The word isn't wild. The Architects wrote it. With Bai Feng, you could read it.\"", desc="Reframe her fear as a text to decode — point her at Bai Feng.", leadsTo="a18_bai_reading", flag="a18_riv_to_bai", karma=4,
     recap="You told Riv the order was written, not wild, and sent her to read it with Bai Feng."},
    {title="\"You don't need to hear it. Trust senses other than your own, just this once.\"", desc="Ask the tracker to be led; commit toward listening.", leadsTo="a18_listen_beasts", flag="a18_riv_trust", karma=6, major=true,
     locksOut={"Strip The Outer Shell","Bargain With The Drowned Saint"},
     recap="You asked Riv to be led for once, and turned toward decoding the beasts' order."},
    {title="\"Then ignore the animals. The Archive is the point, not the wildlife.\"", desc="Cold: the mystery is a distraction. Something between you cools.", leadsTo="a18_hub", flag="a18_riv_cold", karma=-7,
     recap="You called the animals a distraction; Riv went distant, and returned to town with you."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE 2 — the relic-cult shrine (Oru), with Kessen present
-- Three player lines → three distinct follow-ups.
-- ---------------------------------------------------------------------
S.a18_cult_shrine = {
  id="a18_cult_shrine", act=18, seq=3, lane=4,
  title="The Pile-Shrine",
  branchName="Worshippers Of The Drowned Saint",
  branchDesc="The relic-cult tends a shrine of salvaged Architect-glass and prays downward. Their dive-mistress, Oru, speaks of the Archive as a sleeping god — and looks at you as though she has been waiting for you.",
  desc="Meet Oru of the relic-cult; Kessen watches, wary.",
  logTitle="The Drowned Saint",
  logText="The shrine is the most beautiful thing in Mire's Rest and the most disturbing: a wall of salvaged Architect-glass, blue-black and faintly warm, lit from behind by green lanterns so that it seems to breathe. The cult kneel on a platform that descends a little into the water, so the front row prays up to their waists in the basin, mouths just above the surface. Their dive-mistress is a tall woman named Oru, white-eyed from years of pressure, who does not need to see you to know exactly where you stand."..NL..NL.."\"The Saint feels the Thread on you,\" Oru says, before you speak. \"It has felt you coming since the river-towns. We dive its body. We bring up its bones and tend them, and we do not sell the holy ones, whatever the thieves tell you.\" Beside you Kessen shifts, hand near a blade. \"We know the way down that does not drown,\" Oru continues. \"We will guide you to the Saint's mouth — its true entrance — whole and breathing. For a price the Saint will name through me.\"",
  location="stilt_salvage_camp",
  npc="Oru",
  choices={
    {title="\"Name the price, then. We'll hear it.\"", desc="The cult's price is belief: be their foretold one. Commit toward hiring them.", leadsTo="a18_hire_cult", flag="a18_cult_price", karma=-2, major=true,
     locksOut={"What The Drowned Beasts Remember","The Mercy Of An Open Cage"},
     recap="You let Oru name her price — and accepted the cult's leash for a safe road down."},
    {title="\"What does the Saint do to the animals in the water?\"", desc="Ask what the cult knows of the beasts' order before you choose.", leadsTo="a18_crossroads", flag="a18_cult_beasts_q", karma=3,
     recap="You learned the cult's belief — a shepherd, not a jailer — then went to choose."},
    {title="\"You worship a machine. I'll find my own way down.\"", desc="Deflate their faith; leave for the rail.", leadsTo="a18_crossroads", flag="a18_cult_rebuff", karma=-3,
     recap="You told the cult their Saint was only a machine, and walked to the rail to choose."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE 3 — Bai Feng reads the submerged formation
-- Three player lines → three distinct follow-ups.
-- ---------------------------------------------------------------------
S.a18_bai_reading = {
  id="a18_bai_reading", act=18, seq=4, lane=2,
  title="Bai Feng At The Water's Edge",
  branchName="The Shape Under The Water",
  branchDesc="Bai Feng has been reading the submerged formation for hours. It is enormous, gentle, very tired — and it is failing, holding back the deep water and herding the beasts at once, and slowly losing both.",
  desc="Bai Feng describes the formation that compels the beasts.",
  logTitle="A Formation Breathing Underwater",
  logText="Bai Feng sits at the very edge of the lowest platform, bare feet in the black water, eyes closed. She has been here, the divers say, since before dawn. When you sit, she speaks without opening her eyes, in the careful flat voice she uses when she is reading something far larger than herself."..NL..NL.."\"It's the size of the whole basin,\" she says. \"One formation, sunk in the city's heart, reaching up through the water into every living thing. It isn't angry — that's what I keep returning to. It isn't cruel. It doesn't grip. It calls. The same low note for an age: come home, come home. And the animals come, because their grandmothers came.\" Her brow tightens. \"But it's dying. The Collapse cracked it like it cracked everything. Half its threads are frayed. It is holding the deep water back and herding the beasts and failing at both, slowly, and it knows it. A formation that knows it is failing — that is the saddest thing I have ever touched.\"",
  location="black_water_basin",
  npc="Bai Feng",
  choices={
    {title="\"If it's dying anyway — break it cleanly. Free them.\"", desc="A mercy killing for a dying thing — but the beasts are your only guides down.", leadsTo="a18_free_beasts", flag="a18_bai_free", karma=10, major=true,
     locksOut={"Strip The Outer Shell","Bargain With The Drowned Saint"},
     recap="You chose to free the beasts by unmaking the dying formation, guides be damned."},
    {title="\"What is it holding back? Could relics be pried from the Shell safely?\"", desc="Learn the deep seals are load-bearing; weigh the ambition path.", leadsTo="a18_loot_shell", flag="a18_bai_seals", karma=-6,
     recap="You learned the relics were load-bearing — and turned toward stripping them anyway."},
    {title="\"You and Riv together — could you read its first instruction? Its purpose?\"", desc="Ask the two of them to decode the Architects' intent.", leadsTo="a18_listen_beasts", flag="a18_bai_listen", karma=5, major=true,
     locksOut={"Strip The Outer Shell","Bargain With The Drowned Saint"},
     recap="You asked Bai Feng and Riv to read the formation's original purpose together."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION — the salvage-market (gather/trade + the LOOP-BACK)
-- ---------------------------------------------------------------------
S.a18_market = {
  id="a18_market", act=18, seq=4, lane=5,
  title="The Salvage-Market",
  branchName="The Salvage-Market",
  branchDesc="A plank-walk strung between leaning towers, hung with diving-bells and coils of waxed rope, jars of fish-oil and relic-shards of doubtful provenance. Everything you need to go down, sold by people who watched friends not come back.",
  desc="Outfit for the descent; haggle with relic-thieves; or re-question Bai Feng.",
  logTitle="Goods From The Drowned",
  logText="The market is a single long plank-walk strung between four leaning towers, and it sells exactly two things: the means to go down, and the things people brought back up. Diving-bells of hammered bronze hang like sleeping bats. There are coils of waxed rope, sealed jars of breathing-oil the divers swear by, lamps that burn underwater, and trays of relic-shards — most of them river-glass and fraud, a few faintly, genuinely warm."..NL..NL.."A one-armed broker named Tesk watches you handle the warm ones. \"Real,\" he allows. \"Off the Shell. The cult would cut my throat for selling Saint-bone, so we call it river-glass and everyone's happy.\" He taps a shard with the stump of his arm. \"Word of advice you didn't pay for: whatever way down you pick, pick it knowing this town buries more divers than it feeds. Cheap air kills slow. What'll it be?\"",
  location="stilt_salvage_camp",
  choices={
    {title="Buy good air and rope (spend Spirit Stones)", desc="Outfit honestly so the descent itself won't be what kills you.", leadsTo="a18_hub", flag="a18_bought_gear",
     recap="You spent well on good air and rope, then returned to town."},
    {title="Ask Tesk what the thieves know — then re-read the water with Bai Feng", desc="Return to Bai Feng's reading with the broker's hints (loops back).", leadsTo="a18_bai_reading", flag="a18_market_reask",
     gate=function(G) return G.flags and not G.flags.a18_left end,
     recap="Tesk's hints sent you back to read the water with Bai Feng a second time."},
    {title="Return to Mire's Rest", desc="Leave the market.", leadsTo="a18_hub", flag="a18_market_back",
     recap="You finished at the market and returned to the town's heart."},
  },
}

-- ---------------------------------------------------------------------
-- CROSSROADS — the four-way commit point (main spine)
-- ---------------------------------------------------------------------
S.a18_crossroads = {
  id="a18_crossroads", act=18, seq=5, lane=3,
  title="The Rail Over The Deep",
  branchName="Four Ways Down",
  branchDesc="At the town's edge, above the green-lit water, you commit. Four roads to the Second Archive's Outer Shell. None of them free. Each closes the others.",
  desc="Choose one of four descents; the choice is binding.",
  logTitle="The Choosing Rail",
  logText="It comes, as these things do, to standing at a rail and deciding. The whole of Mire's Rest seems to lean here with you — Riv at his cold or kindled fire, Bai Feng with her feet in the water reading a dying god, Kessen restless at your shoulder, Oru and her cult praying downward, Tesk counting the dead. Below, the green water holds an entire city and one of the great works the Architects left for reasons no one alive agrees on."..NL..NL.."\"Whatever you pick,\" Kessen says quietly, \"pick it like you'll have to live in the world it makes. Because we will.\" Four ways down. Free the beasts and lose your guides. Strip the Shell and crack the dam holding back the deep. Hire the cult and wear their faith like a collar. Or listen — make Riv and Bai Feng read the order in the water until the Architects' own intention speaks. The Thread hums under your sternum, pointing down, patient as it has been for an age.",
  location="black_water_basin",
  nextStep=nil,
  choices={
    {title="Break the herding-formation — free the drowned beasts", desc="Compassion. Free them; lose the guides; descend blind.", leadsTo="a18_free_beasts", flag="a18_cross_free", karma=12, major=true,
     locksOut={"Strip The Outer Shell","Bargain With The Drowned Saint","What The Drowned Beasts Remember"},
     recap="At the rail you chose mercy: break the leash and free the basin's beasts."},
    {title="Strip the Outer Shell of its relics", desc="Ambition. Arm the expedition; crack the deep seals.", leadsTo="a18_loot_shell", flag="a18_cross_loot", karma=-12, major=true,
     locksOut={"The Mercy Of An Open Cage","Bargain With The Drowned Saint","What The Drowned Beasts Remember"},
     recap="At the rail you chose power: strip the Shell and risk the rising deep."},
    {title="Hire the relic-cult's divers", desc="Pragmatism. Reach the entrance whole; owe the fanatics.", leadsTo="a18_hire_cult", flag="a18_cross_cult", karma=-2, major=true,
     locksOut={"The Mercy Of An Open Cage","Strip The Outer Shell","What The Drowned Beasts Remember"},
     recap="At the rail you chose the safe road: the cult's guidance, and their leash."},
    {title="Listen to what the beasts remember", desc="Curiosity. Decode the order; lose Riv's certainty.", leadsTo="a18_listen_beasts", flag="a18_cross_listen", karma=8, major=true,
     locksOut={"The Mercy Of An Open Cage","Strip The Outer Shell","Bargain With The Drowned Saint"},
     recap="At the rail you chose to listen: read the Architects' intent out of the beasts."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH A — FREE THE DROWNED BEASTS (compassion)
-- ---------------------------------------------------------------------
S.a18_free_beasts = {
  id="a18_free_beasts", act=18, seq=6, lane=5,
  title="The Mercy Of An Open Cage",
  branchName="The Mercy Of An Open Cage",
  branchDesc="Bai Feng eases the herding-formation apart. The basin's beasts wake into themselves for the first time in an age — and scatter, taking the safe path with them. You go down blind, but you go down clean.",
  desc="You free the beasts; the guides are lost; the descent will be blind.",
  logTitle="Come Home No Longer",
  logText="It takes Bai Feng the whole night. She sits with her feet in the water and her hands moving in the dark over threads only she can see, and she does not unmake the formation so much as forgive it — loosening the age-old knot strand by strand, letting the low call fade the way a held note fades when a singer finally, gratefully, runs out of breath. Riv stands guard over her body while her mind is down in the lattice. Near dawn she gasps, and it is done."..NL..NL.."The change in the water is instant and enormous. Every creature in the basin stops mid-stroke. For one suspended moment they hang in the green dark, listening — and the word that has lived in their blood since before any of them was born is simply gone. Then they scatter. Not in panic. In freedom, wild and various and their own, in every direction at once. And with them goes the one safe channel down, swum away in a thousand directions, remembered now by nothing that lives. \"They're free,\" Bai Feng whispers, weeping and smiling at once. \"Oh, they're free. We'll have to find our own way down. But they're free.\"",
  location="black_water_basin",
  nextStep="a18_exit",
  choices={
    {title="Descend blind — by formation-sense and rope — into the drowned city", desc="Go down without guides, toward the Outer Shell.", leadsTo="a18_exit", flag="a18_free_descend", karma=6,
     recap="You went down blind, trusting Bai Feng's reading where no guide remained."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH B — LOOT THE OUTER SHELL (ambition)
-- ---------------------------------------------------------------------
S.a18_loot_shell = {
  id="a18_loot_shell", act=18, seq=6, lane=0,
  title="Strip The Outer Shell",
  branchName="Strip The Outer Shell",
  branchDesc="You dive to the accessible flank of the Outer Shell and pry its relics loose. The expedition is suddenly rich and armed — and the seals that held the deep flood begin, with a sound like a groan from the bottom of the world, to fail.",
  desc="You strip the relics for power; the deep seals begin to give.",
  logTitle="Load-Bearing Treasure",
  logText="The Outer Shell, where the water lets you reach it, is studded with the Architects' work like a reef with jewels: focusing-stones still warm, plates of the blue-black glass, instruments whose purpose you do not know but whose value any sect would bleed for. You and the divers you hire by the dive pry them loose, one after another, and haul them up into the green light. By the second day Mire's Rest has never seen such wealth. Kessen turns a focusing-stone in both hands, hungry and uneasy at once. \"This arms us all the way to the Third Archive,\" the hybrid admits. \"If we live to spend it.\""..NL..NL.."Because Bai Feng was right. The relics were load-bearing. On the third day, from somewhere far below the deepest dive, the basin makes a sound — a long, grinding groan, the noise of a dam taking the first stone out of true. The water-level at the stilts creeps up a hand's breadth overnight. Then another. The deep water, held back for an age by seals you have just begun to gut, has remembered that it wants to rise. You have your power. The clock has started.",
  location="sunken_architect_city",
  nextStep="a18_exit",
  choices={
    {title="Race down through the cracking Shell to the entrance before the flood", desc="Use the new power; beat the rising deep to the Archive.", leadsTo="a18_exit", flag="a18_loot_descend", karma=-6,
     recap="Armed and racing the rising water, you drove for the Archive entrance."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH C — HIRE THE RELIC-CULT DIVERS (pragmatism)
-- ---------------------------------------------------------------------
S.a18_hire_cult = {
  id="a18_hire_cult", act=18, seq=6, lane=4,
  title="Bargain With The Drowned Saint",
  branchName="Bargain With The Drowned Saint",
  branchDesc="The cult's divers take you down the safe channel they have swum for generations, straight to the Saint's mouth. You arrive whole and breathing. You also arrive foretold — and the cult now believes, with total certainty, that you are theirs.",
  desc="The cult guides you down intact; you owe them a prophecy.",
  logTitle="Guided By The Faithful",
  logText="The cult's divers move through the black water like they were born to it, which in a sense they were — children of children who have swum this channel down to the Saint's mouth every day of their lives, threading currents that would fold a stranger in half, never once losing the way. They sing as they swim, a low note under the water that you realize, with a chill, is the same note the formation has been calling all along. They are answering it. They take you down through the drowned streets, past the herding-beasts that part for them like a congregation, to a great dark doorway in the heart of the city: the Saint's mouth, the true entrance to the Outer Shell, whole and unbreached."..NL..NL.."Oru meets you there, having descended ahead. Her white eyes shine. \"The foretold one comes down to the mouth,\" she says, and behind her the divers take up the words like a response in a rite. \"It is as the glass promised.\" Kessen mutters, \"They're not guiding us anymore. They're escorting a relic.\" And Oru smiles, because that is exactly right, and the relic is you. You have your safe road. You have it on credit, and the lender is a faith that will follow you to the Third Archive and beyond.",
  location="sunken_architect_city",
  nextStep="a18_exit",
  choices={
    {title="Step through the Saint's mouth — foretold whether you like it or not", desc="Enter the Outer Shell intact, in the cult's debt.", leadsTo="a18_exit", flag="a18_cult_descend", karma=0,
     recap="You entered the Archive whole, owing the cult a prophecy you did not write."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH D — LISTEN TO WHAT BEASTS REMEMBER (curiosity)
-- ---------------------------------------------------------------------
S.a18_listen_beasts = {
  id="a18_listen_beasts", act=18, seq=6, lane=2,
  title="What The Drowned Beasts Remember",
  branchName="What The Drowned Beasts Remember",
  branchDesc="Riv and Bai Feng work together — her reading of what the beasts do, her reading of why — to translate the inherited order. They learn the Architects' true intent for this place, and it costs Riv the wild she loved.",
  desc="Decode the beasts' order; learn the Architects' intent; Riv is changed.",
  logTitle="The Word In The Blood",
  logText="It is the hardest thing either of them has done. Riv watches the beasts for two days without sleeping — every turn, every pause, the exact geometry of how they swim home — and reads it aloud like a child sounding out letters in a language she is learning as she speaks. Bai Feng takes her observations down into the formation and matches them to the threads, finding which strand of the lattice each behavior answers to. Between them — observation and intention — the order in the blood resolves into words."..NL..NL.."And the order is not come home to be safe, as the cult believes. Nor is it merely obey. Translated, the Architects' instruction to every living thing in the basin reads, in Bai Feng's shaking voice: keep the way open until the one who can read this comes. \"It's a message,\" she breathes. \"The whole basin. A thousand generations of beasts, herded not to be saved and not to be enslaved — but to keep the channel to the Archive open, and alive, and findable, against the day someone arrived who could understand they were doing it. They aren't a leash. They're a held door. They're a letter the Architects wrote in living things, addressed to whoever could finally read it.\" Riv sits down very slowly. \"So the wild down here was never wild,\" she says, hollow. \"Not one day of it. Every beast in this water has been a sentence in somebody's letter since before the Collapse. And I'm the one who finally read it.\"",
  location="sunken_architect_city",
  nextStep="a18_listen_riv",
  choices={
    {title="\"You read what no one in an age could. That's not your end — it's a beginning.\"", desc="Stay with the gutted Riv; name the loss a becoming.", leadsTo="a18_listen_riv", flag="a18_listen_hold", karma=7,
     recap="You stayed with the hollowed-out Riv and named her loss the start of something."},
    {title="\"Then we follow the held door down. They kept it open for exactly this.\"", desc="Honor the message; take the channel the beasts preserved.", leadsTo="a18_exit", flag="a18_listen_go", karma=5,
     recap="You followed the channel the beasts had kept open for whoever could read it."},
  },
}

S.a18_listen_riv = {
  id="a18_listen_riv", act=18, seq=7, lane=2,
  title="What Riv Becomes",
  branchName="What Riv Becomes",
  branchDesc="Riv grieves the wild she thought she knew and chooses, slowly, to carry the new and harder knowledge rather than refuse it. She will go down the channel — but she goes down changed for the rest of her life.",
  desc="Riv accepts the loss and chooses to descend anyway.",
  logTitle="The Reader Of A Living Letter",
  logText="Riv is quiet for a long time, and you let her be. The fire burns down. At last she speaks, and her voice has steadied into something new — not the old certainty, which is gone for good, but a colder, larger thing."..NL..NL.."\"My whole life I thought I was reading the wild,\" she says. \"Turns out I was reading their handwriting and calling it weather. That's a death, that is. The wild I loved didn't exist down here. But—\" she looks up at you, and there is iron under the grief, \"—somebody wrote a letter in a thousand generations of living things, and trusted that one day a tracker would come who could read it. And one did. Me. That's not nothing. That's maybe the truest thing I've ever done.\" She stands. \"I'll go down. I'll follow the door they kept open. But I go down knowing the wild can be written in — and I'll never trust a tracking-sign the same way again. Not anywhere. Not for the rest of my life.\" She almost smiles. \"Curiosity cost me the thing I loved. Worth it.\"",
  location="sunken_architect_city",
  nextStep="a18_exit",
  choices={
    {title="Descend together — down the held-open channel, into the Outer Shell", desc="Go down with Riv changed, by the path the beasts preserved.", leadsTo="a18_exit", flag="a18_listen_together", karma=6,
     recap="You and a changed Riv descended together by the channel the beasts had kept."},
  },
}

-- ---------------------------------------------------------------------
-- EXIT — all four branches converge inside the Outer Shell → Act 19
-- ---------------------------------------------------------------------
S.a18_exit = {
  id="a18_exit", act=18, seq=8, lane=3,
  title="The Outer Shell",
  branchName="Inside The Drowned Saint",
  branchDesc="However you came down — free, armed, foretold, or having read the letter in the water — you stand at last inside the Second Archive's Outer Shell, in air the Architects left breathing beneath an age of black water.",
  desc="You reach the Second Archive's Outer Shell; the way deeper opens.",
  logTitle="Air Beneath The Water",
  logText="The Saint's mouth gives onto a throat, and the throat onto a chamber, and in the chamber — impossibly, an age underwater — there is air. Old air, dry and metallic and faintly warm, held back from the flood by Architect-work that has not failed in all the centuries the world above forgot this place. Your lamps throw the first light into the Outer Shell of the Second Archive that has fallen on it since the watershed cracked. The blue-black glass of the walls drinks the light and gives back a glow like the inside of a held breath."..NL..NL.."Whatever you chose, you carry it down with you now. The freed basin, scattered and its own, with no guide to bring you back the way you came. Or the cracking dam above, the deep water climbing toward this very air. Or the cult at your back, certain past argument that you are theirs. Or Riv, changed forever, beside you — a hunter who learned the wild she loved was a letter, and read it anyway. Bai Feng lays her hand flat against the inner wall and goes very still. \"It's awake in there,\" she says softly, of the deeper Archive beyond this shell. \"It heard us come in. And it has been waiting a long, long time to be read.\" The way down goes deeper. It always goes deeper. You step through, out of the drowned approach and into the Archive itself.",
  location="sunken_architect_city",
  nextStep="a19_entry",
  choices={
    {title="Go deeper into the Second Archive", desc="Leave Mire's Rest and the drowned approach behind; descend into the Archive proper.", leadsTo="a19_entry", flag="a18_into_archive", karma=0, major=true,
     recap="You left the drowned approach behind and descended into the Second Archive itself."},
  },
}

M.STEPS = S
return M
