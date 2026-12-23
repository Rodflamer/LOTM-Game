-- XianBodies v1 (v28 part 44, 2026-12-22): special constitutions you find in the story, and moves that come with them.
-- Same rules as every constitution since v27 (XianFate): the story is the only way in, every body is a trial with a death chance
-- by rarity that falls as you cultivate (XianFate.deathChance: prepare first and it drops, hard mode raises it), death is a bad
-- ending you can come back from, and winning sets flags.con_<id>, which XianLife turns into the constitution.
-- Each body here has THREE ways in:
--   relic   exploration finds something of that element (a lightning dragon's bone, a frozen heart) and you put it in your body
--   relic   a second place, a second thing
--   insight comprehension: live through enough chapters of that element (counted from the titles of chapters you have seen),
--           reach the realm, and one day it opens in you and you can try to hold it
-- Every body also teaches one move you can equip in the moveset (XianBattle.pool asks B.moves).
-- The world-child (XianArcs8 sp_wc): merge with her while your soul can hold a world (Nascent Soul; hard mode one realm more) and
-- she becomes a move. Hard mode's world-child is a world its own Heaven ended, and its move is that grudge.
local RS = game:GetService("ReplicatedStorage")
local B = { stats = {} }
local NL = "\n"
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local function F(G) G.flags = G.flags or {}; return G.flags end
local function hard(G) return G and G.flags and G.flags.hard == true end

B.MINREALM = { Common = 0, Uncommon = 1, Rare = 2, Epic = 3, Legendary = 5, Mythic = 8, Divine = 11 }
-- insight: how long a road it takes (chapters of anything), times how common the element is in the story, so poison is as reachable as thunder
B.ROAD = { Common = 100, Uncommon = 150, Rare = 250, Epic = 400, Legendary = 600, Mythic = 900, Divine = 1300 }
B.SHARE = { wood = 1.02, wind = 1.17, poison = 0.81, shade = 0.46, earth = 0.96, time = 1.01, moon = 2.74, space = 2.36, light = 1.03, sun = 0.8, blood = 2.69, water = 2.4, ice = 0.6, thunder = 2.91, weight = 0.81, fate = 0.6, fire = 3.12, sin = 0.46, metal = 0.51 }          -- % of chapters, measured 2026-12-21
function B.need(rar, el) return math.max(3, math.floor((B.ROAD[rar] or 400) * (B.SHARE[el] or 1) / 100 + 0.5)) end
B.LOC = { thunder = "cold_peak", poison = "dark_ravine", ice = "cold_peak", fire = "ashfall_village", wind = "star_nest_peak", earth = "lantern_catacomb_cave", water = "riverbend_town", metal = "border_fort_outpost", wood = "grey_moon_forest",
	moon = "grey_moon_forest", sun = "temple_peak", shade = "shadow_library_archive", light = "azure_bell_temple", space = "oracle_shrine_peak", weight = "star_nest_peak", time = "ninefold_ferry_docks", fate = "shadow_library_archive", blood = "silverpine_war", sin = "ancient_ruins" }
B.GAP = 25          -- chapters between two of these arcs, so they never come back to back
B.WORDS = {
	thunder = { "thunder", "lightning", "storm", "tribulation", "bolt" },
	poison = { "poison", "venom", "toxin", "serpent", "snake", "rot", "plague", "blight" },
	ice = { "ice", "frost", "snow", "winter", "cold", "glacier" },
	fire = { "fire", "flame", "furnace", "burn", "ember", "ash" },
	wind = { "wind", "gale", "sky", "wing", "feather" },
	earth = { "mountain", "stone", "earth", "rock", "cave", "peak" },
	water = { "river", "sea", "water", "rain", "tide", "lake", "ferry" },
	metal = { "sword", "blade", "iron", "steel", "forge", "edge" },
	wood = { "forest", "tree", "root", "herb", "garden", "grove", "seed" },
	moon = { "moon", "night", "dream", "silver" },
	sun = { "sun", "dawn", "day", "noon", "gold" },
	shade = { "shadow", "shade", "dark", "veil", "hidden" },
	light = { "light", "mirror", "glass", "lantern", "lamp" },
	space = { "door", "gate", "threshold", "void", "seam", "fold" },
	weight = { "star", "fall", "weight", "heavy", "throne" },
	time = { "time", "memory", "age", "year", "past", "clock" },
	fate = { "thread", "fate", "ledger", "karma", "oath" },
	blood = { "blood", "feud", "war", "battle", "duel" },
	sin = { "sin", "guilt", "debt", "curse", "devour" },
}
B.ELNAME = { thunder = "thunder", poison = "poison", ice = "ice", fire = "fire", wind = "wind", earth = "earth", water = "water", metal = "metal", wood = "wood",
	moon = "the moon", sun = "the sun", shade = "shade", light = "light", space = "space", weight = "weight", time = "time", fate = "fate", blood = "blood", sin = "sin" }

-- { id, name, rarity, icon, line, how, stats, (test set at install), el = element, move = {name, cost, m, n, fx, desc}, src = { ... } }
-- src: { "relic", title, text, relic, rival = foe name or nil }   { "insight", title, text }   { "special", title, text, cond = function(G) }
B.CON = {
	{ "purple_thunder", "Purple Lightning Body", "Legendary", "紫", "The storm calls you cousin.", "Fuse a lightning dragon's bone, drink a struck peach heart, or comprehend thunder until it turns purple",
		{ atk = 0.45, crit = 0.05, haste = 0.04 }, el = "thunder",
		move = { "Purple Heaven Lash", 3, 2.6, 1, "stun", "Purple lightning that remembers the sky. May stun." },
		src = {
			{ "relic", "The Dragon That Fell in a Storm", [[On a bald peak where nothing grows, the rain stops a hand's width above the ground, as if afraid. Under it, half buried, lies the spine of a dragon that was struck out of the sky ten thousand years ago. Every vertebra still crackles.

One bone near the heart is not white. It is the purple of a bruise, of a sky just before it breaks, and it hums when you come near.]], "the purple lightning-dragon bone", rival = "Storm-sect bone hunters" },
			{ "relic", "The Peach Tree That Took Nine Bolts", [[The villagers call it the Unlucky Tree. Lightning has hit it nine times in living memory and it keeps flowering. This spring it gave one peach, small and dark, with a pit that glows violet through the skin.

The village elder will not touch it. "Whoever eats it," she says, "the sky will want back."]], "the thunder-struck peach pit" },
			{ "insight", "The Colour of the Ninth Bolt", [[You have lived through so many storms now that you can feel the next one three days off, in your teeth.

Tonight it comes, and something in you that has been listening to thunder all your life finally understands it. Lightning is not white. It only looks white to people standing too far away. Close enough, it is purple.

The storm is right overhead. It is waiting to see if you will open the door.]] },
		} },
	{ "myriad_poison", "Myriad Poison Body", "Mythic", "毒", "Every poison is a guest. You are a generous host.", "Swallow the venom pearl, sleep in the poison marsh, or comprehend poison past fear",
		{ atk = 0.5, drain = 0.06, hp = 0.4 }, el = "poison",
		move = { "Ten Thousand Venoms", 3, 0.95, 3, "drain", "Three strikes, each a different poison. Each one feeds you." },
		src = {
			{ "relic", "The Pearl in the Serpent King's Throat", [[The marsh is quiet in the way a held breath is quiet. Nothing lives here but snakes, and the snakes have all gone away from one place: a black pool where something enormous died. In the bones of its throat sits a pearl the green of bad water.

It is the distilled venom of every snake that ever bowed to that king. One drop would kill a city's well.]], "the serpent king's venom pearl", rival = "Marsh poison-cultivators" },
			{ "relic", "Forty Nights in the Weeping Marsh", [[The Weeping Marsh breathes out a yellow fog at dusk that kills birds in flight. The old poison masters used to send their best student to sleep in it for forty nights. Most came back. Some came back changed.

There is a ring of stones at the marsh's heart where they slept. The fog is already rising.]], "forty nights of the marsh's breath" },
			{ "insight", "Nothing Tastes Bitter Any More", [[You have been bitten, cut with green-edged knives, served wine that was not wine, and walked through the rot of three plagues. Your body kept a note of every one.

Tonight, when a snake strikes you on the road, you feel the venom go in and you are not afraid of it. You are curious. You could let it in all the way. You could let all of them in.]] },
		} },
	{ "hundred_venom", "Hundred-Venom Marrow", "Epic", "蠍", "Your bones are a medicine cabinet nobody should open.", "Eat the hundred-insect pot, take the scorpion empress's stinger, or comprehend poison",
		{ atk = 0.3, drain = 0.04 }, el = "poison",
		move = { "Marrow Sting", 2, 1.5, 1, "drain", "A strike that leaves something in them. It heals you." },
		src = {
			{ "relic", "The Pot With a Hundred Insects", [[In a deserted alchemist's hut, a clay pot is sealed with wax and seven talismans. The old way: put a hundred poisonous insects in a pot, seal it for a year, and whatever is left alive has eaten all the others.

Something in the pot is still alive. It has been for a very long time.]], "what survived the hundred-insect pot" },
			{ "relic", "The Scorpion Empress's Stinger", [[In the red desert, a scorpion the size of an ox has been dead for a season, and the sand around it is glass. Its stinger is intact, and the venom sac behind it is full and warm.

Desert people say whoever drinks from it either dies by sunset or never fears a poison again.]], "the scorpion empress's stinger", rival = "Desert scavengers" },
			{ "insight", "Reading the Venom", [[You have handled enough poison now to read it like a letter: this one for the heart, this one for the breath, this one slow, for revenge.

Sitting by the fire tonight, you realise your marrow has been reading them too, and keeping copies.]] },
		} },
	{ "blight_lotus", "Blighted Lotus Body", "Rare", "蓮", "You bloom best in bad water.", "Eat the black lotus seed, or bathe in the rot pond, or comprehend poison",
		{ hp = 0.2, drain = 0.03 }, el = "poison",
		move = { "Black Lotus Spores", 2, 0.5, 3, "drain", "Spores that settle in its lungs. Three times." },
		src = {
			{ "relic", "The Black Lotus of the Rot Pond", [[A pond so foul the frogs have left it. In the middle, one lotus blooms, black as ink, perfectly healthy. The seed head is ripe.]], "the black lotus seed" },
			{ "relic", "The Bathhouse of the Plague Village", [[The plague came and went forty years ago. The village bathhouse still has water in it: green, warm, and full of something that hums. The village healer used to bathe the sick in it. Half of them lived, and never caught anything again.]], "the plague bathhouse water" },
			{ "insight", "What the Rot Knows", [[Everything rots. You have seen enough of it now to see that rot is not death; it is the part of life that feeds the next part. You could let that happen in you, a little, on purpose.]] },
		} },
	{ "glacier_heart", "Glacial Heart Body", "Epic", "冰", "Your heart beats once a minute and is never wrong.", "Take the frozen phoenix's heart, sleep under the glacier, or comprehend ice",
		{ hp = 0.3, guard = 0.05, mind = 0.1 }, el = "ice",
		move = { "Heart-Stopping Frost", 3, 2.3, 1, "chill", "Cold from the inside of you. Its next blow is weak." },
		src = {
			{ "relic", "The Bird Frozen Mid-Flight", [[High on the glacier, inside the ice like a fly in amber, a bird the size of a horse is frozen with its wings open. It must have flown into the cold ten thousand years ago and simply stopped. Its heart, under the clear ice, is still faintly blue and faintly beating.]], "the frozen bird's heart", rival = "Ice-clan wardens" },
			{ "relic", "The Cave Under the Glacier", [[A crack in the glacier opens into a blue cave where the cold is so old it has a taste. Cultivators of the snow sects used to meditate here until their breath stopped steaming. A ring of icicles marks where they sat.]], "a winter in the glacier cave" },
			{ "insight", "The Stillness Under Snow", [[You have walked through so much snow that you have stopped feeling it. Tonight the cold does not feel like an enemy. It feels like a quiet room. You could go in and close the door.]] },
		} },
	{ "nine_furnace", "Nine-Furnace Body", "Legendary", "爐", "Nine fires, all of them yours.", "Swallow the furnace-spirit's ember, walk the burning stair, or comprehend fire",
		{ atk = 0.4, qi = 0.3 }, el = "fire",
		move = { "Nine Furnaces Open", 3, 0.9, 3, "burn", "Three blows from three furnaces. It burns." },
		src = {
			{ "relic", "The Alchemist's Ninth Furnace", [[An abandoned alchemy hall has eight cold furnaces and one that has never gone out. The fire in it has no fuel. It has been burning for six hundred years because its master told it to, and he never came back to say stop.]], "the undying furnace ember" },
			{ "relic", "The Burning Stair", [[A stair of black rock climbs the side of a volcano. Each step is hotter than the last. At the top, legend says, there is a seed of fire that was there before the mountain.]], "the fire seed at the top of the stair", rival = "Fire-sect disciples on the stair" },
			{ "insight", "Nine Fires", [[You have stood in enough fires now to know they are not all one fire. There is a fire that cooks, a fire that forges, a fire that burns cities. You count them, and there are nine, and every one of them is already somewhere inside you.]] },
		} },
	{ "azure_dragon", "Azure Dragon Bloodline Body", "Legendary", "青", "Spring comes early where you stand.", "Drink from the eastern dragon's spring, take the jade horn, or comprehend wood under the eastern stars",
		{ hp = 0.4, qi = 0.35 }, el = "wood",
		move = { "Azure Dragon Rises in the East", 3, 2.1, 1, "mend", "Green dragon qi: it strikes and heals you." },
		src = {
			{ "relic", "The Spring Under the Eastern Mansions", [[On nights when the Horn and the Heart of the Azure Dragon stand high in the east, a spring under the old cedar runs green. The water tastes of rain and growing.]], "a mouthful of the dragon spring" },
			{ "relic", "The Jade Horn in the Root", [[A cedar ten men could not circle has grown around something. In the hollow of its roots, half swallowed by wood, there is a horn of green jade, curved like a new moon.]], "the jade dragon horn", rival = "Wood-clan guardians" },
			{ "insight", "The East Wakes in You", [[You have lived through enough forests, enough springs, enough things growing back, to feel the east inside you like a sunrise. Tonight the Dragon's seven stars rise, and your meridians answer them one by one.]] },
		} },
	{ "white_tiger", "White Tiger Killing Body", "Legendary", "虎", "Blades lean toward you to listen.", "Take the tiger's killing bone, eat the iron-grass, or comprehend metal under the western stars",
		{ atk = 0.55, crit = 0.04 }, el = "metal",
		move = { "White Tiger Claws the West", 3, 0.95, 3, "pierce", "Three claws through any guard." },
		src = {
			{ "relic", "The Tiger's Killing Bone", [[In a valley where every blade of grass is sharp enough to cut, a white tiger died fighting a hundred swordsmen and took them all with it. Its skeleton still lies with one paw raised. The bone of that paw is cold and bright as a new sword.]], "the white tiger's killing bone", rival = "Sword-sect relic hunters" },
			{ "relic", "The Iron-Grass Field", [[West of the old battlefield, grass grows with edges of metal, from the blades buried under it. It cuts anyone who walks through. A soup of it, the old soldiers said, turns your blood to steel.]], "the iron-grass soup" },
			{ "insight", "The West Wakes in You", [[You have held so many blades, and stood in front of so many, that the west is in you like the edge of a sword. Tonight the Tiger's stars rise over the battlefield, and the edge wants to come out.]] },
		} },
	{ "black_tortoise", "Black Tortoise Mountain Body", "Legendary", "玄", "You are very hard to move, and nobody tries twice.", "Take the shell-stone from the northern lake, carry the mountain, or comprehend water under the northern stars",
		{ hp = 0.6, guard = 0.08 }, el = "water",
		move = { "Black Tortoise Holds the North", 2, 0.6, 1, "guard", "Strike and become a mountain: you are guarding." },
		src = {
			{ "relic", "The Shell-Stone of the Northern Lake", [[The northern lake never freezes, because something huge sleeps under it and breathes. Once a century its shell sheds a stone. This is the century.]], "the tortoise's shell-stone", rival = "Northern lake clan" },
			{ "relic", "Carrying the Mountain", [[The monks of the north set every disciple one task: carry the small stone mountain at the monastery gate around the lake once. It is not small. Nobody has done it in three hundred years.]], "the monastery's stone mountain" },
			{ "insight", "The North Wakes in You", [[You have crossed enough rivers and outlasted enough storms that the north is in you like deep water under ice. Tonight the Tortoise's stars rise, and you feel very heavy and very calm.]] },
		} },
	{ "vermilion_bird", "Vermilion Bird Flame Body", "Legendary", "朱", "You have died a little and got better.", "Take a vermilion feather from the southern fire, or hatch the ash egg, or comprehend fire under the southern stars",
		{ qi = 0.4, hp = 0.3, haste = 0.03 }, el = "fire",
		move = { "Vermilion Bird Spreads Its Wings", 3, 2.3, 1, "burn", "A wave of red fire. It burns for three rounds." },
		src = {
			{ "relic", "The Feather in the Southern Fire", [[A fire has burned on the southern cliffs for as long as there have been maps. Every few years a single red feather drifts out of it, unburnt. One is floating there now.]], "the vermilion feather" },
			{ "relic", "The Egg of Ash", [[A pile of ash in a burned temple is warm. Under it, an egg the colour of embers. Something inside it is tapping.]], "the ash egg", rival = "Temple looters" },
			{ "insight", "The South Wakes in You", [[You have burned and healed enough times that the south is in you like a fire that refuses to go out. Tonight the Bird's stars rise, and you feel as if you could die and come back just to see what happened.]] },
		} },
	{ "wind_bone", "Wind-Walker Bones", "Rare", "風", "You weigh what a promise weighs.", "Take the eagle's hollow bone, or jump from the Cliff of Kites, or comprehend wind",
		{ haste = 0.05, crit = 0.02 }, el = "wind",
		move = { "Wind-Walker Step", 1, 0.8, 1, "guard", "Strike and be somewhere else: you are guarding." },
		src = {
			{ "relic", "The Eagle That Never Landed", [[Shepherds say a great eagle circled this valley for a hundred years and never landed. Last winter it finally fell. Its bones are hollow as flutes and they sing when the wind blows.]], "the eagle's hollow bone" },
			{ "relic", "The Cliff of Kites", [[Children fly kites from this cliff, and once a year a cultivator jumps off it holding nothing. The ones the wind likes come back down slowly.]], "the wind under the cliff" },
			{ "insight", "Lighter Than You Were", [[You have walked so many roads in so much wind that tonight, at the top of a hill, you feel it lean on you like a friend. You could lean back.]] },
		} },
	{ "magma_heart", "Magma Heart Body", "Epic", "熔", "Your anger is a geological event.", "Take the cooling-stone from the lava lake, or sleep on the warm rock, or comprehend magma",
		{ atk = 0.3, hp = 0.25 }, el = "fire",
		move = { "Mountain Bleeds Fire", 3, 2.3, 1, "burn", "Earth that remembers fire. It burns." },
		src = {
			{ "relic", "The Lava Lake's Heart", [[In the crater, a lake of slow red fire turns like porridge. In the middle floats a single black stone that never melts and never sinks.]], "the lava lake's heart-stone", rival = "Volcano cultists" },
			{ "relic", "The Warm Rock", [[A flat rock on the mountain's shoulder is always warm, even in snow. An old woman tells you the mountain's heart is right below it, and if you sleep on it long enough, yours will start to beat in time.]], "a season on the warm rock" },
			{ "insight", "Earth That Remembers", [[You have stood on enough mountains to know they are not still. They are slow. Tonight you feel the fire under the stone like a second pulse.]] },
		} },
	{ "taiyin", "Moon-Yin Body", "Epic", "陰", "Night is your good side.", "Drink moon-dew from the silver lotus, or sleep in the moonlit tomb, or comprehend the moon",
		{ qi = 0.3, mind = 0.12 }, el = "moon",
		move = { "Moon Pool", 1, 0.3, 1, "mend", "Moonlight closes your wounds." },
		src = {
			{ "relic", "The Silver Lotus", [[A lotus that only opens under the full moon holds a single drop of dew all night. The dew is silver, and colder than snow.]], "the moon-dew" },
			{ "relic", "The Moonlit Tomb", [[An empress was buried with her face to the moon through a shaft of crystal. On full-moon nights, the light lands on her stone bed. It is empty. There is room.]], "a night in the moonlit tomb" },
			{ "insight", "Your Good Side", [[You have done so much in the dark, and dreamed so much, that tonight the moon feels like it is looking for you specifically.]] },
		} },
	{ "taiyang", "Sun-Yang Body", "Epic", "陽", "You are slightly warmer than everyone, always.", "Catch the first light on the Sunrise Altar, or eat the golden crow's egg, or comprehend the sun",
		{ atk = 0.25, qi = 0.25 }, el = "sun",
		move = { "Noon Without Shadow", 3, 2.2, 1, "pierce", "Light with no shadow to hide behind. Through any guard." },
		src = {
			{ "relic", "The Sunrise Altar", [[On the easternmost peak, a bronze altar catches the first light of the year. The old priests say whoever stands in it receives the sun's first word.]], "the first light of the year" },
			{ "relic", "The Golden Crow's Egg", [[In a nest of gold wire at the top of a dead tree sits an egg that glows like a coal. Three legs are drawn in soot around it.]], "the golden crow's egg", rival = "Sun-temple guards" },
			{ "insight", "Noon", [[You have walked through so many dawns that tonight, oddly, you dream of noon, when nothing has a shadow and nothing can hide. You wake already warm.]] },
		} },
	{ "shade_woven", "Shade-Woven Body", "Rare", "影", "People forget you were in the room.", "Steal the shadow-cloth, or let the shade-moth into you, or comprehend shade",
		{ crit = 0.03, luck = 0.05 }, el = "shade",
		move = { "Thread of Shade", 1, 0.9, 1, "pierce", "A blow from where your shadow was. Through any guard." },
		src = {
			{ "relic", "The Cloth Woven From Shadows", [[A tailor in a back street weaves cloth from shadows: you can't see it, only where it isn't. He has one bolt left, and he is afraid of it.]], "the shadow-cloth" },
			{ "relic", "The Shade-Moth", [[A moth with wings the colour of nothing has been following you for three days. It lands only on darkness. Tonight it lands on you.]], "the shade-moth" },
			{ "insight", "Unseen", [[You have hidden enough, and watched enough from behind veils, that you notice tonight that people walk past you without looking. You could stay like that.]] },
		} },
	{ "radiant_glass", "Radiant Glass Body", "Rare", "璃", "Lies show up on you like smudges.", "Swallow the mirror-shard of truth, or stand in the lantern hall, or comprehend light",
		{ mind = 0.12, hp = 0.15 }, el = "light",
		move = { "Glass Lantern", 2, 0.4, 1, "focus", "Light up inside: +2 Focus." },
		src = {
			{ "relic", "The Mirror That Only Shows the Truth", [[A broken mirror in a ruined court shows only what is true. Most of it is broken. One shard is left, and it shows you, and you have to look away.]], "the truth-mirror shard" },
			{ "relic", "The Hall of a Thousand Lanterns", [[A merchant hall lights a thousand lanterns once a year. Stand in the middle long enough, they say, and the light stays in you.]], "a night in the lantern hall" },
			{ "insight", "Clear", [[You have looked into so many mirrors and lamps that tonight you see the light going through you, not around you.]] },
		} },
	{ "fold_bone", "Body of the Fold", "Mythic", "摺", "Short cuts find you.", "Take the folded key, walk the corridor that is longer inside, or comprehend space",
		{ haste = 0.06, guard = 0.08, luck = 0.08 }, el = "space",
		move = { "Fold the Distance", 2, 1.8, 1, "pierce", "You are suddenly behind it. Through any guard." },
		src = {
			{ "relic", "The Key That Is Folded Twice", [[In the First Archive's lost-and-found there is a key with no lock. It has been folded twice, like paper, and is somehow still a key. Holding it, the room feels smaller.]], "the folded key" },
			{ "relic", "The Corridor That Is Longer Inside", [[An old inn has a corridor that takes a minute to walk from the outside and a day from the inside. At the end is a door that opens onto where you started.]], "the long corridor's last door", rival = "The innkeeper's guards" },
			{ "insight", "The Road Is a Cloth", [[You have walked through so many doors and gates and thresholds that tonight you notice the road between two places is not a line. It is cloth. You could fold it.]] },
		} },
	{ "leaden_star", "Leaden Star Body", "Mythic", "鉛", "Arrows fall short of you out of respect.", "Swallow the fallen star's core, or sit under the weight of the throne, or comprehend weight",
		{ hp = 0.7, guard = 0.1, atk = 0.3 }, el = "weight",
		move = { "The Star Falls On It", 3, 2.9, 1, "stun", "All your weight, at once. May stun." },
		src = {
			{ "relic", "The Star That Fell Into the Field", [[A star fell into a farmer's field and the farmer could not lift a stone of it. It is fist-sized and it has sunk to the shoulder in solid earth.]], "the fallen star's core", rival = "Imperial star-hunters" },
			{ "relic", "Under the Throne's Weight", [[Beneath the sealed throne there is a room where the weight of the whole thing presses down. Disciples of old sat there until they could stand up straight under it.]], "a season under the throne" },
			{ "insight", "Heavy", [[You have stood under enough falling stars and heavy thrones that tonight the ground feels like it is leaning toward you. You could let it.]] },
		} },
	{ "tide_stilled", "Tide-Stilled Body", "Divine", "時", "You are always a moment early.", "Drink from the river that runs backwards, find the stopped clock of the Architects, or comprehend time",
		{ qi = 1.0, haste = 0.08, hp = 0.6 }, el = "time",
		move = { "One Moment Early", 2, 1.2, 1, "focus", "You were already there: +2 Focus." },
		src = {
			{ "relic", "The River That Runs Backwards", [[Upstream of the ferry, a river runs uphill for one li and nobody talks about it. A fish swims in it backwards, getting younger.]], "a drink from the backwards river" },
			{ "relic", "The Architects' Stopped Clock", [[Deep in the Second Archive, a clock the size of a room has stopped at a moment nobody can name. Its pendulum hangs in the air, mid-swing, not falling.]], "the stopped pendulum", rival = "Archive wardens" },
			{ "insight", "The Tide", [[You remember so much now, and have lived through so many years in so many lives, that tonight you feel time as a tide around your ankles. You could stand still in it.]] },
		} },
	{ "thread_seer", "Thread-Seer Body", "Mythic", "線", "You can see who owes whom. It is mostly awkward.", "Swallow the knot of a broken oath, or weave yourself into the Archive's Threads, or comprehend fate",
		{ luck = 0.15, mind = 0.2, qi = 0.4 }, el = "fate",
		move = { "Cut the Thread", 3, 2.6, 1, "pierce", "You cut what holds it up. Through any guard." },
		src = {
			{ "relic", "The Knot of a Broken Oath", [[Two clans swore an oath here and broke it, and where the oath was, a knot of red thread hangs in the air, still tied, still burning a little.]], "the broken-oath knot" },
			{ "relic", "The Threads in the Hall", [[In the Archive's first hall, ten thousand threads hang from darkness. One of them is loose. One of them, if you take it, will tie itself into you.]], "a thread from the hall", rival = "Archive keepers" },
			{ "insight", "Seeing the Threads", [[You have kept and broken so many oaths, and watched so much karma come home, that tonight you see it: a faint red thread from you to every person you ever owed.]] },
		} },
	{ "sword_bone", "Innate Sword Bone", "Epic", "劍", "Your spine is a scabbard.", "Take the sword-tomb's heart blade, or stand in the sword rain, or comprehend the blade",
		{ atk = 0.35, crit = 0.03 }, el = "metal",
		move = { "The Bone Draws", 2, 0.6, 3, "pierce", "Three cuts from a sword you were born with." },
		src = {
			{ "relic", "The Sword Tomb's Heart", [[In the sword tomb, ten thousand swords stand in the ground where their masters died. In the middle, one has no hilt. It is only a blade, and it is warm.]], "the hiltless heart blade", rival = "Sword-tomb wardens" },
			{ "relic", "The Sword Rain", [[Once a decade, a sword-sect's grand array fails for an hour and it rains blades on the mountain. The old masters used to stand in it on purpose.]], "an hour in the sword rain" },
			{ "insight", "Your Spine Is a Scabbard", [[You have held swords and faced swords so long that tonight your back aches like a scabbard with something in it.]] },
		} },
	{ "black_blood", "Black Blood Body", "Epic", "血", "Your blood runs black and it does not run out.", "Drink from the black spring on the old battlefield, or take the war-god's heart-stone, or comprehend blood",
		{ drain = 0.05, atk = 0.25, hp = 0.2 }, el = "blood",
		move = { "Black Blood Tide", 3, 2.2, 1, "drain", "A tide of black blood. Everything it takes, you keep." },
		src = {
			{ "relic", "The Black Spring on the Battlefield", [[On the old battlefield, a spring runs black. The soldiers who fell here gave it everything they had. It is cold and it tastes of iron.]], "the black spring" },
			{ "relic", "The War-God's Heart-Stone", [[A shrine to a forgotten war-god has a stone heart on its altar, black and slick, that beats once a day.]], "the war-god's heart-stone", rival = "War-shrine zealots" },
			{ "insight", "Blood Remembers", [[You have fought enough battles that tonight your blood feels old, older than you, and it wants to remember being something more.]] },
		} },
	{ "mountain_root", "Mountain-Root Body", "Uncommon", "岩", "Earthquakes make you a little homesick.", "Eat the stone-fruit, or sleep in the root of the mountain, or comprehend earth",
		{ hp = 0.15, guard = 0.03 }, el = "earth",
		move = { "Root Like a Mountain", 1, 0.5, 1, "guard", "Strike and root: you are guarding." },
		src = {
			{ "relic", "The Stone Fruit", [[A tree that grows out of solid rock bears one fruit a year, hard as granite. Goats break their teeth on it. You might not.]], "the stone fruit" },
			{ "relic", "The Root of the Mountain", [[A cave goes down and down until the walls are warm and slow-breathing. Cultivators who sleep here wake up with heavier bones.]], "a night at the root of the mountain" },
			{ "insight", "Rooted", [[You have climbed so many mountains and slept in so many caves that tonight the ground feels like home.]] },
		} },
	{ "sin_bearer", "Sin-Bearer Body", "Legendary", "罪", "You carry other people's worst days. It shows.", "Carry someone else's Sin onto your Ledger, swallow the sin-stone of a dead tyrant, or comprehend sin",
		{ hp = 0.5, drain = 0.04, mind = 0.1 }, el = "sin",
		move = { "The Weight of Their Sins", 3, 2.5, 1, "drain", "You hand some of it back. It heals you." },
		src = {
			{ "special", "The Sins You Carry", [[You have taken other people's Sin onto your own Ledger, on purpose. Tonight it is heavy enough that it has started to change you. Your shadow is darker than it should be. Your hands are steadier.

If you stop fighting the weight and let it in all the way, your body will become a place built to carry it.]], cond = function(G) return G.flags and G.flags.rl_sin_bearer == true end },
			{ "relic", "The Tyrant's Sin-Stone", [[When the tyrant of the Glass Coast died, his body left a stone the size of a walnut, black and heavy with everything he had done. Nobody will bury it. Nobody will keep it.]], "the tyrant's sin-stone", rival = "Glass Coast avengers" },
			{ "insight", "Debts", [[You have seen so much guilt, so many debts, so many curses, that tonight you understand: sin is just weight. Weight can be carried by someone strong enough.]] },
		} },
	{ "spirit_root", "Hundred-Spirit Root Body", "Rare", "靈", "Herbs grow toward you.", "Eat the ginseng that walks, or sleep in the spirit garden, or comprehend growing things",
		{ qi = 0.25, hp = 0.1 }, el = "wood",
		move = { "Spirit Root Bloom", 2, 0.3, 1, "mend", "Roots heal you deeply." },
		src = {
			{ "relic", "The Ginseng That Walks", [[A thousand-year ginseng has grown legs and walks the forest at night. It is very hard to catch and it screams.]], "the walking ginseng" },
			{ "relic", "The Abandoned Spirit Garden", [[A sect's spirit garden has gone wild for a century. The herbs grow in rings around one bare patch where the gardener used to sleep.]], "a night in the spirit garden" },
			{ "insight", "Growing", [[You have walked through so many forests and gardens that tonight, when you sit under a tree, its roots move a little toward you.]] },
		} },
}
B.BY = {}; for _, c in ipairs(B.CON) do B.BY[c[1]] = c end

-- ═══════════════════════════════════════ comprehension: chapters of each element you have lived through
local STEPS
local cache = setmetatable({}, { __mode = "k" })
local WORDEL = {}; for el, ws in pairs(B.WORDS) do for _, w in ipairs(ws) do WORDEL[w] = el end end
local function lived(G) local n = 0; for _ in pairs((G.storyFlow and G.storyFlow.visited) or {}) do n += 1 end return n end
function B.cmp(G)
	local c = cache[G]
	local n = lived(G)
	if c and c.n == n then return c.t end
	local t = {}
	if STEPS then
		for id in pairs((G.storyFlow and G.storyFlow.visited) or {}) do
			local s = STEPS[id]
			local title = s and rawget(s, "title")
			if type(title) == "string" then
				local got = {}
				for w in title:lower():gmatch("%a+") do          -- whole words ("star", "stars"), never "start"
					local el = WORDEL[w] or WORDEL[w:gsub("s$", "")]
					if el and not got[el] then got[el] = true; t[el] = (t[el] or 0) + 1 end
				end
			end
		end
	end
	cache[G] = { n = n, t = t }
	return t
end
function B.cmpText(G)
	local t, l = B.cmp(G), {}
	for el, v in pairs(t) do table.insert(l, { el, v }) end
	table.sort(l, function(a, b) return a[2] > b[2] end)
	local o = {}
	for i = 1, math.min(5, #l) do table.insert(o, B.ELNAME[l[i][1]] .. " " .. l[i][2]) end
	return #o > 0 and table.concat(o, ",  ") or "none yet"
end

-- ═══════════════════════════════════════ the trial arcs
local function fate() local ok, Fa = pcall(function() return require(RS.XianFate) end); return ok and Fa or nil end
local function death(G, rar, prep)
	local Fa = fate()
	if Fa and Fa.deathChance then return Fa.deathChance(G, rar, prep) end
	return 0.1
end
local RW = { Uncommon = "a long road", Rare = "a road few walk", Epic = "a road that kills", Legendary = "a road out of legend", Mythic = "a road out of myth", Divine = "a road the heavens guard" }
local function arcFor(STEPS_, A, c, si, src)
	local Fa = fate(); if not (Fa and Fa.build) then return end
	local id, name, rar, line = c[1], c[2], c[3], c[5]
	local aid = "bx_" .. id .. "_" .. si
	local prepF = aid .. "_prep"
	local function pct(G) return math.floor(death(G, rar, G.flags and G.flags[prepF]) * 100 + 0.5) end
	local kind = src[1]
	local nodes = {}
	local fuseT = kind == "relic" and ("Put " .. src[4] .. " in your body") or ("Hold " .. B.ELNAME[c.el] .. " in, and let it change you")
	local function fuseRoute(key)
		return function(G)
			local s = STEPS_[aid .. "_" .. key]
			if s and s.choices[1] then s.choices[1].title = ("%s  (death chance %d%%)"):format(fuseT, pct(G)) end
			return nil
		end
	end
	if kind == "relic" then
		local ch = { { "Take " .. src[4], "Whatever it costs to carry.", 0, "2" } }
		if src.rival then table.insert(ch, { "Take it from " .. src.rival, "They got here first. That does not make it theirs.", -3, "2", { fight = { name = src.rival } } }) end
		table.insert(ch, { "Leave it where it is", "Some things are better found by someone else.", 1, "later" })
		table.insert(nodes, { "1", src[2], src[3] .. NL .. NL .. (({ "Those who know call it the way of the %s: '%s' It is %s. Some who try it die.", "There is an old name for what it does to people: the %s. '%s' It is %s, and there are graves along it.", "You've heard what it makes of you, if it doesn't kill you. The %s. '%s' It is %s." })[(si - 1) % 3 + 1]):format(name, line, RW[rar] or "a hard road"), choices = ch })
		table.insert(nodes, { "2", "What You Are Holding", (({ "You hold %s, and it knows you are holding it.\n\nYou could put it in your body tonight. You could prepare for a season and give yourself a better chance. Or you could let someone else have it, and live.",
			"You put %s down on the table, and it seems to you that the table minds.\n\nIt could be tonight. It could be in the autumn, when you've got ready for it. Or it could be somebody else's trouble, for a price or for nothing.",
			"You've wrapped %s in your other shirt. You can still tell exactly where it is, with your back turned.\n\nThere's a quick way to do this, and there's a careful way. There's also getting up, and giving it to the next person who needs it more than you." })[(si - 1) % 3 + 1]):format(src[4]),
			route = fuseRoute("2"),
			choices = {
				{ fuseT, "No going back from here. It can kill you.", 0, "roll", { major = true } },
				{ "Prepare for a season first", "Fewer people die who come ready.", 2, "3", { fx = { insight = 2, flag = prepF } } },
				{ "Sell it", "It buys a great deal. Just not this.", -2, "end", { fx = { stones = 6 } } },
				{ "Give it to someone who needs it more", "A wounded cultivator on the road could live with it.", 8, "end", { fx = { story = 0.01 } } } } })
	else
		table.insert(nodes, { "1", src[2], src[3] .. NL .. NL .. ("If you let it in, what you become has a name, the %s: '%s' It is %s. Some who try it die."):format(name, line, RW[rar] or "a hard road"),
			route = fuseRoute("1"),
			choices = {
				{ fuseT, "No going back from here. It can kill you.", 0, "roll", { major = true } },
				{ "Prepare for a season, then try", "Fewer people die who come ready.", 2, "3", { fx = { insight = 2, flag = prepF } } },
				{ "Let it pass", "It will come again when you are ready.", 0, "later" } } })
	end
	table.insert(nodes, { "3", "Ready", ({ "A season of breathing, fasting and listening. It is still there, waiting. You are steadier than you were.", "You eat plain rice for ninety days, and sleep on a board, and learn how to let a breath go without watching it leave. On the ninety-first morning you can't think of anything else to do first.",
		"By the end of the season you can sit through a whole thunderstorm without moving. You're not less frightened. You've only got better at sitting next to it." })[(si - 1) % 3 + 1],
		route = fuseRoute("3"),
		choices = { { fuseT, "Now.", 0, "roll", { major = true } }, { "Not yet", "It will wait.", 0, "later" } } })
	table.insert(nodes, { "roll", "The Change", "...", quiet = true, choices = {}, route = function(G)
		return math.random() < death(G, rar, G.flags and G.flags[prepF]) and (aid .. "_dead") or (aid .. "_won")
	end })
	table.insert(nodes, { "won", name, ("It hurts in a way that has no edges. Then it stops, and you are different all the way through.\n\n%s: '%s'\n\nYour body has learned a move: %s. Equip it in your moveset."):format(name, line, c.move[1]), quiet = true, fx = { flag = "con_" .. id },
		choices = { { "Walk on, changed", "Your body is yours, and more.", 0, "end" } } })
	table.insert(nodes, { "dead", "BAD ENDING: The Body Refused You", "The change starts, and then it stops halfway, and you understand very clearly that it is not going to finish.\n\nWhite.\n\n\"Not that one,\" Xian says gently. \"Not yet.\" And sends you back, with something broken that does not quite heal.", quiet = true, bad = true,
		fx = { story = -0.01, karma = -2, flag = aid .. "_died" },
		choices = { { "Wake on the road", "Xian sends you back. Something stays broken.", 0, "end", { flag = "died_once" } } } })
	table.insert(nodes, { "later", "Not Yet", ({ "You walk away from it. You will know where to find it when you are stronger.", "Not tonight. You say it out loud, so that you'll both have heard.", "You leave it where it is, and go and have some soup. You're almost sure that was the right thing." })[(si - 1) % 3 + 1], quiet = true,
		choices = { { "Walk on", "It will wait.", 0, "end" } } })
	local r1 = nodes[1].route
	nodes[1].route = function(G) F(G).bx_last = lived(G); return r1 and r1(G) or nil end
	local minR = B.MINREALM[rar] or 0
	local off = hash(aid) % 4
	local need = function(G)          -- part 65: what a crossing asks: the same, without the waiting
		if (G.flags and G.flags["con_" .. id]) or (G.majorRealm or 0) < minR then return false end
		if kind == "insight" then return (B.cmp(G)[c.el] or 0) >= B.need(rar, c.el) end
		if kind == "special" then local ok, v = pcall(src.cond, G); return ok and v == true end
		return true
	end
	local test = function(G)
		if G.flags and G.flags["con_" .. id] then return false end
		if (G.majorRealm or 0) < minR then return false end
		local last = G.flags and tonumber(G.flags.bx_last)
		if last then local n = lived(G); if n >= last and n - last < B.GAP then return false end end
		if kind == "insight" then return (B.cmp(G)[c.el] or 0) >= B.need(rar, c.el) end
		if kind == "special" then local ok, v = pcall(src.cond, G); return ok and v == true end
		return (os.time() // 900 + off) % 4 == 0          -- a relic is only on your road some of the time
	end
	Fa.build(STEPS_, A, { id = aid, title = "The Way of the " .. name, loc = B.LOC[c.el] or "outskirts", prio = kind == "relic" and 1 or 3, test = test, need = need, nodes = nodes })
	for _, k in ipairs({ "_later", "_dead" }) do local s = STEPS_[aid .. k]; if s then for _, chx in ipairs(s.choices) do chx.reopen = aid end end end
	local SAY = { ["_roll"] = kind == "relic" and "You put it in your body, and hold on." or "You stop holding the door shut, and let it in.",
		["_2"] = "You take it. It is heavier than it looks.", ["_3"] = "You wait a whole season, and make yourself ready.", ["_later"] = "You leave it for another day." }
	for _, k in ipairs({ "_1", "_2", "_3" }) do
		local s = STEPS_[aid .. k]
		if s then
			s.noInstants, s.noLoops, s.loops, s.loopCount = true, true, {}, nil          -- nobody haggles in the middle of a trial
			for _, chx in ipairs(s.choices) do
				local to = tostring(chx.leadsTo):sub(#aid + 1)
				if chx.fight then chx.recap = "You take it from them. None of them follows you." elseif SAY[to] then chx.recap = SAY[to] end; chx.rulesDesc = true          -- what happened, not the warning again
				if to == "_roll" then chx.gate = function(G) chx.title = ("%s  (death chance %d%%)"):format(fuseT, pct(G)); return true end end          -- the odds show even if you left and came back
			end
		end
	end
	B.stats.arcs = (B.stats.arcs or 0) + 1
end

function B.install(STEPS_, A)
	STEPS = STEPS_
	B.stats.arcs = 0
	local ok, Life = pcall(function() return require(RS.XianLife) end)
	if ok and type(Life) == "table" and Life.CON then
		for _, c in ipairs(B.CON) do
			if not Life.CONBY[c[1]] then
				local id = c[1]
				local e = { c[1], c[2], c[3], c[4], c[5], c[6], c[7], function(G) return G.flags and G.flags["con_" .. id] == true end }
				table.insert(Life.CON, e); Life.CONBY[id] = e
			end
		end
	end
	if A then for _, c in ipairs(B.CON) do for si, src in ipairs(c.src) do arcFor(STEPS_, A, c, si, src) end end end
	B.installWorldChild(STEPS_)
	return B.stats.arcs
end

-- ═══════════════════════════════════════ the world-child becomes a move
B.WC_REALM = 7          -- Nascent Soul: a soul that can stand outside its body can hold a world (hard mode: one more)
function B.wcNeed(G)
	local ok, st = pcall(function() local W = require(game:GetService("ReplicatedStorage").XianWill); return W.stage(G) >= W.WORLD_STAGE end)
	if ok and st then return 0 end          -- v28 part 46: a strong enough Will can hold a world without the realm
	return B.WC_REALM + (hard(G) and 1 or 0)
end
function B.installWorldChild(STEPS_)
	local m = STEPS_ and STEPS_.sp_wc_merge
	if not m or m._wcHooked then return end
	m._wcHooked = true
	for _, k in ipairs({ "memory", "purpose", "merge", "bloom", "daughter", "ruin", "devour", "dead" }) do          -- part 45: the big scenes keep only their written choices
		local s = STEPS_["sp_wc_" .. k]
		if s then
			local keep = {}
			for _, c in ipairs(s.choices or {}) do if not (c.added or c.filler or c.mixed or c.pers) then table.insert(keep, c) end end
			if #keep > 0 then s.choices = keep end
			s.onlyWritten, s.bespoke, s.tenDone, s.noInstants, s.noLoops, s.loops, s.loopCount = true, true, true, true, true, {}, nil
		end
	end
	local old = m.route          -- XianArcs8 folds the node's on() into route
	m.route = function(G)
		local r = old and old(G) or nil
		local f = F(G)
		if f.wc_noted then return r end
		f.wc_noted = true
		if (G.majorRealm or 0) >= B.wcNeed(G) then
			if hard(G) then
				f.wc_world_move_hard = true
				G._storyNote = { title = "A WORLD'S GRUDGE", text = "She was a world her own Heaven ended. In this world, Heaven hates you too. Your soul was big enough to hold her, and she remembers everything.\n\nNew move: The Ended World Remembers. Equip it in your moveset.", col = Color3.fromRGB(235, 95, 90) }
			else
				f.wc_world_move = true
				G._storyNote = { title = "TWO SUNS", text = "Your soul was big enough to hold her: a world with two suns, folded inside you.\n\nNew move: Two Suns Rise. Equip it in your moveset.", col = Color3.fromRGB(255, 215, 110) }
			end
		else
			f.wc_world_small = true
			G._storyNote = { title = "TOO SMALL, FOR NOW", text = ("She took root, but your soul is still small for a world. She sleeps inside you, waiting. (Her power wakes at realm %d.)"):format(B.wcNeed(G) + 1), col = Color3.fromRGB(255, 190, 90) }
		end
		return r
	end
end
function B.wcWake(G)          -- a world-child who slept in a small soul wakes when you grow into her
	local f = F(G)
	if f.wc_world_small and not f.wc_world_move and not f.wc_world_move_hard and (G.majorRealm or 0) >= B.wcNeed(G) then
		if hard(G) then f.wc_world_move_hard = true else f.wc_world_move = true end
		return true
	end
	return false
end

-- ═══════════════════════════════════════ moves for the moveset (XianBattle.pool)
B.WC_MOVES = {
	soft = { id = "wc:twosuns", name = "Two Suns Rise", cost = 3, m = 2.6, n = 1, fx = "burn", desc = "The world inside you lets both its suns rise at once. It burns.", rarity = "Mythic", src = "The world-child" },
	hard = { id = "wc:grudge", name = "The Ended World Remembers", cost = 3, m = 1.05, n = 3, fx = "pierce", desc = "A world its own Heaven ended lends you its grudge. Three blows through any guard.", rarity = "Mythic", src = "The world-child (hard)" },
}
function B.moves(G)
	local out = {}
	local f = G.flags or {}
	pcall(B.wcWake, G)
	if f.wc_world_move then table.insert(out, B.WC_MOVES.soft) end
	if f.wc_world_move_hard then table.insert(out, B.WC_MOVES.hard) end
	for _, c in ipairs(B.CON) do
		if f["con_" .. c[1]] then
			local mv = c.move
			table.insert(out, { id = "body:" .. c[1], name = mv[1], cost = mv[2], m = mv[3], n = mv[4], fx = mv[5], desc = mv[6], rarity = c[3], src = c[2] })
		end
	end
	return out
end

return B
