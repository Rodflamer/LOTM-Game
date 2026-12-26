-- XianDepth (v28 phase C, round 1): novel-style depth for every chapter, from WORLD_BIBLE.md.
--   D.open(G, step, body)   puts the place in front of the chapter: what it looks like, smells and sounds like, who is there.
--                           The weather and the light follow your alignment; HARD mode is colder and says less.
--                           Named people (the six) are described when you meet them; each trial gets its own body.
--   D.look(G)               how you look now: realm, path, alignment, home (the Self tab shows it)
local RS = game:GetService("ReplicatedStorage")
local D = {}

local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end
local function pick(t, seed, salt) return t[(hash(seed .. salt) % #t) + 1] end
local function core() return require(RS:WaitForChild("XianCore")) end

-- ─────────────────────────────────────────────── places: sight, sense, people (by place kind)
local P = {
	town = {
		see = { "Tile roofs step down the hill, black with old rain, and paper lanterns hang between them on strings that sag.",
			"The main street is packed earth, rutted by carts, with stalls leaning on each other like tired men.",
			"A gate tower with a crooked sign watches the road; under it, a guard eats noodles and watches nothing.",
			"Washing hangs between the upper windows, and somewhere above, a bird in a cage is singing to the sky it can't have.",
			"The teahouse has three floors and the third leans a little, as if listening to the second.",
			"Shutters come down one after another along the street, like a row of eyes closing.",
			"A well stands in the middle of the square, its rope worn thin, its stone lip shiny from elbows.",
			"Laundry steam, lantern smoke and breath all go up together and make one low cloud over the roofs." },
		sense = { "It smells of frying dough, wet ash and horses.", "A bell sells something two streets away; a child laughs and is hushed.",
			"Charcoal smoke, ginger, and under it the river, which smells of everyone's business.", "Abacus beads clatter from a doorway like small rain.",
			"Someone is chopping cabbage, fast and even, behind a wall.", "Hot chestnuts, wet dog, cheap ink." },
		who = { "Porters, sect boys in borrowed silk, an old woman counting eggs. Nobody looks at you for long, and everybody looks once.",
			"A cultivator walks through and the crowd opens for him without being asked.", "Children follow a juggler. Their mothers follow the children.",
			"Merchants, beggars, a matchmaker with a red umbrella, and a dog that thinks it owns the street." },
	},
	temple = {
		see = { "Ninety-nine steps, worn into bowls by knees and feet, climb to a hall with a moss-green roof.",
			"Incense coils hang from the beams like sleeping snakes, each burning its slow red eye.",
			"A bronze bell as tall as a man, green with age, with a crack the monks pretend not to see.",
			"The courtyard pines are older than the temple, and they lean towards the hall as if they want to come in." },
		sense = { "Sandalwood and cold stone.", "Somewhere, a wooden fish is being struck, slow, like a heart that has decided not to hurry.",
			"The quiet is so deep your own breathing sounds rude.", "Wax, old paper, and rain that came through the roof last spring." },
		who = { "Novices sweep leaves that will fall again tomorrow. They sweep anyway.", "A monk with a shaved head and a soldier's scars feeds the temple cats.",
			"Pilgrims kneel in a row, each asking for something different from the same statue." },
	},
	between = {          -- part 41: the gray place between worlds
		see = { "Gray in every direction, flat as paper, with no horizon to rest your eyes on.", "The ground is the colour of ash and gives slightly under your feet, like a held breath.",
			"Far off, shapes stand in the gray: a doorway, a tree, a house you lived in once. They are never closer when you look again.", "There is light, but nothing casts a shadow. Not even you." },
		sense = { "No smell at all, which is worse than any smell.", "Sound goes a short way and then stops, as if it has been caught.", "The Qi here does not move. It waits, the way water waits in a bowl." },
		who = { "No one. Then, at the edge of hearing, Xian humming something you almost know.", "Just you, and the feeling that the gray is listening.", "Footprints lead away from you. They are yours, and you have not made them yet." },
	},
	wild = {
		see = { "Pines grip the cliff with roots like fingers, and below them the valley is full of mist up to the brim.",
			"The trail is a pale thread through bamboo so tall the light comes down green.",
			"A waterfall falls a long way and arrives as rain.", "Grey peaks stand in rows, each fainter than the last, like old men waiting to be painted.",
			"The grass on the ridge is silver on one side and green on the other, and the wind keeps turning it over.",
			"A stream comes down over black stones, cold enough to make your teeth ache just looking at it.",
			"Old cedars stand so close together that it is evening underneath them at noon.",
			"A burnt tree stands alone on the slope, split by some old lightning, with one green branch.",
			"The path goes up in steps that nobody cut, root by root and stone by stone.",
			"Below you the cloud lies flat as a lake, with two or three peaks standing in it like islands.",
			"Boulders the size of houses sit about the hillside as if someone had meant to come back for them." },
		sense = { "Resin, wet stone and the cold metal smell of coming snow.", "A crane calls once and the whole valley listens.",
			"The Qi here is thick enough to taste: green, like crushed leaves.", "Insects, water, and very far off, something large breathing.",
			"Moss, leaf rot, and a sweetness you can't place.", "A branch cracks. Then nothing, for much too long.", "Your ears ache a little from the height.",
			"The wind goes through the trees in one long breath, and stops." },
		who = { "No one, and then a woodcutter, who nods at you as if he has been expecting you for years.", "Spirit beasts watch from the trees and decide you are not worth it.",
			"A hermit's smoke rises from somewhere you can't see.", "Just you, and the feeling of being looked at by the mountain.",
			"Deer lift their heads, consider you, and go back to eating.", "Old snares hang by the path, and none of them have caught anything in years.", "Three stones have been piled at the turning, by someone who wanted to be followed." },
	},
	ruin = {
		see = { "Broken columns lie in the grass like the bones of something that fell from a great height.",
			"Roots have opened the floor tiles, and under them is older floor, and under that, older still.",
			"Script runs round the walls in a hand no living scholar can read. Some of it has been scratched out, carefully, by someone who could.",
			"A stone gate stands alone in a field, with no wall on either side of it, and the grass does not grow in its shadow." },
		sense = { "Dust, bat droppings, and a faint smell of burning that is a thousand years old.", "The wind makes a low note in the broken pillars, always the same note.",
			"Your Qi slows here, as if it has walked into deep water." },
		who = { "Grave-robbers have been here; their footprints go in and some of them come out.", "Nobody. The ruin does not feel empty.",
			"A scholar with ink on her sleeves is copying the walls by lamplight and does not want company." },
	},
	war = {
		see = { "Banners stand in the mud with no one holding them, the colours of three sects you know and one you don't.",
			"Smoke lies along the valley floor in a long grey snake.", "The field is churned to brown soup and full of things that used to be in order." },
		sense = { "Blood, wet iron, burnt hair.", "Crows argue. A drum somewhere keeps time for nobody.", "The Qi is torn here, ragged, like cloth caught on nails." },
		who = { "The wounded call for their mothers in four dialects.", "Deserters in good boots, walking fast in the other direction.",
			"A camp follower is selling soup out of a helmet, and doing well." },
	},
	-- part 61: the Sealed Throne has nobody in it, and its gate is out of doors
	water = {          -- part 67: Mire's Rest, and the lake it stands in
		see = { "The water's black and flat, and it goes all the way to the sky.", "A tower leans up out of the lake with somebody's washing on it.", "There are lamps along the planks, burning green, and every one of them has another one underneath it.", "A bell-boat goes by, with nobody in it, on the end of its rope.", "Down between the boards you can see a chimney.", "Nets hang along the rail, and they've been mended so often that they're all mends." },
		sense = { "It smells of old iron and fish-oil.", "Everything creaks. You stop hearing it after a day, and then you hear it again.", "The planks give a little under you, like a bed.", "The air's as warm as breath.", "Somebody's coughing, two roofs away." },
		who = { "Divers sit in a row with their feet hanging over, passing one mug along and back.", "An old woman lets down a basket on a string, and waits, and pulls it up again.", "Two children are fishing through a hole in the floor.", "A man paints a number on a post, and looks at it, and doesn't like it.", "Someone's asleep in a coil of rope." },
	},
	under = {          -- part 67: the drowned city
		see = { "There's a street, and there are doors along it, and every door's shut.", "A sign hangs over a shop. It still says OPEN.", "Weed has grown up the lamp-posts, and it all leans the same way.", "There's a flight of steps with a groove worn in the middle by people going to work.", "Light comes down in one long stripe, a very great way, and stops before it gets to you.", "A cart stands at the kerb, with its shafts down, waiting for a horse." },
		sense = { "You can hear your own heart, and something else's.", "It's very quiet, and it isn't empty.", "It tastes of pennies.", "The cold comes in patches, like rooms.", "There's one low note, and you feel it more in your teeth than your ears." },
		who = { "Something goes by at the end of the street, as long as a barn, and turns the corner.", "A fish looks out of an upstairs window.", "Nobody. There are a great many shoes.", "An otter passes you, going somewhere, with a look of being late.", "Small pale things hang in a doorway like coats." },
	},
	tgate = {
		see = { "The plateau is as flat as a table, and swept, and there isn't anything on it to do the sweeping.", "The white stone goes up and up, and the clouds go round it.", "There are four sets of footprints in the frost in front of the gate, and none of them goes back." },
		sense = { "The humming is so low that you get it through your knees.", "The wind stops ten feet from the stone, as if it had been told.", "It's cold, and it smells of nothing at all. You hadn't known that places could." },
		who = { "Your own shadow points at the door, whatever the sun is doing.", "A long way off there's a hawk. It has come as near as it's going to." },
	},
	thall = {
		see = { "The far end is so far away that it's a different colour.", "The floor's black, and so well polished that you're walking on the soles of your own feet.", "There are niches all along the walls, for lamps. No one has needed to light them." },
		sense = { "Every footstep comes back to you twice, a little late, like a servant.", "The air tastes as if it has been kept in a box.", "It's so quiet that you can hear the others blink." },
		who = { "The painted people on the walls have got very good at not looking at you.", "The Warden's dust has a clean ring in it, where it knelt." },
	},
	throne = {
		see = { "The hall is so long the far end is blue with distance, and the throne at the end of it is small, as if it has been put down there and forgotten.",
			"Pillars of red lacquer, each wrapped in a gold dragon with its eyes painted shut.", "The floor is black stone polished until you walk on your own reflection." },
		sense = { "Cold. Incense that costs a village a year.", "Every footstep comes back to you twice, a little late, like a servant.",
			"Silence, but the expensive kind, held in place by a hundred people trying not to breathe." },
		who = { "Ministers in rows like chess pieces, each watching the next.", "Eunuchs with soft voices and hard eyes.", "Guards who do not blink, because blinking is a choice they gave up." },
	},
	archive = {
		see = { "Shelves run up into the dark further than the lamplight reaches, and further than the ceiling should.",
			"Scrolls are stacked like firewood; a ladder on wheels stands where someone left it a century ago.",
			"A reading desk with a cup of tea on it, still warm, and no one in the chair." },
		sense = { "Paper, mould and lamp oil.", "A page turns somewhere, slowly, in a room with no one in it.", "The dust here has a taste: dry, and faintly bitter, like old arguments." },
		who = { "A librarian with no eyebrows who looks at you as if you are overdue.", "Students asleep on their arms with ink on their cheeks.",
			"Something small that runs between the shelves and is not a rat." },
	},
	road = {
		see = { "The road runs straight to the horizon and then, out of politeness, a little further.", "A milestone with the distance rubbed off by a thousand thumbs.",
			"An inn at a crossroads, its sign creaking: one side says WELCOME, the other says NOTHING.", "Willows along a canal, and a barge going nowhere quickly.",
			"Fields on both sides, flooded and still, with the whole sky lying in them.", "A stone bridge with one lion missing, and the other looking for it.", "Wheel ruts, deep as your shin, from a hundred years of people in a hurry." },
		sense = { "Dust, dung and dry grass.", "Cart wheels, a mule's complaint, a song about a girl from somewhere else.", "The wind brings rain from the next province before it brings the clouds." },
		who = { "Travellers, all going somewhere they think is better.", "A tax collector and his two large friends.", "A pilgrim walking barefoot as penance, and enjoying it more than he should." },
	},
	cave = {
		see = { "One lamp, and its light gets only a little way into the dark before it gives up.", "Stalactites drip into stone basins worn smooth by ten thousand years of patience.",
			"The walls are scratched with tally marks: someone counted days here, then stopped." },
		sense = { "Wet stone and bat musk.", "Water drips, and each drop sounds like a question.", "The Qi here is old and cold and very still, like a pond under ice." },
		who = { "Just you, your breath, and the dark.", "A cultivator in seclusion, so still that moss has started on her sleeves." },
	},
}
-- weather and light: by alignment, with a cold set for HARD
local SKY = {
	kind = { "Late sun lies along everything, yellow as butter.", "A thin moon has come up early and stays to watch.", "The rain has just stopped, and everything drips and shines.", "Morning comes up gold and clean.", "The light is soft today, as if the world has decided to be patient with you.", "Spring rain, warm, the kind that makes things grow." },
	none = { "High cloud, white light, no shadows to speak of.", "It rained in the night. It might again.", "The day has got stuck somewhere in the middle of the afternoon.", "Mist hangs in the low places and will not lift.", "The sky is the colour of a sword that has not been cleaned.", "Wind, from no particular direction." },
	cruel = { "No birds. You notice it all at once.", "The clouds are low and yellow, like an old bruise.", "The light goes early here, as if it would rather not see.", "The sun sets red and stays red too long.", "It is dusk, and the shadows are longer than the things that cast them.", "The air is heavy, like the moment before a storm that does not come." },
	hard = { "Grey sky. Cold rain. Nobody is outside who has a choice.", "Frost on everything. Your breath hangs in front of you like a debt.", "It is cold, and the cold is not personal, which is worse." },
}

-- the six people, as you first see them
local WHO = {
	["Ash-Mother"] = "Ash-Mother is a woman in grey, thin as a broom, with grey ash in the lines of her hands and eyes that never seem to be on the children and never miss one of them. Her Qi is banked low, like a fire kept in overnight. She speaks little and asks for nothing.",
	["Old Huo"] = "Old Huo is bent over a furnace no bigger than a teapot. His right hand is a knot of burn scars and he uses it anyway. He smells of burnt sugar and something much stronger, and his eyes go to your meridians before your face.",
	["Lan Qiu"] = "Lan Qiu wears a coat that was made for someone taller and a hood she never lowers. A long bundle wrapped in oilcloth lies across her knees. Her Qi is a held breath: sharp, silent, ready. She will not draw first.",
	["Brother Nothing"] = "Brother Nothing is a monk with his eyes bound in white cloth, who still turns to look at you. His robe is patched with other people's robes. When he speaks it is quietly, and he never says anything he does not mean.",
	["Pebble"] = "Pebble is hard to describe and easy to remember: young or old depending on the light, with a small grey stone always somewhere in their fingers. They grin like someone who has already seen how the game ends.",
	["Zhou the Third"] = "Zhou the Third dresses plainly on purpose, which is the most expensive way to dress. He holds a ledger he isn't reading. He remembers every debt, including the ones people owe themselves.",
}
-- the 25 trials share an opening; this is what each one does to the body
local TRIAL = {
	["Eye of the Abyss"] = "Your left eye has gone black to the edge, and in the dark of it you can see things that are not lit.",
	["Body of Ash"] = "Your skin is grey and warm, and where you touch wood it smokes a little.",
	["Beast Blood Awakening"] = "Your blood runs hot and loud. Dogs go quiet when you pass, and you can smell fear like smoke.",
	["Primordial Chaos Body"] = "Your shadow does not match your shape any more. It has more arms, and is thinking about more.",
	["Clear Eye"] = "You see the threads of Qi in everything, thin and bright, like spider silk in morning light.",
	["Innate Dao Body"] = "When you sit still, the wind arranges itself around you, as if you were a stone in a stream.",
	["Dark Core Infusion"] = "Your core is a cold black pearl. When it turns, your fingertips frost.",
	["Enlightened Mind"] = "Thoughts come two at a time now, and the second one is usually right.",
	["Forest Blood"] = "Green veins show at your wrists. Seeds you carry in your pocket have started to sprout.",
	["Hundred-Herb Belly"] = "Poisons taste like spices. You could tell a herbalist which mountain their root grew on.",
	["Iron Skin"] = "Your skin has a dull sheen like a well-oiled blade, and needles bend on it.",
	["Unmarred Jade Body"] = "Old scars have gone. Your skin is cool and faintly green in candlelight, like good jade.",
	["Golden Gut"] = "You can tell what anything is worth by holding it. Coins feel warm, fakes feel cold.",
	["Ox Frame"] = "Your shoulders have widened. Doorframes are a negotiation now.",
	["Pure Healing Core"] = "Cuts close while you watch. Sick people feel better when you sit beside them, and you feel worse.",
	["Purified Meridians"] = "Qi goes through you like water through a clean pipe, without catching anywhere.",
	["Reforged Physique"] = "You were broken and set again, and the new shape is harder than the old.",
	["Saint's Bone"] = "Your bones hum faintly in the presence of evil, like a bell that has heard its note.",
	["Body of Scars"] = "Every scar you have is a lesson your body learned. You have a great many.",
	["Star-Map Body"] = "At night, faint points of light show under your skin in the shapes of constellations no one has named.",
	["Swift Bone"] = "Your bones are light as a bird's. You land from jumps without a sound.",
	["Thunder Marrow"] = "Your hair lifts in dry weather, and when you are angry the air smells of storms.",
	["Tidal Heart"] = "Your heartbeat rises and falls with the moon, and so does your strength.",
	["Body of the Wheel"] = "You remember things that happened to people who were not you. The wheel turns in your chest.",
	["Labourer's Marrow"] = "Work never tires you. You could carry a mountain a basket at a time, and you might.",
}

local function tone(G)
	local f = G.flags or {}
	if f.hard then return "hard" end
	local k = G.karma or 0
	return k >= 3 and "kind" or k <= -3 and "cruel" or "none"
end
local function offWorld(step)
	local loc = tostring(step.location or ""):lower()
	local id = tostring(step.id or "")
	return loc:find("real", 1, true) or loc:find("void", 1, true) or loc:find("white", 1, true) or id:find("^pm_") or id == "pregame" or step.crossroads
end

-- v28: the road remembers HOW you go. Every approach choice (XianWeb.widen) leaves a flag w_<chapter>_<approach>;
-- at 3, 6 and 10 of one kind, a later chapter opens with what that habit has made of you, once each.
local ECHO = {
	watch = { { 3, "You have started to notice things before anyone points them out: where people stand, what they keep glancing at.", { insight = 1 } },
		{ 6, "A guard at the crossroads tells his friend about you: 'That one doesn't miss much.' He says it like a warning.", { insight = 2 } },
		{ 10, "Watching has become how you breathe. Here you see the ambush before it is an ambush, and simply walk round it.", { qi = 0.1 } } },
	ask = { { 3, "People here have heard of the stranger who asks good questions. An old woman waves you over before you can ask her anything.", { karma = 1 } },
		{ 6, "Someone you once asked for directions has told the story twice since. Here they know your face and put the kettle on.", { insight = 2 } },
		{ 10, "You have asked so many people so many things that the roads talk back. A child runs up with a message: someone three towns away wants your advice.", { stones = 0.5 } } },
	alone = { { 3, "You have learned to walk without being noticed. Here nobody remembers you came in.", { qi = 0.05 } },
		{ 6, "Solitude has made you quiet inside. Your Qi settles faster when nobody is near, and nobody is.", { qi = 0.08 } },
		{ 10, "A hermit on the hill nods at you as one of his own. 'Most people need others to tell them who they are,' he says. 'You stopped needing that.'", { insight = 3 } } },
	pay = { { 3, "Word travels that you pay. The prices here go up a little when you walk in.", { stones = -0.2 } },
		{ 6, "A broker finds you before you find him. 'For you, special rates.' They are not special.", { stones = -0.3, insight = 1 } },
		{ 10, "Your money has bought you a name. Doors open before you knock, and some of the people behind them would sell you just as fast.", { stones = 1, karma = -2 } } },
	bluff = { { 3, "Someone here half-remembers a different name for you. You let them.", { stones = 0.2 } },
		{ 6, "A man stops you in the street: 'You told my cousin you were a sect elder.' You did. You talk your way out of this too, but it costs you.", { karma = -2 } },
		{ 10, "Your lies have started to meet each other on the road. Here two of them are sitting at the same table, waiting for you.", { karma = -3, insight = 2 } } },
	rush = { { 3, "You arrive before anyone expects you, again. It is becoming a habit.", { qi = 0.05 } },
		{ 6, "Speed has kept you alive. It has also left a trail of half-finished things behind you.", { body = 1 } },
		{ 10, "Your body has learned to move before your mind agrees. Here that saves your life once before you even know why.", { hp = true } } },
	train = { { 3, "Your forms have grown steadier. The children here copy your stance when they think you are not looking.", { body = 1 } },
		{ 6, "A sect scout watches you practise at dawn and writes something down.", { body = 1, insight = 1 } },
		{ 10, "Your training has worn a path in you, the way water wears stone. Here the ground seems to remember your feet.", { body = 2 } } },
	pray = { { 3, "You have said words for a lot of dead people now. Here the air is a little lighter when you arrive.", { karma = 1 } },
		{ 6, "A grieving family asks you to speak at a grave, because someone told them you do this. You do.", { karma = 3 } },
		{ 10, "The dead seem to know your name. Here a ghost steps aside to let you pass, and bows.", { karma = 3, insight = 2 } } },
}
function D.habits(G)
	local n = {}
	for k, v in pairs(G.flags or {}) do
		if v and type(k) == "string" and k:sub(1, 2) == "w_" then local a = k:match("_(%a+)$"); if a and ECHO[a] then n[a] = (n[a] or 0) + 1 end end
	end
	return n
end
local function echo(G)
	local n = D.habits(G)
	local best, bn = nil, 0
	for a, c in pairs(n) do
		for _, e in ipairs(ECHO[a]) do
			if c >= e[1] and not G.flags["echo_" .. a .. e[1]] and e[1] > bn then best, bn = { a, e }, e[1] end
		end
	end
	if not best then return nil end
	local a, e = best[1], best[2]
	G.flags["echo_" .. a .. e[1]] = true
	local got = ""
	pcall(function() got = require(RS:WaitForChild("XianStoryX")).apply(G, e[3]) or "" end)
	return e[2] .. (got ~= "" and ("  (" .. got .. ")") or "")
end
-- v28 part 20: endings remember the people of this life. On a good ending, an "Afterwards" passage built from
-- the road you actually walked (main-road companions whose chapters you visited) and from the world's memory
-- (friends, enemies, debts and the dead in G.world). Lines are worded to hold whatever you chose with them.
local ROAD = {
	{ "caravan_life", "Bao the merchant's got a story about you that he tells at every stop. It's longer each time, and by now there's a tiger in it. He's never charged for that one." },
	{ "outskirts_hunter", "Dao Wei's still got his kettle on, out at the edge of the wilds. If somebody new falls out of the sky, he gives them the good cup, and tells them that the last one took sugar." },
	{ "ruins_scholar_dialogue", "There's a new shelf up in the tower in the ruins. It has just the one thin book on it. The old scholar's left the last page blank, and he goes and looks at it on Sundays, in case." },
	{ "peak_ascetic_path", "The ascetic on the coldest peak said something, that winter. It was the first word he'd let go of for ten years. Everybody who climbs up there says that it was your name. He says that it was \"ow\"." },
	{ "temple_enlighten", "The old nun at the mountain temple still sits on that step that you'd swept. She tells every novice that it's dirty, and waits to see which of them looks." },
	{ "beast_spring", "The stag with the moss on its antlers still comes down to the spring. It puts its head up for every stranger, and has a good long look; and then it goes back to its drink. It isn't you." },
	{ "ironveil_elder", "They've cut a new mark on the oldest waystone, up in Ironveil. The miners argued over it for a week, and Bao Geng settled it in one word, and it's been spelt wrong." },
	{ "merchant_road_encounter", "There are three bandits on the eastern road who tell people about the day they picked the wrong traveller. They tell it so often that they've hardly time to rob anyone." },
	{ "cursed_village_investigation", "Nobody calls it the silent village now. There's a little girl who comes into that story, who'd talk in two voices at once; and so do you, about halfway through." },
	{ "stonegate_dao_witnesses", "There's a girl in Stonegate who once drew a fire in the sky that wasn't one. She does maps now. They're very good; and on all of them, right over to the east, there's a small pair of boots." },
	{ "archivist_wellbeing", "There's a page in the First Archive, written so small that nobody else can read it, about somebody who'd asked it if it was happy. It's got the answer on the back." },
	{ "mechanism_last_moment", "Shan, Riv and Bai Feng have each kept one thing out of the Northern Depths. They get together every year to have a row about what it means. It's a long way to come for a row. They all bring cake." },
}
local WORLD = {
	friend = { "%s, %s, called a baby after you. It's a big strong child, and it's heartily sick of being told why.",
		"%s, %s, has got a cup on the shelf that's yours. It's got a chip in it. There was a guest who used it once, and nobody's forgotten the look." },
	dead = { "%s, %s, is buried %s. There are flowers on it every spring. You'd only been going to leave them the once.",
		"You still turn round to tell things to %s, %s, who died %s. You've stopped minding. You tell them anyway." },
	foe = { "%s, %s, heard how it all came out, and didn't say a word for an hour. Then they laughed, just once, and went to feed the hens.",
		"%s, %s, still can't stand you. They've kept it up for years, in all weathers. You'd be quite worried if you heard that it had stopped." },
	debt = { "There's still that debt between you and %s. Neither of you brings it up. You've both forgotten which way round it goes.",
		"You and %s have never settled up. You did have it in your hand once, all counted out, and you both looked at it, and talked about the weather." },
}
local function hsh(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end
function D.afterword(G, step, bare)          -- bare (part 70): two lines at most, for the middle of a last chapter (XianEnds)
	if not step or not step.ending or step.badEnding then return nil end
	if (G.flags or {}).hard then return nil end
	local id = tostring(step.id or step.ending)
	local lines = {}
	local vis = (G.storyFlow and G.storyFlow.visited) or {}
	local road = {}
	local said = type(G.flags.afterSaid) == "table" and G.flags.afterSaid or {}; G.flags.afterSaid = said          -- part 61: an ending doesn't tell you what the last ending told you
	for _, r in ipairs(ROAD) do if vis[r[1]] and (not said[r[1]] or said[r[1]] == id) then table.insert(road, r) end end
	local h = hsh(id)
	for i = 1, math.min(bare and 1 or 2, #road) do local r = table.remove(road, ((h + i * 7) % #road) + 1); said[r[1]] = id; table.insert(lines, r[2]) end
	local ok, Gen = pcall(function() return require(RS:WaitForChild("XianGen")) end)
	local w = type(G.world) == "table" and G.world or {}
	local fr, dd, fo, db = {}, {}, {}, {}
	for _, pp in pairs(type(w.people) == "table" and w.people or {}) do
		if type(pp) == "table" and pp.name then
			if pp.alive == false then table.insert(dd, pp) elseif (pp.att or 0) >= 3 then table.insert(fr, pp) elseif (pp.att or 0) <= -3 then table.insert(fo, pp) end
			if pp.alive ~= false and (pp.owes or 0) ~= 0 then table.insert(db, pp) end
		end
	end
	local function srt(l) table.sort(l, function(a, b) return tostring(a.name) < tostring(b.name) end) end
	srt(fr); srt(dd); srt(fo); srt(db)
	local function lab(pp) return ok and Gen.label(pp.kind) or "someone you met" end
	local function one(kind, l)
		if #l == 0 or #lines >= (bare and 2 or 4) then return end
		local pp = l[(h % #l) + 1]; local t = WORLD[kind][(h % #WORLD[kind]) + 1]
		if kind == "dead" then table.insert(lines, t:format(pp.name, lab(pp), pp.where and ("near " .. pp.where) or "on the road"))
		elseif kind == "debt" then table.insert(lines, t:format(pp.name))
		else table.insert(lines, t:format(pp.name, lab(pp))) end
	end
	one("friend", fr); one("dead", dd); one("foe", fo); one("debt", db)
	if #lines == 0 then return nil end
	if bare then return table.concat(lines, "\n\n") end
	return "AFTERWARDS\n\n" .. table.concat(lines, "\n\n")
end
-- part 51: a line of scenery does not come back until about forty others have been read
local function fresh(G, tb, salt, force)
	local r = type(G.flags.depthSeen) == "string" and G.flags.depthSeen or "|"
	local start, line, far = hash(salt), nil, math.huge
	for i = 0, #tb - 1 do
		local l = tb[(start + i) % #tb + 1]
		local at = r:find("|" .. hash(l) % 99991 .. "|", 1, true)
		if not at then line = l; break elseif force and at < far then line, far = l, at end          -- all of them read: the one read longest ago
	end
	if not line then return nil end
	local keep = {}; for k in r:gmatch("[^|]+") do if k ~= tostring(hash(line) % 99991) then table.insert(keep, k) end end
	table.insert(keep, tostring(hash(line) % 99991)); while #keep > 400 do table.remove(keep, 1) end
	G.flags.depthSeen = "|" .. table.concat(keep, "|") .. "|"
	return line
end
function D.open(G, step, body)
	if type(body) ~= "string" or not step or offWorld(step) then return body end
	local road = G.flags and G.flags.bridge          -- part 51: first the journey, then the place it brings you to
	if type(road) == "table" and road.to == step.id and type(road.text) == "string" and road.text ~= "" and body:sub(1, #road.text) == road.text then
		return road.text .. "\n\n" .. D.openPlace(G, step, (body:sub(#road.text + 1):gsub("^%s+", "")))
	end
	return D.openPlace(G, step, body)
end
function D.openPlace(G, step, body)
	do local ok, w = pcall(function() return require(RS:WaitForChild("XianProse")).wrap(G, step, body) end); if ok and type(w) == "string" then body = w end end          -- v28 part 14: short beats told like a novel
	local id = tostring(step.id or step.title or "")
	if id == "gen_scene" then id = "gen_scene" .. hash(tostring(step.title) .. tostring(step.logText or ""):sub(-90)) end          -- part 51: every unwritten scene is its own chapter
	local parts = {}
	-- the place: only on chapters that do not already set their own scene at length
	if (#body < 700 or step.arcTitle) and not id:match("_wake$") and not id:match("^hz_") and id ~= "enter_world" and not step.noPlace and not step.again and not rawget(step, "deep") then          -- a saga describes its own places          -- part 40: a waking (a new life) is not a walk somewhere
		local X = require(RS:WaitForChild("XianStoryX"))
		local kind = X.place(step.location)
		do local l = tostring(step.location or ""); kind = l == "sealed_throne_gate" and "tgate" or l:find("^sealed_throne_int") and "thall" or (l == "black_water_basin" or l == "stilt_salvage_camp") and "water" or l == "sunken_architect_city" and "under" or kind end
		local p = P[kind] or P.wild
		local t = tone(G)
		local sky = not (kind == "cave" or kind == "under" or kind == "archive" or kind == "throne" or kind == "thall" or kind == "between")          -- no weather indoors
		G.flags = G.flags or {}
		local last = type(G.flags.depthLast) == "table" and G.flags.depthLast or {}
		if last.id ~= id or type(last.text) ~= "string" then          -- part 51: arriving is described; staying gets one new line now and then
			local w = {}
			local function add(tb, salt, force) local l = fresh(G, tb, id .. salt, force); if l then table.insert(w, l) end return l end
			local h = hash(id)
			if last.loc ~= tostring(step.location or "") then
				add(p.see, "s")          -- part 61: no line of scenery twice; when a kind of place has none left, the chapter speaks for itself
				if t == "hard" then if sky then add(SKY.hard, "w", true) end
				else
					add(p.sense, "n")
					if sky and h % 2 == 0 then add(SKY[t], "w") end
					if h % 3 ~= 0 then add(p.who, "p") end
				end
			elseif h % 5 < 2 then
				local tries = sky and { p.sense, SKY[t], p.who, p.see } or { p.sense, p.who, p.see }
				for i = 0, #tries - 1 do if add(tries[(h // 5 + i) % #tries + 1], "stay") then break end end
			end
			last = { id = id, loc = tostring(step.location or ""), text = table.concat(w, " ") }; G.flags.depthLast = last          -- the same chapter redrawn: same words
		end
		if last.text ~= "" then table.insert(parts, last.text) end
	end
	-- a named person, the first chapter of their story or a cameo
	local at = step.arcTitle and step.arcTitle:gsub(", Elsewhere$", "")
	G.flags = G.flags or {}
	local sk = "seen_" .. tostring(at)
	if at and WHO[at] and (G.flags[sk] == nil or G.flags[sk] == id) then          -- described the first time you meet them (and again if that chapter redraws)
		table.insert(parts, WHO[at]); G.flags[sk] = id
	end
	-- a trial's body
	local tr = step.arcTitle and step.arcTitle:match("^Trial: (.+)$")
	if tr and TRIAL[tr] and id:match("_1$") then table.insert(parts, TRIAL[tr]) end
	do local ok, ln = pcall(echo, G); if ok and ln then table.insert(parts, ln) end end          -- v28: your habits catch up with you
	do local ok, ln = pcall(function() return require(RS:WaitForChild("XianMind")).stateLine(G, id) end); if ok and ln then table.insert(parts, ln) end end          -- v28: Righteous / Unhinged
	do local ok, aw = pcall(D.afterword, G, step); if ok and aw and not step.lastChapter then body = body .. "\n\n" .. aw end end          -- v28 part 20: endings remember
	if #parts == 0 then return body end
	return table.concat(parts, "\n\n") .. "\n\n" .. body
end

-- ─────────────────────────────────────────────── how you look
local REALM = {
	{ 0, "You are a thin body in plain grey hemp, straw sandals, hair tied back badly. A face that is almost yours. Nothing about you makes anyone look twice." },
	{ 3, "You are leaner and straighter than you were, and your eyes are clearer. Your hands have calluses in new places. People in the street step round you without knowing why." },
	{ 6, "There is a faint golden light behind your eyes, visible in the dark. Rain seems to fall a little less on you. Mortals lower their voices when you pass." },
	{ 8, "A heat shimmer hangs around your shoulders that never quite goes away. Your shadow is sharper than other people's." },
	{ 10, "You cast a second, fainter shadow that does not always agree with the first. Small animals will not stay in the room with you." },
	{ 13, "Your presence bends the light a little, like air over a road in summer. When you are angry, the weather notices." },
	{ 16, "You have become something people cannot look at for long. They remember you afterwards as taller, or brighter, or further away than you were." },
}
local PATH = {
	demon = "Your teeth have sharpened and your eyes are rimmed with red. You are always a little hungry, and it shows when you smile.",
	beast = "Your shoulders have thickened and a grey streak runs through your hair. Your nails grow too fast. You smell rain before it comes.",
	human = "You still look human, more than anyone else on these roads. The marks of your oaths show as faint lines on your palms.",
	architect = "Ink stains your fingers and never washes out. You catch yourself measuring rooms with your eyes.",
	weaver = "Faint threads hang in the corner of your sight, always, running from every person to somewhere else.",
	hybrid = "Two natures share your face. In some lights you are one; in others, the other. Mirrors take a moment to decide.",
	none = "There is something unfinished about you, as if the world keeps forgetting to fill you in. People forget your name and are embarrassed about it.",
}
function D.look(G)
	local r = require(script.Parent:WaitForChild("XianCore")).storyRealm(G)
	local line = REALM[1][2]
	for _, x in ipairs(REALM) do if r >= x[1] then line = x[2] end end
	local X = require(RS:WaitForChild("XianStoryX"))
	local kind = X.kind(G)
	local a = core().align(G.karma or 0)
	local rank = a and a.rank or 0
	local al = rank >= 3 and "You dress in white and blue now, and children come up to you in the street." or rank >= 1 and "Your clothes are clean and plain. Strangers trust you a little too quickly." or rank <= -3 and "You dress in black and red. Crowds part before you, and dogs bark at your back." or rank <= -1 and "There is something careful about how people watch your hands." or "Nobody can quite tell which side you are on, including you."
	local s = line .. " " .. (PATH[kind] or PATH.none) .. " " .. al
	if (G.flags or {}).hard then s = s .. " The cold has got into you. You stand like someone who expects to be robbed." end
	return s
end
return D
