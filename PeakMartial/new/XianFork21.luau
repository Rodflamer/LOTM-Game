-- XianFork21 (v28 part 108): words for XianMains. The third road out of Stonegate (the question is mn_sg_1, in XianFork17), and it's about you: you go up by yourself, to see, and the road won't have you. You stay at the bend until it will. What you were taught, what's in you and what you carry decide which ways are open. It splits in four, and it doesn't come back. The endings are in XianFork22.
-- What's true on all four: the road up turns round anybody who isn't ready. It doesn't say what ready is. It turns you at the step where you start to think about having got there.
-- A choice with { can = function(G) } and no why is only seen by the person it's for.
local M = {}
M.arc = {}
M.apart = "mf_"
local function el(...) local t = { ... }; return function(G) return G.flags.elementKnown == true and table.find(t, require(game:GetService("ReplicatedStorage"):WaitForChild("XianRoot")).element(G)) ~= nil end end
local function holds(w) return function(G) return G.flags.weapon == w end end
local function taught(G) local c = G.flags.cult; return c == "sect" or c == "teacher" end

M.ch = {
{ "mf_ra_1", "Ten Steps", "eastern_road", [[You go on ahead. It's only as far as the bend.

It's a nice bit of road. There's a wall down the one side, and there's a thorn tree. You go along with your hands in your pockets, and you count, for something to do. You get to eighteen. You're thinking that it's really not very steep; and you'll be up there by tomorrow night, you'll be at that gate, and you'll say...

There's Vesh. She's walking towards you. So are the other two.

"What did you come back for?" she says.

"I didn't," you say.

You look round. There's the thorn tree, and it's behind you. You're going downhill. You've not turned. You'd know, wouldn't you, if you had turned round?

You do it again. Nineteen, this time, with your hand on the wall; and the wall's under your other hand, and there they are. Halden's stopped smiling.

"Let me see," he says, and he walks up to the bend, and round it. He comes back a minute later. He'd got as far as a gatepost. He looks as if he'd like to say that it was hard. Vesh goes. She's gone for quite a time, and she's got a rabbit. Then Yezi goes up, as she goes everywhere, as if she were hoping that nobody would mind; and it lets her by.

They all come and stand round you. There's a big man in that town who's been up this road every night for thirty years, and been turned round every night. You'd been so nice to him about it.

"It might be your boots," says Vesh.]], {
	{ "Get them to take hold of your hands, and walk you up", "You've got one on each side, and Yezi's got you by the belt. It's very friendly. You go up in a row, and you're at eighteen, you're at nineteen; and you're standing in the road, with your two arms stuck out, and there's nobody on the end of them. They're shouting for you from up by the gatepost. They'd never felt you go.", "mf_ra_2", 2, { insight = 4, flag = "mf_r_hands" } },
	{ "Run at it", "You go back a good long way, and you take your bag off. You put your head down. You've never run so hard in your life, you don't count, you don't look at anything; and you go straight into Halden. You're both sat in the road. \"I do not think that it is a door,\" says Halden, when he's got his breath.", "mf_ra_2", 0, { insight = 3, flag = "mf_r_ran" } },
	{ "Ask it why", "You feel a fool. You stand at eighteen, with your hat in your hand, and you say it out loud. There's a bit of wind in the thorn. It isn't cross with you. You can tell that, you couldn't say how. It's like the face that they have on at a school gate, when they've looked at you, and looked at the bell, and said, not this year, dear.", "mf_ra_2", 4, { insight = 6, flag = "mf_r_asked" } } } },

{ "mf_ra_2", "The Roadmender's Hut", "eastern_road", [[There's a hut there, in under the bank. It's got half a roof. It was for whoever mended the road, when they mended it. There's a stove in it, and a shelf, and a broom.

Nobody's said anything. You've all been very busy looking at the hut.

"There are always four," says Halden, in the end. He's turning his hat round. "I do not know that three will do. But something is wrong up there, and it is getting worse. I do not think that I can sit down here and know that."

"I could carry you," says Vesh. "In a sack."

"It isn't your legs that it minds," says Yezi. She's gone red. She's looking at you as you'd look at somebody who'd been given the wrong coat. "There's a wall like that at home. It's only little. It's for the first years. They don't tell you what you've done wrong, they just say, *when you're ready.* I was in front of it from the spring until the snow."

"What did you do?"

"I don't know," says Yezi. "I was looking at a beetle."

So that's the most that anybody's ever been able to tell you. You put your bag down. You'd come all this way, and you'd thought that it was you that they were walking with; you see now that they'd each been going there anyway. It isn't a nice thought. It isn't wrong, though.

You could sweep that floor. There's wood. There's a stream just over the wall, you can hear it.

They're looking at you. They've got their bags on. They want you to say what they ought to do.]], {
	{ "\"Go on. I'll catch you up\"", "You make it sound like nothing. You make it sound as if you'd dropped a glove. Vesh gives you the plums, all of them, and she won't look at you while she's doing it. You wave till they're round the bend. Then you go in, and you sit down on the shelf; and it's so quiet that you say \"Well!\" just to hear somebody.", "mf_ra_3", 4, { insight = 5, flag = "mf_r_go" } },
	{ "\"Wait for me\"", "It costs you something. You've never asked for a thing like that. \"Of course,\" says Halden; and then he says, \"How long?\" and he's sorry that he said it. They'll be at the inn. They'll come up on Sundays. You watch them go off down the hill, with their bags on, the wrong way; and every one of those bags is yours now, you've got to carry it.", "mf_ra_3", 0, { insight = 5, flag = "mf_r_wait" } },
	{ "Don't say anything", "You look at the broom. You think that if you leave it long enough then somebody will know what you mean. You don't even know if you want them to stay. And after a while there's Halden's hand on your shoulder, and then there isn't; and when you do look up, the road's empty. They'd waited nearly an hour. You find that out afterwards. They'd each of them thought that you were angry.", "mf_ra_3", -2, { insight = 6, flag = "mf_r_quiet" } } } },

{ "mf_ra_3", "What's in the Stove", "eastern_road", [[You get up at five. You do your breathing on the step. You walk up to the bend, and you get turned round, and you have your breakfast.

You'd given it a week. You've been so sensible. You've made a chart, on the wall, with a nail. Eighteen; nineteen; eighteen; twenty-two (you'd sneezed); nineteen. You try it with your shoes off. You try it at night, and backwards. You try it as though you were only going to look at the view. It turns you round so gently. You've started to know that bit of wall as you'd know somebody's back.

*Not ready.* You lie on your shelf, and you go through it all, everything that you can do. It's a good deal, when you lay it end to end. You think of people that you've met who could do less; you think of Vesh, and her rabbit. You get quite hot.

And it goes cold, in the second week. There's ice on the bucket. You get up in the dark to do the stove, and it's out, and the wood's damp; and you crouch there with your sleeves over your hands, being nobody, on a road that doesn't want you.

You think, *Well, what have I got?*

You don't mean on the chart. You mean, if it were all to come off, the boots, and the hat, and what you've told people. If there were just what's down there under the breathing. You've used it often enough. You've sent it out to do things. You don't know that you've ever once sat down and looked at it.

It's five o'clock. There's nobody coming. You shut the stove door, and you look.]], {
	{ "It's warm. It jumps when you breathe", "You'd always thought of it as a thing to throw. It isn't. It's sitting there with its arms round its knees; and it's glad to see you. You put your two hands out, like anybody does, and you're warm all through, and the stove's still out. You sit there with yourself until it's light. You don't put anything on the chart.", "mf_ra_4", 4, { insight = 8, flag = "mf_r_fire" }, { can = el("fire", "lightning"), why = "Needs fire or lightning in you" } },
	{ "It won't keep still. It wants to be off down the hill", "You go after it. You don't move from the floor; but it's under the door, and it's over the wall. It's in with the stream, it's going round by the mill. It's in no hurry to be anywhere in particular. It's never been turned round in its life. It doesn't go *at* things. You come back in, a good while later, and your ears are cold, and you're laughing.", "mf_ra_4", 4, { insight = 8, flag = "mf_r_water" }, { can = el("water", "wind"), why = "Needs water or wind in you" } },
	{ "It's slow, and it goes a long way down", "It isn't doing anything. You wait for it to; and it's like sitting next to a cow. It's under the hut, and it's under the road. It's got hold of that thorn tree by the foot. It's been here the whole time that you've been running up and down on top of it with a nail. You put your back against the bank, and something in there moves over, to make you room.", "mf_ra_4", 4, { insight = 8, flag = "mf_r_earth" }, { can = el("earth", "wood", "metal"), why = "Needs earth, wood or metal in you" } },
	{ "You can't see a thing. It's dark, and you're cold", "You look till your eyes water. There's nothing there that's got a name. There's only somebody in the dark, with their sleeves pulled down, looking back. You'd expected it to be more. \"Hello,\" you say. It budges up. It's something, all the same, to have been introduced.", "mf_ra_4", 2, { insight = 6, flag = "mf_r_dark" } } } },

{ "mf_ra_4", "The Long Way to Hold It", "eastern_road", [[It snows, and you can't get out to be turned round. You go up the wall. And on the third day, since there isn't anything else to do, you get down what you fight with.

You've had it since the start. You'd picked it out from four, in a room that wasn't a room, and you'd hardly looked. You know all about it. You know how it goes, and what it's for. You've not had it out in six weeks, and there's a cobweb on it.

You go through the first form. There's just space, if you mind the shelf. You go through it quickly, as you do; and you're wondering what the others are having for their dinner, and you come to the end, and you've done it perfectly well. And you couldn't say one single thing about it.

So you do it again. You do it so slowly that it falls over.

It takes you nine days to get through it once. It's the same trouble as the road, you find. You can start all right. You lift your foot; and you've already gone, you're off, you're at the other end of it with your arm up, looking splendid. There's nobody at home in the middle. There's only a leg, going along by itself, to where you've told it that you'll be.

You wonder how long that's been going on. You think of a good many roads, and a good many dinners. You think of people telling you things, and you nodding.

It's snowing yet. You put your feet where they go. You breathe out.

You begin.]], {
	{ "Lean on the staff, and find out what it's for", "It's a stick. You'd forgotten. It was a stick for a long while before anybody hit anybody. You stand there in your socks with your weight on it, and it takes it. It's got an end in the ground, and it's got an end in your hand; and there's you, holding it up, and it's holding you. You can't tell which of you began it. You're there until dinner.", "mf_ra_5", 4, { insight = 8, flag = "mf_r_staff" }, { can = holds("staff") } },
	{ "Open your hands", "You've gone about with them shut for as long as you can think of. You undo them. It takes all of the morning. It's the little finger that's the last; it's been holding on to something, and there's nothing in there, there's only a lot of small marks where the nails went. They're pink inside. You'd thought that they were for hitting. They turn over by themselves, like a cat.", "mf_ra_5", 4, { insight = 8, flag = "mf_r_fists" }, { can = holds("fists") } },
	{ "Draw the sword as if there were nobody to see", "You've got a way of doing it. There's a bit of a ring to it, and a bit of a look. You leave them out. It comes up as quiet as a fish. There's a face in it, sideways on, with its hair all anyhow; and it isn't looking splendid at all. It's just looking. You put it back in, and you find that you've been holding your breath for about six years.", "mf_ra_5", 4, { insight = 8, flag = "mf_r_jian" }, { can = holds("jian") } },
	{ "Put the left one down, and see what the right one does", "It doesn't know what to do with itself. It keeps on looking round. You've always had the two, and there was always one that was doing it and one that was just about to; you'd never been in the hand that was only there. You put that one down, and you take up the other. You go to and fro like somebody with twins. It gets dark. You've got them both, and they've stopped talking about you.", "mf_ra_5", 4, { insight = 8, flag = "mf_r_daggers" }, { can = holds("daggers") } },
	{ "Hang it up again. Do it with the broom", "Nobody's ever told you how to be good at a broom. There's nothing to live up to. You go from the shelf to the door, and there's a bit of floor, and then there's the next bit. You go the whole way across that hut, and you were there for every inch. It's the best form that you've ever done. It's very clean, too.", "mf_ra_5", 3, { insight = 7, flag = "mf_r_broom" } } } },

{ "mf_ra_5", "Another One", "eastern_road", [[There's a knock. You'd gone so long without one that you look at the stove.

It's a person with a barrow. They've got a scarf over their hat, tied under the chin. "I'm trying to get up this road," they say, "and it keeps sending me down it."

You bring them in. You give them the shelf. They're called Dorrit, they're a glazier; they'd heard that there was a gate up there with a pane gone. They've been to and fro past your window since it got light. You'd heard the barrow. You'd thought that it was a lot of people.

"What have I got to do?" says Dorrit.

You open your mouth. It's the oddest thing. It's all there. *It isn't your legs. It doesn't mind you. It'll be when you're ready.* You've got the very face on, you can feel it. You've been so cross with that face, all winter.

You don't know. That's what's the matter. You can do things now that you couldn't in the autumn, you can lift a foot and be there for all of it. You went up to the bend this morning, and it was twenty-six; and it turned you round as if you'd been a leaf.

They've got their hands round your cup. Their nose is red. They're looking at you as if you were somebody who lived here.

"I've not been past it either," you say.

It isn't easy to say. It's a small hut.

"Oh, *good*," says Dorrit. They've gone all soft, all at once, like something that's been let off a hook. "I thought that it was only me."]], {
	{ "Show them how you were shown to breathe", "Somebody did it for you. They'd sat you down, and they'd put a hand flat between your shoulders, and they hadn't told you anything. You do it. It's a broad back, and it's all up round its ears. You wait. And you feel it come down, a bit at a time, like a barrow being lowered off a kerb; and you find that yours has come down too. You'd not known that it was up.", "mf_ra_6", 6, { insight = 8, flag = "mf_r_pupil" }, { can = taught, why = "Needs somebody to have taught you to breathe" } },
	{ "\"Let's go and get turned round together\"", "You go up in the dark, with the lantern. You take it in turns to watch. \"There!\" says Dorrit. \"You did it there. You went ever so far away, and then you were coming back.\" Nobody's ever seen it from the outside. \"What was I looking at?\" you say. \"Nothing,\" they tell you. \"You looked as if you'd just been given a prize.\"", "mf_ra_6", 5, { insight = 8, flag = "mf_r_pupil" } },
	{ "Say that there's an inn, down in the town", "You're nice about it. You tell them which window has the light in. They thank you for the tea. You hear the barrow go off, all the way down, with its one bad wheel. You'd only the one shelf. You've got a chart to keep. You sweep up after them; and you do your form, and it's perfect, and it takes you such a long time to get warm.", "mf_ra_6", -3, { insight = 4, flag = "mf_r_alone" } },
	{ "Ask what they were thinking of, when it turned them", "They think about it. They've got a very honest face. \"I was putting the pane in,\" says Dorrit. \"I'd got my hands on it. It was a lovely fit. I was thinking what I'd say when they said how well I'd done it.\" They look at you. You look at them. You both of you turn and look out of the window, at the bend.", "mf_ra_6", 4, { insight = 10, flag = "mf_r_saw" } } } },

{ "mf_ra_6", "The Bend", "eastern_road", [[It's thawing. There's water going down both sides of the road, and the thorn's got something green on it.

You go up at five. You're not counting. You've stopped doing the chart. There's the wall; there's a wren in it. You're at eighteen, and it's eighteen. There's a stone there with a white bit. You're at thirty. You've never been here. It's only a road, it's got a puddle, and you go round the puddle.

There's the gatepost. You put your hand on it.

It's cold, and it's got moss on. You're through. You're round the bend, and the whole hill's there in front of you, going up into the cloud, and nobody's turned you. It isn't looking at you. It never was.

You think, *I've done it.*

And there's the wren. There's the wall, and it's on your left. You're going downhill.

You sit down in the road. You laugh till you've got to hold on to it.

So that's all that it is. It turns you round when you get there. It isn't that you weren't good enough. You could be as good as you like; it's only that you keep on leaving, you've gone on ahead, to be the person that it's happened to, and there's nothing left on the road but a hat and coat. It just hands you back.

And you could go up it now. You know how. You'd only have to not mind.

You look at your hands. You've got a whole winter in there. You could be anything, with that. You could stay just as you are now. You could see how far down it goes. There's smoke from your chimney; and there's a noise, down by the hut, that you can't make out.

What did you want to be ready *for*?]], {
	{ "Let what's in you out, all of it, and see where it goes", "You've only ever let it out on a string. You've sent it to do things, and you've called it in for its tea. You stand up in the middle of the road. You think that you'd like to know how big it is. You undo the last button; and you hear it look round at you, as if it wasn't sure that you'd meant it.", "mf_rb_1", 2, { insight = 12, flag = "mf_r_out" }, { can = function(G) return G.flags.elementKnown == true end, why = "Needs you to know what's in you" } },
	{ "Go down, and see what the noise is", "It's people. There's Dorrit, and there's the barrow. There's a man with a goat. There's a girl by herself with a suitcase. They're all the way along your wall. \"I told them that there was somebody who didn't know either,\" says Dorrit.", "mf_rc_1", 6, { insight = 10, flag = "mf_r_queue" }, { flag = "mf_r_pupil", flagText = "Needs you to have taken in the one with the barrow" } },
	{ "Put it all down. Go up as you were when you fell in", "You'd come here with one boot, and no idea. Nobody'd have turned that round; it hadn't anywhere to be. You've got such a lot on, since. You sit down on the gatepost. You breathe out; and you don't, this time, breathe it back.", "mf_rd_1", 5, { insight = 10, flag = "mf_r_down" } },
	{ "One more winter. You'll do it properly", "It was so nearly right. It was only that last bit. You'd be a fool to go up now, when you could go up perfect. You're not in a hurry. You go down, and you get the nail, and you rub out the chart with your sleeve; and you put at the top, very neatly, *1*.", "mf_re_1", -4, { insight = 8, flag = "mf_r_more" } } } },

{ "mf_rb_1", "The Last Button", "eastern_road", [[It goes out of you like a dog out of a gate.

You'd thought that there'd be an edge. There isn't one. It's over the wall, it's all down the field, and it's still coming. And you're in it. That's what you'd never have guessed. You've been standing at the door all these years, holding the lead, and thinking that you were the one with the shoes on.

You can feel the hill. You've got it all along your side, like somebody asleep. You've got forty lambs. You've got every puddle in the road, and there's a sky in each of them; and there's a coat, down there, by a gatepost, with its mouth open.

It's a nice coat. You're fond of it. It looks so small.

You go over Stonegate about noon. There's a man on a step, with his sleeves up, and he tips his head back. You don't do anything. You only go by. "That's better," says Jian. He's shut his eyes. You've been in that town a week, and told him all kinds of clever things, and you never once saw his shoulders come down.

There's a girl hanging out sheets. There's an old woman who can't get warm. You go in at the window. It's no trouble. You aren't trying to be good. You're just there, all over her, like a Tuesday.

You ought to be getting back. You think that in the afternoon. The light's gone long. There's the coat, sat against the post, and it's got frost on its eyebrows. You've got to get all this into *that*; and there's a sleeve, you think, and you've got to do something with a thumb.

What was it that they called you?]], {
	{ "Go back for the thumb", "It takes you till midnight. It's like getting a tent into its bag. You get the feet, and they're a shock. You sit there against the post, and everything hurts, and it's marvellous: it's all in one place. You've got snow down your neck. But you can hear it, all round you in the dark, like a big soft animal, lying down as near as it can get.", "mf_rb_2", 5, { insight = 10, flag = "mf_r_thumb" } },
	{ "Stay out one more hour", "It's only that the moon's coming up. You've never seen it from both sides. You go up a bit; you go right along the top of the hills, and there's the sea, you'd no idea that it was so near. You'll go in when it's set. It's a good long while before you think of that again, and you've to go back a fair way to find out what it was that you meant by in.", "mf_rb_2", 0, { insight = 10, flag = "mf_r_moon" } },
	{ "Go and look at the three of them", "You know them at once. You know them by how they breathe. They're under a tree, or they're at the inn, they're just where you'd have thought; and Vesh puts her nose up. \"That's funny,\" she says. She's looking straight at you. \"It smells like...\" She can't get it. She goes on standing there with her face turned up. You go round and round her like a cat.", "mf_rb_2", 4, { insight = 10, flag = "mf_r_nose" } } } },

{ "mf_rb_2", "Called In", "eastern_road", [["It's no good shouting," says Vesh. "I've tried shouting."

They've found the coat. They'd come up on the first fine day; and it hadn't looked round. It's got a robin on it. Halden's put his own hat on its head, and he's sat down next to it, in the wet, and he's got hold of one of the hands.

"It is quite warm," he says. He keeps on saying it.

"It's not in there," says Vesh. "It's *here*. It's all over the place. I've been walking about in it since breakfast." She's got her two arms out. "What d'you want to go and do that for?" she says to the sky. Her voice has gone. "I'd got used to you with a face."

You'd like to say. You've not got anything to say it with. You blow her hair about.

You could go in. It's all there still, just as you'd left it, there's a bit of plum in the pocket. You'd fit. You'd have knees again, and you'd have to be told things twice; you'd be in one place, and never in any other. You'd know what that hand felt like.

Or there's all this.

Yezi hasn't said a word. She's gone and stood in front of the coat, and she's got down on her heels, so as to look at it from underneath. She's seen something like this at home. They'd put up a plaque.

"They used to tell us that it was the best thing that you could be," says Yezi. "Everything. They'd say it as if somebody'd *won*." She does up the top button. She's very careful. "I'd always think, but who's going to have their dinner?"

She says your name. She doesn't shout it. She says it in the voice that you'd use to somebody in the next room.

And everything stops, right the way out to the sea, to hear what she wants.]], {
	{ "Go in to them, every evening, for an hour", "You come down out of the hills at six, and you put it on. It gets easier. It's stiff in the knees, and it's never quite dry. Vesh hits it, quite hard, in the arm. \"That's for the shouting,\" she says; and then she won't let go of it. You've got your hour. You eat everything that there is. You've never tasted anything so particular as an egg.", "mf_rb_end", 6, { insight = 10, flag = "mf_r_hour" } },
	{ "Stay out. But blow the hat straight", "It's Halden's. It's gone over one ear, on that coat, and you put it right. It takes you three goes, you're so big. They all see. Nobody says anything. \"Well,\" says Halden. He gets up; he's got a wet seat to his trousers, and he's crying, and he's got a hand up, feeling at the air as you'd feel a stuff in a shop. \"It is a very good quality,\" he says.", "mf_rb_end", 3, { insight = 10, flag = "mf_r_hat" } },
	{ "Try to remember which one's Yezi", "There are three of them. There's one who's saying a word. It's a nice sound, there's one like it that the stream does. You know that you know it. You go all through yourself, looking, there's so much, there's ever such a lot of grass; and by the time that you've come back to say so they've been gone for a good many years, and somebody's built a wall.", "mf_rb_end", -2, { insight = 8, flag = "mf_r_which" } } } },

{ "mf_rc_1", "People Who Can't", "eastern_road", [[There are eleven by the end of the week. You've had to put the barrow in the stream.

The man's got the goat because he couldn't leave it. The girl with the suitcase is Wyn; she's running away, and it keeps on running her back. There's a very old soldier, called Osric, who'd been told that there was something up there which would let him put it down, and he won't say what. There are two brothers who've each only come to look after the other.

They sit all along the wall. They've got their hands in their laps.

"I can't do it," you tell them. "I did it once, by mistake, and I noticed."

They nod. They get out their pencils.

You've had teachers. You know how it goes: there's one who can, and there's a row of people who can't, and it comes down off the one on to the others like soup. You haven't got any. You've got a hut, and a broom. You've got a wall with a chart rubbed out on it. You think of what it was that you'd have liked, in October, when it was dark, and you were turned round for the thirtieth time; and it wasn't to be told how.

"All right," you say. "Who's had their breakfast?"

You go up in twos. The one walks, and the other one watches. They shout out when they see it, the going away; and there's a great deal of laughing. It gets to be so that you can tell from the bottom of the hill who's been turned, by the way that everybody claps.

Osric won't go up. He sits there with his stick. "I'd sooner see you do it, first," he says to you. "You said you'd done it. I'd like to know that it can be done."

It goes quiet, all down the wall.

And it's a funny thing. You've not been up for nine days.]], {
	{ "Go up, and get turned round in front of everybody", "You do it badly. You're thinking of them the whole way. It turns you at eleven, you've not been turned at eleven since the autumn; and there you are, coming down, with your ears red, and eleven people looking. Nobody claps. Then Osric gets up. He gives his stick to the goat. \"Well,\" he says, \"if that's all that it is,\" and off he goes up the hill.", "mf_rc_2", 7, { insight = 12, flag = "mf_r_shown" } },
	{ "\"I'll go when you've gone\"", "You'd said it to be kind. He looks at you from under his eyebrows; he's known a lot of officers. \"That's one way of not going,\" says Osric. You laugh. You see to the soup. And in the night you're lying there, with somebody's elbow in your back, and it comes round again and sits on your chest. It's got a point.", "mf_rc_2", 2, { insight = 8, flag = "mf_r_last" } },
	{ "Sit down on the wall next to him", "You don't say anything about the road. You shell some peas. He's got big, slow hands. He tells you about it, after a while; it isn't very long. It's just a name, and a bridge. He'd never told anyone, since they'd only have said that it wasn't his fault. \"No,\" you say. You move the bowl over. \"Was it raining?\" you ask him; and he looks round at you as if you'd opened a gate.", "mf_rc_2", 6, { insight = 10, flag = "mf_r_peas" } } } },

{ "mf_rc_2", "The First One Through", "eastern_road", [[It's Wyn. It would be.

She wasn't even trying. She'd got a jar, and she was after a newt. She goes up past the thorn tree with her eyes on the ditch, she's at the gatepost, and she's round it. You're all of you standing there with your mouths open. You can hear her, on the other side, telling the newt to keep still.

She doesn't come back.

Nobody makes a sound. The goat's stopped chewing. And there's a shriek from up there, the sort that only an eleven-year-old's got, "I'M *THROUGH!*" and half a minute goes by; and down she comes, soaked, running, with the jar held up in front of her, and she goes smack into your middle.

"I was, though!" says Wyn. "I was through! Did you see?"

You saw. You've got her by both ears. You're all shouting. Dorrit's sat down on the ground. You've been turned round on that road something over four hundred times, and you've never once in your life been as happy as this.

You think about that, later on, when they've gone to bed.

There's something in it that isn't comfortable. You could go up tomorrow. You know that you could, you've had it in your feet for weeks. You'd go up past that post, and you'd not think anything about it, and you'd be gone. It takes a month to come down from there. It takes thirty years, sometimes. And there were two more at the gate tonight, with a handcart. They'd asked for you.

You'd never have thought it. You'd been so sure what the hill was for. You've got ready. You're as ready as anybody's ever been; and there's nobody else who'd remember to put the peas in to soak.

There's a light, still, in the window up at the bend. Someone's gone up to practise.]], {
	{ "Go and hold the lamp for them", "It's Dorrit. They'd not wanted anyone to see. You don't say anything. You hold it so that they can see their feet. They go up, and they come down; they go up, and they come down. You can feel it, each time, when it's going to turn them, like a step that you know is there in the dark. You don't tell them. You hold the lamp. It's getting light, and you've not thought about yourself since supper.", "mf_rc_end", 7, { insight = 12, flag = "mf_r_lamp" } },
	{ "Paint a sign for the wall", "You make a mess of it. You run out of room. NOBODY HERE KNOWS HOW, it says. SOUP AT SIX. You nail it up at the bottom of the road, where you'd have seen it, if there'd been one. People stop. You see them read it with their bags on, all ready to be told; and there's a sort of shake goes through them, and they put the bags down.", "mf_rc_end", 6, { insight = 10, flag = "mf_r_sign" } },
	{ "Ask them who'd do the peas, if you weren't here", "You ask it at breakfast. You say it as though it were nothing. There's a silence, and they all of them put their hands up. The goat man's done them twice already; you'd thought that it was you. You look at your porridge. It ought to sting, and it does. It's as if somebody'd come up behind you, and taken hold of the other end of a table.", "mf_rc_end", 6, { insight = 12, flag = "mf_r_hands_up" } } } },

{ "mf_rd_1", "Breathing Out", "eastern_road", [[It takes four days. You'd no idea that you'd got so much.

There's all that you'd picked up on the road. There's what they'd taught you, and what you'd worked out for yourself and been so proud of. It goes out in the cold like breath, and hangs there, and there's nobody in it. You keep on thinking that must be the lot. You go through your pockets.

It's the ears that you notice first. You'd been able to hear a mouse turn over. It's just gone quiet; there's a sort of a wool on things. Then you're cold. You'd forgotten cold. You'd thought that you'd been having it. And you go to pick up what you fight with, to hang it on its nail, and it's *heavy*. It's a great long lump of a thing, and you've got it by the wrong end.

You sit on the edge of your shelf. Your knees hurt. You've got a spot coming.

There's just the last bit. It's right down at the bottom, and it's no bigger than a bean. It's what you'd had from the very first morning, when you'd sat there with your eyes shut feeling silly, and something had gone *lower down*. You'd told everybody. There'd been nobody to tell, and you'd told a hedge.

If you keep that, you could have all the rest of it back by the summer.

If you don't, then you can't. You know that, as you'd know it about a stair. You don't get asked twice. You'll have a bad back, and forty years, and a cough every November. The three of them will be up there, going along the tops of things like birds. They'd have to slow down for you.

You hold it. It's warm. It doesn't say anything.

You're so frightened. It's just as it was when there wasn't any floor.]], {
	{ "Let it go", "You breathe out. It's such a little one. It goes up past your nose, and there's a second when you could have it back; and it goes under the door. That's all. You sit there. There's a hut, and it's got half a roof. You're hungry. You start to cry, and you find, a good way into it, that you're also putting your boots on.", "mf_rd_2", 6, { insight = 12, flag = "mf_r_bean" } },
	{ "Give it to the thorn tree", "It's only that you don't like to waste it. You go up there in your socks, and you put your hand on the bark, and you push. It's like giving away a kitten. You stand and look at it. It's a scrubby old thing. It's March, there's snow on the wall yet; and it comes out, the entire tree, all at once, as white as a wedding, and it frightens the wren out of its wits.", "mf_rd_2", 7, { insight = 12, flag = "mf_r_thorn" } },
	{ "Keep it till the morning. Then see", "You go to sleep with it. You've got your two hands round it, and your knees up. You dream about nothing much. And in the morning you've got a stiff neck, there's sun on the floor, and you look, and your hands are open. You'd let it go in your sleep, as you'd let go of a toy. You feel all round the blanket for it. You feel a bit left out.", "mf_rd_2", 4, { insight = 10, flag = "mf_r_asleep" } } } },

{ "mf_rd_2", "The Gate", "sealed_throne_gate", [[You go up.

It's a hill. It's a good deal steeper than you'd remembered. You have to stop at the thorn tree to get your breath, and you've not got a thought in your head but your breath; and it's a while before you look about you, and you're well past the bend, and there's a view.

It takes you three days. You've got blisters. You've never seen so much of a road.

There's a gate at the top, and it's as big as a church. It's shut. There's a pane gone, up in the corner. There are marks on it, all over, where people had hit it with things. You know what you're supposed to feel. Everybody'd told you. There's a weight that comes off it which would put a master on their knees; and you stand there, and you can't feel anything at all. You're just a person in front of a door.

You knock.

Nothing happens. You blow your nose. You knock again.

"Who is it?" says somebody, from a very long way in.

You think about that. You'd had such a good answer to it once.

"Nobody," you say. "I've come up the road."

There's a silence. It goes on for so long that you've sat down on the step.

"What have you come for?" says the voice. It's right behind the wood. It sounds like something that's had its back against the other side of that for three thousand years. "Is it to break it? Is it to mend it? They come to do the one, or they come to do the other. I am to ask you which."

You've got one plum left. You look at it. You look at your feet.

"I only wondered if you wanted anything," you say.

And you hear it slide down. You hear it sit, right down on the floor, on the other side, with its back to your back, and just the door between.]], {
	{ "Stop there, and talk to it", "You tell it about the hut. You tell it about the chart. It wants to hear all about the wren. It had thought, it says, that it was keeping the world out. It'd been doing it for so long. It had never heard of anybody's being kept out who hadn't wanted something. \"Is it cold out there?\" it says. You say that it is, rather. And there's a noise like the ice going, and a great deal of dust.", "mf_rd_end", 7, { insight = 14, flag = "mf_r_talk" } },
	{ "Put the plum through the hole", "You have to stand on your bag. You get your arm in, right up to the shoulder, and you feel about; and something takes it out of your fingers, ever so carefully. It's quiet. \"It has a stone in it,\" says the voice. You tell it that you're meant to spit it out. There's a wait. You hear it go right across a floor that's as big as a town, bouncing, and something that hasn't laughed since they made the hills.", "mf_rd_end", 7, { insight = 14, flag = "mf_r_plum" } },
	{ "Fall asleep against the door", "You didn't mean to. You've walked for three days. You've got your mouth open; and you're so ordinary, and so tired, and there's nothing in you for it to push at. It's been leaning on that door with the whole of its weight since before there were kings. It can hear you breathe. It holds its own. It begins, very slowly, so as not to wake you, to stop.", "mf_rd_end", 6, { insight = 14, flag = "mf_r_nap" } } } },

{ "mf_re_1", "The Second Winter", "eastern_road", [[It goes so well.

You've mended the roof. You've got a proper lamp. You'd wasted such a lot, the first time, on being miserable, and you don't do that now; you're up at four. You've found out that there's another whole form inside the form. There's a way of standing on snow. You can put a candle out by thinking of the dark.

You go up to the bend on the first of the month, just to see. You look at it from eighteen. It's not that you couldn't. You'd be through there in a minute, it's only that you wouldn't be going through *well*.

"You look different," says Halden. They've come up for the day. They do that. Vesh has brought you a pie.

"I'm nearly there," you say.

"Where?" says Vesh.

You laugh. You show them the candle. Yezi claps; and she stops, and she looks at the candle, and at you. She's the only one of them who's ever had to do with people who are nearly there. Her grandmother was one.

"There was trouble in the spring," says Halden. "We went up as far as the gate. It asked for four." He's got a scar on his chin that you don't know. "We thought that we would see if you were..."

"In the autumn," you say. "I'd be no use to you, like this. I'll be ever so much better in the autumn."

"You're all right now," says Vesh.

She says it with her mouth full. She's got crumbs on her. It goes straight in, and it hurts; and you hold it up to the light, and it's just the sort of a thing that somebody'd say who hadn't seen the second form.

They've stayed longer than you'd meant them to. You can see the light going. You've not done your four o'clock.]], {
	{ "Go down with them. Only for supper", "You'd got your coat half on. You go as far as the gate with them, you go as far as the stream. They're all talking. There's a word that they've got for something, some joke, it's about a hen; you'd have to have been there. You stop to do up your boot. \"Go on,\" you say, \"I'll catch you up,\" and you look back at your window. You'd left the lamp in.", "mf_re_2", -2, { insight = 8, flag = "mf_r_supper" } },
	{ "\"I'll see you in the autumn\"", "\"Yes,\" says Halden. He shakes your hand. You can tell by the hand; it's how he'd do it on a quayside. Vesh leaves the dish. You wash it up, and you put it on the shelf, for when she comes for it. You've a very good four o'clock. You come to the end of it, and there's the dish.", "mf_re_2", -4, { insight = 8, flag = "mf_r_autumn" } },
	{ "Show them the second form", "It's beautiful. It's the best that you've ever done. You can hear the snow stop, to watch. You come to the end with your arm up, and you hold it, and you count four; and you look round. They're all standing there in a row, quite still, with their hats in their hands. You'd seen people stand just like that, somewhere. It wasn't at anything that was going to get up again.", "mf_re_2", -3, { insight = 10, flag = "mf_r_form" } } } },

{ "mf_re_2", "The Dish", "eastern_road", [[It's on the shelf. You dust it.

You don't keep a chart now. You know it by the thorn, which has got so big that it's holding up the wall. You can stand on water, and on smoke. You've not needed any dinner since the year of the floods. There was a man came once, with a flag, and eighty horses; he'd heard that the strongest person in the world lived in a hut. He wanted to know if it was true. You looked at him, and all the horses lay down.

It's coming on. There's just a bit in the third form that isn't clean.

Vesh came up by herself, the last time. She'd got a stick. You'd thought that it was somebody's mother.

"I've come for my dish," she said.

You got it down for her. You'd kept it so nicely. She sat on the end of your shelf, and she turned it round and round. She couldn't get over your face. "You've not got a line on it," said Vesh. "You've not got one." She told you about Halden, and where they'd put him. It was a good place, it had got a view of the ferry. She told you that Yezi had learned to whistle.

"We did all right, with the three," she said. "It took a bit longer." She'd got her breath back. "I used to tell them about you. I'd say, there was four of us, once, for about a week. I'd say, that one had better plums than me."

She got up. She had to do it in two goes. You could have lifted her off that bed with your eyes; and you stood there. You were thinking that if you were to go down that hill with her, just to the bottom, holding her by the arm, it'd be the whole of the four o'clock.

"Come on, then," said Vesh. She'd got her hand out. "It's all downhill."]], {
	{ "Take her arm", "It weighs nothing. You go down with her. She has to stop at the wall, and at the stream, and there's a stile. She talks all the way. You'd forgotten that there were so many people in the world. You see her to her door; and you're back up there by dark, and you've missed it, there's a hole in the row, right in the middle, for the first time in all those years. You find that you go and look at it. You go and look at it quite often.", "mf_re_end", 3, { insight = 12, flag = "mf_r_arm" } },
	{ "\"In the autumn\"", "She laughed. She'd got two teeth. She patted you on the chest, as you'd pat a good wall. You watched her all the way down; you can see for nine miles, now, if you want to. She stopped at the bottom. She was too far off to know that you could see. She held the dish up in front of her, and she had a look in it, and then she wiped it out with her sleeve as if there'd been something left.", "mf_re_end", -4, { insight = 12, flag = "mf_r_teeth" } },
	{ "Ask her how you get past the bend", "It only came to you when she'd gone out of the door. You'd known it, once. You'd had it in your feet. \"The bend?\" said Vesh. She looked where you were pointing. \"That? You just go up it, duck.\" She showed you. She went up there on her stick, past the thorn, talking about her hip; and you could hear her still talking, round the other side. You stood at eighteen. You'd got one foot off the ground.", "mf_re_end", 0, { insight = 14, flag = "mf_r_duck" } } } },
}

M.ends = {}

M.late = {
	{ "mf_ra_1", "sir_not_ready", "\"It might be your boots,\" says Vesh.", "\"It meant that you weren't ready,\" you'd told him, over a cup. You'd put your hand on his arm. You can feel your ears going hot." },
	{ "mf_ra_1", "want_none", "You do it again.", "You try to think what it was that you'd wanted so much, up there, that you'd got ahead of yourself. You can't. You'd told a fire that you'd let it know. It seems hard to be sent home for it." },
	{ "mf_ra_2", "want_count", "You could sweep that floor.", "You count them. You do it before you can stop yourself. One, two, three; and you think, if they go round that bend, then who's there to get to four?" },
	{ "mf_ra_2", "rc_honest_unsure", "So that's the most that anybody's ever been able to tell you.", "You'd told them so yourself, over a fire. \"I've got my own reasons. I'm still sorting them out.\" You'd thought that it sounded rather well. It would seem that the road was listening." },
	{ "mf_ra_3", "want_strong", "You think, *Well, what have I got?*", "You'd wanted to be so strong that nobody could drop you. Nobody has. You've been set down, every morning for a fortnight, on your own two feet, as you'd put back a cup." },
	{ "mf_ra_3", "mf_r_quiet", "It's five o'clock. There's nobody coming.", "There might have been. You'd only have had to say. You've said it since, a good many times, out loud, to the broom." },
	{ "mf_ra_4", "mf_r_wait", "It's snowing yet.", "They came on the Sunday, the three of them, through all that, with a pan of something in a blanket. They stood outside, stamping. You'd got your foot in the air. You called out that you'd only be a minute." },
	{ "mf_ra_5", "want_why", "You don't know. That's what's the matter.", "You'd have given anything, a while ago, for somebody to tell you why. You can see Dorrit wanting it. It's got just the same look on it as a dog at a table." },
	{ "mf_ra_6", "want_home", "What did you want to be ready *for*?", "There's a hall, and there's a switch. You'd thought that it was at the other end of this, somehow, if you got good enough. You turn that over. Nobody'd ever asked you to be good enough for that hall. You'd only had to wipe your feet." },
	{ "mf_ra_6", "mf_r_alone", "And you could go up it now.", "You find that you'd like to tell somebody. You think of a barrow, with one bad wheel. It went off down there in the dark, with a pane of glass in it for this very gate." },
	{ "mf_rb_1", "mf_r_ran", "It goes out of you like a dog out of a gate.", "You'd run at this road, once, with your head down, and hit Halden. It's funny to think that there'd been all this in there, the whole time, trying to get out of the way." },
	{ "mf_rc_1", "mf_r_hands", "They nod. They get out their pencils.", "There's a pair of them who've tried it holding hands. You tell them that you did that. \"What happened?\" they say. \"It was very friendly,\" you say." },
	{ "mf_rd_1", "mf_r_asked", "You hold it. It's warm.", "You'd stood on this road with your hat in your hand, and asked it why. You think that it did tell you. It had only been waiting till you'd got a hand free." },
	{ "mf_re_1", "want_count", "They've stayed longer than you'd meant them to.", "You'd wanted somebody to notice that you were gone. They've noticed. They come up that hill and they notice it, all three of them, every time, with a pie. It's you that keeps on not being in." },
}

M.join = {}
M.turn = {}
return M
