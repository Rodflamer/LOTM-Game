-- XianMain6 (v28 part 94): words for XianMains. The shadow that got away and did rather well for itself, told to its end, and new chapters for Act 20. The shape is explained at the top of XianMain1.
local M = {}
M.arc = { mn_sh = "The Shadow Peddler" }

M.ch = {
{ "mn_sh_1", "A Hundred Knots", "town_market", [[It's the string that goes.

It's good string, but it's old, and there's been a lot of leaning on it. There's a twang. You're both in the street by then, you and the peddler, with your hands on the same side of the cart; and you look at each other.

"Oh, no," says the peddler.

And they're out. They come over the tailboard like a tub of ink going over. They go up the walls. They go flat along the gutter, and in at the letter-boxes, magistrates and bakers and brides; there's a fat one that gets stuck at the corner, and has to go round it a leg at a time. It doesn't make any noise. There's a hundred people running away, and you can hear a tap dripping.

If there's been anybody's shadow at your heels this last while, it wasn't yours. It salutes, and it goes too.

Yours is at the bottom. You'd know it anywhere. He's had it folded in four, with a label. It sits up on the boards, and it looks at its hands; and it gets down, quite slowly, on the far side from you. It smooths itself out.

"Here," you say. "It's me."

It turns its head. You've never seen it do that by itself. You don't know how you can tell that something with no face is giving you a look.

Then it walks off up Tanner Street with its hands in its pockets. It isn't running. You haven't got any pockets in that coat.

The peddler's sat down on the kerb. He's stopped smiling. You'd thought that it was how his face went, and it's not; it's an ordinary face, and it's about to cry.

"That's three hundred years," he says.]],
	{ { "Run after yours", "You're very quick. You get to the top of Tanner Street before it does; and it's stopped, to let you go by, as you would for somebody with a ferry to catch. Then it turns off down an alley that's all dark, and there's nothing there to get hold of.", "mn_sh_2", 1, { insight = 3 } },
	{ "Sit down on the kerb next to him", "It's cold. You've got nothing to say to him, and you'd meant to have such a lot. By and by he passes you the string. \"You may as well have it,\" he says. \"It's the only thing that I ever paid full price for.\"", "mn_sh_2", 5, { insight = 3, flag = "sh_kerb" } },
	{ "Tell him that it serves him right", "\"Yes,\" says the peddler. \"I dare say. It isn't me that it'll happen to, though.\" And he won't tell you what he means until it's light.", "mn_sh_2", -1, { insight = 3 } } } },

{ "mn_sh_2", "Stock-Taking", "town_market", [[His name's Ambrose Thrupp. It's painted on the tailboard, under the dirt. AMBROSE THRUPP, SHADES BOUGHT AND SOLD, and there's a place after it where it used to say AND SON.

"They'll keep for a month," says Mr Thrupp. "It's from one dark of the moon to the next. It's all right if they're folded, and it's all right if they've got somebody. But you let one go about on its own, and it starts to forget whose it was. It gets thin. You'll see it on a wall, and you'll think that it wants dusting." He's got his book open on his knee. "And then there's a night with no moon, and it goes out."

"And the people?" you say.

"Oh, they don't die of it," says Mr Thrupp. "I wouldn't have been in it if they died of it." He looks at the book. "They just don't leave a mark. You'll have found that. You go in at a shop, and they serve the man behind you. You could be ever so good to somebody, and they'll say, 'Who was that?' It's not so bad when you're used to it. And as long as it's in my cart, I could always sell it you back. I did, once. It was a Mrs Gammon."

There's a list. It's a hundred names, in small neat writing. He's put in what they were like. *Baker, floury. Bride, one wear. Boy, about nine, always up a tree.*

"I looked after them," he says. "I aired them on Sundays."

It's getting light. It comes in down the street, low and yellow, and everything's got its shadow lying out beside it, the pump, and the bollards, and a cat. There's you and him. There isn't so much as a smudge.

"It's a big town," says Mr Thrupp. He's got out his tape-measure. He doesn't seem to know what to do with it. "I'm not a young man."]],
	{ { "\"Give me half the list\"", "He tears it down the middle, along the fold. It takes him three goes. \"You'll want to look at walls,\" says Mr Thrupp. \"They'll be doing whatever it was that they'd wanted to. They've had ever such a long time to think.\"", "mn_sh_3", 5, { insight = 3 } },
	{ "\"We'll do it together. You know their names\"", "\"I know their sizes,\" says Mr Thrupp. But he gets up. He sets off down the sunny side with you, out of habit, a little to the left, as one does to leave room for two more.", "mn_sh_3", 6, { insight = 3, flag = "sh_thrupp" } },
	{ "\"What happened to the son?\"", "He shuts the book. \"He didn't know me,\" says Mr Thrupp. \"I went in, just the once. It's a long time ago. I bought a hat off him.\" He's got it on. You'd wondered about that hat.", "mn_sh_3", 3, { insight = 5, flag = "sh_thrupp" } } } },

{ "mn_sh_3", "Dancer, Very Fine", "town", [[You find the first one on somebody's washing.

It's a yard, with a line across it, and there's one big sheet; and the sun's behind it, and there's a girl dancing. There isn't any girl. It's all on the sheet. She goes up on her toes. She goes round, with her arms out, and leans, right over, further than anybody could; you put your hand to your mouth. And she's caught it. She was never going to fall. She only wanted you to think so.

There are nine children on the wall, and a constable, and they're none of them breathing.

"That's mine," says somebody.

She's got a mop. She's seventy or so, and she's come out to see why it's gone quiet. Her name's Dorcas Winnow, and she does the steps, here, and the stairs.

"I sold it when I was nineteen," says Dorcas. "I'd a big night coming. He said that I'd have such luck, I'd never put a foot wrong; and I never did. Not once. I could've done it on the edge of a plate." She's watching. "I did one season. They all clapped. They used to look at their programmes, though. I couldn't make it out. I'd got everything right." There's a drip off the mop. "It's because I couldn't fall. You can't dance it if you can't fall. It's only going from here to there."

On the sheet she's come to the end. She's standing with one hand held out, a little to the side, as you would if you had a partner and they'd not come on.

"I've got a bad hip," says Dorcas Winnow, to nobody.]],
	{ { "Take the mop", "She gives it to you without looking. She goes across that yard in her slippers. She puts up her hand, to the sheet, and there's another one comes to meet it; and then there's just an old woman, with a long thin shadow at her heels, and she wobbles. \"Oh!\" says Dorcas. You've never seen anybody so pleased.", "mn_sh_4", 6, { insight = 5, flag = "sh_dorcas" } },
	{ "Tell her that it'll go out, if she doesn't", "\"Well, I can't have that,\" says Dorcas. She's not cross with it. She's cross with you. She holds up a corner of her apron, as if it were a hen; and the girl on the sheet picks up her skirts and hops in.", "mn_sh_4", 4, { insight = 3, flag = "sh_dorcas" } },
	{ "Get hold of the sheet by the corners, quick, and fold", "You've got it. It's in a square, under your arm, kicking. You've got nine children looking at you, and a constable. \"She'd have come,\" says Dorcas, \"if you'd let me ask.\" She has to iron it, to get it out.", "mn_sh_4", -3, { qi = 0.1, flag = "sh_dorcas" } } } },

{ "mn_sh_4", "Soldier, One Careful Owner", "city_gate", [[You don't have to look for the General. You've only got to go where there's a gate.

It isn't much of one. It's the East Gate, and there's no wall on either side of it now; people go round, with their barrows. But it's standing there, right in the arch, in full armour, on the bricks. It's been there since that first night. It turned back a milk-cart.

"That's Wu," says Mr Thrupp. "I've sold him four times. He always comes home. He's no trouble."

You've read about General Wu. There's a song. He'd held the East Gate for a year, against six thousand; and on the last night he took down the bar himself, and he let them in. They say *as false as Wu*, in these parts. They say it to children.

"It doesn't know," says Mr Thrupp. He's keeping his voice down. "He came to me the evening before. It was raining. He didn't want luck. He didn't want anything. He said, 'I've got something to do tomorrow, and I'd rather that it didn't see.'"

There'd been a whole city inside, by then. There'd been no bread since the spring. It's in the other song, the one that they don't sing: how he'd gone out alone, first, in his shirt, and what he had asked for, and that they'd kept to it. Nobody in that city had been touched. You've just come past what became of them. They're all over the road, with barrows.

It's a long time since he died. There's nobody for it to go to.

It's seen you. It's got its hand up. Halt, it's saying, and it's ever so tired, and it's standing up so straight. *Who goes there?*]],
	{ { "Tell it what he did", "It takes you an hour. It doesn't move. When you've done it stands there, and you see it look round, at the barrows. And it goes over to the arch, where the bar would've been, and it puts both hands to it, and lifts. It steps to one side. They go through, all afternoon, right through the middle, and it salutes every one.", "mn_sh_5", 6, { insight = 5, flag = "sh_wu_told" } },
	{ "\"You're relieved. Go home\"", "It'd waited two hundred years for somebody to say it. It goes down on one knee, for a moment; you think that it's a bow, and it's only its legs. Then it's gone in under the arch, where it's cool, and you can't make out which is the General and which is just shade.", "mn_sh_5", 5, { insight = 4, flag = "sh_wu_rest" } },
	{ "Give it the password", "You haven't got one. You say \"Bread,\" as it's the first thing that comes to you. It drops its arm. You'd swear that it's laughing. It has you by the elbow, and it's marching along beside you, looking up at roofs, and it won't be told that you're not under attack.", "mn_sh_5", 3, { insight = 4, flag = "sh_wu_with" } } } },

{ "mn_sh_5", "Magistrate, Middling", "town", [[There's a queue outside the fish shop. It's nine at night, and they've got no fish.

It's the side wall that they've come for. Somebody's stood a lamp on a barrel; and there's a big shadow up there, on the whitewash, with a hat, and it's sitting. There's a man with a goose. There's a man who says that it's his goose. The shadow listens. It leans down. It holds its hands apart, about as wide as a goose, and then it brings them together, and it points: first at one, and then at the other, and at the pot.

They think it over. They go off, arm in arm.

"It's done forty since Monday," says the fishmonger. "We've had some of them going for years. It doesn't hurry you."

You'd noticed somebody at the back. He's got his collar turned up. He's the real one, Cuthbert Ferris, twenty-two years on the bench at Lower Lanyard, and he's never had a judgement sent back.

"That's what I asked him for," says the magistrate. "I said, I never want to be blamed. And I haven't been. I've done some shocking things. I sent a man down for a ladder, and it was his ladder. They said that it must've been the clerk." He's gone red, in the lamplight. "You'd think that it'd be restful. It's like shouting down a well. I got so that I did it to see."

The queue's gone down. There's only him. He comes along to the front of it, and he takes off his hat, and he stands there with it, on the wrong side; and it looks down at him from the wall. It's got his chin.

"I'd like to be done for the ladder, please," says Cuthbert Ferris.]],
	{ { "Hold the lamp steady", "It takes its time. It's never hurried anybody. It holds up a hand, with the fingers spread, and shuts it, and opens it: that's a rung for every week. He's to carry it round himself. And then it gets down off the wall, and goes and stands behind him, as you'd stand with a friend at a dentist's.", "mn_sh_6", 5, { insight = 5, flag = "sh_ferris" } },
	{ "Speak up for him", "You say that he needn't have come. It nods. It writes that down, or it moves its finger as if it did. It's still the ladder. \"Thank you,\" says the magistrate, \"but I'd sooner have the lot,\" and you've never heard a man sound so well.", "mn_sh_6", 5, { insight = 4, flag = "sh_ferris" } },
	{ "Suggest that they leave it up there and keep it", "There's a cheer. He joins in. It's the shadow that shakes its head. It shows them, on the wall, with its two hands: a big thing, and a little thing holding it up. It takes you all a while to get it. It can't be fair for him. It can only be fair with him.", "mn_sh_6", 1, { insight = 5, flag = "sh_ferris" } } } },

{ "mn_sh_6", "Somebody's Got Your Room", "town", [[There are ninety-seven ticked off. It's been three weeks. You've had the baker out of a chimney, and you've talked down the boy from the tree.

You've not had a sniff of your own. And then you go into a shop, for string, and the woman says, "Oh! You'll be the *person*."

"I'm what?" you say.

"You've got the same ears," she says. "We were only wondering if it had anybody. It's ever so well liked."

It's in Cobble Row, on the second floor. It's got the front room. Mrs Hollis lets you go up, as you're family. She's got nothing to say against it. It's quiet, she says; it wipes its feet. She'd found it that first week, against the wall in her passage, out of the wet. She'd said, "You can stop till it clears," and it had stopped, and it had done her gutters.

You stand there in the doorway.

It's a nice room. There's a lamp, and it's got a cloth on the table. It's got a plant. You've had plants. This one's alive. There's a row of cups, on hooks, and there are four; so it has people in. There's a card stuck up in the glass, that a child's done, in black crayon, and it says TO OUR FREIND, and there's a list, that somebody's written out for it. *Mon. gutters. Tues. choir. Wed. sit with Mr Osgood. Thurs. choir (extra).*

"It doesn't sing," says Mrs Hollis. "It stands at the back. It keeps them in time." She's got her arms folded. She's looking at the floor beside you, where there isn't anything. "I expect that you've been worried," she says. She doesn't sound as though she does.

It's in your size, all of it. It's just how you'd have had it. You'd always thought that you hadn't the time.]],
	{ { "Water the plant", "It doesn't need it. There's a little can, by the window, and it's been filled. You put it back exactly as it was, and then you find that you've turned the pot, so that it'll get the sun on the other side. You hope that it won't mind.", "mn_sh_7", 5, { insight = 4 } },
	{ "Ask what it says about you", "Mrs Hollis goes and straightens a cup. \"It doesn't talk,\" she says. \"But I asked it if it'd had a place before. And it went like that.\" She puts one hand down behind her, low, and she drags it.", "mn_sh_7", 3, { insight = 5, flag = "sh_drag" } },
	{ "Say that it's yours, and you'll be taking it home", "\"I'd like to see you try,\" says Mrs Hollis. She's about up to your elbow. There's somebody come out on the landing below, with a rolling-pin, and somebody else on the stair. \"Choir's at seven,\" says Mrs Hollis. \"You can go and ask it. Nicely.\"", "mn_sh_7", -2, { insight = 3 } } } },

{ "mn_sh_7", "Choir (Extra)", "temple", [[They're doing the one about the river. They're not very good.

It's at the back, on the wall, between the tall woman and the postman. It's got one hand going, down, and across, and up; and the postman's looking at it out of the corner of his eye, with the sweat running off him, and he comes in on the right beat, and you see him shut his eyes with joy.

You wait till they've done. They all say good night to it. They go past you as if you'd come about the drains.

"Hello," you say.

It's got your shoulders. It's thinner; you hadn't thought that it'd be so thin. You can see the bricks.

You'd got it all ready, about the moon, and how there's a week left. You hold up the lamp, so that it can see you. And it puts up its hands, and it tells you. It's very clear. It's had plenty of time to work out how to say it.

It shows you somebody walking, and there's something flat, being pulled along after. It goes over the stones. It goes through the puddles. It goes down some stairs on its back, bump, bump, bump. It does you eating; and there it is on the floor. It does you standing on a mountain with your arms out, very splendid, and it does itself, falling off the edge. It isn't being cruel. It's quite a good likeness.

It shows you a finger, and it's counting. *One. Two.* It's all the years that you've been alive. And it puts its hand up to its eyes, like that, and it looks for somebody. It looks and looks; and there's only the back of a head.

*You never turned round,* it's saying. *I don't think that you ever once turned round.*

And then it did what you'd have done. It got its coat.]],
	{ { "\"I didn't know that there was anybody there\"", "It thinks about that. It's fair, you'll say that for it. It nods. And it holds up a finger, not unkindly: *Well. You do now.* It blows out the lamp, and that's the end of the interview.", "mn_sh_8", 4, { insight = 5, flag = "sh_know" } },
	{ "Tell it that it'll go out, if it stays", "It knows. It holds its arm against the light, and you both have a look through it. It shrugs. It's a shrug that you know from the inside. *I'd sooner have had the month,* it says.", "mn_sh_8", 3, { insight = 5 } },
	{ "\"You're my shadow. Come here\"", "It's an old word, that one. It's got a pull in it. You see it slide a yard towards you, along the bricks, with its heels dug in. It's got one hand on a bench. You let go first. You find that you've got to sit down; and when you look up, it isn't there.", "mn_sh_8", -5, { qi = 0.1, insight = 3, flag = "sh_order" } } } },

{ "mn_sh_8", "At the Bottom of the Cart", "town_market", [["That's ninety-nine, then," says Mr Thrupp, "with yours."

"There's a hundred on the list," you say.

You've got the cart up on its side. You're giving it a scrub, for something to do. He's been saying for days that it didn't want doing. And you see that there's a board, in the bottom, that isn't nailed down.

"I shouldn't," says Mr Thrupp.

It's down there, in the dust. It never got out with the others. It's folded up very small, and it's been put in face down; and the label's gone brown. *Man*, it says. *Ordinary. Not for sale.*

"I was the first one," he says, in the end. "I'd a boy who was ill. There was a man came round with a cart. I'd have given him my two legs. And the boy was up by the Friday, and he looked at me, and he said, 'Mum, who's that man?'" He's got his hat in his hands. "You can have it back, you see, if you bring him a hundred. So I did that. I was very good at it. It only took me about forty years. I got to the hundredth, and he took off his apron, and gave me the reins, and I'd got it here in my hand."

"You never put it on," you say.

"He'd got grandchildren by then," says Mr Thrupp. "What'd I say to them? And I'd done a hundred people. I'd done a boy of nine. I thought, it knows me. It's known me since I was born, and it was a decent sort of shadow; and I'd have to stand there, and have it look." He gives the hat a turn. "So I thought, I'll just keep going till I'm ready."

He can't have been ready for two hundred and sixty years.

It's so thin, the creases have gone right through. It's lying there on your hands. It doesn't weigh as much as a leaf.]],
	{ { "Unfold it for him", "It comes out a bit at a time. You're ever so careful at the corners. It's a small man in a hat; it had been a different hat. It doesn't look at him. It gets up, and it's stiff, and it goes round behind, and it takes hold of his coat, down at the hem, like a child in a crowd. He doesn't make any noise at all.", "mn_sh_9", 7, { insight = 5, flag = "sh_ambrose" } },
	{ "Put it in his hands, and go for a walk", "You walk about. You look at some cheese. When you come back he's on the step in the sun, and there are two of him. \"It isn't pleased,\" says Mr Thrupp. He's wiping his eyes. \"It's not a bit pleased. It's stopping, though. It says that somebody's got to keep an eye on me.\"", "mn_sh_9", 6, { insight = 4, flag = "sh_ambrose" } },
	{ "\"How would you ask it, if you did?\"", "It's not for him that you're asking. He knows that. \"I'd not ask it for anything,\" says Mr Thrupp slowly. \"I'd want to know how it had been.\" And he hears himself say it. He holds out his hand for it before he's got time to think.", "mn_sh_9", 6, { insight = 6, flag = "sh_ambrose" } } } },

{ "mn_sh_9", "Behind", "town", [[You're outside in Cobble Row at six in the morning, flat on your back on the pavement.

It comes out. It's got a scarf on. It nearly goes over you.

"Good morning," you say. "I thought I'd have a go."

It looks up the street, and down it. It steps across you, and it goes off, quite fast; and you've got to scramble. You hadn't thought about that. You don't know where it's going, and nobody tells you. It turns left, and you've gone on. You keep just behind, on the side away from the sun, and you do what it does.

It does gutters. So you do gutters, a foot lower down, where it's all coming out. It stops to have a word with the postman, and you stand there. They're having a good talk. There's nothing for you to look at but his knees. It goes in at a door, and you get the door.

It goes over a puddle. You go through. You've got to; you see that, once you're down there.

By dinner-time your neck hurts. By three you've noticed something. It's that you can tell. It'll be a moment before it does it. There's a sort of lean. You've got so that you know when it's sad, from the backs of its legs; and you hadn't known that you could know that about anybody. It goes up to sit with Mr Osgood, who's ninety and can't see, and it holds his hand. You sit on the floor. You can't think what it is that you're so happy about.

At the end of the day it comes out on the step. It's got the light behind it. It's hardly there.

It stops. You'd put money on what it's going to do, by now, you've got so good at it, and you're wrong.

It turns round.]],
	{ { "Look back at it", "It's a good long time. There's nobody ever looked at you like that; you'd never have let them. It puts down a hand, and it gets you up off the ground. It dusts your knees. *You're not very good at it,* it says. But it says it twice, and the second time it's laughing.", "mn_sh_10", 6, { insight = 6, flag = "sh_behind" } },
	{ "Say how sorry you are about the stairs", "It has to think which stairs. There'd been such a lot. It starts to count them for you, on its fingers, and it gets on to the other hand; and then it stops, and it waves the lot of them away. *And the puddles,* it says. \"And the puddles,\" you say.", "mn_sh_10", 6, { insight = 5, flag = "sh_behind" } },
	{ "Ask if you can do tomorrow as well", "It wasn't expecting that. It looks at you, and it looks up over the roofs, at where the moon isn't. There's one more day in it. It holds up a finger. *One,* it says. *And you can bring a cloth for the gutters.*", "mn_sh_10", 5, { insight = 5, flag = "sh_behind" } } } },

{ "mn_sh_10", "No Moon", "town_market", [[It gets dark at six, and it goes on getting dark.

There's a wind off the river. All along the market they're putting up the shutters. You're under the clock with a lamp, and Mr Thrupp's got the other one, and there's a crowd of shadows on the wall of the corn exchange, all pressed together, with nobody in front of them. There are nine. They're the ones whose people are dead, or gone abroad, or wouldn't come to the door. There's a bride. There's the boy from the tree.

Yours has come along to hold his hand.

"It's when the lamps go," says Mr Thrupp. "They want something to be a shadow *of*, or else they want a light. It's got to last till sun-up. I've two pints of oil."

It blows. His lamp goes over. There's a great bite out of the wall, all at once, where there'd been a baker; and he's back, but he's so faint.

You put your coat round yours. You've got your back to the wind. You've got more Qi in you than the whole of this town, and you could light up like a bonfire; and it's no good, you've tried it. It comes from all sides. There isn't a shadow in it anywhere.

"It's got to be a small light," says Mr Thrupp. "It's got to be from somewhere."

And there's a door goes. It's across the square. It's Dorcas Winnow, in her slippers, with a candle in a jar. She doesn't say anything. She puts it down on the ground, and stands behind it, with her long shadow out beside her; and hers puts out its arm.

There's a man coming with a lantern on the end of a ladder. There's the postman, and the whole of the choir. There's Mrs Hollis. There's a boy of about nine with a night-light, and he goes straight along to the wall, and has a look, and says, "Do you want to be mine? I've got one, but he won't mind."]],
	{ { "Hold the lamp, and don't let your hand shake", "It gets to be two o'clock, and three. You've stopped feeling your arm. Nobody's gone home. There's one bit where the wind gets up, and every light in the place lies down flat; and you hear two hundred people all breathe in. And up they come again.", "mn_sh_11", 6, { insight = 5 } },
	{ "Get them singing", "They do the one about the river. Yours keeps time. It's only got the one hand that you can see, by then. They do it nineteen times, and about four in the morning, for no reason that anybody could tell you, they get it right.", "mn_sh_11", 6, { insight = 4, flag = "sh_choir" } },
	{ "Go and knock on every door that didn't open", "You do the whole town, at a run. You're not polite. There's a man on Fish Hill who'd said that he'd never sold anything in his life; and he comes out, in a nightshirt, with a lamp, and he's crying before he's got to the corner. \"There you are,\" he's saying. \"There you are.\" The baker comes off the wall at him like a dog.", "mn_sh_11", 5, { insight = 4, flag = "sh_knock" } } } },

{ "mn_sh_11", "Terms", "town_market", [[It's nearly morning. There's a grey bit over the corn exchange.

They've all got somebody. The boy's got two, and he's gone home to show them. The bride went off with a man who sweeps the ferry; he'd said that he'd never had one that dressed. There's a lot of wax about. There's just the one lamp left, and it's yours, and there's the two of you. It's on the wall, and you're on an upturned crate.

It's not going to last. You can both see that. When the sun comes up there's got to be somebody standing in front of it.

"I'm not going to say that you've got to," you say.

It waits.

You find that you don't know how it goes. You've talked your way past a good many doors, and one or two of them had teeth. You've never in your life had to ask yourself for anything, and be told no.

"I didn't sell you for much," you say. "It was a stupid thing to do. I didn't think that you were worth anything; I thought that I'd got something for nothing." You're looking at your boots. "You've got a plant," you say. "I didn't know that I'd be any good at a plant. You've got a Thursday. I'd been thinking that I was somebody who hadn't got the time to be liked; and it turns out that I was, I was just doing it with my back turned."

It's sat down. It's sat down on the shadow of the crate, next to you, with its elbows on its knees. You've both got your elbows on your knees.

There's a pink bit. You can see right through its hand.

*Well?* it says.]],
	{ { "\"We could take it in turns, who goes in front\"", "It puts its head on one side. It holds up three fingers. *And I keep the Thursdays. And you look where you're going, on stairs.* It spits in its hand. You'd forgotten that you did that. You shake on it, and the sun comes up, and there's somebody leaning on your heels, all the way across the square to the pump.", "mn_sh_12", 7, { insight = 6, flag = "sh_turns" } },
	{ "\"You needn't come. I'd just like you to have the light\"", "You stand up. You get in front of the sun, and you hold still. That's all. It can use you for as long as it likes, and go when it wants. It's a good while before it moves. It gets up, and it comes and tries it, first one foot, and then the other. You don't look down. You're not going to frighten it.", "mn_sh_12", 8, { insight = 6, flag = "sh_free" } },
	{ "\"I've missed you\"", "You hadn't known it till it was out. It's gone very still. And there's an arm comes round you, on the wall, and there's nothing there that you can feel, and it's the only part of you that isn't cold.", "mn_sh_12", 7, { insight = 6, flag = "sh_missed" } } } },

{ "mn_sh_12", "Closing Down", "town_market", [["There's the cart," says Mr Thrupp.

You're having breakfast off the tailboard. It's Dorcas's bacon. Your shadow's having the shadow of some.

"It's not a thing that you can just leave about," he says. "Somebody'd get in. It's what it's for: there's always got to be a person holding the reins. And there's always somebody who's got a boy that's ill." He's cut his crust off, and he's looking at it. "It was waiting for me before I'd got my hand up. I've thought about it a good deal. I don't think that it's wicked. I think that it's only hungry, and it had got very good manners."

You go round it. It's a nice little cart. It's got red wheels. When you come to the front of it, the reins are lying over the rail, and they've been left just so: you'd only have to pick them up.

You notice that you've got a hand out.

There's something got hold of your ankle. You look down. It's dug its heels in, right across the cobbles, as far as the pump, and it's hanging on to you for all that it's worth.

"Thanks," you say.

"There you are," says Mr Thrupp. "I never had anybody to do that."

There's the luck, too, in a biscuit-tin under the seat. It's all the change. Everybody who'd got their shadow back has had to put it in, whatever they'd not used; and it's humming, and it's nearly full.

There's a little crowd. They'd come to see the back of it. There's a woman at the edge, whom you don't know, with a baby in a shawl, and she's not looking at the cart. She's looking at the tin. She's trying not to be.]],
	{ { "Give her the tin", "\"What do I have to give you for it?\" she says. \"Nothing,\" says Mr Thrupp, before you can. It's the hardest thing to say in his whole trade, and he says it again, to see how it sounds. You hear on the Friday that the baby's sitting up. She'd used about a spoonful. She'd passed it on next door.", "mn_sh_end", 8, { insight = 5, flag = "sh_tin" } },
	{ "Take the wheels off, and burn the rest", "It burns with a clear sort of flame, with no smoke. There's a hundred people round it in a ring; and behind every one of them, on the walls, as big as houses, there's another one, dancing about. The boy's had the wheels. He's going to make something.", "mn_sh_end", 5, { insight = 4, flag = "sh_burn" } },
	{ "Paint out the sign, and paint in another", "It takes the two of you all morning, and there's an argument about the spelling. AMBROSE THRUPP, it says. LOST PROPERTY. The cart doesn't care for it. You can hear the axle grumbling. \"You'll get used to it,\" says Mr Thrupp, and he picks up the reins, and they're only reins.", "mn_sh_end", 6, { insight = 5, flag = "sh_lost" } } } },

-- ================================================= Act 20: the first day on the hill, and the five weeks before you go
{ "mn_a20_1", "The Goat", "reliquary_terraces", [["Could you do my goat?" says somebody.

You've been out of doors for about an hour. You've sat down on a step, and shut your eyes, as you'd thought that perhaps they'd go away if they couldn't be seen looking. When you open them there's a queue.

She's at the front. She's a square sort of woman with a stick, and she's got a goat on a bit of rope. It's a white one, with a beard. It's looking at you just as they all are, only it's chewing.

"I'm Burr," she says. "She's off her food. I said that I'd not trouble you, only they said that you were doing people."

"I'm not doing anybody," you say.

"No, well," says Burr. "I expect that it's early."

You look round for some help. There's the scholar in grey, a bit further up. He's got both of his hands clasped under his chin. He's shaking his head at you, very slightly, and you can't tell if it means *don't bless it* or *don't not*.

There are eighty people behind her, and they've got quite quiet. They've come four hundred miles, some of them. There's an old man in the third row who's holding up a little boy to see.

You don't know any blessings. The only thing that comes into your head's what they say at inns, on a card, over the washstand.

You put your hand on the goat. It's warm, and it's got burrs in. It leans on you. It's a good strong lean, and it smells to heaven; and it comes over you all at once how long it is since anything leaned on you that didn't want to know what was down there in the dark.

"Please leave this goat as you'd wish to find it," you say.

There's a sigh goes up the hill like the sea.]],
	{ { "Do the little boy as well", "You ask him what he'd like. He wants to be taller than Dov. You tell him that you'll see what you can do. He goes back up on his grandad's shoulders, and he looks all round, and he says, \"It's working.\"", "mn_a20_2", 5, { insight = 3 } },
	{ "Tell them that you're just somebody who got lost in a cellar", "\"Ah,\" says the old man in the third row. He writes it down. By supper-time you've heard it four different ways, and in one of them the cellar's the whole world. Burr's the only one who looks as if she'd believed you. She winks.", "mn_a20_2", 4, { insight = 4 } },
	{ "Bless the scholar", "You put a hand on his head before he can get out of the way. \"May you get some sleep,\" you say. They all say it after you, eighty of them, very solemnly. He's gone the colour of a plum. He tells you the next day that he'd slept for nine hours, and he'd never been so annoyed.", "mn_a20_2", 2, { insight = 3 } } } },

{ "mn_a20_2", "The Man on the Top Step", "reliquary_terraces", [[You can't sleep. It's the carpet; you're not used to it. You go up and sit by the doors.

There's somebody there already. It's that old man, the one who'd taken off his hat to you when you came out. He's got a rug, and a flask of tea. He moves over.

"I'm generally here," he says. "I came to see it open."

It's all quiet, down the hill. There's a few lamps left. There's a man called Geng, on the porch behind you, asleep with his cheek on a hinge.

"When was that?" you say.

"I was thirty-one," says the old man. He pours you some. "I'd a brother, he'd gone through the ice, on a horse, the winter before. I thought, they say that it keeps people. I'll go along, and I'll be there when it opens, and I'll ask. I'd told them at home that I'd be back for the lambing." He blows on his tea. "It's forty-four years. You wouldn't credit how it goes. You think, well, it'd be a pity to go now."

You wait. You've got it all ready, what you'd say. You've been through it twice.

"And then it did open," says the old man. "This morning. It was just as I'd thought it'd be, there was all the light. And you came out, with your shirt hanging down, and you looked so *tired*." He laughs. He's got about four teeth. "And I'd got my hat off, and I thought, whatever was it that I was going to ask?"

He has a look over his shoulder. They're standing open. It's black in there, and there's a hum.

"I might go in, tomorrow," he says. "Or I might go home. I've not been able to decide, all night. I'd forgotten what it's like. I haven't had to decide on anything since I was thirty-one."]],
	{ { "Ask him about the lambing", "He tells you. It's an hour before he's done. It's all in there, the wind, and the lantern, and which gate it was that stuck. \"Do you know,\" he says, \"I believe that I could find it.\" He's sitting looking the other way, now. He's got his back to the doors.", "a20_hub", 6, { insight = 4 } },
	{ "Ask him about his brother", "\"He whistled,\" says the old man. \"All the time. You'd have hit him.\" He does a bit of it for you. He's got the teeth for it, now, he says. And there's something in that dark, a long way in, that stops humming; and it seems to you that it's listening.", "a20_hub", 6, { insight = 5 } },
	{ "Drink your tea", "It's very good. You see it get light. There's a pink bit, and a goat. \"Well, there we are,\" says the old man. He folds up his rug, and he looks at it, and he looks at you, and he puts it round your shoulders and goes down to see about breakfast.", "a20_hub", 4, { insight = 3 } } } },

{ "mn_a20_3", "A Wall with Two Sides", "reliquary_terraces", [[There's a hole in the wall. It's on the third terrace, by the goats. It's been there for ninety years, and they'd all got used to stepping over it.

It's Burr who starts. She comes along with a barrow, that first week after. She isn't talking about what's gone on up there. "Well," she'd said, when it was all over, "there's still the wall."

So you take your coat off.

It's lovely. You'd forgotten. It's a stone, and it either goes there or it doesn't. And there's a man comes by, with a cord round his neck, and he stops. He picks one up. He's been in his tent for three days, that one, with the flap shut. "That wants a flat side," he says, and he's away to look for one.

By noon there are forty. There are two lots of them, you can tell, from how they'd not stand by each other. There's those who sing, and there's those who don't. There's a scholar holding forth, and another who's calling him a fool. But it's a wall; you've got to have somebody on the other end. "It *minds* you," says the one. "Left a bit." "It *keeps* you," says the other. "It isn't the same thing. Down. Down. Watch your thumb." They've got a stone between them the size of a sheep. They're both quite purple. They get it up there, and in, and it fits; and they stand back.

"That's a good one," says the first.

"It is," says the second.

They look at each other. There's nothing else that they agree about in the world.

Geng's hung a gate. It wasn't in the plan. He'd found himself with some hinges over, he says, and it'd seemed a pity to have a wall and no way through.]],
	{ { "Put the two of them on the next stone, too", "You put them on every big one, for a week. They never stop. It gets to be so that people bring their dinner, to listen. You're never sure which of them has won. You notice that they've started saving each other a place.", "mn_a20_4", 6, { insight = 4 } },
	{ "Ask Burr if she thinks that there's somebody underneath", "\"I think that it's a long way down,\" says Burr. She's got a stone on her hip, like a baby. \"I'd like it if there were. I'll tell you what, though. I've kept goats on this hill for forty years, and I never lost one that had a wall.\"", "mn_a20_4", 5, { insight = 5 } },
	{ "Put your back into it, and do the top course yourself", "You do forty feet before supper. They watch you, very politely. The next day you find that they've had it down again, and they've done it over, with everybody's hands on it. \"It was straighter, yours,\" says Burr. \"But it was only yours.\"", "mn_a20_4", 1, { qi = 0.2 } } } },

{ "mn_a20_4", "Soup", "second_archive_interior", [[Xian still hasn't come out.

It's been ever so long. It's got to be a bit of a joke, down the hill, that there's somebody on the stairs. They've sent in a cushion. It's only the length of that hall, from there to the doors; you could do it in a minute. You've offered. You've offered to carry it. It says that it's very comfortable, thank you.

"It'll *look* at me," says Xian, when there's nobody by.

It's Nin who goes. You're there with the lamp. She's walked right in, in her socks, with a bowl held out in front of her in both hands; and she stops on the far side of the floor, and she sits down.

"I'm not bringing it any nearer," says Nin. "It's leek."

Xian looks at the soup. It looks at all that floor.

"There's a dog at ours that's the same," Nin says. "He won't go by the mill. It's got a wheel. He thinks that if he can see it, it'll see him." She's blowing on the spoon. "So you've got to put your hand over his eyes. Then he can't, so it can't. And he walks along as good as gold."

"That isn't how it works," says Xian.

"No," says Nin. "He's only a dog."

It's quiet for some time. The threads are going round and round. Then Nin gets up, and puts down the bowl, and she comes across. She has to stand on the step. She puts one hand over Xian's eyes; and it's a small hand, and it's got ink on, and it smells of leeks.

It's older than the hill, that thing. It's talked to kings. You see its shoulders come down.

"Left foot," says Nin.

You hold your breath. You can feel the whole house turn its head. And there's the keeper, by the wall, and it's looking very hard at the ceiling; and it's put up its own two hands, with all their gaps, over where its eyes would be.]],
	{ { "Shut yours, too", "You walk along behind, with your eyes shut. You go into a pillar. It doesn't matter. There's a minute when there's nobody in the world looking at anybody; and then there's sun on your face, and Nin's saying, \"There's a step.\"", "a20_exit", 7, { insight = 5 } },
	{ "Go in front, and move things out of the way", "There isn't anything to move. You move it, all the same. There's a thread hanging a bit low, and you hold it up for them to go under, like washing. It's humming. It's quite gentle. It lets you.", "a20_exit", 5, { insight = 4 } },
	{ "Tell the house to look at you instead", "\"Here,\" you say. \"I'm over here.\" You stand in the middle, and you hold your arms out. It has a good look. It gets the scar, and the way your hair goes. By the time that it's thought to look round, there's only the bowl, and it's been licked.", "a20_exit", 5, { insight = 5, qi = 0.1 } } } },
}

M.ends = {
mn_sh_end = { name = "Long in the Evening", loc = "town", text = [[It's best about five o'clock, when the sun's low.

You go west, as a rule, and so it's behind you, and it's forty feet long. It's got ever such long legs. It goes back down the whole of the road that you've come by, over the wall, and up the side of somebody's barn. You've got into the way of looking round.

It waves. It'll do that when you haven't.

People do notice. There's something about the two of you, they say. It's not that there's anything wrong; it's only that they'd have thought it'd be more to do with where the light was. You were in a shop last week, and the man said, "And what can I get for you both?" and then he looked up, and he went quite pink.

You leave a mark, now. You'd forgotten what a nuisance it is. They remember you when you've been short with them. They remember it for years. There's a woman at an inn who told you that you'd held a door for her, when she was having a bad day; and you hadn't known that it was a thing that anyone could keep.

{m}

You mind the stairs. You go down them sideways, if there's nobody about, so that it can get its feet under it. And if there's a puddle you go round.

{a}

You did a mountain, the other day. You got up there, and you had your arms out, being very splendid, and then you thought. You came back from the edge a bit. You sat down with your back to the view; and there it was, all up the rock in front of you, as large as life. It'd got its arms out.

You'd never seen what it looked like, from there. It looked like somebody having a lovely time.

There's a bit after the sun goes, when it's all blue, and you can't tell any more what's you and what isn't. It used to make you uneasy. You'd light a lamp.

You sit there. You don't say anything. You can't see it, and it can't see you, and you're both of you in it, right up to the neck. It's just the one dark, and there's plenty of room.

After a time you feel in your pocket for a match, and you say what you always say, now, first, so as not to make it jump.]],
	m = { { "sh_turns", "You take it in turns who goes in front. It's Tuesdays and Saturdays that it's you behind. You've seen a great deal more of the world since you started, and most of it's been the backs of things. It chooses very good roads. You'd never have gone down half of them." },
		{ "sh_free", "It isn't always there. You'll look round, some mornings, and there's just the road. It's got its own things to see to. It'll catch you up by dinner-time, a bit out of breath, with straw on it, or paint; and you never ask, and it always tells you." },
		{ "sh_missed", "It's stopped going thin at the edges. It's got so dark, these days, that a hen went to sleep in it. You'd only ever said it the once. You've noticed that if you say it again, for no reason, on a grey day, there's a bit of sun comes out." },
		{ "sh_order", "It still has its days. You'll say something a bit sharp, without thinking, and you'll feel it dig in its heels. You stop. You wait there, however long it is, in the middle of the road, till it's ready. You did that to it, and it's yours to stand in." },
		{ "sh_tin", "The tin goes round and round that town. It's never been empty yet. Nobody knows who's got it. You're supposed to take what you need, and put in what you can spare, and you'd be surprised at how many people find that they've got a bit of luck they weren't using." },
		{ "sh_lost", "There's a cart comes through, about once in the year, with red wheels. LOST PROPERTY. He'd found a man's nerve down the back of a sofa, last time that you met, and he was taking it home. He raises his hat. There's two of them do it." },
		{ "sh_burn", "The boy's made a swing out of the axle, and it's hung in the tree. There's him and there's his two shadows. If you go by in the evening you can see them all going up, one after another, and there's only ever the one of them that comes down when you'd think." },
		{ "sh_choir", "Neither of you can hear the one about the river, now, without beating time. You did it at a funeral. It had to be explained." },
		{ "sh_wu_told", "They've put a stone at the East Gate. It's got both the songs on. There's a guard on it, every day from sunrise, and there's no man there; and children go up to it with a bit of their crust, and say \"Bread,\" and it lets them through." },
		{ "sh_wu_rest", "It's always cool, under the East Gate. They'll tell you that it's how the wind comes through. There's generally a barrow or two pulled up in there, on a hot day, with somebody asleep; and nobody's ever had a thing stolen." },
		{ "sh_wu_with", "The General's with you as often as not. You'll have the two of them, on a wall, with yours trying to teach it to put its hands in its pockets. It can't get the hang of it. It's still looking at roofs." },
		{ "sh_ambrose", "Mr Thrupp went back to the hat shop. He'd his shadow with him, and it had pushed. It's still there. It's come down from father to son, more times than he could count. He'd looked up from the counter; and he'd looked down, at the floor, at how it stood. \"That's funny,\" he said. \"You stand like my dad.\"" },
		{ "sh_dorcas", "You got a programme in the post. It was from the choir hall at Lower Lanyard, for one night only. Miss D. Winnow, it said, and there was a line under it. She'd put, in pencil: Fell over twice. You should have heard them." } },
	max = 4,
	x = { "\"It's only me\"", "The match goes up. There it is, on the wall, as big as you like, with its hand up to keep the light out of its eyes. It puts its hand down. You've got your chin on your knees, and so has it. \"There you are,\" you say; and you can't have said that, because your mouth was shut." },
	y = { "Leave the match, and stop where you are", "You don't need it. You shut the box. You can hear an owl, and somebody a long way off calling in a dog; and there's something leans on you, the whole way down one side, that hasn't got any weight at all. It's warm where it is. You both nod off." },
	go = { "__return", "__return" } },
}

M.join = { { "a20_emergence", "a20_hub", "mn_a20_1" }, { "a20_branch_teach", "a20_exit", "mn_a20_3" }, { "a20_branch_take", "a20_exit", "mn_a20_3" }, { "a20_branch_withhold", "a20_exit", "mn_a20_3" }, { "a20_ask_xian", "a20_exit", "mn_a20_3" } }
M.turn = {
	{ "a20_branch_take", "Catch the first", "mn_a20_3", "You reach, and somebody far away does not finish dying. You never learn who." },
	{ "a20_branch_take", "Close your hand", "mn_a20_3", "You close your hand. The twitch at the end of the thread goes on, patient as a pulse." },
	{ "a20_branch_take", "Smile at Xian", "mn_a20_3", "You smile. Xian looks away first. That has never happened before." },
	{ "a20_branch_withhold", "Tell one person", "mn_a20_3", "You tell Geng, who does the doors, and only Geng. He sits with it all night, and in the morning he carries half of it." },
	{ "a20_branch_withhold", "Listen to the hymn", "mn_a20_3", "You stand in the dark until the last voice stops. It is a beautiful song. That is no argument for anything." },
	{ "a20_branch_withhold", "Practise the lie", "mn_a20_3", "You say it to the wall until your face does nothing at all. It takes less time than you hoped." },
	{ "sd_shadow_2", "Use your luck to cultivate", "sd_shadow_4", "Nothing goes wrong. That is what frightens you." },
	{ "sd_shadow_2", "Go and buy it back", "sd_shadow_4", "The peddler raises the price. Of course he does." },
	{ "sd_shadow_2", "Make friends with the ghosts", "sd_shadow_4", "They have so much to tell someone who can hear." },
	{ "sd_shadow_3", "Let it lead", "sd_shadow_4", "It knows things about war you don't." },
	{ "sd_shadow_3", "Find out who General Wu", "sd_shadow_4", "A traitor. The shadow does not know." },
	{ "sd_shadow_3", "Break a small law", "sd_shadow_4", "Just to see if you still can." },
	{ "sd_shadow_4", "Pay with a year", "mn_sh_1", "He takes it gently. He's got nowhere to put it. He goes down to the cart, to make room, and you go down after him in your shirt, since it was yours." },
	{ "sd_shadow_4", "Pay with someone else", "mn_sh_1", "You give him a name. He looks at you, and he doesn't write it down. \"I've done that,\" he says. \"I shouldn't.\" He goes down to the cart, and you go after him, to argue." },
	{ "sd_shadow_4", "Steal his whole cart", "mn_sh_1", "You're out of the window before he's turned round. You've got the cart by one side, and he comes down the stairs in a great hurry, and he's got it by the same one. It was never built for that." },
	{ "sd_shadow_4", "Refuse to pay", "mn_sh_1", "He laughs, and he goes, and your luck goes down the stairs with him. You get to the window just in time to see the cart hit the kerb. You're down there before you've thought." },
}
return M
