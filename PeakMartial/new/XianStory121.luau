-- XianStory121: Act 21 — Ironwood at the Gate (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- SPINE ENTRY
-- =====================================================================
S.a21_entry = {
  id="a21_entry", act=21, seq=0, lane=3,
  title="Banners on the Ridge",
  branchName="Ironwood At The Gate",
  branchDesc="The hostile Ironwood sect, which has shadowed the expedition since the kingdoms, arrives in force above the Reliquary Terraces and moves to seize the Second Archive as a weapon-foundry.",
  desc="Ironwood's host appears on the ridgeline above the Terraces.",
  logTitle="The Iron Line",
  logText="You feel them before you see them: a pressure in the Threads, like a hand laid flat against running water. Then the dawn mist on the eastern ridge thins, and the banners are simply there — black ironwood, sap-red sigils, rank on rank where yesterday there had been only stone and birds."..NL..NL.."They have been behind you since the border kingdoms, a rumor in the dust of every road. Now the rumor has a shape, and the shape is an army. Below them, the Reliquary Terraces you have spent these months turning from sanctuary into fortress — the relic-cult's bells, the pilgrim tents, the outer seals of the Second Archive cut into the basin's living rock — lie open to their gaze."..NL..NL.."A horn sounds on the ridge, low and patient. Not an attack. A claiming. They mean to take what you found, and they are in no hurry, because they believe it was always theirs.",
  location="reliquary_terraces",
  nextStep="a21_council",
}

-- =====================================================================
-- COUNCIL — Wei Lan dialogue (conversation node 1)
-- =====================================================================
S.a21_council = {
  id="a21_council", act=21, seq=1, lane=3,
  title="Council Under Bells",
  branchName="Council Under Bells",
  branchDesc="In the bell-tower of the Terraces, Wei Lan — the political sect master — lays out what Ironwood is, what they want, and the cruel arithmetic of a siege you cannot win.",
  desc="Wei Lan briefs you on Ironwood's intent and the siege's arithmetic.",
  logTitle="What Ironwood Wants",
  logText="Wei Lan has spread a sect-ledger across the bell-tower floor, weighting its corners with cups, and she taps it as though it were a map of the enemy's soul rather than their holdings. Outside, the relic-cult's morning bells go on ringing, because no one has the heart to tell the faithful to stop."..NL..NL.."\"Ironwood does not raid,\" she says. \"They annex. They came up through the mountain kingdoms calling the Second Archive a birthright stolen from strength — their strength. You and I look at this Archive and see the Architects' mercy: the small kindnesses they wove into the world so it would not tear again. Ironwood sees a forge left unguarded too long. They mean to pull the yielding-Threads out and keep only the binding ones — a law that obeys force. That is the weapon they came for.\"",
  location="reliquary_terraces",
  npc="Wei Lan",
  choices={
    {title="\"Then we hold the seals. How long can the Terraces stand?\"", desc="Ask the soldier's question", leadsTo="a21_hub", flag="a21_ask_walls", karma=0,
     recap="Wei Lan answered the soldier's question plainly: the Terraces cannot win the siege, only buy three days to spend on a single choice."},
    {title="\"Why hunt the Archives at all? What do they really know?\"", desc="Probe the deeper question", leadsTo="a21_weilan_why", flag="a21_ask_why", karma=2,
     recap="You pressed past tactics to the real question — what Ironwood truly knows about the Archives, and why they hunt them."},
    {title="\"A weapon-foundry. We deny them the choice. To the seals.\"", desc="Resolve and move", leadsTo="a21_hub", flag="a21_grasp_foundry", karma=0,
     recap="You named Ironwood's aim — a foundry for weapons made of law itself — and resolved to deny them the choice they had already made."},
  },
}

S.a21_weilan_why = {
  id="a21_weilan_why", act=21, seq=2, lane=2,
  title="What They Know",
  branchName="The Second Answer",
  branchDesc="Wei Lan admits the unsettling truth: Ironwood did not stumble onto the Archives. Someone guided them here — and their war-leader speaks of a 'second answer' the Architects buried.",
  desc="Wei Lan reveals Ironwood was pointed here, toward a hidden 'second answer.'",
  logTitle="Someone Pointed The Way",
  logText="Wei Lan is quiet long enough that the bells fill the silence. \"That is what frightens me,\" she finally says. \"Ironwood is a hammer. Hammers do not find buried doors on their own. Someone walked them up through the kingdoms straight to this basin.\""..NL..NL.."\"Their war-leader speaks of a 'second answer' the Architects left — a way the world could have been rebuilt that we never chose. He does not speak like a brute who wants a sword. He speaks like a man who read the same page we did and drew a different conclusion, then found an army to enforce it. If you want to know who pointed them here, and what the second answer is, you will not learn it from these walls. You will learn it from him. And I do not know whether that is wisdom or the worst idea I have ever helped a friend toward.\"",
  location="reliquary_terraces",
  npc="Wei Lan",
  choices={
    {title="\"A second answer. Did Shuren ever speak of one?\"", desc="Tie it to the past", leadsTo="a21_hub", flag="a21_link_shuren", karma=2,
     recap="You tied Ironwood's 'second answer' to Shuren's old dissent, and carried the thread down to the seals."},
    {title="\"Then I may need to meet him. To the seals.\"", desc="Go to the hub", leadsTo="a21_hub", flag="a21_to_hub_why", karma=1,
     recap="Wei Lan's hint of a 'second answer' lodged in you; you went to the seals already half-decided to seek the war-leader out."},
  },
}

-- =====================================================================
-- HUB — Reliquary Terraces (Under Siege)
-- =====================================================================
S.a21_hub = {
  id="a21_hub", act=21, seq=3, lane=3,
  title="Reliquary Terraces (Under Siege)",
  branchName="The Besieged Terraces",
  branchDesc="Your sanctuary is now a stronghold. From the inner court you can marshal the relic-cult, walk the outer seals with Kessen, hear Riv's read of the siege lines — and, when ready, choose the Archive's fate.",
  desc="Besieged hub: marshal allies, walk the seals, then choose the Archive's fate.",
  logTitle="Sanctuary Made Stronghold",
  logText="The Reliquary Terraces have changed under you. Where pilgrims once climbed to leave offerings, your people have stacked the offering-stones into breastworks; where scholars copied Threads by lamplight, Kessen's arrivals sharpen blades. The bells still ring. You have decided to let them. A fortress that forgets why it was built is only a wall."..NL..NL.."From the inner court, everything is within reach for a little while longer. The relic-cult waits to be marshaled. The outer seals of the Second Archive hum below, and Kessen wants you to see what he has found in them. Riv has come back off the ridge with the shape of the siege in her head. Above it all, Ironwood waits, patient as a debt."..NL..NL.."This is the place you return to between every errand — until you climb to the inner gate and choose what these three days are for. That choosing is its own kind of door, the last that will close behind you.",
  location="reliquary_terraces",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a21_loop_drill", title="Drill at the breastworks", desc="Train with the relic-cult under siege-tension; steady your Qi.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 8, cap) end},
    {id="a21_loop_tithe", title="Gather the cult's war-tithe", desc="The faithful press Spirit Stones into your hands for the Archive's defense.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Marshal the relic-cult in the inner court", desc="Rally the faithful; decide their role", leadsTo="a21_cult_muster", flag="a21_excursion_cult",
     recap="You went among the relic-cult to marshal them for the siege of their own holy basin."},
    {title="Walk the outer seals with Kessen", desc="Learn what the seals can be made to do", leadsTo="a21_seals_kessen", flag="a21_excursion_seals",
     recap="You walked the Archive's outer seals with Kessen to learn how the basin's defenses might be used — or undone."},
    {title="Hear Riv's read of the siege lines", desc="Scout intelligence on Ironwood", leadsTo="a21_riv_lines", flag="a21_excursion_riv",
     recap="You sought out Riv for a hunter's read of Ironwood's siege lines and their war-leader's habits."},
    {title="Go down to the stream in the dark", desc="You can't sleep, and it's nobody's, that bit.", leadsTo="a21_kettle", flag="a21_go_kettle"},
    {title="Climb to the inner gate and decide the Archive's fate", desc="Leave the hub; commit to a course", leadsTo="a21_crossroads", flag="a21_excursion_decide", major=true, lockFlag="a21_left",
     recap="You stopped deliberating, left the inner court behind, and climbed to the inner gate to choose the Second Archive's fate."},
  },
}

-- =====================================================================
-- EXCURSION 1 — Marshal the relic-cult (returns to hub)
-- =====================================================================
S.a21_cult_muster = {
  id="a21_cult_muster", act=21, seq=4, lane=1,
  title="The Faithful Assemble",
  branchName="Marshalling The Faithful",
  branchDesc="The relic-cult gathers in the inner court — frightened, devoted, and yours to spend or to spare. How you address them shapes what they will do when the seals break.",
  desc="Address the relic-cult: steel them to fight, or ready them to flee.",
  logTitle="Bells and Frightened Eyes",
  logText="They have crowded into the inner court, hundreds of them — robe-makers and bell-ringers, old pilgrims who walked a thousand li to die near something holy, children who know only that the sky has gone wrong with banners. They look at you the way the drowning look at a passing hull."..NL..NL.."A word from you now decides whether they take up the offering-stones as weapons or bundle their lives into bedrolls and run. They will do either. That is the terrible gift of their faith in you. Whatever you choose, these people are now part of the price of the days ahead.",
  location="reliquary_terraces",
  choices={
    {title="\"Arm yourselves. We hold what is ours.\"", desc="Steel them for battle", leadsTo="a21_hub", flag="a21_cult_fight", karma=-4,
     recap="You armed the relic-cult and bound the unarmed faithful to the defense of the seals — a devotion sharpened into a wall."},
    {title="\"Pack light. If the seals break, you run, and we cover you.\"", desc="Ready an evacuation", leadsTo="a21_hub", flag="a21_cult_flee", karma=6,
     recap="You ordered the faithful to ready their flight down the cistern-path, promising your strength would shield them if the seals broke."},
    {title="Return to the inner court without committing them", desc="Back to the hub", leadsTo="a21_hub", flag="a21_cult_return",
     recap="You left the relic-cult to wait, unwilling yet to set them to either arms or flight, and returned to the inner court."},
  },
}

-- =====================================================================
-- EXCURSION 2 — Kessen at the seals (conversation node 2)
-- =====================================================================
S.a21_seals_kessen = {
  id="a21_seals_kessen", act=21, seq=4, lane=4,
  title="The Outer Seals",
  branchName="Walking The Seals",
  branchDesc="Kessen, the restless hybrid-path arrival, has spent three nights reading the Archive's outer seals. He can make them do three things — bury the basin, turn outward as a weapon, or hold a breach gentle for fleeing pilgrims — and each closes the others.",
  desc="Kessen reveals the three things the seals can be made to do.",
  logTitle="What the Seals Will Answer",
  logText="Kessen meets you at the lip of the basin where the outer seals are cut, his hybrid-marked hands resting flat on the warm stone as if listening to a pulse. He has not slept; the restlessness that drove him across kingdoms has narrowed to this rim of carved rock."..NL..NL.."\"They're not just locks,\" he says. \"The Architects built them to answer the basin itself. I can make them do three things, and you need to hear all three, because each one closes the others. I can fold the basin shut and drown the Archive past anyone's reach — the cistern-keys, pulled out of true. I can wake the binding-authority and turn it outward, unmake Ironwood's host where it stands. Or I can bleed off the backlash and hold a breach gentle, so the faithful live when the seals give way. Drown it, wield it, or hold a door open for them. I won't choose for you.\"",
  location="archive_outer_seals",
  npc="Kessen",
  choices={
    {title="\"If I wield it — I'd be proving Ironwood right, wouldn't I?\"", desc="Weigh the weapon's meaning", leadsTo="a21_hub", flag="a21_weigh_turn", karma=0,
     recap="Kessen made the cost of the weapon plain: to wield the Archive is to prove Ironwood's creed true with your own hands, before every pilgrim watching."},
    {title="\"And if the seals just break, with the people still inside?\"", desc="Ask the human cost", leadsTo="a21_hub", flag="a21_weigh_hold", karma=3,
     recap="Kessen warned that a breach releases a backlash that kills anyone in the open — unless its strength is spent holding the breach gentle for the fleeing faithful."},
    {title="Return to the inner court to weigh it", desc="Back to the hub", leadsTo="a21_hub", flag="a21_seals_return",
     recap="You filed away the three grammars of the seals — drown, wield, or hold a door open — and returned to the inner court still deciding."},
  },
}

-- =====================================================================
-- EXCURSION 3 — Riv reads the siege lines (returns to hub)
-- =====================================================================
S.a21_riv_lines = {
  id="a21_riv_lines", act=21, seq=4, lane=5,
  title="Riv's Read of the Lines",
  branchName="Reading The Siege",
  branchDesc="Riv has crawled the ridge and come back with the shape of Ironwood's host — and a hunter's read of their war-leader, a man who walks the line alone and hungers to be heard.",
  desc="Riv reports on Ironwood's lines and the man who commands them.",
  logTitle="The Shape of the Hunt",
  logText="Riv comes off the ridge with burrs in her furs and the flat calm she only wears when something has impressed her. \"They're good,\" she says, which from Riv is an alarm. \"Camp's laid like they've done it a hundred times. No drink, no boasting, sentries that actually watch. This isn't a war-band smelling loot. It's a thing that's been pointed. There's no soft seam to roll a trick down, either — I looked.\""..NL..NL.."She crouches and scratches the ridgeline into the dirt. \"Their leader walks the line every watch. Alone, no guard, like he's daring something to try him. If you want to talk to him instead of fight him, he's a man who'll come out to meet you. He wants to be met. Wants to say his piece. Hunters know that look — someone who thinks he's right and is sick of no one believing it. And one more thing, free: whichever way you jump at that gate, I'll hold the river road. Pilgrims run, they run past me. That part's mine, and it's made.\"",
  location="ironwood_siege_lines",
  npc="Riv",
  choices={
    {title="\"He wants to talk. Good. Return to the court.\"", desc="Back to the hub", leadsTo="a21_hub", flag="a21_riv_parley_hint", karma=1,
     recap="Riv read Ironwood's war-leader as a man hungry to be heard, and pledged to hold the river road no matter your choice."},
    {title="\"You're certain — no weakness in their lines?\"", desc="Press for a military edge", leadsTo="a21_hub", flag="a21_riv_no_seam", karma=0,
     recap="Riv was honest that no clean weakness existed in Ironwood's lines; whatever you chose would be loud and costly."},
  },
}

-- =====================================================================
-- CROSSROADS — the hard strategic choice (branch point)
-- =====================================================================
S.a21_crossroads = {
  id="a21_crossroads", act=21, seq=6, lane=3,
  title="The Inner Gate",
  branchName="The Last Door",
  branchDesc="At the inner gate of the Terraces you stop deliberating. Ironwood's horn sounds again on the ridge. Four roads open before you, and choosing one closes the rest.",
  desc="Commit: shield the pilgrims, drown the Archive, turn the seals, or parley.",
  logTitle="Four Roads, One Horn",
  logText="You climb to the inner gate as the second horn rolls down off the ridge — closer-spaced than the first. Patient still, but counting. Behind you the bells; below you the seals; above you the banners. Everything you have learned these three days narrows here to a single act, and the world will be a different shape on the other side of it."..NL..NL.."You can spend your whole strength shielding the unarmed and let Ironwood have the Archive. You can drown the basin and deny them a prize at the cost of every mercy-Thread and every answer. You can seize the Archive's authority and turn their own formations against them, winning the gate and proving their creed. Or you can walk up the ridge under a parley-branch and ask the war-leader, to his face, why he hunts the Archives at all."..NL..NL.."The horn sounds a third time. Choose.",
  location="reliquary_terraces",
  choices={
    {title="Shield the pilgrims; let the Archive fall", desc="Compassion — save lives, surrender the prize", leadsTo="a21_branch_shield", flag="a21_chose_shield", karma=14, major=true,
     locksOut={"Drown The Archive Forever","Turn Their Own Threads","Parley At The Branch"}, lockFlag="a21_left",
     recap="You spent everything shielding the fleeing faithful, surrendering the Second Archive to Ironwood to save the unarmed."},
    {title="Drown the Archive forever", desc="Pragmatism — deny everyone, lose the answers", leadsTo="a21_branch_drown", flag="a21_chose_drown", karma=-2, major=true,
     locksOut={"Shield The Pilgrims First","Turn Their Own Threads","Parley At The Branch"}, lockFlag="a21_left",
     recap="You collapsed the basin, burying the Second Archive — its mercy-Threads and its answers — beyond anyone's reach, Ironwood's included."},
    {title="Turn Ironwood's own Threads against them", desc="Ambition — win decisively, prove their creed", leadsTo="a21_branch_turn", flag="a21_chose_turn", karma=-16, major=true,
     locksOut={"Shield The Pilgrims First","Drown The Archive Forever","Parley At The Branch"}, lockFlag="a21_left",
     recap="You woke the Archive's authority and unmade Ironwood's host with it — winning utterly, and proving their creed that the Archive is a weapon."},
    {title="Parley with the war-leader", desc="Curiosity — learn the hidden purpose", leadsTo="a21_branch_parley", flag="a21_chose_parley", karma=4, major=true,
     locksOut={"Shield The Pilgrims First","Drown The Archive Forever","Turn Their Own Threads"}, lockFlag="a21_left",
     recap="You went up the ridge under a parley-branch to ask Ironwood's war-leader why he hunts the Archives at all."},
  },
}

-- =====================================================================
-- BRANCH A — Shield the Pilgrims (compassion)
-- =====================================================================
S.a21_branch_shield = {
  id="a21_branch_shield", act=21, seq=7, lane=0,
  title="The Column Runs",
  branchName="Shield The Pilgrims First",
  branchDesc="You put your full strength between Ironwood and the fleeing faithful. The seals break, the Archive is theirs — but the column reaches the river road alive, and you walk out with empty hands and a clear conscience.",
  desc="You save the unarmed and surrender the Archive to Ironwood.",
  logTitle="Hands Open, Conscience Clear",
  logText="You give the word and the basin empties upward and out — the column pouring down the cistern-path while Kessen holds the breach gentle behind them and Riv's people anchor the river road. You stand at the broken seam of the outer seals with your full strength bared, the only thing in the basin Ironwood cannot simply walk through."..NL..NL.."They come, and you hold, and you give ground only as fast as the slowest child can run. Behind you the Second Archive opens to Ironwood like a flower to a hand that means to crush it. You feel its mercy-Threads pass out of your keeping forever — every kindness the Architects buried here, now a foundry for a sect that believes the strong are owed the world. It is the worst thing you have ever surrendered."..NL..NL.."And the column lives. Every one of them. At the river road, an old pilgrim who walked a thousand li grips your sleeve, weeping, and you have no answers to give him, only a road, and the fact that he is alive to walk it. Some prices you pay because the alternative is a self you could not live inside.",
  location="archive_outer_seals",
  nextStep="a21_exit",
}

-- =====================================================================
-- BRANCH B — Drown the Archive (pragmatism)
-- =====================================================================
S.a21_branch_drown = {
  id="a21_branch_drown", act=21, seq=7, lane=5,
  title="A Hundred Fathoms",
  branchName="Drown The Archive Forever",
  branchDesc="You pull the cistern-keys out of true and fold the basin shut. The Second Archive goes under stone and black water — denied to Ironwood, and to you, and to the world, with all its mercy and all its answers.",
  desc="You bury the Archive beyond anyone's reach.",
  logTitle="Stone Closes Over",
  logText="Kessen does not argue. He shows you the keys, and his hands shake, and then yours are the ones pulling them — out of true, out of sequence, the spiral undone glyph by glyph. The basin groans like a living thing turning over in its sleep. Then the floor of the world drops, and the Architects' sea rushes up to take what was theirs."..NL..NL.."The Second Archive sinks. You watch the last of the outer seals slide under black water — the binding-Threads, the yielding-Threads, the mercy the Architects wove against the next tearing of the world, and whatever answer you crossed mortal kingdoms to find. All of it, folding under a hundred fathoms of stone that no one will ever lift. Ironwood's horn changes pitch on the ridge: surprise, then fury. They came for a forge and you have given them a grave."..NL..NL.."It is the surest thing you have ever done and the coldest. No one holds this weapon now. No one reads this kindness. You have made the world a little safer and a little poorer in the same breath, and the silence where the Archive's hum used to be will follow you a long way south. Some doors you close knowing exactly what you are sealing on the other side.",
  location="archive_outer_seals",
  nextStep="a21_exit",
}

-- =====================================================================
-- BRANCH C — Turn Ironwood's Threads (ambition)
-- =====================================================================
S.a21_branch_turn = {
  id="a21_branch_turn", act=21, seq=7, lane=4,
  title="The Forge Wakes",
  branchName="Turn Their Own Threads",
  branchDesc="You wake the Archive's authority from the seals and reach out through it into Ironwood's formations. Their host unmakes itself where it stands. You win the gate utterly — and prove, with your own hands, that the Architects' work is a weapon.",
  desc="You weaponize the Archive and shatter Ironwood's host.",
  logTitle="Won, and Proven Right",
  logText="Kessen teaches you the authority and then steps back from you, and there is something in his face you choose not to read. You lay your will against the outer seals and the Archive answers — not as a record now, but as a forge, exactly as Ironwood always said it would. Its binding-Threads run out from you like roots seeking, and they find what an army is made of: arrays, banners, the keyed ground beneath ten thousand boots."..NL..NL.."You close your hand. On the ridge, Ironwood's host comes apart. Their formations turn inward at your command, their war-array unweaving itself, their banners falling not to your blade but to their own law made suddenly, perfectly obedient to you. The horn cuts off mid-call. It is the most complete victory you have ever taken, and it costs you nothing of blood — only the argument."..NL..NL.."Because every pilgrim in the basin watched you do it. They watched the Archive become a weapon in your hands as smoothly as Ironwood ever promised it could, and the thing they carry away is not that you saved them but that the war-leader was right about what these places are for. You have won the gate and lost the meaning of it. The mercy-Threads are still down there, intact — and you know now, with a certainty that will not leave, that you would use them too.",
  location="archive_outer_seals",
  nextStep="a21_exit",
}

-- =====================================================================
-- BRANCH D — Parley with the War-Leader (curiosity) — dialogue (Dawei)
-- =====================================================================
S.a21_branch_parley = {
  id="a21_branch_parley", act=21, seq=7, lane=2,
  title="Under the Parley-Branch",
  branchName="Parley At The Branch",
  branchDesc="You walk up the ridge under a green branch to meet Ironwood's war-leader. He is not what you expected — and as he speaks, Dawei goes white beside you, recognizing a face out of Shuren's past.",
  desc="Meet Ironwood's commander; Dawei recognizes him from Shuren's past.",
  logTitle="The Man on the Ridge",
  logText="You climb the ridge under a cut branch, Dawei a half-step behind you, and the host opens to let you through as though it had been waiting. The war-leader meets you alone, as Riv said he would — a lean, grey-eyed man with old burns laddering one forearm and the stillness of someone who has rehearsed this meeting for years."..NL..NL.."\"The thief, in the flesh,\" he says, but without heat, almost with relief. \"I half expected you to hide behind your walls and make me dig you out. Good. I would rather you heard it than read it off your corpse. You think I came for a sword. Everyone thinks I came for a sword. Let me tell you what the Architects actually left down there, and why I have spent my life trying to reach it before someone like you buried it out of kindness.\""..NL..NL.."Beside you, Dawei makes a small sound. He has gone the color of ash, staring at the war-leader's burned arm, at his face, like a man seeing a drowned friend walk out of the river.",
  location="ironwood_siege_lines",
  npc="Dawei",
  choices={
    {title="\"The second answer. Say it plainly.\"", desc="Ask the war-leader his purpose", leadsTo="a21_parley_purpose", flag="a21_parley_purpose", karma=2,
     recap="You asked the war-leader to name the 'second answer' the Architects buried, plainly and now."},
    {title="\"Dawei. You know him. Who is he?\"", desc="Turn to your shaken companion", leadsTo="a21_parley_dawei", flag="a21_parley_dawei", karma=3,
     recap="You turned from the war-leader to Dawei, who had recognized the man out of Shuren's past."},
  },
}

S.a21_parley_purpose = {
  id="a21_parley_purpose", act=21, seq=8, lane=1,
  title="The Second Answer",
  branchName="The Architects' Other Door",
  branchDesc="The war-leader explains it: the Architects left two ways to rebuild a broken world — the mercy you chose, and a harder law that does not depend on anyone choosing to be kind. Ironwood hunts the second because they no longer believe in the first.",
  desc="The war-leader reveals the Architects' hidden second design.",
  logTitle="Two Ways to Mend a World",
  logText="\"When the world tore in the Collapse,\" the war-leader says, \"the Architects argued how to mend it. Most chose what you chose — threads of mercy, a world held together by the hope that beings would be gentle when they could. Nine threads of trust. Beautiful. Fragile.\" He says it the way a man says the name of someone who left him."..NL..NL.."\"But some of them did not believe in that hope. They had watched the Collapse. So they wrote a second answer and hid it in the Archives — a law that does not ask anyone to be kind. A world that simply cannot tear, because force is bound to consequence at the root of it, whether the strong wish it or not. We do not want a sword, thief. We want to finish the argument the Architects never settled. That is in the Second Archive. It is in the Third, wherever it sleeps. The only question left is whether you bury it, wield it, or help me finish reading it.\"",
  location="ironwood_siege_lines",
  npc="Dawei",
  choices={
    {title="\"Who pointed you south? Dawei — you know him.\"", desc="Hunt the hidden hand", leadsTo="a21_parley_dawei", flag="a21_purpose_to_dawei", karma=2,
     gate=function(G) return G.flags and not G.flags.a21_parley_dawei end,
     recap="You pressed the war-leader on who had guided Ironwood south — and turned to Dawei, who had gone white at the man's face."},
    {title="\"A second answer.\" Take what you've learned and withdraw.", desc="Toward the act's end", leadsTo="a21_exit", flag="a21_parley_withdraw", karma=2,
     recap="You took the knowledge of the Architects' 'second answer' down off the ridge — intelligence bought with three days instead of blood."},
  },
}

S.a21_parley_dawei = {
  id="a21_parley_dawei", act=21, seq=8, lane=2,
  title="A Face from the River",
  branchName="Dawei's Recognition",
  branchDesc="Dawei names the war-leader: he marched with Shuren, before the road forked, and was thought dead at Hollow Ford. The man who hunts the Archives carries Shuren's old dissent in his bones — and the Third Archive is where both halves of that argument converge.",
  desc="Dawei reveals the war-leader's tie to Shuren and the Third Archive.",
  logTitle="Before the Road Forked",
  logText="Dawei's voice is barely there. \"I know you,\" he says to the war-leader. \"You were with Shuren. Before — before the Throne, before any of this. You burned that arm pulling someone out of the formation-fire at Hollow Ford. I was twenty paces back. I thought you died in the second collapse.\""..NL..NL.."The war-leader's grey eyes do not leave Dawei's face. \"I nearly did. And then I spent the years since asking the question Shuren asked and the rest of you ran from — what if mercy is not enough? What if a kind world is just a world waiting to tear again?\" Something passes between the two men, old grief and older argument, and Dawei looks like the ground has gone out from under him."..NL..NL.."To you, low, Dawei says: \"This is real. He marched with Shuren. If he's hunting the Archives for a second answer — then Shuren may be too, wherever Shuren went. And the Third Archive, the hidden one, is the prize they're both walking toward. We didn't end anything at the Throne. We just lost sight of where the other half of the argument was going.\"",
  location="ironwood_siege_lines",
  npc="Dawei",
  choices={
    {title="\"Then I need to find the Third Archive first. Withdraw.\"", desc="Toward the act's end", leadsTo="a21_exit", flag="a21_dawei_withdraw", karma=3,
     recap="With Dawei's revelation tying Ironwood to Shuren and the hidden Third Archive, you withdrew from the ridge to act on what you'd learned."},
    {title="\"The second answer — say it before I go.\"", desc="Hear the purpose too", leadsTo="a21_parley_purpose", flag="a21_dawei_to_purpose", karma=2,
     gate=function(G) return G.flags and not G.flags.a21_parley_purpose end,
     recap="Before leaving the ridge, you also had the war-leader name the Architects' 'second answer' in full."},
  },
}

-- =====================================================================
-- SPINE EXIT
-- =====================================================================
S.a21_exit = {
  id="a21_exit", act=21, seq=9, lane=3,
  title="After the Gate",
  branchName="The Discovery Phase Closes",
  branchDesc="However you met Ironwood at the gate, the discovery of the Second Archive is over. What remains is consequence — and a road that now bends, unmistakably, toward the hidden Third Archive.",
  desc="The siege resolves; the hunt turns toward the Third Archive.",
  logTitle="The Road Bends South",
  logText="Whatever you chose at the inner gate, the thing that brought you across the mortal kingdoms is finished. The Second Archive is shielded-and-lost, or drowned, or made a weapon, or left contested under a new and stranger understanding — but it is no longer a discovery to be made. It is a decision that has been made, and decisions, unlike discoveries, follow you."..NL..NL.."Your companions gather in the grey hour before dawn — Wei Lan with her closed ledger, Kessen quiet at the seals, Riv down from the river road, Dawei carrying the weight of a face from Hollow Ford. The bells have finally stopped. In the hush you can feel how much the world has shifted under these three days: the Architects' argument is not settled history but a live thing, and somewhere to the south the Third Archive sleeps with the rest of the answer inside it."..NL..NL.."Ironwood at the gate was the end of seeking and the beginning of reckoning. Whatever you carry away from this basin — empty hands, cold certainty, a terrible victory, or a head full of dangerous knowledge — you carry it toward the hidden Archive now, and toward the half of the Architects' argument you have not yet had to answer. The road bends. You follow it.",
  location="reliquary_terraces",
  nextStep="a22_entry",
}

M.STEPS = S
return M
