-- XianFork2 (v28 part 95): the four last chapters of the grey coat, the life after them, the ways in, and the things that you did in Act 21 coming round again. The road itself is in XianFork1.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_gh_end = { name = "By Way of One", loc = "contested_border_marches", text = [[They've had to knock through into the shop. There's a queue.

It's got a proper name, now, on a board. Nobody calls it by it. They call it the Chair. "I'm on the Chair, Tuesday," somebody'll say, as you'd say that it was your turn to do the step. They come from all over. You get a bed, and your dinner, and two hours in the back room, holding on to a bit of string. And then you go home. They're generally rather quiet, going home.

There's a woman who does the washing on a Friday, and she'd come for a dare. "It's not that it hurts," she told you. "I've had worse with a tooth. It's that they're all so surprised."

{m}

There hasn't been a war. People have stopped remarking on it. There was very nearly one, about a fish, and both of the kings turned up on the bridge with everybody behind them, and stood there, and nobody could think how you began.

It isn't that they're good. You'd like that to be put down somewhere. They're as cross as ever they were. They write the most terrible letters. It's just that it has got to be said, now, all of it, in words; and it turns out that that takes such a time that you want your tea before you've come to the end of it.

{a}

Madam Oake's buried up at Withy End. They found it. It was three walls and a plum tree. She'd done the rota as far as the end of the century, and there's a note on the last page: "After this you will have to ask people."

You can't sleep, some nights, and you come down. There's the lamp. There's somebody in the good chair, and somebody in the other one. It's Tib tonight. He's got a beard. There's a boy across from him who can't be more than twenty, with his eyes shut, and the string going over and over through his fingers.

"Is it bad?" you say.

He listens. You all of you listen. The rain's stopped.

"There's a toe," says the boy. He's smiling. "It's a long way away. I think that she's all right."]],
	m = { { "mf_last_watch", "You've still got the last watch. You wouldn't change. It gets to be about five, and there's that bit when it's thinnest, and then all over the world they start to turn over, and groan, and feel about for their boots; and there's nobody else alive who's heard that. You've never found a way of telling anyone." },
		{ "mf_wednesday", "You're a Wednesday. You've been a Wednesday for thirty years. You've never met the man who used to sell eels except for the once a week, for as long as it takes to pass him the end of the string; and when he died it was you that they asked to say something." },
		{ "mf_kept_chair", "You had it for nine years, day and night, and there was never an hour when the other chair was empty. And you woke up one morning, and it was quiet. Somebody'd taken it out of your hand, while you were asleep, and gone round the corner with it. They'd left a cushion under your elbow." },
		{ "mf_counted", "They've never washed that wall. It's got all of your chalk on it. It starts off up by the ceiling, at eleven thousand, and you can walk along with your finger on it, and see it go down. The children do their sums off it." },
		{ "mf_withy", "She used to come and sit with you, at the end. She'd bring the pin. She kept it in a cork. \"To remind me,\" said Madam Oake, \"that I'm not to be trusted with it.\" You told her that it was the most trustworthy thing that you'd ever heard." },
		{ "mf_nin_word", "It was five years. You'd got it in the end. She came in at the door, all legs, on the very day, with a cord round her neck. \"Well?\" said Nin. \"Is it done?\" You had to say that it wasn't, that it never would be. She took off her hat. \"Which chair?\" she said." } },
	max = 3,
	x = { "Go up, and leave them to it", "You go up. There's one stair that creaks, and you step over it. You've left your door open. You can hear them both, down there, not talking, and it's like listening to a mill." },
	y = { "Draw up a stool, and stop till it's light", "\"It isn't your night,\" says Tib. You say that you know that it isn't. He moves the lamp over, so that it's got three of you in it." },
	go = { "mf_days", "mf_days" } },

mf_gr_end = { name = "The Thin End", loc = "ironwood_siege_lines", text = [[You've had the desk moved. It gets the sun.

It's a very good peace. You could go anywhere. There are forty kingdoms now, and there's not a lock on a door in any one of them. There's a school in every village. You saw to that. There's bread. They've put up a good many statues, and you had them taken down, because you're not that sort of person; and it was a two, for the first town that was slow about it.

You don't go into the tent. There are people for that. He's got a silver bell by the bed, and he's never rung it.

You had to learn it all by yourself. She hadn't told you the half. She'd never said that it's worse if you wait; or that they'll do a thing for a one, if they think that it might be a three. You've hardly had to touch a six. There was only the once.

{m}

{a}

It was Thursday, last week, that you went out for a walk. You do like to see people. There was a child sitting on a gate. She was singing something. It'd got no tune to speak of. You stopped to listen; and she looked up, and saw the coat, and the ring.

She didn't run. You'd have liked her to run. She got down off the gate. She stood up very straight, and she held out her left hand to you, with the palm down; and she shut her eyes, and waited.

"No," you said. "I only..."

You'd got a sweet in your pocket. You put it in her hand. She stood there, with her eyes shut, holding it.

You went home by the back way. You did the book. It's got to be done by six.

"What was it called?" says Xian. It doesn't talk to you often. It used to go on for hours. "The place that you came from. You used to tell me about it. There was a carpet."

You look up. You know it perfectly well. You've got it here somewhere.

"I had it only the other day," you say.]],
	m = { { "mf_ruled_off", "You've got that page framed. No More After This. It's on the wall behind you, with the date, and people think that it's a motto. It was eleven days." },
		{ "mf_reins", "You'd told her once that it'd want somebody strong. You found it in her notes, when you cleared the drawer. She'd put your name, and she'd put a line under it, and then there was only the one word. It said, Poor. You've never made up your mind whether she'd been going to put something after it." },
		{ "mf_pin_took", "It's the same pin. It's the one that you took away from her. You'd had it in your pocket all that time, and you'd got to have one from somewhere." },
		{ "mf_tune", "Tib's gone. He walked off one night, and he left you the gloves. You can hear that tune, sometimes, if you've got the window open. It's a long way away; it's whistled. You know that you could find out who it was. It'd only take a two." },
		{ "mf_nin_word", "There was a young woman came, in the fifth year, with a green stone on a cord. She'd walked. She stood where you are now, and she looked at the desk, and the ring, and all the way down the buttons. \"I said that I'd wait till it was done,\" said Nin. \"I can see that it is.\" She'd nothing else to say to you." },
		{ "mf_pie", "You've still got it written down, what the cook said. You had to have seen the other one frightened. You've seen all of them frightened. You can't think why it hasn't worked." } },
	max = 3,
	x = { "Ring for the lamp, and do tomorrow's", "Somebody brings it. They put it down without a sound, and they go out backwards. It's a very clear light. You look at your left hand for a bit. And you dip the pen." },
	y = { "Take off the ring, just for tonight, and look at it", "It takes soap. There's a white place underneath, like something that's been living under a stone. It's quite a small ring. There'd be nothing in the world to stop you from leaving it there, on the blotter, and going out by the back door. You sit there and look at that door till it's morning." },
	go = { "mf_days", "mf_days" } },

mf_ga_end = { name = "The Good Pan", loc = "contested_border_marches", text = [[It didn't start again. You'd better be honest: some of it did.

There was a man in the salt towns who'd been saving it up for a year. There was a riot, somewhere, about hats. All that first week you both sat in Mrs Tindall's back kitchen, with your hands between your knees, and every time that the door went you thought that it was the war.

It was somebody wanting a loaf.

"They'd know, wouldn't they?" Corrin Ash kept on saying. "They'd have it to remember." And there'd be news of a fight, and he'd go grey; and then there'd be nothing for a month. And there was a carter came through who told you that he'd been in a big square, at a fair, and there'd been two men with their knives out, and one of them had stopped, and said, "Hang on. I've had this one. It's horrible." They'd gone off to get something to eat.

It's not gone. It's not nearly gone. It's only got a good deal smaller, and it's got to be done by hand.

{m}

They never did catch you. They got as far as the shop. There were nine hundred of them, stood about in the cabbages, and nobody'd got any more orders; and Mrs Tindall put her head out and said that if they were stopping they could wipe their feet. There are quite a lot of Hathersages, now, with very straight backs.

{a}

He's got his colour. He does the heavy lifting; there's a good deal of it, with flour. He's not much use before breakfast. He'll still sit up, some nights, and go through it all from the beginning, and say what he should have done, and you let him get as far as the roof.

"I went back for you, you know," he said to her, the other evening. He was drying up. "I didn't even think. I've been trying for the rest of my life to work out a way to make people do it, and I just went back in."

"I know you did," said Mrs Tindall. "Mind that. It's my good pan."]],
	m = { { "mf_looked", "\"Then let's look.\" He's got it painted up over the bread oven. People suppose that it's to do with whether the loaves are done." },
		{ "mf_tindall", "She's got the string. She used it to tie up the beans. You asked her if she thought that was wise, and she said that it was good string, and what else would you do with it?" },
		{ "mf_asked_men", "Dan never did hit Peter. He's been about to for years. They've got the forge together. You'll hear him, over the hammering. \"I've not forgotten!\" he shouts; and Peter says, \"After dinner.\"" },
		{ "mf_pan", "He'd known about the pan since the cabbages; you'd told him. It was three years before he told her that he knew. She hit him with a tea-towel. She's the only person in the world who could, that first week, and never felt a thing." },
		{ "mf_keys", "They've had the lock off that well. Ann Hathersage threw it in. She's Ann Bewick, these days, and they've knocked a gate in the wall; and his hands are still cold, she says, it's like being married to a fish." },
		{ "mf_socks", "There's a man who comes by, every winter, on his way up the high road, with a very big pair of socks. He stops for his dinner. It was the second year that he left them here, on the back of a chair. \"He'll not want them all,\" he said. They fit Corrin Ash." } },
	max = 3,
	x = { "Dry the rest of it yourself", "You take the cloth off him. He goes and sits down by the fire, with his boots off. He's asleep in about a minute. There's a moth going round the lamp. There's nothing in the world that you've got to do, except that dish." },
	y = { "Ask him if he'd do it again", "He takes such a long time that you've got to the spoons. \"The pan?\" says Corrin Ash. \"Oh, yes.\" He holds it up to the light, and he has a look at his own face in the bottom of it. \"I don't think that I'd do any of the rest.\"" },
	go = { "mf_days", "mf_days" } },

mf_gs_end = { name = "Nine Thousand Pairs of Boots", loc = "high_pass_road", text = [[You can still see where it was. The grass comes up a different colour.

They were there for three days. Hollow Ford sent up the pies. It came on to be fine, on the second morning, and you'd have thought that it was a fair. They were all drawing each other maps in the mud. "You go down as far as the river," they'd be saying, "and there's a tree with a face."

Nobody gave an order. There was just somebody who got up, that third day, about noon. He stood there. You could see him waiting to be told; and then he did up his lace, and he said, "Well, then," to nobody in particular, and he went off over a stile.

After that they went by ones and twos. They'd stop, and shake your hand, if they knew who you were. They mostly didn't. A good many of them left their boots. It's Ironwood's leather. You never saw such a sight, it was right along the road, both sides, as far as the bend. They'd all put them in pairs.

{m}

There was a fuss, of course. There were some letters. Madam Oake wrote eleven, and there was nobody to take them. She's got a clerk, and a cat; and she's got four kingdoms that have been told that they've got to see to their own drains. They're making the most awful mess of it. Nobody's put up a wall yet that you couldn't talk over.

You never found out if it'd have worked. You burnt the only page that there was, between you, and you've had some bad nights. There've been two wars, since then; they were small, but you try telling that to the people who were in them. You might have stopped it. You'll never know. You can carry that. You've got the shoulders, after all that marching.

{a}

There's a cottage by the milestone. It's got two chairs outside. People do stop. They see you there, and they come over, and they get down on the grass, as if somebody'd cut a string.

"You couldn't tell me how far it is?" they'll say.

"Where to?" says Corrin Ash.

You've noticed that they've hardly ever thought.]],
	m = { { "mf_len", "You had a card from Len. He's no hand at writing. He's drawn it. It's a gate, done in green ink, and he's put an arrow, and it says, Lifts." },
		{ "mf_arms", "You think about those arms, more than all the rest of it. There were nine thousand of them, up in the rain, and no two of them the same way. You'd been marching in the middle of that. You'd thought that you were the only one who didn't know where they were going." },
		{ "mf_he_said", "He tells it against himself. He does it very well, with the rain, and the hands behind his back. \"And I said that I hadn't the least idea!\" he says; and people laugh; and he always looks round, just for a second, to be sure that they're all sitting down." },
		{ "mf_coat_off", "It's hung on the back of the door, your coat. It never did dry out properly. There's a wren got into the bread pocket. She's had two lots out of it, and you've got to go in and out by the window till June." },
		{ "mf_burnt_himself", "\"You asked me if I wanted to be there,\" says Corrin Ash. It's an odd time of night to say it. \"At the stream. I'd only gone down to fill a kettle. I've never been so angry with anyone in my life.\" He's getting the cups." },
		{ "mf_socks", "There's a cairn, a bit farther up. It's all socks. It started off with just the one pair. He'd gone back for him, and there wasn't anything to find; so he sat down there, and he stopped until he'd finished being sorry, and it was eight days. He's got the inn, now. Nobody goes by it." },
		{ "mf_column", "They found that ticket book of yours, when they came to clear the tents. It's got a column in it that isn't on the form. Somewhere to go to, it says. They used it to get the last two hundred home." } },
	max = 3,
	x = { "Tell them that it isn't far", "They believe you. You've got that sort of a face, now. They get up, by and by, and go on; and they're walking quite differently. You look at Corrin Ash. \"Well, it might not be,\" you say." },
	y = { "Move up, and make room", "It's a good bench for three. It's better than that for four. The sun's got round to the front, and there's a dog asleep on somebody's feet. No one's said anything for some time." },
	go = { "mf_days", "mf_days" } },
}

-- the life afterwards: what the first day is like, by the ending; then two more days; and then it's just the morning
M.after = { id = "mf_days", go = "mf_days_go",
	first = {
		mf_gh_end = [[There's a bell for your watch, and there's a bell for dinner, and there's all the rest of the day in between, that isn't anybody's.

You'd forgotten what you do with one. You've been to look at the river. You've been to look at it from the other side. You've still got your Qi, and your two hands, and there's a road goes by the door with people on it.]],
		mf_gr_end = [[They've brought the letters. There are nineteen. You've got through them by ten.

It's a fine day. You can see it through the flap. There's no one who could tell you not to go out in it, and nobody who'd dare to ask where you'd been. You put on an old coat, one with ordinary buttons. You leave the ring in the drawer. It's only for an hour or two.]],
		mf_ga_end = [[You do the bread at four, and you've done by nine, and there's nobody wants anything of you till the evening.

You've been showing the Bewick boy how to breathe. He's no good. He keeps on laughing. He asked you if you used to be somebody, and you said that you'd been in the army for about a year, and he was very disappointed.]],
		mf_gs_end = [[You've limewashed the front. You've put in some beans. You did think that you'd be bored, and you keep looking round for it, as you would for a cat.

There's a good many who come by. There's always one who doesn't want to sit; he'll stand there, at the gate, turning his hat, and you can tell that it's not directions that he's after.]] },
	days = { [[It rains. You mend something. It's not a very good job, and it holds.

Xian's been practising saying nothing. It can do it for nearly an hour, these days, and then it tells you how long it was.]],
		[[You had the dream again. There's a hill, and a bench, and a gate at the top; and it's the same three days, and there's the horn. You always wake up before you've got there.

"You went down it," says Xian. It's sitting on the end of the bed. "There were other ways to go down. I have looked. They are still there, you know. They have only shut." It thinks. "I believe that it is what the next one is for. The next life. I should not hurry."]] },
	rest = [[It's morning, and there's the kettle, and there's the road.

You know how it goes. You wouldn't call it a story, any longer. It's only that somebody's generally at the door.]] }

-- the ways on to it. A sixth thing is what has to be true of you
M.add = {
	{ "a21_crossroads", { "Go down, and ask them for a grey coat", "You've got your reasons. You go through them, on the steps. They're quite good ones. You've lifted the bar yourself, or as good as; and you know, by about the fortieth step, that you'll not be coming back up.", "mf_gc_1", -6, { insight = 2, flag = "mf_grey" } } },
	{ "a21_parley_purpose", { "\"I'll come and hold the lamp\"", "He'd only said it to be polite. He looks at you as though you'd put a baby in his arms. \"You'd have to wear the coat,\" says Corrin Ash. \"I'm so sorry. It's the rule.\" Up on the wall behind you, there's somebody saying your name.", "mf_gc_1", -4, { insight = 3, flag = "mf_grey" } } },
}

-- what you did comes round again: { chapter, what has to be true, the words that it goes in front of, what it says }
M.late = {
	{ "mf_gc_3", "a21_kettle_bun", "There's one rule that you can't get used to.", "There's a bun on your blanket, one night. It's a day old, and it's been cut exactly in half. There's no note. You go and look out, and there's a man going off along the line with his hands behind him, eating the other one." },
	{ "mf_gc_4", "a21_cult_fight", "\"I had a village, too,\"", "\"It says here, 'armed with brooms,'\" says Madam Oake. She's looking at another page. \"That was you, I think. You told them to stand.\" She doesn't say it unkindly. \"They would have, too. That's what I can never get my own people to do.\"" },
	{ "a24_ironwood_contact", "a21_chose_turn", "Tarrow's stopped flickering.", "The young one's got both his hands flat on his knees. He keeps on rubbing them. They're worn through, the knees of that uniform, and they've been darned; and you know where he was, then, and what he was doing. He'd have been one of nine thousand. He'd got a tent-peg in his hand." },
	{ "a24_ironwood_contact", "a21_chose_shield", "Tarrow's stopped flickering.", "You know the young one. You'd had your back to a path, and he'd been in the second row; and there was a doll lying in the road. He'd stepped over it. He'd broken step, to do it. You'd wondered if anyone would say anything to him." },
	{ "a24_ironwood_contact", "a21_chose_drown", "Tarrow's stopped flickering.", "The young one's got a bit of cord round his wrist. It's got a knot in it, the sort that they used to tie on the Terraces. It must have floated. He sees that the old one's looking, and he pulls down his cuff." },
	{ "a31_council", "a21_chose_turn", "\"I'd better do it,\" says Wei Lan.", "There's a bit of room on the log, on both sides of you. They've left it quite politely. There's a man across the fire who was up on that ridge, with his chin half shaved, and he's looking at your hand. He's not taken his eyes off it. You put it in your pocket." },
	{ "a31_council", "a21_chose_shield", "\"I'd better do it,\" says Wei Lan.", "There's somebody leaning on your arm. She's grown. She'll have come with the hats. She's got a doll by the leg, with some river still in it, and she's not said a word to you. She's only come to stand by you, as you'd go and stand by a wall that you knew." },
	{ "a31_council", "a21_chose_drown", "\"I'd better do it,\" says Wei Lan.", "Geng's here. He's got the mallet. He's brought it all this way in a bit of blanket, and when people ask him what it's for, he says that he's looking after it. He gives you a nod. You're the only other one who knows what it weighs." },
	{ "a31_council", "a21_kettle_ask", "\"I'd better do it,\" says Wei Lan.", "There's a letter in your pocket. It came by a boy, who'd had it off a carter. It isn't signed. *No,* it says. *You asked me, and I've thought about it since. I still don't. It's a great nuisance.* There's a ring on the paper, where somebody's stood a kettle." },
}

M.join = {}
M.turn = {}
return M
