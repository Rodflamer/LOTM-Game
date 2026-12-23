-- XianPastR (part 76): what the road says when you come back. Read by XianPast
local M = {}
-- ═════════════════════════════════════ on the road: { key, title, text, choices = { title, what comes of it, karma }, lead back }
M.ROAD = {
friend = {
	{ "dog", "The Dog at the Milestone", [[There's a dog sitting at the milestone. It's brown, and it looks like something that's been left out.

It sees you. It gets up. Its whole back half starts to go, and then its front half does; and it comes down the road to you, sideways, making a noise like a gate, and falls over your feet.

"Well, I'm blowed," says somebody. There's a man on a wall, with a sandwich. "It's been there since the spring. It won't come in for anyone. I've had it out there bacon." He's staring at you. "Is it yours?"

You've never seen it in your life. You look at that dog, and it looks at you. It isn't in any doubt at all.

"I think I must be its," you say.]], {
		{ "Give it a name", "You say the first thing that comes to you. It barks, once, very pleased, as if you'd finally got there. It goes home with the man on the wall; but it walks you to the end of the parish first.", 2 },
		{ "Ask the man to look after it", "\"I'll have to, won't I?\" he says. \"I've told it all my troubles.\" It goes with him quite happily now. It only wanted to see that you'd come.", 2 } } },
	{ "seat", "Table for One More", [[It's an ordinary sort of cookshop, and it's packed. There are people sitting on the coal box. But there's a chair by the stove, and nobody's in that.

You ask the woman if it's taken.

"Yes," she says; and then she stops, with four plates up her arm. She looks at the chair, and she looks at you. "I always keep it," she says. "I turned a judge off that chair. I couldn't tell you who for." She's got quite red. "Well, sit down, sit down, you're letting the soup get cold."

There's a bowl there already. It's just how you like it, and it's got too much pepper in. You've never told anybody that you like too much pepper.

She won't take your money. She's really annoyed that you asked.]], {
		{ "Wash up for her", "You do the lot. She comes to see how you're getting on, and leans in the door, and tells you about her sister. When you go she turns the chair up on the table. She says that that's that, then.", 3 },
		{ "Eat every bit, and say so", "You run your bread round the bowl. \"There,\" says the woman, to nobody, as if she had been having an argument about it for years.", 1 } } },
	{ "bridge", "No Charge", [[There's a toll on the bridge, and there's a boy to take it. He's about nine. He's got a big hat, and a stick, and a list.

"It's two coppers, and one for the donkey," he says.

"I haven't got a donkey."

He looks behind you, in case. Then he goes down the list with the end of his stick, moving his lips. He goes down the whole of it, and he turns it over. There's something on the back; it's very old, that ink, it's gone brown. He holds it up beside your face and shuts one eye.

"It says you're paid for," he says.

"Who paid it?"

"It doesn't say. It says, and all who come with them, and mind the third plank." He's folding it up. He looks as if he's just remembered that he's nine. "What did you do?" he says.]], {
		{ "\"I can't remember. It must have been nice.\"", "He thinks that that's a rotten answer. He walks you over all the same, and he shows you the third plank. It's been mended so many times that it's the best one on the bridge.", 2 },
		{ "Pay him anyway, for the donkey", "He bites it. He writes DONKEY on his list, and does a tick. You hear him telling the next people that you've got one, and that it's invisible.", 2 } } },
	{ "peace", "The Field That Was Already Dug", [[You had stopped to ask if you could sleep in the barn, and she'd said that you could, if you'd do the turnips.

So you get up at five. You've got the fork over your shoulder, and it's hardly light, and you go round by the wall; and it's done. The whole field's been turned over, and raked, right into the corners. There's nobody there. There's a robin.

You stand and look at it. The earth's still steaming.

There's a feeling that you get sometimes, when you've been carrying something along with somebody, and they've taken more than their half. You turn round quickly. There's only the hill. It's got the sun coming up behind its ears, and it's doing its best to look like a hill.]], {
		{ "\"Thank you,\" you say, to the hill", "It doesn't let on. But you have the sun on your back the whole of that day, whichever way you turn.", 3 },
		{ "Do the next field, before it can get to it", "You go at it like a mad thing. You've done nearly a third, when you look up, and it's done the other end. You meet in the middle. You're laughing, and so's the beck.", 3 } } },
},
known = {
	{ "face", "Haven't We Met?", [["Haven't we met?" says the man with the onions.

He's got you by the sleeve. He isn't being rude; it's more that he's holding his place. He's got his eyes screwed up, and his head on one side, and he's going through all of the faces he's ever had.

"Were you at Pim's wedding?" he says. "No. You've got a cousin in the salt trade." You haven't. "Don't tell me, don't tell me. It's something to do with a ladder."

You did hold a ladder for him. You remember it quite suddenly. He'd a hat stuck on a roof, and it was about to rain, and you were going by. It's a whole world ago. He'd said, I'll not forget it.

"I don't think so," you say. "I've got one of those faces."

"It's the ladder," says the man. "I'll be up all night, now, with that ladder."]], {
		{ "\"Did you get your hat back?\"", "His mouth comes open. You're well down the road before he shouts. You can't make out the words, but he's waving it.", 2 },
		{ "Buy an onion, and leave him to it", "He gives you two. He says he's got a feeling that he owes you one.", 1 } } },
	{ "left", "The Other Way Round", [[There's a fork in the road, and you've gone left before you know it.

You stop. You go back, and have a look at the post. There isn't any writing on it that you can read, it's all moss; there was nothing to tell you. It's only that your feet had seen it already. They'd got the whole thing arranged.

You went right, last time. You remember that now. There was a good deal of mud, and someone with a knife, and a week that you'd never want to have again; and afterwards you used to think, on bad nights, about how it was only a road. You'd only had to go left.

You stand there with one foot in each. It's a nice morning. There's a lark, on the left. There's nothing the matter with the right, that you can see.]], {
		{ "Go left, as you've always wished you had", "It's got a hill in it like the side of a house, and there's a goat. You never do find out what it saved you from. You think that's probably how it generally goes.", 1 },
		{ "Go right again, and see if you're better at it", "There's the mud. And there's someone sitting on the bank, with a knife, and he's about sixteen. He looks up. You'd not known that he was sixteen. \"Have you had anything to eat?\" you say.", 4 } } },
	{ "note", "In Your Own Writing", [[It's in a crack in the wall, where you'd put a thing if you were tired, and didn't trust your pockets. It's a tile, about the size of your hand. Somebody's scratched on it with a nail.

You'd know that writing anywhere. You never could do a proper R.

THE WELL'S ALL RIGHT, it says. DON'T LET HIM TELL YOU IT ISNT. And there's a bit under that, that's been gone over twice. REST HERE. YOU DIDN'T, AND YOU WERE SORRY.

You turn round. There's a well. And there's a man coming along from the house with his sleeves rolled up, and he's already begun to shake his head.

"I shouldn't touch that, if I was you," he says.]], {
		{ "Draw a bucket, and drink it, looking at him", "It's lovely. It's like drinking a window. \"Oh,\" says the man, crossly. \"Well. You're the first that's ever tried.\" You sit down on the wall, and you have the rest that you'd been told to.", 1 },
		{ "Add a line for the next one", "You find a nail. It takes you a good while to think of it. HE'S LONELY, you put. ASK HIM IN FOR A DRINK. And then you go and do it yourself, since you're here.", 3 } } },
	{ "song", "The Bit That's Wrong", [[They've got a song about you.

It's not very good. There are three girls singing it, round a tub, and they're treading on a carpet; it's got the right sort of thump for that. It's about somebody who came down out of the sky, with bare feet, and was no use to anyone, and learned. There are eleven verses. You've sat down on a step to do up your boot, and you've been doing it up for nine of them.

It isn't how it went. They've got you a foot taller. They've got you a white horse, and you never had a horse. You were sick on the only one that you were ever put on.

"You've got a funny look," says the biggest girl. "Don't you like it?"

"There's a bit that's wrong," you say.

"It's my gran's," says the girl. "She had it from hers. So it can't be."]], {
		{ "Ask what happens at the end", "They all stop treading, and look at one another. \"It hasn't got one,\" says the smallest. \"You just go round again, until the carpet's done.\"", 1 },
		{ "Teach them a verse about being sick on a horse", "They like that much better than the others. By the time you've got to the corner they've put it in twice.", 2 } } },
},
hate = {
	{ "bolt", "The Second Bolt", [[It's getting dark, and it's wet, and you've knocked.

There's a light, in there. There's somebody moving about, and a smell of something with barley in it. Then it goes quiet. There's a scrape, right down by your knees. That's the one bolt. There's another, up at the top.

"We're full," says a woman's voice.

"I only want the barn."

"I'm sorry," says the woman. She does sound it. She's got her mouth right up against the wood. "I've never sent a soul away from here, I don't know what's the matter with me, I've got all my hair standing up. I'm sure that you're very nice." You can hear a hammer being picked up. "Please go away," she says.

You did come to this house once. You remember the door. You remember what it looked like from the inside.]], {
		{ "Go and sleep in the ditch", "You lie there, in the wet, a good long way off, where she'll be able to see from the window that you've gone. In the morning there's a bowl on the wall. It's got a plate over it. She must have run.", 6 },
		{ "\"I'm different now,\" you tell the door", "It's a while before she says anything. \"I expect that you are,\" says the woman. \"I expect it's me.\" She doesn't open it.", 2 },
		{ "Break it down. Again", "It goes easier than you'd remembered. They're under the table. You eat the barley. Nobody says a single word to you, and it's got no taste.", -10 } } },
	{ "child", "She Knew Right Away", [[There's a baby on a woman's shoulder, in front of you in the queue, and it's looking at you.

They do. You pull a face. You've always been rather good at that.

It doesn't laugh. It goes on looking. Then its whole face comes slowly undone, and it takes in a breath, and it goes on taking it in; and you see the mother stop, and half turn round, and start to jog it up and down before there's been a sound.

It isn't an ordinary sort of a cry. They all look round. There's a man puts down his basket. They look at the baby, and they look where the baby's looking.

"She's tired," the mother says. "She's never like this." She's smiling at you. She's gone the most dreadful colour. "It's not you."]], {
		{ "Give up your place, and go", "You're round the corner before it stops. It does stop. You stand there with your back against the wall, listening to it have hiccups.", 5 },
		{ "Get down where she can see you, and wait", "It takes you most of an hour, sitting on the wet floor, with your hands open. She gets quieter. She doesn't forgive you or anything. She only gets tired, and in the end she throws you a crust.", 6 },
		{ "Stare back until she stops", "She stops. So does everybody else. They serve you first. It's all of it put into the bag very fast.", -7 } } },
	{ "grave", "Somebody Who Hasn't Died", [[There's a man digging, by the side of the road, under a thorn. He's old, and he's down to his waist. You ask if he'd like a hand.

"I'd be glad of it," he says. So you take a turn. It's good soil. You go down another foot, and you ask him who it's for.

"Now, that's a thing," he says. He's sitting on the edge with his legs hanging. "I dreamed that there was somebody coming along who'd kill me. I've had it every night since I was a lad. I got so I knew their boots. So I thought that I'd better have it ready, not to be a bother to my daughter." He has a drink of his water. "It's a comfort, in a way, to have it done."

He's got a nice face. You remember it. You're standing in the hole, up to your chest; and he's leaned over to pass you down the bottle, and he sees your boots.]], {
		{ "Climb out, and fill it in", "It takes you until dark. He sits there with the bottle in his lap and doesn't take his eyes off you. When it's flat you stamp on it. \"Well,\" he says. \"What am I going to do now?\" He starts to laugh. \"I haven't planned anything!\"", 10 },
		{ "Take off your boots, and give them to him", "He turns them over. He looks inside. \"They're just boots,\" he says; and he cries, then, a bit. You do forty miles in your socks. You've never had such blisters.", 8 },
		{ "\"It was a good grave,\" you say", "You didn't have to do that. He'd got it all ready; and he looked almost relieved. It fits him to the inch.", -14 } } },
	{ "list", "Forty-One Pebbles", [[The path goes across the top of the moor, and there's a pile of stones.

It's only pebbles. People have put them there one at a time, you can see that. There's a woman putting one down now. She's got her shopping with her.

"What's it for?" you ask.

"Do you know, I don't know?" she says. "We've always done it. You bring one up when you can't sleep. It's for the ones who..." She's got her hand up, and it goes round, looking for it. "There was something came through here," says the woman. "It'd have been before my time. It's before anybody's. There's forty-one of them. If one rolls off, you get a sort of a feeling, and you come up and put it back."

You count them, when she's gone. You find that you know the number without. You get as far as nineteen, and you find that you know the order.]], {
		{ "Say the names", "You've got nearly all of them. There are six that you never asked. You stay there until you've thought of something to call the six. It's gone midnight, and nobody in the village has any trouble sleeping.", 10 },
		{ "Carry one up from the beck", "It's a good round one. You don't know if you're allowed. You put it a bit to one side, and in the morning someone's been, and moved it in with the others.", 7 },
		{ "Kick it over", "They go a long way, downhill, in the dark. You can hear doors opening, all along the bottom, one after another. They've all had a feeling.", -10 } } },
},
fear = {
	{ "lane", "The Mud Has Gone", [[It rained all night. You'd heard it. You've got your trousers tucked in, and you come out of the door, and the lane's dry.

It's only the lane. It's a strip about as wide as you are, and it goes off between the hedges as clean as a hall floor; and on both sides of that there's mud up to the axles, and a cart in it, and three men with their shoulders to the wheel. They've stopped. They're all looking at your boots.

You step to the left. There's a sort of a gulp, and it's dry on the left.

"Morning," says the oldest of the men. He's got hold of his hat with both hands. A pear comes off a tree over your head, and it slows down, and it settles on the wall next to you, with the stalk turned so that you'll be able to get hold of it.

You can hear it breathing. It's under the hedge. It's in everything.]], {
		{ "Get into the mud, and push", "It tries to dry up under you, and you say \"No,\" and it stops at once, appalled. So you all get filthy. The cart comes out with a noise like a kiss. One of the men forgets himself and slaps you on the back.", 6 },
		{ "\"Do theirs as well,\" you tell the road", "You've hardly said it. The whole lane goes dry, with a crack, right to the horizon. There are fish in one of the ditches, looking very put out. \"Not the ditches,\" you say.", 4 },
		{ "Take the pear, and walk on", "It's perfect. They're all going to be. You find that you'd have liked there to be a maggot.", -3 } } },
	{ "offer", "It Has Something in Its Hand", [[You wake up in the night, because it's stopped raining on you, and there's a hill sitting at the end of your blanket.

It wasn't there when you lay down. It's only a small one. It's got a few sheep on. It must have come a long way, and very softly, and it's got itself down as low as a hill can get.

Nothing talks. It isn't like that. It's more that you know what it's come for, as you do with a dog that's been at the chickens. It has got its eyes shut. It's thought about it, and thought about it, and there's only you who can say if it's all right to go on being here in the morning.

It would like to know what you want. You can have anything. It's brought you the sheep.]], {
		{ "\"I don't want anything. Go home.\"", "It doesn't move for so long that you think you've got it wrong. Then there's a creak. It goes off backwards, bowing, and it forgets one of the sheep, and has to come back for it.", 5 },
		{ "Lean on it, and go back to sleep", "It goes as stiff as a board. You're just dropping off when you feel it let go, an inch at a time. It's quite soft, really. When you wake up it's got its grass round you.", 7 },
		{ "\"I'll think about it.\"", "It's gone by the morning. There's a groove, all the way across three fields, where it had tried not to make any noise.", -6 } } },
	{ "wolf", "Good Wolf", [[There are seven of them, and they've got between you and the road.

You put your bag down. You're quite glad, if you're honest. It's been weeks, and nothing's so much as growled at you; you've been bowed to by a bull. You roll up your sleeves.

The big one comes forward. She's got a scar all down her nose. She puts back her lips, and you see all of her teeth. And she sits. She does it slowly, with her hind legs shaking. She lifts one paw up off the ground, and holds it there, and looks at you out of the side of her eyes to see whether that's right.

The others are lying on their backs.

Somebody told them to do that. She's never sat for anybody in her life. She's got four cubs in the bracken, and you can see them, all in a row, with their paws up.]], {
		{ "Growl at her", "She's so shocked that she growls back. You both stop. Then she does it again, a proper one, from right down in her boots; and you back off, with your hands up, the whole way to the road. She walks home like a queen.", 7 },
		{ "Shake it, and thank her, and go quickly", "It's heavy, and it's hot, and it isn't meant for that. You walk fast. You don't want her to see your face.", 4 },
		{ "\"Roll over.\"", "She does. You wish you hadn't.", -7 } } },
	{ "argue", "Somebody Says No", [["No," says the old woman. "It's fourpence."

You'd held out threepence. You weren't even arguing. It was all that you had in that hand.

The whole market has gone quiet. The wind's dropped. There's an awning that had been flapping, and it's stopped in the middle of a flap. You can feel it, going out from under your feet, all along the street, and off over the hills to the sea. It's the entire world with its hand over its eyes. She doesn't know, it's saying. She's old. She's a bit deaf. Please.

"It's a good cabbage," says the old woman. She's got a chin like a boot. She's looking straight at you, and there's nobody done that since you can't think when. "Fourpence. I've got rent to pay the same as everybody. What are you grinning at?"]], {
		{ "Haggle with her", "You go at it for a quarter of an hour. She calls you a thief. You call it a sprout. You get it down to threepence halfpenny, and you've got tears running down your face. Behind you, very carefully, the awning finishes its flap.", 8 },
		{ "Give her a gold piece for it", "\"I can't change that,\" she says. She's furious. You've got to go round the whole market, asking people for change, with a cabbage under your arm. They're all so frightened. She's tapping her foot.", 5 },
		{ "Let the world deal with her", "You don't say anything. You only stop smiling. There's a slate comes down off a roof, a foot from her ear. She takes the threepence. She doesn't look at you any more.", -9 } } },
},
nv = {
	{ "never", "Never Seen You Before in My Life", [["Never seen you before in my life," says the man.

You hadn't asked him. You'd only said good morning. But he's stopped, with his barrow, and he's looking at you as you'd look at a word that you've written down, and it's come out wrong.

"I know everyone," he says. "It's a thing I've got. I could tell you who your mother was, generally, by the ears." He walks round you. "You haven't got a look of anybody," he says. "It's like you'd been left blank."

You sat with him when his wife was ill. You remember it. It was eleven nights; he'd taught you how to whittle a spoon. You've got a sort of a wish to hold out your hand and show him the scar. But it's a new hand.]], {
		{ "\"I'm lost. Can you tell me the way?\"", "He's so relieved. He knows what that is. He tells you the way to four different places; and he's halfway up the hill, when he turns round, and shouts to you to come to supper. You never told him that you like your spoons plain.", 3 },
		{ "Whittle a spoon, while he talks", "He stops talking. \"Who showed you that?\" he says. \"That's how I do it. That's how my dad did.\" You say that it was somebody very kind, and you can't seem to remember their name.", 4 } } },
	{ "slip", "It Won't Stay In", [[You've told her your name three times.

"I'm so sorry," says the girl at the ferry. "I've got it. I had it just now." She's got a pen. She's written the first letter, and then there's a blot. She looks as if she might cry. "I'm very good at names. I do two hundred a day."

You spell it. She writes that down. You both watch it. It's quite clear, on the page, for as long as you'd take to breathe in; and then it's got lighter, and it's a brown sort of a mark, and it's a page.

"Well, that's not right," says the girl.

There's a whole boat waiting. There's someone who would like to know what the holdup is. She looks at you, with her chin out, and she dips the pen.]], {
		{ "\"Put whatever you like.\"", "She thinks. She writes FRIEND OF MINE, and the time, and a seat by the rail. It stays in. You both look at it for a bit. \"That'll do, then,\" she says, and stamps it.", 4 },
		{ "Hold the pen with her, and do it again", "You press so hard that it goes through to the table. The ink fades. The dent doesn't. She runs her thumb along it. \"I can read that,\" says the girl.", 3 } } },
	{ "shadow", "Late", [["Your shadow's late," says the boy.

You look down. You're on a white wall, in the full sun, eating a plum; and he's right. There's the plum. There's the plum's shadow, all by itself, going up and down.

You wait. You try not to look as if you're worried. It comes along in the end. It's from the wrong side, and it's out of breath, and it gets in under your feet and lies there like somebody who's slid in at the back of church.

"Does it do that a lot?" says the boy.

"I'm new," you say. "I don't think that it's used to me."

He considers it. He's got a very good shadow himself, with a hat. "Mine's called Gerald," he says.]], {
		{ "Ask if yours can play with Gerald", "They're off, all along the wall. You can hear nothing at all. It comes back when it's called, with its hair on end; and it keeps up with you, after that, pretty well.", 3 },
		{ "Give it a minute to get its breath", "You sit there and have another plum. You think that it's the first thing in this world that has gone to any trouble to find you.", 2 } } },
	{ "first", "The First Thing It Learns", [[It's just a stream. You've stopped to fill your bottle. You've been here for months, and there's nothing that's looked round when you came in; you've begun to walk like a guest.

You put your hand in the water, and it goes round you. It's polite. And then it stops.

It comes back. It has another go at it. It goes round each of your fingers, one at a time, and in between them, and it gets into your sleeve, like a very small child that's been given somebody's face to hold. You keep quite still. It's freezing.

It's found the burn on your thumb. You did that last night, on a pan. It's the first mark you've had. It goes over that a good many times, and you can feel it getting it by heart.]], {
		{ "Tell it your name", "It says it. It's mostly vowels, and it goes away over the stones with it. By the time that you've got to the bridge, the river's got it too.", 4 },
		{ "Stay there until it's done", "You lose the feeling in your arm. It's worth it. You go off down the bank; and a hundred yards on there's a willow, and it gets a twig out of your way.", 4 } } },
},
}
M.ON = {
	friend = { "The road's all downhill, after that. You could swear that it wasn't.", "There's a wind at your back, and it's in no hurry, and it carries your bag a bit.", "Somebody has been along here before you and moved the stones.", "You go on. Whichever bed you ask for, that week, it's been aired." },
	known = { "You go on. You keep thinking that you're about to remember the next bend, and then there it is.", "The road goes on, as they do. Your feet know a good deal more about it than you.", "You're a mile along before it stops feeling like the day before yesterday.", "You hum it, all that day. You've got the tune wrong." },
	hate = { "You go on. There's nobody on the road. There's a good deal of dust, where they've been.", "Dogs go in, as you come by. It's a quiet sort of a walk.", "It's a long road, with a hedge on each side, and the birds stop just ahead of you, all the way.", "You go on. You sleep out, mostly. It's easier for everybody." },
	fear = { "The milestones have been moved closer together. You pretend that you haven't seen.", "You go on. It isn't uphill. It's never uphill any more.", "The road rolls itself out in front of you, and you say thank you, and you hear it jump.", "It's a lovely day. It has been a lovely day for weeks. You ask if it could possibly rain a bit, on somebody's beans." },
	nv = { "You go on. Nobody looks round. There's a kind of rest in that, if you don't think about it.", "The road doesn't know you. You introduce yourself, a mile at a time.", "You go on, with your shadow a step behind you, trying to keep up.", "It's a new road. They're all new roads. You find that you're walking more softly." },
}

return M
