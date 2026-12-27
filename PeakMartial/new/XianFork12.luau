-- XianFork12 (v28 part 102): the four last chapters of the road where you say that there's somebody in, the days after them, the way in, and what you did before coming round again. The road itself is in XianFork11.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_eb_end = { name = "The Light at the Top of the Road", loc = "sealed_throne_road", text = [[There's a rota. It's been up on that wall for sixty years, and it's got jam on it.

It isn't a secret. It never was, after that night. But it's a thing that you find out. You'll be nine or ten, and there's a day when your gran gets her coat on, in the evening, and picks up a can of oil. "Where are you off to?" you say; and she looks at you, and she says, "Get your boots."

And you go up all those steps in the dark. You see the chair, and you see the coat. There's a minute, then. There's hardly anyone who hasn't had it. You stand there, with the bottom gone out of everything.

"There's nobody here," you'll say.

"There's us," says your gran. "Mind the wick."

{m}

They've all of them sat there. It's worn right through and been mended. Nobody's ever stayed for longer than a night; they've got things on in the morning. You do hear of some who'd come up with a good deal to say about how the whole world ought to be run. They're mostly asleep by ten.

It hasn't leaned. The Warden goes and stands in the hall, on a Sunday, and listens for it. There's nobody shoving at a gate when they've got a key.

{a}

It's your Thursday.

You're a bit slow on the stairs. You've filled the lamp, and you've trimmed it on the slant, and you've sat down. You've got the coat round your knees. You can see right out over the hill. It's black dark, and there's a wind.

There's a window. It's miles off. Somebody's up with a baby. You see them come up to the glass, as small as a pin; and they stop there, and they're looking out for you.

You put your hand up. They'd never see it. You wave, all the same.]],
	m = { { "mf_e_back", "They still do the letters. You take one down when you come off your night, and you answer it at your own table. There are people been writing to each other for forty years, and each of them's got it signed, Somebody." },
		{ "mf_e_thursdays", "You've done three thousand Thursdays. There's a farrier has the Wednesday, and leaves you half a pie; you've never once met him. You'd know him anywhere." },
		{ "mf_e_wick", "\"On the slant,\" they say, to the new ones. There's a whole country trims its lamps on the slant. It doesn't matter in the least with the new sort of oil." },
		{ "mf_e_wrong", "They did get it wrong. They let it go out, the second winter. You'd sat bolt upright, in Mr Rudge's spare bed, nine miles off; and there'd been a light come up over the hill, and another, out of every house that there was, till whoever it was had found the matches." },
		{ "mf_e_sorry", "\"You might have said.\" You've got that worked on a cushion. The old woman did it. She'd got as far as the last word when her eyes went, and it's Prue who finished it off." },
		{ "mf_e_turnip", "There's always a turnip. It's on the step each morning, with a bit of frost on it, and it's got teeth-marks in. The donkey's been dead for thirty years. Nobody's ever liked to ask." },
		{ "mf_e_button", "Miss Lunt had it put in the book. It's under Lamps. One pound is one pound, it says, and one light is whoever's turn it is; tested, H. Lunt. It's the only page that she ever framed." } },
	max = 3,
	x = { "Stay till it gets light", "You always do. You're the one who gets to see it. It's grey, and then it isn't; and all the chimneys start up, one after another, like people clearing their throats. There's somebody on the stairs. She's got big boots on, and a can. \"Go on home,\" says Prue. She's seventy-one. \"I've got it.\" You give her the coat, and it's still warm." },
	y = { "Write to whoever that was", "You've a stub of pencil. You put, \"Dear Somebody.\" You look at that. You put, \"I saw your light. It was ten past four. I only wanted to say that I was up as well.\" You haven't an address. You leave it on the arm of the chair, for the Friday; and you know quite well, they'll find them." },
	go = { "mf_days", "mf_days" } },

mf_ec_end = { name = "Somebody", loc = "sealed_throne_interior", text = [[You were very much loved. It's on all the plates.

It was fifty-two years. You'd get up, and you'd put it on, and they'd come in. You never turned one of them away. There isn't a village from here to the sea but there's a child in it who's called after you, and there are forty different spellings.

You had your bad hip, and your plums. You'd a way of saying, "Did you?" There are people who can do it so that you'd swear they were you. There's a man who does it for money, on the pier.

{m}

It's a queer thing, to be kind for so long that it stops being you that's doing it. It's like a hill that you've walked up every day; you couldn't say, in the end, if there's a path there since you'd used it, or the other way about. You used to be afraid that you'd got lost in there. You'd think of somebody at the bottom of a well.

{a}

And you're tired, tonight. They've all gone. The Warden's come to help you off with your coat. It does up the lamp. It undoes the first button, and the second. It's very gentle; it's been doing it a long time.

"There," says the Warden. It's got it off your shoulders. It hangs it up on the back of the chair, and it gives it a bit of a tug.

And you look at it.

It's sitting there with its collar up. It's got its head on one side. It looks as if it was just about to ask you how you were sleeping. It really is extraordinarily like. You're standing next to it, in your shirt, and you're cold, and your feet hurt, and you'd give your two ears for a bit of toast.

"Oh," you say. "There you are."

You couldn't tell which of you had said it.]],
	m = { { "mf_e_plums", "There's a drawer that's full of plums. You hadn't the heart to say. The Hunter would come, every spring, with a sack, and take them away; and she'd stand there, with one eyebrow up, till you'd said something horrible about her hat." },
		{ "mf_e_needed", "\"I didn't know if anyone had thought to say,\" she'd told you. Nobody had. They'd told you everything else. You've had it by you all this time; you'd get it out and look at it, the way they look at your picture." },
		{ "mf_e_rude", "She'd come for a week, each year, and be rude to you. You got quite good at giving it back. There's a towel up on that wall, in a frame, and there isn't a pilgrim who's ever been told why." },
		{ "mf_e_name", "The Warden says your name to you, last thing. It never once forgot. There were years when you'd say, \"Who?\" and it'd say it over again, a bit slower, and wait." },
		{ "mf_e_forgot", "\"It'll come back to me,\" you'd said. The Warden's got everyone's name, who ever sat there. It's got a line left, for you, and nothing on it. It goes and stands in front of it, some evenings, with its broom." },
		{ "mf_e_geese", "You'd have geese, you used to think, if you weren't doing this. There were three of them came up the steps, one year, all by themselves. You'd never seen the Warden look so shaken. \"She said that they would wait,\" it said." },
		{ "mf_e_soup", "It was leek, on Prue's days. You did tell her, in the end, about the salt. She was forty. She'd laughed till she'd had to sit down. \"I thought that you were being polite,\" said Prue. \"I thought, they'll say when they know me.\"" } },
	max = 3,
	x = { "Go out by the back way, in your shirt", "There's a little door. You'd forgotten all about it. It's a warm night, and there's nobody on that side but some cows. You stand in the wet grass with nothing on your feet. You haven't got a limp. You try it, up and down, and you haven't; it's stopped in there, with the coat. You hear somebody whistling, and it's you. You always did like whistling." },
	y = { "Do up its top button for it", "It'd be cold, you think, with that draught. You get the collar to sit straight. You've known it for such a long time. \"You did ever so well,\" you say. \"I'm so glad that you came.\" And it's the voice, it's the kind one; and it's you that it's talking to. You'd often wondered what it would be like. You've got to sit down on the step, and the Warden brings you some toast." },
	go = { "mf_days", "mf_days" } },

mf_ed_end = { name = "Rule Nine", loc = "nine_stair_city", text = [[It's a very fine building. It's got eleven floors, and you can't see the hill from any of them.

There's a form for everything. They're good forms, you did most of them yourself. There's a hall where the people wait. It's got benches, and it's kept nice and warm, and there's a big gold picture of a coat. Nobody talks. Every so often there's a bell, and somebody'll get up.

Things are fair. You'd say that to anyone. It's all written down what they'd want. There are six hundred clerks who do nothing but look it up.

{m}

You're the only one who goes in. It's got to be you; there's a sash. You go up there on the first of the month, with your bag, in a carriage, and they shut the door behind you. You used to read out the whole list to it. You'd wait. You go in now, and you sit on the floor with your back against the chair, and shut your eyes for an hour. It's the only place where nobody asks you what they'd say.

{a}

And you've left your sash at home.

It's a wet night. You'd woken up, and you'd wanted to go and sit there, that was all. You've come by yourself. You've got a mackintosh on over your nightshirt. There's a lad on the gate; he's new, and he's got ever such clean buttons.

"They're not to be disturbed," says the lad.

"I know that," you say. "It's me."

He's got a list. He goes all the way down it with his finger. He's very polite. He goes down it twice. "There's nobody of that name," he says. "I'm sorry. Was it about something? You could ask at the Office." He's got a leaflet.

You stand there. The rain's going down your neck. You look up, past his hat, and there it is, in the window. It's yellow. It looks so warm in there.

"Are they in?" you say to him. You can't think what makes you.

"Oh, yes," says the lad; and his whole face lights up. "They're always in."]],
	m = { { "mf_e_tom", "You'd torn it up, that rule. It had been back by the Monday. Somebody'd found the bits in your basket, and thought that it must have been a mistake. They'd been so careful, sticking it together." },
		{ "mf_e_signed", "He'd have been forty-three, that boy. He had the window. You'd see him, going by, with his chin on his hand. He never did say it. You'd stopped going round by that way." },
		{ "mf_e_unlocked", "Nobody ever found out who'd left that door. You chaired it. You'd had to write in the report that it had been a disgrace; and you'd signed that, as well." },
		{ "mf_e_stamp", "They've got a new stamp. It does forty at a time. It only says the one thing, and there's a man with a cloth who goes round and keeps it shiny." },
		{ "mf_e_cellar", "You've got her letters, all four hundred and sixty-eight. They're in the bag. That's what's in it, on the first of the month. You've never told a soul. You read it one of them each time, as she'd wanted it to know about his tooth." },
		{ "mf_e_waited", "You did hear something, once. You'd been standing there for so long. You'd had your eyes shut; and there'd been somebody said, quite close to, \"Well, what do you think?\" It was only you. You'd been so angry." },
		{ "mf_e_yes", "Miss Lunt gave up her job, the week after she'd put down that word. She'd left her scales on your desk. You've had them ever since, for the letters. They've never come level." } },
	max = 3,
	x = { "\"There isn't anybody in there, son\"", "It's out. You wait for the sky to come down. He looks at you; he's got rain on his eyelashes, he's no more than eighteen. He looks over his shoulder. He leans in, close, so as nobody'll hear. \"I know,\" he says. \"I went and had a look, my first night. We all do.\" He's got his hand on your sleeve. \"We'd not liked to say,\" says the lad, \"as you'd seemed so set on it. Come in by the stove. You're wet through.\"" },
	y = { "Give him your letters to take in", "They're tied up in tape. You ask him if he'd be so good. \"They're from a Mrs Loveday,\" you say. He takes them, in both hands. \"It's not on the form,\" says the lad. He's looking at the top one. He's reading it, by the lamp; you see him get to the bit about the tooth. He sits down on the step in all that wet, with his clean buttons, and moves over for you. \"What happened to him?\" he says." },
	go = { "mf_days", "mf_days" } },

mf_ee_end = { name = "It Might Be You", loc = "refugee_road", text = [[You've never had a house. You've never, in thirty-eight years, had to sleep out.

You go along. There's always a door. There's one that opens before you've got your hand up, and there's a bowl, and there's a chair pulled out; and there'll be some other poor soul in it already, looking just as surprised as you are.

They've got a saying. It's what you say, when there's somebody been rude to you, or he's trodden on your foot; it's when it's late, and you've only got the one egg, and there's a knock. You sigh. You look up at the ceiling. "Might be," you say. And you go and let them in.

They don't all think it. You'd be surprised how many don't. There are clever people who'll tell you that it was never anything but a coat, and it's just what keeps the inns full. You notice that they've generally got somebody stopping with them.

{m}

It's never leaned. The Warden's worked it out. It goes about, itself, now, with a stick. "You cannot shove at a gate," the Warden says, "if you have to keep on stopping to hold it open for people."

{a}

You've got your own cough. It's late, and it's snow. You're on a bridge, and you think that you'll have a bit of a sit down.

There's somebody comes along. It's a young woman, with a cart. She's got her head down, and she's had a horrible day; it's all over her. She's going home. She goes right by you. And you hear the wheels stop.

She stands there with her back to you for as long as it'd take to count ten. You can see her breath.

"Oh, might be," says the young woman. She says it through her teeth.

She comes back. She's got a lantern. She gets right down in the snow, and she looks at you, an old party with a hole in one boot, and a coat that's got a button off.

She's gone quite still.

"It isn't," says the young woman. "Is it?"]],
	m = { { "mf_e_notme", "\"It'll still want eating,\" that woman had said, in the inn, with the pan. You've told every one of them that it isn't you. You've told them for thirty-eight years. You've put on two stone." },
		{ "mf_e_bed", "You had someone's own bed, that first night. You've gone back there, every winter, and done her grates. She's never caught you at it. She thinks that it's them." },
		{ "mf_e_wonder", "You never did find out about that old woman with the bread. You'd got up to see if she was warm enough; and she'd had a shawl ready, over her arm, that she'd been bringing across to you." },
		{ "mf_e_mud", "He goes about with you, the man from the ford. He's got the bluest eyes. He tells it to everybody, the whole tale, with the coat, and they laugh till they cry. There's nobody's ever believed him. It drives him wild." },
		{ "mf_e_pig", "There's an inn, on that ford, and there's the two of them who keep it. They've got pigs. They've been swearing at each other for thirty years, and neither has ever taken a holiday without the other one." },
		{ "mf_e_told", "They kept that man, up at the ford, for the rest of his life. They'd given him a house. He sat in it like something in a shop. You went to see him. \"You might have let me be a nobody,\" he'd said, \"and got the blanket.\" You've thought about that at every door." },
		{ "mf_e_out", "\"They've gone out,\" you'd said, with an oil can on the end of your arm. You've never been sure that it wasn't true. You'd gone back for your coat, that night, and it had already been warm." } },
	max = 3,
	x = { "\"No,\" you tell her. \"It's only me\"", "\"Well, thank goodness for that,\" says the young woman. \"I look like nothing on earth.\" She's got you under the arm. She's stronger than she looks. She's telling you all about it, before you've got so far as the cart, and what he'd said, and what she'd said back; and she's put her own scarf round your neck, she's tucking in the ends. She hasn't noticed that she's doing it. \"Mind your feet,\" she says. \"There's another one in there already.\"" },
	y = { "\"I'd always thought that it was you\"", "It's what comes out. It's so, you find, when you look at it. It's what you'd thought each time, every door that there ever was, and somebody with the light behind them. She laughs; and then she doesn't. She's looking down at her own hands, in those old gloves, with the lantern in them. The snow's coming down all round, quite quietly. \"Get in,\" says the young woman. Her voice has gone funny. \"Come on. Come home.\"" },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other fork's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_eb_end = { [[It isn't your Thursday. You've had your porridge. You've nothing on till the evening, and you've not got anything on then.

You go and look at the road. There's somebody going up it, with a can; they've got it all to do. You very nearly call out about the wick.]],
		[[There's a turnip on your own step. There's a card. It says that you'd looked tired.

It hasn't got a name on it. You take it along to next door, and they've had one as well.]],
		[[You've had a letter. "Dear Somebody," it says. "It is my first Tuesday. I sat very still. At four o'clock I got up, and walked in front of the lamp, so that it should look right."

You know that writing. It's got no feeling for a comma. It's come round the side of the house, and it's pretending to look at your beans. "I was *in*," says Xian. "They all looked up. I have never been in before."]] },
	mf_ec_end = { [[You've got a cottage. You've told them that you're nobody. They've taken it very well.

You had an argument, at the pump. It was about a bucket. You were in the wrong, and you went on with it for twenty minutes. You've not enjoyed anything so much for fifty years.]],
		[[You've been out with your geese. You've got three. They bite.

There's a man went by who had your picture on his hat. He stopped to ask you the way, and he told you that you'd got a look of them. "It's round the ears," he said. "But they'd a kinder sort of face."]],
		[[There's someone been in and left you a plum. It's in the middle of the table.

"It was a joke," says Xian. It's behind the door. "I was told that friends do it. I have been out there for an hour, and I am not certain now that it was funny." You pick up the plum, and throw it at its head. You get it, too. Xian's hat goes sideways. You've never seen it look so happy.]] },
	mf_ed_end = { [[You've been retired. They gave you a clock. There was a speech about how you'd always known what was wanted.

You sat on a wall this morning, with a bun, and somebody asked you what *you* thought. It was about the rain. You'd got your mouth open for quite a time.]],
		[[You've had Mrs Loveday to tea. She's eighty. She's brought it up herself; she doesn't hold with leaving things. She's told you what she thinks of you. It took an hour and ten minutes.

She's coming again on Friday.]],
		[[There's a form on your mat. It's been filled in with a very hard pencil.

"I found it in your building," says Xian. It's got ink on its nose. "It asks what I would like, and there is a box. I have been in front of it for three days. It was only so big." It turns it over, for you to see. It's got nothing on it but a small drawing of a chair, and there are two people on it, and they're both falling off. "I ran out of room," says Xian.]] },
	mf_ee_end = { [[She won't let you go till that cough does. She's got you in the good chair. There's a man in the other one, who's been here since the summer; he'd only come in to ask the time.

You've got up, and you've gone and stood in the door. You're no good at being indoors by day.]],
		[[There was a knock, and you got there first. You'd never done it from this side.

It was a boy, with a sack on his head. He'd got as far as, "I don't suppose." You'd got the chair pulled out. You see now why they all look like that when they do it.]],
		[[There's someone on the step. They've got a sack over their shoulders, and a limp. It's a shocking limp. It's on both legs.

"I am a poor traveller," it says. It's got its hat pulled down. "I have come a very long way. I might be anybody." You look at it. You say that you'd know those feet anywhere. "Oh," says Xian. It's quite downcast; and then it's looking up, from under the hat. "Do I still get the soup?" says Xian.]] },
}

M.add = {
	{ "mn_tq_1", { "\"We could say that there's somebody in it\"", "It had only been a joke. Nobody's laughing. The Hunter's looking at the chair, and at you, and back again. \"They'd never *check*,\" she says slowly. The Warden's looking from one to another of you. \"But there would not be,\" it says. You've taken off your coat.", "mf_ea_1", -3, { insight = 4, flag = "mf_e_said" } }, "throne_left" },
}

M.late = {
	{ "mf_ea_1", "gate_honest", "None of you says anything for a bit.", "That gate had only ever wanted to know if you'd tell it the truth. \"I am here because I want to understand it,\" you'd said; and it had liked you for it, and let you by. You can feel it behind you, in the dark. It's not saying anything." },
	{ "mf_ea_1", "warned_heir", "\"What are they like?\" says the Sect Heir.", "\"Step back from it,\" you'd told her, when it was only the Warden, and it was asleep. She'd said, in a minute, and she'd brushed the dust off its eyelids. She's got the same look now." },
	{ "mf_ea_2", "set_survival_terms", "You shake hands on it, all four of you.", "\"Every person acts for themselves,\" you'd said to them, on the way up. \"We just don't kill each other.\" It hadn't seemed much to be going on with. You can't think, now, of three people whom you'd sooner tell a lie with." },
	{ "mf_ea_2", "cross_neutral", "You shake hands on it, all four of you.", "\"We share information,\" you'd said to them, at the crossroads, \"and we make no promises.\" You've got it exactly the wrong way round. Here you all are with your hands out; and it's to promise, and it's never to share." },
	{ "mf_ea_3", "asked_why_failing", "It's got a line between its eyes.", "You'd asked it, when you first came in, why it should all be failing now. It had told you about cracks. \"I believe that I left something out,\" it says. \"I had put it down as weather.\"" },
	{ "mf_ea_4", "asked_warden_name", "You read them till you can't see.", "The Warden had a name. You'd asked it; it was a noise that you make with a sort of throat that nobody's got. It's sitting a little way off, with its back to you. It's got one of the letters after all. \"This one has asked what I am called,\" it says. \"They wanted to know who does the step.\"" },
	{ "mf_ea_4", "rev_asked_gain", "There's a girl on the bottom step.", "\"You will be thanked,\" it had told you, when you'd asked what the holder gets for it, \"by three things that have no mouths.\" It hadn't said that there'd be jam." },
	{ "mf_ea_5", "gate_repair", "She looks up at it, that light.", "\"Something is broken,\" you'd told the gate, \"and it needs fixing.\" It had gone back with a bang. You wonder what she'd make of that, with her tape. You've fixed it. You've fixed it with a coat." },
	{ "mf_ea_5", "examined_warden", "She looks up at it, that light.", "There'd been a clean place in the dust on the Warden's hand, the first time that you ever saw it. Somebody'd used to pat it. You'd put your own thumb there. You couldn't have told Miss Lunt what that weighed, either." },
	{ "mf_ea_6", "asked_throne_want", "The gate's bending in the middle.", "What does the Throne want? You'd asked it that. It had seemed such a clever thing to ask. You're looking at it. It's got a nightcap on, and it's holding up a lantern, and it would like to know if you're all right." },
	{ "mf_ea_6", "listened_warden", "The gate's bending in the middle.", "\"Say nothing,\" you'd thought, once, when the Warden first woke up. \"Let it go on.\" You'd waited, and it had waited; it's ten thousand years better at that than you are. It's never looked so near to losing." },
	{ "mf_ea_6", "rev_asked_temporary", "There's the door behind you,", "\"They all said that,\" the Warden had told you, when you'd asked if a person could hold it for just a bit. \"The first of them said that they would only be ten minutes.\" It's been five years. You'd only hung it up to dry." },
}

M.join = {}
M.turn = {}
return M
