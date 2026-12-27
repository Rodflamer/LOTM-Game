-- XianFork6 (v28 part 97): the four last chapters of the road under Ironwood, the days after them, the ways in, and what you did before coming round again. The road itself is in XianFork5.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_lj_end = { name = "Three Hundred and Nine Jumpers", loc = "reliquary_terraces", text = [[Nobody's ever stolen it. They'd have to ask you to put your arms up.

There's nothing under the hill, these days, but a long dry room that's good for apples. They come and look. There've been all sorts, with maps. "But where is it?" they say; "where's it kept?" And there's somebody goes by with a bucket, in a grey thing with the elbows gone.

It wears. You hadn't thought of that. It's only wool. It was the baby's that went first, he'd grown out of it by the spring; so it got handed on. And there was a carter who'd come without a coat. And someone's sister was getting married, over the river, and it's cold in that church. You were a bit worried, to begin with. You'd started to keep a list. It was Nin who tore it up. "You don't count it," said Nin. "You count who's cold."

{m}

You'll be a long way off, in some town that you've never been to. It'll be raining. There'll be a man who's got the last bun, and he looks round; and you'll see it, just at his neck, under his collar. It'll be only a bit of a grey edge, that somebody's worked in.

They wound the straight stuff back, too, by and by. It'd stopped making that noise. It holds things up, and it doesn't go on about it.

{a}

It's a bad night. You're old, and you've got a good fire. You've still got yours. It's more darn than jumper. You've been told that there's nobody left who's got a whole one but you.

And there's a knock. She's about nineteen. She's wet through, she's been walking since it was light, and she's got it all ready to say, that she isn't stopping, that she only wants to know the road.

You've got it half over your head before she's finished.]],
	m = { { "mf_l_tucked", "The old lady was buried in hers. She'd had it on every day, at the head of that long table, with her four kingdoms sitting up straight. It came down over her hands. They say that she'd got into the way of asking people if they'd eaten; and that nobody'd dared to say no." },
		{ "mf_l_scarf", "There was a parcel came for Haddo, after the old lady died. It was ten feet of scarf. She'd kept the one. There was a note with it: I found that I could manage with a foot." },
		{ "mf_l_withus", "Madam Oake sent a bill for the reels. It was forty, ash, at two and six. You paid it out of the egg money, and she wrote you out a receipt. It said, Received, with thanks, and she'd gone over the thanks twice." },
		{ "mf_l_cubitt", "Mr Cubitt never went home. He got the sack, and he came and asked if you'd got anything that wanted carrying. He's done it for thirty years. He'll take a basket off a person before they've picked it up." },
		{ "mf_l_ninhat", "She's got a school, Nin has. She's still got that hat. It was too small by the next winter; it goes on the hook by the door, and it's for whoever's having a bad day. There are some weeks when it's never on the hook." },
		{ "mf_l_sheep", "You dropped one stitch in ten, and it's shown. There's a kind of a pattern to it. They copy it on purpose, down in the valley. They call it a Pilgrim's Ladder, and you haven't liked to say." } },
	max = 3,
	x = { "Do it up under her chin", "\"You'll do,\" you say. She stands there on the mat. You see it get to her; it starts at the shoulders. \"What about you?\" she says. She's got hold of your sleeve, and you haven't got a sleeve. \"Aren't you going to be cold?\" And there you are, you see. That's it, handed on." },
	y = { "Undo it, and make it into two", "It takes till morning. She holds the wool. You tell her about it, round and round, the bath, and the reels, and the old lady with her nose running. There's enough for one and a half. \"I'll have the half,\" she says. \"No, you'll not,\" you say; and you're both of you still at it when it gets light." },
	go = { "mf_days", "mf_days" } },

mf_lo_end = { name = "Very Kind", loc = "reliquary_terraces", text = [[They've given you a clock.

It's just like Mr Cubitt's. There's a lot of clapping. It's the right length. You say a few words. You thank everybody for being so comfortable; and you look round at them, all those clean collars, and there's something that you'd meant to put in, just there, and you turn over the page, and it isn't on the other side.

You were the kindest one that they ever had. It's on the plate. There's nobody who'd say any different. You never raised your voice, and you never shut a door on anyone; you'd always come round to the front of the desk. It ran for thirty years, that hill, and it hardly made a sound. They send people from the other hills to see how it's done.

{m}

It gave out in the end, the reel. It was a Wednesday. There was a woman on the mat, and you'd put in your hand and there was only the wood. You sat and looked at it. And you'd told her to come again next month. She did, too. They went on coming; they'd stand there, with their caps off, and you'd go through it all with the scissors, and there was nothing between the blades. They said, "Bless you." You couldn't see that it made any difference. You've thought about that.

{a}

You go down by the steps, as it's your last day. You've got your clock under your arm. The one half way's loose. You'd had a paper about it.

You catch your foot.

It isn't a bad fall. You sit there. The clock's gone off, it's ringing its head off, inside the box. It's five o'clock, and they're all coming down from work; you see their boots. There's a pair, and there's another pair. They go round you. They do it ever so nicely. Nobody treads on your hand.

You're trying to think what you'd wanted them to say.]],
	m = { { "mf_l_nin4", "She'd gone by the next morning, Nin had, with your four yards round her neck. She'd got eleven of them out with her, by the drain. She'd come and stood by your bed; she'd wanted you to be the twelfth. You said that you'd just got to finish something. You put her down as on leave. You've put it down again, every quarter, for sixteen years, in your best hand." },
		{ "mf_l_cupboard", "She's got the desk now, Nin has. She's had it moved, so it gets the light. She shook your hand. She'd a list, and you were on it, and she ticked you. She still catches that cord on things. She's asked if there's somebody who could take it off." },
		{ "mf_l_kindno", "Haddo never did ask again. You'd see him in the yard. He used to stop, every so often, and stand there with his head on one side, like a man who's heard his name; and then he'd look at the broom." },
		{ "mf_l_second", "You had to put in for another one, after that second reel, and another. You found out about it in the end, where they came from. There's a form that comes back, with a stamp, to say that the hill's now empty. You had them bound." },
		{ "mf_l_inch", "There's a line through your name, in that book. You did it yourself. You've often come on it, looking for somebody else, and you've thought, poor soul, whoever that was." },
		{ "mf_l_tray", "Your very first sheet was in that tray, right down at the bottom. Could it be a small one, it said, that didn't go on for long? It was about a bell. You'd corrected the spelling, before you filed it." },
		{ "mf_l_price", "It was such a small price. You'd told them so, that first evening, standing in the court with your heads on one side. You've gone on paying it. It's never got any bigger, that's what's so odd. It's only that there's less and less to take it out of." } },
	max = 3,
	x = { "Say it to somebody else, then", "There's a boy coming down behind you. He's got a box, and he can't see his feet. You don't know where it comes from. \"Mind,\" you say. Your voice has gone all to rust. \"Mind the step.\" He stops, with one foot out. He puts down the box. He's looking at you as though you'd turned on a light." },
	y = { "Wait there, for a bit, in case", "It gets dark. The clock's run down. There's a window lit, and another, all at the same height. And there's a sound, a very long way off, over the river. You couldn't swear to it. It's somebody hitting something, six times, and not in any hurry. You count it on your fingers. You find that you've got your hand out, like a child does, for whoever's coming." },
	go = { "mf_days", "mf_days" } },

mf_ll_end = { name = "The Lodger", loc = "high_pass_road", text = [[He writes on the first of the month. It's a big square hand, like a row of cupboards.

It was her. He'd stood at that gate for he couldn't say how long, and she'd come down the ladder with plums in her apron, and she'd looked at him. "You've been a time," said Meg. And then she'd had to sit down, on whatever there was; and it was an old kitchen chair, that had been put out for the hens. And it rocked.

"She'd got a bit of slate under it," he wrote to you. "Eleven years. I got down to look."

He says that they weren't easy, to begin with. She'd got used to the middle of the bed. He used to stand in the scullery with his cup, not knowing where it went. It was she who'd put in a hook, in the end; she'd made a shocking job of it, and he's never touched it.

{m}

There are eleven thousand of those chairs. They've stopped making them for offices, as there aren't so many offices. You'll find one in most kitchens. It's not that it's anything to look at. It's only that you'll be sitting there, with a face like thunder, and you'll find that you've shoved up.

{a}

You've still got yours, with the short leg. You've got three hooks. The house is too quiet. You've thought of taking up the cello.

And it's raining, and there's somebody at the door.

There's always somebody going home from something. This one's very young, with great big wrists. You couldn't tell what the coat's supposed to be; it isn't a grey one. It's from the other side of the mountains, some war that you'd not even heard of. There's a blanket over his arm, and it's folded in a square.

"They said that you might," he says. He's looking at the floor, so as not to put anything on it. "I needn't come in. I could sleep in the shed."]],
	m = { { "mf_l_gavecup", "Your cup's in their kitchen. It's the good hook that it's got. She'll not let anybody drink out of it. \"That's the one that he learnt on,\" says Meg." },
		{ "mf_l_wentwith", "You'd minded the blanket for an hour and a half. It was she who came out for you. She'd a plum in each hand. \"You'll be the chair,\" she'd said; and she'd kissed you, on both sides, and she'd got juice all down your neck." },
		{ "mf_l_stopped", "He'd left you the plane, when he went. It was on your pillow. He'd had that plane since he was fourteen. There's a bit of paper round it. It says, On loan." },
		{ "mf_l_oakechair", "Madam Oake never did get up out of hers. She'd sat down in it on a Friday, with the plans for a wall. They found her at tea-time with her shoes off. She'd sent for the man who was going to build it, to ask him about his mother. She lived to be ninety-four, in that chair; she had it carried about." },
		{ "mf_l_underneath", "They still turn up, those lines that you wrote on the underneath. There's a magistrate at Candle Bridge who'd got Is there enough for him? He'd found it when he dropped his spectacles. He's had it done in brass, and turned it over, so that it's whoever's in front of him who can read it." },
		{ "mf_l_told_off", "You'd told him once that he was a soldier in your house, and he'd gone and slept in the rain. It's thirty years ago. You brought it up, when he came for the plums. \"I was,\" said Garrow. \"I was glad that someone'd noticed.\"" },
		{ "mf_l_cup", "You'd put out a cup, that was all it was. He told your whole story to a cobbler, and that was how he'd begun it. \"There were two,\" he said." } },
	max = 3,
	x = { "\"There isn't a shed,\" you say", "You've got the door wide open. It lets all the rain in. He puts one boot over, as if it might go off. He's seen the chair by the stove; he goes and stands next to it. \"You'll have to mind that,\" you tell him. \"It rocks. I'm told that you get to like it.\" And you go and put another cup out." },
	y = { "Take the blanket off him, first of all", "He doesn't want to let go. You have to do it a finger at a time. It's soaking. You shake it out, right out, till it's not a square any more, and you hang it over the rail, anyhow. He's watching it drip. \"It'll be all over the place,\" he says; and his chin's started to go. \"Yes,\" you say. \"That's how you get them dry.\"" },
	go = { "mf_days", "mf_days" } },

mf_ls_end = { name = "Six O'Clock", loc = "reliquary_terraces", text = [[It got out before you did.

It's pipes, you see. It's all the one lot of water. It went from the four hundred to the kitchens, and there was a scullery-maid who took it home; it went over to the shore, on the buoys. There was a man on a lighthouse. By that winter you could've stood on any bridge in four kingdoms, when it was going blue, and heard it come down the river. Tink. It'd be saucepans. It'd be somebody with a hammer, up on a roof, who'd stopped, and turned round to see where the sun was.

They couldn't very well arrest it. They did try. But what'd you put? It was only people, knowing what time it was. And you can't know that it's six, all of you, at the same minute, and go on supposing that you're by yourself.

They never burnt the reels. The cart had come, and the fire was laid. There was a man with a torch, who'd stood there till his arm ached. He'd got two little girls. And up on the hill it had gone six, rather badly; so he'd put the torch in a bucket, and gone home to his tea.

{m}

It was the governor who let you go. He did it himself. He'd got a big ring of keys, and he went along the passage, all four hundred. "I don't know what the form is," he said. He was crying a bit. "I only know that it's nearly time, and I thought that you'd sooner be out."

{a}

So you've walked home. It's taken you till the spring.

There's the hundred and four steps. The loose one's been wedged. You're stiff; you've got a stick. It's ten to six, there's nobody about, and there's a light on in every window, and no two of them at the same height.

There's somebody sitting on the bottom stair of the tower, with a rope over their knee. They've gone quite white. They look up.

They look at your hands.

"I've been doing it for you," says the bell-ringer. "I hope that it was all right."]],
	m = { { "mf_l_goon", "You weren't the one who'd counted, that last night, it was a man called Tolley, eleven doors down. He'd been a tax-collector. He came and found you in the yard. \"You said, go on,\" he told you. \"I'd been wondering if I should.\"" },
		{ "mf_l_lastone", "She lived next door to you for nine years, and you never saw her till the governor turned the key. She was tiny. You'd both stood there. You couldn't think what to say. And she'd reached out and knocked on your arm: tink." },
		{ "mf_l_waited", "They'd saved up. It got to be sixty a night, and then it was tunes. She'd been a music teacher, next door. She'd told you all about it, with the spoon. It took her a month to do her name." },
		{ "mf_l_hands", "Mr Cubitt had it on his conscience, that knot. He'd learnt to do it properly, he wrote to you, so that he could undo them. He'd gone round to every place that he ever sent anyone. He's done two thousand and six." },
		{ "mf_l_rope", "That nice lad never gave the rope back. He'd rung it every night, with a sergeant pulling on his other arm. He was a bit late for the first year. He's had four children up there since, and they've all got shoulders like a bull." },
		{ "mf_l_onemore", "You'd rung one more, for luck, that night. It's seven, still, on that hill; they do six, and a little one. Nobody'd tell you why. There's a man called Cubitt, who has the tea-stall, and he takes his hat off for it." },
		{ "mf_l_first", "\"Somebody had to go first,\" Corrin Ash said to you. He'd been the third up the stairs behind you, it turned out. He'd been carrying a kettle. He'd got two years for it, and he said that it was the best sleep that he'd ever had." } },
	max = 3,
	x = { "Take the rope", "It's stiff. You've got to swing on it. There's that noise, right through the soles of your feet; and down there there's a door goes, and another. They've come out in their stockings. They're not looking up at the bell. \"That's not how it goes,\" somebody says. \"That's not them. That's...\" And you hear them start to run." },
	y = { "Sit down next to them, and let them do it", "They shift up. You put your back to the wall. It's nice to be on this side of it, for once. It goes, over your heads, one, and two. There's no hurry in it at all. You find that you've got your spoon in your pocket. \"Go on,\" says the bell-ringer. \"You do the last.\"" },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards belong to the same house as the grey coat's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_lj_end = { [[You haven't got a jumper. You keep on noticing.

There's a coat, off a nail. It does for the frost. You've been down to the gate, and there were three people there before you'd got your hands warm, and every one of them looked at you, and at the coat, and started undoing something.]],
		[[You've been given a glove. It's just the one, and it's red. You've been given a hat, with ears.

"You can't stop them," says Haddo. He's got his feet on the fender. "It's all been let out, hasn't it? You've only yourself to blame." He's knitting. He's got on to mittens.]],
		[[It's in your dream. It goes by you in the dark, a yard at a time, very soft; and it's all right, there's somebody holding the other end.

"There were other doors, out of that shed," says Xian. It's got a sock on, to the knee. "I tried the handles. They are shut, for now. I should think that they will open when we have been somebody else for a bit." It wriggles its toes. "I would like it to be noted that this is my best foot."]] },
	mf_lo_end = { [[Nobody comes to the door. You've got a room, and a clock.

You put your hat on. You go and stand in the road. It's quite hard to do, without a desk in front of you, and there's a good deal of weather. There are some people at the gate. They haven't got a paper. You find that you're looking for the box to put them in.]],
		[[Someone's left a loaf on your step. It isn't a regulation size.

You carry it about with you all morning. There's nobody on the list for it. There isn't a list. You cut it up in the end, with your own knife, on the wall, and you stand there with it held out; and you don't say anything, as you can't remember what goes first.]],
		[[You dream that you're lifting stones. There's a disc round your neck, and you're so happy.

"You had it on you," says Xian. It's sitting with its back against the bed. "That was the last time that I saw it. It was a list. It was inside your shirt." It doesn't look round. "There were other ways down from there, and they are shut. I have not got the key. I have only got the next life. I had wondered if you would care to come."]] },
	mf_ll_end = { [[He's still asleep, the lad. He's on the floor. He'd started off in the bed.

You've stepped over him to get the kettle. There's a hinge that you'd been meaning to see to. You go out quietly, and pull the door to, and look up and down the road; it's stopped raining, and there's quite a queue.]],
		[[There's a fourth hook. It's not at all straight. He's pretending that he knows nothing about it.

"I'm not stopping," says the lad. He's got butter on his chin. "I'm just going to do your gate, and then I'll be off." You say that the shed could do with looking at, too. "There isn't a shed," he says; and he's gone pink.]],
		[[You've dreamt it again, there's a door, and it's you who's got the blanket.

"You did have one, once," says Xian. It's got the good chair. It's rocking, very slightly, with its hands folded. "I expect that you will again. There were some other ways to go, on that hill, and I am told that one can only be billeted in one place at a time. The rest will keep. It is what a life is for, the next one."]] },
	mf_ls_end = { [[It's too big, all this. You've had to go and stand in a cupboard, for a minute, to get your breath.

But there's a pipe goes by the bed. You've been tapping on it with your fingernail; and there was somebody down in the kitchen who tapped back, and then there was toast.]],
		[[There's a woman come, about so high. She's walked from the coast. She's got her spoon in her hatband.

You don't talk. You neither of you ever got the habit. You go and sit on the wall, the two of you, with your feet hanging down; and every so often there's one or the other goes tink, on the stone, and you both laugh till you cough.]],
		[[You wake up, and it's dark, and you've got your hand flat on the wall.

"It is only the wall," says Xian. "I looked. There is nobody shut in it." It puts the lamp a bit nearer. "There were other ways to go, from ten to six. I counted four, besides. They have shut. I believe that you might try the handles next time round." It's quiet for a bit. "I was next door, you know. On the other side. I did not like to say. I am no good with spoons."]] },
}

M.add = {
	{ "a21_crossroads", { "Let them in, and go on living here, and see", "It's you who's got to do it, so you go down and do it. \"Is that it?\" says Burr. \"Is that *all*?\" You say that you've been thinking about what you'd be fighting them for, and it's this, it's the bench, and the skipping. You'd like to see if it can't be done with them in it. She looks at you for some time. \"You'll want to move the mat,\" says Burr.", "mf_la_1", -2, { insight = 3, flag = "mf_gate" } } },
	{ "a21_parley_dawei", { "\"Come in, then. All of you. We'll see how we get on\"", "Neither of them says anything. \"You mean it,\" says Corrin Ash. He's got a very odd look; it's how you'd look at somebody who'd offered you their own chair. \"I should have to put up notices.\" \"I know,\" you say. Dawei's picked up the letter, and they're folding it, small, and then smaller. \"I'll go and tell the woman with the knees,\" says Dawei.", "mf_la_1", 1, { insight = 3, flag = "mf_gate" } } },
}

M.late = {
	{ "mf_la_1", "a21_cult_flee", "There's a table up by noon.", "They'd all got their straps done up. You'd told them to pack light, and run if it came to it. So there they stand, three hundred and nine of them, with their whole lives on their backs, and nobody to run from. They start to put things down. It takes a long time. They do it one at a time, looking at each other." },
	{ "mf_la_2", "mn_a20_3_1", "You're lifting stones, with Lu on the other end.", "There are two further along who never used to stop. You'd had them on every big stone for a week, once, to hear them argue it out. They've been put on different walls. It's more efficient. You can see the one of them, now and then, look round to say something." },
	{ "mf_la_3", "mn_a20_2_3", "You've got a chair with a short leg.", "There's a rug on the bed. It's that old man's from the top step, who'd put it round your shoulders, one morning, and gone to see about breakfast. You'd not meant to. But you wake up in the cold part of the night, and you go and lay it over the soldier. He doesn't move. He's awake; you can tell by how still he is." },
	{ "mf_la_4", "mn_a20_4_1", "You can't think what it is.", "Somebody'd said it to you, once. You'd had your eyes shut. There'd been sun on your face, and a small hand, and there was a voice that told you there was something coming, just before you got to it. You'd not fallen. That's as much as you can get hold of." },
	{ "mf_la_6", "mn_a20_1_2", "You walk back up the hill.", "There's the old man from the third row. He'd used to tell people about you. He'd got it down in a book: there was a person, he'd say, who'd been lost in a cellar, and the cellar was the whole world. He's got the book on his knee. He's looking at the page. \"I expect that somebody found them,\" he says." },
}

M.join = {}
M.turn = {}
return M
