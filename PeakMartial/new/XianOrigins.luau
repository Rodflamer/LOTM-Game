-- XianOrigins v1 (v20): there is no main story. Each path wakes somewhere of its own after the White Room and lives a
-- story that fits it, with its own sagas and its OWN ENDINGS. Every ending is a true ending. Origins also open into the
-- older roads (the Three Winds, the Throne, Ironveil, the ravine...) at different doors, so lives diverge from chapter one.
--   demon  -> The Red Lantern      (wakes as the god a cult summoned)
--   beast  -> The Grey Moon        (wakes as a moon-marked spirit wolf cub)
--   human  -> The Azure Bell       (wakes as the lowest servant of a righteous sect)
--   hybrid -> The Twofold Seal     (wakes caged by halfblood hunters, two bloods at war)
--   none   -> The Rootless Road    (wakes as nobody on a refugee road)
-- O.install(STEPS) adds the chapters and marks the older endings; O.apply(VARIANTS) points each path's first step home.
local O = {}

local function c(title, desc, to, karma, flag, major) return { title = title, desc = desc, leadsTo = to, karma = karma or 0, flag = flag, major = major or nil } end
local function ends(flag)
	return { c("Live on in the world you made", "Your story has its ending. The world does not. New trouble is already on the road.", "og_after", 0, flag),          -- part 52: was ongoing_world, which talks about a Throne you may never have seen
		c("Walk on, past the edge of your story", "Into the long road of cultivation, where other people's stories cross yours.", "og_after", 0, flag) }
end
-- part 52: after a path's own ending comes the road to the waystone, where the shared story starts. If you have already stood there, the old road goes on.
local AFTER = { id = "og_after", title = "The Same Dream", branchName = "The Same Dream", logTitle = "The Same Dream", location = "mortal_world", desc = "A stone, three strangers, and something singing under the ground.",
	logText = "For a while, nobody needs anything from you. That is how you know your own story is over.\n\nThen the dreams start. It is the same one every night: a stone with writing on it, broken in two, at a place where roads meet. Three strangers wait there, not together, not looking at each other. And under the ground, a very long way down, something is singing. It has only one note. It has been holding it for a long time.\n\nOn the seventh morning you wake up already facing that way.\n\n'Ah,' says Xian, who has not said a word since your story ended. 'So you can hear it too.'",
	bespoke = true, tenDone = true, loopCount = 1, gateLoops = 0,
	choices = { c("Go and find the stone", "You have followed worse things than a dream.", "crossroads", 2, "og_after_went"),
		c("Ask Xian what is singing", "'A door,' Xian says, after a while. 'Or whatever a door has instead of a heart.' It won't say more, so you go and look for yourself.", "crossroads", 0, "og_after_asked"),
		c("Say your goodbyes first, then go", "It takes nine days. It should have taken longer.", "crossroads", 4, "og_after_goodbye") },
	route = function(G) local v = G.storyFlow and G.storyFlow.visited or {}; if v.a33_exit then O.LIFE.route(G); return "pm_after" end; if v.epilogue or v.world_after then return "ongoing_world" end
		if not v.crossroads then return nil end
		local ok, X = pcall(function() return require(game:GetService("ReplicatedStorage").XianStoryX) end); return ok and X.mainNext and X.mainNext(G, X.STEPS) or "ongoing_cultivation" end }

-- part 53: life after the last act. It used to be ongoing_cultivation again, which sent you back to find an Archive you had already found.
local LAST = {
	a33_end_tend = "The first soul of the morning is a baker. She wants to know if she is dead, and if she isn't, who is minding the ovens. You sit down on the step beside her and tell her what you know. It takes about as long as a pot of tea.\n\nMu has given you half of the ledger and all of the hill. 'My knees,' he says, though you have seen him run up it. Nuan sleeps until noon now. The first time she did it, the whole river-stair went about on tiptoe.\n\nNobody has asked you to save anything since spring. You keep looking up when a door opens, all the same. It is usually somebody with bread.",
	a33_end_ascend = "There is no morning where you are, so you made one. It took a few tries. The first was too bright, and the second had two suns.\n\nThe work is enormous and it is never late. You mend a law the way other people mend a net. But every so often, between one thing and the next, you lean down to a green river no wider than a thread, and look for a roof you know. There is a lamp in the high window. Somebody lights it every night. They can't know if you see it.\n\nYou see it. Today, for no reason that an Architect could defend, you go down.",
	a33_end_layd = "You are bad at it. Nobody tells you that about peace. You wake before dawn with your hand already closing on a sword that is hanging in someone else's hall, and there is nothing outside but a duck.\n\nXian is worse. Xian has discovered plums. They have opinions about plums now, and about hats, and last week they lost their temper with a gate, and stood there afterwards looking at their own hands, delighted.\n\nSome of the souls were lost, and you know how many. You don't put the number down. But you carry it on ordinary roads, at an ordinary pace, and some days a whole hour goes by.",
	a33_end_wreck = "Everybody is being very kind to you.\n\nIt's all here. There's the hall, and the river, and the nine ropes. They've no idea. The girl who does the lamps was saying that she'd dropped off for a second, yesterday, at about four, and woken up with her heart going. She laughed about it. She's put a lamp in your window.\n\nThe river's got very low in its bed. It's trying not to splash.\n\nYou go down in the evenings and look at the last knot. Somebody's tied it again. It isn't how you do them, and it isn't how the ferrymen do. It's a great clumsy thing with eleven turns in it, as if it had been done by a person who'd never had hands before, and had made absolutely sure.",
	a33_end_seek = "There is another door behind the door. There was always going to be. The fourth one had a joke carved over it, in a script nobody has written for a hundred thousand years, and you laughed so hard that you had to sit down.\n\nYou have stopped counting Archives. You count camps instead: the one in the hollow of a dead star, the one where it rained upwards, the one where you were sick and something with too many arms brought you soup.\n\nAnd now and then a road bends all the way round and lets you out somewhere with grass, and dogs, and people who want to know if you've come far. 'A bit,' you say.",
}
local DAYS = {
	"It rains. You had plans, and the rain hasn't heard of them. By noon you are mending a stranger's roof, because you were the one standing nearest to the ladder.",
	"A girl of about ten challenges you to a duel over a matter of honour. You lose. She is very gracious about it, and shows you what you did wrong.",
	"Somebody is telling your story in the inn. They have made you taller. You stay to the end, to find out what you did.",
	"A letter comes from Wei Lan: eleven pages, and nine of them footnotes. The last line says that the plum tree has flowered, and that this is not relevant to anything.",
	"You wake early and practise the very first form you ever learned. It takes the whole morning to do it once. You had been doing the third breath wrong for years.",
	"An old enemy sits down across from you, orders for both of you, and talks about their garden. Neither of you mentions it. When they go, they have paid.",
	"Nothing happens. You notice it around sunset, the way you notice that a noise has stopped. You sit very still, so as not to frighten it.",
	"A young cultivator asks you what the secret is. You think about it honestly. 'Eat breakfast,' you say. They write it down, and you can see that they don't believe you.",
	"You try to teach a class. Eleven children, one duck. By the end of the morning the duck has the best stance, and nobody can agree on who should tell the others.",
	"You go down to the river to think, and find that you have nothing to think about. You skip stones instead. Your record is nine. The river doesn't comment.",
	"The baker has named a bun after you. It is dense, slightly burnt, and sells out by noon. You decide not to ask.",
	"You find your old clothes at the bottom of a chest, the ones you were wearing on the day you came here. They would fit a child. You fold them again, more carefully than you unfolded them.",
	"A storm comes over the hill in the evening, a real one, with nobody behind it. You sit in the doorway and watch it being only weather.",
	"Someone has left flowers at a grave you thought only you knew. You never find out who. You go twice as often after that, in case you meet.",
	"You lose a whole day to a game of stones with an old man who cheats. He is so good at it that you ask him to show you. He says he has no idea what you mean, and takes three more of your stones.",
	"You dream of an office: grey light, a humming box, a chair with one short leg. Somebody there is about to be told something. You try to say that it will be all right, and wake up with the words still in your mouth.",
	"The new gate guard doesn't know you. He asks for your name, your business, and two coppers. You pay. It is the best conversation you have all week.",
	"There is trouble two valleys over. You can tell by the birds. You have your boots on before you have decided anything, and you find that you are smiling.",
}
local function afterText(G)
	local v, n = G.storyFlow and G.storyFlow.visited or {}, G.flags.afterN or 1
	if n > #DAYS + 1 then return "It is an ordinary morning, and you know how it goes by now: the kettle, the bell, the river minding its own business. None of it needs you. All of it is glad you're here.\n\nThe days you will remember have been written down. The roads have not." end
	if n > 1 then return DAYS[n - 1] end
	for id, t in pairs(LAST) do if v[id] then return t end end
	return LAST.a33_end_layd
end
local LIFE = { id = "pm_after", title = "The Day After the Last Page", branchName = "The Day After the Last Page", logTitle = "The Day After the Last Page", location = "lanqiao_rebuilt_threshold", desc = "The machines are quiet. The kettle is on.",
	logText = LAST.a33_end_layd, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, loopCount = 1, gateLoops = 0,
	choices = { c("Go and see who needs you today", "Somebody will. Somebody always does.", "pm_after", 2, "pm_after_out"),
		c("Practise until the light goes", "No enemy, no gate, no reason. It has never felt so much like yours.", "pm_after", 0, "pm_after_still"),
		c("Follow the first road that has no name", "You have been to the end of the map. It turns out that the map was small.", "gen_scene", 0, "pm_after_road"),
		c("Stay in, and let the world manage", "It does. You are almost offended.", "pm_after", 1, "pm_after_in") } }
LIFE.choices[1].fx = { harmony = 2 }; LIFE.choices[2].fx = { mastery = 2 }; LIFE.choices[3].ret = "pm_after"; LIFE.choices[4].fx = { hp = 20 }
LIFE.choices[1].leadsTo = "pm_after_go"
-- part 55: whoever needs you today. When the quiet days are over it is a saga you have not lived yet, one after another, until there are none
local GO = { id = "pm_after_go", title = "The Day After the Last Page", branchName = "Whoever Needs You Today", logTitle = "The Day After the Last Page", location = "lanqiao_rebuilt_threshold", desc = "Somebody will.", logText = "Somebody is at the gate, out of breath. You are already looking for your boots.",
	bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, life = true, choices = { c("Go on", "", "pm_after", 0) } }
GO.route = function(G)
	if (G.flags.afterN or 1) > #DAYS then
		local X = require(game:GetService("ReplicatedStorage"):WaitForChild("XianStoryX"))
		G.arcClock = 99; G.flags.cutN = 9
		local id = X.nextArc(G, "pm_after")
		if id then
			local r = X.STEPS and X.STEPS[id]          -- the saga picks its own opening chapter; without this it only said the person was dead
			if r and r.route then local ok, to = pcall(r.route, G); if ok and to and X.STEPS[to] then id = to end end
			G.flags.cutN = 0; return id
		end
	end
	LIFE.route(G); return "pm_after"
end
O.GO = GO
for _, i in ipairs({ 2, 4 }) do LIFE.choices[i].gate = function(G) return (G.flags.afterN or 1) <= #DAYS + 1 end; LIFE.choices[i].gateWhy = function() return "You have had that day. Try a road nobody has written down." end end          -- part 55: no day comes round twice
LIFE.regen = function(G) LIFE.logText = afterText(G) end
LIFE.route = function(G) G.flags.afterN = (G.flags.afterN or 0) + 1; LIFE.logText = afterText(G); return nil end
O.LIFE = LIFE

O.SAGAS = {
	demon = { name = "The Red Lantern", first = "dm_wake" },
	beast = { name = "The Grey Moon", first = "bt_wake" },
	human = { name = "The Azure Bell", first = "hm_wake" },
	hybrid = { name = "The Twofold Seal", first = "hy_wake" },
	none = { name = "The Rootless Road", first = "nn_wake" },
}

O.VARIANTS = {
	demon = { { id = "o_demon", title = "Open your eyes", desc = "Red light. Chanting. Somebody is calling you their god.", karma = 0, nextStep = "dm_wake", location = "lantern_catacomb_cave" } },
	beast = { { id = "o_beast", title = "Open your eyes", desc = "Warm fur, the smell of pine and milk, and a heartbeat much faster than yours used to be.", karma = 0, nextStep = "bt_wake", location = "grey_moon_forest" } },
	human = { { id = "o_human", title = "Open your eyes", desc = "Cold water in your lungs and a stranger pounding on your back.", karma = 0, nextStep = "hm_wake", location = "azure_bell_temple" } },
	hybrid = { { id = "o_hybrid", title = "Open your eyes", desc = "Iron bars, fresh ink stinging on your skin, and two bloods arguing in your veins.", karma = 0, nextStep = "hy_wake", location = "border_fort_outpost" } },
	none = { { id = "o_none", title = "Open your eyes", desc = "Mud, rain, and a road full of people going nowhere.", karma = 0, nextStep = "nn_wake", location = "refugee_road" } },
}

-- { id, title, location, text, choices, ending = "Name" }  (path and saga are filled in from the table they sit in)
O.CH = {
demon = {
	{ "dm_wake", "Born on the Altar", "lantern_catacomb_cave",
		"You wake on cold stone with blood drying on your wrists. Not yours. Around you burn three hundred red lanterns, and three hundred people in red kneel and chant a name. It takes you a moment to understand the name is yours. They have been chanting it for nine years.\n\nAt the foot of the altar stands a tall woman with a lantern where her heart should be, its light showing through her ribs. 'The Vessel wakes,' says Hierophant Mo Rui. 'Tell us what the Hunger wants, and we will give it to you.'",
		{ c("Speak as the Vessel", "Give them a command. Any command. Watch them obey.", "dm_vessel", -5, "o_dm_vessel"),
			c("Ask what the Hunger is", "Let the Hierophant teach you before you decide what you are.", "dm_doctrine", 0, "o_dm_listen"),
			c("Break the nearest acolyte's neck and run", "Whatever this is, you want no part of it.", "dm_flight", -8, "o_dm_fled"),
			c("Say nothing. Watch.", "Silence from a god is still a sermon.", "dm_doctrine", 0, "o_dm_silent") } },
	{ "dm_doctrine", "The Ninefold Hunger", "lantern_hall_shrine",
		"The Hierophant walks you through the catacombs, past murals of a vast sleeping mouth beneath a sealed throne. 'Every cultivator hungers,' she says. 'The righteous sects lie about it. We pray to it. Hunger for Qi, for years, for the world. The Sovereign under the Throne is only the largest hunger there is. You were summoned to feed it, or to be it.'\n\nThe disciples watch you with frightening hope. A thin girl sweeping the steps does not look up at all. Her ankle is chained to the wall.",
		{ c("Take the teachings to heart", "Hunger is honest. Learn the cult's arts.", "dm_rite", -10, "o_dm_faithful"),
			c("Pretend to believe", "Learn everything. Mean none of it.", "dm_rite", -2, "o_dm_mask"),
			c("Ask about the chained girl", "Ask in front of everyone.", "dm_heretic", 6, "o_dm_asked_girl"),
			c("Call the doctrine a lie, out loud", "In the Hierophant's own hall.", "dm_heretic", 4, "o_dm_heresy", true) } },
	{ "dm_vessel", "Carried in Red", "lantern_hall_shrine",
		"They build you a palanquin of black lacquer and carry you through the catacombs while the faithful press their foreheads to the floor. Every bow feeds you a thread of Qi. It is the easiest power you have ever tasted, and it tastes like other people.\n\nHierophant Mo Rui walks beside you, smiling a little too carefully. You have seen that smile before, on bosses about to replace someone.",
		{ c("Drink the worship", "Grow fat on their faith.", "dm_rite", -8, "o_dm_worship"),
			c("Order the chained servants freed", "See whether a god's word means anything here.", "dm_rite", 8, "o_dm_freed"),
			c("Ask who sat in the palanquin before you", "There is always a before. The Hierophant goes very still.", "dm_coup", -3, "o_dm_before") } },
	{ "dm_flight", "Blood on the Lantern Steps", "lantern_steps_ravine",
		"You run. Lantern-light chases you up a thousand steps cut into a ravine wall, and behind you the chanting turns into howling. By dawn you are alone on a ledge above the Dark Ravine, with a stranger's blood under your nails and a cult that will never stop looking for its god.\n\nFar below, something in the ravine is laughing softly, as if it has been waiting for exactly this.",
		{ c("Go down into the ravine", "Whatever laughs down there, it is not the cult.", "ravine_arrive", -3, "o_dm_ravine"),
			c("Find the black market the cult buys from", "They need suppliers. Suppliers can be bought.", "demon_market_path", -5, "o_dm_market"),
			c("Hide in the cursed ruins on the far ridge", "Nobody follows anyone in there.", "body_reforge", -2, "o_dm_ruins"),
			c("Go back for the chained girl", "You saw her on the way out. You did not stop.", "dm_mercy", 10, "o_dm_return", true) } },
	{ "dm_heretic", "The Heretics' Cage", "lantern_catacomb_cave",
		"The faithful hang you in a black iron cage over the catacomb well, beside the chained girl. Her name is Lian. She picked herbs in Ashfall Village until the cult needed a sacrifice for its god's awakening. 'You were the awakening,' she says, without anger. 'They will feed me to you at the next moon.'\n\nThe Hierophant visits once. 'Even a Vessel can be taught,' she says. 'Hunger is a patient teacher. Give it three days.'",
		{ c("Break the cage and take Lian out", "The iron is old. You are not.", "dm_mercy", 10, "o_dm_lian", true),
			c("Submit and beg forgiveness", "Live. Learn. Wait.", "dm_rite", -6, "o_dm_submit"),
			c("Feed on Lian to break the cage", "She said it herself. She was meant for you.", "dm_ascend", -30, "o_dm_ate_lian", true) } },
	{ "dm_rite", "The First Rite", "lantern_hall_shrine",
		"Under the full moon the cult brings you a boy from Ashfall Village, bound, maybe ten years old. The rite is simple: drink his Qi and the Ninefold Hunger opens in you. The faithful hold their breath. Hierophant Mo Rui offers you the knife, handle first.\n\nThe boy is not crying. He stares at you as if you were the thing his mother warned him about.",
		{ c("Perform the rite", "Become what they summoned.", "dm_ascend", -30, "o_dm_rite", true),
			c("Fake it, and let the boy slip away", "Blood and smoke. Nobody checks a god's work.", "dm_mercy", 8, "o_dm_faked"),
			c("Turn the knife on the Hierophant", "This cult has one god too many.", "dm_coup", -12, "o_dm_coup", true) } },
	{ "dm_coup", "The Lantern Turns", "lantern_hall_shrine",
		"The Hierophant dies surprised. Her lantern-heart rolls across the altar and goes out, and three hundred people in red look at you and wait, because waiting is the only thing they were ever taught.\n\nYou could rule them. You could free them. Some of the older acolytes are already drawing knives, eyes on the empty place where the Hierophant stood.",
		{ c("Take the Hierophant's place", "A cult with a living god does not need a priest.", "dm_lord", -15, "o_dm_lord", true),
			c("Tell them to go home", "Most will not know how. Some will.", "dm_mercy", 12, "o_dm_disband"),
			c("Kill the ones with knives, then decide", "First the dangerous ones.", "dm_lord", -10, "o_dm_purge") } },
	{ "dm_mercy", "Lian's Road", "ashfall_village",
		"Lian knows the hill paths. On the second night you reach Ashfall Village, where every family has lost someone to the red lanterns. Nobody thanks you. They bar their doors. Only Lian's grandmother lets you in, and she sits up all night with a cleaver across her knees, watching you sleep.\n\nIn the morning Lian says the cult will burn Ashfall to find you. She asks what you plan to do about it.",
		{ c("Stand with Ashfall", "Turn the cult's own catacombs into its tomb.", "dm_siege", 15, "o_dm_stand", true),
			c("Lead the cult away from the village", "Run loudly, so they follow you and not Ashfall. You run towards the broken waystone everyone talks about.", "crossroads", 6, "o_dm_decoy"),
			c("Walk away", "They are not your people.", "ravine_arrive", 0, "o_dm_left_ashfall") } },
	{ "dm_siege", "The Night the Lanterns Came", "ashfall_village",
		"They come at midnight: three hundred lanterns on the hill road, singing. Ashfall has pitchforks, a well, and you. Lian has painted every door with the herb-ash that cult Qi will not cross, and the old men have dug pits in the road.\n\nYou can feel the Ninefold Hunger moving in the crowd. It is looking for you. It is also, you realise, looking at you as its way out.",
		{ c("Fight at the gate until the last lantern falls", "No trick. Just you, all night.", "dm_end_lanterns", 10, "o_dm_held_gate"),
			c("Call the Hunger out of them and into you", "Take every scrap of it into one body. Yours. Then never feed it.", "dm_end_lanterns", 2, "o_dm_took_hunger", true) } },
	{ "dm_ascend", "The Inner Lantern", "lantern_catacomb_cave",
		"The Hunger opens in you like a second stomach. The cult raises you to its inner circle, and in the lowest catacomb the Hierophant shows you the truth: a crack in the earth that runs, they say, all the way to the Sealed Throne, and a sound coming up it like breathing.\n\n'The Sovereign sleeps under the seal,' she whispers. 'The seal is failing. When it breaks, whoever stands nearest the mouth becomes its voice. We made you for that.'",
		{ c("Go to the Sealed Throne and break the seal", "Skip the pilgrims and the arguments. Go straight to the gate.", "throne_gate", -20, "o_dm_seal_breaker", true),
			c("Take the cult for yourself first", "A god does not run errands.", "dm_lord", -15, "o_dm_take_cult"),
			c("Climb down the crack alone", "Meet the Sovereign before anyone else does.", "dm_mouth", -10, "o_dm_descend") } },
	{ "dm_mouth", "The Mouth Under the World", "abyss_mouth_cave",
		"Three days down, the crack opens onto a dark so large your lantern light simply stops. Something breathes. Every breath pulls a little Qi out of you and pushes back something warmer and older.\n\n'Little hunger,' says a voice that is mostly feeling. 'You came early. Open the door from this side and I will make you a hunger the size of the sky.'",
		{ c("Open the door", "Become the Sovereign's voice.", "dm_end_sovereign", -40, "o_dm_opened", true),
			c("Bargain: power now, the door later", "Everyone has a price. Even the abyss.", "throne_gate", -15, "o_dm_bargain"),
			c("Seal the crack on your way back up", "You have seen enough. Walk out into the daylight and keep walking.", "crossroads", 15, "o_dm_sealed_crack", true) } },
	{ "dm_lord", "Lord of Red Lanterns", "lantern_hall_shrine",
		"The cult is yours. Three hundred faithful become three thousand once the Ninefold Hunger starts answering prayers, and Ashfall Village is the first to kneel. The righteous sects send investigators. You send back their lanterns.\n\nWar is coming whether you want it or not. The only question is whose war it will be.",
		{ c("March on the mortal kingdoms", "Every throne but one.", "dm_war", -25, "o_dm_conquest", true),
			c("Make the cult a sect the world must accept", "Rules, tithes, schools. Hunger with manners.", "dm_end_dynasty", -5, "o_dm_civil"),
			c("Send the cult against the Sealed Throne", "Let them die at the gate. You will walk in after them.", "throne_gate", -15, "o_dm_cult_siege") } },
	{ "dm_war", "The Red Banner War", "red_banner_war",
		"Your armies march under a red lantern on a black field. City after city opens its gates rather than burn. At Five Rivers Pass the righteous sects finally unite against you: ten thousand swords on a narrow road, and for one night the whole mortal world waits to see what you are.\n\nYour generals want a massacre. Your spies say the sect alliance would accept terms.",
		{ c("Break them at the pass", "No terms. Total victory.", "dm_end_dynasty", -30, "o_dm_massacre"),
			c("Offer terms", "Let them kneel and keep their swords.", "dm_end_dynasty", 0, "o_dm_terms"),
			c("Walk alone into their camp", "Duel their best. The winner takes the war.", "dm_end_dynasty", 5, "o_dm_duel") } },
	{ "dm_end_dynasty", "The Red Dynasty", "red_dynasty_city", ending = "The Red Dynasty",
		"Ten years later a red lantern hangs over every city gate from the coast to the mountains. Children learn the Ninefold Hunger at school as plainly as arithmetic, and nobody is chained to a wall any more, because nobody needs to be. The cult became a country. You became its oldest law.\n\nHistorians in the righteous sects call it the darkest age. The people living in it mostly call it Tuesday. Both are true." },
	{ "dm_end_lanterns", "The Lanterns Go Out", "ashfall_village", ending = "The Lanterns Go Out",
		"At dawn the last red lantern goes out in the ash on the hill road. Ashfall still stands. The cult's catacombs become a quarry, and the stone goes into a new well-house with a plaque the village argued about for a month. It does not say your name. It says Lian's.\n\nYou kept the Hunger inside you when you could have fed it. Some nights it still talks. You have learned to talk back." },
	{ "dm_end_sovereign", "The Hunger Fed", "abyss_mouth_cave", ending = "The Hunger Fed",
		"You open the door. The dark comes up through you like a tide through a cave, and for one moment you are the size of the sky. Then you are its voice, which is less, and more.\n\nThe Sealed Throne cracks a year early. The world above calls what follows the Hungering Age, and every cultivator who lives through it hears the same voice in their dreams. It sounds like yours. It always sounds a little lonely." },
},
beast = {
	{ "bt_wake", "The Den Under Silverpine", "grey_moon_forest",
		"You wake in a den that smells of fur, milk and pine. You are small and furred and you have four legs, and every one of them feels wrong. Your mind is a person's mind. Your body is a spirit wolf cub's, silver-grey, with a mark like a crescent moon on your brow that makes the other cubs keep their distance.\n\nThe pack mother, a huge grey she-wolf called Ash-Eye, noses you over and growls a word you somehow understand: 'Moonborn.' The whole den goes quiet.",
		{ c("Fight the biggest cub", "Learn the shape of this body by using it.", "bt_rank", -4, "o_bt_fought"),
			c("Stay close to Ash-Eye and learn", "Watch how the pack lives before you try to live in it.", "bt_lore", 3, "o_bt_learn"),
			c("Slip out of the den alone", "Wolf or not, you were not made to be anyone's cub.", "bt_lone", 0, "o_bt_lone") } },
	{ "bt_rank", "Teeth and Order", "grey_moon_forest",
		"The pack is a ladder and every rung bites. You learn fast: whose kill you may eat from, whose tail you must never step on, when to show your belly and when never to. In one season you are no longer a cub. In two you are the third wolf in the pack.\n\nThe first is Iron-Tooth, Ash-Eye's mate, a scarred grey king who has started watching the moon on your brow the way old kings watch their sons.",
		{ c("Challenge Iron-Tooth", "The moon mark is not for third place.", "bt_alpha", -8, "o_bt_challenge", true),
			c("Serve him and wait", "Kings get old.", "bt_nets", 0, "o_bt_served"),
			c("Lead the young wolves on raids of your own", "A pack inside the pack.", "bt_nets", -5, "o_bt_raider") } },
	{ "bt_lore", "The Moonborn", "grey_moon_forest",
		"At night Ash-Eye teaches you the old songs, the ones beasts sang before men learned to listen. Long ago a Moonborn led every spirit beast of the forest against the first cultivator sects and drove them back to the sea. The song never says what became of the Moonborn. Ash-Eye always stops singing before that part.\n\n'Some say the Moonborn becomes a king,' she says. 'Some say it becomes a bridge. All of them say it comes when men start hunting with iron collars.'",
		{ c("Ask what the iron collars are", "She looks towards the edge of the forest.", "bt_nets", 2, "o_bt_asked"),
			c("Swear to be the king the song wants", "Kings are what the forest understands.", "bt_alpha", -5, "o_bt_king_oath"),
			c("Swear to be the bridge", "Nobody in the song ever tried.", "bt_bridge", 8, "o_bt_bridge_oath", true) } },
	{ "bt_lone", "One Wolf in a Wide Wood", "grey_moon_forest",
		"Alone, the forest is enormous and honest. You hunt badly, then well. You find a spring under a fallen pine where the Qi tastes like rain, and a ruined shrine where someone still leaves bowls of rice for the forest god, as if a god might be hungry.\n\nOne evening a human girl with a bow finds you drinking at the spring. She lowers the bow very slowly. 'You're the moon-marked one,' she says. 'The hunters pay a fortune for you.'",
		{ c("Follow the spring upstream", "All the beasts drink from it. Something feeds it.", "beast_spring", 0, "o_bt_spring"),
			c("Let the girl lead you to the hunters", "Know your enemy. She seems to want you to.", "bt_nets", 3, "o_bt_girl"),
			c("Go back to the pack", "Alone was a lesson, not a life.", "bt_rank", 0, "o_bt_returned"),
			c("Hunt the open wilds beyond the forest", "Bigger prey. Bigger country.", "outskirts_hunt", -2, "o_bt_wilds") } },
	{ "bt_nets", "The Iron Collar Hunters", "silverpine_valley",
		"They come in autumn: men in leather with iron collars on chains, and a cultivator from Ironveil who can make a beast's legs forget how to run. By the third night four of your pack are collared in cages on wagons, bound for the spirit-beast markets.\n\nAsh-Eye is one of them. She looks at you through the bars and asks for nothing. On that full moon you find that the Moonborn can stand up as a person, for one night at a time.",
		{ c("Tear the hunters' camp apart", "Teeth first. Questions never.", "bt_war", -10, "o_bt_raid", true),
			c("Walk into Ironveil on two legs and free them by cunning", "One night as a person. Use it.", "ironveil_arrive", 2, "o_bt_follow"),
			c("Go to the hunters and bargain", "They want money. You know where the spirit herbs grow.", "bt_bridge", 6, "o_bt_bargain") } },
	{ "bt_alpha", "The Grey King Falls", "grey_moon_forest",
		"Iron-Tooth fights like a winter: slowly, then all at once. He puts you down nine times, and you get up nine times, and the tenth time he's the one who stays down. You wait. The old king lays his head on his paws. Then he walks out through the ring, up to the high ridges, and one by one the pack roll onto their backs.\n\nThe moon on your brow burns, and for the first time you hear them all: the bears in the high ridges, the river serpents, the old owls. Every great beast in the forest is listening to you.",
		{ c("Call every beast in the forest to war", "The song wanted a king. Give it one.", "bt_war", -15, "o_bt_war_call", true),
			c("Call a council of the great beasts", "Kings that listen last longer.", "bt_council", 4, "o_bt_council"),
			c("Raise Iron-Tooth's pups as your own", "Rule gently. Start at home.", "bt_council", 6, "o_bt_gentle") } },
	{ "bt_council", "The Council Under the Moon", "silverpine_valley",
		"They come to the Silverpine clearing under the full moon: the Ridge Bear Matriarch, the Serpent of the Slow River, the Thousand-Eyed Owl and a dozen lesser kings. They do not trust each other, and they trust you least of all. But the iron collars have taken from every one of them.\n\n'Men will not stop,' rumbles the Bear. 'Lead us against them, or lead us away from them, Moonborn. Do not lead us nowhere.'",
		{ c("Lead them against Ironveil", "The collars come from there. End it there.", "bt_war", -15, "o_bt_against"),
			c("Lead them to the towns as envoys", "Walk into the towns with a bear at your side and see who listens.", "bt_bridge", 10, "o_bt_envoy", true),
			c("Lead them deep into the wild, far from men", "Past the last road. Past the last shrine.", "bt_end_feral", 2, "o_bt_retreat") } },
	{ "bt_bridge", "Two Legs and Four", "ironveil_town",
		"On the full moon you walk into Ironveil on two legs with the moon mark under a hood, and the next morning you walk out on four with half the town watching. The hunters call it witchcraft. The town elder calls it a chance. The girl with the bow, the one from the spring, says she will speak for you if you speak for the forest.\n\nIt will take years of talking to people who would rather be shooting each other.",
		{ c("Spend the years", "Talk. Then talk again.", "bt_end_truce", 12, "o_bt_years", true),
			c("Walk the human roads first, to learn them", "You cannot speak for people you do not know.", "ironveil_arrive", 2, "o_bt_learn_men"),
			c("Give up on them", "Some people only listen to teeth.", "bt_war", -5, "o_bt_gave_up") } },
	{ "bt_war", "The Night of Teeth", "silverpine_war",
		"The forest comes out of the trees at moonrise: wolves, bears, serpents in the river, owls dropping out of the dark onto the lanterns. Ironveil's walls were built for bandits. They were not built for this.\n\nBy midnight the hunters' compound is burning and every cage is open. The town itself waits behind its last gate, and a thousand animal eyes are on you, waiting for the word.",
		{ c("Take the town", "Make the edge of the forest the forest.", "bt_end_king", -25, "o_bt_took_town", true),
			c("Stop at the cages and go home", "You came for your own. You have them.", "bt_end_truce", 8, "o_bt_stopped"),
			c("Keep running, past the town and into the world", "The moon pulls somewhere further. A broken waystone, three strangers, a singing Throne.", "crossroads", -5, "o_bt_beyond") } },
	{ "bt_end_king", "King of the Untamed", "grey_moon_forest", ending = "King of the Untamed",
		"The hunting roads grow over. The towns at the forest edge pay a tribute of salt and silence, and no cultivator crosses the Silverpine without a moon-marked token. Cubs are born without fear of men for the first time in a thousand years.\n\nIn the human cities they call you the Wolf Tyrant. In the forest they have stopped singing the old song, because it finally has an ending, and the ending is you." },
	{ "bt_end_truce", "The Truce of Moon and Hearth", "ironveil_town", ending = "The Truce of Moon and Hearth",
		"It takes eleven winters. Ironveil keeps its hunters but loses its collars. The forest keeps its teeth but loses its grudges. Once a year, on the full moon, the great beasts walk into town and the town walks into the forest, and nobody is quite comfortable, which is how you know it is working.\n\nThe old song has a new ending. The Moonborn did not become a king. It became a door, and the door stays open." },
	{ "bt_end_feral", "The Last Wild Thing", "deep_wild_forest", ending = "The Last Wild Thing",
		"You lead them deep, past the last road, past the last shrine, into a forest no map has. Year by year the person in your head grows quieter. You stop dreaming in words. One spring you realise you cannot remember what a city was for, and you are not sad about it.\n\nXian called you here to become something. You became something older than Xian's plans: a wild thing, entirely itself." },
},
human = {
	{ "hm_wake", "The Servant in the Well", "azure_bell_temple",
		"You wake coughing up well water in a stone courtyard, in grey servant's robes two sizes too big. A boy in the same robes is pounding your back. 'You were dead,' he says. 'You fell in the well and you were dead for an hour.' In a way, you were.\n\nAbove the courtyard rise the nine white halls of the Azure Bell Sect, the most respected righteous sect in the province. You are its lowest servant. The boy's name is Little Tan. Yours, apparently, is the one you have always had. Xian likes small jokes.",
		{ c("Work harder than anyone", "The sect has a ladder. Climb it properly.", "hm_trial", 4, "o_hm_work"),
			c("Find the quickest way into the inner sect", "Ladders are for people with time.", "hm_trial", -2, "o_hm_shortcut"),
			c("Ask why servants keep falling into that well", "Little Tan goes pale.", "hm_secret", 2, "o_hm_well"),
			c("Leave the sect and protect the town below", "The sect has plenty of guards. The town has none.", "hm_town", 6, "o_hm_town", true) } },
	{ "hm_trial", "The Outer Disciple Trial", "azure_bell_temple",
		"Once a year servants may test for the outer sect. You ring the Azure Bell with your Qi: a pure note means talent, a cracked note means the kitchens forever. The inner disciples watch from the gallery, and have given the servants numbers so as not to learn their names.\n\nThe night before, a young lord of the inner sect, Gu Han, offers you a pill that will make any note ring pure. The price is that you will owe him.",
		{ c("Take the pill", "Owe him. Debts can be repaid later, on your terms.", "hm_rise", -6, "o_hm_pill"),
			c("Refuse and ring with what you have", "Whatever note comes out, it is yours.", "hm_rise", 5, "o_hm_honest"),
			c("Report Gu Han to the elders", "And watch which elder covers for him.", "hm_secret", 3, "o_hm_report") } },
	{ "hm_secret", "The Well That Eats Servants", "azure_bell_temple",
		"At the bottom of the well there is a door, and behind it a dry room full of servants' robes. Dozens. Some very old. Elder Qing, the sect's revered Master of Discipline, has been using servants for what he calls a longevity formation: one life a year.\n\nYou were this year's. You came back. He will notice.",
		{ c("Bring the proof to the Sect Master", "The sect is righteous. Make it prove it.", "hm_justice", 8, "o_hm_proof", true),
			c("Blackmail Elder Qing", "A man with a secret is a ladder.", "hm_rise", -8, "o_hm_blackmail"),
			c("Run before he notices", "Ironveil is three days' walk. Go.", "ironveil_arrive", 0, "o_hm_ran") } },
	{ "hm_rise", "The Rising Disciple", "azure_bell_temple",
		"Two years in the outer sect, three in the inner. You learn the Azure Bell sword, which is mostly about stopping, and the Azure Bell breath, which is mostly about patience. You win a tournament you were meant to lose. People start bowing to you in corridors.\n\nThe old Sect Master is dying, and the succession is a knife fight with smiles on. Gu Han has a faction. Elder Qing has a faction. Neither has you.",
		{ c("Make your own bid for Sect Master", "From the well to the Bell.", "hm_succession", -3, "o_hm_bid", true),
			c("Back the honest candidate", "There is one. She is very tired.", "hm_succession", 6, "o_hm_back"),
			c("Take a mission far from the sect", "The sect is sending its heir to the singing Throne. Go as her guard.", "crossroads", 0, "o_hm_mission") } },
	{ "hm_justice", "The Trial of Elder Qing", "azure_bell_temple",
		"The Sect Master hears your evidence in the Hall of the Bell with every elder present. Elder Qing does not deny it. He explains it: his formation has kept the sect's founder alive in a sealed room for two hundred years, and the founder's Qi is what keeps the province's demons out.\n\n'One servant a year,' he says. 'Weigh it against a province.' Half the elders look at the floor.",
		{ c("Demand justice anyway", "A province that runs on murdered servants is already lost.", "hm_end_justice", 10, "o_hm_justice", true),
			c("Accept his arithmetic and keep quiet", "And rise. Quiet people rise.", "hm_rise", -10, "o_hm_complicit"),
			c("Find another way to keep the founder alive", "There is always a third way. Usually it costs you.", "hm_succession", 6, "o_hm_third_way") } },
	{ "hm_town", "Bell Town Below", "bell_town",
		"Bell Town lives under the sect the way a village lives under a mountain: grateful for the shade, afraid of the rockfall. It pays tithes for protection that rarely comes, and when the disciples come down, they come to drink.\n\nYou rent a room above a noodle shop and start answering the knocks nobody else answers. Bandits, a sick ox, a beast in the rice fields. Word spreads that a servant from the sect is doing the sect's job.",
		{ c("Build a town militia", "Forty farmers and a one-legged soldier. It is a start.", "hm_militia", 6, "o_hm_militia"),
			c("Go to Ironveil to learn the wider world", "A bigger town. Bigger trouble.", "ironveil_arrive", 2, "o_hm_ironveil"),
			c("Ask the mountain temple for teachers", "Monks owe the sect nothing.", "temple_arrive", 4, "o_hm_temple") } },
	{ "hm_militia", "The Tithe Refused", "bell_town",
		"Your militia is forty farmers and a retired soldier with one leg. It is enough for bandits. It is not enough for what happens when Bell Town refuses the sect's tithe, which it does, loudly, because of you.\n\nGu Han rides down the mountain with twenty inner disciples to restore order. The farmers look at you.",
		{ c("Fight the sect", "Twenty swords against forty pitchforks and you.", "hm_end_people", 4, "o_hm_fought_sect", true),
			c("Negotiate", "Gu Han likes being clever in public. Let him.", "hm_end_people", 6, "o_hm_negotiated"),
			c("Pay the tithe and go back up the mountain", "Keep the town alive. Change the sect from inside.", "hm_rise", 0, "o_hm_paid") } },
	{ "hm_succession", "The Ninth Bell", "azure_bell_temple",
		"The old Sect Master dies at dawn and the Azure Bell rings itself nine times, which has not happened in a century. The elders gather in the Hall of the Bell. Gu Han has the young. Elder Qing has the old. You have whatever you built.\n\nWhoever rings the Bell next leads the sect. The Bell, they say, only rings for one.",
		{ c("Ring the Bell", "Find out whether it rings for a servant.", "hm_end_master", 0, "o_hm_rang", true),
			c("Let the honest candidate ring it", "And stand beside her with the records.", "hm_end_justice", 8, "o_hm_kingmaker"),
			c("Ring it so hard it cracks", "End the sect. Let the town keep the pieces.", "hm_end_people", -5, "o_hm_cracked", true) } },
	{ "hm_end_master", "The Bell Rings for You", "azure_bell_temple", ending = "The Bell Rings for You",
		"The Bell rings once, clear as winter, and the hall kneels. You are Sect Master of the Azure Bell, the youngest in its history and the first who ever scrubbed its floors.\n\nYou keep the servants' well open as a shrine. You change the tournament so servants may enter. Within a generation the Azure Bell is the strongest sect in the province, and nobody quite remembers it was ever anything else. You remember." },
	{ "hm_end_justice", "The Servant's Verdict", "azure_bell_temple", ending = "The Servant's Verdict",
		"Elder Qing's formation is broken in front of the whole sect, and the founder in the sealed room finally dies, two hundred years late, thanking you. The province's demons do come. The sect, shamed into courage, actually fights them for once.\n\nYou never become Sect Master. You become something they fear more: the one who keeps the records, and reads them aloud." },
	{ "hm_end_people", "The People's Bell", "bell_town", ending = "The People's Bell",
		"Bell Town casts its own bell from melted sect tithes, a lopsided thing that rings flat. It rings for militia drills, harvests and weddings. The sect on the mountain shrinks to a school, then a library, then a good view.\n\nCultivation spreads downhill, slowly, to people who were never supposed to have it. A few become monsters. Most become farmers who can lift an ox. You call that a fair trade." },
},
hybrid = {
	{ "hy_wake", "Two Bloods in Chains", "border_fort_outpost",
		"You wake in a cage in a border fort's yard, and your blood is arguing with itself. One half runs hot and wants to tear the bars apart. The other runs cold and is already counting the guards. Your skin is covered in seal-script, fresh, still stinging.\n\nThe fort belongs to the Hall of Twofold Seals, who hunt halfbloods: the children no side will claim. A seal-master with ink-black fingers studies you. 'Two bloods and a stranger's soul,' she says. 'You are worth more than this whole fort.'",
		{ c("Let the hot blood break the cage", "Bars are a suggestion.", "hy_break", -6, "o_hy_rage"),
			c("Let the cold blood talk your way out", "She is curious. Curiosity is a door.", "hy_sealmaster", 0, "o_hy_talk"),
			c("Reach out to the other caged halfbloods", "There are thirty cages in this yard. Yours is not the only one rattling.", "hy_cages", 6, "o_hy_cages") } },
	{ "hy_sealmaster", "The Seal-Master's Offer", "border_fort_outpost",
		"Seal-Master Wen does not hate halfbloods. She studies them. The Twofold Seal on your skin, she explains kindly, will one day force your two bloods to choose, and the loser will die, and so might you. The Hall can make the choice for you, cleanly. It has done so a thousand times.\n\n'Or,' she says, 'you could help me learn what happens when nobody chooses.'",
		{ c("Let her keep your human blood", "Be one thing. A simple, safe thing.", "hy_one", 2, "o_hy_chose_human", true),
			c("Let her keep your other blood", "Be the stronger thing.", "hy_one", -6, "o_hy_chose_other", true),
			c("Choose nothing. Be her experiment.", "Live with the argument. See where it goes.", "hy_both", 2, "o_hy_neither"),
			c("Steal her keys", "She left them on the table. On purpose, maybe.", "hy_cages", -3, "o_hy_keys") } },
	{ "hy_break", "Fire in the Fort", "border_fort_outpost",
		"The bars bend, the guards scream, and the fort's seal-wards light up like a festival. You get out with burned hands and every alarm ringing, and behind you every cage in the yard is rattling.\n\nOut in the dark there are two roads: down to the human lowlands, or up the cold ravine where the demon clans hide their own.",
		{ c("Go back for the other cages", "You know what it is like in there now.", "hy_cages", 8, "o_hy_went_back"),
			c("Down to the lowlands", "Human country. Hide your hands.", "outskirts_wander", 0, "o_hy_lowlands"),
			c("Up the ravine", "Demon country. Hide your heart.", "ravine_arrive", -4, "o_hy_ravine") } },
	{ "hy_cages", "The Children of No Side", "border_fort_outpost",
		"There are thirty-one of them: halfbloods from eight to eighty, a boy with antlers, a woman whose shadow moves wrong, twin sisters who glow faintly when they argue. They do not trust you. They trust the Hall even less.\n\nAn old halfblood called Grandfather Lu tells you about a valley in the mountains where halfbloods lived free until the Hall burned it. 'Nobody has gone back,' he says. 'Nobody has had anyone to go back with.'",
		{ c("Lead them to the old valley", "Thirty-one is a village.", "hy_refuge", 10, "o_hy_lead", true),
			c("Scatter them, safer apart", "One halfblood is a rumour. Thirty is a war.", "hy_both", 2, "o_hy_scatter"),
			c("Use them as a shield to escape", "The guards will be busy.", "outskirts_wander", -15, "o_hy_used") } },
	{ "hy_both", "Neither and Both", "halfblood_wild_valley",
		"You refuse to choose, and the Twofold Seal punishes you for it. Some days you cannot get out of bed. Some days you can bend iron with a thought. Slowly the two bloods stop arguing and begin, uneasily, to talk. It feels like learning to breathe with two pairs of lungs.\n\nOne morning you wake to find the seal-script on your skin has rewritten itself into a single word nobody in the Hall can read.",
		{ c("Take the word to the Sealed Throne", "Something that old might read it.", "throne_gate", 0, "o_hy_word", true),
			c("Go and find others like you", "Somebody should not have to learn this alone.", "hy_refuge", 6, "o_hy_seek"),
			c("Use the word against the Hall", "Make them read it.", "hy_war", -6, "o_hy_strike") } },
	{ "hy_one", "The Cut", "border_fort_outpost",
		"The seal-master's knife is very clean. When you wake, one blood is quiet. Not gone: quiet, the way a house is quiet after a funeral. You are stronger and simpler, and you keep reaching for half of yourself that is not there.\n\nThe Hall releases you with papers that say you are resolved. You are the first halfblood in years to walk out of the front gate.",
		{ c("Live as what you chose", "Papers in your pocket. Quiet in your blood.", "hy_end_one", 0, "o_hy_resolved"),
			c("Go back and free the ones still caged", "You know the fort now. And they trust your papers.", "hy_cages", 8, "o_hy_returned"),
			c("Walk the world and forget the fort", "A caravan is leaving at dawn.", "caravan_life", 0, "o_hy_caravan") } },
	{ "hy_refuge", "The Valley of Burned Orchards", "halfblood_wild_valley",
		"The valley is ash and old orchards, and the halfbloods build in it anyway. The antlered boy can talk to trees. The glowing twins make the nights safe. You hold it all together with both your bloods: the hot one for the walls, the cold one for the arguments.\n\nIn the third spring the Hall's scouts appear on the ridge. The demon clans send a messenger. So does the human magistrate. Everyone wants the valley to belong to them.",
		{ c("Belong to nobody", "Tell all three messengers the same thing.", "hy_war", 6, "o_hy_independent", true),
			c("Join the human magistrate", "Safety, taxes and a flag.", "hy_end_one", 2, "o_hy_human_side"),
			c("Join the demon clans", "Strength, debts and a different flag.", "hy_end_one", -8, "o_hy_demon_side") } },
	{ "hy_war", "The Siege of Two Banners", "halfblood_war",
		"The Hall marches up the valley with seal-masters at the front. The demon clans come down the other side, uninvited, because nobody likes to see a door open that they do not own. The halfbloods hold the orchard wall between two armies that hate each other more than they hate you.\n\nThere is one trick left: the word on your skin. Spoken aloud, Grandfather Lu says, it opens a door neither side can close.",
		{ c("Speak the word", "Open the door.", "hy_end_third", 10, "o_hy_spoke", true),
			c("Make the two armies fight each other", "They want to. Help them.", "hy_end_third", -6, "o_hy_played"),
			c("Hold the wall with your own hands", "Both bloods, all night.", "hy_end_third", 4, "o_hy_held") } },
	{ "hy_end_third", "The Third Kingdom", "halfblood_wild_valley", ending = "The Third Kingdom",
		"The word opens a road neither banner can march down, and behind it the valley of burned orchards becomes a country. It has no king, three languages and a great deal of argument. Halfbloods walk in from every border. So, quietly, do people of one blood who are tired of choosing sides.\n\nThe Hall closes its forts one by one. Seal-Master Wen retires to the valley and writes the first honest book about you. You make her cut the flattering parts." },
	{ "hy_end_one", "One Blood Chosen", "lowland_town", ending = "One Blood Chosen",
		"You choose a side and the side chooses you back. In time nobody remembers you were ever anything else, and the papers that say resolved hang framed in a hall somewhere with your name in gold.\n\nYou are good at being one thing. Some nights, when it rains, the quiet half of you hums along with the rain, and you let it. That is your only rebellion now, and it is enough." },
},
none = {
	{ "nn_wake", "Nobody, on the Refugee Road", "refugee_road",
		"You wake in a ditch beside a road full of people going nowhere. A war you have never heard of has emptied a province, and the road is carts, children, coughing and rain. Xian gave you no bloodline, no beast, no demon, no sect. Just a body, a name and a very long road.\n\nAn old woman in the next cart throws you a turnip. 'Eat,' she says. 'Then push.'",
		{ c("Push the cart", "It is something to do with your hands.", "nn_road", 3, "o_nn_push"),
			c("Steal a horse and ride ahead", "Nobody on this road can catch you.", "nn_ahead", -5, "o_nn_horse"),
			c("Sit down in the ditch and cultivate", "It is the only thing Xian taught you.", "nn_ditch", 0, "o_nn_ditch") } },
	{ "nn_road", "The Long Road South", "refugee_road",
		"You push the cart for a month. The old woman is Granny Pei, and her cart holds four grandchildren and a pig called Magistrate. You learn to mend axles, find water, and stand between a hungry crowd and a cart of turnips without hurting anyone.\n\nAt the river crossing a caravan master offers you work. A recruiter from Ironveil offers you a mine. Granny Pei offers you a place in whatever village they end up in.",
		{ c("Join the caravan", "See the world, paid.", "caravan_life", 0, "o_nn_caravan"),
			c("Go to Ironveil", "Honest work under a mountain.", "ironveil_arrive", 1, "o_nn_ironveil"),
			c("Stay with Granny Pei", "A family is a root too.", "nn_village", 6, "o_nn_family", true) } },
	{ "nn_ahead", "A Stolen Horse", "waystation_inn",
		"The horse is fast and its owner is slow. By evening you are a day ahead of the refugees, alone at a waystation where travellers trade rumours: of a sealed throne in the mountains that has begun to sing, of a sage in a village who heals for free, of three strangers camped at a broken waystone.\n\nNobody here knows you. That has never been so useful.",
		{ c("Ride to the broken waystone", "Three strangers. One song.", "crossroads", 0, "o_nn_waystone"),
			c("Find the healing sage", "Free things are never free. Find out the price.", "sage_encounter", 2, "o_nn_sage"),
			c("Sell the horse and walk into the wilds", "Travel light.", "outskirts_wander", 0, "o_nn_wilds") } },
	{ "nn_ditch", "The Ditch Sutra", "refugee_road",
		"You sit in the mud and cultivate. People step around you. A child throws a pebble. It rains for three days. On the fourth you feel it: not Qi exactly, but the road itself, all those people walking, a slow river of wanting to live.\n\nYou have no root. Maybe you do not need one. Maybe you could take root in the road.",
		{ c("Cultivate the road itself", "Become what everyone on it already is: going.", "nn_nameless", 2, "o_nn_road_dao", true),
			c("Get up and help push", "The road can wait. The cart cannot.", "nn_road", 4, "o_nn_got_up"),
			c("Walk into the wilds alone", "Find out what else has no root.", "outskirts_wander", 0, "o_nn_alone") } },
	{ "nn_village", "Mudwater", "mudwater_village",
		"Granny Pei's family settles in a flooded valley called Mudwater, with forty other refugee families and no landlord, because nobody else wanted it. You dig ditches. You build a dyke. You are the only one who can lift a beam alone, which makes you the carpenter, the guard and, eventually, the person everyone asks.\n\nA cultivator from a passing sect sees you lift a boulder one-handed. 'Talent like yours is wasted here,' he says. 'Come with me.'",
		{ c("Go with him", "See what you could be.", "temple_enlighten", 0, "o_nn_sect"),
			c("Stay", "Wasted is a matter of opinion.", "nn_flood", 8, "o_nn_stay", true),
			c("Ask him to teach the whole village", "If it is wasted on one, spend it on forty.", "nn_flood", 5, "o_nn_teach") } },
	{ "nn_flood", "The Year the River Rose", "mudwater_village",
		"In the seventh summer the river rises higher than any song remembers. The dyke you built will hold for one night, maybe. You could carry Mudwater's people up the mountain, a few at a time. You could stand in the breach and hold the dyke with your body and your Qi until the water falls.\n\nGranny Pei is ninety now. She tells you not to be stupid. She is looking at the breach when she says it.",
		{ c("Hold the breach", "All night. Whatever it costs.", "nn_end_mortal", 12, "o_nn_held", true),
			c("Carry them up the mountain", "Trip after trip until your legs give out.", "nn_end_mortal", 8, "o_nn_carried"),
			c("Break the river's Qi with everything you have", "Fight the river itself. It may not notice. It may.", "nn_nameless", -2, "o_nn_broke_river") } },
	{ "nn_nameless", "The Road Has No Master", "endless_road",
		"You cultivate what you are: nobody, going somewhere. It turns out to be a dao. The road teaches you that every step forgets the last, so you stop carrying grudges, ranks and names. Sects send people to recruit you and find only footprints. When Xian's voice finally comes, it sounds puzzled.\n\n'I gave you nothing,' it says. 'What are you?' You could answer. You could keep walking.",
		{ c("Keep walking", "Answers are for people who stop.", "nn_end_nameless", 0, "o_nn_walked", true),
			c("Answer Xian", "Tell the god exactly what it made by making nothing.", "nn_end_refuse", 2, "o_nn_answered"),
			c("Go and see the singing Throne", "Everyone on every road talks about it. Go and look.", "crossroads", 0, "o_nn_throne") } },
	{ "nn_end_mortal", "A Mortal Life, Well Lived", "mudwater_village", ending = "A Mortal Life, Well Lived",
		"Mudwater survives the flood and becomes a town, then a small city with a dyke festival every summer. You never form a golden core. You grow old slowly, the way strong people do. Granny Pei dies at a hundred and two, still bossing everyone.\n\nXian brought you here to cultivate. You cultivated a town instead. When children ask you the secret of power, you hand them a shovel." },
	{ "nn_end_nameless", "The Nameless Immortal", "endless_road", ending = "The Nameless Immortal",
		"Centuries later, travellers on every road in the world still tell of a stranger who walks beside them for a day, fixes their axle, and is gone. No sect claims the stranger. No record holds the name. Some say the stranger is immortal. Some say the stranger is the road.\n\nYou are both, and neither, and still walking." },
	{ "nn_end_refuse", "The One Who Refused Xian", "endless_road", ending = "The One Who Refused Xian",
		"'I am the one you summoned and forgot to give anything,' you tell Xian. 'So I owe you nothing.' The voice is quiet for a long time. Then, for the first time, it laughs.\n\nYou live out your long life outside every plan the god ever had: no throne, no archive, no destiny. Xian checks on you sometimes, the way people check on a garden they did not plant." },
},
}

-- the older roads' endings: every one of them is a true ending too
O.OLD_ENDINGS = {
	epilogue = "The Formation of Eight", good_opens = "The Restoration", neutral_long_work = "The Balance Holder",
	evil_formation_power = "The Formation Under Your Terms", evil_rival_cultivator = "The Rival's War",
	a33_end_tend = "Tend the World", a33_end_ascend = "Ascension", a33_end_layd = "The Burden Laid Down", a33_end_seek = "The Archives Beyond",
	cxw_away2 = "A Life Away From the Throne", cxx_home2 = "Home Again",
}

function O.apply(VAR)
	if type(VAR) ~= "table" then return end
	for k, v in pairs(O.VARIANTS) do VAR[k] = v end          -- safe to repeat; no marker keys (the map walks every key)
end

function O.install(STEPS)
	local n, e = 1, 0
	STEPS.og_after = AFTER
	if STEPS.ongoing_cultivation then LIFE.loops = STEPS.ongoing_cultivation.loops; STEPS.pm_after = LIFE; STEPS.pm_after_go = GO end
	if STEPS.ongoing_cultivation then STEPS.ongoing_cultivation.route = function(G) local v = G.storyFlow and G.storyFlow.visited or {}; if v.a33_exit then LIFE.route(G); return "pm_after" end; if not v.crossroads and not v.ninth_thread_activation and not v.epilogue then return "og_after" end; return nil end end
	for path, list in pairs(O.CH) do
		local saga = O.SAGAS[path].name
		for _, r in ipairs(list) do
			local id, title, loc, text, choices = r[1], r[2], r[3], r[4], r[5]
			if r.ending then choices = ends("ending_" .. id); e += 1 end
			STEPS[id] = { id = id, title = title, branchName = title, location = loc, desc = text, logTitle = title, logText = text, choices = choices,
				origin = path, saga = saga, sagaStart = id == O.SAGAS[path].first or nil, ending = r.ending, bespoke = true, tenDone = true,
				loopCount = r.ending and 1 or 2, gateLoops = 0 }
			n += 1
		end
	end
	for id, name in pairs(O.OLD_ENDINGS) do if STEPS[id] and not STEPS[id].ending then STEPS[id].ending = name; e += 1 end end
	if O._W then local ok, a, b = pcall(O._W.post, STEPS, ends); if ok then n += a or 0; e += b or 0 else warn("XianOrigins2 post: " .. tostring(a)) end end          -- v21
	O.count, O.endings = n, e
	return n
end

-- every ending in the game, for the map and the Chronicle
function O.allEndings(STEPS)
	local t = {}
	for id, s in pairs(STEPS) do if type(s) == "table" and s.ending then table.insert(t, { id = id, name = s.ending, origin = s.origin }) end end
	table.sort(t, function(a, b) return a.name < b.name end)
	return t
end
-- v21: Architect and Weaver beginnings, a beginning for every hybrid, the roads of doing nothing, the Watcher
do local ok, W = pcall(function() return require(script.Parent:WaitForChild("XianOrigins2", 5)) end); if ok and type(W) == "table" then O._W = W; local mok, me = pcall(W.merge, O); if not mok then warn("XianOrigins2 merge: " .. tostring(me)) end else warn("XianOrigins2: " .. tostring(W)) end end
return O
