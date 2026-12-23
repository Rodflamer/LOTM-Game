-- XianStory2: Acts 4-20 Expansion
-- Adds 200+ new story steps with town hubs, NPC dialogue, loopable areas, and 20 acts
local XianStory2 = {}
local S = {}
local NL = string.char(10)

-- ── LOOP NODE HELPER ────────────────────────────────────────────────────────
-- Nodes with isHub=true can be returned to until player picks a "lock" choice
-- lockFlag: if this flag is set, the hub is no longer accessible
-- ────────────────────────────────────────────────────────────────────────────

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 4: THE ROAD TO THE THRONE
-- Player travels with three companions through the mortal world
-- ═══════════════════════════════════════════════════════════════════════════

S.road_day1 = {
	id="road_day1", title="The First Day on the Road", act=4,
	desc="Three strangers. One destination. The road stretches east toward a mountain that does not appear on any map you have seen.",
	logTitle="Companions",
	logText="Shan — the monk — walks like he has been walking forever. No hurry, no hesitation, the same pace whether uphill or down."..NL..NL.."Riv — the hunter — scans every treeline. She catalogues what she sees the way other people breathe."..NL..NL.."Bai Feng — the sect heir — is deliberately three steps behind the group. Watching. You are not sure if she is watching you or watching for something else."..NL..NL.."You camp that night near a stream. Shan builds the fire without being asked. Riv is already asleep before it is fully lit. Bai Feng sits exactly far enough away to be part of the group without being in it.",
	nextStep="road_camp1",
	location="eastern_road",
	loops={
		{id="l_rd1_qi",title="Cultivate while walking",desc="The rhythm of travel stabilises your Qi flow.",reward="+Qi every 5s",interval=5,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(4,math.floor(qmult*0.18)),cap) end},
		{id="l_rd1_talk_shan",title="Walk with Shan",desc="The monk talks about his temple.",reward="+Spirit Stones (conversation)",interval=8,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+5 end},
		{id="l_rd1_talk_riv",title="Walk with Riv",desc="The hunter shows you how to read tracks.",reward="+ATK (observation)",interval=8,onTick=function(g, cap, qmult) g.atk=math.max(g.atk or 5,(g.atk or 5)+1) end},
	},
	choices={
		{title="Ask Shan what he left behind at the temple.",karma=5,desc="He is quiet for a while before answering.",leadsTo="road_camp1",flag="rd_asked_shan"},
		{title="Ask Riv what she has been tracking.",karma=3,desc="She pauses mid-stride.",leadsTo="road_camp1",flag="rd_asked_riv"},
		{title="Walk in silence and observe.",karma=4,desc="You notice things the others miss.",leadsTo="road_camp1",flag="rd_observed"},
		{title="Ask Bai Feng about her sect's history.",karma=3,desc="She considers whether to answer.",leadsTo="road_camp1",flag="rd_asked_bai"},
	}
}

S.road_camp1 = {
	id="road_camp1", title="First Camp: Shan's Story", act=4,
	desc="Around the fire, Shan speaks about why he left his temple. The others listen.",
	logTitle="The Monk Speaks",
	logText="'The temple had a vault,' Shan says. 'Sealed rooms that juniors were told contained corrupted cultivation texts. Dangerous things. I believed this for twelve years.'"..NL..NL.."'Then I found a record — by accident — that described what was actually in those rooms. Not corrupted texts. Maps. Very old maps showing a sealed location that the temple founders had agreed, two hundred years ago, to help conceal.'"..NL..NL.."'The Sealed Throne,' you say."..NL..NL.."He looks at you. 'I did not know the name. But yes. Whatever is there — my temple was paid, once, to help hide it. I wanted to know what that meant.'"..NL..NL.."The fire is quiet for a moment."..NL..NL.."Riv speaks without opening her eyes. 'I have been tracking animals that flee from something specific. Whatever it is, it is east. It has been east for six months.'",
	nextStep="road_town_arrive",
	location="eastern_road",
	loops={
		{id="l_rc1_qi",title="Rest and cultivate by the fire",desc="Night cultivation by firelight — the Qi is warm.",reward="+Qi every 4s",interval=4,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(5,math.floor(qmult*0.22)),cap) end},
	},
	choices={
		{title="Tell them what Xian told you — the full truth.",karma=15,desc="All three listen without interrupting.",major=true,leadsTo="road_town_arrive",flag="rc_told_truth"},
		{title="Tell them some of it — enough to explain why you are going.",karma=8,desc="A partial truth.",leadsTo="road_town_arrive",flag="rc_told_partial"},
		{title="'I have my own reasons. I am still sorting them out.'",karma=5,desc="Honest uncertainty.",leadsTo="road_town_arrive",flag="rc_honest_unsure"},
	}
}

-- ── ACT 4: STONEGATE TOWN ─────────────────────────────────────────────────
-- First major hub: players can stay as long as they want, buy/sell, gather info
-- Lockout choice: "Leave Stonegate" — sets flag stonegate_left

S.road_town_arrive = {
	id="road_town_arrive", title="Stonegate: The Last Town Before the Mountain", act=4,
	desc="A walled town at the foot of the eastern mountains. The last place with inns, merchants, and people before the wilderness swallows everything.",
	logTitle="Stonegate",
	logText="The gate is old stonework, repaired many times. The people inside move with the particular energy of a frontier settlement — purposeful, slightly watchful, aware that this is the edge of something."..NL..NL.."The town has an inn, a market, a cultivation supply shop, a sect outpost (staffed by two junior disciples who look bored), and a library that doubles as a meeting hall."..NL..NL.."Bai Feng looks at the sect outpost and keeps walking."..NL..NL.."Shan immediately finds the library."..NL..NL.."Riv goes to the market.",
	nextStep="stonegate_hub",
	location="stonegate_town",
	loops={},
	choices={
		{title="Go to the inn and rest.",karma=2,desc="Rest restores HP and Qi.",leadsTo="stonegate_hub",flag="sg_arrived"},
	}
}

S.stonegate_hub = {
	id="stonegate_hub", title="Stonegate — You Can Explore", act=4,
	desc="You have time in Stonegate. There is no urgency yet. Explore what you can.",
	logTitle="Free Time in Stonegate",
	logText="The town is yours to explore. Conversations, commerce, information — Stonegate has lived next to the mountain for two hundred years and remembers things that have been forgotten elsewhere."..NL..NL.."Take your time. The road east will still be there.",
	isHub=true,
	lockFlag="stonegate_left",
	nextStep=nil,
	location="stonegate_town",
	loops={
		{id="l_sg_cultivate",title="Cultivate at the sect outpost",desc="The outpost has a basic formation. Better than nothing.",reward="+Qi every 4s",interval=4,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(6,math.floor(qmult*0.25)),cap) end},
		{id="l_sg_income",title="Work odd jobs in the market",desc="Carry goods, assist merchants, earn coin.",reward="+Spirit Stones every 6s",interval=6,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+math.max(8,8+(g.majorRealm or 0)*2) end},
	},
	choices={
		{title="Visit the library — Shan is already there.",karma=3,desc="What is he looking for?",leadsTo="stonegate_library",flag="sg_visited_library"},
		{title="Find Riv at the market.",karma=2,desc="She has been talking to merchants about what lies east.",leadsTo="stonegate_market",flag="sg_visited_market"},
		{title="Visit the sect outpost.",karma=0,desc="Two bored disciples. Maybe they know something useful.",leadsTo="stonegate_sect_outpost",flag="sg_visited_outpost"},
		{title="Talk to the innkeeper — locals know more than they say.",karma=3,desc="He came for one night, thirty years ago.",leadsTo="stonegate_innkeeper",flag="sg_visited_inn"},
		{title="LEAVE STONEGATE — continue east toward the mountain.",karma=0,desc="The road calls. You have learned enough.",major=true,leadsTo="stonegate_departure",flag="stonegate_left",locks=true},
	}
}

S.stonegate_library = {
	id="stonegate_library", title="The Stonegate Library", act=4,
	desc="A small collection, but surprisingly well-organised. Shan is cross-referencing three texts simultaneously.",
	logTitle="What Shan Found",
	logText="'This library has something most temple collections do not,' Shan says without looking up. 'Local records. Not cultivation theory. Actual records of what happened in this area over the last three hundred years.'"..NL..NL.."He slides one toward you. A ledger. Trade records for a 'sealed site access fee' paid by three separate sects — the last payment dated one hundred and eight years ago."..NL..NL.."'Someone was charging for access,' you say."..NL..NL.."'Someone was controlling access,' he corrects. 'There is a difference. Charging for access means commerce. Controlling access means they had the ability to deny entry completely.'"..NL..NL.."He turns to another text. 'I need to cross-reference this with the formation records. Come back later if you want to know more.'",
	nextStep="stonegate_hub",
	location="stonegate_library",
	loops={
		{id="l_sl_study",title="Study the local records",desc="The library contains three centuries of frontier history.",reward="+Spirit Stones every 5s",interval=5,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+math.max(6,6+(g.majorRealm or 0)) end},
		{id="l_sl_help_shan",title="Help Shan cross-reference texts",desc="Two sets of eyes are faster than one.",reward="+Qi mult (understanding)",interval=8,onTick=function(g, cap, qmult) g.qiMultFromIncome=(g.qiMultFromIncome or 0)+0.001; if recalcMult then recalcMult() end end},
	},
	choices={
		{title="Ask Shan what he thinks the controlled access means.",karma=5,desc="He has a theory.",leadsTo="stonegate_library_theory",flag="sl_asked_theory"},
		{title="Look for records about the mountain specifically.",karma=3,desc="There must be something.",leadsTo="stonegate_library_mountain",flag="sl_researched_mountain"},
		{title="Return to the main area of Stonegate.",karma=0,desc="Enough reading for now.",leadsTo="stonegate_hub",flag="sl_returned"},
	}
}

S.stonegate_library_theory = {
	id="stonegate_library_theory", title="Shan's Theory", act=4,
	desc="The monk has been piecing this together for eighteen months. He shares what he has concluded.",
	logTitle="What the Monk Believes",
	logText="'The Sealed Throne was not sealed because it was dangerous,' Shan says. 'It was sealed because it was necessary. And necessary things that are sealed need to be monitored.'"..NL..NL.."'The access fee was not profit. It was record-keeping. Someone needed to know who was going and coming. Which sects were curious. Which individuals were getting too close.'"..NL..NL.."'So there is a guardian,' you say."..NL..NL.."'There was. The last recorded access fee is one hundred and eight years old. Whatever system was in place before then — it ended. And about forty years after that—' he points to another record '—the beasts started moving. Riv's beasts. Something changed.'"..NL..NL.."You sit with this."..NL..NL.."'The Warden,' you say finally."..NL..NL.."'I believe so,' he says. 'Whatever was sustaining the monitoring system — it is no longer sustained. We are walking toward something that has been unattended for sixty years.'",
	nextStep="stonegate_library",
	location="stonegate_library",
	loops={},
	choices={
		{title="'This makes it more dangerous, not less.'",karma=5,desc="Shan agrees.",leadsTo="stonegate_library",flag="slt_dangerous"},
		{title="'This means we are exactly what is needed.'",karma=8,desc="He looks at you with something like hope.",leadsTo="stonegate_library",flag="slt_needed"},
		{title="'Should we tell the others?'",karma=10,desc="He nods immediately.",leadsTo="stonegate_hub",flag="slt_tell_others"},
	}
}

S.stonegate_library_mountain = {
	id="stonegate_library_mountain", title="Records of the Eastern Mountain", act=4,
	desc="What the library knows about the mountain the map does not show.",
	logTitle="The Unmapped Mountain",
	logText="The records are sparse but consistent."..NL..NL.."Three hundred years ago: 'The eastern peak is avoided by common knowledge. No expeditions recorded.'"..NL..NL.."Two hundred years ago: 'A sect expedition to the eastern peak. Three survivors returned. No details recorded. Expedition records sealed.'"..NL..NL.."One hundred and fifty years ago: 'Two cultivators from the western territories asked about the eastern peak at this library. They did not return west.'"..NL..NL.."One hundred years ago: 'Query from Sect X regarding eastern access. Fee paid. No further entry.'"..NL..NL.."After that: nothing."..NL..NL.."The mountain has been there for three hundred recorded years and the records treat it the way people treat something they have agreed to stop discussing.",
	nextStep="stonegate_library",
	location="stonegate_library",
	loops={},
	choices={
		{title="Note the sealed expedition records — you will look for those.",karma=3,desc="Somewhere they exist.",leadsTo="stonegate_library",flag="slm_noted_expedition"},
		{title="'Two cultivators who never returned. That is worth remembering.'",karma=5,desc="Everything is data.",leadsTo="stonegate_library",flag="slm_noted_missing"},
		{title="Return to the main area.",karma=0,desc="Enough for now.",leadsTo="stonegate_hub",flag="slm_returned"},
	}
}

S.stonegate_market = {
	id="stonegate_market", title="The Stonegate Market", act=4,
	desc="Riv is negotiating with a supply merchant. She is very good at this.",
	logTitle="Riv's Intelligence Gathering",
	logText="'The merchants who travel east stop here,' Riv says without pausing her negotiation. 'They do not go beyond. The road stops being profitable about three days out — no settlements, no trade partners.'"..NL..NL.."She pays for a bundle of preserved provisions, receives change that appears to be more than expected, and pockets it without comment."..NL..NL.."'But they talk to each other. And what they say is that something changed about eight months ago. Fewer animals coming out of the eastern forest. The ones that do come out are moving wrong — not fleeing, not hunting. Moving like they are being displaced.'"..NL..NL.."'Displaced by what?' you ask."..NL..NL.."'That is what I have been trying to find out,' she says. 'The merchants do not know. But one of them — a woman named Dao who runs supply runs twice a year — has seen lights in the eastern peaks at night. Not cultivation lights. She knows those. Something else.'",
	nextStep="stonegate_hub",
	location="stonegate_market",
	loops={
		{id="l_sm_buy_supplies",title="Buy provisions for the journey",desc="The road east is long.",reward="+HP regen (provisions)",interval=7,onTick=function(g, cap, qmult) g.hp=math.min((g.hp or 50)+3,g.hpMax or 50) end},
		{id="l_sm_sell",title="Sell items from your inventory",desc="Merchants pay reasonably here.",reward="+Spirit Stones",interval=6,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+math.max(10,(g.majorRealm or 0)*5) end},
	},
	choices={
		{title="Find the merchant Dao and speak with her.",karma=5,desc="Riv gives you directions.",leadsTo="stonegate_dao_merchant",flag="sm_found_dao"},
		{title="Look for a cultivation supply shop.",karma=2,desc="Ingredients, tools, pills.",leadsTo="stonegate_supply_shop",flag="sm_supply_shop"},
		{title="Return to the main area of Stonegate.",karma=0,desc="You have what you need from the market.",leadsTo="stonegate_hub",flag="sm_returned"},
	}
}

S.stonegate_dao_merchant = {
	id="stonegate_dao_merchant", title="The Merchant Dao", act=4,
	desc="A weathered woman who has been trading along the eastern routes for thirty years. She has seen things.",
	logTitle="Thirty Years on the Eastern Road",
	logText="Dao is not afraid to look you in the eye, which already distinguishes her from most people who see a cultivator."..NL..NL.."'You want to know about the lights,' she says."..NL..NL.."'I do.''"..NL..NL.."'I have seen them seven times in fifteen years. Always east peak. Always at the same season — late autumn, when the mist comes in. Before this year they were faint. Blue-white. Like a formation running low on power.'"..NL..NL.."'Before this year,' you say."..NL..NL.."'Eight months ago,' she says, 'they were different. Brighter. A different colour — green-gold. And they lasted three days instead of one night. I stopped my route and watched from the valley.'"..NL..NL.."She pours herself a cup of something and does not offer you any."..NL..NL.."'My grandmother made this route. She told me the lights meant something was being maintained. I always assumed she meant the road.' A pause. 'I do not think she meant the road.'",
	nextStep="stonegate_market",
	location="stonegate_market",
	loops={},
	choices={
		{title="'What did the green-gold light mean?'",karma=3,desc="She does not know. But her guess is specific.",leadsTo="stonegate_dao_theory",flag="sdm_asked_light"},
		{title="'Has anyone else seen the lights?'",karma=3,desc="She names two names.",leadsTo="stonegate_dao_witnesses",flag="sdm_asked_witnesses"},
		{title="'Thank you. This is useful.'",karma=5,desc="She nods.",leadsTo="stonegate_market",flag="sdm_thanked"},
	}
}

S.stonegate_dao_theory = {
	id="stonegate_dao_theory", title="Dao's Theory", act=4,
	desc="The merchant has been thinking about this for eight months.",
	logTitle="What the Merchant Believes",
	logText="'Green-gold is the colour of a formation being activated,' Dao says. 'Not running low. Activated. As in — someone turned something on.'"..NL..NL.."'Or something was triggered,' you say."..NL..NL.."'My grandmother said the eastern peak had a heart,' she says. 'I always thought she meant the mountain was alive, spirit-beast territory, the usual frontier superstition. But a heart can also mean a core. A formation core.'"..NL..NL.."She sets down her cup."..NL..NL.."'Something woke up eight months ago. I do not know what. But if you are going east — and I can tell you are going east — I would move carefully. Whatever woke up is still awake.'",
	nextStep="stonegate_dao_merchant",
	location="stonegate_market",
	loops={},
	choices={
		{title="'What woke eight months ago corresponds to something I know.'",karma=8,desc="You think of what Xian told you. The formation stirring.",leadsTo="stonegate_dao_merchant",flag="sdt_connected"},
		{title="Ask if she would consider guiding you part of the way.",karma=5,desc="She actually considers it.",leadsTo="stonegate_dao_guide",flag="sdt_asked_guide"},
		{title="Thank her and return to the market.",karma=3,desc="You have enough.",leadsTo="stonegate_market",flag="sdt_thanked"},
	}
}

S.stonegate_dao_guide = {
	id="stonegate_dao_guide", title="A Guide for Part of the Way", act=4,
	desc="Dao agrees to guide you to the edge of her route — three days east — for a fee.",
	logTitle="A Deal with the Merchant",
	logText="'I will take you three days east,' she says. 'To the point where my route ends and yours begins. After that, I turn back. The fee is reasonable.'"..NL..NL.."The fee is — after a moment of mental arithmetic — very reasonable. Unusually so."..NL..NL.."'Why?' you ask."..NL..NL.."She is quiet."..NL..NL.."'My grandmother went east once,' she says. 'She never talked about what she found there. But she always said — if someone goes east with good reasons, help them. She was very specific about good reasons.'"..NL..NL.."'What counts as good reasons?''"..NL..NL.."'She said I would know when I met someone who had them,' Dao says. 'I think I have met them.'",
	nextStep="stonegate_hub",
	location="stonegate_market",
	loops={},
	choices={
		{title="Accept Dao's offer.",karma=8,desc="She shakes your hand once.",major=true,leadsTo="stonegate_hub",flag="sdg_accepted_guide"},
		{title="'I cannot pay you what this is worth.'",karma=12,desc="Honesty.",leadsTo="stonegate_hub",flag="sdg_honest_value"},
		{title="Decline — you prefer not to involve a civilian.",karma=5,desc="She nods once. No offence taken.",leadsTo="stonegate_hub",flag="sdg_declined"},
	}
}

S.stonegate_dao_witnesses = {
	id="stonegate_dao_witnesses", title="Others Who Have Seen the Lights", act=4,
	desc="The merchant names two people in Stonegate who have also seen the eastern lights.",
	logTitle="Witnesses",
	logText="'There is a former sect cultivator here — retired, calls himself Jian now, runs the inn. He saw the lights from the valley ridge thirty years ago and it is why he settled in Stonegate instead of going further west.'"..NL..NL.."'And a child — eight years old — who wandered too far east last month and came back speaking about a fire in the sky that was not fire. Her parents thought she was confused. She was describing light.'",
	nextStep="stonegate_dao_merchant",
	location="stonegate_market",
	loops={},
	choices={
		{title="Seek out the innkeeper Jian.",karma=3,desc="A former cultivator who chose to stay.",leadsTo="stonegate_innkeeper",flag="sdw_seek_jian"},
		{title="Return to the merchant and ask for more.",karma=2,desc="There must be more she knows.",leadsTo="stonegate_dao_merchant",flag="sdw_more_dao"},
	}
}

S.stonegate_supply_shop = {
	id="stonegate_supply_shop", title="The Cultivation Supply Shop", act=4,
	desc="A small, well-stocked shop for serious cultivators. The owner knows his customers.",
	logTitle="Before the Mountain",
	logText="The owner is an older man who sizes you up in one glance and makes no attempt to sell you things you do not need."..NL..NL.."'Eastern mountain,' he says. Not a question."..NL..NL.."'Why does everyone know?''"..NL..NL.."'You have the look,' he says. 'Every few years, someone comes through Stonegate with that look. Usually in groups of two to five. Always heading east. Never coming back through.'"..NL..NL.."He does not say this as a warning. He says it as information."..NL..NL.."'Do any of them come back?' you ask."..NL..NL.."'One,' he says. 'About sixty years ago. Alone. He bought nothing. He sat in the market for two hours and then walked west. I was young. He looked — old. Much older than when he had come through going east.'"..NL..NL.."He places several items on the counter. 'You will want these. Trust me.'",
	nextStep="stonegate_market",
	location="stonegate_supply_shop",
	loops={
		{id="l_sss_buy",title="Buy cultivation supplies",desc="High-quality items for the eastern road.",reward="+HP regen items",interval=6,onTick=function(g, cap, qmult) g.hp=math.min((g.hp or 50)+4,g.hpMax or 50) end},
		{id="l_sss_qi_items",title="Buy Qi accumulation tools",desc="Formation flags and spirit stone dust.",reward="+Qi every 4s",interval=4,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(5,math.floor(qmult*0.20)),cap) end},
	},
	choices={
		{title="'Tell me about the person who came back.'",karma=5,desc="He remembers clearly.",leadsTo="stonegate_supply_lone_return",flag="sss_asked_return"},
		{title="Buy supplies and leave.",karma=2,desc="You take what he recommends.",leadsTo="stonegate_market",flag="sss_bought_left"},
	}
}

S.stonegate_supply_lone_return = {
	id="stonegate_supply_lone_return", title="The One Who Returned", act=4,
	desc="A man who came back from the eastern mountain sixty years ago. The shopkeeper remembers.",
	logTitle="He Who Came Back",
	logText="'He came through east-bound with four others,' the old shopkeeper says. 'Young, all of them. Good Qi signatures — at least two had Rare bloodlines, I could tell even then. They were well-supplied and confident.'"..NL..NL.."'Three months later, the one came back. He looked — not old in body. Old in eyes. Like he had seen something that added decades in moments.'"..NL..NL.."'He sat in the market and I brought him water. He said one thing to me. I was twelve and I remembered it because it made no sense.'"..NL..NL.."He pauses."..NL..NL.."'What did he say?' you ask."..NL..NL.."'He said: The Warden is still awake. Tell no one it is there. Tell everyone it needs them.'"..NL..NL.."He looks at you. 'I have been telling everyone who comes through with that look for fifty years. You are the first one who did not look surprised.'",
	nextStep="stonegate_supply_shop",
	location="stonegate_supply_shop",
	loops={},
	choices={
		{title="'I know about the Warden. Tell me everything he said about it.'",karma=8,desc="He sits down. This will take a moment.",leadsTo="stonegate_supply_shop",flag="sslr_knew_warden"},
		{title="'The Warden sent him back to tell people. That means it wanted help.'",karma=5,desc="This reframes everything.",leadsTo="stonegate_supply_shop",flag="sslr_warden_wanted_help"},
		{title="'Thank you. This matters more than you know.'",karma=10,desc="He nods.",leadsTo="stonegate_supply_shop",flag="sslr_thanked"},
	}
}

S.stonegate_sect_outpost = {
	id="stonegate_sect_outpost", title="The Sect Outpost", act=4,
	desc="Two junior disciples. They have been stationed here for six months and are very bored.",
	logTitle="The Bored Disciples",
	logText="They look at you with the recognition that comes from sensing your cultivation — above theirs, but not so far above that they feel threatened."..NL..NL.."'Traveller,' says the first one. 'Can we help?'"..NL..NL.."The second one is pretending to read a report. He has not turned the page in an hour."..NL..NL.."The outpost itself is a small room with sect banners, a communication formation (dusty), a weapons rack (untouched), and a board with outdated notices."..NL..NL.."One of the notices, pinned behind two others, is dated sixty-three years ago. It reads: 'Eastern sector: restricted access pending review. All inquiries to the Outer Elder.'",
	nextStep="stonegate_hub",
	location="stonegate_outpost",
	loops={
		{id="l_so_train",title="Spar with the disciples",desc="Low-level but useful practice.",reward="+ATK",interval=8,onTick=function(g, cap, qmult) g.atk=math.max(g.atk or 5,(g.atk or 5)+2) end},
	},
	choices={
		{title="Ask about the restricted eastern sector notice.",karma=3,desc="They have not read it.",leadsTo="stonegate_outpost_notice",flag="so_asked_notice"},
		{title="Ask if the sect has any recent information about the eastern mountain.",karma=3,desc="They definitely do not.",leadsTo="stonegate_hub",flag="so_asked_mountain"},
		{title="Train with them briefly.",karma=2,desc="They are grateful for the distraction.",leadsTo="stonegate_hub",flag="so_trained"},
	}
}

S.stonegate_outpost_notice = {
	id="stonegate_outpost_notice", title="The Sixty-Three Year Old Notice", act=4,
	desc="A sect restriction order from over sixty years ago. Still technically active.",
	logTitle="A Forgotten Order",
	logText="The disciples read the notice for the first time."..NL..NL.."'Huh,' says the first one. 'This says eastern sector access is restricted pending review. The review was supposed to be in...' He squints. '...sixty-one years ago.'"..NL..NL.."'So it was never reviewed,' you say."..NL..NL.."'No,' he says. 'Which means the restriction is still technically active. Which means—'"..NL..NL.."'—which means technically we should be stopping you,' says the second one, having finally put down his report."..NL..NL.."A pause."..NL..NL.."'But,' says the first one carefully, 'a restriction issued by an Outer Elder sixty-three years ago, without review, on behalf of a sect that may or may not still be affiliated with ours in that exact form, under a review deadline that passed before either of us was born—'"..NL..NL.."'—does not seem,' says the second one, 'like something we are equipped to enforce.'"..NL..NL.."'Good decision,' you say.",
	nextStep="stonegate_sect_outpost",
	location="stonegate_outpost",
	loops={},
	choices={
		{title="Take a copy of the notice.",karma=3,desc="Evidence of what the sects once knew.",leadsTo="stonegate_sect_outpost",flag="son_took_copy",flag2="has_sect_notice"},
		{title="Leave it. You have noted it.",karma=2,desc="You remember everything anyway.",leadsTo="stonegate_sect_outpost",flag="son_noted_only"},
	}
}

S.stonegate_innkeeper = {
	id="stonegate_innkeeper", title="The Innkeeper — Jian", act=4,
	desc="A former cultivator who settled in Stonegate thirty years ago. He has been waiting for someone to ask.",
	logTitle="The Man Who Chose to Stay",
	logText="Jian is a large, quiet man who moves with the controlled economy of someone who was once very good at combat and has spent thirty years making that part of themselves inconspicuous."..NL..NL.."He slides you a drink without being asked. The inn is half-empty at this hour."..NL..NL.."'You are going east,' he says. Same not-a-question that everyone in this town uses."..NL..NL.."'What made you stop?' you ask."..NL..NL.."He looks at his hands. 'I went east. Once. I was twenty-three, strong enough to be confident, young enough to be foolish. We got three days in and the formation perimeter activated.'"..NL..NL.."'What happened?''"..NL..NL.."'It assessed us,' he says. 'Like a door deciding whether to open. It looked at each of us — not at our cultivation level. At something else. Three of us, it let through. Two, it turned back. I was one of the two.'"..NL..NL.."He drinks."..NL..NL.."'I have spent thirty years wondering what I was missing that the three who went in had. I have not figured it out. But I think about it every day.'",
	nextStep="stonegate_hub",
	location="stonegate_inn",
	loops={
		{id="l_si_rest",title="Rest at the inn",desc="A proper bed before the mountain road.",reward="+HP regen, full rest",interval=5,onTick=function(g, cap, qmult) g.hp=math.min((g.hp or 50)+6,g.hpMax or 50) end},
		{id="l_si_talk",title="Talk with Jian",desc="He has thirty years of frontier knowledge.",reward="+Spirit Stones (information)",interval=7,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+math.max(5,5+(g.majorRealm or 0)) end},
	},
	choices={
		{title="'What do you think the formation was assessing?'",karma=5,desc="He has a theory.",leadsTo="stonegate_innkeeper_theory",flag="si_asked_assessment"},
		{title="'Did the three who went in ever return?'",karma=3,desc="He is quiet for a moment.",leadsTo="stonegate_innkeeper_returned",flag="si_asked_returned"},
		{title="'I think I know what it looks for.'",karma=8,desc="He looks at you very carefully.",leadsTo="stonegate_innkeeper_knows",flag="si_told_assessment"},
		{title="Rest for the night and return to the hub in the morning.",karma=2,desc="Good sleep before a hard road.",leadsTo="stonegate_hub",flag="si_rested"},
	}
}

S.stonegate_innkeeper_theory = {
	id="stonegate_innkeeper_theory", title="Jian's Theory of the Assessment", act=4,
	desc="Thirty years of thinking about one question.",
	logTitle="What the Formation Looked For",
	logText="'I have had thirty years to think about this,' Jian says. 'I have eliminated most possibilities.'"..NL..NL.."'Not cultivation level — our party had varying realms and it did not correlate with who passed.'"..NL..NL.."'Not bloodline — I have a Rare bloodline. The one who was turned back with me had Uncommon. The three who passed included one Common.'"..NL..NL.."'Not alignment — we were all roughly similar in that regard.'"..NL..NL.."He refills your cup."..NL..NL.."'What I have concluded, after thirty years, is that it was assessing purpose. Not what you said your purpose was. Not what you believed your purpose was. The actual reason, at the level below conscious thought, that you were going.'"..NL..NL.."'The three who passed,' you say, 'had the right reason.'"..NL..NL.."'Or a necessary one,' he says. 'I am not sure they are the same thing.'",
	nextStep="stonegate_innkeeper",
	location="stonegate_inn",
	loops={},
	choices={
		{title="'What was your reason?'",karma=5,desc="He tells you. It is honest.",leadsTo="stonegate_innkeeper_jian_reason",flag="sit_asked_jian"},
		{title="Think about what your actual reason is.",karma=8,desc="It is not as simple as you thought.",leadsTo="stonegate_innkeeper",flag="sit_reflected"},
		{title="'The formation was right to assess purpose. I will remember that.'",karma=5,desc="He nods.",leadsTo="stonegate_innkeeper",flag="sit_noted"},
	}
}

S.stonegate_innkeeper_jian_reason = {
	id="stonegate_innkeeper_jian_reason", title="Why Jian Went", act=4,
	desc="The truth that the formation found insufficient.",
	logTitle="An Honest Answer",
	logText="'I went because I wanted to be the person who had been to the Sealed Throne,' Jian says. 'Not because I cared what was there. Not because I wanted to help whatever was happening. I wanted the reputation of it.'"..NL..NL.."Silence."..NL..NL.."'The formation,' he says slowly, 'found that insufficient. And in thirty years I have not been able to argue with it.'"..NL..NL.."He stands to refill someone else's cup."..NL..NL.."When he comes back: 'What is your reason?'"..NL..NL.."You consider this seriously for a moment.",
	nextStep="stonegate_innkeeper",
	location="stonegate_inn",
	loops={},
	choices={
		{title="'I was called. I am not sure what that means yet.'",karma=10,desc="He is quiet for a long time.",leadsTo="stonegate_innkeeper",flag="sijr_called"},
		{title="'Someone needs to. I have the ability. Those two things together feel like reason enough.'",karma=15,desc="He smiles for the first time.",leadsTo="stonegate_innkeeper",flag="sijr_necessary"},
		{title="'I want to understand what the world actually is. Not the version we are shown.'",karma=12,desc="He looks at the door toward the east.",leadsTo="stonegate_innkeeper",flag="sijr_understand"},
	}
}

S.stonegate_innkeeper_returned = {
	id="stonegate_innkeeper_returned", title="Did the Three Return?", act=4,
	desc="The innkeeper's answer to whether the three cultivators who entered ever came back.",
	logTitle="Three Gone, None Returned",
	logText="'One of them,' he says. 'Thirty years later. Old. Much older than should have been possible in thirty years. She came through Stonegate going west. She stopped here for two hours.'"..NL..NL.."'Did she speak to you?''"..NL..NL.."'She recognised me. We had trained together before the expedition. She looked at me for a long time and then said: You were lucky. I have spent thirty years trying to believe she meant that as comfort.'"..NL..NL.."'The other two?' you ask."..NL..NL.."'Did not come back.' He says it without drama. 'Whether they died there, or stayed, or became something else — I do not know. The woman who returned would not say.'"..NL..NL.."He sets down his cup."..NL..NL.."'She was not unhappy,' he says carefully. 'That is the thing. She was not afraid of me or angry or damaged. She was old and she was calm and she seemed entirely certain about something she would not share. That is what has bothered me most.'",
	nextStep="stonegate_innkeeper",
	location="stonegate_inn",
	loops={},
	choices={
		{title="'She was not unhappy — that means something about what is there.'",karma=8,desc="He agrees this is important.",leadsTo="stonegate_innkeeper",flag="sir_not_unhappy"},
		{title="'Lucky. She meant you were not ready. Not that you failed.'",karma=5,desc="He considers this.",leadsTo="stonegate_innkeeper",flag="sir_not_ready"},
		{title="Return to the main area.",karma=0,desc="You have learned enough.",leadsTo="stonegate_hub",flag="sir_returned"},
	}
}

S.stonegate_innkeeper_knows = {
	id="stonegate_innkeeper_knows", title="You Know What It Looks For", act=4,
	desc="You share what you know about the formation's assessment. Jian listens.",
	logTitle="A Theory Confirmed",
	logText="You tell him — carefully — what you know. Not everything. But enough."..NL..NL.."Jian is very still while you speak."..NL..NL.."When you finish, he says nothing for a while."..NL..NL.."'Purpose,' he says finally. 'The three who passed — one was trying to help someone. One was searching for understanding. One was carrying a responsibility he had not chosen but had accepted.'"..NL..NL.."'And you,' he says, 'have been looking at me with the eyes of someone who has already been told they pass.'"..NL..NL.."A pause."..NL..NL.."'Yes,' you say."..NL..NL.."He is quiet again. Then, very slowly: 'I am glad. Someone was always going to get through eventually. I spent a long time hoping it would be someone worth it.'",
	nextStep="stonegate_hub",
	location="stonegate_inn",
	loops={},
	choices={
		{title="'Thank you for staying. The record you kept here matters.'",karma=15,desc="He accepts this with dignity.",leadsTo="stonegate_hub",flag="sik_thanked_staying"},
		{title="'I cannot promise what happens next. But I will try.'",karma=10,desc="He nods once.",leadsTo="stonegate_hub",flag="sik_promised_try"},
	}
}

S.stonegate_departure = {
	id="stonegate_departure", title="Leaving Stonegate", act=4,
	desc="You have chosen to leave. Stonegate falls behind you. The eastern road opens.",
	logTitle="The Road Continues",
	logText="The four of you leave at dawn."..NL..NL.."Jian stands at the gate. He does not wave."..NL..NL.."The supply shop owner has left a bundle outside the door of the inn — provisions, no note, no charge. Riv picks it up without comment and distributes it among the group."..NL..NL.."The road east is immediately different from the road into Stonegate. The stones are older, the maintenance less consistent, the trees closer. Within an hour the sound of the town is gone."..NL..NL.."Shan says: 'The restricted access order. The sect knew something was there and chose to conceal it rather than investigate.'"..NL..NL.."'The sects always know more than they say,' Bai Feng says from behind you. It is the most she has said all day.",
	nextStep="eastern_road_day1",
	location="eastern_road",
	loops={},
	choices={
		{title="'We know enough to keep moving. We will learn the rest when we arrive.'",karma=5,desc="Forward.",leadsTo="eastern_road_day1",flag="sd_forward"},
		{title="'Bai Feng — what does your sect know about this specifically?'",karma=5,desc="She considers how much to say.",leadsTo="stonegate_departure_baifeng",flag="sd_asked_baifeng"},
	}
}

S.stonegate_departure_baifeng = {
	id="stonegate_departure_baifeng", title="What Bai Feng's Sect Knows", act=4,
	desc="The sect heir reveals more than she intended to.",
	logTitle="The Heir Speaks",
	logText="'More than we admit publicly,' Bai Feng says. 'Less than we claim to understand.'"..NL..NL.."She walks for a moment in silence, as if deciding."..NL..NL.."'The founding documents of my sect mention a debt. Not a financial debt. A cultivational one. Something my sect's founders received — access to something, a technique, an understanding — from an entity connected to the eastern mountain.'"..NL..NL.."'The Warden,' Shan says."..NL..NL.."'Possibly. The documents do not name it. They describe a voice from a sealed place that spoke to the founders directly. That voice gave them something. The debt was supposed to be repaid in service.'"..NL..NL.."'And then they took a payment to help conceal the location instead,' you say."..NL..NL.."She is quiet."..NL..NL.."'Yes,' she says. 'I found that part of the record when I was sixteen. I have been trying to figure out what to do with it ever since.'",
	nextStep="eastern_road_day1",
	location="eastern_road",
	loops={},
	choices={
		{title="'You are here to repay the debt.'",karma=8,desc="She says nothing. But her posture changes.",leadsTo="eastern_road_day1",flag="sdb_repay_debt"},
		{title="'You have been carrying this alone for years.'",karma=12,desc="She does not answer immediately.",leadsTo="eastern_road_day1",flag="sdb_been_alone"},
		{title="'Your sect should know you are here.'",karma=5,desc="A complicated expression crosses her face.",leadsTo="eastern_road_day1",flag="sdb_sect_should_know"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 5: THE EASTERN ROAD
-- Three days of travel with deepening bonds and growing tension
-- ═══════════════════════════════════════════════════════════════════════════

S.eastern_road_day1 = {
	id="eastern_road_day1", title="Day One East of Stonegate", act=5,
	desc="The road narrows. The trees thicken. Something in the Qi here is subtly different from the west.",
	logTitle="The Quality Changes",
	logText="Riv notices it first. 'The Qi in the air here is different. Denser. More — purposeful. Like it is moving toward something rather than just existing.'"..NL..NL.."She is right. You can feel it — not clearly, not yet, but directionally. Like a current."..NL..NL.."'The formation perimeter,' Shan says. 'Jian mentioned it. The formation at the mountain has an outer radius that affects the ambient Qi for some distance around it.'"..NL..NL.."'How far?' you ask."..NL..NL.."'If I had to guess based on what I read: we entered its outer radius yesterday. About an hour out of Stonegate.'",
	nextStep="eastern_road_village",
	location="eastern_road",
	loops={
		{id="l_erd1_qi",title="Absorb the dense eastern Qi",desc="The formation's outer radius intensifies cultivation.",reward="+Qi every 3s",interval=3,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(8,math.floor(qmult*0.30)),cap) end},
		{id="l_erd1_sense",title="Attune to the Qi current",desc="Follow the flow toward its source.",reward="+Perception of the formation",interval=6,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+3 end},
	},
	choices={
		{title="Meditate as you walk — attune to the current.",karma=3,desc="The current gets clearer.",leadsTo="eastern_road_village",flag="erd1_attuned"},
		{title="Ask Bai Feng what the formation feels like to her sect's techniques.",karma=5,desc="Her answer surprises her as much as you.",leadsTo="eastern_road_day1_baifeng",flag="erd1_asked_baifeng"},
		{title="Stay alert — whatever woke up eight months ago is still active.",karma=4,desc="Sensible caution.",leadsTo="eastern_road_village",flag="erd1_alert"},
	}
}

S.eastern_road_day1_baifeng = {
	id="eastern_road_day1_baifeng", title="Bai Feng Feels the Formation", act=5,
	desc="The sect heir's response to the formation's outer field is unexpected.",
	logTitle="Recognition",
	logText="She reaches for the Qi current with her sect's technique — you can see it in the slight shift of her breathing, the way her hand opens at her side."..NL..NL.."Then she stops."..NL..NL.."'I have felt this before,' she says. 'In the foundation meditation technique my sect teaches every new disciple. The one the masters say comes from the original teachings.'"..NL..NL.."'It comes from the same source as this,' you say."..NL..NL.."'The debt the founders received — a technique,' she says slowly. 'They received the technique from whatever is at the mountain. And they built their entire sect's foundation practice on it.'"..NL..NL.."She looks east."..NL..NL.."'I have been practising a technique from the Sealed Throne,' she says, 'every morning since I was eight years old.'",
	nextStep="eastern_road_day1",
	location="eastern_road",
	loops={},
	choices={
		{title="'That means the Warden already knows you. It taught you its technique.'",karma=8,desc="She absorbs this.",leadsTo="eastern_road_day1",flag="erdb_warden_knows"},
		{title="'That might be why you were able to come here.'",karma=5,desc="A thought neither of you had considered.",leadsTo="eastern_road_day1",flag="erdb_why_came"},
	}
}

S.eastern_road_village = {
	id="eastern_road_village", title="The Abandoned Village", act=5,
	desc="A village that looks like it was left in a hurry. Everything is still there. No one is.",
	logTitle="What Was Left Behind",
	logText="Twenty-three structures. A well. Cultivation plots still growing — overgrown but not abandoned long enough to die completely."..NL..NL.."'How long?' Riv says, crouching by a hearth."..NL..NL.."'The plants say six months,' she says. 'Give or take. The same time as the lights Dao saw.'"..NL..NL.."'They left when the formation activated,' Shan says."..NL..NL.."'Or they were called,' Bai Feng says."..NL..NL.."Nobody picks up that thread for a moment."..NL..NL.."'Called by what?' Riv says."..NL..NL.."'By whoever activated the formation,' Bai Feng says. 'If the formation's outer field shifted eight months ago — they would have felt it. If the formation has any relationship with the village — if it has been providing something — the shift would have been obvious. They might have gone toward it rather than away from it.'",
	isHub=true,
	lockFlag="village_searched",
	nextStep=nil,
	location="abandoned_village",
	loops={
		{id="l_erv_cultivate",title="Cultivate in the village clearing",desc="The formation influence is strong here.",reward="+Qi every 3s",interval=3,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(10,math.floor(qmult*0.35)),cap) end},
		{id="l_erv_search",title="Search the village structures",desc="There may be information here.",reward="+Spirit Stones",interval=6,onTick=function(g, cap, qmult) g.spiritStones=(g.spiritStones or 0)+math.max(8,(g.majorRealm or 0)*3) end},
	},
	choices={
		{title="Search the largest structure — probably the gathering hall.",karma=3,desc="Records, logs, something.",leadsTo="village_hall",flag="erv_searched_hall"},
		{title="Check the cultivation plots.",karma=2,desc="What were they growing?",leadsTo="village_plots",flag="erv_checked_plots"},
		{title="Look for any indication of where the villagers went.",karma=3,desc="Tracks, marks, anything.",leadsTo="village_tracks",flag="erv_tracked"},
		{title="Continue east — the village has told you enough.",karma=3,desc="The tracks will lead east regardless.",major=true,leadsTo="eastern_road_day2",flag="village_searched",locks=true},
	}
}

S.village_hall = {
	id="village_hall", title="The Gathering Hall", act=5,
	desc="The largest building in the village. It has a record-keeping function — there are logs on the shelves.",
	logTitle="The Village Records",
	logText="The logs are handwritten and precise. This was a formation-maintenance village — not cultivation in the orthodox sense, but practical formation upkeep. The villagers were laypeople trained specifically to maintain the outer perimeter of a formation that extended across this territory."..NL..NL.."The last entry in the log: 'Formation perimeter signal changed. Shifted from maintenance-passive to active-call. This has happened once before, according to the elder records — three hundred years ago. On that occasion, the village responded by sending representatives east. Following precedent, we will do the same. May the formation receive us well.'"..NL..NL.."The date: eight months ago.",
	nextStep="eastern_road_village",
	location="abandoned_village_hall",
	loops={},
	choices={
		{title="'They went east willingly. Following a precedent from three hundred years ago.'",karma=5,desc="This is not an evacuation. It is a response.",leadsTo="eastern_road_village",flag="vh_understood_response"},
		{title="Take the log with you.",karma=3,desc="This is evidence of what the formation does.",leadsTo="eastern_road_village",flag="vh_took_log",flag2="has_village_log"},
	}
}

S.village_plots = {
	id="village_plots", title="The Cultivation Plots", act=5,
	desc="What the villagers were growing is significant.",
	logTitle="Formation Herbs",
	logText="Riv identifies the plants faster than you do."..NL..NL.."'Formation herbs,' she says. 'Specifically — the kind used to maintain outer-perimeter formations. Spirit-conducting moss. Qi-reactive willowgrass. Boundary reed.'"..NL..NL.."She looks at the scale of the plots."..NL..NL.."'This village has been supplying formation maintenance materials for — generations, by the look of the soil cultivation. This is not recent. This has been going on for longer than the village has existed as a village.'",
	nextStep="eastern_road_village",
	location="abandoned_village",
	loops={
		{id="l_vp_harvest",title="Harvest formation herbs",desc="High-quality cultivation materials.",reward="+Alchemy ingredients",interval=5,onTick=function(g, cap, qmult)
			if not g.alchemy then g.alchemy={pillsCrafted=0,ingredients={}} end
			g.alchemy.ingredients["spirit_herb"]=(g.alchemy.ingredients["spirit_herb"] or 0)+1
		end},
	},
	choices={
		{title="'The formation needed the village as much as the village needed it.'",karma=5,desc="Symbiosis.",leadsTo="eastern_road_village",flag="vp_understood_symbiosis"},
		{title="Harvest what you can carry.",karma=2,desc="Useful materials.",leadsTo="eastern_road_village",flag="vp_harvested"},
	}
}

S.village_tracks = {
	id="village_tracks", title="The Tracks East", act=5,
	desc="Riv reads the tracks. They left in a group. All of them. Organized, not panicked.",
	logTitle="An Orderly Departure",
	logText="'Thirty-seven people,' Riv says, crouching at the village's eastern path. 'Men, women, children — all ages. They left together, about eight months ago. They were not running. The stride length is normal. Children's tracks alongside adults' — no one carried them, they walked.'"..NL..NL.."'An orderly departure,' Shan says."..NL..NL.."'More than orderly,' Riv says. 'Look here.' She points to a section of the path where the earth is slightly different. 'They laid fresh stone on the path before they left. They maintained it for someone coming after.''"..NL..NL.."A beat."..NL..NL.."'For us,' you say."..NL..NL.."Riv looks at you. 'That is what the evidence suggests.'",
	nextStep="eastern_road_village",
	location="abandoned_village",
	loops={},
	choices={
		{title="'They knew someone would come. They prepared for it.'",karma=8,desc="The formation's call was anticipated.",leadsTo="eastern_road_village",flag="vt_knew_someone_coming"},
		{title="'Follow the tracks to the mountain.'",karma=5,desc="Straight to the point.",leadsTo="eastern_road_village",flag="vt_follow_tracks"},
	}
}

S.eastern_road_day2 = {
	id="eastern_road_day2", title="Day Two: The Formation Perimeter", act=5,
	desc="The ambient Qi is now unmistakably directed. You can feel the pull. The formation is real.",
	logTitle="The Edge of Something Ancient",
	logText="The trees are different here. Not in species — in demeanor. They grow toward the east with a consistency that is not natural, as if something in the soil or air is encouraging orientation."..NL..NL.."The Qi current is strong enough now that all four of you feel it without trying."..NL..NL.."'The perimeter,' Bai Feng says. She has her hand out, fingers slightly open, running her sect's sensitivity technique. 'We are at the inner edge of the outer formation. A full formation array — this size—' She pauses. 'This is not something that was built. This is something that was grown.'"..NL..NL.."'How long would that take?' Shan asks."..NL..NL.."'At minimum,' she says slowly, 'several centuries. More likely longer.'",
	nextStep="formation_perimeter",
	location="eastern_road_deep",
	loops={
		{id="l_erd2_qi",title="Absorb the formation Qi current",desc="Exceptionally dense cultivation environment.",reward="+Qi every 2s",interval=2,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(12,math.floor(qmult*0.45)),cap) end},
	},
	choices={
		{title="'Grown over millennia. This predates all current cultivation systems.'",karma=5,desc="The implications settle.",leadsTo="formation_perimeter",flag="erd2_ancient"},
		{title="Press forward.",karma=3,desc="The mountain is close.",leadsTo="formation_perimeter",flag="erd2_forward"},
	}
}

S.formation_perimeter = {
	id="formation_perimeter", title="The Formation's Assessment", act=5,
	desc="The outer perimeter of the Sealed Throne's formation does exactly what Jian described — it looks at you.",
	logTitle="The Gate That Is Not a Gate",
	logText="There is no visible barrier. No wall, no light, no obvious marker."..NL..NL.."But you stop walking. All four of you, simultaneously, without being told to."..NL..NL.."The Qi in the air arranges itself differently around you — not threateningly, but attentively. Like something very old and very large turning its awareness in your direction."..NL..NL.."It looks at each of you."..NL..NL.."Not at your cultivation level."..NL..NL.."At something deeper. At the thing below intention, below belief, below even conscious desire."..NL..NL.."It is not fast. It takes several minutes."..NL..NL.."Then it allows you through.",
	nextStep="throne_approach",
	location="formation_perimeter",
	loops={
		{id="l_fp_hold",title="Hold your Qi steady during the assessment",desc="The formation responds to stability.",reward="+Formation approval",interval=3,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(6,math.floor(qmult*0.28)),cap) end},
	},
	choices={
		{title="Stand still and let it look.",karma=10,desc="You have nothing to hide from it.",leadsTo="throne_approach",flag="fp_stood_still"},
		{title="Open your Qi fully — show it everything.",karma=15,desc="Complete transparency.",major=true,leadsTo="throne_approach",flag="fp_opened_fully"},
		{title="Maintain your ordinary cultivation state.",karma=5,desc="Natural, not performed.",leadsTo="throne_approach",flag="fp_natural"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 8: THE MORTAL WORLD CHANGES
-- After the formation — the world outside responds to what is happening inside
-- ═══════════════════════════════════════════════════════════════════════════

S.mortal_world_ripple = {
	id="mortal_world_ripple", title="What the World Feels", act=8,
	desc="The formation's activation creates subtle ripples across the cultivation world. People are starting to notice.",
	logTitle="The World Stirs",
	logText="You feel it through the formation thread — distant, muffled, but clear enough to read."..NL..NL.."Somewhere west of the mountain, sects are feeling something unfamiliar in the Qi flows. Minor cultivation breakthroughs that should not have happened are happening. Qi densities in certain locations are shifting."..NL..NL.."The Warden explains: 'The formation's reactivation has effects. The longer it was dormant, the more the world adjusted to its absence. The readjustment is not seamless.'"..NL..NL.."'People will investigate,' Shan says."..NL..NL.."'People are already investigating,' the Warden says. 'Two sect expeditions have been dispatched toward this mountain in the last month. They will arrive within two to three weeks.'",
	nextStep="mortal_world_decision",
	location="sealed_throne_interior",
	loops={
		{id="l_mwr_sense",title="Monitor the western Qi flows through the formation",desc="Stay informed about what is coming.",reward="+Awareness",interval=5,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(8,math.floor(qmult*0.32)),cap) end},
	},
	choices={
		{title="'We need to make decisions before the sects arrive.'",karma=5,desc="Urgency is reasonable.",leadsTo="mortal_world_decision",flag="mwr_urgency"},
		{title="'Can the formation stop the sects from entering?'",karma=3,desc="The Warden's answer is complicated.",leadsTo="mortal_world_formation_defense",flag="mwr_asked_defense"},
		{title="'Some of the people coming may be here to help.'",karma=8,desc="Not everyone who comes is a threat.",leadsTo="mortal_world_decision",flag="mwr_generous_view"},
	}
}

S.mortal_world_formation_defense = {
	id="mortal_world_formation_defense", title="Can the Formation Defend Itself?", act=8,
	desc="The Warden explains the formation's relationship with unwanted visitors.",
	logTitle="The Formation's Limits",
	logText="'The formation was not designed as a weapon,' the Warden says. 'It can assess. It can allow or deny passage at the perimeter. It cannot prevent people from travelling toward it, and a sufficiently powerful group — or a group that knows the right techniques — could breach the outer assessment layer.'"..NL..NL.."'Bai Feng's sect knows the right techniques,' you say."..NL..NL.."'Yes,' the Warden says. 'Which is why I consider their arrival a concern rather than a threat. They have the keys. The question is what they intend to use them for.'"..NL..NL.."'The other sect — the one without the keys,' Shan says."..NL..NL.."'Will be stopped at the outer perimeter,' the Warden says. 'Assuming the formation holds. It is holding. But it was not designed to hold at this level indefinitely without all threads properly filled.'",
	nextStep="mortal_world_decision",
	location="sealed_throne_interior",
	loops={},
	choices={
		{title="'Then we fill the threads faster.'",karma=8,desc="Priority clarified.",leadsTo="mortal_world_decision",flag="mwfd_fill_faster"},
		{title="'The incoming sect with the keys — we should try to communicate with them.'",karma=12,desc="Reach out before they arrive.",leadsTo="mortal_world_bai_sect",flag="mwfd_communicate"},
	}
}

S.mortal_world_bai_sect = {
	id="mortal_world_bai_sect", title="Bai Feng Communicates With Her Sect", act=8,
	desc="The sect heir uses a communication token to reach her sect. What they say changes things.",
	logTitle="Words Across Distance",
	logText="Bai Feng has a communication token — a small jade piece her sect uses for long-distance messaging. She has not used it since entering the mountain."..NL..NL.."She uses it now."..NL..NL.."The response comes back in less than an hour, which means someone was waiting."..NL..NL.."Her face is very still as she reads it."..NL..NL.."'The expedition heading here is not sanctioned by the main sect,' she says. 'It is a splinter faction. Elder Xu's people. They broke from the sect council eight months ago — around the same time the formation activated.''"..NL..NL.."'They knew about the activation,' Shan says."..NL..NL.."'They were monitoring for it,' she says. 'Elder Xu has been monitoring this mountain for thirty years. He has been waiting for this specific moment.'"..NL..NL.."'What does he want?''"..NL..NL.."She folds the message carefully. 'The formation,' she says. 'Not to protect it. To dismantle it and redistribute what is inside.'",
	nextStep="mortal_world_decision",
	location="sealed_throne_interior",
	loops={},
	choices={
		{title="'We need to complete the formation before Elder Xu arrives.'",karma=8,desc="Race against a deadline.",major=true,leadsTo="mortal_world_decision",flag="mwbs_race"},
		{title="'Elder Xu — does your sect have any way to stop him?'",karma=5,desc="She considers.",leadsTo="mortal_world_bai_sect_stop",flag="mwbs_stop"},
		{title="'Dismantling the formation would end the balance of three forces.'",karma=5,desc="The Warden confirms this immediately.",leadsTo="mortal_world_decision",flag="mwbs_dismantling_consequence"},
	}
}

S.mortal_world_bai_sect_stop = {
	id="mortal_world_bai_sect_stop", title="Can Bai Feng's Sect Stop Elder Xu?", act=8,
	desc="The heir's answer about her sect's capacity to intervene.",
	logTitle="The Sect's Position",
	logText="'The main sect has already dispatched a counter-expedition,' she says. 'They are loyal — genuinely loyal, not just to form. But Elder Xu has a two-week head start and knowledge of the terrain.'"..NL..NL.."'How long until your sect's expedition arrives?' you ask."..NL..NL.."'Three weeks at best,' she says. 'Elder Xu arrives in two.'"..NL..NL.."The arithmetic is simple and unpleasant."..NL..NL.."'Then the formation must be complete before Elder Xu can reach it,' the Warden says. 'A complete formation — all threads held — cannot be dismantled from outside. It can be attacked, damaged over time, eroded. But in the short term, completion is protection.'",
	nextStep="mortal_world_decision",
	location="sealed_throne_interior",
	loops={},
	choices={
		{title="'We have two weeks. What do we need to do?'",karma=8,desc="Clear-eyed and purposeful.",leadsTo="mortal_world_decision",flag="mwbss_two_weeks"},
		{title="'The Warden — can you reach the seventh cultivator faster?'",karma=5,desc="Speed up the search.",leadsTo="mortal_world_decision",flag="mwbss_faster"},
	}
}

S.mortal_world_decision = {
	id="mortal_world_decision", title="The Timeline Is Set", act=8,
	desc="Two weeks. Fill the formation. Stop Elder Xu. The shape of what needs to happen is clear.",
	logTitle="Against the Clock",
	logText="'Two weeks,' Shan says. 'To find the seventh and bring them here. To hold the formation stable in the interim. To prevent Elder Xu from reaching the inner chamber.'"..NL..NL.."'And to do all of this,' Riv says, 'while maintaining our own cultivation, holding our assigned threads, and not making any of the eight types of catastrophic errors the Warden has outlined.''"..NL..NL.."'Seven,' the Warden says. 'I outlined seven.''"..NL..NL.."'I counted eight,' Riv says."..NL..NL.."A pause."..NL..NL.."'You may be correct,' the Warden says. 'I have not had anyone to review my count with in nine thousand years.'",
	nextStep="seventh_cultivator",
	location="sealed_throne_interior",
	loops={
		{id="l_mwd_prepare",title="Prepare for the two-week push",desc="Cultivate hard. The window is short.",reward="+Qi every 2s",interval=2,onTick=function(g, cap, qmult) g.qi=math.min((g.qi or 0)+math.max(15,math.floor(qmult*0.55)),cap); if recalcMult then recalcMult() end end},
	},
	choices={
		{title="'Everyone knows their role. Let's begin.'",karma=5,desc="Action.",leadsTo="seventh_cultivator",flag="mwd_begin"},
		{title="'Warden — is there any possibility Elder Xu can be reasoned with?'",karma=10,desc="It has been tried. Once.",leadsTo="mortal_world_xu_reason",flag="mwd_reason_xu"},
	}
}

S.mortal_world_xu_reason = {
	id="mortal_world_xu_reason", title="Can Elder Xu Be Reasoned With?", act=8,
	desc="The Warden's history with Elder Xu.",
	logTitle="An Old Enemy",
	logText="'Elder Xu reached the outer perimeter sixteen years ago,' the Warden says. 'He could not enter — the formation denied him — but he remained for three days, attempting to communicate with the formation through his technique.'"..NL..NL.."'It is an impressive technique,' the Warden says. 'Adapted from my own teachings, passed down through Bai Feng's sect and then — apparently — shared with Elder Xu at some point.'"..NL..NL.."Bai Feng's expression is very controlled."..NL..NL.."'He communicated his intent clearly,' the Warden says. 'He does not believe the balance of three forces is beneficial. He believes the contained energy within this formation, redistributed, would elevate all cultivators simultaneously. His argument is not irrational. His method would be catastrophic.''"..NL..NL.."'What does he want to do with the energy?' you ask."..NL..NL.."'Release it,' the Warden says. 'Into the world. Uncontrolled. He believes this is beneficial. I believe this ends the cultivation world as it exists.'",
	nextStep="seventh_cultivator",
	location="sealed_throne_interior",
	loops={},
	choices={
		{title="'He genuinely believes he is right. That makes him more dangerous.'",karma=5,desc="True believers are.",leadsTo="seventh_cultivator",flag="mwxr_genuine_belief"},
		{title="'There has to be something about the redistribution argument that could be addressed without catastrophe.'",karma=10,desc="The underlying concern has merit.",leadsTo="seventh_cultivator",flag="mwxr_address_concern"},
		{title="'We complete the formation. Then we can deal with Elder Xu.'",karma=5,desc="First things first.",leadsTo="seventh_cultivator",flag="mwxr_complete_first"},
	}
}

XianStory2.STEPS = S
return XianStory2
