-- XianFork1 (v28 part 95): words for XianMains. The first real fork: at the inner gate in Act 21 you can go over to Ironwood, and that's a different life. It splits again, and it doesn't come back.
local M = {}
M.arc = {}
M.apart = "mf_"          -- chapters whose names start with this are a road of their own: nobody from the long road walks here

M.ch = {
{ "mf_gc_1", "The Grey Coat", "ironwood_siege_lines", [[It's a good coat. That's the first thing that you hold against it.

It's got eleven buttons, and a pocket on the inside for your bread. Somebody's turned up the cuffs for you. "It'll want letting out by the winter," says the man with the needle, looking you up and down. "You lot come in thin."

You can see the hill from here. It looks quite small. They've opened the gate. Nobody had to break it; you'd told Geng, and Geng had looked at you for a bit, and he'd gone and lifted the bar himself, because he said that it was a good bar, and he'd not have it splintered.

That was the bargain. Not one of them's to be touched. Three hundred and nine people are coming down the steps with their bundles, and there's a table at the bottom, with a clerk, and each of them's given a ticket to say that they've been let go.

They have to walk by you to get to the road. Haddo's got his hat on. He's never had it on, when he was talking to you.

He doesn't say anything. It'd be easier if he did. He looks at the buttons, all the way down.

And there's Nin. "Number, and height?" says the clerk. "I'm not one," says Nin. She's looking past him. She's looking at you, with her whole forehead creased up, as if you were a sum, and she'd got it right the last time.

"Gran says that everybody's got to have somebody minding them," she says. "Who's minding you?"

You open your mouth; and her mother takes her hand, and they go.

"That," says Corrin Ash, beside you, after a while, "is a very good question. I've been nineteen years in this coat, and I've never thought of it."]],
	{ { "Tell her that you'll come and find her when it's done", "You shout it. She doesn't turn round. But she puts up one hand, over her shoulder, with the fingers spread. You think about that for a long time. It's five. You don't know five what.", "mf_gc_2", 4, { insight = 3, flag = "mf_nin_word" } },
	{ "Take the ticket table off the clerk, and do it yourself", "You do the last two hundred. You don't write down any heights. You ask them if they've got somewhere to go to, and you put that. The clerk reads it over your shoulder. \"There isn't a column for it,\" he says. He rules one.", "mf_gc_2", 5, { insight = 3, flag = "mf_column" } },
	{ "Do up the top button, and look straight in front of you", "It's a trick that they've all got. You pick a tree. You find that you can hear them going by, one at a time, and that you know every one of them by the feet.", "mf_gc_2", -4, { insight = 3, flag = "mf_buttoned" } } } },

{ "mf_gc_2", "Holding the Lamp", "archive_outer_seals", [[It's such a little thing. You'd thought that it would be chained up.

It's in a drawer, down under the hill, with some string and a pair of spectacles. It's one page. Corrin Ash has got his own half out of his coat, the one that he's carried about for nineteen years, and it's gone as soft as a handkerchief; and he lays it down next to this one, and he puts his two hands flat on the table, and he doesn't look.

"Read it to me," he says. "I've made it up so many times. I'd like it to be somebody else's voice."

So you hold up the lamp and you read it.

It's the straight wool. You run it through every living thing, it says, one to another. And after that, if a man lifts up his hand to somebody, he'll feel it come down. He'll feel just what they feel. That's all. He'd not have to be good. You go on, and you get to where the hole is, on the other copy. It isn't a hole in this one.

You stop.

"Go on," says Corrin Ash.

"It says that it can't go from everybody to everybody. It'd be a tangle. It says that it's all got to go through somewhere." You move the lamp along. "It says, by way of one who will hold it."

There's some water dripping, a long way in.

"One what?" he says.

"One person," you say. "It all goes through one person. Every bit of it. Then it comes out at the other end where it ought to."

He's opened his eyes. He's looking at his own half, at the edge of the hole. It's quite neat. You'd both been thinking of moths.

"Somebody cut that out," says Corrin Ash slowly. "Somebody read this, and got the scissors, and did me a kindness."]],
	{ { "\"Then put it back in the drawer\"", "He's got his hand on the drawer. He really has. \"I can't,\" he says. \"I was at Hollow Ford. You weren't. If you'd been there, you'd say, only one? And you'd be ashamed of it, and you'd say it anyway.\"", "mf_gc_3", 4, { insight = 4, flag = "mf_drawer" } },
	{ "\"What would it do to them, the one who held it?\"", "You both think about it. It'd be every slap, and every stone, in the whole of the world. \"I don't know,\" he says. \"I suppose that there'd be less and less. That's the idea. It'd only be dreadful to begin with.\" He says it very quickly.", "mf_gc_3", 3, { insight = 5, flag = "mf_asked_cost" } },
	{ "Learn it by heart, in case somebody finds the scissors", "You go through it four times, with your lips moving. It's the kind of thing that stays in. You can feel it settle down, at the back, among your aunts' birthdays, as if it had always been going to live there.", "mf_gc_3", -1, { insight = 6, flag = "mf_heart" } } } },

{ "mf_gc_3", "Number, and Height", "ironwood_siege_lines", [[You'd got it into your head that they'd be a sort of wall.

You've been given a bed in Fourth Street. There's a street-lamp, with nobody under it, and there are eleven others in the tent, and by the third night you know which of them talks in his sleep, and what he says. There's a man who's knitting something. He won't tell you what. There's Tib, who's got the horn. He's fifteen; he's told them that he's eighteen, and they've put down eighteen, and every night there's somebody who's not very hungry, and Tib gets the rest of it.

They get up in the dark. They do it all together. You'd thought that you'd hate it. It's very restful, being one of nine thousand people who are all looking for their left boot.

"What did you do?" you ask him. "Before?"

"It burnt down," says Tib. He's polishing. "Did yours?"

It's most of them, you find. It's different places, and it's the same fire. Somebody had come with a big stick, and had wanted something; and next year there'd been a man in a grey coat, with a list, and he'd said, "There's bread, and there's a bed, and nobody's going to do that again."

"And have they?" you say.

"Not to me," says Tib.

There's one rule that you can't get used to. They told you on the first day, quite kindly, when they showed you where the soup was. It's a long road, and there are a lot of people on it. If a man sits down, you go on by. You don't stop for him. You don't look. It was tried the other way, once, and it was a whole company that froze.

"Has it ever happened to anyone you know?" you say.

And it all goes quiet, in the tent, except for the needles.]],
	{ { "Ask who it was", "It's a long time before anyone does. \"My brother,\" says the one who's knitting. He holds it up, then, so that you can see. It's a sock. It's a very big one. It's got \"Joss\" worked into the top. \"I do them every winter,\" he says. \"I leave them where he was.\"", "mf_gc_4", 5, { insight = 5, flag = "mf_socks" } },
	{ "Teach Tib something to play that isn't an order", "He's only ever had the four tunes. They're Up, and On, and Stop, and Bed. You give him the one that the bell-ringer used to hum. He plays it very quietly into his pillow. There's nobody tells him to stop. In the morning you hear it two streets off, whistled.", "mf_gc_4", 5, { insight = 4, flag = "mf_tune" } },
	{ "Say nothing, and learn to walk like them", "It's all in the hips. You get it by the end of the week. Your feet stop hurting. You go the whole of one day without having a thought, and it's only when you're lying down that you miss it, and you put out a hand, as you would for a dog.", "mf_gc_4", -3, { insight = 3, flag = "mf_step" } } } },

{ "mf_gc_4", "The Registrar", "ironwood_siege_lines", [[She comes in a plain cart, with a rug over her knees.

She's about seventy. Her name's Madam Oake. She's got ink on her cuff, and a cold, and four kingdoms do what she tells them. She has you both sit down. She's brought her own cup.

"I've read your report, Corrin," she says. "It's very clear. I've got two or three small questions." She turns over a page. "It goes through one person. Need it be a willing one?"

You see it go into him like a pin.

"It says 'who will hold it,'" says Corrin Ash.

"It does. That might be 'who's willing to.' Or it might only be 'who's going to.'" She blows her nose. "I'm not being clever. I've got thirty-one prisons. I should like to know.

"And then there's this. If it all goes through one person, and somebody were to pinch that person, who'd feel it?" She waits for a bit. She's really quite patient. "I think that it's everybody. Isn't it? I think that you've found me the only pair of reins in the world, and you've come and told me that it's a kind of blanket."

There's nobody shouting. That's what you'll remember. There's a moth going round the lamp. It's just an old lady with a cold, who's seen what a thing's for.

"I had a village, too," says Madam Oake. She's looking at you, not at him. "Everyone here did. I made up my mind that I'd never again be at the thin end of anything. It's taken me fifty years, and I've very nearly done it, and I haven't enjoyed it in the least." She shuts the book. "Try it on somewhere small. I'll have your answer by the end of the month. Mind the step, it's icy."]],
	{ { "\"And if we don't tell you how it comes out?\"", "\"Then I'll ask somebody else,\" says Madam Oake, \"and they won't mind as much as you do. That's how it's always done, dear. I've never once had to be cruel. I've only had to go down the list.\"", "mf_gc_5", 3, { insight = 4, flag = "mf_oake_dared" } },
	{ "Ask her what the village was called", "She's got one foot on the step of the cart. She stops there. You can see her go and look for it. She looks for quite some time. \"Do you know,\" says Madam Oake, \"I had it only the other day.\" She goes off with the rug crooked.", "mf_gc_5", 4, { insight = 5, flag = "mf_oake_name" } },
	{ "\"You'd want somebody strong to hold those reins\"", "She has another look at you. It's the first time that anyone's been pleased with you for weeks. You're a bit sick at how warm it is. \"I would,\" she says. \"I'm seventy-one.\" And she writes something down, and you can read it upside-down, and it's your name.", "mf_gc_5", -8, { insight = 4, flag = "mf_reins" } } } },

{ "mf_gc_5", "A Thursday", "contested_border_marches", [[There's nothing to see at Hollow Ford. People have put up some houses.

"That's where the roof was," says Corrin Ash. He's pointing at a cabbage. "I came in there. I'd got the cook over my shoulder, and she was telling me that I'd gone the wrong way."

There's a well. It's in the middle, and there's a wall been built, right up to it from the one side and right up to it from the other; and there's a lid, with a lock on, and two keyholes. On the left it's all Bewicks, and on the right they're Hathersages. They have to come out together to get any water. They come out at six. They stand there, an old man and an old woman, each with a key, and they look at the lid.

"What was it about?" you say.

"There was a bucket," says Corrin Ash.

She's got a shop, the cook. It's the only door in the place that opens on to both sides. Her name's Mrs Tindall, and she's got arms like a baker's. She sees him, and she goes on cutting a pie into eight, and then she puts the knife down.

"You've got old," she says. "Who's this? They want feeding." And then, when he's gone out to look at the well: "Does he still do it? Sit up, and go through it, and say what he ought to have done?"

"I think so."

"I only wanted my good pan," says Mrs Tindall. "That's why I was in there. I've never told him. He's gone and built nine thousand men on that, and it was a pan." She wipes her eyes on her arm. "There was four of us got out by the river and we've not had one cross word since. You'd think that somebody would've come and asked *us* how it's done."]],
	{ { "Ask her how it's done", "She thinks. \"You've got to have seen the other one frightened,\" she says. \"That's all that I can tell you. After that you can't seem to get your arm up.\" She gives you the corner piece. \"It doesn't travel,\" says Mrs Tindall. \"I've tried to tell people. They just say, how nice.\"", "mf_gc_6", 6, { insight = 6, flag = "mf_pie" } },
	{ "Go and tell him about the pan", "He's leaning on the well. You tell him. He doesn't move for so long that you wonder if he's heard. \"Was it all right?\" says Corrin Ash. \"The pan?\" You say that you'll ask. He starts to laugh; and he has to sit down on the wall, and you look at the cabbages till he's done.", "mf_gc_6", 5, { insight = 5, flag = "mf_pan" } },
	{ "Sit on the wall at six, between the two keys", "They don't like it. They've each got to lean round you. \"Your hand's cold, Hal Bewick,\" says the old woman; and she stops, with her mouth open. It's the first thing that she's said to him in twenty years. He looks at his hand. He says that it is, rather.", "mf_gc_6", 6, { insight = 5, flag = "mf_keys" } } } },

{ "mf_gc_6", "By Way of One", "contested_border_marches", [[You try it with a bit of string.

It's only for the one afternoon, and it's only this village, and it only goes through a stone. The stone's from the bottom of the well. "It'll do for an hour," says Corrin Ash. "Then I should think that it'll break."

You all stand about. Nobody knows what they're waiting for. And there's a boy of the Bewicks, about eight, who's got a grudge, and he comes round the end of the wall with a fist all ready, and hits one of the Hathersages on the ear.

They both shriek. They both sit down. They've each got a hand up to the same ear.

It's quite still. The boy looks at her. He's gone white. "Does it *hurt* like that?" he says. "When I do it?"

"Yes!" she says.

"Well, I didn't know!"

You can hear it go along the street. There's a woman who's stopped with her arm up. There's a man looking at his belt as though he'd found it in the road. There's old Hal Bewick, across the lid of the well, and he's got his palm flat on his chest, and he says to her, "That's been there since Joan died. Has that been there the whole *time*?"

It's the best thing that you've ever seen. You've got to say so. For about fifty minutes there's nobody at all in Hollow Ford who's by himself.

Then the stone goes. It goes off like a gun, and there's just some grey sand.

Corrin Ash has gone down on his knees, and he's got it in his hands, and it's running out between his fingers. "It works," he says. He's crying. "Oh, it works." He looks up at you.

It took fifty minutes to do that to a stone. There's one page left, and there's the pair of you, and there's Madam Oake's cart coming at the end of the month.

You won't be asked this twice. Whichever it is, the others are going to be shut.]],
	{ { "\"Let it go through me\"", "You've said it before he can. You can see how much he'd been wanting to be the one. He gets up, and he dusts off his knees; and he does up your top button, very carefully, like somebody's father, seeing them off.", "mf_gh_1", 12, { insight = 8, flag = "mf_took_hold" } },
	{ "\"Let it go through you, then. You've earned it\"", "He shuts his eyes. You'd have thought that you'd given him a present. \"Thank you,\" says Corrin Ash. It's a good while afterwards, at night, that you hear yourself saying it, and you hear how it sounds.", "mf_ga_1", -10, { insight = 5, flag = "mf_gave_corrin" } },
	{ "Put the page in Mrs Tindall's oven", "It's the last one in the world. It goes up with a little blue flame, about as big as a crocus. He's got hold of your wrist; and he hasn't pulled. You both of you watch it. It's Mrs Tindall who shuts the door. \"That's a pie in there,\" she says.", "mf_gs_1", 6, { insight = 6, flag = "mf_burnt" } },
	{ "\"You told me at the stream that you didn't want to be here\"", "He's still got the sand in his hands. \"Did I?\" says Corrin Ash. \"Was that you? In the dark?\" He looks at the page. He looks at it as you'd look at a dog that you'd got to give back. And he goes in at Mrs Tindall's door, by himself, and you hear the oven. \"No,\" he says, coming out. \"I don't. I haven't for years.\"", "mf_gs_1", 9, { insight = 8, flag = "mf_burnt_himself" }, { flag = "a21_kettle_ask", flagText = "an answer that he only gives at the stream, the night before" } } } },

-- the one it goes through
{ "mf_gh_1", "Every Stubbed Toe", "contested_border_marches", [[He ties it on at sunset. It doesn't hurt.

You wait. You've got a jug of water, and a bucket, and Mrs Tindall's best chair. "Well," you say, "I can't feel..."

It's a toe. It's somebody's toe, in a place where it's snowing, on the leg of a table. Then it's a slap. Then it's forty; and there's a horse being hit, and there's a girl who's got her plait pulled, and a man goes down some stairs in a town that you've never heard of, and there's somebody waiting for him at the bottom. It's all quite small. It's like rain. You can feel each one of them, and there isn't a gap.

And out it goes again. You hadn't thought about that part. It comes in at your left side, and it goes out at the right, and it goes home. And a very long way off, all over, on both sides of the sea, you feel them stop. They stop with an arm up. They stop with a boot out. You never heard such a lot of people say "Oh."

"Tell me," says Corrin Ash. He's kneeling on the floor. He's got your hand. "What's it like? Is it too much?"

You can't talk just yet. There's a boy in the hills who's got a cat by the tail.

*I am here,* says Xian. It's got down inside of it with you, somehow, right in the thick, with its coat over its head. It sounds cross, and out of breath. *I am not going to say that I told you. I would only like it to be noted that somebody did.*

You breathe in. It goes lower down.

It gets to be midnight, and then it's three, and it's only raining. By the time that it's light there are whole minutes when there's nothing in it but toes.]],
	{ { "Ask them to leave the door open, so you can hear the street", "It's the best medicine that there is. There's a cart, and there's a hen; there's Mrs Tindall telling somebody that he'll have it when it's cool. You hold on to it with both hands. It's all going on. You'd thought that it might be all that was left, the other thing, and it isn't a hundredth part.", "mf_gh_2", 6, { insight = 6, flag = "mf_street" } },
	{ "Count them", "It's an old trick of Nin's. If you count a thing then it's got to stand in a line. You get to eleven thousand by breakfast. On the next day it's nine. You have Corrin Ash write it up on the wall, in chalk, and it goes down, and down, like water going out of a bath.", "mf_gh_2", 5, { insight = 7, flag = "mf_counted" } },
	{ "Swear at every one of them by name", "You don't know their names. You do it all the same. You're extremely rude to a man in the salt towns who's got a stick. It does no good, and it helps a great deal; and he looks all round his kitchen, with his face quite red, as if somebody'd spoken.", "mf_gh_2", 2, { insight = 5, flag = "mf_swore" } } } },

{ "mf_gh_2", "The End of the Month", "contested_border_marches", [[The cart comes on the thirtieth. There's a rug in it, and Madam Oake.

She's walked in from the bridge, in fact. She's got mud up to her knees. She had stopped to have a word with one of her drivers, on the road, about a wheel; and she'd raised her voice, and she'd found that she had got to stop, and hold on to a tree.

"Is that what I'm like?" she says.

She's in the doorway of Mrs Tindall's back room. She isn't talking to anyone. She's got four clerks out there with their hats off, and nine hundred men, and not one of them's touched a sword for a week. They've tried. You've had it off all of them. It's like picking up a pan by the wrong end.

You must look very odd. You've got a cushion. You've got chalk all up the wall.

"I could still do it," says Madam Oake. "I see how it's done. I'd only want a pin." She's got one. It's in her collar. She takes it out, and she comes and stands by the chair. There's nobody can stop her. Corrin Ash gets half way across the room, and he'd have to knock her down; and he can't, and he stands there with his arms out, like a man in a dream.

It'd go through you, and out, to everyone there is. They'd do whatever she liked. She'd never be at the thin end of anything again.

You look at the pin. You haven't got much breath. You feel something, then, and it's not from the hills, or the salt towns. It's quite near. It's old. It's a girl of about ten, down behind a wall, with her hand across her own mouth; and it's been going on for sixty years, and it's never been on anyone's list.

"Is that yours?" you say.]],
	{ { "Hold out your hand, so that she can reach", "It's shaking so that she couldn't have hit a barn. She looks at your hand. She sits down on the end of the bed. She puts the pin back in her collar, and she can't do it, and Corrin Ash does it for her. \"It was called Withy End,\" says Madam Oake. \"There! I knew that I had it.\"", "mf_gh_3", 8, { insight = 7, flag = "mf_withy" } },
	{ "Let her feel it all, just once, the whole of the rain", "You don't push it at her. You only stop standing in the way. She goes down like washing off a line. It's about as long as a breath. \"Every *day*?\" she says, when she can. She's got hold of your ankle. She's looking at the numbers on the wall. \"And I've got it down as a pair of reins.\"", "mf_gh_3", 4, { insight = 7, flag = "mf_felt" } },
	{ "\"Go on. But you'll have to do it to yourself, as well\"", "She's a clever woman. You can see her add it up. She tries it on her own thumb, first, to be sure. And there's a yelp out of the whole of Hollow Ford. \"Hm,\" says Madam Oake. She sucks it. \"Well, that's no use to anyone. It's as bad at the one end as it is at the other.\" She sounds almost relieved.", "mf_gh_3", 5, { insight = 6, flag = "mf_thumb" } } } },

{ "mf_gh_3", "Somebody Has to Have the Night", "contested_border_marches", [[It's never going to be nothing. You work that out about midsummer.

It's got very low. It's in the hundreds. It's mostly children, and people with toothache, and people who drop things. There are whole countries where they've got out of the way of it. They've had to think of something else to do with their arms. But there's always going to be somebody, somewhere, who's just that minute come to the end of his rope. It's what a rope's like.

So it isn't something that you do, and then get up. It's a chair.

"I'll have it," says Corrin Ash. He's said it every day. "You've done your bit. It ought to have been me."

"You'd only do it to be sorry with," you say. And he laughs; you've got to know each other pretty well.

It's Tib who thinks of it. He's come over to do the horn for the harvest. He's leaning on the door-frame with his mouth full. "Why's it got to be the one?" says Tib. "It says 'one.' It doesn't say it's the *same* one. We've got nine thousand, and nobody's got anything to do. We had a watch, for the camp. You did your two hours, and then you kicked the next man." He swallows. "It's only being on guard."

It's gone very quiet. There's Madam Oake, in the corner, with the accounts. She's put down her pen.

"I could draw up a rota," says Madam Oake.

There's a page and a half of it by supper. She's got it all in columns. There's the needle man from Fourth Street, on a Monday. There's half the Bewicks. There's a line of people out there right along the wall, with their hats in their hands, waiting to put their names down. They've not been told to. You'd know that walk; there are some brooms.

There's a place left at the top. "First, or last?" she says. "I've put you down for whichever you'd like."]],
	{ { "\"Last. I'll have the bit before it gets light\"", "It's the worst one. It's when they all wake up and remember. You've got to like it, though. You get to be the one who's there when it stops. She writes you in. She blots it. \"I should think that you'd better have the good chair,\" says Madam Oake.", "mf_gh_end", 8, { insight = 6, flag = "mf_last_watch" } },
	{ "\"Put me in with the rest, wherever there's a gap\"", "You're a Wednesday. You're between a Hathersage, and a man who used to sell eels. You take off the string, that night, and hand it over; and it's so quiet that you can't stand up. You'd forgotten that you had edges.", "mf_gh_end", 8, { insight = 7, flag = "mf_wednesday" } },
	{ "\"Keep it. I'll stay where I am, and they can sit with me\"", "\"That's pride,\" says Mrs Tindall, from the kitchen. It may be. You know the way of it, that's all; you know the boy with the cat. But there's somebody in the other chair, every hour of the twenty-four, after that. They bring their knitting. It turns out that it had wanted two.", "mf_gh_end", 5, { insight = 6, flag = "mf_kept_chair" } } } },

-- the reins
{ "mf_ga_1", "He Says That He's Quite Comfortable", "ironwood_siege_lines", [[He holds it very well. Everybody says so.

They've got him in the big tent, with a stove, and a proper bed. He's sitting up in it with his arms round his knees. He's gone an odd colour. He's only fifty; and you'd put him, now, at whatever he liked to tell you.

"It's all right," says Corrin Ash. "It's just that it's such a lot of dogs. I'd never thought about the dogs." He gives you a smile. "It's going down. Tell them that it's going down."

And it is. You ride out to look. There isn't a fight from here to the sea. You see two men in a market, with their noses an inch apart, and their fists up, and they stand there like that; and then the one of them says, "Have you had your dinner?" You did that. You feel ten feet high.

It's when you come back that there's somebody new on the tent. There are two of them, and they've got gloves on.

She's in there. She's got the rug, and the cup. She's sitting beside his bed as you would by anybody's. "There was a bit of trouble in the salt towns," says Madam Oake. "They'd stopped paying. I couldn't very well send soldiers; they can't *do* anything now, poor lambs. So we just thought that we'd see."

He's got his face to the wall. There's a mark on the back of his hand. It's a very little one. It's such as you'd get from a pin.

"They've paid," she says. "It went by the noon post. They don't know what it was. They all sat down, in the whole of that town, at the one minute, and held their left hands." She stirs her tea. "I don't like it at all," says Madam Oake. "I shan't do it more than I need."

"It's all right," says Corrin Ash, to the canvas.]],
	{ { "Take the pin away from her", "She lets you. She's got a box of them. \"You're upset,\" says Madam Oake. \"It does you credit. Come and see me on Monday, when you've thought what you would have done about the salt towns.\" And you do think. You think about it all Sunday, and that's how she gets you.", "mf_ga_2", 3, { insight = 4, flag = "mf_pin_took" } },
	{ "Ask him if he wants it to stop", "He turns his head. It's a long way for him to come. \"Is there anyone fighting?\" he says. You say that there isn't. \"Anywhere?\" You say, not anywhere. He thinks about it. \"Then I can't very well, can I?\" says Corrin Ash.", "mf_ga_2", 2, { insight = 5, flag = "mf_asked_him" } },
	{ "\"Did it work first time?\"", "You'd meant it to come out differently. She looks at you across the bed. She moves up, and pats the other chair. \"There,\" says Madam Oake. \"I did wonder. It's so tiring, having to explain.\"", "mf_ga_2", -10, { insight = 4, flag = "mf_first_time" } } } },

{ "mf_ga_2", "Only When It's Needed", "ironwood_siege_lines", [[There's a book for it. There would be.

It's got a line for the day, and a line for the place, and one for what it was about. It's got a column for how hard. It goes from one to ten. For the first month it's all ones. There were some people who wouldn't mend their bridge. There was a king who'd said something about her nose.

You do the book. She likes your hand. You've got a desk now, just inside the flap, and a little bell.

It's a very quiet country. You go out, some evenings, and stand on the road. There's nobody hits anyone. There's nobody sings, much, either. They go about with their elbows in, like people who've got a full cup to carry, and every so often they all look at the backs of their hands.

There was a girl last week who dropped a plate, and she stood there with her shoulders up, waiting for it.

It's when you turn back over the pages that you see. It's got to be threes. You don't remember deciding that. There's a four, on a Tuesday, and it's for *tone of letter.* And it's in your writing. They're all in your writing.

"He's asked for you," says the man on the door. It's Tib. They've given him gloves. He's not had the horn out for a long time.

He's so small, in that bed. You'd never have known him. He's got hold of your sleeve; he's got you muddled up with somebody.

"I went back in," says Corrin Ash. "I got her out. Tell Shuren. It wasn't for nothing, I got the cook." And then, quite clearly, looking straight at you with those tired, pleasant eyes: "What number are we up to?"

There's Madam Oake's cough, behind you. She's getting old. "I've been meaning to have a talk with you," she says, "about my chair."]],
	{ { "Pick him up, bed-clothes and all, and walk out with him", "He doesn't weigh as much as the coat. The two with the gloves both look at Tib. And Tib looks at you. He takes his gloves off, one and then the other, and he folds them up, and he holds back the flap. \"I never saw anybody,\" says Tib. \"I was doing up a lace.\"", "mf_ga_3", 10, { insight = 7, flag = "mf_carried" } },
	{ "\"I'd do it better than you\"", "\"Yes,\" says Madam Oake. \"I expect that's so. I said the same, to the one before.\" She takes off the ring, with the seal on. It wants a bit of soap. She doesn't look sorry. She goes off down the road that very afternoon with her rug over her arm, like someone who's been let out of school.", "mf_gr_end", -16, { insight = 5, flag = "mf_chair" } },
	{ "Rule off the page, and write, \"No more after this\"", "You mean it. You put the date. You sit behind that desk with your arms folded; and there's a letter on the Thursday, from the salt towns, and there are forty people drowned over a boundary, where nobody'd lifted a hand. They'd only pulled up a plank. You look at the letter. You look at the pin. \"Well,\" says Madam Oake. She's holding out the ring.", "mf_gr_end", -12, { insight = 6, flag = "mf_ruled_off" } } } },

{ "mf_ga_3", "The Wrong Way Out", "contested_border_marches", [[You go by night, and you keep off the road.

They're after you. You can't fight them, and they can't fight you. It's the slowest chase that there's ever been. There are nine hundred men walking along behind you, asking you very nicely to stop.

You've got him on your back. He keeps on saying that he's sorry. He weighs nothing at all, and by the third day he weighs as much as a house.

"You could put it down," says Corrin Ash, in your ear. "The string. I'd let you have it. It's only got to be somebody." You can feel him listening to himself. "No," he says. "That's how it's done, isn't it? That's how she'd do it. You go down the list."

"Can you just let go of it?"

"It's got everyone on it," he says. "If I let go then they'll all start again."

You think about that, for about a mile. There's a light coming. You know this bit; there's a cabbage.

"Some of them will," you say.

He doesn't say anything.

"There was a boy who didn't know that it hurt," you say. "He knows now. It isn't the string that knows it. You can't take that out of him by letting go." You've got to stop, and get your breath. "You've had them all in there with you for a year. Do you honestly think that they're only being good because they can't lift their arms?"

There's a lamp in Mrs Tindall's window. She gets up at four, to do the bread. You can hear them behind you, coming down off the hill. "Excuse me!" somebody's calling. "Excuse me!"

"I don't know," says Corrin Ash. He's put his forehead down on the back of your neck. It's as hot as a loaf. "That's what I never could find out. I never dared to look."]],
	{ { "\"Then let's look\"", "You feel him breathe in. It's right down to his boots. And there's something goes past your ear, like a bit of cobweb coming off a door; and every dog in the valley starts to bark at once. You both of you stand there in the road, with your shoulders up, waiting for it to begin.", "mf_ga_end", 10, { insight = 8, flag = "mf_looked" } },
	{ "Knock on the door, and ask Mrs Tindall", "\"Let go of *what*?\" she says. She's got flour up to the elbows. She takes one look, and she gets hold of his hand, and opens up the fingers, one at a time, like you'd do with a baby that's got hold of the scissors. \"There,\" says Mrs Tindall. \"Whatever was he doing with that?\"", "mf_ga_end", 8, { insight = 7, flag = "mf_tindall" } },
	{ "Turn round, and ask the nine hundred", "You've got to shout. \"If we let you go,\" you say, \"what'll you do?\" They all stop. Nobody's ever asked them. They talk it over, up there on the hill, with a good deal of pointing. \"There's some of us have got a house to see to,\" says a voice, at last. \"And Dan wants to hit Peter. But he says that it'll keep.\"", "mf_ga_end", 9, { insight = 8, flag = "mf_asked_men" } } } },

-- sat down
{ "mf_gs_1", "Pie", "contested_border_marches", [[It's steak and onion. It tastes a bit of the end of the world.

You're all round the one table. There's Mrs Tindall, and the pair of you, and there's Hal Bewick, who came in for a loan of some sugar, and has got his chair a good deal nearer to old Ann Hathersage than there's any call for.

Nobody's said anything for a while.

"Nineteen years," says Corrin Ash. He's looking at the oven. "I feel as if I'd had a tooth out. I keep on putting my tongue there."

"What'll you tell her?" you say.

"That we tried it on somewhere small." He's turning his fork over. "I'll tell her that it broke the stone. It's true. I'm no good at the other kind." And he puts the fork down; and you see it come to him, the whole of it, all at once. "It's not her," he says. "It's them. There are nine thousand people up there who can't go home until I've won something. I told you that, or I told somebody. I said it as if it was the weather.

"They think that they're going home. It's on the order. It's been on every order for eleven years." He's gone as grey as his coat. "I write the orders. I write, *for home,* and I put them down some road. There's always just one more hill. I don't suppose that there's a man there who could tell you which way it was."

"Couldn't you just tell them to go?"

"You can't tell them to stop," says Corrin Ash. "You've walked with them. It's the only thing that they know how to do. If you stop, you sit down; and if you sit down, they'll go by."

Mrs Tindall's got the last bit on the slice. She's looking round to see who wants it.

"Has anybody ever tried it with all of you at once?" she says.]],
	{ { "Look at Corrin Ash, till he looks at you", "It takes him some time. You can see it going round in there, looking for the way out. \"Oh, no,\" he says. \"No. They'd walk straight over us.\" And then, a bit later: \"It'd have to be somewhere flat.\"", "mf_gs_2", 5, { insight = 5, flag = "mf_flat" } },
	{ "Ask for the rest of the pie, wrapped up", "\"How many for?\" says Mrs Tindall. You tell her. She doesn't turn a hair. She goes to the bottom of the stairs, and she shouts; and you hear doors going, on both sides of the wall. They've got nineteen ovens in Hollow Ford. Nobody'd ever added them up before.", "mf_gs_2", 7, { insight = 4, flag = "mf_pies" } },
	{ "Say that you'll do it by yourself, if you have to", "\"You're under orders,\" says Corrin Ash. \"You're one of mine. If anyone's to go and be trodden on it's got to be done properly.\" He gets up. He looks for his gloves. He's humming something, and he hasn't noticed.", "mf_gs_2", 5, { insight = 5, flag = "mf_alone" } } } },

{ "mf_gs_2", "For Home", "high_pass_road", [[It's raining. It would be.

They've been turned out at four, with their packs on. It says on the order that they're for home. You've got your place, in the ninth row, between the sock man and somebody called Len. You've done up all your eleven buttons. You can't see the front of it, and you can't see the back. There's Up, on the horn, and there's On; and you feel it go through them, like a shiver down a horse, and there's nine thousand left feet.

It's a beautiful thing. You ought to be fair about it. You're not cold any more. You've not got to think where to put yourself. It's got hold of you underneath the arms.

There's a place, about two miles on. You've been told to look out for it. The road goes over a flat bit, with a milestone, and you can see right down the valley. There's some smoke. Somebody's burning leaves.

You've known since last night that you'd do it here. You find that you've gone by the stone. You've gone by it by ten yards, and then it's twenty. Your legs don't care what you've made up your mind to. It's so easy. It's just the next one, and the next. You could do it tomorrow; there's bound to be another flat bit.

It's Len who's treading on your heels. He's saying it, under his breath, in time. They all do. You've never listened to what it was before.

"There's a gate," Len's saying. "It's green. There's a gate. It's green."

There's someone up ahead by himself, in the front of all of them, with his hands behind his back. You see him look round. He's looking for you.

Your knees won't bend. It's the most extraordinary thing. You've stood up to a good deal, one way and another, and you've never been so frightened in all your life of sitting down.]],
	{ { "Sit down", "You don't do it well. You go over backwards, with your pack on, like a beetle. There's mud in your ear. And there are all those boots. You see Len's face go over you. He looks straight in front of him; and he's crying, and he goes by.", "mf_gs_3", 8, { insight = 7, flag = "mf_sat" } },
	{ "Ask Len what the gate's like", "He misses a step. Nobody ever does that. \"It sticks,\" says Len. \"You've got to lift it.\" He's looking round him, as though somebody'd put the light on. \"This isn't the way,\" he says, quite loud. \"This isn't it at *all*!\" And he takes you by the arm, and you both go down together.", "mf_gs_3", 10, { insight = 8, flag = "mf_len" } },
	{ "Undo your buttons, one for every step", "It's eleven steps. The coat goes at the last of them. It's just lying there, in the road, with its arms out, and the row behind has got to go round. They've never had to go round anything. You can feel it go wrong, all the way to the back, like a dropped stitch. And you sit down on it. It's a good coat.", "mf_gs_3", 7, { insight = 7, flag = "mf_coat_off" } } } },

{ "mf_gs_3", "Doing Up a Lace", "high_pass_road", [[They go by.

It's a long time, nine thousand. You sit there with your knees up. They split, a yard in front of you, and they close up again behind, and there's just boots, and the rain, and not one of them looks. You'd been told. It's a good rule. There was a whole company that froze.

Fourth Street's gone. Fifth's gone. You can see the end of it coming up, where the carts are.

And then there's a pair of boots that's stopped.

They're not very big. You look up. He's got the horn under his arm, and he's shaking all over. You can see his foot trying to go. "I can't," says Tib. "It's the rule. I've only stopped because I've got a stone in it." He's got tears and rain running off the end of his nose. "Have you got a stone in yours?"

"Yes," you say. "It's a big one. I might be some time."

He sits down like a tent.

There's a man walks right into the back of him. He says, "Mind out," and he stops as well, he's got to; and there's somebody walks into him. There's a sock comes down in the mud. "I went by," he's saying. It's the one with the needles. He isn't saying it to you. "I heard him. He said my name, and I went *by*." He gets down, with his great hands on his knees, a bit at a time. "Not this one," he says. "I'm not going by this one."

It goes up the road, away from you. You can hear it. It's like a wall coming down, very slowly, a brick at a time. It goes right up over the hill, and out of sight. It's got to the front, because there's one man standing up, in the whole of that valley. He's got his hands behind his back.

"Well, sir?" somebody calls out. "Are we there?"]],
	{ { "Wait, and let him say it himself", "He looks at all of them. You can see him try to think of an order. \"I haven't the least idea where we are,\" says Corrin Ash. \"I'm so sorry. I never have.\" And he sits down in the road. There's a moment when it's just the rain. And then there's somebody starts to laugh, about a mile away.", "mf_gs_end", 8, { insight = 7, flag = "mf_he_said" } },
	{ "Tell Tib to play the one that isn't an order", "He's got no breath. It comes out all wet, and wrong. But you taught it to somebody, or somebody did; it's gone all round that camp by the back way, and there's hardly a man there who hasn't got it. They don't sing. They sort of hum. You'd think that the hill was warm.", "mf_gs_end", 8, { insight = 6, flag = "mf_tib_played" } },
	{ "\"No,\" you shout. \"Which way's yours?\"", "Nobody moves. And there's an arm goes up. It's pointing back, over the river. There's one that points the other way. They go up all along the road, hundreds of them, and then it's all of them. There's no two the same. It looks like a wood in the winter.", "mf_gs_end", 9, { insight = 8, flag = "mf_arms" } } } },

-- afterwards
{ "mf_days", "The Life You Chose", "roadside_camp", [[It's an ordinary morning. There's a kettle on.]], {
	{ "See who's at the door", "There's generally somebody.", "mf_days_go", 2, { insight = 1 } },
	{ "Take the day as it comes", "It gets along without you. You'd be surprised how good it is at it.", "mf_days", 1, { insight = 2 } } } },
}

M.ends = {}
M.join = {}
M.turn = {}
return M
