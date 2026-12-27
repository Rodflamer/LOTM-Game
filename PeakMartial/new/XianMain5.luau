-- XianMain5 (v28 part 93): words for XianMains. The mountain that's still waiting for its post, told to its end, and new chapters for Act 19. The shape is explained at the top of XianMain1.
local M = {}
M.arc = { mn_of = "The Mountain God's Offering" }

M.ch = {
{ "mn_of_1", "A Stone in Your Boot", "outskirts", [[There's a stone in your boot. You sit down on a wall and tip it out.

It's a small grey one, with a white line round it. It's nothing much. You go on; and next morning you put your foot in your boot, and there it is.

You throw it in a pond. It's in there again on the Tuesday, and it's wet.

You try the other boot. You try hanging them up. On the Thursday you sleep with them on. You wake up at an inn thirty miles from the nearest hill, with your laces done up just as you'd left them; and you lie there, and you wriggle your toes, and you say a word that makes the maid look round the door.

"It's only being polite, you know," she says. She's come to do the grate. "My gran used to get them. It's a mountain. They can't very well knock." She has a look at it, on the flat of your hand. "It's when they want a word with you, and they don't like to shout. You should hear what it's like when they shout."

You think about a dish, and about a worn old face on a stone box. You'd been so hungry. It'd run down your chin.

"What happens if you don't go?" you say.

"They get bigger," says the maid.

It's nine days back. You notice, on the way, that it's stopped hurting to walk on. It's as if it had turned itself round, in there, so as to lie the comfortable way up. And whenever you go wrong at a crossroads, it's just a very little bit sharp.]],
	{ { "Go straight up, and say good morning to it", "\"Good morning,\" says the mountain. It takes about a quarter of an hour. There's a goat, half way through, that looks at you as though it were your fault.", "mn_of_2", 4, { insight = 2 } },
	{ "Buy a peach on the way", "It's a perfectly ordinary one, with a bruise. You put it on the dish. You feel the whole hill go quiet underneath your feet. \"Oh,\" it says. \"You shouldn't have.\" You did think that, yes.", "mn_of_2", 6, { insight = 3, flag = "of_peach" } },
	{ "Wait, and see how big they get", "It's an egg on the Friday. By the Sunday you've got a boulder sitting on the end of the bed, with a white line round it, and the landlord's asking who's going to pay for the floor.", "mn_of_2", -2, { qi = 0.1 } } } },

{ "mn_of_2", "Two Hundred and One Lines", "temple_peak", [["I don't like to be a trouble," says the mountain.

It talks up through your legs. You've sat down next to the shrine with your back against it, and it's warm, like leaning on a cow.

"It's about the river. I'd wondered if there'd been anything." It leaves a gap. You could have your dinner in it. "I know that it's a long way. I know that you've got things of your own to do. It's only that it's been a hundred years, and I thought, there might be a letter that's gone down the back of something."

You don't know what to say. You'd been down there, or you'd meant to go. There'd been a lot of brown water, going by, and it hadn't got anything to say to you.

"She used to write every autumn," says the mountain. "It'd come over about teatime. It was mostly herons. I'd write back in the spring, when it thawed. I still do. It's two hundred lines, it's the same one; I send it down in case the first lot got wet. I've put in another line, this year."

"What does it say?"

It's a very long wait. There's a bit of gravel goes down, somewhere.

"*It's all right if you'd rather not*," says the mountain.

There's the dish. There's a clean place in the middle of it, about as big as a peach.

"I did have somebody come up, just after they stopped," it says. "He'd got his hat in his hands. He put that down there, and he stood for an hour, and I could see that there was something. And then he went home. I've always thought that he must have been the postman. I think that he'd lost it, and hadn't liked to say."]],
	{ { "Say that you'll go and ask her, to her face", "\"Would you?\" says the mountain. There's a crack goes across the whole of the north side, like someone sitting up. You've been promised nothing. You find when you get down that you've got a hundred of its best pebbles in your hood.", "mn_of_3", 6, { insight = 3 } },
	{ "Ask what he looked like, the man with the hat", "\"He was sorry,\" says the mountain. It's no use for a description. But you go on thinking about it all the way down: that you could be up there in all that wind for an hour, and that would be the thing that showed.", "mn_of_3", 4, { insight = 4 } },
	{ "Tell it that a hundred years is an answer", "\"Yes,\" says the mountain. \"I expect it is.\" It doesn't say anything more. There's a small, cold rain comes on, and it isn't from up there. You're half way down before you know that you're going to have to go and find out, now.", "mn_of_3", -3, { insight = 3 } } } },

{ "mn_of_3", "Not Speaking", "river", [[You stand in the river up to your knees, and you say, "It's about the mountain."

It goes on by. There's a branch, and a duck.

"It says that you've stopped writing," you say.

The duck stops. So does everything. You've never seen a river do that; it's half a mile wide, and it's got a skin on it like cold soup. And there's somebody sitting on the end of the jetty, wringing out her hair. There's no end to her hair. She's got a brown, broad, clever face, and she's in the worst temper that you've ever come across.

"*I've* stopped," says the river.

You take a step back. It doesn't help. You're still in her.

"I've written every single year. I've written every *week*, there've been times. Do you know what it is, for one of us, to write uphill? You've got to go to bits. You've got to get up off your own bed, as thin as breath, and go and be blown about, over all that country, and hang on to your thread; and I've done it, and I've done it, for a hundred autumns, and I've had nothing back but the same two hundred lines!" There's a boat going round and round. "*Why don't you write.* That's what it says! It can sit up there with its feet in the snow, and get all that, and have the cheek to tell me that it's not had it!"

"It hasn't," you say.

"I left off opening them," says the river. "I let them go by. I'd got my pride."

You tell her about the dish, and the gravel. You tell her about the two hundred and first line. She sits there. After a time the duck starts up again, very slowly.

"I saw it go," she says, in quite a different voice. "I only sent one on Friday."]],
	{ { "Ask her which way they go", "She puts up a wet finger. There's a bit of mist getting up off the shallows, no bigger than a tablecloth. It shakes itself out. You could swear that it's got a corner turned down. \"That one's about a heron,\" says the river. \"Go on, then. You'd better run.\"", "mn_of_4", 5, { insight = 4 } },
	{ "Ask if there's anything you could tell it, meanwhile", "\"No!\" says the river. And you've got as far as the bank when she says, \"You can say that I'm keeping well.\" And then, when you're over the stile, \"You needn't say that I asked.\"", "mn_of_4", 4, { insight = 3 } },
	{ "Say that they're as bad as each other", "You're under water. It's only for a moment. You come up a good way downstream with a fish in your shirt. \"Well, we are,\" says the river, all round you. \"I didn't say that we weren't.\"", "mn_of_4", -1, { qi = 0.2 } } } },

{ "mn_of_4", "The Post", "valley", [[You've never followed a cloud before. It isn't as easy as you'd think. They don't keep to the paths.

It's a nice one. It's about the size of a barn, by the time that it's got over the first hills, and it's got a tuck in it, just at the front, like the flap of an envelope. All the others are going about in crowds, up there, letting themselves be blown. This one's got somewhere to be. It leans.

You run underneath, with your head back. You go through a hedge. You go through somebody's picnic. "Post!" you say, over your shoulder, since you've got to say something, and an old man takes off his hat.

By the second day you're ever so fond of it. It waits for you, or you think that it does. At night it comes down low in a field and you can hear it, turning over, with a noise like paper. You oughtn't to listen. *It had one leg up,* it's saying to itself, *and it looked so like you, that time with the glacier.*

And on the third day there's the mountain. It's right there, as blue as a plum, at the end of the valley; and the cloud sees it. You'd say that it broke into a trot.

And then it stops.

There isn't any wind. It's got its front end pulled round sideways, like a dog's when it's come to the end of the string. It shakes itself. It has another go. It's leaning as hard as it can, all the way along; and it's being taken off, very slowly, backwards, to the left, down a little side valley that you'd never have noticed. You can see how it's trying to keep the flap shut.

It goes over a hill. You hear it start to rain.]],
	{ { "Run after it", "You come over the top with a stitch. There's a village down there, in the bottom, all by itself in the wet; and there isn't one speck of dust in it, or one brown leaf, and you've never seen a place so green.", "mn_of_5", 4, { insight = 3 } },
	{ "Get under the last bit of it, and hold out your hands", "You only get a drop or two. It goes in at your palms. *So I said to it, that's my friend you're standing like,* it says, *and it flew off.* And there's a feeling with it, and you've got to stop and blow your nose.", "mn_of_5", 5, { insight = 5 } },
	{ "Jump, and see if you can drag it back", "You can jump a very long way, these days. You go right through. It's like trying to pick up a smell. You land in a pigsty, wet to the skin, with the word *Dearest* on your sleeve.", "mn_of_5", 1, { qi = 0.2 } } } },

{ "mn_of_5", "Nether Wallow", "valley", [[NETHER WALLOW, says the board. And somebody's painted underneath, MIND THE TURNIPS.

You have to walk round one. It's in the road. It's got a door in it.

"That's only a middling one," says a man with a barrow. "We've had to stop growing the big ones, they were getting into the school." He gives you a smile. They've all got it. It's a soft sort of smile, a bit lost, as if they'd just heard their names. There's a woman who's come to a stop with her basket, in the pouring rain, with her face turned up. There are two big, rough lads, sitting on a gate, and one's got a tear going down his nose. "It's all right," says the man with the barrow. "It's just when it's coming down. It takes you like that."

"What does?"

"I don't know," he says. "It's like somebody missing you."

They've had no drought here for a hundred years. They've never had a bad harvest. It rains on a Tuesday and a Friday, and it's always sweet; and nobody's ever shouted at anybody, not to speak of. People will come over the hill to get away from their troubles, and they stop for a week, and they cry all the time, and go home better.

You ask how it is that it always rains just here.

"We're lucky," says the man with the barrow. "That's all. We're ever so lucky." He looks up, and he shuts his eyes, and lets it run down his neck. "I always think that it's sad there's nobody to say thank you to."

There's a tower on the meeting-house. It's got a gold cockerel on the top, for the wind. There's a good stiff breeze, and every leaf in the place is blowing to the east.

The cockerel's facing the river. It's got its beak open.]],
	{ { "Tell the man with the barrow what he's standing in", "You get as far as \"It's a letter\". He isn't listening. He's got his palm out, and he's looking at it as you'd look at a baby. \"There,\" he says. \"There. I know.\" You leave him to it.", "mn_of_6", 2, { insight = 4 } },
	{ "Ask who looks after the cockerel", "\"That's Miss Ottoline,\" he says. \"She goes up and does it with a bit of polish, and she's eighty-four. She won't let anybody hold the ladder.\" He thinks. \"It's funny, that. You'd think that she'd want somebody to.\"", "mn_of_6", 3, { insight = 3 } },
	{ "Help yourself to a turnip", "You have it raw. It's the best that you've ever eaten. It's a little bit salt. And for the rest of that day you go about feeling that you ought to have written to somebody, and you can't think who.", "mn_of_6", -1, { qi = 0.1, insight = 2, flag = "of_turnip" } } } },

{ "mn_of_6", "Eight Hundred and Twelve Jars", "valley", [[There's somebody sitting out on a roof with a funnel.

"You're not from here," she says. "You looked at the *cockerel*." Her name's Wenna. She's eleven, and she's got a sou'wester on that was made for a man, and a jam jar, and she's screwing down the lid. She holds it up to her ear. She gets out a label, and licks it, and she writes, with her tongue between her teeth: *TUES. More about the heron.*

"You can hear it," you say.

"Everybody can. They only think that it's their feelings." She looks you over. "Do you want to see?"

It's a loft. She's put up the shelves herself. They go all the way round, and there's a window at the end; and they're full of jars, hundreds of them, and there's a bit of rain in every one with the light coming through it. It's as if you were inside a chandelier.

*I thought of you when the ice went,* it says on the labels. *Mills again. Did I say something? Another heron. I'm not cross. I'm NOT CROSS.* She's done it since she was seven. There are eight hundred and twelve.

"It's to us, I think," says Wenna. "To the village. I don't know who it is, but it's somebody who thinks about us all the time. I've worked it out. It's somebody who can't get here." She's dusting one with her cuff. "I live with my great-aunt. I haven't got people. I had a letter from the drains, once." She's quite cheerful about it. "So I thought that I'd better keep them nice, and then when they do come they'll see that somebody was listening.

"I write back," says Wenna. "I put it in the brook. It goes off down to the river, doesn't it, a brook? It's bound to get to them."

She puts the jar on the shelf, at the end, and turns it so that the label's to the front.]],
	{ { "Tell her who they're for", "She doesn't cry. She looks at them, one shelf after another, right round to the window. \"Oh,\" says Wenna. \"It doesn't know that it isn't us.\" And then, \"Has it been waiting all this time?\" She's already looking for a bag.", "mn_of_7", 5, { insight = 4, flag = "of_wenna" } },
	{ "Say that they do get there, the ones in the brook", "It's true, as it happens. You'd seen it. There was a bit of blue paper, tucked into all that hair, over the river's ear. You hadn't thought what it was. \"I knew it,\" says Wenna. You haven't told her the rest. She'll have to hear it from somebody.", "mn_of_7", 5, { insight = 4, flag = "of_brook" } },
	{ "Ask her what she'd do if it stopped", "\"It couldn't,\" says Wenna. She's put her back against the shelf. She's eleven, and she isn't stupid; she's looking at your boots, with the mountain's dust on them, and at the window. \"What have you come for?\" she says.", "mn_of_7", 0, { insight = 4 } } } },

{ "mn_of_7", "The Cockerel", "town", [["I wondered when there'd be somebody," says Miss Ottoline.

She's on the roof of the meeting-house, with a tin of polish. She's as thin as a rake, and she's got one arm round the cockerel's neck. You've come up the outside. She doesn't ask you to help her down.

It's very old, when you see it close to, and there's writing all over it, as small as fleas, going round and round the feathers. You can feel it in your teeth. It's pulling. It's got its beak open, and it's pulling at every wet thing between here and the sea.

"There was a drought," says Miss Ottoline. "It was in my grandfather's time. It went on for three years. The well went, and then the brook went. He was the schoolmaster, Aldous Hobday, and he had thirty-one children in that school. He told me that it wasn't the crying. He said that you could bear it when they cried. It was in the third summer, and he'd call the register; and they'd got so quiet." She does a bit of the tail. "So he went off with everything that there was in the box, and he came back with this. There was a man who'd sell you things, if you didn't ask. He put it up himself. And that night it rained."

There's a cloud coming up over the hill. It's a little one. It's got its heels dug in.

"I've polished it every week since I was twelve," says Miss Ottoline. "It's got to be kept bright, or it doesn't pull. I'm the only one who's ever known that there was anything to know.

"He left a letter with it," she says. "It says that I'm to show it to the first person who comes up here and looks sorry for a cloud."]],
	{ { "Hold out your hand for it", "It's in her apron. It's been in there for so long that it's taken the shape of her. She's got to turn away, to get it out. \"I've never opened it,\" says Miss Ottoline. \"I've only always known that I didn't want to.\"", "mn_of_8", 4, { insight = 3 } },
	{ "Ask if she's ever listened to it", "\"I'm deaf as a post when it rains,\" says Miss Ottoline. \"I've seen to that.\" She pulls a bit of candle-wax out of one ear, and she shows you. She's got a drawer full. She's done it for seventy-two years.", "mn_of_8", 5, { insight = 4 } },
	{ "Get hold of its neck, and see how it's fixed on", "It's four bolts. You could do it with one hand. \"You could,\" says Miss Ottoline. She goes on polishing. \"There's a hundred and ninety people down there. You'll want to have thought what you're going to say to them about Friday.\"", "mn_of_8", -1, { qi = 0.1 } } } },

{ "mn_of_8", "What the Schoolmaster Knew", "town", [[*To whom it may concern,* it says. He'd a beautiful hand.

*I want it to be quite clear that I knew.*

*I did not know when I bought it. I thought that it was weather. But I stood out in the square that first night, with the children all running round me with their mouths open; and it came down on my face, and I understood that it was private.*

*I have never told anyone what it said. It was about some mills. I have been a married man, and I know what it is when someone is being funny because they are afraid.*

*I ought to have gone up and taken it down again. I got as far as the ladder. There was a little boy there called Bram, who hadn't spoken since the spring. He'd found a puddle. He said, "Sir, look."*

*So I left it, and I have left it every day since then, and I should like it to be known that I did it myself, and nobody helped me.*

*I went up to the mountain, in the autumn. I had a speech. I stood there for an hour. I could feel how it was listening. I'm not a coward about most things. I had to come away.*

*I'd brought it the first peach off the tree behind the school. We'd none of us thought to see a peach again. I'd put into it all that I could, of what that summer had been: they could play out, you see. They could stay out till it was dark, and one would hear them being called in. I thought that if it only tasted it, it'd know what it was that I'd bought, and what I had paid with. It was all that I could think of to say.*

*I hope that it did. I've always wondered.*

*A. Hobday.*

It's a warm evening. There's somebody calling a child in, down there, from one of the houses.

You know what it tasted of. You're the only one who does.

You ate it.]],
	{ { "Tell her", "\"Was it a good one?\" says Miss Ottoline, after a bit. You say that it was the best thing that you've ever had in your mouth. She nods. She's got her hand flat on her apron, where the letter was. \"He'd have liked that,\" she says. \"He never knew if it was ripe.\"", "mn_of_9", 6, { insight = 5, flag = "of_owned" } },
	{ "Fold it up, and say nothing", "You give it back. You wipe your mouth; you don't know why. She's got very sharp eyes for eighty-four. \"There's a stain on your collar,\" says Miss Ottoline. \"I'd noticed. It's peach.\"", "mn_of_9", 0, { insight = 3 } },
	{ "Ask what became of the little boy", "\"He's got a barrow,\" says Miss Ottoline. \"That's him. That's old Bram. He's a hundred and six. We all go on for a good while, here. He's never stopped talking since.\" You look over the edge. He's down there now, in the wet, with his palm out.", "mn_of_9", 5, { insight = 5 } } } },

{ "mn_of_9", "A Show of Hands", "town", [[They all come. There are a hundred and ninety of them, and it's a small hall, and they steam.

Miss Ottoline reads it out. She's taken the wax out of both ears. When she's done there's no noise at all, for a while, except on the roof.

"That's never ours, then," says somebody.

"We've been *reading* it," says a woman, quite faintly. "I've had it on my washing."

And then it all goes up at once. There's one who says that it's a hundred years, and it's too late, and least said. There's one who wants to know what you're going to drink. "It's all very well!" he's shouting. "I'm sorry for the hill! I've got four children, I'm sorry for them first!" And you look at him; and it's just what the schoolmaster said, only louder. He's not a bad man. He's very likely right. There isn't a well for eleven miles.

"We could have half," says somebody. "It could have the Tuesdays."

"You can't have half of somebody's *letter*," says Wenna.

She's stood up on a bench. She's as white as paper. She'll be the only one in there who's got anything to lose but water, and she's got it all in a loft. "It says, 'Did I say something,'" says Wenna. "It's on the third shelf. It says it nineteen times."

Old Bram's put his hand up. He's had it up for ages. It goes quiet for him.

"I only wanted to say," says Bram, "that I did always wonder who to thank."

They've all turned round. It's you that they're looking at. You've come in from outside, and you've got a mountain in your boot, and they'd like very much to be told.]],
	{ { "\"Take it down. We'll find you some water\"", "You haven't the least idea how. They can see that. It's a hundred and four to eighty-six, and they don't cheer. They go out and stand in the square, and one after another they put out their hands, and they have the last of it.", "mn_of_10", 6, { insight = 4, flag = "of_down" } },
	{ "\"Put it on a hinge\"", "\"Turn it round for the letters,\" you say, \"and turn it back for the ordinary clouds. There's plenty who aren't writing to anybody.\" It'll be a lot less rain. It'll be a lot more work, and somebody'll have to stand up there and tell which is which. Wenna's put her hand up before you've finished.", "mn_of_10", 5, { insight = 5, flag = "of_hinge" } },
	{ "Tell them to sleep on it, and go up there tonight with a spanner", "You think that it'll be kinder. They won't have had to choose. You've got the last bolt out when you see that there's a hundred and ninety people in the square, in their nightshirts, looking up. Nobody says anything. Somebody's holding the ladder.", "mn_of_10", -3, { qi = 0.2, flag = "of_night" } } } },

{ "mn_of_10", "Uphill", "temple_peak", [[There's nothing pulling, this morning. You hadn't known that there was, down there, in your teeth, till it let go.

And there's a sort of procession. It's got no business to be one. You'd only meant to borrow a cart. But Wenna had come down with the first box, and stood there in the road, holding it, and somebody'd said, "Here, that's heavy." And now it's all of them. They've got a jar each, or two. They've got them in prams, and in their hats. There's the man with four children, and there's a jar to every child, and he keeps telling them to hold it by the bottom.

It's nine miles, and it's up.

They don't talk much. They've each got a bit of somebody else's letter, and they've been told not to listen; and you can see it, all along the path, how one after another they put their heads over on one side. "Oh, bless her," says a big man, to nobody.

There's a turnip coming as well. It's on a sledge, with eight people pulling. It was old Bram's idea. There's only four years in those jars. The rest had gone into the ground, before Wenna was thought of; ninety-six years of it. "It must have got to somewhere," says Bram. "It's a good turnip."

He's riding on it. He's got his hat on his knees.

Miss Ottoline's walking by herself, at the back, with her stick. She won't be helped. You drop behind, and she lets you, so long as you look as though you'd got a stitch.

"He did it in his good boots," says Miss Ottoline. "All this, and then back down in the dark. He'd got blisters. I used to ask him what from." She stops to look at the top. It's got the sun on it. "I've not been able to see it from my window for seventy years," she says. "I'd put a wardrobe there."]],
	{ { "Take her arm, stitch or no stitch", "She weighs about as much as a coat. \"You needn't think that I don't know what you're doing,\" says Miss Ottoline. She leans on you a little more at the steep place, and then a good deal more.", "mn_of_11", 5, { insight = 3 } },
	{ "Go up the front, and walk with Wenna", "She's got number one, wrapped in a sock. She was seven. *It's raining,* says the label, in enormous letters, *and I think that it's SOMEBODY.* She doesn't say a word for a mile. Then she wants to know if mountains can read.", "mn_of_11", 5, { insight = 4 } },
	{ "Get on the turnip", "\"Budge up,\" you say. Bram budges. It's a very fine view. You get some looks from the eight who are pulling, and you find by the second bend that you're one of them.", "mn_of_11", 0, { qi = 0.1, insight = 2 } } } },

{ "mn_of_11", "Read Out Loud", "temple_peak", [["There's ever such a lot of you," says the mountain. It sounds quite frightened. "I haven't got any chairs."

Nobody can think how to start. It's cold, up there, and there's a stone box, and there are a hundred and ninety people out of breath. And Wenna sits down on the ground in front of it. She unwraps the sock. She unscrews the lid.

It comes out like breath. It goes up a little way; and it turns over, and it finds out where it is. You all hear it. It's a small, high, glad sort of a noise, like a kettle. And it comes down again on the top of the mountain, very softly. It's snow.

"*The ice came off at the mill today,*" says Wenna, "*and I thought of how you said that I'd be late for my own flood.*"

There isn't a sound.

So she opens another. They come up one at a time, and put them in her lap. "*There was a heron. It'd have made you laugh. I haven't had your letter, I expect that it's the road.* That's a Friday. *There was another heron. Did I say something? I said that about your north face, and it was only a joke.* Then there's a lot of mills." It's getting thick. It's in her eyelashes. "*Did I say something.* That one's the same. *I'm not going to ask again.* And then this is the week after. *Did I say something?*"

It takes until the evening. The turnip goes last. Bram cuts it with a spade, and there's a sigh comes out of it that goes on for ten minutes; and nobody can make out the words, it's ninety-six years, all at once. But you'd know what it was if you heard it through a wall.

And then it's quiet, and it's all white. There isn't one jar left.

"What about my north face?" says the mountain.]],
	{ { "Laugh", "You can't help it. It's Bram who goes next. And then it's the whole lot of them, holding on to one another, with snow in their hats; and it's coming up through the soles of your feet, as well, very deep and very rusty, and there's a rock as big as a house goes bounding off down the other side.", "mn_of_12", 6, { insight = 5 } },
	{ "Tell it that she's keeping well, and you weren't to say that she asked", "You feel it go right down, as if you'd dropped a stone into it. You're still listening for the bottom when it says, \"Did she say it like that?\" You've got to do her voice. You've got to do it four times.", "mn_of_12", 5, { insight = 4 } },
	{ "Look at Wenna", "She's got the last lid in her hand. She's sitting among all those empty jars. She's smiling; she's doing it very well. You go and sit down there, too. There's one bit of snow comes along by itself, and it goes round her twice, and settles on her nose.", "mn_of_12", 7, { insight = 5, flag = "of_wenna2" } } } },

{ "mn_of_12", "The Peach", "temple_peak", [[They've gone down, with lanterns. You can see them, a long way below, like beads.

"There was somebody who stopped them," says the mountain. "I'm slow. I'm not so slow as that."

You've stayed behind. You'd told Miss Ottoline that you'd catch her up, and she'd looked at you, and at the dish, and she'd said, "You'll do it better than I should. You've had it in your mouth."

So you say it. You've got his letter, if you want it, and you don't. You stand where he'd stood. You say that there were thirty-one of them, and that they'd gone quiet. You say that he'd known. It takes you a good long time to get it out, and there's a place in the middle where you're just standing there, with the wind going by, and you think, *Oh, this is it. This is where he went home.*

You can feel how it's listening.

"It was in the peach," you say. "He'd put it all in the peach. He'd thought that you'd eat it."

"I don't," says the mountain. "I've got no mouth. I thought that it was to look at." It thinks. "I did look at it. I kept it nice."

"I ate it," you say.

And you tell it what it was like. You do your best. It was evening, and it had been hot, and the grass was warm. It was going on and on. There was somebody calling you, from a house; and you weren't going to go in just yet, because nobody was going to make you, and you'd got all the time in the world.

There's not a breath of wind.

"All of them?" says the mountain. "All the thirty-one?"

"One's just gone down on what's left of a turnip," you say.

It's got to be ever so late. All the stars have come out, right down to the edge.

"I'd have lent them to him," says the mountain. "He'd only to ask."]],
	{ { "Say that he was sorry, as he never got to", "You say it for him. You take your hat off. It's only two words, when you come down to it. They'd been up there for a hundred years, going round and round that dish; and you feel them go in.", "mn_of_end", 7, { insight = 5, flag = "of_sorry" } },
	{ "Say that you were sorry, too, about the peach", "\"It was yours, I think,\" says the mountain. \"It'd have to be somebody who was hungry. I'd only have gone on looking at it.\" There's a pebble in your boot. It's warm. It's just saying good night.", "mn_of_end", 5, { insight = 4, flag = "of_mine" } },
	{ "Ask it for some water, while it's in the mood", "You hadn't meant to put it like that. There's a rumble. You've got your arms over your head before you find that it's only thinking. \"How *much* do they drink?\" says the mountain.", "mn_of_end", 4, { insight = 3, flag = "of_water" } } } },

-- ================================================= Act 19: the man who came in out of the wet, and the way up
{ "mn_a19_1", "Where Mr Hu Lives", "archivists_threshold", [[He's got a rug.

It's round the first pillar, on the left. You'd never expect it. It's four thousand years old, that hall, and there's no end to it; and there's Mr Hu's bit, with a washing-line. He's got a pan, and a cup. He's got one shelf, and it's a plank that must have come down through the lake. He's put a line of stones round the edge so that he'd know when he was indoors.

"You'll have to excuse it," says Hu. "I wasn't expecting anyone. I've not been expecting anyone for some time."

He gives you tea. It's made out of something that grows on the wall.

"It was a dry year," he says. "You could walk right out. I'd come away from my temple, and I'd nowhere to be, so I thought that I'd go and see the towers. And it came on to rain. There was a door. I stood in the porch, and I thought, I'll just let the worst of it go over." He's got a mild, long, inky sort of face. "And then I'd a look at the wall. And the wall sort of went. And there was somebody there who said that I was late. I've been meaning to go since the Thursday."

He's turned your cup round for you, so that you'll get the handle.

"I left my umbrella," says Hu. "It's only out there in the hall. I could see it, if they'd let the wall go thin. I didn't like to go back for it. I'd have had to think which side of the door I was going to be on."

Fen's got his mouth open. Sedge has trodden on his foot.

"Is it still raining?" says Hu.]],
	{ { "\"It's stopped\"", "He thinks about that. He looks at his line of stones, and at his pan. \"Has it?\" says Mr Hu. \"Well. I suppose that it would.\" He doesn't get up. But you see that he's moved one of the stones, with his foot, so as to make a gap.", "mn_a19_2", 5, { insight = 4 } },
	{ "\"It's mended beautifully, that umbrella\"", "He goes pink. \"It's my sleeve,\" says Hu. \"You turn it on the cross. It's nothing.\" Qu's out of his seat. He wants to know about the ribs. They're at it for an hour, the two of them, on the rug, and you've never seen a man so thirsty for bamboo.", "mn_a19_2", 5, { insight = 3 } },
	{ "\"There's a lake on top of us\"", "Nobody'd told him. He looks up. He keeps on looking. \"Oh, dear,\" says Hu. \"And I'd left the porch door open.\"", "mn_a19_2", 1, { insight = 3 } } } },

{ "mn_a19_2", "The Nail with Nothing on It", "hall_of_kept_voices", [["I'll show you round," says the keeper, "if you don't mind that there's nothing to see."

It goes along in front, with bits of it catching up. "These are the ones who did the roof. These are the cooks. That's a man who only came about the drains, and he got very interested." The lights bob, as you go under. And it stops, at a place where the wall comes forward, and it moves its hands about, as you'd do in front of a picture that you were proud of.

"And that's them," says the keeper. "That's the eleven."

There's a row of nails. They're big ones. There's a light on each, and they're not like the others; they don't lean out. They hang there, very bright and hard, with a bit of a space round them, like people in a room who aren't speaking.

You count. You do it twice.

"There's ten," says Fen.

"I put up eleven nails," says the keeper.

It's the end one. It's got a place rubbed clean behind it, just the size. It's been dusted every day.

"They each of them left what they'd meant," says the keeper. "It was the last thing that they did. They came along in a line, and they put their hands up, one after the other. And that one stood there. I said, 'Whenever you're ready.' And it said to me, 'I don't think that I did mean anything by it. I only wanted to see.' And it put its hand down again, and it went out with its collar up." The keeper touches the nail. "I've kept the place. I thought that it might come to it later. It's often quite a time before you know what you meant."

Sedge has looked round. She'd look round for a leaf.

Xian's in the doorway. It's been standing there, just on the far side of the line, since you came. It's got its hands behind its back, and it's reading a bit of wall that hasn't got anything on it.]],
	{ { "Go back, and stand by Xian for a bit", "You don't ask. You both of you look at the wall. \"It's a nice nail,\" says Xian, by and by. \"It's kept it very clean.\" It's the only thing that you'll get out of it all day.", "a19_hub", 6, { insight = 5 } },
	{ "Ask the keeper what that one looked like", "\"I'm no good at faces,\" says the keeper. \"I've only got what people meant. And I hadn't got that.\" It tips its head. All of its gaps are pointing one way. \"It was very polite,\" it says.", "a19_hub", 3, { insight = 5 } },
	{ "Put your own hand up to the empty nail", "It's cold. There's nothing there. It isn't like the others, though; it isn't that there never was anything. It's how it feels when you've come into a room to get something, and you're standing there.", "a19_hub", 1, { insight = 4, qi = 0.1 } } } },

{ "mn_a19_3", "Six Hundred Steps", "second_archive_interior", [[There's a handrail. Qu says so at the first landing, and he says it at the second.

It's a proper staircase. It goes round and round, and it's all cut out of the one stone, and somebody's worn a dip in the middle of every step. You keep on putting your feet where they put theirs. You can hear yourselves, going up ahead of you and coming down behind.

It's Hu who's slow. It isn't his legs. He's got his pan, and his cup, and his good paper under his arm, and he's got the umbrella; somebody'd had the sense to see to that, when it came to it. But he keeps on stopping. He'll have a hand on the wall, and his head up, and you see his nose going.

"What is it?" says Luo.

"It's moving," says Hu. "The air. I'd forgotten that it did that."

He goes up another ten. He stops again.

"It'll be quite different, I expect," he says. "They'll have different money. There'll be somebody else in my bed at the temple." He's talking to the step. "I dug two holes, you know, and I walked out at the gate, and I didn't leave a note. I've had eleven years to write one. I'd got the paper. I used to rule the lines."

There's a bit of light up there, no bigger than a coin. It hasn't got any larger for a hundred steps.

"I might just go back and see that I put the stones straight," says Mr Hu.

Everybody's stopped. You're all strung out up the stair, with your bundles, being careful not to look at him. You can hear a drip. It's Sedge who's nearest. She's two steps up, with her bare feet, and she's never in her life known what to say to anyone.

"There's a baker," says Sedge.]],
	{ { "\"It rains up there, too, sometimes\"", "He has a look at what he's got in his hand. He gives it a bit of a shake. \"I'm all right for that,\" says Hu. He sounds surprised. And he goes past you, and past Sedge, and he's in front all the way to the next landing.", "mn_a19_4", 6, { insight = 4 } },
	{ "Sit down on the step, and ask him for a sheet of the paper", "It takes a quarter of an hour. He doesn't let you see it. It's one line, you think; it's got no tails on it at all. He blots it, and he folds it up, with somebody's name on the outside. \"There,\" says Hu. \"Now I've got to go up. I'll want a stamp.\"", "mn_a19_4", 7, { insight = 4 } },
	{ "Take his pan, and keep going", "He's got to come after it. It's his pan. He's quite out of breath by the time that he's caught you, and quite cross; and he looks down, and it's all dark below him, and he's on the three hundredth step.", "mn_a19_4", 1, { insight = 3 } } } },

{ "mn_a19_4", "Something on the Stair", "second_archive_interior", [["Don't look now," says Sedge, "but we've got one with us."

It's at the turn below. It's hanging in the middle of the stairwell, about as big as a plum. It stops when you stop. It's got a bit of its thread still on it, and it's trailing.

"It's come off its nail," says Fen.

"It's yours," says Luo to you. "It's the new one. It's you, making up your mind." She's gone down on her heels to see it better. "They're not supposed to be able to. I think that it's too young to know."

You go down a step. It comes up one. You hadn't thought about it, what it would be to have a look at yourself from the outside. You'd have expected something grander. It's rather bright, and it wobbles, and it's trying as hard as it can to look like all the others.

You know what it's got in it. You were there. It's you, in the middle of that floor, with everybody waiting, and your mouth just opening; and you hadn't known if it was right. You'd meant it to be. That's all that there is in there. It's only the bit where you meant it to be.

"It ought to go back," says Hu. "It'll go out, up there. They can't stand the daylight."

"Can't it stop with us?" says Sedge.

There's somebody sitting on the stair above you. It's got its elbows on its knees. Xian's come last, all the way up from the bottom, and it's never been so slow, and you'd not seen it go by.

"I should send it home," says Xian. It isn't being clever. "You'll do something else, you see, by and by, and you'll forget. You'll say that you never meant anything. It's as well if there's somewhere that kept it."

The light's come right up to your hand. It's warm. It bumps.]],
	{ { "Tell it that it's done very well, and it's to go home", "It hangs there. You've got to say it twice, and the second time's harder. It goes off down the well of the stair, round and round, getting smaller; and there's a click, a long way down. Somebody'd been holding the nail for it.", "a20_entry", 6, { insight = 5 } },
	{ "Carry it up as far as it can go, and then let it see", "You take it to where the light comes. It goes quite pale. It looks at that bit of gold on the wall for as long as it can bear; and it gives a sort of a skip, and it's gone off down again to tell the others.", "a20_entry", 5, { insight = 5 } },
	{ "Ask Xian what it would've left, if it had one", "\"Oh, me,\" says Xian. It's got up, and it's brushing off its knees. \"I shouldn't think that they'd have had a nail.\" It goes on up, past you all. It doesn't look back; and you do, and the little light's gone after it for two or three steps, and stopped.", "a20_entry", 4, { insight = 6 } } } },
}

M.ends = {
mn_of_end = { name = "Second Post", loc = "temple_peak", text = [[It comes over about teatime.

You're up there for it. There's a bench, now. There's a small cloud getting along over the far hills, by itself, with its front tucked in; and it goes by Nether Wallow, and it doesn't stop. It gives a sort of wave. And it gets to the top of the mountain, and it fusses round for a bit, the way that you do with a key, and then it lets itself in.

It snows. It's only for ten minutes.

You're not supposed to listen. You go and look at the view. But there's a heron, you can't help catching that; and something about a mill; and then the whole hill's shaking under you like a man in church.

{m}

It writes back in the spring. It isn't two hundred lines any more. It's all sorts. It comes down off the north face with a roar, and goes round by the orchard, and people on the plain will tell you that they've never known floods like it, and that you'd think the river had gone mad: she'd got up in the night, and danced, and there was a boat in a tree. She'd brought it back in the morning. She'd left a fish.

{a}

There's water in Nether Wallow. It came up in the square, under the pump, one night in the first dry summer, as cold as iron, and it's never stopped. Nobody'd seen anybody do it. There was a white line round the stone. The turnips have gone down to about the size of your head, and people shout at each other now, sometimes, like anywhere else, and they're quite proud of it. And on a Tuesday, about five, you'll see them come to their doors, and look up to see it go over.

And there's the dish. They do it in turns. It's a peach, when there are peaches. It goes off in a week, as a peach ought to, and there's the wasps to think of; and somebody's got to climb nine miles to bring another. That's what it likes about it, it says.

You've a long way to go yourself, and you've got your boots on. There's nothing in them.

You've been round the bench, and looked under it. You'd never have thought that you would mind.

"I didn't like to be a trouble," says the mountain. "Now that you've got so much on."

You sit down again on the bench. You take your left boot off, and you put it on the ground, and turn it so that it's open to the hill. And you look the other way for a bit, at the weather.]],
	m = { { "of_night", "It was the spanner that did it, they say. They'd have gone round and round for a month. But they've never let you forget it: there are a hundred and ninety people in that village who hold your ladder whenever you go up anything, whether you've asked them or not." },
		{ "of_hinge", "It's on a hinge, the cockerel. Wenna does it. She's up there at all hours, with a telescope, calling out. \"Weather!\" you'll hear. \"Weather. Weather. POST!\" And there's a squeak, and you can see it from here, how it turns round, and looks politely at the wall." },
		{ "of_down", "They melted down the cockerel. It made one bell, and it's in the school. Bram rang it. They'd asked him to say a few words, and he said them for an hour and a half. It's got thirty-one names round the rim, and one more, very small, on the inside, where you'd have to know." },
		{ "of_sorry", "Miss Ottoline's moved the wardrobe. She's had her chair put there. She'd come up by herself, the once, with a bit of polish, and done the brass on the bench; and she'd stood there for an hour. It hadn't said anything. It had only made it so that the wind went round her." },
		{ "of_wenna2", "Wenna's got a new shelf. There's only the one jar on it. It had come down on the Friday, out of a clear sky, right into the funnel, and it was addressed. She won't tell anybody what it says. She's got the label turned to the wall." },
		{ "of_wenna", "They've made Wenna the postmistress. She's got a cap. She's got her own peg at the river, and her own peg up here, and they both of them save her the stamps, and neither has ever once told her what a stamp is supposed to look like. They're mostly leaves." },
		{ "of_brook", "The river's still got that bit of blue paper over her ear. She's got four years of it, it turned out, all in a flat stone, in order. She'd thought that it was funny handwriting for a mountain. \"I liked them,\" she'd told Wenna. \"I'd nobody else who was writing.\" So she's got two to do, now, on a Friday." },
		{ "of_water", "It's never got the hang of how much. There was a week when it was up to the windows. You'd had to go up and explain about cups. It'd wanted you to draw one." },
		{ "of_owned", "There's a peach tree behind the school. It was thought to be dead. Miss Ottoline had put in the stone. You'd had it in your pocket all that time, and you'd never known why you didn't throw it away." },
		{ "of_mine", "It asks you about it, still. It'll be some quite ordinary day. \"Tell me again about the grass,\" it says." },
		{ "of_peach", "It's kept yours, the one with the bruise. It knows that it ought to have let it go. It's behind the box, where it thinks that you can't see." } },
	max = 3,
	x = { "Wait for it", "It takes until the sun's gone. You hear it come down, one hop at a time, as shy as anything; and there's a rattle. You put the boot on. You don't say a word, either of you. It's got a white line round it, and it's just where your heel goes." },
	y = { "\"You could write to me, you know\"", "It hadn't thought of that. You can hear it not having thought of it, all the way down. You're a week out, on the flat, when it comes on to snow; there's one flake. \"Dear,\" it says. And there's nothing after that. It's still thinking what to put." },
	go = { "__return", "__return" } },
}

M.join = { { "a19_threshold_court", "a19_hub", "mn_a19_1" }, { "a19_keeper_truth", "a19_hub", "mn_a19_1" }, { "a19_keeper_intent", "a19_hub", "mn_a19_1" }, { "a19_the_price", "a19_hub", "mn_a19_1" }, { "a19_exit", "a20_entry", "mn_a19_3" } }
M.turn = {
	{ "a19_entry", "Ask Luo if she", "a19_threshold_court", "You ask. She shakes her head. 'They've been waiting so long,' she says. 'It would be rude.'" },
	{ "a19_entry", "Stand still and let", "a19_threshold_court", "You stand and let the light go over you. One low note changes, very slightly, as if it has written something down." },
	{ "a19_entry", "Reach out and touch", "a19_threshold_court", "You touch it. For half a breath you are a stranger, dying, and sorry about something small." },
	{ "sd_offering_1", "Run", "sd_offering_2", "You run for an hour. You're a very good runner. You stop, with your hands on your knees, and have a look round; and you're still on it. It's a mountain. There's a lot of it." },
	{ "sd_offering_4", "Become the mountain's keeper", "mn_of_1", "You say that you'll look in once a year. You mean it, too, when you say it. You've got as far as the next county before anything happens." },
	{ "sd_offering_4", "Walk on", "mn_of_1", "You can feel it watching you go. You don't look round. You've got quite used to it by the end of a week, and then you go to put on your boots." },
	{ "sd_offering_4", "Go on, and keep the best bit", "mn_of_1", "You don't tell anybody about the peach. You think about it a good deal. You think about it that morning, as it happens, with one boot on." },
	{ "a19_the_price", "Tell Luo nobody will make her", "mn_a19_1", "You tell her it is hers to refuse. She lets out a breath she had been holding since the door." },
	{ "a19_the_price", "Ask the keeper for time", "mn_a19_1", "\"Take it,\" the keeper says. \"I have a great deal of it.\" Hu coughs. He says that if it's only a matter of sitting down, he's got a rug." },
	{ "a19_the_price", "Work out what each", "mn_a19_1", "You weigh up the four roads, and the people on them. You're ashamed of how quickly the numbers come. Hu's watching you do it. \"You'd better have some tea,\" he says." },
	{ "a19_branch_read_way", "Deny you ever met", "a19_exit", "They look at you for some time. \"Oh, well,\" they say. \"Somebody very like you, then.\"" },
	{ "a19_exit", "Bow to the keeper", "mn_a19_3", "You bow. There's a rustle, and it bows back, a moment late, as if it were remembering how. \"Mind the step,\" says the keeper. \"There's a good many of them.\"" },
	{ "a19_exit", "Count them as they come", "mn_a19_3", "You count them through the door. All here. You count them again anyway." },
	{ "a19_exit", "Already plan for the Third", "mn_a19_3", "You're thinking about the next door before this one's shut. You walk into the wall. \"It's to the left,\" says Qu." },
}
return M
