-- XianFork10 (v28 part 101): the four last chapters of the road where the chair comes to bits, the days after them, the ways in, and what you did before coming round again. The road itself is in XianFork9.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_tc_end = { name = "Somebody Good", loc = "riverbend_town", text = [[Nobody in that country's fallen over for thirty-one years.

It's very beautiful. People come from a long way off to look. There's not a gate that squeaks. You'll see a man go up a ladder with his eyes on his newspaper; and there's a rung there, each time, for his foot. The children don't have scabs on their knees. They sit in rows, along the top of the bank, with their hands in their laps. They're good children. They're waiting to be told how it comes out.

You're still on the door. It's a nice job, and there's a stool.

{m}

She hums. You can hear it from where you sit, if there's no one in. She doesn't talk much, now. It isn't that she can't. She'll begin on something, and there'll be a loose slate, in the north; and you see it go by her, whatever it was, like a face at the window of a coach.

The little girl's thirty-three. She comes on Sundays.

{a}

And there's one evening, when you're locking up, that you hear a bump.

You'd forgotten what it was. You think it must be your heart. You go out on the steps, with your keys. There's a small boy down at the bottom of them, sitting on the stones, with his legs stuck out in front of him. He's looking at the palm of his hand.

He isn't crying. He's far too interested.

You go cold all over. You turn round and look in, all the way up that long floor. She's in the chair. She's got her eyes open. They're brown; you'd not remembered that they were brown.

"I let him," says Lettice Gannet. Her voice is all rust. "He was running. He was running so beautifully. I hadn't the heart."]],
	m = { { "mf_t_onion", "There was that night with the onion. You've both of you lived on it, for years. She'll say, \"Bump,\" to you, sometimes, out of nowhere, when it's been a long day, and you've got to go and stand behind a pillar." },
		{ "mf_t_tuesday", "She'll ask you what day it is. You say Tuesday. You've never been able to go back on it. There's a whole country keeps two calendars, and nobody's ever asked why." },
		{ "mf_t_sorry", "\"What would you have done?\" she'd said. You've had thirty-one years to think of the answer. You've got it, now. You'd have asked if anybody could lend a hand. It's five words, or six." },
		{ "mf_t_lifted", "They took you off that door, for a month, for lifting the baby over. They put you back. There'd been nobody else who'd remember to bring the soup." },
		{ "mf_t_byebye", "\"Bye-bye, chair,\" she'd said, the little one. She still does. She's got grey in her hair, and she says it at the door, just the same, and she doesn't know that she's saying it." },
		{ "mf_t_practice", "\"They've got so out of practice.\" You wrote it down, that day. You've seen a grown man stand and look at a button that had come off, till it was dark." },
		{ "mf_t_warden", "You had a card from the Warden. It's still got its piece; it hadn't thought that you'd want it back. \"I pull,\" it had put, \"and there is nobody at the other end. I have gone on, in case.\"" } },
	max = 3,
	x = { "Go up and take one end of it", "You go straight up that floor in your big boots. You get hold of the arm of the chair, where the peg is. \"What are you doing?\" says Lettice. You tell her that it's the back rail that comes out first; you ought to know. There's a boy, in at the door, with his hands all over grit. \"Is it heavy?\" he says. \"It's horrible,\" says Lettice Gannet. She's holding out a leg of it. \"Do you want a go?\"" },
	y = { "Sit down on the step with the boy", "\"What is it?\" he says to you. He's holding it up to the light. It's a graze. It's no bigger than a bean. You tell him that it's where he stopped. You've got a hanky. He won't have it. He's got up, and he's gone all the way to the top of the steps, and he's looking down them, and you can see just what he's thinking; and there's nobody, in the whole of that hushed, kind country, who's going to tell him no." },
	go = { "mf_days", "mf_days" } },

mf_ts_end = { name = "A Splinter Each", loc = "nine_stair_city", text = [[They teach it to them with their letters. It's got a rhyme. It comes in between how to tie a bow, and not talking with your mouth full.

"If it pulls you, pull it back. If you can't, then give a shout." There's some more. It's got a verse with a cow.

You've lived so long that it's a bother to everybody. You had a splinter, once, under your thumbnail, and it's gone in so deep that you couldn't say where you leave off. There's nobody gives them out now. They're born with it. You'd see them, in their cots, no more than a day old, frowning; with one fist up in the air, holding on to a corner.

{m}

It's leaned five times, since the hats. There was the one that went on for a week. You'd slept in shifts, all the world over; you'd get a tap on your shoulder, from nobody, from the far side of the sea, and it would mean, "Go on, I've got it, you have a lie-down."

There aren't any songs about who did it. They did try to write one. It's got thirty million verses, and they've only finished eight thousand.

{a}

You're in the park, on a bench. There's a girl got lost. She's with a school. She's wandered off, and she's standing there in front of you, with a label on.

"Are you old?" she says.

You say that you're afraid so.

"We did about the olden days," says the girl. "There was a chair." She's got her head on one side. You can see that she's never been able to make it come right. "And there was only one person in it. And they had to do it all by themselves."

"That's right."

"Why?" she says.

It's a very fair question. You open your mouth. There were such a lot of reasons, at the time.]],
	m = { { "mf_t_company", "\"It's company,\" you'd told them, that night in the barn. It's in the dictionary, now. It's the third meaning down." },
		{ "mf_t_infant", "That baby who had the first one is a great-grandmother. She's got it in a ring. She never could be got to say thank you for it. \"I'd have liked a rattle,\" she says." },
		{ "mf_t_lantern", "You held a light for an old man, for nineteen days. You've still got the crick in your arm. He died that winter, with his boots off, at a hundred and one, and every single person who'd ever been told to mind felt somebody let go of their sleeve, very gently, so as not to startle them." },
		{ "mf_t_shook", "You never did get that hat. You go by the shop, and there's one in the window with your name on it. It's a joke. It's been there for fifty years. They dust it." },
		{ "mf_t_yours", "\"I'll have yours tomorrow.\" People say it on doorsteps. It just means goodbye. Nobody knows that there was an old fellow, by a wall, who'd meant it." },
		{ "mf_t_monday", "The Warden keeps a calendar shop. It's got all of the days. It'll come out from the back, if you ask for a Thursday, and say, \"Ah,\" and go up the ladder." },
		{ "mf_t_threw", "You've still got the string. It was only the one end you ever saw. You'd thrown it out into the dark, and shouted for next door, and you'd not known, then, how much there was of next door." } },
	max = 3,
	x = { "\"I don't think that they'd thought of asking\"", "She turns it over. \"That's silly,\" she says. You say yes. \"I'd have done some,\" says the girl. \"If they'd said.\" She's looking up at the sky, over the roofs; and her chin goes down, and her feet go apart. It's only a little one. You feel it go by. You've got your own hand out, to help, before you've thought. \"I've got it,\" she says to you, kindly." },
	y = { "Budge up, and let her sit", "She gets up on the bench. Her feet don't reach. You both sit there, and look at the ducks. You don't tell her why. You think that you never really knew. After a bit there's a teacher comes running down the path, with her hair coming undone; there are thirty others, behind, in a string, all holding on to one another's coats. \"There you are,\" says the teacher. \"We felt you'd gone.\"" },
	go = { "mf_days", "mf_days" } },

mf_tl_end = { name = "Nobody's Holding It", loc = "mortal_world", text = [[You've got a house by the sea, and some days you've got the sea by the house. It comes up and has a look in at the window. You've put a mat out.

You've had to learn it all over again. Everybody has. There's no saying where a road'll go to; so people have got into the way of asking one another. You can't make a plan. You make a kind of an offer. You put your beans in, and you tell them that you'd be glad of some beans; and you've had beans, and you've had a very small choir, and there was one year you'd a letter from your aunt.

{m}

There are fewer clocks. There's a good deal more knocking. That's what those two had taken away with them, out of your kitchen, that first morning; they went and told the rest. There's nothing up there, or down there, or under the hedge, but it'll come up to your door now and tap on it. "Is this a good time?" it'll say.

It isn't, always. There was a bad year. There was one when it was dark for nearly all of March, as the dark had met somebody. You'd all of you gone about with lamps, falling over the furniture. You'd got angry. You'd said, there ought to be someone you could see about it.

And there wasn't. You'd stood there, with your lamp. And you'd gone next door.

{a}

The three of you go up the hill, tonight. There's Lettice, she's got a stick; and there's the tall one, who's never learnt to sit. There's a place where you can see it all from. It's rolling about, down there, with its lights on. It's got one bit that's gone off to sleep on another bit. There's a river, right up in the air, going home.

"It could stop at any minute," says the tall one. It says it with great contentment. "There's nothing to make it go on."

"No," says Lettice.

It goes on.]],
	m = { { "mf_t_breakfast", "They still come for their egg. The heap's got its own saucer. It's never been the same shape twice, and the tall one's never once got through it without having to be lent a hanky." },
		{ "mf_t_knocked", "You put up a stone, for all of them who'd sat there. It doesn't say what they did. It only says that they'd thought it was a wall, and it was somebody at the door." },
		{ "mf_t_goback", "\"You'll have to go back,\" you'd told them. The tall one looked for that door for eleven years. It was only being polite. It found one, in the end; it was the door of a baker's, and it's been there ever since, on the till." },
		{ "mf_t_wall", "There's four yards of wall that stays where it is. People come from all over to lean on it. He won't take any money. He's got a bench there, and he likes to see their faces." },
		{ "mf_t_walk", "You don't look down, now. You put your foot out, and you say thank you. You've got to be such friends with it that it'll sometimes come up a stair early, to save your knees." },
		{ "mf_t_better", "He never did like it, the man in the cap. You see him go by, with his arms out. You'd told him that it was better. You go round and hold his ladder for him, every spring. You've never been able to put it right, and you've never missed a year." },
		{ "mf_t_thumb", "You'd kept that thin one back, and it was the last thing that you burnt. You'd said that tune to it, going in. You hear it, some nights, off the sea. It's got better. Whoever it is, they aren't frightened of the evenings any more." } },
	max = 3,
	x = { "Let go of the gatepost", "You'd not known you were holding it. You've had hold of something or other for the whole of your life. You take your hand off, one finger, and then the next. There's a lurch. You come up on your toes; there's Lettice, coming up on hers, with her stick going round, and her skirts out like a bell. \"Oh, I say,\" says the tall one, and it's got you each by a sleeve, and it's laughing. It isn't heavy. It's only never been let off before." },
	y = { "Tell it goodnight", "You say it out loud. You feel a bit of a fool. \"Goodnight, then,\" you say, to the lot of it, over the gate. It doesn't stop what it's doing. But there's a kind of a shuffle goes along it, from the one end to the other; it's as it is with cattle, in the dark, when they've heard who it is. You go on in, and you leave the door on the latch, in case." },
	go = { "mf_days", "mf_days" } },

mf_tr_end = { name = "The Round", loc = "river_village", text = [[You've done it forty-one times. You know where to put your feet.

You've been to all of their weddings. You've been in every one of those kitchens with your coat off. There are a hundred and twelve kettles, and you could tell them apart in the dark. They've handed it on; there's hardly a one who's the same as when you started. There's a midwife, there's a man who does the windows. There's a very bad poet, over at Stoke, who leans like a horse.

They say, "How's it been?" to you, these days. You'll say, "Oh, fine." And they put the kettle on, and they look at the shelf.

{m}

It's never been still, for one minute. You'd thought, the first year, that you'd get it so that it was right, and then you could stop. You can't think, now, whatever you'd supposed that you'd do next.

It's your knees. You've got so you do it in fourteen months. And then it's sixteen.

{a}

You're sitting on a wall, outside of Nether Sallow. You've got the sack next to you, and the chalk. You've only sat down for a minute. It's got quite late.

It's been a bit off, today, all day. It's as if there was one of them gone quiet; you'd been round it, in your head, door by door, and you'd counted them all, and there's a hundred and twelve, and they're all pulling. You couldn't think which it was.

It's you, you see. You'd never thought to chalk your own.

There's somebody coming up the lane, with a lantern. She's got big boots on, and she's walking like a person who's late. She's about thirty. She's got her chin stuck out. You'd know those feet anywhere.

"It said, come sooner," says Amabel. She's cross. She's been running. She holds the light up, and she has a good look at your face. She sits down on the wall, and she doesn't say anything at all. She's giving you time.

"Well," you say. "There was one night."]],
	m = { { "mf_t_names", "They write to each other. You'd never meant it. There's a hundred and twelve of them, and they've got a dinner, once a year, and there's always a row about the potatoes. You sit at the end. You don't know who thought of having an extra chair." },
		{ "mf_t_chalk", "There's a little chair by every one of those doors. It's got so that people put them up who haven't got a piece at all. It just means that you can knock." },
		{ "mf_t_mine", "\"Is it a chair?\" Lettice had said to you, on that bridge. You did it all by yourself for nine years, to show her. You woke up in a ditch, one morning, with the sack on your chest; and you'd got up, and gone and found her, and said, \"Yes.\" She'd had her coat on already." },
		{ "mf_t_amabel", "\"This is Amabel's,\" you'd said, with her standing on that kitchen chair. You've said it eighty times since, for other people. You stand them up on something. You've got to say it so that they all hear." },
		{ "mf_t_under", "You go in under that sink, every time you're at Pobjoy's. You're far too big. It's got a cushion in there now. You have your sandwiches." },
		{ "mf_t_nails", "You'd tried to take it off her, that once. She's never let you forget it. She's got a hammer on her belt, and she shows it to you." },
		{ "mf_t_boat", "The boy with the boat's an admiral. He's still got it, in his hat. He'd been offered a proper one, with a sail, he'll tell you; and he'd had to say that he was busy." } },
	max = 3,
	x = { "Hold out the chalk to her", "\"Oh, no you don't,\" says Amabel. She's gone red. She's got the chalk in her hand, she's holding it as if it were hot. \"Whose is this? I'm not taking it off you. You've got to say.\" So you get up on the wall. It takes two goes. There's nobody there but an owl. You say it properly, as you would for anyone. And then you go home with her, and she puts you in the chair by the fire, and next door comes in; and you find out that it's a hundred and thirteen." },
	y = { "Tell her about it, all of it, from the crossroads", "It takes until it gets light. You've never told anyone, right through. She doesn't say that you should've said. She gets the flask out. When you come to the end she's got her feet up on the wall, next to yours, and she's pushing at something, without noticing. So are you. \"Right,\" says Amabel. \"It's Stoke next, isn't it? You take the lantern. I'll have the sack.\"" },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other fork's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_tc_end = { [[It's your day off. You've had one since the spring; there's a rota for the door.

You've gone for a walk, and you tripped. It was a tree root. You lay there with your nose in the grass, and you'd got a stitch from laughing. There's somebody been by, and asked if you were all right, and they'd run all the way across a field to do it.]],
		[[There's a sort of a school, in the afternoons, where that building was. It's got mats down. It's for grown-ups. They're learning to drop things.

You help with the beginners. "It'll *break*," they say to you. You say yes. You've got through nine dozen plates.]],
		[[You've had some soup brought. It was Lettice who made it. It's burnt.

"I had some of that," says Xian. It's got a spoon. "It is very bad. I have not been so glad of anything for thirty-one years." It looks about it. "I was getting anxious," it says. "I had put a foot wrong, on purpose, on some stairs, and it was put right again before I had got there."]] },
	mf_ts_end = { [[You've been told to stop in bed. You've had a cough. You've had a tap on your shoulder every ten minutes since breakfast, and it's all of them, saying that they've got it.

You've got up. You couldn't sleep for being let off.]],
		[[There's a parcel come. It's from eight people that you've never met. It's a cushion, and they've each done a bit of it, and it doesn't match.

"We felt that you'd a draught," it says.]],
		[[You lean, about dinner-time. You're on the stairs. You don't think about it.

"I have one as well," says Xian. It's a little shy. It shows you; it's in its hatband. "I was not sure that I would be counted. I asked the old man, and he told me to mind, as it was sharp." It's got both of its hands flat on the wall. "I am leaning now," says Xian. "Can you tell which one is me?" You can, as it happens.]] },
	mf_tl_end = { [[It was a Wednesday when you went to bed. You open the curtains, and it's a wood.

It's a nice one. You take your tea out. There's a path in it that goes a little way in front of you, and stops for you to catch up, and it's got the look of something that would like to show you what it's found.]],
		[[You've put your boots on, and there's a star in the left one. You've told them and told them.

You take it out by the scruff, and put it on the shelf, to cool. It's a good light to shave by.]],
		[[You've had a knock. It's Xian. It's got its hat in its hands.

"I have not got anything to tell you," says Xian. "I always knew what came next, before. It was a great part of the work." It looks behind it, at the road. The road's gone. "I have no idea whatever," it says. It comes in, and it sits down, and you see that it's trying very hard not to look as pleased as it is.]] },
	mf_tr_end = { [[She's gone off with the sack. She was up before it was light. She's told you to put your feet on something.

You do the washing-up. You look at the road. You've got your boots on, you find; you must have done it while you were thinking about something else.]],
		[[You've had your first visit. It was Mr Pobjoy's grandson. He sat there, and he looked at the wall. "How's it been?" he said.

You'd got as far as *fine*. You'd never noticed how long it takes, that kettle.]],
		[[There's a chalk mark, by your door. It's got four strokes. Somebody's put a hat on it.

"I did the hat," says Xian. It's been standing out there, you think, for some time. "I have been round after you, you know. Forty-one times. I was half a day behind. They used to say to me, you have just missed them; and they would give me what was in the pot." It rubs at its knee. "I should like to stop here for a bit," says Xian. "If it is not my turn."]] },
}

-- the third thing is what shuts the others; false means that you can still turn back
M.add = {
	{ "throne_deliberation", { "\"What if there isn't a chair?\"", "It comes out rather loud. The Monk's got as far as his third finger, and he leaves it there, sticking up.", "mn_tq_1", 0, { insight = 2 } }, false },
	{ "throne_paths_open", { "\"What if there isn't a chair?\"", "You're all by yourself in the middle of the floor, with the whole of it leaning on you, and that's what you say. There's a sort of hitch in it. It's as though three people had been pushing at a cart, and somebody'd asked them where it was going.", "mn_tq_1", 0, { insight = 2 } }, false },
	{ "mn_tq_1", { "\"Has anybody got a chisel?\"", "\"I have,\" says the Monk. He says it before he can have thought. He's had it in his sleeve for eleven years; he couldn't tell you why he'd kept it. The Hunter says a short word. And the Warden gets up, and dusts off its knees. It goes round behind the chair, and it takes hold, to keep it steady for you.", "mf_tb_1", 3, { insight = 4, flag = "mf_t_chisel" } }, "throne_left" },
}

M.late = {
	{ "mn_tq_1", "asked_alternative", "Heaven's still leaning, and the Abyss,", "You'd asked it something of the kind before, when you first came in. You'd asked if there was any way that didn't want someone to sit there. \"I gave you an answer,\" says the Warden. \"It was a good one. I had it ready.\" It's frowning. \"I do not believe that I had listened to what you said.\"" },
	{ "mf_tb_1", "gate_uncertain", "The Hunter lays them out in rows on the floor.", "\"I don't know why I'm here,\" you'd told that gate, with your arms by your sides, and it had opened right back to the wall. You've got a peg in your hand, and dust in your eyes. You think that you're beginning to have some idea." },
	{ "mf_tb_1", "gate_ambitious", "The Hunter lays them out in rows on the floor.", "\"Power is power,\" you'd said to that gate. You'd had to come in sideways. You look at it, laid out on the floor. It's a lot of old wood that people had been careful with. You'd have been the hundred and thirteenth. You wonder what you'd have mended." },
	{ "mf_tb_2", "rev_asked_warden_want", "There's a hundred and eight in the sack.", "You'd asked the Warden what it wanted, and it had started to answer, and it hadn't got one. \"I should like it not to be me that has to tell the next ones about it,\" it had said. It's been standing there, behind you, holding the gate. It comes to you both at the same moment that there aren't going to be any next ones." },
	{ "mf_tb_2", "set_full_terms", "They go off down three different roads.", "\"Share everything we find,\" you'd said to them, on the way up. \"No secrets in there.\" It was only so that nobody'd get a knife in the back. \"You did mean it, then,\" says the Hunter. She's looking at the sack." },
	{ "mf_tb_3", "rev_asked_last", "So you tear up the list.", "The last one who'd sat there used to hum, the Warden had told you. They used to say what day it was, and they were very often wrong. You'd thought that it was sad. You hear Mrs Pobjoy, through the wall, going at those potatoes. She's humming. She hasn't got the tune right at all." },
	{ "mf_tb_4", "rev_asked_prep", "You don't know what to say to him.", "\"Sleep,\" the Warden had said, when you'd asked what the next one would need. \"And somebody to come back for.\" You'd had it told to you. You'd carried it all this way, with the rest, and you'd never given it to anybody." },
	{ "mf_tb_4", "refused_terms", "You don't know what to say to him.", "You'd not have any terms, when it was the four of you. You'd figure it out as you went, you said. You'd had the other three to do it with. You look at his kitchen. There's the one chair, and there's the one cup." },
	{ "mf_tb_5", "asked_sit_now", "There's a cushion.", "It had been nearly the first thing that you'd ever asked. What happens, if somebody sits in it right now? \"It is interesting,\" the Warden had said, \"that it was the first thing you asked.\" You know just how she'd come to be here. You don't say so." },
	{ "mf_tb_6", "cross_alliance", "There's a man with a peg, far away up north,", "\"We go together,\" you'd told them, at the crossroads. \"This is too large for any one of us.\" You'd thought then that you were counting to four." },
	{ "mf_tb_6", "cross_compete", "There's a man with a peg, far away up north,", "\"We each go alone,\" you'd told them, at the crossroads. They'd nodded. They'd thought that it was sensible. You can feel all three of them, now, on their three different hills; they're pulling as if they'd got hold of the same rope." },
	{ "mf_tb_6", "studied_murals", "And the door's banging, and there's the road;", "There was somebody at the end of that line, on the wall of the hall. Everyone else was going toward the chair. They'd been kneeling down by the side of it, and looking straight out at you. You'd thought that they were praying. You think, now, that they were looking for the peg." },
}

M.join = {}
M.turn = {}
return M
