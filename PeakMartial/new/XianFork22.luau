-- XianFork22 (v28 part 108): words for XianMains. The four endings of the third road out of Stonegate (the road's in XianFork21), and the days after them.
local M = {}
M.arc = {}
M.apart = "mf_"
M.ch = {}

M.ends = {
mf_rb_end = { name = "Fair, Later", loc = "eastern_road", text = [[They've got a word for you, down in Stonegate. They say that it's in.

"Is it in?" they'll say, of a morning, and somebody'll put their head out at the door. They don't look up. They sort of lean. "It's in," they say; and they'll do the sheets.

It isn't always fine. You'd not want them to think that you were only for that. There's a week in February when you're simply sad, and it gets into everybody's shoes. They're very nice about it. They light the lamps early, and they say to each other that it's bound to be somebody's birthday.

{m}

You go all the way up, now. You've been past that bend more times than there are leaves. It never turned you round again. How could it? You'd have had to be somewhere else. You go in at the gate, up at the top, by the pane that's gone; there's something in there that's had its back to a door for three thousand years, and you go over it from its head to its feet. It lifted its face up. It said, "Oh. Is it spring?"

You weren't ready. You'd never have been ready. You were only ever, as it turns out, a good deal bigger than you'd been trying to get through.

And there's a coat. It sits against the post, with a hat on. The children go up and put things in the pockets. They ask it for a dry Saturday, or for a bit of wind to get a kite up; and they shut their eyes, and wait, and they've got such small cold ears.

{a}

They'd used to call you by a name. It had been a good one. There were three people who'd say it. You've got it somewhere. It's under a stone, or it's in the bottom of a well. There's a kind of a sound that the grass makes, when there's nobody there, just before it's going to rain.]],
	m = { { "mf_r_hour", "You're in at six. They've got a chair for you, and a peg. You've got to be told what's happened, all over again, every night, you've been so far; and Vesh tells you, with her mouth full, and you sit there and hold your egg." },
		{ "mf_r_hat", "He never would have that hat back. He goes about bareheaded, in all weathers. He says that he finds he gets the benefit." },
		{ "mf_r_which", "Somebody comes up, in the autumns. She stands in front of the coat. She says a word to it, just the once, and waits, and does up the button. You'd like so much to know who it is." },
		{ "mf_r_fire", "You're warm days, mostly. You're the one in October that nobody was expecting. You're a bit of lightning, now and then, a long way out, over somebody else's sea." },
		{ "mf_r_water", "You're soft rain, and the wind that comes after. You know every roof in the place. You go down that hill on the first of April, singing, and take somebody's fence." },
		{ "mf_r_earth", "You're the sort that comes up from underneath. It smells of cellars and new bread. There's a morning, about March, when the whole hill's let its belt out, and that's you." },
		{ "want_home", "There's a window that you go to look for. You've been as far as there's any air. You'd know it by the lampshade. You'd only want to steam it up a bit." },
		{ "want_count", "They'd notice, if you were gone. It's the first thing that anybody says to anybody. You'd never thought of being the thing that people talk about when they've got nothing to say." } },
	max = 4,
	x = { "Rain on the roof of the inn, all night", "It's not hard. It's only just enough to hear. There's a big man in there, who hasn't been up the hill for a week. He's got his feet on the stove. He's listening to you go along the gutter, and down the pipe, and drip off the end into the bucket; and he thinks that he must get that pipe seen to, and he's asleep before he's got to the end of it. You do every roof in the street. You do them one by one." },
	y = { "Find that name", "It takes you all of a summer. You look under everything. It was in the pocket of the coat, right down in the lining, with a plum stone. You say it. You say it so that it goes over nine counties, and bangs a door; and there's an old woman in a garden who sits up, with a trowel in her hand. \"There you are,\" says Vesh. She's as cross as two sticks. \"I've been keeping you some dinner,\" she says." },
	go = { "mf_days", "mf_days" } },

mf_rc_end = { name = "Nobody Here Knows How", loc = "eastern_road", text = [[There's a row of huts. There's a bell. Somebody's put a rail in, up at the bend, on the side where the ice is.

You never meant to have a school. You still say that it isn't one. It's eleven years, and there've been some four thousand people up that road; and you couldn't tell anybody what it was that you'd taught them. You tell them where the spoons are. You tell them that you were turned round four hundred and six times, and you show them the wall. It's all in nail, it goes right round the back.

{m}

They come down again, that's what's changed. They used to go up there, all those people, with their banners and their big lamp, one lot after another. They'd get to that gate and they'd be the ones who were going to do it. You've got to be so alone, to be the one. They go up from here by twos, with a flask. They get to the top, and there's something behind the door that asks them what they've come for; and they look at each other, they say, well, what do you need? And they come back at the weekend, and tell you what it said.

They mended it between them. You couldn't say who. There was a glazier, and there was somebody who was good with hinges. There was a day when nobody had to hold it shut any more, and it was a Wednesday, and you were doing the beans.

{a}

You've not been. It's got to be a bit of a joke. "Have you still not been?" they say. You've had the bag by the door since the second year. You get as far as your boots; and there's always somebody at the bottom of the road, with their hat pulled down, going up, and coming back, and going up.

There's one tonight. It's raining. They're ten years old, or they're eighty. They've stopped, and they're reading the sign.]],
	m = { { "mf_r_shown", "You do it for every new lot, on their first morning. You go up in front of them, and get turned round. You could walk it in your sleep; so you've got to think of something. You think of them all clapping. It gets you every time." },
		{ "mf_r_last", "\"I'll go when you've gone,\" you'd said to an old man on a wall. He went. They all did. He'd told you what it was that you were doing, and you've never been able to put it down, or to be quite sorry." },
		{ "mf_r_peas", "Osric's on the top terrace, with the beans. He'd told it eighteen times, the thing about the bridge, before he'd got to the end. It was raining. He tells it to anybody. He'll tell it to a cat." },
		{ "mf_r_lamp", "There's a lamp goes up to the bend at nights. There are nights when it isn't even you. You see it from your bed, going up, and coming down; and you lie there, and you know just when it's going to turn." },
		{ "mf_r_sign", "It's the same sign. They've offered to have it done properly. SOUP AT SIX, it says, going round the corner." },
		{ "mf_r_hands_up", "They'd all put their hands up. You think of that whenever you start to be somebody. It's a fine thing to have made, a place that'd be all right by dinner time." },
		{ "want_why", "They ask you why it was you. They'll do it late, when the fire's low. \"I got here first,\" you say, \"and I couldn't do it.\" It's the only answer to that which you've ever liked." } },
	max = 4,
	x = { "Go down to them with an umbrella", "They've got a face like a shut door. \"I can't do it,\" they say to you. \"I must be doing something wrong.\" It's a voice that you know. You heard it all one winter, through the wall of your own head. You hold the umbrella so that it's mostly over them. \"Oh, good,\" you say. \"We were wondering when you'd come.\" And you see it go, that whole lovely lot of string, all the way down. \"I've not been either,\" you say. \"Have you eaten?\"" },
	y = { "Pick up the bag, and take them with you", "You hadn't known that you were going to. You've got the bag in your hand. \"Come on,\" you say, \"I'll get turned round with you.\" You go up in the rain. They want to know what the wall's for; you're telling them about the nail, and a chart, and a person with a barrow. You're a good way into it. They've got you by the sleeve. And you hear, from down the hill, very small, a bell going, and doors, and every single person that you know beginning to shout. You look at the wall. It's on your right." },
	go = { "mf_days", "mf_days" } },

mf_rd_end = { name = "An Ordinary Cold", loc = "stonegate_inn", text = [[You've got a cold. It's a beauty.

You're in the big chair, by the stove, with your feet in a bucket. There's a wedding on in the yard, and you've been told that you're not to go out in the damp. They bring you things. You've had three sorts of cake, and somebody's baby.

You're sixty-one. You've got a bad hip, and a good knee. You had a shop for a while. You've been in love, about as well as most people are, and you've been to a great many funerals and brought a pie; and you've never since that morning been able to hear a mouse turn over, or known what was behind a door.

{m}

They got it all mended, up there. It wasn't anything to do with you, you tell people. You'd only knocked. It had come out in the end, that great sad thing, and stood on its own step with the sun on it, and nobody'd had to break it or carry it. It comes down for the lambs. It's never got the hang of the stile.

And the three of them went on. You'd told them to. They go over, now and then. You'll be pegging something out; and there's a sort of a whistle, right up high, and you put your hand up to your eyes. Vesh always drops something. It was a pineapple, once. It came through the shed.

They don't get any older. You see them see it, when they come in at the door, before they've got their faces ready. You've got to be careful of that. You go and put the kettle on, and you stop in there until you've all got over it.

{a}

"Do you never want it back?" Yezi'd asked you. She'd sat where you're sitting. She'd got a light under her skin like a lamp in a tent.

You'd had a think. You'd a sock in your hand. There was rain coming; you'd known it by your hip.

"I'd only leave it somewhere," you said.]],
	m = { { "mf_r_bean", "You can remember how it went. It was past your nose, and under the door. You've caught yourself looking, in draughts." },
		{ "mf_r_thorn", "They come from all over to see that tree. It's never been out of flower since. They have it in for weddings. There's a bit of it in a jug, by your elbow, making you sneeze." },
		{ "mf_r_asleep", "You'd let it go in your sleep. You've told people that it was a great decision. You tell it with your hand on your heart; and Halden, if he's there, has to go and look out of the window." },
		{ "mf_r_talk", "It still talks to you through doors. It's got used to it. You'll be in the bath, and there's a sort of slide, and a bump, and a voice says, \"What did the wren do then?\"" },
		{ "mf_r_plum", "It's got a plum tree. It spat that stone out in the right place, in the end, after three thousand years of everything else. You get a basket, every August, with a list of all of their names." },
		{ "mf_r_nap", "You'd had your mouth open. You've been told so. There's a song about it, they sing it in the south, there's a great deal in it about a hero, and never a word about the snoring." },
		{ "want_strong", "You'd wanted to be so strong that nobody could drop you. They've got to help you up, now, off that chair. It takes two. You put your arms up, like a child, and they've never once dropped you." },
		{ "want_home", "You'd never have thought that you'd be let off so lightly. There's a hall. There's a switch, and a mat. It isn't that one; you've got the lampshade nearly right." } },
	max = 4,
	x = { "Go out in the damp", "You've got the blanket round you. You've got one slipper. There's the lanterns, and there's a fiddle, and somebody shrieks, \"You're supposed to be in the warm!\" and you're off, you're in the thick of it, you've got a bride on the one side and a goat man on the other. You can't do the turn. You go left when it's right. You've no breath and your nose is running, and there isn't one single part of you that's anywhere else." },
	y = { "Stop in, and listen to it through the wall", "You hear them go round. You hear the boards. You can tell who that is, by the thump. You couldn't have told that once; you'd have known it, you'd have had it handed to you on a plate, with their heartbeats. You've had to learn it. It took you thirty years. You've got your feet in a bucket, and your eyes shut, and you go down the whole of that yard in the dark, saying them over, and you don't get one of them wrong." },
	go = { "mf_days", "mf_days" } },

mf_re_end = { name = "In the Autumn", loc = "eastern_road", text = [[It's clean.

You come to the end of the third form, and there's nothing the matter with it. You go back over the entire thing. There isn't a hair that you'd move.

It's a fine morning. You don't know what year it is. The hut had come down, some while ago; you'd gone on sitting where it was. The thorn died. You remember that you'd noticed.

So you're ready.

You get up. You could take that hill under your arm. You could pick the moon out of its bed and put it back the other way up. There's nobody, there's never been anybody, who's got so far on as you have; and you dust your knees, and you go up to the bend. The road's gone to grass. You can hardly find it.

There's a wall. It's fallen in. You're at eighteen; and there's a stone there with a white bit.

You think, Now.

{m}

And you're going downhill.

You stand still for a good while.

You could go through it. You could put your shoulder down, and there's no road ever made that'd hold you. You could take the hill away. It wouldn't be the same, though, would it? It'd only be a place where there'd been a hill. And you'd be standing there, being the one who'd done it, with nobody whom you could tell.

{a}

There was a stone, once, down in the town, with four names on it. The one had been cut a long time before the others. It hadn't got a date. They'd not liked to put one. They'd left a space, and somebody'd scratched in it, with a knife, not very straight. It said, SAYS AUTUMN.

It's got moss on. You used to be able to read it, from here.]],
	m = { { "mf_r_supper", "You'd left a lamp in, once. You'd gone back for it. They'd stood at the bottom of the hill, the three of them, for twenty minutes, stamping, with somebody saying, \"Give it a bit longer.\" You'd been able to hear that. It was why you had shut the window." },
		{ "mf_r_autumn", "He'd shaken your hand. You've got it still, that handshake. You've not used it since. It must be the last thing that anybody ever gave you." },
		{ "mf_r_form", "You'd shown it to three people, and they'd taken their hats off. You see it now. You'd only had to look along from their side." },
		{ "mf_r_arm", "There's a hole in the row. It's an afternoon, about half way along. You'd missed a four o'clock. You go back to it, and you walk down to the stile with somebody, and she tells you about her hip; and out of all the days that you've got, there's just that one which has anything in it." },
		{ "mf_r_teeth", "She'd wiped out the dish. She needn't have. You'd washed it four thousand times." },
		{ "mf_r_duck", "\"You just go up it, duck,\" she'd said. You've thought about that for longer than there've been kings. You think that there may be a word missing." },
		{ "want_strong", "You'd wanted that nobody should ever be able to drop you. Nobody can. There isn't anybody who's got hold." },
		{ "mf_r_alone", "There'd been a person with a barrow. \"What have I got to do?\" they'd said. You could tell them now. You could tell them all of it." } },
	max = 4,
	x = { "\"One more winter\"", "It was that last step. You'd let your heel come down. You go back to where the shelf was, and sit, and you put your hands so. It's getting cold. You think that you'll have it, this time, you were so near; and you're thinking about what you'll say, up there at the gate, and who'll be stood there to hear it. You can see their faces. You've got every one of them just right. It starts to snow, and it doesn't settle on you." },
	y = { "Ask the next person who comes by", "It takes ninety years. It's a child with a sandwich. \"How do you get past there?\" you say to them. They have a look. They're not afraid of you, they've never heard of you. \"Up there?\" says the child. They've got you by one finger. They're telling you about a dog that they know; it can shake hands, it's got a brown ear, and you say, which ear? And you want to know. You really do. You've gone the whole length of the wall. \"The left one,\" says the child. There's a gatepost. There's such a lot of sky." },
	go = { "mf_days", "mf_days" } },
}

M.first = {
	mf_rb_end = { [[You'd not known that it could be so quiet. You'd rained yourself out by about four.

Everything's dripping. There's a snail on the step, going somewhere. You go with it.]],
		[[They had the washing out before you were up. That's trust.

You were so careful. You did the pillowcases twice.]],
		[["I have calculated where you will be," says Xian. It's got a chart. It's got a hat on, and a stick with a wet thread on it. It's stood out there in the middle of the field since dawn. "I thought that I would come and meet you." You go over it. You turn its chart inside out. It puts up its hand, and holds on to its hat, and it doesn't put the umbrella up. "Yes," says Xian. It's soaked to the skin. "I had wondered how you were."]] },
	mf_rc_end = { [[Somebody's put too much salt in it. Nobody'll own up.

You've all of you got a cup of water, and a very good idea who.]],
		[[There was a letter. It's from a person who went up in the second year. They say that they've got a road of their own now, it's in the north; it turns people round something shocking.

They want to know how you do the beans.]],
		[["I should like to be taught," says Xian. It's in the row, on the wall. It's between a baker and a boy with a drum. It's got its pencil. You send it up the hill, and it goes past the post and stops there, and looks about it. It comes back down. "I was not turned round," it says. It's dreadfully upset. "I was not thinking of anything. I was only looking at the moss." They're all clapping. It doesn't know where to put its face.]] },
	mf_rd_end = { [[Your cold's gone to your chest. You sound like a gate.

A child asked you to do it again.]],
		[[You couldn't get the lid off a jar this morning. You stood there and looked at it.

You took it over the road. You were gone until lunch.]],
		[[Xian's come with its bag. It's got a rug in there, and a thermometer, and eleven kinds of leaf. "I have read about this," it says. "It is seven days." It sits on the end of the bed, and watches you blow your nose. It's quite pale. "I gave you all of that," says Xian, "at the beginning. I thought that it was the present." It looks at the bucket. It looks at the cake. It's got its boots off, after a bit, and there's room for two pairs of feet in there. "It is very warm," says Xian.]] },
	mf_re_end = { [[There was a leaf on the road. You stood and looked at it until it was gone.

It took about a year.]],
		[[You said something out loud today. It was only "Well!"

You'd forgotten that it went up at the end.]],
		[[There's somebody sitting on the wall. It's been there for some time. It's got a lunch with it, in a cloth, for two; it's cut the crusts off yours. "I did not like to interrupt," says Xian. You tell it that you'll just be a minute. "Yes," it says. It moves the cloth into the shade. It goes on sitting there, with its feet together, looking at the bend, and the grass, and at you. It's the only one left who'd know you. "It is quite all right," it says. "It will keep."]] },
}

M.add = {
	{ "mn_sg_1", { "\"Let me go on ahead, by myself. I want to see if it'll have me\"", "They all look at you. There's no reason for it. It's only that you've been going along in the middle, all this way, with somebody before and somebody behind; and you've had a thought, quite a small cold one, about whose idea it was. \"Go on, then,\" says Vesh. You give her your bag to hold. You put your hands in your pockets. It's just as far as the bend.", "mf_ra_1", 3, { insight = 6, flag = "mf_r_ahead" } }, "stone_left" },
}
M.late = {}
M.join = {}
M.turn = {}
return M
