-- XianOrigins2 (v21): the rest of the beginnings, and the roads you take by doing nothing.
--   * Architect -> The Unfinished City; Weaver -> The Loose Thread (the two base paths opened by rebirth)
--   * every one of the 26 hybrids wakes somewhere of its own, with its own trouble and two endings of its own
--   * WAIT roads: on chapters where choosing nothing is allowed, "Do nothing" is a choice with its own road
--   * the Watcher: let enough things pass and Xian comes to ask why (three visits, and an ending of its own)
-- XianOrigins merges this in at load (W.merge) and calls W.post(STEPS) at the end of its install.
local W = {}

local function c(title, desc, to, karma, flag, major) return { title = title, desc = desc, leadsTo = to, karma = karma or 0, flag = flag, major = major or nil } end

-- ════════════════════════════════════════ ARCHITECT and WEAVER
W.SAGAS = {
	architect = { name = "The Unfinished City", first = "ar_wake" },
	weaver = { name = "The Loose Thread", first = "wv_wake" },
}
W.VARIANTS = {
	architect = { { id = "o_architect", title = "Open your eyes", desc = "Wet mortar, a carved number by your head, and a city stopped halfway up the sky.", karma = 0, nextStep = "ar_wake", location = "nine_stair_city" } },
	weaver = { { id = "o_weaver", title = "Open your eyes", desc = "Red threads running from your fingers to everyone in the room.", karma = 0, nextStep = "wv_wake", location = "fate_loom_temple" } },
}
W.CH = {
architect = {
	{ "ar_wake", "Laid in the Foundation", "nine_stair_city",
		"You wake lying in wet mortar, set into the foundation of a city like a cornerstone. Someone has carved a number into the stone beside your head: nine. Above you climb eight finished stairs of a city built for giants, and a ninth that stops in mid-air.\n\nA woman in a mason's apron pulls you out by the collar. 'Every hundred years the city lays down a new heart,' says Master Ruan Ji of the Masons' Guild. 'This time it laid down you. Congratulations, cornerstone. Do you know how to hold up a city?'",
		{ c("Join the Masons' Guild", "Learn the city from the people who keep it standing.", "ar_guild", 2, "o_ar_guild"),
			c("Climb the unfinished stair", "Go and see where the city stops.", "ar_plans", 0, "o_ar_climb"),
			c("Walk out of the city gate", "You are nobody's cornerstone. There is a mining town on the horizon.", "ironveil_arrive", 0, "o_ar_left") } },
	{ "ar_guild", "The Masons' Guild", "guild_workshop_town",
		"The Guild works in shifts that never end: patching cracks, re-cutting runes, feeding the great formation that keeps eight stairs of stone from crushing the valley. Ruan Ji teaches you to read stone the way other people read faces. Load. Strain. Lies.\n\nOn your tenth night you notice the runes do not hold the city up by themselves. Every rune drinks from a pipe, and every pipe runs down the mountain, toward the farms.",
		{ c("Follow the pipes down the mountain", "Find out what the city drinks.", "ar_drain", 3, "o_ar_pipes"),
			c("Ask Ruan Ji about the pipes", "She will tell you the truth. She always does. That is what frightens you.", "ar_tower", 0, "o_ar_asked"),
			c("Study the old temple's stones for a better way", "The mountain temple was built without pipes. How?", "temple_arrive", 0, "o_ar_temple") } },
	{ "ar_plans", "The Ninth Stair", "ninth_stair_peak",
		"The ninth stair ends in air, and in the air, carved in light that only you can see, is the original plan. The builders never meant the city to drink. The ninth stair was meant to turn every pipe around, so the city would give back more than it took. They died before they could finish it.\n\nThe plan's last line looks a great deal like the seals people describe on the Sealed Throne.",
		{ c("Take the plan to the Guild", "They should know what their city was meant to be.", "ar_redesign", 6, "o_ar_shared"),
			c("Keep it, and build it your own way", "You are the cornerstone. It is your city.", "ar_tower", -4, "o_ar_kept"),
			c("Follow the seal to the Sealed Throne", "Whoever built this built that. The Throne is the same design.", "throne_gate", 0, "o_ar_throne", true) } },
	{ "ar_drain", "Lowfield", "lowfield_village",
		"At the bottom of the pipes is Lowfield. The rice is grey. The children are grey. Headman Dou shows you the place where the pipe enters the ground and says, without anger, that it has been like this since his grandfather's grandfather. 'The city needs to drink,' he says. 'Everyone says so.'\n\nA little girl gives you a grey flower. It crumbles in your hand.",
		{ c("Promise them a city that gives back", "Go up the mountain and redraw it.", "ar_redesign", 8, "o_ar_promise", true),
			c("Break the pipes tonight", "The city can learn to stand on its own or not at all.", "ar_fall", 2, "o_ar_broke"),
			c("Tell them it is the price of the city", "It is. It is also a lie that you could live with.", "ar_tower", -10, "o_ar_price") } },
	{ "ar_redesign", "Drawn Again", "guild_workshop_town",
		"For a season you draw. The new plan turns the pipes around one by one, so the city slowly stops drinking and starts to breathe. Ruan Ji reads every page. She is quiet for a long time.\n\n'If you are wrong,' she says, 'eight stairs fall on Lowfield and everyone in it. If you are right, the Guild spends a hundred years undoing what it spent a thousand doing. I am not sure which frightens me more.'",
		{ c("Win Ruan Ji over and build it together", "Slowly, carefully, with everyone.", "ar_end_city", 12, "o_ar_together", true),
			c("Build it over the Guild's objections", "There is no time for a hundred years.", "ar_fall", 0, "o_ar_alone") } },
	{ "ar_tower", "The Tower Above the Clouds", "ninth_stair_peak",
		"Ruan Ji shows you her own plan. Finish the ninth stair, yes, but upward: drain not one valley but the whole province, and lift the city into the clouds, where heaven would have to treat it as an equal. 'A city that stands with the immortals,' she says, eyes bright. 'You would be its heart for ten thousand years.'\n\nThe last stone sits in your hand. It is very light.",
		{ c("Lay the last stone", "Raise the city into heaven, whatever it drinks to get there.", "ar_end_tower", -25, "o_ar_tower", true),
			c("Bring it down before it is finished", "Some things should never be completed.", "ar_fall", 4, "o_ar_stop"),
			c("Change the plan at the last minute", "Lay the stone, but lay it the builders' way.", "ar_redesign", 6, "o_ar_switch") } },
	{ "ar_fall", "The Stone Comes Down", "ruined_stair_ruin",
		"The city cracks from the top. Stair after stair shrugs, groans and begins to slide. In the streets, a hundred thousand people look up. Below them, Lowfield looks up too.\n\nYou are the cornerstone. For a moment, maybe, you could hold it.",
		{ c("Hold up the falling stair until it is empty", "With your back, your Qi, everything.", "ar_end_ruin", 15, "o_ar_held", true),
			c("Walk away through the dust", "You did your part. The Three Winds are calling.", "crossroads", -5, "o_ar_walked") } },
	{ "ar_p_set", "Set in Stone", "nine_stair_city",
		"You lie back down in the mortar and let it set around you. It is warm. It hums. The city builds itself around its new heart: a street over your feet, a temple over your chest. Days pass like hours. Ruan Ji visits every evening and sits on the step above your face.\n\n'Most cornerstones climb out,' she says. 'You're the first who seems to like it down there.'",
		{ c("Climb out, finally", "The city can wait. You want to see it.", "ar_guild", 0, "o_ar_climbed_out"),
			c("Let the city use you", "If it needs a heart, give it one. Ask no questions.", "ar_tower", -6, "o_ar_used") } },
	{ "ar_end_city", "The City That Breathes", "nine_stair_city", ending = "The City That Breathes",
		"It takes ninety years. Pipe by pipe, the city stops drinking. Lowfield's rice turns green, then gold. The ninth stair is finished at last, a crooked one, built by a thousand hands from both ends of the pipes. Ruan Ji lives to see it and complains that it is not straight.\n\nThe city still needs a heart. It has one. It just doesn't hurt anybody any more." },
	{ "ar_end_tower", "The Tower Above the Clouds", "ninth_stair_peak", ending = "The Tower Above the Clouds",
		"The city rises. It rises past the birds and the weather and the mountain peaks, and the immortals come out of their palaces to stare. Below it the province is a grey plain where nothing grows.\n\nYou are its heart for ten thousand years. You can feel every step of every citizen. You cannot feel the province at all." },
	{ "ar_end_ruin", "Let It Fall", "ruined_stair_ruin", ending = "Let It Fall",
		"You hold the stair until the last citizen is out, and then you let it fall. The city comes down in a long slow roar, and when the dust settles there is a hill of carved stone in the valley, and the pipes run dry.\n\nIn a hundred years the hill is a forest. Lowfield's children climb it to find old runes in the moss and make up stories about the cornerstone who chose the valley over the sky." },
	{ "ar_end_stone", "The Cornerstone", "nine_stair_city", ending = "The Cornerstone",
		"You never climb out. The city grows over you, and you grow into it: every crack you feel, every street you know. People forget there was ever a person under the temple floor. Children leave flowers on one particular step without knowing why.\n\nThe city stands for ten thousand years. You never did anything. You held." },
},
weaver = {
	{ "wv_wake", "Woken on the Loom", "fate_loom_temple",
		"You wake tangled in thread. Not cloth: fate. Red lines run from your fingers to every person in the room, and every line hums. An old blind woman cuts you free with a bone needle.\n\n'You replaced me early,' says Weaver Sang Yu. 'I am dying. And there is a loose thread you will have to deal with first. A baker's girl in the town below, Ming, nine years old. The Loom says she dies tomorrow at noon. The Loom has never been wrong.'",
		{ c("Learn the Loom from Sang Yu", "Understand the rules before you break any.", "wv_loom", 0, "o_wv_learn"),
			c("Go and find Ming", "Right now. Before noon.", "wv_ming", 3, "o_wv_ming"),
			c("Pull your own thread and follow it", "It runs out of the temple, toward a healer on the road.", "sage_encounter", 0, "o_wv_own") } },
	{ "wv_loom", "Warp and Weft", "fate_loom_temple",
		"The Loom fills a hall the size of a valley. Sang Yu teaches you its first law with her fingers on yours: the cloth must stay the same size. 'To save a thread, cut another,' she says. 'Every rescue is a death somewhere else. That is why weavers do not rescue.'\n\nHigh up in the Loom, one thread is thicker than all the others, and it runs straight up through the ceiling.",
		{ c("Find a thread worth cutting", "Somewhere there must be a life that weighs less than a child's.", "wv_cut", -15, "o_wv_cutter"),
			c("Tie Ming's thread to your own", "The cloth stays the same size if the knot is yours.", "wv_knot", 10, "o_wv_knotter", true),
			c("Climb the thick thread", "Who wove the Loom?", "wv_xian", 0, "o_wv_climb") } },
	{ "wv_ming", "The Baker's Daughter", "riverbend_town",
		"Ming has flour on her nose and an opinion about everything. Her thread is frayed almost through. Tomorrow at noon a cart will lose a wheel on the hill above the bakery. You can see it as clearly as the flour.\n\nShe offers you a bun, because you look hungry. You are. You take it.",
		{ c("Tie her thread to yours", "Share whatever is coming.", "wv_knot", 10, "o_wv_knotter", true),
			c("Cut the carter's thread instead", "He is old and unkind. The cloth stays the same size.", "wv_cut", -15, "o_wv_cutter"),
			c("Just push her out of the way at noon", "With your hands, like a person. Fate can argue.", "wv_unravel", 4, "o_wv_pushed", true) } },
	{ "wv_cut", "The Other Thread", "riverbend_town",
		"You cut the carter's thread. Ming lives. The carter dies in his sleep, peacefully, and his three grandchildren come to the funeral and you stand at the back and do not cry. That night, in the Loom, you see something you had not seen before: the cut end of the thread is being eaten. Something at the centre of the Loom grows fatter every time a weaver cuts.",
		{ c("Keep cutting", "You can fix everything. You only need to choose well.", "wv_spider", -20, "o_wv_kept_cutting"),
			c("Never again. Burn the Loom.", "Whatever is at the centre does not get fed again.", "wv_unravel", 8, "o_wv_burn", true),
			c("Follow the eaten thread to its source", "Who is eating?", "wv_xian", 0, "o_wv_follow") } },
	{ "wv_knot", "Two Threads, One Knot", "riverbend_town",
		"You tie the knot at dawn. At noon the cart loses its wheel, and it misses Ming by the width of a bun, and something hits you in the chest from nowhere and you sit down hard in the street. Half your years are hers now. She doesn't know. She thinks you tripped.\n\nIn the Loom, every frayed thread you look at seems to be asking you something.",
		{ c("Tie every loose thread to someone", "If one knot works, a thousand could.", "wv_unravel", 15, "o_wv_many_knots", true),
			c("Mend only what you can carry", "One knot at a time, for the rest of your shortened life.", "wv_end_mended", 8, "o_wv_one_knot") } },
	{ "wv_unravel", "The Loom Unravels", "fate_loom_temple",
		"The Loom shudders, and a thread somewhere near the bottom slips loose, and then another, and then the whole bottom row. Fate is coming undone. In the town below, a fortune-teller screams. A woman finds nine coins in a row. A man who was always going to be a coward runs into a fire and comes out carrying a child.\n\nSang Yu, dying, laughs. 'Well,' she says. 'Now you have done it.'",
		{ c("Let every thread go loose", "No more fate. Only people.", "wv_end_free", 6, "o_wv_free", true),
			c("Weave it again, kinder", "A fate, but a better one.", "wv_end_mended", 6, "o_wv_reweave"),
			c("Follow the loosest thread to the Three Winds", "Where it goes, something big is happening.", "crossroads", 0, "o_wv_loose") } },
	{ "wv_xian", "Who Wove the Loom", "loom_archive",
		"The thick thread runs up through the ceiling, through the clouds, and ends in a hand. The hand belongs to Xian, who is asleep, and who has been dreaming the Loom for a very long time. Wrapped around Xian's fingers is the thread that eats: Xian's own appetite for stories.\n\nThe centre of the Loom is empty. Someone could sit there.",
		{ c("Take the centre of the Loom", "If someone must hold fate, it may as well be you.", "wv_spider", -15, "o_wv_centre"),
			c("Cut the Loom free of Xian", "Let the god dream something else.", "wv_unravel", 8, "o_wv_cut_xian", true),
			c("Follow the thread to the Sealed Throne", "Xian's thread passes through it on the way down.", "throne_gate", 0, "o_wv_throne") } },
	{ "wv_spider", "The Centre of the Web", "loom_archive",
		"You sit at the centre. Every thread in the world runs through your fingers now. You can feel wars before they start and fortunes before they're made. A tug here and a famine never happens. A tug there and a tyrant never meets the general who would have made him.\n\nIt would be so easy to stay. It would be easy to tug just a little more.",
		{ c("Stay at the centre", "Hold the world's fate. Carefully. Forever.", "wv_end_spider", -25, "o_wv_spider", true),
			c("Climb back out", "Before you like it too much.", "wv_unravel", 6, "o_wv_out") } },
	{ "wv_p_tangle", "The Threads Settle", "fate_loom_temple",
		"You leave the threads alone. Noon comes. Somewhere below a cart loses a wheel, and the Loom hums, satisfied, and one small thread goes dark.\n\nSang Yu puts her hand on your shoulder. 'Now you know what we are,' she says gently. 'We are not heroes. We are the ones who keep the cloth the same size. Most weavers cry the first time. Some never stop.'",
		{ c("Learn to be what the Loom wants", "Steady hands. No rescues.", "wv_loom", -4, "o_wv_obey"),
			c("Never again", "The next loose thread, you pull.", "wv_unravel", 6, "o_wv_never") } },
	{ "wv_end_mended", "The Tapestry Mended", "fate_loom_temple", ending = "The Tapestry Mended",
		"You spend your shortened life knotting. Not every thread: only the ones you can carry. When you die, at forty, the Loom is full of small knots, and every one of them is a person who got a second chance because someone shared their years.\n\nMing becomes the next weaver. She ties her first knot the day after your funeral." },
	{ "wv_end_free", "Every Thread Loose", "fate_loom_temple", ending = "Every Thread Loose",
		"The Loom comes apart into a pile of red thread on the temple floor, and fate ends. Fortune-tellers go out of business. Heroes stop being chosen and start choosing. Some people are terrified. Most people barely notice, because it turns out they were deciding most things themselves all along.\n\nYou keep one thread, Ming's, tied around your wrist, for luck. Not fate. Luck." },
	{ "wv_end_spider", "The Spider at the Centre", "loom_archive", ending = "The Spider at the Centre",
		"You stay. The world becomes very orderly: no famines, no surprise wars, no unlucky children under carts. No surprises of any kind. People live long, careful lives along threads they cannot see.\n\nSometimes a thread twitches, as if someone at the other end wants something different. You smooth it out. Gently. Always gently." },
	{ "wv_end_loom", "The Loom's Faithful Hand", "fate_loom_temple", ending = "The Loom's Faithful Hand",
		"You become the weaver Sang Yu was, and then a better one: steady, patient, never rescuing, never cutting a thread that was not due. The cloth stays the same size for three hundred years.\n\nYou are the most faithful hand the Loom ever had. You keep a list, in a drawer, of every thread you let go dark. It is very long. You read it every night." },
},
}

-- ════════════════════════════════════════ PASSIVE ROADS for the first five beginnings (new chapters)
W.EXTRA = {
demon = {
	{ "dm_p_silence", "Three Days of Silence", "lantern_catacomb_cave",
		"You say nothing. For three days you say nothing at all, and the cult argues about what that means. Hierophant Mo Rui decides that a silent god is a hungry one. On the third night they bring Lian in chains and a village boy with a garland on his head, lay them at the foot of the altar like a meal, and wait.\n\nThree hundred people are holding their breath.",
		{ c("Speak, finally", "Tell them who you are. Or who you will be.", "dm_vessel", -2, "o_dm_spoke"),
			c("Free them while the cult sleeps", "Quietly. Gods are allowed to be quiet.", "dm_mercy", 8, "o_dm_freed_quiet"),
			c("Eat", "It is what they want. It is what you want.", "dm_ascend", -30, "o_dm_ate", true) } },
	{ "dm_p_idol", "The God Who Never Moved", "lantern_temple",
		"You do not move, and the cult builds a temple around your stillness. They decide what you want: more lanterns, more converts, more villages. Every decision is made in your name and none of them by you. The cult grows. Somewhere outside, villages burn in your honour.\n\nMo Rui kneels before you each dawn. 'Your will be done,' she says, and smiles, because your will is hers.",
		{ c("Move, at last", "Stand up from the throne they built you.", "dm_lord", -4, "o_dm_moved"),
			c("Whisper one command: go home", "One sentence. See if they listen.", "dm_mercy", 10, "o_dm_whisper") } },
	{ "dm_end_idol", "The Silent God", "lantern_temple", ending = "The Silent God",
		"You never move again. The Red Lantern becomes the largest faith in the south, and none of its holy wars, temples or tithes are ever your idea. Scholars argue for centuries about what the silent god truly wanted.\n\nYou wanted nothing. You watched. Every lantern was lit in your name, and you never once said yes, and never once said no." },
},
beast = {
	{ "bt_p_pack", "Carried by the Pack", "grey_moon_forest",
		"You neither fight nor run. You eat when the pack eats and sleep when it sleeps, and the pack carries you the way a river carries a leaf. Seasons go by. Ash-Eye grows grey around the muzzle. Iron-Tooth grows old and mean. The cubs you were born with have cubs.\n\nOne morning the wind smells of iron and smoke, and the pack looks at you, as if you might know what to do.",
		{ c("Follow the iron smell", "Somebody has to.", "bt_nets", 0, "o_bt_followed"),
			c("Lead the pack to the Council", "The great beasts will know.", "bt_council", 2, "o_bt_led") } },
	{ "bt_p_moon", "The Wolf Who Watched the Moon", "moon_hill_wild",
		"Every full moon you take human shape, and every full moon you do nothing with it. You sit on a hill above the town and watch its lights. Once a year a girl with a bow climbs the hill and sits a little way off and watches them with you. Neither of you speaks.\n\nThis year she has grey in her hair. This year she says, without looking at you: 'I know what you are.'",
		{ c("Speak to her, at last", "Two legs and four, on one hill.", "bt_bridge", 6, "o_bt_spoke") } },
	{ "bt_end_moon", "The Moon-Watcher", "moon_hill_wild", ending = "The Moon-Watcher",
		"You never speak. She keeps coming, until one year she doesn't, and the next year her daughter does. Wolves and people go on hunting each other below the hill, and nothing you could have changed is changed.\n\nBut on that hill, one night a year, for a hundred years, two kinds of creature sit together and watch the same lights, and nobody gets hurt." },
},
human = {
	{ "hm_p_broom", "Head Down, Broom Moving", "azure_bell_temple",
		"You keep your head down. You sweep. Years go by in courtyards. Little Tan becomes an outer disciple and stops saying hello. Gu Han becomes an elder. The well keeps eating one servant a year, and every year you sweep around it.\n\nThen, one winter morning, Elder Qing stops in front of your broom and smiles kindly. 'You,' he says. 'You've been very good. Come with me to the well.'",
		{ c("Run", "Down the mountain, broom and all.", "hm_town", 0, "o_hm_ran"),
			c("Shout what you know, here, in the courtyard", "Everyone is watching. Make them listen.", "hm_justice", 8, "o_hm_shouted", true) } },
	{ "hm_end_well", "Swept Away", "azure_bell_temple", ending = "Swept Away",
		"You go quietly. The founder lives another year. The sect never knows your name, because servants' names are not written down.\n\nBut Little Tan, now an elder himself, finds your broom propped against the well, and something in her breaks open. Thirty years later, when she is Sect Master, the well is filled in with stone. She never says why." },
},
hybrid = {
	{ "hy_p_cell", "The Long Cell", "border_fort_outpost",
		"You wait in the cage. Weeks become months. One by one, Seal-Master Wen takes the other halfbloods out and brings them back with one blood cut away: calmer, smaller, grateful. The antlered boy comes back without antlers. He thanks Wen for it.\n\nThen it is your turn. Wen unlocks your door and holds out a hand. 'You never chose,' Wen says. 'So I will choose for you. It doesn't hurt much.'",
		{ c("Wake up, finally: free them", "Not your turn. Not anybody's.", "hy_cages", 10, "o_hy_woke", true) } },
},
none = {
	{ "nn_p_drift", "Where the Road Goes", "refugee_road",
		"You let the crowd carry you. You go where the road goes, eat what people share, sleep where people stop. The road goes south, then west, then nowhere in particular. You learn the names of a hundred strangers and forget them. Nobody needs you. Nobody hurts you.\n\nOne evening the road forks, and for once the crowd splits, and you have to go one way or the other.",
		{ c("Follow Granny Pei's cart", "She shouts at you to push. You push.", "nn_village", 4, "o_nn_drift_pei"),
			c("Follow the cultivators' banners", "Something big is happening where they are going.", "crossroads", 0, "o_nn_drift_banners"),
			c("Sit down by the fork", "The road can go on without you.", "nn_ditch", 0, "o_nn_drift_sat") } },
	{ "nn_end_drift", "Carried All the Way", "refugee_road", ending = "Carried All the Way",
		"You go where the road takes you, all your life. A town here, a winter there, a wife for a while, a trade, a funeral. You never cultivate past the first stage. You never meet anyone in a song.\n\nWhen you die, an old woman who once shared a blanket with you on the refugee road lights incense, and cannot remember your name, and remembers that you were kind." },
},
}

-- ════════════════════════════════════════ WAIT: going on without choosing (chapter id -> the road of doing nothing)
local function wt(title, desc, to, karma, flag) return { title = title, desc = desc, leadsTo = to, karma = karma or 0, flag = flag } end
W.WAIT = {
	-- the Red Lantern
	dm_wake = wt("Lie still and say nothing", "A god does not have to answer.", "dm_p_silence", 0, "o_dm_silent"),
	dm_doctrine = wt("Listen, and answer nothing", "Let them wonder what you think.", "dm_p_silence", 0, "o_dm_silent"),
	dm_vessel = wt("Sit on the bone throne and do nothing", "Let them decide what their god wants.", "dm_p_idol", -2, "o_dm_idle"),
	dm_flight = wt("Hide in the catacombs until they find you", "They will find you.", "dm_heretic", 0, "o_dm_hid"),
	dm_heretic = wt("Wait in the cage", "Someone will come for you. It will not be a friend.", "dm_rite", 0, "o_dm_waited"),
	dm_rite = wt("Watch the knife fall", "Do not stop it. Do not do it. Watch.", "dm_p_idol", -10, "o_dm_watched_rite"),
	dm_coup = wt("Let the knives decide", "Whoever wins can have the cult.", "dm_p_idol", -2, "o_dm_let_knives"),
	dm_mercy = wt("Keep your head down in Ashfall", "Maybe the lanterns will not come.", "dm_siege", 0, "o_dm_head_down"),
	dm_siege = wt("Hide in the well-house while it burns", "Survive. Only survive.", "dm_p_idol", -10, "o_dm_hid_well"),
	dm_ascend = wt("Let the crack call you down", "Don't decide. Fall.", "dm_mouth", -3, "o_dm_fell"),
	dm_mouth = wt("Stand still while the door opens itself", "It does not need your help. Only your silence.", "dm_end_sovereign", -20, "o_dm_let_door"),
	dm_lord = wt("Let the cult rule itself", "You wear the crown. They do the rest.", "dm_p_idol", -4, "o_dm_figurehead"),
	dm_war = wt("Let your generals finish it", "You don't have to watch.", "dm_end_dynasty", -10, "o_dm_generals"),
	dm_p_silence = wt("Stay silent", "Whatever they do next, they do without you.", "dm_p_idol", -8, "o_dm_silent2"),
	dm_p_idol = wt("Never move", "Not today. Not ever.", "dm_end_idol", -4, "o_dm_never_moved"),
	-- the Grey Moon
	bt_wake = wt("Curl up and go back to sleep", "The den is warm. Let the pack decide what you are.", "bt_p_pack", 0, "o_bt_slept"),
	bt_rank = wt("Keep your head low", "Not top dog. Not bottom. Nobody.", "bt_p_pack", 0, "o_bt_low"),
	bt_lore = wt("Sit with the song and do nothing", "Prophecies can wait.", "bt_p_moon", 0, "o_bt_sat"),
	bt_lone = wt("Lie in the leaves until the pack finds you", "They always do.", "bt_p_pack", 0, "o_bt_found"),
	bt_nets = wt("Wait for someone else to strike", "The pack is angry. Let it be angry without you.", "bt_war", -5, "o_bt_let_pack"),
	bt_alpha = wt("Let the strong ones argue", "Someone will be king. It need not be you.", "bt_council", 0, "o_bt_no_king"),
	bt_council = wt("Say nothing at the council", "Let the great beasts talk.", "bt_p_moon", 0, "o_bt_quiet_council"),
	bt_bridge = wt("Let the years pass", "Maybe the bridge builds itself.", "bt_p_moon", 0, "o_bt_years"),
	bt_war = wt("Run into the deep wood", "Let the teeth and the steel finish without you.", "bt_end_feral", -4, "o_bt_fled"),
	bt_p_pack = wt("Stay where the pack carries you", "Leaf on a river.", "bt_p_moon", 0, "o_bt_leaf"),
	bt_p_moon = wt("Say nothing, again", "Another year. Another moon.", "bt_end_moon", 0, "o_bt_never_spoke"),
	-- the Azure Bell
	hm_wake = wt("Keep your head down", "Servants who are noticed end up in wells.", "hm_p_broom", 0, "o_hm_head_down"),
	hm_trial = wt("Fail quietly", "Ring the bell badly. Stay a servant.", "hm_p_broom", 0, "o_hm_failed"),
	hm_secret = wt("Forget what you saw", "Wells are wells. Brooms are brooms.", "hm_p_broom", -4, "o_hm_forgot"),
	hm_rise = wt("Let the elders decide", "Your betters know best. Probably.", "hm_succession", 0, "o_hm_deferred"),
	hm_justice = wt("Say nothing at the trial", "Someone else can be brave.", "hm_rise", -6, "o_hm_silent_trial"),
	hm_town = wt("Go back up the mountain", "The town is not your problem.", "hm_p_broom", -2, "o_hm_went_back"),
	hm_militia = wt("Pay the tithe and go home", "Every year. Quietly.", "hm_p_broom", -2, "o_hm_paid"),
	hm_succession = wt("Abstain", "Let the bell choose without you.", "hm_end_justice", 0, "o_hm_abstained"),
	hm_p_broom = wt("Go with him", "You have always done as you were told.", "hm_end_well", 0, "o_hm_went_quietly"),
	-- the Twofold Seal
	hy_wake = wt("Sit still in the cage", "Let the bloods argue. Let the Hall wait.", "hy_p_cell", 0, "o_hy_still"),
	hy_sealmaster = wt("Give no answer", "Wen can wait. You can wait longer.", "hy_p_cell", 0, "o_hy_no_answer"),
	hy_break = wt("Hide until the fires die down", "Then see who is left.", "hy_cages", 0, "o_hy_hid"),
	hy_cages = wt("Let the children decide where to go", "They are not yours to lead.", "hy_both", 0, "o_hy_let_children"),
	hy_both = wt("Wait and see what the word becomes", "Some words take years to say.", "hy_refuge", 0, "o_hy_waited"),
	hy_one = wt("Live as chosen, quietly", "Never speak of the other half again.", "hy_end_one", 0, "o_hy_quiet"),
	hy_refuge = wt("Let the banners come", "Whatever happens to the valley, happens.", "hy_war", 0, "o_hy_banners"),
	hy_war = wt("Let the stronger banner take you", "Stop resisting.", "hy_end_one", -4, "o_hy_taken"),
	hy_p_cell = wt("Take Wen's hand", "Let someone else choose who you are.", "hy_one", 0, "o_hy_took_hand"),
	-- the Rootless Road
	nn_wake = wt("Sit in the ditch and watch the road", "Everyone else is going somewhere.", "nn_p_drift", 0, "o_nn_watched"),
	nn_road = wt("Let the crowd decide", "Go where the most feet go.", "nn_p_drift", 0, "o_nn_crowd"),
	nn_ahead = wt("Let the horse choose the road", "Drop the reins.", "nn_p_drift", 0, "o_nn_reins"),
	nn_ditch = wt("Sit until the road speaks", "It might. You have time.", "nn_nameless", 0, "o_nn_sat"),
	nn_village = wt("Let the seasons pass", "Mudwater will be what Mudwater is.", "nn_flood", 0, "o_nn_seasons"),
	nn_flood = wt("Watch from the hill", "The river will do what rivers do.", "nn_end_drift", -10, "o_nn_watched_flood"),
	nn_nameless = wt("Say nothing to Xian", "Silence is an answer.", "nn_end_nameless", 0, "o_nn_silent_xian"),
	nn_p_drift = wt("Stay on the road", "Wherever it goes.", "nn_end_drift", 0, "o_nn_stayed_road"),
	-- the Unfinished City
	ar_wake = wt("Lie back down in the mortar", "If you are the cornerstone, perhaps you should stay put.", "ar_p_set", 0, "o_ar_lay"),
	ar_guild = wt("Patch cracks and ask nothing", "The city stands. That is enough.", "ar_tower", -4, "o_ar_patched"),
	ar_plans = wt("Leave the plan where you found it", "It has waited a thousand years.", "ar_p_set", 0, "o_ar_left_plan"),
	ar_drain = wt("Go back up the mountain", "Lowfield has lived like this for generations.", "ar_tower", -6, "o_ar_went_up"),
	ar_redesign = wt("Wait for Ruan Ji to decide", "It is her Guild.", "ar_tower", 0, "o_ar_waited"),
	ar_tower = wt("Do nothing, and let Ruan Ji lay it", "Your hands stay clean. Your city rises.", "ar_end_tower", -15, "o_ar_let_ruan"),
	ar_fall = wt("Stand still in the falling city", "Whatever happens, you are part of it.", "ar_end_stone", 0, "o_ar_stood"),
	ar_p_set = wt("Stay set in stone", "Forever, if need be.", "ar_end_stone", 0, "o_ar_stayed"),
	-- the Loose Thread
	wv_wake = wt("Let the threads settle on their own", "The Loom has never been wrong.", "wv_p_tangle", 0, "o_wv_settle"),
	wv_loom = wt("Do as the Loom says", "No rescues. Steady hands.", "wv_p_tangle", -4, "o_wv_obeyed"),
	wv_ming = wt("Stand at the corner at noon, and do nothing", "Watch fate happen.", "wv_p_tangle", -6, "o_wv_watched_noon"),
	wv_unravel = wt("Stand in the unravelling and do nothing", "Let fate decide whether to be fate.", "wv_end_free", 0, "o_wv_let_unravel"),
	wv_spider = wt("Sit very still at the centre", "Do not tug. Do not leave.", "wv_end_spider", -10, "o_wv_still_centre"),
	wv_p_tangle = wt("Pick up the shuttle and weave", "As the Loom wants. For the rest of your life.", "wv_end_loom", -4, "o_wv_faithful"),
}

-- ════════════════════════════════════════ THE WATCHER: Xian comes when you keep letting things pass
W.WATCH = { 4, 9, 15 }
W.WATCH_CH = {
	{ "wt_1", "Xian Notices", "white_room",
		"Between one step and the next, the world stops. Rain hangs in the air. Xian is standing beside you, hands behind its back, looking at the same nothing you are looking at.\n\n'You keep doing nothing,' it says. 'I've been counting. Four times now you stood at the edge of something and let it pass. I brought you into this world to see what you'd do with it. Is this it?'",
		{ c("'Doing nothing is a choice too.'", "It is your life. You'll live it at your own speed.", "__return", 0, "o_wt_defend"),
			c("'I'm watching first. I'll act when I understand.'", "Every master was a student first.", "__return", 2, "o_wt_student"),
			c("'Maybe I don't want your story.'", "Say it to the god's face.", "__return", 0, "o_wt_refuse") } },
	{ "wt_2", "The Unmoved", "white_room",
		"The world stops again. This time Xian shows you a ledger. On one side: everyone you did not help. On the other: everyone you did not harm. The pages are about the same length.\n\n'Nine times,' Xian says. 'Do you know what the world does while you watch it? It goes on. Exactly as it would have without you. I find that fascinating, and a little insulting.'",
		{ c("Promise to act", "Next time, you'll choose.", "__return", 4, "o_wt_promise"),
			c("Keep watching", "The ledger balances. That has to count for something.", "__return", 0, "o_wt_balance") } },
	{ "wt_3", "Nothing, Perfectly", "white_room",
		"The third time, Xian does not stop the world. It just sits down beside you on the edge of it, and the two of you watch it go by together.\n\n'Fifteen,' it says at last. 'You know, every story needs someone who only watches. Someone who remembers it all and never once tips the scale. I've never had one before. I could make you that. You would see everything, for ever, and touch nothing.'",
		{ c("Become the Watcher", "See everything. Touch nothing. For ever.", "wt_end_watcher", 0, "o_wt_watcher", true),
			c("Go back, and act, finally", "You've seen enough.", "__return", 6, "o_wt_acted") } },
	{ "wt_end_watcher", "The One Who Watched", "white_room", ending = "The One Who Watched",
		"You become the Watcher. Every war, every wedding, every quiet act of kindness in a kitchen at midnight: you see it all, and remember it all, and change none of it.\n\nCultivators who reach the highest heavens sometimes feel you there, a stillness behind the stars. They write that the world has a witness. They are right. It is you, and you never once looked away." },
}

-- ════════════════════════════════════════ HYBRIDS: 26 beginnings, one per hybrid
local PN = { architect = "Architect", beast = "Beast", demon = "Demon", human = "Human", weaver = "Weaver" }
local PULL = {
	beast = { "Run, hunt, belong to a pack. Trust your nose.", "the Beast wants to run", 0 },
	demon = { "Take. The hunger is honest, and it is strong.", "the Demon wants to eat", -4 },
	human = { "Remember who you were. Bargain, build, belong.", "the Human wants to go home", 3 },
	architect = { "Draw a line. Make it hold. Order first.", "the Architect wants to build a wall", 0 },
	weaver = { "Pull the thread and see what unravels.", "the Weaver wants to pull a thread", 0 },
}
local DOOR = {
	beast = { "beast_spring", "Follow your nose to a spirit spring", "The beast blood smells clean water far upstream." },
	demon = { "demon_market_path", "Follow the smell of blood-money", "The demon blood knows where the black market is." },
	human = { "ironveil_arrive", "Walk to a human town", "The human blood wants smoke, bread and voices." },
	architect = { "temple_arrive", "Climb to the old mountain temple", "The architect blood wants to study stones older than sects." },
	weaver = { "sage_encounter", "Follow a loose thread to a healer", "The weaver blood sees a thread that needs pulling." },
}
-- key = { wake title, location, wake text, figure, place, threat title, threat text, { unity ending, text }, { power ending, text } }
W.HYB = {
beast_human = { "Raised by the Grove", "elder_grove_forest",
	"You wake in a nest of roots with a fawn asleep against your ribs. Your hands are human. Your nose can smell rain three valleys away. An enormous tortoise with moss for a shell is watching you.\n\n'The grove asked for someone who could speak to both sides of the fence,' says Granny Moss. 'The woodcutters come tomorrow. Do try to be useful.'",
	"Granny Moss", "the Elder Grove", "The Woodcutters' Fire",
	"The woodcutters do not come with axes. They come with fire and a sect's writ: the Elder Grove is to become farmland. Granny Moss will not run; tortoises don't. Behind the smoke, the woodcutters' children are coughing too.",
	{ "The Grove With a Gate", "You make the fire into a border and the border into a gate. Woodcutters may take deadfall; the grove takes nothing. Fifty years later both villages and the forest send someone to your council, and the tortoise still falls asleep in it." },
	{ "Lord of the Green Wild", "You stop being half of anything. The forest rises behind you like a wave, and the woodcutters' village is a grove again within a year. Nobody cuts a tree in that province for a thousand years. Nobody lives there either." } },
beast_weaver = { "The Hound That Smells Tomorrow", "kennel_outpost",
	"You wake in a kennel, on four legs, with a magistrate's tag on your collar and a strange smell in your nose: tomorrow. You can smell which man will steal, which horse will stumble, which child will fall in the ford next spring.\n\nKennel-Master Huo scratches your ears. 'Best tracker the court ever had,' he tells someone. 'Tracks crimes before they happen.'",
	"Kennel-Master Huo", "the Magistrate's kennels", "The Hunt for an Innocent",
	"The Magistrate sends you after a girl who has done nothing yet. You can smell what she will do: in eleven years she will lead a rebellion that burns this court to the ground. Huo holds the leash. The Magistrate holds the warrant. You hold the scent.",
	{ "The Hound Who Changed the Scent", "You track her, find her, and stay. Every year you smell her future and nudge it: a rumour here, a meeting there. In eleven years she leads a reform, not a rebellion. The court survives, smaller and kinder. Nobody thanks the dog." },
	{ "The Hunter of Tomorrows", "You bring her in. Then the next one, and the next. The court never falls, because nothing is ever allowed to happen. The province grows quiet, safe and frozen, and a great hound sleeps by the throne, dreaming of futures it has eaten." } },
architect_beast = { "The Warren Under the Hill", "warren_cave",
	"You wake curled in a burrow that is too well made to be a burrow: arched, drained, ventilated. Claws on your hands, a set-square in your head. Old Bristle, a badger the size of a cart, taps the ceiling approvingly.\n\n'Hunters are digging down from the hill,' she says. 'The young ones say we should run. You look like someone who builds walls instead.'",
	"Old Bristle", "the great warren", "The Diggers",
	"The hunters bring miners and a drilling formation that eats through stone like hot iron through snow. There are three hundred animals in the warren. Your walls will slow the drill for one night.",
	{ "The Hill That Growls", "You build the warren into the hill and the hill into a fortress with no gate a human can use. In time the hunters' grandchildren trade with it through a single window, and nobody remembers that the hill used to be quiet." },
	{ "The Living Wall", "You make every wall a jaw. The miners never come out. The hill grows outward every year, a fortress that hunts, and the animals inside forget what open sky looks like. They are very, very safe." } },
human_weaver = { "The Mender's Shop", "mending_shop_town",
	"You wake at a sewing table with a needle in your hand and a stranger's grief in your lap: it is a coat, and every tear in it is a bad day of his life. Auntie Lo takes the needle back.\n\n'You mend first,' she says. 'Then, maybe, you judge. Customer at the door. The magistrate's son wants his guilt sewn up.'",
	"Auntie Lo", "the mending shop", "The Magistrate's Son",
	"The magistrate's son killed a farmer, racing his father's horse through the market. He wants the guilt sewn shut so he can sleep. The farmer's widow wants the tear torn wider so he never does. Both have paid in advance.",
	{ "The Saint of Small Repairs", "You mend the son's coat only where it will heal him into a better man, and leave one tear open. He spends forty years paying the widow's family back. Your shop becomes the place people go when they want to be fixed, not excused." },
	{ "The Judge With a Needle", "You stop mending and start deciding. Guilt stays open, innocence gets sewn shut, and soon the whole county wears coats you tailored. The county is very just. Nobody in it can change." } },
architect_demon = { "The Prison That Feeds", "bone_prison_shaft",
	"You wake in mortar again, but this mortar is ground bone, and every brick around you has a name carved on it. A tall man jangling with keys helps you up.\n\n'Warden Gaol,' he says. 'The prison grew you. It needed a mason who can hear what the bricks are saying.' Through the walls, faintly, the bricks are saying help.",
	"Warden Gaol", "Nine-Gate Prison", "The Riot of Names",
	"The prisoners riot on the night the moon goes dark, and every brick in Nine-Gate wakes with them and pulls toward the open air. If the prison falls, three hundred murderers go free with it. If it holds, the bricks stay bricks for ever.",
	{ "The Prison of Open Doors", "You rebuild Nine-Gate brick by brick, letting each name go and setting a stone of your own in its place. The new prison has doors that open from the inside for anyone who has changed. Fewer walk out than you'd think. More than anyone else would allow." },
	{ "City of Screams", "You lay one more course on top of the riot, and another, until the prison is a city and the city is a prison. It never falls. Every brick has a name. Some of the names are new." } },
demon_weaver = { "The Thief of Loose Ends", "gambling_den_town",
	"You wake behind a pawnshop counter with a stranger's luck in your pocket: a thread of it, wriggling and warm. Across the counter a merchant is crying, because he has just lost everything he was going to be.\n\n'There's a loose end on everyone,' says Madam Sixfold. 'You're the first I've seen in a hundred years who can just pull.'",
	"Madam Sixfold", "the pawnshop of nine floors", "The Debt Collector of Heaven",
	"Fate notices. A collector in grey comes to the shop with a ledger of every thread you have stolen. It wants them back, with interest: a year of your life for every year you took. Madam Sixfold has already locked the doors.",
	{ "The Thief Who Gave It Back", "You pay the collector in a coin nobody expected: every stolen thread goes back to its owner, with one of your own. You walk out lighter and poorer, and the merchant who cried at your counter names his son after you." },
	{ "The Loose End of Everything", "You steal the collector's own thread. Fate has no one left to send. From that night there are no accidents anywhere. You have them all, in drawers." } },
demon_human = { "The Forbidden Stacks", "shadow_library_archive",
	"You wake between two shelves of forbidden books with ink on your fingers and a hunger for knowing that feels like a stomach. Librarian Yan, eyes bandaged, sets a lamp beside you.\n\n'Every book here costs something to read,' she says. 'A memory, a year, a friend. The scholars upstairs want what's in them. Tonight you decide what you're willing to spend.'",
	"Librarian Yan", "the Forbidden Stacks", "The Book That Reads Back",
	"The deepest book wakes and starts reading the sect instead. Whatever it reads, it erases: names, techniques, a whole hall of elders gone blank. It is coming up the stairs, page by page. It wants to read you most of all.",
	{ "The Library With a Floor", "You close the book with a page of your own life for a bookmark, and write the rule over the door: knowledge, yes, but never a cost paid by someone else. The library grows slower and stranger, and it never eats anyone again." },
	{ "Knowledge Without a Floor", "You let the book read you, and you read it back faster. When it is over there is one book left in the library, and you are it. Scholars come from every sect to ask you questions. You charge what you like." } },
architect_demon_human = { "The Overseer's Heir", "iron_foundry_city",
	"You wake in a bed far too soft, in a city of furnaces, as the heir of Overseer Bao. You know how every gear in the city turns, what every worker is worth, and that the city runs on exactly enough hunger to keep everyone working.\n\n'Order, at any price,' Overseer Bao toasts. 'Tomorrow you put your first man out on the ice road.'",
	"Overseer Bao", "the Iron City foundries", "The Foundry Strike",
	"Ten thousand workers lay down their tools on the coldest night of the year. Overseer Bao wants the leaders put out on the ice road by dawn. The strikers want the furnaces out and the city with them. The city cannot run, or stop, without you.",
	{ "The Iron Charter", "You draw a new city overnight: wages written into the formation, a council of furnace crews, Bao's seal broken. The Iron City runs slower and lives longer. Some call you a tyrant who forgot to be one." },
	{ "Order, at Any Price", "You sign. The gate opens, and shuts. By spring the furnaces burn brighter than ever and the city is perfect, every gear in place. You never sleep in the soft bed again; you sleep in the control room, listening to it turn." } },
architect_human = { "The Bridge That Isn't Finished", "river_bridge_town",
	"You wake on scaffolding over a river a mile wide, holding a plan that is also a prayer. The Bridge Monks have been building the Thousand-Year Bridge for nine hundred and ninety-nine years.\n\nAbbot Lin bows. 'The plan is the prayer,' he says. 'And the plan is missing its last page. You're the last page, apparently.'",
	"Abbot Lin", "the Thousand-Year Bridge", "The Flood Year",
	"The river rises in the thousandth year. The unfinished bridge is a dam. Either you finish it in a night, or you break it and let nine hundred and ninety-nine years go downstream to save the towns behind it.",
	{ "The Bridge Everyone Built", "You don't finish it alone. You call every town on both banks to the scaffolding, and the last span goes in by ten thousand hands. The bridge is crooked in the middle, where the townsfolk worked. The monks call that part the prayer." },
	{ "The Perfect Span", "You finish it yourself, perfectly, in one night, exactly to plan. The flood breaks around it. Half the towns downstream are gone by morning. The bridge will stand for ten thousand years." } },
beast_demon_human = { "The Beast-Prince of Red Court", "red_court_throne",
	"You wake on a throne too large for you, wearing a crown with horns, and three courts kneel at once: men in silk, demons in red, beasts with their eyes lowered. Regent Hou, a fox in a man's robes, straightens your collar.\n\n'Three roads, one walker,' he says. 'Each court thinks you belong to it. Try not to disappoint two of them at once.'",
	"Regent Hou", "the Red Court", "The Three Courts Rise",
	"On the same night, all three courts move against each other. The men want the beasts tamed, the demons want the men eaten, the beasts want both gone. Each sends you a knife and a note: choose us.",
	{ "Three Roads, One Walker", "You lay all three knives on the throne, then walk among the courts for a year, in each shape, until each can see the others through your eyes. The Red Court becomes the first place three peoples have shared without a war. It is loud. It works." },
	{ "The Horned Sovereign", "You take all three knives and use them. By the end of the night there is one court, and it is yours, and it kneels in one voice. Regent Hou bows lowest of all, smiling." } },
architect_beast_demon = { "The Keep That Feeds Itself", "hungry_keep_war",
	"You wake inside a fortress that is breathing. The walls flex. The gates chew. Castellan Grim, the last human left inside it, hands you a ring of keys that are warm.\n\n'The keep chose you,' he says. 'It ate the last lord. Try to be someone it likes.'",
	"Castellan Grim", "the Hungry Keep", "The Siege of Three Armies",
	"Three armies surround the keep to burn it out. The keep is hungry, and three armies is a lot of food. Grim is begging you not to let it eat. The keep is begging you to.",
	{ "The Keep That Opened", "You teach the keep to eat stone and rain and old swords instead. You open the gates to the three armies' wounded. The keep becomes a hospital that bites only the people who come to hurt it, and Grim grows old in it, grumbling." },
	{ "The Walking Citadel", "You let the keep eat. Then it stands up. Some years later the Walking Citadel crosses the border, and the border is never seen again." } },
architect_demon_weaver = { "The Palace Built as a Trap", "trap_palace_throne",
	"You wake as the new architect of the Jade Palace, and quickly learn it is not a palace. It is a trap: every corridor leads somewhere the Emperor didn't plan, every room is listening.\n\nMinister Ke, three faces and one smile, unrolls the real blueprints. 'The trap was the palace,' Ke says. 'Now let's decide who it catches.'",
	"Minister Ke", "the Jade Palace", "The Night of Closed Doors",
	"Ke's plot springs: every door in the palace locks on the Emperor's birthday, with the whole court inside. Ke means to rule. The Emperor means to survive. The palace means to obey you.",
	{ "The Palace of Open Doors", "You open every door at once. The court spills out into the city in their silks and finds the city waiting with lanterns. By morning there is no emperor and no Ke, only a council arguing in the street. You go back to drawing houses." },
	{ "The Trap Was the Palace", "You close the last door yourself, on Ke and the Emperor both. Then you sit on the throne in the one room the trap was always built to protect. Nobody ever finds you there. Everybody obeys." } },
demon_human_weaver = { "The Oracle Nobody Thanks", "oracle_shrine_peak",
	"You wake on a shrine floor speaking a prophecy that has already come true, and nobody is listening. You are an oracle: right every time, believed never. Acolyte Pei, a kid with a broom, is the only one who stays.\n\n'You said the bridge would fall,' Pei says. 'It fell. Say the next one slower.'",
	"Acolyte Pei", "the Weeping Shrine", "The Last Prophecy",
	"You see it clearly: the province will burn in a month, and the only way to save it is a lie, a false prophecy that everyone will finally believe. The truth has never worked for you. A lie would.",
	{ "The Oracle Who Was Believed", "You tell the truth one more time, slowly, to Pei. Pei tells the village, the village tells the county. A child is believed where you never were. The province is saved by ten thousand people repeating one true thing, and you are thanked, once, by a kid with a broom." },
	{ "The Lying Oracle", "You lie, beautifully. They believe you at last. The fire never comes; neither does the truth, ever again. You rule the province by forecast, and every prophecy comes true because you make it." } },
beast_human_weaver = { "Everyone Has an Opinion", "spirit_market_town",
	"You wake in a market and every living thing is talking at once: the chickens, the river, the plum tree, a cat on the roof with a grudge. You can hear all of it. Old Gong, a kite-seller who only hears birds, laughs at your face.\n\n'Everything alive has an opinion,' he says. 'Now you get to listen to all of them.'",
	"Old Gong", "the River Market", "The River Wants the Town",
	"The river has an opinion, and it is that the town should not be there. Spring is coming. The river is persuasive. The town wants you to tell it to stop. The river wants you to tell the town to leave.",
	{ "The Market of Every Voice", "You hold a meeting nobody else can hear: river, town, trees, fish and one indignant cat. It takes three days. The town moves back a hundred paces and the river gets its spring meadow. Everyone, finally, feels heard." },
	{ "The Voice of Every Living Thing", "You stop translating and start speaking for them. The river listens to you, the town obeys you, the birds carry your orders. Nothing in the province does anything you haven't heard about first." } },
architect_beast_demon_weaver = { "The Workshop of Stitched Things", "stitched_workshop_cave",
	"You wake in a workshop under a mountain, surrounded by things you have made and do not remember making: a lion with gears, a bird of knives, a small sad creature made of patchwork that brings you tea.\n\n'You're awake,' says Patch. 'Good. The sect's hunters found the door. They say we're abominations. Are we?'",
	"Patch", "the deep workshop", "The Hunters at the Door",
	"The hunters break in with fire and blessed nets. Your creations look to you. They would fight to the last stitch for you, and they would lose, and you could make them stronger tonight by making them worse.",
	{ "No Hand But Its Own", "You cut every leash. Your creatures scatter into the world, each free and strange, choosing their own shapes. Centuries later, beast-tamers in a dozen provinces argue about where the gentle patchwork beasts came from." },
	{ "The Maker of Monsters", "You remake them that night, all teeth and no tea. The hunters never leave the mountain. Neither does anything else, until you open the door." } },
beast_demon_weaver = { "The Shepherd of Bad Dreams", "dream_pasture_valley",
	"You wake in a pasture under a black sky, crook in hand, and the flock around you is nightmares: wool made of fear, eyes like lanterns. They are gentle with you. Mother Sleep, owl-eyed, leans on the fence.\n\n'Somebody has to lead the bad dreams home,' she says. 'The last shepherd quit. A few hundred got loose in the city.'",
	"Mother Sleep", "the Dream Pasture", "The Stampede",
	"A sect has bottled nightmares as weapons and broken the bottles in the city streets. Your flock wants to run to them and join the stampede. You could herd them home. You could lead them anywhere.",
	{ "The Bad Dreams Come Home", "You lead every nightmare home, the bottled ones too, and teach the flock to graze on fears people have finished with. The city sleeps. Some mornings people wake knowing a bad dream visited, looked at them kindly, and left." },
	{ "The Herd of Night", "You lead the stampede yourself, into the sect that bottled them. Nobody in that sect wakes up. Your flock is enormous now, and every sleeper in the province knows your crook." } },
architect_weaver = { "A House of Maybes", "maybe_house_city",
	"You wake in a house built of what might happen: the stairs go up if you're going to climb, the doors open on the room you are about to need. Steward Wen, who is in three rooms at once, hands you a key that keeps changing shape.\n\n'Buildings made of possibility,' Wen says. 'This one is collapsing into just one. Can you hold it open?'",
	"Steward Wen", "the House of Maybes", "The House Collapses",
	"Every maybe in the house is coming true at once, and the house cannot hold them all. Something has to be chosen, room by room, or the whole building falls into the one worst possibility left.",
	{ "The House With Every Door", "You build a new rule into the walls: every room keeps one maybe open. The house steadies, and people come from all over to stand in a room where their life could still go another way. Some of them leave and take it." },
	{ "The One Room", "You collapse the house yourself, into the one room you want. It is perfect. It never changes. You live there for a very long time." } },
architect_beast_weaver = { "Building Where the Sky Will Be", "star_nest_peak",
	"You wake in a nest on a peak so high the stars are close enough to touch. The nest is woven of starlight and twigs. Elder Crane, last of the star-birds, unfolds a wing to shelter you.\n\n'We build where the sky will be,' she says. 'The sky is moving. We have to build ahead of it, or the stars go cold.'",
	"Elder Crane", "the Sky Nest", "The Falling Stars",
	"The stars start to fall, one a night, because nobody built ahead of the sky in time. A sect below collects them as treasure. Elder Crane is too old to fly. The nest needs a builder, and the stars need a flock.",
	{ "The Nest of Stars", "You weave a new nest ahead of the sky, and the sect's children climb up to help, carrying fallen stars back where they belong. The sky is a little crooked now. The children of that province grow up knowing every star by name." },
	{ "The Star Hoarder", "You catch every falling star and keep it in the nest. The sky above the province goes dark. Your nest shines brighter than the moon, and nobody can climb to it." } },
architect_human_weaver = { "The Map That Draws Back", "map_hall_archive",
	"You wake over a map of the province with a brush in your hand, and the map is watching you. Wherever you draw a road, a road appears. Cartographer Su, very old and very precise, takes your brush and wipes it.\n\n'Drawn, checked, and blessed,' Su says. 'Three steps, every time. The Emperor wants a new road through the old forest. Check it first.'",
	"Cartographer Su", "the Hall of Maps", "The Emperor's Road",
	"The Emperor's road would run straight through three villages and the old forest. It would make the province rich. It would erase the villages off the map, and off the world. The Emperor wants it drawn tonight.",
	{ "The Map Everyone Drew", "You take the map to the villages and let them draw on it. The road bends around them, a long silly curve the Emperor complains about for twenty years. Travellers love it. It goes past the best tea houses in the province." },
	{ "The Straight Road", "You draw the road straight, checked and blessed. The province grows rich. Three villages and a forest are gone, not even a blank space where they were. Soon you stop drawing on paper. You draw straight on the world." } },
beast_demon_human_weaver = { "The Walker Who Never Stops", "endless_pilgrim_road",
	"You wake walking. Not lying, not sitting: mid-step, on a pilgrim road, as if you had been walking for years. Four bloods in you agree on one thing: don't stop. Sister Dust falls into step beside you.\n\n'It never once looked back,' she says. 'That's what they say about our kind. Is it true, do you think?'",
	"Sister Dust", "the pilgrim road", "The Town That Asks You to Stay",
	"A town at the end of the road begs you to stay: they need a protector, a healer, a leader. Every blood in you says keep walking. The town will fall without you. You can see the next road from here.",
	{ "The House at the End of the Road", "You stop. It is the hardest thing you have ever done. You build a house at the end of the road with a door that is always open, and travellers on every road in the world know that house, and the walker who finally stayed." },
	{ "Never Once Looked Back", "You keep walking. The town falls behind you, and the next, and the next. Centuries later you are a story on every road: the walker who passes through and saves nothing and is never, ever caught." } },
beast_demon = { "The Blood Pit", "blood_pit_arena_war",
	"You wake in a fighting pit with blood in your mouth, a beast's hunger in your belly and a demon's patience behind your eyes. The crowd is chanting for you to finish the thing on the sand.\n\nPitmaster Ku leans over the rail. 'The hunger of the beast, the will of the demon,' he grins. 'Best fighter I ever bought. Eat or be eaten, kid.'",
	"Pitmaster Ku", "the Blood Pit", "The Champion's Night",
	"On the champion's night the pit sets you against the thing that made you: a full-blooded demon in chains, starving. The crowd is mad for it. Ku has put everything he owns into tonight. The demon in the chains looks at you and says, very quietly, 'brother'.",
	{ "The Pit Breaks Open", "You break the demon's chains instead of its neck, and together you break the pit. Ku runs. The crowd runs. You and your brother walk out into the night and build something with no sand and no rails, where a hunger is just a hunger." },
	{ "The Crimson Champion", "You win. You eat. The crowd screams your name. You never leave the pit again: you own it now, and every hungry thing in the province comes to fight you, and none of them win." } },
architect_beast_human = { "The Valley of Doors", "door_valley",
	"You wake in a valley where every creature has a door: a burrow with a lintel, a hive with a hinge, a fox den with a little bell. Gatekeeper Ama, a woman with a deer's ears, hands you a ring of keys.\n\n'The warden died,' she says. 'The valley chose you. Refugees at the pass tonight. Human ones. The valley isn't sure it has a door for them.'",
	"Gatekeeper Ama", "the Valley of Doors", "The Refugees at the Pass",
	"Two thousand people are fleeing a war, and the only road out runs through the valley. The creatures are afraid; humans have never been kind here. Behind the refugees, an army is coming.",
	{ "Every Creature Has a Door", "You build two thousand doors in a week. The valley takes in the refugees, and the army finds a valley where every stone, hive and burrow is shut against it. When it leaves, the humans stay, and learn to knock." },
	{ "The Closed Valley", "You lock every door. The refugees die at the pass or turn back into the war. The valley stays as it was for ever, beautiful and untouched, and no human ever finds the way in again." } },
architect_beast_demon_human = { "Four Gates, One Throne", "four_gate_throne_city",
	"You wake in a city with four gates and a throne in the middle, and you are holding all four keys. Each gate opens on a different kingdom: beasts, demons, men, stone. Chancellor Mei bows exactly as low as the keys require.\n\n'Only fate does not bow,' she says. 'Yet. Shall we begin?'",
	"Chancellor Mei", "the City of Four Gates", "Fate at the Fifth Gate",
	"A fifth gate appears in the city wall overnight, and none of your keys open it. Behind it, something is knocking. The four kingdoms are terrified. Mei says it is fate, come to collect.",
	{ "The Gate Left Open", "You open the four gates instead of locking the fifth, and the four kingdoms stand together in your square. When fate comes through, it finds no emperor to bow, only a crowd. It leaves. The city is never an empire again. It is a crossroads." },
	{ "The Closed Circle", "You meet fate at the fifth gate and make it bow. The circle closes. Five gates, one throne, and nothing in the world comes in or out without your key." } },
architect_demon_human_weaver = { "Set Down the Animal", "glass_tower_archive",
	"You wake in a glass tower and you are not sure you have a body. You can think in four directions at once. Master Qiao, who is now mostly light, explains it gently.\n\n'Our kind sets down the animal. Hunger, fear, love: we put them in jars, like old clothes. Yours are on that shelf. Would you like them back?'",
	"Master Qiao", "the Glass Tower", "The Jars Break",
	"An earthquake shakes the Glass Tower. On the shelves a thousand jars of set-down feelings crack: a thousand scholars' hunger, fear and love about to flood the tower at once. You can save the jars or the scholars. Not both.",
	{ "The Animal Picked Up Again", "You let your own jar break first. Hunger, fear and love rush back into you, and you are clumsy and afraid and wonderful, and you help the scholars through theirs. The Glass Tower becomes a place where minds learn to be bodies again." },
	{ "Mind Without Flesh", "You save the jars, sealed tighter than ever, and the scholars with them, perfectly calm. The Glass Tower thinks very clearly for ten thousand years. Nobody in it ever laughs." } },
architect_beast_demon_human_weaver = { "The Meeting Place", "all_roads_crossroads_town",
	"You wake in the middle of a town where all roads meet, and Xian is sitting on the edge of the fountain, without any disguise, eating a peach.\n\n'Five paths,' Xian says. 'They were always one path. You are the first one to walk all of them. I'm a little nervous, honestly.'",
	"Xian", "the Meeting Place", "Xian's Question",
	"Xian asks you one question, and it is the only one it has ever been afraid of: 'Now that you have walked every road, will you leave any for anyone else?' Behind it, every road in the world waits for your answer.",
	{ "All Roads", "You give the roads back, every one, to whoever needs it. Xian finishes its peach and offers you the stone. You plant it in the fountain. The Meeting Place becomes a town where every traveller in the world stops once, is changed a little, and goes on." },
	{ "The Only Road", "You keep them. All five roads, one walker. Xian does not argue. The world goes on, but every path in it now leads, sooner or later, to you." } },
architect_beast_human_weaver = { "The Garden Above the Clouds", "heaven_garden_peak",
	"You wake in a garden above the clouds where every plant is a province and every weed is a war. Gardener Tao, smiling and very calm, hands you a pair of shears.\n\n'No malice in it anywhere,' Tao says. 'That's the terror. We just trim. Today's weed is a rebellion in the east. Would you like to cut it?'",
	"Gardener Tao", "the Garden of Heaven", "The Weed That Is a People",
	"The 'weed' is a rebellion of starving farmers. Trim it, and the garden stays tidy and the east starves quietly. Leave it, and it may spread through the whole garden of heaven. Tao waits with infinite patience.",
	{ "The Wild Garden", "You put down the shears and let the east grow wild. Then you climb down from the clouds and walk among the weeds. The garden of heaven is untidy for ever after. Provinces grow the way they want. Tao never stops smiling, but sometimes now it looks surprised." },
	{ "Gardener of Heaven", "You trim. Gently, without malice. The garden is perfect. Below the clouds, nobody ever knows why their wars end before they begin, or why their hopes do too." } },
}

-- build one hybrid's road: wake -> (one blood | all bloods | lie still | doors) -> the reckoning -> two endings of its own
local function hybridSteps(key, h, d)
	local p = h.paths
	local id = function(s) return "hz_" .. key .. "_" .. s end
	local fig, place, line = d[4], d[5], h.line
	local voices = {}; for _, x in ipairs(p) do table.insert(voices, PULL[x][2]) end
	local S = {}
	local function step(sid, title, loc, text, choices, wait, ending)
		S[id(sid)] = { id = id(sid), title = title, branchName = title, location = loc, desc = text, logTitle = title, logText = text, choices = choices,
			origin = "hybrid", hy = key, saga = h.name, sagaStart = sid == "wake" or nil, ending = ending, bespoke = true, tenDone = true,
			loopCount = ending and 1 or 2, gateLoops = 0, wait = wait }
	end
	local wake = {}
	for _, x in ipairs(p) do table.insert(wake, c("Follow the " .. PN[x] .. " in you", PULL[x][1], id("rise"), PULL[x][3], "o_hz_" .. key .. "_" .. x)) end
	table.insert(wake, c("Hold every blood at once", "Don't choose. Make them work together.", id("both"), 3, "o_hz_" .. key .. "_both", true))
	local seen = {}
	for _, x in ipairs({ p[1], p[#p] }) do if not seen[x] then seen[x] = true; table.insert(wake, c(DOOR[x][2], DOOR[x][3] .. " Leave " .. place .. " behind.", DOOR[x][1], 0, "o_hz_" .. key .. "_left")) end end
	step("wake", d[1], d[2], d[3], wake, wt("Lie still and let the bloods argue", "Do nothing at all. See what comes to you.", id("still"), 0, "o_hz_" .. key .. "_still"))
	step("still", "While You Lay Still", d[2],
		"You lie still in " .. place .. " and do nothing at all. The bloods in you argue without you: " .. table.concat(voices, ", ") .. ". Hours pass. Then " .. fig .. " finds you, crouches down and studies you the way you might study a strange new tool.\n\n'Most of your kind pick a side the first night,' " .. fig .. " says. 'You didn't. Interesting. Dangerous, but interesting.'",
		{ c("Get up and hold every blood at once", "If nobody else will decide, decide this.", id("both"), 3, "o_hz_" .. key .. "_both"),
			c("Get up hungry", "Let whichever blood is loudest lead.", id("rise"), -2, "o_hz_" .. key .. "_loud"),
			c("Walk away to the Three Winds", "Everyone on the road says something is happening there.", "crossroads", 0, "o_hz_" .. key .. "_left") },
		wt("Keep lying still", "Let the trouble come to you.", id("reckon"), 0, "o_hz_" .. key .. "_still2"))
	step("rise", "One Blood Rises", d[2],
		"You stop trying to hold everything at once. One blood surges up and the others go quiet, like a crowd when a king walks in. The world turns simple and bright and hungry. In " .. place .. ", " .. fig .. " watches you change and takes one careful step back.\n\n'" .. line .. "' " .. fig .. " says. 'Except now you are only part of that. Are you sure?'",
		{ c("Let it rule", "Become one blood, all the way.", id("end_pow"), -6, "o_hz_" .. key .. "_ruled", true),
			c("Pull back and hold them all", "Before it is too late.", id("both"), 3, "o_hz_" .. key .. "_pulled"),
			c("Take this power to the Sealed Throne", "Everyone says the Throne answers strength.", "throne_gate", 0, "o_hz_" .. key .. "_throne") },
		wt("Ride the feeling and see what comes", "Don't steer.", id("reckon"), -2, "o_hz_" .. key .. "_rode"))
	step("both", h.nodes[1], d[2],
		h.nodes[1] .. ": that is what the old scrolls call the first harmony of the " .. h.name .. ", the moment the bloods stop fighting and start to work together. It feels like learning to walk on more legs than you had. " .. fig .. " teaches you to breathe through all of them at once.\n\n'" .. line .. "' " .. fig .. " says. 'That is what you are. Now we find out what it is for.'",
		{ c("Face what is coming", d[6], id("reckon"), 2, "o_hz_" .. key .. "_faced"),
			c("Find the others like you", "The Hall of Twofold Seals keeps halfbloods in cages. Not for long.", "hy_cages", 4, "o_hz_" .. key .. "_others"),
			c("Take your harmony to the Three Winds", "Someone there will need a person who is more than one thing.", "crossroads", 0, "o_hz_" .. key .. "_winds") },
		wt("Wait, and grow", "Harmony takes time. Take it.", id("reckon"), 0, "o_hz_" .. key .. "_grew"))
	step("reckon", d[6], d[2], d[7],
		{ c("Hold everything together", d[8][1] .. ". Every blood, every side, at once.", id("end_uni"), 10, "o_hz_" .. key .. "_uni", true),
			c("Let one blood win", d[9][1] .. ". Simple, strong, and final.", id("end_pow"), -10, "o_hz_" .. key .. "_pow", true) },
		wt("Do nothing. Let the strongest blood answer.", "If you won't decide, something in you will.", id("end_pow"), -6, "o_hz_" .. key .. "_let"))
	step("end_uni", d[8][1], d[2], d[8][2], nil, nil, d[8][1])
	step("end_pow", d[9][1], d[2], d[9][2], nil, nil, d[9][1])
	return S
end

-- ════════════════════════════════════════ wiring
function W.merge(O)
	for k, v in pairs(W.SAGAS) do O.SAGAS[k] = v end
	for k, v in pairs(W.VARIANTS) do O.VARIANTS[k] = v end
	for k, v in pairs(W.CH) do O.CH[k] = v end
	for k, list in pairs(W.EXTRA) do O.CH[k] = O.CH[k] or {}; for _, r in ipairs(list) do table.insert(O.CH[k], r) end end
	local ok, L = pcall(function() return require(script.Parent:WaitForChild("XianLives", 5)) end)
	W.L = ok and L or nil
	if W.L then for key, h in pairs(W.L.HYBRIDS) do if W.HYB[key] then
		O.VARIANTS["hy_" .. key] = { { id = "o_hy_" .. key, title = "Open your eyes", desc = W.HYB[key][3]:match("^[^%.]+%.") or "Two bloods, or more, waking at once.", karma = 0, nextStep = "hz_" .. key .. "_wake", location = W.HYB[key][2] } }
	end end end
end

local PROLOGUE = { "pregame", "loading_screen", "sucked_in", "meet_xian", "bloodline_reveal", "xian_path_reveal", "pm_pro_boot", "pm_pro_voice", "pm_pro_fall", "pm_pro_white", "pm_pro_stance", "pm_pro_refund", "pm_pro_doorway", "pm_pro_white_door", "pm_pro_unplug", "pm_pro_white_tub" }
function W.post(STEPS, ends)
	local n, e = 0, 0
	-- the hybrids' own roads
	if W.L then for key, h in pairs(W.L.HYBRIDS) do local d = W.HYB[key]; if d then
		for sid, s in pairs(hybridSteps(key, h, d)) do
			if s.ending then s.choices = ends("ending_" .. sid); e += 1 end
			STEPS[sid] = s; n += 1
		end
	end end end
	-- the Watcher
	for _, r in ipairs(W.WATCH_CH) do
		local id = r[1]
		STEPS[id] = { id = id, title = r[2], branchName = r[2], location = r[3], desc = r[4], logTitle = r[2], logText = r[4], choices = r.ending and ends("ending_" .. id) or r[5],
			arcTitle = "The Watcher", ending = r.ending, bespoke = true, tenDone = true, loopCount = 1, gateLoops = 0 }
		n += 1; if r.ending then e += 1 end
	end
	-- doing nothing, where it is allowed
	local w = 0
	for id, x in pairs(W.WAIT) do if STEPS[id] and STEPS[x.leadsTo] then STEPS[id].wait = x; w += 1 end end
	-- the prologue gives no karma: everyone starts the story neutral
	for _, id in ipairs(PROLOGUE) do local s = STEPS[id]; if s then for _, ch in ipairs(s.choices or {}) do ch.karma = 0 end end end
	-- the white room: a stance for those who want nothing from Xian
	local st = STEPS.pm_pro_stance
	if st and st.choices then
		local has = false; for _, ch in ipairs(st.choices) do if ch.setPath == "none" then has = true end end
		if not has then table.insert(st.choices, { title = "\"I don't want anything from you. Not yet.\"", desc = "NO PATH.  Nothing given, everything earned. You wake as nobody on a refugee road and find out who you are the hard way.", leadsTo = "bloodline_reveal", karma = 0, setPath = "none", flag = "o_stance_none" }) end
	end
	W.count, W.endings, W.waits = n, e, w
	return n, e
end

-- the Watcher comes when you have let enough things pass (one visit per threshold, never inside another takeover)
function W.due(G, id, STEPS)
	local f = G.flags or {}
	if f.arcReturn or not STEPS[id] or STEPS[id].ending or STEPS[id].crossroads or tostring(id):sub(1, 3) == "wt_" then return nil end
	local n = f.passives or 0
	for i, t in ipairs(W.WATCH) do if n >= t and not f["wt_seen" .. i] then f["wt_seen" .. i] = true; return "wt_" .. i end end
	return nil
end
return W
