-- XianArcs8 v28 part 29: STRANGE THINGS AND NEW FACES.
-- Four side plots built on one pattern (meet something that should not exist -> bond with it, use it, or kill it -> learn what it
-- really is -> a special ending that changes you): the child who was a world, the old man who may be a saint or nobody, the
-- sovereign sealed under a mountain, the star that fell from Heaven. Plus three new people who live in several stories
-- (Lian Shuang the sword wanderer, Bai Qingyu the river ferryman, Mo Han the exiled demon prince). All of them can be found by
-- wandering (XianWander), by walking past things (skipped instants), or by the road itself.
local M = { STEPS = {}, list = {}, echoes = {} }
local function hash(s) local h = 5381; s = tostring(s); for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 2147483647 end; return h end
local function died(G, name, key)
	G.flags = G.flags or {}
	G.flags.voiceKilled = type(G.flags.voiceKilled) == "table" and G.flags.voiceKilled or {}
	G.flags.voiceKilled[name] = true
	G.flags["cs_dead_" .. key] = true
end
local function dead(G, key) return G.flags and G.flags["cs_dead_" .. key] end
local function f(G, k) return G.flags and G.flags[k] end
local function seed(G) return (G.world and G.world.seed) or (G.flags and G.flags.lifeSeed) or 7 end
local function dark(G) local ok, v = pcall(function() local RS = game:GetService("ReplicatedStorage"); local Mi = require(RS.XianMind); local t = Mi.type(G); return t == "deranged" or t == "vengeful" or t == "hollow" or t == "feral" or Mi.insane(G) end); return ok and v or false end

local function arc(a)
	local first
	for _, n in ipairs(a.nodes) do
		local id = a.id .. "_" .. n[1]
		if n[1] == "start" then id = a.id end
		first = first or id
		local s = { id = id, title = n[2], branchName = n[2], arcTitle = a.title, desc = n.desc or "", logTitle = n[2], logText = n[3], location = n.loc or a.loc, cast = a.id, choices = {}, fx = n.fx, noLoops = true }
		if n.route then s.route = n.route end
		if n[1] == "start" then
			s.logText = "You hear the name in passing, and for a moment you think of going to find them. Then you remember. That story ended."
			s.choices = { { title = "Walk on", desc = "Some roads are closed for good.", karma = 0, leadsTo = "__return", quiet = true } }
		end
		if n.dies then local who, key = n.dies[1], n.dies[2]; s.route = function(G) died(G, who, key); return nil end end
		if n.on then local on = n.on; s.route = function(G) on(G); return nil end end
		for _, c in ipairs(n.choices or {}) do
			local o = c[5] or {}
			local to = c[4] == "end" and "__return" or ((c[4]:find("^cs_") or c[4]:find("^sp_") or c[4]:find("^__")) and c[4] or a.id .. "_" .. c[4])
			if n[1] == "start" then break end
			table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, req = o.req, flag = o.flag, tag = o.tag, fx = o.fx, recap = o.recap, fight = o.fight, gate = o.gate, major = o.major })
		end
		M.STEPS[id] = s
	end
	table.insert(M.list, { id = a.id, who = "any", start = first, prio = a.prio or 1, title = a.title, cast = true, test = function(G) return not dead(G, a.id:sub(4)) and not f(G, a.id .. "_done") end })
end
local function done(id) return function(G) G.flags[id .. "_done"] = true end end

-- ══════════════════════════════════════════════ THE CHILD WHO WAS A WORLD
arc { id = "sp_wc", title = "The Child Who Was a World", loc = "ninefold_ferry_docks", nodes = {
	{ "start", "The Child Who Was a World", "", desc = "A strange child who says she used to be a world.",
		route = function(G) if dead(G, "wc") or f(G, "sp_wc_done") then return nil end if f(G, "wc_bond") then return "sp_wc_memory" end return "sp_wc_meet" end },
	{ "meet", "The Child Who Fell", "She is small, barefoot, and perfectly calm, in clothes woven from a cloth that shimmers like oil on water. Flowers have come up through the mud around her feet, out of season. Dogs won't go near her. Birds can't stay away.\n\n'I fell,' she tells you, as if remarking on the weather. 'From very high. I think I was something else before. Something big.' She considers you seriously. 'You have a kind face. Or a hungry one. I can't tell yet.'",
		choices = {
			{ "Take her with you", "Whatever she is, she shouldn't be alone.", 6, "road", { flag = "wc_bond", recap = "You took in a strange child who said she used to be something big." } },
			{ "Leave her at a temple", "Monks are good with strange children.", 0, "end", { flag = "wc_left", recap = "You left the strange child at a temple." } },
			{ "Kill her", "Whatever she is, this world doesn't need another thing it can't explain. And you are sick of worlds.", -15, "dead", { fight = { name = "The strange child" }, tag = "ruthless" } } } },
	{ "road", "She Asks About Everything", "She walks beside you for weeks and asks about everything. Why the river goes downhill. Why people lock doors. Why the man in the last village hit his dog. She listens to every answer as if she is writing it down somewhere very deep.\n\nShe makes things grow when she is happy. When she is sad, the grass around her goes grey. Once, when bandits stopped you on the road, she looked at them, and they forgot their own names.",
		choices = {
			{ "Teach her kindness", "Show her the best of this world.", 8, "memory", { flag = "wc_kind", recap = "You taught the world-child kindness." } },
			{ "Teach her the world is cruel", "Better she learns it from you than from it.", -6, "memory", { flag = "wc_cruel", recap = "You taught the world-child how cruel this world is." } },
			{ "Teach her nothing, and watch what she becomes", "A child is not a lesson.", 0, "memory", { fx = { insight = 4 } } } } },
	{ "memory", "She Remembers", "She wakes you in the night, shaking. She remembers now.\n\nShe was a world. Mountains and oceans and nine billion lives, two suns, a city of glass. Her own Heaven grew afraid of her people, of what they might become, and ended her, the way you'd snuff a candle. Everything she was folded down into one small seed, and the seed fell here.\n\n'A seed needs soil,' she whispers. 'I can feel it. I could take root. In this world, or in something else.' She looks at you. 'What should I do?'",
		choices = {
			{ "Help her remember her purpose", "Whatever she was meant to be, help her be it.", 4, "purpose", { major = true } },
			{ "Help her forget, and just be a girl", "She deserves a childhood more than a destiny.", 6, "daughter", { major = true } },
			{ "Ask her to help you unmake this world", "This world's Heaven is no better than hers was.", -15, "ruin", { major = true, gate = function(G) return f(G, "wc_cruel") or dark(G) or (G.flags.heavenSin or 0) >= 30 or f(G, "hardened") end } } } },
	{ "purpose", "What a Seed Is For", "'If I take root in this world,' she says, 'I will swallow it. Slowly. Kindly, maybe. In ten thousand years it will be me.' She hugs her knees. 'Or I could take root in a soul. A person big enough to hold a world. Then I would be part of them, and they would be part of me, and neither of us would be alone again.'\n\nShe doesn't say who she means. She doesn't have to.",
		choices = {
			{ "Offer her your soul", "Two worlds, one body.", 10, "merge", { major = true } },
			{ "Plant her in the dead wastes, where nothing lives", "Let her grow a new land where this world has nothing to lose.", 8, "bloom", { major = true } },
			{ "Devour her yourself", "A world's worth of power, in one swallow.", -20, "devour", { major = true, gate = function(G) return dark(G) or f(G, "hardened") or f(G, "wc_cruel") end } } } },
	{ "merge", "Two Worlds, One Body", "It doesn't hurt. It feels like coming home to a house you didn't know you'd always lived in.\n\nShe dissolves into light and the light goes into your chest, and for one long moment you are two things at once: a cultivator on a cold road, and a world with two suns, remembering itself. Then she is inside you, laughing, a voice only you can hear, a sky only you can see when you close your eyes.\n\nHeaven felt that. Somewhere far above, a ledger has been dropped.",
		on = function(G) G.flags.wc_merged = true; G.flags.sp_wc_done = true end,
		choices = { { "Walk on, carrying a world", "You will never be alone again.", 8, "end", { fx = { qi = 40, insight = 12 }, recap = "The world-child took root in your soul. You carry a world inside you now." } } } },
	{ "bloom", "A Land That Was Not There", "You walk her to the edge of the dead wastes, where nothing has grown in a thousand years. She waves goodbye, steps into the dust, and is gone.\n\nThe next morning there are two suns in the sky over the wastes, just for an hour. A month later there is grass. A year later travellers come back with stories of a green country that wasn't on any map, where everything is kind, and the people say a little girl made it.",
		on = function(G) G.flags.wc_bloom = true; G.flags.sp_wc_done = true end,
		choices = { { "Walk on", "Somewhere, she is a world again.", 10, "end", { fx = { harmony = 10, insight = 6 }, recap = "You planted the world-child in the dead wastes, and a new green country grew." } } } },
	{ "daughter", "Just a Girl", "You help her forget. It takes a long time. Some nights she still dreams of two suns and wakes up crying, and you sit with her until she sleeps again.\n\nBut she laughs more. She learns to read, badly, and to fish, well. The flowers still grow when she's happy. She calls you by a name nobody else uses, and you answer to it.",
		on = function(G) G.flags.wc_daughter = true; G.flags.sp_wc_done = true end,
		choices = { { "Walk on, with a child beside you", "Whatever she was, she's yours now.", 8, "end", { fx = { harmony = 8 }, recap = "You raised the world-child as your own, and let her forget what she was." } } } },
	{ "ruin", "The First City Falls", "You point at a city on the horizon and say a word you shouldn't, and she looks at it the way she looked at the bandits.\n\nThe city forgets it exists. The walls stop knowing they are walls. The river forgets where it was going. By morning there is a smooth grey plain where a hundred thousand people used to live, and she is crying, and she doesn't know why.\n\nEvery bell in the empire rings at once. Heaven is coming.",
		on = function(G) G.flags.wc_ruin = true end,
		choices = {
			{ "Keep going", "One city at a time, until there is nothing left for Heaven to rule.", -20, "end", { flag = "wc_ruin_more", fx = { qi = 30 }, recap = "You and the world-child unmade a city. Heaven is coming for you both." } },
			{ "Stop, and hold her while she cries", "Maybe it isn't too late to be something else.", 6, "purpose", { recap = "You stopped the world-child after the first city fell." } } } },
	{ "devour", "You Ate a World", "She doesn't struggle. That is the worst part. She just looks at you, surprised, the way she looked at the man who hit his dog, and then she is gone and there is a world in your stomach, burning.\n\nYou are stronger than anyone alive. The sky turns black over you and stays that way for a week.",
		on = function(G) G.flags.wc_devoured = true; G.flags.sp_wc_done = true; G.flags.cs_dead_wc = true end,
		choices = { { "Walk on", "Nothing will ever taste like that again.", -20, "end", { fx = { qi = 60, insight = 5, hp = -30 }, recap = "You devoured the world-child." } } } },
	{ "dead", "A Seed Crushed", "She dies quietly. The flowers around her feet die with her. And then, absurdly, a single shaft of warm golden light comes down from a clear sky and rests on you, like a hand on your shoulder. Heaven is pleased with you.\n\nYou find you don't feel very pleased with yourself.",
		dies = { "The strange child", "wc" },
		choices = { { "Walk on", "Heaven sends its thanks.", -10, "end", { flag = "wc_dead", fx = { qi = 15 }, recap = "You killed the child who fell out of a world, and Heaven was pleased." } } } },
} }

-- ══════════════════════════════════════════════ THE OLD MAN WITH THE TEA STALL
-- He is either a saint who has hidden for three hundred years, or a lonely old man who tells lies so people will sit with him.
-- The two roads read the same. Only your choices find out which.
local TEA = "There is always an old man with a tea stall where you least expect one: a cave, a crossroads, a mountain pass in a snowstorm. This one has a cracked pot, three chipped cups and a stool for a guest. He pours before you've sat down.\n\n'Sit,' he says. 'You look like someone carrying something heavy. Tea doesn't make it lighter. It makes you stronger.' His hands are thin and spotted and absolutely steady. The steam rising off the cups doesn't move in the wind."
local function omOpts(sfx, robRealm)
	return {
		{ "Serve him tea for a month", "Sweep his floor, wash his cups, carry his water. See what he is.", 4, sfx .. "teach" },
		{ "Rob him", "An old man alone with a cash box.", -8, sfx .. "robbed", { fight = { name = "The old man with the tea stall", realm = robRealm }, tag = "ruthless" } },
		{ "Drink, thank him, and go", "A cup of tea is a cup of tea.", 0, "end", { fx = { qi = 3 } } } }
end
arc { id = "sp_om", title = "The Old Man with the Tea Stall", loc = "northern_road", nodes = {
	{ "start", "The Old Man with the Tea Stall", "", desc = "An old man with a tea stall. A saint in hiding, or nobody at all.",
		route = function(G) if dead(G, "om") or f(G, "sp_om_done") then return nil end; G.flags.om_master = hash(seed(G) .. "om") % 3 ~= 0; return G.flags.om_master and "sp_om_mtea" or "sp_om_ftea" end },
	{ "mtea", "An Old Man and His Tea", TEA, choices = omOpts("m", 5) },
	{ "ftea", "An Old Man and His Tea", TEA, choices = omOpts("f", -3) },
	{ "mteach", "The Sweeping Lesson", "For a month you sweep and wash and carry. He criticises everything. Your sweeping is noisy. Your water is clumsy. Your breathing is an insult.\n\nOn the last day he takes the broom from you and sweeps once, and every leaf in the valley lifts off the ground and settles in a neat pile, and the mountain across the valley gets a thin line down its face that wasn't there before.\n\n'Three hundred years I've hidden from Heaven,' he says. 'You can stay and learn, or go and tell everyone. Heaven listens to gossip.'",
		choices = {
			{ "Become his disciple", "Three hundred years of hiding. Imagine what he knows.", 6, "end", { flag = "om_disciple", fx = { mastery = 8, insight = 6 }, recap = "The old man with the tea stall was a sword saint in hiding. You became his disciple." } },
			{ "Ask why he hides from Heaven", "What did a saint do to make the sky hate him?", 2, "end", { fx = { insight = 8 }, flag = "om_heaven_secret", recap = "The old saint told you why Heaven hunts people like him." } },
			{ "Sell his location to Heaven's envoys", "Heaven pays for hidden things.", -15, "end", { flag = "om_sold", fx = { stones = 25 }, recap = "You sold the hidden saint to Heaven." } } } },
	{ "fteach", "The Lonely Old Man", "For a month you sweep and wash and carry, waiting for him to reveal his secret. He doesn't have one. He tells you stories about wars he fought in and masters he defeated, and by the second week you realise the wars were a hundred years apart and the masters are characters from opera.\n\nOn the last day he admits it, staring into his cup. 'I'm nobody. But people sit with me if they think I might be somebody.'",
		choices = {
			{ "Keep him company anyway", "Nobody should drink tea alone.", 8, "end", { flag = "om_friend", fx = { harmony = 8 }, recap = "The old man with the tea stall was nobody. You stayed and drank with him anyway." } },
			{ "Take him somewhere with people", "A village needs a storyteller.", 6, "end", { flag = "om_village", fx = { harmony = 5, insight = 2 }, recap = "You took the lonely old man to a village that needed a storyteller." } },
			{ "Tell everyone he's a fraud", "A month of your life, wasted.", -6, "end", { recap = "You exposed the lonely old man as a fraud." } } } },
	{ "mrobbed", "He Let You Win", "You knock him flat, or you think you do. He lies in the snow laughing, and the cash box is in your hands, and you have the cold feeling that he could have killed you a hundred times while you were swinging.\n\n'Keep it,' he says. 'You'll need it more than me. Come back when you want to learn how you lost.'",
		choices = {
			{ "Come back and kneel", "Some lessons are worth a lot of pride.", 4, "mteach" },
			{ "Run with the money", "Don't look back.", -4, "end", { fx = { stones = 10 }, flag = "om_robbed" } } } },
	{ "frobbed", "Six Coppers", "It isn't a fight. He goes down the first time you touch him, like a dry stick, and lies there in the snow wheezing. His cash box has six coppers in it.\n\nYou stand there with six coppers in your hand and an old man at your feet who is crying, very quietly, so as not to bother you.",
		choices = {
			{ "Help him up and give it back", "What did you think you were doing?", 4, "end", { recap = "You robbed a helpless old man, and gave it back." } },
			{ "Walk away", "Six coppers is six coppers.", -8, "end", { flag = "om_robbed", recap = "You robbed a helpless old man of six coppers." } } } },
} }

-- ══════════════════════════════════════════════ THE COFFIN UNDER THE MOUNTAIN
arc { id = "sp_sc", title = "The Coffin Under the Mountain", loc = "bone_prison_shaft", nodes = {
	{ "start", "The Coffin Under the Mountain", "", desc = "A sovereign sealed under a mountain who wants out, and wants a body.",
		route = function(G) if dead(G, "sc") or f(G, "sp_sc_done") then return nil end; if f(G, "sc_teacher") then return "sp_sc_secret" end; return "sp_sc_meet" end },
	{ "meet", "The Voice in the Coffin", "Under the mountain, at the bottom of a shaft lined with ten thousand bones, there is a coffin of black jade bound with chains as thick as your waist. Every link is carved with seals. Most of the seals have cracked.\n\n'Ah,' says the voice inside, warm and amused. 'A visitor. Ten thousand years and not a single visitor. I am Gu Xuan, once Sovereign of the Nine Halls. Help me, little cultivator, and there is nothing in this world I can't teach you.'",
		choices = {
			{ "Break the chains", "A sovereign's gratitude is worth a lot.", -2, "deal", { tag = "guile" } },
			{ "Offer him a home in your mind instead", "Teach me from in here. Your body stays sealed.", 2, "teacher", { tag = "knowledge" } },
			{ "Burn the coffin", "Nobody gets sealed for ten thousand years for being nice.", 4, "burned", { fight = { name = "Sovereign Gu Xuan's sealed spirit", realm = 3 } } } } },
	{ "deal", "The Price of a Body", "'Not all the chains,' Gu Xuan says hastily. 'Gods, no. Just enough. Here's my offer: lend me your body one night a month. Only one. In return I will make you the strongest cultivator in a thousand li.'\n\nIt is a very good offer. That is what worries you.",
		choices = {
			{ "Accept", "One night a month. What could he do in one night?", -6, "end", { flag = "sc_host", fx = { qi = 30, mastery = 4 }, recap = "You lent your body to Sovereign Gu Xuan one night a month, for power." } },
			{ "Refuse, and seal him tighter", "Some offers are bait.", 6, "end", { flag = "sc_resealed", fx = { insight = 5 }, recap = "You refused the sovereign's bargain and sealed him tighter." } } } },
	{ "teacher", "A Teacher in Your Head", "He moves in like a lodger: grumbling about the furniture, criticising your posture, interrupting your meditation with lectures. He is also, without question, the greatest teacher you will ever have. In a month he fixes three flaws in your foundation that you didn't know you had.",
		on = function(G) G.flags.sc_teacher = true end,
		choices = { { "Keep learning", "Whatever he was, he's useful.", 2, "end", { fx = { insight = 8, mastery = 3 }, recap = "Sovereign Gu Xuan lives in your head now, as your teacher." } } } },
	{ "secret", "Why He Was Sealed", "One night Gu Xuan is quiet for a long time. Then he tells you. He was sealed for eating his disciples. Three hundred of them. 'They were going to be eaten by something,' he says. 'Heaven, sickness, old age. I simply... got there first.'\n\nYou realise you are, technically, his three hundred and first.",
		choices = {
			{ "Keep learning, but carefully", "A teacher is a teacher.", -2, "end", { flag = "sc_wary", fx = { insight = 6 }, done = true, recap = "You learned why the sovereign was sealed, and kept learning anyway." } },
			{ "Seal him out of your mind", "It will cost you what he taught you. It will cost you your life if you don't.", 6, "end", { flag = "sc_resealed", fx = { insight = -4, qi = -10 }, recap = "You tore Sovereign Gu Xuan out of your mind." } },
			{ "Ask him to teach you how he did it", "Three hundred disciples' worth of power.", -15, "end", { flag = "sc_eater", fx = { qi = 25 }, gate = function(G) return dark(G) or f(G, "hardened") end, recap = "You asked the sovereign to teach you how to eat cultivators." } } } },
	{ "burned", "Jade Ash", "The coffin burns like dry wood, which jade should not do. Something inside it screams for a long time, and then laughs, and then stops.\n\nThe bones on the walls crumble one by one, as if relieved.",
		dies = { "Sovereign Gu Xuan", "sc" },
		choices = { { "Climb back up into the light", "Ten thousand years was long enough.", 6, "end", { fx = { insight = 6, harmony = 4 }, recap = "You burned the coffin of Sovereign Gu Xuan." } } } },
} }

-- ══════════════════════════════════════════════ THE STAR THAT FELL
arc { id = "sp_se", title = "The Star That Fell", loc = "star_nest_peak", nodes = {
	{ "start", "The Star That Fell", "", desc = "A wounded envoy of the Heavens who fell, and doesn't want to go back.",
		route = function(G) if dead(G, "se") or f(G, "se_killed") or f(G, "sp_se_done") then return nil end; return "sp_se_hide" end },
	{ "hide", "Hiding a Star", "Her name is Shu Yao, and she is the Fourth Envoy of the Western Hall of Heaven, and she is hiding in your woodshed eating your rice with her fingers. Her wings are healing crooked. Light leaks out of her when she sneezes.\n\n'I asked a question,' she says. 'In the hall. I asked why we ended a world that had done nothing wrong. A small world. With two suns.' She looks at her hands. 'They don't like questions up there.'",
		choices = {
			{ "Keep hiding her", "Anyone who asks Heaven questions is your kind of person.", 6, "truth", { flag = "se_helped" } },
			{ "Hand her over to Heaven", "Heaven pays well, and forgets nothing.", -6, "end", { flag = "se_betrayed", fx = { qi = 15 }, recap = "You handed the fallen envoy Shu Yao back to Heaven. Heaven was grateful." } },
			{ "Kill her for her light", "A star's heart is worth a hundred years of cultivation.", -15, "dead", { fight = { name = "Shu Yao, the fallen envoy", realm = 2 } } } } },
	{ "truth", "How Heaven Works", "When she trusts you she tells you how Heaven works. It is not one will. It is a hall of a thousand judges and ten thousand clerks, keeping a ledger of every soul. Obedience is written as merit. Defiance is written as sin. Enough sin and the ledger sends lightning, or hounds, or envoys like her.\n\n'And it is afraid,' she says. 'Of anyone who might stop needing it. That is the only real sin, up there.'",
		choices = {
			{ "Ask her to change your page in the ledger", "She knows the clerks.", 0, "end", { flag = "se_ledger", fx = { insight = 6 }, done = true, recap = "Shu Yao changed your page in Heaven's ledger." } },
			{ "Help her go back and ask her question again, louder", "Some questions should be asked until someone answers.", 8, "end", { flag = "se_rebel", fx = { insight = 8 }, recap = "You helped Shu Yao go back to Heaven to ask her question again." } },
			{ "Ask her to stay here, mortal", "Heaven doesn't deserve her.", 4, "end", { flag = "se_stayed", fx = { harmony = 6 }, recap = "Shu Yao gave up Heaven and stayed in the mortal world." } } } },
	{ "dead", "Starlight in a Jar", "Her light doesn't go out when she dies. It pours out of her like water and you catch it in a jar, and it glows on your shelf for the rest of your life. Some nights you think you can hear it asking a question.",
		dies = { "Shu Yao", "se" },
		choices = { { "Drink the starlight", "That is what you killed her for.", -10, "end", { flag = "se_killed", fx = { qi = 25, insight = 4 }, recap = "You killed the fallen envoy Shu Yao and drank her light." } } } },
} }

-- ══════════════════════════════════════════════ LIAN SHUANG, sword wanderer of the Clear Wind Pavilion
arc { id = "cs_lian", title = "The Sword in the Snow", loc = "ninth_stair_peak", nodes = {
	{ "start", "The Sword in the Snow", "", desc = "A swordswoman who wanders the cold peaks looking for an opponent worth her blade.",
		route = function(G) if dead(G, "lian") then return nil end; if G.path == "demon" then return "cs_lian_hunt" elseif G.path == "human" then return "cs_lian_rival" end; return "cs_lian_snow" end },
	{ "snow", "A Duel at the Ninth Stair", "There is a woman sitting cross-legged in the snow at the top of the Ninth Stair with a sword across her knees, and she has been sitting there, the porters say, for nine days. Waiting for someone worth fighting.\n\nShe opens her eyes as you reach the top. 'Lian Shuang,' she says. 'Of the Clear Wind Pavilion. You climbed all nine thousand steps without stopping. Draw.'",
		choices = {
			{ "Fight her honestly", "Win or lose, do it properly.", 4, "after", { fight = { name = "Lian Shuang, sword wanderer", realm = 1 }, flag = "cs_lian_friend", recap = "You fought Lian Shuang honestly in the snow at the Ninth Stair." } },
			{ "Fight dirty", "Snow in the eyes. A kick to the knee. Winning is winning.", -6, "end", { fight = { name = "Lian Shuang, sword wanderer", realm = 1 }, flag = "cs_lian_scorn", recap = "You beat Lian Shuang with dirty tricks. She will never forget it." } },
			{ "Bow and refuse", "Nine days in the snow. She needs soup, not a duel.", 2, "end", { flag = "cs_lian_soup", fx = { harmony = 2 } } } } },
	{ "hunt", "The Demon-Hunter", "The Clear Wind Pavilion sends one sword to every false god. This one is a woman in white with snow in her hair, and she walks into your catacomb alone.\n\n'Lian Shuang,' she says. 'I've come to kill a demon that calls itself a god. Show me which one you are.'",
		choices = {
			{ "Fight her", "A god defends its temple.", -2, "after", { fight = { name = "Lian Shuang, demon-hunter", realm = 2 } } },
			{ "Show her your worshippers, and what you've done for them", "Let her judge with her eyes, not her orders.", 6, "after", { flag = "cs_lian_friend", gate = function(G) return (G.karma or 0) >= 0 end, recap = "You showed the demon-hunter Lian Shuang what you really are, and she sheathed her sword." } },
			{ "Kill her before she draws", "She came alone. Her mistake.", -12, "dead", { fight = { name = "Lian Shuang, demon-hunter", realm = 2 } } } } },
	{ "rival", "The Pavilion's Champion", "The Clear Wind Pavilion sends its champion to test the Azure Bell's disciples, and the elders, terrified, send you, because they think you'll lose and nobody important will be embarrassed.\n\nShe is called Lian Shuang. She looks at you, then at your elders, and frowns. 'They sent you to lose,' she says. 'Don't.'",
		choices = {
			{ "Fight to win", "For once, prove them wrong.", 4, "after", { fight = { name = "Lian Shuang, the Pavilion's champion", realm = 1 }, flag = "cs_lian_friend" } },
			{ "Humiliate her in front of everyone", "Make it a story they tell for years.", -6, "end", { fight = { name = "Lian Shuang, the Pavilion's champion", realm = 1 }, flag = "cs_lian_scorn" } },
			{ "Lose on purpose, like they want", "Keep your head down.", -2, "end", { fx = { mastery = 1 } } } } },
	{ "after", "Sheaths in the Snow", "Afterwards she sits beside you, bleeding a little, smiling for the first time. 'Most people fight to win,' Lian Shuang says. 'You fought to find out. That's rarer.'\n\nShe says she will wander the cold peaks for another year, looking for her master's killer. She does not say that the killer was her. You will find that out later, if she ever trusts you enough.",
		choices = {
			{ "Wander with her for a while", "Two swords on one road.", 4, "end", { flag = "cs_lian_friend", fx = { mastery = 3 }, recap = "You wandered the cold peaks for a while with Lian Shuang." } },
			{ "Part as rivals", "Next time, you'll win.", 0, "end", { flag = "cs_lian_rival", fx = { mastery = 2 } } },
			{ "Kill her while she's wounded", "She'd do it to you. Probably.", -15, "dead", { fight = { name = "Lian Shuang, wounded", realm = 0 } } } } },
	{ "dead", "Red on White", "She falls in the snow, and the snow keeps falling on her, as if trying to bury the thing quickly.\n\nSomewhere on a peak far to the north, nine swordsmen in white feel one of their bells crack.",
		dies = { "Lian Shuang", "lian" },
		choices = { { "Walk down the mountain", "Every step is nine thousand steps.", -6, "end", { recap = "You killed Lian Shuang of the Clear Wind Pavilion." } } } },
} }

-- ══════════════════════════════════════════════ BAI QINGYU, the ferryman of the Ninefold River
arc { id = "cs_qing", title = "The Ferryman Who Drowned", loc = "ninefold_ferry_docks", nodes = {
	{ "start", "The Ferryman Who Drowned", "", desc = "A ferryman who drowned three hundred years ago and never got off the river.",
		route = function(G) if dead(G, "qing") then return nil end; if G.path == "beast" and not require(game:GetService("ReplicatedStorage"):WaitForChild("XianKin")).of(G) then return "cs_qing_drowning" end; return "cs_qing_ferry" end },
	{ "ferry", "A Story for a Fare", "The ferry across the Ninefold River costs one story. The ferryman is young, pale, with wet hair that never dries, and he poles the boat without ever looking at the water.\n\n'Bai Qingyu,' he says. 'Tell me something true, and I'll take you across. Tell me a lie, and I'll take you across anyway, but I'll know.'",
		choices = {
			{ "Tell him the truest thing you know", "Where you came from. What you lost.", 4, "river", { flag = "cs_qing_friend", recap = "You paid the ferryman Bai Qingyu with the truest story you know." } },
			{ "Tell him a lie and see if he notices", "Everyone says they can tell.", -2, "river", { flag = "cs_qing_lied" } },
			{ "Bind him with a talisman, so the river spirit serves you", "A river spirit at your command.", -10, "curse", { tag = "control" } } } },
	{ "drowning", "Pulled from the River", "The current takes you in the shallows, which shouldn't be possible, and drags you down into green dark. You can't tell which way is up. Your paws stop working.\n\nThen a hand closes on your scruff and hauls you out, and you are lying on the bottom of a boat, coughing water, and a pale young man is looking down at you. 'Wolves,' says Bai Qingyu, 'should not swim in my river.' He doesn't sound angry. He sounds lonely.",
		choices = {
			{ "Stay on the boat with him", "He saved your life.", 4, "river", { flag = "cs_qing_friend" } },
			{ "Bite him and jump", "Nobody grabs you by the scruff.", -4, "end", { fx = { hp = -10 } } } } },
	{ "river", "What the River Keeps", "He shows you what the river keeps: every face that ever looked into it, drifting like leaves under the surface. Three hundred years of faces. One of them is his own, a drowned boy, from before the river took him and made him its ferryman.\n\n'There's a man upriver,' he says, 'who dumps people in the water. Debtors. The fox in the Night Market sends them. I take them across, after. Every one.'",
		choices = {
			{ "Help him stop the man upriver", "No more faces in the river.", 6, "end", { flag = "cs_qing_friend", fx = { harmony = 4 }, recap = "You helped Bai Qingyu stop the man who drowned the Night Market's debtors." } },
			{ "Go and ask Lady Mei about it", "The fox sends them. Ask the fox.", 0, "cs_mei" },
			{ "Thank him for the crossing and go", "The river's business is the river's.", 0, "end" } } },
	{ "curse", "The River's Curse", "The talisman takes. For an hour, the river spirit is yours, and the river obeys you, and it is wonderful.\n\nThen Bai Qingyu looks at you, bound, and says quietly, 'Three hundred years, and you're the first person I ever hated.' The talisman burns to ash in your hand. Every river from here to the sea now knows your face.",
		choices = {
			{ "Fight him on his own river", "End it before it starts.", -10, "dead", { fight = { name = "Bai Qingyu, river spirit", realm = 2 } } },
			{ "Run, and stay away from water", "For the rest of your life.", -2, "end", { flag = "cs_qing_cursed", recap = "Every river knows your face now. Bai Qingyu cursed you." } } } },
	{ "dead", "The Ferry Drifts", "The ferry drifts empty down the Ninefold River, and nobody poles it, and the faces under the water all turn to watch you as you climb out onto the bank.",
		dies = { "Bai Qingyu", "qing" },
		choices = { { "Walk away from the river", "Never look into water again.", -6, "end", { recap = "You killed Bai Qingyu, the ferryman who drowned." } } } },
} }

-- ══════════════════════════════════════════════ MO HAN, the exiled demon prince
arc { id = "cs_mo", title = "The Exiled Prince", loc = "hungry_keep_war", nodes = {
	{ "start", "The Exiled Prince", "", desc = "A demon prince exiled by his brother, who laughs at everything, including his own death.",
		route = function(G) if dead(G, "mo") then return nil end; if G.path == "demon" then return "cs_mo_envoy" end; return "cs_mo_wall" end },
	{ "wall", "Bread Over the Wall", "The Exiled Prince of the Hungry Keep throws bread over his own walls to the children of the army besieging him. His brother's army. 'They're hungry,' says Mo Han, shrugging, when you ask. 'I'm hungry too. But I'm a prince. I'm used to disappointment.'\n\nHe offers you some bread. Then tea. Then, by the end of the evening, a job.",
		choices = {
			{ "Take his job: get him out of here alive", "A prince who feeds the enemy's children is worth saving.", 6, "brother", { flag = "cs_mo_friend", recap = "You took a job from Mo Han, the exiled prince of the Hungry Keep." } },
			{ "Sell him to his brother", "The besiegers will pay a fortune for him.", -10, "end", { flag = "cs_mo_sold", fx = { stones = 20 }, recap = "You sold the exiled prince Mo Han to his brother." } },
			{ "Kill him and take his signet", "A dead prince's ring opens many doors.", -12, "dead", { fight = { name = "Mo Han, the exiled prince", realm = 1 } } } } },
	{ "envoy", "A Prince Begs Sanctuary", "A demon in a ragged prince's coat comes down your catacomb steps with his hands up and a peach in each. 'Mo Han,' he says. 'Exiled. Hunted. Down to my last two peaches. I've heard your cult takes in strays. I'm the strayest thing you'll ever see.'",
		choices = {
			{ "Shelter him", "Strays are welcome here.", 6, "brother", { flag = "cs_mo_friend", recap = "You gave sanctuary to Mo Han, the exiled demon prince." } },
			{ "Make him swear to your cult first", "Nothing is free. Not even sanctuary.", -2, "brother", { flag = "cs_mo_sworn" } },
			{ "Hand him to his brother", "One less complication.", -8, "end", { flag = "cs_mo_sold", fx = { stones = 15 } } } } },
	{ "brother", "The Brother at the Gate", "His brother comes in person: Mo Jun, the new Demon King, in black armour, with ten thousand soldiers behind him and a reasonable offer in front of him. 'Hand him over,' Mo Jun says, 'and I'll leave. Keep him, and I'll burn everything you love. Not out of hate. Out of tidiness.'",
		choices = {
			{ "Help Mo Han take back his crown", "Ten thousand soldiers. A long war.", 4, "end", { flag = "cs_mo_crown", fight = { name = "Mo Jun, the Demon King", realm = 4 }, major = true, recap = "You helped Mo Han take back the Demon King's crown from his brother." } },
			{ "Broker peace between the brothers", "Two princes. One kingdom. Enough land for both.", 8, "end", { flag = "cs_mo_peace", gate = function(G) return (G.flags and G.flags.cs_mo_friend) end, fx = { harmony = 6, insight = 4 }, major = true, recap = "You made peace between the exiled prince and the Demon King." } },
			{ "Hand Mo Han over after all", "Tidiness has its appeal.", -12, "end", { flag = "cs_mo_sold", major = true, recap = "You handed Mo Han over to the brother who exiled him." } } } },
	{ "dead", "The Laughing Prince Stops", "He laughs once more, as he falls, as if at a joke only he can hear. Then he stops. His signet ring is warm in your hand.\n\nSomewhere in a ruined keep, a ragged court of loyal demons stops laughing too.",
		dies = { "Mo Han", "mo" },
		choices = { { "Take the ring and go", "It opens many doors.", -6, "end", { fx = { stones = 10 }, recap = "You killed the exiled prince Mo Han." } } } },
} }

-- small fix: choices that should mark a whole story finished
for _, s in pairs(M.STEPS) do for _, c in ipairs(s.choices) do if c.done then c.done = nil end end end
return M
