-- XianFork20 (v28 part 106): words for XianMains. The four endings of the road west after Yulan (XianFork19), the days after them, the way in, and what you did in Stonegate coming back.
local M = {}
M.arc = {}
M.apart = "mf_"
M.ch = {}

M.ends = {
mf_yb_end = { name = "Over the Lane", loc = "river_village", text = [[They've taken the door off.

It was Tarn's idea. He's got a girl who's to be married, and they'd wanted a house; and there was that one, with the good window. So there's no blue door. There's only a step; and there's a path gone across the lane, from the one step to the other, that's worn as smooth as a spoon. It's always got somebody on it. It's eleven steps. It's seven, if you're six.

You never went back up that road. You'd meant to. There's always a gutter.

{m}

She doesn't lay a place now. It wasn't that she stopped. It's only that there's never one spare. They come in from all over, on a Sunday, they bring their own stools; and there's a good deal about Yulan, and a good deal about Mrs Next Door, and they've got so mixed up that the little ones think that she'd come home from the mountain at twenty-two, and eighty, on the same day, and had words with herself about who was to have the bed.

"Well, so she did," says Meilan.

{a}

It's the end of the summer. She's ninety. They've carried her chair out, under the ash trees, on the side that gets the sun. She's got a blue bowl in her lap.

She's eaten eleven. She's got the last one in her hand, and she's looking at it. It takes her a good while. She keeps on stopping.

"I used to think, if only she'd said," says Meilan. "I was cross for years. I thought of all that time, and there I was, just being civil." There's a wasp, and she lets it have a look as well. "And then I think, it was every Sunday. She never missed one. She'd her hat on by ten." She holds it out to you. She's got it all ready, she's taken out the stone. "What would you have done?" she says.]],
	m = { { "mf_y_scarf", "She had that scarf washed, and she wore it. It's come up red. She'd sent a bit of it back to Jian, off the end, with a note. It does match, it said." },
		{ "mf_y_duck", "They sing the duck at the ford, now, when there's anybody going off anywhere. All of the voices. You can't get out of that village without it." },
		{ "mf_y_kitchen", "They'd all known. They'd kept it from each other for thirty years, in thirty houses, out of kindness. They've got a rule about it. If you see somebody going round something, then you're to ask them in." },
		{ "mf_y_stone", "It's the same stone. MRS NEXT DOOR, it says; SHE WAS NO TROUBLE. There's one word more, that he'd had to get in quite small, at the top. It says OUR." },
		{ "mf_y_hair", "She does your hair on a Saturday, for the Sunday. She's never once been pleased with it. You'd not miss it for anything." },
		{ "mf_y_plates", "They're still up there, the two of them, the one inside the other. Nobody's ever had their dinner off them. They were washed together, and they've stuck." },
		{ "mf_y_brother", "Tarn put it down, that day, what he'd been carrying since he was four. You'd never seen a man get so much taller. He's Mayor. He can't keep a thing to himself." },
		{ "mf_y_stones", "There's four hundred and twelve plum trees. She'd had them put in all the way down to the ford. She'd told somebody once that there'd be plums." } },
	max = 3,
	x = { "\"I'd have told you on Sunday\"", "She laughs till the bowl goes. \"Yes,\" says Meilan. \"You would. You'd have been as bad as she was.\" There's a bell somewhere, and it's a quarter to ten; and she's got hold of your wrist, and she's shut her eyes. It's warm. You can hear them all coming over the lane with the chairs. \"There, now,\" she says to nobody that you can see. \"You're not late. Go and wash your hands.\"" },
	y = { "\"I'd have wiped my feet, and come in\"", "She thinks about that. She goes right through it, you can see her do it: there's the step, and there's an old woman on it, with a stick; and the door opens. \"I'd have dropped the ham,\" says Meilan. She's got it all there in front of her. It's a long time ago, and it's just gone six. \"I'd have been that cross,\" she says. And you've never in your life seen anybody look so happy." },
	go = { "mf_days", "mf_days" } },

mf_yc_end = { name = "Next Door", loc = "river_village", text = [[It's nineteen years. You've had the door painted. It's the same blue.

You've been over there for your dinner a thousand times, all but eleven. You've done the gutters, and you've done the wall. You know which is the good spoon. There's a drawer that sticks; and you couldn't tell anybody when it was that you'd stopped having to think about it.

She's never gone short of company. That's what they say to you, at the pump. They say, I don't know what she'd do without you over there. They've got a look, when they say it. You've often wondered.

{m}

You've never told her. There'd been days when you'd got as far as the lane. But there's the lamp, and there's the plate; and you've had it for so long, behind your teeth, that it's worn quite smooth. You'd be lonely if it went.

{a}

She's ninety-three. She hasn't got up today. You've come over, and you've lit the lamp for her, and you've done the place. You're sitting with her. You've got hold of her hand.

It's gone ten. You'd thought that she was asleep.

"She'd that same drawer," says Meilan.

You don't move.

"I saw her do it in the kettle. The first Sunday." It's not much more than breath. She's looking up at where the lamp's going round on the ceiling. "She'd gone to such a lot of trouble. I didn't like to say." You can feel her thumb. It's going over the back of your hand, to and fro. "And then there was you. And you'd found it, hadn't you? Behind the clock. You came over that lane in the morning with a face like a wet week, and asked if I'd got a ladder."

She's laughing. There isn't any noise to it.

"I thought, oh, bless them," says Meilan. "There's another one."]],
	m = { { "mf_y_ham", "\"You're no trouble,\" she'd said to you, that first spring, going by. You'd never known what it was that you'd done." },
		{ "mf_y_wipe", "You've wiped your feet, every time, for nineteen years. You'd seen her listen for it." },
		{ "mf_y_laid", "It's you who does the third place. You've never got that fork right. She'd put it straight, when she thought that you weren't looking; and then for the last few years she hadn't, and you'd come in and find that she'd been and put hers crooked, to go with it." },
		{ "mf_y_watch", "The watch is on the shelf. You'd told her that you'd found it. She'd had it to her ear. \"It's a nice loud one,\" she said. She's had you wind it every night, and it's never lost a minute." },
		{ "mf_y_looking", "\"We're looking for her, too,\" you'd told her, once, on the step. She'd ask you about it, at the New Year. \"Any luck?\" she'd say; and you'd say, not yet." },
		{ "mf_y_warm", "She still asks if you think that Yulan's warm enough. You say yes. You say it straight off." },
		{ "mf_y_grave", "You do the weeding, up there. You'd never met anybody at it. But there'd be a jar, with fresh water in; and it was never you who'd put it there, and neither of you had ever brought it up." },
		{ "mf_y_cup", "Jian's cup's on her dresser, on a hook of its own. You'd said that it was from a friend of a friend. She has her tea in it. She said that you could tell it had come from somebody careful." } },
	max = 3,
	x = { "Tell her everything, now, right from the beginning", "You tell her about the hill. You do the peach, and the ferry. You do the coin with no face. It takes you till the lamp's burning low; and she's got her eyes shut, and she's smiling, and she puts you right, twice, about the hat. And there's a bit where you stop, since you think that she's gone. \"Well, go on,\" says Meilan. \"What did she have for her tea?\"" },
	y = { "\"Mam,\" you say", "You hadn't been going to. It's only what you say, in that chair. It's what was said. She opens her eyes. She looks at you, that quick look, right to the back; and she knows quite well who you are, and who you aren't. She's got her good hand up. She's putting your hair straight. \"I'll not put you right,\" says Meilan. \"You're late. It's in the oven.\"" },
	go = { "mf_days", "mf_days" } },

mf_yd_end = { name = "The Long Afternoon", loc = "sealed_throne_gate", text = [[The door opens at eight o'clock.

The sun's just going. You've been there since noon; and you've had the pie, and you've had a sleep, and Vesh has taught Jian how to whistle through a leaf. There's a stripe of gold all down the steps. And she comes out into it, with her stick, and she stands there, and she shuts her eyes.

"Fancy," says Meilan. "It's still Tuesday."

Her hair's grown. That's what you see. It's right down over her collar. She's got a bit of colour. She's got chalk on her sleeves, all up both arms.

She's been in there for eight months.

{m}

"I've been right round," she tells you. She's let herself down on to the step, between you and Jian. "I've done every one. He had to hold the lamp. He knew them all. There was one, it's about the four hundredth, and she'd got my nose exactly." She's got her hand up to it. "I've washed that rug. I've told him about the goose fat. He'd had it down that you give it to them to eat."

It's in the doorway, behind her, with a cloth over its arm. It's got a cup in its hand. It's looking at the light on the steps as though somebody had spilt it. You've not seen it before with a clean face.

{a}

She's quiet for a bit. She's got that small coat, on her knee.

"I'd thought that I'd mind," says Meilan. "I thought, sixty years, and she'd not had her mam. And I got in there, and I was all over the walls." She's doing up the buttons. She does them right up to the top. "I was at every one of her birthdays. She'd got me with a cake."

It's going to be cold. You can see the first star. You ought to be getting her down.

"He's not had his tea," says Meilan. She isn't looking at anybody. "I only said I'd come out for some air."]],
	m = { { "mf_y_jar", "They've gone in all round the back, in a double row. It had never had anything to water. There's leaf on the first of them already. It says that it's looked at them every day, for eight months, and that they do it when you aren't watching." },
		{ "mf_y_coat", "\"He'd it by the door,\" she says. \"Since the first night. In case she wanted to go home.\" She gives the collar a pat. \"I told him, that's all that you can do. You keep it brushed.\"" },
		{ "mf_y_duck", "You'd heard it, at about four o'clock, very faint, in through the door. It was the duck. There were two voices, and one of them couldn't do the voices at all." },
		{ "mf_y_tenmin", "You'd had your five days in there. You've still got the taste of that soup. You had told it that it was very good. It had gone quite pink. It had been thirty years since anyone had been cross about it." },
		{ "mf_y_pond", "You've still got the mark of it, all across your shoulders. You'd held it for eight months, the five of you, and it was one afternoon. You'd sung a bit. You'd each thought that it was somebody else who was doing most of the work." },
		{ "mf_y_middle", "\"I had her at both ends,\" she'd said to you, on the road; \"I'd like to see the middle.\" She's got it now. She's got it all down one sleeve, in white." },
		{ "mf_y_scarf", "She'd hung the scarf up in there. There were two on that peg already. It had said that it had always wondered what became of the other one." },
		{ "mf_y_peach", "She's had a peach. You'd brought one up with you, off that wall. She'd given it half. It had taken it the whole of the spring to get through it." } },
	max = 3,
	x = { "Give her back her hat, and hold the door", "She puts it on. She takes it off again. \"I'll not need that, indoors,\" says Meilan. She gives you the stick, as well. \"You tell Tarn that it's his turn to do the ham. Tell him that I'll be back for the plums.\" She's up on the top step, she's got hold of its arm; and she looks back at the four of you, all in a row, and at the sky. \"That'd be about Thursday,\" she says to it. \"Wouldn't it?\"" },
	y = { "Go in and have your tea, all of you", "It's got five cups. It's been getting ready for this since March. You sit all along the rug, with your backs against her; she's done in chalk, she's laughing about something. You stop until you've had enough. You have the winter there, and you have the whole of the plums. And when you come out on to the step again the stars have moved by about as much as your hand; and there's a bit of pie left, and it's still warm." },
	go = { "mf_days", "mf_days" } },

mf_ye_end = { name = "Yours Ever", loc = "river_village", text = [[There's a hundred and forty thousand of them.

You've got the valley. You've got it all under one roof, and there's a bell for the post. Nobody in this country's lost anyone in fifteen years. They've only gone where you can't get to, for the moment; and they're well, and they've got a goose, and they'll write.

They've stopped looking out of the windows. You'd noticed that. You'll go by of an evening, along any road that you like. The curtains are drawn. They're in there, reading.

{m}

You do hers yourself. You've never let a clerk have it. It's a Sunday, it's always been a Sunday; you clean your pen, and you put in the date. Dear Mam. You know Yulan better than you've ever known anybody. She's sixty-seven. She's got a bit stout. She's got a way of laughing that you've tried to do yourself, in the mornings, when there's nobody in.

You were never there for the ham. You'd been too busy.

{a}

There's one come back. It's from Ash Ford. It's Tarn's writing on the outside, and there's a black edge.

There's a box with it. You know what'll be in there. It's all of them, it's seven hundred and eighty; and they've been tied up in ribbon, by the year. And you go to put them by, and you see that there's something on the back of the first of them. It's pencil. She never crossed her sevens.

Dear whoever you are, it says.

It is a lovely letter. She would never have put veranda. You have got the goose just right.

I know where mine is, she is under the ash trees. I expect that you have lost somebody. You put so much in.

It is ham on Sunday, if you would like to come over.

You turn up the next. There's something on every one.]],
	m = { { "mf_y_ned", "There's a glove on your desk. It's a left one. You use it to wipe the pen." },
		{ "mf_y_daft", "\"I'm not daft,\" a man had told you. \"I only want to have had one.\" You'd thought that he was the only one of them who knew. You've been thinking, just lately, that he may have been the only one who said." },
		{ "mf_y_envelopes", "You'd kept one of those envelopes. Nobody, it says, in ever such a lovely hand. You'd thought at the time that she was being unkind. It was a return address." },
		{ "mf_y_moth", "Ned's father had dropped the box. He'd gone over that floor on his knees, with letters going everywhere, to get to the lamp and put it out. You've got that one, at any rate. You've had it out and looked at it a good many times." },
		{ "mf_y_clerk", "Ned's got his own office. He's never been home. He had a letter from his father last week, to his house with the veranda. He's put it with the rest." },
		{ "mf_y_unmade", "You did unmake one. It took you the whole of a winter. Ned's got red-headed girls, and they can none of them play the flute. You'd meant to go on and do the others." },
		{ "mf_y_stones", "There'd been a jar of plum stones, in that cupboard over the lane. You'd found it yourself. You'd known, then, just what it was to go eleven years and not say. You can't think how you'd come to forget." },
		{ "mf_y_river", "\"Does it always do that?\" she'd said to the ferryman, about the water. You put that in, once. You'd got it down as something that she'd written." } },
	max = 3,
	x = { "Read them all. Then get your coat", "It takes you until Thursday. She'd told you everything. She'd told you about the first Sunday, and the kettle. You might look in, if you are passing. You leave the pen where it is. You ring that bell; and you tell them, all nine hundred, to put down what they're doing, and to write one more each, and to say in it who they are. It's eleven days to Ash Ford. There's nobody there now. But there's a lamp lit, in the window; there's Tarn's girl on the step, and she's got a loaf. \"She said to keep it going,\" she says." },
	y = { "Write back", "Dear Mam, you put. It goes on, right down the page, and over. You tell her about the weather. You tell her that you're ever so warm. It's a good one. It's the best that you've ever done. You blot it; and you write on the outside of it, in your own hand, and you look at that for a while. There's a pigeon-hole for it. There's one for everybody. It's got a nice veranda, and you can see the ash trees from there." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other forks' (M.after in XianFork2): these are the days for these four
M.first = {
	mf_yb_end = { [[It's Sunday, and you had your hat on by ten. Then there wasn't anywhere that you were supposed to be.

You went over the lane, all the same. There's a man lives there. You asked him if he'd had his dinner.]],
		[[There's a comb come, in a parcel. There isn't a note. There's a hair on it, a long white one.

You sat down on the floor with your back against the stove. It isn't the same. You did the parting.]],
		[[You've got a blue bowl on the table. It's full. You didn't put it there.

"They are plums," says Xian. It's behind the door. "I have grown them. I did not say. I had been going to, on Sunday." You ask it how long. "Eleven weeks," it says. "It is a very uncomfortable feeling. I thought that I should like to know." It comes out. It sits down. You have one each; and you put yours in your cheek, the stone, and you see it look at you, and do the same.]] },
	mf_yc_end = { [[You've still got her key. It's on your ring, with the others.

You took it off, this morning. You put it down on the table, and looked at the ring. You put it back.]],
		[[There's a woman moved in across from you. She's got a cat, and a bad knee. She asked you what you did.

"Oh, I'm next door," you said.]],
		[[It's a Sunday. You've done a bit of ham.

Xian's been odd all day. It's started to say something four times. It's looking at its plate. "I ought to tell you," it says; and you say, "It wants using." You say it before you've thought. You cut it another slice. You see its shoulders come down. "It is very good ham," says Xian. You put your hand on the top of its hat, going by, just for as long as it takes. You don't know what it's done. You expect that it had its reasons.]] },
	mf_yd_end = { [[You've had a cup of tea. You sat on your step with it, and you didn't do anything else.

You looked at the clock after. It had been a quarter of an hour. You'd got the whole of it. You could have said what was in every bit.]],
		[[There's a face on your wall, in chalk. It's not very good. It's somebody with their sleeves rolled up.

You did it last night, before you lost the light. You think that you've got the nose.]],
		[["I have been wondering," says Xian, "how long you are here for."

It's got its watch out. You tell it that you don't know, nobody does. It might be fifty years. It writes it down. You can see it doing the sum. "That is about an afternoon," says Xian, "where I am." It puts the lid on its pen. It's got such a careful face on. It moves its chair over, till it's right up next to yours. "I shall not go and see to the lamps, then," it says. "They will keep."]] },
	mf_ye_end = { [[You wrote a list. It was only for the shop. *Dear,* you'd put.

You looked at it. You put, *flour.*]],
		[[There's a real one come. It's from Vesh. It's got mud on it. It's four words.

*Yezi wants her glove.*]],
		[[There's a letter on the mat. It's from Xian. It lives upstairs.

*I am well,* it says. *It is raining here. I have got a goose.* You go up, and you knock. It's sitting on the bed, with its knees together, and there isn't a goose. "I thought that it was how one did it," says Xian. You sit down. You can hear the rain on that roof, the both of you, it's the same rain. "How are you?" you say. It's quiet for such a time. "I do not know," says Xian. "Nobody has asked me in person."]] },
}

M.add = {
	{ "mn_sg_1", { "\"There's one who came back. Has nobody ever asked her?\"", "It's Yulan that you're thinking of. She'd gone up at twenty-two, and she'd come down at eighty, and it was a month. She'd had some soup; and she'd gone off down that road, to the west, thirty years ago, and they'd let her. \"We don't know where she went,\" says Halden. \"I could find out,\" says Vesh. She's not looking at the trees any more. She's looking at the ground, back the way that you've come; and you see her nose twitch.", "mf_ya_1", 4, { insight = 6, flag = "mf_y_west" } }, "stone_left" },
}

M.late = {
	{ "mf_ya_1", "sir_not_ready", "\"She'd know what it was like,\" says Halden.", "\"You were lucky, Jian,\" she'd told him. You'd said to him that it had meant that he wasn't ready. You can see him have another look at that, from the back." },
	{ "mf_ya_1", "sir_not_unhappy", "\"She'd know what it was like,\" says Halden.", "\"She was not unhappy,\" you'd told him, \"and that means something.\" It had been a comfort to him. It hadn't come to either of you that you could go and ask her what." },
	{ "mf_ya_2", "rd_asked_riv", "She's in the best mood that you've ever seen.", "You'd asked her what she was tracking, on the first day out, and all that you'd got was \"M'not asleep.\" She hasn't stopped talking for eleven miles." },
	{ "mf_ya_3", "sslr_warden_wanted_help", "\"And then what?\"", "Something heavy, that he couldn't put down. \"It wanted help,\" you'd said to an old man in a shop, back there. You hadn't thought that somebody might simply have got up, and gone round to the other side, and taken hold." },
	{ "mf_ya_4", "slm_noted_missing", "Nobody can think where to put their hands.", "There'd been an umbrella in a corner, behind some stools, that somebody had been going to come back for. You'd put it where they would find it. You'd never thought about there being another end to that." },
	{ "mf_ya_5", "rc_honest_unsure", "It's so quiet that you can hear Yezi not breathing.", "\"I've got my own reasons,\" you'd told the others, once, over a fire. \"I'm still sorting them out.\" And nobody'd asked you again. You'd thought that it was only good manners. You see now how you could go eleven years on it." },
	{ "mf_ya_6", "rc_told_partial", "You've got the letter.", "\"There's a hole in the middle of that,\" Yezi had told you, when you'd said that you'd been sent, and hadn't said by what. She'd said that hers had got one too. She's looking at those eight bits as you'd look at your own front door." },
	{ "mf_yc_1", "sik_thanked_staying", "You go over for your dinner on a Sunday.", "\"Thank you for staying,\" you'd said to a man with a cloth in his hand. \"It matters.\" You'd thought, when you said it, that you were talking about him." },
	{ "mf_yd_1", "sdg_declined", "And there's Jian.", "There's Dao, with the mule. You'd told her once that you'd sooner not bring a civilian. She looks at the hat, and the stick. She looks at you. She never says a word; she only gets down, and makes a step out of her two hands." },
	{ "mf_ye_1", "rd_asked_bai", "You say that it makes her mother happy.", "\"It's old, and it's cold, and there's a waiting list,\" she'd told you about home, on the very first day. It was the most that she'd said. You'd thought that it was a joke. You see now that she'd been telling you the truth, to see if she could." },
}

M.join = {}
M.turn = {}
return M
