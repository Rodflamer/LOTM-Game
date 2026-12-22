-- XianStory117: Act 17 — Kingdoms of Borrowed Light (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 17 — KINGDOMS OF BORROWED LIGHT
-- The southward Thread runs through a mortal border at war over a
-- "sky that sings." The player, near-immortal among the powerless,
-- must weigh what a cultivator owes a world that cannot see them.
-- Hub: Heshan Gate. NPCs: Riv, Wei Lan, Scholar Yuen, (Queen Sable).
-- =====================================================================

S.a17_entry = {
  id="a17_entry", act=17, seq=0, lane=3,
  title="Below the Cloud-Line",
  branchName="The Descent To Mortal Lands",
  branchDesc="The road south leaves the cultivator-realms and drops into kingdoms where Qi is rumor and the Architects are bedtime myth — and where a sky has begun to sing.",
  desc="You descend into the mortal kingdoms, following the singing Thread.",
  logTitle="The Stair Of Ten Thousand Steps",
  logText="The cultivator-lands end the way a cliff ends. One morning the spirit-veins thin beneath your feet, the cleansed air turns ordinary, and the road tips downward into haze. Below lies a patchwork of mortal kingdoms — fields, smoke, walled towns no taller than a man could raise with mortal hands and mortal years. Scholar Yuen walks with star-charts pressed to his chest, flinching at the openness. Riv walks easy, reading the land like a page she has read before."..NL..NL.."At a ridge above the marches you stop and listen with more than ears. There is a note in the heavens — the southward Thread, Architect-work, humming where it crosses the deformed seam of a contested border. To you it reads like a sentence half-spoken; a machine, not a god. To the kingdoms below it is a sky that sings since the rebuilding, an omen each petty prince claims chose his banner. 'They think a god woke up under their feet,' Riv says, spitting over the ridge. 'They're killing each other over a noise.' 'A machine woke up,' Yuen whispers. 'And we are the only people within a hundred li who know the difference.' Below, a walled caravan-city straddles the only safe road through. Heshan Gate. Everything that passes between the warring crowns passes through it — including you.",
  location="contested_border_marches",
  nextStep="a17_hub",
}

-- ============================ THE HUB =================================
S.a17_hub = {
  id="a17_hub", act=17, seq=2, lane=3,
  title="Heshan Gate",
  branchName="The Walled Caravan-City",
  branchDesc="Heshan Gate: customs-houses and counting-rooms, spies in every teahouse, a young queen who has noticed you do not belong to her world. Linger, gather, talk — then choose how to cross.",
  desc="Hub. The caravan-city between two warring crowns. Gather, talk, and decide.",
  logTitle="The Gate Between Crowns",
  logText="Heshan Gate is a city built to take a toll on everything. Its streets are stacked customs-houses, weigh-stations, and counting-rooms; its gutters run with three currencies and a dozen tongues. Both warring kingdoms keep spies here under thin disguise, because Heshan is neutral the way a knife-edge is neutral — it belongs to whoever bleeds last. You take rooms above a teahouse whose owner asks no names. Riv vanishes into the under-city to listen. Yuen spreads his charts to triangulate the Thread's wound from inside the walls."..NL..NL.."And word reaches you faster than it should: the city's host-sovereign — a young queen named Sable, who holds Heshan as neutral ground between her warring neighbors — has heard there are travelers in her gate who came down from the *north*, from the cloud-line, where no caravan comes from. She would like to meet you. She is, the message says, *curious.*"..NL..NL.."(This is a hub. Visit the excursions, cultivate or trade, then choose how to cross the marches.)",
  location="heshan_gate_city",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a17_loop_meditate", title="Cultivate on the city wall", desc="Draw on the singing Thread that crosses the marches.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a17_loop_toll", title="Run a caravan toll-ledger", desc="Mortal coin is easy when you can weigh truth from lies.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 4 end},
  },
  choices={
    {title="Walk to the customs-house with Scholar Yuen", desc="Help triangulate the Thread's wound from the records.", leadsTo="a17_yuen_survey", flag="a17_saw_yuen",
     recap="You worked the customs records with Scholar Yuen to find where the Thread cut the land."},
    {title="Descend into the under-city to find Riv", desc="Learn the smuggler-roads and who is really fighting.", leadsTo="a17_riv_streets", flag="a17_saw_riv",
     recap="You went down into Heshan's under-city to hear what Riv had learned."},
    {title="Walk the toll-market", desc="Buy, sell, and take the city's pulse.", leadsTo="a17_market", flag="a17_saw_market",
     recap="You walked Heshan's toll-market to gather supplies and rumor."},
    {title="Answer Queen Sable's summons", desc="Meet the young queen who knows you are not from here.", leadsTo="a17_queen_audience", flag="a17_saw_queen",
     recap="You answered the summons of Queen Sable, who had noticed you are not of this world."},
    {title="Leave Heshan and cross the marches", desc="Commit to a way through — the city is behind you.", leadsTo="a17_crossroads", flag="a17_left", major=true, lockFlag="a17_left",
     recap="You left the shelter of Heshan Gate to cross the contested border."},
  },
}

-- ============ HUB EXCURSION: YUEN (two-node dialogue) ================
S.a17_yuen_survey = {
  id="a17_yuen_survey", act=17, seq=3, lane=2,
  title="The Customs-House Records",
  branchName="Triangulating The Wound",
  branchDesc="Scholar Yuen uses generations of toll-records to show how the singing Thread has bent the border's land — and, it seems, its people.",
  desc="Help Yuen read the Thread's distortion from mortal record-keeping.",
  logTitle="What The Ledgers Remember",
  logText="The great customs-house keeps two centuries of crossing-ledgers, because Heshan taxes memory as readily as grain. Yuen spreads them like a man laying out bones. 'Look,' he breathes. 'Before the rebuilding, caravans crossed the marches in four days. After — some take three, some six, over the *same road.* Distance is not holding still out there. The Thread's wound is stretching the land like wet cloth.'"..NL..NL.."He turns another page and his hands stop. 'And the desertions. Soldiers from both kingdoms, walking off the line near the seam — not fleeing the war. Walking *toward* the singing. The records call them moon-touched.' He looks up, frightened and exhilarated at once. 'Player — the Thread is not only deforming the ground. It is deforming the *minds* that stand too long beside it. We could measure exactly how, if we went to the seam itself.'",
  location="heshan_gate_city",
  npc="Scholar Yuen",
  choices={
    {title="'Then the data matters more than the war.'", desc="Yuen finds an ally in pure inquiry.", leadsTo="a17_yuen_resolve", flag="a17_yuen_curious", karma=2,
     recap="You told Yuen the Thread's distortion was worth studying even while the war burned."},
    {title="'The data can wait. People are walking into it.'", desc="Press the human cost of the singing.", leadsTo="a17_yuen_resolve", flag="a17_yuen_humane", karma=6,
     recap="You reminded Yuen that the moon-touched were people, not data points."},
    {title="Return to Heshan Gate", desc="Back to the hub.", leadsTo="a17_hub", flag="a17_yuen_return",
     recap="You left the customs-house and returned to the city."},
  },
}

S.a17_yuen_resolve = {
  id="a17_yuen_resolve", act=17, seq=3, lane=2,
  title="A Scholar's Resolve",
  branchName="Yuen Marks The Seam",
  branchDesc="Yuen commits the coordinates of the Thread's wound to memory, whatever you decide to do at the border — and says aloud the thing that frightens him.",
  desc="Yuen prepares the survey — the seam can be mapped if you go there.",
  logTitle="The Anxious Cartographer",
  logText="Yuen copies a final figure and rolls the chart with shaking care. 'I have it. The wound crosses the marches at a place the locals call the Glasswater — a dry riverbed that rings when you walk it. If we ever stand there, I can measure the deformation precisely. The first true record of an Architect-line caught in the act of bending the world.'"..NL..NL.."He hesitates, then says the quiet thing. 'I know the war is louder. I know a thousand people may die while I count distances. I am not certain that makes the counting wrong. Someone has to *know* what these works do, or we keep waking them by accident forever.' He tucks the chart away. 'The decision is yours. I will follow it. But the Glasswater will be there, whatever you choose.'",
  location="heshan_gate_city",
  npc="Scholar Yuen",
  choices={
    {title="Return to Heshan Gate", desc="Carry Yuen's map back to the city.", leadsTo="a17_hub", flag="a17_yuen_mapped",
     recap="You returned to Heshan with Yuen's map of the Glasswater seam in hand."},
  },
}

-- ============ HUB EXCURSION: RIV (single rich dialogue) ==============
S.a17_riv_streets = {
  id="a17_riv_streets", act=17, seq=3, lane=4,
  title="The Under-City",
  branchName="Riv's Smuggler-Roads",
  branchDesc="Below Heshan's counting-rooms runs a second city of tunnels and oaths. Riv has read it — and read the war it feeds — and tells you, plainly, what a near-immortal owes a war that is none of theirs.",
  desc="Riv shares the smuggler-ways and her blunt counsel on power and restraint.",
  logTitle="Where The Tunnels Run",
  logText="Riv has found, in two days, the part of Heshan no toll touches — a damp underworld of smuggler-tunnels and people who move cargo no crown is allowed to know about. She meets you by a tallow lamp, more at ease than she has been since the cloud-line. 'Up there it's all banners and honor,' she says. 'Down here it's the truth. Two kings, both broke, both lying to their soldiers that the singing means *they* were chosen. Neither can win. Neither can stop. That's a siege.' She taps the wall. 'But these tunnels run under the whole marches — old caravan-ways from before the war. I could take the party across disguised as mortal traders. Nobody fights us, nobody sees us, the war grinds on exactly as it would if we'd never come.'"..NL..NL.."She watches your face. 'You've got that look. The one where you're wondering if you *should* just end their war, seeing as you could.' She chooses her next words, which for her is rare. 'I track beasts. A wolf killing a deer isn't evil — it's the shape of the thing. Ride in and stop every kill and there's no wild left, just a zoo you have to feed forever. You break their siege with one hand and you teach every mortal in the south that gods walk among them. Then they spend a thousand years praying to you instead of governing themselves.' She holds up a scarred finger. 'But I've also watched a winter kill a whole valley of deer when I could've thinned the wolves and saved them. Restraint isn't always wisdom. Sometimes it's just a clean way to do nothing. I'll give you the quiet road if you want it. I won't think less of you either way. Don't make me give a prettier answer than that.'",
  location="heshan_gate_city",
  npc="Riv",
  choices={
    {title="'If I walk past this war, I'm letting people die.'", desc="Push back on the discipline of restraint.", leadsTo="a17_riv_streets", flag="a17_riv_pushed", karma=1,
     gate=function(G) return G.flags and not G.flags.a17_riv_pushed end,
     recap="You pushed back on Riv — restraint can be just a clean way to do nothing."},
    {title="'Map me the tunnels. I want the quiet road ready.'", desc="Have Riv prepare the unseen crossing.", leadsTo="a17_hub", flag="a17_riv_tunnels", karma=-1,
     recap="You had Riv ready the smuggler-tunnels in case you chose to cross unseen."},
    {title="Return to Heshan Gate", desc="Climb back to the streets above.", leadsTo="a17_hub", flag="a17_riv_return",
     recap="You climbed out of the under-city, turning Riv's counsel over in your mind."},
  },
}

-- ==================== HUB EXCURSION: MARKET ==========================
S.a17_market = {
  id="a17_market", act=17, seq=3, lane=5,
  title="The Toll-Market",
  branchName="Three Currencies, One Gate",
  branchDesc="Heshan's market is where the war's hunger shows plainest — and where a deadline now hangs over the road south, sharp as the toll-keeper's scale.",
  desc="Trade and gather rumor; learn the siege is closing on the seam.",
  logTitle="The Price Of The Singing",
  logText="The toll-market is loud with the war's distortions. Salt costs a soldier's monthly pay. A charm 'blessed by the singing sky' costs more, and sells faster. Refugees from the marches trade heirlooms for passage-tokens north, away from the seam that hums in their dreams. To you, holding spirit-stones worth a kingdom's ransom, it is a city of people drowning slowly in a war they did not start over a sound they cannot understand."..NL..NL.."A token-seller, seeing your foreign coin, leans close. 'Whatever you mean to do, traveler, do it soon. The west king moves his siege-engines to the Glasswater within the tenday. After that the road south closes for a season — or forever.' The deadline settles over Heshan like a held breath.",
  location="heshan_gate_city",
  choices={
    {title="Lay in supplies for the crossing", desc="Spend stones; ready the party for the marches.", leadsTo="a17_market", flag="a17_provisioned",
     gate=function(G) return G.flags and not G.flags.a17_provisioned end,
     recap="You provisioned the party at the toll-market for whatever road you would take."},
    {title="Ask Yuen to re-check his survey against this deadline", desc="Return to the customs-house with the new urgency.", leadsTo="a17_yuen_survey", flag="a17_market_to_yuen",
     gate=function(G) return G.flags and not G.flags.a17_yuen_mapped end,
     recap="The market's deadline sent you back to press Yuen on his survey."},
    {title="Return to Heshan Gate", desc="Back to the hub.", leadsTo="a17_hub", flag="a17_market_return",
     recap="You left the toll-market and its rumor of the closing road."},
  },
}

-- ====== HUB EXCURSION: THE QUEEN (two-node dialogue) + WEI LAN ======
S.a17_queen_audience = {
  id="a17_queen_audience", act=17, seq=4, lane=1,
  title="The Young Queen",
  branchName="Queen Sable Of Heshan",
  branchDesc="Sable holds Heshan as neutral ground between two warring crowns. She is young, sharp, and she has worked out that you are something her world has no word for.",
  desc="Queen Sable receives you — and names what you are.",
  logTitle="She Who Keeps The Gate Neutral",
  logText="Queen Sable receives you not in a throne-room but in a counting-hall, surrounded by ledgers, which tells you what kind of sovereign she is. She is perhaps twenty, with the still face of someone who learned to rule by surviving. She wastes no flattery. 'You came down the north stair,' she says. 'No caravan comes down the north stair. The cloud-line is a wall my grandmothers called the roof of the world.'"..NL..NL.."She studies you without fear, which is itself a kind of courage. 'My neighbors fight over a singing sky they think is a god. I keep this gate neutral so that when they have finished bleeding, there is still a road, still a market, still a south worth inheriting. And then you walk in — quiet, unhurried, untouched by a war that is eating my world. You are not a trader. I think you are one of the *singing-sky people.* I think you could end the siege in an afternoon, or ignore it entirely, and either way it costs you nothing.' She folds her hands. 'So I would like to understand you. Before I decide whether to fear you.'",
  location="heshan_gate_city",
  npc="Wei Lan",
  choices={
    {title="'I could end your war. I am weighing whether I should.'", desc="Tell her the truth of your power and your doubt.", leadsTo="a17_queen_truth", flag="a17_told_queen_truth", karma=4,
     recap="You told Queen Sable the truth: you could end her war, but were unsure you should."},
    {title="'What would you have me do, if I could do anything?'", desc="Turn the question back on the sovereign.", leadsTo="a17_queen_truth", flag="a17_asked_queen", karma=2,
     recap="You asked the queen what she would have a near-immortal do for her kingdom."},
    {title="'I am only a traveler. The singing is on my road, not yours.'", desc="Stay guarded; the audience cools.", leadsTo="a17_wei_lan_offer", flag="a17_guarded_queen", karma=-3,
     recap="You stayed guarded with the queen — and a sect-master's note found you afterward."},
  },
}

S.a17_queen_truth = {
  id="a17_queen_truth", act=17, seq=5, lane=1,
  title="A Sovereign's Asking",
  branchName="The Queen's Plea And Warning",
  branchDesc="Sable, knowing what you are, makes her case — and warns you of its cost in the same breath. A rival sect-master has been listening at her court.",
  desc="The queen counsels you on power and consequence; Wei Lan steps from the gallery.",
  logTitle="What A Mortal Queen Knows Of Gods",
  logText="Sable takes the truth without flinching. 'Then I will tell you what I would have you do, and then why you should not.' She walks the counting-hall. 'I would have you shatter the west king's siege-engines and the east king's levies both, in one afternoon, and stand over the field so neither dares lift a spear again. Thousands of my people would live who will otherwise die at the Glasswater.'"..NL..NL.."'And then,' she says, softer, 'every child in the south grows up knowing the heavens send champions to those they favor — that power, not law, decides. My grandmothers spent three hundred years teaching these kingdoms to settle by treaty instead of by prophet. You would unteach it in an afternoon. The peace you buy with your hands is a peace they can never make with their own.' From the gallery a measured voice cuts in — Wei Lan, the southern sect-master, clearly admitted to this court before you. 'Or,' Wei Lan says smoothly, 'there is a third road, that costs the queen nothing and the player less. Shall I speak it, Majesty?'",
  location="heshan_gate_city",
  npc="Wei Lan",
  choices={
    {title="'Speak it, Wei Lan.'", desc="Hear the sect-master's proposal.", leadsTo="a17_wei_lan_offer", flag="a17_heard_wei_lan", karma=0,
     recap="You let Wei Lan put forward the third road in front of the queen."},
    {title="'I have heard enough counsel. The choice is mine.'", desc="End the audience; carry it to the crossroads.", leadsTo="a17_hub", flag="a17_queen_done", karma=1,
     recap="You closed the audience, the queen's warning ringing in you."},
  },
}

S.a17_wei_lan_offer = {
  id="a17_wei_lan_offer", act=17, seq=5, lane=0,
  title="The Sect-Master's Bargain",
  branchName="Wei Lan's Proposal",
  branchDesc="Wei Lan wants what you know of the singing Thread. In exchange: safe passage south and a sect foothold built on that knowledge — the mission advanced on borrowed political capital.",
  desc="Wei Lan offers a trade: the Sky-Song's secret for a foothold in the south.",
  logTitle="An Arrangement Of Mutual Benefit",
  logText="Wei Lan receives you in rooms already half a sect-hall — disciples, ledgers, a map of the southern kingdoms with Heshan circled. 'Let us not pretend,' Wei Lan begins. 'You know what the singing sky truly is. An Architect's line, humming where it crosses the seam. The kings think it a god. *I* know it is leverage.'"..NL..NL.."'My proposal: teach me what the Thread is — how it bends the land, why it sings, what it wants. I will use that to broker between the crowns. I will tell them the sky wills peace, and I will be believed, because I will be the only one who can speak its language. In exchange, my sect grants your party safe passage south, supplies, and standing — a foothold in every court between here and the sea. You advance your mission on my political capital. I rise on your knowledge. Everyone profits.' Wei Lan smiles thinly. 'It is not heroic. It is merely *workable.* And you reach the Second Archive a full season faster.'",
  location="heshan_gate_city",
  npc="Wei Lan",
  choices={
    {title="'I will not arm a sect with the Architects' secrets.'", desc="Refuse; return to weigh the honest roads.", leadsTo="a17_hub", flag="a17_refused_wei_lan", karma=8,
     recap="You refused to hand Wei Lan the Architects' secrets as a political weapon."},
    {title="'We have terms — but I choose what you are told.'", desc="Tentatively accept, on your conditions.", leadsTo="a17_hub", flag="a17_open_to_deal", karma=-2,
     recap="You left Wei Lan's offer open, meaning to control what the Thread's secret became."},
  },
}

-- ===================== THE COMMITTING CROSSROADS =====================
S.a17_crossroads = {
  id="a17_crossroads", act=17, seq=6, lane=3,
  title="The Glasswater Road",
  branchName="Four Ways Across",
  branchDesc="The marches lie before you and the war is closing on the Glasswater seam. How you cross will decide what the south remembers of you — and the paths do not rejoin.",
  desc="At the city's edge you must choose how to cross the contested border.",
  logTitle="What A Cultivator Owes",
  logText="At Heshan's southern gate the marches open before you — a scarred land humming along its wounded seam, and on it two armies grinding toward each other at the dry riverbed called the Glasswater. The siege is days from its worst. Yuen has the survey ready. Riv has the tunnels mapped. Wei Lan's offer, taken or refused, hangs in the air. And the queen's warning rides in your chest like a second pulse: *the peace you buy with your hands is a peace they can never make with their own.*"..NL..NL.."Four roads lie before you, and they fork too sharply to walk more than one. Descend into the war openly and *end* it — saving thousands now, and teaching the mortal south forever that gods walk among them. Trade the singing sky's secret to Wei Lan for a sect-brokered passage and footholds all the way to the sea. Let Riv smuggle you across disguised as mortals, leaving the war to run its own course untouched. Or go to the seam itself and *map* the Thread's wound while the siege burns on without you. Choose.",
  location="contested_border_marches",
  choices={
    {title="Break the siege. End their war with your hands.", desc="Compassion: save thousands now; show mortals that gods walk among them.", leadsTo="a17_break_siege", flag="a17_chose_break", karma=14, major=true,
     locksOut={"Wei Lan's Proposal","Riv's Quiet Crossing","Mapping The Wound"},
     recap="You chose to descend into the war openly and shatter the siege to force a peace."},
    {title="Sell the Sky-Song to Wei Lan for passage south.", desc="Ambition: advance the mission on borrowed political capital.", leadsTo="a17_sell_skysong", flag="a17_chose_sell", karma=-6, major=true,
     locksOut={"Break The Siege","Riv's Quiet Crossing","Mapping The Wound"},
     gate=function(G) return G.flags and not G.flags.a17_refused_wei_lan end,
     recap="You chose to trade the Thread's secret to Wei Lan for safe passage and a southern foothold."},
    {title="Let Riv smuggle the party across unseen.", desc="Pragmatism: respect a balance not yours; abandon the war to its course.", leadsTo="a17_walk_unseen", flag="a17_chose_walk", karma=-2, major=true,
     locksOut={"Break The Siege","Wei Lan's Proposal","Mapping The Wound"},
     recap="You chose to slip across the marches disguised as mortals, leaving the war untouched."},
    {title="Go to the Glasswater seam and map the Thread's wound.", desc="Curiosity: gather crucial data while the siege grinds on without you.", leadsTo="a17_map_wound", flag="a17_chose_map", karma=-4, major=true,
     locksOut={"Break The Siege","Wei Lan's Proposal","Riv's Quiet Crossing"},
     recap="You chose to survey the Thread's deformation at the seam while the war burned on without you."},
  },
}

-- ===================== BRANCH A: BREAK THE SIEGE =====================
S.a17_break_siege = {
  id="a17_break_siege", act=17, seq=7, lane=0,
  title="Break The Siege",
  branchName="Break The Siege",
  branchDesc="You walk into the war openly and end it with a single demonstration of power — thousands live, and the mortal south learns, forever, that gods are real. Queen Sable comes to you on the stilled field and makes you look at what you have begun.",
  desc="You shatter both armies' will to fight, force a peace, and reap the miracle's weight.",
  logTitle="The Afternoon The Sky Came Down",
  logText="You walk onto the Glasswater between the armies as the first volleys loose, and you let them see what you are. You do not kill. You unmake the *means* of killing — siege-engines fold like wet paper, drawn bows go slack, a cavalry charge finds the ground itself unwilling beneath its hooves. You stand in the dry riverbed with the singing Thread roaring overhead and you make the war simply *stop,* because no mortal weapon in the south can be lifted in your presence. The silence afterward is enormous. Then the kneeling begins — levies, captains, and by evening the kings themselves, riding to abase themselves before the singing-sky god who has chosen *peace.* Thousands who would have died here will go home."..NL..NL.."Queen Sable rides out to the Glasswater alone, against all counsel, and does not kneel. 'You did it. They will live. I have buried enough of my people to know exactly what that is worth.' She looks across the field of bowed backs. 'But look at them. They are not at peace. They are *converted.* Tomorrow they will not build a treaty; they will build a temple, with your face on it, and wait for the next god to decide things they were learning to decide themselves. I keep a neutral gate so my world stays *human.* You just made it a world that kneels.' There is grief in it, and gratitude, and fear. 'I do not know if you were right. Perhaps a thousand living people is an answer that does not need my permission. Go to your Archive, singing-sky one. The south is yours now whether you wanted it or not. Try to deserve it.'",
  location="mortal_war_camp",
  nextStep="a17_exit",
}

-- ===================== BRANCH B: SELL THE SKY-SONG ===================
S.a17_sell_skysong = {
  id="a17_sell_skysong", act=17, seq=7, lane=2,
  title="Sell The Sky-Song",
  branchName="Sell The Sky-Song",
  branchDesc="You give Wei Lan the language of the singing Thread. The sect-master becomes the one voice the kings believe, brokers a peace built on your secret — and the road south opens on terms that bind you to a rising power you do not control.",
  desc="You trade the Architect-line's secret for passage, a foothold, and a debt.",
  logTitle="The Voice Of The Singing Sky",
  logText="You teach Wei Lan the Thread — not all of it, but enough: that the sky sings where an old work crosses the wounded seam, that it favors no banner, that its hum can be read like weather by one who knows the grammar. Wei Lan learns fast and ruthlessly, and within days rides to the warring kings as the only soul who can *translate heaven.* 'The singing sky,' Wei Lan tells them, with your knowledge dressed as prophecy, 'wills that you sheathe your swords at the Glasswater, or it will sing your kingdoms into ruin.' They believe it, because Wei Lan can make the seam hum on command, and because terror is easier than war. The siege lifts — not by your hand, but by your *word,* spoken through another's mouth."..NL..NL.."Wei Lan is scrupulously honest about the deal. Safe-conducts arrive sealed with the sect's mark; a southern guide is named to your party; coin enough to cross three kingdoms. 'You see,' Wei Lan says at the parting, eyes bright with a future you can already half-see. 'Workable. The kings have their peace, my sect has its halls, you have your road.' Scholar Yuen will not look at you for a day. 'We taught them the *machine is a god,*' he says at last. 'On purpose. To buy a road.' He is not wrong. Riv only shrugs: 'Cleaner than a massacre. Dirtier than walking.' You ride south under Wei Lan's banner, faster than you could alone — and tethered now to whatever the sect-master builds with the singing sky's stolen grammar. The Second Archive is closer. So is a reckoning you have postponed, not avoided.",
  location="mortal_war_camp",
  nextStep="a17_exit",
}

-- ===================== BRANCH C: WALK THROUGH UNSEEN =================
S.a17_walk_unseen = {
  id="a17_walk_unseen", act=17, seq=7, lane=4,
  title="Walk Through Unseen",
  branchName="Riv's Quiet Crossing",
  branchDesc="You let Riv smuggle the party through the marches as mortal traders — preserving a balance that is not yours to touch, and abandoning the war to run its own course. The hardest thing the act asks: to have the power to end suffering, and choose the discipline of not.",
  desc="Disguised and unseen, you cross the border and leave the war to itself.",
  logTitle="The Road Beneath The War",
  logText="Riv dresses you all as a salt-caravan and takes you down into the old smuggler-ways, and for two days you move through the marches as something you have not been in a long time: powerless. You bank your Qi to a whisper, you walk when you could fly, you let armed mortals wave your cart through checkpoints because Riv knows the right words and the right palms. Above, through tunnel-mouths, you glimpse the war — a burning village, a column of levies, a field-surgeon's tent — and you do not stop, because stopping would mean *being seen,* and being seen would mean becoming a god to people who need to stay their own."..NL..NL.."You come up out of the last tunnel onto a southern hillside, the war behind you, the road to the Second Archive open and quiet ahead. The party shucks its disguises. Nobody is quite easy; you all heard the same cries in the dark and did nothing for them. 'You'll carry that,' Riv says, not unkindly. 'Should. A clean conscience after walking past that many people would mean something's broke in you. But you kept their world *theirs.* No god in the sky to pray to or blame. They'll dig out the hard way, the human way, and in a hundred years they'll have a peace that's actually load-bearing — because they built it.' Yuen, subdued, adds the other half: 'And we will never be sure that was worth the ones who died while we walked.' Both are true. You go south carrying both, into kingdoms that will never know how close a god came, and passed.",
  location="contested_border_marches",
  nextStep="a17_exit",
}

-- ===================== BRANCH D: MAP THE THREAD'S WOUND ==============
S.a17_map_wound = {
  id="a17_map_wound", act=17, seq=7, lane=5,
  title="Map The Thread's Wound",
  branchName="Mapping The Wound",
  branchDesc="You go to the Glasswater seam itself and survey how the Architect-line has deformed the border's land and minds — the first true record of its kind — while the siege grinds on a few li away without you. Knowledge bought with a turned back.",
  desc="You study the Thread's distortion at the seam as the war burns nearby.",
  logTitle="At The Glasswater Seam",
  logText="You take Yuen to the Glasswater — not to stop the war, but to *read* it. The dry riverbed rings underfoot like struck glass, and here the Thread's wound is naked: distance frays visibly, a thrown stone takes a heartbeat too long to land, the singing is loud enough to taste. Yuen works like a man possessed, measuring the stretch of the land, the bend of light, the slow rot in the minds of the moon-touched soldiers who have drifted from both armies to stand and stare at the seam, having forgotten the war entirely. What you record is unprecedented — and you learn the southward Thread does not merely cross the seam; it is *anchored* here, to something deep, something that will matter at the Second Archive and beyond."..NL..NL.."All the while, a few li off, the siege grinds on. Smoke rises. You hear it. By the time the survey is done the fighting has nearly burned itself out — not by your hand, just by exhaustion, the way Riv said it would. Yuen rolls the last chart and sits a long moment in the ringing silence. 'I have what I came for. The first record of a living Architect-line. Scholars will study this for a thousand years.' He swallows. 'And I will know, for the rest of mine, exactly what it sounded like a few hills away while I measured distances. I do not think we were wrong. I am not certain that is the same as right. But we *know* things now that may save more than one border, later — if we are wise enough to use them.' You leave the Glasswater with the wound mapped, the war's embers cooling untended, and the road to the Second Archive lit by knowledge bought at a price you will both carry south.",
  location="mortal_war_camp",
  nextStep="a17_exit",
}

-- ============================== EXIT =================================
S.a17_exit = {
  id="a17_exit", act=17, seq=9, lane=3,
  title="The Road Goes South",
  branchName="Beyond The Borrowed Light",
  branchDesc="However you crossed the marches, the contested border is behind you — and the singing Thread runs on toward the Second Archive and whatever the Architects left waiting in the south.",
  desc="The border is crossed. The road to the Second Archive opens ahead.",
  logTitle="What The Kingdoms Kept",
  logText="The marches fall behind, and with them the kingdoms of borrowed light — those mortal crowns that fought over a sky they could not understand, lit by a thing they could not name. You crossed them as a savior, or a merchant, or a ghost, or a surveyor; the south will remember you as one of those, and the memory will outlive every soul who made it."..NL..NL.."Riv checks the road ahead and says what they are all thinking. 'That was the easy part.' Yuen, despite everything, almost laughs. 'The *mortal* part. The part where the worst that could happen was only a war.' For the singing Thread runs on, southward and unbroken, toward the Second Archive — and you understand now, as the cloud-line vanishes behind you for good, that the Architects did not leave their works only in the cultivator-realms. They threaded them through the mortal world too, into the dreams of people who would never know the word *Architect.* Whatever they intended — mercy, control, or a test — it was meant to be found this far down, in the dark, among the powerless. You go on to find out which. The road bends south. The sky is still singing.",
  location="contested_border_marches",
  nextStep="a18_entry",
  choices={
    {title="Continue south to the Second Archive", desc="Press on into the next act of the Archives Beyond.", leadsTo="a18_entry", flag="a17_finished", major=true,
     recap="You crossed the mortal kingdoms and pressed on toward the Second Archive in the deep south."},
  },
}

M.STEPS = S
return M
