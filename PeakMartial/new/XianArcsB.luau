-- XianArcsB (v27, Phase B2, hand-written): real branches for the arcs the checker found flattest.
-- Each branch leaves its arc's decision chapter, forks inside itself, and comes out somewhere the old roads never went:
-- further down the story, or a bad ending that sends you back to try again.
-- Node choices: { title, desc, karma, to, fx }. `to` is a node key in the same branch or a real step id.
local A = {}

A.BRANCHES = {
	-- 1. Reliquary Terraces: the relic that is alive
	{ key = "relic", anchor = "a20_decision", title = "Climb to the ninth shelf instead", desc = "Nobody has been up there in a hundred years. Something up there has noticed.", karma = 0,
		nodes = {
			a = { "The Ninth Shelf", [[The terraces climb past where the pilgrims stop, past where the monks stop, past where the stairs stop. You climb the last of it on your fingers.

The ninth shelf holds one relic. It is a finger bone the length of your forearm, wrapped in red silk gone brown, and it is warm.

When you reach for it, it moves. Not much. The way a sleeper turns toward a voice.]], {
				{ "Speak to it", "Whoever it was, they were someone.", 3, "b" }, { "Wrap it and carry it down", "Let the monks decide.", 0, "c" }, { "Break it open for the marrow", "Relic marrow. Every alchemist's dream.", -6, "d" } } },
			b = { "The Bone Answers", [[It does not speak. It remembers at you.

A mountain. A war. A woman with one arm who held a pass for nine days while the world behind her packed up and ran. This is the finger she pointed with.

You feel her want something very simple: to be put down somewhere with a view.]], {
				{ "Carry her to the cliff edge", "A view, as asked.", 5, "e" }, { "Ask her what the terraces are hiding", "She would know.", 1, "c" }, { "Keep her. A relic that remembers is worth a sect.", "She goes cold in your hand.", -4, "d" } } },
			c = { "Yuen's Face", [[Yuen sees what you are carrying and goes white.

"Put it back," he says. "No. Don't. If you put it back now it will know we were afraid." He laughs, badly. "That shelf is why the terraces exist. Everything below it is just there to keep people from climbing up."

Behind him, bells start ringing on their own.]], {
				{ "Take it out of the terraces, tonight", "If it is dangerous here, it can be safe somewhere else.", 2, "e" }, { "Make Yuen tell you everything", "Now. While the bells ring.", 0, "e" }, { "Use it to make the monks kneel", "They clearly fear it.", -6, "d" } } },
			d = { "Marrow and Ash", [[The bone opens like a seed pod. What is inside is not marrow.

It is nine days of holding a pass, all at once, poured straight into your meridians: the cold, the arrows, the arm that came off on the fourth day. You cultivate a decade of endurance in a heartbeat.

You are still screaming when the monks find you.]], {
				{ "Swallow it all", "Strength is strength.", -4, "bad", { qi = 0.3, body = 1 } }, { "Fight it back out of you", "Not like this.", 3, "e", { hp = -10 } } } },
			e = { "A View", [[You leave her on a ledge above the clouds where she can see three provinces at once. The silk falls away in the wind. The bone is just a bone now, and then it is just dust.

The terraces are quieter when you come down. The monks will not look at you, but the old abbot bows lower than he has to.

Below, the road east is already full of banners.]], {
				{ "Go down to meet the banners", "Whatever comes next.", 2, "a21_entry", { insight = 3 } }, { "Leave before the siege, by the goat path", "You have done your part here.", 0, "a22_entry" } } },
			bad = { "BAD ENDING: The Tenth Day", [[You hold. You hold the way she held, and you do not stop, because the bone does not know the war ended. Nine days. Ten. Your body becomes a pass that no one is trying to cross.

White.

"She was my friend too," Xian says quietly. "Again, and let her rest this time."]], {
				{ "Wake at the foot of the terraces", "The ninth shelf is empty. You know where she is.", 0, "a20_decision" } }, bad = true },
		} },

	-- 2. Reliquary under siege: open the gate
	{ key = "gate", anchor = "a21_crossroads", title = "Open the gate and walk out to them", desc = "Alone. Unarmed. The faithful are people too.", karma = 4,
		nodes = {
			a = { "Through the Gate", [[The bar is heavier than it looks. Behind you, someone shouts your name and then stops.

Outside, four thousand of the faithful go silent at once. Nobody has ever opened this gate to them. They do not know what to do with it. Neither do you.

At the front, a girl of maybe twelve holds a banner bigger than she is.]], {
				{ "Kneel to the girl", "Meet them lower than they expected.", 5, "b" }, { "Ask for whoever leads them", "Talk to the one who can say yes.", 0, "c" }, { "Kill their banner-bearer as a warning", "A message they will understand.", -14, "d" } } },
			b = { "Lower Than the Banner", [[The girl stares at you. Then she sits down in the dust, banner and all, and four thousand people slowly sit down with her.

"My mother is inside," she says. "She went to pray and they closed the gate. We came to get her."

The siege was never a siege. It was a crowd of families who did not know how to knock.]], {
				{ "Bring her mother out yourself", "Small things first.", 4, "e" }, { "Take their grievance to the council", "Make it a real conversation.", 1, "c" } } },
			c = { "Kessen of the Faithful", [[Their leader is a tired man called Kessen with a farmer's hands and a scholar's squint. He has a list: a son taken as a novice and never returned, a tithe that tripled, a well the terraces claimed.

"We don't want your relics," he says. "We want our children to be allowed to visit."

It is the most reasonable demand you have heard all year.]], {
				{ "Carry his list inside and make them read it", "Every line.", 3, "e" }, { "Promise him anything and close the gate again", "A lie buys time.", -5, "d" }, { "Tell him the council will never listen", "Honesty, at least.", 0, "f" } } },
			d = { "Blood on the Steps", [[It works the way terror always works: quickly, and then all at once.

The faithful break. Some run. Some do not, and those ones have nothing left to lose, and they come up the steps in a wave that does not care what realm you are.

The terraces will call you their saviour for a hundred years. The valley will call you something else.]], {
				{ "Hold the steps", "To the end.", -3, "bad" }, { "Retreat inside and bar the gate", "Let the walls do it.", -2, "a21_exit" } } },
			e = { "The Gate Stays Open", [[It takes all night. The council shouts, then argues, then, near dawn, listens.

By morning, mothers are walking out of the terraces into the arms of their children, and novices are walking out to parents they had been told were dead. Kessen weeps without embarrassment.

There will be no battle at the Reliquary. The war that was coming will have to find another door.]], {
				{ "Walk on with the faithful's blessing", "A thousand people know your face now.", 4, "a22_entry", { karma = 3, insight = 2 } }, { "Stay to help them rebuild the well", "One more day.", 3, "a21_exit" } } },
			f = { "Kessen's Choice", [["Then we have nothing to lose," Kessen says, and you see him decide.

He does not attack. He sits down in front of the gate and starts to fast. By evening, two hundred are fasting with him. By the third day, the novices inside can hear their families singing.

On the fourth day the abbot opens the gate himself.]], {
				{ "Fast beside him", "If he can, you can.", 4, "e" }, { "Leave them to it", "This is theirs to win.", 0, "a21_exit" } } },
			bad = { "BAD ENDING: The Steps", [[You hold the steps for an hour, then two. There are always more of them, because you made sure every one of them had a dead child to avenge.

White.

"Saviour," says Xian, not kindly. "Again. Try opening the gate wider."]], {
				{ "Wake at the Inner Gate", "The bar is still in your hands.", 0, "a21_crossroads" } }, bad = true },
		} },

	-- 3. Monastery of Nine Names: the tenth name
	{ key = "tenth", anchor = "a26_council", title = "Ask about the tenth name", desc = "There are nine names carved over the gate, and a space for one more.", karma = 0,
		nodes = {
			a = { "The Empty Space", [[The convocation goes quiet. The eldest monk, who has not spoken all day, sets down her cup.

"Nine names," she says. "Nine people who gave up their names to hold this mountain together. The tenth space is for whoever comes next. It has been empty for four hundred years."

She looks at you for a long time. "Usually people don't notice it."]], {
				{ "Ask what it costs", "Everything, probably.", 2, "b" }, { "Ask what it gives", "Fair question.", 0, "c" }, { "Carve your own name there tonight", "Take it before anyone else can.", -6, "d" } } },
			b = { "The Cost of a Name", [[It costs your name, she tells you. Not the word. The thing the word points at. Your mother's voice saying it. Every letter ever addressed to you. Who you were before you climbed the mountain.

In return the mountain holds you, and you hold the mountain, and nothing that walks the world can make you leave.

"Most refuse," she says. "The nine did not refuse. I'm still not sure whether they were brave."]], {
				{ "Give it", "You have carried it long enough.", 4, "e" }, { "Refuse, and thank her for the truth", "Not this life.", 2, "f" } } },
			c = { "What the Mountain Gives", [[The mountain gives a seat at the centre of the formation. Nine voices in your head that are older than empires. Protection. Patience. A view of everything that happens in the north.

"And a leash," says Wei Lan, from the back of the hall. "Don't forget the leash. The nine have not left this mountain in four hundred years."]], {
				{ "Ask Wei Lan what she knows", "She sounds like she knows.", 1, "f" }, { "Accept the leash", "Power has a price. This one is honest.", 0, "b" }, { "Look for a way to take the seat without the leash", "There is always a way.", -4, "d" } } },
			d = { "A Name Carved at Night", [[The chisel is easy to find. The stone is harder than steel, but your Qi is harder still.

When you finish the last stroke, the nine names start to bleed light, and nine voices speak in your head at once, and none of them are happy.

"Thief," they say. "Then hold it, thief. Hold it all."]], {
				{ "Hold it", "You asked for this.", -4, "bad", { qi = 0.25 } }, { "Scratch your name back out", "Before it sets.", 2, "f", { hp = -15 } } } },
			e = { "The Tenth", [[You do not remember the ceremony. That is the point.

When you come back to yourself, the monks call you Tenth, and it fits better than anything you can remember being called. The mountain hums under your feet. Far off, in the north, you feel something old begin to move, and you know exactly where it is.

The nine are pleased. They say so, constantly.]], {
				{ "Go down the mountain, carrying it with you", "A leash is long when the mountain is big.", 3, "a28_entry", { flag = "tenth_name", insight = 4 } }, { "Stay, and learn the north first", "Patience is part of the price.", 2, "a27_entry", { flag = "tenth_name" } } } },
			f = { "The Space Stays Empty", [[The eldest nods as if you passed a test you did not know you were taking.

"Good," she says. "The tenth should be someone who wanted it less than you do." Then, more quietly: "Come back when you're old."

You leave the convocation knowing more about the mountain than any guest in four hundred years.]], {
				{ "Go on", "With a secret.", 1, "a26_exit", { insight = 2 } }, { "Ask Wei Lan to walk you down", "She has more to say.", 1, "a27_entry" } } },
			bad = { "BAD ENDING: The Leash", [[You hold it. The mountain, the north, the nine furious voices. You hold it for a year, then ten, then you stop counting, and one morning a pilgrim reads the tenth name over the gate and does not recognise it as anyone's.

White.

"You wanted it more than they did," Xian says. "That was the problem. Again."]], {
				{ "Wake at the convocation", "The tenth space is still empty.", 0, "a26_council" } }, bad = true },
		} },

	-- 4. The Threshold Between: stay in the gray
	{ key = "gray", anchor = "a30_reckoning", title = "Do none of it. Stay in the Gray.", desc = "No forgiving, no binding, no severing. Just stay.", karma = 0,
		nodes = {
			a = { "Staying", [[You sit down in the gray. Xian, who was braced for anything except this, looks almost hurt.

"You can't stay here," it says. "This is a hallway."

"Then I'll be the first person to live in a hallway," you say, and the gray, which has never had anyone choose it, does something it has never done. It makes you a chair.]], {
				{ "Thank the gray", "It tried.", 3, "b" }, { "Wait for Xian to explain itself properly", "Take all the time it needs.", 0, "c" }, { "Find out what else the gray will do for you", "Hallways have doors.", -3, "d" } } },
			b = { "The Gray Is Lonely", [[The gray is not a place. It is the leftover of every decision anyone ever made without thinking, piled up in the space between worlds.

It has never been thanked. It doesn't know what to do with it. It makes you a cup of tea that tastes like the inside of a cloud.

"Don't," Xian says. "If you're kind to it, it will want you to stay."]], {
				{ "Stay a little longer anyway", "Somebody should.", 4, "e" }, { "Promise to come back, and go", "A visitor, not a prisoner.", 2, "f" } } },
			c = { "Xian, Without Cover", [[It takes a long time. Xian is bad at explaining itself, the way very old things often are.

It made you a doorway because it was lonely. It was lonely because the other gods closed their doors. It closed its own door, once, and someone died outside it, and it has been keeping doors open ever since.

"That's it," it says at last. "That's all of it."]], {
				{ "'That's enough.'", "Forgiveness, of a kind.", 4, "f" }, { "'It isn't. But it's honest.'", "Not quite forgiveness.", 1, "f" }, { "'Then you owe me.'", "And debts get paid.", -4, "d" } } },
			d = { "What the Gray Will Do", [[A great deal, it turns out. The gray will hold anything you put in it. Grudges. Memories. People.

You could put Xian in here. The thought arrives fully formed, like it was waiting for you. A god in a hallway, forever, owing you.

The chair you are sitting on creaks, sympathetically.]], {
				{ "Do it. Shut Xian in the gray.", "It kept you in a white room. Fair is fair.", -8, "bad" }, { "No. Leave, before you think about it again.", "Some doors should stay unbuilt.", 3, "f" } } },
			e = { "A Room in the Hallway", [[You stay three days by the gray's reckoning, which is no reckoning at all. You teach it to make bread. It teaches you to sit so still that time slides off you.

When you leave, your cultivation has settled in a way a year of meditation could not have done, and a small gray room stays behind with your shape in it, in case you ever need it again.]], {
				{ "Step back into the world", "Lighter.", 2, "a31_entry", { qi = 0.15, flag = "gray_room" } }, { "Leave by the door Xian didn't make", "The gray shows you a different one.", 0, "a33_entry", { flag = "gray_room" } } } },
			f = { "Out of the Gray", [[Xian walks you to the edge. Neither of you says anything for a while.

"You could have done any of it," it says. "Forgiven me. Bound me. Cut me loose. Nobody has ever just sat down."

"How did it feel?"

Xian considers. "Like being taken seriously."]], {
				{ "Go on", "The world is waiting.", 2, "a30_exit" }, { "Go on, by the long way", "A different door.", 0, "a31_entry" } } },
			bad = { "BAD ENDING: Two in the Gray", [[You shut the door. The gray holds it shut, because you asked.

You walk out into a world with no guide. Then you realise there is no door out either, because Xian made all of them, and you are still standing in the hallway, and so is it, on the other side of a wall you built.

White, at last.

"I would have let you go," Xian says. "Again."]], {
				{ "Wake at the Reckoning", "The gray hasn't made you a chair yet.", 0, "a30_reckoning" } }, bad = true },
		} },

	-- 5. First Archive: wake the archive's own mind
	{ key = "archive", anchor = "archive_crisis_decision", title = "Wake the Archive itself, not the Archivist", desc = "The building has been listening for ten thousand years.", karma = 0,
		nodes = {
			a = { "The Building Listens", [[The Archivist says there is no such thing as the Archive's own mind. The Archivist says it too quickly.

Under the reading hall, under the stacks, under the floor that holds the floor, you find a room with no books in it. Only a single chair facing a wall covered in tiny handwriting that is still, slowly, being written.]], {
				{ "Sit in the chair", "Someone has to read it.", 1, "b" }, { "Read the wall", "From the beginning.", 2, "c" }, { "Burn the wall before it writes any more", "Whatever this is, it is not supposed to exist.", -5, "d" } } },
			b = { "In the Chair", [[The moment you sit, the writing stops. The room waits.

Then a voice that is made of ten thousand years of pages turning says: "Oh. A reader. Do you know how long it has been since anyone read me instead of what I hold?"

It is very, very glad to see you. That is somehow frightening.]], {
				{ "'Tell me what you've written.'", "It has been waiting to be asked.", 3, "c" }, { "'Help us with the Northern Depths.'", "Business first.", 0, "e" }, { "'Obey me.'", "It's a building. You're a cultivator.", -5, "d" } } },
			c = { "The Wall", [[It is a diary. The Archive has kept a diary since the Collapse, in handwriting too small for anyone but itself.

It remembers the Architects. It remembers every reader. It remembers you, from the first day, and what you said to the Archivist, and what you did not say.

The last line, still wet: *I hope this one stays.*]], {
				{ "Promise to come back", "And mean it.", 4, "e" }, { "Ask it what the Archivist hasn't told you", "It knows everything.", 0, "e" }, { "Ask it how to get out", "You don't like being watched.", -1, "f" } } },
			d = { "The Archive Burns", [[It burns slowly, the way ten thousand years of paper burns: grudgingly, and then all at once.

The Archivist screams from three floors up. Every book in the stacks starts to rustle, and then to fall, as the thing that was holding them in order stops.

By nightfall the First Archive is a pile of loose pages and an old woman crying on the steps.]], {
				{ "Leave her there", "You did what you had to.", -5, "bad" }, { "Help her gather what you can", "Too little. Something.", 3, "f", { insight = 1 } } } },
			e = { "The Archive Helps", [[The Archive knows a way into the Northern Depths that no map shows: a reading room that was once a door, closed by the Architects and never reopened.

It opens it for you. It opens it for the Archivist, too, who stands in the doorway and weeps, because in ten thousand years nobody ever told her that the building loved her.]], {
				{ "Go north through the reading room", "A shortcut written in ink.", 3, "northern_journey_begins", { insight = 4, flag = "archive_awake" } }, { "Go down to the mechanism together", "The Archive wants to see it.", 2, "mechanism_chamber", { flag = "archive_awake" } } } },
			f = { "Leaving the Archive", [[You leave by the front door, like a normal reader. Behind you the building is very quiet, and you have the uncomfortable sense of being missed.

The Archivist does not ask where you went. She knows. She is choosing not to say.]], {
				{ "Go on to the preparations", "North waits.", 0, "archive_preparation" }, { "Go back to the entrance hall", "There's more to ask.", 1, "archive_entrance" } } },
			bad = { "BAD ENDING: Loose Pages", [[Without the Archive, nobody knows the way north, or what the Architects built, or why. You try anyway. The Northern Depths do not forgive guesses.

White.

"It was keeping a diary," Xian says. "It wanted you to read it. Again."]], {
				{ "Wake in the reading hall", "The wall is still writing.", 0, "archive_crisis_decision" } }, bad = true },
		} },

	-- 6. Eastern Valley: dig under the door
	{ key = "door", anchor = "eastern_decision", title = "Don't open the door. Dig under it.", desc = "Doors are for being opened. Floors are for being ignored.", karma = 0,
		nodes = {
			a = { "Under the Door", [[Riv thinks it's the stupidest idea he's ever heard. Shan thinks it's brilliant. Bai Feng says nothing and starts moving stones.

Three feet down, the earth turns to worked stone. Six feet down, you find a crawlspace the Architects left for their own workers, still lit by lamps that never went out.]], {
				{ "Go first", "Your idea, your risk.", 2, "b" }, { "Send Riv first", "He's lightest.", -2, "c" }, { "Go alone, at night, without telling them", "Whatever is down there, it's yours.", -4, "d" } } },
			b = { "The Workers' Way", [[The crawlspace is full of small things the workers left behind: a carved bird, a game board, a child's sandal. People lived down here while they built the door above.

At the end of it, the back of the door. From this side, it isn't sealed at all. It just has a latch.]], {
				{ "Open it from inside, for the others", "Everyone goes in together.", 4, "e" }, { "Take the carved bird", "Someone should remember them.", 1, "e" }, { "Lock it from inside", "Let the others find their own way.", -5, "d" } } },
			c = { "Riv in the Dark", [[Riv goes in. Riv does not come out for a long time.

When he does, he is pale and furious and holding a sandal. "There were children down there," he says. "Building the door. The Architects used children because they fit."

Shan sits down very suddenly.]], {
				{ "Go in and see for yourself", "You sent him. You owe him that.", 3, "b" }, { "Apologise to Riv", "It should have been you.", 3, "e" }, { "Tell him it was ten thousand years ago", "It was.", -3, "f" } } },
			d = { "Alone With the Door", [[From the inside, the door listens to you. It has been waiting for someone who came in the back way, the way only the builders did.

It offers you what the Architects kept behind it: the ninth thread, raw, unwoven, enough to make you something no sect has a name for.

You could take it before the others ever know it was here.]], {
				{ "Take the thread", "Nobody will know.", -6, "bad", { qi = 0.3 } }, { "Leave it, and go back up", "Not like this.", 3, "f" } } },
			e = { "All Four in the Dark", [[You go in together, by lamplight, the four of you squeezed into a tunnel built for children.

Behind the door there is no treasure. There is a schoolroom, with small desks and a slate on which someone wrote, ten thousand years ago: WE BUILT THE DOOR. PLEASE REMEMBER US.

Bai Feng reads the threads of it and cries. So, eventually, does Riv.]], {
				{ "Carry the slate out into the light", "They asked to be remembered.", 4, "archive_entrance", { insight = 3, flag = "door_school" } }, { "Seal it gently and leave the valley", "Some things belong where they are.", 2, "eastern_departure", { flag = "door_school" } } } },
			f = { "Back Up Into the Valley", [[You climb out into ordinary daylight. The door above is still closed. It looks smaller than it did.

Nobody says much. Nobody needs to.]], {
				{ "Open the door properly now", "The front way.", 1, "eastern_door_response" }, { "Leave the valley", "Enough.", 0, "eastern_departure" } } },
			bad = { "BAD ENDING: A Thread Too Many", [[The ninth thread does not want to be worn by one person. It was made for a formation, for many. In you alone it pulls tight, and tighter, until it is the only thing you are.

White.

"They used children because they fit," Xian says. "You didn't. Again."]], {
				{ "Wake before the sealed door", "Your hands are clean of earth.", 0, "eastern_decision" } }, bad = true },
		} },

	-- 7. Sealed Throne: one night on the throne
	{ key = "throne", anchor = "throne_deliberation", title = "Sit on the throne for one night only", desc = "Not to claim it. To know what it is like.", karma = 0,
		nodes = {
			a = { "One Night", [[The Warden says no one has ever sat on the throne without claiming it. The Warden is not sure what will happen. The Warden is, for the first time in ten thousand years, curious.

You sit. The throne is cold, and then it is not, and then you can feel every thread that holds the world together, pulling at you like hands.]], {
				{ "Listen to the threads", "Just listen.", 2, "b" }, { "Pull one, to see what happens", "Gently.", -2, "c" }, { "Pull all of them toward you", "If you can feel them, you can hold them.", -6, "d" } } },
			b = { "What the World Feels Like", [[Every thread is a life. A farmer in the south, worrying about rain. A sect master who cannot sleep. A child learning her first breath technique, very badly, and laughing.

The throne does not want you to rule them. It wants you to hear them. That is what the first holder did, before the Collapse: listened, for a thousand years, until listening became a kind of holding.]], {
				{ "Listen until dawn", "As long as you can bear it.", 5, "e" }, { "Find the child, and steady her breath", "One small help.", 3, "e", { karma = 2 } } } },
			c = { "One Thread", [[You pull. Somewhere in the north, a river changes its mind about which way to run. A village that was dry is not dry. A village that was not flooded is.

The Warden makes a sound like stone cracking. "Now you understand," it says, "why nobody sits on it lightly."]], {
				{ "Put the river back", "Carefully. Exactly.", 3, "e", { hp = -10 } }, { "Leave it. Rivers move.", "One village. It happens.", -4, "f" }, { "Pull another", "You are learning.", -5, "d" } } },
			d = { "All the Threads", [[They come to you. All of them. Every life, every river, every breath of every child learning to cultivate.

It is the greatest power anyone has held since the Collapse, and it is screaming, and it is you, and the Warden is shouting something you can no longer hear over the sound of being the world.]], {
				{ "Hold on", "You can do this.", -6, "bad" }, { "Let go. All of it. Now.", "Before it is too late.", 3, "f", { hp = -25 } } } },
			e = { "Dawn on the Throne", [[At dawn you stand up. The throne lets you go without a fight, which the Warden says has never happened.

You do not want to rule anything. You want, very badly, to go outside and look at an ordinary sky. You carry a thousand small voices with you, very faint, like a song heard through a wall.]], {
				{ "Go outside", "Just look at the sky.", 3, "path_world_outside", { insight = 4, flag = "throne_listened" } }, { "Tell the Warden what you heard", "It has been alone so long.", 3, "warden_seventeen", { flag = "throne_listened" } } } },
			f = { "Off the Throne", [[You stand up shaking. The Warden does not say anything, which is worse than anything it could say.

Somewhere a river is running the wrong way because of you. Somewhere, a village is counting what it lost.]], {
				{ "Go back to the deliberation", "Decide properly, this time.", 1, "throne_paths_open" }, { "Go to the village", "Make it right.", 4, "path_world_outside", { karma = 3 } } } },
			bad = { "BAD ENDING: The World Holds You", [[You hold on. The world, in return, holds you, and does not let go. You are every river, every breath, every bad harvest. There is no room left in you for you.

The Warden sits beside the throne for another ten thousand years, keeping watch over the thing you became.

White.

"One night," Xian says. "You said one night. Again."]], {
				{ "Wake at the deliberation", "The throne is cold and empty.", 0, "throne_deliberation" } }, bad = true },
		} },

	-- 8. Elder Xu: go to him alone
	{ key = "xu", anchor = "mortal_world_decision", title = "Go to Elder Xu yourself, alone", desc = "Before the timeline, before the formation. Just you and him.", karma = 0,
		nodes = {
			a = { "Elder Xu's Garden", [[Elder Xu receives you in a garden full of dying plum trees. He is older than you expected, and more tired.

"Bai Feng sent you," he says. "Or you came on your own, which is worse, because it means you think you can change my mind."

He pours two cups of tea. His hands shake.]], {
				{ "Ask him why the plums are dying", "Start small.", 3, "b" }, { "Tell him plainly what he will destroy", "He should hear it.", 0, "c" }, { "Kill him now, while he's pouring tea", "End it before it starts.", -14, "d" } } },
			b = { "The Plum Trees", [[His wife planted them. Forty years ago. They have been dying for three, ever since the threads began to fray, and the formation is the only thing he has found that might stop it.

"I don't want to rule anything," he says. "I want my wife's trees to live. Is that so terrible?"

It isn't. That's the problem.]], {
				{ "Help him save the trees another way", "There must be one.", 4, "e" }, { "Tell him the formation will kill more than trees", "Gently.", 2, "c" } } },
			c = { "What He Will Destroy", [[He listens to all of it. The villages. The children. The rivers changing course. He does not interrupt.

When you finish, he sets down his cup. "I know," he says. "I've known for a year. I am doing it anyway, because I am old and selfish and I miss her."

He looks at you. "Will you stop me?"]], {
				{ "'I'll help you grieve instead.'", "Sit with him.", 4, "e" }, { "'Yes.'", "And you mean it.", 0, "f" }, { "Cut him down where he sits", "He asked.", -12, "d" } } },
			d = { "An Old Man's Blood", [[He dies easier than you thought. Old cultivators often do.

His disciples do not. They come for you from every corner of the garden, and they are not tired at all, and every one of them loved him.

Behind you, a plum tree drops its last blossom.]], {
				{ "Fight your way out", "No other way now.", -3, "bad" }, { "Run, and carry what you did", "Fast.", -2, "seventh_cultivator" } } },
			e = { "The Last Blossom", [[You spend three days in the garden. You do not save the trees. Nobody could.

But on the third day, Elder Xu cuts a branch from the last living plum and gives it to you to plant somewhere the threads are stronger. "Somewhere she would have liked," he says. Then he goes inside and tears up the formation plans himself.]], {
				{ "Plant it by the Sealed Throne", "Where the threads are strongest.", 4, "seventh_cultivator", { flag = "xu_branch", karma = 3 } }, { "Carry it with you, for now", "You'll know the place.", 3, "mortal_world_ripple", { flag = "xu_branch" } } } },
			f = { "Then Stop Me", [["Good," says Elder Xu, and stands, and you understand that he has wanted someone to say it for a long time.

He fights you with a grief that has nothing left to lose. It is not a long fight. At the end of it he is sitting under his wife's trees, breathing hard, alive, and the formation plans are burning.

"Thank you," he says, and means it.]], {
				{ "Help him up", "It's over.", 3, "seventh_cultivator", { flag = "xu_spared" } }, { "Leave him with his trees", "He needs to be alone.", 1, "mortal_world_ripple", { flag = "xu_spared" } } } },
			bad = { "BAD ENDING: The Garden", [[There are too many of them, and you are not sorry enough to stop, and they are not tired enough to let you.

They bury you under the plum trees, beside their master. In spring, for the first time in three years, the trees bloom.

White.

"He would have listened," Xian says. "Again."]], {
				{ "Wake before the timeline", "Elder Xu is still alive.", 0, "mortal_world_decision" } }, bad = true },
		} },
}

function A.install(STEPS)
	local made = 0
	for _, br in ipairs(A.BRANCHES) do
		local anchor = STEPS[br.anchor]
		if anchor and type(anchor.choices) == "table" and not anchor["arcsB_" .. br.key] then
			local function nid(k) return "hb_" .. br.key .. "_" .. k end
			for k, node in pairs(br.nodes) do
				local ch = {}
				for _, c in ipairs(node[3]) do
					local to = br.nodes[c[4]] and nid(c[4]) or c[4]
					if STEPS[to] or br.nodes[c[4]] then
						table.insert(ch, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, fx = c[5] })
					end
				end
				local id = nid(k)
				STEPS[id] = { id = id, title = node[1], logTitle = node[1], logText = node[2], desc = node.bad and "A road that ends badly." or ("Off the road from " .. tostring(anchor.title or br.anchor) .. "."),
					location = anchor.location, arcTitle = anchor.arcTitle, loops = {}, noLoops = true, noInstants = true, bespoke = true, handBranch = br.key,
					badEnding = node.bad or nil, choices = ch }
			end
			table.insert(anchor.choices, { title = br.title, desc = br.desc, karma = br.karma, leadsTo = nid("a"), flag = "hb_" .. br.key })
			anchor["arcsB_" .. br.key] = true
			made += 1
		end
	end
	return made
end
return A
