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
			"The teahouse has three floors and the third leans a little, as if listening to the second." },
		sense = { "It smells of frying dough, wet ash and horses.", "A bell sells something two streets away; a child laughs and is hushed.",
			"Charcoal smoke, ginger, and under it the river, which smells of everyone's business.", "Abacus beads clatter from a doorway like small rain." },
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
	wild = {
		see = { "Pines grip the cliff with roots like fingers, and below them the valley is full of mist up to the brim.",
			"The trail is a pale thread through bamboo so tall the light comes down green.",
			"A waterfall falls a long way and arrives as rain.", "Grey peaks stand in rows, each fainter than the last, like old men waiting to be painted.",
			"The grass on the ridge is silver on one side and green on the other, and the wind keeps turning it over." },
		sense = { "Resin, wet stone and the cold metal smell of coming snow.", "A crane calls once and the whole valley listens.",
			"The Qi here is thick enough to taste: green, like crushed leaves.", "Insects, water, and very far off, something large breathing." },
		who = { "No one, and then a woodcutter, who nods at you as if he has been expecting you for years.", "Spirit beasts watch from the trees and decide you are not worth it.",
			"A hermit's smoke rises from somewhere you can't see.", "Just you, and the feeling of being looked at by the mountain." },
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
			"An inn at a crossroads, its sign creaking: one side says WELCOME, the other says NOTHING.", "Willows along a canal, and a barge going nowhere quickly." },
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
	kind = { "Morning comes up gold and clean.", "The light is soft today, as if the world has decided to be patient with you.", "Spring rain, warm, the kind that makes things grow." },
	none = { "Mist hangs in the low places and will not lift.", "The sky is the colour of a sword that has not been cleaned.", "Wind, from no particular direction." },
	cruel = { "The sun sets red and stays red too long.", "It is dusk, and the shadows are longer than the things that cast them.", "The air is heavy, like the moment before a storm that does not come." },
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
function D.open(G, step, body)
	if type(body) ~= "string" or not step or offWorld(step) then return body end
	do local ok, w = pcall(function() return require(RS:WaitForChild("XianProse")).wrap(G, step, body) end); if ok and type(w) == "string" then body = w end end          -- v28 part 14: short beats told like a novel
	local id = tostring(step.id or step.title or "")
	local parts = {}
	-- the place: only on chapters that do not already set their own scene at length
	if #body < 700 or step.arcTitle then
		local X = require(RS:WaitForChild("XianStoryX"))
		local kind = X.place(step.location)
		local p = P[kind] or P.wild
		local t = tone(G)
		local sky = not (kind == "cave" or kind == "archive" or kind == "throne")          -- no weather indoors
		if t == "hard" then
			table.insert(parts, pick(p.see, id, "s") .. (sky and (" " .. pick(SKY.hard, id, "w")) or ""))
		else
			table.insert(parts, pick(p.see, id, "s") .. " " .. pick(p.sense, id, "n") .. (sky and (" " .. pick(SKY[t], id, "w")) or "") .. " " .. pick(p.who, id, "p"))
		end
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
	local r = G.majorRealm or 0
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
