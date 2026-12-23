-- v116 (cache-bust: 2026-04-30)
-- ═══════════════════════════════════════════════════════════════════════════════
-- XianStory — Main Story Module for Peak Martial (the god of this world is Xian)
-- All story steps, three karma variants (Neutral / Good / Evil), clan branches,
-- realm-gated choices, and cultivation-aware branching.
-- No endings are decided — only branching paths.
-- ═══════════════════════════════════════════════════════════════════════════════

local XianStory = {}

-- Shorthand newline used throughout
local NL = string.char(10)

-- ── Realm tier helpers ──────────────────────────────────────────────────────
-- Used in choice gating: some choices only appear if player has the realm/atk/hp
local function realmAtLeast(G, maj)
	return (G.majorRealm or 0) >= maj
end
local function atkAtLeast(G, val)
	return ((G.atk or 10) * (G.atkMult or 1)) >= val
end
local function hpAtLeast(G, val)
	return (G.hpMax or 50) >= val
end
local function karma(G)
	return G.karma or 0
end
local function isGood(G)   return karma(G) >= 30 end
local function isEvil(G)   return karma(G) <= -30 end
local function isNeutral(G) return not isGood(G) and not isEvil(G) end

-- ── Clan helpers ────────────────────────────────────────────────────────────
local function clanName(G)
	return G.clan and G.clan.name or nil
end
local function bloodlineRarity(G)
	return G.bloodline and G.bloodline.rarity or "Common"
end
local RARE_BLOODLINES = {Rare=true,Epic=true,Transcendent=true,Celestial=true,Legendary=true,Mythic=true,Divine=true}
local function hasRareBloodline(G)
	return RARE_BLOODLINES[bloodlineRarity(G)] == true
end
local HIGH_BLOODLINES = {Celestial=true,Legendary=true,Mythic=true,Divine=true}
local function hasHighBloodline(G)
	return HIGH_BLOODLINES[bloodlineRarity(G)] == true
end

-- ── Choice filter ───────────────────────────────────────────────────────────
-- Each choice can have a `gate` function(G) → bool. Hidden if gate returns false.
-- This lets realm, karma, bloodline, clan, and flags gate choices naturally.

-- ── Loop reward shorthands ──────────────────────────────────────────────────
local function qiLoop(frac, interval)
	return function(G, qiNeeded, qiMultiplier)
		G.qi = math.min((G.qi or 0) + math.max(2, math.floor((qiMultiplier or 1) * frac)), qiNeeded)
	end
end
local function ssLoop(flat)
	return function(G)
		G.spiritStones = (G.spiritStones or 0) + math.max(1, flat + (G.majorRealm or 0))
	end
end
local function insightLoop(amt)
	-- Insight is library-only. Story loops award spirit stones instead.
	return function(G)
		G.spiritStones = (G.spiritStones or 0) + math.max(1, math.floor(amt * 0.5))
	end
end
local function hpLoop(frac)
	return function(G)
		G.hp = math.min((G.hp or 0) + math.max(1, math.floor((G.hpMax or 50) * frac)), G.hpMax or 50)
	end
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP DEFINITIONS
-- Each step: id, title, desc, logTitle, logText, nextStep, location,
--            loops[], choices[], variant (optional: "neutral"/"good"/"evil"/nil=all)
-- ═══════════════════════════════════════════════════════════════════════════════

local S = {}  -- all steps indexed by id

-- ── Utility: register step ──────────────────────────────────────────────────
local function step(t)
	S[t.id] = t
	return t
end

-- ════════════════════════════════════════════════════════════════════════════
-- ACT I: THE ORDINARY WORLD (shared by all three variants)
-- ════════════════════════════════════════════════════════════════════════════

step{id="pregame",
	title="An Ordinary Afternoon",
	desc="You have some free time. You open your device looking for a game to play.",
	logTitle="An ordinary afternoon",
	logText="It is an off day. Work is done. You sit at your device with no particular plan."..NL..NL.."You open a games list and start scrolling. Nothing stands out — until a title catches your eye."..NL..NL.."Xian: Path of Cultivation."..NL..NL.."You have never heard of it. The description is sparse. The art is striking. On impulse, you click install.",
	nextStep="loading_screen", location="real_world",
	loops={},
	choices={
		{title="Install immediately without reading more.", desc="Impulse.", karma=0, leadsTo="loading_screen", flag="installed_fast"},
		{title="Read the reviews first.", desc="You find almost none. Three stars. 'Can't stop playing.' No other comment.", karma=2, leadsTo="loading_screen", flag="read_reviews"},
		{title="Check if anyone you know has played it.", desc="Nobody has.", karma=0, leadsTo="loading_screen", flag="checked_friends"},
	}
}

step{id="loading_screen",
	title="The Game Installs",
	desc="The progress bar fills slowly. Something about this feels different from the start.",
	logTitle="The loading screen",
	logText="The loading bar crawls."..NL..NL.."Halfway through, the screen flickers."..NL..NL.."For just a moment — less than a frame — you see something behind the loading art. A figure. White. Watching."..NL..NL.."Then it is gone. The game finishes loading. You press PLAY.",
	nextStep="sucked_in", location="real_world",
	loops={},
	choices={
		{title="Press PLAY without hesitation.", desc="You're here to play.", karma=0, leadsTo="sucked_in", flag="played_fast"},
		{title="Pause before pressing. You're not sure why.", desc="Something felt wrong about that flicker.", karma=3, leadsTo="sucked_in", flag="hesitated"},
		{title="Try to screenshot what you saw.", desc="The photo is just the normal loading screen.", karma=2, leadsTo="sucked_in", flag="tried_screenshot"},
	}
}

step{id="sucked_in",
	title="You Are Pulled In",
	desc="The screen grows impossibly bright. You feel your body lighten. And then — nothing.",
	logTitle="Into the light",
	logText="The moment you click PLAY the screen erupts in white light."..NL..NL.."It is not a loading screen. It is not a cutscene."..NL..NL.."You feel the chair leave you. The room dissolves. There is only white — warm, total, impossible — and then a silence so complete it has weight."..NL..NL.."You are no longer in your room.",
	nextStep="meet_xian", location="void",
	loops={},
	choices={}
}

step{id="meet_xian",
	title="Xian Speaks",
	desc="A presence without gender, without age. White as the space around you. It knows your name.",
	logTitle="The god Xian",
	logText="The silence ends."..NL..NL.."A figure stands before you — or perhaps has always been there. Pure white. No features you can hold in memory. No voice you can describe afterward."..NL..NL.."It speaks, and the words arrive already understood:"..NL..NL.."'I have been waiting for you. Not long — time is different here. You came looking for a game. What you found is something older. I am Xian. This world you have entered is real enough that your choices will matter.'"..NL..NL.."'Every path is open. Every choice is yours. But the path you walk will shape you — and the world will notice.'",
	nextStep="bloodline_reveal", location="void",
	loops={},
	choices={
		{title="'Why me?'", desc="The simplest question. Xian considers it.", karma=3, leadsTo="bloodline_reveal", flag="asked_why"},
		{title="'What is this place?'", desc="Practical.", karma=2, leadsTo="bloodline_reveal", flag="asked_place"},
		{title="'What do you want from me?'", desc="You skip the wonder. You want to know the cost.", karma=0, leadsTo="bloodline_reveal", flag="asked_cost"},
		{title="Say nothing. Wait.", desc="Xian notices your patience.", karma=5, leadsTo="bloodline_reveal", flag="waited_xian"},
	}
}

step{id="bloodline_reveal",
	id2="BLOODLINE_REVEAL",
	title="Your Blood Speaks",
	desc="Xian looks at you — not your face, but something behind it. Then it tells you what it sees.",
	logTitle="The bloodline",
	logText="'Before you choose a path,' Xian says, 'there is something you should know about yourself.'"..NL..NL.."'Your blood carries a lineage. Most mortals do not know this. Most never will.'"..NL..NL.."It gestures. A faint light rises from your chest."..NL..NL.."'This is what you were born with. It will shape how the world responds to you. It does not dictate your choices — but it does open certain doors that others cannot open.'"..NL..NL.."'And close certain doors that others can.'"..NL..NL.."It fades. Xian looks at you steadily."..NL..NL.."'Now. The world waits.'",
	nextStep="xian_path_reveal", location="void",
	loops={},
	choices={
		{title="'What does my bloodline mean in this world?'", desc="Xian explains briefly.", karma=3, leadsTo="xian_path_reveal", flag="asked_bloodline"},
		{title="'Is a stronger bloodline better?'", desc="'Stronger opens more. It also attracts more attention.'", karma=0, leadsTo="xian_path_reveal", flag="asked_power"},
		{title="'I didn't choose this bloodline.'", desc="'No. But you will choose what you do with it.'", karma=5, leadsTo="xian_path_reveal", flag="noted_inheritance"},
		-- Clan-gated: Divine bloodline holders get a special option
		{title="'I feel something ancient in this light. What is it?'",
		 desc="Xian pauses. 'That is not a common feeling. You may be more than you appear.'",
		 karma=8, leadsTo="xian_path_reveal", flag="felt_ancient",
		 gate=function(G) return hasHighBloodline(G) end},
	}
}

step{id="xian_path_reveal",
	id2="PATH_REVEAL",
	title="Xian Addresses Your Nature",
	desc="The god Xian speaks of what it sees in you — your path, your karma, and your life thus far.",
	logTitle="Your nature, revealed",
	logText="",  -- filled dynamically by getXianRevealText()
	nextStep="enter_world", location="void",
	loops={},
	choices={
		{title="'I understand. I am ready.'", desc="You accept what Xian has shown you.", karma=0, leadsTo="enter_world", flag="xian_ready"},
		{title="'Tell me more about karma.'", desc="Xian explains: karma is not punishment. It is resonance.", karma=3, leadsTo="enter_world", flag="asked_karma"},
		{title="'Can I choose a different path than the one you see?'", desc="'You can choose any path. I see tendencies, not destiny.'", karma=2, leadsTo="enter_world", flag="challenged_path"},
		{title="'What happens if I walk all three paths?'", desc="Xian is quiet for a moment. 'That has happened before. Once.'", karma=5, leadsTo="enter_world", flag="asked_hybrid"},
	}
}

step{id="enter_world",
	isVariantNode=true,
	title="Enter the World",
	desc="The void gives way. Beneath your feet, ground. Around you, a world of Qi and possibility.",
	logTitle="The world of Xian",
	logText="The white dissolves."..NL..NL.."You land in a vast mist-covered landscape. Mountains. Ancient trees. A sky that feels larger than any sky you have known. The air hums faintly with Qi."..NL..NL.."Five roads shimmer at your feet. Xian's voice, distant now: 'The first choice is yours alone.'",
	nextStep=nil, location="mortal_world",
	loops={
		{id="l_enter_breathe", title="Breathe in the world", desc="Let the ambient Qi of this new world settle into you.", reward="+Qi every 8s", interval=8, onTick=qiLoop(0.10, 8)},
	},
	choices={}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT II: THE FIRST ROADS (branching by path variant)
-- Each variant has its own flavour of the same early locations
-- ════════════════════════════════════════════════════════════════════════════

-- ── OUTSKIRTS branch ────────────────────────────────────────────────────────

step{id="outskirts_wander",
	title="The Open Wilds",
	desc="Untamed land. Spirit beasts. A path on the horizon. The world has not yet noticed you.",
	logTitle="Into the wilds",
	logText="You leave the starting area and walk into open, misty terrain. Spirit beasts watch you from the treeline. The air here is thick with wild Qi — untamed and electric."..NL..NL.."There is no one to tell you what to do. That is either freedom or danger. Possibly both.",
	nextStep="outskirts_encounter", location="outskirts",
	loops={
		{id="l_scavenge", title="Scavenge the Wilds", desc="Search for spirit herbs and loose spirit stones.", reward="+SS every 4s", interval=4, onTick=ssLoop(1)},
		{id="l_wander_qi", title="Wander and Absorb", desc="Move through the wild Qi field. Let it teach you.", reward="+Qi every 6s", interval=6, onTick=qiLoop(0.15, 6)},
	},
	choices={
		{title="Follow the spirit beast tracks deeper into the wilds.", desc="You follow where the strongest Qi leads.", karma=-2, leadsTo="outskirts_encounter", flag="followed_tracks"},
		{title="Stay at the edge and observe first.", desc="You watch before you act.", karma=3, leadsTo="outskirts_encounter", flag="observed_edge"},
		{title="Walk toward the settlement smoke on the horizon.", desc="People before wilderness.", karma=2, leadsTo="ironveil_road", flag="chose_settlement"},
		{title="Find high ground and survey the whole region.", desc="Information is cultivation.", karma=4, leadsTo="outskirts_encounter", flag="took_high_ground"},
		-- Bloodline gate: rare+ bloodlines can sense Qi nodes
		{title="Close your eyes. Your blood pulls toward something.",
		 desc="A faint resonance — something underground, something old.",
		 karma=5, leadsTo="outskirts_underground", flag="sensed_node",
		 gate=function(G) return hasRareBloodline(G) end},
	}
}

step{id="outskirts_encounter",
	title="The First Meeting",
	desc="You are not the only one in these wilds. Someone else found this territory first.",
	logTitle="The first stranger",
	logText="You are not alone."..NL..NL.."A cultivator about your age — maybe slightly older — is crouched over a spirit herb, carefully cutting the root without disturbing the Qi flow. Precise work."..NL..NL.."They hear you coming and stand in one fluid motion. Not aggressive. Ready."..NL..NL.."'Fresh arrival,' they say. It is not a question. 'You smell like the void. How long ago?'"..NL..NL.."Their Qi signature is warm. Competent. Not threatening — yet.",
	nextStep="outskirts_hunter", location="outskirts",
	loops={
		{id="l_enc_gather", title="Gather while talking", desc="No reason to waste time.", reward="+SS every 5s", interval=5, onTick=ssLoop(1)},
		{id="l_enc_qi", title="Quietly cultivate", desc="Let the conversation come to you.", reward="+Qi every 7s", interval=7, onTick=qiLoop(0.12, 7)},
	},
	choices={
		{title="'Just now. What is this place exactly?'", desc="Open and direct.", karma=3, leadsTo="outskirts_hunter", flag="enc_honest"},
		{title="'Long enough to find my footing. Who are you?'", desc="You deflect the question.", karma=0, leadsTo="outskirts_hunter", flag="enc_deflect"},
		{title="Say nothing. Study their Qi signature instead.", desc="You learn more by watching than asking.", karma=2, leadsTo="outskirts_hunter", flag="enc_observe"},
		{title="'Why do you care?'", desc="Immediately territorial. They blink once — then smile.", karma=-4, leadsTo="outskirts_hunter", flag="enc_hostile"},
		-- Realm gate: if already past mortal shell, different opening
		{title="'I've been here before. In another life.'",
		 desc="Something about this feels familiar. They look at you differently.",
		 karma=0, leadsTo="outskirts_hunter", flag="enc_reinc",
		 gate=function(G) return (G.reincarnations or 0) > 0 end},
	}
}

step{id="outskirts_hunter",
	title="The Hunter's Camp",
	desc="A veteran hunter. He has walked these lands for decades. He has a question for you.",
	logTitle="The old hunter",
	logText="A weathered hunter sits by his fire and looks you over without surprise."..NL..NL.."His name is Dao Wei. He has been hunting spirit beasts in these wilds since before you were born — in any life."..NL..NL.."'Sit,' he says. He does not ask. He has boiled tea."..NL..NL.."'You want to survive out here? Choose now: fast and hungry, or slow and unbreakable. There is no third way.'"..NL..NL.."He passes you the tea. You notice his hands are perfectly steady.",
	nextStep="crossroads", location="outskirts",
	loops={
		{id="l_hunt_learn", title="Learn from Dao Wei", desc="He teaches you to read spirit beast tracks.", reward="+Qi every 5s", interval=5, onTick=qiLoop(0.18, 5)},
		{id="l_fire_med", title="Meditate by the fire", desc="The fire's Qi is steady and warm.", reward="+Qi every 6s", interval=6, onTick=qiLoop(0.15, 6)},
		{id="l_hunt_gather", title="Hunt while he watches", desc="He corrects your technique twice. You don't mind.", reward="+SS every 4s", interval=4, onTick=ssLoop(2)},
	},
	choices={
		{title="'Fast and hungry. I want power and I want it now.'", desc="He nods slowly. 'Then you'll break young.'", major=true, karma=-5, leadsTo="crossroads", flag="chose_fast"},
		{title="'Slow and unbreakable. Patience is the only real strength.'", desc="He sets down his cup. 'Now that is something to build on.'", major=true, karma=10, leadsTo="crossroads", flag="chose_slow"},
		{title="'I'll find my own answer.'", desc="He laughs — genuinely. 'Good. I was hoping you'd say that.'", karma=5, leadsTo="crossroads", flag="chose_own"},
		{title="'What would you choose, if you were starting again?'", desc="He is quiet for a long time.", karma=6, leadsTo="crossroads", flag="asked_dao_wei"},
		-- ATK gate: if already strong, he notices
		{title="'I already know which one I am.'",
		 desc="He looks at your hands. 'Yes. I can see that.'",
		 karma=0, leadsTo="crossroads", flag="knew_self",
		 gate=function(G) return atkAtLeast(G, 50) end},
	}
}

-- ── UNDERGROUND branch (bloodline gate) ─────────────────────────────────────

step{id="outskirts_underground",
	title="The Resonance Below",
	desc="Your blood led you here. Something ancient is buried in this ground.",
	logTitle="The underground node",
	logText="You follow the pull."..NL..NL.."Thirty minutes of walking. No path — you're navigating by feeling."..NL..NL.."Then a depression in the earth, half-covered in moss. When you brush it aside, the stone beneath glows faintly."..NL..NL.."An ancient formation node. Pre-sect era. The kind that forms over thousands of years without human intervention."..NL..NL.."It responds to your presence immediately. Whatever is in your bloodline — it knows this.",
	nextStep="outskirts_hunter", location="outskirts",
	loops={
		{id="l_underground_absorb", title="Absorb the node's Qi", desc="Ancient Qi, undiluted. Your bloodline filters it perfectly.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.30, 3)},
		{id="l_underground_study", title="Study the formation", desc="This formation predates any sect you know of.", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
	},
	choices={
		{title="Absorb as much as you can before moving on.", desc="The node dims slightly when you leave. You feel different.", karma=0, leadsTo="outskirts_hunter", flag="absorbed_node"},
		{title="Take only a little. Leave most of it intact.", desc="Restraint. The node stays bright.", karma=12, leadsTo="outskirts_hunter", flag="left_node"},
		{title="Mark the location and come back later.", desc="You note the position carefully.", karma=3, leadsTo="outskirts_hunter", flag="marked_node"},
		-- High bloodline: unlock deeper communion
		{title="Press both hands to it. Let it speak to you.",
		 desc="Images flood in — not memories, something older. A lineage.",
		 major=true, karma=8, leadsTo="bloodline_vision", flag="communed_node",
		 gate=function(G) return hasHighBloodline(G) end},
	}
}

step{id="bloodline_vision",
	title="The Lineage Speaks",
	desc="The ancient node shows you something that has been waiting in your blood for generations.",
	logTitle="Bloodline vision",
	logText="The images are not quite memories."..NL..NL.."They are more like echoes — moments from lives you never lived but somehow remember. Cultivators who looked like you. Who moved like you. Who made choices you recognise."..NL..NL.."The last echo is clearest:"..NL..NL.."Someone standing at a threshold — a door made of pure compressed Qi — and choosing to seal it rather than open it. Deliberately. With full understanding of what they were giving up."..NL..NL.."The vision ends. The node is dark now. Spent."..NL..NL.."You don't know what the door was. But you know it still exists somewhere in this world."..NL..NL.."And you know your bloodline has been looking for it ever since.",
	nextStep="outskirts_hunter", location="outskirts",
	loops={
		{id="l_vision_med", title="Meditate on what you saw", desc="Process the lineage memories.", reward="+Qi every 4s +Insight", interval=4, onTick=function(G, qn, qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.22)),qn); G.insight=math.min((G.insight or 1)+2,G.insightMax or 50) end},
	},
	choices={
		{title="'I need to find that door.'", desc="A direction crystallises.", major=true, karma=5, leadsTo="outskirts_hunter", flag="seek_door"},
		{title="'What was sealed might have been sealed for good reason.'", desc="Caution.", karma=8, leadsTo="outskirts_hunter", flag="caution_door"},
		{title="Set it aside. This world has more immediate concerns.", desc="Pragmatic.", karma=0, leadsTo="outskirts_hunter", flag="set_aside_vision"},
	}
}

-- ── IRONVEIL branch ──────────────────────────────────────────────────────────

step{id="ironveil_road",
	title="The Road to Ironveil",
	desc="The settlement is half a day's walk. The road is old and well-used.",
	logTitle="To Ironveil",
	logText="The road to Ironveil is marked by old waystone carvings — cultivator script, mostly faded. This road was important once."..NL..NL.."You pass three other travellers going the opposite direction. None of them look at you.",
	nextStep="ironveil_arrive", location="caravan_road",
	loops={
		{id="l_road_walk", title="Walk and cultivate", desc="Qi flows differently in motion.", reward="+Qi every 7s", interval=7, onTick=qiLoop(0.12, 7)},
	},
	choices={
		{title="Ask the travellers what they're running from.", desc="They don't answer. One looks back over their shoulder.", major=true, karma=0, leadsTo="ironveil_arrive", flag="asked_travellers"},
		{title="Study the waystone carvings.", desc="Old cultivation script. Some you can read. Some you can't — yet.", karma=4, leadsTo="ironveil_arrive", flag="read_waystones"},
		{title="Pick up your pace.", desc="Something about those travellers unsettled you.", karma=0, leadsTo="ironveil_arrive", flag="walked_fast"},
	}
}

step{id="ironveil_arrive",
	title="Ironveil Town",
	desc="Smoke, forge-fire, and the sound of iron on iron. A mining settlement in the shadow of a mountain.",
	logTitle="Ironveil Town",
	logText="You walk through the gate of a noisy, smoke-filled settlement."..NL..NL.."Ironveil runs on ore and stubbornness. The mountain behind it holds something the miners have been extracting for three generations. The town elder spots you before you spot him."..NL..NL.."'Cultivator,' he says. 'We haven't had one of you here in some time. I could use your strength — if you're willing to earn your keep.'"..NL..NL.."His name is Bao Geng. He is not asking you to fight anything yet. He is studying you first.",
	nextStep="ironveil_elder", location="ironveil_town",
	loops={
		{id="l_mine", title="Mine Ore", desc="Extract iron ore from the Ironveil shafts.", reward="+SS every 5s", interval=5, onTick=ssLoop(2)},
		{id="l_haul", title="Haul Goods", desc="Transport ore carts to the smelter.", reward="+SS every 6s", interval=6, onTick=ssLoop(1)},
		{id="l_night_cultivate", title="Cultivate at Night", desc="The earthen Qi field enhances cultivation.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.18, 4)},
	},
	choices={
		{title="Accept Bao Geng's offer immediately.", desc="Goodwill matters more than leverage.", karma=8, leadsTo="ironveil_elder", flag="accepted_work"},
		{title="Negotiate payment first.", desc="Fair is fair.", karma=0, leadsTo="ironveil_elder", flag="negotiated_work"},
		{title="Refuse and explore the town on your own.", desc="You are not a labourer.", karma=-5, leadsTo="ironveil_elder", flag="refused_work"},
		{title="Offer to help without asking for pay.", desc="Generosity without expectation.", karma=12, leadsTo="ironveil_elder", flag="helped_free"},
		-- HP gate: the town has a beast problem only a strong cultivator can help
		{title="'What's the real problem here? Not the ore — the other thing.'",
		 desc="Bao Geng blinks. 'How did you know?'",
		 karma=5, leadsTo="ironveil_beast_problem", flag="saw_problem",
		 gate=function(G) return hpAtLeast(G, 150) end},
	}
}

step{id="ironveil_beast_problem",
	title="The Beast in the Mountain",
	desc="Ironveil has a problem they haven't told travellers about. Something has been coming down from the peak at night.",
	logTitle="The mountain's hunger",
	logText="Bao Geng takes you aside — away from the other miners."..NL..NL.."'Three weeks ago something started coming down from the upper peak. Not common beasts. Something older. It takes the ore we leave outside and sometimes a person.'"..NL..NL.."'We've lost four workers. The sect representative we hired ran on the second night.'"..NL..NL.."'You're the first cultivator who looked at me like you already knew.' He pauses. 'Can you handle something like that?'",
	nextStep="ironveil_elder", location="ironveil_town",
	loops={
		{id="l_beast_prep", title="Prepare for the night", desc="Inspect the mountain's Qi signature from below.", reward="+Qi every 4s +Insight", interval=4, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(3,math.floor((qm or 1)*0.20)),qn); G.insight=math.min((G.insight or 1)+2,G.insightMax or 50) end},
	},
	choices={
		{title="'I can handle it. Show me where it came from.'", desc="You commit without the full picture. Bao Geng looks relieved.", major=true, karma=5, leadsTo="ironveil_elder", flag="agreed_beast"},
		{title="'Tell me everything about it first. Then I'll decide.'", desc="Patience before action.", karma=8, leadsTo="ironveil_elder", flag="asked_beast_details"},
		{title="'I'll watch tonight. No promises.'", desc="Cautious.", karma=3, leadsTo="ironveil_elder", flag="watched_beast"},
		-- Realm gate: if strong enough, direct challenge
		{title="'Bring it down now. I'll go up.'",
		 desc="Bao Geng stares. 'Up the mountain. In daylight.' You're already moving.",
		 major=true, karma=0, leadsTo="ironveil_elder", flag="direct_challenge",
		 gate=function(G) return realmAtLeast(G, 3) end},
	}
}

step{id="ironveil_elder",
	title="The Elder's Secret",
	desc="After several days, Bao Geng pulls you aside. The shaft they sealed three years ago is open again.",
	logTitle="The sealed shaft",
	logText="'There is a shaft we sealed three years ago,' Bao Geng says quietly."..NL..NL.."'Something is down there — something old. We lost two people. I think you might be different.'"..NL..NL.."He holds your gaze. He means it."..NL..NL.."The shaft is at the lowest level. The Qi that comes from it is not like the mountain Qi. It is colder. Older. And it has been growing stronger for the last month.",
	nextStep="crossroads", location="ironveil_town",
	loops={
		{id="l_mine2", title="Mine Ore", desc="Extract ore while you decide.", reward="+SS every 5s", interval=5, onTick=ssLoop(2)},
		{id="l_forge", title="Work the Forge", desc="Help the smiths — and listen to what they say.", reward="+Qi every 6s", interval=6, onTick=qiLoop(0.15, 6)},
	},
	choices={
		{title="Agree to investigate the sealed shaft.", desc="You will go down.", major=true, karma=0, leadsTo="shaft_descent", flag="investigate_shaft"},
		{title="Refuse — warn him to seal it deeper.", desc="Whatever is there should stay.", karma=12, leadsTo="crossroads", flag="sealed_shaft"},
		{title="Ask what payment comes with the risk.", desc="Danger demands compensation.", karma=-3, leadsTo="crossroads", flag="paid_investigate"},
		{title="'I'll go down if you come with me.'", desc="You don't want a solo descent based on a stranger's word.", karma=4, leadsTo="shaft_descent", flag="went_together"},
	}
}

step{id="shaft_descent",
	title="Into the Sealed Shaft",
	desc="The descent takes forty minutes. The Qi changes with every level. At the bottom: a door.",
	logTitle="The shaft",
	logText="The shaft has been carved by hand — not machine. Old hand. The markings on the walls shift from mining notation to something older as you go deeper."..NL..NL.."At the bottom, past the point where the mining equipment was abandoned, is a door."..NL..NL.."It is not a door anyone built. It formed from the rock — natural formation, compressed by millennia of Qi pressure into something that functions like a seal."..NL..NL.."The Qi coming through it is dense and unrecognisable. Whatever is on the other side has been there for a very long time."..NL..NL.."The door recognises your bloodline. You feel it — a slight warmth, a faint opening.",
	nextStep="crossroads", location="ironveil_shaft",
	loops={
		{id="l_shaft_absorb", title="Absorb the shaft Qi", desc="Dense and ancient. Dangerous if you absorb too fast.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.28, 3)},
		{id="l_shaft_study", title="Study the door", desc="The formation patterns are unlike anything in any sect manual.", reward="+Insight every 5s", interval=5, onTick=insightLoop(4)},
	},
	choices={
		{title="Push the door open.", desc="It opens easily. Almost eagerly.", major=true, karma=0, leadsTo="crossroads", flag="opened_shaft_door"},
		{title="Seal it more thoroughly and leave.", desc="Some things should stay sealed. You reinforce the natural formation.", major=true, karma=15, leadsTo="crossroads", flag="sealed_shaft_better"},
		{title="Mark it and bring others before opening.", desc="A decision this large needs more than one person.", karma=10, leadsTo="crossroads", flag="marked_shaft_door"},
		-- Bloodline gate: resonance gives you more information
		{title="Press your blood-hand to it and listen.",
		 desc="The door tells you something through your bloodline. Not everything. Enough.",
		 karma=5, leadsTo="crossroads", flag="listened_shaft",
		 gate=function(G) return hasRareBloodline(G) end},
	}
}

-- ── TEMPLE branch ───────────────────────────────────────────────────────────

step{id="temple_arrive",
	title="The Mountain Temple",
	desc="Ancient silence. A half-ruined structure. An old monk who says nothing and sees everything.",
	logTitle="The temple gates",
	logText="The monk opens the gate without a word and leads you to a meditation chamber."..NL..NL.."He places a single candle before you."..NL..NL.."'You did not come here for strength,' he says. 'You came because something called you. Sit. Listen.'"..NL..NL.."The temple is older than the sects. The monk is older than the temple. You get the feeling he has been waiting for someone, but he will not say who.",
	nextStep="temple_test", location="mountain_temple",
	loops={
		{id="l_inner", title="Meditate in the Inner Hall", desc="Deep meditation under the monk's guidance.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.20, 4)},
		{id="l_texts", title="Study Ancient Texts", desc="The temple library holds cultivation theory unavailable anywhere else.", reward="+Qi+Insight every 7s", interval=7, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(2,math.floor((qm or 1)*0.15)),qn); G.insight=math.min((G.insight or 1)+1,G.insightMax or 50) end},
		{id="l_breath", title="Practice Breathing Forms", desc="Structured exercises strengthen meridians.", reward="+Qi every 5s", interval=5, onTick=qiLoop(0.18, 5)},
	},
	choices={
		{title="'I seek power above all else.'", desc="The monk is not surprised. He has heard this before.", major=true, karma=-5, leadsTo="temple_test", flag="temple_power"},
		{title="'I seek understanding of cultivation.'", desc="The monk nods once. Something in him settles.", major=true, karma=15, leadsTo="temple_test", flag="temple_truth"},
		{title="Sit in silence. Take his advice literally.", desc="You take his advice literally. The monk smiles very slightly.", karma=8, leadsTo="temple_test", flag="temple_silent"},
		{title="'I am not sure why I am here.'", desc="An honest confession. He seems pleased.", karma=5, leadsTo="temple_test", flag="temple_unsure"},
		-- Insight gate: those who have studied know a specific question to ask
		{title="'The third breathing form in your manual — it is incomplete. Why?'",
		 desc="He looks at you sharply. 'How do you know that?' 'I read it carefully.'",
		 karma=10, leadsTo="temple_test", flag="caught_incomplete",
		 gate=function(G) return (G.insight or 1) >= 10 end},
	}
}

step{id="temple_test",
	title="The Monk's Test",
	desc="Three days pass. The monk returns with a dying spirit beast. He sets it before you. He asks only: what do you do?",
	logTitle="A test of character",
	logText="The creature is young. Badly wounded."..NL..NL.."The monk sets it before you and steps back."..NL..NL.."He asks only: 'What do you do?'"..NL..NL.."You notice that there are tools nearby — both healing tools and a blade. The monk does not indicate which. He does not look away.",
	nextStep="crossroads", location="mountain_temple",
	loops={
		{id="l_inner2", title="Meditate in the Inner Hall", desc="Deep cultivation while you decide.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.20, 4)},
	},
	choices={
		{title="Heal it.", desc="Uncertain, awkward, genuine. It responds slowly.", major=true, karma=20, leadsTo="crossroads", flag="healed_beast"},
		{title="End its suffering quickly and cleanly.", desc="A merciful death is still mercy. The monk watches your hands.", major=true, karma=3, leadsTo="crossroads", flag="ended_beast"},
		{title="Leave it. Nature takes its course.", desc="Interference is arrogance.", karma=-2, leadsTo="crossroads", flag="left_beast"},
		{title="Ask the monk what to do.", desc="You admit you do not know. He seems satisfied.", karma=10, leadsTo="crossroads", flag="asked_monk"},
		{title="Try to do both — ease the pain and let it recover or not on its own.", desc="A middle position. Harder than either extreme.", karma=12, leadsTo="crossroads", flag="did_both_beast"},
		-- HP gate: if strong enough, you can save it through force of cultivation
		{title="Pour your own Qi into it. Brute-force healing.",
		 desc="The monk's eyebrows rise. 'That is not a technique I taught you.'",
		 karma=15, leadsTo="crossroads", flag="qi_healed_beast",
		 gate=function(G) return hpAtLeast(G, 200) end},
	}
}

-- ── RAVINE branch ────────────────────────────────────────────────────────────

step{id="ravine_arrive",
	title="The Dark Ravine",
	desc="Cold air. Strange markings. A shadow that speaks.",
	logTitle="Below the light",
	logText="Deep in the gorge you find a cracked altar covered in sigils."..NL..NL.."A shadow detaches from the stone and takes a rough human shape."..NL..NL.."'Another one,' it says. 'State your purpose.'"..NL..NL.."It is not hostile. It is evaluating. There is a difference, but only barely.",
	nextStep="crossroads", location="dark_ravine",
	loops={
		{id="l_dark_qi", title="Absorb Dark Qi Traces", desc="Feed on demonic Qi residue. Fast. Karmic.", reward="+Qi every 3s -Karma", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.22)),qn); G.karma=math.max(-250,(G.karma or 0)-0.1) end},
		{id="l_sigils", title="Study the Sigil Markings", desc="Decode the ancient script in stone.", reward="+Insight every 8s", interval=8, onTick=insightLoop(2)},
	},
	choices={
		{title="'I seek strength beyond the mortal path.'", desc="The shadow tilts its head. 'Most do. Few admit it.'", major=true, karma=-20, leadsTo="ravine_shadow_deal", flag="ravine_power"},
		{title="'I came to understand what you are.'", desc="'Unusual. Come back when you have more Qi.'", karma=-5, leadsTo="crossroads", flag="ravine_scholar"},
		{title="'I seek nothing from you.'", desc="You deny wanting anything. The shadow doesn't believe you — correctly.", karma=0, leadsTo="crossroads", flag="ravine_neutral"},
		{title="Back away and leave.", desc="Something here is wrong. Your instincts scream.", major=true, karma=15, leadsTo="crossroads", flag="ravine_retreat"},
		-- Evil karma gate
		{title="'I want power. I'm willing to pay for it. Name your price.'",
		 desc="The shadow becomes very still. Then: 'Now we are having a conversation.'",
		 major=true, karma=-15, leadsTo="ravine_shadow_deal", flag="ravine_bargain",
		 gate=function(G) return isEvil(G) end},
	}
}

step{id="ravine_shadow_deal",
	title="The Shadow's Offer",
	desc="The shadow entity has something to offer. The cost is not what you expected.",
	logTitle="The bargain",
	logText="'I do not want Qi,' the shadow says. 'I have Qi. What I want is a name.'"..NL..NL.."'A name?'"..NL..NL.."'When the time comes — there will be a moment when you can speak a name and be heard in the right places. You will speak mine.'"..NL..NL.."'That is all?'"..NL..NL.."'That is not small. But yes, that is all.'"..NL..NL.."It extends a hand made of compressed shadow. In it: a small vial of something that shimmers between black and dark gold.",
	nextStep="crossroads", location="dark_ravine",
	loops={
		{id="l_shadow_absorb", title="Begin absorbing the offered power", desc="The shadow Qi integrates differently than normal Qi.", reward="+Qi every 2s -Karma", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(6,math.floor((qm or 1)*0.30)),qn); G.karma=math.max(-250,(G.karma or 0)-0.3) end},
	},
	choices={
		{title="Accept the deal.", desc="You take the vial. The shadow bows once — formally.", major=true, karma=-20, leadsTo="crossroads", flag="accepted_shadow_deal"},
		{title="'What name? I need to know before I agree.'", desc="'You will know it when you need it.' That is not a satisfying answer.", karma=0, leadsTo="crossroads", flag="questioned_shadow"},
		{title="'No deal. I don't trade favours I can't see clearly.'", desc="The shadow seems... almost disappointed.", karma=10, leadsTo="crossroads", flag="refused_shadow"},
		{title="'I want to know more about you first.'", desc="The shadow looks at you with something like interest.", karma=3, leadsTo="crossroads", flag="studied_shadow"},
	}
}

-- ── CARAVAN branch ───────────────────────────────────────────────────────────

step{id="caravan_life",
	title="Life on the Road",
	desc="The merchant Bao is sharper than he looks. Three days in, he turns to you.",
	logTitle="Caravan days",
	logText="The caravan crosses the mortal lands. Bao tells you stories at every stop."..NL..NL.."On the third day he turns to you."..NL..NL.."'I know you are a cultivator. What I do not know is what you actually want.'"..NL..NL.."He says it without accusation. He has probably asked this of fifty cultivators who've ridden with him. He seems genuinely curious.",
	nextStep="crossroads", location="caravan_road",
	loops={
		{id="l_guard", title="Guard the Caravan", desc="Keep watch through the night.", reward="+SS every 5s", interval=5, onTick=ssLoop(2)},
		{id="l_trade", title="Help Bao Trade", desc="Learn the value of things at each stop.", reward="+SS every 6s", interval=6, onTick=ssLoop(1)},
		{id="l_road_med", title="Meditate While Travelling", desc="Qi flows differently in motion.", reward="+Qi every 7s", interval=7, onTick=qiLoop(0.12, 7)},
	},
	choices={
		{title="'Wealth. Enough to never worry again.'", desc="Bao nods. 'Honest. Most don't admit that.'", karma=-3, leadsTo="crossroads", flag="caravan_wealth"},
		{title="'Experience. I want to see this world.'", desc="'Then you'll love the next three stops.'", karma=8, leadsTo="crossroads", flag="caravan_experience"},
		{title="'I am still deciding.'", desc="Bao respects this more than any other answer.", karma=5, leadsTo="crossroads", flag="caravan_undecided"},
		{title="'Power. I will do what it takes to get it.'", desc="Bao files this away carefully.", major=true, karma=-10, leadsTo="crossroads", flag="caravan_power"},
		{title="'I want to understand how this world actually works.'", desc="Bao looks at you differently. 'That is the right question.'", karma=10, leadsTo="crossroads", flag="caravan_understand"},
	}
}

-- ── BEAST HUNT branch ────────────────────────────────────────────────────────

step{id="outskirts_hunt",
	title="The Hunt Begins",
	desc="You track a spirit beast through dense undergrowth. You bring it down.",
	logTitle="First blood",
	logText="The beast is fast. You are faster."..NL..NL.."You bring it down on the third attempt."..NL..NL.."Standing over it, you feel something shift — a resonance between your Qi and the creature's dying energy. Something the beast had is now in you. Or trying to be."..NL..NL.."You choose what to do with it.",
	nextStep="crossroads", location="outskirts",
	loops={
		{id="l_hunt_b", title="Hunt Spirit Beasts", desc="Track and defeat wild beasts.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.22, 4)},
		{id="l_absorb_b", title="Absorb Beast Essence", desc="Channel fallen beast Qi into your core.", reward="+Qi every 6s", interval=6, onTick=qiLoop(0.18, 6)},
	},
	choices={
		{title="Consume the beast entirely. Take everything.", desc="Raw ambition. Your core grows heavier.", major=true, karma=-10, leadsTo="crossroads", flag="beast_consumed"},
		{title="Take only what you need.", desc="Enough. Not gluttony.", karma=5, leadsTo="crossroads", flag="beast_measured"},
		{title="Leave the rest for the land.", desc="The cycle continues. Something in you approves.", karma=8, leadsTo="crossroads", flag="beast_offered"},
		{title="Step back and observe before touching it.", desc="You watch the dying energy dissipate. You learn from watching.", karma=3, leadsTo="crossroads", flag="beast_observed"},
		-- Realm gate: strong cultivators can attempt beast taming
		{title="Try to stabilise it before it dies.",
		 desc="You pour Qi into it. Careful. Steady. It takes a long time.",
		 major=true, karma=18, leadsTo="crossroads", flag="beast_saved",
		 gate=function(G) return realmAtLeast(G, 2) end},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT III: THE CONVERGENCE — The Crossroads and forward
-- (All paths lead here. Karma state begins to diverge visibly.)
-- ════════════════════════════════════════════════════════════════════════════

step{id="crossroads",
	title="The Crossroads of Three Winds",
	desc="Three roads meet at a shattered waystone. A carved message. Three strangers already waiting.",
	logTitle="The Crossroads",
	logText="You were not looking for this place."..NL..NL.."The stone is old — older than the sect structures, older than the cultivator traditions you have been studying. The carving is deep and deliberate."..NL..NL.."'Turn back. The Throne remembers everyone who came before you.'"..NL..NL.."Three other cultivators are already here when you arrive. They do not speak to each other. They are all reading the same message."..NL..NL.."One wears temple robes — the Monk. One wears nothing but dust and dried blood — the Hunter. One wears sect colours you don't recognise — the Sect Heir."..NL..NL.."They all look at you when you approach."..NL..NL.."'You felt it too,' says the Monk. It is not a question.",
	nextStep="crossroads_meeting", location="shattered_waystone",
	loops={
		{id="l_cross_med", title="Meditate at the waystone", desc="The stone hums faintly with ancient Qi.", reward="+Qi every 5s", interval=5, onTick=qiLoop(0.18, 5)},
		{id="l_cross_study", title="Study the carvings", desc="There are more inscriptions on the underside.", reward="+Insight every 8s", interval=8, onTick=insightLoop(2)},
	},
	choices={
		-- Neutral response
		{title="'Yes. I felt it three days ago and followed it here.'",
		 desc="You admit the pull was real. The Monk nods.",
		 karma=2, leadsTo="crossroads_meeting", flag="cross_honest",
		 gate=function(G) return isNeutral(G) or isGood(G) end},
		-- Good karma response
		{title="'Something is wrong with this place. The Qi is fractured. It needs help.'",
		 desc="The Monk looks at you sharply. 'You can feel that?' The Hunter and Sect Heir turn.",
		 major=true, karma=8, leadsTo="crossroads_meeting_good", flag="cross_felt_fracture",
		 gate=function(G) return isGood(G) end},
		-- Evil karma response
		{title="'I followed the power. Same as all of you.'",
		 desc="The Sect Heir laughs quietly. 'At least one of us is honest.'",
		 karma=-3, leadsTo="crossroads_meeting_evil", flag="cross_follows_power",
		 gate=function(G) return isEvil(G) end},
		-- Universal options
		{title="'I don't know what you mean. I'm just passing through.'",
		 desc="None of them believe you. The Sect Heir smiles slightly.",
		 karma=0, leadsTo="crossroads_meeting", flag="cross_deflect"},
		{title="'What is the Throne?'",
		 desc="You skip the pleasantries. The three cultivators exchange a glance.",
		 karma=3, leadsTo="crossroads_meeting", flag="cross_direct"},
	}
}

-- NEUTRAL/default crossroads meeting
step{id="crossroads_meeting",
	title="Three Paths, One Destination",
	desc="The four of you share what you know. It is not much. But it is enough to take the next step.",
	logTitle="The meeting at the crossroads",
	logText="Their names don't matter in this moment — you'll know them as the Monk, the Hunter, and the Sect Heir."..NL..NL.."The Monk: 'There is a palace. Sealed for ten thousand years. Three weeks ago the seal began to fail.'"..NL..NL.."The Hunter: 'Every beast in the eastern range fled west the same night.'"..NL..NL.."The Sect Heir says nothing. She pulls out a map. In the centre is a mark none of you drew."..NL..NL.."'The Sealed Throne,' you say. No one asks how you knew the name."..NL..NL.."The Sect Heir looks at you for a long moment. 'All four of us here, from four different roads. That is not coincidence. Something is choosing.'"..NL..NL.."The question is whether you go together — and whether together means the same thing to all of you.",
	nextStep="throne_road_decision", location="shattered_waystone",
	loops={
		{id="l_cross_talk", title="Exchange cultivation knowledge", desc="The three cultivators each know things you don't.", reward="+Qi+Insight every 6s", interval=6, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(2,math.floor((qm or 1)*0.15)),qn); G.insight=math.min((G.insight or 1)+1,G.insightMax or 50) end},
	},
	choices={
		{title="'We go together. This is too large for any one of us.'",
		 desc="Proposal of alliance. The Monk agrees immediately. The Hunter after a pause. The Sect Heir after a longer one.",
		 major=true, karma=12, leadsTo="throne_road_alliance", flag="cross_alliance"},
		{title="'We each go alone. Whatever is there — may the strongest claim it.'",
		 desc="The Hunter nods. The Monk shakes his head. The Sect Heir says nothing.",
		 major=true, karma=-8, leadsTo="throne_road_solo", flag="cross_compete"},
		{title="'We share information but make no promises to each other.'",
		 desc="Neutral agreement. Everyone accepts — for different reasons.",
		 karma=4, leadsTo="throne_road_neutral", flag="cross_neutral"},
		{title="Ask each of them what they want from the Throne.",
		 desc="The answers are more honest than you expected.",
		 karma=6, leadsTo="throne_road_decision", flag="asked_wants"},
	}
}

-- GOOD karma crossroads meeting — they sense the fracture
step{id="crossroads_meeting_good",
	title="The Fractured Qi",
	desc="You were the only one who felt it immediately. That changes the dynamic of this meeting.",
	logTitle="The good path convergence",
	logText="The three cultivators look at you differently now."..NL..NL.."'The Qi here is fractured,' the Monk says. 'Like a Dao that has been broken and imperfectly repaired.'"..NL..NL.."'That is what the Throne's failing seal feels like,' you say. You don't know how you know this."..NL..NL.."The Hunter crosses her arms. 'You're saying the Throne is — what? In pain?'"..NL..NL.."'Something like that.'"..NL..NL.."The Sect Heir: 'The sect records describe the original Throne-holder as someone who stabilised the three forces willingly. A caretaker, not a conqueror. If the seal is failing it means—'"..NL..NL.."'—the caretaking stopped,' you finish."..NL..NL.."A silence."..NL..NL.."'Then we are not going there to take power,' the Monk says slowly. 'We are going there to help.'",
	nextStep="throne_road_decision", location="shattered_waystone",
	loops={
		{id="l_good_conv", title="Plan the approach with the three cultivators", desc="A cooperative strategy forms.", reward="+Qi every 5s +Insight", interval=5, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(3,math.floor((qm or 1)*0.18)),qn); G.insight=math.min((G.insight or 1)+2,G.insightMax or 50) end},
	},
	choices={
		{title="'Yes. We are going to help. Whatever that requires.'",
		 desc="The Monk extends his hand. You shake it.",
		 major=true, karma=15, leadsTo="throne_road_alliance", flag="good_declared_help"},
		{title="'I believe that. I'm not sure all four of us do.'",
		 desc="A harder truth. The Sect Heir meets your eyes. 'Fair.'",
		 karma=8, leadsTo="throne_road_neutral", flag="good_noted_difference"},
		{title="'Help it how? We don't know enough yet.'",
		 desc="Caution before commitment. The Hunter approves.",
		 karma=5, leadsTo="throne_road_decision", flag="good_cautious"},
	}
}

-- EVIL karma crossroads meeting — power-focused dynamic
step{id="crossroads_meeting_evil",
	title="The Power Question",
	desc="You follow power. So do they — some of them. The question is whether you trust each other enough to cooperate.",
	logTitle="The evil path convergence",
	logText="'We all followed the same pull,' the Sect Heir says. 'The question is what we do when we get there.'"..NL..NL.."The Hunter is direct: 'If there's a throne in there, someone sits in it. If that someone gains power, everything changes. I want it to be me.'"..NL..NL.."She looks at you without apology."..NL..NL.."The Monk speaks last: 'I am here to prevent it being used as a weapon. Whatever you intend, I am part of this now.'"..NL..NL.."You look at the Sect Heir. She looks back."..NL..NL.."'Four of us,' she says. 'One throne. Interesting odds.'",
	nextStep="throne_road_decision", location="shattered_waystone",
	loops={
		{id="l_evil_plan", title="Study the situation carefully", desc="Information is power — especially here.", reward="+Qi every 5s +Insight", interval=5, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(3,math.floor((qm or 1)*0.20)),qn); G.insight=math.min((G.insight or 1)+2,G.insightMax or 50) end},
	},
	choices={
		{title="'I intend to sit in it myself. I'll deal with the rest of you when the time comes.'",
		 desc="Total honesty. Surprisingly, the Hunter laughs.",
		 major=true, karma=-15, leadsTo="throne_road_solo", flag="evil_declared_self"},
		{title="'A temporary alliance. Until we understand what it is.'",
		 desc="The Sect Heir agrees. You notice she doesn't offer her hand.",
		 karma=-5, leadsTo="throne_road_neutral", flag="evil_temp_alliance"},
		{title="'I want to know what the others are capable of before I decide anything.'",
		 desc="Strategic patience.",
		 karma=-3, leadsTo="throne_road_decision", flag="evil_assessed"},
		{title="Lie. Tell them you're here to help.",
		 desc="They probably don't believe you. But it costs nothing to say.",
		 karma=-8, leadsTo="throne_road_alliance", flag="evil_lied_help"},
	}
}

-- ── Road to Throne variants ──────────────────────────────────────────────────

step{id="throne_road_decision",
	title="The Question of Trust",
	desc="Four cultivators. One destination. No established reason to trust each other. You have to decide before you set out.",
	logTitle="Before the road",
	logText="The waystone hums beneath your hand."..NL..NL.."The others wait. You are the one who hasn't declared."..NL..NL.."The Monk: 'We should set terms before we walk into something none of us understands.'"..NL..NL.."The Hunter: 'Terms? You can't enforce terms.'"..NL..NL.."The Sect Heir: 'You can remember them, though. When they're broken you know what you're dealing with.'"..NL..NL.."They all look at you again. Somehow you have become the deciding voice.",
	nextStep="throne_approach", location="shattered_waystone",
	loops={
		{id="l_dec_med", title="Meditate before deciding", desc="Clear your head before committing.", reward="+Qi every 5s", interval=5, onTick=qiLoop(0.16, 5)},
	},
	choices={
		{title="'No backstabbing until we understand what we're dealing with.'",
		 desc="Minimal terms. Everyone agrees.",
		 karma=5, leadsTo="throne_road_alliance", flag="set_min_terms"},
		{title="'Share everything we find. No secrets in there.'",
		 desc="A higher bar. The Hunter hesitates. The Monk agrees. Sect Heir tilts her head.",
		 karma=10, leadsTo="throne_road_alliance", flag="set_full_terms"},
		{title="'Every person acts for themselves. We just don't kill each other.'",
		 desc="The Hunter relaxes. The Monk sighs.",
		 karma=-2, leadsTo="throne_road_solo", flag="set_survival_terms"},
		{title="Refuse to set terms. You'll figure it out as you go.",
		 desc="'That's how people die,' the Hunter says. You keep walking.",
		 karma=0, leadsTo="throne_road_neutral", flag="refused_terms"},
	}
}

step{id="throne_road_alliance",
	title="The Road as Four",
	desc="You walk together. The trust is fragile. The road is strange. Four days of travel.",
	logTitle="Together toward the Throne",
	logText="Four days."..NL..NL.."Day one: the Monk teaches you a breathing form that quiets the mind. You practise it through the afternoon. The Hunter watches from a distance."..NL..NL.."Day two: the Hunter shows you how to move through terrain without signalling your Qi. 'Useful when you don't want something to know you're coming.' She doesn't specify what."..NL..NL.."Day three: the Sect Heir says almost nothing. But she walks beside you in the evening and asks: 'What did Xian tell you about yourself?' It is a more personal question than you expected."..NL..NL.."Day four: you see the palace. The alliance holds — for now.",
	nextStep="throne_gate", location="sealed_throne_road",
	loops={
		{id="l_alliance_qi", title="Cultivate with the group", desc="Group cultivation amplifies individual Qi gain.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.25, 3)},
		{id="l_alliance_study", title="Study the landscape together", desc="The Monk identifies Qi flow patterns. You add your bloodline sense.", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
	},
	choices={
		{title="Tell the Sect Heir what Xian said about you.", desc="She listens carefully. Tells you almost nothing in return.", karma=5, leadsTo="throne_gate", flag="told_heir"},
		{title="Say nothing personal. Keep the alliance professional.", desc="She nods. Respects it.", karma=0, leadsTo="throne_gate", flag="stayed_professional"},
		{title="Ask what Xian told her.", desc="'Xian told me I have more choices than I think. Whatever that means.'", karma=6, leadsTo="throne_gate", flag="asked_heir_xian"},
		{title="Ask the Hunter why she's really here.", desc="'Same reason as everyone else, and none of your business.'", karma=3, leadsTo="throne_gate", flag="asked_hunter_reason"},
	}
}

step{id="throne_road_solo",
	title="The Road Alone",
	desc="You set out on your own. You arrive first — or close to it. The others will follow their own pace.",
	logTitle="Alone toward the Throne",
	logText="You don't need them."..NL..NL.."The first day alone is peaceful. You cultivate in silence, set your own pace, make your own decisions about where to stop."..NL..NL.."The second day you notice tracks. Someone else is moving parallel — keeping distance. You can't tell who."..NL..NL.."The third day the landscape changes. The Qi grows heavier. You feel it in your core — something ahead, something that knows you're coming."..NL..NL.."The fourth day you see the palace. You are not the first here. The Monk arrived before dawn. He nods at you. Neither of you mention the arrangement.",
	nextStep="throne_gate", location="sealed_throne_road",
	loops={
		{id="l_solo_qi", title="Solo cultivation", desc="No distractions. Clean, focused Qi absorption.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.28, 3)},
		{id="l_solo_observe", title="Study the Throne's Qi signature from a distance", desc="Something massive. Something patient.", reward="+Insight every 6s", interval=6, onTick=insightLoop(2)},
	},
	choices={
		{title="Acknowledge the Monk. You can be civil.", desc="He looks relieved.", karma=5, leadsTo="throne_gate", flag="solo_civil"},
		{title="Ignore him and study the gate.", desc="He watches you work. Says nothing.", karma=0, leadsTo="throne_gate", flag="solo_ignored"},
		{title="'You got here first. How?'", desc="'I did not sleep on day three.'", karma=3, leadsTo="throne_gate", flag="solo_asked"},
	}
}

step{id="throne_road_neutral",
	title="The Road in Parallel",
	desc="No alliance. No open competition. You each move toward the same destination, aware of each other.",
	logTitle="Parallel paths",
	logText="An uneasy arrangement."..NL..NL.."You travel separately but in the same direction. You see each other at rest points. Occasionally someone shares a campfire without it being explicitly offered."..NL..NL.."The Hunter catches a spirit beast on day two and brings enough for four. She does not explain why."..NL..NL.."The Monk recites something on day three that you recognise as a Dao poem — one you have not heard in full before. You listen without asking."..NL..NL.."The Sect Heir reads from a small leather book the whole journey. You catch a glimpse of a diagram — formation work, complex and precise."..NL..NL.."When you arrive at the palace on day four, you are all within minutes of each other.",
	nextStep="throne_gate", location="sealed_throne_road",
	loops={
		{id="l_neutral_qi", title="Cultivate at your own pace", desc="Neither rushed nor idle.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.20, 4)},
		{id="l_neutral_insight", title="Observe the others quietly", desc="Learn more about them than they intend to show.", reward="+Insight every 7s", interval=7, onTick=insightLoop(2)},
	},
	choices={
		{title="Take the Hunter's food when she offers it.", desc="You nod. She nods back. Relationship: established.", karma=3, leadsTo="throne_gate", flag="neutral_took_food"},
		{title="Decline the food. Stay separate.", desc="She shrugs. Eats her share with no apparent feeling.", karma=0, leadsTo="throne_gate", flag="neutral_declined"},
		{title="Ask the Sect Heir about her formation book.", desc="She shows you two pages. The rest she closes.", karma=5, leadsTo="throne_gate", flag="neutral_asked_book"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT IV: THE SEALED THRONE — approach and entry
-- ════════════════════════════════════════════════════════════════════════════

step{id="throne_gate",
	title="The Gate of the Sealed Throne",
	desc="A single slab of white stone, thirty feet tall. No lock. No handle. No seam. The gate has a question.",
	logTitle="The gate",
	logText="The palace gate is a single slab of white stone."..NL..NL.."No hinges. No handle. No seam."..NL..NL.."The Monk presses his palm to it. A gold flash. He pulls back, shaken. 'It showed me something. A version of me that chose differently.'"..NL..NL.."The Hunter: red flash. She says nothing."..NL..NL.."The Sect Heir: black flash. She actually laughs — a short, surprised sound."..NL..NL.."They all look at you."..NL..NL.."You step forward. The stone is warm.",
	nextStep="throne_gate_vision", location="sealed_throne_gate",
	loops={
		{id="l_gate_qi", title="Channel Qi into the gate", desc="The gate responds to Qi pressure. It is listening.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.22, 4)},
		{id="l_gate_study", title="Study the formation sealing it", desc="The formation is more complex than anything in any sect manual.", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
	},
	choices={
		{title="Press your palm to the gate without hesitation.",
		 desc="You touch it without hesitation. The stone flashes — not one colour.",
		 major=true, karma=0, leadsTo="throne_gate_vision", flag="touched_gate"},
		{title="Ask the others what they saw first.",
		 desc="More information before action.",
		 karma=5, leadsTo="throne_gate_vision", flag="asked_visions"},
		{title="Study the gate's Qi signature before touching it.",
		 desc="Careful. The gate seems to note your caution.",
		 karma=3, leadsTo="throne_gate_vision", flag="studied_gate"},
		-- Bloodline gate: rare bloodlines open the gate differently
		{title="Let your bloodline speak to it.",
		 desc="The gate doesn't flash. It opens an inch — quietly — and closes again.",
		 karma=8, leadsTo="throne_gate_vision", flag="bloodline_gate",
		 gate=function(G) return hasRareBloodline(G) end},
	}
}

step{id="throne_gate_vision",
	title="What the Gate Shows You",
	desc="The gate does not judge you. It shows you yourself. That is worse.",
	logTitle="The vision",
	logText="When you touch the stone, the world disappears."..NL..NL.."You see yourself."..NL..NL.."Not who you are — who you could have been. Every major choice you did not make unfolds in front of you at once, like a river of paths branching in every direction, each one ending in a different version of the same face."..NL..NL.."One of them looks back at you. The one who chose everything you refused."..NL..NL.."'This is the test,' that version says. 'Not whether you are strong. Whether you are honest.'"..NL..NL.."'About what?' you ask."..NL..NL.."'About why you are here.'"..NL..NL.."The vision ends. The gate is open. The others are already inside.",
	nextStep="throne_interior", location="sealed_throne_gate",
	loops={},
	choices={
		-- Karma variant answers
		{title="'I am here because I want to understand it. Not claim it.'",
		 desc="Honesty that costs you nothing — yet. The gate opens further.",
		 major=true, karma=15, leadsTo="throne_interior", flag="gate_honest",
		 gate=function(G) return isNeutral(G) or isGood(G) end},
		{title="'I am here because something is broken and I can feel it. It needs fixing.'",
		 desc="The gate opens completely. A warm pulse from the stone.",
		 major=true, karma=20, leadsTo="throne_interior", flag="gate_repair",
		 gate=function(G) return isGood(G) end},
		{title="'I am here because power is power. I won't pretend otherwise.'",
		 desc="Honesty of a different kind. The gate opens — reluctantly.",
		 major=true, karma=-10, leadsTo="throne_interior", flag="gate_ambitious",
		 gate=function(G) return isEvil(G) end},
		{title="'I don't know why I'm here. That's the truth.'",
		 desc="The most honest answer. The stone hums. The gate opens widest.",
		 karma=8, leadsTo="throne_interior", flag="gate_uncertain"},
		-- High bloodline: additional vision layer
		{title="'I am here because my blood has been trying to get here for generations.'",
		 desc="The gate shudders. 'Yes,' it says, without words. 'We know.'",
		 major=true, karma=10, leadsTo="throne_interior_bloodline", flag="gate_bloodline",
		 gate=function(G) return hasHighBloodline(G) end},
	}
}

-- Bloodline-specific interior entry
step{id="throne_interior_bloodline",
	title="The Palace Recognises Your Blood",
	desc="The palace reacts to your bloodline in a way it doesn't react to the others.",
	logTitle="Recognised",
	logText="You step inside."..NL..NL.."The others are already there, looking at the murals. They don't notice what happens when you cross the threshold."..NL..NL.."But you notice."..NL..NL.."The light in the palace shifts slightly when you enter. The Qi pressure adjusts — not to resist you, but to accommodate you."..NL..NL.."The Sect Heir sees your face change. 'What did that?'"..NL..NL.."'The palace,' you say. 'It knows my bloodline.'"..NL..NL.."A silence."..NL..NL.."'How is that possible?' the Monk asks."..NL..NL.."'It means this place is older than the bloodline traditions,' the Sect Heir says slowly. 'Which means it pre-dates everything we think we know about cultivation history.'",
	nextStep="throne_interior", location="sealed_throne_interior",
	loops={
		{id="l_bl_absorb", title="Let the palace Qi attune to you", desc="The palace is learning your Qi signature.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.40, 2)},
	},
	choices={
		{title="Share this with the others.", desc="It changes how they look at you.", karma=10, leadsTo="throne_interior", flag="shared_recognition"},
		{title="Keep it to yourself for now.", desc="More information first.", karma=0, leadsTo="throne_interior", flag="kept_recognition"},
		{title="Ask the palace directly — through the Qi — what it recognises.", desc="It responds. Not in words.", karma=5, leadsTo="throne_interior", flag="asked_palace"},
	}
}

step{id="throne_interior",
	title="Inside the Sealed Throne",
	desc="Larger inside than outside. Lit by something that is not fire. Murals of a civilization no text records.",
	logTitle="Inside the palace",
	logText="The interior is lit by something that is not fire and is not sunlight."..NL..NL.."The walls hold murals — a civilization you have no record of. Their cultivators moved differently. Their Qi flowed in patterns that match no sect tradition."..NL..NL.."At the centre of the main hall: a throne made of compressed starlight."..NL..NL.."Empty."..NL..NL.."At the base of the throne, kneeling: a figure. Ancient. Preserved. Eyes closed. Still breathing."..NL..NL.."Not dead. Not alive. Waiting."..NL..NL.."The Monk: 'We should not be here.' He does not leave."..NL..NL.."The Hunter circles the throne, hand on her weapon."..NL..NL.."The Sect Heir walks directly to the kneeling figure and crouches in front of it. 'It's waiting for someone to wake it.'",
	nextStep="warden_speaks", location="sealed_throne_interior",
	loops={
		{id="l_interior_absorb", title="Absorb the ambient Qi", desc="Ancient Qi, extraordinarily dense. It is aware of you.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.35, 2)},
		{id="l_interior_murals", title="Study the murals", desc="An entire civilization on these walls.", reward="+Insight every 4s", interval=4, onTick=insightLoop(4)},
	},
	choices={
		{title="Examine the kneeling figure carefully.",
		 desc="You approach it.",
		 karma=0, leadsTo="warden_speaks", flag="examined_warden"},
		{title="Study the murals instead.",
		 desc="Context before action.",
		 karma=5, leadsTo="warden_speaks", flag="studied_murals"},
		{title="'Nobody wakes it until we understand what it is.'",
		 desc="You call for pause. The Monk agrees. The Sect Heir stands but waits.",
		 major=true, karma=10, leadsTo="warden_speaks", flag="called_pause"},
		{title="Tell the Sect Heir to step back from it.",
		 desc="She doesn't. But she does slow down.",
		 karma=-3, leadsTo="warden_speaks", flag="warned_heir"},
		-- Realm gate: strong cultivators can read the throne's Qi inscription
		{title="Approach the throne itself and read its Qi inscription.",
		 desc="The throne permits this. It takes everything you have to parse it.",
		 major=true, karma=5, leadsTo="throne_inscription", flag="read_inscription",
		 gate=function(G) return realmAtLeast(G, 5) end},
	}
}

step{id="throne_inscription",
	title="The Throne Speaks",
	desc="You are strong enough to read what the throne has written in Qi. It is a warning — and an invitation.",
	logTitle="The inscription",
	logText="The throne's inscription is not written in any language."..NL..NL.."It is written in pure Qi — compressed intention, centuries of accumulated meaning."..NL..NL.."You are barely strong enough to read it. Your core strains. You read anyway."..NL..NL.."It says:"..NL..NL.."'This seat was built for the one who holds without grasping. It has held three others. The first chose. The second was chosen. The third refused and paid the cost of refusal. Whatever you do — understand that all three outcomes changed the world. The question is not whether you choose correctly. The question is whether you understand what you are choosing.'"..NL..NL.."And beneath that, fainter:"..NL..NL.."'The Warden can tell you what we could not say in ten thousand years. Ask it the right question.'",
	nextStep="warden_speaks", location="sealed_throne_interior",
	loops={
		{id="l_inscription_med", title="Meditate on what you read", desc="Process the throne's message.", reward="+Qi+Insight every 4s", interval=4, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(5,math.floor((qm or 1)*0.25)),qn); G.insight=math.min((G.insight or 1)+3,G.insightMax or 50) end},
	},
	choices={
		{title="Share the inscription with the others.", desc="They need to know. The Monk sits down. The Hunter swears quietly.", karma=10, leadsTo="warden_speaks", flag="shared_inscription"},
		{title="Keep it to yourself.", desc="You need more information before sharing changes the dynamic.", karma=-2, leadsTo="warden_speaks", flag="kept_inscription"},
		{title="Ask the throne what the cost of refusal was.", desc="It cannot answer directly. But the Qi pulses once.", karma=5, leadsTo="warden_speaks", flag="asked_refusal_cost"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT V: THE WARDEN — ten thousand years of waiting
-- ════════════════════════════════════════════════════════════════════════════

step{id="warden_speaks",
	title="The Last Warden of the Sealed Throne",
	desc="The kneeling figure opens its eyes. Ten thousand years of patience. It looks at each of you in turn.",
	logTitle="The Warden wakes",
	logText="It does not gasp or stagger."..NL..NL.."It simply opens its eyes — colourless, like old glass — and looks at each of you in turn. Slowly. The patience of something that has been waiting for ten thousand years is different from ordinary patience."..NL..NL.."When it speaks, the words arrive in your mind without passing through your ears."..NL..NL.."'Four. I expected one.'"..NL..NL.."'The Throne has been sealed since the Collapse. Three civilizations rose and fell in the silence. You are the first cultivators in one hundred and twelve generations to find this place without being guided here.'"..NL..NL.."'That means one of three things: you are extraordinarily lucky. You are being guided without knowing it. Or the Throne has been waiting for exactly this.'"..NL..NL.."It looks at you specifically. Not the others. You."..NL..NL.."'I have been waiting to answer questions. Most of the right ones have not been asked yet.'",
	nextStep="warden_questions", location="sealed_throne_interior",
	loops={
		{id="l_warden_qi", title="Cultivate in the Warden's presence", desc="Its Qi is ancient beyond measure. Being near it accelerates everything.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.40, 2)},
	},
	choices={
		{title="'What is the Throne?'", desc="The Warden inclines its head. 'A beginning.'", karma=3, leadsTo="warden_questions", flag="asked_throne_nature"},
		{title="'Who are you?'", desc="'The last keeper of the last answer. My name does not translate.'", karma=3, leadsTo="warden_questions", flag="asked_warden_name"},
		{title="'What is the right question?'", desc="Something shifts in the Warden's expression — almost approval.", major=true, karma=8, leadsTo="warden_questions", flag="asked_right_question"},
		{title="Say nothing. Let it continue.", desc="The Warden looks at you for a very long moment.", karma=5, leadsTo="warden_questions", flag="listened_warden"},
		-- Good karma path: feel the fracture even here
		{title="'The Qi in this room is fractured along three fault lines. Is that normal?'",
		 desc="The Warden blinks. 'No one has said that in four thousand years.'",
		 major=true, karma=12, leadsTo="warden_questions_good", flag="noticed_fracture",
		 gate=function(G) return isGood(G) and (G.insight or 1) >= 15 end},
		-- Evil path: direct challenge
		{title="'What happens if someone sits in the throne right now?'",
		 desc="'Unwise,' the Warden says. 'Also interesting that you asked first.'",
		 karma=-5, leadsTo="warden_questions_evil", flag="asked_sit_now",
		 gate=function(G) return isEvil(G) end},
	}
}

step{id="warden_questions",
	title="Answers From Ten Thousand Years",
	desc="The Warden answers questions. Every answer opens three more.",
	logTitle="What the Warden knows",
	logText="The Warden speaks for a long time."..NL..NL.."It tells you about the Collapse — a moment ten thousand years ago when three civilizations built something together that none of them fully understood, and the weight of what they made broke before any of them could catch it."..NL..NL.."It tells you the Throne was built as a balance point — not a seat of power, but a fulcrum. The cultivator who sat in it didn't rule anything. They held the three forces — Heaven, the Mortal Realm, and the Abyss — in equilibrium. Like a breath held in the body's centre."..NL..NL.."'The last holder,' the Warden says, 'held for nine thousand eight hundred years. The final two hundred cost everything. What remains is the seal — the last breath of that effort.'"..NL..NL.."'The seal has been failing for three years. In six months it will fail completely.'"..NL..NL.."'When that happens, nothing holds the three forces in balance. What follows is not destruction — it is unravelling. A process with no predictable end.'",
	nextStep="throne_revelation", location="sealed_throne_interior",
	loops={
		{id="l_warden_absorb2", title="Absorb the ancient Qi", desc="The Warden permits this. It says nothing.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.38, 2)},
		{id="l_warden_insight", title="Process what you're learning", desc="This is more information than most cultivators receive in a lifetime.", reward="+Insight every 4s", interval=4, onTick=insightLoop(4)},
	},
	choices={
		{title="'Why is the seal failing now, specifically?'",
		 desc="'Because the Collapse left a wound. Wounds do not stay sealed forever.'",
		 karma=5, leadsTo="throne_revelation", flag="asked_why_failing"},
		{title="'What happened to the last holder?'",
		 desc="The Warden is quiet for a moment. 'They chose to stop. That was their right.'",
		 karma=3, leadsTo="throne_revelation", flag="asked_last_holder"},
		{title="'Is there any option that doesn't require someone to sit in it?'",
		 desc="'There was. Once. It required a council of seven. The Collapse destroyed them.'",
		 karma=8, leadsTo="throne_revelation", flag="asked_alternative"},
		{title="'What does the Throne want?'",
		 desc="'It is not alive. But if it were — equilibrium. Balance. The space between extremes.'",
		 major=true, karma=5, leadsTo="throne_revelation", flag="asked_throne_want"},
		{title="'What does it want from me specifically?'",
		 desc="The Warden looks at you very directly. 'That depends on what you are willing to give.'",
		 major=true, karma=0, leadsTo="throne_revelation", flag="asked_throne_want_self"},
	}
}

step{id="warden_questions_good",
	title="The Fracture Lines",
	desc="You saw the Qi fractures. The Warden wants to know how.",
	logTitle="The good path questions",
	logText="'How did you see the fractures?' the Warden asks."..NL..NL.."You explain — the feeling of wrongness in the Qi, the places where it pressed against itself rather than flowing."..NL..NL.."The Warden listens with the kind of attention that suggests this information matters."..NL..NL.."'The fractures follow the original fault lines from the Collapse,' it says. 'No one has been able to identify them from the outside since the second generation after the founding.'"..NL..NL.."'Your bloodline?' it asks."..NL..NL.."'And something else,' you say. You are not sure what the something else is."..NL..NL.."'Something else,' the Warden agrees. 'Yes. The Throne has been sending signals. Most people cannot receive them. You are not most people.'"..NL..NL.."It pauses."..NL..NL.."'The fractures can be repaired. Not by one person — by understanding the structure first. You may be positioned to lead that effort.'",
	nextStep="throne_revelation", location="sealed_throne_interior",
	loops={
		{id="l_good_q", title="Study the fracture patterns", desc="The Warden guides you through identifying each one.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(5,math.floor((qm or 1)*0.25)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'I want to understand the repair process fully before committing.'",
		 desc="'Good,' the Warden says. 'It is not a small task.'",
		 karma=10, leadsTo="throne_revelation", flag="good_wants_full_understanding"},
		{title="'Tell me what I need to do. I'm ready.'",
		 desc="'You are not ready. But you are closer than anyone who has been here before.'",
		 karma=15, leadsTo="throne_revelation", flag="good_ready_declared"},
		{title="'Am I the only one who can do this?'",
		 desc="'No. But you are the one here now. That counts for something.'",
		 karma=5, leadsTo="throne_revelation", flag="good_asked_uniqueness"},
	}
}

step{id="warden_questions_evil",
	title="The Cost of Sitting",
	desc="The Warden answers your direct question. The answer is not what you expected.",
	logTitle="The evil path questions",
	logText="'What happens if someone sits in it right now?'"..NL..NL.."The Warden looks at you steadily."..NL..NL.."'They would take on the full weight of the failing seal immediately. Without preparation. Without understanding the structure they are holding.'"..NL..NL.."'And?'"..NL..NL.."'And they would either hold it — or break under it within minutes. The seal's remaining integrity is low. Sitting in it without preparation is not power. It is a controlled fall.'"..NL..NL.."'But someone does have to sit in it eventually,' you say."..NL..NL.."'Yes. Preparation matters. Intention matters. The Throne is not neutral about what it amplifies. It has held saints and pragmatists. It has never held someone who approached it as a conquest. The consequences of that are in the historical record.'"..NL..NL.."'What record?'"..NL..NL.."The Warden gestures at the murals on the walls. 'This one.'",
	nextStep="throne_revelation", location="sealed_throne_interior",
	loops={
		{id="l_evil_q", title="Study the murals with new context", desc="The histories on the walls read differently now.", reward="+Qi+Insight every 4s", interval=4, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.22)),qn); G.insight=math.min((G.insight or 1)+3,G.insightMax or 50) end},
	},
	choices={
		{title="'How did the ones who tried to conquer it fail?'",
		 desc="'They did not fail slowly. That is the important detail.'",
		 karma=-5, leadsTo="throne_revelation", flag="evil_asked_failure"},
		{title="'What would preparation actually look like?'",
		 desc="You ask the practical question. The Warden seems surprised.",
		 karma=5, leadsTo="throne_revelation", flag="evil_asked_prep"},
		{title="Reconsider your approach. The Warden's answer changed something.",
		 desc="It watches you think. 'Good.'",
		 major=true, karma=15, leadsTo="throne_revelation", flag="evil_reconsidered"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT VI: THE REVELATION — what the Throne truly is
-- (Three karma variants diverge significantly here)
-- ════════════════════════════════════════════════════════════════════════════

step{id="throne_revelation",
	title="What the Throne Truly Is",
	desc="The Warden finishes its explanation. The Throne is not a seat of power. It is something far larger.",
	logTitle="The full truth",
	logText="'The Throne was not built by cultivators,' the Warden says."..NL..NL.."'It was built by the three forces themselves — through cultivators who served as conduits. Heaven contributed structure. The Abyss contributed depth. The Mortal Realm contributed will. The result was a point of equilibrium that could hold all three in balance simultaneously.'"..NL..NL.."'When the holder sits in it, they do not gain power over the three forces. They gain responsibility for the balance between them. They feel when one presses too hard against another. They make small adjustments — cultivation-scale work, infinitely repeated.'"..NL..NL.."'It is the largest and most important thing a cultivator has ever done. It is also, most days, invisible to everyone but the holder.'"..NL..NL.."The Monk has not moved. The Hunter is staring at the throne. The Sect Heir is looking at her formation book with new eyes."..NL..NL.."You look at the Warden."..NL..NL.."'Someone must sit in it,' you say."..NL..NL.."'Yes,' it says. 'The question is not whether. The question is who, and why, and when.'",
	nextStep="throne_deliberation", location="sealed_throne_interior",
	loops={
		{id="l_revelation_absorb", title="Absorb while you think", desc="The palace Qi is the richest you have encountered.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.45, 2)},
		{id="l_revelation_murals", title="Study the civilization murals", desc="They built this. Understanding them helps understand the Throne.", reward="+Insight every 3s", interval=3, onTick=insightLoop(5)},
	},
	choices={
		-- Karma-variant reactions to the revelation
		-- Neutral
		{title="'What preparation does the next holder need?'",
		 desc="The Warden nods. 'Good question. The right question.'",
		 karma=5, leadsTo="throne_deliberation", flag="rev_asked_prep",
		 gate=function(G) return isNeutral(G) end},
		-- Good
		{title="'I want to help repair the fractures before anyone sits in it.'",
		 desc="'That is possible. It would reduce the burden on the next holder significantly.'",
		 major=true, karma=15, leadsTo="throne_repair_path", flag="rev_wants_repair",
		 gate=function(G) return isGood(G) end},
		{title="'Tell me what the last holder was like.'",
		 desc="The Warden is quiet for a moment. 'Patient. Tired. Chose this willingly. Left it when they could not continue.'",
		 karma=8, leadsTo="throne_deliberation", flag="rev_asked_last",
		 gate=function(G) return isGood(G) end},
		-- Evil
		{title="'If the holder gains the responsibility, what does the holder gain in return?'",
		 desc="'The three forces are grateful. Whether that is useful depends on what you want.'",
		 karma=-5, leadsTo="throne_deliberation", flag="rev_asked_gain",
		 gate=function(G) return isEvil(G) end},
		{title="'Can the Throne be held by someone who doesn't intend to hold it for long?'",
		 desc="'Every holder has said that. Make of that what you will.'",
		 karma=-3, leadsTo="throne_deliberation", flag="rev_asked_temporary",
		 gate=function(G) return isEvil(G) end},
		-- Universal
		{title="'Is there a way to share the responsibility among several people?'",
		 desc="'There was. The council structure. It was destroyed in the Collapse. It could, theoretically, be rebuilt.'",
		 major=true, karma=8, leadsTo="throne_council_path", flag="rev_asked_council"},
		{title="'What does the Warden want?'",
		 desc="'For this to continue. For the next holder to be prepared. I have no preference beyond that.'",
		 karma=3, leadsTo="throne_deliberation", flag="rev_asked_warden_want"},
	}
}

-- GOOD PATH: attempt to repair the Qi fractures first
step{id="throne_repair_path",
	title="The Repair",
	desc="The Warden guides you through what the Qi fractures are and how they might be addressed.",
	logTitle="Repairing the fractures",
	logText="The Warden walks you through the fault lines one by one."..NL..NL.."Three major fractures. Each is a place where the original Collapse left the Qi structure slightly misaligned — like a bone healed crooked. The palace has been working around them for ten thousand years."..NL..NL.."'The repair does not require sitting in the Throne,' the Warden says. 'It requires understanding the original design and applying Qi in the precise configuration needed to restore alignment.'"..NL..NL.."'Can I do that?'"..NL..NL.."'You have the bloodline. You have the insight. You may not have enough Qi yet.'"..NL..NL.."You look at the first fracture line. It shimmers faintly."..NL..NL.."'I will start with what I can reach.'"..NL..NL.."The Monk stands up. 'I will help.' The Hunter says nothing — but doesn't leave.",
	nextStep="throne_deliberation", location="sealed_throne_interior",
	loops={
		{id="l_repair_qi", title="Work on the first fracture", desc="Careful, precise Qi application to the fault line.", reward="+Qi every 2s (heavy drain)", interval=2, onTick=qiLoop(0.50, 2)},
		{id="l_repair_study", title="Study the fracture structure", desc="Understand before acting.", reward="+Insight every 3s", interval=3, onTick=insightLoop(5)},
	},
	choices={
		{title="Work on it alone — you don't want others' Qi interfering.",
		 desc="Slower. Cleaner.",
		 karma=5, leadsTo="throne_deliberation", flag="repair_solo"},
		{title="Let the Monk help.",
		 desc="Faster. He is better at this than he looks.",
		 karma=10, leadsTo="throne_deliberation", flag="repair_with_monk"},
		{title="Ask the Sect Heir to apply her formation knowledge.",
		 desc="She studies the problem for thirty seconds, then nods.",
		 karma=8, leadsTo="throne_deliberation", flag="repair_with_heir"},
		-- Realm gate: if powerful enough, attempt all three at once
		{title="Attempt all three fractures simultaneously.",
		 desc="You do not know if you have enough Qi for this. You try anyway.",
		 major=true, karma=15, leadsTo="throne_deliberation", flag="repair_all_at_once",
		 gate=function(G) return realmAtLeast(G, 7) end},
	}
}

-- UNIVERSAL PATH: The council option
step{id="throne_council_path",
	title="The Council Question",
	desc="A council of cultivators sharing the Throne's burden — it was possible once. Could it be again?",
	logTitle="The council option",
	logText="'A council,' the Warden says. 'In the original design, seven cultivators each held one thread of the weave. No single person bore the whole weight. The system was more resilient — and more vulnerable to fracture if one member failed.'"..NL..NL.."'How many would it take now?'"..NL..NL.."'In the current state of the seal — minimally three. Optimally seven. Each would need to understand one of the three force-lines deeply enough to hold it without the Throne's full amplification.'"..NL..NL.."The Sect Heir looks up from her book. 'Formation work,' she says quietly. 'That's what my sect has been building toward for four generations. We thought it was for something else.'"..NL..NL.."The Hunter: 'I'm not making a multi-generational commitment based on one conversation in a sealed palace.'"..NL..NL.."'Fair,' you say.",
	nextStep="throne_deliberation", location="sealed_throne_interior",
	loops={
		{id="l_council_plan", title="Map what a council would require", desc="The Warden helps identify the minimum viable structure.", reward="+Qi+Insight every 4s", interval=4, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.22)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'I will lead the effort to rebuild the council.'",
		 desc="The Warden: 'You would need to find the right people and convince them.'",
		 major=true, karma=15, leadsTo="throne_deliberation", flag="council_lead"},
		{title="'Is there someone already positioned who could help build this?'",
		 desc="'Possibly. There are cultivators in this world who have been approaching the necessary understanding without knowing why.'",
		 karma=8, leadsTo="throne_deliberation", flag="council_asked_candidates"},
		{title="'This would take years. The seal has six months.'",
		 desc="'Yes. The immediate crisis and the long-term solution may need different answers.'",
		 karma=5, leadsTo="throne_deliberation", flag="council_noted_time"},
		{title="Pause. Ask the others what they think.",
		 desc="You bring everyone into the conversation.",
		 karma=10, leadsTo="throne_deliberation", flag="council_asked_group"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT VII: DELIBERATION — the moment before the choice
-- (Three karma variants with distinct dynamics)
-- ════════════════════════════════════════════════════════════════════════════

step{id="throne_deliberation",
	title="The Deliberation",
	desc="The four of you, the Warden, and the Throne. Everyone has heard the same information. Now comes the question of what to do with it.",
	logTitle="Before the decision",
	logText="The Warden waits."..NL..NL.."The Monk has been sitting cross-legged in front of the murals for the last hour. He stands now and speaks."..NL..NL.."'Three options as I see them. One of us sits now and holds the seal while the others seek a longer-term solution. Someone sits permanently and takes on the full burden. Or we leave and pursue the council option before the six months are up.'"..NL..NL.."The Hunter: 'Leaving assumes we don't need to hold the seal while we're gone. Warden — does the seal hold on its own for six months?'"..NL..NL.."'Marginally,' the Warden says. 'It may hold. It may not.'"..NL..NL.."The Sect Heir closes her book. She looks at you."..NL..NL.."'You're the one the Throne has been responding to most strongly,' she says. 'Whatever decision is made, I think you should be the one to make it.'",
	nextStep="throne_paths_open", location="sealed_throne_interior",
	loops={
		{id="l_delib_absorb", title="Continue absorbing palace Qi", desc="Whatever happens, you need to be at full strength.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.45, 2)},
	},
	choices={
		-- The three paths fan out here
		-- NEUTRAL/PRAGMATIC path
		{title="'A temporary holder while we build something better.'",
		 desc="The Warden: 'This has precedent. It requires someone willing to hold without knowing when release comes.'",
		 major=true, karma=5, leadsTo="path_temp_holder", flag="delib_temp_holder",
		 gate=function(G) return isNeutral(G) end},
		-- GOOD path
		{title="'We repair the fractures first, then make the rest of the decisions from a more stable foundation.'",
		 desc="The Monk stands up. 'That is the right order of operations.'",
		 major=true, karma=15, leadsTo="path_repair_first", flag="delib_repair_first",
		 gate=function(G) return isGood(G) end},
		{title="'We go and build the council. I will hold the seal temporarily while the others find the right people.'",
		 desc="The Monk: 'You would sacrifice the most and ask the least.'",
		 major=true, karma=20, leadsTo="path_temp_holder", flag="delib_sacrifice",
		 gate=function(G) return isGood(G) end},
		-- EVIL path
		{title="'I sit in it. Whatever it costs. I'll deal with the consequences later.'",
		 desc="The Hunter: 'Finally someone says it.' The Monk closes his eyes.",
		 major=true, karma=-15, leadsTo="path_claim", flag="delib_claim",
		 gate=function(G) return isEvil(G) end},
		{title="'Someone should sit in it temporarily while I build something better. I volunteer.'",
		 desc="The Warden looks at you for a long time. 'Your reasons are not what the Throne prefers. But the act is valid.'",
		 major=true, karma=-5, leadsTo="path_temp_holder", flag="delib_strategic_hold",
		 gate=function(G) return isEvil(G) end},
		-- Universal
		{title="Ask the Warden what it would recommend.",
		 desc="'I do not recommend. I inform. The choice must be yours.'",
		 karma=5, leadsTo="throne_paths_open", flag="delib_asked_warden"},
		{title="Ask what the Throne itself prefers.",
		 desc="The Warden: 'Balance. Willingness. Understanding. It has never had all three at once.'",
		 karma=8, leadsTo="throne_paths_open", flag="delib_asked_throne_pref"},
	}
}

step{id="throne_paths_open",
	title="The Decision Approaches",
	desc="Everyone has spoken. The Throne waits. The decision is yours.",
	logTitle="The moment before",
	logText="The palace Qi has been building since you entered."..NL..NL.."You can feel it now — the three forces the Warden described. Not as abstractions. As actual pressures. Heaven presses downward — a weight that wants order. The Abyss pulls upward — a depth that wants release. The Mortal Realm holds steady in the middle — a will that wants to continue."..NL..NL.."The Throne is not empty. It is full of everything that has been held in it for ten thousand years."..NL..NL.."The Warden kneels again."..NL..NL.."'I have done what I was made to do,' it says. 'What happens next is yours.'"..NL..NL.."The Monk, the Hunter, and the Sect Heir stand back."..NL..NL.."The decision belongs to whoever makes it.",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_paths_final_qi", title="Cultivate — this may be the last moment of ordinary cultivation", desc="Whatever comes next, you will be different after it.", reward="+Qi every 2s (maximum)", interval=2, onTick=qiLoop(0.55, 2)},
	},
	choices={
		{title="Step toward the Throne.",
		 desc="You have heard everything. Now you act.",
		 major=true, karma=0, leadsTo="path_temp_holder", flag="stepped_forward"},
		{title="Step back.",
		 desc="You are not ready. Or you are choosing not to be the one.",
		 major=true, karma=5, leadsTo="path_temp_holder", flag="stepped_back"},
		{title="Ask the Monk to sit in it.",
		 desc="He looks at you. Then at the Throne. Then at you again.",
		 major=true, karma=8, leadsTo="path_delegation_monk", flag="chose_monk"},
		{title="Ask if the Warden can hold the seal a little longer.",
		 desc="'I am not capable of holding it. I am only capable of informing.'",
		 karma=3, leadsTo="throne_paths_open", flag="asked_warden_hold"},
		{title="Declare that the decision needs more time and more people.",
		 desc="'We leave. We bring back the right minds. We do this correctly.'",
		 major=true, karma=10, leadsTo="path_council_option", flag="chose_leave"},
		-- Realm gate: strong enough to attempt something unprecedented
		{title="Try to hold all three force-lines yourself without sitting in the Throne.",
		 desc="The Warden opens its eyes fully for the first time. 'That has never been attempted.'",
		 major=true, karma=5, leadsTo="path_outside_attempt", flag="attempt_outside",
		 gate=function(G) return realmAtLeast(G, 8) end},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- OPEN PATH BRANCHES — No endings, only deepening
-- ════════════════════════════════════════════════════════════════════════════

step{id="path_temp_holder",
	title="The Temporary Seat",
	desc="Someone will hold the Throne while the real solution is built. The weight begins the moment they sit.",
	logTitle="The temporary holder",
	logText="The seat is not comfortable in any ordinary sense."..NL..NL.."The moment contact is made, the three forces become perceptible — not abstract, not described. Present. Real. Like three enormous pressures finally finding a point of resistance."..NL..NL.."The seal stabilises."..NL..NL.."'How long?' the Monk asks."..NL..NL.."'As long as it holds,' the Warden says."..NL..NL.."The Hunter: 'What do we do?'"..NL..NL.."'Go,' you say. If it is you sitting. Or you look at whoever is sitting. 'Find the people who can build something that lasts. I'll be here when you come back.'"..NL..NL.."'What if we can't build it in time?'"..NL..NL.."'Then come back and we'll figure out the next step together.'"..NL..NL.."The three of them leave."..NL..NL.."The palace settles around you."..NL..NL.."The work begins.",
	nextStep="path_world_outside", location="sealed_throne_interior",
	loops={
		{id="l_temp_hold_balance", title="Hold the balance", desc="The three forces press. You resist. This is the work.", reward="+Massive Qi every 2s (holding cost)", interval=2, onTick=qiLoop(0.60, 2)},
		{id="l_temp_study_throne", title="Learn the Throne from inside", desc="You understand it better from here than any description could give.", reward="+Insight every 3s", interval=3, onTick=insightLoop(6)},
	},
	choices={
		{title="Focus entirely on holding. Let the others handle the outside.",
		 desc="Trust. The hardest thing.",
		 karma=10, leadsTo="path_world_outside", flag="temp_focused"},
		{title="Try to reach out through the Throne's Qi to sense the outside world.",
		 desc="You can feel the Qi of the world like a second skin. It is vast.",
		 karma=5, leadsTo="path_world_outside", flag="temp_reached_out"},
		{title="Examine the Throne's structure from inside it.",
		 desc="The design is more beautiful than you expected. And more complicated.",
		 karma=3, leadsTo="path_world_outside", flag="temp_studied_inside"},
		-- Bloodline gate: your blood interacts with the Throne differently
		{title="Let your bloodline interface with the Throne directly.",
		 desc="Something clicks. The hold becomes easier — and you understand why.",
		 major=true, karma=8, leadsTo="path_world_outside", flag="temp_bloodline_interface",
		 gate=function(G) return hasRareBloodline(G) end},
	}
}

step{id="path_claim",
	title="The Claim",
	desc="You sit in it fully. The weight arrives. It is not what you expected.",
	logTitle="The claim",
	logText="You sit."..NL..NL.."The power you expected arrives — and then immediately does something you did not expect."..NL..NL.."It does not amplify what you want."..NL..NL.."It amplifies what you are."..NL..NL.."Every ambition, every calculation, every thing you decided and undecided — the Throne brings it into focus. Not as judgement. As information. A perfect mirror held at a distance where you have no choice but to see clearly."..NL..NL.."The three forces are also there. They are not afraid of you. They have no opinion about you. They simply press — Heaven downward, Abyss upward, the Mortal Realm sideways in all directions."..NL..NL.."And you are the point where they meet."..NL..NL.."The Warden says: 'How is it?'"..NL..NL.."You pause before answering."..NL..NL.."'Not what I expected,' you say.",
	nextStep="path_claim_continues", location="sealed_throne_interior",
	loops={
		{id="l_claim_hold", title="Hold the three forces", desc="You claimed the Throne. Now you hold what you claimed.", reward="+Massive Qi every 2s", interval=2, onTick=qiLoop(0.60, 2)},
		{id="l_claim_adjust", title="Adjust to the weight", desc="It is not getting lighter. You are getting stronger.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(8,math.floor((qm or 1)*0.40)),qn); G.insight=math.min((G.insight or 1)+3,G.insightMax or 50) end},
	},
	choices={
		{title="'It is manageable. For now. What comes next?'",
		 desc="The Warden: 'For now is the right timescale.'",
		 karma=0, leadsTo="path_claim_continues", flag="claim_managing"},
		{title="'It is harder than I thought. But I'm not letting go.'",
		 desc="The Warden nods once. 'Good.'",
		 karma=5, leadsTo="path_claim_continues", flag="claim_holding"},
		{title="'I was wrong about why I wanted this. I need to think.'",
		 desc="A rare thing: honesty from inside the Throne. It responds.",
		 major=true, karma=15, leadsTo="path_claim_continues", flag="claim_recalibrated"},
		{title="'Get the others. I need them closer than I thought.'",
		 desc="The Hunter reappears in the doorway. 'I hadn't left.'",
		 karma=8, leadsTo="path_claim_continues", flag="claim_asked_others"},
	}
}

step{id="path_claim_continues",
	title="What the Throne Reveals",
	desc="You have been holding for hours now. The Throne is showing you things.",
	logTitle="Hours in the Throne",
	logText="The hours pass differently from inside the Throne."..NL..NL.."You begin to understand what the last holder did for nine thousand eight hundred years — the endless small adjustments, the Qi pressure applied precisely where the three forces press too hard against each other."..NL..NL.."You also begin to understand why they stopped."..NL..NL.."Not because they gave up. Because the weight is cumulative. It does not get lighter. It gets more familiar — and more present. There is never a moment when the Throne lets you forget what you are holding."..NL..NL.."The Hunter has been sitting in the corner for the last two hours. She has not spoken."..NL..NL.."'You're thinking about them,' she says. She doesn't specify who."..NL..NL.."'I'm thinking about what the next ten years look like from here,' you say."..NL..NL.."'What do they look like?'"..NL..NL.."'Different than I planned.'",
	nextStep="path_world_outside", location="sealed_throne_interior",
	loops={
		{id="l_claim_cont_hold", title="Continue holding", desc="The work is endless. So is the purpose.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.58, 2)},
	},
	choices={
		{title="'I need a plan for what happens when I am not enough.'",
		 desc="The Hunter: 'That's either pragmatism or wisdom. Not sure which.'",
		 karma=10, leadsTo="path_world_outside", flag="claim_planned_succession"},
		{title="'I intend to find a way to make this sustainable.'",
		 desc="'The ones before you intended that too,' the Hunter says. Not cruelly.",
		 karma=5, leadsTo="path_world_outside", flag="claim_sustainability"},
		{title="'Tell me about the world outside. What am I holding it for?'",
		 desc="The Hunter tells you what she knows. The Monk contributes. It is more than you expected.",
		 karma=8, leadsTo="path_world_outside", flag="claim_asked_world"},
	}
}

step{id="path_delegation_monk",
	title="The Monk's Answer",
	desc="You asked the Monk to sit in the Throne. He considers it longer than you expected.",
	logTitle="The monk's choice",
	logText="The Monk looks at the Throne for a long time."..NL..NL.."Then he looks at you."..NL..NL.."'Why me?'"..NL..NL.."You tell him what you observed — his temperament, his discipline, his understanding of service without ego. The way he came here not for power but because something was wrong."..NL..NL.."He is quiet for a long time."..NL..NL.."'You know what you are asking,' he says."..NL..NL.."'Yes.'"..NL..NL.."He stands. He straightens his robes. He walks to the Throne with the expression of someone recognising something they have always known was coming."..NL..NL.."He sits."..NL..NL.."The change is quiet. His eyes close. When they open, something is different behind them."..NL..NL.."'It is done,' the Warden says."..NL..NL.."You feel the weight of what you asked someone else to carry. You will feel it for a long time.",
	nextStep="path_world_outside", location="sealed_throne_interior",
	loops={
		{id="l_deleg_stay", title="Stay and ensure stability", desc="You do not leave immediately.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.20, 3)},
	},
	choices={
		{title="Stay until he confirms he is stable.",
		 desc="He opens his eyes after an hour. 'I am stable. Go do what needs doing.'",
		 karma=15, leadsTo="path_world_outside", flag="deleg_stayed"},
		{title="Leave. He didn't ask for your presence.",
		 desc="You give him privacy. The Hunter and Sect Heir follow you out.",
		 karma=8, leadsTo="path_world_outside", flag="deleg_left"},
		{title="Ask if there's anything he needs from you before you go.",
		 desc="'Come back when you have something worth reporting.'",
		 karma=10, leadsTo="path_world_outside", flag="deleg_offered"},
		{title="Promise to build the council so he doesn't have to hold forever.",
		 desc="He nods. 'I know you will. That is why I agreed.'",
		 major=true, karma=20, leadsTo="path_council_option", flag="deleg_promised_council"},
	}
}

step{id="path_council_option",
	title="The Council Begins",
	desc="You have chosen the longer path. Six months to find the right people and build something that lasts ten thousand years.",
	logTitle="The council mission",
	logText="You leave the palace."..NL..NL.."The Warden remains. The seal holds — marginally. Six months of margin that may be less."..NL..NL.."Outside, the world continues without knowing what happened here."..NL..NL.."The Hunter: 'Where do we start?'"..NL..NL.."The Sect Heir: 'My sect has been building toward this for four generations without knowing it. That is where we start.'"..NL..NL.."The Monk, if he came with you: 'There is a cultivator who refused to join any sect because she said all of them were pursuing the wrong things. I know where she is.'"..NL..NL.."You look at the three roads that brought you here."..NL..NL.."Three threads. Three directions. Seven people needed. The arithmetic is simple."..NL..NL.."The work is not.",
	nextStep="path_world_outside", location="mortal_world",
	loops={
		{id="l_council_plan2", title="Plan the outreach", desc="Which cultivators? Which sects? Which order?", reward="+Qi every 5s +Insight", interval=5, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.20)),qn); G.insight=math.min((G.insight or 1)+3,G.insightMax or 50) end},
	},
	choices={
		{title="Follow the Sect Heir to her sect first.",
		 desc="The resource closest to hand.",
		 karma=5, leadsTo="path_world_outside", flag="council_sect_first"},
		{title="Find the independent cultivator the Monk mentioned.",
		 desc="The most unusual first. She may know others.",
		 karma=8, leadsTo="path_world_outside", flag="council_indie_first"},
		{title="Go alone and assess before bringing anyone else in.",
		 desc="You need to understand the full scope before explaining it to others.",
		 karma=3, leadsTo="path_world_outside", flag="council_solo_first"},
		-- Bloodline gate: your bloodline may connect to specific cultivators
		{title="Let your bloodline guide you to whoever resonates.",
		 desc="The same instinct that led you to the ancient node. Let it work.",
		 karma=5, leadsTo="path_world_outside", flag="council_bloodline_guide",
		 gate=function(G) return hasRareBloodline(G) end},
	}
}

step{id="path_repair_first",
	title="The Repair Work",
	desc="The Monk helps. The Sect Heir contributes her formation knowledge. The three fractures are more complex than expected.",
	logTitle="Repairing the Collapse",
	logText="The three fractures."..NL..NL.."The first is the smallest. You and the Monk work on it for three hours. When it closes, the palace Qi shifts — a barely perceptible lightening."..NL..NL.."The Warden: 'That is the first fracture to close since the original Collapse.'"..NL..NL.."A silence."..NL..NL.."'The others?' you ask."..NL..NL.."'The second requires different Qi signature — Abyss-aligned, specifically. None of you hold that.'"..NL..NL.."'The shadow in the ravine,' the Hunter says. You look at her. She shrugs. 'I'm not an idiot. I was paying attention.'"..NL..NL.."The third fracture — the Warden does not describe it. It looks at you instead."..NL..NL.."'What?' you ask."..NL..NL.."'The third requires someone who has held the Throne, even briefly. The fracture formed from the inside.'",
	nextStep="path_world_outside", location="sealed_throne_interior",
	loops={
		{id="l_repair2_work", title="Continue repair work", desc="The second fracture needs different Qi. Research how.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(5,math.floor((qm or 1)*0.25)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="Go to the ravine and ask the shadow entity for its Qi.",
		 desc="The Hunter: 'I was right about that?' She seems genuinely surprised.",
		 major=true, karma=-5, leadsTo="path_world_outside", flag="repair_went_ravine"},
		{title="Sit briefly in the Throne to address the third fracture from inside.",
		 desc="The Warden: 'Brief is relative. Be careful what you call brief.'",
		 major=true, karma=8, leadsTo="path_temp_holder", flag="repair_sat_briefly"},
		{title="Pause. This is more complex than expected. You need more information first.",
		 desc="Patience. The fractures have waited ten thousand years.",
		 karma=10, leadsTo="path_world_outside", flag="repair_paused"},
		{title="Ask the Warden what it would take to close all three without additional outside help.",
		 desc="It thinks for a long time. 'More than you currently have. Possibly possible in the future.'",
		 karma=5, leadsTo="path_world_outside", flag="repair_asked_alternative"},
	}
}

step{id="path_outside_attempt",
	title="Holding Without the Throne",
	desc="You attempt something unprecedented — maintaining balance from outside the Throne's amplification.",
	logTitle="The outside attempt",
	logText="The Warden stands."..NL..NL.."'This has not been attempted before,' it says. 'Not because it was forbidden. Because no one was strong enough to perceive the three forces clearly enough to hold them without the Throne's structure.'"..NL..NL.."'Can it work?'"..NL..NL.."'I do not know. That is a genuine answer.'"..NL..NL.."You stand between the Throne and the gate. You feel the three forces."..NL..NL.."Heaven's downward weight. The Abyss's upward pull. The Mortal Realm's outward pressure in every direction."..NL..NL.."You extend your Qi to meet all three simultaneously."..NL..NL.."It is the hardest thing you have ever done."..NL..NL.."It is also working."..NL..NL.."'Remarkable,' the Warden says. It sounds like it means it.",
	nextStep="path_world_outside", location="sealed_throne_interior",
	loops={
		{id="l_outside_hold", title="Hold the three forces", desc="This is unprecedented. Your body is adapting.", reward="+Qi every 2s (maximum cost)", interval=2, onTick=qiLoop(0.65, 2)},
	},
	choices={
		{title="Hold as long as possible and learn everything you can.",
		 desc="You will not be able to hold indefinitely. Learn while you can.",
		 karma=5, leadsTo="path_world_outside", flag="outside_hold_max"},
		{title="Signal the Monk to document what you're doing.",
		 desc="If this can be taught, it should be.",
		 karma=10, leadsTo="path_world_outside", flag="outside_documented"},
		{title="Try to extend the range — feel further than the palace.",
		 desc="You can feel the edge of Ironveil. Faint. Real.",
		 major=true, karma=3, leadsTo="path_world_outside", flag="outside_extended"},
		{title="While holding, examine the third fracture from outside.",
		 desc="A new angle on an old problem.",
		 karma=8, leadsTo="path_world_outside", flag="outside_examined_fracture"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- RETURN TO THE WORLD — the story continues outward
-- ════════════════════════════════════════════════════════════════════════════

step{id="path_world_outside",
	title="The World Has Not Stopped",
	desc="Whatever happened in the palace — or is still happening — the world outside has continued. It does not know what you know.",
	logTitle="The world beyond the palace",
	logText="Outside the palace, the mountain air is cold and clear."..NL..NL.."Birds. Wind. The distant sound of a river."..NL..NL.."You stand on the same road you came in on and look back at the palace. It does not look different from outside. It never did."..NL..NL.."The Hunter stands beside you."..NL..NL.."'What now?' she asks."..NL..NL.."The Sect Heir is already writing in her formation book — notes, diagrams, implications spreading outward from what she learned inside."..NL..NL.."The world does not know what the Sealed Throne is. It does not know what is happening to the balance. It does not know that four cultivators found the thing that has been holding everything together and are now the only people who understand what needs to happen next."..NL..NL.."'Now we figure out what to do with that,' you say.",
	nextStep="world_aftermath_1", location="mortal_world",
	loops={
		{id="l_world_qi", title="Cultivate in the open air", desc="After the palace, normal cultivation feels different.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.20, 4)},
		{id="l_world_plan", title="Plan next steps", desc="There is a lot to do and limited time.", reward="+Insight every 6s", interval=6, onTick=insightLoop(2)},
	},
	choices={
		{title="'We start with the sects. They have the resources and the people.'",
		 desc="The Sect Heir nods. 'I can open those doors.'",
		 karma=3, leadsTo="world_aftermath_1", flag="world_chose_sects"},
		{title="'We tell no one until we have a concrete plan.'",
		 desc="Information management first.",
		 karma=-2, leadsTo="world_aftermath_1", flag="world_kept_secret"},
		{title="'We need to go back and understand the palace better before we do anything else.'",
		 desc="Nobody argues with that. You did rush it, the first time.",
		 karma=5, leadsTo="world_aftermath_1", flag="world_return_first"},
		{title="'We split up and gather intelligence independently. Meet back here in one month.'",
		 desc="The Hunter: 'I was hoping you'd say that.'",
		 karma=4, leadsTo="world_aftermath_1", flag="world_split"},
		-- Clan-gated: if player has a sect/clan connection
		{title="Use your cultivation network to discreetly find the right people.",
		 desc="Not through official channels. Through the ones that actually work.",
		 karma=5, leadsTo="world_aftermath_1", flag="world_network",
		 gate=function(G) return (G.sect and G.sect.name and G.sect.name ~= "None") end},
	}
}

step{id="world_aftermath_1",
	title="The First Month",
	desc="Thirty days after the palace. The world is unchanged. You are not.",
	logTitle="One month after",
	logText="A month."..NL..NL.."You have cultivated more in the last thirty days than in the entire period before the palace. The knowledge of what you are holding — or supporting, or planning to address — changes how you cultivate. Every breakthrough feels connected to something larger."..NL..NL.."You have begun making contact — carefully, indirectly — with cultivators who might understand what the Throne requires."..NL..NL.."Some are interested. Some are afraid. Some don't believe you."..NL..NL.."One of them — an old cultivator living in a cave above Ironveil — listened to your entire account without interrupting. When you finished she said: 'I thought it would be someone eventually. I've been waiting sixty years.'"..NL..NL.."Her name is Greymantle. She will be important.",
	nextStep="world_aftermath_2", location="mortal_world",
	loops={
		{id="l_aft1_cultivate", title="Intensive cultivation", desc="The Throne changed your relationship with cultivation.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.25, 3)},
		{id="l_aft1_search", title="Search for council candidates", desc="It is slow work. It is the right work.", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
		{id="l_aft1_prepare", title="Prepare for what's coming", desc="Physical, mental, Qi-body strength. All of it.", reward="+Qi+SS every 6s", interval=6, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(4,math.floor((qm or 1)*0.20)),qn); G.spiritStones=(G.spiritStones or 0)+math.max(2,2+(G.majorRealm or 0)) end},
	},
	choices={
		{title="Visit Greymantle again. She knows more than she said.",
		 desc="She does. She has been keeping records for sixty years.",
		 major=true, karma=8, leadsTo="world_aftermath_2", flag="aft1_greymantle"},
		{title="Return to the Sealed Palace and check on whoever is inside.",
		 desc="Whatever the situation is, you should know its current state.",
		 karma=10, leadsTo="world_aftermath_2", flag="aft1_returned_palace"},
		{title="Focus on cultivation. You need to be stronger for whatever comes.",
		 desc="A practical decision. Not avoidance.",
		 karma=5, leadsTo="world_aftermath_2", flag="aft1_focused_cultivation"},
		-- Realm gate: if powerful enough, begin sensing the three forces outside the palace
		{title="Try to feel the three forces from here, without the palace.",
		 desc="You can barely perceive them. But they are there.",
		 karma=5, leadsTo="world_aftermath_2", flag="aft1_felt_forces_outside",
		 gate=function(G) return realmAtLeast(G, 6) end},
	}
}

step{id="world_aftermath_2",
	title="The Second Month — Something Changes",
	desc="The seal is losing integrity faster than the Warden projected. The Qi imbalance has started to show.",
	logTitle="Something shifts",
	logText="Week five."..NL..NL.."You feel it before you hear about it."..NL..NL.."A wrongness in the Qi — not here, not where you are. Somewhere to the east. A pressure that wasn't there last week."..NL..NL.."The Sect Heir sends a message: 'The Heaven Qi in the eastern range is spiking. Beasts are moving. My sect has received three reports of cultivators experiencing involuntary breakthrough — their Qi forced past their control by external pressure.'"..NL..NL.."The seal is losing integrity faster than the Warden projected."..NL..NL.."You look at the message. Then at your hands. Then at the road back to the palace."..NL..NL.."You have five months. Now you may have four.",
	nextStep="world_crisis_1", location="mortal_world",
	loops={
		{id="l_aft2_emergency_cultivate", title="Emergency cultivation push", desc="You need to be ready faster than you planned.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.30, 2)},
	},
	choices={
		{title="Go back to the palace immediately.",
		 desc="Whatever the state of the plan — the palace comes first.",
		 major=true, karma=5, leadsTo="world_crisis_1", flag="aft2_returned_palace"},
		{title="Send word to the Monk and Hunter before moving.",
		 desc="Coordinate before acting.",
		 karma=8, leadsTo="world_crisis_1", flag="aft2_coordinated"},
		{title="Go to the eastern range first to assess the Qi imbalance yourself.",
		 desc="Data before assumption.",
		 karma=5, leadsTo="world_crisis_1", flag="aft2_eastern_range"},
		{title="Push Greymantle's network harder. You need the council now, not at six months.",
		 desc="She understands. She is already moving.",
		 karma=10, leadsTo="world_crisis_1", flag="aft2_pushed_greymantle"},
	}
}

step{id="world_crisis_1",
	title="The Crisis Arrives Early",
	desc="The seal's degradation is accelerating. The three forces are pressing harder. You have less time than you thought.",
	logTitle="The crisis",
	logText="When you arrive at the palace — or when you receive the Warden's message through the Qi-link it established — the information is the same."..NL..NL.."The seal is at sixty percent. A month ago it was eighty."..NL..NL.."'What changed?' you ask."..NL..NL.."The Warden: 'The Abyss has been applying more pressure. Something in the lower depths is testing the boundary. It may be aware the seal is weakening. It may be opportunistic. The result is the same.'"..NL..NL.."'Can the person in the Throne — or the outside holder — compensate?'"..NL..NL.."'They are already compensating. The rate of compensation has limits.'"..NL..NL.."A pause."..NL..NL.."'The situation is evolving. What options you have now may not be available in three weeks.'",
	nextStep="world_crisis_response", location="sealed_throne_road",
	loops={
		{id="l_crisis_push", title="Push your cultivation harder", desc="You need every breakthrough you can get.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.35, 2)},
		{id="l_crisis_plan", title="Plan the response with whoever is available", desc="This requires coordination.", reward="+Insight every 4s", interval=4, onTick=insightLoop(5)},
	},
	choices={
		{title="Go into the palace and add your support to whoever is holding.",
		 desc="Two points of resistance are better than one.",
		 major=true, karma=8, leadsTo="world_crisis_response", flag="crisis_joined_hold"},
		{title="Try to communicate directly with the Abyss — ask what it wants.",
		 desc="An unusual approach. The Warden: 'Also unprecedented. I cannot advise.'",
		 major=true, karma=-3, leadsTo="world_crisis_response", flag="crisis_talked_abyss"},
		{title="Accelerate the council recruitment. Risk exposure for speed.",
		 desc="More people know. More people help.",
		 karma=5, leadsTo="world_crisis_response", flag="crisis_exposed_plan"},
		{title="Ask the Warden what it has not told you yet.",
		 desc="'There are several things.' It begins.",
		 major=true, karma=10, leadsTo="world_crisis_response", flag="crisis_asked_warden_secrets"},
	}
}

step{id="world_crisis_response",
	title="The Response",
	desc="You make your move. The world reacts. The Throne holds — for now.",
	logTitle="The response",
	logText="Whatever you chose — it mattered."..NL..NL.."The palace holds. The seal stabilises, partially. Not back to where it was. But not losing ground as fast."..NL..NL.."The Abyss is still pressing. It does not stop. But it is also not breaching."..NL..NL.."The Warden: 'You have bought time.'"..NL..NL.."'How much?'"..NL..NL.."'Uncertain. Weeks. Perhaps more. Perhaps less. The factors are changing faster than I can model them.'"..NL..NL.."The Hunter appears from somewhere. She has been tracking something. 'There's a cultivator in the eastern range who is actively trying to find the palace. They are not one of ours. Someone else knows something is happening.'"..NL..NL.."A new variable."..NL..NL.."'Who are they?' you ask."..NL..NL.."'Unknown. But they are powerful — and they came from the direction of the Abyss.'",
	nextStep="unknown_cultivator", location="mortal_world",
	loops={
		{id="l_response_hold", title="Maintain whatever hold you established", desc="Do not let it slip.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.40, 2)},
		{id="l_response_intel", title="Gather intelligence on the unknown cultivator", desc="Who is this person?", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
	},
	choices={
		{title="Find the unknown cultivator before they find the palace.",
		 desc="Interception.",
		 major=true, karma=0, leadsTo="unknown_cultivator", flag="response_intercept"},
		{title="Warn the palace and increase its defences.",
		 desc="The Warden: 'The palace has no defences. Only the seal.'",
		 karma=5, leadsTo="unknown_cultivator", flag="response_warned_palace"},
		{title="Let the Hunter track them while you focus on the seal.",
		 desc="Trust her expertise.",
		 karma=8, leadsTo="unknown_cultivator", flag="response_let_hunter"},
		{title="Attempt to communicate through the Qi — announce yourselves to whoever it is.",
		 desc="Transparency before conflict.",
		 karma=10, leadsTo="unknown_cultivator", flag="response_announced"},
	}
}

step{id="unknown_cultivator",
	title="The One From the Abyss",
	desc="You find — or are found by — the cultivator tracking the palace. They are not what you expected.",
	logTitle="The Abyss cultivator",
	logText="They are young."..NL..NL.."That is the first thing you notice. Younger than you, probably, though Qi cultivation makes age difficult to read."..NL..NL.."They wear no sect insignia. They carry a staff carved from something black and dense. Their Qi signature is Abyss-aligned — unmistakably — but not hostile. Not predatory."..NL..NL.."They stop when they see you."..NL..NL.."'You found it,' they say. Not a question. 'The palace.'"..NL..NL.."'Yes,' you say."..NL..NL.."'I've been looking for it for eight years,' they say. 'My teacher told me to find it before someone else did. They didn't say what to do when I got there.'"..NL..NL.."A pause."..NL..NL.."'What happened to your teacher?' you ask."..NL..NL.."'The Abyss happened to my teacher,' they say simply.",
	nextStep="unknown_cultivator_2", location="mortal_world",
	loops={
		{id="l_unknown_observe", title="Observe their Qi while talking", desc="Their signature is unusual — Abyss-aligned but with something else in it.", reward="+Insight every 5s", interval=5, onTick=insightLoop(3)},
		{id="l_unknown_qi", title="Cultivate while assessing", desc="Stay at strength.", reward="+Qi every 4s", interval=4, onTick=qiLoop(0.20, 4)},
	},
	choices={
		{title="Tell them everything.",
		 desc="They listen without expression. When you finish: 'I see. My teacher was right.'",
		 major=true, karma=10, leadsTo="unknown_cultivator_2", flag="unk_told_all"},
		{title="Tell them some of it. Test their response before committing.",
		 desc="Strategic partial disclosure.",
		 karma=3, leadsTo="unknown_cultivator_2", flag="unk_told_partial"},
		{title="Ask them what they know first.",
		 desc="More information before committing.",
		 karma=5, leadsTo="unknown_cultivator_2", flag="unk_asked_first"},
		{title="'Who was your teacher?'",
		 desc="They hesitate. 'Someone who sat in the Throne. Briefly. A long time ago.'",
		 major=true, karma=5, leadsTo="unknown_cultivator_2", flag="unk_asked_teacher"},
		{title="'Are you working for the Abyss?'",
		 desc="They look almost offended. 'The Abyss is not something you work for. It's a force.'",
		 karma=0, leadsTo="unknown_cultivator_2", flag="unk_asked_allegiance"},
	}
}

step{id="unknown_cultivator_2",
	title="What the Abyss-Cultivator Carries",
	desc="Their teacher gave them something before they died. It is relevant to everything you are trying to do.",
	logTitle="The teacher's legacy",
	logText="Their name is Ren Shu."..NL..NL.."That is the second thing you learn."..NL..NL.."The third is what they carry."..NL..NL.."Their teacher gave them a sealed scroll when they were nine years old. 'Open it when you find the palace.' They found the palace. They opened it this morning."..NL..NL.."They hand it to you."..NL..NL.."The scroll contains a formation diagram — old, meticulous, annotated in three different hands across what appears to be several centuries of revision."..NL..NL.."You have stood on lines like these, in the floor of the palace. These are older. 'This is the first council formation,' you say. 'The one from before the Collapse.'"..NL..NL.."Ren Shu: 'That's what my teacher said. They held the Throne for sixteen years. When they left, they spent the next sixty compiling this.'"..NL..NL.."'What's missing?' you ask."..NL..NL.."'Seven cultivators,' Ren Shu says. 'The right seven.'",
	nextStep="council_assembly", location="mortal_world",
	loops={
		{id="l_unk2_study", title="Study the council formation diagram", desc="This is the original design. It can work.", reward="+Insight every 3s", interval=3, onTick=insightLoop(6)},
		{id="l_unk2_cultivate", title="Cultivate with Ren Shu present", desc="Their Abyss-aligned Qi adds something unusual to the ambient field.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.25, 3)},
	},
	choices={
		{title="'Ren Shu, will you be one of the seven?'",
		 desc="They look at you for a very long time. 'My teacher's formation. My Qi type. Yes.'",
		 major=true, karma=10, leadsTo="council_assembly", flag="unk2_invited_ren"},
		{title="'Do you know who the others should be?'",
		 desc="'My teacher left notes. Names. Some are still alive.'",
		 karma=8, leadsTo="council_assembly", flag="unk2_asked_names"},
		{title="'We need to get this to Greymantle immediately.'",
		 desc="Ren Shu: 'Who is Greymantle?' You explain. 'Take me to them.'",
		 karma=7, leadsTo="council_assembly", flag="unk2_went_greymantle"},
		{title="Study the formation yourself for a day before sharing it further.",
		 desc="You need to understand what you're working with.",
		 karma=3, leadsTo="council_assembly", flag="unk2_studied_first"},
	}
}

step{id="council_assembly",
	title="The Assembly Begins",
	desc="The council is not a plan anymore. It is a process. People are being found. Some come. Some refuse. The world is starting to notice.",
	logTitle="Assembling the council",
	logText="The scroll changes everything."..NL..NL.."Greymantle studies it for six hours without stopping. When she looks up her eyes are red from concentration."..NL..NL.."'The original seven were not all powerful cultivators,' she says. 'They were specifically aligned — three Heaven-aspected, two Mortal-aspected, two Abyss-aspected. The balance wasn't just in the holding. It was in the holders.'"..NL..NL.."You, Ren Shu, the Monk (Mortal-aspected), the Sect Heir (pattern not yet clear), and three more."..NL..NL.."The sects are beginning to notice the Qi disturbances. Some are sending their own investigators. Some have already found things they don't understand."..NL..NL.."The window is narrowing."..NL..NL.."'Who are the remaining three?' you ask."..NL..NL.."Greymantle looks at her notes. 'Someone who has survived the Abyss and come back. Someone who holds no sect allegiance and never has. And someone whose bloodline connects directly to the original founders.'"..NL..NL.."A pause."..NL..NL.."'That last one,' she says, looking at you. 'That may be you.'",
	nextStep="council_assembly_2", location="mortal_world",
	loops={
		{id="l_assembly_cultivate", title="Cultivate while coordinating", desc="The most intensive period of your life.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.35, 2)},
		{id="l_assembly_search", title="Search for the final council members", desc="Three people. Somewhere in this world.", reward="+Insight every 4s", interval=4, onTick=insightLoop(4)},
	},
	choices={
		{title="'My bloodline is connected to the original founders?'",
		 desc="Greymantle: 'Your bloodline connects to whoever built the original formation. I don't know their name. The records don't either.'",
		 major=true, karma=5, leadsTo="council_assembly_2", flag="assembly_asked_bloodline"},
		{title="Focus on finding the 'survived the Abyss' candidate.",
		 desc="That is the hardest find. You need to start now.",
		 karma=5, leadsTo="council_assembly_2", flag="assembly_find_abyss_survivor"},
		{title="Find the 'no sect allegiance' cultivator.",
		 desc="Ren Shu: 'I know exactly who that is. I don't think you'll like the conversation.'",
		 karma=8, leadsTo="council_assembly_2", flag="assembly_find_nosect"},
		{title="Go back to the palace and check the seal before proceeding.",
		 desc="You need current data.",
		 karma=8, leadsTo="council_assembly_2", flag="assembly_checked_seal"},
		-- Bloodline gate
		{title="Let your bloodline guide you to whoever the formation recognises as connected.",
		 desc="You press your blood-hand to the scroll. It warms.",
		 major=true, karma=8, leadsTo="council_assembly_2", flag="assembly_bloodline_scroll",
		 gate=function(G) return hasHighBloodline(G) end},
	}
}

step{id="council_assembly_2",
	title="The Council Takes Shape",
	desc="You are closer. The seal is still holding. The sects are asking questions you are not ready to answer.",
	logTitle="The council takes shape",
	logText="Week eight."..NL..NL.."The council has six members now."..NL..NL.."The seventh is proving difficult to find. Not because they don't exist — Greymantle's notes are specific — but because they do not want to be found. A cultivator who survived the Abyss does not trust easily. That is how they survived it."..NL..NL.."Meanwhile, the sects have convened an emergency council of their own. They know something is wrong with the eastern Qi. They don't know the Throne exists. But they are three weeks from figuring out the same territory independently."..NL..NL.."The Hunter appears at your camp. She has been gone for two weeks."..NL..NL.."'I found the seventh,' she says. 'They want to meet you. Alone. At the ravine.'",
	nextStep="seventh_cultivator", location="mortal_world",
	loops={
		{id="l_assembly2_final_push", title="Final cultivation push before the meeting", desc="Whatever happens at the ravine, be at your strongest.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.38, 2)},
	},
	choices={
		{title="Go to the ravine alone as requested.",
		 desc="You trust the Hunter's judgement.",
		 major=true, karma=5, leadsTo="seventh_cultivator", flag="a2_went_alone"},
		{title="Go, but let the Hunter follow at a distance.",
		 desc="Safety without breaking the terms.",
		 karma=3, leadsTo="seventh_cultivator", flag="a2_went_supported"},
		{title="Insist on a different meeting location.",
		 desc="The ravine is not neutral ground.",
		 karma=2, leadsTo="seventh_cultivator", flag="a2_renegotiated"},
		{title="Send someone else first — send Ren Shu.",
		 desc="Ren Shu is Abyss-aligned. They might be better received.",
		 karma=8, leadsTo="seventh_cultivator", flag="a2_sent_ren"},
	}
}

step{id="seventh_cultivator",
	title="The Seventh Cultivator",
	desc="At the ravine. The one who survived the Abyss. They are not glad to be found.",
	logTitle="The seventh",
	logText="The ravine is quiet at this hour."..NL..NL.."They are waiting at the base."..NL..NL.."They are very old. Older than Greymantle. Older, possibly, than the sects. Their Qi signature is unlike anything you have felt before — Abyss-aligned, but also something else. A Qi that has been exposed to the fundamental nature of the Abyss and adapted to it rather than destroyed by it."..NL..NL.."'The Hunter said you needed a seventh,' they say. 'She did not say why.'",NL..NL.."'The council formation,' you say. 'We are rebuilding the original structure from before the Collapse.'"..NL..NL.."Silence."..NL..NL.."'How far along?'"..NL..NL.."'Six of seven.'"..NL..NL.."'And you came to me.'"..NL..NL.."They look at you for a long time."..NL..NL.."'No one has ever come to the Abyss-survivors for something like this. Usually they come to us to ask if we know how to stop the Abyss.'"..NL..NL.."'Do you?'"..NL..NL.."'No. But I know how to hold it in conversation. That may be useful.'",
	nextStep=nil, location="dark_ravine",
	loops={
		{id="l_seventh_cultivate", title="Cultivate at the ravine edge", desc="The dark Qi here is unlike what you felt in the palace — raw, unmediated.", reward="+Qi every 3s", interval=3, onTick=qiLoop(0.28, 3)},
		{id="l_seventh_listen", title="Listen to what they choose to share", desc="They will tell you what they want to tell you. Pay attention.", reward="+Insight every 4s", interval=4, onTick=insightLoop(4)},
	},
	choices={
		{title="'Will you be the seventh?'",
		 desc="'Tell me what it costs first.' You tell them. They are quiet for a long time.",
		 major=true, karma=5, leadsTo=nil, flag="seventh_asked_direct"},
		{title="'What did you find in the Abyss?'",
		 desc="They look at you differently. 'You want to know before you ask me to hold part of it.'",
		 karma=8, leadsTo=nil, flag="seventh_asked_abyss"},
		{title="Tell them about Ren Shu — that their teacher held the Throne.",
		 desc="They go very still. 'What was their teacher's name?' You say it. 'I knew them.'",
		 major=true, karma=10, leadsTo=nil, flag="seventh_told_ren_teacher"},
		{title="'You don't have to decide now. Come and see the palace first.'",
		 desc="They consider. 'One look. No commitments.'",
		 karma=12, leadsTo=nil, flag="seventh_invited_look"},
		-- Evil karma path
		{title="Tell them there is no other option — you need the seventh.",
		 desc="They look at you coldly. 'That is not a persuasive argument.'",
		 karma=-8, leadsTo=nil, flag="seventh_pressured",
		 gate=function(G) return isEvil(G) end},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT VIII: CLAN INHERITANCE ARCS
-- Gated by clan rarity. Each major clan tier unlocks unique story threads.
-- These can trigger from any scene that checks in on the player's identity.
-- ════════════════════════════════════════════════════════════════════════════

-- ── DIVINE CLAN: The Void Inheritance ───────────────────────────────────────

step{id="clan_divine_call",
	title="The Void Answers",
	desc="Your clan's divine heritage begins to wake in you. Something in the palace recognises it.",
	logTitle="Divine bloodline stirs",
	logText="It begins as a sensation in your chest."..NL..NL.."Not pain — awareness. The kind that arrives when something vast turns its attention in your direction."..NL..NL.."The palace Qi, which responded subtly to your bloodline before, now reacts visibly. The murals near your position shift — not moving, but revealing. Layers of imagery you could not see before emerge from beneath the original art."..NL..NL.."The Warden turns to face you."..NL..NL.."'Your clan,' it says. 'The Divine Void Body. I was told someone from that lineage would come eventually. I did not expect to live to see it.'"..NL..NL.."'You have been alive ten thousand years.'"..NL..NL.."'Yes. They said eventually.' A pause. 'I believe this is the moment I have been waiting for.'",
	nextStep="clan_divine_1", location="sealed_throne_interior",
	loops={
		{id="l_divine_absorb", title="Let the void heritage surface", desc="Something in your blood is waking up. Let it.", reward="+Qi every 2s (massive)", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(12,math.floor((qm or 1)*0.60)),qn) end},
	},
	choices={
		{title="'What were you told about my clan?'", desc="The Warden sits. This may take a while.", karma=5, leadsTo="clan_divine_1", flag="div_asked_told"},
		{title="'I have felt this heritage my entire life and never understood it.'", desc="'Most of your lineage does not. Understanding it is the first gate.'", karma=8, leadsTo="clan_divine_1", flag="div_admitted_unknown"},
		{title="'What does the palace want from my bloodline specifically?'", desc="'The same thing the Throne has always wanted. Someone who can hold without being consumed.'", karma=3, leadsTo="clan_divine_1", flag="div_asked_want"},
	}
}

step{id="clan_divine_1",
	title="The Inheritance Record",
	desc="The Warden reveals what it knows about the Divine Void Body clan's true history.",
	logTitle="The true lineage",
	logText="'Your clan was not founded,' the Warden says. 'It emerged.'"..NL..NL.."'The void is not empty space — it is the space between Heaven, the Mortal Realm, and the Abyss. When the three forces first defined themselves against each other, the void between them became aware. Briefly. In that moment of awareness, it chose to leave something behind in the mortal world.'"..NL..NL.."'A lineage?'"..NL..NL.."'A seed. Planted in a person who did not know what they carried. Your clan is the descendants of that person. Every generation has inherited the ability to perceive the void between forces — the very thing the Throne was designed to hold.'"..NL..NL.."'We were designed for this.'"..NL..NL.."'The void does not design things. But yes — you are shaped for it. Whether by intention or accident does not change the shape.'"..NL..NL.."You sit with this."..NL..NL.."The throne is twenty feet away.",
	nextStep="clan_divine_2", location="sealed_throne_interior",
	loops={
		{id="l_div1_med", title="Meditate on the revelation", desc="This is not small information. Take time with it.", reward="+Qi every 3s +Insight", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(8,math.floor((qm or 1)*0.40)),qn); G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
	},
	choices={
		{title="'Does this mean I am the only one who can hold the Throne?'", desc="'No. But it means you are the only one for whom the Throne was shaped. Others can hold it. For you, it would be like breathing.'", karma=5, leadsTo="clan_divine_2", flag="div_asked_only"},
		{title="'What happened to the others of my lineage who came before?'", desc="'Three reached this place. One turned back. One held briefly and left. One disappeared inside and was never seen again.'", karma=8, leadsTo="clan_divine_2", flag="div_asked_lineage_fate"},
		{title="'What is the inheritance you mentioned? What does it give me?'", desc="The Warden gestures. The void around you briefly becomes visible as space.", major=true, karma=5, leadsTo="clan_divine_inheritance", flag="div_asked_inheritance"},
		{title="Walk to the Throne.", desc="You have heard enough. You know what you are.", major=true, karma=0, leadsTo="clan_divine_2", flag="div_walked_throne",
		 gate=function(G) return realmAtLeast(G, 4) end},
	}
}

step{id="clan_divine_inheritance",
	title="The Void Inheritance Activates",
	desc="The Warden shows you what your lineage has been carrying. It is not power — it is perception.",
	logTitle="What the void left",
	logText="The Warden reaches toward you — not physically — through Qi."..NL..NL.."Something shifts in your chest. The void-awareness you have felt your whole life, that background hum, that sense of the space between things — suddenly it is not background."..NL..NL.."It is foreground."..NL..NL.."You see the palace in full for the first time. Not the stone walls and murals. The structure underneath — the actual Qi architecture, the fault lines, the places where the three forces press. The fractures the Warden described are visible to you now like cracks in glass."..NL..NL.."'This is what your bloodline carries,' the Warden says. 'True sight of the void between forces. It has other names in other traditions. In the original language of the Collapse civilizations, it was called the Anchor Eye.'"..NL..NL.."You look at the Throne with your new perception."..NL..NL.."You understand it immediately.",
	nextStep="clan_divine_2", location="sealed_throne_interior",
	loops={
		{id="l_div_inherit_perceive", title="Perceive the full palace structure", desc="Study every fault, every fracture, every Qi flow.", reward="+Insight every 2s (enormous)", interval=2, onTick=function(G,qn,qm) G.insight=math.min((G.insight or 1)+8,G.insightMax or 50) end},
	},
	choices={
		{title="Map the fractures now while you can see them clearly.", desc="You begin the most detailed study anyone has done in ten thousand years.", major=true, karma=10, leadsTo="clan_divine_2", flag="div_mapped_fractures"},
		{title="Share what you see with the Monk and Sect Heir.", desc="They can cross-reference with what they know.", karma=12, leadsTo="clan_divine_2", flag="div_shared_sight"},
		{title="Sit with the perception quietly. Understand before acting.", desc="The void appreciates patience.", karma=8, leadsTo="clan_divine_2", flag="div_sat_quietly"},
	}
}

step{id="clan_divine_2",
	title="The Divine Void and the Seventh",
	desc="Your perception of the three forces changes how you approach the council assembly. The Warden has a final thing to tell you.",
	logTitle="What the Warden held back",
	logText="'There is one thing I did not tell you,' the Warden says."..NL..NL.."'I expected more time. I see now there is not more time.'"..NL..NL.."'The void between forces — the thing your bloodline perceives — has been growing thinner. Not the seal. The void itself. Slowly. Over the last century.'"..NL..NL.."'What does that mean?'"..NL..NL.."'It means the three forces are not just pressing against the seal. They are pressing against each other directly. If the void continues to thin, the seal becomes irrelevant. When the buffer space between Heaven, Mortal, and Abyss approaches zero—'"..NL..NL.."'—they touch,' you say."..NL..NL.."'Yes.'"..NL..NL.."'What happens when they touch?'"..NL..NL.."'The last time it happened,' the Warden says, 'was the Collapse.'",
	nextStep="council_assembly", location="sealed_throne_interior",
	loops={
		{id="l_div2_perceive", title="Use the Anchor Eye to monitor void thickness", desc="Track what the Warden described. Establish a baseline.", reward="+Insight every 3s +Qi", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(6,math.floor((qm or 1)*0.30)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'Can it be reversed?'", desc="'The original founders stabilised it once. They built the Throne partially for that reason.'", karma=5, leadsTo="council_assembly", flag="div2_asked_reverse"},
		{title="'Why didn't you tell me this before?'", desc="'Because I was not certain it was relevant to this timeline. I am now certain.'", karma=3, leadsTo="council_assembly", flag="div2_asked_timing"},
		{title="'The council is more important than we thought. Not just the seal — the void itself.'", desc="'Yes. The seven must hold the three forces apart enough to restore the void buffer, not just the seal.'", major=true, karma=10, leadsTo="council_assembly", flag="div2_understood_scope"},
		{title="'Can my Anchor Eye perception help the council hold the void open?'", desc="The Warden pauses. 'That is a question no one has asked before. Yes. Possibly. Yes.'", major=true, karma=8, leadsTo="council_assembly", flag="div2_asked_anchor_use"},
	}
}

-- ── MYTHIC CLAN: The Dragon Heritage ─────────────────────────────────────────

step{id="clan_mythic_dragon",
	title="Dragon Blood in the Palace",
	desc="The palace reacts differently to your Primordial Dragon Body bloodline. Something ancient remembers you.",
	logTitle="The dragon's memory",
	logText="When you touch the palace walls, they resonate."..NL..NL.."Not with approval. Not with welcome. With recognition."..NL..NL.."The Warden looks at your hands on the wall. 'Primordial Dragon Body.' It says the name like it is reading from a record."..NL..NL.."'The first Dragon shed its form ten thousand years before the Collapse. The body it left behind seeded twelve lineages. Your clan is the only one with unbroken descent.'"..NL..NL.."'What does that mean for the Throne?'"..NL..NL.."'The Dragon's original form was neither Heaven nor Abyss nor Mortal. It predates the distinction. When it chose to shed form and become a lineage, it chose the Mortal Realm as its home.'"..NL..NL.."'It chose this.'"..NL..NL.."'Yes. And whatever the Dragon chose to join, it joined completely. Your cultivation does not merely move Qi. It transforms it. You can work with any of the three forces regardless of alignment.'"..NL..NL.."The Throne hums from across the room.",
	nextStep="clan_mythic_dragon_2", location="sealed_throne_interior",
	loops={
		{id="l_dragon_awaken", title="Let the dragon heritage surface", desc="It has been dormant. You are strong enough now to wake it.", reward="+Qi every 2s (massive)", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(15,math.floor((qm or 1)*0.70)),qn) end},
	},
	choices={
		{title="'If I can work with any force — can I help repair all three fractures alone?'", desc="'Alone? With time and the right realm level — possibly. In six months — no.'", karma=5, leadsTo="clan_mythic_dragon_2", flag="drag_asked_repair_alone"},
		{title="'What did the Dragon want to happen to its lineage?'", desc="'To endure. The Dragon was not sentimental. But it valued continuation.'", karma=8, leadsTo="clan_mythic_dragon_2", flag="drag_asked_dragon_want"},
		{title="Test your Qi against the fracture lines right now.", desc="The first fracture responds to your Qi differently than it did before. Much more efficiently.", major=true, karma=3, leadsTo="clan_mythic_dragon_2", flag="drag_tested_fracture",
		 gate=function(G) return realmAtLeast(G, 3) end},
	}
}

step{id="clan_mythic_dragon_2",
	title="The Dragon's Instruction",
	desc="Deep in your cultivation memory, a technique surfaces that no master ever taught you.",
	logTitle="What the blood remembers",
	logText="It comes to you during meditation that night."..NL..NL.."Not a vision. Not a voice. A movement — a circulation pattern your body performs without your instruction. Your Qi follows it instinctively."..NL..NL.."The pattern moves through all three force-alignments simultaneously. Not switching between them. Holding all three at once, each in its proper position relative to the others."..NL..NL.."When you finish the circulation, you are completely full of Qi. And you understand something you did not understand before."..NL..NL.."'This is what the first Dragon could do,' you say."..NL..NL.."The Warden: 'Yes. In its original form it held the three forces in natural separation simply by existing. The inheritance is a fraction of that capability. But even a fraction, in the right hands, at the right moment—'"..NL..NL.."'Could stabilise the void.'"..NL..NL.."'Yes.'",
	nextStep="clan_mythic_dragon_3", location="sealed_throne_interior",
	loops={
		{id="l_drag2_practice", title="Practice the Dragon circulation", desc="This technique was always in your blood. Learn its limits.", reward="+Qi every 2s +HP", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(10,math.floor((qm or 1)*0.55)),qn); G.hp=math.min((G.hp or 0)+4,G.hpMax or 50) end},
	},
	choices={
		{title="Teach the circulation pattern to the Monk.", desc="He watches your movement twice, then replicates it imperfectly. 'I cannot hold all three.'  'You're not supposed to. Hold one. Do it cleanly.'", karma=12, leadsTo="clan_mythic_dragon_3", flag="drag2_taught_monk"},
		{title="Keep it to yourself. This is your lineage's technique.", desc="The Warden says nothing. It has opinions.", karma=-5, leadsTo="clan_mythic_dragon_3", flag="drag2_kept_private"},
		{title="Try to teach it to Ren Shu instead — Abyss-aligned Qi may respond differently.", desc="Ren Shu's version of the circulation is unrecognisable but functional.", karma=8, leadsTo="clan_mythic_dragon_3", flag="drag2_taught_ren"},
		{title="Document the pattern for the council formation.", desc="This is the missing piece Greymantle's diagram didn't have.", major=true, karma=10, leadsTo="clan_mythic_dragon_3", flag="drag2_documented"},
	}
}

step{id="clan_mythic_dragon_3",
	title="What the Dragon Left Unfinished",
	desc="The technique reveals a gap — something the Dragon intended to pass on that did not survive the generations.",
	logTitle="The incomplete inheritance",
	logText="After three days of practice, you notice it."..NL..NL.."The circulation pattern has a gap. One step that your body moves toward and then falters — an instruction that was in the original but did not survive the dilution of generations."..NL..NL.."It is not a small gap."..NL..NL.."Without it, the technique holds the three forces separately but cannot merge them into the stable configuration that would restore the void buffer. It is a bridge with one plank missing."..NL..NL.."The Warden confirms it when you describe the gap."..NL..NL.."'The full technique requires three practitioners at the level of the original Dragon. It was always intended to be collective. The Dragon's mistake was not telling the first generation explicitly.'"..NL..NL.."'Or the Dragon assumed the next generation would be as capable.'"..NL..NL.."'That,' the Warden says, 'is the most common mistake made by the powerful.'",
	nextStep="council_assembly", location="sealed_throne_interior",
	loops={
		{id="l_drag3_search", title="Search for the missing step through deep cultivation", desc="It may exist in some form. You have to look.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(8,math.floor((qm or 1)*0.40)),qn); G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
	},
	choices={
		{title="'Can the other council members provide the missing step collectively?'", desc="'If they understand the pattern well enough. The Dragon circulation distributes — it was designed for a council, not an individual.'", major=true, karma=10, leadsTo="council_assembly", flag="drag3_council_complete"},
		{title="'Is the missing step somewhere in this palace?'", desc="The Warden looks at the murals. 'Possibly. The founders saw the Dragon's technique once.'", karma=8, leadsTo="council_assembly", flag="drag3_search_murals"},
		{title="'Can I reach the level of the original Dragon through cultivation?'", desc="'In theory. In the available time — no. In a lifetime — possibly.'", karma=5, leadsTo="council_assembly", flag="drag3_asked_power"},
	}
}

-- ── LEGENDARY CLAN: Celestial Edict Sword ────────────────────────────────────

step{id="clan_legendary_sword",
	title="The Sword Dao and the Throne",
	desc="Your clan's Heaven-acknowledged sword technique interacts with the palace Qi in an unexpected way.",
	logTitle="Heaven acknowledges the blade",
	logText="It starts when you draw your Qi into combat configuration — not because you intend to fight, but out of habit."..NL..NL.."The palace Qi restructures around you."..NL..NL.."Not defensively. Supportively. Like a building that has been waiting for the right person to load-bear a particular wall."..NL..NL.."The Monk notices. 'What is that?'"..NL..NL.."You look at your Qi configuration. Your clan's sword dao — Heaven-acknowledged, direct-line cultivation — is being used by the palace's formation as a structural support. You are not doing this. The palace is doing it to you."..NL..NL.."The Warden: 'The original council formation had one Heaven-aligned thread that required precisely this type of Qi. The founders called it the Edict Thread. They could not maintain it long-term.'"..NL..NL.."'My clan's sword dao?'"..NL..NL.."'Is the Edict Thread. Yes.'",
	nextStep="clan_legendary_sword_2", location="sealed_throne_interior",
	loops={
		{id="l_sword_maintain", title="Hold the Edict Thread configuration", desc="The palace formation stabilises further with every minute you maintain it.", reward="+Qi every 2s (drain and gain)", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(10,math.floor((qm or 1)*0.50)),qn) end},
	},
	choices={
		{title="'How long can I maintain it?'", desc="'As long as your cultivation level permits. At your current realm — hours. At higher realms — indefinitely.'", karma=3, leadsTo="clan_legendary_sword_2", flag="sword_asked_duration"},
		{title="'My clan has been practicing this technique for generations without knowing it was for this.'", desc="'Your clan knew something important was coming. They did not know its shape. They prepared anyway.'", karma=10, leadsTo="clan_legendary_sword_2", flag="sword_noted_purpose"},
		{title="'If I am the Edict Thread — I need to be in the council.'", desc="The Warden: 'That is the correct conclusion.'", major=true, karma=8, leadsTo="clan_legendary_sword_2", flag="sword_confirmed_role"},
		{title="Push the Edict Thread as hard as you can to test its limits.",
		 desc="The formation responds. Two of the Qi fractures tighten — not close, but stabilise.",
		 major=true, karma=5, leadsTo="clan_legendary_sword_2", flag="sword_pushed",
		 gate=function(G) return realmAtLeast(G, 4) and atkAtLeast(G, 120) end},
	}
}

step{id="clan_legendary_sword_2",
	title="What the Edict Costs",
	desc="Maintaining the Edict Thread has a consequence. Your sword technique and the Throne's demands may conflict.",
	logTitle="The cost of the thread",
	logText="After four hours of maintaining the Edict Thread configuration, you feel it."..NL..NL.."Your sword Qi — the blade-sharpness that defines your clan's technique — is being drawn off. Not wasted. Invested. The formation absorbs it and distributes it to the palace's structure."..NL..NL.."'It's using my sword Qi,' you say."..NL..NL.."The Warden: 'Yes. The Edict Thread channels Heaven-force by transmitting it through a weapon-intent carrier. Your sword dao is the most refined weapon-intent carrier in this generation.'"..NL..NL.."'If I maintain the thread indefinitely—'"..NL..NL.."'—your offensive capability will be diminished proportionally. Not permanently. But while you hold.'",
	nextStep="council_assembly", location="sealed_throne_interior",
	loops={
		{id="l_sword2_refine", title="Refine the thread efficiency", desc="Find a way to give less and sustain longer.", reward="+Insight every 3s +Qi", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(7,math.floor((qm or 1)*0.35)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'I accept the cost. What the Edict requires, the sword provides.'", desc="A declaration that changes your relationship to the technique.", major=true, karma=15, leadsTo="council_assembly", flag="sword2_accepted_cost"},
		{title="'I need to find a way to do both — hold the thread and maintain my full capability.'", desc="'No one has managed it. That does not mean it is impossible.'", karma=5, leadsTo="council_assembly", flag="sword2_sought_both"},
		{title="'What if another council member takes the Edict Thread?'", desc="'The Thread is bloodline-specific. It can be approximated, not replicated.'", karma=3, leadsTo="council_assembly", flag="sword2_asked_substitute"},
	}
}

-- ── TRANSCENDENT CLAN: The Ancestral Echo ────────────────────────────────────

step{id="clan_transcendent_echo",
	title="The Ancestors Respond",
	desc="Your Transcendent bloodline opens a conversation you did not expect.",
	logTitle="Ancestral resonance",
	logText="Transcendent bloodlines carry more than genetic code."..NL..NL.."They carry memory."..NL..NL.."You have always known this, in the abstract. But inside the Sealed Throne palace, the memory grows loud."..NL..NL.."Not your memories. Older ones. Cultivators from your lineage who have stood in places of great Qi significance and left an impression — the way a heavy stone leaves a mark in soft earth."..NL..NL.."One impression is stronger than the others. A voice, almost. Not words. Intention. A feeling of recognition that spans generations."..NL..NL.."'Your ancestors walked through this palace,' the Warden says quietly. 'Not into the Throne. But past it. They were part of one of the post-Collapse restoration attempts. They failed but they contributed significantly.'"..NL..NL.."'Can I access what they knew?'",
	nextStep="clan_transcendent_echo_2", location="sealed_throne_interior",
	loops={
		{id="l_echo_listen", title="Open to the ancestral echo", desc="Let the memories surface in their own time.", reward="+Qi every 3s +Insight", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(7,math.floor((qm or 1)*0.35)),qn); G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
	},
	choices={
		{title="Meditate deeply and let the ancestral memories surface fully.", desc="Three generations of cultivation knowledge comes through. Incomplete — filtered by time — but real.", major=true, karma=10, leadsTo="clan_transcendent_echo_2", flag="echo_deep_med"},
		{title="Ask the Warden to guide the memory access.", desc="'I can show you what I observed of them. Your bloodline provides the context.'", karma=8, leadsTo="clan_transcendent_echo_2", flag="echo_asked_warden_guide"},
		{title="'What did they contribute that failed?'", desc="'They understood how to hold one force. Not three. The formation required all three simultaneously. They gave their lives to hold one thread until someone who could do all three arrived.'", major=true, karma=5, leadsTo="clan_transcendent_echo_2", flag="echo_asked_failure"},
	}
}

step{id="clan_transcendent_echo_2",
	title="What the Ancestors Left",
	desc="The ancestral memory carries a technique and a warning. Both are relevant to what you are trying to do.",
	logTitle="The inherited warning",
	logText="The technique is a form of sustained Qi projection — holding a thread of force-alignment steady across distance and time. Your ancestors developed it over three generations trying to stabilise the Throne from outside."..NL..NL.."It is not as powerful as being inside. But it extends the range of the council's effect significantly."..NL..NL.."The warning is clearer."..NL..NL.."It is not in words. It is in the feeling of what your ancestors felt in their last moments — a realisation, experienced too late."..NL..NL.."The three forces will not simply be held forever. They are not inert. They have something like will, or at least momentum. They will look for the weakest thread of the council and press there. The council must be prepared not just to hold, but to respond to targeted pressure."..NL..NL.."Your ancestors were not prepared for that."..NL..NL.."Now you are.",
	nextStep="council_assembly", location="sealed_throne_interior",
	loops={
		{id="l_echo2_practice", title="Practice the ancestral projection technique", desc="It builds on what you already know. It extends your reach significantly.", reward="+Insight every 2s +Qi", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(6,math.floor((qm or 1)*0.32)),qn); G.insight=math.min((G.insight or 1)+6,G.insightMax or 50) end},
	},
	choices={
		{title="Bring the warning to the full council. They need to know.", desc="You share the memory as best you can in words. The Monk sits in silence for a long time.", karma=12, leadsTo="council_assembly", flag="echo2_shared_warning"},
		{title="Build a response protocol into the council formation based on the warning.", desc="The Sect Heir incorporates it into the diagram.", karma=10, leadsTo="council_assembly", flag="echo2_built_protocol"},
		{title="Ask the Warden if it observed the specific moment the previous attempts failed.", desc="'Yes. It was always the same pressure point — the Abyss thread. It pressed until a holder broke.'", karma=8, leadsTo="council_assembly", flag="echo2_asked_warden"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT IX: THE SEVEN ASSEMBLE — Realm-gated choices become critical
-- ════════════════════════════════════════════════════════════════════════════

step{id="seven_converge",
	title="The Seven Are Here",
	desc="For the first time in ten thousand years, seven cultivators stand in front of the Sealed Throne together.",
	logTitle="Seven at the Throne",
	logText="It takes two and a half months."..NL..NL.."They arrive over three days. Each of them has a reason to be here that is entirely their own. Each of them has a reason to trust the process that runs parallel to those personal reasons."..NL..NL.."When the last one arrives — the seventh, who survived the Abyss and still has not given a name for the account they are apparently keeping of all this — the Warden opens its eyes wider than you have ever seen."..NL..NL.."'Seven,' it says. 'I have not said that word in ten thousand years.'"..NL..NL.."The palace Qi changes. A pressure that has been constant since you arrived — so constant you stopped noticing it — releases slightly."..NL..NL.."'The formation recognises the alignment,' the Warden says. 'Not complete. But possible.'",
	nextStep="seven_formation_test", location="sealed_throne_interior",
	loops={
		{id="l_seven_cultivate_together", title="Cultivate in formation with the others", desc="Seven Qi signatures are learning to recognise each other.", reward="+Qi every 2s (group amplification)", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(18,math.floor((qm or 1)*0.80)),qn) end},
	},
	choices={
		{title="Give a formal introduction — names, roles, what each person brings.", desc="It sets a tone. The seventh cultivator provides only a title: 'The Returned.'", karma=8, leadsTo="seven_formation_test", flag="seven_formal"},
		{title="Go straight to the formation. They are here. The time is short.", desc="The Sect Heir agrees. The Monk demurs.", karma=3, leadsTo="seven_formation_test", flag="seven_direct"},
		{title="Ask each of them why they agreed to come.", desc="Seven different answers. All of them are, in different ways, about something larger than themselves.", karma=10, leadsTo="seven_formation_test", flag="seven_asked_why"},
		{title="Ask the Warden to tell the seven what it told you.",
		 desc="It does. The summary takes three hours. When it finishes the room is quiet.",
		 karma=5, leadsTo="seven_formation_test", flag="seven_warden_brief"},
	}
}

step{id="seven_formation_test",
	title="The First Attempt",
	desc="The seven attempt to hold the council formation together for the first time. It almost works.",
	logTitle="The formation test",
	logText="The Sect Heir draws the formation in the air using Qi — a precise rendering of the scroll diagram, adjusted for the specific Qi signatures of the seven people now present."..NL..NL.."'Place yourselves at the nodes,' she says. 'Don't force the flow. Let the formation find you.'"..NL..NL.."The first three seconds are chaos — seven different Qi signatures pushing and reshaping each other."..NL..NL.."Then something clicks."..NL..NL.."One thread, then two, then all seven. The palace Qi restructures itself around the formation like water finding the shape of a bowl."..NL..NL.."The fractures in the Qi field — the ones you have been studying for months — respond. They do not close. But they stop moving."..NL..NL.."For forty seconds, the three forces are in perfect balance."..NL..NL.."Then the Returned shifts their position by two inches and the formation disperses."..NL..NL.."'That,' Ren Shu says, in the silence that follows, 'was close to perfect.'",
	nextStep="seven_gaps_identified", location="sealed_throne_interior",
	loops={
		{id="l_form_test_recover", title="Recover Qi after the attempt", desc="The formation drew hard from all seven.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.40, 2)},
		{id="l_form_study", title="Analyse what almost worked", desc="Break down the forty-second success.", reward="+Insight every 3s", interval=3, onTick=insightLoop(5)},
	},
	choices={
		{title="'Forty seconds. In another month we can do more.'", desc="Greymantle: 'We don't have another month. The seal is at thirty percent.'", karma=5, leadsTo="seven_gaps_identified", flag="form_test_optimistic"},
		{title="Ask the Returned what disrupted their position.", desc="'The Abyss thread pulled. I compensated incorrectly.' They are not defensive about it.", karma=8, leadsTo="seven_gaps_identified", flag="form_test_asked_returned"},
		{title="Call for an immediate second attempt.", desc="Five of the seven are willing. Two need more time. You wait.", karma=3, leadsTo="seven_gaps_identified", flag="form_test_immediate"},
		{title="Focus on the exact moment the formation locked — study that mechanism.",
		 desc="The Sect Heir: 'The lock happened when all seven stopped trying individually. It's not seven Qi streams — it's one formation that all seven are part of.'",
		 major=true, karma=10, leadsTo="seven_gaps_identified", flag="form_test_mechanism",
		 gate=function(G) return (G.insight or 1) >= 25 end},
	}
}

step{id="seven_gaps_identified",
	title="What the Formation Still Needs",
	desc="The Sect Heir and Greymantle have identified three gaps in the current formation structure.",
	logTitle="The formation gaps",
	logText="Greymantle and the Sect Heir work through the night."..NL..NL.."The analysis is precise."..NL..NL.."Three gaps:"..NL..NL.."First: The Abyss thread needs stabilising. The Returned can hold the Abyss thread but cannot stop it being pulled from outside. Something external to the formation is pushing against it."..NL..NL.."Second: The Heaven thread requires a Qi signature at a higher realm than any of the seven currently holds. It can be compensated for — but compensation degrades the overall efficiency by forty percent."..NL..NL.."Third: The formation has a synchronisation delay. When one thread adjusts, the others take seven seconds to compensate. In a stable environment, seven seconds is fine. Against the kind of pressure the Abyss is exerting — seven seconds is an opening.",
	nextStep="seven_training_arc", location="sealed_throne_interior",
	loops={
		{id="l_gaps_study", title="Study the gap analysis", desc="The more you understand the problem, the more option you have.", reward="+Insight every 3s", interval=3, onTick=insightLoop(5)},
		{id="l_gaps_cultivate", title="Push your cultivation harder", desc="The Heaven thread gap requires higher realm. Start working.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.45, 2)},
	},
	choices={
		{title="'I will take the Heaven thread gap. Give me time to break through.'",
		 desc="The Sect Heir looks at your current realm. 'How much time?'",
		 major=true, karma=5, leadsTo="seven_training_arc", flag="gap_accept_heaven",
		 gate=function(G) return realmAtLeast(G, 5) end},
		{title="Address the synchronisation delay first — it is the most fixable.",
		 desc="The Sect Heir nods. 'Seven seconds is a design flaw. I can close it to two with the right modification.'",
		 major=true, karma=8, leadsTo="seven_training_arc", flag="gap_fix_sync"},
		{title="Find out what is pushing against the Abyss thread from outside.",
		 desc="'The Returned says something in the Abyss became aware of what you are doing.'",
		 major=true, karma=5, leadsTo="seven_training_arc", flag="gap_abyss_source"},
		{title="Ask if the formation can compensate for all three gaps simultaneously.",
		 desc="Greymantle: 'No. You have to solve them in order. Synchronisation first. Then Abyss stability. Then Heaven thread.'",
		 karma=5, leadsTo="seven_training_arc", flag="gap_asked_simultaneous"},
	}
}

step{id="seven_training_arc",
	title="The Final Preparation",
	desc="Three weeks. The seven train together every day. The seal holds — barely. The world continues to notice something is wrong.",
	logTitle="Training together",
	logText="Three weeks of the most intensive cultivation any of them have done."..NL..NL.."The synchronisation gap closes to less than one second by week two — the Sect Heir modifies the formation diagram six times."..NL..NL.."The Returned makes progress on the Abyss thread. They do not explain how. You do not ask."..NL..NL.."The Heaven thread gap shrinks as you push your cultivation harder than you have ever pushed. The breakthrough comes on day seventeen — violent, complete, correct — and the Heaven thread snaps into place with the kind of clarity that means this was always where it was meant to be."..NL..NL.."On the eighteenth day, the sects send a delegation. They have triangulated the source of the Qi disturbances. They are one day away from finding the palace."..NL..NL.."'We are almost out of time,' Greymantle says."..NL..NL.."'No,' you say. 'We are exactly on time.'",
	nextStep="final_approach", location="sealed_throne_interior",
	loops={
		{id="l_train_push", title="Final cultivation push", desc="Every point of Qi matters for what comes next.", reward="+Qi every 2s (maximum)", interval=2, onTick=qiLoop(0.55, 2)},
		{id="l_train_form", title="Run the formation at full strength", desc="Every repetition builds coordination.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(10,math.floor((qm or 1)*0.45)),qn); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'We tell the sect delegation everything.'",
		 desc="The seven discuss it. Three are against. After two hours of argument, four are in favour. The delegation arrives before you finish deciding.",
		 major=true, karma=8, leadsTo="final_approach", flag="train_told_sects"},
		{title="'We tell them nothing and complete the formation before they interfere.'",
		 desc="The Hunter: 'They will interfere. You have hours, not days.'",
		 karma=-5, leadsTo="final_approach", flag="train_kept_secret"},
		{title="'We invite one sect leader — the most senior — and bring them into the council as an observer.'",
		 desc="The Sect Heir's eyes widen. 'That is either very good or very bad.'",
		 major=true, karma=5, leadsTo="final_approach", flag="train_invited_sect"},
		{title="'We have no choice. Start the formation now, before they arrive.'",
		 desc="Seven people. The formation takes its shape for the last time in practice.",
		 major=true, karma=3, leadsTo="final_approach", flag="train_started_now"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT X: THE FINAL APPROACH — Three karma paths diverge completely
-- ════════════════════════════════════════════════════════════════════════════

step{id="final_approach",
	title="The Moment Before",
	desc="Everything has led to this. The formation is ready. The seven are in position. The seal is at fifteen percent.",
	logTitle="Before the formation",
	logText="The palace is silent."..NL..NL.."Seven people. A formation drawn in Qi that Greymantle has refined seventeen times. A Warden that has been waiting ten thousand years kneeling in its original position."..NL..NL.."The seal at fifteen percent — lower than when you arrived. Lower than the Warden thought safe. But still holding."..NL..NL.."'The formation will work,' the Sect Heir says. She does not say 'might.' She has run the calculations too many times to be uncertain."..NL..NL.."The Returned: 'The Abyss is pressing. The moment we begin, it will feel the formation lock in and apply maximum pressure.'"..NL..NL.."Ren Shu: 'We hold. That is what the formation does. We hold.'",
	nextStep="final_karma_split", location="sealed_throne_interior",
	loops={
		{id="l_final_full_cultivate", title="Cultivate to absolute peak before the formation locks", desc="This is the last moment of ordinary cultivation. Use it.", reward="+Qi every 2s (extreme)", interval=2, onTick=qiLoop(0.60, 2)},
	},
	choices={
		{title="'Everyone ready? We start on my signal.'",
		 desc="Six people nod. The Returned has already placed themselves in position.",
		 karma=0, leadsTo="final_karma_split", flag="final_took_lead"},
		{title="Take a moment to acknowledge what each of the seven has given to reach this moment.",
		 desc="Seven quiet moments. Seven different kinds of sacrifice.",
		 karma=15, leadsTo="final_karma_split", flag="final_acknowledged_all"},
		{title="'We may not all be the same people on the other side of this. I want to say that now.'",
		 desc="The Hunter: 'Noted. Appreciated. Now let's go.'",
		 karma=8, leadsTo="final_karma_split", flag="final_noted_change"},
		{title="Begin the formation alone — start it before the others hesitate.",
		 desc="You lock in your thread. The others have no choice but to follow.",
		 karma=-8, leadsTo="final_karma_split", flag="final_started_alone"},
	}
}

step{id="final_karma_split",
	isVariantNode=true,
	title="The Formation Begins",
	desc="The three karma paths diverge completely here. The formation holds — but what each of you brings to it determines everything.",
	logTitle="Three ways of holding",
	logText="The formation locks."..NL..NL.."Seven Qi signatures, seven nodes, one structure."..NL..NL.."The three forces — Heaven pressing down, Abyss pressing up, Mortal pressing outward — meet the formation and for the first time in ten thousand years, find a structure capable of holding all three simultaneously."..NL..NL.."The seal, which was at fifteen percent, stops degrading."..NL..NL.."Then it begins, slowly, to improve."..NL..NL.."The Warden's eyes, which have been dull for as long as you have known it, become bright."..NL..NL.."'It is working,' it says. 'It is actually working.'"..NL..NL.."You feel the Throne respond to your position in the formation. The weight is real — not crushing, but constant. The kind of constant that will define every day from this moment forward."..NL..NL.."And now each person makes the choice that is entirely their own: what do you hold, and how, and why?",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_split_hold_formation", title="Hold your thread in the formation", desc="This is the work now. Steady. Present. Ongoing.", reward="+Qi every 2s (formation amplification)", interval=2, onTick=qiLoop(0.55, 2)},
	},
	choices={
		-- NEUTRAL: hold what needs holding, nothing more or less
		{title="Hold the thread precisely. Not more. Not less. The formation needs balance, not heroics.",
		 desc="Your thread steadies. The others calibrate around it.",
		 major=true, karma=5, leadsTo="karma_neutral_formation", flag="split_neutral",
		 gate=function(G) return isNeutral(G) end},
		-- GOOD: give more than your thread to strengthen the others
		{title="Give your thread an extra degree of stability — enough to compensate for whatever the others are struggling with.",
		 desc="You feel three other threads steady as you extend. It costs you significantly more.",
		 major=true, karma=20, leadsTo="karma_good_formation", flag="split_good",
		 gate=function(G) return isGood(G) end},
		-- EVIL: strengthen your own thread at the expense of integration
		{title="Make your thread strong enough that the formation stabilises around yours — regardless of the others.",
		 desc="It works — but two other threads strain to compensate.",
		 major=true, karma=-15, leadsTo="karma_evil_formation", flag="split_evil",
		 gate=function(G) return isEvil(G) end},
		-- Universal
		{title="Ask the Warden what holding the formation correctly looks like, and do exactly that.",
		 desc="'Equal contribution from each node. No one carrying more than their thread.'",
		 karma=8, leadsTo="karma_neutral_formation", flag="split_asked_correct"},
	}
}

-- ── NEUTRAL PATH: The Long Work ───────────────────────────────────────────────

step{id="karma_neutral_formation",
	title="The Balance Holder",
	desc="You hold your thread in the formation with precision. No more, no less. This is the work of someone who understands equilibrium.",
	logTitle="The neutral path",
	logText="The formation finds equilibrium."..NL..NL.."It is not dramatic. Drama would indicate imbalance."..NL..NL.."The three forces press. The seven threads hold. The void buffer — the thinning space between Heaven, Mortal, and Abyss that your perception has been tracking — begins to reconstitute. Slowly. The way a tide returns."..NL..NL.."'How long?' you ask through the formation."..NL..NL.."The Sect Heir, from her node: 'Months for the seal to reach full integrity. Years for the void buffer to reach safe levels. Decades for it to return to what it was before the Collapse.'"..NL..NL.."'And we hold that whole time.'"..NL..NL.."'We hold. Others are taught. The knowledge is passed.'"..NL..NL.."The Warden: 'This is what the founders intended. Seven people. Each holding one thread. Teaching the next seven before their strength fails.'"..NL..NL.."A pause."..NL..NL.."'The work was always supposed to be generational,' you say."..NL..NL.."'Yes. The Collapse interrupted it.'",
	nextStep="neutral_long_work", location="sealed_throne_interior",
	loops={
		{id="l_neutral_form_hold", title="Hold steady through the formation", desc="Precision over intensity. Day after day.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.45, 2)},
		{id="l_neutral_teach", title="Begin teaching others the formation basics", desc="The work must survive beyond this generation.", reward="+Insight every 4s", interval=4, onTick=insightLoop(4)},
	},
	choices={
		{title="'How do we ensure this continues past this generation?'",
		 desc="Greymantle: 'We write it down. We teach. We build a tradition with enough depth that it can survive us.'",
		 major=true, karma=10, leadsTo="neutral_long_work", flag="neutral_asked_continuity"},
		{title="'Can any of us ever leave the formation?'",
		 desc="The Sect Heir: 'If a trained replacement is ready. Yes. Not before.'",
		 karma=5, leadsTo="neutral_long_work", flag="neutral_asked_freedom"},
		{title="'What does the world do with this? Do we tell people?'",
		 desc="'We tell people what they need to know and are ready to hear. No more.'",
		 karma=8, leadsTo="neutral_long_work", flag="neutral_asked_world"},
	}
}

step{id="neutral_long_work",
	title="The Shape of the Future",
	desc="You understand now what the next phase of your life will look like. The question is whether you choose it fully.",
	logTitle="What comes next",
	logText="Three months in the formation."..NL..NL.."The seal is at fifty percent. The void buffer has measurably widened. The Qi disturbances that alerted the sects have quieted."..NL..NL.."The sects — the delegation that arrived before you started the formation — are now collaborating. The senior sect leader you invited to observe has been... more helpful than expected."..NL..NL.."Greymantle has begun teaching the next generation. Six students. Young. The Returned watches them practice and says nothing."..NL..NL.."You sit in your formation node and feel the thread, and the thread feels like breathing."..NL..NL.."Not like a burden. Not like a prison."..NL..NL.."Like something you were made to do."..NL..NL.."'You look settled,' the Hunter says. She visits every two weeks."..NL..NL.."'I am,' you say. And mean it.",
	nextStep="neutral_opens", location="sealed_throne_interior",
	loops={
		{id="l_neutral_long_cultivate", title="Cultivate within the formation", desc="The formation has changed how you cultivate permanently.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.50, 2)},
	},
	choices={
		{title="'I choose this fully. Whatever comes — this is where I am.'",
		 desc="Something settles in the formation. The seven threads become slightly more harmonious.",
		 major=true, karma=15, leadsTo="neutral_opens", flag="neutral_chose_fully"},
		{title="'I am here until the next generation is ready. Then we discuss what comes after.'",
		 desc="The Warden: 'That is both wise and realistic.' Highest praise it gives.",
		 karma=10, leadsTo="neutral_opens", flag="neutral_conditional_stay"},
		{title="'What does the world need from us beyond holding the formation?'",
		 desc="'The world is stabilising because of what you are doing. What it needs is for you to continue.'",
		 karma=5, leadsTo="neutral_opens", flag="neutral_asked_world_need"},
	}
}

step{id="neutral_opens",
	title="The Horizon Expands",
	desc="The formation is stable. New threads emerge. The story of the Sealed Throne and the seven holders is only beginning.",
	logTitle="What opens",
	logText="Six months."..NL..NL.."The seal is at full integrity. The Warden kneels in its original position and something in its posture is different. Relief, possibly. Ten-thousand-year relief."..NL..NL.."The void buffer is stable. Not restored — that will take decades — but stable. No longer thinning."..NL..NL.."Greymantle's students can feel all three forces. Some of them can feel the void. Two of them are ready to begin formation training."..NL..NL.."The Hunter visits and brings news: something in the Abyss has quieted. Not retreated — but stopped applying active pressure. 'Whatever was testing the boundary,' she says, 'it seems to have accepted that the wall is back up.'"..NL..NL.."'Or,' Ren Shu says, 'it is waiting to see what we do next.'"..NL..NL.."'Both are possible,' you say."..NL..NL.."The future is not finished. But it is, for now, open.",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_neutral_open_cultivate", title="Cultivate beyond the formation", desc="You are stronger now than you could have imagined at the beginning. And there is further to go.", reward="+Qi every 2s (beyond previous limits)", interval=2, onTick=qiLoop(0.60, 2)},
		{id="l_neutral_open_teach", title="Teach formation principles to Greymantle's students", desc="The future of the formation depends on them.", reward="+Insight every 3s", interval=3, onTick=insightLoop(6)},
	},
	choices={
		{title="'We need to understand what is waiting in the Abyss before it becomes a problem again.'", desc="The Returned: 'I know where to look.' They meet your eyes for the first time.", major=true, karma=5, leadsTo=nil, flag="neutral_open_abyss_inquiry"},
		{title="'The second Collapse can never be allowed to happen. We need to make this knowledge permanent.'", desc="Greymantle: 'That is the work of the next twenty years. Let us begin.'", major=true, karma=12, leadsTo=nil, flag="neutral_open_knowledge_preserve"},
		{title="'Ask the Warden what ten thousand years of watching has taught it about what comes after restoration.'", desc="The Warden is quiet for a long moment. 'Every restoration is followed by a test. The test comes from within, not without. Be prepared for that.'", major=true, karma=8, leadsTo=nil, flag="neutral_open_warden_wisdom"},
	}
}

-- ── GOOD PATH: The Restoration ────────────────────────────────────────────────

step{id="karma_good_formation",
	title="The Restoration Begins",
	desc="You give more than your thread requires. The formation strengthens. The cost to you is significant — and worth it.",
	logTitle="The good path formation",
	logText="Your thread in the formation burns bright."..NL..NL.."It is not the precise balance the formation's design calls for. It is more — a thread that gives generously to the adjacent nodes, compensating for their gaps, steadying their alignment."..NL..NL.."It costs you. The drain is constant."..NL..NL.."But the formation responds."..NL..NL.."Where seven equal threads would hold, seven threads plus your excess produces something different — a formation that does not merely hold the three forces in balance but actively pulls them toward equilibrium rather than passively resisting their pressure."..NL..NL.."The seal rises faster than the Sect Heir projected."..NL..NL.."The Warden says nothing for a very long time. When it speaks:"..NL..NL.."'The founders argued about whether the formation should be active or passive. The passive design won because no one believed anyone would give enough.'"..NL..NL.."'I believe,' you say. The thread burns.",
	nextStep="good_cost_arrives", location="sealed_throne_interior",
	loops={
		{id="l_good_form_burn", title="Hold the overextended thread", desc="The formation strengthens every moment you maintain this.", reward="+Qi every 2s (active drain)", interval=2, onTick=qiLoop(0.50, 2)},
		{id="l_good_form_repair", title="Direct excess Qi toward the fracture lines", desc="With the active formation, fracture repair accelerates.", reward="+Qi+Insight every 3s", interval=3, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(10,math.floor((qm or 1)*0.45)),qn); G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
	},
	choices={
		{title="'I will hold this level as long as I can.'", desc="Ren Shu, from their node: 'I'll watch your thread. If you approach limits, I'll tell you.'", major=true, karma=15, leadsTo="good_cost_arrives", flag="good_held_max"},
		{title="'Teach the others to match this output instead of relying on mine alone.'", desc="It takes a week. Three of them can approximate it. The formation improves further.", major=true, karma=20, leadsTo="good_cost_arrives", flag="good_taught_output"},
		{title="'What is the upper limit of what an active formation could achieve?'", desc="The Sect Heir, recalculating: 'Full void restoration in two years instead of decades. If the seven can maintain this level.'", karma=10, leadsTo="good_cost_arrives", flag="good_asked_ceiling"},
	}
}

step{id="good_cost_arrives",
	title="What the Extra Costs",
	desc="Six weeks in. The formation is thriving. You are beginning to notice the toll.",
	logTitle="The weight of giving",
	logText="Six weeks."..NL..NL.."The seal is at eighty percent."..NL..NL.."The void buffer has more than doubled."..NL..NL.."And you have lost two cultivation realms."..NL..NL.."Not permanently — your Qi base is the same. But the overextension has restructured something in your core. The thread you have been maintaining has grown into you, and it is drawing on more than you intended to give."..NL..NL.."'You are draining yourself,' the Returned says. They notice things."..NL..NL.."'I know.'"..NL..NL.."'Is it worth it?'"..NL..NL.."You look at the seal at eighty percent. At the void buffer, wide and stable. At the Warden's eyes, fully open for the first time."..NL..NL.."'Yes,' you say. 'Is that a problem?'"..NL..NL.."'Only if you don't manage it,' they say.",
	nextStep="good_choice_point", location="sealed_throne_interior",
	loops={
		{id="l_good_cost_recover", title="Recover what you can without releasing the thread", desc="Sustainable giving requires sustainable restoration.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.52, 2)},
	},
	choices={
		{title="Reduce the excess thread output to a sustainable level.",
		 desc="The formation slows slightly. It still far exceeds the passive design.",
		 major=true, karma=10, leadsTo="good_choice_point", flag="good_reduced"},
		{title="Maintain maximum output until the seal reaches full integrity — then reassess.",
		 desc="The Sect Heir: 'Two more weeks at current rate. I'll watch your core.'",
		 major=true, karma=12, leadsTo="good_choice_point", flag="good_maintained"},
		{title="Ask the formation to distribute the load more evenly.",
		 desc="The Sect Heir modifies the diagram. The load spreads. No one person carries as much. The total output actually increases.",
		 major=true, karma=20, leadsTo="good_choice_point", flag="good_distributed"},
		{title="Accept the drain. Some things cost what they cost.",
		 desc="The Returned looks at you steadily. 'You are either very committed or very foolish.' A pause. 'Possibly both.'",
		 karma=8, leadsTo="good_choice_point", flag="good_accepted_drain"},
	}
}

step{id="good_choice_point",
	title="What You Have Built",
	desc="The seal is restored. The void buffer is stable. What you have given has changed the world. And changed you.",
	logTitle="The restoration",
	logText="Three months."..NL..NL.."The seal is complete. The three fractures — the ones that survived ten thousand years of pressure — are gone."..NL..NL.."The Warden stands for the first time since you arrived. It stands completely. At full height. Looking at the formation with the expression of something that has been watching a long story arrive at the right page."..NL..NL.."'The first fracture-free seal since before the Collapse,' it says. 'The founders built for this. They did not live to see it.'"..NL..NL.."Ren Shu, from their node: 'And the void?'"..NL..NL.."'Fully stable. The thinning has reversed.' The Warden looks at you. 'This is because of what you chose to give. Not the formation — the formation was always possible. What was not always possible was someone willing to give beyond what was asked.'"..NL..NL.."The Hunter, from the doorway: 'Does that mean it is over?'"..NL..NL.."'No,' the Warden says. 'It means it has properly begun.'",
	nextStep="good_opens", location="sealed_throne_interior",
	loops={
		{id="l_good_cp_recover", title="Restore your cultivation reserves", desc="The formation runs sustainably now. You can recover.", reward="+Qi every 2s (recovery)", interval=2, onTick=qiLoop(0.55, 2)},
	},
	choices={
		{title="'What begins now?'", desc="'The world is stable enough that other problems become visible. There are many of them. You are, fortunately, the best-equipped person in the world to help address them.'", major=true, karma=10, leadsTo="good_opens", flag="good_cp_what_begins"},
		{title="Take time to sit with what has been accomplished before moving forward.", desc="The Warden: 'That is not self-indulgence. It is necessary.'", karma=12, leadsTo="good_opens", flag="good_cp_took_time"},
		{title="Thank each of the seven for what they gave.", desc="Seven moments. Different kinds of gratitude for different kinds of giving.", karma=20, leadsTo="good_opens", flag="good_cp_thanked_seven"},
	}
}

step{id="good_opens",
	title="The World, Newly Stable",
	desc="The restoration is complete. The formation holds without active overextension. New paths are visible from here.",
	logTitle="What comes after restoration",
	logText="The palace has opened."..NL..NL.."Not the gate — the knowledge inside. The murals, which revealed additional layers to your perception, have been fully transcribed by Greymantle's students. Cultivation techniques not seen since before the Collapse."..NL..NL.."The sects, collaborating for the first time in recorded history, are sending students to learn from the formation. The tradition is being established."..NL..NL.."The Abyss is quiet."..NL..NL.."The world does not know, fully, what happened here. But it feels it. The Qi flows easier. Cultivation advances faster. The rare, spontaneous spiritual disasters that plagued the eastern ranges have stopped."..NL..NL.."The Returned, who finally gave a name — they want to be called Bai Feng, which you later learn means clear sky — told you this morning: 'Something in the Abyss has shifted. Not hostile. Curious. It wants to know who closed the gap it was pressing on.'"..NL..NL.."'What do we tell it?'"..NL..NL.."'The truth,' Bai Feng says. 'That seven people chose to hold together what one force cannot break.'",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_good_open_cultivate", title="Cultivate in the fully-restored palace", desc="The Qi here is the purest in the world. It will be for generations.", reward="+Qi every 2s (absolute peak)", interval=2, onTick=qiLoop(0.65, 2)},
		{id="l_good_open_teach", title="Teach the restoration techniques to Greymantle's students", desc="What you learned must not be lost again.", reward="+Insight every 3s", interval=3, onTick=insightLoop(7)},
	},
	choices={
		{title="'Speak to the Abyss. Ask the Returned to open that conversation.'", desc="A deliberate choice to engage rather than defend. The world will be different for it.", major=true, karma=15, leadsTo=nil, flag="good_open_abyss_converse"},
		{title="'The Collapse happened once. It can happen again if we stop paying attention. Begin building permanent structures.'", desc="Greymantle: 'I have been thinking about this for sixty years. I have some designs.'", major=true, karma=18, leadsTo=nil, flag="good_open_permanent_structures"},
		{title="'The murals describe a civilization that did not end in the Collapse. What happened to them?'", desc="The Warden looks at the murals. 'That is the question I have been waiting ten thousand years for someone to ask.'", major=true, karma=12, leadsTo=nil, flag="good_open_civilization_question"},
	}
}

-- ── EVIL PATH: The Claim and Its Consequences ─────────────────────────────────

step{id="karma_evil_formation",
	title="The Formation Under Your Terms",
	desc="You strengthen your thread at cost to the others. The formation holds — but the dynamic has shifted.",
	logTitle="Power within the formation",
	logText="Your thread dominates."..NL..NL.."The formation was designed for equal contribution. What you have introduced is something different — a central thread that the others orbit rather than coordinate with."..NL..NL.."It works. The formation holds. The seal stabilises."..NL..NL.."But the cost is not yours alone."..NL..NL.."Ren Shu, from their node, quietly: 'You are drawing from adjacent threads.' Not accusatory. Informational."..NL..NL.."'The formation is holding,' you say."..NL..NL.."'Yes,' the Sect Heir says. 'At what cost to the others?'"..NL..NL.."The Monk says nothing. But you can feel his thread strained."..NL..NL.."The Warden: 'This has precedent in the historical record. The previous dominant-thread formation held for sixty years before collapse. The original equal-contribution design held for nine thousand eight hundred.'",
	nextStep="evil_formation_response", location="sealed_throne_interior",
	loops={
		{id="l_evil_form_hold", title="Maintain the dominant thread", desc="It works. The cost is distributed.", reward="+Qi every 2s (massive draw)", interval=2, onTick=qiLoop(0.55, 2)},
	},
	choices={
		{title="'Sixty years is enough. I will build something more permanent in that time.'",
		 desc="Ren Shu: 'That is not a plan. It is an intention.' You know they are right.",
		 karma=-10, leadsTo="evil_formation_response", flag="evil_form_sixty_years"},
		{title="Correct the thread — equalise the distribution.",
		 desc="It costs you in the short term. The formation improves.",
		 major=true, karma=20, leadsTo="karma_neutral_formation", flag="evil_form_corrected"},
		{title="'The others will adapt. Strength is not wrong to have.'",
		 desc="The Monk breaks his silence: 'Strength distributed is exponentially more powerful than strength concentrated. I hope you learn that before the formation pays the price.'",
		 karma=-15, leadsTo="evil_formation_response", flag="evil_form_justified"},
		{title="Ask Ren Shu privately what they would do in your position.",
		 desc="'Change it,' they say. 'Without hesitation. The formation is not about you.'",
		 karma=5, leadsTo="evil_formation_response", flag="evil_form_asked_ren"},
	}
}

step{id="evil_formation_response",
	title="The Consequences Build",
	desc="Two months in. The dominant-thread formation is showing strain. The other six are tired. The formation still holds — but something has to give.",
	logTitle="The cracks in the formation",
	logText="Two months."..NL..NL.."The seal is at seventy percent. Progress — real progress. The void buffer has widened."..NL..NL.."But the Monk has needed three full days of recovery twice. Ren Shu's thread is developing irregularities. The Sect Heir's calculations show the formation's efficiency declining month on month as the cost to adjacent threads accumulates."..NL..NL.."'At current trajectory,' she tells you quietly, 'we have four months of viable formation before the first thread fails completely.'"..NL..NL.."'The seal will be complete by then.'"..NL..NL.."'The seal, yes. But the seven will not all be in condition to hold it afterward. One of them will need to leave. Possibly two.'"..NL..NL.."'Then we will replace them.'"..NL..NL.."'With whom? Everyone Greymantle has trained is months from formation-readiness.'"..NL..NL.."A silence."..NL..NL.."'What do you want to do?' the Sect Heir asks. She is not accusing. She is genuinely asking.",
	nextStep="evil_crossroads", location="sealed_throne_interior",
	loops={
		{id="l_evil_resp_cultivate", title="Cultivate the dominant thread harder", desc="More power compensates for structural problems. For now.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.52, 2)},
	},
	choices={
		{title="Voluntarily redistribute the formation load.",
		 desc="It is harder on you. The Monk's thread steadies immediately. He says nothing — but his thread warms slightly.",
		 major=true, karma=25, leadsTo="karma_neutral_formation", flag="evil_resp_redistributed"},
		{title="Push the seal to completion in thirty days — maximum output. Pay whatever cost.",
		 desc="Ren Shu: 'You are asking all of us to do that. Not just yourself.'",
		 major=true, karma=-10, leadsTo="evil_crossroads", flag="evil_resp_pushed"},
		{title="'I will find the replacement holders. Give me two weeks.'",
		 desc="You leave the formation. The others compensate. You have two weeks.",
		 major=true, karma=0, leadsTo="evil_crossroads", flag="evil_resp_find_replacements"},
		{title="Admit to the others what you have been doing.",
		 desc="The silence that follows is the hardest silence you have sat in. But the Monk's thread stops strained immediately.",
		 major=true, karma=15, leadsTo="evil_crossroads", flag="evil_resp_admitted"},
	}
}

step{id="evil_crossroads",
	title="The Decision That Defines It",
	desc="The formation is at a breaking point. What you do now will define the rest of the story.",
	logTitle="The crossroads of the formation",
	logText="Three months."..NL..NL.."The seal is at eighty-five percent. Close."..NL..NL.."One thread in the formation is failing. Slowly. Not dramatically — a thread that is being stretched past its comfortable range, day by day."..NL..NL.."You know whose it is."..NL..NL.."You knew before the Sect Heir showed you the projection."..NL..NL.."The Monk's thread. Quiet, steady, honest — and being slowly consumed by your dominant draw."..NL..NL.."He has not said anything."..NL..NL.."You have not asked."..NL..NL.."The Warden looks at you. It does not speak. It has said everything it needed to say.",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_evil_cross_cultivate", title="Cultivate in the contested formation", desc="Whatever you decide — be strong enough to see it through.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.50, 2)},
	},
	choices={
		{title="Go to the Monk. Tell him what you know. Ask him what he needs.",
		 desc="He looks at you for a long time. 'I was wondering when you would.'",
		 major=true, karma=20, leadsTo=nil, flag="evil_cross_monk_honest"},
		{title="Restructure the formation yourself — take the failing thread into your own, absorb the load.",
		 desc="It nearly breaks you. But the formation stabilises. All seven threads even, suddenly.",
		 major=true, karma=15, leadsTo=nil, flag="evil_cross_absorbed_load"},
		{title="Release the dominant configuration entirely. Start over with equal contribution.",
		 desc="It takes three days to rebuild. The formation is slower. It is also, for the first time, actually balanced.",
		 major=true, karma=25, leadsTo=nil, flag="evil_cross_restarted_equal"},
		{title="Push to completion. Fifteen more percent. Two more weeks. The Monk will hold.",
		 desc="The Returned, from their corner: 'You should know that if the Monk's thread fails, I leave. The others will follow.'",
		 karma=-20, leadsTo=nil, flag="evil_cross_final_push"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT XI: REALM-GATED CRITICAL SCENES
-- ════════════════════════════════════════════════════════════════════════════

step{id="realm_gate_abyss_commune",
	title="Speaking Directly to the Abyss",
	desc="At high enough realm, you can attempt direct communication with the Abyss force. It is not like speaking to a person.",
	logTitle="The Abyss hears",
	logText="You have felt the Abyss as a pressure for months."..NL..NL.."At this realm, you can feel its texture. Not a mind — nothing so simple. But something with direction. Something that registers your existence as distinct from background noise."..NL..NL.."Bai Feng watches as you extend your Qi toward the Abyss thread in the formation — not to hold it, but to send through it."..NL..NL.."'What are you doing?' they ask."..NL..NL.."'Speaking.'"..NL..NL.."The response comes not in words. In pressure. A vast, non-human attention that turns, very slowly, toward the formation. Toward you."..NL..NL.."'It hears you,' Bai Feng says quietly. 'It is deciding what you are.'",
	nextStep="realm_gate_abyss_commune_2", location="sealed_throne_interior",
	loops={
		{id="l_abyss_commune_cultivate", title="Sustain the connection carefully", desc="The Abyss Qi is extraordinarily dense. Maintain without absorbing.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.48, 2)},
	},
	choices={
		{title="Identify yourself. Tell the Abyss what you are and what the formation does.",
		 desc="It listens. The pressure changes character — from testing to... something else.",
		 major=true, karma=5, leadsTo="realm_gate_abyss_commune_2", flag="abyss_identified_self",
		 gate=function(G) return realmAtLeast(G, 7) end},
		{title="Ask the Abyss what it wants from the mortal world.",
		 desc="The answer is not in language. But you understand it: release. A pressure that has been held by the void buffer wants expansion. Not destruction — expansion.",
		 major=true, karma=3, leadsTo="realm_gate_abyss_commune_2", flag="abyss_asked_want",
		 gate=function(G) return realmAtLeast(G, 7) end},
		{title="Offer the Abyss something — not a deal, an acknowledgement.",
		 desc="'We know you are there. We know you are not the enemy. We are trying to give everyone room.'",
		 major=true, karma=10, leadsTo="realm_gate_abyss_commune_2", flag="abyss_acknowledged",
		 gate=function(G) return realmAtLeast(G, 7) end},
	}
}

step{id="realm_gate_abyss_commune_2",
	title="What the Abyss Responds",
	desc="The Abyss communicates back. It is not hostile. It is vast. It has been pressing against the void for a reason.",
	logTitle="The Abyss responds",
	logText="The response comes over three days."..NL..NL.."Not an answer to a question — a presentation. The Abyss shows you what the void buffer from its perspective looks like."..NL..NL.."Not a wall. A membrane."..NL..NL.."And from the Abyss side, it is clear: something has been trying to get through from the Abyss toward Heaven and the Mortal Realm. Not the Abyss itself — something inside it. Something that the Abyss is, in its own incomprehensible way, trying to contain."..NL..NL.."The void buffer — which you have been restoring — is not just keeping the Abyss from pressing into the mortal world. It is keeping something in the Abyss from escaping."..NL..NL.."Bai Feng: 'I knew something was wrong inside the Abyss. This is what it is.'",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_abyss2_cultivate", title="Process the Abyss communication", desc="This information changes the nature of the problem.", reward="+Qi every 2s +Insight", interval=2, onTick=function(G,qn,qm) G.qi=math.min((G.qi or 0)+math.max(14,math.floor((qm or 1)*0.60)),qn); G.insight=math.min((G.insight or 1)+6,G.insightMax or 50) end},
	},
	choices={
		{title="'What is it that is trying to escape from the Abyss?'",
		 desc="The Abyss cannot give you a name. But it can show you a shape — and the shape is not something you have any record of.",
		 major=true, karma=8, leadsTo=nil, flag="abyss2_asked_what"},
		{title="Tell the others immediately.",
		 desc="Eight people now know something about the Abyss that no cultivator has known since before the Collapse. The Warden: 'This is why the void buffer matters. I have known for ten thousand years. I did not tell you because I needed you to understand the buffer first.'",
		 major=true, karma=10, leadsTo=nil, flag="abyss2_told_others"},
		{title="Ask the Abyss if it wants the seven's help.",
		 desc="A very long pause. Then: yes.",
		 major=true, karma=12, leadsTo=nil, flag="abyss2_offered_help"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- ACT XII: THE WARDEN'S LAST SECRET — triggers at any point if flag conditions met
-- ════════════════════════════════════════════════════════════════════════════

step{id="warden_last_secret",
	title="What the Warden Has Carried Alone",
	desc="The Warden has held one secret for ten thousand years. The right question, asked at the right moment, unlocks it.",
	logTitle="Ten thousand years of silence",
	logText="'There is one thing,' the Warden says."..NL..NL.."You have been sitting with it in the formation for six hours. Quiet work. The kind that leaves room for conversation."..NL..NL.."'I have held this for ten thousand years. I was instructed to tell it only when the formation was stable and the person holding the thread was ready to hear it without it changing their decision.'"..NL..NL.."'I am ready,' you say."..NL..NL.."'The previous holder — the one who held for nine thousand eight hundred years — did not leave because they were tired.'"..NL..NL.."A pause."..NL..NL.."'They left because they found the thing that the Abyss was hiding. And they understood what it meant. And they decided that the world needed to know. And releasing the Throne was the only way to begin that process.'"..NL..NL.."'They could not tell anyone what they had found because anyone they told from inside the Throne would experience the information through the Throne's amplification. It would be overwhelming.'"..NL..NL.."'They left so the information could survive them.'"..NL..NL.."'And you have it,' you say."..NL..NL.."'Yes. I have carried it for two hundred years.'",
	nextStep="warden_last_secret_2", location="sealed_throne_interior",
	loops={
		{id="l_warden_secret_cultivate", title="Hold steady while you listen", desc="Whatever comes next — be at your strongest.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.50, 2)},
	},
	choices={
		{title="'Tell me.'", desc="The Warden begins.", major=true, karma=5, leadsTo="warden_last_secret_2", flag="warden_sec_asked"},
		{title="'Can the others hear this?'", desc="'The Monk should hear it. The others — you decide.'", karma=8, leadsTo="warden_last_secret_2", flag="warden_sec_asked_others"},
		{title="'Why did the previous holder not write it down?'", desc="'They tried. Every writing attempt failed. The information resisted encoding. I do not know why.'", karma=3, leadsTo="warden_last_secret_2", flag="warden_sec_asked_why_not_written"},
	}
}

step{id="warden_last_secret_2",
	title="The Hidden History of the Collapse",
	desc="The Warden tells you what has been hidden for ten thousand years. It rewrites everything.",
	logTitle="The truth of the Collapse",
	logText="'The Collapse,' the Warden says, 'was not an accident.'"..NL..NL.."You say nothing."..NL..NL.."'The three civilizations who built the Throne did not fail to understand what they were making. They understood completely. They built it knowing exactly what it would require and what would happen if it failed.'"..NL..NL.."'Then why did it fail?'"..NL..NL.."'Because one of the original seven chose to release their thread. Deliberately. With full understanding of the consequences.'"..NL..NL.."'Why?'"..NL..NL.."'Because they found what was in the Abyss. And they believed — correctly, based on the evidence — that the thing being contained in the Abyss was not a danger to be kept away from the world. It was something that had been in the world first, before the three forces differentiated, and was separated from the world when the forces defined themselves.'"..NL..NL.."'They caused the Collapse to try to give it a way back in.'"..NL..NL.."'And?'"..NL..NL.."'They did not succeed. The Collapse disrupted the void buffer enough to create an opening. But the opening was not in the right configuration. The thing in the Abyss is still there.'"..NL..NL.."You sit with this for a long time."..NL..NL.."'What is it?'"..NL..NL.."The Warden says a word that does not translate."..NL..NL.."'The best approximation,' it says, 'is: the fourth force.'",
	nextStep=nil, location="sealed_throne_interior",
	loops={
		{id="l_warden_sec2_cultivate", title="Cultivate through the weight of what you know", desc="The information is not small.", reward="+Qi every 2s", interval=2, onTick=qiLoop(0.48, 2)},
		{id="l_warden_sec2_process", title="Process the implications", desc="Think through every thread of this with the full depth of your cultivation knowledge.", reward="+Insight every 2s (maximum)", interval=2, onTick=function(G,qn,qm) G.insight=math.min((G.insight or 1)+8,G.insightMax or 50) end},
	},
	choices={
		{title="'The fourth force. Not Heaven, not Abyss, not Mortal — something before all three.'",
		 desc="'Before the differentiation,' the Warden says. 'Before the forces became distinct. The state the universe was in before creation had names for itself.'",
		 major=true, karma=8, leadsTo=nil, flag="warden_sec2_fourth_force"},
		{title="'Somebody let go of the rope to help it, and everything came down. We're holding on, and keeping it out. Are we failing it as well?'",
		 desc="The Warden is silent for a very long time. 'That question,' it says finally, 'is the most important question anyone has asked in ten thousand years.'",
		 major=true, karma=15, leadsTo=nil, flag="warden_sec2_deepest_question"},
		{title="Tell the Returned first. They lived in the Abyss. They may have met it.",
		 desc="The Returned: 'I know what you are describing. I called it the Quiet. I thought it was just a name for the deepest part of the Abyss. I was wrong.'",
		 major=true, karma=10, leadsTo=nil, flag="warden_sec2_told_bai_feng"},
		{title="'Does the formation — the council — serve this fourth force? Or does it trap it?'",
		 desc="The Warden looks at the Throne for the first time in months. 'Both. Simultaneously. The formation was designed by people who knew the Quiet existed. They could not agree on the answer to your question. The Throne holds all three positions open.'",
		 major=true, karma=12, leadsTo=nil, flag="warden_sec2_asked_formation_role"},
	}
}

-- ════════════════════════════════════════════════════════════════════════════
-- Export the step table and helper functions
-- ════════════════════════════════════════════════════════════════════════════

XianStory.STEPS = S
XianStory.helpers = {
	isGood = isGood,
	isEvil = isEvil,
	isNeutral = isNeutral,
	realmAtLeast = realmAtLeast,
	atkAtLeast = atkAtLeast,
	hpAtLeast = hpAtLeast,
	hasRareBloodline = hasRareBloodline,
	hasHighBloodline = hasHighBloodline,
	clanName = clanName,
	bloodlineRarity = bloodlineRarity,
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT VIII–XII CONTINUATION
-- ═══════════════════════════════════════════════════════════════════════════
local NL2c = string.char(10)

S.evil_formation_crisis = {
	id="evil_formation_crisis", title="The Formation Fractures",
	desc="Whatever choice was made at the crisis point, the formation responded. Now the consequences arrive.",
	logTitle="After the Formation Crisis",
	logText="The formation stabilises — but differently than before."..NL2c..NL2c.."The thread you surrendered, or restructured, or forced through — it left a scar. The Warden says nothing. The others notice."..NL2c..NL2c.."Bai Feng: 'You made a decision without us.'"..NL2c..NL2c.."'I made the only decision available.'"..NL2c..NL2c.."'That is what everyone says. Every single time.'",
	nextStep="seventh_recruitment", location="sealed_throne_interior",
	loops={{id="l_efc_qi",title="Stabilise your Qi",desc="The crisis cost you. Recover.",reward="+Qi every 4s",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(6,math.floor((G.qiMultiplier or 1)*0.28)),qiNeeded()) end}},
	choices={
		{title="'I would make the same decision again.'",desc="No apology.",major=true,karma=-5,leadsTo="seventh_recruitment",flag="ec_no_apology"},
		{title="Explain what you saw that they did not.",desc="Give them the information.",karma=5,leadsTo="seventh_recruitment",flag="ec_explained"},
		{title="'You are right. I should have waited.'",desc="You admit it.",karma=12,leadsTo="seventh_recruitment",flag="ec_admitted"},
	}
}

S.seventh_recruitment = {
	id="seventh_recruitment", title="The Seventh Joins",
	desc="Whether reluctantly or wholeheartedly — the seventh cultivator agrees.",
	logTitle="The Council of Seven",
	logText="They do not say yes immediately."..NL2c..NL2c.."They say: 'Show me the palace.'"..NL2c..NL2c.."You lead them back. Two days. Silence the entire way."..NL2c..NL2c.."When they see the palace — the gate, the Warden — they stop walking."..NL2c..NL2c.."The Warden: 'The formation was waiting for you. There is a thread here that has had your name on it for ten thousand years.'"..NL2c..NL2c.."The seventh sits in the dirt outside and puts their head in their hands."..NL2c..NL2c.."After a while: 'All right. Show me what to do.'",
	nextStep="council_formation", location="sealed_throne_road",
	loops={{id="l_7th_travel",title="Travel to the palace",desc="Two days with someone who survived the Abyss.",reward="+Qi+Insight every 5s",interval=5,onTick=function() G.qi=math.min((G.qi or 0)+math.max(5,math.floor((G.qiMultiplier or 1)*0.22)),qiNeeded()); G.insight=math.min((G.insight or 1)+2,G.insightMax or 50) end}},
	choices={
		{title="Ask what they found in the Abyss.",desc="Two days is a long time.",karma=3,leadsTo="council_formation",flag="seventh_asked_abyss"},
		{title="Walk in silence. Let them prepare.",desc="Some things need quiet.",karma=5,leadsTo="council_formation",flag="seventh_silent_walk"},
	}
}

S.council_formation = {
	id="council_formation", title="The Council of Seven, Complete",
	desc="Seven cultivators stand in the throne room. The Warden smiles for the first time.",
	logTitle="Seven Threads, One Weave",
	logText="The Warden shows you how the formation works with all seven present."..NL2c..NL2c.."Not rotation — harmony. All seven holding simultaneously, each carrying a fraction, each reinforcing the others."..NL2c..NL2c.."'The original holder carried all of this alone for nine thousand eight hundred years. The weight is not less. It is distributed. That is the difference between one person breaking and seven people enduring.'"..NL2c..NL2c.."One by one until all seven threads are held."..NL2c..NL2c.."'This is what it was supposed to look like,' the Warden says quietly.",
	nextStep="abyss_signal", location="sealed_throne_interior",
	loops={
		{id="l_cf_hold",title="Hold your thread",desc="You are one of seven. The formation breathes around you.",reward="+Massive Qi every 2s",interval=2,onTick=function() G.qi=math.min((G.qi or 0)+math.max(15,math.floor((G.qiMultiplier or 1)*0.55)),qiNeeded()); recalcMult() end},
		{id="l_cf_study",title="Study the weave",desc="How the seven threads interact.",reward="+Insight every 4s",interval=4,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
	},
	choices={
		{title="Ask the Warden what the formation does in practice.",desc="Philosophy is not enough.",karma=3,leadsTo="abyss_signal",flag="cf_asked_function"},
		{title="Ask if the original holder left anything behind.",desc="Nine thousand years. There must be something.",karma=5,leadsTo="abyss_signal",flag="cf_asked_legacy"},
		{title="Suggest a communication protocol for the seven.",desc="Practical.",karma=3,leadsTo="abyss_signal",flag="cf_protocol"},
	}
}

S.abyss_signal = {
	id="abyss_signal", title="The Abyss Responds",
	desc="Three days after the council forms, something changes in the Abyss thread. It is deliberate.",
	logTitle="A Signal from the Abyss",
	logText="You feel it through your thread."..NL2c..NL2c.."Not pressure. Not aggression. A knock on a door."..NL2c..NL2c.."Bai Feng: 'It is communicating deliberately.' She sounds more shaken than you have ever heard her."..NL2c..NL2c.."The Warden: 'It has always known the formation existed. It has been waiting for the formation to be complete enough to receive a signal.'"..NL2c..NL2c.."'Waiting how long?'"..NL2c..NL2c.."'Ten thousand years. Give or take.'",
	nextStep="realm_gate_abyss_commune_3", location="sealed_throne_interior",
	loops={
		{id="l_as_sense",title="Attune to the signal",desc="Understand what it communicates.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
		{id="l_as_hold",title="Hold your thread steady",desc="The signal destabilises untrained cultivators.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(12,math.floor((G.qiMultiplier or 1)*0.45)),qiNeeded()) end},
	},
	choices={
		{title="'Respond. Acknowledge the signal.'",desc="Open the conversation.",major=true,karma=5,leadsTo="realm_gate_abyss_commune_3",flag="abyss_acknowledged"},
		{title="'Do not respond yet. Understand what it wants first.'",desc="Caution.",karma=3,leadsTo="realm_gate_abyss_commune_3",flag="abyss_cautious"},
		{title="Ask the Warden what the Abyss communicated before the Collapse.",desc="Historical context.",karma=5,leadsTo="realm_gate_abyss_commune_3",flag="abyss_historical"},
	}
}

S.realm_gate_abyss_commune_3 = {
	id="realm_gate_abyss_commune_3", title="The Abyss Speaks Clearly",
	desc="The signal resolves. The Abyss has been waiting to say one specific thing.",
	logTitle="What the Abyss Has Been Waiting to Say",
	logText="Three days of attunement before the signal becomes language."..NL2c..NL2c.."The message is simple: 'Something is coming. From outside the three forces. It arrived at the edge of the Abyss forty years ago. We have been holding it back. We cannot hold it indefinitely. We need help.'"..NL2c..NL2c.."Silence in the throne room."..NL2c..NL2c.."'There is a fourth force,' the Hunter says."..NL2c..NL2c.."'There has always been a fourth force,' the Warden says. 'The original formation held four threads. One was sealed after the Collapse. I have been waiting for the right moment. This is the right moment.'",
	nextStep="warden_last_secret_3", location="sealed_throne_interior",
	loops={{id="l_agc3",title="Continue communing",desc="There is more to understand.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end}},
	choices={
		{title="'What is the fourth force?'",desc="The question that rewrites everything.",karma=3,leadsTo="warden_last_secret_3",flag="asked_fourth_force"},
		{title="Ask the Abyss what the fourth force has done so far.",desc="Threat assessment.",karma=3,leadsTo="warden_last_secret_3",flag="asked_fourth_action"},
		{title="Tell all seven immediately — no information asymmetry.",desc="Share everything.",karma=8,leadsTo="warden_last_secret_3",flag="shared_fourth_info"},
	}
}

S.warden_last_secret_3 = {
	id="warden_last_secret_3", title="The Formation of Four",
	desc="The Warden reveals what the fourth force is and why its thread was sealed.",
	logTitle="The Fourth Thread",
	logText="'The fourth force has no name in any surviving language. The civilization before this one called it the Unwritten. It is the principle of change itself — unmeasured, ungoverned.'"..NL2c..NL2c.."'The original formation held four threads. The fourth holder died in the Collapse. The thread was sealed because no one understood it well enough to hold it.'"..NL2c..NL2c.."'The Unwritten has been pushing at the seal for ten thousand years. The Abyss absorbed the overflow. Now the overflow is too large.'"..NL2c..NL2c.."'You need an eighth cultivator,' you say."..NL2c..NL2c.."'Yes. Someone who understands change itself. Not control. Understanding.'",
	nextStep="eighth_search", location="sealed_throne_interior",
	loops={{id="l_wls3",title="Study the fourth thread",desc="Understanding it is the first step.",reward="+Insight every 2s",interval=2,onTick=function() G.insight=math.min((G.insight or 1)+6,G.insightMax or 50) end}},
	choices={
		{title="'I understand change. Let me hold the fourth thread.'",desc="You volunteer.",major=true,karma=10,leadsTo="eighth_search",flag="volunteered_fourth"},
		{title="'The eighth must be someone who survived genuine transformation.'",desc="You define the search.",karma=5,leadsTo="eighth_search",flag="defined_eighth"},
		{title="'How do we open the sealed thread without destabilising the other three?'",desc="Technical first.",karma=3,leadsTo="eighth_search",flag="asked_fourth_method"},
	}
}

S.eighth_search = {
	id="eighth_search", title="The Search for the Eighth",
	desc="Seven cultivators split across the world. Four months.",
	logTitle="What You Are Looking For",
	logText="The Warden gives you a description. Not a name or a face."..NL2c..NL2c.."'Someone who has been fundamentally different people at different points in their life, through no choice of their own. Someone who survived that and is still themselves.'"..NL2c..NL2c.."You think of several people immediately."..NL2c..NL2c.."The seven split up. The search takes four months.",
	nextStep="eighth_found", location="mortal_world",
	loops={
		{id="l_es_search",title="Search the mortal settlements",desc="Looking for someone changed who survived.",reward="+Qi every 6s",interval=6,onTick=function() G.qi=math.min((G.qi or 0)+math.max(4,math.floor((G.qiMultiplier or 1)*0.20)),qiNeeded()) end},
		{id="l_es_cultivate",title="Cultivate while searching",desc="Four months is a long time. Use it.",reward="+Qi every 4s",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(8,math.floor((G.qiMultiplier or 1)*0.30)),qiNeeded()) end},
	},
	choices={
		{title="Search among survivors of sect destruction.",desc="Changed by loss.",karma=3,leadsTo="eighth_found",flag="searched_displaced"},
		{title="Search among cultivators who rejected every path.",desc="Changed by refusal.",karma=5,leadsTo="eighth_found",flag="searched_wanderers"},
		{title="Search where the three forces clash most intensely.",desc="Changed by exposure.",karma=0,leadsTo="eighth_found",flag="searched_boundary"},
	}
}

S.eighth_found = {
	id="eighth_found", title="The Eighth Cultivator",
	desc="You find them. Not who you expected. Exactly who the formation needs.",
	logTitle="Found",
	logText="A market town three days from the nearest sect territory."..NL2c..NL2c.."They sell preserved herbs from a cart. Once a sect elder. Then a farmer. Then a wanderer. Then someone who found a way to be none of those things while remaining completely themselves."..NL2c..NL2c.."They listen without interrupting."..NL2c..NL2c.."'I felt that fourth thread twice in my life. Once when everything I was got destroyed, once when I rebuilt. The feeling was identical.'"..NL2c..NL2c.."'Will you come?'"..NL2c..NL2c.."'I have been waiting for someone to ask the right question,' they say. 'You just did.'",
	nextStep="formation_complete", location="mortal_world",
	loops={},
	choices={
		{title="'What is the right question?'",desc="You have to know.",karma=3,leadsTo="formation_complete",flag="asked_right_question"},
		{title="Leave immediately.",desc="No time to waste.",karma=0,leadsTo="formation_complete",flag="left_immediately"},
		{title="Spend the evening — let them say goodbye to this life.",desc="They are leaving everything.",karma=12,leadsTo="formation_complete",flag="gave_them_time"},
	}
}

S.formation_complete = {
	id="formation_complete", title="The Formation of Eight",
	desc="Eight cultivators. The fourth thread unseals. The Unwritten enters the formation.",
	logTitle="Eight Threads, Complete",
	logText="When the eighth touches the formation, the throne room changes."..NL2c..NL2c.."Not dramatically. It simply becomes more itself."..NL2c..NL2c.."The fourth thread unseal takes six hours."..NL2c..NL2c.."The eighth opens their eyes. Surprised. Then calm. Then something beyond calm."..NL2c..NL2c.."'It was waiting. Not impatiently. Now it can rest.'"..NL2c..NL2c.."The Warden looks at all eight: 'The formation is complete. For the first time in ten thousand years.'",
	nextStep="world_after", location="sealed_throne_interior",
	loops={{id="l_fc_hold",title="Hold the eight-thread formation",desc="Eight cultivators, one weave.",reward="+Massive Qi every 2s",interval=2,onTick=function() G.qi=math.min((G.qi or 0)+math.max(20,math.floor((G.qiMultiplier or 1)*0.65)),qiNeeded()); recalcMult(); recalcHp() end}},
	choices={
		{title="'What happens now?'",desc="The practical question.",karma=3,leadsTo="world_after",flag="fc_asked_now"},
		{title="Stay in silence.",desc="Some moments should just be experienced.",karma=5,leadsTo="world_after",flag="fc_stayed_silent"},
		{title="Ask the Warden what it will do now its purpose is complete.",desc="It has waited ten thousand years.",karma=8,leadsTo="world_after",flag="fc_asked_warden"},
	}
}

S.world_after = {
	id="world_after", title="The World After",
	desc="The formation holds. The Unwritten rests. The world continues.",
	logTitle="What Comes After Everything",
	logText="'Were you lonely? Ten thousand years.'"..NL2c..NL2c.."A long pause. 'Yes. But purpose is not the same as happiness and I never confused the two.'"..NL2c..NL2c.."The eight establish a schedule. A single holder can maintain the formation for days, with seven as backup."..NL2c..NL2c.."You leave the palace for the first time in months."..NL2c..NL2c.."The world looks exactly the same. You know it is not."..NL2c..NL2c.."Eight threads hold three forces in balance and one principle at rest."..NL2c..NL2c.."It is enough. For now, it is enough.",
	nextStep="epilogue", location="mortal_world",
	loops={
		{id="l_wa_cultivate",title="Return to cultivation",desc="There is always more to become.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.35)),qiNeeded()) end},
		{id="l_wa_rest",title="Rest in the world",desc="The formation holds without you today.",reward="+HP every 4s",interval=4,onTick=function() G.hp=math.min((G.hp or 0)+math.max(5,math.floor((G.hpMax or 50)*0.05)),G.hpMax or 50) end},
	},
	choices={
		{title="'We tell people about the formation.'",desc="The world deserves to know.",major=true,karma=8,leadsTo="epilogue",flag="wa_tell_world"},
		{title="'We tell no one.'",desc="Protection through obscurity.",major=true,karma=-5,leadsTo="epilogue",flag="wa_hide_truth"},
		{title="'We tell the sects and temples — they need to find replacements someday.'",desc="Long-term planning.",karma=5,leadsTo="epilogue",flag="wa_told_institutions"},
	}
}

S.epilogue = {
	id="epilogue", title="The Path Continues",
	desc="The main story is complete. Your cultivation continues.",
	logTitle="The Road Continues",
	logText="Xian speaks once more."..NL2c..NL2c.."'You arrived looking for a game. You found a world in need of exactly the kind of person who arrives without a plan and figures it out as they go.'"..NL2c..NL2c.."'Was this arranged?'"..NL2c..NL2c.."'No. I found you. You were appropriate. That is all.'"..NL2c..NL2c.."'Did you know it would work out?'"..NL2c..NL2c.."'No. I hoped. Even gods hope. It is one of the few things we share with mortals.'"..NL2c..NL2c.."It fades."..NL2c..NL2c.."Your cultivation continues. There are more realms. More stages. The formation needs you strong."..NL2c..NL2c.."The road ahead is longer than the road behind."..NL2c..NL2c.."You begin.",
	nextStep=nil, location="mortal_world",
	loops={
		{id="l_ep_cultivate",title="Continue Cultivating",desc="The Sealed Throne is complete. Your cultivation is not.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(12,math.floor((G.qiMultiplier or 1)*0.40)),qiNeeded()) end},
		{id="l_ep_reflect",title="Reflect on the journey",desc="How far from that ordinary afternoon?",reward="+Insight every 5s",interval=5,onTick=function() G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
	},
	choices={
		{title="'Xian — will you watch what comes next?'",desc="A last question.",major=true,karma=5,leadsTo=nil,flag="epilogue_asked_xian"},
		{title="'I choose to remain in this world permanently.'",desc="You stop thinking of it as a game.",major=true,karma=10,leadsTo=nil,flag="epilogue_stayed"},
		{title="'I need to be stronger before anything else.'",desc="Back to cultivation.",karma=3,leadsTo=nil,flag="epilogue_cultivate"},
	}
}

-- Wire dead-end choices to continuation steps
local wireups = {
	{id="evil_crossroads",             target="evil_formation_crisis"},
	{id="good_opens",                  target="world_after"},
	{id="neutral_opens",               target="world_after"},
	{id="realm_gate_abyss_commune_2",  target="realm_gate_abyss_commune_3"},
	{id="seventh_cultivator",          target="seventh_recruitment"},
	{id="warden_last_secret_2",        target="warden_last_secret_3"},
}
for _, w in ipairs(wireups) do
	local step = S[w.id]
	if step then
		for _, ch in ipairs(step.choices or {}) do
			if ch.leadsTo == nil then ch.leadsTo = w.target end
		end
	end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- THE ONGOING WORLD — no endings, only new threads
-- epilogue, good_opens, neutral_opens, evil_crossroads all open outward
-- The story never closes. There is always more road ahead.
-- ═══════════════════════════════════════════════════════════════════════════
local NLx = string.char(10)

-- After epilogue: the ongoing world begins
S.ongoing_world = {
	id="ongoing_world", title="The Road Never Ends",
	desc="Months have passed since the formation was completed. The world has changed in ways both visible and invisible. New problems have emerged — as they always do.",
	logTitle="What Comes Next",
	logText="You thought the Sealed Throne was the end of something."..NLx..NLx.."It was the beginning."..NLx..NLx.."The sects have begun arguing over who should govern access to the palace. The temples have declared the eighth cultivator a saint. Independent cultivators have started gathering at the crossroads waystone, drawn by something they cannot name."..NLx..NLx.."The Warden sends you a message through the formation thread: 'Something new has begun moving in the east. Not the Unwritten. Something smaller. More specific. I do not have a name for it yet.'"..NLx..NLx.."You fold the message and put it in your pocket."..NLx..NLx.."Your cultivation continues. The realms ahead are harder than anything you have faced. The formation needs you stronger. The world needs you present."..NLx..NLx.."The road has not ended. It never does.",
	nextStep="new_threat_emerges", location="mortal_world",
	loops={
		{id="l_ow_cultivate",title="Cultivate — the realms ahead are harder",desc="The formation needs you stronger than you are.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(12,math.floor((G.qiMultiplier or 1)*0.40)),qiNeeded()) end},
		{id="l_ow_investigate",title="Investigate what is moving in the east",desc="The Warden said something new has begun moving.",reward="+Insight every 5s",interval=5,onTick=function() G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end},
		{id="l_ow_network",title="Build your network across the world",desc="You know people. They know people. Information flows.",reward="+SS every 6s",interval=6,onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(3,3+(G.majorRealm or 0)) end},
	},
	choices={
		{title="Go to the east and investigate personally.",desc="You want to see it yourself.",major=true,karma=3,leadsTo="new_threat_emerges",flag="ow_went_east"},
		{title="Send word to the seven. Let them investigate first.",desc="Better information before action.",karma=5,leadsTo="new_threat_emerges",flag="ow_sent_seven"},
		{title="Ask the Warden what it knows so far.",desc="It has been watching longer than anyone.",karma=3,leadsTo="new_threat_emerges",flag="ow_asked_warden"},
		{title="Focus on cultivation. You need to be stronger before anything else.",desc="Power first. Investigation second.",karma=0,leadsTo="new_threat_emerges",flag="ow_cultivate_first"},
	}
}

S.new_threat_emerges = {
	id="new_threat_emerges", title="Something Moves in the East",
	desc="Whatever is moving in the east is not hostile. It is looking for something. That is more unsettling than hostility.",
	logTitle="The Eastern Movement",
	logText="The reports filter in over three weeks."..NLx..NLx.."Spirit beasts migrating west. Sect patrols finding abandoned campsites — not destroyed, just left mid-meal, as if the occupants stood up and walked away without finishing. Three separate villages reporting the same dream on the same night: a door they have never seen before, slightly open, light coming through it."..NLx..NLx.."'It is not the Unwritten,' the Warden confirms through the thread. 'The Unwritten is at rest. This is something that was always here, that we simply could not see before the formation was completed.'"..NLx..NLx.."'What does the formation completing have to do with it?'"..NLx..NLx.."'The formation is a lens,' the Warden says. 'It does not only hold the three forces in balance. It also makes the invisible legible. Things that existed before are now visible to anyone who knows how to look.'",
	nextStep="eastern_investigation",
	location="eastern_territories",
	loops={
		{id="l_nte_travel",title="Travel east and gather information",desc="The picture becomes clearer with each settlement.",reward="+Qi every 4s",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(8,math.floor((G.qiMultiplier or 1)*0.28)),qiNeeded()) end},
		{id="l_nte_cultivate",title="Cultivate while travelling",desc="The eastern Qi field is different. Older.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.35)),qiNeeded()) end},
	},
	choices={
		{title="Follow where the spirit beasts fled from.",desc="Animals know before people do.",karma=3,leadsTo="eastern_investigation",flag="nte_followed_beasts"},
		{title="Visit one of the villages that reported the shared dream.",desc="The dream is the clearest data point.",karma=5,leadsTo="eastern_investigation",flag="nte_visited_village"},
		{title="Find the abandoned campsites and examine them.",desc="Physical evidence is reliable.",karma=2,leadsTo="eastern_investigation",flag="nte_examined_camps"},
	}
}

S.eastern_investigation = {
	id="eastern_investigation", title="The Door in the East",
	desc="You find what is moving. It is not a creature, not a force, not a threat. It is a question the world has been holding for ten thousand years.",
	logTitle="What Was Always Here",
	logText="The door in the dream is real."..NLx..NLx.."You find it in a valley three days east of the nearest settlement. Stone. Ancient. Sealed — but differently from the palace. The palace was sealed from the outside. This door is sealed from the inside."..NLx..NLx.."Something sealed itself in here."..NLx..NLx.."The formation thread hums as you approach. Not alarm. Recognition."..NLx..NLx.."The Warden's voice, distant but clear: 'The original civilization did not only build the Sealed Throne. They built something else — a place to put what they could not balance. What they could not understand. What they could not destroy and refused to release.'"..NLx..NLx.."'What is inside?'"..NLx..NLx.."A pause longer than any the Warden has ever taken."..NLx..NLx.."'The question they never answered,' it says. 'I do not know what that means. I only know that the door has begun to move. Something inside is testing whether it can open.'",
	nextStep=nil, location="eastern_valley",
	loops={
		{id="l_ei_study",title="Study the sealed door",desc="Understanding it is the only responsible first step.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end},
		{id="l_ei_cultivate",title="Cultivate beside the door",desc="Whatever is inside responds to Qi presence.",reward="+Qi every 2s",interval=2,onTick=function() G.qi=math.min((G.qi or 0)+math.max(15,math.floor((G.qiMultiplier or 1)*0.50)),qiNeeded()) end},
		{id="l_ei_guard",title="Stand watch",desc="Someone should be here when it opens.",reward="+Qi+HP every 4s",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(8,math.floor((G.qiMultiplier or 1)*0.30)),qiNeeded()); G.hp=math.min((G.hp or 0)+math.max(5,math.floor((G.hpMax or 50)*0.04)),G.hpMax or 50) end},
	},
	choices={
		{title="Tell the eight. All of them, immediately.",desc="This is not a decision for one person.",major=true,karma=8,leadsTo=nil,flag="ei_told_eight"},
		{title="Try to communicate with whatever is inside.",desc="If it is testing whether it can open, let it know someone is listening.",major=true,karma=5,leadsTo=nil,flag="ei_communicated"},
		{title="Reinforce the seal. Buy time to understand.",desc="Whatever is inside has waited ten thousand years. It can wait longer.",karma=3,leadsTo=nil,flag="ei_reinforced"},
		{title="Continue cultivating. You are not strong enough to handle this yet.",desc="Power first. The door will still be there.",karma=0,leadsTo=nil,flag="ei_power_first"},
	}
}

-- Good path continuation from good_opens
S.good_dialogue_abyss = {
	id="good_dialogue_abyss", title="The Conversation with the Abyss",
	desc="Opening a dialogue with the Abyss. It responds. The conversation is unlike anything the mortal world has had before.",
	logTitle="First Words",
	logText="Bai Feng facilitates."..NLx..NLx.."The Abyss communicates through the formation thread — not in words exactly, but in something that your mind renders as words because that is the only framework it has."..NLx..NLx.."The first thing it says, rendered into language, is: 'We have been waiting for this conversation for a very long time.'"..NLx..NLx.."'How long?' you ask."..NLx..NLx.."'Since the first formation. The original holder never spoke to us. They only held the thread. We respected that. But we had questions.'"..NLx..NLx.."'What questions?'"..NLx..NLx.."A pause that contains multitudes. Then: 'The same questions you have. What is the fourth force. What sealed the door in the east. Why the original civilization chose dissolution over continuation.'"..NLx..NLx.."'You don't know either,' you say."..NLx..NLx.."'No,' the Abyss says. 'That is why we wanted to talk.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_gda_commune",title="Continue the dialogue",desc="The Abyss has been waiting to talk for ten thousand years.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end}},
	choices={
		{title="'What do you know about the eastern door?'",desc="The most important question.",major=true,karma=5,leadsTo="ongoing_world",flag="gda_asked_door"},
		{title="'Why did the original formation not include you as a partner?'",desc="Historical question.",karma=3,leadsTo="ongoing_world",flag="gda_asked_history"},
		{title="Tell the Abyss that there's a fourth thread, and an empty place beside it.",desc="Information exchange.",karma=5,leadsTo="ongoing_world",flag="gda_shared_info"},
	}
}

S.good_collapse_prevention = {
	id="good_collapse_prevention", title="Preventing the Second Collapse",
	desc="The formation is strong but the world is not yet safe. The good path builds the structures that will outlast any single generation of holders.",
	logTitle="Building Something That Lasts",
	logText="You spend three months doing something no cultivator has done before: documenting."..NLx..NLx.."Not just the formation. The history behind it. The Warden's knowledge of the original civilization. The Abyss's perspective on the Collapse. The eighth cultivator's understanding of the Unwritten thread."..NLx..NLx.."You write it all down. You have copies made. You distribute them to the sects, the temples, the independent cultivators."..NLx..NLx.."'Why?' the Sect Heir asks."..NLx..NLx.."'Because we will not live forever,' you say. 'And the formation will need people who understand it long after we are gone. The first civilization collapsed partly because all their knowledge was in one place. One catastrophe and it was gone.'"..NLx..NLx.."'We are distributing the understanding.'"..NLx..NLx.."'Yes.'"..NLx..NLx.."She is quiet for a long time. Then: 'That is the smartest thing anyone has done since we arrived at that waystone.'",
	nextStep="ongoing_world", location="mortal_world",
	loops={{id="l_gcp_document",title="Document and distribute knowledge",desc="The most important cultivation of all.",reward="+Qi+Insight every 5s",interval=5,onTick=function() G.qi=math.min((G.qi or 0)+math.max(6,math.floor((G.qiMultiplier or 1)*0.22)),qiNeeded()); G.insight=math.min((G.insight or 1)+4,G.insightMax or 50) end}},
	choices={
		{title="'Include the eastern door in the documentation.'",desc="Future generations need to know.",major=true,karma=8,leadsTo="ongoing_world",flag="gcp_included_door"},
		{title="'Establish a training program for future formation holders.'",desc="Succession planning.",karma=10,leadsTo="ongoing_world",flag="gcp_training"},
		{title="'Ask the Warden to add its own account.'",desc="Its perspective spans ten thousand years.",karma=5,leadsTo="ongoing_world",flag="gcp_warden_account"},
	}
}

S.good_murals_decode = {
	id="good_murals_decode", title="The Story the Murals Tell",
	desc="You spend weeks decoding the palace murals. What they reveal changes how you understand everything that came before.",
	logTitle="The Mural History",
	logText="The civilization that built the palace did not fall."..NLx..NLx.."They chose."..NLx..NLx.."The murals show it clearly once you know how to read them. A civilization at the height of its power, facing a question it could not answer, making a deliberate decision to dissolve itself into the three forces rather than continue with the question unresolved."..NLx..NLx.."'Why?' you ask the Warden."..NLx..NLx.."'Because the question, if answered wrongly, would have been worse than the dissolution,' it says. 'They did not know if they could answer it correctly. So they chose the safer outcome.'"..NLx..NLx.."'What was the question?'"..NLx..NLx.."The Warden looks at you for a long time."..NLx..NLx.."'The same one that is sealed in the eastern door,' it says. 'They sealed it and dissolved themselves rather than open it. They believed the world was not ready.'"..NLx..NLx.."'Is it ready now?'"..NLx..NLx.."'I do not know,' the Warden says. 'But you are here. That is different from before.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_gmd_study",title="Continue decoding the murals",desc="Each panel reveals more.",reward="+Insight every 2s",interval=2,onTick=function() G.insight=math.min((G.insight or 1)+6,G.insightMax or 50) end}},
	choices={
		{title="'We need to open the eastern door.'",desc="The world is ready. Or it has to be.",major=true,karma=5,leadsTo="ongoing_world",flag="gmd_open_door"},
		{title="'We need more time. More understanding.'",desc="Caution first.",karma=5,leadsTo="ongoing_world",flag="gmd_more_time"},
		{title="'Ask the Warden what it believes.'",desc="It was there.",karma=8,leadsTo="ongoing_world",flag="gmd_asked_warden"},
	}
}

-- Neutral path continuation from neutral_opens
S.neutral_abyss_inquiry = {
	id="neutral_abyss_inquiry", title="Understanding the Abyss Before Acting",
	desc="The neutral path does not rush. Before opening any dialogue with the Abyss, the neutral cultivator builds a framework for understanding what they are communicating with.",
	logTitle="Before the Conversation",
	logText="You spend two months in the palace library before speaking to the Abyss."..NLx..NLx.."Not because you are afraid. Because you believe that understanding the shape of something is more important than the speed of engaging with it."..NLx..NLx.."The Warden helps. It describes what it has observed of the Abyss over ten thousand years — not its nature, which is unknowable, but its behaviour, its patterns, its apparent preferences."..NLx..NLx.."'It has never acted against the mortal world unprovoked,' the Warden says. 'In ten thousand years of watching, not once. It has been pushed against by the mortal world, by the formation, by Heaven — and it has responded proportionally each time.'"..NLx..NLx.."'It is not the threat we assumed.'"..NLx..NLx.."'No,' the Warden says. 'It was never the threat. It was the misunderstood partner.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_nai_research",title="Research the Abyss's behaviour patterns",desc="Ten thousand years of data is in the Warden's memory.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end}},
	choices={
		{title="'Begin the conversation. We know enough.'",desc="You have done the groundwork.",major=true,karma=3,leadsTo="ongoing_world",flag="nai_began_conversation"},
		{title="'Ask the Warden what it wishes it had known earlier.'",desc="Hindsight from ten thousand years.",karma=5,leadsTo="ongoing_world",flag="nai_asked_warden_hindsight"},
		{title="'Document what we have learned before proceeding.'",desc="Future holders will need this.",karma=5,leadsTo="ongoing_world",flag="nai_documented"},
	}
}

S.neutral_collapse_study = {
	id="neutral_collapse_study", title="The Mechanics of the First Collapse",
	desc="Understanding how the first Collapse happened is the most important preventative measure available.",
	logTitle="Why It Happened",
	logText="The Warden's account of the Collapse takes three days to give in full."..NLx..NLx.."The short version: the original holder overextended. Not through weakness — through trying to do too much alone. They saw something going wrong and instead of distributing the response across all four threads, they concentrated force through their own."..NLx..NLx.."'The formation was designed for four people,' the Warden says. 'One person running all four threads simultaneously is like building a bridge for four pillars and then removing three of them. It holds. For a while. Then it does not.'"..NLx..NLx.."'And when it did not hold —'"..NLx..NLx.."'The release of nine thousand years of accumulated balance destroyed the civilization that built it,' the Warden says simply. 'Energy cannot be destroyed. It redistributes. The Collapse was a redistribution event.'"..NLx..NLx.."'Could it happen again?'"..NLx..NLx.."'Yes,' the Warden says. 'But not if you know how it happened. Now you know.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_ncs_study",title="Study the Collapse mechanics",desc="Understanding prevents repetition.",reward="+Insight every 3s",interval=3,onTick=function() G.insight=math.min((G.insight or 1)+5,G.insightMax or 50) end}},
	choices={
		{title="'Build safeguards into the formation against this happening again.'",desc="Structural prevention.",major=true,karma=5,leadsTo="ongoing_world",flag="ncs_built_safeguards"},
		{title="'Everyone who holds a thread has to understand this.'",desc="Distributed knowledge prevents distributed failure.",karma=8,leadsTo="ongoing_world",flag="ncs_educated_eight"},
		{title="'Ask what the eastern door has to do with the Collapse.'",desc="They seem connected.",karma=5,leadsTo="ongoing_world",flag="ncs_asked_door_connection"},
	}
}

S.neutral_warden_knowledge = {
	id="neutral_warden_knowledge", title="Ten Thousand Years of Watching",
	desc="The Warden has observed everything for ten thousand years. Asking what it has learned is the most underused resource available.",
	logTitle="What the Warden Knows",
	logText="You sit with the Warden for an entire week."..NLx..NLx.."Not asking specific questions. Listening."..NLx..NLx.."The Warden speaks slowly and carefully, as if it has been composing this account for years — which, you realize, it probably has. It speaks about the civilizations it watched rise and fall in the silence. The patterns it noticed. The things that consistently preceded collapse and the things that consistently preceded flourishing."..NLx..NLx.."The most consistent predictor of flourishing, the Warden says, is simple: 'When people acknowledge what they do not know and build systems designed to discover it rather than pretend the question does not exist.'"..NLx..NLx.."'And the most consistent predictor of collapse?'"..NLx..NLx.."'The reverse,' it says. 'Certainty about things that are not certain. Acting on that certainty. Refusing to update when the evidence changes.'"..NLx..NLx.."'That seems obvious,' you say."..NLx..NLx.."'Yes,' the Warden says. 'It always does. After.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_nwk_listen",title="Continue listening to the Warden",desc="It has been composing this account for ten thousand years.",reward="+Insight every 2s",interval=2,onTick=function() G.insight=math.min((G.insight or 1)+6,G.insightMax or 50) end}},
	choices={
		{title="'Apply what the Warden described to how we run the formation.'",desc="Immediate implementation.",karma=5,leadsTo="ongoing_world",flag="nwk_applied"},
		{title="'Write it down and distribute it.'",desc="The Warden's knowledge should not be lost.",karma=8,leadsTo="ongoing_world",flag="nwk_written"},
		{title="'Ask what the Warden believes should happen with the eastern door.'",desc="It has been watching it for ten thousand years too.",major=true,karma=5,leadsTo="ongoing_world",flag="nwk_asked_door"},
	}
}

-- Evil path continuation from evil_crossroads
S.evil_aftermath_reckoning = {
	id="evil_aftermath_reckoning", title="The Price of the Decision",
	desc="Whatever was decided at the formation crisis — the price becomes clear over the following weeks. Power has costs. So does restraint.",
	logTitle="What It Cost",
	logText="The formation holds."..NLx..NLx.."It holds the way something holds when it has been stressed past what it was designed for and survived — not comfortably, but stubbornly. There is a scar in the weave. Everyone can feel it."..NLx..NLx.."The Warden says: 'The decision was necessary. The cost was also necessary. They were always going to arrive together.'"..NLx..NLx.."'Can the scar be repaired?'"..NLx..NLx.."'Scars are not damage,' the Warden says. 'They are evidence that damage was survived. The formation does not need to be unmarked. It needs to function.' A pause. 'It functions.'"..NLx..NLx.."You hold your thread of the weave."..NLx..NLx.."The scar is there. You can feel it every time you channel through the formation. A reminder of what the decision cost."..NLx..NLx.."You decide that is not a bad thing to carry.",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_ear_hold",title="Hold your thread — feel the scar",desc="The scar is evidence of survival.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.38)),qiNeeded()) end}},
	choices={
		{title="'Accept the scar and move forward.'",desc="It happened. Now continue.",major=true,karma=3,leadsTo="ongoing_world",flag="ear_accepted_scar"},
		{title="'Study the scar — understand exactly what it means for the formation.'",desc="Knowledge from the cost.",karma=5,leadsTo="ongoing_world",flag="ear_studied_scar"},
		{title="'Apologise to the others. You owe them that.'",desc="A reckoning that does not require you to be destroyed by it.",karma=10,leadsTo="ongoing_world",flag="ear_apologised"},
	}
}

S.evil_formation_power = {
	id="evil_formation_power", title="What the Formation Offers",
	desc="Holding the formation thread reveals something unexpected — not the power you sought, but a different kind. Broader. More complex.",
	logTitle="The Power of the Weave",
	logText="You expected the formation to feel like strength."..NLx..NLx.."It does. But not the way you expected."..NLx..NLx.."It does not feel like having more power than other people. It feels like being embedded in the structure of reality at a level where the distinction between power and responsibility becomes meaningless — they are the same thing at this depth."..NLx..NLx.."You hold a thread that balances forces no individual could face. You are not stronger than those forces. You are the mechanism by which they do not destroy each other."..NLx..NLx.."'Is this what you wanted?' Bai Feng asks. She is watching you."..NLx..NLx.."You think about what you wanted when you first arrived at this world."..NLx..NLx.."'I wanted power without ceiling,' you say."..NLx..NLx.."'And?'"..NLx..NLx.."'There is no ceiling here,' you say. 'There is also no floor. It goes in all directions. I am not sure I had the right framework for what I was asking for.'",
	nextStep="ongoing_world", location="sealed_throne_interior",
	loops={{id="l_efp_hold",title="Hold the formation and feel its depth",desc="Power and responsibility, indistinguishable.",reward="+Massive Qi every 2s",interval=2,onTick=function() G.qi=math.min((G.qi or 0)+math.max(18,math.floor((G.qiMultiplier or 1)*0.55)),qiNeeded()); recalcMult() end}},
	choices={
		{title="'This is better than what I wanted.'",desc="The upgrade was unexpected.",major=true,karma=5,leadsTo="ongoing_world",flag="efp_upgraded"},
		{title="'I need to be stronger before I can fully utilise this.'",desc="Back to cultivation.",karma=0,leadsTo="ongoing_world",flag="efp_cultivate"},
		{title="'Find a way to use the formation's depth to address the eastern door.'",desc="Apply new understanding to the new problem.",major=true,karma=3,leadsTo="ongoing_world",flag="efp_applied_to_door"},
	}
}

S.evil_rival_cultivator = {
	id="evil_rival_cultivator", title="Someone Else Wants the Formation",
	desc="Word has spread further than intended. A powerful cultivator from the far north has arrived at the palace. They do not make their intentions unclear.",
	logTitle="The Rival",
	logText="They arrive unannounced and alone."..NLx..NLx.."Realm eighteen. Maybe nineteen. The formation thread registers them from three days away — the kind of Qi signature that bends the ambient field around it."..NLx..NLx.."They walk to the palace gate and stop. They look at it for a long time."..NLx..NLx.."Then they look at you."..NLx..NLx.."'I heard there are eight people holding a formation that should only take one,' they say. 'I came to offer myself as a replacement.'"..NLx..NLx.."'For whom?'"..NLx..NLx.."'For whoever is weakest,' they say. 'That is the logical place to start.'"..NLx..NLx.."The Hunter is already at your side. The Monk is three steps behind. The Sect Heir has her hand on something that glows faintly at her waist."..NLx..NLx.."The rival cultivator looks at all of them."..NLx..NLx.."'Or,' they say, 'we could have a conversation instead.'",
	nextStep="ongoing_world", location="sealed_throne_gate",
	loops={{id="l_erc_stand",title="Hold your position",desc="You are not moving. Neither are they.",reward="+Qi every 4s",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.35)),qiNeeded()) end}},
	choices={
		{title="'Have the conversation.'",desc="Fighting a realm-eighteen cultivator is not your first choice.",karma=3,leadsTo="ongoing_world",flag="erc_talked"},
		{title="'What do you actually want?'",desc="Skip the theatre.",karma=0,leadsTo="ongoing_world",flag="erc_direct"},
		{title="'There is no weakest link. That is the point of eight.'",desc="Correct their assumption.",major=true,karma=5,leadsTo="ongoing_world",flag="erc_corrected"},
		{title="'We can always use a ninth.'",desc="Unexpected offer.",major=true,karma=3,leadsTo="ongoing_world",flag="erc_offered_ninth"},
	}
}

-- Wire all new steps from the three dead-end groups
local continuations = {
	-- good_opens choices → new good steps
	{from="good_opens", choiceIdx=1, target="good_dialogue_abyss"},
	{from="good_opens", choiceIdx=2, target="good_collapse_prevention"},
	{from="good_opens", choiceIdx=3, target="good_murals_decode"},
	-- neutral_opens choices → new neutral steps
	{from="neutral_opens", choiceIdx=1, target="neutral_abyss_inquiry"},
	{from="neutral_opens", choiceIdx=2, target="neutral_collapse_study"},
	{from="neutral_opens", choiceIdx=3, target="neutral_warden_knowledge"},
	-- evil_crossroads choices → new evil steps
	{from="evil_crossroads", choiceIdx=1, target="evil_aftermath_reckoning"},
	{from="evil_crossroads", choiceIdx=2, target="evil_aftermath_reckoning"},
	{from="evil_crossroads", choiceIdx=3, target="evil_formation_power"},
	{from="evil_crossroads", choiceIdx=4, target="evil_rival_cultivator"},
	-- realm_gate_abyss_commune_2 → realm_gate_abyss_commune_3
	{from="realm_gate_abyss_commune_2", choiceIdx=1, target="realm_gate_abyss_commune_3"},
	{from="realm_gate_abyss_commune_2", choiceIdx=2, target="realm_gate_abyss_commune_3"},
	{from="realm_gate_abyss_commune_2", choiceIdx=3, target="realm_gate_abyss_commune_3"},
	-- seventh_cultivator → seventh_recruitment
	{from="seventh_cultivator", choiceIdx=1, target="seventh_recruitment"},
	{from="seventh_cultivator", choiceIdx=2, target="seventh_recruitment"},
	{from="seventh_cultivator", choiceIdx=3, target="seventh_recruitment"},
	{from="seventh_cultivator", choiceIdx=4, target="seventh_recruitment"},
	{from="seventh_cultivator", choiceIdx=5, target="seventh_recruitment"},
	-- warden_last_secret_2 → warden_last_secret_3
	{from="warden_last_secret_2", choiceIdx=1, target="warden_last_secret_3"},
	{from="warden_last_secret_2", choiceIdx=2, target="warden_last_secret_3"},
	{from="warden_last_secret_2", choiceIdx=3, target="warden_last_secret_3"},
	{from="warden_last_secret_2", choiceIdx=4, target="warden_last_secret_3"},
	-- epilogue → ongoing_world (keep all choices leading forward)
	{from="epilogue", choiceIdx=1, target="ongoing_world"},
	{from="epilogue", choiceIdx=2, target="ongoing_world"},
	{from="epilogue", choiceIdx=3, target="ongoing_world"},
	-- eastern_investigation dead choices → nil (stay open — always more road)
	-- world_after → ongoing_world instead of epilogue
	{from="world_after", nextTarget="ongoing_world"},
}

for _, c in ipairs(continuations) do
	local step = S[c.from]
	if step then
		if c.choiceIdx then
			local ch = (step.choices or {})[c.choiceIdx]
			if ch then ch.leadsTo = c.target end
		elseif c.nextTarget then
			step.nextStep = c.nextTarget
		end
	end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 2 EXPANSION — 7 diverging paths from the crossroads
-- Each path gives different story content, side stories, and physique events
-- All converge back at the main spine eventually
-- ═══════════════════════════════════════════════════════════════════════════
local NL3 = string.char(10)

-- ── PATH 1: THE MERCHANT ROAD ─────────────────────────────────────────────
S.merchant_road = {
	id="merchant_road", title="The Merchant Road",
	desc="You follow a trade route east. Commerce flows here — and so does information.",
	logTitle="The Merchant Road",
	logText="The road is busy. Cultivators, mortals, spirit beast tamers — all moving goods between cities."..NL3..NL3.."A merchant named Bao catches up with you. He has seen three sects rise and fall. He knows things."..NL3..NL3.."'You look like someone running toward something,' he says. 'Or away from it. Either way, the road goes east.'",
	nextStep="merchant_road_encounter",
	location="trade_road", loops={
		{id="l_mr_guard",title="Guard the caravan",desc="Earn coin protecting Bao's goods.",reward="+Spirit Stones every 5s",interval=5,onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(3,3+(G.majorRealm or 0)) end},
		{id="l_mr_cultivate",title="Cultivate while walking",desc="The movement keeps your Qi circulating.",reward="+Qi every 6s",interval=6,onTick=function() G.qi=math.min((G.qi or 0)+math.max(2,math.floor((G.qiMultiplier or 1)*0.15)),qiNeeded()) end},
	},
	choices={
		{title="'What do you know about the sealed places in this region?'",desc="Fish for information.",karma=2,leadsTo="merchant_road_encounter",flag="mr_asked_sealed"},
		{title="Ask about cultivators he has traded with.",desc="Useful intelligence.",karma=1,leadsTo="merchant_road_encounter",flag="mr_asked_cultivators"},
		{title="Offer to work for information, not coin.",desc="Knowledge has value.",karma=5,leadsTo="merchant_road_encounter",flag="mr_offered_trade"},
	}
}

S.merchant_road_encounter = {
	id="merchant_road_encounter", title="The Ambush on the Road",
	desc="Three days in, bandits — cultivators, by the Qi signatures — block the road.",
	logTitle="Cultivator Bandits",
	logText="They step from the trees. Three of them. Low realm, but not desperate — they look like they have done this before."..NL3..NL3.."Bao goes very still. His hand moves toward a concealed token."..NL3..NL3.."'Merchants don't fight,' the lead bandit says. 'But you—' he looks at you. 'I can feel your Qi from here. This will be interesting.'",
	nextStep="merchant_road_resolution",
	location="trade_road", loops={
		{id="l_mre_prepare",title="Assess their strength",desc="Study their Qi before deciding.",reward="+nothing (observation)",interval=3,onTick=function() end},
	},
	choices={
		{title="Step forward and fight.",desc="Direct.",major=true,karma=-5,leadsTo="merchant_road_resolution",flag="mr_fought_bandits"},
		{title="Negotiate — offer them something.",desc="Pragmatic.",karma=2,leadsTo="merchant_road_resolution",flag="mr_negotiated"},
		{title="Drive them off without a full fight.",desc="A show of force.",karma=3,leadsTo="merchant_road_resolution",flag="mr_drove_off"},
		{title="Tell Bao to use whatever he has concealed.",desc="Trust the merchant.",karma=0,leadsTo="merchant_road_resolution",flag="mr_trusted_bao"},
	}
}

S.merchant_road_resolution = {
	id="merchant_road_resolution", title="After the Road",
	desc="The encounter is over. Bao is in your debt.",
	logTitle="The Merchant's Debt",
	logText="Bao watches you afterward for a long time."..NL3..NL3.."'I have met many cultivators,' he says finally. 'Most treat mortals like furniture. You did not.'"..NL3..NL3.."He reaches into his coat and produces a small jade case. Inside it: a cultivation pill of unfamiliar make."..NL3..NL3.."'From a dead alchemist's stock. I never knew what it did. I think you should have it.'"..NL3..NL3.."Whether you fight or negotiate, Bao's network becomes yours to access. Information and coin will come your way.",
	nextStep="crossroads",
	location="trade_road", loops={
		{id="l_mrr_rest",title="Rest and recover",desc="The road takes its toll.",reward="+HP every 5s",interval=5,onTick=function() G.hp=math.min((G.hp or 0)+math.max(3,math.floor((G.hpMax or 50)*0.04)),G.hpMax or 50) end},
	},
	choices={
		{title="Accept the pill.",desc="It fills you with warmth.",major=true,karma=3,leadsTo="crossroads",flag="mr_took_pill"},
		{title="Decline — gifts carry weight.",desc="You do not want to owe.",karma=5,leadsTo="crossroads",flag="mr_declined_pill"},
	}
}

-- ── PATH 2: THE SECT WARS ──────────────────────────────────────────────────
S.sect_war_path = {
	id="sect_war_path", title="The Sect War Zone",
	desc="Two sects are at open war. The border between their territories is a cultivation battlefield.",
	logTitle="The Sect War",
	logText="You smell the Qi discharge before you see the fighters."..NL3..NL3.."Two factions — green and black sashes — are locked in a formation battle across a valley. Corpses on both sides. Neither is winning."..NL3..NL3.."A wounded cultivator from the green faction crawls toward you."..NL3..NL3.."'Help us,' he says. 'Please. They outnumber us.'",
	nextStep="sect_war_choice",
	location="sect_warzone", loops={
		{id="l_swp_qi",title="Absorb the ambient battle Qi",desc="Intense Qi discharge fills the air.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(5,math.floor((G.qiMultiplier or 1)*0.22)),qiNeeded()) end},
	},
	choices={
		{title="Help the green faction.",desc="Defend the weaker side.",major=true,karma=15,leadsTo="sect_war_choice",flag="swp_helped_green"},
		{title="Help the black faction — they look stronger.",desc="Ally with power.",major=true,karma=-12,leadsTo="sect_war_choice",flag="swp_helped_black"},
		{title="Stay out of it entirely.",desc="Not your war.",karma=0,leadsTo="sect_war_choice",flag="swp_stayed_out"},
		{title="Intervene to stop the fighting.",desc="Force a ceasefire.",karma=10,leadsTo="sect_war_choice",flag="swp_stopped_war"},
	}
}

S.sect_war_choice = {
	id="sect_war_choice", title="The War's Aftermath",
	desc="The battle ends. Your choice shaped how.",
	logTitle="After the Sect War",
	logText="The valley goes quiet."..NL3..NL3.."Depending on what you did — or did not do — the survivors look at you differently. Some with gratitude. Some with suspicion. One with recognition: a senior cultivator from neither faction, watching from a ridge."..NL3..NL3.."She descends slowly."..NL3..NL3.."'You are not affiliated,' she says. Not a question."..NL3..NL3.."'I am watching,' she says, 'for someone who doesn't choose based on faction. I think I just found them.'",
	nextStep="sect_war_senior",
	location="sect_warzone", loops={},
	choices={
		{title="Ask who she is.",desc="She smiles.",karma=2,leadsTo="sect_war_senior",flag="swa_asked_who"},
		{title="'What do you want from me?'",desc="Practical.",karma=0,leadsTo="sect_war_senior",flag="swa_asked_want"},
	}
}

S.sect_war_senior = {
	id="sect_war_senior", title="The Senior Cultivator's Offer",
	desc="She is a peak-realm cultivator. She has an offer. It comes with a cost.",
	logTitle="An Offer From the Ridge",
	logText="Her name is Siyan. She holds Realm 8. She was once a sect elder — now she operates alone."..NL3..NL3.."Her offer: she will refine your Qi pathways. Not a technique. Not a pill. A direct intervention that will permanently alter how your body absorbs Qi."..NL3..NL3.."'It is not painless,' she says. 'And once done, it cannot be undone. Your body will never cultivate the same way again.'"..NL3..NL3.."'For better or worse?' you ask."..NL3..NL3.."She tilts her head. 'That depends entirely on you.'",
	nextStep="crossroads",
	location="sect_warzone", loops={},
	choices={
		{title="Accept. Let her refine your pathways.",desc="The pain is real. So is the change.",major=true,karma=5,leadsTo="crossroads",flag="sw_physique_accepted"},
		{title="Decline. You will not let someone rewrite your body.",desc="Your Qi pathways are your own.",karma=3,leadsTo="crossroads",flag="sw_physique_declined"},
		{title="Ask her to show you what she means first.",desc="Informed consent.",karma=8,leadsTo="crossroads",flag="sw_physique_asked"},
	}
}

-- ── PATH 3: THE RUINS SCHOLAR ─────────────────────────────────────────────
S.ruins_scholar_path = {
	id="ruins_scholar_path", title="The Ancient Ruins",
	desc="A city that died a thousand years ago. A scholar who has lived there ever since.",
	logTitle="The Dead City",
	logText="The ruins are bigger than they looked from the outside. Streets. Buildings. A central tower still standing."..NL3..NL3.."And living in the tower: an old man with ink-stained hands and a library that should not exist."..NL3..NL3.."'Finally,' he says when he sees you. 'I was beginning to think no one would come for two hundred years.'",
	nextStep="ruins_scholar_dialogue",
	location="ancient_ruins", loops={
		{id="l_rsp_explore",title="Explore the ruins",desc="The dead city has much to learn from.",reward="+Spirit Stones every 7s",interval=7,onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(5,5+(G.majorRealm or 0)) end},
	},
	choices={
		{title="'Were you expecting me specifically?'",desc="He nods once.",karma=3,leadsTo="ruins_scholar_dialogue",flag="rs_asked_expected"},
		{title="'What is this place?'",desc="He seems pleased by the question.",karma=2,leadsTo="ruins_scholar_dialogue",flag="rs_asked_place"},
		{title="Look around his library without asking permission.",desc="Bold.",karma=-3,leadsTo="ruins_scholar_dialogue",flag="rs_looked_around"},
	}
}

S.ruins_scholar_dialogue = {
	id="ruins_scholar_dialogue", title="The Scholar's Test",
	desc="He does not offer knowledge freely. He tests first.",
	logTitle="A Test of Mind",
	logText="'I have been here four hundred years,' the scholar says. 'I have outlived twelve sects, seven wars, and three eras of cultivation theory.'"..NL3..NL3.."'I remain because I am still studying something.'"..NL3..NL3.."He sets a text in front of you. Old characters. Some you recognise, most you do not."..NL3..NL3.."'Tell me what this says. Not what the words mean. What it is trying to say.'"..NL3..NL3.."This is not a test of knowledge. It is a test of how you approach what you do not know.",
	nextStep="ruins_scholar_result",
	location="ancient_ruins", loops={},
	choices={
		{title="Attempt a literal translation of what you can read.",desc="Honest about your limits.",karma=5,leadsTo="ruins_scholar_result",flag="rs_literal"},
		{title="Describe the feeling the text evokes.",desc="Intuitive approach.",karma=8,leadsTo="ruins_scholar_result",flag="rs_intuitive"},
		{title="'I cannot read this. But I think it is a warning.'",desc="Direct.",karma=6,leadsTo="ruins_scholar_result",flag="rs_warning"},
		{title="Admit you have no idea and say so plainly.",desc="Humility.",karma=10,leadsTo="ruins_scholar_result",flag="rs_humble"},
	}
}

S.ruins_scholar_result = {
	id="ruins_scholar_result", title="What the Scholar Gives",
	desc="He is satisfied with your answer — not because it was right, but because it was honest.",
	logTitle="The Scholar's Gift",
	logText="He takes the text back."..NL3..NL3.."'Good,' he says. 'The ones who pretend to understand always fail. The ones who pretend not to care fail worse.'"..NL3..NL3.."He gives you access to his library. Three days of unrestricted reading. You cannot take anything physical — but what you read stays with you."..NL3..NL3.."On the third day he asks: 'What did you find that you were not looking for?'"..NL3..NL3.."Whatever you answer — he listens. Then he says: 'Go to the crossroads. What you need next is there.'",
	nextStep="crossroads",
	location="ancient_ruins", loops={
		{id="l_rsr_study",title="Study the scholar's library",desc="Ancient cultivation theory unavailable elsewhere.",reward="+Spirit Stones every 4s",interval=4,onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(8,8+(G.majorRealm or 0)) end},
	},
	choices={
		{title="'A technique for a body I cannot use yet.'",desc="Honest.",karma=5,leadsTo="crossroads",flag="rs_found_technique"},
		{title="'A record of someone who tried what I am trying, and failed.'",desc="Sobering.",karma=3,leadsTo="crossroads",flag="rs_found_warning"},
		{title="'Something about the structure of the world that I am not sure I should know.'",desc="Destabilising.",karma=8,leadsTo="crossroads",flag="rs_found_secret"},
	}
}

-- ── PATH 4: THE CURSED VILLAGE ────────────────────────────────────────────
S.cursed_village_path = {
	id="cursed_village_path", title="The Cursed Village",
	desc="A village where no one has left in forty years. They say a spirit has claimed it.",
	logTitle="The Village of Still Air",
	logText="The village looks normal from the road. Then you notice: no sound. No birds. No wind."..NL3..NL3.."The people inside move. They eat, they work. But their eyes do not track anything."..NL3..NL3.."A child tugs your sleeve."..NL3..NL3.."'You can see us,' she says. Her voice is wrong — it sounds like two people speaking at the same time.",
	nextStep="cursed_village_investigation",
	location="cursed_village", loops={
		{id="l_cvp_qi",title="Resist the spirit pressure",desc="Something here presses against your Qi core.",reward="+Qi every 4s (resisting)",interval=4,onTick=function() G.qi=math.min((G.qi or 0)+math.max(3,math.floor((G.qiMultiplier or 1)*0.18)),qiNeeded()); G.karma=math.clamp((G.karma or 0)-0.02,-250,250) end},
	},
	choices={
		{title="Speak to the child.",desc="She seems to be the only one who sees you.",karma=3,leadsTo="cursed_village_investigation",flag="cv_spoke_child"},
		{title="Look for the spirit's anchor point.",desc="All curses have a source.",karma=0,leadsTo="cursed_village_investigation",flag="cv_sought_anchor"},
		{title="Leave immediately.",desc="This place is wrong.",karma=5,leadsTo="crossroads",flag="cv_left"},
	}
}

S.cursed_village_investigation = {
	id="cursed_village_investigation", title="The Spirit's Bargain",
	desc="The spirit reveals itself. It is old, and it is tired, and it has a condition.",
	logTitle="The Bound Spirit",
	logText="The spirit is not malicious. It is ancient and it was bound here — not by choice — forty years ago by a sect that no longer exists."..NL3..NL3.."It has kept the village in a suspended state to prevent them from aging and dying while it waited for someone with the cultivation to break the seal."..NL3..NL3.."'I cannot break it from inside,' it says. 'And I cannot leave the children. I have been here a very long time.'",
	nextStep="cursed_village_resolution",
	location="cursed_village", loops={},
	choices={
		{title="Attempt to break the seal.",desc="You are not sure you can. You try anyway.",major=true,karma=20,leadsTo="cursed_village_resolution",flag="cv_broke_seal"},
		{title="'What will happen to the village if I break it?'",desc="You want to know the consequences.",karma=8,leadsTo="cursed_village_resolution",flag="cv_asked_consequences"},
		{title="'What were you, before?'",desc="You ask about the spirit itself.",karma=5,leadsTo="cursed_village_resolution",flag="cv_asked_spirit"},
		{title="'I cannot break this. I am not strong enough yet.'",desc="Honest about your limits.",karma=3,leadsTo="cursed_village_resolution",flag="cv_admitted_limits"},
	}
}

S.cursed_village_resolution = {
	id="cursed_village_resolution", title="What the Village Becomes",
	desc="Whether you succeed or fail, something has changed here. In you too.",
	logTitle="The Village After",
	logText="If you broke the seal: the village wakes. Forty years returns to them at once. The child thanks you and then does not speak again for a very long time."..NL3..NL3.."If you could not: you sit with the spirit and tell it what the world is like now. It listens. When you leave, the village is still frozen — but the spirit looks different. Less alone."..NL3..NL3.."Either way: the experience leaves something in your Qi core. Something heavier than what you carried in."..NL3..NL3.."Good heavy or bad heavy — you cannot quite tell.",
	nextStep="crossroads",
	location="cursed_village", loops={},
	choices={
		{title="'It was worth it, whatever it cost.'",desc="You do not regret it.",major=true,karma=10,leadsTo="crossroads",flag="cv_no_regret"},
		{title="'I am not sure I should have come here.'",desc="Doubt.",karma=2,leadsTo="crossroads",flag="cv_doubt"},
		{title="'I will come back when I am strong enough.'",desc="A promise.",karma=12,leadsTo="crossroads",flag="cv_promise_return"},
	}
}

-- ── PATH 5: THE PEAK ASCETIC ──────────────────────────────────────────────
S.peak_ascetic_path = {
	id="peak_ascetic_path", title="The Peak Ascetic",
	desc="A cultivator has been sitting on a mountain peak for fifty years without moving.",
	logTitle="The Unmoving Cultivator",
	logText="You find him by accident. He is at the summit of a peak so cold that clouds form below it."..NL3..NL3.."He is sitting. He has clearly been sitting for decades — snow and ice have formed around him like natural growth."..NL3..NL3.."His eyes are open. He is not dead."..NL3..NL3.."He speaks without moving. 'You climbed this mountain,' he says. 'Why?'",
	nextStep="peak_ascetic_dialogue",
	location="cold_peak", loops={
		{id="l_pap_qi",title="Cultivate in the peak Qi field",desc="The altitude creates exceptional Qi density.",reward="+Qi every 3s",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(6,math.floor((G.qiMultiplier or 1)*0.28)),qiNeeded()) end},
	},
	choices={
		{title="'I did not know you were here. I was just climbing.'",desc="Honest.",karma=5,leadsTo="peak_ascetic_dialogue",flag="pa_honest_climb"},
		{title="'I heard there was a powerful cultivator here.'",desc="Also honest.",karma=3,leadsTo="peak_ascetic_dialogue",flag="pa_seeking_power"},
		{title="'I am not sure. I just felt like going up.'",desc="Truest answer.",karma=8,leadsTo="peak_ascetic_dialogue",flag="pa_truest"},
	}
}

S.peak_ascetic_dialogue = {
	id="peak_ascetic_dialogue", title="Fifty Years of Stillness",
	desc="He has been thinking for fifty years. He has things to say.",
	logTitle="What Fifty Years Teaches",
	logText="'I have been here since I reached what my sect called the peak of cultivation theory. They said I had mastered it.'"..NL3..NL3.."'I came up here to test whether mastery felt different from ignorance at the limit.'"..NL3..NL3.."'I have been considering that question for fifty years.'"..NL3..NL3.."'My conclusion: mastery and ignorance feel identical at the frontier. What differs is what you do when you realise this.'"..NL3..NL3.."He looks at you for the first time."..NL3..NL3.."'You still have most of your journey ahead. I have a technique I will never use. It requires movement.'",
	nextStep="peak_ascetic_gift",
	location="cold_peak", loops={},
	choices={
		{title="'What does the technique do?'",desc="Practical.",karma=2,leadsTo="peak_ascetic_gift",flag="pa_asked_technique"},
		{title="'Why are you still here if you have concluded?'",desc="The real question.",karma=8,leadsTo="peak_ascetic_gift",flag="pa_asked_why"},
		{title="Sit down next to him and wait.",desc="You take the hint.",karma=10,leadsTo="peak_ascetic_gift",flag="pa_sat_down"},
	}
}

S.peak_ascetic_gift = {
	id="peak_ascetic_gift", title="The Ascetic's Technique",
	desc="He teaches you something. It takes three hours. It changes how your Qi moves permanently.",
	logTitle="The Moving Technique",
	logText="He stands for the first time in fifty years. Ice falls from him in sheets."..NL3..NL3.."He shows you a form. Twelve movements. Simple-looking, devastating in practice."..NL3..NL3.."'This technique realigns your Qi pathways toward constant motion. You will cultivate faster while moving. You will cultivate slower while still.'"..NL3..NL3.."'It is the opposite of how I cultivate. I should not have it.'"..NL3..NL3.."After he finishes teaching you, he sits back down."..NL3..NL3.."'Go,' he says. 'I have more to think about.'",
	nextStep="crossroads",
	location="cold_peak", loops={},
	choices={
		{title="Accept the technique fully.",desc="Your Qi pathways shift.",major=true,karma=5,leadsTo="crossroads",flag="pa_technique_accepted"},
		{title="Learn it partially — keep your current structure.",desc="Balance.",karma=3,leadsTo="crossroads",flag="pa_technique_partial"},
	}
}

-- ── PATH 6: THE DEMON MARKET ──────────────────────────────────────────────
S.demon_market_path = {
	id="demon_market_path", title="The Demon Market",
	desc="An underground market where demon cultivators trade. You are clearly not supposed to be here.",
	logTitle="The Underground Market",
	logText="You find it by following a smell of burned Qi and something older."..NL3..NL3.."The market is below the ground in a natural cave system. Torches burn with red fire. The sellers are cultivation types you have read about and not met: demon-path practitioners, void cultivators, a few who seem to be more spirit than human."..NL3..NL3.."They notice you immediately."..NL3..NL3.."'Human. Pure cultivation. Interesting.' A vendor with black eyes tilts his head. 'Are you lost or brave?'",
	nextStep="demon_market_interaction",
	location="demon_market", loops={
		{id="l_dmp_dark_qi",title="Absorb demon market ambient Qi",desc="Dark Qi permeates the air here. Rich and dangerous.",reward="+Qi every 3s -Karma",interval=3,onTick=function() G.qi=math.min((G.qi or 0)+math.max(8,math.floor((G.qiMultiplier or 1)*0.32)),qiNeeded()); G.karma=math.clamp((G.karma or 0)-0.15,-250,250) end},
	},
	choices={
		{title="'Brave. What are you selling?'",desc="Direct.",karma=-5,leadsTo="demon_market_interaction",flag="dm_brave"},
		{title="'Both. What would you recommend to someone lost?'",desc="Clever.",karma=2,leadsTo="demon_market_interaction",flag="dm_clever"},
		{title="Look around without engaging them directly.",desc="Observe first.",karma=0,leadsTo="demon_market_interaction",flag="dm_observed"},
	}
}

S.demon_market_interaction = {
	id="demon_market_interaction", title="What the Market Sells",
	desc="The market sells things that cannot be found aboveground. Some of them are worth having. Some of them are not worth the price.",
	logTitle="The Market's Wares",
	logText="Among the goods: forbidden techniques, sealed demons-in-jars, cultivation aids derived from things you would rather not ask about."..NL3..NL3.."And one item that the vendor seems particularly interested in selling you: a physique modification sealed in a small obsidian case."..NL3..NL3.."'Demon Core Seed,' he says. 'Planted in your Qi core. It grows. Changes how you absorb Qi — massive advantage in dark Qi environments, significant disadvantage in light cultivation grounds.'"..NL3..NL3.."'The price is karma. Not coin. Karma.'",
	nextStep="demon_market_result",
	location="demon_market", loops={},
	choices={
		{title="Swallow the seed, and be a slightly worse person.",desc="You were listening to the second bit. You do it anyway.",major=true,karma=-25,leadsTo="demon_market_result",flag="dm_bought_seed"},
		{title="Shut the box, and give it him back.",desc="\"Very wise,\" he says. He doesn't seem at all put out. You'd have liked it better if he had.",karma=0,leadsTo="demon_market_result",flag="dm_declined_seed"},
		{title="Palm the seed, and hand him back an empty box.",desc="He doesn't open it. He weighs it in his hand, and looks at you, and puts it on the shelf. All the way to the stairs you can feel the thing knocking about in your sleeve. By the top step there's a hole in the sleeve, and nothing in it.",major=true,karma=-20,leadsTo="demon_market_result",flag="dm_stole_seed"},
		{title="Turn round, and go straight back up the stairs.",desc="You don't run. You take them two at a time, that's all, and you don't touch the wall.",karma=8,leadsTo="crossroads",flag="dm_left"},
	}
}

S.demon_market_result = {
	id="demon_market_result", title="Leaving the Market",
	desc="You exit carrying more than you entered with — or nothing, or a secret.",
	logTitle="What You Carry Out",
	logText="The market lets you leave. They always let people leave — because what they sell follows you."..NL3..NL3.."If you bought the seed: you feel it already, a warmth in your core that does not belong to your cultivation path. It will grow."..NL3..NL3.."If you declined: the vendor gave you a card anyway. 'For next time,' he said. 'There is always a next time.'"..NL3..NL3.."The crossroads is three hours west. The road back to the normal world is longer than it was going in.",
	nextStep="crossroads",
	location="demon_market", loops={},
	choices={
		{title="Say it to the well: \"That was the best thing I've ever done, or the worst.\"",desc="The well doesn't say which. It says WORST, a bit, but that's only the echo.",karma=0,leadsTo="crossroads",flag="dm_honest_exit"},
		{title="Drop the card down the well, and go",desc="You don't hear it land. When you put your hand in your pocket, an hour later, it's there.",karma=5,leadsTo="crossroads",flag="dm_regret"},
	}
}

-- ── PATH 7: THE FALLING CITY ──────────────────────────────────────────────
S.falling_city_path = {
	id="falling_city_path", title="The Falling City",
	desc="A cultivator city is being evacuated. Something is wrong with its formation core.",
	logTitle="The Falling City",
	logText="The city is elevated — suspended by a Qi formation three hundred years old."..NL3..NL3.."The formation is failing."..NL3..NL3.."Cultivators are evacuating the mortal population by hand — flight, spatial techniques, sheer determination. It is not enough. There are too many people."..NL3..NL3.."A senior cultivator lands in front of you, out of breath. 'Can you fly?' she asks. No greeting.",
	nextStep="falling_city_action",
	location="falling_city", loops={
		{id="l_fcp_carry",title="Help evacuate mortals",desc="Carry who you can.",reward="+Karma every 4s",interval=4,onTick=function() G.karma=math.clamp((G.karma or 0)+0.5,-250,250) end},
	},
	choices={
		{title="'No. But I can help from the ground.'",desc="Honest, useful.",karma=12,leadsTo="falling_city_action",flag="fc_ground_help"},
		{title="'Yes.' — even if this is a stretch of the truth.",desc="You will figure it out.",karma=5,leadsTo="falling_city_action",flag="fc_yes_fly"},
		{title="'What do you need?'",desc="Practical.",karma=8,leadsTo="falling_city_action",flag="fc_asked_need"},
	}
}

S.falling_city_action = {
	id="falling_city_action", title="The Formation Core",
	desc="Someone needs to reach the formation core and stabilise it long enough for everyone to get out.",
	logTitle="Into the Core",
	logText="The core is at the city's centre, three levels underground. The Qi feedback is intense enough to damage untrained cultivators."..NL3..NL3.."The senior cultivator — her name is Yue — cannot go. She is coordinating the evacuation and her Qi signature is the only thing keeping two evacuation paths open."..NL3..NL3.."'Someone small,' she says. 'Someone whose Qi signature doesn't match the formation's existing resonance. A stranger. That means you.'"..NL3..NL3.."She looks you directly in the eye. 'It is not safe. I will not lie to you about that.'",
	nextStep="falling_city_resolution",
	location="falling_city", loops={
		{id="l_fca_stabilise",title="Stabilise the formation core",desc="Hold the core while the city empties.",reward="+Qi every 2s (at cost)",interval=2,onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.40)),qiNeeded()); G.hp=math.max(1,(G.hp or 50)-2) end},
	},
	choices={
		{title="Go to the formation core.",desc="Without hesitation.",major=true,karma=25,leadsTo="falling_city_resolution",flag="fc_went_core"},
		{title="Go to the core but ask Yue to have someone ready to pull you out.",desc="Practical courage.",major=true,karma=18,leadsTo="falling_city_resolution",flag="fc_went_with_backup"},
		{title="Tell her you cannot — be honest about your limits.",desc="They need someone stronger.",karma=10,leadsTo="falling_city_resolution",flag="fc_admitted_limits"},
	}
}

S.falling_city_resolution = {
	id="falling_city_resolution", title="After the City",
	desc="The city held. Not because of the formation — because of the people who held it.",
	logTitle="What the City Costs",
	logText="If you went to the core: the feedback is significant. Your Qi pathways are scorched in places. They will heal, but they will heal differently."..NL3..NL3.."Yue finds you afterward. She does not apologise for asking. She says: 'I will remember this.'"..NL3..NL3.."She gives you her contact seal before leaving with the evacuation. 'If you need a reference with any upper-tier sect, use this. They will listen.'"..NL3..NL3.."If you did not go: the city still stands — another cultivator found a way. But Yue's seal goes to them instead. You watch from the edge of the evacuation.",
	nextStep="crossroads",
	location="falling_city", loops={},
	choices={
		{title="'I would do it again.'",desc="No regret.",karma=8,leadsTo="crossroads",flag="fc_no_regret"},
		{title="'I need to rest.'",desc="Your body agrees.",karma=2,leadsTo="crossroads",flag="fc_needs_rest"},
	}
}

-- ── ACT 3 EXPANSION — 4 more convergence nodes at the crossroads ──────────
-- These play out between crossroads_meeting and throne_road_decision,
-- giving players more interaction before committing to the palace

S.crossroads_investigation = {
	id="crossroads_investigation", title="Investigating the Waystone",
	desc="Before anything else — the waystone itself deserves investigation. The carving is too deliberate to be random.",
	logTitle="The Carved Warning",
	logText="'Turn back. The Throne remembers everyone who came before you.'"..NL3..NL3.."The Monk kneels and runs his fingers along the base of the stone."..NL3..NL3.."'There are more inscriptions,' he says. 'Much older. These are not cultivation script. I do not recognise the language.'"..NL3..NL3.."The Hunter circles the stone. 'There are tracks. Someone stood here recently — within the last month. Different boots from different directions. Multiple people, multiple times. This stone is a meeting point.'"..NL3..NL3.."The Sect Heir has gone very still. She is looking at something on the stone that the others have not noticed yet.",
	nextStep="crossroads_heir_revelation",
	location="shattered_waystone", loops={
		{id="l_ci_study",title="Study the old inscriptions",desc="Pre-cultivation language from before the Collapse.",reward="+Spirit Stones every 6s",interval=6,onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(5,5+(G.majorRealm or 0)) end},
	},
	choices={
		{title="'What do you see?' — ask the Sect Heir directly.",karma=3,desc="She knows something.",leadsTo="crossroads_heir_revelation",flag="ci_asked_heir"},
		{title="Study the inscriptions yourself.",karma=2,desc="You may see what the others miss.",leadsTo="crossroads_heir_revelation",flag="ci_studied_self"},
		{title="Follow one set of tracks.",karma=0,desc="Where do they lead?",leadsTo="crossroads_heir_revelation",flag="ci_followed_tracks"},
	}
}

S.crossroads_heir_revelation = {
	id="crossroads_heir_revelation", title="The Sect Heir's Recognition",
	desc="Bai Feng recognises the inscription. She should not be able to.",
	logTitle="What Bai Feng Knows",
	logText="'My sect,' she says. 'My sect's founding symbol. Here. On a stone that predates cultivation records by two thousand years.'"..NL3..NL3.."The others look at her."..NL3..NL3.."'That is impossible,' the Monk says."..NL3..NL3.."'Yes,' she agrees. She does not sound surprised. She sounds like someone who has just had a suspicion confirmed."..NL3..NL3.."'My sect was not founded. It was remembered. That has always been the official history — just dismissed as poetry. It may not be poetry.'"..NL3..NL3.."She looks at you. 'I think you need to know this. Whatever is at the end of this road — my sect has been here before.'",
	nextStep="crossroads_the_night",
	location="shattered_waystone", loops={},
	choices={
		{title="'Does this change what we are doing?'",karma=3,desc="Practical concern.",leadsTo="crossroads_the_night",flag="chr_asked_change"},
		{title="'What does your sect remember about the Throne?'",karma=5,desc="This is critical.",leadsTo="crossroads_the_night",flag="chr_asked_memory"},
		{title="'You knew something when you arrived here. Didn't you?'",karma=2,desc="You noticed.",leadsTo="crossroads_the_night",flag="chr_confronted"},
	}
}

S.crossroads_the_night = {
	id="crossroads_the_night", title="The Night at the Crossroads",
	desc="You make camp. Four cultivators around a fire. They talk. This is important.",
	logTitle="Around the Fire",
	logText="The night is long. The fire is small. You learn more about the three of them in this one night than you have in all the time since the waystone."..NL3..NL3.."The Monk's name is Shan. He left his temple eighteen months ago after finding something in the library that his masters told him to ignore. He has not stopped walking since."..NL3..NL3.."The Hunter's name is Riv. She tracked beasts for a living, then stopped when she realised the beasts were fleeing something specific. She has been following the direction of their flight ever since."..NL3..NL3.."The Sect Heir's name — the name she uses — is Bai Feng. She does not discuss the other name."..NL3..NL3.."By the time the fire dies down, four things are clear: you are all going to the same place. None of you fully chose to come here. All of you are going anyway.",
	nextStep="crossroads_morning_decision",
	location="shattered_waystone", loops={},
	choices={
		{title="Tell them something true about why you are here.",karma=10,desc="Reciprocity.",major=true,leadsTo="crossroads_morning_decision",flag="ctn_told_truth"},
		{title="Listen more than you speak.",karma=5,desc="You learn more that way.",leadsTo="crossroads_morning_decision",flag="ctn_listened"},
		{title="Tell them what you think they want to hear.",karma=-5,desc="Easier than the truth.",leadsTo="crossroads_morning_decision",flag="ctn_deflected"},
	}
}

S.crossroads_morning_decision = {
	id="crossroads_morning_decision", title="The Morning Decision",
	desc="Dawn. The crossroads is exactly as it was. The four of you are different.",
	logTitle="What Morning Brings",
	logText="When light comes, no one speaks for a while."..NL3..NL3.."Then Shan says: 'Three paths from this stone. One leads toward the Throne. I can feel it even from here.'"..NL3..NL3.."Riv looks at you. Not at the others. At you. 'You decide,' she says. 'We will follow.'",
	nextStep="crossroads_meeting",
	location="shattered_waystone", loops={},
	choices={
		{title="'We go together. Whatever is there, we face it together.'",karma=12,desc="Leadership.",major=true,leadsTo="crossroads_meeting",flag="cmd_together"},
		{title="'We go. We stay together as long as we can.'",karma=8,desc="Honest qualification.",leadsTo="crossroads_meeting",flag="cmd_honest_together"},
		{title="'I go first. You follow when you're ready.'",karma=2,desc="Independence.",leadsTo="crossroads_meeting",flag="cmd_go_first"},
	}
}

-- ── PHYSIQUE EVENTS — story branches giving permanent buffs/debuffs ────────
-- These are referenced by flag from multiple story branches

-- PHYSIQUE: All-Element Channeling (positive — from ruins scholar path)
S.physique_all_element = {
	id="physique_all_element", title="The All-Element Channeling Physique",
	desc="Something in the scholar's library triggered a restructuring of your Qi pathways. Your body can now channel all element types without resistance.",
	logTitle="A Rare Physique Awakens",
	logText="It happens on the third day in the library."..NL3..NL3.."A technique you are reading — written in an element script you should not be able to process — begins to make sense. Not just sense. It begins to feel obvious."..NL3..NL3.."Your Qi pathways restructure themselves over six hours. Painlessly. Completely."..NL3..NL3.."When it is done, you can feel every element type in the area. Fire from the scholar's torch. Earth from the ruins. Water from an underground stream. Air. Void. All of them."..NL3..NL3.."The scholar watches this happen with an expression that is not surprise."..NL3..NL3.."'I thought that text might do that,' he says. 'I was not sure. It has been in the library for four hundred years.'",
	nextStep="ruins_scholar_result",
	location="ancient_ruins", loops={},
	choices={
		{title="'Did you know this would happen?'",karma=5,desc="He hesitates before answering.",leadsTo="ruins_scholar_result",flag="pae_asked"},
		{title="Sit with the change before speaking.",karma=8,desc="Let it settle.",leadsTo="ruins_scholar_result",flag="pae_sat"},
	}
}

-- PHYSIQUE: Demon Core Integration (from demon market path)
S.physique_demon_core = {
	id="physique_demon_core", title="The Demon Core Takes Root",
	desc="The seed planted in your Qi core has integrated. Your cultivation speed in dark environments is extraordinary. Your sensitivity to light cultivation grounds is real.",
	logTitle="The Core Changes",
	logText="Three days after leaving the market, you wake up and your Qi is different."..NL3..NL3.."It moves faster — specifically at night, specifically in areas of dark Qi. During the day, in pure environments, it moves slower than before."..NL3..NL3.."The change is significant. You run calculations. In optimal dark conditions: your cultivation speed is tripled. In optimal light conditions: your cultivation speed is halved."..NL3..NL3.."The vendor's words: 'For better or worse depends entirely on you.'"..NL3..NL3.."He was right.",
	nextStep="demon_market_result",
	location="demon_market", loops={},
	choices={
		{title="Let it stay.",karma=-3,desc="You breathe out, and it breathes in. You'll do your training after dark from now on, and keep away from bells.",major=true,leadsTo="demon_market_result",flag="pdc_accepted"},
		{title="Cough it up, quickly.",desc="It does bite. You get most of it out, into a bucket that he seems to keep for that. The root doesn't come.",karma=2,leadsTo="demon_market_result",flag="pdc_rejected"},
	}
}

-- PHYSIQUE: Scorched Pathways (negative — from falling city)
S.physique_scorched = {
	id="physique_scorched", title="Scorched Qi Pathways",
	desc="The formation feedback scorched your Qi pathways. They healed — but in a pattern that is not how you cultivated before.",
	logTitle="The Cost of the Core",
	logText="Three days after the city, you notice: your cultivation speed is lower. Specifically: techniques that used to flow naturally now require conscious effort."..NL3..NL3.."A sect physician examines you. 'Formation feedback,' she says. 'At your level, exposure to that class of formation core creates Qi pathway scar tissue. It doesn't prevent cultivation. It slows certain types of flow.'"..NL3..NL3.."'Will it heal?' you ask."..NL3..NL3.."'It already healed,' she says. 'This is what healed looks like.'"..NL3..NL3.."A pause."..NL3..NL3.."'The scarring also redirected some pathways that were previously unused. You may find you have access to approaches that were previously unavailable. The scar changed the map, not just the road.'",
	nextStep="crossroads",
	location="falling_city", loops={},
	choices={
		{title="'I will adapt.'",karma=5,desc="No self-pity.",leadsTo="crossroads",flag="ps_adapt"},
		{title="'Is there anything that can help the flow?'",karma=3,desc="Looking for solutions.",leadsTo="crossroads",flag="ps_asked_help"},
	}
}

-- Wire Act 2 paths from enter_world variant
-- These 7 paths are added as VARIANTS accessible from enter_world
-- The existing VARIANTS.none entries already cover some — extend them
local existing_none = S.enter_world -- actually variants live outside S, but wire via crossroads
-- Wire physique events to their story paths
if S.ruins_scholar_result then
	for _, ch in ipairs(S.ruins_scholar_result.choices or {}) do
		if ch.flag == "rs_found_technique" then ch.leadsTo = "physique_all_element" end
	end
end
if S.demon_market_interaction then
	for _, ch in ipairs(S.demon_market_interaction.choices or {}) do
		if ch.flag == "dm_bought_seed" then ch.leadsTo = "physique_demon_core" end
	end
end
if S.falling_city_action then
	for _, ch in ipairs(S.falling_city_action.choices or {}) do
		if ch.flag == "fc_went_core" then ch.leadsTo = "physique_scorched" end
	end
end
-- Wire sect_war physique choice
if S.sect_war_senior then
	for _, ch in ipairs(S.sect_war_senior.choices or {}) do
		if ch.flag == "sw_physique_accepted" then
			-- Grant a random positive or negative physique change
			ch.leadsTo = "crossroads"  -- will be expanded later
		end
	end
end
-- Wire crossroads investigation into Act 3
if S.crossroads_meeting then
	-- Add investigation as pre-step to crossroads meeting
	S.crossroads.nextStep = "crossroads_investigation"
end

-- Also remove the old wireup from earlier that pointed world_after → epilogue
-- (already overridden above via continuations table)

return XianStory
