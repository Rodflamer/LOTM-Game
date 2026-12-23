-- XianPeople v28 part 29: THE PEOPLE OF THE ROAD. A recurring cast who are nobody's main story and keep turning up in all of them:
-- merchants, healers, rivals, thieves, bounty hunters, mentors in disguise. You meet one once; after that they remember you.
-- Friends come back to help (inside great arcs too, fighting at your side); enemies come back to get in your way, or join whoever
-- you are fighting. A third meeting brings a reckoning: sworn bond, or a final fight. Their strength is never shown: some of the
-- shabbiest ones are the most dangerous people you will ever meet.
-- State: G.flags.pp[key] = { rel = "friend"|"enemy"|"neutral", n = meetings, at = lifeN }. Choice flags pq_<act>_<key>.
local RS = game:GetService("ReplicatedStorage")
local M = { STEPS = {}, LIST = {} }
local NL = "\n"
local function F(G) G.flags = G.flags or {}; return G.flags end
local function soul() local ok, s = pcall(function() return require(RS.XianSoul) end); return ok and s or nil end
local function ch(t, d, k, o) local c = { title = t, desc = d, karma = k, leadsTo = "__return" }; for kk, v in pairs(o or {}) do c[kk] = v end; return c end
local function node(id, title, text, choices, loc, arc)
	M.STEPS[id] = { id = id, title = title, branchName = title, logTitle = title, logText = text, desc = "", location = loc, choices = choices, noInstants = true, noLoops = true, bespoke = true, tenDone = true, people = true, arcTitle = arc }
end
local function eatGate(G) local s = soul(); return s and s.eatGate and s.eatGate(G) or false end
local function darkGate(G) local s = soul(); return (s and s.eatGate and s.eatGate(G)) or (G.karma or 0) <= -40 end

-- { key, name, role, region, home location, look, meet, friend-again, enemy-again, hook = storyline id, gift = fx, avenger = who comes if you kill them }
M.PEOPLE = {
	{ "lan", "Lan the Pill Seller", "merchant", "town", "spirit_market_town", "a plump woman with a tray of pills on a strap round her neck, every pill a different colour",
		"'Pills! Pills for qi, pills for luck, pills for a broken heart!' Lan grabs your sleeve. 'You look like a cultivator with no money and big dreams. My favourite kind of customer. I give credit. I also never forget who owes me.'",
		"Lan spots you across the street and waves a pill over her head like a flag. 'My best customer! I saved you something. Don't ask where I got it.'",
		"Lan sees you and her smile goes thin. 'You,' she says. 'Half the pill sellers in the province have your face on a slip behind the counter. Nobody sells to you now. Not unless you pay triple.'",
		hook = "lx_rich_offer", gift = { qi = 8 } },
	{ "bo", "Old Bo the Bone Carver", "merchant", "ruin", "glass_tower_archive", "a stooped old man carving tiny figures out of beast bones, very slowly, with a knife too sharp for the work",
		"Old Bo carves charms out of beast bone and sells them for nearly nothing. When you pick one up, it is warm. 'That one's a ward,' he says. 'Against a thing that hasn't found you yet.' His knife never stops moving.",
		"Old Bo is waiting by the road with a new charm already carved. Your face, in bone. 'Thought you'd need it,' he says. 'Don't ask how I knew.'",
		"Old Bo doesn't look up as you pass. 'I carved your death once,' he says mildly. 'I keep it in my pocket. One day I'll sell it to someone.'",
		hook = "re_grave_stone", gift = { insight = 4 } },
	{ "qiao", "Qiao of the Hundred Pockets", "rogue", "road", "caravan_road", "a grinning young woman in a coat sewn with a hundred pockets, all of them clinking",
		"'Buying or selling?' Qiao asks, falling into step beside you as if you'd been travelling together for years. 'I have a hundred pockets. Ninety-nine of them are honest.' She does not say which one isn't.",
		"Qiao drops out of a tree onto the road in front of you. 'Partner! I've got a job. Very safe. Mostly legal. Split it with me?'",
		"Your purse is lighter. You know exactly who did it, and somewhere up the road you hear Qiao laughing.",
		hook = "nv_keeper_shop", gift = { stones = 6 } },
	{ "yanyan", "Yan Yan the Courier", "informant", "road", "northern_road", "a skinny girl on a skinnier horse, with a satchel of letters bigger than she is",
		"Yan Yan carries letters for anyone who pays, and reads every one of them. 'Not on purpose,' she says. 'They just fall open. You'd be amazed what people write down.' She looks you over. 'Want to know what they're writing about you?'",
		"Yan Yan gallops up waving a letter. 'This one's about you. I didn't read it.' She has clearly read it. 'You'll want to know who sent it.'",
		"A letter reaches you that was never meant for you: your route, your habits, your weak side. Yan Yan's handwriting is on the envelope. She sold you.",
		hook = "cs_sparrow", gift = { insight = 5 } },
	{ "duan", "Duan Wuji the Sword Idiot", "rival", "peak", "ninth_stair_peak", "a young man with nine swords on his back and absolutely no sense of danger",
		"'You! You look strong! Fight me!' Duan Wuji has nine swords on his back and has lost a hundred and twelve duels. He keeps count. He seems proud of it. 'Every loss is a lesson. I'm very well educated.'",
		"Duan Wuji is waiting at the crossroads, practising cuts on falling leaves. 'Rematch!' he shouts. 'I've learned three new things! Two of them are about you!'",
		"Duan Wuji blocks the road, and for the first time there is no grin on his face. 'You won dirty,' he says. 'I'll learn that too, if I have to.'",
		hook = "cs_lian", gift = { mastery = 3 }, strong = 1 },
	{ "ruoxi", "Ruo Xi of the Clear Spring", "healer", "wild", "elder_grove_forest", "a calm young woman with herb-stained fingers and a doctor's satchel older than she is",
		"Ruo Xi treats the poor for free and the rich for triple. She looks at you once and tells you three things wrong with your meridians that nobody else ever noticed. 'Sit,' she says. 'Needles. It'll hurt.'",
		"Ruo Xi finds you before you find her, already unpacking her needles. 'You've been fighting again,' she says. 'Sit. Don't argue.'",
		"Ruo Xi sees you and closes her satchel. 'I heal everyone,' she says quietly. 'Everyone but the people who make more work for me. Go away.'",
		hook = "cs_gu", gift = { hp = 30 } },
	{ "heng", "Brother Heng, the Wandering Monk", "mentor", "peak", "oracle_shrine_peak", "a barefoot monk with a begging bowl, a cheerful face and feet that never seem to get dirty",
		"Brother Heng asks for a bowl of rice and gives you a riddle in return. You can't answer it. He laughs, eats the rice, and walks off over a stream without getting his feet wet.",
		"Brother Heng is sitting on a milestone, waiting. 'Have you answered my riddle yet?' he asks. You haven't. He gives you another one anyway, and somehow it helps.",
		"Brother Heng is in the road, his bowl upside down. 'I don't fight,' he says. 'But I will stand here. Go around me, if you can.'",
		hook = "sp_om", gift = { insight = 6 } },
	{ "shuang", "Shuang Er the Little Thief", "rogue", "town", "gambling_den_town", "a street child of ten or so with fast hands, a missing front tooth and a tiny knife",
		"A child bumps into you, apologises sweetly, and is gone. So is your purse. You catch her two streets later, and she looks up at you without the slightest shame. 'I'm Shuang Er,' she says. 'You're slow. Want to buy it back?'",
		"Shuang Er falls into step beside you and hands you back your own purse with a grin. 'Practising,' she says. 'Somebody's following you, by the way. Want to know who?'",
		"Shuang Er has a whole gang of street children now, and every one of them watches you from the rooftops when you come into town.",
		hook = "cs_sparrow", gift = { stones = 4 } },
	{ "gong", "Inspector Gong of the Censorate", "enemy", "town", "red_dynasty_city", "a thin official in an inspector's black hat, with a ledger and an ink-brush and no expression at all",
		"Inspector Gong writes your name in his ledger before you've said a word. 'Unregistered cultivator,' he says. 'A fine, a registration fee, and an inspection of your belongings. Or I can write something worse.'",
		"Inspector Gong tips his hat to you. 'Your papers are in order,' he says, as if it pains him. 'Someone in the capital has asked me to keep you alive. I don't know why. Neither, I suspect, do you.'",
		"Inspector Gong reads out your crimes in the middle of the market, one by one, from his ledger. It takes a long time. Soldiers are closing the street at both ends.",
		hook = "cs_yue", gift = { stones = 5 }, strong = 2, avenger = "the Censorate's black hats" },
	{ "feng", "Feng Sanniang the Bounty Hunter", "enemy", "road", "waystation_inn", "a big woman with a chain whip, a dozen wanted posters pinned inside her coat, and a laugh like a slammed door",
		"Feng Sanniang slams a wanted poster on the inn table in front of you. Not your face. Yet. 'Looking for help,' she says. 'Or competition. Which are you?'",
		"Feng Sanniang buys you dinner. 'There's a bounty on you,' she says, 'and I tore it up. Don't make me regret it.'",
		"Your face is on one of Feng Sanniang's posters now. She is sitting in the inn when you walk in, with the chain whip on the table, and she doesn't seem surprised to see you.",
		hook = "cs_kang", gift = { mastery = 2 }, strong = 2 },
	{ "jia", "Young Master Jia", "rival", "town", "stonegate_town", "a young noble in too much silk, with four servants, two bodyguards and a fan he uses mostly for pointing",
		"Young Master Jia points his fan at you. 'You. You looked at my sister.' You have never seen his sister. 'Kneel and apologise, or my family will make your family disappear.' You don't have a family here. He hasn't thought this through.",
		"Young Master Jia is less silk and more scar these days. 'I was wrong about you,' he says, stiffly. 'My family owes you. I owe you. It is extremely uncomfortable.'",
		"Young Master Jia's family has hired three sects to find you. He is riding at the front of them, and his fan is now a sword.",
		hook = "cs_huo", gift = { stones = 8 }, strong = 0 },
	{ "xiaohei", "Xiao Hei the Talking Crow", "informant", "any", "endless_road", "a black crow with one white feather and very strong opinions",
		"A crow lands on a branch level with your face and says, quite clearly, 'You're lost.' You aren't. 'You will be,' it adds. 'Feed me and I'll tell you where things are.'",
		"Xiao Hei lands on your shoulder. 'Bad news, good news, gossip,' it says. 'Bad news costs a dumpling.'",
		"Xiao Hei circles over you, screaming your name. Every bandit, beast and enemy within ten li now knows exactly where you are.",
		hook = "sp_wc", gift = { insight = 3 } },
	{ "ming", "Ming the Blind Zither Player", "mentor", "ruin", "ruined_stair_ruin", "a blind old woman playing a zither with seven strings, and every note makes the dust in the air stop moving",
		"An old blind woman plays a zither on the ruined stair. When you stop to listen, she says, 'You walk like someone who has been in a fight and won. Badly.' She plays one note, and something in your chest unknots.",
		"Ming is playing when you arrive, as if she knew to the minute. She plays a different song for you this time: a lesson, hidden in the music, if you can hear it.",
		"Ming stops playing when you pass. In the silence you can hear every one of her seven strings, tuned to cut.",
		hook = "kx_library_book", gift = { insight = 5, harmony = 2 } },
	{ "tao", "Tao Yuan the Herb Gatherer", "healer", "wild", "dream_pasture_valley", "a cheerful man with a basket on his back full of roots, mushrooms and something that is definitely still alive",
		"Tao Yuan is up a cliff, picking a flower with his teeth. He climbs down, spits it into his basket and grins. 'Cloud-lotus. One petal and you won't bleed for a day. Two, you won't bleed ever. Three, you won't do anything ever.'",
		"Tao Yuan has a basket of herbs with your name on a label. 'Grew these for you,' he says. 'Well. Found them. Close enough.'",
		"Tao Yuan has stopped selling to you, and something you ate last week has been making your hands shake. You wonder.",
		hook = "sd_pig_1", gift = { herbs = 3 } },
	{ "kuang", "Kuang the Iron Wall", "rival", "war", "red_banner_war", "a giant of a soldier with a door-sized shield and a face that has stopped a lot of punches",
		"Kuang stands in the gate with a shield the size of a door. 'Nobody passes,' he says. 'Not without beating me. Nobody has beaten me.' He sounds sorry about it. He has been waiting a long time for somebody to.",
		"Kuang salutes you with the shield. 'You're the one who got past me,' he says. 'I tell everyone. I tell it like I nearly won.'",
		"Kuang is in the gate again, and the shield has your name scratched into it. 'Not this time,' he says.",
		hook = "cs_mo", gift = { hp = 20, mastery = 2 }, strong = 2 },
	{ "ning", "Ning Yi, Scholar of Dead Languages", "informant", "ruin", "map_hall_archive", "a short-sighted scholar with ink on his nose and a scroll case on each hip",
		"Ning Yi is reading an inscription on a broken pillar, and getting very excited about it. 'This is in First Court script,' he says. 'Nobody has read First Court script for two thousand years. It says, roughly, do not dig here.' He is holding a shovel.",
		"Ning Yi has translated something for you. You didn't ask. 'It's about Heaven,' he says, very quietly. 'I don't think we're supposed to be able to read it.'",
		"Ning Yi has written a history of you. It is extremely unflattering, and the whole province is reading it.",
		hook = "sp_sc", gift = { insight = 6 } },
	{ "sha", "Sha Qianli the Caravan Master", "merchant", "road", "caravan_road", "a sunburnt woman with forty camels, two hundred guards and a laugh you can hear across a desert",
		"Sha Qianli's caravan stretches to the horizon. 'Everything for sale,' she says, 'and everything bought. Including sword-arms. You want a job? Guard my rear. Bandits always hit the rear.'",
		"Sha Qianli's caravan is passing, and she rides out to meet you herself. 'Still alive! Good. I've got goods from the far west. Friend's price.'",
		"Sha Qianli's guards close ranks when they see you. 'The caravan doesn't trade with people who rob caravans,' she says.",
		hook = "sq_saint_a", gift = { stones = 10 } },
	{ "yao", "Yao Mei the Puppet Maker", "rogue", "deep", "lantern_steps_ravine", "a pale woman with jointed wooden fingers, surrounded by puppets that turn their heads to follow you",
		"Yao Mei makes puppets that move on their own. 'They're not alive,' she says. 'They just remember being alive. Would you like one? I'd need a few of your hairs. To make the likeness.'",
		"Yao Mei gives you a little wooden puppet of yourself. 'For luck,' she says. 'Keep it close. If anything ever happens to it, come and find me at once.'",
		"Yao Mei has a puppet of you now. You know because your left arm keeps moving when you don't move it.",
		hook = "ax_house_noise", gift = { insight = 3 }, strong = 2 },
	{ "zhen", "Zhen of the White Lotus", "enemy", "peak", "heaven_garden_peak", "a radiant young preacher in white with a lotus painted on her forehead and a crowd that would die for her",
		"Zhen preaches in the market square that Heaven is just, that suffering is earned, and that the Heavens will soon send a sign. Her eyes find you in the crowd. 'Or perhaps,' she says, 'Heaven has already sent one.'",
		"Zhen has started preaching something new: that Heaven can be wrong. She looks pale. 'You did this,' she tells you. 'You made me doubt. Thank you. I think.'",
		"Zhen's followers are waiting at the town gate in white, a hundred of them, and Zhen is standing on a cart. 'There,' she says. 'The sin that walks.'",
		hook = "sp_se", gift = { harmony = 3 }, strong = 1, avenger = "the White Lotus faithful" },
	{ "bai", "Granny Bai and Her Noodle Cart", "merchant", "any", "waystation_inn", "a tiny old woman pushing a noodle cart twice her size up a mountain road without breaking a sweat",
		"Granny Bai's noodle cart is at the top of a mountain pass where no cart should be able to go. 'Hungry?' she asks. 'One bowl. Pay what you think it's worth.' The noodles are the best thing you have ever eaten.",
		"Granny Bai's cart is there again, somehow, in the middle of nowhere. 'You look thin,' she says. 'Eat. No arguing.'",
		"Granny Bai won't serve you. 'Not after what you did,' she says. She doesn't say what. She doesn't have to.",
		hook = "sp_om", gift = { hp = 25, qi = 4 } },
	{ "liuxing", "Liu Xing, Shooting Star Dropout", "friend", "road", "endless_road", "a lanky young man in a sect robe with the sect badge torn off, juggling three stones while he walks",
		"Liu Xing was thrown out of the Shooting Star Sect for laughing during a funeral. 'It was a very funny funeral,' he says. He juggles while he walks. 'Going your way? I'm going everyone's way. I have no way.'",
		"Liu Xing whistles from the hillside and comes running down. 'Thought I'd lost you! Where are we going? Don't tell me. Surprise me.'",
		"Liu Xing has joined another sect, and that sect has a bounty on you. 'Nothing personal,' he shouts from a long way off. 'I need the food.'",
		hook = "cs_wen", gift = { mastery = 1, harmony = 2 } },
	{ "wuya", "Wu Ya the Gravekeeper", "mentor", "deep", "bone_prison_shaft", "a gaunt gravekeeper with a lantern, a spade, and the hands of someone who has dug ten thousand graves",
		"Wu Ya keeps the graves at the bottom of the shaft, and talks to the dead as if they were still on shift. 'They like visitors,' he says. 'They don't get many. Most visitors stay.'",
		"Wu Ya has dug a grave with your name on it. 'Not for now,' he says. 'Just so it's ready. I like to be prepared for friends.'",
		"Wu Ya has dug a grave with your name on it, and is sitting beside it, waiting.",
		hook = "cs_tie", gift = { insight = 4, qi = 4 }, strong = 3 },
	{ "hong", "Red Hong the River Pirate", "rival", "water", "ninefold_ferry_docks", "a woman in a red coat on the prow of a black boat, with a hook where one hand should be and a smile like a blade",
		"Red Hong's boat cuts across the ferry's bow. 'Toll,' she calls. 'Everything you can carry, or your name for my book of people who owe me.' She grins. 'The book is very long. Hardly anyone pays.'",
		"Red Hong's boat pulls alongside. 'Get in,' she says. 'Wherever you're going, it's faster by river. And I've got a job you'll like.'",
		"Red Hong's black boats are blocking every crossing on the river, and there's a price on your head painted on every sail.",
		hook = "cs_qing", gift = { stones = 7 }, strong = 2 },
	{ "tieniu", "Tie Niu the Blacksmith", "merchant", "war", "border_fort_outpost", "a blacksmith with arms like tree trunks, who hums lullabies to the swords he makes",
		"Tie Niu makes swords for both armies on the border, and sings each one a lullaby so it won't be afraid. 'A frightened sword breaks,' he says. 'Yours is terrified. Give it here.'",
		"Tie Niu has your weapon on his anvil before you've said hello. 'Heard you were coming,' he says. 'It's been crying for me.'",
		"Tie Niu has made a sword just for killing you. He hasn't sung it a lullaby. It has never once been afraid.",
		hook = "cs_mo", gift = { mastery = 4 } },
	{ "suyan", "Su Yan, the Mask Without a Name", "enemy", "deep", "abyss_mouth_cave", "a slight figure in a plain white mask, with nothing about them anyone could remember afterwards",
		"Someone in a white mask is sitting across the fire from you. You didn't see them arrive. 'I've been paid to watch you,' they say. 'Not kill. Watch. For now.' Then they are gone, and you never heard them leave.",
		"The white mask leaves a note on your pillow: three names, three people who were paid to kill you last month. Every name is crossed out.",
		"You find the white mask's calling card on your pillow, pinned through with a knife. The job has changed. Not watch any more.",
		hook = "sp_sc", gift = { insight = 4 }, strong = 3, avenger = "the guild that trained the white mask" },
	{ "linxi", "Lin Xi the Runaway Fox", "friend", "wild", "moon_hill_wild", "a young fox spirit with one tail and a very bad human disguise: her ears keep popping out",
		"A girl in a farmer's hat steps out of the trees and asks the way to the city. Her ears pop out of the hat. She pushes them back in. 'I'm a human,' she says firmly. 'From... a village. I've run away from my nine-tailed grandmother. Please don't tell her.'",
		"Lin Xi finds you, ears out, very happy. 'I can do a whole day as a human now!' Her tail is showing. You don't mention it.",
		"Lin Xi has gone back to her grandmother. The whole Fox Court now knows your name, and not kindly.",
		hook = "cs_mei", gift = { harmony = 4 } },
	{ "dao", "Dao the Ferry Swapper", "rogue", "water", "river_village", "a laughing man who lives on a ferry, will swap anything for anything, and has never once come out ahead",
		"Dao would like your left boot. He'll give you a fish for it. You say no. He'll give you the fish and a hat. You have a bad feeling about this, and you're right: it's a very good hat, and it's raining, and you've got one boot.",
		"Dao waves you aboard his ferry. 'I've come out ahead three times,' he says, worried. 'I never do. Something's wrong. Stay close, I think I'm going to need someone to hit people.'",
		"Dao has swapped your name, and where you sleep, for a very good coat; and the people he swapped it with have friends.",
		hook = "sd_ghost_1", gift = { stones = 6 } },
	{ "rui", "Lady Rui, the General's Widow", "patron", "war", "silverpine_war", "a widow in grey silk who runs a dead general's army as if he were only in the next room",
		"Lady Rui's husband died a year ago. She hasn't told the army. She signs his orders in his hand and nobody has noticed. 'You've noticed,' she says to you, quite calmly. 'So you will work for me, or you will join him.'",
		"Lady Rui receives you in the general's tent. 'My army needs a champion who isn't afraid of me,' she says. 'You're the only one left.'",
		"Lady Rui's army is between you and where you're going, and she has told every soldier in it that you killed the general.",
		hook = "cs_huo", gift = { stones = 8, mastery = 2 }, strong = 2, avenger = "the dead general's army" },
}

do local ok, more = pcall(function() return require(RS:WaitForChild("XianPeopleB")) end)          -- v28 part 32: forty-five more
	if ok and type(more) == "table" then for _, p in ipairs(more) do table.insert(M.PEOPLE, p) end end end

local ROLE = {
	merchant = { "Trade with them", "Fair prices. Mostly.", { stones = -4, qi = 6, herbs = 1 } },
	rogue = { "Do a job together", "Split the take. Watch your back.", { stones = 6 } },
	informant = { "Pay for what they know", "Information is the only coin that grows.", { stones = -3, insight = 5 } },
	rival = { "Spar with them", "A friendly fight. Probably.", { mastery = 3, hp = -10 } },
	healer = { "Let them treat you", "Needles, bitter tea, no arguing.", { hp = 30 } },
	mentor = { "Ask them to teach you", "They are more than they look. You're sure of it.", { insight = 5, mastery = 2 } },
	enemy = { "Bargain with them", "Everyone wants something.", { stones = -6 } },
	friend = { "Travel together for a while", "The road is better with company.", { harmony = 3 } },
	patron = { "Take their commission", "Work for someone powerful. It pays.", { stones = 8 } },
}

-- part 53: seventy people used to meet you in the same words
local function words(kind, k, nm, look)
	local W = {
		trade = { false,
			"The same bend in the road, the same " .. nm .. ": " .. look .. ". You nod to each other the way people do who have met often enough to nod and not often enough to talk.",
			nm .. " is here before you, which is becoming a habit: " .. look .. ". 'You again,' they say. It isn't a complaint. It isn't quite a welcome.",
			"You hear " .. nm .. " before you see them, arguing over a price. Then there they are: " .. look .. ". They break off when they notice you, and lose the argument, and don't seem to care.",
			"There is only one dry place to sit, and " .. nm .. " is sitting in it: " .. look .. ". After a moment they move over." },
		endf = { false,
			"It is raining, there is one roof, and " .. nm .. " is already under it. Of course they are. You both start to laugh at the same time.\n\n'I counted,' they say, when you can both breathe again. 'I've met you more often than I've met my own brother.' They look at the rain. 'So what do we call this?'",
			"This time it is not chance. " .. nm .. " has been waiting at the crossroads for two days, with a pot of tea that has gone cold and been warmed up again more often than is good for tea.\n\n'I kept running into you,' they say. 'Then for a month I didn't. I found I minded.' They pour you a cup. It is terrible." },
		arcf = { false,
			"The door comes open, and it is not another enemy. It is " .. nm .. ": " .. look .. ", out of breath and very pleased with themselves.\n\n'I asked where the trouble was,' they say, 'and then I asked where you were, and it was the same street.'" },
	}
	local l = W[kind]; local h = 5381; for i = 1, #k do h = (h * 33 + k:byte(i)) % 2147483647 end
	return l[h % #l + 1] or nil, l, h
end
-- part 55: and the second and third time you meet the same person, it is a different day
local function again(id, k, nm, look, n)
	local st = M.STEPS[id]; if not st or n < 1 then return end
	st.text0 = st.text0 or st.logText
	if n == 1 then st.logText = st.text0; return end
	local l, h
	if id:find("_trade$") then
		local _, w, x = words("trade", k, nm, look); l, h = table.clone(w), x
		l[1] = "You run into " .. nm .. " again: " .. look .. ". No friendship, no feud. Just business, and the faint sense that they are paying more attention to you than they let on."
	elseif id:find("_ally$") then
		h = #k; l = {
			nm .. " falls into step beside you as if you had only stopped to tie a boot.\n\n'You look terrible,' they say, happily. 'Tell me everything.' It takes you most of a mile, and they interrupt twice, both times to take your side.",
			"There is a mark scratched on the milestone, a small rude drawing that only one person would leave for you. Half a day later you find the fire, and " .. nm .. " beside it, with two bowls out.\n\n'You're late,' they say. You had not agreed a day.",
			"You are the one who finds " .. nm .. " this time. They are sitting on a wall with their boots off, and for a moment, before they notice you, they look tired to the bone. Then they see you, and it goes away.\n\n'Sit,' they say. 'Nobody has asked me for anything in an hour. Don't spoil it.'",
			"'I was going the other way,' says " .. nm .. ", turning round. 'It wasn't important.' They walk with you until the light goes, and only then ask how bad it is." }
	elseif id:find("_foe$") then
		h = #k; l = {
			"You know the back of that head. " .. nm .. " turns round before you can decide whether to be seen.\n\n'I had almost stopped looking,' they say, and it isn't true, and you both know it.",
			"The road narrows between two rocks, and " .. nm .. " is sitting on one of them, eating a pear.\n\n'Last time I was angry,' they say. They throw the core away and wipe their hands. 'I've had time to think since. This is much worse for you.'",
			"Somebody has paid the ferryman to be elsewhere. " .. nm .. " steps out of his hut.\n\n'You could have gone round by the bridge,' they say. 'I had a bad feeling you might. I'm glad.'" }
	else return end
	st.logText = l[(h + n - 1) % #l + 1]
end
-- part 61: what came of meeting them, told as a thing that happened
local CAME = {
	f = { "You find that you are making room for them at the fire. By morning {n} has told you two secrets and one lie, and you have agreed, somehow, to meet again.",
		"You share what you have, which is not much. {n} eats their half and then, without asking, mends your strap. That seems to settle it.",
		"It takes one bad joke. {n} laughs at it a moment too late, and then can't stop, and after that you are friends, because nobody can go back to being strangers after that.",
		"You see {n} through the worst of it, and don't ask for anything. They go off down the road. Forty steps on they turn round and shout your name, only to check that they have it right." },
	e = { "You say one thing too many, and you mean it. {n} goes quiet. They look at your face for some time, the way people look at a map that they are going to need.",
		"You step over {n}'s trouble as if it were a puddle. Behind you, nobody shouts. You would have liked it better if they had.",
		"You get the best of {n}, and you let them see that you enjoyed it. They nod slowly. It isn't a nod that means yes.",
		"You leave {n} worse off than you found them. It takes no time at all. It will be a good deal longer before they forget it." },
	merchant = { "{n} says that the price is robbery. You say that it's charity. You both walk away pleased, so it was probably fair.", "Everything {n} sells comes with a story, and you pay a little extra for the good ones." },
	rogue = { "It goes wrong twice and right once, and the once is the time that counts. {n} splits the take down to the last coin, and watches you count it.", "You keep a lookout. {n} is in and out before you have finished being nervous." },
	informant = { "{n} tells you three things. The first is false, to see if you would say so. You say so. The other two are worth every stone.", "You pay. {n} leans in, and talks for as long as the tea stays hot, and never once uses a name." },
	rival = { "Neither of you wins, exactly. {n} helps you up, and shows you with one finger where you left yourself open. You show them two places.", "You go at it until the light is gone and somebody complains about the noise. {n} is limping. So are you. It was a very good evening." },
	healer = { "{n} puts nine needles in you, and tells you a long story about a goat so that you won't watch. When the story ends the pain has too.", "The tea tastes of roof. {n} stands over you until the cup is empty. In the morning you can lift your arm." },
	mentor = { "{n} watches you do it once, and moves your left foot the width of a thumb. That's the lesson. You go on finding out what it meant for a week.", "{n} has you do the simplest thing you know, slowly, until it is no longer simple. Then they nod, and ask what's for supper." },
	enemy = { "You find out what {n} wants, and it's less than you had feared and more than you had hoped to pay. You pay it. For today, that is that.", "The two of you settle on a price, like people putting down something heavy at the same moment. {n} doesn't turn their back until you have turned yours." },
	friend = { "You go the same way for two days. {n} talks, and then doesn't, and the second is the better half. At the fork you are both slow about it.", "{n} walks faster than you and stops to look at everything, so it comes out even." },
	patron = { "The work is dull, and exactly as described. {n} pays on the day they said that they would. You had forgotten that people did that.", "{n} explains the job once, in very few words. You do it. The purse is heavier than was agreed, and nobody mentions it." },
}
local function came(kind, k, nm) local l = CAME[kind]; if not l then return nil end; local h = 0; for i = 1, #k do h = (h * 31 + k:byte(i)) % 65521 end; return (l[h % #l + 1]:gsub("{n}", nm)) end
M.CAME = CAME
local function build()
	for _, p in ipairs(M.PEOPLE) do
		local k, nm, role, loc, look = p[1], p[2], p[3], p[5], p[6]
		local arc = "People of the Road: " .. nm
		local R = ROLE[role] or ROLE.friend
		local foe = { name = nm, realm = p.strong }
		local base = "pp_" .. k
		local first = role == "enemy"
		node(base .. "_meet", nm, p[7], {
			ch(first and "Win them over" or "Make a friend of them", first and "Hard. Not impossible." or "A face you'll be glad to see again.", 3, { flag = "pq_f_" .. k, recap = came("f", k, nm), rulesDesc = true }),
			ch(R[1], R[2], 0, { flag = "pq_n_" .. k, fx = R[3], recap = came(ROLE[role] and role or "friend", k, nm), rulesDesc = true }),
			ch("Cross them", "Insult them, cheat them, or simply make clear you are not afraid of them. They will remember.", -3, { flag = "pq_e_" .. k, tag = "dominion", recap = came("e", k, nm), rulesDesc = true }),
			ch("Eat " .. nm, "Nobody would ever know. Nobody but you.", -15, { flag = "pq_kill_" .. k, fight = { name = nm, realm = p.strong }, gate = eatGate, pers = "eat", tag = "hunger" }) },
			loc, arc)
		node(base .. "_ally", nm .. " Again", p[8], {
			ch("Accept their help", "That's what friends are for.", 2, { flag = "pq_n2_" .. k, fx = p.gift }),
			ch("Ask what they've heard", "They always know something.", 1, { leadsTo = p.hook or "__return", flag = "pq_n2_" .. k, recap = nm .. " pointed you toward something bigger." }),
			ch("Help them with their own trouble instead", "For once, let them owe you.", 5, { flag = "pq_deep_" .. k, fx = { harmony = 3 } }),
			ch("Betray them", "They trust you. That's worth a lot, to the right buyer.", -10, { flag = "pq_e_" .. k, fx = { stones = 10 }, tag = "guile" }) },
			loc, arc)
		node(base .. "_foe", nm .. " Again", p[9], {
			ch("Fight", "Settle it.", -2, { flag = "pq_beat_" .. k, fight = foe }),
			ch("Make peace, whatever it costs", "Some enemies cost more to keep than to buy off.", 3, { flag = "pq_n_" .. k, fx = { stones = -8 } }),
			ch("Go around", "Not today.", 0, { flag = "pq_n2_" .. k, fx = { hp = -5 } }) },
			loc, arc)
		node(base .. "_trade", nm, words("trade", k, nm, look) or "You run into " .. nm .. " again: " .. look .. ". No friendship, no feud. Just business, and the faint sense that they are paying more attention to you than they let on.", {
			ch(R[1], R[2], 0, { flag = "pq_n2_" .. k, fx = R[3] }),
			ch("Buy them a drink and actually talk", "You might like them.", 2, { flag = "pq_f_" .. k }),
			ch("Walk on", "Not everyone needs to be in your story.", 0, { flag = "pq_n2_" .. k }) },
			loc, arc)
		node(base .. "_arcf", nm .. " Turns Up", words("arcf", k, nm, look) or "In the middle of all this, the last person you expected: " .. nm .. ", " .. look .. ". They take one look at the trouble you're in and roll up their sleeves.\n\n'Can't leave you alone for five minutes,' they say.", {
			ch("Fight side by side", "Two is better than one.", 2, { flag = "pq_n2_" .. k, fx = { mastery = 2, hp = 10 } }),
			ch("Send them somewhere safe", "This is your fight. Not theirs.", 4, { flag = "pq_deep_" .. k }),
			ch("Use them as bait", "They'd understand. Probably.", -8, { flag = "pq_e_" .. k, fx = { insight = 2 }, tag = "ruthless" }) },
			loc, arc)
		node(base .. "_arce", nm .. " Takes a Side", "And there, among the people you came here to face, is " .. nm .. ": " .. look .. ". They have joined your enemies for one reason, and it is you.\n\nThey smile when they see you've noticed.", {
			ch("Fight through them", "Two enemies for the price of one.", -2, { flag = "pq_beat_" .. k, fight = { name = nm, realm = (p.strong or 0) + 1 } }),
			ch("Tell their new allies what they did to the last people they worked for", "Turn the knife.", 0, { flag = "pq_n2_" .. k, tag = "guile", fx = { insight = 2 } }),
			ch("Offer them a better deal", "Everyone has a price.", 2, { flag = "pq_n_" .. k, fx = { stones = -10 } }) },
			loc, arc)
		node(base .. "_endf", "What " .. nm .. " Means to You", words("endf", k, nm, look) or "You have run into " .. nm .. " so many times now that it has stopped feeling like chance. Tonight, over a fire, they say it out loud. 'Fate keeps throwing us together. Maybe we should stop arguing with it.'", {
			ch("Swear an oath of sworn kin", "Blood or not, family is who keeps showing up.", 8, { flag = "pq_sworn_" .. k, fx = { harmony = 6, insight = 2 }, major = true, recap = "You swore sworn-kin oaths with " .. nm .. "." }),
			ch("Part as good friends", "Some people are best met by chance.", 3, { flag = "pq_n2_" .. k, fx = p.gift }),
			ch("Kill them for what they carry", "They trust you completely. That makes it easy.", -18, { flag = "pq_kill_" .. k, fight = { name = nm, realm = p.strong }, gate = darkGate, tag = "ruthless", major = true }) },
			loc, arc)
		node(base .. "_ende", "The Last Time You Meet " .. nm, nm .. " is done chasing chance. They chose this place, a narrow bridge over a dry gorge, and they are standing in the middle of it: " .. look .. ".\n\n'Every time,' they say. 'Every time you turn up, things get worse for me. Not any more.'", {
			ch("End it", "One of you crosses the bridge.", -4, { flag = "pq_kill_" .. k, fight = { name = nm, realm = (p.strong or 0) + 2 }, major = true }),
			ch("Throw down your weapon and talk", "Maybe the thing they hate is something you can still undo.", 6, { flag = "pq_f_" .. k, fx = { hp = -15 }, major = true }),
			ch("Turn and leave, for good", "Let them have the bridge.", 0, { flag = "pq_gone_" .. k }) },
			loc, arc)
		table.insert(M.LIST, p)
	end
end
build()

-- state
local function state(G) local f = F(G); f.pp = type(f.pp) == "table" and f.pp or {}; return f.pp end
local function process(G)
	local f = F(G); local S = state(G); local todo = {}
	for kk, v in pairs(f) do if v == true and type(kk) == "string" and kk:match("^pq_") then table.insert(todo, kk) end end
	for _, kk in ipairs(todo) do
		local act, k = kk:match("^pq_(%w+)_(.+)$")
		local s = S[k]
		if s then
			if act == "f" then s.rel = "friend"
			elseif act == "e" then s.rel = "enemy"
			elseif act == "n" then s.rel = (s.rel == "enemy") and "neutral" or (s.rel or "neutral")
			elseif act == "deep" then s.rel = "friend"; s.n += 1
			elseif act == "sworn" then s.done = true; f["pp_sworn_" .. k] = true
			elseif act == "gone" then s.done = true
			elseif act == "beat" then s.n += 1
			elseif act == "kill" then
				s.done = true
				local p; for _, q in ipairs(M.PEOPLE) do if q[1] == k then p = q end end
				local So = soul()
				if p and So then
					So.died(G, p[2], "pp_" .. k)
					if s.rel == "friend" then pcall(So.trauma, G, "blood", "you killed " .. p[2] .. ", who trusted you") end
					if p.avenger then
						local key = "pp_" .. k
						So.NEM[key] = So.NEM[key] or { name = p.avenger, look = "people who wear " .. p[2] .. "'s colours on their sleeves", group = true, strong = (p.strong or 1) + 1 }
						pcall(So.makeNemesis, G, key, "You killed " .. p[2] .. ", and " .. p.avenger .. " have sworn to bury you beside them.")
					end
				end
			end
		end
		f[kk] = nil
	end
end
M.process = process

-- which of the people turns up now (called by XianSoul.due)
function M.pick(G, st, STEPS, inArc, N, h)
	local f = F(G)
	pcall(process, G)
	local gap = inArc and 8 or 5
	if N - (f.ppAt or 0) < gap then return nil end
	local W; pcall(function() W = require(RS.XianWander) end)
	local reg = W and W.region(st.location) or "road"
	local S = state(G)
	local met, new = {}, {}
	for _, p in ipairs(M.PEOPLE) do
		local k = p[1]; local s = S[k]
		local here = p[4] == "any" or p[4] == reg
		if not F(G)["cs_dead_pp_" .. k] and not (s and s.done) then
			if s and (N - (s.at or 0)) >= 6 then table.insert(met, p) elseif not s and (here or not inArc) then if here then table.insert(new, 1, p) else table.insert(new, p) end end
		end
	end
	local p
	if #met > 0 and (h % 3 ~= 0 or #new == 0) then p = met[h % #met + 1] elseif #new > 0 then p = (h % 2 == 0) and new[1] or new[h % #new + 1] end
	if not p then return nil end
	local k = p[1]; local base = "pp_" .. k
	f.ppAt = N
	local s = S[k]
	if not s then
		S[k] = { rel = (p[3] == "enemy") and "enemy" or "neutral", n = 1, at = N }
		return STEPS[base .. "_meet"] and base .. "_meet" or nil
	end
	s.n += 1; s.at = N
	local id
	if s.n >= 4 and not inArc then id = (s.rel == "enemy") and base .. "_ende" or (s.rel == "friend") and base .. "_endf" or base .. "_trade"
	elseif inArc then id = (s.rel == "enemy") and base .. "_arce" or (s.rel == "friend") and base .. "_arcf" or nil
	else id = (s.rel == "enemy") and base .. "_foe" or (s.rel == "friend") and base .. "_ally" or base .. "_trade" end
	if not id then s.n -= 1; return nil end
	local kind = id:match("_(%a+)$"); s.v = type(s.v) == "table" and s.v or {}; s.v[kind] = (tonumber(s.v[kind]) or 0) + 1
	again(id, k, p[2], p[6], s.v[kind])
	if kind == "endf" or (kind == "trade" and s.v[kind] >= 4) then s.done = true end          -- what they mean to you is only said once
	return STEPS[id] and id or nil
end

function M.install(STEPS)
	local n = 0
	for id, s in pairs(M.STEPS) do STEPS[id] = s; n += 1 end
	for _, s in pairs(M.STEPS) do for _, c in ipairs(s.choices) do if c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then c.leadsTo = "__return" end end end
	return n
end
return M
