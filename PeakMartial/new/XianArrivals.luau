-- XianArrivals v28 part 27: the first time you reach a great place, you ARRIVE there: a written scene of what it looks like,
-- sounds like and smells like, who meets you at the gate, and what you decide to be while you are here. Then the story goes on
-- where it was going. Also: the people from the side roads (the boy, the stranger in the borrowed coat, the rival with good
-- boots) come back, later, changed by what you did to them.
local M = {}
local NL2 = "\n\n"

local function c(title, desc, karma, fx, flag, recap) return { title = title, desc = desc, karma = karma, fx = fx, flag = flag, leadsTo = "__return", recap = recap } end
local function ch(id, loc, title, text, choices, extra)
	local s = { id = id, title = title, branchName = title, logTitle = title, logText = text, desc = "", location = loc, choices = choices, noLoops = true, arrival = true }
	for k, v in pairs(extra or {}) do s[k] = v end
	return s
end

-- ───────────────────────────── arrivals: { area key (start of the location id), chapter }
local ARR = {
	{ "stonegate", ch("arr_stonegate", "stonegate_town", "The Gate of Stone",
		"You hear Stonegate before you see it: hammers, carts and a thousand people arguing about prices.\n\nThen the road turns and there it is, a town built into the mouth of a pass, with walls the colour of old bread and a gate so heavy that it takes eight oxen to close it. Nobody has closed it in forty years. Merchants sleep under its arch. Children dare each other to touch the chains.\n\nThe guard at the gate looks at your clothes, then your hands, then your eyes, which is the order guards always look in. 'Cultivator,' she says. It is not a question. 'There's a register. You sign it, you pay the tithe, you don't fight inside the walls. Anyone who fights inside the walls answers to the Stonegate Elders, and the Elders don't laugh.'\n\nBehind her, Stonegate breathes: inns, a market, a library with green shutters, an outpost on the cliff above. It is the first place in a long time that looks like it could hold you.",
		{ c("Sign the register with your real name", "Let them know who came.", 4, { insight = 2 }, "arr_stonegate_honest", "You signed Stonegate's register under your own name."),
			c("Sign with a name you make up on the spot", "Nobody needs to know yet.", 0, { insight = 3 }, "arr_stonegate_false", "You signed Stonegate's register under a false name."),
			c("Walk in with the merchants and skip the register", "She is busy. You are quick.", -3, { stones = 1 }, "arr_stonegate_slipped", "You slipped into Stonegate without signing anything.") }) },
	{ "sealed", ch("arr_sealed", "sealed_throne_gate", "Where the World Was Closed",
		"The Sealed Throne is not a building. It is a wound that someone made into a door.\n\nThe ground slopes down toward it for a mile, as if the land itself were leaning in to listen. Grass grows grey here. Birds fly around the place, never over it. At the bottom stands a gate of pale, seamless stone, taller than any tree, with no handle, no hinge and no seam, and the air in front of it hums at a pitch you feel in your teeth.\n\nYou are not the first to come. The slope is scattered with what the others left: a sword planted in the ground and rusted to its hilt, a ring of burned-out campfires, a name scratched into a rock over and over, smaller each time.\n\nSomething behind the gate knows you are here. You can't say how you know that. You just do.",
		{ c("Kneel, and wait to be noticed", "Old things like manners.", 5, { insight = 3 }, "arr_sealed_knelt", "You knelt before the Sealed Throne's gate."),
			c("Put your palm flat on the stone", "If it wants to know you, let it.", 0, { qi = 0.2 }, "arr_sealed_touched", "You touched the gate of the Sealed Throne, and it was warm."),
			c("Add your name to the rock with all the others", "Whoever comes next should know you were here.", 1, { insight = 2 }, "arr_sealed_named", "You scratched your name on the rock by the Sealed Throne.") }) },
	{ "shattered", ch("arr_waystone", "shattered_waystone", "The Shattered Waystone",
		"Every road in this country used to start at the Waystone. Now it is in pieces, and the roads still come here out of habit, like old dogs to a master's grave.\n\nThe stone was as tall as a watchtower once. Something split it from crown to root, and the halves fell away from each other and lie in the grass, each covered in the carved names of a hundred towns. Travellers camp in the gap between them. They say that if you sleep there, you dream of the road you should have taken.\n\nA woman is selling tea from a pot balanced on a broken corner of the stone. 'First time?' she says, and pours you a cup before you can answer. 'Everyone ends up here. Nobody means to. Sit. The road will still be there when you're done.'",
		{ c("Sleep in the gap between the stones", "See which road you dream of.", 0, { insight = 4 }, "arr_waystone_slept", "You slept in the gap of the Shattered Waystone and dreamed of another road."),
			c("Pay for the tea and ask about the roads", "Tea-sellers know everything.", 2, { insight = 2 }, "arr_waystone_tea", "The tea-seller at the Waystone told you where the roads go."),
			c("Find the name of the town you came from", "It must be carved here somewhere.", 1, { qi = 0.1 }, "arr_waystone_home", "You found your home town's name on the broken Waystone.") }) },
	{ "dark", ch("arr_ravine", "dark_ravine", "Into the Dark Ravine",
		"The Dark Ravine is a crack in the world wide enough to swallow a city, and so deep that noon never reaches the bottom.\n\nThe way down is a stair cut into the cliff by people nobody remembers. It has no rail. The steps are worn into bowls by feet, and the bowls hold rainwater that has gone black. Halfway down, the light changes. The sky becomes a thin bright line far above, and the walls start to glitter with veins of something that is not quite stone.\n\nAt the bottom, people live. You did not expect that. Lamps hang from ropes. Houses are built into the rock like swallows' nests. A boy with no shoes watches you come off the last step and calls something over his shoulder, and a dozen doors open at once.",
		{ c("Raise your empty hands", "Show them you come in peace.", 4, { insight = 2 }, "arr_ravine_peace", "You came into the Dark Ravine with empty hands."),
			c("Ask the boy who is in charge here", "Children always know.", 1, { insight = 3 }, "arr_ravine_asked", "A barefoot boy in the Dark Ravine told you who rules below."),
			c("Let your Qi rise so they know what you are", "Better they fear you now than test you later.", -3, { qi = 0.15 }, "arr_ravine_feared", "You let your Qi rise on arrival in the Dark Ravine, and the doors closed again.") }) },
	{ "northern", ch("arr_caves", "northern_cave_l1", "The Northern Caves",
		"The north wind does not stop at the cave mouth. It goes in, and it howls in there like something that lost its way a thousand years ago.\n\nYou follow it. The first chamber is as big as a temple hall and full of icicles that hang from the roof like teeth. Hunters have left marks on the walls: arrows that point deeper, crosses for dead ends, and in one place a small drawing of an eye with a line through it. Nobody draws that for fun.\n\nFurther in, the ice gives way to bare black stone that is warm to the touch. Somewhere below, water is running. Somewhere further below, something is breathing, slow and deep, and the whole mountain breathes with it.",
		{ c("Follow the hunters' arrows", "They came back. That's worth something.", 2, { insight = 2 }, "arr_caves_arrows", "You followed the hunters' marks into the northern caves."),
			c("Go toward the warm stone and the breathing", "Whatever it is, it is why you came.", 0, { qi = 0.2 }, "arr_caves_deep", "You went toward the breathing under the northern caves."),
			c("Add a mark of your own for whoever comes after", "The caves should remember you were kind.", 3, { insight = 1 }, "arr_caves_marked", "You left a hunter's mark in the northern caves for the next traveller.") }) },
	{ "formation", ch("arr_formation", "formation_perimeter", "The Edge of the Great Formation",
		"You know you have reached the formation when your shadow stops matching you.\n\nIt lags. Only by a heartbeat, but it lags, and when you stop walking it takes one more step on its own. The air is full of faint lines, like threads of spider silk in morning light, stretching away in perfect arcs over the hills. Where they cross, the grass grows in circles. Where they knot, nothing grows at all.\n\nSomeone built this. Someone with more patience than any mountain, drawing a shape across a whole province to hold something in, or keep something out. Nobody alive agrees which.\n\nA post stands at the edge with a board nailed to it. Someone has painted on it, in a hurry: DO NOT RUN. IT NOTICES RUNNING.",
		{ c("Walk in slowly, exactly as the sign says", "Some advice is written in blood for a reason.", 2, { insight = 3 }, "arr_formation_slow", "You walked into the great formation slowly, as the sign said."),
			c("Study the lines before you go in", "A formation is a sentence. Read it.", 0, { insight = 5 }, "arr_formation_read", "You studied the threads of the great formation before entering."),
			c("Run, to see what it does", "You have to know.", -2, { qi = 0.25 }, "arr_formation_ran", "You ran at the edge of the great formation, and it noticed.") }) },
	{ "cold", ch("arr_cold", "cold_peak", "The Cold Peak",
		"Above the last tree there is only rock, and above the rock there is only the Cold Peak, white and silent and so bright in the sun that it hurts to look at.\n\nThe cold here is not weather. It is a presence. It finds the gaps in your clothes and then the gaps in your Qi, and it presses in patiently, the way water presses on a dam. Your breath freezes in front of your face and falls to the snow with a faint tinkle.\n\nOn the ridge, a line of figures sits cross-legged in the snow, perfectly still. Cultivators. Some have been here so long that the snow has built up over their shoulders like white cloaks. One of them opens her eyes as you pass, looks at you for a long moment, and closes them again. You are not sure whether that was a welcome or a warning.",
		{ c("Sit in the snow beside them", "If they can bear it, so can you.", 1, { qi = 0.25 }, "arr_cold_sat", "You sat in the snow with the cultivators of the Cold Peak."),
			c("Light a fire, and share it", "Not everyone up here chose to suffer.", 4, { hp = 1 }, "arr_cold_fire", "You lit a fire on the Cold Peak and shared it."),
			c("Climb past them to the summit", "You didn't come to sit.", 0, { insight = 3 }, "arr_cold_summit", "You climbed past the sitting cultivators to the top of the Cold Peak.") }) },
	{ "eastern", ch("arr_east", "eastern_valley", "The Eastern Valley",
		"After weeks of hard country, the eastern valley opens in front of you like a hand.\n\nIt is green. Truly green, the kind of green that hurts your eyes after the dust. A river runs down the middle of it, slow and wide, and on both banks the ground is soft and full of flowers that close when your shadow touches them. Deer lift their heads to watch you and do not run.\n\nIt is beautiful, and something about it is wrong, and it takes you most of the afternoon to work out what. There are no farms here. No villages. Not one wisp of chimney smoke in a valley this rich. People have had a thousand years to settle in a place like this. Something has always stopped them.",
		{ c("Make camp by the river and watch", "Let the valley show you what it is.", 1, { insight = 3 }, "arr_east_watched", "You camped in the eastern valley and watched it at night."),
			c("Look for the ruins of whoever tried before", "Someone must have tried.", 0, { insight = 4 }, "arr_east_ruins", "You searched the eastern valley for those who tried to live there."),
			c("Drink from the river", "You're thirsty, and it looks clean.", 0, { qi = 0.2 }, "arr_east_drank", "You drank from the river in the eastern valley. It tasted of something old.") }) },
	{ "abandoned", ch("arr_abandoned", "abandoned_village", "The Village Nobody Lives In",
		"The houses are still standing. That is the worst part.\n\nIn most dead villages the roofs fall in and the weeds take over and it becomes ruins, which is sad but natural. This one is not like that. The doors are shut. The washing is still on the lines, bleached white by years of sun. A table in the square is set for a meal, with bowls and cups and chopsticks laid out neatly, all filled with dust.\n\nWhatever happened here happened in the middle of an ordinary day, between one moment and the next, and everybody simply stopped being here.\n\nOne door is open. Just one, at the end of the street, and a lamp is burning inside it that should have burnt out years ago.",
		{ c("Go to the open door", "Someone lit that lamp.", 0, { insight = 3 }, "arr_abandoned_door", "You went to the one open door in the abandoned village."),
			c("Clear the dust from the table and sit down", "Somebody should finish the meal.", 3, { insight = 2 }, "arr_abandoned_table", "You sat at the abandoned village's table, where the meal was never eaten."),
			c("Take what's useful from the empty houses", "The dead don't need it.", -3, { stones = 2 }, "arr_abandoned_looted", "You went through the empty houses of the abandoned village.") }) },
	{ "sect", ch("arr_war", "sect_warzone", "Where the Sects Are at War",
		"You smell it first: smoke, and under the smoke, the sweet heavy smell of too many bodies left too long.\n\nThen you come over the hill and see the valley, and you understand why the roads were empty. Two sects have turned it into a board for their game. Banners on one ridge, banners on the other, and between them a mile of torn ground where the farms used to be. Craters from techniques. A forest burned in a perfect circle. A river running the wrong colour.\n\nA farmer is sitting at the edge of what used to be his field, mending a fence that no longer encloses anything. He does not look up. 'If you're with the Blue Ridge, the camp is that way,' he says. 'If you're with the Red, it's that way. If you're with neither, then turn round, because they'll make you choose by sundown.'",
		{ c("Help him mend the fence", "Someone should, even now.", 5, { hp = 1 }, "arr_war_fence", "You helped a farmer mend a useless fence at the edge of the sect war."),
			c("Ask him which side did this to his farm", "You want to know before you choose.", 1, { insight = 3 }, "arr_war_asked", "A farmer told you who burned his fields in the sect war."),
			c("Go straight down into the middle of it", "Let them try to make you choose.", -1, { qi = 0.2 }, "arr_war_between", "You walked down into the middle of the sect war, belonging to no one.") }) },
	{ "ironveil", ch("arr_ironveil", "ironveil_town", "Ironveil",
		"Ironveil is a town that eats a mountain.\n\nIt has been doing so for three hundred years. The mountain is half gone now, its side cut open in great steps of red earth, and the town has grown up the steps behind it, house on house, chimney on chimney, until it looks like the mountain is wearing a crown of smoke.\n\nEverything here is iron-coloured: the roofs, the river, the people's hands. The miners come off shift as you arrive, hundreds of them, walking down the steps in silence with their lamps still lit, and the whole hillside twinkles like a sky turned upside down.\n\nAt the bottom of the steps, a man with a ledger is counting them. He counts them every night, a woman tells you. One night soon, the number will be wrong again.",
		{ c("Ask the counting man how many he lost this year", "Somebody should ask.", 3, { insight = 3 }, "arr_ironveil_count", "You asked Ironveil's counting man how many miners he had lost."),
			c("Go down into the mine with the next shift", "You want to see what eats them.", 0, { qi = 0.2 }, "arr_ironveil_mine", "You went down into the Ironveil mine with the night shift."),
			c("Find out who owns the mountain", "Somebody gets rich from all this.", 0, { stones = 1, insight = 2 }, "arr_ironveil_owner", "You learned who owns the mountain Ironveil is eating.") }) },
	{ "mountain", ch("arr_temple", "mountain_temple", "The Mountain Temple",
		"There are nine hundred and ninety-nine steps to the mountain temple. You know because a monk is sitting on every hundredth one, counting out loud as you pass.\n\n'Three hundred,' says the third one, without opening his eyes. 'You're breathing wrong.' 'Six hundred,' says the sixth. 'Better.' The ninth monk doesn't count at all. He just looks at you, and smiles, and stands up to walk the last ninety-nine with you.\n\nAt the top, the temple is smaller than you imagined, and older: grey wood, grey stone, a bronze bell green with age. There is nothing in the main hall at all. No statue, no altar, no gold. Just a floor worn smooth by ten thousand knees, and a window that looks out over the whole world.\n\n'People expect something,' the monk says. 'That is the first lesson. Sit wherever you like.'",
		{ c("Sit in the middle of the empty hall", "Expect nothing. See what comes.", 2, { insight = 4 }, "arr_temple_sat", "You sat in the empty hall of the mountain temple."),
			c("Ring the bell", "It looks like it hasn't been rung in years.", 0, { qi = 0.15 }, "arr_temple_bell", "You rang the old bell of the mountain temple, and every monk on the steps looked up."),
			c("Ask the monk what the second lesson is", "You didn't climb all this way for the first.", 1, { insight = 3 }, "arr_temple_asked", "You asked the mountain temple's monk for the second lesson.") }) },
	{ "first", ch("arr_archive", "first_archive", "The First Archive",
		"The First Archive has no door. You walk up to where a door should be, and then you are inside, and you can't remember the step in between.\n\nIt is quiet in the way deep water is quiet. Shelves rise into a dark that has no roof, and the shelves are not full of books. They are full of everything: stones with writing on them, knotted cords, glass rods that glow when you look at them, a bird's nest woven from silver wire, the dry skull of something with too many eyes. Every object is labelled in a hand so small and so careful that it must have taken a lifetime to write one.\n\nFrom somewhere above, a voice says, mildly, 'Please do not touch anything. Everything here remembers who touched it.'",
		{ c("Bow to the voice and ask to be shown around", "A guest who asks is a guest who learns.", 3, { insight = 4 }, "arr_archive_asked", "You asked the voice of the First Archive to show you around."),
			c("Read the nearest label very, very carefully", "Without touching. As asked.", 1, { insight = 3 }, "arr_archive_read", "You read one label in the First Archive and could not stop thinking about it."),
			c("Touch something anyway", "Let it remember you.", -2, { qi = 0.25 }, "arr_archive_touched", "You touched something in the First Archive, and it remembered you.") }) },
	{ "demon", ch("arr_market", "demon_market", "The Demon Market",
		"The Demon Market only opens at night, and only for people who already know where it is. You know now. You will never be able to un-know it.\n\nIt is held in the ruins of an old city, among broken columns and roofless halls, by the light of a thousand lanterns made of thin coloured skin. Everything is for sale. Pills that make you strong. Pills that make you forget. Swords that are still a little bit alive. A man is selling years: you can buy one, he says, or sell one, and the price changes with the moon.\n\nNobody here uses their real face. Masks, veils, glamours, faces borrowed for the night. A stallholder with the head of a smiling fox leans over her counter as you pass and says, 'New, aren't you? First rule: never say yes to anything you haven't heard all of. Second rule: everything is heard all of, eventually.'",
		{ c("Buy a mask before you go any further", "When in the Demon Market...", 0, { insight = 2 }, "arr_market_mask", "You bought a mask at the Demon Market's edge."),
			c("Ask the fox-headed woman what she sells", "She seems to want you to.", 0, { insight = 3 }, "arr_market_fox", "The fox-headed stallholder at the Demon Market told you what she sells."),
			c("Walk through without stopping, and say yes to nothing", "Look. Don't touch. Don't buy.", 2, { qi = 0.1 }, "arr_market_nothing", "You walked through the whole Demon Market and said yes to nothing.") }) },
	{ "cursed", ch("arr_cursed", "cursed_village", "The Cursed Village",
		"The people of this village are alive. That is the first thing you notice, and you are surprised to be relieved.\n\nThe second thing you notice is that none of them have shadows.\n\nThey go about their day as if nothing were wrong: drawing water, beating rugs, shouting at children. But the noon sun falls on them and nothing falls behind them, and when they pass you in the street they look at your shadow the way a hungry man looks at a meal. Nobody says a word about it. Nobody has to.\n\nAn old woman sitting on a step beckons you over. 'Don't stay past dark,' she whispers. 'At dark, they come back for the rest of us.' She does not say who they are. She glances at your shadow and then quickly away, and her hands are shaking.",
		{ c("Ask her who took their shadows", "Somebody has to ask.", 2, { insight = 3 }, "arr_cursed_asked", "An old woman in the cursed village told you who took the shadows."),
			c("Stay past dark to see what comes", "Whatever it is, you want to face it.", 0, { qi = 0.2 }, "arr_cursed_stayed", "You stayed in the cursed village after dark."),
			c("Keep your shadow close and keep moving", "Some places want something from you.", 0, { insight = 2 }, "arr_cursed_wary", "You kept your shadow close in the cursed village.") }) },
	{ "ninefold", ch("arr_ferry", "ninefold_ferry_docks", "The Ninefold Ferry",
		"The river here is so wide that the far bank is a rumour. Nine ferries cross it, and each goes somewhere different, even though they all leave from the same dock and point the same way.\n\nThe ferrymen sit in a row on upturned barrels with their backs to the boats, saying nothing to each other. Each wears a different colour. Each charges a different price, and none of them will say where they go. 'You'll see when you get there,' says the one in red. 'That's what the price is for.' The one in grey says nothing at all and charges nothing, and nobody ever takes his boat.\n\nAlong the dock, people wait with their bags, staring at the nine boats, trying to choose. Some of them, a dockhand tells you, have been waiting for years.",
		{ c("Ask each ferryman one honest question", "Nine boats, nine answers.", 1, { insight = 4 }, "arr_ferry_asked", "You asked each of the nine ferrymen one honest question."),
			c("Talk to the people who have waited for years", "They must know something.", 3, { insight = 2 }, "arr_ferry_waiters", "You sat with the people who have waited years at the Ninefold Ferry."),
			c("Sit on the grey ferryman's boat, just to see", "Free is the most expensive price there is.", 0, { qi = 0.15 }, "arr_ferry_grey", "You sat in the grey ferryman's boat. He looked pleased.") }) },
}
-- which locations count as each place (prefixes of the location id)
local WHERE = { stonegate = { "stonegate" }, sealed = { "sealed_throne_gate", "sealed_throne_interior" }, shattered = { "shattered_waystone" }, dark = { "dark_ravine" },
	northern = { "northern_cave" }, formation = { "formation" }, cold = { "cold_peak" }, eastern = { "eastern_valley" }, abandoned = { "abandoned_village" }, sect = { "sect_warzone" },
	ironveil = { "ironveil" }, mountain = { "mountain_temple" }, first = { "first_archive" }, demon = { "demon_market" }, cursed = { "cursed_village" }, ninefold = { "ninefold" } }
M.BY = {}
for _, a in ipairs(ARR) do M.BY[a[1]] = a[2] end
function M.placeOf(loc)
	loc = tostring(loc or "")
	for key, ps in pairs(WHERE) do for _, p in ipairs(ps) do if loc:sub(1, #p) == p then return key end end end
	return nil
end

-- ───────────────────────────── the side roads come back
local RET = {
	need = { ch("ret_need", "road", "The Boy, Grown",
		"There is a young man waiting at the side of the road, and it takes you far too long to recognise him.\n\nHe has grown. Not just taller: harder, quieter, with a cultivator's stillness in the way he stands. The boy who ran after you to tell you that things got worse after you left has become someone who doesn't need to run after anyone.\n\n'I said I'd find you,' he says. 'You probably don't remember. I remember everything about that day.' He looks at you for a while, as if he is measuring you against a picture he has carried for years. 'I started cultivating because of you. I wanted to know what it felt like to be strong enough to walk past people.'\n\nHe smiles a little. It's hard to tell what kind of smile it is.\n\n'Now I know,' he says. 'So I wanted to ask you something. Was it worth it?'",
		{ c("Tell him the truth: you don't know", "It's the only honest answer.", 3, { insight = 4 }, "ret_need_truth", "You told the boy from the side road that you didn't know if it was worth it."),
			c("Tell him you were wrong to walk past", "He deserves to hear it.", 6, { insight = 2 }, "ret_need_sorry", "You told the boy, now grown, that you were wrong to walk past."),
			c("Tell him strength doesn't owe anyone anything", "He wanted to know what it feels like. Now he knows.", -5, { qi = 0.2 }, "ret_need_cold", "You told the boy, now grown, that strength owes no one anything.") }, { noInstants = true, returning = "need" }) },
	known = { ch("ret_known", "road", "The Borrowed Coat Again",
		"You catch the coat out of the corner of your eye in a crowded street: the same borrowed coat, a little more patched, on the same thin shoulders.\n\nThe cultivator who learned what you skipped has done well for themselves. They are travelling with two servants now, and people step out of their way. When they see you, their face goes through surprise and caution and finally settles on amusement.\n\n'You again,' they say. 'I've been thinking about you. Everything I know that's worth knowing, I learned from places you walked through too fast. You've been very good for my career.' They tilt their head. 'I've been following you, a little. Do you mind? You leave such interesting things behind.'",
		{ c("Offer to work together from now on", "Two pairs of eyes. Fair shares.", 2, { insight = 4 }, "ret_known_partner", "You and the cultivator in the borrowed coat agreed to share what you find."),
			c("Tell them to stop following you", "Some people need a clear line.", 0, { insight = 2 }, "ret_known_warned", "You told the cultivator in the borrowed coat to stop following you."),
			c("End it here, before they learn too much", "They already know too much.", -6, { qi = 0.3 }, "ret_known_killed", "You ended the cultivator in the borrowed coat.") }, { noInstants = true, returning = "known" }) },
	rival = { ch("ret_rival", "road", "Good Boots, Better Smile",
		"The rival with good boots is sitting on a fence by the road, eating an apple, as if they have been waiting for you all morning. They probably have.\n\nThey look different. The smile is the same, but there is a scar through one eyebrow now, and a sect's badge on their collar that wasn't there before. 'Don't look so pleased,' they say. 'I'm not here to fight. I'm here to tell you something, which is worse.'\n\nThey throw the apple core into the ditch. 'The ones above us have started to notice you. My sect has your name on a list. It's not a good list.' They jump down off the fence. 'I could have let you find out on your own. I thought about it for a long time. But I'd rather beat you myself, someday, properly. So. Consider this a debt.'",
		{ c("Thank them and mean it", "A rival who warns you is rarer than a friend.", 4, { insight = 3 }, "ret_rival_thanked", "Your rival warned you about the list, and you thanked them."),
			c("Ask what's on the list next to your name", "You want details.", 0, { insight = 4 }, "ret_rival_list", "Your rival told you what their sect's list says about you."),
			c("Tell them you'll be ready when they come", "And that they won't win.", 0, { qi = 0.2 }, "ret_rival_ready", "You told your rival you'll be waiting, and they laughed.") }, { noInstants = true, returning = "rival" }) },
}

function M.install(STEPS)
	for _, a in ipairs(ARR) do STEPS[a[2].id] = a[2] end
	for _, r in pairs(RET) do STEPS[r[1].id] = r[1] end
	STEPS.ret_known.choices[3].fight = { name = "The cultivator in the borrowed coat", realm = 1 }          -- a kill is always a fight
end

-- called from go() on the way to chapter `id`. Returns a chapter to play first, or nil.
function M.due(G, id, STEPS, quiet)          -- part 54: quiet = something cut in a moment ago; the side roads wait, a great place does not
	local st = STEPS[id]
	if type(st) ~= "table" or G.flags.arcReturn or st.ending or st.crossroads or st.arcTitle or st.arrival or st.skipDetour or st.returning or (st.isHub and id ~= "archive_entrance") then return nil end          -- part 72: the first hall of the Archive has a passage in front of it
	if st.location == "void" or st.location == "real_world" then return nil end
	G.flags.arrived = G.flags.arrived or {}
	G.flags.arrN = (G.flags.arrN or 0) + 1
	-- the side roads come back, about eight chapters after you met them
	G.flags.retAt = G.flags.retAt or {}
	for kind, r in pairs(RET) do
		if G.flags.skDone and G.flags.skDone[kind] and not G.flags["ret_" .. kind .. "_seen"] then
			G.flags.retAt[kind] = G.flags.retAt[kind] or (G.flags.arrN + 8)
			if not quiet and G.flags.arrN >= G.flags.retAt[kind] then
				G.flags["ret_" .. kind .. "_seen"] = true
				return r[1].id
			end
		end
	end
	-- the first time you reach a great place
	local key = M.placeOf(st.location)
	local here = M.placeOf(G.flags.storyLocation)
	local a = M.BY[key]
	if a and not G.flags.arrived[key] and key ~= here then          -- part 61: nobody arrives for the first time in a place they have already been, or twice over
		local been = tostring(id):match("_arrive$") or tostring(id):match("_path$")
		if not been then for v in pairs(G.storyFlow and G.storyFlow.visited or {}) do local s = v ~= id and STEPS[v]; if type(s) == "table" and s.location and not s.arcTitle and M.placeOf(s.location) == key then been = true; break end end end
		if been then G.flags.arrived[key] = true; a = nil end
	end
	if a and not G.flags.arrived[key] and key ~= here then
		G.flags.arrived[key] = true
		return a.id
	end
	if a and key == here then G.flags.arrived[key] = true end          -- you started here: no arrival needed
	return nil
end

return M
