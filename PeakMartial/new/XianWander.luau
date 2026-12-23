-- XianWander v28 part 29: EXPLORATION. Cultivation worlds are walked, not teleported through. Between the great arcs (and now and
-- then in the middle of one) you wander: a valley, a ruin, a frozen market, a wreck on a river. Each place has something to
-- find if you look, and somebody who matters to no story but their own. Some of what you find is a thread that leads into a
-- completely different storyline (a strange child, a coffin that talks, a fallen star, an old man selling tea).
-- Picked by XianSoul.due by the region you are in; each place is seen once per life.
local M = { STEPS = {}, LIST = {} }
local function ch(c)
	local o = c[5] or {}
	local to = c[4] == "end" and "__return" or c[4]
	local x = { title = c[1], desc = c[2], karma = c[3], leadsTo = to }
	for k, v in pairs(o) do x[k] = v end
	return x
end
local function step(id, title, text, choices, loc, arc)
	local cs = {}; for _, c in ipairs(choices) do table.insert(cs, ch(c)) end
	M.STEPS[id] = { id = id, title = title, branchName = title, logTitle = title, logText = text, desc = "", location = loc, choices = cs, noInstants = true, noLoops = true, bespoke = true, wander = true, arcTitle = arc }
end
-- { key, region, loc, title, text, deep = { title, text, choices }, npc = { short, title, text, choices } }
local function place(p)
	local id = "ex_" .. p[1]
	local arc = "Wandering: " .. p[4]
	step(id, p[4], p[5], {
		{ p.look or "Look around properly", "There is more here than the road shows you.", 0, id .. "_deep" },
		{ "Talk to " .. p.npc[1], "Someone who has nothing to do with your story. Yet.", 1, id .. "_npc" },
		{ "Move on", "The road is long.", 0, "end" } }, p[3], arc)
	step(id .. "_deep", p.deep[1], p.deep[2], p.deep[3], p[3], arc)
	step(id .. "_npc", p.npc[2], p.npc[3], p.npc[4], p[3], arc)
	table.insert(M.LIST, { key = p[1], region = p[2], id = id })
end

-- ══════════════════════ PEAKS
place { "crane", "peak", "heaven_garden_peak", "The Garden Above the Clouds",
	"The path climbs until the clouds are below you. At the top there is a garden nobody planted: white peaches, silver grass, and a pond so still it reflects the stars in daylight. Cranes walk between the trees as if they own it. They probably do.",
	look = "Follow the cranes", deep = { "The Cranes' Grave", "The cranes lead you to a hollow full of bones: crane bones, thousands of them, each one wrapped in silver grass. In the middle sits an old woman feeding the living cranes rice from her hand. She does not look up.\n\n'They come here to die,' she says. 'And I come here to keep them company. Don't touch the bones. They're worth a fortune, and they're not yours.'", {
		{ "Sit with her and feed the cranes", "Some places are holy. Treat this one like it.", 6, "end", { fx = { insight = 4, harmony = 2 } } },
		{ "Steal a crane skull while she isn't looking", "A fortune is a fortune.", -6, "end", { fx = { stones = 8 }, flag = "ex_crane_thief" } },
		{ "Rob the old woman", "She's alone up here. Who would know?", -10, "end", { fight = { name = "The old woman feeding the cranes" }, fx = { stones = 6 } } } } },
	npc = { "the peach picker", "Hu the Peach Picker", "A boy of maybe fourteen is up a peach tree, eating more than he picks. 'Don't tell anyone,' he says through a mouthful. 'Every peach up here is worth a year of cultivation. Supposedly. I've eaten two hundred. I'm still weak as wet paper.' He grins and throws you one.", {
		{ "Eat the peach", "Worth a year, supposedly.", 0, "end", { fx = { qi = 6 } } },
		{ "Save the peach to sell", "Somebody will believe it's worth a year.", -1, "end", { fx = { stones = 4 } } },
		{ "Ask him where he really comes from", "Boys don't just appear above the clouds.", 2, "sp_wc", { recap = "The peach picker told you about a strange child he saw walking out of the sky." } } } } }
place { "bell", "peak", "oracle_shrine_peak", "The Shrine That Rings Itself",
	"There is a bronze bell on the mountain path with no rope and no clapper. It rings anyway, once an hour, and every time it rings the snow on the slopes slides a little. Pilgrims leave coins at its foot and do not stay long.",
	look = "Climb up and touch the bell", deep = { "What the Bell Remembers", "When you put your hand on it, the bell stops ringing for the first time in a hundred years. In the silence you hear what it has been drowning out: a voice, very old and very tired, under the mountain. It is asking someone, anyone, to let it out.", {
		{ "Answer the voice", "It sounds lonely. Lonely things should be answered.", 2, "sp_sc", { recap = "You answered a voice under the mountain." } },
		{ "Let the bell ring again", "Some voices are buried for a reason.", 2, "end", { fx = { insight = 3 } } },
		{ "Take the pilgrims' coins", "Nobody's guarding them.", -4, "end", { fx = { stones = 5 } } } } },
	npc = { "the bell keeper", "Keeper Shao of the Bell", "Keeper Shao is a nervous man with a broom, sweeping snow off steps that fill up again behind him. 'Don't touch the bell,' he says before you've said anything. 'Everyone wants to touch the bell. My father kept it, and his father. None of us know why. We just know we mustn't stop.'", {
		{ "Help him sweep", "Pointless work done properly is still work done properly.", 3, "end", { fx = { mastery = 1, harmony = 1 } } },
		{ "Ask what happens if it stops", "Somebody must have wondered.", 0, "end", { fx = { insight = 2 } } },
		{ "Laugh at his family's whole life", "Three generations sweeping snow.", -3, "end" } } } }
place { "nest", "peak", "star_nest_peak", "Where the Stars Fall",
	"On the highest peak of the range there is a crater full of black glass, and every night a few more stars fall into it. Locals swear it. You don't believe them until, at midnight, a light comes down out of the sky and lands with a sound like a dropped bowl.",
	look = "Go and see what fell", deep = { "The Thing in the Crater", "It is a woman, or something shaped like one: white skin cracked like porcelain, light leaking out through the cracks, wings of white feathers broken under her. She opens eyes with no pupils and looks at you.\n\n'Don't tell them where I am,' she whispers. 'The Heavens. Please.'", {
		{ "Help her", "Whatever she is running from, she is hurt.", 6, "sp_se", { recap = "A wounded envoy of the Heavens fell into the crater, and you went to help her." } },
		{ "Leave her for whoever comes looking", "Heaven's business is Heaven's business.", 0, "end" },
		{ "Finish her and take the light", "Starlight is worth more than gold.", -12, "end", { fight = { name = "The fallen star", realm = 2 }, flag = "se_killed", fx = { qi = 15 } } } } },
	npc = { "the star counter", "Old Lu Who Counts Stars", "Old Lu sits at the crater's edge with an abacus and a blanket. He has counted every star that has fallen here for forty years. 'Eleven thousand and six,' he says. 'Something's wrong up there. They don't fall like this when Heaven is at peace.'", {
		{ "Count with him for a night", "Someone should check his numbers.", 2, "end", { fx = { insight = 4 } } },
		{ "Ask what's wrong up there", "He's had forty years to think about it.", 0, "end", { fx = { insight = 2 } } },
		{ "Steal his blanket", "It's cold up here.", -3, "end" } } } }
-- ══════════════════════ WILDS
place { "grove", "wild", "elder_grove_forest", "The Elder Grove",
	"The trees here are older than the empire. They don't like axes, and nobody who brought one has come back to say what happened. You leave yours at the edge out of politeness.",
	look = "Walk to the heart of the grove", deep = { "The Tree That Asks", "At the heart of the grove there is a tree with a face in its bark, half asleep. It opens one wooden eye. 'A cultivator,' it says, in a voice like a falling branch. 'Answer a riddle and I will give you a seed. Answer it wrong and you will be the seed.'", {
		{ "Answer the riddle", "What harm could a riddle do?", 2, "end", { fx = { insight = 5, herbs = 2 } } },
		{ "Burn the tree", "Talking trees are a problem waiting to happen.", -10, "end", { fight = { name = "The Elder Tree", realm = 3 }, fx = { qi = 10 } } },
		{ "Bow and leave without answering", "Know when a game isn't worth playing.", 2, "end" } } },
	npc = { "the woodcutter", "The Woodcutter Without an Axe", "A huge, gentle man sits on a stump, whittling with his thumbnail. He came here to cut a tree for his daughter's dowry chest, he says. The grove took his axe. So he's waiting. 'It'll give it back when it thinks I've learned something. Twelve years now.'", {
		{ "Ask what he's learned", "Twelve years is a long lesson.", 2, "end", { fx = { insight = 3 } } },
		{ "Promise to find his daughter and tell her where he is", "Twelve years is long to wait for a father.", 4, "end", { flag = "ex_woodcutter_promise" } },
		{ "Challenge him, just to see", "There is something off about a man who whittles with his thumb.", -2, "end", { fight = { name = "The woodcutter without an axe" } } } } } }
place { "pasture", "wild", "dream_pasture_valley", "The Valley Where Sheep Dream",
	"Everything in this valley is asleep: the sheep, the shepherd dogs, the grass, which leans in one direction as if listening to a lullaby. You feel your own eyes getting heavy before you are halfway across.",
	look = "Lie down and let it take you", deep = { "Somebody Else's Dream", "You dream you are a child who isn't you, in a world that isn't this one: a sky with two suns, a city made of glass, a voice calling a name you almost know. Then the city breaks, and the child falls through a hole in the sky, and lands here.\n\nYou wake up with tears on your face, and the feeling that the child is somewhere close.", {
		{ "Go looking for the child", "Dreams in a place like this mean something.", 2, "sp_wc", { recap = "You dreamed of a child falling out of another world, and went looking for her." } },
		{ "Shake it off and keep walking", "Just a dream.", 0, "end", { fx = { qi = 3 } } } } },
	npc = { "the shepherd", "Granny Wen and Her Sleeping Flock", "The shepherd is the only one awake: a tiny old woman knitting with three needles at once. 'They sleep because they're happy,' she says. 'I stay awake because somebody has to be unhappy enough to watch.'", {
		{ "Offer to watch the flock so she can sleep", "One night of rest.", 4, "end", { fx = { harmony = 3 } } },
		{ "Ask what she's watching for", "Nobody watches for nothing.", 0, "end", { fx = { insight = 2 } } },
		{ "Steal a sleeping sheep", "Dinner.", -3, "end", { fx = { hp = 10 } } } } } }
place { "moonhill", "wild", "moon_hill_wild", "The Hill Where Wolves Don't Howl",
	"Every wolf in these hills goes silent on this one hill. You find out why at dusk: there is a wolf-shaped hole in the grass at the top, scorched black, as if something enormous lay down here once and burned.",
	look = "Lie in the burned shape", deep = { "The Moon's Old Hound", "Lying in the scorch mark, you feel it: a heartbeat in the hill, slow, enormous, asleep. Whatever lay here sank into the earth and is still down there, dreaming. When you sit up, there are three wolves sitting in a circle around you, watching. Not hungry. Waiting.", {
		{ "Howl to them", "See what happens.", 2, "sq_pack_a", { recap = "You howled to the silent wolves on the burned hill, and they answered." } },
		{ "Back away slowly", "Never turn your back. Never run.", 0, "end", { fx = { insight = 2 } } },
		{ "Kill the biggest wolf", "Show them who the predator is.", -6, "end", { fight = { name = "The grey wolf" }, fx = { herbs = 1 } } } } },
	npc = { "the trapper", "Ma the Trapper, Who Never Traps Anything", "Ma has set two hundred traps on this hill and caught nothing in five years. He doesn't seem to mind. 'The wolves step over them,' he says, proudly, as if they were his wolves. 'Clever things. Cleverer than people.'", {
		{ "Help him move his traps", "Maybe a new spot.", 1, "end", { fx = { herbs = 1 } } },
		{ "Ask about Hunter Kang", "Trappers know hunters.", 0, "cs_kang" },
		{ "Spring all his traps", "Let the wolves have their hill.", 3, "end" } } } }
place { "bog", "wild", "halfblood_wild_valley", "The Bog of Lost Names",
	"Mist lies on the bog like milk. Somewhere out in it, a voice keeps calling a name, over and over, the way you'd call a lost dog. It isn't your name. After a while you start to wish it were, because it sounds like whoever is calling would be so glad to find you.",
	look = "Follow the voice", deep = { "The Woman in the Bog", "The voice belongs to a woman up to her waist in black water, holding out her hands. She has been calling for her son for so long that she has forgotten what he looked like. 'Is it you?' she asks you. 'Please let it be you.'", {
		{ "Tell her it's you", "A kind lie, for a lonely ghost.", 2, "end", { fx = { harmony = 2 }, flag = "ex_bog_lie" } },
		{ "Tell her the truth", "She deserves the truth, even if it hurts.", 4, "end", { fx = { insight = 3 } } },
		{ "Pull her out of the water", "Ghost or not, she's drowning.", 2, "sd_ghost_1" } } },
	npc = { "the frog catcher", "Little Bao Who Catches Frogs", "A muddy girl with a sack full of frogs. 'They're for the medicine shop,' she says. 'The bog frogs dream, so their skin cures bad dreams. Want one? Three coppers. I'll throw in a story.'", {
		{ "Buy a frog and hear the story", "Three coppers well spent.", 2, "end", { fx = { herbs = 1, insight = 1 } } },
		{ "Let her frogs go", "They looked unhappy.", -1, "end" },
		{ "Ask about the voice in the mist", "She must hear it every day.", 0, "end", { fx = { insight = 2 } } } } } }
-- ══════════════════════ TOWNS
place { "gamble", "town", "gambling_den_town", "The House of Ninety Drawers",
	"The pawnshop is built on stilts over a river, so that people who shout can be put out by the back door. Ninety clerks sit at ninety counters, and there are things in the drawers behind them that nobody ought to be able to leave: a singing voice, somebody's good knee, a Tuesday.",
	look = "Go up to a counter", deep = { "The Counter at the Back", "The quiet counter at the back has only one clerk: an old man in a stained robe who has never been known to give a fair price. He looks you over, boots first. 'One favour,' he says. 'I'll give you one of mine for one of yours. You won't know what it is until I ask for it. Nor will I.'", {
		{ "Swap him a favour for a favour", "His hand is very dry.", 0, "sp_om", { recap = "You swapped a favour for a favour with the old clerk at the back of the pawnshop." } },
		{ "Watch him for an hour first", "Everyone comes away worse off, and thanks him. Find out how.", 0, "end", { fx = { insight = 4 } } },
		{ "Accuse him of cheating, loudly", "In a shop like this, an accusation is a fight.", -2, "end", { fight = { name = "The old clerk at the back" } } } } },
	npc = { "the debtor", "Fan the Unlucky", "A young man is being held upside down off the back balcony by two very large people. 'I'll pay!' he keeps shouting. 'I'll pay by Thursday!' It is, someone helpfully tells you, already Friday.", {
		{ "Pay his debt", "Twelve stones. Ouch.", 6, "end", { fx = { stones = -12 }, flag = "ex_fan_saved" } },
		{ "Fight the two very large people", "They look slow.", 2, "end", { fight = { name = "Two very large debt collectors" } } },
		{ "Go through his pockets while he's upside down", "It's mostly falling out anyway.", -4, "end", { fx = { stones = 3 } } } } } }
place { "mend", "town", "mending_shop_town", "The Shop That Mends Anything",
	"A sign over a narrow door: WE MEND ANYTHING. Inside, shelves of things waiting to be collected: a cracked sword, a torn kite, a jar labelled 'one marriage, broken', a cage with a sleeping shadow in it.",
	look = "Read the labels on the shelves", deep = { "Things Left Unclaimed", "Most of the things here were mended and never collected. A doll with a child's name on it. A sword labelled 'for when he comes home from the war'. A letter of apology, sealed, addressed to a person who died forty years ago. The shopkeeper says you can take one, if you promise to deliver it.", {
		{ "Take the sword, and find the soldier's family", "Somebody was waiting.", 4, "end", { fx = { mastery = 2 }, flag = "ex_mend_sword" } },
		{ "Take the jar labelled 'one marriage, broken'", "What would that even do?", 0, "end", { fx = { insight = 3 } } },
		{ "Take the sleeping shadow", "It looks valuable. It looks dangerous. Both are good.", -2, "ax_house_noise" } } },
	npc = { "the mender", "Auntie Gao, Who Mends Things", "Auntie Gao has needles in her hair and glue on her sleeves and no patience. 'Everyone wants me to mend things,' she says. 'Nobody wants me to mend them. You. What's broken in you?'", {
		{ "Tell her the truth", "Something is. Let her look.", 4, "end", { fx = { harmony = 3, insight = 2 } } },
		{ "Ask her to mend your weapon instead", "Practical things first.", 0, "end", { fx = { mastery = 1 } } },
		{ "Tell her nothing's broken", "She doesn't believe you either.", 0, "end" } } } }
place { "spirit", "town", "spirit_market_town", "The Market of Small Spirits",
	"Once a month the small spirits come to trade: a rain spirit selling puddles, a hearth spirit selling warmth by the hour, a spirit of lost keys who sells nothing and just wants to talk. Mortals walk through and see only an empty square.",
	look = "Shop properly", deep = { "The Stall That Sells Futures", "At the end of the market a spirit with no face sells futures: little glass marbles, each with a tiny moving picture inside. 'One future each,' it says. 'Not yours. Someone's. You won't know whose until it happens.'", {
		{ "Buy a future", "Somebody's tomorrow, in a marble.", 0, "end", { fx = { insight = 5, stones = -3 } } },
		{ "Ask to see Lady Mei's future", "The fox has more enemies than friends.", 0, "cs_mei" },
		{ "Smash the stall", "Futures shouldn't be for sale.", -4, "end", { fight = { name = "The faceless spirit merchant", realm = 2 } } } } },
	npc = { "the spirit of lost keys", "The Spirit of Lost Keys", "It looks like a small rattling cloud of keys, and it is delighted to see you. Nobody ever talks to it. It knows where every key in the empire is, and every lock they open, and it is so very lonely.", {
		{ "Talk with it until dawn", "Everybody deserves someone to talk to.", 4, "end", { fx = { insight = 4, harmony = 2 } } },
		{ "Ask it where a treasury key is", "It knows every key.", -2, "end", { fx = { stones = 7 } } },
		{ "Ask what it would like for itself", "Nobody ever asks.", 3, "end", { fx = { harmony = 2 } } } } } }
place { "bridge", "town", "river_bridge_town", "The Town Built on a Bridge",
	"The whole town is built on one bridge: houses stacked on houses, laundry strung across the river, a temple balanced on the central arch. Nobody is allowed to own land here, so nobody does. They own air.",
	look = "Climb to the temple on the arch", deep = { "The Bridge's Keystone", "The temple is built around the keystone of the bridge, and the keystone is cracked. The monks pray over it night and day. If it breaks, the whole town falls into the river. They have been praying for a hundred years. The crack is getting wider.", {
		{ "Pour your own qi into the stone", "It might hold another hundred years.", 6, "end", { fx = { qi = -10, harmony = 4, insight = 3 } } },
		{ "Find a better mason, not more prayer", "Gods don't fix cracks. Masons do.", 2, "cs_tie", { recap = "You went looking for a man who knows stone, for a town on a cracked bridge." } },
		{ "Tell them to move, and leave", "Some towns should fall.", -2, "end" } } },
	npc = { "the bridge child", "Pip, Who Has Never Touched the Ground", "Pip is eight and has never once set foot on land. She asks what it is like. Is it soft? Does it move? Does it hurt to walk on? She has heard terrible things about mud.", {
		{ "Carry her to the bank and let her stand on grass", "Five minutes on the ground.", 4, "end", { fx = { harmony = 3 } } },
		{ "Tell her the ground is terrible", "Mud everywhere. Stay on the bridge.", 1, "end" },
		{ "Tell her about the whole world", "Mountains, deserts, the sea.", 2, "end", { fx = { insight = 1 } } } } } }
-- ══════════════════════ RUINS
place { "glass", "ruin", "glass_tower_archive", "The Glass Tower",
	"A tower of green glass, cracked from top to bottom, full of shelves of glass books. You can read them only by holding them up to the sun. Half of them are histories of things that never happened.",
	look = "Read the histories", deep = { "The History of You", "On the highest shelf there is a glass book with your name on it, written in a hand you don't know. You hold it to the light. It tells your life, everything you've done since you arrived, and then it keeps going, into chapters that haven't happened yet, until the glass goes dark.", {
		{ "Read your future", "You'll never know what it costs until you've paid it.", 0, "end", { fx = { insight = 8 }, flag = "ex_glass_future" } },
		{ "Smash the book", "Nobody writes your story but you.", 0, "end", { fx = { qi = 6 } } },
		{ "Look for who wrote it", "Someone's been watching.", 0, "kx_library_book" } } },
	npc = { "the glass reader", "Sister Ying, Who Reads With Light", "A nun who has read here so long that her eyes have gone pale green. 'Most of these are lies,' she says happily. 'Lies are history's way of telling you what people wanted.'", {
		{ "Ask her favourite lie", "Every scholar has one.", 2, "end", { fx = { insight = 3 } } },
		{ "Ask about the Shadow Library", "Scholars know scholars.", 0, "cs_wen" },
		{ "Steal a glass book", "Lies sell, too.", -3, "end", { fx = { stones = 4 } } } } } }
place { "stair", "ruin", "ruined_stair_ruin", "The Stair to Nowhere",
	"A stone staircase climbs out of a field of rubble, ninety-nine steps up into the empty sky, and stops. Whatever it led to is gone. Pilgrims climb it anyway and stand at the top with their arms out.",
	look = "Climb to the top", deep = { "At the Top of Nothing", "At the top step you can see the outline of the palace that used to be here, drawn in the air like a ghost of a building. A door hangs in nothing, half open. Through it you can hear court music, and someone calling for the sweeper.", {
		{ "Step through the door", "Into whatever's left.", 0, "ex_mirrorhall_hall", { recap = "You stepped through a door hanging in the sky." } },
		{ "Close the door", "Some doors should stay shut.", 2, "end", { fx = { insight = 3 } } },
		{ "Jump", "See what holds you.", -2, "end", { fx = { hp = -20, qi = 10 } } } } },
	npc = { "the sweeper", "The Old Sweeper of the Stairs", "An old man sweeps the ninety-nine steps every morning, though nothing ever lands on them. His broom never touches the stone twice in the same place. When you greet him, the leaves on the trees below stop moving.", {
		{ "Ask to learn to sweep", "There is something in how he moves.", 2, "sp_om", { recap = "You asked the old sweeper of the stairs to teach you to sweep." } },
		{ "Leave him in peace", "Some old men just like sweeping.", 0, "end" },
		{ "Kick his pile of nothing over", "See what he does.", -4, "end", { fight = { name = "The old sweeper of the stairs" } } } } } }
place { "maphall", "ruin", "map_hall_archive", "The Hall of Maps",
	"A long hall whose floor is a map of the whole world, inlaid in coloured stone. Some cities on it don't exist. Some cities that exist aren't on it. In one corner, someone has been chiselling a new mountain range in, very slowly, very recently.",
	look = "Find out who is chiselling", deep = { "The Cartographer of Things to Come", "The chisel belongs to a woman who maps things before they exist. The mountains she is carving will rise next year, she says. Last month she carved a city burning. It burned. She looks at you and starts, with great reluctance, to carve your face into the floor.", {
		{ "Ask what she's carving next to you", "Every map has a key.", 0, "end", { fx = { insight = 5 } } },
		{ "Stop her hand", "Nobody maps you.", -2, "end", { fight = { name = "The cartographer" } } },
		{ "Ask where the coffin under the mountain is", "If she maps everything, she maps that too.", 0, "sp_sc" } } },
	npc = { "the map thief", "Rat-Ears Zhu, Map Thief", "Rat-Ears Zhu is prising a ruby city out of the floor with a spoon. 'It's fine,' he whispers. 'That city fell in a war. Nobody's going to miss it twice.'", {
		{ "Help him prise it out", "Split the ruby.", -3, "end", { fx = { stones = 5 } } },
		{ "Report him to nobody", "Nobody is here to report to.", 0, "end" },
		{ "Ask what other maps he's stolen", "A map thief knows things.", 1, "end", { fx = { insight = 3 } } } } } }
-- ══════════════════════ WATER
place { "wharf", "water", "river_village", "The Village That Floats",
	"The river floods every year, so this village simply floats: houses on rafts, tied together with rope, drifting downriver an inch a day. In a hundred years it will reach the sea. Nobody here is in a hurry.",
	look = "Walk the rope-bridges between houses", deep = { "The Raft Nobody Visits", "At the edge of the village there is a raft with a house nobody goes near. Fishermen spit when they pass it. Inside, a young man with wet hair sits mending a ferry pole, and the floor around him is always wet, though it hasn't rained in a month.", {
		{ "Knock", "Nobody should be that alone.", 2, "cs_qing", { recap = "You knocked on the door of the raft nobody visits." } },
		{ "Ask the fishermen why they spit", "Gossip is a map too.", 0, "end", { fx = { insight = 2 } } },
		{ "Cut the raft loose", "Let it drift. It's bad luck anyway.", -6, "end" } } },
	npc = { "the net mender", "Grandfather Lo of the Nets", "Grandfather Lo has mended nets for sixty years and has opinions about all of them. He tells you which fish are clever, which ones are cowards, and which one, a giant golden carp, owes him money.", {
		{ "Help him mend a net", "Your fingers learn something.", 2, "end", { fx = { mastery = 1, harmony = 1 } } },
		{ "Ask about the golden carp", "A fish that owes money?", 0, "sd_pig_1" },
		{ "Ask about the drowned on this river", "Old fishermen remember.", 0, "rx_echo_ferry" } } } }
place { "lake", "water", "cold_peak", "The Lake That Freezes Upside Down",
	"This lake freezes from the bottom up. In winter you can walk on the water and look down through it at a sheet of ice far below, with things frozen in it: a boat, a horse, a man in old armour, looking up.",
	look = "Dive down to the ice", deep = { "The Frozen General", "The man in the ice is a general from a war nobody remembers. His eyes are open. His hand is reaching for something on his belt: a seal with a royal crest, Red Dynasty, three hundred years old. The ice around the seal is thin enough to break.", {
		{ "Take the seal", "A royal seal is a key to many doors.", 0, "cs_yue", { flag = "ex_red_seal", recap = "You took a three-hundred-year-old Red Dynasty seal from the frozen general." } },
		{ "Leave him his seal", "He died holding it. Let him keep it.", 4, "end", { fx = { insight = 3 } } },
		{ "Break him out of the ice", "Nobody should be frozen forever.", 0, "end", { fight = { name = "The frozen general", realm = 2 }, fx = { mastery = 3 } } } } },
	npc = { "the ice cutter", "Ice-Cutter Dou", "Dou cuts blocks of ice and sells them in the summer to rich men in the city. He never cuts near the frozen things. 'They're not dead,' he says. 'Just waiting. You don't wake something that's waiting.'", {
		{ "Help him cut ice", "Hard honest work.", 2, "end", { fx = { hp = 10, stones = 2 } } },
		{ "Ask what they're waiting for", "He's thought about it.", 0, "end", { fx = { insight = 2 } } },
		{ "Steal his ice saw", "It's a good saw.", -2, "end" } } } }
place { "docks", "water", "ninefold_ferry_docks", "The Docks at Low Tide",
	"When the tide goes out at the Ninefold Docks it goes out a long way, and leaves behind things the river has swallowed over a thousand years: anchors, coins, a stone face as big as a house, and a child sitting on it, alone.",
	look = "Go to the child on the stone face", deep = { "The Child on the Stone", "She is maybe six, barefoot, in clothes made of a cloth you have never seen. She is looking at the sky as if she is trying to remember the way back. When she sees you, she smiles, holds out her arms to be picked up, and says, in perfect calm: 'I think I was a world, before.'", {
		{ "Pick her up", "Whatever she means, she shouldn't be alone.", 4, "sp_wc", { recap = "You found a strange child on a stone face at low tide." } },
		{ "Back away from her", "Something is very wrong with that child.", 0, "end" },
		{ "Leave her for the tide", "Not your child. Not your problem.", -8, "end" } } },
	npc = { "the mudlark", "Mudlark Song", "Song scrapes through the mud for coins and finds about one a day. He has found other things: a sword that hums, a bottle with a voice in it, and a ledger page with a woman's name and the word 'sold'. 'Sparrow's mother,' he says. 'Everyone round here knew her.'", {
		{ "Buy the ledger page", "Someone should have it.", 2, "cs_sparrow", { flag = "ex_sparrow_page" } },
		{ "Buy the humming sword", "Swords should hum.", 0, "end", { fx = { mastery = 2, stones = -4 } } },
		{ "Dig with him for a while", "One coin a day is still a coin.", 1, "end", { fx = { stones = 1 } } } } } }
-- ══════════════════════ DEEP PLACES
place { "warren", "deep", "warren_cave", "The Warren",
	"A cave system where a hundred families live underground, hiding from a war that ended thirty years ago. Nobody has told them. Or rather, people have told them, and they didn't believe it.",
	look = "Go down to the lowest tunnels", deep = { "The Thing They Feed", "In the lowest tunnel the families leave food every night for something that lives in the dark. It is not a beast. It is a person, or was: a soldier from the war, gone half to stone, who guards the warren because nobody ever relieved him of the duty.", {
		{ "Tell him the war is over", "Somebody has to.", 6, "end", { fx = { insight = 4, harmony = 3 } } },
		{ "Fight him for the way deeper", "Stone breaks.", -4, "end", { fight = { name = "The stone sentry" }, fx = { mastery = 2 } } },
		{ "Ask him who gave the order", "Orders have names on them.", 0, "re_grave_stone" } } },
	npc = { "the warren elder", "Elder Kuo, Who Won't Go Up", "Elder Kuo is a hundred years old and has not seen the sun for thirty. 'They say the war's over,' he says. 'They always say that. Right before the next one.'", {
		{ "Offer to walk him up to the sun", "One look.", 4, "end", { fx = { harmony = 3 } } },
		{ "Agree with him", "He's not wrong.", 0, "end", { fx = { insight = 2 } } },
		{ "Take his food stores", "He has plenty.", -4, "end", { fx = { hp = 15 } } } } } }
place { "abyss", "deep", "abyss_mouth_cave", "The Mouth of the Abyss",
	"A hole in the ground so deep that a stone dropped in never lands. People come to whisper secrets into it. The abyss keeps them. On quiet nights, if you listen, it whispers them back.",
	look = "Listen to the abyss", deep = { "What the Abyss Says", "It whispers a thousand secrets. One of them is about you, in a voice you recognise. Then one about a coffin under a mountain. Then one about Heaven itself: a single sentence that makes the hair on your arms stand up, about what Heaven is afraid of.", {
		{ "Remember what it said about Heaven", "Knowledge is a weapon.", 0, "end", { fx = { insight = 7 }, flag = "ex_heaven_secret" } },
		{ "Climb down", "Somewhere down there, it stops.", -2, "end", { fx = { hp = -30, qi = 15 } } },
		{ "Whisper your own secret", "Give it something back.", 2, "end", { fx = { harmony = 3 } } } } },
	npc = { "the secret keeper", "Madam Xu, Who Sells Silence", "Madam Xu sits by the abyss with a little table. She charges people to listen for their secrets and then pays them to forget what they heard. She is very rich.", {
		{ "Pay her to forget something", "Some things you're better without.", 0, "end", { fx = { stones = -3, harmony = 4 } } },
		{ "Ask what secret she'd never sell", "Everyone has one.", 0, "end", { fx = { insight = 3 } } },
		{ "Push her table into the abyss", "Let it keep her money too.", -6, "end" } } } }
place { "foundry", "deep", "iron_foundry_city", "The Foundry Under the Mountain",
	"Ironveil's ore comes up out of the mountain and down into this place: a city-sized foundry where nobody has seen daylight in years and the furnaces have never once gone out. The workers here have skin like charcoal and eyes like embers.",
	look = "Walk into the hottest furnace hall", deep = { "The Furnace That Eats", "The biggest furnace is fed with ore, coal, and, once a month, a worker. A lottery. The overseers call it 'keeping the fire happy'. Today's name has been drawn. He is sixteen, and he is walking towards the door on his own legs.", {
		{ "Stop him", "Not today. Not him.", 8, "cs_tie", { recap = "You stopped a boy walking into the furnace, and went looking for the man who owns the mountain." } },
		{ "Feed the furnace yourself, with the overseer", "Keep the fire happy.", -6, "end", { fight = { name = "The furnace overseer" } } },
		{ "Watch", "This isn't your town.", -8, "end" } } },
	npc = { "the bellows boy", "Ember, the Bellows Boy", "A boy works the bellows all day and sings to keep time. He has a beautiful voice. 'The fire likes it,' he says. 'When I sing it doesn't take anyone.' He believes this. You hope it's true.", {
		{ "Sing with him", "Harmony, in a place without any.", 3, "end", { fx = { harmony = 4 } } },
		{ "Teach him a breathing technique", "Better lungs, better songs.", 2, "end", { fx = { mastery = 1 } } },
		{ "Tell him the fire doesn't care", "Truth is cold even in a furnace.", -2, "end" } } } }
-- ══════════════════════ ROADS AND WAR
place { "caravan", "road", "caravan_road", "The Caravan of Masks",
	"A caravan pulls off the road at dusk. Every member of it wears a mask: a fox, a crane, a weeping moon. They don't speak. They make camp, light a fire, and set out an extra place, with a mask on the plate, for you.",
	look = "Put the mask on and sit down", deep = { "Supper Without Faces", "With the mask on you understand them: they're actors, cursed to play one play forever, and they need one more player tonight. The part is a traitor. The ending is always the same: the traitor dies. Unless someone plays it differently.", {
		{ "Play the traitor, and change the ending", "Make it a play about forgiveness.", 4, "end", { fx = { insight = 4, harmony = 3 }, flag = "ex_masks_freed" } },
		{ "Play it straight", "The play ends the way it ends.", 0, "end", { fx = { mastery = 2 } } },
		{ "Steal the masks and run", "Cursed masks sell well.", -6, "end", { fight = { name = "The caravan of masks" } } } } },
	npc = { "the mask maker", "The Mask Maker Without a Face", "The only one without a mask is the mask maker, and she has no face at all: smooth skin from brow to chin. 'I gave it to the first mask,' she says somehow. 'I'd like it back. It's out there somewhere.'", {
		{ "Promise to look for her face", "Somebody has to.", 3, "end", { flag = "ex_face_quest" } },
		{ "Ask her to make you a mask", "Who would you be, under it?", 0, "end", { fx = { insight = 3 } } },
		{ "Ask about the strangest face she has ever seen", "A mask maker remembers faces.", 0, "nv_keeper_shop" } } } }
place { "north", "road", "northern_road", "The North Road in Snow",
	"The road north is buried in snow up to the waist, and the only tracks in it are a set of very small footprints, bare feet, going the way you are going. They do not seem to sink in.",
	look = "Follow the footprints", deep = { "Bare Feet in the Snow", "The footprints lead to a cave, and the cave leads to a fire, and at the fire sits a tea stall, impossibly, with an old man pouring tea for a small barefoot girl who is drawing stars on the cave wall with charcoal. They both look up at you, as if they have been waiting.", {
		{ "Sit and drink with the old man", "Tea first, questions after.", 2, "sp_om", { recap = "You found an old man's tea stall in a cave on the north road." } },
		{ "Ask the girl what the stars are", "She's drawing a sky you don't recognise.", 2, "sp_wc", { recap = "You found a barefoot girl drawing another world's stars." } },
		{ "Back out of the cave", "Nobody sets up a tea stall in a snowed-in cave.", 0, "end" } } },
	npc = { "the snowbound courier", "Courier Ning and Her Frozen Letters", "A courier is digging her horse out of a drift. Her letters are frozen solid. 'They'll still count as delivered,' she says grimly, 'if I get them there before they thaw.'", {
		{ "Help dig out her horse", "Hard work in bad snow.", 3, "end", { fx = { hp = -5, harmony = 2 } } },
		{ "Read one of the frozen letters", "Hold it up to the fire.", -2, "end", { fx = { insight = 3 } } },
		{ "Ask who the letters are for", "Couriers know everyone's business.", 0, "lx_rich_offer" } } } }
place { "arena", "war", "blood_pit_arena_war", "The Blood Pit",
	"Soldiers between wars come to the Blood Pit to fight for money. The sand is black. The crowd is hoarse. On the board tonight is a name that makes everyone laugh: 'Old Sleepy'. He is asleep in the corner, snoring.",
	look = "Go down into the pit", deep = { "Your Name on the Board", "The pit-master looks you over and writes your name on the board, opposite Old Sleepy. Nobody has bothered to stay for it. He wakes up, scratches, finds his soup's gone cold, and looks at you with eyes that are not sleepy at all.", {
		{ "Fight Old Sleepy", "Easy money.", 0, "end", { fight = { name = "Old Sleepy" }, fx = { stones = 8 } } },
		{ "Lie down in the first minute, and split the purse with him", "He's thought of it too. He winks.", -4, "end", { fx = { stones = 12, hp = -15 } } },
		{ "Buy him some hot soup instead", "Some fights aren't worth winning.", 2, "sp_om", { recap = "You bought Old Sleepy of the Blood Pit a bowl of hot soup instead of fighting him." } } } },
	npc = { "the pit medic", "Doctor Chen of the Pit", "Doctor Chen stitches up losers for free and charges winners double. 'Losers learned something,' she says. 'Winners just got lucky.' She is very good at her job, and very tired of it.", {
		{ "Let her teach you field stitching", "Useful anywhere.", 2, "end", { fx = { herbs = 2, insight = 1 } } },
		{ "Ask about Mother Gu", "Healers know healers.", 0, "cs_gu" },
		{ "Ask her why she stays", "She could work anywhere.", 0, "end", { fx = { harmony = 2 } } } } } }
place { "keep", "war", "hungry_keep_war", "The Hungry Keep",
	"A fortress besieged so long that the siege has become a town. The besiegers trade with the besieged over the walls. Children on both sides play the same games. Nobody remembers why they are fighting, but nobody wants to be first to stop.",
	look = "Walk up to the gate", deep = { "The Prince on the Wall", "On the wall, alone, a young man in a ragged prince's coat is throwing bread to the besiegers' children and laughing. The guards call him the Exiled Prince. His own brother is the one besieging him.", {
		{ "Call up to him", "A prince who feeds the enemy's children is worth meeting.", 2, "cs_mo", { recap = "You called up to the exiled prince on the wall of the Hungry Keep." } },
		{ "Join the siege for pay", "War is work.", -2, "end", { fx = { stones = 6 }, fight = { name = "A keep guard" } } },
		{ "Leave them to their war", "Some wars are hobbies.", 0, "end" } } },
	npc = { "the trader at the wall", "Two-Sides Hu", "Two-Sides Hu sells to both armies and has a coat that is one colour on the left and another on the right. He turns depending on who he's talking to. 'Peace would ruin me,' he says cheerfully. 'Don't tell anyone.'", {
		{ "Ask what would actually end the siege", "A man who profits from it knows how to stop it.", 0, "end", { fx = { insight = 3 } } },
		{ "Buy supplies at a fair price", "He has a fair price somewhere.", 0, "end", { fx = { hp = 10, stones = -2 } } },
		{ "Tell both sides what he's doing", "Let them sort him out.", -2, "end" } } } }
place { "sanctum", "war", "kennel_outpost", "The Kennels at the Border",
	"Both armies on this border breed war-beasts here: hounds the size of horses, raised in the same kennels and sent to tear each other apart. At night the beasts howl to each other across the fence, and it doesn't sound like hate.",
	look = "Walk the kennel rows", deep = { "The Beast Who Won't Fight", "One hound, a huge silver bitch with scars all over her, refuses to fight. They have starved her, beaten her, set other hounds on her. She lies down every time. Tomorrow they are going to kill her. She looks at you with eyes that are too clever by half.", {
		{ "Let her out", "Nobody should die for refusing to kill.", 6, "end", { flag = "ex_hound_freed", fx = { harmony = 3 } } },
		{ "Buy her", "Everything here has a price.", 2, "end", { fx = { stones = -8 }, flag = "ex_hound_bought" } },
		{ "Fight her, to see if she'll fight you", "Maybe she just hasn't met the right opponent.", -6, "end", { fight = { name = "The silver war-hound" } } } } },
	npc = { "the beastmaster", "Beastmaster Ru", "Ru breeds war-beasts and loves every one of them, and sends them to die. 'Somebody has to love them,' she says, 'before they go.' She is crying, a little, and doesn't seem to notice.", {
		{ "Ask her to stop", "Love isn't enough.", 4, "end", { fx = { harmony = 2 } } },
		{ "Ask about the men with nets who sell beasts", "Breeders know trappers.", 0, "end", { fx = { insight = 2 } } },
		{ "Buy a pup", "A beast that grows with you.", 0, "end", { fx = { stones = -5, mastery = 1 } } } } } }

-- region of any location name
local REG = { { "peak", { "peak", "cold", "mountain", "temple", "heaven", "oracle", "star" } }, { "water", { "ferry", "river", "lake", "docks", "water", "mud", "bridge", "wharf" } },
	{ "deep", { "cave", "ravine", "catacomb", "abyss", "shaft", "warren", "foundry", "prison", "dark" } }, { "war", { "war", "fort", "outpost", "keep", "arena", "kennel", "border", "banner" } },
	{ "ruin", { "ruin", "abandoned", "ancient", "archive", "library", "throne", "tower", "hall", "sealed" } }, { "wild", { "forest", "wild", "valley", "grove", "pasture", "hill", "moon" } },
	{ "town", { "town", "inn", "market", "city", "stonegate", "ironveil", "village", "den", "shop" } }, { "road", { "road", "pilgrim", "trade", "refugee", "crossroads", "caravan", "way" } } }
function M.region(loc)
	loc = tostring(loc or ""):lower()
	for _, r in ipairs(REG) do for _, w in ipairs(r[2]) do if loc:find(w, 1, true) then return r[1] end end end
	return "road"
end
function M.pick(G, st, STEPS)
	local f = G.flags
	f.exSeen = type(f.exSeen) == "table" and f.exSeen or {}
	local reg = M.region(st and st.location)
	local seed = #tostring(st and st.id or "") + (f.lifeN or 0)
	local pool, any = {}, {}
	for _, e in ipairs(M.LIST) do if not f.exSeen[e.key] and STEPS[e.id] then table.insert(any, e); if e.region == reg then table.insert(pool, e) end end end
	local list = #pool > 0 and pool or any
	if #list == 0 then return nil end
	local e = list[seed % #list + 1]
	f.exSeen[e.key] = true
	return e.id
end
function M.install(STEPS)
	local n = 0
	for id, s in pairs(M.STEPS) do STEPS[id] = s; n += 1 end
	-- a side plot that leads somewhere not written in this world falls back to the road
	for _, s in pairs(M.STEPS) do for _, c in ipairs(s.choices) do if c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then c.leadsTo = "__return" end end end
	return n
end
return M
