-- XianArcs9 v28 part 29: THE ORIGIN SAGAS, LONGER. Every way into the world gets a long story of its own before it opens onto
-- the shared roads: the god whose faith is running dry, the pack whose moon stopped rising, the servant who learns what the
-- sect's ledgers hide, the halfblood who finds others like them, the nobody whom the refugees start to follow.
local M = { STEPS = {}, list = {}, echoes = {} }
local function arc(a)
	local first
	for _, n in ipairs(a.nodes) do
		local id = a.id .. "_" .. n[1]
		first = first or id
		local s = { id = id, title = n[2], branchName = n[2], arcTitle = a.title, desc = n.desc or "", logTitle = n[2], logText = n[3], location = n.loc or a.loc, saga = a.path, origin = a.path, choices = {}, noLoops = true }
		for _, c in ipairs(n.choices or {}) do
			local o = c[5] or {}
			local to = c[4] == "end" and "__return" or (c[4]:find("^cs_") or c[4]:find("^sp_")) and c[4] or a.id .. "_" .. c[4]
			table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, req = o.req, flag = o.flag, tag = o.tag, fx = o.fx, recap = o.recap, fight = o.fight, gate = o.gate, major = o.major })
		end
		M.STEPS[id] = s
	end
	table.insert(M.list, { id = a.id, who = a.path, start = first, prio = 2, title = a.title, test = function(G) return not (G.flags and G.flags[a.id .. "_seen"]) end })
	M.STEPS[first].route = function(G) G.flags[a.id .. "_seen"] = true; return nil end
end

-- ══════════════════════════════ DEMON: the god whose faith is running dry
arc { id = "og_dm", path = "demon", title = "The Faith Famine", loc = "lantern_catacomb_cave", nodes = {
	{ "famine", "The Lanterns Burn Low", "You feel it before anyone says anything: the faith that holds you up is thinning, like air at the top of a mountain. Fewer lanterns at the shrine every night. Shorter prayers. Your worshippers come down the catacomb steps with empty hands and guilty eyes.\n\nThe high priestess, Wu Ling, finally tells you. A new god has risen in Ashfall village, a day's walk away. A god of rice and full bellies. Your faithful are hungry, and he feeds them.",
		choices = {
			{ "Perform a miracle to win them back", "Remind them what a real god looks like. It will cost you.", 4, "rival", { fx = { qi = -10, harmony = 3 } } },
			{ "Demand a sacrifice to prove their loyalty", "Faith that costs nothing is worth nothing.", -8, "rival", { tag = "dominion", flag = "og_dm_sacrifice" } },
			{ "Let them go to him, and go hungry yourself", "A god who starves its people isn't worth keeping.", 6, "rival", { fx = { qi = -6, insight = 4 } } } } },
	{ "rival", "The God Next Door", "The Rice God of Ashfall is a fat, cheerful thing with a belly like a granary and eyes like a pawnbroker's. He receives you in a temple made of rice sacks.\n\n'Brother!' he says. 'There's room for two of us. Barely. You take the catacomb folk, I take the farmers, and nobody needs to get eaten.' He smiles. You notice the bones of small gods under his floor.",
		loc = "ashfall_village",
		choices = {
			{ "Go to war, god against god", "There is only room for one.", -4, "war", { fight = { name = "The Rice God of Ashfall", realm = 1 } } },
			{ "Make the pact", "Share the valley. For now.", 2, "priestess", { flag = "og_dm_pact" } },
			{ "Eat him", "He's eaten enough small gods. Return the favour.", -12, "priestess", { tag = "hunger", fight = { name = "The Rice God of Ashfall", realm = 1 }, flag = "og_dm_ategod", fx = { qi = 20 } } } } },
	{ "war", "Rice and Ash", "The war of gods is fought in miracles: he makes the fields burst with rice, you make the night so dark nobody can find them. Villagers pray to both of you at once, terrified, just in case.\n\nWhen it ends, the Rice God is a scorched husk on a burnt field, and every farmer in Ashfall is on their knees in front of you. Not out of love.",
		loc = "ashfall_village",
		choices = {
			{ "Feed them, the way he did", "If they're yours now, they're yours to feed.", 6, "priestess", { fx = { harmony = 4 } } },
			{ "Let them kneel", "Fear is a kind of faith too.", -4, "priestess", { flag = "og_dm_fear", fx = { qi = 8 } } } } },
	{ "priestess", "The Priestess Who Doubts", "Wu Ling comes to you alone, at night, which she has never done. She has served you since the day you woke on the altar. Tonight she doesn't kneel.\n\n'Are you real?' she asks. 'Are you a god, or something that fell into our altar by accident and decided to play one? I need to know. I've given my life to the answer.'",
		loc = "lantern_hall_shrine",
		choices = {
			{ "Tell her the truth: you were a person once", "She has earned it.", 6, "faith", { flag = "og_dm_truth", tag = "truth" } },
			{ "Tell her you are a god, and always were", "A kind lie, or a useful one.", -2, "faith", { tag = "guile" } },
			{ "Make her believe, by force", "Reach into her mind and settle the question forever.", -12, "faith", { tag = "control", flag = "og_dm_mindbent" } } } },
	{ "faith", "What Faith Is For", "Whatever you told her, Wu Ling takes it to the others, and the catacomb is quiet for three days while they decide what kind of god they have. On the fourth day the lanterns come back. More than before.\n\nYou understand something you didn't before: faith isn't food. It's a contract. They give, you give back, and the day either side stops is the day the god dies.",
		loc = "lantern_temple",
		choices = {
			{ "Write the contract down, and keep it", "A god of rules, not whims.", 4, "end", { flag = "og_dm_contract", fx = { insight = 6, harmony = 4 }, recap = "You made your cult a contract: they give, and you give back." } },
			{ "Burn the old rules and write your own", "A god doesn't sign contracts.", -4, "end", { flag = "og_dm_tyrant", fx = { qi = 12 }, recap = "You made your cult fear you instead of trust you." } },
			{ "Send the faithful out into the world", "A god with followers in every city is a god who can't be starved.", 2, "end", { flag = "og_dm_mission", fx = { insight = 4 }, recap = "You sent your worshippers out into the world to spread your name." } } } },
} }

-- ══════════════════════════════ BEAST: the pack whose moon stopped rising
arc { id = "og_bt", path = "beast", title = "The Moon That Stopped Rising", loc = "grey_moon_forest", nodes = {
	{ "dark", "Three Nights Without a Moon", "The moon doesn't rise. Not the first night, not the second, not the third. The pack can't hunt without it. The pups cry. The old wolves sit in a circle on the hill and howl at the place where it should be, and nothing answers.\n\nOld Grey-Muzzle, who remembers everything, says it has happened once before, two hundred years ago, and that time the moon came back only when someone climbed the Silver Pines and asked it to.",
		choices = {
			{ "Climb the Silver Pines", "Somebody has to ask.", 4, "pines" },
			{ "Lead the pack to hunt by smell alone", "The moon is a luxury. Hunger isn't.", 0, "hunt", { fx = { mastery = 2 } } },
			{ "Raid the human village's granary", "Humans don't need the moon to eat.", -6, "village", { tag = "hunger" } } } },
	{ "hunt", "Hunting Blind", "You lead them through the black forest by smell and sound alone. It's slow, and two of the young ones get lost, and you find one of them dead at the bottom of a ravine in the morning. But you bring down an elk, and the pack eats, and they look at you differently afterwards.",
		loc = "silverpine_valley",
		choices = {
			{ "Go back for the lost pup", "No one is left behind.", 4, "pines", { flag = "og_bt_pup" } },
			{ "Eat first, mourn later", "The living come first.", 0, "pines", { fx = { hp = 15 } } } } },
	{ "village", "The Granary", "The village has a granary, a dog, and a girl of about ten who sees you coming over the fence and doesn't scream. She just stands there with a bucket of grain, holding it out.\n\n'You're hungry,' she says. 'Mama says wolves only come down when they're hungry.'",
		loc = "eastern_territories",
		choices = {
			{ "Take the grain from her hand, gently", "A gift is a gift.", 6, "pines", { flag = "og_bt_girl" } },
			{ "Take the whole granary", "The pack needs more than a bucket.", -6, "pines", { flag = "og_bt_raid", fx = { hp = 20 } } },
			{ "Growl until she drops the bucket and runs", "Being feared is quicker than being fed.", -15, "pines", { tag = "hunger", flag = "og_bt_ate" } } } },
	{ "pines", "Up the Silver Pines", "The Silver Pines grow so tall that their tops are above the clouds, and the bark is cold as metal. You climb for a day and a night. At the top there is nothing but stars, and a hole in the sky where the moon should be, and an old she-wolf made of white light, curled up asleep in the hole.\n\nShe is the moon. She is very, very tired.",
		loc = "moon_hill_wild",
		choices = {
			{ "Ask her to rise", "The pack needs you.", 2, "moon" },
			{ "Let her sleep, and climb down", "Even the moon deserves rest.", 6, "moon", { flag = "og_bt_letsleep" } },
			{ "Bite her and take her light", "A wolf with the moon in its belly would rule every pack.", -12, "moon", { fight = { name = "The sleeping moon", realm = 4 }, flag = "og_bt_moonbite" } } } },
	{ "moon", "What the Moon Said", "The moon opens one eye. 'Every two hundred years,' she says, 'I ask the wolves whether I should keep rising. Whether they still need me, or only want me. Most of them just ask. A few of them understand the question.'\n\nShe looks at you for a long time. Then she gets up, stretches, and climbs back into the sky.",
		loc = "northern_cave_entrance",
		choices = {
			{ "Go home and tell the pack what she asked", "Need, or want. Let them think about it.", 4, "end", { flag = "og_bt_moon_question", fx = { insight = 8 }, recap = "You climbed the Silver Pines and woke the moon." } },
			{ "Go home and tell them you made her rise", "A wolf who commands the moon is a wolf who leads.", -2, "end", { flag = "og_bt_moonliar", fx = { mastery = 4 }, recap = "You told the pack you made the moon rise. They believe you lead it." } } } },
} }

-- ══════════════════════════════ HUMAN: what the sect's ledgers hide
arc { id = "og_hm", path = "human", title = "The Servants' Ledger", loc = "azure_bell_temple", nodes = {
	{ "ledger", "Names Crossed Out", "Servants at the Azure Bell are counted in a ledger, like firewood. You are sent to fetch it from the steward's office, and on the way back you can't help reading it.\n\nThere are names crossed out on every page. Hundreds of them. Next to each one, in the steward's neat hand: 'Used.' Not 'died'. Not 'left'. Used. The last crossed-out name was a girl you shared a bowl of soup with last week.",
		choices = {
			{ "Find out what 'used' means", "You have to know.", 0, "cellar", { tag = "truth" } },
			{ "Take the ledger to the other servants", "They have a right to see this.", 4, "union", { tag = "bond" } },
			{ "Put it back and forget you saw it", "Servants who know things don't stay servants long.", -2, "exam", { fx = { insight = 1 } } } } },
	{ "cellar", "Under the Pill Hall", "'Used' means the cellars under the Pill Hall, where Elder Kong makes the pills that the inner disciples eat to break through. You see the furnace. You see what goes in it, besides herbs.\n\nYou also see that Elder Kong has seen you.",
		loc = "bell_town",
		choices = {
			{ "Fight your way out", "He is an elder. You are a servant. Fight anyway.", -2, "union", { fight = { name = "Elder Kong of the Pill Hall", realm = 3 } } },
			{ "Bargain: your silence for a place as his apprentice", "Better to stand at the furnace than in it.", -10, "exam", { flag = "og_hm_kong", fx = { qi = 10 } } },
			{ "Run, and tell everyone", "Let the whole sect hear.", 4, "union", { flag = "og_hm_told" } } } },
	{ "union", "The Servants' Meeting", "Forty servants in a woodshed at midnight, passing the ledger hand to hand. Old Ma, who has scrubbed floors here for thirty years, reads her daughter's name and doesn't make a sound. Then she looks at you.\n\n'You started this,' she says. 'So you'll tell us what we do now.'",
		loc = "guild_workshop_town",
		choices = {
			{ "Take it to the sect master, all of you together", "Forty voices are harder to ignore than one.", 4, "master", { flag = "og_hm_union" } },
			{ "Burn the Pill Hall down tonight", "No more furnace. No more 'used'.", -4, "master", { flag = "og_hm_fire", tag = "ruthless" } },
			{ "Get everyone out, quietly, before they're next", "A sect can find new servants. These people can't find new lives.", 6, "end", { flag = "og_hm_exodus", fx = { harmony = 6 }, recap = "You smuggled forty servants out of the Azure Bell before they could be 'used'." } } } },
	{ "exam", "The Outer Disciple Examination", "Once a year a servant may sit the examination to become an outer disciple. It is designed for no one to pass. You sit it anyway, in a hall full of laughing disciples, while the examiner yawns.\n\nThe last question is not on the paper. The examiner leans in and asks it quietly: 'What would you do with power, servant?'",
		loc = "stonegate_supply_shop",
		choices = {
			{ "Say you would protect the people beneath you", "The true answer.", 4, "master", { fx = { insight = 3 } } },
			{ "Say you would never be beneath anyone again", "The honest answer.", 0, "master", { fx = { mastery = 3 } } },
			{ "Say whatever he wants to hear", "The clever answer.", -2, "master", { tag = "guile", fx = { qi = 4 } } } } },
	{ "master", "Before the Sect Master", "The Sect Master of the Azure Bell is an old woman with a face like a closed book. She hears it all: the ledger, the furnace, Elder Kong. Then she says, very calmly, 'I know.'\n\nShe has always known. The sect's strength is built on that cellar. 'The question,' she says, 'is what you will do now that you know too.'",
		loc = "lowland_town",
		choices = {
			{ "Challenge her for the sect", "Then the sect needs a new master.", -2, "end", { fight = { name = "The Sect Master of the Azure Bell", realm = 5 }, major = true, flag = "og_hm_challenge", recap = "You challenged the Azure Bell's sect master over the servants' furnace." } },
			{ "Walk out of the sect forever", "A strength built on that is no strength you want.", 6, "end", { flag = "og_hm_left", fx = { insight = 6 }, major = true, recap = "You learned what the Azure Bell's strength was built on, and walked away." } },
			{ "Accept her offer of an inner disciple's robe", "Silence is the price. Power is the payment.", -12, "end", { flag = "og_hm_silence", fx = { qi = 20, mastery = 3 }, major = true, recap = "You accepted an inner disciple's robe in exchange for your silence about the furnace." } } } },
} }

-- ══════════════════════════════ HYBRID: others like you
arc { id = "og_hy", path = "hybrid", title = "Two Bloods, One Name", loc = "border_fort_outpost", nodes = {
	{ "mark", "A Mark on the Wall", "Scratched into the stone of the fort's outer wall, at knee height where nobody looks: the same mark that was tattooed on your arm in the cage. Two circles, overlapping. Someone else got out. Someone left a sign.",
		choices = {
			{ "Follow the marks", "If there are others, find them.", 2, "valley" },
			{ "Scratch the mark out", "Signs lead hunters as easily as friends.", 0, "valley", { flag = "og_hy_careful" } },
			{ "Report it to the fort captain for a reward", "You're free. They aren't your problem.", -8, "hunters", { flag = "og_hy_informer", fx = { stones = 8 } } } } },
	{ "valley", "The Valley of Doors", "The marks lead to a valley where every cave has a door painted on the rock, and behind each door are halfbloods: wolf-eyed children, a woman with scales on her neck, an old man with demon horns he files flat every morning so he can go to market. Thirty of them. They have built a village no map shows.\n\nTheir leader, a tall halfblood called Twice, looks at your tattoo and nods. 'From the cages,' she says. 'Welcome home.'",
		loc = "door_valley",
		choices = {
			{ "Stay", "For the first time, you're not the strange one.", 6, "hunters", { flag = "og_hy_home" } },
			{ "Teach them to fight", "The hunters will come. They always come.", 2, "hunters", { fx = { mastery = 2 }, flag = "og_hy_teacher" } },
			{ "Leave in the morning", "You don't belong anywhere. Not even here.", -2, "hunters" } } },
	{ "hunters", "The Hunters Come", "The hunters who caged you come up the valley at dawn with nets, dogs and a writ from the Red Dynasty that says halfbloods are property. Their captain is the same man who held your cage keys.\n\nHe sees you, and smiles. 'There you are,' he says. 'I was hoping you'd lead us somewhere.'",
		loc = "halfblood_war",
		choices = {
			{ "Fight beside the village", "Not one more of you goes into a cage.", 4, "after", { fight = { name = "The cage-captain and his hunters", realm = 1 }, flag = "og_hy_defended" } },
			{ "Lead the village out the back way while others hold the gate", "Somebody has to make sure there's a village left.", 6, "after", { flag = "og_hy_led", fx = { harmony = 4 } } },
			{ "Surrender yourself, if he spares the rest", "Your cage for their freedom.", 8, "after", { flag = "og_hy_traded", tag = "sacrifice", fx = { hp = -20 } } } } },
	{ "after", "What a Name Is", "When it's over, Twice brings you a bowl of rice and sits beside you on the burned grass. 'They gave us numbers in the cages,' she says. 'Out here we pick our own names. Most of us take two: one for each blood.' She looks at you. 'What are yours?'",
		loc = "halfblood_wild_valley",
		choices = {
			{ "Choose two names, one for each blood", "Both halves are you.", 6, "end", { flag = "og_hy_twonames", fx = { insight = 6, harmony = 4 }, recap = "You chose two names, one for each blood, in the Valley of Doors." } },
			{ "Choose one, and bury the other blood", "Pick a side. The world will make you anyway.", -2, "end", { flag = "og_hy_onename", fx = { mastery = 4 }, recap = "You chose one blood and buried the other." } },
			{ "Choose a name nobody has ever had", "Not human, not beast. Something new.", 4, "end", { flag = "og_hy_newname", fx = { qi = 8, insight = 4 }, recap = "You named yourself something new, neither blood's." } } } },
} }

-- ══════════════════════════════ ROOTLESS: the nobody they follow
arc { id = "og_nn", path = "none", title = "The Nobody They Follow", loc = "refugee_road", nodes = {
	{ "follow", "They Start Following You", "It begins with one old woman who walks behind you because you walk fast and she thinks you know where you're going. Then her grandson. Then a family whose cart broke. By the end of the week there are sixty refugees walking behind you, and every time you stop, they stop.\n\nYou don't know where you're going. You'd like that to be very clear. Nobody is listening.",
		choices = {
			{ "Lead them, since they insist", "Sixty people need somebody. Apparently it's you.", 4, "river", { flag = "og_nn_leader" } },
			{ "Tell them to go their own way", "You can barely look after yourself.", 0, "river", { flag = "og_nn_refused" } },
			{ "Sell them to a labour camp", "Sixty strong backs. Someone will pay.", -15, "warlord", { flag = "og_nn_sold", fx = { stones = 20 } } } } },
	{ "river", "The River Crossing", "The bridge at Riverbend has been taken by a toll-keeper with twenty men and no mercy: a silver piece a head, or swim. Sixty refugees have maybe three silver pieces between them. The river is in flood.",
		loc = "riverbend_town",
		choices = {
			{ "Fight the toll-keeper", "Twenty men. Sixty desperate ones behind you.", -2, "warlord", { fight = { name = "The toll-keeper of Riverbend", realm = 0 } } },
			{ "Find another way across", "Every river has a ford if you walk far enough.", 2, "warlord", { fx = { hp = -10, insight = 3 } } },
			{ "Trade your own cultivation for their passage", "Pour your qi into the bridge guard's broken leg. A cure for a crossing.", 6, "warlord", { fx = { qi = -12, harmony = 4 } } } } },
	{ "warlord", "The Warlord's Offer", "Past the river, the land belongs to General Tan, who keeps the peace by owning everything in it. He looks at the refugees the way a farmer looks at a field.\n\n'They can settle,' he says. 'In my villages. Working my land. And you'll serve me, because they follow you, and I want what follows you.'",
		loc = "waystation_inn",
		choices = {
			{ "Accept, for their sake", "A roof and a master is better than a road and none.", 2, "town", { flag = "og_nn_tan" } },
			{ "Refuse, and keep walking", "There is always another valley.", 2, "town", { flag = "og_nn_free" } },
			{ "Challenge the general", "Nobody owns these people.", -2, "town", { fight = { name = "General Tan", realm = 2 }, flag = "og_nn_beat_tan" } } } },
	{ "town", "The Ghost Town", "At the end of the road there is a town with no one in it: whole houses, a dry well, a temple with its doors standing open. Abandoned in a plague forty years ago. The refugees stand at the edge of it, afraid to go in, afraid to walk away.\n\nThey look at you. They always look at you.",
		loc = "abandoned_village_hall",
		choices = {
			{ "Walk in first", "Somebody has to.", 4, "home" },
			{ "Burn it and build new", "Nothing good lives in a plague town.", 0, "home", { fx = { insight = 2 } } },
			{ "Walk on, and leave them here", "You got them this far. The rest is theirs.", 0, "home", { flag = "og_nn_left_them" } } } },
	{ "home", "The Unwritten Town", "A year later the ghost town has a new name, painted on a new sign: whatever the refugees decided to call it. You didn't get a vote. The well has water. The temple has a fat cat in it. Children who had never stopped walking have learned to sit still.\n\nThe old woman who first walked behind you brings you tea every morning, as if that was always the arrangement.",
		loc = "unwritten_road",
		choices = {
			{ "Stay and be their headman", "A nobody with a town.", 6, "end", { flag = "og_nn_headman", fx = { harmony = 8 }, recap = "You led sixty refugees to a ghost town and made it home." } },
			{ "Leave the town to them and walk on", "You were always a road, not a house.", 2, "end", { flag = "og_nn_roadwalker", fx = { insight = 6 }, recap = "You left the town you founded and walked on." } } } },
} }

return M
