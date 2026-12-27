-- XianFork4 (v28 part 96): the four last chapters of the road behind the wall, the days after them, the ways in, and what you did before coming round again. The road itself is in XianFork3.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_ws_end = { name = "The Longest Siege in the World", loc = "reliquary_terraces", text = [[It's ten to eight. You've got your stick, and somebody's helping you up on to the bath.

It's a thing to have seen. People come for it. They stand along the ditch with their children on their shoulders, and there's a man who hires out cushions. It's forty-four years, and it's never been missed; there was the one Tuesday when both sides had the same cold, and they did it sitting down.

It's still a war. You'd like that to be clear. It's in the Registrar's book, every quarter. "Not taken," it says, and, "Not beaten." There's a new one now, a young man. He came up to have it stopped. He's got a cushion.

{m}

And nobody's ever brought another army up that road. They can't. There's one there already.

Madam Oake used to come for the anniversaries. She and Wei Lan had a table, by the ducks. They never agreed on anything. The last time, she'd stayed on till the bell went, and you walked her down. "I made four kingdoms," she said to you, "and they'll come to bits as soon as I'm cold. And I wrote a silly rule one wet afternoon, and look." She was looking at the washing. It goes right across the ditch.

{a}

There's the whistle. They're coming up, two by two. It's the school today. They've got saucepan lids. There's a grey old man in front of them, with his hands behind his back, and he's not supposed to do the steps, at his age, and he's been told.

He gets as far as the sixtieth, and he stops for his breath. He looks up at you. You look down at him.

"Do you yield?" shouts Corrin Ash.

"Never!" you shout.

"Oh, good," he says.]],
	m = { { "mf_w_nearly", "He tried again the next day, that boy, and the one after that. He's fifty-one. He's never got both feet over. He'd have you know that it's extremely difficult. He teaches the little ones how to fall." },
		{ "mf_w_told", "He keeps the inn, that boy with the sword. It's over the bar, with a label. It says that it was drawn in anger, once, for twenty minutes, and that its owner was very well treated." },
		{ "mf_w_fell", "Your hip's never been right, since you fell off that bath. It tells you when it's going to rain. \"I pushed you,\" that boy still says, every year, with tears in his eyes; he's a grandfather. You've given up telling him." },
		{ "mf_w_bun", "It was the bun that did it, he always says. He had it done in stone, over the lower gate. People think that it's the sun." },
		{ "mf_w_names", "You know all of them by their hats. You know the children by their fathers' hats. There are some hats that you've seen go up those steps on four heads." },
		{ "mf_w_fetch", "You still go under the hill, an hour each, for the warm. And there's still somebody who comes to fetch you up. They've got a word for it, here. If you want to say that you'll marry a person, you say, \"I'd come down for you.\"" },
		{ "mf_w_volumes", "Your list's still up, inside the gate, with all the ways to lose. It's got a pane of glass on it. They've only ever had to add the one: somebody'd nearly made friends in writing." } },
	max = 3,
	x = { "Hold the wall", "You've got a broom, and you've got a wet sponge. It's a near thing. It's always a near thing. By ten past they've been beaten back, with great loss of saucepan lids, and there's tea." },
	y = { "Give him a hand up the rest of the steps", "You're not to do that. It's in volume two. You go down to the sixtieth, with your stick, and you get him by the elbow. There's a hush, all along the ditch. \"I'm being captured,\" Corrin Ash explains to them. \"It's only till lunch.\"" },
	go = { "mf_days", "mf_days" } },

mf_wl_end = { name = "Left Boots", loc = "high_pass_road", text = [[It's a big barrow. It takes nine thousand, if you're clever about the laces.

There's you, and there's Haddo, on the other handle. You've got no list. You've only got the boots. You stop at the first house that you come to, and you knock. "Is there anybody here who went for a soldier?" says Haddo. "Has he got a cold foot?"

You'd thought that it'd be a month.

They never know what to say. They'll stand there on the mat, holding it. There was one who had the other on. He'd worn it by itself for a year and a half, with a slipper, as he'd felt that it wouldn't be right to throw it away. There was a mother who'd not had a word since it all broke up, and she took hold of that boot and she turned it round, and round. "He's down at heel on the outside," she said. "He always was. He's alive, then, is he? He was, when you took it?"

"He was asleep," you told her. "He'd got his mouth open."

She made you both stay the night.

{m}

They didn't take it well, on the hill. They'd wanted it so much. There was some shouting. There were a few hundred who went off with the banner; and you hear about them, now and then, and they've had to get a new song. But most of them stood about till it got dark. Then there was somebody who said, well, who was doing the supper? And there's a bakery there now, you're told, and a choir. The man who'd wanted to touch the bath has got the job of cleaning it.

{a}

There's the one left. It's at the bottom of the barrow. It's got a name on the tongue. You've been carrying it for eleven years, up hill and down, and you've asked everybody.

It's getting dark. There's a house, with a light on, and there's a man at the gate with some knitting under his arm. He's looking at the barrow.

"That's not mine," he says, when he can. "That's my brother's. I'd been wearing them for him."]],
	m = { { "mf_w_bridge", "Those ones had been to the bridge already, half of them, and had their boots back. They'd kept the map. You kept on finding it, framed. \"This way,\" it says, with an arrow; and it's hung over the bed, generally, so it's pointing at the wife." },
		{ "mf_w_letter", "There were a good many who'd heard that letter of yours. They'd been laughed at from one sea to the other. There was one who shut the door on you. You sat on his step. It was about four in the morning before he opened it again. \"It was funny,\" he said. \"That's what I can't forgive.\"" },
		{ "mf_w_tib", "You found Tib at a fair. He'd got a proper trumpet. \"I had both of mine,\" he said. \"I'd nothing to come to you for.\" He'd looked at the barrow, though; and then he'd got hold of the front of it. He's the one who plays, now, when you're coming to a village, so that they'll know to look under the bed." },
		{ "mf_w_spied", "You found the corporal. It was the third year. You'd got it all ready, what you'd say. \"You did ask me how I was, though,\" he said. \"Tuesdays. Was that for the boots?\" You said that it was to begin with. He thought about it. He put the kettle on." },
		{ "mf_w_names", "You'd got four hundred and six of them by name. It was the others that took the time. It's five thousand and something that you know now. You go through them at night, and you've generally dropped off by the Fs." },
		{ "mf_w_slate", "Wei Lan came along for the first six counties. She did the slate. She'd got it all down in two lines, what you'd had off people, and what you'd given back; and she'd never tell you which was winning." } },
	max = 3,
	x = { "Ask him if he'd like some help putting it away", "He's got a shelf for it. The other one's there already. He puts them side by side, and he moves the left one, just a touch. Haddo's looking hard at the ceiling. \"There, Joss,\" says the man with the knitting. You go and see to the barrow." },
	y = { "Ask him if he can do a heel", "He can. He does you a pair each. It takes him four nights, and you've nowhere to be. You go off down the road on the fifth day with an empty barrow, and it rattles so that you've got to shout; and there's Haddo sitting in it with his feet up, looking at his socks." },
	go = { "mf_days", "mf_days" } },

mf_wn_end = { name = "A Man Shaving", loc = "ironwood_siege_lines", text = [[It's a hundred and four steps, that house on the hill. It would be. You know before you've sent anyone to count.

They've got a wall. It's made out of altars, and somebody's cart. They've put oil on the steps. You stand at the bottom with the towel round your neck, and there are forty of yours sitting in the mud with their shields on their laps, looking surprised.

"Up they go again, sir?" says the clerk.

{m}

You walk the line, in the evenings. You haven't got a guard. You go along with your hands behind you, and you know the name of every man there; and they stop talking, when you come up, and they start again when you've gone by. You think that somebody might take a shot at you. You find that you'd not mind it. It'd be somebody to talk to.

It was going to be only the one town. You can remember that you said so. You can hear yourself say it. You say, only one, and you sound so nice.

{a}

There's a stream at the bottom. It's nobody's, that bit. You can't sleep, so you've come down with a kettle. It's as dark as a boot. You've got it half full before you hear that there's somebody on the other bank.

You both stop.

"I won't if you won't," you say.

"No," says whoever it is.

They're young. You can hear that they're thin. They'll have been sleeping in the wall. You'd like to say something. You'd like to say, go home, it's only a house. You'd like to say, for pity's sake, don't win.

"What have you got, up there?" you say. "I heard a bell."

"It was six o'clock," says the one on the other side.

The water glugs. You're doing it one-handed.

"I used to live somewhere that did that," you say.]],
	m = { { "mf_w_drew", "You've still got the arrowhead. It's what you do the drawing with. You've only got to put it to the ground, these days, and there's somebody running off with a sack before you've finished the line." },
		{ "mf_w_marrow", "They've put you up a statue, in Candle Bridge. You're giving a flower to a child. You've got the stick, and it's behind your back. You don't suppose that he meant anything by it." },
		{ "mf_w_stood", "There was a morning when you nearly thought of the word. You'd had it on the end of your tongue. You stood there with the soap drying. The boy's a sergeant now; and he's never told anyone, but he always counts to ten, before he blows, in case." },
		{ "mf_w_tib", "There's a horn that you've got hung up in the tent. It isn't used. It was on your gate, one morning. There's a sock in it, still." },
		{ "mf_w_lied", "You tell them that it's thirty days, when it's nineteen. You tell them that it's nearly over. You got to be so good at it. You keep finding that you've counted the jars again by yourself, at night, and there's nobody left who'd say, my dear, I did it for eighty years." },
		{ "mf_w_them", "\"You'd come round by the goats.\" You'd worked it out, that first night, sitting up on somebody's bath. You'd not cared for how it felt. You've been trying to remember what it was that it felt like." } },
	max = 3,
	x = { "Go up the bank first, and leave the kettle", "You leave it there on a stone, where they'll find it. It's a good one. You go back up to all those fires. It's a long way. You've got your boots on, and you listen to them, the left and the right, and one of them's always a bit behind." },
	y = { "Ask them if they want to be there", "It's quiet for a bit. \"Yes,\" says the one on the other bank. \"It's where I live.\" And you kneel there with your sleeve in the water. You'd asked it to be kind. You hadn't thought that there was an answer that you'd be so jealous of." },
	go = { "mf_days", "mf_days" } },

mf_wi_end = { name = "Somebody's In", loc = "archive_outer_seals", text = [[It's in the song that the children skip to. Who's in? Somebody's in. How long for? Couldn't say.

There's a village at the foot of the steps. Nobody planned it. It's only that people came up to knock, and then they'd sat about a bit; and one of them had thought that you might like to hear a hen.

They come and talk to the door. They'll walk for a week. You'd supposed that they'd want to ask you things, and it isn't that. They say, "Are you there?" And you say, "Yes." You wouldn't believe what they'll tell a door, after that.

It's been a long time. You couldn't tell them how long. Your hair gets in the way, and Xian does it, with the bread-knife. "It is Wednesday," says Xian. "It is raining. You have a crumb."

{m}

They never did bring the barrows back. There've been five or six Registrars. They each come up the once, when they're new, and they knock with a stick, and you can hear them breathing. "No, thank you," you say; and they go off down the hill as if they'd been given something.

You've not turned round. You've wanted to. It's still humming; it's all there, every stitch. It's got no fonder of you, and no less. You've grown used to it, as you do to a big dog. And there are some evenings when it's so close to your shoulder that you could say who it was, and you say it, out loud, and you put a bit more wood on.

{a}

There's a noise at the door. It isn't a knock. It's something being pushed under.

It's a bit of paper. It's in large letters, so that you'll be able to see it in the dark. The hand's got shaky.

I am eighty-one, it says. I have counted it twice. It is somebody else's turn. George has brought his own chair.

You read it to the end. You read it to Xian.

"Hello?" says somebody. He's very young. He's trying not to sound it. "Are you there? My gran says, which side d'you want the handle?"]],
	m = { { "mf_w_letterbox", "It's been the making of you, that letter-box. You've had one a week. You've got them all along the wall. She told you when she was married, and when he died; she told you about every egg. There's one that only says, Have you eaten?" },
		{ "mf_w_page", "He read it to them, that page. He read it out loud on the steps. They talked about it till it got light, and it ended up with everybody deciding that they'd rather not; and he'd folded it up, and he'd laughed. He used to come and lean on the other side. You could hear his shoulder. You'd be back to back." },
		{ "mf_w_ellen", "Haddo used to come on Sundays. He'd say it to you, and you'd say it to her, and you'd tell him what she'd said. You left out nothing. You did leave out one thing. He went in his sleep, one night in the spring; you knew it before they'd come to tell you. There was a new voice in the wool, on the left. It wanted to know who was doing the steps." },
		{ "mf_w_quick", "You've often wished that you'd looked at them. You had all night, and you looked at the hinges. You've had to put it together since, out of their coughs." },
		{ "mf_w_lay", "You've still got that bit of skipping-rope. It's round your ankle. It isn't tied to anything. It works." },
		{ "mf_w_sweep", "It's forty paces, there and back. It's worn into a sort of ditch. Xian worked it out for you, once, for your birthday. You've walked to the sea and home again, eleven times, with a broom." } },
	max = 3,
	x = { "Lift the latch", "It doesn't stick. He'd have been so pleased. It's extraordinary, how loud it all is, and how green. There's a tall boy with a chair; and there's an old, old woman, with one stone on a cord round her neck. She looks you up, and she looks you down. \"You've got thin,\" says Nin. \"Come on. It's six o'clock.\"" },
	y = { "Tell him that you'll have one more night", "\"All right,\" he says. You hear him put the chair down. So there you are, the three of you, with a door in the middle. You say goodnight to them all, over your shoulder, as many as you can think of. It takes till it's light. And there's your hand on the handle, and it's quite warm, as if there were somebody holding the other side." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards belong to the same house as the grey coat's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_ws_end = { [[The attack's over by a quarter past eight, and there's the whole of the rest of the day.

You've had your breakfast across the ditch, and they've had theirs with you. You've no idea who's winning at dominoes. There's always a good number of people hanging about at the lower gate, with their hats on, who've come a long way and would like a word.]],
		[[It's Sunday. There's no war on a Sunday; there's only the washing-up from it.

You go and sit on the edge of the bath. You've been meaning to give it back to Wei Lan for years. "It's got a chip in it," she'd said, when you tried. She'd looked at it for quite a time. "I believe that it's a better bath."]],
		[[You had the dream again. It's the same hill, and there's the horn, and you've got your hand on the rail.

"There were other ways down," says Xian. It's got a saucepan lid; it's been in the attack. "I have been and looked. They are only shut. I believe that is what the next life is for." It turns the lid over. "I should not like to miss tomorrow, though. I am to be a baker."]] },
	mf_wl_end = { [[You don't know what to do with your hands. There's no barrow in them.

You've got a room, over a cobbler's. It seemed the right place. You get up, and you've had your tea, and there's nobody at all that you've got to say sorry to. You go and stand at the gate, and look at people's feet.]],
		[[It rains. Haddo's come over. He's brought his broom, out of habit, and he does your step.

"I still go up there, in the spring," he says. "It's got quite nice again. There's nobody looks at you." You have a long talk about laces.]],
		[[There's a boot in the road, in your dream, and you pick it up, and it's your own.

"You are not asleep," says Xian. "You were, and now you are thinking. It is different." It's on the windowsill. "There were other ways to go down from that hill. They have shut. I expect that you will have another go, in another life. You generally do."]] },
	mf_wn_end = { [[There's a truce, for the feast. Nobody knows whose feast it is.

You've taken off the coat with the gold on. You've gone out by the back of the tents, in an old one, and nobody's saluted you, and you've walked for an hour before you noticed that you were in step with something. It's only your own feet.]],
		[[You don't give any orders. It's a long day. They keep putting their heads in to see if you're ill.

At six o'clock you go outside, and stand there, with your hat off. There's the bell. They all think that you're listening for a signal.]],
		[[You dream that you're on a bath, with a broom, and that you're laughing.

"That was you," says Xian. It's got its back to you. It's got eleven names written on its sleeve. "I was there. It went another way, further on, and I have looked, and I cannot get us back to it. Not in this one." It's quiet for a bit. "There is always the next. I should be glad to be introduced to you again."]] },
	mf_wi_end = { [[There's such a lot of it. There's sky, and then there's more sky behind that.

You've been given a room with a window. You've got three clocks. You keep on saying "No, thank you," when people ask you if you'd like the salt. You've been twice round the pond this morning, only because you could.]],
		[[You go and lean on the door. You can hear him in there. He's sweeping.

"Are you there?" you say.

"Yes," says George. He sounds all right. You tell it a few things. You've never been on this side. You hadn't known that it was so easy.]],
		[[You wake up at six, with your arm out, and there's no fire to see to.

"It is Thursday," says Xian. It's in the other bed. It's got the blanket up to its nose. "You need not get up. There was a hill, and you might have gone down it, and there were other ways; and they have shut, very politely, as you did. I suppose that we shall want to try them. I should wait for the next life. I have only just got warm."]] },
}

M.add = {
	{ "a21_crossroads", { "Stay where you are, and hold the wall", "You sit down again. It's as simple as that. You look at the ridge, and the gate, and the tents; and you find that what you'd been trying to choose was how to leave. \"Oh,\" you say, out loud. \"I don't think that I'm going.\" You go down to see who's in charge of the bath.", "mf_wa_1", 4, { insight = 3, flag = "mf_wall" } } },
	{ "a21_parley_dawei", { "\"I'll go back up, then, and I'll shut the gate\"", "\"I'd have to come and knock,\" says Corrin Ash. \"I know,\" you say. \"I shan't open it.\" He looks almost envious. Dawei gets up, and brushes off their knees. They've gone a better colour. \"I'll come with you,\" says Dawei. \"I've been on the outside of things for years.\"", "mf_wa_1", 5, { insight = 3, flag = "mf_wall" } } },
}

M.late = {
	{ "mf_wa_1", "a21_cult_fight", "It's a hundred and four steps up", "They're all here. You'd told them that you'd hold what was yours, and they'd looked at one another, and gone to find something to hold it with. There's a man next to you with a toasting-fork. \"I hope that this'll do,\" he says." },
	{ "mf_wa_2", "mn_a20_1_3", "Nin's under the table.", "There's the scholar in grey, whom you'd once told to get some sleep. He's got a sack. It's his books, he says; it's all right, he's read them. They'd do for the stove. He's holding on to it with both arms, and you've got to undo his fingers." },
	{ "mf_wa_4", "mn_a20_2_2", "It's lovely. You stand there with your lamp.", "That old man's there, from the top step. He's sitting up. He's the only one who is. There's somebody whistling, in the wool, right by his ear; it isn't a good whistle. \"I told you that you'd have hit him,\" he says to you. He's got tears running down into what teeth he's got left. \"He's *still* flat.\"" },
	{ "mf_wa_4", "mn_a20_2_1", "It's lovely. You stand there with your lamp.", "There's one who isn't here. He'd gone home for the lambing, that old man from the top step, the day before the horn. He'd found it, too. There'd been a card, just before the ditch was dug. It's got a sheep on. You've had it up on the wall by the bath, and everyone who goes by touches it with a finger." },
	{ "mf_wd_1", "mn_a20_1_1", "It's got to be somebody, that's all.", "There's a little boy who's come to say it, on his grandad's shoulders. You'd told him once that you'd see what you could do. \"I'm taller than Dov,\" he says. \"I've measured. It *worked.*\" He gives you his pencil, for the wall, in case you should grow." },
}

M.join = {}
M.turn = {}
return M
