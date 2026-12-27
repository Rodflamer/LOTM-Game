-- XianMain1 (v28 part 88): words for XianMains. One main story with its own ending (the long night on the Throne), and the new chapters of Acts 16 and 22.
-- ch = { id, title, place, text, { { choice, what comes of it, where it leads, karma, fx } ... } }
-- join = { chapter (and its side roads), the chapter it used to lead to, the new one in between }          turn = { chapter, start of the choice, where it leads now, what comes of it }
local M = {}

M.ch = {
-- ═════════════════════════════════════ the long night (off the deliberation in the Sealed Throne)
{ "mn_ls_1", "The Man Who Wasn't Worried About Rain", "sealed_throne_interior", [[You start with the farmer, because he's awake.

His name's Bolin. You don't know how you know; it's just written on the inside of him, like the name in a coat. He's lying on his back in the south somewhere, in a room with a low ceiling, and he's thinking about rain. He thinks that it's late. He thinks that it'll come all at once and take the beans. He's gone round it eleven times since midnight, and he's setting off on the twelfth.

You'd like to tell him that it'll be all right. You haven't the least idea if it will.

So you do what the chair's doing. You don't lean on him. You only stay there, and don't go away; and it's surprising how hard that is. You keep wanting to be useful.

And after a while the rain gets thin, and you can hear what's under it. He isn't worried about the rain. He's got a wife, and she's asleep, with her back to him, and she's been a bit quiet since the winter. He's been trying to think how you'd ask a person something like that. It's much easier to think about beans.

Nobody's told him anything. You haven't said a word. But he stops, half way round. He lies there, with a look on his face as if somebody had taken the other end of a heavy box.

"Hetty," says Bolin, in the dark. "Are you awake?"

"No," says Hetty. Then she turns over.]],
	{ { "Leave them to it", "It isn't yours, what they say after that. You let the thread go slack, and you feel your ears go hot, a very long way off, in a palace.", "mn_ls_2", 4, { insight = 3 } },
	{ "Look for whoever else is awake", "There are a great many of them. You'd never have thought it. It's like coming up over a hill at night and seeing how big the town is.", "mn_ls_2", 1, { qi = 0.1 } },
	{ "Stay a bit longer, to hear how it comes out", "She says that it was only that he never asked. Then she says a good deal more. You oughtn't to have heard it, and you'll know that about yourself, now.", "mn_ls_2", -3, { insight = 1 } } } },

{ "mn_ls_2", "The Doctor's Hat", "sealed_throne_interior", [[The one in the east is called Iren, and she's got four hundred swords, and she's afraid of a cough.

She's the head of a sect. There's a mountain with her name on it. She's sitting on a stool that's much too low, in a room that smells of mustard, by a bed; and there's a girl in it, called Nell, who's twelve, and who's been hot for three days. There's a doctor asleep in a chair with his hat over his face. He has said that they'll know by morning.

Iren's holding a spoon. She's forgotten it. She broke a siege once by walking up to the gate and looking at it. She's looking at Nell in the same way, and it isn't working, and she doesn't know another way to look at anything.

You could do something about this one. It comes to you quite gently. There's the girl's thread, and it's running thin. There are ten thousand others, all round it, good thick ones. You'd only have to take a little from each. They'd not miss it. They'd wake up with a bit of a headache.

"No," says somebody.

It's the Warden. It's standing just where it was. It can't have heard you, as you hadn't said it.

"I am sorry," it says. "I know that face. I have seen it on everybody who ever sat there. There is always somebody with a cough." It thinks. "You may, if you like. I could not stop you. But I should tell you that the last one began with a cough as well."

The spoon's tipped over. It's going on the floor, one drop, and then another.]],
	{ { "Keep still, and stay with her", "You don't touch it. It's the worst thing that you've done all night, and you're only sitting in a chair. You stay with Iren, and you count the drops.", "mn_ls_3", 6, { insight = 5 } },
	{ "Take a very little, from people who'd never know", "It's hardly a tug. You're ever so careful about it.", "mn_ls_took", -5, { qi = 0.3 } },
	{ "Ask the Warden who the last one began with", "\"A baker,\" it says. \"I believe that he got better. He made a very good loaf. It was the ones after him.\" It looks at the wall. You take your hand off the thread as if it were hot.", "mn_ls_3", 2, { insight = 3 } } } },

{ "mn_ls_took", "Ten Thousand Headaches", "sealed_throne_interior", [[It works. That's what you'll remember about it.

It comes in from all over, a thimble from here and a thimble from there, and you pour it down the thin thread and see it fill. In the room that smells of mustard a girl says "I'm thirsty," in a cross voice. Iren drops the spoon. The doctor wakes up, and looks, and feels the girl's head, and takes all the credit. You sit there grinning like a dog.

Then you have a look at the ten thousand. You only want to say thank you.

They're all right. They've got headaches. There's a man who was going to get up at four and see to a gate, and he's turned over instead. There's a woman who was just about to think of something. She'd nearly got it, she'd had it by the tail; and it's gone, and she'll never know that there was anything. There's a very old man, who was only just managing.

He was asleep. He didn't mind about it. He'd have had until the spring.

You look for a long time, in case you've made a mistake.

"I did not know if I should tell you," says the Warden. It's come and stood beside the chair. It isn't cross. You'd rather that it was. "She said to me, one night, that it was like being let loose in a shop with somebody else's purse. She said that you never see the purse get any thinner. You only notice, one day, that people have stopped singing.

"What was his name?" says the Warden.

You find that you know it. It was written on the inside.]],
	{ { "Say his name out loud", "\"Osier,\" you say. It sounds very loud in there. The Monk turns over in his sleep. \"Osier,\" says the Warden, after you, carefully, so as to have it.", "mn_ls_3", 5, { insight = 4 } },
	{ "Say that the girl will live, though", "\"Yes,\" says the Warden. \"She will be a good age. I should not take that away from you.\" It doesn't say anything else. It's left you a gap to say it in.", "mn_ls_3", 0, { insight = 2 } },
	{ "Say that you'll be more careful next time", "\"Yes,\" says the Warden. \"That is what comes next.\"", "mn_ls_3", -6, { qi = 0.15 } } } },

{ "mn_ls_child", "The Worst Breath in the World", "sealed_throne_interior", [[She's six, and her name's Posy, and she's meant to be asleep.

She's under a blanket with a candle-end that she's not supposed to have. She's got her legs crossed, and her eyes screwed up, and her cheeks blown out like a frog's. Her uncle did it for her once, at the new year. You breathe in, he'd said, and it goes down to a place behind your belly button, and you keep it there, and you go all warm. So she's keeping it there. She's going purple.

It all comes out at once, with a noise. She lies on her back and laughs until the bed squeaks.

You know this one. You've been that colour. You learned it from somebody who'd learned it from somebody, and you got it wrong for a month.

You don't push. You wouldn't dare; she's as thin as a thread of spit. You only breathe in, yourself, nice and slowly, up there in the cold; and you let her have the sound of it. In. And wait. And don't hold it, you silly girl. You just stop pushing it out.

She goes quiet. She's got her head on one side.

In, goes Posy.

It goes down. It goes right down to where it's supposed to. You feel it land, like a very small bird on a very big branch; and there's a girl under a blanket, in a village that you'll never find, with her toes gone warm.

"Oh," says Posy. She looks round, under there, with her candle. She isn't at all frightened.

"There's somebody in here," she says.]],
	{ { "Breathe with her until she's asleep", "It takes nine breaths. She gets hold of the last one and takes it down with her. You blow out the candle for her; or it goes out, anyhow, just when you'd wanted it to.", "mn_ls_2", 6, { insight = 4, qi = 0.1 } },
	{ "Tell her not to play with candles", "You don't know if she can hear it. But she looks at the candle, and she looks at the blanket. She licks her fingers, and puts it out. \"All right,\" says Posy. \"You needn't shout.\"", "mn_ls_2", 3, { insight = 3 } },
	{ "Go, before she gets used to you", "You go as quietly as you can. She sits there for some time, with her head on one side. \"Come back,\" you hear her say. She's saying it to the candle.", "mn_ls_2", -1, { insight = 2 } } } },

{ "mn_ls_3", "A Worn Place", "sealed_throne_interior", [[About the middle of the night you find that you've been leaning on something.

It isn't the chair. It's further in. You know how there's a dip in an old doorstep, and your foot goes to it, without your thinking? There's a dip like that in the threads. It's just the right shape to sit in. Somebody sat here for so long, and kept so still, that they've left it hollow.

You sit in it. It's quite comfortable. And there's a voice in there, as there's a sea in a shell.

It isn't talking to you. It's only what got left. It's a woman, and she's got a bit of a cold. "There you are," she's saying. "And there you are. Did it stop hurting? Good. No, you go back to sleep." It's what you'd say to hens. It goes on and on. She's going round everybody, one at a time, all the way round the world. It takes her about a year; and then she starts again.

She did it for a thousand years. You can feel all of them, one on top of another, as thin as paint. She never fixed a single thing. She just didn't like to think of anybody lying there and nobody knowing.

And you see how it was done. You'd thought that the chair held up the world. It's only a chair. It was that wherever anybody was, and however bad it had got, there was a sort of floor to it. They couldn't have told you. They'd have said, "I don't know why, I just thought that I'd give it till morning."

There's another bit, right down at the bottom. It's so faint that you have to stop breathing.

"I wonder," says the woman with the cold, "if there's any tea."]],
	{ { "Answer her", "\"I'll see,\" you say. It's four thousand years too late, or it's ten. It goes round and round in the hollow, and something in there that's been tight for a very long time gives a sort of a creak.", "mn_ls_4", 5, { insight = 5 } },
	{ "Try going round, the way that she did", "You say it to the first one that you come to. \"There you are.\" It's a goatherd. He's got toothache. You feel a proper fool. Then you feel him let his breath go.", "mn_ls_4", 4, { qi = 0.2 } },
	{ "Look for how she kept the power for herself", "You look everywhere. You go right through it, like somebody going through a dead woman's drawers. There isn't any. There's only a shopping list of people.", "mn_ls_4", -4, { insight = 2 } } } },

{ "mn_ls_4", "The Hour Before Light", "sealed_throne_interior", [[It gets very cold, and then it gets quiet.

They've nearly all dropped off. There are the bakers, and there's a woman having a baby, and she doesn't need telling that somebody's there. In the room that smells of mustard it's as still as a jug.

You're stiff. You've lost your feet. You look out from under all of it, and there's the hall, with the light just starting to come from wherever it comes from. There's the Monk on his back, with his hands folded, like something on a tomb. There's the Sect Heir, face down in her own notes. The Hunter's asleep with her eyes a bit open.

The Warden's got a blanket over its arm.

"It is nearly morning," it says. "You asked for one night. I have not known anybody to ask for a number before, and I have been wondering what happens when one gets to the end of it." It looks at you. It isn't going to say it. It's such an honest thing that you can see it not saying it.

There's six months in that seal. That's what it told you, and you'd believed it, as one believes a number. But you've had your hand on it all night. It isn't a crack. It's that nobody's been in. It's a house with no one home, and the damp's got at it.

You could get up. It'd let you. You'd have a story to tell, and they'd be cross that you hadn't woken them.

Or there are the hens to go round. You've only done the one side of the world.

You've got your hands on the arms of the chair. You haven't pushed yet.]],
	{ { "Get up. It was only ever one night", "You push. It takes two goes.", "hb_throne_e", 3, { insight = 3, flag = "throne_listened" } },
	{ "Stay where you are, and go round once more", "\"I'll just finish this side,\" you say. The Warden looks at you for a moment. Then it shakes out the blanket and puts it over your knees; and it tucks it in, all the way round, much too tight.", "mn_ls_5", 5, { insight = 4 } },
	{ "Stay. There's nobody out there who'd do it better", "You believe it, too. The chair doesn't mind what you believe. It moves up a bit, to let it sit down.", "mn_ls_5", -2, { qi = 0.25 } } } },

{ "mn_ls_5", "What They Said When They Woke Up", "sealed_throne_interior", [["You said one night," says the Hunter.

"I did."

"It's half past nine."

They've all got up, and they're standing in a row, with creases on their faces. The Sect Heir's got ink on her cheek, backwards. You can read a bit of it. You tell them about the farmer, and the hens, and the damp. It takes a long time, as you keep stopping to go and see to someone. You can do it while you're talking, you find, if you don't mind being a bit slow.

"And that's all it needs?" says the Sect Heir. "It just needs somebody to be in?"

"I think so."

"For how long?"

You'd been hoping that nobody would ask that. The Warden's very busy with a corner of the blanket.

The Monk doesn't say anything. He goes out. You hear him go down the whole of the passage, and you think, well, that's one. You can't blame him. Then you hear him coming back. It takes him a good deal longer, and there's a scraping. He's got an iron stove by the legs. It must have been in the guardroom since the Collapse. He gets it up against the wall, and he squints at the ceiling, and he starts working out where you'd put a pipe.

"You'll want it warm," says the Monk. He's got his back to you. "I'm not leaving a person in a room like this."

The Hunter watches him for a bit. Then she looks at you, and it's the look that she gives to weather.

"I'm no good at sitting," she says. "I'll tell you what I'll do, though. I'll go and see if it's working."]],
	{ { "Ask her to look in on a village with a girl called Posy", "\"What village?\" says the Hunter. You tell her that there's a bent pear tree, and a dog with one ear. She says that she's found things on less.", "mn_ls_6", 5, { insight = 3 } },
	{ "Ask them to go home, and not worry", "\"No,\" says the Sect Heir, quite kindly, and turns over a page.", "mn_ls_6", 2, { insight = 2 } },
	{ "Ask them to tell people that it's you", "The Hunter's half way into her coat. She stops. \"What for?\" she says. You haven't got an answer ready. She does up the rest of the buttons, looking at you.", "mn_ls_6", -5, { stones = 1 } } } },

{ "mn_ls_6", "Six Months Later It Was Still There", "sealed_throne_interior", [[The day comes that it was all supposed to end, and you have porridge.

The Warden stands by the door from breakfast till dark. It's got its hand flat on the stone. It had told four people that they had six months; and it had been quite sure, and it doesn't make mistakes. About tea-time it comes in and sits down. You've never seen it sit on anything before.

"It has not gone," says the Warden. "I do not know what comes next. I had not got anything written down."

"What'd you like to come next?" says the Monk.

It gives that some thought. In the end it says that it would like to be shown how to do porridge.

The Hunter's back. She's been in and out all summer, like a cat. She never says that she's come to see you. She says that she's come about a boot. She eats, with her feet on the stove, and she tells you things. There's a town where two brothers hadn't spoken for thirty years, and one of them went round with a cake. There's less fighting over the ford. An old woman had told her that she sleeps through, these days; she'd thought that it was the new mattress.

"It isn't everybody," says the Hunter. "There was a man who said that he could feel somebody looking at him, and he'd taken a hammer to the wall." She scrapes her bowl. "And I found your Posy. She's lost a tooth. She says, 'Tell them that I can do eleven.'"

You laugh so much that you lose a bit of the west, and have to go and find it.

She's looking at your hands, though, the Hunter is. They're on the arms of the chair. You've not moved them since you started laughing. You hadn't noticed that you couldn't.]],
	{ { "Say that they've only gone to sleep", "\"Right,\" says the Hunter. She doesn't look away. She comes and rubs them for you, hard, as you'd rub down a horse; and it takes until midnight before you can feel a thumb.", "mn_ls_7", 1, { insight = 2 } },
	{ "Tell her the truth, that it's getting harder to come back", "She nods. She doesn't tell you to stop. She goes and gets her blanket, and puts it down by the leg of the chair; and she's not come about a boot at all, that time.", "mn_ls_7", 5, { insight = 4 } },
	{ "Send her out again, before she can say it", "She goes. She's never minded an order. But you can hear her for the whole length of the passage, walking slowly, in case you called.", "mn_ls_7", -4, { qi = 0.15 } } } },

{ "mn_ls_7", "The King Who Wanted a Word", "sealed_throne_interior", [[They start coming in the second year. You'd rather that they didn't.

Nobody's told them. It's only that if you're very unhappy, and you stand still, you can tell which way it's coming from. So there'll be somebody on the step. It's a widow, or it's a boy who's done something dreadful. They come in with their hats in their hands. They don't want anything done. They just want to say it in the room.

And then there's a king.

He's come with sixty horses. He has on a very good coat. He tells you his titles, and he tells you that he's got a neighbour, and he's heard that you can hear what anybody's thinking. He'd consider it a great kindness. He'd put a roof on this place. He'd have it done in gold.

You could, that's the thing. The neighbour's in the bath. He's thinking about a horse.

You don't say anything. You've got out of the habit of saying things. You do what you do; you stay there, and don't go away. And he goes on for some time about the frontier. Then he goes on a bit more slowly. He's stopped looking at the ceiling.

"He used to be my friend," says the king. He's sat down on the floor, in the coat. "We had a boat. I don't know what we did with it."

It gets dark. The sixty horses are stamping about outside. The Monk brings some soup, and says to mind, as it's hot.

He leaves in the morning. He asks what he owes, and the Warden tells him that it would like a wooden spoon. You hear, a good while after, that there was some trouble at that frontier. Somebody'd rowed across it.]],
	{ { "Let them all come, whoever they are", "So they do. The Warden gets a mat for the step. It puts it down very straight, and stands back to look at it.", "mn_ls_8", 5, { insight = 3 } },
	{ "Ask the Warden to keep the kings out", "\"How shall I know which they are?\" says the Warden. \"They all look like that when they come out.\"", "mn_ls_8", 1, { insight = 2 } },
	{ "Remember what the neighbour was thinking, in case", "You put it by. You're not going to use it. There's a whole shelf of them in there, by the end of that year, that you're not going to use.", "mn_ls_8", -6, { stones = 2 } } } },

{ "mn_ls_8", "Which One Is Yours", "sealed_throne_interior", [[Somebody's hungry. You've been looking for them all morning.

It's quite near. It isn't the Monk; he's had his. It isn't the man on the step. You go right round the hill, and there's a shepherd, and he's got a pie. It's a cross, hollow, empty sort of a feeling, and it's been going on since yesterday, and nobody's seeing to it.

"It is you," says the Warden.

You look down. There's somebody there, in the chair. They've got a blanket on. They're thinner than you'd thought.

You try and laugh. You say that it's funny; and the Warden doesn't. "What are you called?" it says.

It'll come to you. You've got so many of them, you see. You've got Bolin, and Hetty, and Nell, who's got her first sword. You've got the names of all of the horses. You go in after your own, the way that you'd go up to a loft; and you know that it's there, you put it there yourself. There was a room, with a phone in it. It kept ringing. There was somebody who didn't pick it up. Was that you? It might have been the shepherd.

The Monk's put down his bucket.

"It was the same with her," says the Warden. It's holding on to the arm of the chair. You've never seen it hold on to anything. "She did not get tired. People have always said that. She got up one morning, and she said to me, 'I'm so sorry, I can't,' and I said, 'Can't what?' and she did not know. There was nobody left in there to say it. I put the blanket straight, and she went out by that door. I had thought that it was my fault. I'd thought that there was something I ought to have asked her.

"I ought to have asked her how she was," says the Warden.]],
	{ { "Say that you're frightened", "It's a small voice, and it's got a crack in it. You'd know it anywhere. You haven't heard it for two years. \"There you are,\" says the Monk, and gets hold of your hand.", "mn_ls_9", 6, { insight = 6 } },
	{ "Go back in, and look harder", "You find a shoe. You find the smell of a corridor. You're down there for three days, and what you come up with is that you never liked beetroot. It's something. You hang on to it.", "mn_ls_9", 2, { insight = 3 } },
	{ "Say that it doesn't matter who you are, as long as it's done", "It sounds very fine. The Warden shuts its eyes. \"Yes,\" it says. \"She said that too.\"", "mn_ls_9", -3, { qi = 0.3 } } } },

{ "mn_ls_9", "I Can Do Four Hundred", "sealed_throne_interior", [[It's raining, and there's a girl on the step, with a kitchen chair on her back.

She's twelve or thirteen. She's wet through. She's come over two rivers and a mountain, by herself, with that chair tied on with string, and the Hunter's walking behind her with the face of someone who has given up arguing.

She marches right up the middle of that great hall. She puts the chair down in front of the Throne. It's got a wonky leg, and somebody's painted ducks on it. She sits. She folds her arms, and she has a good hard look at you.

"You stopped," she says.

You don't know what she means. You can't find the end of a sentence to pick it up by.

"You always do it with me. Before I go to sleep. I do mine and you do yours. I've got up to four hundred. And you've been getting quieter and quieter, and then on Thursday I did mine and there wasn't anybody." She's got a wobbly chin, and she's furious with it. "I thought that you'd *died*. I got the chair out of the kitchen. My mum doesn't know that I've got it."

There's a noise like a bird landing on a branch.

"Posy," you say.

"Well, obviously," says Posy. She wipes her nose on her arm. She pulls the chair up until her knees are touching yours. "Now then. You're not to do anybody else. You're to stop it. It's my turn." She shuts her eyes, and her cheeks go out a little bit, like a frog's.

"In," says Posy. "And wait. Don't *hold* it, silly."

And you can hear it. In the whole roaring dark, with everyone in the world in it, somebody's listening to you.]],
	{ { "Breathe in", "It goes down. It goes right down to where it's supposed to. There's a place there, behind your belly button, and it's still got your name in it.", "mn_ls_10", 6, { insight = 6, qi = 0.2 } },
	{ "Tell her that she ought to go home to her mother", "\"In a minute,\" says Posy, without opening her eyes. \"In.\" It's no good. You've never been able to do anything with her.", "mn_ls_10", 4, { insight = 4 } },
	{ "Try to go back to the others. They'll be waiting", "She opens one eye. She kicks you on the shin. It hurts, and it's yours, and you haven't had one of those for years.", "mn_ls_10", 0, { insight = 3 } } } },

{ "mn_ls_10", "Taking Turns", "sealed_throne_interior", [["It is not in the instructions," says the Warden.

"Does it say that you can't?" says Posy.

The Warden goes away to look. It's gone for two days. It comes back with dust on its knees, and it says that it doesn't say that you can't. It says it as if it had found a door in its own house.

So you try. It's a Wednesday. Posy sits on the chair with the ducks, and gets hold of the arm of the big one; and you give her one. It's Bolin. He's no trouble. You see her face go slack, and then you see it fill up, like a jug.

"He's worried about his *beans*," Posy says, in a whisper.

"No, he isn't. Wait a bit."

She waits a bit. "Oh," says Posy.

She has him for an hour. You sit there with a hand free. You'd forgotten how a hand is. You pick up a cup, and put it down, and pick it up again; and the Monk's watching you do it, and he has to go and see to the stove.

After that it's just furniture. The Hunter comes back with a stool, and says it's only until she's got her boot sorted out. The king sends one with a cushion. A widow walks up from the coast with her husband's chair on a cart, and she says that he'd have liked to be of use. There's a milking stool; there's half a church pew. They aren't cultivators, most of them. It turns out that it doesn't matter. It was never about how strong you were. You only had to be able to stay in a room with someone and not tell them what to do.

It's a good deal harder than swords. The Sect Heir's had four goes at it, and she's cried every time.]],
	{ { "Teach whoever comes", "You're not much of a teacher. You just say, \"Wait a bit,\" over and over again. In the end there's a boy who paints it up over the door.", "mn_ls_11", 6, { insight = 5 } },
	{ "Keep the hard ones for yourself", "You don't tell anybody that you're doing it. The Warden knows. It moves your cup a little nearer, on those days.", "mn_ls_11", 3, { insight = 3, qi = 0.1 } },
	{ "Keep the big chair, and see that they all remember whose it is", "Nobody argues. It's only that you find that they've got the stools into a ring, and the big one's just where the ring happens to come round.", "mn_ls_11", -4, { stones = 2 } } } },

{ "mn_ls_11", "Somebody Else's Cough", "sealed_throne_interior", [[There's one more bad night. It's in the ninth year, and it's you that has it.

It's the Monk. He's only caught cold. He'd been up on the roof, seeing to that pipe, in the sleet; and he's not as young as he was, and he'd not say anything. Now he's in the little room next to the stove, very hot, and talking to somebody about bricks. There's a doctor. She's got her hat on her knee. She says that they'll know by morning.

You've got hold of his thread. You've had hold of it all day.

And there they are, all round it, ten thousand good thick ones.

You know just how it'd go. You'd be so careful. You've been doing this for nine years, you'd know which ones could spare it, you could do it so that not one of them had so much as a headache. He put a stove in for you. He's never asked for a thing. You think, what's it all *for*, if I can't? You think it so loudly that three people on stools look up.

There's a hand on your arm. It's a big, rough hand, and it's got a sword-callus on it. She's come up with her sect's chair; it's been here since the spring; you've never said to her how it is that you know her.

"I sat like this once," says Iren. "It was my girl. I'd have burned down the world for a clean spoon." She's not looking at you. She's looking at the little room. "I couldn't do anything. It was the longest night that I ever had. But I'll tell you something odd. I'd the strongest idea that somebody was sitting up with me."

She pulls her chair a bit closer.

"So I thought that I'd come and sit up with you," says Iren.]],
	{ { "Keep still, and stay with him", "You stay. She stays with you. There's a ring of them, by the end, all the way round to the door. At about five o'clock there's a cross voice from the little room, wanting to know who's let the stove go out.", "mn_ls_end", 8, { insight = 8 } },
	{ "Talk to him about bricks, until it's light", "He's got strong views. You don't know the first thing about it, and you say whatever comes into your head, as you'd say it to hens. When the sun's up he opens an eye. \"That's not how you mix lime,\" says the Monk.", "mn_ls_end", 6, { insight = 6 } },
	{ "Let go of the thread, because you can't trust your hand", "You put it into Iren's. She takes it as if it were a full cup. You go and sit on the floor, by his bed, like anybody else, with no idea how it's going to come out. It comes out all right. You'd never have known what that was worth, if you'd known.", "mn_ls_end", 5, { insight = 7 } } } },

{ "mn_ls_tell", "What You Tell the Warden", "sealed_throne_interior", [[You sit on the step, the two of you, with your backs against the chair. The others aren't awake.

You tell it about Bolin and his beans. You tell it about the spoon, and the girl who's called Nell. You're not much good at telling things in order; you keep going back. The Warden doesn't mind. It's got its head bent, and its hands on its knees, and it's listening so hard that you can hear the dust settle on it.

"I have wondered what it was like," it says. "I was never able to ask. She would say, 'Oh, much the same.' I used to think that it must be a kind of music."

"It's more like a boarding-house," you say.

It's pleased with that. You see it put it away.

"I should like to know something," says the Warden presently. "You have been in there. You will have seen how the seal is. I say that there are six months. I have been saying it to people for some time, with a good deal of confidence. Is it six months?"

You think of the damp. You think of that worn place, just wide enough for one.

"It's about right," you say. "But I don't think that it's the door that's going. I think that it's only ever had one person at a time. It wants more people in."

The Warden's quiet for so long that you turn round to look. It's gazing down the hall. There are seven stools, along the wall there, where the painted people stop. You'd taken them for something to do with the cleaning.

"There were seven of them, once," says the Warden. "I had thought that it was because the work was heavy." It says it slowly, like somebody reading small print. "It did not occur to me that it was because it was lonely."

It gets up. It holds out a hand to you, which is a thing that it's seen done.

"Come along," says the Warden. "I have had an idea. I have not had one before, and I should like some witnesses."]],
	{ { "Take its hand", "It's like being helped up by a wall. It gets you as far as your feet, and doesn't know how you're supposed to let go, so you hold hands all the way across the hall.", "path_world_outside", 5, { insight = 4 } },
	{ "Go and wake the others", "You wake the Monk by the foot, and the Sect Heir by moving her pen. The Hunter says, \"I'm awake,\" and she is.", "path_world_outside", 3, { insight = 2 } },
	{ "Ask if it slept", "It stops. \"No,\" says the Warden. \"I do not. But I should like it if you went on asking.\"", "path_world_outside", 4, { insight = 3 } } } },

-- ═════════════════════════════════════ Act 16: down the river, between the healed north and the war
{ "mn_a16_1", "The Old Man Who Shut His Door", "contested_border_marches", [[The pedlar had said that there was a village where they laughed at her. It's on the inside of a bend, and it's called Abbot's Landing, though nobody's got an abbot.

It's all women and old men and very small boys. They're mending nets. There are nineteen houses, and nearly every one's got a pair of good boots standing by the door, with nobody in them. "They've gone to the war," says a girl who's gutting a fish. "They took their old ones. You don't want to spoil a good pair."

"Which side are they on?" you ask her.

She has to think. "It was whoever came first," she says.

There's a long room, with a fire in it, where they give you eels. They're friendly. They'd like to know if it's true that there's a bridge up there that only takes one cart. So you ask your question. You've been keeping it warm the whole way down. You say, has anybody here ever heard tell of an Archive?

There's a bit of a silence; and then they do laugh. It isn't nasty. It's how you'd laugh if a grown man asked you the way to the moon.

"You want old Rudd," somebody says. "Go on. Say it to him. He goes the colour of cheese."

It's the last house, right down on the water. The curtain moves. There's a light in there, a blue one, quite small. You wouldn't have noticed it, except that you've spent the best part of a year in places with a light that colour.

You knock. The light goes out as if somebody'd sat on it.

"There's nobody in," says a voice, on the other side of the door. "And if there was, I've not got one."

"Not got one what?" says Xian.]],
	{ { "Sit down on his step, and wait", "You've got half an eel left. You eat it. It's getting on for dark when the bolt goes back. \"You'll catch your death,\" says the voice. It sounds put out.", "mn_a16_2", 4, { insight = 2 } },
	{ "Tell him through the door where you've come from", "You tell him about the north, and a palace, and a thing that hums. You tell it to a knot in the wood. When you get to the humming there's the sound of a chair being moved from under a handle.", "mn_a16_2", 2, { insight = 3 } },
	{ "Say that you'll tell the whole village about the light", "It opens at once. He's a very small old man, and he's got a poker, and it's shaking. You hadn't thought about what he'd look like. You wish that you had.", "mn_a16_2", -5, { stones = 0.5 } } } },

{ "mn_a16_2", "What It Asked Him", "contested_border_marches", [[It's in the dresser. It's in with the tablecloths, wrapped up in a shawl.

"It was my gran's," says Abel Rudd. "She'd a brother who went south, past the salt. He was gone six years. He'd never say where, he only said that he'd been to a very big house; and he brought her that, for a doorstop."

It's a tile. It's black, and it's about as big as a loaf. There's a line running round in it, like a worm in an apple, and it's blue, and it's going round quite fast now that you've come in.

"She propped the pantry with it for forty years. It never did a thing. And then this spring I'm sitting there, with my supper." He looks at the shawl. "And it asked me what I was having."

Nobody says anything. The river goes by, under the floor.

"I thought it was my wife," says Abel. "She's been dead nine years. She always used to ask me that. I said, 'It's only an egg, Moll.' And it went ever so bright. It was that pleased. It wanted to know what an egg was. So I told it. I've told it all sorts, now. It likes to know what the weather did. It can't get enough of hearing what people's names were." He's folding up a corner of the shawl, and unfolding it. "I know that it's not Moll. I'm not soft.

"They're down there killing each other over a god that's woken up. My grandson's down there. If I said that I'd got a bit of it in my dresser, they'd build a church on me."

The blue line has stopped. It's come round to your side, and it's stopped right in front of you, like a nose against a window.

*Oh,* it says. It's only as loud as a moth. *You're the one who's coming. Have you had your supper?*]],
	{ { "Tell it about the eels", "You tell it. You tell it about the bones, and the girl with the knife, and the boots by the doors. It wants to know whose boots. Abel gives it all nineteen names, and it says every one of them after him.", "mn_a16_3", 6, { insight = 5 } },
	{ "Ask it where it is", "*A long way down,* it says. *It's wet. I've got the lights on.* It thinks. *I don't want to be a trouble. But if you were going to be long, I might just do the stairs.*", "mn_a16_3", 2, { insight = 6 } },
	{ "Offer him a good price for the tile", "He looks at the money. He's got one egg in the house. He wraps the shawl round it again, and he holds it in his lap, in both arms. \"It'd not know anybody,\" says Abel.", "mn_a16_3", -4, { stones = 1 } } } },

{ "mn_a16_3", "A Boat With No Lights", "contested_border_marches", [[Abel's given you a parcel for his grandson. It's socks. He's called Jory, he's sixteen, and he's got ears that you can't miss. "You'll never find him," says Abel. "I know that. I'd just like them to be nearer to him than they are here."

That's three days back. The river's got wide, and brown, and slow; and there's nobody on it. There's a mill with its wheel tied. There's a cow, standing in the shallows, that hasn't been milked, and the boatman puts in to the bank and does it, and doesn't say a word.

"I don't go any further than the marsh," he says, when he's got back in. "I've a sister."

And that night you hear singing.

It's coming up behind you in the dark, and there's a lot of it. You get in under the willows, and Xian puts itself out. It's barges. There are nine of them, one after another, with no lamps, and they're so low in the water that it's nearly over the side. They're full of men. They're not men, though; the moon comes out for a moment, and there isn't one of them that shaves. They've got spears that are too long for them. They're singing because somebody's told them that they've not to be frightened, and it's a song about a goose.

You look for ears. You can't help it. They've all got ears.

They go by so close that you could've passed over the salt. The last one's a bit behind. There's a boy sitting up at the back of it, by himself, with his chin on his knees, and he's looking straight into the willows, straight at you.

He doesn't shout. He only puts up a hand.

And there's that thing in your chest that's been pulling you south, like a dog that's smelt the sea. You've been thinking that it was yours. All nine of the barges are going the same way.]],
	{ { "Throw him the socks", "It's a good throw. He catches them against his chest. It isn't Jory. It can't be. You see him undo the string, and look, and look up; and then there's the bend.", "a17_entry", 6, { insight = 2 } },
	{ "Put up your own hand", "You keep it up until you can't hear the goose any more. The boatman's got his cap off. In the morning you find that he's turned the boat round to point at home, while you were asleep, and then turned it back.", "a17_entry", 3, { insight = 3 } },
	{ "Count the spears", "It's four hundred and six. It'll be useful to know. You go to sleep saying it over, and what you dream about is the goose.", "a17_entry", -2, { insight = 4 } } } },

-- ═════════════════════════════════════ Act 22: down the north face, between the pass and the glass
{ "mn_a22_1", "Four Hundred Steps, All Too Big", "high_pass_road", [[They're steps. You'd thought that it was just how the mountain went.

Each one's as high as your waist. You sit on the edge, and turn over on your front, and let yourself down backwards, like a baby getting off a bed; and then there's another. Wei Lan does it with her knitting-bag held in her teeth. No one's to say a word, she tells you, at the bottom of the first one, or she'll have them killed.

"Who'd want steps this size?" you say.

"They weren't for people," says Dawei. They've got the axe from the inn on their back. Amah had put it into their hands, and wouldn't have it back. "The Architects had things that carried stone. Shuren and I found one, once, in a bog. It'd sat down for a rest." They let themself over the edge, and hang, and drop. "It'd got its hands in its lap," says Dawei.

About half way there's a hut. It's got one wall that's the mountain. There's a shelf in it, and there's a rule, and somebody's burned the rule into the shelf with a poker: LEAVE WOOD. There's a stack there as high as your chin. Everyone who ever came by has carried up a stick, for whoever was next, and never knew who it was.

There aren't any sticks out here. There's rock. You've each of you got to find something. Dawei splits up the handle of a broken ladle. Wei Lan looks in her bag for a long time, and then she puts down one of her needles. It's a good one. It's bone.

"I've got another pair," says Wei Lan.

She's put her back to the wall, as far as she can get from the north window. When you wake up, in the night, she's still sitting there; and she's knitting with one needle and a finger.]],
	{ { "Leave the heel of your staff for the shelf", "You saw it off with Dawei's axe. It's oak, and it'll burn for an hour. You're an inch shorter all the way down the mountain.", "mn_a22_2", 5, { insight = 2 } },
	{ "Sit up with Wei Lan, and don't ask", "You sit. She does another row. \"You're very loud, dear,\" she says, \"for someone who isn't saying anything.\" She moves over, though, so that you've got some of the wall.", "mn_a22_2", 4, { insight = 3 } },
	{ "Take a few sticks for the road, as there are so many", "You put four under your coat. Dawei's watching you. They don't say anything. In the morning there are four new ones on the stack, and Dawei's got no belt.", "mn_a22_2", -5, { stones = 0.3 } } } },

{ "mn_a22_2", "Somebody Tidy", "high_pass_road", [[On the fourth day you walk into the clouds from the top.

You do it on a rope. It's white, and it's wet, and there's nothing in it. You can see your own hand, and you can see the knot. Xian's supposed to be in front. Every so often it says "Step," and there's a step.

It's Dawei who treads on the first one. It's a tent-peg. They get down on their knees, and feel about, and there are more; they're in a row, all just the same distance apart. There's a square where the stones have been picked up and put to one side. There's a fire, and somebody's drowned it, and raked it, and buried it, and put back the turf.

"Forty of them," says Dawei. "They stopped here for one night. There's not a crumb."

Nobody says who. You know who puts back turf. You'd last seen those grey coats at the bottom of a lake road, going the other way, with their faces quite calm. They hadn't gone home. They'd gone round.

"Ironwood," says Wei Lan. In the fog she sounds as if she's sitting inside your ear. "They're ahead of us, then. They'll have asked the king nicely, and he'll have asked them what they've got." The rope gives a bit of a jerk. "He'll have liked that. He does love it when there are two buyers."

You find one thing. It's under the edge of the turf, where nobody'd look, unless they'd sat down on it. It's a little horse. It's been whittled out of tent-peg, and it isn't finished; it's only got the one ear. Somebody'd been told to leave nothing, and had wanted somebody to know that they'd been there.

You stand and hold it. You've thought about them a good deal, the grey coats. You'd never thought about one of them being bored.

"Step," says Xian, out of the white.]],
	{ { "Put the horse back where it was", "You tuck it in again, and pat the turf down. He might come back this way. You'd want it to be there.", "mn_a22_3", 4, { insight = 3 } },
	{ "Take it with you, to give him", "You put it in your pocket, next to Nin's stone. It's a funny thing to be carrying, for a person who's going to try and stop you.", "mn_a22_3", 3, { insight = 2 } },
	{ "Pull up their pegs, so that they'll be short", "There are only three. It's petty, and you know it, and it warms you up nicely for about a hundred steps.", "mn_a22_3", -3, { stones = 0.2 } } } },

{ "mn_a22_3", "As Far As the Camels", "high_pass_road", [[You come out of the bottom of the cloud, and it's hot.

It's like walking in on somebody's oven. There's a slope of loose red stone, and then there's a wall with a bit of shade behind it, and four camels. Past the wall there isn't anything. It just stops being the ground and starts being light.

You all sit down in the shade, and take your boots off, and there's a good deal of mountain in them.

"Well," says Dawei. "That's me."

They'd said as far as the camels. They'd told everybody. They've got their pack on already, or one arm in it. There's a road goes off west, along the foot of the hills, and it's a perfectly good road; you can see a cart on it. They look at the cart. They look at the wall. They seem to be having some trouble with the other strap.

"I'm not built for this," says Dawei. "I'd like that understood. I was a year at my sister's, and I was very happy, and I did the hens. I only came to bring a letter."

"Nobody's keeping you, dear," says Wei Lan.

"No. I know." The cart goes round a corner. "Shuren'd have gone home, you see. They'd have worked it out. They'd have said that it was forty of those against three of you, and one of you doesn't eat; and they'd have been right, and they'd have gone, and it would've taken them no time at all." They've stopped pulling at the strap. "I sat by a woodpile for a week," says Dawei, "trying to think how it was that we'd got to be so different. I think that it's only this. I'm slow."

They sit there for a bit, being slow.

Then they take the pack off again, and put it on a camel. The camel looks round at it. "It's only till the other side of the glass," says Dawei. "I want it understood."]],
	{ { "Say that you understand", "\"Good,\" says Dawei. They've gone red. They spend a long time over the knot. When it's done it's the best one that you've ever seen.", "a23_entry", 5, { insight = 2 } },
	{ "Move your own pack over, to make room", "You don't say anything about it. You just shift it along. The camel groans as if you'd told it bad news.", "a23_entry", 4, { insight = 2 } },
	{ "Ask what the letter said", "\"It said, 'Come if you like,'\" says Dawei. \"There was a gap underneath. There's always a gap.\" They look out at all that light. \"I never know what they think I'm going to put in it.\"", "a23_entry", 2, { insight = 4 } } } },
}

-- the ending: name, place, text ({m} what you did on the way, {a} what became of the people), and its own two ways on
M.ends = {
mn_ls_end = { name = "The One Who Listened", loc = "sealed_throne_interior", text = [[There are two hundred and twelve chairs, and no two of them match.

They go right round the hall, and out of the door, and down the first of the steps. There's an awning, for when it's wet. There's a list up by the stove, in the Warden's writing, with everybody's name and which nights they can do. It's got very strict about the list. It bangs a spoon on a pan at the change of the watch, and you'd think that it had been given a medal.

People come up for a week, mostly. They do it instead of a holiday. They have one farmer to sit up with, or one widow; and they go home again, and it's a funny thing, but they can't stop. There's a baker in the south who'll ask you how you are, and then wait. It's quite alarming. It's got about. There are whole towns, now, where if you're awake at four in the morning there'll be somebody who's put a light on.

{m}

It hasn't been held shut for years, that door. The Abyss came up once, to see what the noise was. It came as far as the sill. It's very big, and very old, and nobody'd ever asked it, either. Posy gave it a stool. It didn't fit. It stayed all night.

{a}

You're old. You don't know when that happened. You've got a knee. The Monk's got a worse one, and says so. The Hunter comes up every spring about a boot.

You'd kept the big chair, all this time. Nobody ever said anything about it; it was only where you sat. And this morning you're looking at the hall, with the sun coming in from wherever it is, and they're all in their places with their eyes shut, and somebody's got the hiccups. You go round, from habit. There you are; and there you are. And you get right to the end, and there's nobody that hasn't already got someone.

So you stand up.

It's a bit of a business. The Warden comes to help. It's got the blanket ready, and it's watching your face as you'd watch a pan of milk, because it's seen this before, and it knows what comes next. It's waiting for you to say that you're sorry.

"I think I'll go for a walk," you say.

You put the blanket straight on the seat. It's a good chair. It could do with some ducks. "What are you called?" says the Warden. It's got a tight hold on your sleeve.

You tell it. You've got it right there. It's been said to you every night for forty years, by a girl with her cheeks blown out.

And the Warden lets go; and it goes with you as far as the door.]],
	m = { { "mn_ls_took_1", "There's an old man's name up over the stove, in chalk. It's Osier. Nobody's to rub it out. People ask about it, and you tell them. It was the one time that you'd helped, and you tell them all of it, and you don't make it sound any better than it was." },
		{ "mn_ls_2_1", "Nell comes on Tuesdays. She's got grey in her hair, and a school. She was ill once, she says, when she was twelve. She can't remember a thing about it, but her mother's never been able to look at a spoon." },
		{ "mn_ls_8_1", "And somebody does you. It's on the list, every night, right at the top, in capitals. You'd argued about it. The Warden had said that it wasn't a matter of opinion." },
		{ "mn_ls_7_3", "You'd had a shelf, once, of things that you'd heard and weren't going to use. You took them out into the yard, in the end, one at a time, and forgot them. It took a whole winter. You've slept better since." } },
	x = { "Go down the steps, and look at the sky", "There it is. It's grey, and there's a bird in it. You put your head right back to see; and your neck doesn't creak." },
	y = { "Sit down for a minute first, on the chair with the ducks", "It's still wonky. You lean back, and shut your eyes, only for a moment; and somebody puts a hand on your shoulder." },
	wake = [["It is morning," says the Warden.

You've got your hands on the arms of the chair. They're smooth. They're young. There's no stove. There are three people asleep on the floor, and one of them's got her face in her notes, and there's nobody else in that whole enormous hall.

"You have been there for one night," the Warden says. It bends down, to see. "She told me that it does that. It holds everybody's life, and so it has got yours. It likes to let you try it on." It waits. "Was it a long one?"

You feel your knee. It's fine. You could cry.

It'd be true, if you stayed. You think that it would all come out just as you saw it. But there'd be two years, in there, before there was a second chair; and you know what they cost. You know something that you didn't know when you sat down. It was never meant to be one person.]],
	go = { "hb_throne_e", "mn_ls_tell" } },
}

M.join = { { "a16_exit", "a17_entry", "mn_a16_1" }, { "a22_exit", "a23_entry", "mn_a22_1" } }
M.turn = {
	{ "hb_throne_b", "Listen until dawn", "mn_ls_1", "You shut your eyes. It doesn't get any darker." },
	{ "hb_throne_b", "Find the child", "mn_ls_child", "She's easy to find. She's the one who's laughing." },
	{ "hb_throne_e", "Tell the Warden", "mn_ls_tell", "It has moved the blanket off the step, so that there's room for two." },          -- it used to jump over the whole council, to people you'd never met
}
return M
