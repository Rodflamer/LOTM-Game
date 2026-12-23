-- XianRealms v1 (v28 part 42, 2026-12-21): the Ladder of Heaven.
-- What each major realm IS, how a cultivator reaches it in the story, and what it changes in the world.
-- Three ideas run through the whole ladder:
--   1. STARS. Low cultivation is star-work: you light lamps along the meridians by the Northern Dipper, raise a
--      foundation star, map the Twenty-Eight Mansions inside your body, burn them into a core, and much later
--      become a star yourself. Qi refining is the night sky copied into flesh.
--   2. ELEMENTS past the five. The Five Phases are only the first language. Where they press each other they make
--      the Turned Elements (lightning, ice, wind, magma). The souls bring Moon and Sun, then Light and Shade.
--      Past the Void come the Deep Elements: Fold (space), Weight, Tide (time), Thread (fate), Will, Origin, Nothing.
--   3. THE LEDGER. Heaven keeps a ledger of every deed: Luck on one side, Sin on the other. Tribulations are
--      Heaven reading it aloud. Some cultivators learn to carry another's sin, and a few learn to steal luck.
-- Choices that need a realm are added to the main road (R.install, called from XianExpand.install).
-- A Story-tab button shows the ladder (R.text), and every major breakthrough tells you where you now stand (R.onBreak).
local R = {}

R.STARS = {          -- the ten minor stages of the star realms (Qi Condensed to Qi Sea Formed): the Dipper, its two attendants, the Pole
	"Pivot (Tianshu)", "Jade Turn (Tianxuan)", "Pearl (Tianji)", "Balance (Tianquan)", "Jade Beam (Yuheng)",
	"Opening Light (Kaiyang)", "Shaking Light (Yaoguang)", "the Bright Attendant (Fu)", "the Hidden Attendant (Bi)", "the Pole Star (Beichen)",
}

R.MANSIONS = { "the Azure Dragon of the east", "the Black Tortoise of the north", "the White Tiger of the west", "the Vermilion Bird of the south" }

-- elements by the realm (0-based majorRealm) where a cultivator can first hold them
R.ELEMENTS = {
	{ 1, "The Five Phases", "Wood, Fire, Earth, Metal, Water. Every child of the sect can name them. Your awakened body can finally taste them in the air, and tell which one is winning." },
	{ 5, "The Turned Elements", "Where two phases grind against each other long enough, a new thing is born. Wood feeding Fire too fast is Lightning. Water stilled by Metal is Ice. Wood that walks is Wind. Earth that remembers Fire is Magma. A Qi Sea is deep enough to hold them without drowning." },
	{ 7, "Moon and Sun", "The Nascent Soul is born Yin, a moon-soul made of the memory of your own birth. Later a Yang soul rises like a morning. Two souls, one night and one day: the first elements that are not of the world, but of you." },
	{ 8, "Light and Shade", "A refined spirit stops borrowing Yin and Yang and starts making them. Light that shows what is true. Shade that hides what is true. Each has nine colours, and a cultivator is judged by how many they can hold." },
	{ 10, "Fold", "Space. Ascension is the first time you leave the sky your world sits under, and you learn the road between two places can be folded like cloth. Fold-users can lock a room shut from the inside of the air." },
	{ 11, "Weight", "Gravity, the oldest pull. A True Immortal's presence has weight: arrows fall short, spells sag, and folded space sags with them. Weight beats Fold, the way a stone beats a map." },
	{ 12, "Tide", "Time. A Celestial Being sees each moment as a tide and can slow the water around one person, or stand in the instant before something happens." },
	{ 13, "Thread", "Fate, karma, the threads. Dao Comprehension is reading the cords that tie cause to effect, and the Ledger that Heaven keeps of them. This is where the Archives' Threads stop being a mystery." },
	{ 14, "Will", "Intent. First a seed, a single true thought about what you are (a seed of sword, of mercy, of hunger). Then it wakes and changes your Qi. At the top it becomes a world-heart: fire and water near you turn into your will." },
	{ 15, "Origin", "The stuff before elements. Every star holds a little of it from the day it was made, and nothing else can make it. With Origin you can build a world. Without it you can only furnish one." },
	{ 22, "Nothing", "The element left when every list is finished. Few name it. Those who do stop being found." },
}

R.SHORES = {          -- matches XianData.REALM_GROUPS
	{ 0, "the Mortal Shell", "Breath and flesh. Here you are still something Heaven does not bother to count." },
	{ 3, "the Awakening", "The star realms. You copy the night sky into your body, lamp by lamp." },
	{ 6, "the Golden Core", "The sky inside you burns down into one sun. Mountains begin to mind you." },
	{ 9, "the Nascent Soul", "Your soul learns to stand outside your body. Heaven starts to read your Ledger aloud." },
	{ 12, "the Spirit Sovereigns", "You rule your own small sky. Time and fate start to answer." },
	{ 15, "the Void Walkers", "Between worlds. You walk where there is no road and build where there is no ground." },
	{ 18, "the Celestial Monarchs", "You are a star. Lesser stars set their courses by you." },
	{ 21, "the Dao Sovereigns", "A law of the world. When you change your mind, the world changes with it." },
	{ 25, "Beyond Heaven", "Heaven was a ceiling. You are above it now, and you can see its underside is painted." },
	{ 29, "the One Before Creation", "What there was before the first light. Not a person any longer. A beginning." },
}

-- [majorRealm] = { how you reach it (the story of the breakthrough), what it means, lifespan, what changes for others }
R.LADDER = {
[0] = { how = "You are born into it, or summoned into it. Nothing is asked of you. That is what makes it dangerous.",
	means = "A Mortal Shell breathes, eats, sleeps and dies inside a hundred years. Your Qi is dust on a shelf: real, but nobody has touched it.",
	life = "about a hundred years", world = "Cultivators do not see you. Not out of cruelty. You simply do not register." },
[1] = { how = "You sit until breathing stops being something your body does and becomes something you do. Then you feel the air has flavours: Wood is green and bitter, Metal is cold on the teeth, Fire is quick.",
	means = "The Awakened Body tastes the Five Phases. It heals faster, tires slower, and catches the first hint of a formation in the air before it springs.",
	life = "a hundred and twenty years", world = "Village healers will ask your opinion. Sect gate-guards will let you wait inside the gate instead of outside it." },
[2] = { how = "At night, under a clean sky, you light the first lamp: a meridian opens and holds a point of Qi steady as a star. Then the second. A Qi Condensed cultivator is counted in stars, by the Northern Dipper, and most die without lighting the fourth.",
	means = "Ten stars: the seven of the Dipper, its two attendants, and the Pole. Each one lit lets you cast without a seal, then without a word, then without thinking. Formations open for those with enough stars.",
	life = "a hundred and fifty years", world = "Sects take disciples at three stars. A seven-star wanderer is someone the magistrate invites to dinner." },
[3] = { how = "With all ten stars lit, you gather them into a single cloud and spin it until it collapses into your dantian as ONE star. If the cloud is uneven, the star cracks and you go back to the first lamp. This is the foundation, and everything after stands on it.",
	means = "Foundation Forged: Qi pressed dozens of times into pure force. Your body no longer dies of ordinary wounds; it has to be broken in the head, the heart or the gut.",
	life = "three hundred years", world = "You can found a small sect, take a seat at a clan council, or walk into a bandit camp alone and walk out again." },
[4] = { how = "The foundation star seeds others. Over years you raise the Twenty-Eight Mansions inside your body, seven for each of the four guardians: the Azure Dragon of the east, the Black Tortoise of the north, the White Tiger of the west, the Vermilion Bird of the south. Each new mansion is a night spent on a rooftop, matching a star in you to a star above.",
	means = "Meridian Opened: you carry a star-map in your flesh. Ancient formations, archives and sealed doors were built to answer this map. With it you do not force a lock. You show it the sky.",
	life = "four hundred years", world = "Astronomers and archive-keepers stop treating you as a visitor. Old mechanisms wake when you come close." },
[5] = { how = "You offer a rite to the four guardians at four altars, one for each quarter of the sky, and let every mansion pour into a single sea below your navel. If one guardian refuses the offering, that quarter of the sea runs dry.",
	means = "Qi Sea Formed: deep enough to hold the Turned Elements (lightning, ice, wind, magma) without drowning in them. You can do labour with Qi that a hundred people could not do with their hands.",
	life = "five hundred years", world = "Kingdoms send envoys. A Qi Sea cultivator at a border is worth a regiment." },
[6] = { how = "You burn the whole star-map down. Every mansion is fed to one flame until only a single golden sun is left in the sea. Some see their whole life go by in the smoke. Some see faces they owe.",
	means = "Golden Core: the core gives off pressure. Beasts lower their heads. Lesser cultivators feel heavy beside you. Your fire can refine pills and treasures no hand can.",
	life = "six hundred years", world = "Mountains are named after Golden Core cultivators. Mortal kings take their advice and pretend it was their own." },
[7] = { how = "Breaking the core is a death. You remember everything backwards, from the moment before the breakthrough to the moment you were born, and the memory of being born becomes a small pale soul, a moon. Later a second soul rises like morning: a sun. Tribulation lightning begins here, and it must be faced alone: help only makes it angrier.",
	means = "Nascent Soul: a moon-soul and a sun-soul that can leave the body. You stand a step 'above' lower cultivators, and an attack from above cannot be blocked from below.",
	life = "twelve hundred years", world = "Golden Cores cannot fight you; they cannot even hit you. Sects go to war over a single Nascent Soul elder." },
[8] = { how = "You walk your soul through your own worst memories until it stops flinching. What is left is refined. The tribulation for this realm is a fire that burns only what you lied to yourself about.",
	means = "Spirit Refining: you make Light and Shade from your own spirit. Your senses read not only Qi but the weight of what people have done. For the first time you can glimpse the Ledger.",
	life = "two thousand years", world = "Liars stumble in front of you. Courts hire refined spirits as judges, and fear them as witnesses." },
[9] = { how = "The Void Tribulation is Heaven reading your Ledger out loud, one bolt for each line. Luck turns a bolt aside. Sin draws it in. The strong pass it by enduring. The clever pass it by having paid their debts before it begins.",
	means = "Void Tribulation: after it, lightning is a language you speak. You stand in the void between the sky and the stars without breathing.",
	life = "five thousand years", world = "When storms gather in clear weather, mortals say someone is being read." },
[10] = { how = "You climb out of the sky your world sits under. The road between two places folds like cloth, and you step across the fold. Many find the gate on the first try and are too afraid to go through it for a hundred years.",
	means = "Immortal Ascension: you hold Fold, the element of space. Walls are suggestions. You can seal a room from inside the air itself.",
	life = "ten thousand years", world = "You have left the world, as far as it knows. Mortal histories record ascended ones as gods or as the dead." },
[11] = { how = "You let your whole cultivation fall into a single point until it is heavy enough to pull. A True Immortal is the first realm with weight: the world bends a little toward you.",
	means = "True Immortal: you hold Weight. Folded space sags near you. Arrows fall short. Lesser powers simply cannot reach you through the pull.",
	life = "fifty thousand years", world = "Places where a True Immortal sat for a century become holy ground, even after they leave." },
[12] = { how = "You become a body in the sky. Not a metaphor: you build a small sky of your own around you, with your own sun (the core) and your own moon (the soul), and keep it turning. Then you learn the tide of it: time.",
	means = "Celestial Being: you hold Tide. You can slow the moment around one person, or stand in the instant before a thing happens and look at it.",
	life = "a hundred thousand years", world = "Astronomers record you as a new star. Lesser stars are, quite literally, set by you." },
[13] = { how = "You stop learning laws and start reading them. Every cause tied to its effect is a thread, and Heaven's Ledger is the ledger of those threads. To break through you must read your own Ledger to the bottom, every line, without looking away.",
	means = "Dao Comprehension: you hold Thread. Fate and karma are visible to you. You can see who owes whom, and what a choice will cost before it is made.",
	life = "a quarter of a million years", world = "Sects come to you to settle debts older than their founders." },
[14] = { how = "You find one thought about yourself that is completely true and hold it until it becomes a seed of Will. Then you let it wake. A sword-Will makes every Qi in you a little bit a sword. A mercy-Will makes it a little bit a bandage.",
	means = "Heaven Defying: you hold Will. At the top of the realm your will becomes a world-heart: nearby fire, water and light become your intent instead of themselves.",
	life = "half a million years", world = "Heaven's tribulations start to come with questions, not lightning." },
[15] = { how = "You go looking for Origin, the stuff before elements, kept in tiny measures inside stars, moons and the oldest stones. You take a little and refine your whole being around it.",
	means = "Primordial Qi: you hold Origin. You can build a small world, not just furnish one. Elements obey you because you can make more of them.",
	life = "a million years", world = "Your discarded robes become pocket realms. Treasure hunters spend lives finding them." },
[16] = { how = "You raise a small world in yourself and then you rule it: you give it law, season and death, and it does not break. Then you let the world outside feel the law too.",
	means = "Sovereign: your small world unfolds around you as a domain. Inside it, your rules are the rules.",
	life = "ten million years", world = "Kingdoms pray to you by name. Some of the prayers arrive." },
[17] = { how = "You put one foot into divinity. You explode everything you are into a nebula, and either you gather it back around your heart, or you stay as dust forever. Most who try become dust.",
	means = "Half-Step Divine: you are both cultivator and star. You can fight in your star-body or your mortal one.",
	life = "uncounted", world = "Wars stop when a Half-Step Divine looks at them." },
[18] = { how = "You finish the step. The nebula condenses into a true star, the size of a moon, and it is your body. The cultivator you used to be walks around in it like a priest in a temple.",
	means = "Divine: a star with a mind. Your light is your Qi; worlds can grow in it.",
	life = "as long as a star", world = "Planets are named for you. Children are named for your planets." },
[19] = { how = "You scatter yourself on purpose: your power, your memory, your authority, broken into a thousand smaller selves across a region of sky. Then you call them back one by one around a single law you choose to be. What comes back is chosen, not inherited.",
	means = "Transcendent: you are your own chosen law, gathered from a thousand pieces. Nothing that was not you survived the gathering.",
	life = "as long as a galaxy", world = "Some of your thousand pieces never came back. They live as quiet folk who dream of stars." },
[20] = { how = "You take in another world whole: not conquer, consume. Its laws, its weather, its gods, folded into you. Few do this kindly. Those who do it kindly keep the world alive inside them, like a garden in a jar.",
	means = "World Devourer: you contain worlds. Their laws are tools on your shelf.",
	life = "as long as the worlds you hold", world = "Worlds go silent when a World Devourer passes, either from fear or because they are inside one." },
[21] = { how = "You cast your own tribulation down instead of enduring one: you squeeze the storm out of yourself and press it into every star across a sky. If the stars accept it, you are eternal. If one refuses, it remembers.",
	means = "Eternal: time has no more say in you. You can be hurt, but not ended by waiting.",
	life = "none that matters", world = "Your name becomes a curse word and a blessing in the same mouth." },
[22] = { how = "You let go of the edges of yourself, one by one, until nothing marks where you end. You learn the element called Nothing.",
	means = "Boundless: there is no place you are not, a little.",
	life = "none", world = "People feel watched in empty rooms. Sometimes they are." },
[23] = { how = "You give up shape. Not body: shape. You become something that can be any form and keeps none.",
	means = "Formless: you can be a person, a river, a law, a rumour.",
	life = "none", world = "Old stories about you disagree on everything, and all of them are true." },
[24] = { how = "You climb past Heaven and look down. Heaven was a ceiling, and its underside was painted to look like sky.",
	means = "Beyond Heaven: the Ledger has no hold on you. Tribulation is a thing you give, not receive.",
	life = "none", world = "Heaven itself starts to keep a polite distance." },
[25] = { how = "You trace every Dao back along its thread until they meet. Once, there was only one Dao. You walk back to where it split.",
	means = "Dao Origin: you stand at the root of all laws, where they are still one.",
	life = "none", world = "Laws that were never written start to apply where you have been." },
[26] = { how = "You step into what was there before the Dao: chaos, not as disorder but as everything not yet chosen.",
	means = "Chaos Realm: you hold the un-chosen. Anything that could have been, can still be, near you.",
	life = "none", world = "Near you, coins land on their edges." },
[27] = { how = "You rule the void between all worlds: the dark that every star swims in.",
	means = "Void Emperor: the empty places answer to you.",
	life = "none", world = "Ships between stars carry offerings for you, and leave them in the dark." },
[28] = { how = "You become the first thing that ever was. Not again: still.",
	means = "First Existence: everything else exists after you, in order.",
	life = "none", world = "There is no world without you. There never was." },
[29] = { how = "You step back from being first, into before.",
	means = "Before All Things: you are the pause before the first word.",
	life = "none", world = "Nobody can tell you a story you have not heard begin." },
[30] = { how = "There is nothing left to climb. You become the question that creation answers.",
	means = "The One Before Creation.",
	life = "none", world = "None. Or every." },
}

R.LEDGER = "THE LEDGER OF HEAVEN.  Heaven writes every deed down. Mercy, kept promises and debts paid are Luck. Cruelty, broken oaths and debts left are Sin. Nobody can read it until their spirit is refined (realm 9), and nobody can read their own to the bottom until Dao Comprehension (realm 14). Tribulations are Heaven reading it aloud: Luck turns a bolt aside, Sin draws it in. Some carry other people's sin on purpose, and pay for it in lightning. A rare few learn to steal Luck and leave their Sin with someone else. Heaven always notices. It does not always mind."

R.NAMES = { "Mortal Shell", "Awakened Body", "Qi Condensed", "Foundation Forged", "Meridian Opened", "Qi Sea Formed", "Golden Core", "Nascent Soul", "Spirit Refining", "Void Tribulation", "Immortal Ascension", "True Immortal", "Celestial Being", "Dao Comprehension", "Heaven Defying", "Primordial Qi", "Sovereign", "Half-Step Divine", "Divine", "Transcendent", "World Devourer", "Eternal", "Boundless", "Formless", "Beyond Heaven", "Dao Origin", "Chaos Realm", "Void Emperor", "First Existence", "Before All Things", "The One Before Creation" }
R.POWER = { [1] = "your awakened senses", [2] = "the stars you have lit", [3] = "your foundation star", [4] = "the Twenty-Eight Mansions in you", [5] = "the Turned Elements in your Qi Sea", [6] = "your Golden Core", [7] = "your Nascent Soul", [8] = "your refined spirit", [9] = "the lightning you survived", [10] = "Fold, the element of space", [11] = "Weight", [12] = "Tide, the element of time", [13] = "Thread, the element of fate", [14] = "Will", [15] = "Origin", [16] = "your domain" }

local function shore(r) local s = R.SHORES[1]; for _, x in ipairs(R.SHORES) do if r >= x[1] then s = x end end return s end
local function realmName(S, r) local mr = S and S.MAJOR_REALMS or nil; local m = mr and mr[r + 1]; return m and m.name or R.NAMES[r + 1] or ("Realm " .. (r + 1)) end
R.shore = shore

function R.stageName(G)          -- the star you are on, in the star realms
	local r, m = G.majorRealm or 0, G.minorRealm or 0
	if r >= 2 and r <= 5 then return "star " .. (m + 1) .. " of 10: " .. (R.STARS[m + 1] or "") end
	return nil
end

function R.text(G, S)
	local r = G.majorRealm or 0
	local L, cur, nxt = {}, R.LADDER[r], R.LADDER[r + 1]
	local sh = shore(r)
	table.insert(L, "THE LADDER OF HEAVEN")
	table.insert(L, ("You are: %s  (realm %d of 31), on the shore of %s. %s"):format(realmName(S, r), r + 1, sh[2], sh[3]))
	local st = R.stageName(G); if st then table.insert(L, "Your stars: " .. st .. ".") end
	if cur then
		table.insert(L, "")
		table.insert(L, "WHAT IT IS.  " .. cur.means)
		table.insert(L, "Lifespan: " .. cur.life .. ".  How the world treats you: " .. cur.world)
	end
	if nxt then
		table.insert(L, "")
		table.insert(L, ("THE NEXT RUNG: %s.  %s"):format(realmName(S, r + 1), nxt.how))
	end
	local el = {}
	for _, e in ipairs(R.ELEMENTS) do if r >= e[1] then table.insert(el, e[2]) end end
	local next
	for _, e in ipairs(R.ELEMENTS) do if r < e[1] then next = e; break end end
	table.insert(L, "")
	table.insert(L, "ELEMENTS YOU CAN HOLD:  " .. (#el > 0 and table.concat(el, ", ") or "none yet. Your body cannot taste Qi."))
	if next then table.insert(L, ("NEXT ELEMENT (realm %d):  %s. %s"):format(next[1] + 1, next[2], next[3])) end
	table.insert(L, "")
	if r >= 8 then
		local k = G.karma or 0
		table.insert(L, R.LEDGER)
		table.insert(L, (k <= -60 and "Your own Ledger is heavy with Sin. Your next tribulation will be loud.") or (k >= 60 and "Your own Ledger leans toward Luck. The next storm may look away from you.") or "Your own Ledger is close to even. Heaven has not made up its mind about you.")
	else
		table.insert(L, "There is a Ledger behind every cultivator. You will be able to read it at realm 9.")
	end
	if G.flags and G.flags.rl_sin_bearer then table.insert(L, "You carry someone else's Sin. It shows up in your storms.") end
	if G.flags and G.flags.rl_luck_thief then table.insert(L, "You have stolen Luck once. Heaven noticed.") end
	pcall(function()
		local Bo = require(game:GetService("ReplicatedStorage").XianBodies)
		table.insert(L, "")
		table.insert(L, "COMPREHENSION (chapters of each element you have lived through):  " .. Bo.cmpText(G))
		table.insert(L, "Live through enough of one element and a body of that element may open in you.")
	end)
	return table.concat(L, "\n")
end

function R.onBreak(G, S)          -- called on every major breakthrough
	local r = G.majorRealm or 0
	local cur = R.LADDER[r]; if not cur then return end
	G.flags = G.flags or {}
	local key = "rl_seen_" .. r
	local first = not G.flags[key]
	G.flags[key] = true
	local name = realmName(S, r)
	local sh = shore(r)
	local txt = cur.how .. "\n\n" .. cur.means .. "\n\nLifespan: " .. cur.life .. ".\n" .. cur.world
	for _, e in ipairs(R.ELEMENTS) do if e[1] == r then txt = txt .. "\n\nNEW ELEMENT: " .. e[2] .. ". " .. e[3] end end
	if r == 9 then local k = G.karma or 0; txt = txt .. "\n\n" .. ((k <= -60 and "The storm read a long list of Sin. You survived it anyway. Heaven will remember that you did.") or (k >= 60 and "The storm read your Luck and turned half its bolts aside. You felt almost sorry for it.") or "The storm read an even Ledger and hit you exactly as hard as you deserved.") end
	pcall(function() require(game:GetService("ReplicatedStorage").XianGates).notice(G) end)          -- part 56
	if S and S.addLogEntry then pcall(S.addLogEntry, "Realm " .. (r + 1) .. ": " .. name, txt) end
	if first and S and S.addLog then pcall(S.addLog, "The Ladder of Heaven: you stand on the shore of " .. sh[2] .. ". (Story tab: The Ladder of Heaven)") end
end

-- realm-gated choices on the main road: { step, realm (0-based), leadsTo, title, desc, fx, karma, flag }
R.CHOICES = {
	{ "stonegate_dao_theory", 1, "stonegate_dao_merchant", "Taste the green-gold: it is Wood pressing on Metal",
		"Your awakened body reads the colour as elements, not light. Wood Qi leaning on Metal Qi, the way a key leans on a lock. 'Then it is not a fault,' Dao says slowly. 'Someone is opening it.'", { insight = 3 } },
	{ "formation_perimeter", 2, "throne_approach", "Let it count your stars",
		"You let the formation see the lamps lit along your meridians. It counts them the way a gate-guard counts coins, and the attention in the air eases a little. Stars are a kind of passport, it seems, older than any sect.", { qi = 0.15 } },
	{ "mortal_world_formation_defense", 3, "mortal_world_decision", "Offer your foundation star to the outer layer",
		"You press your foundation star against the formation's thread and let it take a little of the shine. The outer layer thickens by a hair. The Warden looks at you a long moment. 'That will hold a small sect back. Not a large one. Thank you.'", { story = 0.01 }, 2 },
	{ "eastern_monk_examine", 3, "eastern_decision", "Read the door with your own meridians, beside Shan",
		"Your foundation lets you feel where the carving's Qi was meant to run. Shan reads the words; you read the flow. Between you, the door's warning reads less like a threat and more like a plea.", { insight = 4 } },
	{ "archivist_activation", 4, "rep_aa_wake", "Wake it with the Twenty-Eight Mansions, not with force",
		"You hold up the star-map in your body, mansion by mansion: Dragon, Tortoise, Tiger, Bird. The mechanism answers each quarter like a congregation answering a priest, and wakes without a single crack in its seams. The Archivist says nothing, which from it is praise.", { insight = 5, qi = 0.1 } },
	{ "a16_seal_temple", 5, "a16_hub", "Set the mortar with Ice Qi, so the townsfolk can sleep",
		"Your Qi Sea holds the Turned Elements now. You draw Ice from water stilled by metal and freeze the mortar hard in an hour, and the masons who were going to work through the night go home to their children.", { qi = 0.1 }, 3 },
	{ "a18_listen_beasts", 6, "a18_listen_riv", "Let your Golden Core settle the beasts while Riv reads",
		"You let the core's pressure out slowly, like warmth from a stove. The drowned beasts stop circling and drift, and for the first time Riv can read the whole pattern of their swimming without them scattering.", { insight = 4 }, 1 },
	{ "a19_threshold_court", 7, "a19_keeper_truth", "Send your Nascent Soul out to meet it halfway",
		"Your moon-soul steps out of you and walks into the crossing Threads. The keeper stops assembling itself and looks at the small pale soul with something like recognition. 'You came the way we came,' it says. 'Then I will answer you properly.'", { insight = 5 } },
	{ "a20_threshold", 7, "a20_revelation", "Let your moon-soul and sun-soul hear the two notes",
		"One soul hears the hall in Yin, one in Yang. Between them the ten thousand threads stop being one hum and become two songs that do not agree. You know before anyone says it: the Architects quarrelled.", { insight = 4 } },
	{ "a21_council", 8, "a21_hub", "Read the Ledger behind Wei Lan's ledger",
		"With a refined spirit you see past the ink. Over every name on the sect-ledger hangs a faint second tally, red and gold: Sin and Luck. One elder's name is almost black. Wei Lan sees you staring and goes very quiet.", { insight = 5, flag = "rl_ledger_seen" } },
	{ "a22_conduit", 8, "a22_exit", "Take the dead's weight onto yourself instead of her",
		"You find the threads of Sin the dead are pulling through Bai Feng, and you pull them through yourself instead. It feels like swallowing cold iron. She sleeps for the first time in a week. Your next storm will know about this.", { flag = "rl_sin_bearer" }, 8 },
	{ "a23_observatory_visit", 8, "a23_decode", "Show the astronomers the stars inside you",
		"You let your star-map shine through your skin. The astronomers check it against their brass arcs and go pale: every mansion matches the sky, but yours is turned three degrees, the way the sky was turned the night the Archives were built.", { insight = 6, qi = 0.1 } },
	{ "a26_bell_terraces", 9, "a26_hub", "Ring the great bell with the lightning you kept",
		"You survived the Void Tribulation, and some of its lightning never left. You lay a palm on the great bronze bell and let a thread of it go. The note goes out across the cliffs, and every copyist in the terraces stops and listens. Shan cries, a little.", { story = 0.01 }, 2 },
	{ "a27_forgive", 9, "a27_exit", "Let your next storm burn Shuren's Sin instead of his name",
		"You know how the Ledger works now. You ask Heaven, plainly, to read Shuren's quarrel into your next tribulation instead of into his memory. The sanctum goes very still. Something, somewhere, writes it down.", { flag = "rl_sin_bearer" }, 6 },
	{ "a27_waystone", 10, "a27_waystone_press", "Fold the road the waystone points along",
		"The waystone does not show a road; it shows a direction. You hold Fold now. You take the direction like a cloth and fold it once, and the next chamber is one step away instead of a day.", { qi = 0.15 } },
	{ "a28_veil_study", 11, "a28_track_path", "Make the Veil heavy, so it cannot slip out of sight",
		"You let your weight out. Folded space sags toward you, and the Veil, which was built from folded not-seeing, sags with it. For a breath it cannot move away from your eye. Riv laughs out loud.", { insight = 4 } },
	{ "a29_convergence", 12, "a29_negotiate", "Hold the instant they merge, and speak to each alone",
		"You slow the tide. In the moment before the three archivists become one, you stand inside the instant and speak to each separately. Three answers. Not quite the same. That is what you needed to know.", { insight = 6 } },
	{ "a30_reckoning", 11, "a30_trace", "Open your Ledger in front of Xian: every Sin, every Luck",
		"You do not hide any of it. Xian reads in silence: the people you saved, the people you did not, the debts you paid and the ones you ran from. At the end Xian says, 'You have been honest with Heaven. Now I will be honest with you.'", { insight = 3 } },
	{ "a30_summoning_edge", 13, "a30_hub", "Read the thread that pulled you out of your life",
		"You hold Thread now, so you can see it: a single cord from the wound to you, tied with a knot you recognise. Xian's knot. But there is a second, older knot under it, and you do not know whose that one is.", { insight = 8, flag = "rl_summon_thread" } },
	{ "a31_read", 14, "a31_exit", "Read the last page with your Will, not your eyes",
		"Eyes read words. Will reads what the writer wanted. The last page says one thing in ink and another in intent, and the intent is a frightened apology.", { insight = 8 } },
	{ "a31_seize", 13, "a31_exit", "Steal the network's Luck and leave its Sin with Ironwood",
		"You reach into the Ledger of the waking works and swap two lines. Their Luck becomes yours; their Sin goes north, to Ironwood's banners. Somewhere a storm changes direction. Heaven notices. It does not seem to mind. Yet.", { qi = 0.25, flag = "rl_luck_thief" }, -10 },
	{ "a32_seam", 15, "a32_confession", "Touch the seam with Origin, the stuff before elements",
		"Everything at the seam is made of laws. You touch it with the one thing older than laws. The seam flinches, the way a wound flinches from clean water, and for a moment you can see what the Architects saw: it was never meant to close.", { insight = 8 } },
	{ "a33_horizon", 16, "a33_hub", "Lift the stair with your realm, so mortals can climb it after you",
		"You set your domain under the stair and give it a law: anyone who climbs it may rest. It holds. Years from now, a mortal with a bad leg will sit on the seventh step and not know why it feels kind.", { story = 0.02 }, 5 },
}

function R.install(STEPS)
	if not STEPS then return 0 end
	local n = 0
	for _, c in ipairs(R.CHOICES) do
		local s = STEPS[c[1]]
		if s and STEPS[c[3]] then
			s.choices = s.choices or {}
			local have = false
			for _, o in ipairs(s.choices) do if o.realmLore then have = true; break end end
			if not have then
				table.insert(s.choices, 1, { title = c[4], desc = "Uses " .. (R.POWER[c[2]] or "your cultivation") .. ". Only a " .. (R.NAMES[c[2] + 1] or "stronger") .. " cultivator could do this.", recap = c[5], leadsTo = c[3], fx = c[6], karma = c[7] or 0, flag = "rl_" .. c[1],
					req = { realm = c[2] }, realmLore = true, tag = (c[7] or 0) >= 5 and "mercy" or ((c[7] or 0) <= -5 and "ruthless" or nil) })
				n += 1
			end
		end
	end
	R.installed = n
	return n
end

-- part 43: realms 17-30. Every saga climax (XianDeep, beat 4 on any road) gets ONE of these, picked by the chapter's id.
-- It shows once you are within 3 realms of it and opens at its realm. {foeS} {foe} {item} {faction} {allyN} come from the saga's cast.
R.POWER[17] = "the star you nearly became"; R.POWER[18] = "your star-body"; R.POWER[19] = "your thousand pieces"; R.POWER[20] = "the worlds inside you"
R.POWER[21] = "time's lost hold on you"; R.POWER[22] = "Nothing, the last element"; R.POWER[23] = "having no fixed shape"; R.POWER[24] = "standing above Heaven"
R.POWER[25] = "the root where every Dao is one"; R.POWER[26] = "the un-chosen"; R.POWER[27] = "the dark between the stars"; R.POWER[28] = "having come first"
R.POWER[29] = "the pause before the first word"; R.POWER[30] = "being the question creation answers"
R.DEEP = {
	[17] = { "Let {foeS} see the star you nearly became", "You let the nebula show through your skin for one breath. {foeS}'s people drop their weapons without deciding to. {foeS} does not; but their hands shake, and the fight that follows is short and quiet.", 0, { insight = 6 } },
	[18] = { "Shine until {item} remembers whose light it is", "You stop holding your light in. {item} was made from starlight long ago, and starlight knows a star. It goes dark in {foeS}'s grip and warm in yours.", 2, { story = 0.01, insight = 4 } },
	[19] = { "Send one of your thousand pieces to stand with {allyN}", "A quiet stranger who looks a little like you walks out of the crowd and stands at {allyN}'s shoulder. Neither of them says anything. Nothing that {faction} sends gets past the two of them.", 4, { harmony = 3 } },
	[20] = { "Take {faction}'s whole hall into yourself, and set it down far away", "You fold the hall, its walls, its guards and its quarrel into the worlds you carry, carefully, like a jar with a moth in it. Then you set it down a thousand miles off, unharmed and very confused.", 2, { insight = 6 } },
	[21] = { "Sit down and wait {foeS} out", "You sit. Time has no hold on you, and it shows. A season passes around you in an afternoon. {foeS} grows tired, then old in the eyes, then simply stops wanting this. You are exactly as you were.", 3, { insight = 5 } },
	[22] = { "Be everywhere {foeS} tries to run", "Every road {foeS} takes has you on it, a little. Every door. Every hiding place. In the end they walk back and kneel, because there is no direction left that is not you.", 0, { insight = 6 } },
	[23] = { "Become the rumour that {foeS} has already lost", "You stop being a person for an hour and become a story told in every inn: {foeS} has fallen. By dusk even {foeS}'s own people believe it, and so, very slowly, does {foeS}.", -2, { insight = 7 } },
	[24] = { "Tear one page out of {foeS}'s Ledger", "You stand above Heaven, so you can reach its books. You find the page where {foeS} first chose this road, and you take it out. Heaven does not object. It is a little afraid of you now.", -4, { insight = 8, flag = "rl_page_torn" } },
	[25] = { "Unmake the law {item} was made from", "{item} works because one law of the world allows it. You follow that law back to the root, where it is still part of everything else, and gently unbraid it. {item} is suddenly only a pretty thing.", 3, { story = 0.02 } },
	[26] = { "Choose the version of today where nobody died", "There are many ways this day could have gone. You hold all of them, the un-chosen ones too, and you pick the one where everyone walks home. Only you remember the others.", 6, { harmony = 4 } },
	[27] = { "Ask the dark between the stars to take {item} away", "The void answers you. A cold, patient dark opens beside {item} and takes it somewhere ships do not go. {foeS} stares at the empty place for a long time.", 1, { insight = 6 } },
	[28] = { "Remind the world that you came first", "You do not raise your voice. You only stop pretending to be younger than everything. The ground, the air and {foeS}'s own Qi turn toward you the way flowers turn toward a sun.", 0, { story = 0.02 } },
	[29] = { "Step back to before {foeS} chose this road", "You walk back to the morning {foeS} first decided to be cruel, and stand beside them on it. You do not stop them. You only ask why. They answer, for the first time in their life.", 8, { harmony = 5, flag = "rl_before_asked" } },
	[30] = { "Ask the story to end the way you want it to", "There is nothing left above you, so you ask. The story listens. It is kinder than you expected it to be, and it asks you something back.", 5, { story = 0.03 } },
}

function R.deepChoice(E, h, nxt, sid)
	local r = 17 + (h or 0) % 14
	local d = R.DEEP[r]; if not d then return nil end
	local function fill(t) return (t:gsub("{(%a+)}", function(k) local v = E and E[k]; return v ~= nil and tostring(v) or "someone" end)) end
	local fx = {}; for k, v in pairs(d[4]) do fx[k] = v end
	return { title = fill(d[1]), desc = "Uses " .. R.POWER[r] .. ". Only a " .. R.NAMES[r + 1] .. " cultivator could do this.", recap = fill(d[2]), leadsTo = nxt, karma = d[3], fx = fx,
		flag = "rl_deep_" .. r, req = { realm = r }, realmLore = true, hidden = true, gate = function(G) return (G.majorRealm or 0) >= r - 3 end,
		tag = d[3] >= 5 and "mercy" or (d[3] <= -5 and "ruthless" or nil) }
end

-- part 44: realm choices on the main road and in the hand-written arcs, not only in the sagas. One in three chapters gets one,
-- a little above the realm the story expects there (XianPower tiers, or the act). Same card rules: shown, locked until you get there.
R.GEN = {
	[1] = { "Feel which way the Qi in the air is leaning", "It's like walking into a kitchen and knowing that there's been a row. The whole place is leaning, a little, to one side. You lean the same way, and things stop sliding." },
	[2] = { "Let them see a few of your stars", "You let the lamps along your arm show, for one breath. If anybody was going to be difficult, they find that they've got something in their eye." },
	[3] = { "Stand on your foundation and do not move", "Something in you goes straight down, like a nail into a board. There's always something pushing. You stay where you are, and after a while it goes and pushes somebody else." },
	[4] = { "Read the place by the star-map in your body", "The Twenty-Eight Mansions in you line up with something old in this place, and for a moment you know where everything is." },
	[5] = { "Turn the elements, a very little", "There's a bit of warmth for whoever's cold, and a cool breath on the neck for whoever's cross. You're the only one who knows where it came from." },
	[6] = { "Let your Golden Core's warmth out, slowly", "It's like a stove with its door open. Your shoulders come down. You hadn't noticed how far up they'd got." },
	[7] = { "Send your Nascent Soul ahead to look", "Your moon-soul steps out and walks ahead of you. When it comes back, you already know how this goes." },
	[8] = { "Read the Ledger behind everyone's faces", "With a refined spirit you see faint red and gold over every head here: who is in debt, who is owed. You speak to the debts, not the faces." },
	[9] = { "Speak with the lightning you survived", "You let one thread of it run through your voice. It's only a small word. It goes a long way off before it stops." },
	[10] = { "Fold the distance and be there already", "You take the next hour by its two corners, like a tablecloth, and fold it, and step over the dull part. You're there before you've finished putting your foot down." },
	[11] = { "Let your whole weight down", "You've been holding yourself up on purpose, for months, so as not to crack things. You stop. The ground notices. Every loose thing for a mile round stops rattling, and so, after a moment, do you." },
	[12] = { "Slow the moment and look at it", "You stand in the instant before it happens and look at it from every side. Then you let time go on, and you know exactly what to do." },
	[13] = { "Pull the thread that ties this knot", "You can see the cords of cause and effect. One of them holds the whole thing up. You pull it, gently." },
	[14] = { "Let your Will decide it", "You stop deciding and let your Will do it. The fire, the water and the people near you lean toward what you meant." },
	[15] = { "Make what you need out of Origin", "Nothing here will do, so you make something that will, out of the stuff before elements. It looks as if it was always there." },
	[16] = { "Open your domain over this place", "For a while, here, your rules are the rules. You make them kind ones." },
	[17] = { "Show them the star you nearly became", "A breath of nebula through your skin, and everyone present finds a reason to be polite." },
	[18] = { "Shine", "You stop holding your light in. Nothing here was made to stand in a star's light." },
	[19] = { "Send one of your thousand pieces", "A quiet stranger who looks a little like you deals with it, and walks off before anyone can thank them." },
	[20] = { "Fold the trouble into one of your worlds", "You take the whole problem into a world you carry, and set it down where it can't hurt anyone." },
	[21] = { "Wait", "Time has no hold on you. You wait. Everyone else runs out of reasons." },
	[22] = { "Be everywhere at once, a little", "There is nowhere here you are not. It is very hard to do anything wrong in front of that." },
	[23] = { "Become the answer they were looking for", "You stop being a person for a moment and become exactly what this moment needed." },
	[24] = { "Look down from above Heaven", "From up there it is very small, and easy to fix." },
	[25] = { "Unmake the law that made this", "You follow the rule behind it back to where every rule is one, and you untie it." },
	[26] = { "Pick the version where it went well", "You hold every way this could go, and you choose the good one." },
	[27] = { "Ask the dark between stars to help", "The void answers you. The trouble goes somewhere ships do not go." },
	[28] = { "Remind it that you came first", "Everything here turns toward you, the way flowers turn to the sun." },
	[29] = { "Step back to before it began", "You stand at the moment it started and ask why. It answers." },
	[30] = { "Ask the story", "You ask, and the story listens." },
}
-- hard mode only: Heaven hates you, so the same strength is used differently. These never show in a normal life.
R.GENH = {
	[1] = { "Taste the malice in the air before it lands", "This world's Qi hates you, and that makes it easy to read. You step aside from something nobody else saw coming." },
	[2] = { "Put your stars out, one by one", "Heaven looks for you by your light. You let your meridians go dark, and for a while it looks somewhere else." },
	[3] = { "Build on the hatred", "They have thrown stones at you all your life. You stand on the pile. It is a very good foundation." },
	[4] = { "Find the star that does not hate you", "Twenty-seven Mansions turn their faces away. One does not. You walk by that one." },
	[5] = { "Turn their curse into weather", "They curse you, and you turn the curse over in your hands until it is only cold wind. Then you give it back as snow." },
	[6] = { "Let them see what they made", "You show them your Golden Core, scarred all over and still turning. Nobody finishes their sentence." },
	[7] = { "Leave your body standing there and walk", "They surround your body, very pleased. Your soul is already outside, reading their orders." },
	[8] = { "Read what Heaven wrote about you", "You find your own line in the Ledger. It has been altered. You remember the handwriting, and you go on." },
	[9] = { "Thank Heaven for the lightning", "It struck you more than anyone. You kept every bolt. You show them two." },
	[10] = { "Fold the ambush in half", "There was a trap at each end of the road. You fold the road, and they spring on each other." },
	[11] = { "Be heavier than their hatred", "You set your weight down. Their hatred is still there. It just cannot lift anything any more." },
	[12] = { "Stop the moment before the knife", "You stand in the stopped instant and look at the knife, and at the frightened hand that holds it. Then you move the knife." },
	[13] = { "Cut the thread that makes them hate you", "One of the cords between you was never theirs. Someone tied it. You cut it, and they blink like people waking up." },
	[14] = { "Refuse, with your whole Will", "Heaven says no. You say no back, and for one breath the world is not sure which of you to obey." },
	[15] = { "Make something this world cannot refuse", "You make a small warm light out of Origin and leave it here. The world tries to hate it, and cannot work out how." },
	[16] = { "Open a domain where nobody is hated", "Inside your domain Heaven has no vote. It is very quiet. Someone starts to cry, and is not sure why." },
	[17] = { "Burn where Heaven can see", "You let the newborn star show through your skin and look straight up. After a moment, the clouds look away." },
}
local ACTR = { [4] = 1, [5] = 2, [6] = 2, [7] = 3, [8] = 3, [9] = 3, [10] = 4, [11] = 4, [12] = 4, [13] = 5, [14] = 5, [15] = 5, [16] = 5, [17] = 6, [18] = 6, [19] = 7, [20] = 7, [21] = 8, [22] = 8, [23] = 9, [24] = 9, [25] = 10, [26] = 10, [27] = 11, [28] = 11, [29] = 12, [30] = 12, [31] = 13, [32] = 13, [33] = 14 }
local function hsh(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local BADLOC = { void = true, real_world = true, white_room = true, within = true }
function R.installGeneral(STEPS)
	if not STEPS then return 0 end
	local P; pcall(function() P = require(game:GetService("ReplicatedStorage").XianPower) end)
	local n = 0
	for id, s in pairs(STEPS) do
		if type(id) == "string" and type(s) == "table" and not rawget(s, "deep") and (hsh(id) % 3 == 0 or id:match("^a%d%d_")) then
			local ch = rawget(s, "choices")
			if type(ch) == "table" and not s.ending and not s.badEnding and not s.crossroads and not s.isHub and not id:match("_hub$") and not s.route and not s.hard and not BADLOC[s.location or ""]
				and not id:match("^hard_") and not id:match("^pm_") and not id:match("^bx_") and not id:match("^cx_") and not id:match("^fx_") and id ~= "temple_test" and not id:match("^hz_") then
				local have, cnt, best, plain = false, {}, nil, 0
				for _, c in ipairs(ch) do
					if c.realmLore then have = true end
					if type(c.leadsTo) == "string" and not c.req and not c.fight and not c.setPath and not c.filler and not c.added and not c.op and not c.gate and not c.side then
						plain += 1; cnt[c.leadsTo] = (cnt[c.leadsTo] or 0) + 1
						if not best or cnt[c.leadsTo] > cnt[best] then best = c.leadsTo end
					end
				end
				local act = tonumber(id:match("^a(%d%d)_"))
				local base = act and ACTR[act] or (P and P.expected and P.expected(s)) or nil
				if not have and plain >= 2 and best and base and (best == "__return" or STEPS[best]) then
					local r = math.clamp(base + 1 + hsh(id .. "r") % 3, 1, 30)
					local g = R.GEN[r]
					local gh = act and R.GENH[r]          -- every one of these main chapters has a hard-mode answer; one in two has a normal one
					if gh then
						local why = "Cultivation: reach " .. (R.NAMES[r + 1] or "a higher realm") .. "."
						table.insert(ch, 1, { title = gh[1], desc = "Uses " .. (R.POWER[r] or "your cultivation") .. ". Only someone Heaven has failed to kill could do this.", recap = gh[2],
							leadsTo = best, karma = 1, fx = { insight = 3 + math.floor(r / 3) }, flag = "rl_hard_" .. r, realmLore = true, realmHard = true, hidden = true,
							gate = function(G) return G.flags ~= nil and G.flags.hard == true and (G.majorRealm or 0) >= r end,
							gateWhy = function(G) return G.flags ~= nil and G.flags.hard == true and why or nil end })
						n += 1
					end
					if g and (not act or hsh(id .. "n") % 2 == 0) then
						table.insert(ch, 1, { title = g[1], desc = "Uses " .. (R.POWER[r] or "your cultivation") .. ". Only a " .. (R.NAMES[r + 1] or "stronger") .. " cultivator could do this.", recap = g[2],
							leadsTo = best, karma = 1, fx = { insight = 2 + math.floor(r / 3) }, flag = "rl_gen_" .. r, req = { realm = r }, realmLore = true, realmGen = true })
						n += 1
					end
				end
			end
		end
	end
	R.general = n
	return n
end

return R
