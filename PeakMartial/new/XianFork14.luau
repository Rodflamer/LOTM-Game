-- XianFork14 (v28 part 103): the four last chapters of the road where you go down and ask the Abyss what it wants, the days after them, the way in, and what you did before coming round again. The road itself is in XianFork13.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_kb_end = { name = "Tuesdays", loc = "sealed_throne_interior", text = [[There's a mat at the top of those stairs, now. There's a row of hooks.

Nobody holds the door. It stands open, and it's got a brick against it, for the draught. There's a list, and you put your name down, and you go and sit with the Abyss for an hour or two. You take a cushion. People take their knitting. You can't see to do it, but it's surprising how you get on.

It likes to hear about anything. There was a man went down there to tell it about drains; and he'd been told by his own family that he wasn't to talk about drains. He was in there till the Thursday. They'd had to go and get him. He came up looking as if he'd been listened to by the sea.

{m}

It's never pushed again. The Warden has it written down, each night, in the one column, going back forty years. Nought. Nought. Nought. On Tuesdays it's put a small tick.

They've stopped talking about what's underneath, as if it was something in the drains. "I'm going down to see it," they'll say. They say it as you'd say that you were off to your brother's.

{a}

And it's a Tuesday, and you're a good age. You've come down on the rail, one step at a time. You've got your own chair there, by this time, and it's got your shape.

You've not brought anything to tell it. You've told it the whole of your life, up to about tea-time. You just sit.

It's got its own voice now. It's had it for years. You'd not be able to say who it's like. It's low, and it's got a crack in it, as if it was always just about to be amused.

"I've got one," says the Abyss.

"One what?"

"A thing that happened," it says. It's so proud that it can hardly get it out. "It was this morning. It was a moth."]],
	m = { { "mf_k_rope", "The Monk's still got the end of that rope. He never did learn to leave go. He's had it made into a bell-pull; it's by the door, and you give it two when you want fetching." },
		{ "mf_k_chairs", "There are forty chairs down there. There aren't two the same. They've had to ask people to stop." },
		{ "mf_k_nights", "You go and ask it for your name, each morning. It's never got it wrong. There was once, in a bad winter, that you'd not come; and it had come up all those stairs, by itself, with it held out in front in both hands." },
		{ "mf_k_bun", "There's always a bun. It never has found out if it eats. It likes to have one by it, it says, in case it turns out to." },
		{ "mf_k_lamp", "That lamp's still down there. It's lit. The Abyss sees to it. They've got used to each other; it says that it's like having a very small cat." },
		{ "mf_k_afraid", "You've each told it the thing that you're afraid of, everyone who's ever gone down. It's got them all there, in rows, next to the noises. It takes them out and dusts them, so that they shan't get any bigger." },
		{ "mf_k_hurt", "Mr Tull went. Nobody'd asked him to. He took the heron with him; and he'd wound it up, and set it down on the floor, and it did its noon. \"There,\" he'd said. \"That's what it was.\"" } },
	max = 3,
	x = { "Ask it all about the moth", "It takes two hours and a quarter. There's a great deal to a moth. It'd come down those steps in the morning, all by itself, on purpose; it'd come away from the light. \"It must have got lost,\" you say. \"No,\" says the Abyss. \"I asked it.\" You're holding your sides. There's somebody at the top of the stairs calling down to know if you're all right. \"We're busy,\" the two of you shout, together, in your two different voices." },
	y = { "Tell it that you mightn't be here next Tuesday", "It doesn't say anything for a bit. You hear it getting something down. It's that girl, calling her geese; she's nearly worn away. It sets her out, and then it's got another one, that it's kept in behind, wrapped up. It's somebody saying \"Good morning\", through a door. They sound so frightened. They sound about twelve. \"You've been here all the time,\" the Abyss says. \"I only ever put you back so that you'd last.\"" },
	go = { "mf_days", "mf_days" } },

mf_kc_end = { name = "Shove Up", loc = "riverbend_town", text = [[Every house has got one. It'll be the cupboard under the stairs, very often. It'll be in behind the coats.

You don't keep things in there; or you do, but only a mop. There's no lamp. It'll have the door a bit open, and a wedge, or an old slipper. If you've got people coming to stay you'll show them round. "That's you," you say, "and there's the towels, and that's the dark."

Nobody has to be anything in there. That's what it's for. You go in with your face all anyhow. You'll hear somebody say, in the middle of a row, "I'm going in the cupboard," and off they go. They come out in a quarter of an hour, and they've generally forgotten which side they were on.

{m}

It's never pushed. It couldn't tell you which way it would push, now, it's in such a lot of places. The Warden's got the back stairs. It's got a camp bed in there, and it's told nobody, and everybody knows.

You can't frighten a child with it. They've tried. "There's something under the bed," somebody's brother'll say, in a horrible voice; and there's a pause. "I know," says the child. "It's mine."

{a}

You've come in out of the rain. You've been on your feet since five, and there's somebody been sharp with you, and you'd been sharp back. You haven't lit anything. You've gone straight along the passage, in your wet things, and you've opened the door.

"Shove up," you say.

It shoves up. You get your back against the wall and your knees under your chin. There's a mop. You can hear the rain, a long way off, on somebody else's roof.

It doesn't ask. It's never once asked.

"Budge a bit," it says, by and by, in your voice. "You're on my bucket."]],
	m = { { "mf_k_each", "It was a boy who'd thought of that. They've got it up on the wall, in the school, over the place behind the coats: YOU'VE GOT TO HAVE A BIT EACH. A. Marrable. He's a grandfather. He's still got the bit with the voice." },
		{ "mf_k_latch", "You'll see them out there of a Saturday, up and down the street, with an oil can. They do the hinges. There's no reason to, any more. It's just what you do on a Saturday." },
		{ "mf_k_day", "\"Go on,\" it says. There's nobody says it like that. There's a woman in the next street has had the whole of her married life out in there, a day at a time, and she's been heard to laugh." },
		{ "mf_k_quarter", "It's on the card still, in red. A quarter of an hour. There's not many do go over; and if you should, there'll be a knock, from the inside, and it'll put you out on the mat." },
		{ "mf_k_percival", "He'd got through nine hundred books, with it, by the end. They'd kept having to go back. It wanted to know what the dog had thought." },
		{ "mf_k_stairs", "There's no door on that place under the stairs. There's a cushion. It was the only time that they ever saw him run, his housekeeper said; it was his grandson, and he'd shut himself in somewhere by mistake." },
		{ "mf_k_tea", "It went to tea. It went on the Sunday, and the next. There were eleven years of Sundays. He'd put it a chair; and there'd be one lamp out, and then there'd be two, and he'd never say anything about it, and nor would it." } },
	max = 3,
	x = { "Tell it that it was you in the wrong", "It thinks that over. \"Was it a bit you, or all you?\" it says. You think that it was about two-thirds. \"That's not so bad,\" says the Abyss. \"I once took somebody's whole clock.\" You both of you sit there. It was forty years ago, and he'd made another. It does the hours and the moon; and there's a small tin heron that comes out at noon, and looks at your cupboard, and bows." },
	y = { "Don't say anything at all", "So you don't, and nor does it. You can feel the day going out of you, down through the floor, like water out of a bath. And there's a bit, just at the end, when you couldn't have said which was you, and which was the dark, and which was the mop; and you find that you don't mind. You get up. You go back along the passage. \"Sorry,\" you say, putting your head round the door; and somebody says, \"I was just coming to say it.\"" },
	go = { "mf_days", "mf_days" } },

mf_kd_end = { name = "Ten Minutes", loc = "sealed_throne_interior", text = [[It's eleven years. You've worked it out, on the stairs. It'd sounded like more, and then it had sounded like less.

It's a very good world, up there. You'd like to say that for it. They've got lamps down every street. Nobody's lost a bell, or a joke. There's a whole lot of children who've never heard that there was anything underneath; they jump up and down on it.

{m}

You're at the bottom. It's an ordinary door. It's still got all the dents. You'd thought that there'd be a noise, and you'd been getting ready for it the whole way. You'd thought, if it was only leaning.

You knock.

There's nothing.

You think that it may have gone. You think that it's got tired; it's found some other way out, and good luck to it. You're ashamed to find how much you'd like that. You've got your hand on the handle, and it's cold, and it turns. It's a lovely bit of work. You have to pull.

{a}

It's dark. It goes back, and back. There's nobody on the mat.

"Hello?" you say. It's a dreadful, creaky sort of a noise. You've got old.

And there's somebody says, a good way in, ever so quickly, as if they'd had it ready:

"I'm still doing the sea! Don't tell me! I'd got all the way up to where we stood on the edge." There's a rustling. It's coming, it's coming up from the back of there as fast as it can, and it's putting things away as it comes. It's got your voice. It's got it as it used to be. "I didn't lean," says the Abyss. "I did it right, this time. I didn't lean once. Is that it? Is it a minute?"]],
	m = { { "mf_k_told", "There's the two lines, one on top of the other, in the Warden's book. It's left a space underneath. You'd seen it, going by. It had ruled it, ready, with a pencil." },
		{ "mf_k_comeback", "That chair was still there, at the top. There's a cushion on it. The Warden had got up as you came by, and it hadn't said a thing; it'd turned the chair round, so that it faced the other way." },
		{ "mf_k_itself", "The Hunter was at the head of the stairs. You don't know how she'd heard. She'd a lamp for you, and she'd held it out at the end of her arm. \"I'm not talking to you,\" she'd said. \"Mind the ninth step. It's loose.\"" },
		{ "mf_k_slippers", "You've got one slipper. You think that the other's somewhere about the three-hundredth mile." },
		{ "mf_k_mindgeese", "You're bitten all over. You'd stopped at a gate, on the way, and there'd been a goose; and you'd told it the whole thing. It's the only one of them who'd ever have known her." },
		{ "mf_k_cup", "You've the cup in your pocket. You'd glued it. It's got a bit gone, about the size of your thumbnail. You'd sat and looked at it, all that spring, on the sill; and then you'd put your coat on." },
		{ "mf_k_promise", "You'd made it promise, that first time, before you'd let it out. It had said it straight off. It hadn't thought to ask for one from you." } },
	max = 3,
	x = { "\"Yes,\" you say. \"That's a minute\"", "\"It was a short one,\" says the Abyss. It's so pleased. It's got as far as the sill, and it's waiting there, on tiptoe, till you say. And it looks at you. It looks at your hair, and at what's happened to your hands. It's not stupid. It never was. It gets in very close, up against the side of you, and it doesn't say anything about it. \"I expect that you ran all the way,\" says the Abyss." },
	y = { "Tell it how long it was", "You tell it. You don't put anything round it. You say that you'd forgotten, and you say that you hadn't; that you'd thought of it every day, and gone and had your dinner. It listens to that right through. \"She never said,\" it tells you, when you've stopped. \"I'd always wondered what it was like, on the other side.\" There's something comes and takes hold of your one bare foot, and it's warm. \"It sounds horrible,\" says the Abyss. \"Were you all by yourself?\"" },
	go = { "mf_days", "mf_days" } },

mf_ke_end = { name = "Wish You Were Here", loc = "eastern_shore", text = [[You get used to it. You get used to anything.

It's very light. There's no underneath to things, and there's no behind. You'll put a book up on a shelf, and it's as bright in back of it as it is in front. Nobody trips. Nobody's lost a sock in thirty years. They don't have ghost stories; they'll have a go at one, and somebody'll say, "But where was it standing?"

They're a little tired. You can see it round their eyes. They sleep with their arms over their faces, like people on a beach.

{m}

There's no weight on that gate at all. There's only Heaven, leaning down, and nothing to lean on. The Warden's shut up the hall. It's got a job at the harbour, telling people when the boats are.

{a}

And there's a morning when you're on the sands, and there's something come in on the tide.

It's flat, and it's about as big as your hand. It's black. You think that it's a slate. You pick it up; and it isn't on anything. It's just a bit of dark. It's got an edge to it all round like a postcard, and it's as cold as a key.

You hold it up to your ear. You couldn't say what makes you do it.

"Dear all," says somebody. It isn't your voice. You don't know it. It's a big, easy, sunburnt sort of a voice, and there's a wind behind it. "I'm at a place where there's nothing. It's ever so nice. There's a lot of room, and I've put the noises up. There was nobody here; and then I'd been here for a bit, and there was. They'd been behind me. They're shy." It stops. You can hear it breathing. "They'd like to know what a bucket is," it says. "I've told them you'd know."

There are some more coming in. The whole edge of the sea's black with them. They're all along the sand, one after another, as far as you can see; and there's somebody up by the steps, who's picked one up, and he's cupping it in his two hands, and he's bent over it, and looking in.]],
	m = { { "mf_k_shout", "You'd shouted yourselves hoarse, that day. You'd felt such fools. It turns out that it's only a long way, and that it takes thirty years to get there." },
		{ "mf_k_let", "\"It'd come straight back, if it heard,\" you'd said. You go down there, most days. You don't call. You've only got into the way of leaving the gate open on that side." },
		{ "mf_k_pocket", "You've got the one dark. It's no bigger than a full stop. They come from all over to see it, and you let them have a look each, with a glass. It's living in the bucket." },
		{ "mf_k_cabbage", "The two old women never did make it up. They've just the one cabbage between them, and it throws no shadow, and they've both told you, on the quiet, that the bag's got heavier." },
		{ "mf_k_thimble", "It'd left you the thimble. You'd thought that it must have forgotten it. You looked in there, once, with the lamp out; and there was scratched, very small, on the bottom, For the bucket." },
		{ "mf_k_spring", "Mr Tull got his clock to go. He did the last spring by himself; he'd held his breath for it, and there'd been nobody up in the corner, not looking. He'd had to go and stand outside for a minute." },
		{ "mf_k_dark", "You'd left the lamp behind, that first time, as it wasn't used to it. You've often thought of that. You'd give your teeth for a flight of stairs that you couldn't see the bottom of." } },
	max = 3,
	x = { "Send it a bucket", "It goes out on the evening tide. The whole town's come. There's a bucket, and there's a cabbage; there's one of each of everything, tied up in a net, with a label on. Amos has written the label. He's forty, and he's got his tongue between his teeth. You all stand there and watch it bob. And you've each of you got your bit of dark, in your hands, or inside of your hat; and that night, all along the coast, they fold it up small, and put it under the pillow, and sleep till ten." },
	y = { "Put yours down on the sand, where your shadow would go", "It fits. It gives a sort of wriggle, and it's got hold of your heels. You lift up your arm; and there's a long, thin, black arm lifts up, all down the beach, with the sun behind you. You'd forgotten how tall you were. You stand there and you wave to it like an idiot. It's a second behind, you notice. It's stopped to look at a shell." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other fork's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_kb_end = { [[It isn't Tuesday. You keep on looking to see.

You've got four things saved up to tell it already. One's about a drain. You've said it over to yourself, on the way to the pump, so as to get the voices right.]],
		[[You found yourself telling the baker about your aunt. You'd got quite a long way in. There was a queue.

"Go on," said the baker. She'd put down the bread. You don't think that you ever knew before that people would, if you left the door open.]],
		[[There's somebody sitting in your coal hole. They've got the lid on.

"I am seeing what it is like," says Xian. It's muffled. "I took it a noise. It was me, falling off your step. It has put me in between a gate and a dog." There's a pause. "It asked me what I was afraid of," says Xian. "I have been in here since." You get in. There's just about room. You pull the lid across.]] },
	mf_kc_end = { [[You've got it in with the brooms. You did ask if it'd like the bedroom. It said that it would rather be somewhere that people came by.

You've had the door off its latch all day. You went in at four, just to see, and it was nearly six.]],
		[[You'd a man here about the roof. You told him, there's the ladder, there's the pump, that's the dark. He'd nodded. He'd wiped his boots.

He was in there for a good ten minutes. He's done the roof for nothing.]],
		[[There's a noise from the broom cupboard. It's two people being very quiet.

You open the door. "Shove up," you say; and there's a scuffling, and a bucket goes over. "We were having a silence," says Xian, out of the dark. "It is very good at them. I have come second." You find the edge of a hat, and somebody's knee. You're third, you think, by a long way. You've got the giggles before you've so much as shut the door.]] },
	mf_kd_end = { [[It's here. It's sitting under your table. It wanted to know if it might, and you'd said that it might sit anywhere it liked; and it's stopped by your feet.

You went out for the milk. You said, "I'll be two minutes." You heard yourself say it. You turned round, and you took it with you.]],
		[[You've given up saying it. You've had to think of all sorts of things. You say, "I don't know how long I'll be." You say, "Come along, then."

There's a girl on the next farm who's got geese. The Abyss goes over the wall there, of an evening, and stands with them. It's told her that she can go in whenever she wants to.]],
		[[There's somebody at the gate, with a small clock under one arm. It's a kitchen one. It's got a hen on it.

"I have brought this for the one who waits," says Xian. "I was going to show it how long a minute is." It's put it down on the floor, by the table; and there's a bit of the dark has come out to see. They watch it go right round, the two of them, with their chins on the boards. "Is *that* all?" says the Abyss. "I had thought the same," says Xian, very low.]] },
	mf_ke_end = { [[You've got a bit of dark, about as big as a playing card. You've been carrying it from room to room.

You've put it behind the clock. You've put it in a jug. It looks very well in the jug.]],
		[[They've had another one in, down at the shore. It was mostly about a wave.

It was signed from all of them. There were nine sorts of silence, one after another, and you could hear somebody whispering to them to say it nicely.]],
		[[You've got your shadow back, or near enough, and it's gone round the side of the house by itself. You go after it.

It's lying all along the wall, in the sun, next to a thin one with a hat. "I did not have one, before," says Xian. It's holding up its fingers, and making a duck. It isn't a very good duck. "I never liked to say. I thought that it was only me." Your shadow puts up two hands, and does a heron. You're both looking at it. You've got yours in your pockets.]] },
}

M.add = {
	{ "mn_tq_1", { "\"Has anybody ever asked them what they're pushing for?\"", "Nobody has. You can see them go back through it, everything they've ever read, with their eyes moving. \"One does not *ask* it,\" says the Sect Heir. She stops. She writes that down, and she looks at it. The Warden's got up. It's standing quite still with its head on one side. \"There are some back stairs,\" says the Warden.", "mf_ka_1", 4, { insight = 6, flag = "mf_k_asked" } }, "throne_left" },
}

M.late = {
	{ "mf_ka_1", "studied_murals", "They'd like to come with you.", "You'd looked at those painted people for a good while, when you first came in. They were all going toward the chair. You'd not seen it till now, with the door open; there's one, right at the edge, who's got a hand up, and is waving down the stairs." },
	{ "mf_ka_1", "asked_alternative", "They'd like to come with you.", "You'd asked the Warden, at the beginning, if there was some way that didn't want a person to sit there. It's looking at the top step. \"I gave you an answer,\" it says. \"I believe now that it was only the one that I had.\"" },
	{ "mf_ka_2", "rev_asked_temporary", "\"What do you *want*?\" you say.", "\"They all said that,\" the Warden had told you, when you'd asked if anybody could hold it for just a bit. \"The first of them said that they would only be ten minutes.\" You'd laughed. You remember that you'd laughed." },
	{ "mf_ka_2", "asked_warden_name", "\"What do you *want*?\" you say.", "You'd asked the Warden what it was called, and you'd got a noise, that wants a throat which nobody has. You ask this. \"I don't know,\" it says. \"I've only been called *it*. Is that not one?\"" },
	{ "mf_ka_3", "cross_alliance", "And it's market day.", "\"We go together,\" you'd told the other three, at the crossroads. \"This is too large for any one of us.\" It's walking along between you, in between everybody's feet. It's got the Monk's shadow by the hand." },
	{ "mf_ka_3", "refused_terms", "And it's market day.", "You'd not have any terms, when it was the four of you. You'd figure it out as you went. \"What happens if it doesn't like it?\" the Sect Heir had said, on the road. You'd said that. You'd said it in just the same voice." },
	{ "mf_ka_4", "rev_asked_last", "There's a boy who lives here.", "The last one in that chair had used to hum, the Warden told you, and say what day it was, and they were very often wrong. \"I liked that one,\" the Abyss had said, on the stairs. \"I used to tell them. I'd say, it's *Wednesday*. They thought that it was me being angry.\"" },
	{ "mf_ka_5", "gate_repair", "It hadn't told you about the rest.", "\"Something is broken,\" you'd told the gate, up at the Throne, \"and it needs fixing.\" It had gone back with such a bang. You've got a wheel in your hand, about as big as a lentil. There's nothing the matter with it anywhere." },
	{ "mf_ka_5", "gate_honest", "It hadn't told you about the rest.", "\"I am here because I want to understand it,\" you'd said to that gate, and it had let you by. You think of it, that great dark, leaning over your shoulder to see in. It'd said just the same thing. It'd had the same face on, very likely." },
	{ "mf_ka_6", "asked_throne_want", "It's looking at the lamps.", "What does the Throne want? You'd asked the Warden that, you'd thought that it was such a clever thing to ask. You'd been standing right on top of this. It must have heard you. It must have thought, *Oh, good. They've started asking.*" },
	{ "mf_ka_6", "rev_asked_prep", "It's looking at the lamps.", "\"Sleep,\" the Warden had told you, when you'd asked what the next one would need, \"and somebody to come back for.\" You look up at it. It hasn't had either." },
	{ "mf_ka_6", "cross_compete", "It's looking at the lamps.", "\"We each go alone,\" you'd told the other three, at the crossroads. You've got the Hunter's hand in your left one, and somebody's sleeve in your right. You don't know whose it is. You're holding on to it as hard as you can." },
}

M.join = {}
M.turn = {}
return M
