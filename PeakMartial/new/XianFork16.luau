-- XianFork16 (v28 part 104): the four last chapters of the road where you go home from the Empty Throne, the days after them, the way in, and what you did before coming round again. The road itself is in XianFork15.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_nb_end = { name = "A Good Front Door", loc = "sealed_throne_interior", text = [[It's in all the books now. They've got it wrong, mostly. They've made her seven feet tall.

There's a house up there. It's got a green door, with a four on it, and it's got nasturtiums. You'd hardly know that there'd been a hall. There's a bit of a painted wall, with some people on it, that the hens like to sit against.

She's got it down to a system. They come on their days, and they knock. If they don't wipe their feet they're sent back to do it. Heaven brings her a flower, sometimes; it's always got the same number of petals each side.

{m}

They'll ask you, down in the valley, if you're the ones who saved the world. They've heard that there were some people who went up. "No," you say. "We went home." You tell it right the way through. You've found that it's best to get to the bit with the tea before they've bought you anything.

{a}

It's a Saturday. You've done the step. You've done the corners. You've got your sleeves rolled up, and there's a good smell of wet stone.

She's in her chair. It's by the stove, with a rug, and she doesn't get up now for just anyone. She's eighty-eight. She's got her good hat on. She's been watching you do it, through the open door; and you've a feeling that she's been going to say something, ever since about the third year.

"You missed a bit," says Mrs Penhallow.

You go and look. You haven't. It's as clean as a plate.

"Not there," she says. "You were eight months late, and you've been here for thirty-one years." She's holding out the brush to you, by the wrong end, so that you've got the handle. "I'd call that a clean step," says Mrs Penhallow. "When are you going to stop going over it?"]],
	m = { { "mf_n_corners", "You've still got that first brush. It's got no bristles. It's up on two nails, over the stove, where other people would have the sword." },
		{ "mf_n_sorryher", "There's a pail each, on either side of the door. You sit out there, the pair of you, when it's fine. You've each got your half of a view." },
		{ "mf_n_worst", "She's let every cup go cold, since then, that anybody's ever brought to her with something on their mind. She says that you can always tell. It's how they hold the saucer." },
		{ "mf_n_heels", "There are two marks in the floor, just inside of the door, from her heels. You've got a pair next to them. Visitors think that they were done by lions." },
		{ "mf_n_hungdoor", "You'd hung it for her, once, that door, in a wall that went to the beans. She'd had it off its hinges in the one night. \"It was very nice,\" she's told you. \"But it wasn't keeping anything out.\"" },
		{ "mf_n_couldnt", "\"I couldn't do it,\" you'd told a man with a barrow, right at the start. He came up here. He'd brought her a pear. \"I said that I couldn't, either,\" said the man; and he'd stopped for a year, and done the gutters." },
		{ "mf_n_liedher", "You'd told her that there wasn't anything that anybody could have done. She has never brought it up. She said it to Heaven, once, when it had broken a plate; and she'd looked at you over the top of its head." } },
	max = 3,
	x = { "Put the brush down", "It's a queer thing not to have in your hand. You look at it, lying there. You come in. You wipe your feet. She's got the other chair pulled out, it's been there all these years with the ironing on it; and she's moved the ironing. \"Now then,\" says Mrs Penhallow. \"I'll be mother. Tell me about those beans. I only ever saw them the once, and I've always wondered how they did.\"" },
	y = { "\"When it's clean\"", "She laughs so much that she's got to have her back patted. \"You'll do,\" she says. \"You'll see me out.\" There's a knock. It isn't anyone's day. You go; and it's a young man there on the step, with an odd sort of a bundle, and it's a window. He's got it wrapped in his coat. He says that he's come a long way. He says it's all that there was left. You look back over your shoulder. \"Well, don't keep him standing there,\" says Mrs Penhallow. \"Ask him what size it is.\"" },
	go = { "mf_days", "mf_days" } },

mf_nc_end = { name = "The Long Table", loc = "riverbend_town", text = [[It goes out through the front wall, these days. They'd had to take out the window.

It goes the whole length of Pump Lane. It's all sorts. There's a bit that's a door, and a bit that's a counter, and there's one that came off a boat. It takes the bend by the chapel. You couldn't tell any more which was the first one, if it wasn't for the burn.

It's six o'clock, every day. There's nobody who's got to come. You'll hear them, all the way down, when it's getting dark, those chairs going back, one after another; it's a noise like geese.

It's never been cleared away. It's got the world on it, you see.

{m}

They've each got their places. Heaven has the end by the pump. It's got a spoon of its own; it uses it for everything. The Abyss does the washing up. It likes to feel about in the bottom. And that warm one doesn't sit anywhere. It's up and down, the whole time, with the bread.

They'll still lean, if there's something the matter. You'll feel it come through the wood, and you look along; and somebody'll say, "What's up with you, then?"

{a}

You're in your own seat. You've still got the one with your back to the stove. The Hunter's asleep, with her chin on her chest. The Sect Heir's doing the dumplings; there are four hundred, and she isn't measuring.

There's somebody at the corner of the lane. They've got a bag on. They're standing where the light stops. They're being very careful not to look as if they were looking.

You know that. You know just how the straps feel.

The Warden's got up. It goes down there, past everybody's backs, with a tea towel over its arm. It bends down. You can't hear what it's asking. You see them shake their head, and point back the way that they came; and you see it wait.]],
	m = { { "mf_n_shout", "They've left the hole in the wall, where you'd banged on it. There's a hatch there now. Mrs Cutler passes things through. She's still got the best arms in the street." },
		{ "mf_n_pullchair", "You'd pulled out a chair for them. They've been doing it ever since, those three, for anyone who's come; they've got it a bit wrong. They pull them out so far that you've got to be fetched." },
		{ "mf_n_grace", "There's a grace. It's the Hunter's. For what we've got, and who's here, and I'd like it if it was tomorrow, please. They've got it carved on the bridge." },
		{ "mf_n_dog", "You've told that one about the dog four thousand times. They always want it. You'll get to the bit with the abbot, and it all goes quiet; and you can feel the whole sky holding on to the edge of the table." },
		{ "mf_n_lamps", "You still do your lamps. You've got to go up on the table, for some of them. They lift their plates for you as you go by." },
		{ "mf_n_beans", "They're your beans. They've got into the thatch. There's a pot goes down the lane every night, both sides, and it comes back scraped." },
		{ "mf_n_biscuit", "Mr Evenden's here, he's down by the pump. He's in charge of the biscuits. He breaks each one, before he puts it out, so that it'll look as if it was wanted." } },
	max = 3,
	x = { "Shove along the bench", "You do it, and she does, next to you; and it goes all down the lane like a wave, there's four hundred people lifting up and coming down six inches to the left. There's a gap. It's just by you. It's about as wide as somebody with a bag. They've seen. They're coming up between the lamps, very slowly, they've got hold of the Warden's sleeve. \"I can't stop,\" they say. \"No,\" you say. \"Nor could we. Do you like dumplings?\"" },
	y = { "Go down there yourself, and don't say anything", "You sit on the kerb. After a while they sit down, too. You can see it all, from here. You'd not looked at it from the outside for thirty years. It's such a long way down that street, all lit up, and everybody shouting. \"What's it for?\" they say. You think. You'd known, once. There'd been a crack in the sky. \"It's for tea,\" you tell them; and you find that you've both stood up." },
	go = { "mf_days", "mf_days" } },

mf_nd_end = { name = "Not Straight at All", loc = "riverbend_town", text = [[There's never been a better run country. You can say that for it, you can say it on any day you like, and it comes out just the same.

Nobody's cold. Nobody's got more than you have. It rains on Tuesdays, from four until six. They've got the birds to land on the wires with the same gap in between them all.

And if you should go down Pump Lane, late, and count the steps, there's Number Four; and there's a mat, and it isn't square to the door. You'd not notice. You'd only feel, going by, as if somebody had just winked.

{m}

It's down in the cellar. There's no window. You knock, and it doesn't matter how, so long as it isn't twice the same. There's a man at the bottom of the steps, with his collar undone; and he's got a level in his hand, and there's something the matter with it.

"Hopeless," says Mr Evenden, beaming. "Come in."

They've got things down there. There's a picture that won't hang. There's half a song. There are eleven chairs, with not one that doesn't rock, and they're fought over. They've got a cat, with an ear gone, and nobody knows who'd let it off.

{a}

It's you who brings the biscuits. You make them yourself, in the dark. You mayn't look; it's the rule. You've done it for twenty-six years, and you've never had two come out alike. You put your thumb in each one.

There's a little girl come tonight. She's somebody's niece. She's six, and she's got a very straight parting, and she's never been anywhere like it in her life. She's standing on the bottom step, holding on to the rail.

The Hunter's got the marble out. She puts it on the table. She takes her hand away.

It thinks about it. And it goes. It rolls; it goes off down that table all by itself, not very fast, with a noise like somebody humming, and they've all of them leaned in to see. It drops off the end. It goes away under the stove.

The little girl's got both her hands up to her mouth.

"Do it again," she says.]],
	m = { { "mf_n_cellar", "He'd said that it needn't be big. They've gone through into Number Three. They've gone through into Number Five; and it doesn't go straight, it goes round by where there was a nice bit of rock." },
		{ "mf_n_tap", "You'd given that level a knock on the sink. They've had it out, and they've looked at it with a glass. The bubble's still there. It's never been in the same place since. They've got a sort of a sweep on it." },
		{ "mf_n_sentaway", "You'd sent him home. He'd come back, the next night, and the next. He hadn't knocked. It was the biscuit; it had come up. There was a green thing growing out of the verge, about as long as your finger, and it leaned." },
		{ "mf_n_marble", "You'd left it a light, that first night. You do it still. You'll see one, here and there, if you know where to look for it: just a candle, and a table, and a marble sitting there, in case." },
		{ "mf_n_egg", "The Sect Heir does the eggs, down there. She's got it so that she can get one wrong about one time in nine. They cheer. She goes out into the passage, to be by herself." },
		{ "mf_n_tipped", "You and the Warden had been tipping the same picture. You'd each thought that it was mending itself. It took you eleven years to find out. It's the one time that you ever heard it laugh." },
		{ "mf_n_drawer", "You'd put that paper in the drawer, with the string. You've often thought about that. You'd told yourself that it was only to have it out of the way." } },
	max = 3,
	x = { "Get down and look for it, under the stove", "You're both of you flat on your fronts. There's fluff. There's a spoon, and a button; there's a letter to somebody. She's got her whole arm in, up to her neck, and there goes her parting. \"I've got it,\" she says. \"No, I haven't. It's a mouse.\" And you lie there on the bricks in the wrong, and the muddle, and somebody's boots, and you think that you've never signed for anything in your life that was worth as much as that was." },
	y = { "Give her a biscuit to take home", "You wrap it up. You tell her that it's to be kept in the dark, and she's not to show anyone. She's got it in under her hat. She goes up those steps like a person with an egg. You see her go away down the lane, between the lamps, that are all exactly alike; and she's walking so carefully, right in the middle. And she stops. She looks round. She gives one hop, on the left leg; and then she's off." },
	go = { "mf_days", "mf_days" } },

mf_ne_end = { name = "Stay", loc = "eastern_shore", text = [[It's got as far as the porch.

You've been waiting for it to be terrible. You've had it at your back for three years, and you've never slept with both your boots off. You'd thought that it'd be teeth. And here it is; it's all of it, it's Heaven, and it's the dark, and it's every one of those towns, and it's stopped at the edge of Ned Harbottle's mat with its sides going in and out.

It's worn out. You'd never thought of that. It had only got little legs.

{m}

"Well," says Ned. "Is somebody going to ask it in?"

Nobody's ever asked you what you were so frightened of. It'd be hard to put. You'd been told to pick up something; and you'd looked at it, and gone home, and you'd known. You'd known since the step. It wasn't ever that it was too heavy. It was that you'd put it down, and it'd have to be you who went and said so.

{a}

You go to the door. There isn't a hall. There's no chair, nor any painted people. There's a mat, and an old man's kettle, and the sea going in and out as if nothing had happened.

"I'm sorry," you say. "I ought to have stopped."

It looks at you. It's looking at your boots.

It's got something for you. It's been carrying it, all of this way; it sets it down on the boards, and it backs off a step. It's a clock. It's got a dent. It's the one that you'd dropped, in the lane, the first night. And there's another thing, behind it, and there's another. It's got a duck. It's got a cake tin. It's got a chapel, and a hill, it's got eleven people in their nightshirts, blinking, with a cat; it's putting them down on the sand, one after another, as careful as you like. It'd picked them all up. It had thought that you'd be wanting them.]],
	m = { { "mf_n_turn", "The horse has got her nose on it. She'd walked right up. She's never had any trouble about who's a friend." },
		{ "mf_n_tea2", "You've still got the cup. It's the first thing in three years that you've drunk right down to the bottom." },
		{ "mf_n_wait", "\"ASK,\" the Warden had told it, out on the sand; and it had asked. The Warden's come in to tell you. \"It would like to know,\" says the Warden, \"what it did.\"" },
		{ "mf_n_boat", "There's the boat, turned over, for a porch. You'd thought that you could get four weeks out of a boat. There's not so much as an oar." },
		{ "mf_n_list", "The Warden's got its list out. It's reading it over, under its breath. It's got to the ducks; and it looks up, and it puts a tick." },
		{ "mf_n_lookback", "You'd looked round, that once, and you'd seen it plod. You'd not told the others. You'd thought, all that night, of how it had been putting its feet just where the wheels had gone." },
		{ "mf_n_key", "You've got the key yet. It's in the bag, under your other shirt. It's warm. You'd not noticed when it had stopped being cold." } },
	max = 3,
	x = { "Ask it in", "It comes in. It takes some time. It's got to go sideways. Ned's looking for another cup, and there isn't one, there never was; and it says that it'll have what's left in yours. You can feel it settle. It gets its whole weight down across all your feet, the way that a dog does. It's as heavy as anything. It goes to sleep. You'd none of you get up now if the house was on fire. \"There,\" says Ned Harbottle. \"I said you'd a look of somebody who was expecting company.\"" },
	y = { "Go out, and help it to unpack", "It's three days. There's the whole of a country, to be got out along a beach. Everybody's somebody's. \"That's mine,\" they keep on saying. There's Mrs Tranter, with her arms folded, on the only dry rock. She's looking at Pump Lane. They've got it the wrong way round, and there's a crab in it. \"You're three years behind with the rent,\" says Mrs Tranter. And you put your arms round her, pinny and all, and you howl." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other fork's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_nb_end = { [[It's Sunday. You've got clean hands. You don't know what to do with them.

You went and looked at your own step. You looked at it for a good while. You left it. You went by it four times, and left it each time.]],
		[[There's a card come, from up there. There's a smudge on it that's a hen.

It says that Heaven was sick on the mat, and that it was very sorry, and it's had to be told that it can happen to anyone.]],
		[[There's somebody on your front path, with a brush. They're doing the one stone, very hard.

"I was late," says Xian. It doesn't look round. "It was not for anything that you know of. It was before you came." It scrubs. "I have never told anyone. I heard that this was how it was done." You go in, and you find another brush. You do the stone next to it. You don't ask. It gets quite dark, and you hear it sit back on its heels. "I think it was that corner," says Xian.]] },
	mf_nc_end = { [[You had it by yourself this morning. It was only an egg. You'd put out nine spoons.

You ate it standing up, in the end, at the back door, so as to have a word with next door's cat.]],
		[[They've sent you down a dumpling. It's come eleven miles, from hand to hand, on a plate, with another plate on top of it. It's still hot.

There's been a bite taken. There's a note. "Sorry," it says. "It was me. H." It's in ever such upright writing.]],
		[[There's somebody under your table. You've sat down to your tea, and you've put your foot on them.

"Go on," says Xian. "I am only holding it up." You look. It's got its back flat to the boards, and its hat off. You say that it's all right; that there's nothing on it but a teapot. "I know," Xian says. It doesn't come out. "I had always wondered if I would have been any good." You get down there, with the pot, and two cups. It isn't at all heavy. You hold it up till bedtime.]] },
	mf_nd_end = { [[You've put your boots on the wrong feet. You went down to the pump in them, and back.

You've never felt so wicked. There was a man looked at you over his hedge; and you saw him look at his hedge.]],
		[[Your biscuits have come out all the same. You can't think how. You'd kept your eyes shut.

You sat on them. That's done it.]],
		[[There's a picture on your wall, and you never put it there. It's upside down. It's got a hat in it.

"It is a portrait," says Xian. It's got paint on its ear. "It is of you. I did it from memory, and then I found that I had been remembering somebody else; and I had got quite fond of it by that time." You look at it. It's got three hands. One of them's got a biscuit. "It is not very *like*," says Xian. You say that it's the first one that ever has been.]] },
	mf_ne_end = { [[You've unpacked. You've got to the bottom of the bag. It's the first time that you've ever seen the bottom of it.

There's a nail by the door. You've hung your coat on it. You've been in to look at it twice.]],
		[[You heard a noise like a book, last night, and you were out of the bed and you'd got one arm in a sleeve.

It was a book. It had come off the shelf. You stood there, in the dark, with your heart going. Then you got back in, and it got in after you, and put its cold nose down the back of your neck.]],
		[[There's somebody in the lane with a cart. They've got a hat on, and they're facing the wrong way.

"I have come to help you move," says Xian. "I had it all ready. I have got string." You say that you're not going anywhere. It looks at the string. "Not today?" you hear it say. You say, not any day. It gets down. It goes all round your house, and it pushes at each corner, with one finger, to see if it's fixed. It comes back, and it gives you one end. "Then we could tie it on," says Xian.]] },
}

M.add = {
	{ "mn_tq_1", { "\"Couldn't we just go home?\"", "It's you who's said it. You'd not known that you were going to. It sounds so small, in there. You wait for somebody to be ashamed of you. The Hunter's looking at her boots. \"I left a stove on,\" says the Sect Heir, in a queer voice; and she's never lit a stove in her life. The Monk has started to look for his bag. \"I see,\" the Warden says slowly. \"That was not one of the ones that I had ready.\"", "mf_na_1", -4, { insight = 5, flag = "mf_n_home" } }, "throne_left" },
}

M.late = {
	{ "mf_na_1", "set_full_terms", "And none of you says anything.", "\"Share everything we find,\" you'd said to the other three, on the way up here. You've been right to the end of the world, and you've found it. You're each of you hoping that it'll be somebody else who carries it down." },
	{ "mf_na_1", "gate_uncertain", "And none of you says anything.", "\"I don't know why I'm here,\" you'd told the gate, coming in, and it had gone right back to the wall. It's open still. It would seem that it never minded which way you were going." },
	{ "mf_na_1", "gate_ambitious", "And none of you says anything.", "\"Power is power,\" you'd told the gate, coming in, and it had only let you through sideways. You go out the same way. You've got a bag on your back with two shirts in it, and it catches." },
	{ "mf_na_2", "set_survival_terms", "You're dreadful at it.", "\"Every person acts for themselves,\" you'd told them, on the way up. \"We just don't kill each other.\" You've got it up over the sink. The Hunter did it, with a hot poker. It's about the washing up." },
	{ "mf_na_3", "asked_sit_now", "You don't say anything.", "What happens, if somebody sits in it right now? It had been nearly the first thing that you ever asked. You never thought to ask what happens if nobody does. The Warden would have told you. It would have had to." },
	{ "mf_na_3", "listened_warden", "You don't say anything.", "You'd kept quiet, that time, when the Warden first woke; you'd let it go on. It had thought very well of you for it. It's looking at you now, across the crooked pictures. It isn't thinking well of you. It's only waiting." },
	{ "mf_na_4", "rev_asked_gain", "\"All of it,\" he says.", "You'd asked the Warden what you'd get, if you held it. \"You will be thanked,\" it had said, \"by three things that have no mouths.\" This one's got a mouth. It's very neat. You can't think what you'd expected it to say." },
	{ "mf_na_5", "asked_why_failing", "Nobody breathes.", "You'd asked it, up there, why it should all be failing now. You'd wanted the reason. You'd got one, too, a good long one, all to do with cracks. You could have told her about the cracks. She'd have listened to every word." },
	{ "mf_na_5", "rev_asked_warden_want", "Nobody breathes.", "\"I should like it not to be me that has to tell the next ones about it,\" the Warden had said to you, when you'd asked it what it wanted. It had only ever wanted the one thing. It's looking at the floor." },
	{ "mf_na_6", "rev_asked_council", "There's your coats, on the hook.", "There'd been seven stools in that hall, once, and somebody on each. \"It worked very well,\" the Warden had told you, \"until one of them let go.\" You've each got a corner. You're all of you looking round at the others' hands." },
	{ "mf_na_6", "warned_heir", "There's your coats, on the hook.", "\"Step back from it,\" you'd told the Sect Heir, the first time that you'd ever told her to do anything. She'd said, in a minute. She isn't stepping back. She's got gravy to the elbows, and she's looking at you." },
	{ "mf_nb_1", "mf_n_key", "There's a door in it.", "You've got the key in your bag. You've had it all this while. You'd thought, on every one of those five days, how you'd left it so that there was nobody who could get in. She hadn't wanted to get in. She had only looked for where the hole was." },
}

M.join = {}
M.turn = {}
return M
