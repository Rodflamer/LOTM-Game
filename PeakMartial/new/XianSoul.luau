-- XianSoul v28 part 29: the world reacts to the life you are living.
--  * personality-only choices: some choices exist only for some minds (a deranged soul may simply eat someone; a saint would
--    never think of it unless strain or trauma broke them)
--  * trauma: some arcs leave wounds instead of death. A wound locks choices that touch it until you face it, bury it, or let it harden you
--  * nemesis: kill someone loved and the one who loved them comes for you, on the road and inside other stories, until it ends
--  * romance and harem: friendships can become more; two at once can become a reckoning
--  * the heavens (v28 part 31): Heaven does not keep accounts. It judges, and acts. It names its favourites Blessed and its enemies Sinners,
--    sends its Favoured to cut Sinners down, offers its lightning as a gift that is really a leash, and strikes anyone who refuses its rule
--    out of a clear sky (shapes from Paragon of Sin's Blessed and Sinners and Lightning Is the Only Way's Heaven and its tribulations)
--  * exploration: between and inside the great arcs you wander (XianWander), meet people who matter to nobody's story but their own,
--    and stumble into side plots that open other storylines
-- Effects of choices are carried by flags named lx_<action>_<key>; M.process turns them into state on the next chapter.
local RS = game:GetService("ReplicatedStorage")
local M = { STEPS = {} }
local NL = "\n"
local function hash(s) local h = 5381; s = tostring(s); for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 2147483647 end; return h end
M.hash = hash
local function F(G) G.flags = G.flags or {}; return G.flags end
local function mind() local ok, m = pcall(function() return require(RS.XianMind) end); return ok and m or nil end
local function mtype(G) local m = mind(); local ok, t = pcall(function() return m and m.type(G) end); return ok and t or nil end
local function insane(G) local m = mind(); local ok, v = pcall(function() return m and m.insane(G) end); return ok and v or false end
local function dead(G, k) return F(G)["cs_dead_" .. k] end
local function died(G, name, key) local f = F(G); f.voiceKilled = type(f.voiceKilled) == "table" and f.voiceKilled or {}; f.voiceKilled[name] = true; f["cs_dead_" .. key] = true end
M.died = died
local function count(t) local n = 0; if type(t) == "table" then for _ in pairs(t) do n += 1 end end; return n end
local function ch(t, d, k, to, o) local c = { title = t, desc = d, karma = k, leadsTo = to or "__return" }; for kk, v in pairs(o or {}) do c[kk] = v end; return c end
local function node(id, title, text, choices, o)
	o = o or {}
	local s = { id = id, title = title, branchName = title, logTitle = title, logText = text, desc = o.desc or "", location = o.loc or "road", choices = choices, noInstants = true, noLoops = true, bespoke = true, tenDone = true, life = true, arcTitle = o.arc, route = o.route, fx = o.fx }
	M.STEPS[id] = s
	return s
end
local function fill(t, d) return (t:gsub("{(%a+)}", function(k) local v = d[k]; if v == nil and d[k:lower()] then v = d[k:lower()]; v = v:sub(1, 1):upper() .. v:sub(2) end; return v ~= nil and tostring(v) or "{" .. k .. "}" end)) end

-- a mind that has broken: three wounds at once, or a wound you let harden you
function M.broken(G) local f = F(G); return count(f.trauma) >= 3 or f.hardened == true end

-- ═════════════════════════════════════════ PERSONALITY-ONLY CHOICES
local DARK = { deranged = true, feral = true, hollow = true, glutton = true, vengeful = true }
M.GROUPS = {
	{ key = "dark", types = DARK, darkOK = true, t = "Hurt {who}, just to see what happens", d = "Nobody else here would even think of it. You did, and now you can't stop thinking of it.", k = -10, tag = "ruthless", fight = true, flag = "lx_hurt" },
	{ key = "cunning", types = { schemer = true, miser = true, paranoid = true, coward = true }, darkOK = true, t = "Rob {who} while nobody is looking", d = "Everyone here is busy. Everyone here trusts the person beside them. That is their mistake.", k = -4, tag = "guile", fx = { stones = 3 } },
	{ key = "bright", types = { saint = true, gentle = true, martyr = true, zealot = true }, t = "Give {who} what little you have", d = "It isn't much. It is more than anyone else here would give.", k = 6, tag = "mercy", fx = { stones = -2, harmony = 2 } },
	{ key = "free", types = { wanderer = true, joker = true, romantic = true }, t = "Make {who} laugh until they forget to be afraid", d = "A bad joke, a wink, a story that is mostly lies. Some fights are won before they start.", k = 3, tag = "bond", fx = { insight = 1 } },
	{ key = "proud", types = { proud = true, stoic = true, hound = true }, t = "Make {who} kneel", d = "You don't ask. You stand there until they understand who is standing in front of them.", k = -4, tag = "dominion", fx = { mastery = 1 } },
	{ key = "mind", types = { scholar = true }, t = "Study {who} instead of talking to them", d = "How they stand, what they hide, what they are afraid of. People are books with legs.", k = 0, tag = "knowledge", fx = { insight = 3 } },
}
local function groupGate(g) return function(G) local t = mtype(G); if t and g.types[t] then return true end; return g.darkOK and (insane(G) or M.broken(G)) or false end end
M.groupGate = groupGate
-- "Eat them": only a mind built for it, or one that has broken
local function eatGate(G) local t = mtype(G); return (t and DARK[t]) or insane(G) or M.broken(G) or false end
M.eatGate = eatGate

local function inject(STEPS)
	local Sc; pcall(function() Sc = require(RS.XianScene) end)
	local n, e = 0, 0
	for id, st in pairs(STEPS) do
		if type(id) == "string" and type(st) == "table" and type(st.choices) == "table" and #st.choices >= 2 and not st.ending and not st.isHub and not st.crossroads and not st.isVariantNode and not st.life and not st.onlyWritten
			and not id:match("^hard_") and not st.hard and st.location and st.location ~= "void" and st.location ~= "real_world" and st.location ~= "white_room" and st.location ~= "within" then
			local c1 = st.choices[1]
			local to = type(c1) == "table" and type(c1.leadsTo) == "string" and c1.leadsTo
			local who; pcall(function() who = Sc and Sc.who(st) end)
			if to and type(who) == "string" and who ~= "" then
				local h = hash(id)
				local has = {}; for _, x in ipairs(st.choices) do if x.pers then has[x.pers] = true end end          -- part 45: never the same offer twice in one chapter
				if h % 3 == 0 and not has[M.GROUPS[(h // 3) % #M.GROUPS + 1].key] then
					local g = M.GROUPS[(h // 3) % #M.GROUPS + 1]
					local c = ch(fill(g.t, { who = who }), g.d, g.k, to, { tag = g.tag, fx = g.fx, gate = groupGate(g), pers = g.key })
					if g.fight then c.fight = {} end
					if g.flag then c.flag = g.flag .. "_" .. id end
					table.insert(st.choices, c); n += 1
				end
				if h % 4 == 1 and not has.eat and not who:find("^your worshippers") then
					table.insert(st.choices, ch("Eat " .. who, "You are hungry, and they are right there. Nobody else here would ever think of it. That is what makes it so easy.", -15,
						to, { tag = "hunger", fight = {}, gate = eatGate, pers = "eat", flag = "lx_ate_" .. id, recap = "You ate " .. who .. "." })); e += 1
				end
			end
		end
	end
	return n, e
end

-- ═════════════════════════════════════════ TRAUMA
-- { name, words that lock a choice, how it feels }
M.TRAUMA = {
	fire = { "The Smell of Smoke", { "fire", "burn", "flame", "torch", "smoke" }, "Your hands shake whenever there is fire near you." },
	blood = { "Red Hands", { "kill", "stab", "execute", "cut down", "murder" }, "You still feel the warmth of their blood on your hands." },
	cage = { "The Bars", { "cage", "chain", "bars", "prison", "shackle" }, "The memory of bars closes around your chest." },
	defeat = { "The Beating", { "duel", "challenge", "fight " }, "Your body remembers lying in the dirt, and won't go back there." },
	loss = { "The Empty Place", { "leave", "abandon", "say goodbye", "walk away" }, "You have already lost too much to walk away from anything else." },
	heaven = { "The Sky Is Watching", { "heaven", "lightning", "tribulation", "the sky" }, "Every time the sky darkens you wait for it to strike." },
	dark = { "What Was in the Dark", { "descend", "tunnel", "into the dark", "cave" }, "Dark places make your breath come short and fast." },
}
function M.trauma(G, kind, why, foe)          -- part 54: foe = { name, realm }, whoever did it, so that you can go back to them (XianWounds)
	local f = F(G); local T = M.TRAUMA[kind]; if not T then return end
	f.trauma = type(f.trauma) == "table" and f.trauma or {}
	if f.trauma[kind] then return end
	f.trauma[kind] = { why = tostring(why or ""), at = f.lifeN or 0, foe = foe and foe.name or nil, realm = foe and foe.realm or nil }
	f["tr_" .. kind] = true
	f.mindStrain = math.clamp((f.mindStrain or 0) + 15, 0, 100)
	f.trN = (tonumber(f.trN) or 0) + 1
	f.trSaid = type(f.trSaid) == "table" and f.trSaid or {}; f.trSaid[kind] = { id = f.storyStep, n = tonumber(f.lifeN) or 0 }          -- part 61: you've just been told. The chapters needn't say it again for a while
	G._storyNote = { title = "A WOUND THAT STAYS:  " .. T[1], text = T[3] .. NL .. NL .. ({ "It isn't the sort of thing that gets better by itself. Until you go back and face it, there'll be things that you can't make yourself do.",
		"You put it with the other one. They don't take up much room, until you try to lift something.", "You're getting to know the feeling. It's like a stair that isn't there. You'll have to go back for this one as well.", "You tell no one. It shows anyway, in what you've stopped offering to do.",
		"There's a day for facing these. It isn't today, and you both know it, you and the wound.", "You used to count them. This one, you only nod to." })[(f.trN - 1) % 6 + 1] }
end
function M.heal(G, kind) local f = F(G); if type(f.trauma) == "table" then f.trauma[kind] = nil end; f["tr_" .. kind] = nil; f["tr_healed_" .. kind] = true end
-- X.allowed: a wound can make a minor choice impossible
function M.locked(G, c, step)
	local t = F(G).trauma
	if type(t) ~= "table" or not next(t) or c.major or c.pers or type(step) ~= "table" or #(step.choices or {}) < 3 or step.life or (rawget(step, "deep") and c.leadsTo == "__return") then return nil end          -- part 51: a wound never shuts the way out of a saga
	local s = " " .. tostring(c.title or ""):lower() .. " "
	for k in pairs(t) do
		local T = M.TRAUMA[k]
		if T then for _, w in ipairs(T[2]) do if s:find(w, 1, true) then return ("Your body won't do it. %s (Wound: %s. Face it and this opens again.)"):format(T[3], T[1]) end end end
	end
	return nil
end

-- ═════════════════════════════════════════ NEMESIS: the one who comes for you
M.NEM = {
	huo = { name = "Captain Huo Ren", look = "a tall man in a guard's red coat gone black with road dirt, a long saber across his back", cast = "huo", strong = 2 },
	yue = { name = "Princess Yue Lian", look = "a young woman on a white horse with red banners behind her, colder every time you see her", cast = "yue", strong = 3 },
	kang = { name = "Hunter Kang", look = "an old hunter with a bow taller than he is, and a face like a closed door", cast = "kang", strong = 1 },
	mei = { name = "Lady Mei", look = "a smiling woman with too many shadows, each one shaped like a tail", cast = "mei", strong = 3 },
	lodge = { name = "the Hunters' Lodge", look = "five hunters in grey furs who move like one animal", group = true, strong = 1 },
	foxcourt = { name = "the Fox Court", look = "a procession of masked foxes in mourning white, every one carrying a knife", group = true, strong = 2 },
	pan = { name = "Little Pan", look = "a young man with a miner's pick and his dead teacher's counting beads around his wrist", strong = 0 },
	clearwind = { name = "the Clear Wind Sword Pavilion", look = "nine swordsmen in white who walk without leaving footprints in the snow", group = true, strong = 3 },
	court = { name = "Mo Han's sworn court", look = "demons in mended finery, loyal to a prince you killed", group = true, strong = 2 },
	heaven = { name = "the Heaven's Hound", look = "a white dog the size of a horse, with a judge's seal burned into its forehead", strong = 4 },
}
M.AVENGE = {
	yue = { "huo", "You killed Princess Yue Lian. He was her last loyal guard, and he swore over her body that he would not sleep under a roof until you were dead." },
	gu = { "kang", "You killed Mother Gu, his sister. He has hunted far cleverer things than you, and he has nothing left to go home to." },
	kang = { "lodge", "You killed Hunter Kang, and the Hunters' Lodge buries its dead with a promise." },
	mei = { "foxcourt", "You killed Lady Mei, and every fox in the Night Market has put on mourning white and picked up a knife." },
	tie = { "pan", "You killed Tie Shou, the man who counted the dead so nobody would be forgotten. The boy he pulled out of the shaft grew up remembering." },
	lian = { "clearwind", "You killed Lian Shuang, the best of their students, and the Clear Wind Pavilion does not forgive." },
	mo = { "court", "You killed Mo Han, the exiled prince, and his ragged court still keeps his oaths." },
}
M.ENEMY = { cs_huo_hunting = { "huo", "You made yourself the enemy of the Red Dynasty, and its captain does not stop." },
	cs_yue_enemy = { "yue", "You defied Princess Yue Lian, and she is not someone who forgets a defiance." },
	cs_mei_enemy = { "mei", "You crossed Lady Mei, and the fox always collects." },
	lx_heaven_hound = { "heaven", "Heaven has decided you are a sin, and sent something to clean it up." } }
local function nemList(G) local f = F(G); f.nem = type(f.nem) == "table" and f.nem or {}; return f.nem end
function M.makeNemesis(G, key, why)
	local d = M.NEM[key]; if not d then return end
	if d.cast and dead(G, d.cast) then return end
	local nl = nemList(G)
	if nl[key] then return end
	nl[key] = { n = 0, at = F(G).lifeN or 0, why = why }
	G._storyNote = { title = "SOMEONE IS HUNTING YOU", text = why .. NL .. NL .. (d.group and "They" or d.name) .. " will find you. Maybe on the road. Maybe in the middle of some other story, at the worst moment." }
end

local NEMT = {
	road = { "Ambush on the Road", "The road narrows between two hills, and {name} {is} waiting there: {look}.\n\n{why}\n\nThis is the {nth} time. {Name} {has} grown stronger since the last, and so, you hope, have you." },
	ally = { "An Old Enemy in a New Story", "You had almost forgotten about {name}. {Name} {has} not forgotten you.\n\nIn the middle of all this, with enough trouble already in front of you, you see {look}, standing beside the very people you came here to stop. Whatever deal {name} made with them, it was made for one reason: so that you would not leave this place alive.\n\n{why}" },
	last = { "The Hunt Ends Here", "{Name} stopped following you. That should have been a relief. Instead it was the quiet before a storm: {name} went ahead of you and made a place to end it.\n\nIt is a field of old stones under a grey sky, and {name} {is} waiting in the middle of it: {look}. Everyone who matters to {name} is here to watch, and nobody who matters to you is.\n\n'No more roads,' says {name}. 'No more running. One of us walks away from here.'" },
	down = { "On Your Knees, Then Theirs", "{Name} {is} down. Breathing hard, bleeding, beaten.\n\nFor a moment nobody says anything. The hate is still there, but under it there is something tired, something that has been chasing you for so long that it doesn't remember how to stop." },
}
local function buildNemesis()
	for key, d in pairs(M.NEM) do
		local v = { name = d.name, look = d.look, is = d.group and "are" or "is", has = d.group and "have" or "has", why = "{why}", nth = "{nth}" }
		local Cap = d.name:sub(1, 1):upper() .. d.name:sub(2)
		local arc = "Hunted by " .. Cap
		local base = "nm_" .. key
		local function fight(off) return { name = Cap, realm = (d.strong or 1) + off } end
		local function bump(G) local nl = nemList(G); if nl[key] then nl[key].n += 1 end; return nil end
		node(base .. "_road", NEMT.road[1], fill(NEMT.road[2], v), {
			ch("Fight", "Settle it here, or at least make it cost them.", -2, base .. "_down", { fight = fight(0) }),
			ch("Run, and keep running", "Live to be hunted another day.", 0, "__return", { flag = "lx_nmflee_" .. key }),
			ch("Let them take a price in blood", "Give " .. d.name .. " your blood instead of your life, and hope it is enough to end this.", 4, "__return", { flag = "lx_nmprice_" .. key, fx = { hp = -40 } }) },
			{ arc = arc, loc = "endless_road", route = bump })
		node(base .. "_ally", NEMT.ally[1], fill(NEMT.ally[2], v), {
			ch("Fight through them both", "Two enemies at once. You will need everything you have.", -2, base .. "_down", { fight = fight(1) }),
			ch("Tell their new allies what " .. d.name .. " really wants", "Allies who were bought can be unbought.", 2, "__return", { tag = "guile", flag = "lx_nmturn_" .. key }),
			ch("Pull back, and leave this fight for another day", "Not here. Not like this.", 0, "__return", { flag = "lx_nmflee_" .. key }) },
			{ arc = arc, loc = "red_banner_war", route = bump })
		node(base .. "_last", NEMT.last[1], fill(NEMT.last[2], v), {
			ch("End it", "One of you walks away.", -2, base .. "_down", { fight = fight(2), major = true }),
			ch("Throw down your weapon", "Let " .. d.name .. " decide what you are worth.", 10, "__return", { flag = "lx_nmprice_" .. key, fx = { hp = -60 }, major = true }) },
			{ arc = arc, loc = "silverpine_war", route = bump })
		node(base .. "_down", NEMT.down[1], fill(NEMT.down[2], v), {
			ch("Finish it", "There will be no next time.", -10, "__return", { flag = "lx_nmkill_" .. key, tag = "ruthless" }),
			ch("Walk away and let them live", "Hate will bring them back, stronger. Maybe something else will too.", 6, "__return", { flag = "lx_nmspare_" .. key, tag = "mercy" }),
			ch("Kneel beside them and ask what it would take to end this", "Some feuds end in blood. Some end in words nobody else hears.", 8, "__return", { flag = "lx_nmtalk_" .. key, tag = "bond" }) },
			{ arc = arc, loc = "silverpine_war" })
	end
end
local NTH = { "first", "second", "third", "fourth", "fifth" }

-- ═════════════════════════════════════════ ROMANCE (and more than one)
-- partners: name, the flags that make a friend, where the beats happen, three beats { title, text, closer, friend-only, cruel }
M.LOVE = {
	yue = { "Yue Lian", { "cs_yue_friend", "cs_yue_companion", "cs_yue_crowned", "cs_yue_free" }, "red_dynasty_city", {
		{ "The Princess Can't Sleep", "You find Yue Lian on a roof at midnight, in a plain coat, with her knees pulled up and her crown in her lap like something she has been told to hold for someone else.\n\n'Nobody has ever talked to me without wanting something,' she says, without looking at you. 'Except you. I keep waiting to find out what you want.'", "Sit beside her until morning", "Tell her you want nothing but her friendship", "Tell her a crown suits her better than a heart" },
		{ "Lessons in Court Dancing", "'Every courtier will be watching how you stand,' Yue Lian says, pulling you into the empty hall. 'So you will learn the Nine Step Court Dance, and you will learn it tonight.'\n\nYou are terrible at it. She laughs, really laughs, for the first time since you have known her, and then she stops, very close to you, and forgets to let go.", "Don't let go either", "Step back and bow, like a courtier", "Laugh at her for being lonely" },
		{ "What She Would Give Up", "'They want me to marry a general,' Yue Lian says. 'Or a sect master. Someone useful.' She turns the crown over in her hands. 'I would rather have someone who looks at me the way you do. Queen or not. Crown or not.' She waits. 'Will you stand beside me?'", "Stand beside her", "Tell her a queen needs a friend more than a lover", "Tell her you only ever wanted the crown" } } },
	huo = { "Huo Ren", { "cs_huo_friend", "cs_huo_trained" }, "stonegate_inn", {
		{ "Two Cups, One Fire", "Huo Ren doesn't drink. Tonight he pours two cups anyway, and pushes one across the fire to you without a word.\n\n'Twenty years I've stood behind people,' he says at last. 'Never beside one.' He doesn't look at you when he says it.", "Drink with him, and stay", "Toast to good comrades", "Tell him a guard's place is behind" },
		{ "The Scar Story", "He has a scar from his collarbone to his hip. You ask, and he tells you: a night, a burning palace, a child carried out through fire. He has never told anyone. You can tell by the way his voice keeps stopping.\n\nWhen he finishes, your hand is on the scar, and neither of you remembers who put it there.", "Leave your hand where it is", "Thank him for trusting you, and pull away", "Tell him it's an ugly scar" },
		{ "The Oath He Didn't Swear", "'I swore an oath to the dynasty,' Huo Ren says. 'I'd like to swear one to you. Not as a guard.' The big man is nervous. You have seen him face twenty swords without blinking. 'If you'll have it.'", "Take his oath, and give him yours", "Tell him you'd rather have him as a brother", "Laugh at the old soldier in love" } } },
	mei = { "Lady Mei", { "cs_mei_patron", "cs_mei_respect", "cs_mei_deal" }, "spirit_market_town", {
		{ "The Fox Collects Interest", "Lady Mei finds you in the Night Market and decides, apparently, that today your debt will be paid in conversation. She takes your arm and steers you through stalls of bottled moonlight and caged echoes, and she asks you questions nobody has ever thought to ask.\n\n'You're more interesting than I expected,' she says. 'That's dangerous. For you, I mean.'", "Ask her a question back", "Keep it to business", "Tell her you know exactly what she is" },
		{ "Nine Tails, One Secret", "In her tower, with the lanterns low, Mei lets her disguise slip. Nine tails, silver at the tips. She watches you to see if you'll flinch.\n\n'Most people run,' she says. 'Or try to sell one.'", "Reach out and touch one", "Bow, as to a great spirit", "Ask what one tail would sell for" },
		{ "A Debt Nobody Writes Down", "'I have a ledger for everyone in this city,' Mei says, and burns the page with your name on it in a candle. 'Not for you. Not any more. I don't want you to owe me. I want you to stay.'", "Stay", "Tell her a fox and a cultivator should stay friends", "Ask for the rest of the ledger too" } } },
	lian = { "Lian Shuang", { "cs_lian_friend" }, "ninth_stair_peak", {
		{ "Snow on the Blade", "Lian Shuang trains in the snow at dawn, every day, alone. Today she lets you watch. Then she hands you a practice sword and doesn't explain.\n\nYou spar until neither of you can lift an arm, and then you lie in the snow side by side, breathing clouds.", "Stay in the snow beside her", "Thank her for the lesson", "Tell her she fights like an amateur" },
		{ "The Sword She Won't Draw", "She has a second sword she never draws. Tonight, by the fire, she tells you why: it was her master's, and she killed him with it, because he asked her to, because he was dying in a way nobody should.\n\n'Nobody knows,' she says. 'Now you do.'", "Take her hand", "Promise to keep her secret, and nothing more", "Ask if she'd do the same to you" },
		{ "Two Blades, One Sheath", "'In my sect,' Lian Shuang says, red to her ears, 'when two swordsmen wish to walk one road, they trade sheaths.' She holds hers out to you, not quite steady.", "Trade sheaths with her", "Tell her you'll always be her sparring partner", "Refuse in front of her whole sect" } } },
	qing = { "Bai Qingyu", { "cs_qing_friend" }, "river_village", {
		{ "The Ferryman's Fare", "Bai Qingyu, the ferryman of the Ninefold River, asks for a story instead of a coin. You tell one. He laughs at the right parts and goes quiet at the sad ones.\n\n'Stay on the boat,' he says when the far shore comes. 'Just one more crossing.'", "Stay for one more crossing", "Pay him a coin, and go ashore", "Tell him a river spirit has no right to be lonely" },
		{ "What the River Remembers", "He shows you the river at night, where it remembers every face that ever looked into it. Thousands of them, drifting like leaves. He was one of them once, a drowned boy, before the river kept him.\n\n'I've looked at all of them for three hundred years,' he says. 'I'd rather look at you.'", "Look back at him", "Ask him to show you more faces instead", "Tell him to stop staring" },
		{ "A Shore to Stay On", "'A river spirit can leave the river once,' Bai Qingyu says. 'Once, for good. For someone.' He is holding the ferry pole so hard his knuckles have gone white. 'I would leave it for you.'", "Take his hand and pull him ashore", "Tell him the river needs him more", "Tell him you'd never trust a drowned thing" } } },
	mo = { "Mo Han", { "cs_mo_friend" }, "lantern_steps_ravine", {
		{ "The Prince Who Laughs at Thrones", "Mo Han, exiled prince of the Hungry Keep, laughs at everything: at his exile, at his empty treasury, at the assassins his brother sends every month. He laughs at you, too, but not unkindly.\n\n'You're the only person in a year who hasn't tried to kill me or sell me,' he says. 'Have a drink, before you start.'", "Drink with him, and laugh back", "Drink with him, as allies", "Tell him princes deserve exile" },
		{ "Soup and Bad Decisions", "Three helpings later Mo Han is teaching you a demon court dance on a table, and the table breaks, and you are both on the floor laughing so hard you can't breathe.\n\nThen he stops laughing and just looks at you, and for once he doesn't have a joke.", "Kiss him", "Help him up, and call it a night", "Laugh at him until he looks away" },
		{ "The Crown He'd Give Away", "'My brother offered me my crown back,' Mo Han says. 'If I leave the human lands. If I leave you.' He turns the letter over in his fingers, then drops it into the fire. 'Bad trade. Terrible trade.' He grins, but his hands are shaking. 'Tell me I didn't just make a terrible mistake.'", "Tell him it was the best trade he ever made", "Tell him to go home and be a king", "Tell him he was a fool to trust you" } } },
}
local function lovers(G) local f = F(G); f.rom = type(f.rom) == "table" and f.rom or {}; return f.rom end
function M.partners(G) local t = {}; for k, v in pairs(lovers(G)) do if v == "partner" and not dead(G, k) then table.insert(t, k) end end; table.sort(t); return t end
local function buildLove()
	for k, d in pairs(M.LOVE) do
		local arc = "Romance: " .. d[1]
		for i, b in ipairs(d[4]) do
			node("rm_" .. k .. "_" .. i, b[1], b[2], {
				ch(b[3], i == 3 and ("From now on, " .. d[1] .. " is yours, and you are theirs.") or "Let it become something more.", 4, "__return", { flag = "lx_romup_" .. k, tag = "bond", recap = i == 3 and ("You and " .. d[1] .. " are together now.") or nil }),
				ch(b[4], "Friends. Nothing more, and nothing less.", 2, "__return", { flag = "lx_romno_" .. k }),
				ch(b[5], "Some people break hearts on purpose.", -8, "__return", { flag = "lx_romhurt_" .. k, tag = "ruthless" }) },
				{ arc = arc, loc = d[3] })
		end
	end
	local chooseC = {}
	for k, d in pairs(M.LOVE) do table.insert(chooseC, ch("Choose " .. d[1], "Only " .. d[1] .. ". The others will go, and some of them will never forgive you.", 0, "__return", { flag = "lx_romonly_" .. k, major = true, gate = function(G) return lovers(G)[k] == "partner" and not dead(G, k) end })) end
	table.sort(chooseC, function(a, b) return a.title < b.title end)
	node("rm_found_out", "They Found Out About Each Other", "It was always going to happen. A letter read by the wrong eyes, a door opened at the wrong moment, and now the people you love are in one room: {lovers}. Every one of them is looking at you.\n\nNobody is shouting yet. That is almost worse.", {
		ch("Ask them all to stay", "There is room in your life for more than one. Convince them of that.", 0, "__return", { flag = "lx_romharem", tag = "bond", major = true }),
		ch("Choose one of them", "Somebody has to be the only one.", 0, "rm_choose", { major = true }),
		ch("Let all of them go", "You did this. You don't deserve any of them.", 4, "__return", { flag = "lx_romnone", major = true }),
		ch("Lie, and keep them apart", "Tell each of them what they want to hear. What could go wrong?", -10, "__return", { flag = "lx_romlie", tag = "guile", major = true }) },
		{ arc = "More Than One", loc = "maybe_house_city" })
	node("rm_choose", "Only One", "They wait for your answer. Whatever you say, the room will be emptier when you have said it.", chooseC, { arc = "More Than One", loc = "maybe_house_city" })
	node("rm_table", "A Crowded Table", "Dinner with {lovers} is never quiet. Somebody is always arguing, somebody is always stealing food from somebody else's bowl, and somebody always ends up laughing too hard to eat.\n\nIt shouldn't work. Half the world says it can't. Tonight, at least, it does.", {
		ch("Stay up with all of them", "Tonight, nobody is leaving early.", 3, "__return", { fx = { harmony = 3, insight = 1 }, tag = "bond" }),
		ch("Slip away for a quiet hour alone", "Loving this many people is exhausting.", 0, "__return", { fx = { qi = 4 } }) },
		{ arc = "More Than One", loc = "maybe_house_city" })
	node("rm_exposed", "Every Lie Comes Home", "You told each of them a different story. They compared stories.\n\n{scorned} was the one who loved you most. That is why it is {scorned} who stands in your doorway now with your letters in one hand and something sharp in the other, and why that look is the worst thing you have ever seen.", {
		ch("Beg for forgiveness", "You don't deserve it. Ask anyway.", 4, "__return", { flag = "lx_rombeg" }),
		ch("Tell them it was their own fault for believing you", "Some people burn bridges so nobody can follow them.", -12, "__return", { flag = "lx_romscorn", tag = "ruthless" }) },
		{ arc = "More Than One", loc = "maybe_house_city" })
end

-- ═════════════════════════════════════════ THE HEAVENS
-- Heaven judges. Killing people the world needs, eating people, usurping thrones, unmaking what Heaven made: Heaven sees it and
-- decides what you are. Watched, then Sinner, then Opposer, the one who refuses its rule. Obey, and you are Blessed, and a
-- blessing is a leash. In hard mode Heaven had already judged you before you arrived.
local function buildHeaven()
	local A = "The Heavens"
	node("hv_note", "The Heavens Take Note", "It starts with small things. Birds go quiet when you pass. Rain falls on you and nobody else. An old fortune-teller in the market looks at you, drops her bones, and runs.\n\nThat night you dream of a vast cold hall above the clouds, and a voice with no mouth that says one word, and the word is your name. You wake up knowing it was not a dream. The Heavens have looked at you, and they have begun to decide what you are.", {
		ch("Look up at the sky and laugh", "Let them write whatever they like.", -4, "__return", { flag = "lx_hvdefy", tag = "dominion" }),
		ch("Burn incense, and ask what you did wrong", "Maybe it isn't too late to be forgiven.", 4, "__return", { flag = "lx_hvrepent", tag = "sacrifice" }),
		ch("Find the fortune-teller and ask what she saw", "Know your enemy.", 0, "__return", { fx = { insight = 4 }, tag = "knowledge" }) },
		{ arc = A, loc = "oracle_shrine_peak" })
	node("hv_hound", "The Heaven's Hound", "It comes down a beam of light in the middle of the afternoon: a white dog the size of a horse, with a judge's seal burned into its forehead. It doesn't growl. It reads your name off the air like a scent, and then it looks at you the way a magistrate looks at a criminal.\n\nPeople in the street fall to their knees. Nobody helps you. Nobody would dare.", {
		ch("Fight the Heaven's Hound", "If Heaven wants you, Heaven can come and get you.", -4, "__return", { fight = { name = "The Heaven's Hound", realm = 3 }, flag = "lx_hvhoundwon" }),
		ch("Kneel, and let it mark you", "A brand you can live with is better than a grave.", 4, "__return", { flag = "lx_hvbrand", fx = { hp = -25 } }),
		ch("Run, and let it hunt you", "It will follow. Let it.", 0, "__return", { flag = "lx_heaven_hound" }) },
		{ arc = A, loc = "star_nest_peak" })
	node("hv_trib", "The Tribulation of Defiance", "The clouds gather over you and only you, black and spinning, a hundred li wide. Heavenly tribulation comes to those who cross great thresholds. This one has come because you crossed Heaven itself.\n\nThe first bolt is a warning. It splits a mountain three li away. The second one will not miss.", {
		ch("Stand and take the lightning", "Every bolt you survive is a lesson Heaven didn't mean to teach you.", -4, "hv_trib_after", { fight = { name = "The Tribulation Lightning", realm = 4 }, major = true }),
		ch("Bury yourself in the earth and wait it out", "Lightning can't reach what it can't see. Probably.", 0, "__return", { flag = "lx_hvhide", fx = { hp = -40 } }),
		ch("Offer something precious to make it stop", "Everything has a price. Even Heaven's anger.", 4, "__return", { flag = "lx_hvoffer", fx = { qi = -20, stones = -10 } }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_trib_after", "What the Lightning Taught You", "When the clouds clear you are standing in a crater of glass, smoking, alive. The lightning went through you and left something behind: the shape of the law Heaven uses to judge. You can see it now, the way you can see the strings on a puppet once someone points them out.\n\nHeaven will not forget this. But neither will you.", {
		ch("Walk out of the crater", "Heaven has shown you its hand.", 0, "__return", { flag = "lx_hvsurvived", fx = { insight = 10, qi = 12 } }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_war", "Heaven Sends an Envoy", "This time it is not a dog, or a storm. It is a person: a tall figure in white and gold, whose feet do not touch the ground, whose voice comes from everywhere at once.\n\n'You have been weighed,' the Envoy says. 'Your sins outnumber the stars over the eastern sea. Kneel, give up your cultivation, and you will be permitted to live as a mortal. Refuse, and Heaven will unmake you, and everyone who carries your name.'", {
		ch("Kneel, and give it up", "Live. Small, and mortal, but alive.", 10, "__return", { flag = "lx_hvkneel", fx = { qi = -60 }, major = true }),
		ch("Defy Heaven itself", "Then let it try.", -10, "__return", { fight = { name = "The Envoy of Heaven", realm = 5 }, flag = "lx_hvdefied", major = true }),
		ch("Bargain with the world inside you", "Heaven made this world. Something else made the one you carry.", 0, "__return", { flag = "lx_hvworld", gate = function(G) return F(G).wc_merged == true end, major = true }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_bless", "A Blessing You Didn't Ask For", "A crane lands at your feet with a scroll in its beak. Golden script: Heaven has observed your obedience and your mercy, and Heaven is pleased. Accept its blessing, and your cultivation will flow like spring water.\n\nAt the bottom, in smaller script, is the price: when Heaven calls on you, you will answer.", {
		ch("Accept Heaven's blessing", "Power, for a promise.", 4, "__return", { flag = "lx_hvblessed", fx = { qi = 20, insight = 4 } }),
		ch("Refuse it", "You would rather owe nothing to anyone, even the sky.", 0, "__return", { flag = "lx_hvrefused", fx = { insight = 3 } }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_leash", "Heaven Calls In Its Debt", "The crane comes back. This time the scroll is short. There is a man in a mountain village who preaches that Heaven is not just. Heaven would like him to stop preaching. You know what that means.\n\nYou are blessed. You promised.", {
		ch("Go and silence him", "A promise is a promise.", -10, "__return", { flag = "lx_hvobey", fx = { qi = 15 }, fight = { name = "The preacher in the mountain village", realm = -1 }, tag = "control" }),
		ch("Go and warn him to run", "Heaven doesn't have to know. Probably.", 6, "__return", { flag = "lx_hvwarn", tag = "mercy" }),
		ch("Tear the scroll in half", "Take your blessing back, if you can.", -2, "__return", { flag = "lx_hvbreak", fx = { qi = -15 } }) },
		{ arc = A, loc = "ashfall_village" })
	-- v28 part 31: Heaven acts
	node("hv_sinner", "Heaven Names You", "Thunder, once, out of a clear sky, and every bell in the city rings by itself. People in the street look up. Then, one by one, they look at you.\n\nThe word is in the air, in the smell after the lightning, in the way the dogs back away. Heaven has finished deciding. You are a Sinner. From now on the world will feel it: doors close a little faster, luck turns its face away, and somewhere far off, someone Heaven loves has just woken from a dream about you.", {
		ch("Wear the name", "If Heaven calls you a Sinner, be the best Sinner it has ever seen.", -4, "__return", { flag = "lx_hvwear", tag = "dominion" }),
		ch("Hide what you are", "A sinner who keeps quiet lives longer.", 0, "__return", { flag = "lx_hvhush", fx = { insight = 3 }, tag = "guile" }),
		ch("Try to wash it off", "Temples, alms, kneeling in the rain. Maybe Heaven can change its mind.", 4, "__return", { flag = "lx_hvrepent", tag = "sacrifice" }) },
		{ arc = A, loc = "oracle_shrine_peak" })
	node("hv_chosen", "Heaven's Favoured", "You hear about the young master before you meet him. Lu Tianming, nineteen, from nowhere. He fell off a cliff and landed in a hermit's cave full of manuals. He was poisoned and the poison opened his meridians. Every disaster that should have killed him made him stronger. Heaven loves him. Everyone can see it.\n\nAnd Heaven has shown him your face in a dream.\n\nHe finds you at a river crossing, sword already drawn, with the light behind him the way light always is behind people like him. 'I don't hate you,' he says, sounding surprised by it. 'Heaven says you have to die. I've never known Heaven to be wrong.'", {
		ch("Fight Heaven's Favoured", "Luck runs out. Make his run out here.", -4, "__return", { fight = { name = "Lu Tianming, Heaven's Favoured", realm = 2 }, flag = "lx_hvfavkill", major = true, tag = "courage" }),
		ch("Ask him what Heaven showed him", "He might be the only honest person Heaven has ever spoken to.", 3, "__return", { flag = "lx_hvfavtalk", fx = { insight = 6 }, tag = "knowledge" }),
		ch("Run, and let his luck chase you", "Luck can't follow you everywhere. Can it?", 0, "__return", { flag = "lx_hvfavrun" }) },
		{ arc = A, loc = "riverbend_town" })
	node("hv_gift", "The Lightning That Helps", "Your breakthrough is close, and the sky knows it. The clouds gather gently this time, white and gold, and the lightning that comes down does not burn. It pours into you like warm water, opening every blocked meridian at once, doing in one night what would have taken ten years.\n\nYou understand, as it fills you, that this is how Heaven raises its children: it gives, and the gift has its shape. Every channel it opens, it opens its own way. Take all of it, and you will be strong, and you will be Heaven's, all the way down.", {
		ch("Take all of it", "Ten years in a night. Whatever the price is, it can't be worse than weakness.", 2, "__return", { flag = "lx_hvgift", fx = { qi = 25, insight = 4 }, major = true }),
		ch("Take half, and close your meridians against the rest", "Help is fine. Ownership isn't.", 0, "__return", { flag = "lx_hvhalf", fx = { qi = 10, insight = 6 } }),
		ch("Refuse it, and break through your own way", "Never again under Heaven's hand. Not even its kind hand.", -6, "__return", { flag = "lx_hvrefuse", fx = { hp = -30, insight = 10 }, major = true, tag = "defiance" }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_strike2", "The Second Bolt", "This time you smell it first: hot metal, and rain that isn't coming. The hair stands up along your arms. You have perhaps a breath.\n\nThe first bolt was anger. This one has been aimed. It comes in low and sideways, under the clouds, the way a man throws a knife when he has already missed once and been laughed at. The old pine beside the road takes the edge of it, and is a black stick with a red heart.\n\nIt was a very old pine. It hadn't refused anybody.", {
		ch("Catch it on your blade", "You have been hit by this once. You know how it holds its shoulders.", -3, "__return", { wlFree = true, fight = { name = "The Second Bolt", realm = 4 }, flag = "lx_hvstruck", fx = { insight = 5 } }),
		ch("Get off the road, away from anyone it could miss you and hit", "There's a cart coming, with a family in it.", 4, "__return", { fx = { hp = -20 }, tag = "kindness" }),
		ch("Plant a cutting from the pine", "You find one green twig on the far side. It isn't an apology. It's just what you'd want somebody to do.", 3, "__return", { fx = { insight = 3 } }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_strike3", "Heaven Clears Its Throat", "It doesn't come from the sky at all. It comes up, out of a puddle, on a mild evening, while you are washing a spoon.\n\nYou end up on your back in a ring of steaming mud with the spoon still in your hand. It has a little curl at the end now, like a fern. Overhead there's one small cloud, white, no bigger than a sheep. It has the look of somebody who has been told to do a thing three times and has started to wonder about whoever keeps telling them.\n\nNeither of you moves.", {
		ch("Get up, and finish this", "Once more, then. Properly.", -4, "__return", { wlFree = true, fight = { name = "Heaven's Third Bolt", realm = 5 }, flag = "lx_hvstruck", fx = { insight = 7 } }),
		ch("Ask it whether it wants to keep doing this", "Nobody ever asked it. You can tell by how long it takes to answer.", 2, "__return", { fx = { insight = 6 }, tag = "kindness" }),
		ch("Go on washing up", "You hold its eye the whole time. After a while it goes and rains on somebody's beans.", -1, "__return", { fx = { insight = 3 }, tag = "defiance" }) },
		{ arc = A, loc = "heaven_garden_peak" })
	node("hv_strike", "Lightning From a Clear Sky", "No clouds. No warning. The sky is blue and empty, and then it isn't: a bolt as thick as a tree comes down where you were standing a breath ago, and the ground there is glass.\n\nHeaven does not send dogs or envoys for you any more. You refused it, and Heaven answers refusal the oldest way it knows. It will try again. It will always try again.", {
		ch("Stand still and let it come", "If it wants you, let it look you in the eye.", -3, "__return", { wlFree = true, fight = { name = "Heaven's Lightning", realm = 3 }, flag = "lx_hvstruck", fx = { insight = 4 } }),
		ch("Keep moving", "A target that never stops is hard to hit.", 0, "__return", { fx = { hp = -15 } }),
		ch("Shout back at the sky", "It hears you. It hates that it hears you.", -2, "__return", { fx = { insight = 2 }, tag = "defiance" }) },
		{ arc = A, loc = "heaven_garden_peak" })
end

-- ═════════════════════════════════════════ TRAUMA SCENES (facing it)
local FACE = {
	fire = "You are cooking over a small fire when your hands stop working. Just like that. The smell of smoke, and you are back there, and everyone is screaming, and you can't move.",
	blood = "You wash your hands in a stream, and keep washing them, long after they are clean. You can't stop. The water looks red to you no matter how clear it runs.",
	cage = "Somebody closes a door behind you, an ordinary door in an ordinary inn, and you are on the floor with your back against the wall before you know why.",
	defeat = "A boy in the road challenges you to a friendly spar. A child. Your legs won't move. All you can see is the last time someone stood over you, and how it felt.",
	loss = "You wake up reaching for someone who isn't there, and spend the whole day unable to make yourself leave the room, as if leaving would lose that, too.",
	heaven = "A storm comes over the hills. Just a storm. You spend the whole of it under a cart with your arms over your head, waiting for the bolt with your name on it.",
	dark = "The road goes into a tunnel through the hill. Twenty steps of dark, and light on the other side. You stand at the mouth of it for an hour, sweating, unable to take the first step.",
}
local function buildTrauma()
	for k, T in pairs(M.TRAUMA) do
		node("tr_" .. k, "Old Wound: " .. T[1], FACE[k] .. "\n\nIt has been like this since {why}. It is not getting better on its own.", {
			ch("Face it", "Go back into it, on purpose, and stay there until it stops having power over you. It will hurt.", 6, "__return", { flag = "lx_trface_" .. k, fx = { insight = 5 }, tag = "sacrifice", major = true, wound = k, fight = { name = T[1] } }),          -- part 54: facing it is a fight
			ch("Bury it deeper", "Not today. Maybe not ever.", 0, "__return", { flag = "lx_trbury_" .. k, major = true }),
			ch("Let it make you harder", "If the world is going to wound you, you will stop being the kind of thing that bleeds.", -6, "__return", { flag = "lx_trharden_" .. k, tag = "ruthless", major = true }) },
			{ arc = "Old Wounds", loc = "waystation_inn" })
	end
end

buildNemesis(); buildLove(); buildHeaven(); buildTrauma()

-- ═════════════════════════════════════════ STATE: turn flags into consequences
local function sinOf(G)
	local f = F(G)
	f.sinSeen = type(f.sinSeen) == "table" and f.sinSeen or {}
	local add = 0
	for k, v in pairs(f) do
		if v == true and type(k) == "string" and not f.sinSeen[k] then
			local w = (k:match("^cs_dead_") and 6) or (k:match("^lx_ate_") and 5) or (k:match("^lx_hurt_") and 3) or (k == "cs_usurper" and 15) or (k == "wc_ruin" and 25) or (k == "wc_devoured" and 25)
				or (k == "se_killed" and 15) or (k == "lx_hvdefy" and 4) or (k == "lx_hvhoundwon" and 8) or (k == "lx_hvsurvived" and 10) or (k == "lx_hvbreak" and 10) or (k == "lx_hvdefied" and 20)
				or (k == "lx_hvwear" and 6) or (k == "lx_hvfavkill" and 15) or (k == "lx_hvrefuse" and 20) or (k == "lx_hvgift" and -20) or (k == "lx_hvfavtalk" and -4)
				or (k == "lx_hvrepent" and -6) or (k == "lx_hvbrand" and -10) or (k == "lx_hvoffer" and -15) or (k == "lx_hvkneel" and -40) or (k == "se_helped" and -8) or (k == "wc_dead" and -10)
			if w then f.sinSeen[k] = true; add += w * (f.hard and 2 or 1) end
		end
	end
	f.heavenSin = math.max(0, (f.heavenSin or (f.hard and 20 or 0)) + add)
	return f.heavenSin
end
M.sin = sinOf

function M.process(G)
	local f = F(G)
	local todo = {}
	for k, v in pairs(f) do if v == true and type(k) == "string" and k:match("^lx_") and not k:match("^lx_ate_") and not k:match("^lx_hurt_") and not k:match("^lx_hv") and k ~= "lx_heaven_hound" then table.insert(todo, k) end end
	for _, k in ipairs(todo) do
		local act, key = k:match("^lx_(%a+)_(.+)$")
		act = act or k:sub(4)
		local nl = nemList(G)
		if act == "nmkill" and M.NEM[key] then
			local d = M.NEM[key]; nl[key] = nil; f["nm_done_" .. key] = true
			died(G, d.name, d.cast or ("nem_" .. key))
		elseif act == "nmspare" and nl[key] then nl[key].at = f.lifeN or 0
		elseif act == "nmtalk" and nl[key] then
			if nl[key].n >= 2 then nl[key] = nil; f["nm_done_" .. key] = true; f["nm_peace_" .. key] = true; G._storyNote = { title = "IT'S OVER", text = "Neither of you says sorry. Neither of you needs to. The hunt is over." }
			else nl[key].at = f.lifeN or 0; G._storyNote = { title = "NOT YET", text = "Too much blood, too soon. Words won't end this. Not yet." } end
		elseif act == "nmprice" and nl[key] then nl[key] = nil; f["nm_done_" .. key] = true; M.trauma(G, "defeat", "the day you paid for your life in blood")
		elseif (act == "nmflee" or act == "nmturn") and nl[key] then nl[key].at = f.lifeN or 0
		elseif act == "romup" and M.LOVE[key] then local r = lovers(G); local s = tonumber(r[key]) or 0; r[key] = (s + 1 >= 3) and "partner" or (s + 1)
		elseif act == "romno" and key then lovers(G)[key] = "friend"
		elseif act == "romhurt" and key then lovers(G)[key] = "hurt"; f["cs_" .. key .. "_heartbroken"] = true
		elseif act == "romonly" and key then for p in pairs(lovers(G)) do if p ~= key and lovers(G)[p] == "partner" then lovers(G)[p] = "left" end end; f.haremDone = true; M.trauma(G, "loss", "the day you chose, and watched the others walk away")
		elseif k == "lx_romharem" then f.harem = true; f.haremDone = true
		elseif k == "lx_romnone" then for p in pairs(lovers(G)) do if lovers(G)[p] == "partner" then lovers(G)[p] = "left" end end; f.haremDone = true; M.trauma(G, "loss", "the day you sent everyone you loved away")
		elseif k == "lx_romlie" then f.haremLie = f.lifeN or 0; f.haremDone = true
		elseif k == "lx_rombeg" or k == "lx_romscorn" then
			local sc = f.scorned
			if sc and M.LOVE[sc] then
				lovers(G)[sc] = "left"
				if k == "lx_romscorn" then M.NEM["lover_" .. sc] = M.NEM["lover_" .. sc] or { name = M.LOVE[sc][1], look = "someone who used to love you", cast = sc, strong = 2 }; M.makeNemesis(G, "lover_" .. sc, "You lied to " .. M.LOVE[sc][1] .. " and laughed about it. Love turned inside out is the most patient hate there is.") end
			end
			f.haremLie = nil
		elseif act == "trface" then M.heal(G, key); f.mindStrain = math.max(0, (f.mindStrain or 0) - 20); G._storyNote = { title = "THE WOUND CLOSES", text = "It still hurts. It doesn't own you any more." }
		elseif act == "trbury" then if type(f.trauma) == "table" and f.trauma[key] then f.trauma[key].at = (f.lifeN or 0) + 12 end; f.mindStrain = math.max(0, (f.mindStrain or 0) - 5)
		elseif act == "trharden" then M.heal(G, key); f.hardened = true; G._storyNote = { title = "SOMETHING IN YOU HARDENS", text = "It doesn't hurt any more. Not that, and maybe not much else either. Choices you would never have considered are open to you now." }
		end
		f[k] = nil
	end
	if f.lx_hvblessed and not f.hvBlessN then f.hvBlessN = f.lifeN or 0 end
	for dk, a in pairs(M.AVENGE) do if f["cs_dead_" .. dk] and not f["nm_made_" .. a[1]] then f["nm_made_" .. a[1]] = true; M.makeNemesis(G, a[1], a[2]) end end
	for fl, a in pairs(M.ENEMY) do if f[fl] and not f["nm_made_" .. a[1]] then f["nm_made_" .. a[1]] = true; M.makeNemesis(G, a[1], a[2]) end end
	for k in pairs(M.LOVE) do
		if f["cs_dead_" .. k] and (f["cs_" .. k .. "_friend"] or lovers(G)[k]) and not f["trk_" .. k] then
			f["trk_" .. k] = true
			local t = mtype(G); if not DARK[t or ""] then M.trauma(G, "blood", "you killed " .. M.LOVE[k][1] .. ", who trusted you") end
		end
	end
	if G.path == "hybrid" and not f.trInit then M.trauma(G, "cage", "the years in the cage") end
	f.trInit = true
end

-- ═════════════════════════════════════════ WHAT COMES NEXT (called from go(), after arrivals)
local function special(st) return st.ending or st.crossroads or st.isHub or st.arrival or st.skipDetour or st.returning or st.life or st.cast or st.isVariantNode or st.wander or st.people end
function M.due(G, id, STEPS)
	local st = STEPS[id]
	if type(st) ~= "table" or G.flags.arcReturn then return nil end
	if st.location == "void" or st.location == "real_world" or st.location == "white_room" or st.location == "within" or id == "pregame" then return nil end
	if special(st) or tostring(id):match("^hard_") then return nil end
	local f = F(G)
	f.lifeN = (f.lifeN or 0) + 1
	local N = f.lifeN
	pcall(M.process, G)
	local inArc = st.arcTitle ~= nil
	local h = hash(tostring(id) .. N)
	local sin = sinOf(G)
	local hv = f.hvStage or 0
	if not inArc then
		-- v28 part 31: Heaven judges (Watched, Sinner, Opposer) and acts on it, instead of counting
		local was = f.hvJudge
		f.hvJudge = (f.lx_hvrefuse or f.lx_hvdefied or f.lx_hvbreak) and "Opposer" or sin >= 30 and "Sinner" or sin >= 12 and "Watched" or (f.lx_hvblessed or f.lx_hvgift) and "Blessed" or nil
		if was ~= f.hvJudge and f.hvJudge then G._storyNote = { title = "HEAVEN JUDGES YOU: " .. f.hvJudge:upper(), text = ({ Watched = "The sky has started watching. You feel it on the back of your neck.", Sinner = "Heaven has named you. Luck turns its face from you, and Heaven's Favoured will come.", Opposer = "You refused Heaven's rule. It will not send messengers again. It will send lightning.", Blessed = "Heaven is pleased with you. Heaven will remember that you owe it." })[f.hvJudge] } end
		if hv < 1 and sin >= 12 then f.hvStage = 1; return "hv_note" end
		if hv < 2 and sin >= 30 then f.hvStage = 2; return "hv_sinner" end
		if hv < 3 and sin >= 42 then f.hvStage = 3; return "hv_hound" end
		if hv < 4 and sin >= 55 then f.hvStage = 4; return "hv_chosen" end
		if hv < 5 and sin >= 70 then f.hvStage = 5; return "hv_trib" end
		if hv < 6 and sin >= 90 then f.hvStage = 6; return "hv_war" end
		if not f.hvGiftSeen and (G.majorRealm or 0) >= 3 and sin < 30 then f.hvGiftSeen = true; return "hv_gift" end
		if f.hvJudge == "Opposer" and N >= (f.hvStrikeN or 0) + 40 then          -- part 54: three strikes, each its own scene, and then Heaven has to think of something else
			local n = tonumber(f.hvStrikes) or (f.hvStrikeN and 1 or 0)
			if n < 3 then f.hvStrikeN = N; f.hvStrikes = n + 1; return ({ "hv_strike", "hv_strike2", "hv_strike3" })[n + 1] end
		end
		if not f.hvBless and N >= 30 and sin <= 0 and (G.karma or 0) >= 10 then f.hvBless = true; return "hv_bless" end
		if f.lx_hvblessed and not f.hvLeash and N >= (f.hvBlessN or 0) + 15 then f.hvLeash = true; return "hv_leash" end
	end
	local nl = nemList(G)
	local best, bk
	for k, v in pairs(nl) do if M.NEM[k] and (N - (v.at or 0)) >= 16 and (not best or (v.at or 0) < (best.at or 0)) then best, bk = v, k end end
	if best and h % 3 ~= 1 then
		f.nemNth = NTH[math.min(best.n + 1, 5)]
		f.nemWhy = best.why
		best.at = N
		if best.n >= 3 and not inArc then return "nm_" .. bk .. "_last" end
		if inArc then return "nm_" .. bk .. "_ally" end
		return "nm_" .. bk .. "_road"
	end
	local function people() local ok, pid = pcall(function() return require(RS.XianPeople).pick(G, st, STEPS, inArc, N, h) end); return ok and pid or nil end          -- the recurring cast of the world
	if inArc then
		do local pid = people(); if pid then return pid end end
		if N - (f.exAt or 0) >= 10 then local ok, ex = pcall(function() return require(RS.XianWander).pick(G, st, STEPS) end); if ok and ex then f.exAt = N; return ex end end
		return nil
	end
	if type(f.trauma) == "table" then for k, v in pairs(f.trauma) do if N - (v.at or 0) >= 8 and h % 3 == 0 then v.at = N; f.trWhy = v.why; return "tr_" .. k end end end
	local P = M.partners(G)
	if #P >= 2 and not f.haremDone then return "rm_found_out" end
	if f.haremLie and N - f.haremLie >= 10 and #P >= 1 then f.scorned = P[h % #P + 1]; return "rm_exposed" end
	if N - (f.romAt or 0) >= 9 then
		local r = lovers(G)
		local keys = {}; for k in pairs(M.LOVE) do table.insert(keys, k) end; table.sort(keys)
		for _, k in ipairs(keys) do
			local s = r[k]
			local friend = false; for _, fl in ipairs(M.LOVE[k][2]) do if f[fl] then friend = true end end
			local rid = "rm_" .. k .. "_" .. ((tonumber(s) or 0) + 1)          -- part 52: a meeting you left undecided does not play again a few chapters later
			f.romSeen = type(f.romSeen) == "table" and f.romSeen or {}
			if friend and f.romSeen[rid] and N - f.romSeen[rid] < 60 then friend = false end
			if friend and not dead(G, k) and (s == nil or type(s) == "number") and not (f.haremDone and not f.harem and #P >= 1) then
				f.romAt = N; f.romSeen[rid] = N; return rid
			end
		end
		if f.harem and #P >= 2 and h % 3 == 0 then f.romAt = N; return "rm_table" end
	end
	do local pid = people(); if pid then return pid end end
	if N - (f.exAt or 0) >= 6 then local ok, ex = pcall(function() return require(RS.XianWander).pick(G, st, STEPS) end); if ok and ex then f.exAt = N; return ex end end
	return nil
end

-- text: fill in this life's names, and let old wounds show
function M.text(G, st, t)
	local f = F(G)
	if type(t) ~= "string" or type(st) ~= "table" then return t end
	if rawget(st, "deep") then pcall(function() t = require(RS.XianDeep).text(G, st, t) end) end          -- v28 part 30: sagas remember what you did
	if st.life then
		local P = M.partners(G); local names = {}
		for _, k in ipairs(P) do table.insert(names, M.LOVE[k][1]) end
		local lov = #names > 1 and (table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]) or (names[1] or "the people you love")
		local sc = f.scorned and M.LOVE[f.scorned] and M.LOVE[f.scorned][1] or "One of them"
		local why = (tostring(st.id):match("^tr_") and f.trWhy) or f.nemWhy or f.trWhy or "that day"; why = tostring(why):gsub("[%.%s]+$", "")
		t = t:gsub("{lovers}", function() return lov end):gsub("{scorned}", function() return sc end):gsub("{why}", function() return why end):gsub("{nth}", function() return f.nemNth or "next" end)
	end
	if f.skipLead and st.cast then t = f.skipLead .. NL .. NL .. t; f.skipLead = nil end
	if type(f.trauma) == "table" and next(f.trauma) and not st.life and not st.opening and hash(tostring(st.id)) % 4 == 0 then
		f.trSaid = type(f.trSaid) == "table" and f.trSaid or {}; local N = tonumber(f.lifeN) or 0
		local low = t:lower()
		for k in pairs(f.trauma) do local T = M.TRAUMA[k]; if T then local sd = f.trSaid[k]; if not sd or sd.id == st.id or N - (tonumber(sd.n) or 0) > 400 then for _, w in ipairs(T[2]) do if low:find(w, 1, true) then f.trSaid[k] = { id = st.id, n = N }; return T[3] .. NL .. NL .. t end end end end end          -- part 61: an old wound speaks up now and then, not on every page, and once each
	end
	return t
end

function M.install(STEPS)
	for id, s in pairs(M.STEPS) do STEPS[id] = s end
	local n, e = inject(STEPS)
	local ok, w = pcall(function() return require(RS:WaitForChild("XianWander", 10)).install(STEPS) end)
	if not ok then warn("XianWander: " .. tostring(w)) end
	local pok, pw = pcall(function() return require(RS:WaitForChild("XianPeople", 10)).install(STEPS) end)
	if not pok then warn("XianPeople: " .. tostring(pw)) end
	M.injected = { pers = n, eat = e, wander = ok and w or 0, people = pok and pw or 0 }
	return M.injected
end

return M
