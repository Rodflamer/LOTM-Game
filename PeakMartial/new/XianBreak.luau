-- XianBreak (v28 part 54): what every major breakthrough feels like, realm by realm. Lightning only comes where the realm has lightning
-- (it begins at Nascent Soul). Each one ends in three ways to spend the moment, and all three do something that lasts:
--   body   Strength and Endurance +2, for good
--   qi     Qi +2%, for good
--   heart  your Will grows, Strain eases, Insight, and the next breakthrough is 4% likelier
-- What you chose is remembered (G.flags.bk) and the next breakthrough feels it.
-- [realm you have just reached, counted from 0] = { the scene, { body, what happened }, { qi, what happened }, { heart, what happened } }
local RS = game:GetService("ReplicatedStorage")
local M = {}
local NL = "\n"
M.R = {
[1] = { "It starts with the air. You have breathed it all your life and never once noticed it had a taste. Now it does: green and bitter off the trees, cold as a coin off the stones, quick and sweet above the fire.\n\nThis is Qi. It was always here. It drifts past your face like the warmth of someone standing close, and for the first time you can feel it, and it seems to feel you. You reach for it. It slips away. It doesn't go far.",
	{ "Let it run over your skin until you ache", "You sit in it until every hair on your body stands up. In the morning an old scar has gone. You didn't see it leave." },
	{ "Draw one thread of it in, and hold it", "One thread. It goes in with your breath and doesn't come out again. Such a small thing to have waited a whole life for." },
	{ "Keep still, and only listen", "You don't grab at it. After a while it stops being shy of you. You learn what quiet is, underneath the quiet." } },
[2] = { "Feeling it isn't enough any more. Tonight you breathe in, and instead of letting the Qi wander out again you close around it, the way a hand closes round a moth. It beats against you. You wait.\n\nThen, somewhere along your spine, a point of light comes on and stays on. One small star. You laugh out loud in the dark. The Qi has stopped being weather. Some of it is yours.",
	{ "Send it into your bones first", "It goes down into the bone like hot tea into a cold cup. You stand up heavier than you sat down, and much harder to push." },
	{ "Light a second star before dawn", "It takes until the birds start. The second one is smaller and steadier than the first. They keep each other company." },
	{ "Watch the one star, and want nothing", "You look at it for hours. It doesn't get brighter. You do, somewhat." } },
[3] = { "You pull the Qi in from the air, and this time you don't store it. You spend it. You press it into your bones, your blood, the walls of every meridian, layer on layer, the way a builder tamps down earth before the first stone is laid.\n\nIt hurts, dully, like a long day's work. Channels that were soft as wet paper come out like fired clay. When the last layer goes in, all your scattered stars drop together into one place below your navel, and the ground of you holds. Everything you ever become will stand on this.",
	{ "Pound the foundation down again, harder", "You break it up and pack it twice more. Somewhere in the third time your body stops being something you live in, and becomes something you can lean on." },
	{ "Widen the meridians while they are soft", "You hold them open until they set. It feels like holding a door against a crowd. After tonight more will always get through." },
	{ "Look for the crack, and be honest about it", "There is one. There always is. You find it, and mend it slowly, and stop pretending you had built it perfectly." } },
[4] = { "There were always doors in you. You find that out tonight, lying on a roof, when the first of them opens.\n\nQi that used to squeeze through you in a trickle goes through like a river finding its old bed. A star overhead answers it, and then a star in your shoulder, and another in your wrist. Your body is a map of the sky. You had been folded up all this time.",
	{ "Let the flood scour every channel", "It takes the rust and the old injuries with it. You cough up something black, wipe your mouth, and feel about nine years old." },
	{ "Match each star in you to one above", "You name them one by one, and they settle, and the Qi learns its way round without being told." },
	{ "Breathe with the whole sky, slowly", "In, and the stars dim. Out, and they brighten. You know it isn't really you doing it. You're not completely sure." } },
[5] = { "The river has been running for months, and it has to go somewhere. Now it falls. Everything you have ever gathered pours down into the hollow under your navel, and you wait to hear it hit the bottom. You wait quite a long time.\n\nWhen the sound comes, it is waves. There's a shore inside you, with a tide. You put your attention to the edge of it like a foot into cold water.",
	{ "Dive to the bottom of it", "The pressure down there would crush a cart. You stay until it doesn't crush you. When you surface, your hands have stopped shaking for good." },
	{ "Dig the sea deeper", "You drag the floor of it down, a handful of dark at a time. The next rain will have somewhere to go." },
	{ "Float, and let the tide carry you", "You lie back on yourself and drift. It is the first real rest you've had since you began." } },
[6] = { "You burn it. The sea, the stars, the map of the sky, all the years of careful gathering: you put them to the flame together, because a core can't be made from anything you are still trying to keep.\n\nThe fire goes on for nine days. You smell every one of your own memories. On the tenth morning there is only ash, and in the ash something the size of a plum stone, gold, warm, turning. Outside, the birds have stopped singing. They're bowing.",
	{ "Let the core's heat bake your flesh", "You come out of it the colour of new bronze, and fade back by evening. A knife you were careless with that night bends." },
	{ "Turn it nine more times before it cools", "Each turn leaves a line on it as fine as a hair. Nine lines. The old books say that most people stop at three." },
	{ "Look through the smoke at who you were", "They are all in there, every self you burned for this. You thank them. It seems the least you can do." } },
[7] = { "The core cracks, and you die a little. You remember it all backwards: this morning, last winter, the first door you ever walked through, a voice, a light, nothing. And out of nothing, very small and very annoyed, somebody sits up.\n\nIt has your face. It is made of moonlight, and it's about as tall as your thumb. Above you the clouds go black. The sky has noticed two of you where there ought to be one, and for the first time in your life there is lightning in it with your name on it.",
	{ "Take the bolt on your own back", "You stand between the lightning and the little one. It goes through you like a nail through a plank. You're still there. So is the little one, staring." },
	{ "Feed the lightning to the new soul", "It opens its tiny mouth and drinks the bolt down to the last spark. Then it hiccups. It has grown by a finger's width." },
	{ "Tell the small one not to be afraid", "You say it out loud, feeling foolish. It takes hold of your thumb. After that neither of you is, much." } },
[8] = { "The fire this time has no heat. It walks through you room by room, like somebody checking a house, and it burns only one kind of thing: whatever you have told yourself that isn't true.\n\nThere is more of that than you'd like. 'I had no choice' goes up like paper. 'They would have done the same' takes longer. When it has finished you are smaller, and very clear, and you can hear what people mean underneath what they say.",
	{ "Let it burn down to the bone", "You don't pull anything out of the fire. What's left of you is plain and hard, and has nothing on it for a hand to grip." },
	{ "Gather the light it leaves behind", "Where each lie was, there's a clean bright space. You fill them with Qi before anything else can move in." },
	{ "Say the worst one aloud before it burns", "You say it. Your voice cracks. It burns quickly after that, almost gently, as though it had only been waiting to be asked." } },
[9] = { "The sky opens a book. You can hear the pages.\n\nThen it begins to read, one bolt to a line: every kindness, every theft, every person you walked past. The good lines miss you by a hand's breadth. The others don't. Between bolts there's a silence, and in the silence you understand that it isn't angry at all. It is only reading. When the last page turns you're standing in the dark between the sky and the stars, and you have forgotten to breathe, and it doesn't matter.",
	{ "Stand up straight for every line", "You don't duck, not even for the ones you had forgotten. Lightning runs in your marrow now, and hums when the weather changes." },
	{ "Learn the language it is reading in", "By the thousandth bolt you've picked out the verbs. By the last you could have answered. You keep that to yourself, for now." },
	{ "Answer each line with the truth", "'Yes,' you say. 'Yes. That was me.' Somewhere in the second hundred, your voice stops shaking." } },
[10] = { "There's a fold in the air, no wider than a door left ajar. You've walked past it every day of your life. Everybody has.\n\nYou put your fingers in and pull, and the whole sky you grew up under comes away like a curtain. There is another one behind it: higher, and a different blue. The wind from up there smells like snow and iron, and no one has ever breathed it before you. Below, your world is going on with its afternoon. Nobody looks up.",
	{ "Step through, and let the wind have you", "It strips you to the skin and then a bit further. What walks out on the other side has never been cold, and never will be." },
	{ "Fold a little of that sky up, and keep it", "You tuck it away under your ribs, creased like a letter. Distance never quite argues with you again." },
	{ "Look back once, and say goodbye properly", "You find the roof you learned to breathe on. It is very small. You say all the names you can remember, and then you go." } },
[11] = { "You let go of holding yourself up. All of it, everything you've ever gathered, falls inward to a single point, and goes on falling, and the point does not get any bigger. It gets heavier.\n\nDust lifts off the ground and leans toward you. Then pebbles. Then the light. A sparrow going by curves in the air, looks offended, and flaps off. You weigh what a mountain weighs, and you're standing on a wooden floor, and it holds, because you've asked it to.",
	{ "Let the weight settle into your fists", "You close one hand. The air in it cracks. You will have to be careful with doors from now on." },
	{ "Let it pull the Qi of the valley in", "It comes sliding down the hillsides like fog. You don't have to go looking for it now. It falls to you." },
	{ "Learn to carry it lightly", "You practise until you can lift a cup without bending the table. It takes a season. It's the most useful thing you've learned." } },
[12] = { "You build a sky. It's a small one, with room for a sun and a moon, and the sun is your core and the moon is your soul. You give the pair of them a push, and they begin to turn.\n\nThen you notice the other thing that is turning. It was always there, under everything, slow as breathing: the tide that carries each moment out and brings in the next. You put your hand in it. A falling leaf stops in front of your eyes. You look at it for as long as you like.",
	{ "Let your blood keep time with it", "Your heart slows until it beats once to the hour. Wounds that ought to take you a month start closing while you watch." },
	{ "Set more stars in your sky", "Eleven of them, all quite small. They're in no pattern anyone would know. You know what they're for." },
	{ "Let the leaf fall", "You could have kept it there for ever. You open your hand. That turns out to be the whole lesson." } },
[13] = { "There are threads on everything. Between a mother and a cup. Between a soldier and a door he didn't close. Between you and a hundred thousand strangers, and every one of them pulls when you move.\n\nYou follow your own down into the dark, hand over hand, and read what's written there from the first line to the last. It takes a long time. You don't skip. When you come up again, somebody asks if you're all right, and you see exactly why they needed to ask.",
	{ "Pull the threads tight around you", "Nothing that happens to you now is an accident. You can brace for a blow before the other person has decided to throw it." },
	{ "Trace one law to where it's tied", "It's a plain sort of knot. You undo it, and do it up again, and the law has been polite to you ever since." },
	{ "Mend one you broke", "It's an old one and the ends are frayed. Far away, somebody stops in the middle of their work, and couldn't tell you why they feel better." } },
[14] = { "Under every thought you've ever had there is one that's completely true. You've been digging for it for years, and tonight the spade rings.\n\nYou don't tell anyone what it is. You hold it, and it wakes, and it opens its eyes, and they're yours. A question comes down out of the clear sky with no lightning in it. By what right? You give it your one true thought. After a moment the sky moves over.",
	{ "Let the Will fill you to the skin", "It goes all the way to your fingertips and looks out. People will tell you later that you seemed taller." },
	{ "Teach your Qi what you mean", "The fire in the grate leans your way. The water in the jug goes still. They used to be things. Now they're on your side." },
	{ "Ask yourself the question again", "By what right? You sit with it until the answer stops being a boast and starts being a promise." } },
[15] = { "It is in the oldest stones, and there's hardly any: a crumb of what the world was made from before the world had made up its mind. You put it on your tongue.\n\nThere is no taste. It comes from before taste. Then you feel your whole body turn and look at itself, astonished, like someone who's lived in a house for years and has just found out what the walls are made of. It begins, quietly, to rebuild.",
	{ "Let it rebuild you from the marrow", "You're taken apart to the last grain and put back very slightly better. It misses nothing. It even fixes that knee." },
	{ "Plant the crumb, and don't eat it", "You put it down in the middle of yourself and leave it alone. By morning it has put out one green leaf made of nothing at all." },
	{ "Remember what it remembers", "For the space of a breath you recall a time when nothing had been decided. It was very peaceful there. You bring some of that back." } },
[16] = { "There's a world inside you with rain in it. You made it, and up to now it has run on borrowed rules.\n\nToday you write your own. You decide which way things fall. You decide that winter ends. You think for a long time about death, and in the end you let it stay, because nothing in there was growing without it. Then you breathe out, and the law goes out with your breath, and for a mile around you the grass sits up and listens.",
	{ "Make your body the capital of it", "Every law you made runs through your bones first. To break you, someone would have to break the rules, and they're your rules." },
	{ "Push the border out another mile", "It goes out like a tide across a flat beach. A farmer at the edge of it looks up, and finds that his well is full." },
	{ "Write one law that binds only you", "It's a short one. You carve it where nobody in there will ever see it, and you keep it." } },
[17] = { "You put one foot over the line, and it isn't enough to put one foot over. You have to let the rest of you go.\n\nSo you do. You come apart: bone, name, breath and gold, in one silent burst, until you're a cloud of bright dust as wide as a country, drifting, with no very good reason to be anybody. It would be easy to stay. Then something in the middle of all that dust says your name, crossly, and it's you.",
	{ "Pull the body back first, bone by bone", "You know every piece, and you're not gentle about it. You come back dense as iron, with starlight showing at the joints." },
	{ "Keep some of the dust outside", "You leave a little of yourself out there, circling. It brings things in. You'll never be entirely in one place again." },
	{ "Find the voice that called you", "It was very small, and it has been there since the start. You promise it that it won't have to shout next time." } },
[18] = { "The dust has been circling long enough. It begins to fall.\n\nIt falls for what may be a hundred years, inward, all of it, and gets hot. You're waiting for the pain. What comes is morning. You light. There is no other word for it. You are the size of a moon and you are burning, and it doesn't hurt, and far below in the dark something that has never seen the sun turns its face towards you and opens.",
	{ "Burn hotter, and harden the heart of it", "The middle of you goes white and stops being anything that has a name. Nothing is ever going to put that out." },
	{ "Catch your own light, and drink it", "What goes out of you comes round again, slowly, and you're there to meet it. You waste nothing now." },
	{ "Be gentle with the ones below", "You turn yourself down a little. Nobody will ever know. On a small cold world, a crop doesn't fail." } },
[19] = { "You give yourself away. A thousand pieces: one to a fishing village, one to a war, one to a woman who keeps bees. Your power goes, and your memory, and your name. For a while there is no you, only a thousand people who sometimes dream of stars.\n\nThen you call, and they have to decide. You had not expected that. One by one they put down their nets and their hoes and come up through the sky to you, and each of them has brought you something.",
	{ "Take back the fighters", "They come in scarred and laughing, with a thousand years of knocks between them. You wear every one." },
	{ "Take back the ones who studied", "The room in your head fills with quiet people putting books on shelves. There's so much more of you than there was." },
	{ "Leave the ones who want to stay", "The beekeeper shakes her head. You let her be. It is odd how much stronger you feel, having not taken that." } },
[20] = { "It's a whole world, and it's dying, and it has asked you. That is the part no one will believe.\n\nYou open. It goes in over the course of a night: the oceans first, then the weather, then nine gods holding hands, then a very old city with its lamps lit. You feel it settle. Somebody in there shuts a door. Somebody else says the stars look different tonight. It's heavy, and warm, and you'll never be alone again.",
	{ "Let its mountains brace your bones", "They slide in alongside your ribs as if they'd been cut to fit. You breathe in, and an avalanche shifts and is still." },
	{ "Let its rivers join yours", "They're cold, and they taste of a different stone. By morning you couldn't say which water was which." },
	{ "Learn the name of every town", "There are eleven thousand and six. It takes you the whole night. They sleep better for it, and so do you." } },
[21] = { "This time you make the storm. You wring it out of yourself, every bolt you were ever struck with, and you hand it round to the stars. Will you carry this for me? Each one thinks about it.\n\nOne by one they take it, and wherever they do, a second goes out of you: the last ticking bits, the parts that were always counting. The final star waits so long that you're afraid. Then it nods. And it's very quiet, and nothing in you is running out.",
	{ "Test it: ask time to hurt you", "It tries, in good faith. It passes over you like water over a stone, and the stone isn't even wet." },
	{ "Fill the quiet with Qi", "All that room, where the clock used to be. You didn't know how much of you was busy ending." },
	{ "Mourn it a little", "You'll outlive every single thing you love. You make yourself look at that until you can look at it kindly." } },
[22] = { "Where do you stop? You've always known. At the skin, at the aura, at the edge of your sky. Tonight you go to the edge and there's nobody there guarding it. It's a chalk line. You rub it out with your foot.\n\nYou're in the room, and in the rain outside, and in the next valley where a dog has lifted its head. It isn't like growing. It is like noticing you had been standing in a doorway all your life, holding your breath.",
	{ "Be strong in every place at once", "Someone will swing at you one day and find there's no particular place to hit." },
	{ "Breathe in from everywhere", "There's no 'outside' left for Qi to come from. It's simply here, and so are you." },
	{ "Draw one line back in, by choice", "It's a small circle, big enough for a person. You can step out of it whenever you like. That is what makes it a home." } },
[23] = { "You put down your face. It's surprisingly easy. The shape goes after it: hands, height, the way you stand.\n\nFor an hour you're a river, and that's restful. You're a law about falling. You are a rumour in a market town, and you get better every time you're told. Then you wait to see what you'll be when nobody has asked you to be anything. It turns out that something is still there, and it's humming a tune you know.",
	{ "Learn the shapes that can't be broken", "Water. Smoke. A promise. You practise them until you can be any of them between one blow and the next." },
	{ "Let your Qi forget its shape as well", "It was a sea because you'd once been told it was a sea. Now it's as much as it needs to be." },
	{ "Keep the tune", "Of everything you were, you keep that. You'd know yourself by it anywhere, and so would anyone who loved you." } },
[24] = { "You climb until you hit your head. That's how you find out. Heaven is a ceiling, and the sky you were always so afraid of has been painted on the underside, quite carefully, by someone with a steady hand.\n\nThere's a trapdoor. There's dust on it. You put your shoulder to the wood, and up you come into plain light, and look down through the hole at the back of the storm clouds, and the ropes, and the great dark Ledger lying open on its stand. Nobody's reading it.",
	{ "Take hold of the ropes that threw the lightning", "They burn, and then they stop burning. They're only ropes. They're a good weight in the hand." },
	{ "Breathe the air up here", "It has never been breathed. There's no Heaven in it at all. You take in as much as you can carry." },
	{ "Turn to your own page, and close the book", "You don't tear it out and you don't change a word. You close it. It was a true account, and it's finished." } },
[25] = { "Every law has a road behind it. You pick one, the one about falling, because it's an old friend, and follow it back. It joins the road that fire came by. Then the river's. The road gets wider and older, and there are fewer and fewer footprints.\n\nIn the end there's one path, and one stone at the head of it, with nothing carved on it. You sit down with your back against the stone. This is where it was all one thing. It still is, here. It was only ever further on that it started to argue.",
	{ "Let the first law run through your body", "Your bones agree with your blood, which agrees with your breath. You hadn't realised they'd ever been quarrelling." },
	{ "Drink where the spring comes up", "It's a very small spring. Everything there is comes out of it. It lets you have a cupful." },
	{ "Sit there until you stop wanting to rule it", "That takes the longest. When you stand up, the stone is warm where you were leaning." } },
[26] = { "You step off the end of the path, and there isn't any dark, or any light, or any 'there'. There is only everything that hasn't been picked yet.\n\nIt crowds up to you like puppies. A blue that never was. A number between two others. Your own life, forty thousand ways, all of them saying: me, pick me. You had thought chaos would be terrible. It's only hopeful. You could put your hand on any of them and it would be true.",
	{ "Pick the self that never broke", "It has been waiting such a long time. It walks into you, and there are places in you now that no blow ever landed." },
	{ "Take the un-chosen in as it is", "You don't choose. You carry them all, every maybe, jostling. There's no bottom to it." },
	{ "Pick the life you had", "All of it, exactly as it went, with the bad years left in. The others go quiet. You think it might be respect." } },
[27] = { "Nobody has ever ruled the dark between the stars, because nobody ever thought to ask it. You go out there and you ask.\n\nIt is a long time answering. It has been empty a very long while, and it's shy. Then, from every side, over distances that have no names, you feel it come round you like a cloak that somebody has been keeping for you. All the stars there are, floating in it. They always were. It had been holding them up the whole time, and not one of them had said thank you.",
	{ "Wear it", "It's the softest thing you've ever had on. Nothing gets through it. Nothing has ever crossed it that it didn't allow." },
	{ "Open yourself, and let it in", "There's so much of it. You keep waiting to be full, and then you see that being full was never the point of it." },
	{ "Say thank you", "It doesn't know what to do. Then, for a moment, in all directions, every star is a little brighter." } },
[28] = { "Go back. Further. Before the void, before the dark had anything to be dark around, there's a single moment with nothing behind it. Somebody has to be standing in it for the rest to begin.\n\nYou'd assumed you would find someone there. You look about. You wait, politely. After a while, you understand, and clear your throat, and step onto the mark. You are first. You always were. Everything that has ever been, including the child who wondered what Qi tasted like, comes after you, in order.",
	{ "Stand firm, and let it all lean on you", "It leans. All of it, every world and every hour. You shift your feet slightly, and it holds." },
	{ "Let it begin again through you", "It goes out from your chest like a breath on a cold day. You feel every single thing there is get its first morning." },
	{ "Find that child, and let them know", "You bend down through all of it to a night, and a fire, and someone reaching for the air. 'Yes,' you say. 'That's it. Go on.'" } },
[29] = { "And then you take a step back.\n\nThere isn't any place to put your foot. You put it there anyway. Behind you the first moment stands lit like a window in an empty street, with everything inside it: the wars, the bees, the plum blossom, a wooden floor, a voice calling somebody in to eat. You can't be seen from there. There's no word for what you are now, because words are inside, in the light, with the rest. It's very quiet. You find you are still smiling.",
	{ "Remain", "That's all. You remain. Nothing in there can be ended now while you're out here." },
	{ "Lean in, and breathe on the glass", "It mists, and clears. Inside, someone feels a warmth on their face, and tastes something in the air, and wonders." },
	{ "Go in and eat", "They've kept you a bowl. You sit down on the wooden floor among the others. Nobody asks where you have been." } },
}
M.R[30] = M.R[29]
-- [realm you are about to reach] = { what it asks of you, what is said when it holds, what is said when it doesn't }
M.A = {
[1] = { "The air is full of something. Sit still enough to feel it.", "You feel it. The air has a taste.", "It slips away the moment you reach for it." },
[2] = { "Breathe Qi in, and this time do not let it leave.", "One point of light stays on inside you.", "The light gutters out." },
[3] = { "Press the Qi into your bones and meridians, and lay the ground you will stand on.", "The foundation sets, and holds.", "The foundation cracks before it dries." },
[4] = { "Open every meridian at once, and let the flood through.", "The gates open, all of them.", "One gate stays shut, and the flood turns back." },
[5] = { "Pour the river down into one place, and hope it is deep enough.", "Far down, you hear waves.", "The sea runs out through a crack." },
[6] = { "Burn everything you have gathered, and trust that something is left.", "In the ash, something gold is turning.", "The fire dies too soon." },
[7] = { "Break the core. Heaven has noticed, and it is bringing lightning.", "The lightning finds two of you, and spares both.", "The lightning drives you back into your shell." },
[8] = { "Let the fire without heat walk through you, and burn what isn't true.", "Nothing false is left to burn.", "You flinch, and the fire goes out." },
[9] = { "Heaven will read your whole life aloud, one bolt to a line.", "The last page turns, and you are standing.", "You fall to your knees before the last page." },
[10] = { "Find the fold in the sky, and pull.", "The sky comes away like a curtain.", "The fold closes on your fingers." },
[11] = { "Stop holding yourself up. Fall inward, and see what is left.", "You weigh what a mountain weighs.", "The weight flies apart." },
[12] = { "Hang a sun and a moon inside yourself, and set them turning.", "The small sky turns.", "The moon falls out of your sky." },
[13] = { "Follow your own thread down into the dark, and read what is written there.", "You read it to the last line.", "You look away halfway down the page." },
[14] = { "Find the one thing in you that is completely true, and say it to Heaven.", "Heaven moves over.", "Your voice fails before the question does." },
[15] = { "Put a crumb of the beginning on your tongue.", "Your body remembers what it was made from.", "Your body spits it out." },
[16] = { "Write a law, and make a world obey it.", "The grass sits up and listens.", "The law breaks on its first morning." },
[17] = { "Let go of being anybody, and see whether you come back.", "Something in the dust says your name.", "You lose your nerve at the edge, and hold on." },
[18] = { "Let the dust fall inward until it lights.", "Morning comes, and it is you.", "The spark doesn't catch." },
[19] = { "Give yourself away in a thousand pieces, and call them home.", "They come up through the sky to you.", "Not enough of them answer." },
[20] = { "A dying world has asked you to take it in.", "It settles in you, lamps still lit.", "You can't open wide enough. Not yet." },
[21] = { "Wring the storm out of yourself, and hand it to the stars.", "The last star nods, and nothing in you is running out.", "One star shakes its head." },
[22] = { "Go to your own edge, and rub it out.", "There was nobody guarding it.", "You snap back into your skin." },
[23] = { "Put down your face, and your shape, and see what is still there.", "Something is still there, humming.", "You grab your face back before it's gone." },
[24] = { "Climb until you hit your head on Heaven.", "The trapdoor lifts.", "The trapdoor doesn't move." },
[25] = { "Follow every law back to the place where they were one.", "One path, one stone, and quiet.", "The path forks, and you lose it." },
[26] = { "Step off the end of the path, into everything that was never chosen.", "It all crowds up to meet you.", "There is too much of it, and you step back." },
[27] = { "Ask the dark between the stars whether it will have you.", "It comes round you like a cloak.", "It doesn't answer. It's shy." },
[28] = { "Go back to the first moment, and see who is standing in it.", "It's you.", "You get as far as the second moment." },
[29] = { "Take one step back from everything there is.", "There was nowhere to put your foot. You put it there anyway.", "Someone inside calls your name, and you turn round." },
}
M.A[30] = M.A[29]
function M.ask(maj) return M.A[math.clamp(maj, 1, 30)] end
-- the realms whose breakthrough is a storm
M.STORM = { [7] = true, [9] = true, [21] = true }
local LATER = {
	body = { "Your body remembers what you asked of it last time, and takes the strain without complaint.", "The bones you tempered at the last wall don't so much as creak.", "You had put your trust in flesh, last time. It pays you back tonight." },
	qi = { "The Qi you took in at the last wall comes up to meet the rest, like a dog that has heard the gate.", "There's more in you than there ought to be. You laid it down last time, and it kept.", "What you gathered at the last breakthrough goes first and shows the rest the way." },
	heart = { "Last time you learned to be still, and it's the stillness that carries you across.", "Something in you that would once have panicked only watches.", "You chose your heart at the last wall. It's beating slowly now, and it isn't afraid." },
}
local PATHL = {          -- { before the lightning realms, after }
	demon = { "The hunger in you leans forward and asks if there's any more.", "The hunger in you looks up at Heaven, and licks its teeth." },
	beast = { "Something old in your blood lifts its head and sniffs.", "Something in your blood howls at the sky. The sky, oddly, seems to respect it." },
	human = { "You get through it the way your kind always has: stubbornly, one breath at a time.", "Humans weren't made for this. You think of all the ones who tried it anyway, and you hold on." },
	architect = { "You feel how it all bears on itself, like load in stone, and you lean where it can take your weight.", "You see how Heaven was put together. It's good work. There are a few joints you'd have done differently." },
	weaver = { "For a heartbeat you see the thread this was always hanging by. You don't pull it.", "You see the thread that would make all of this miss you. You let it go by, and take the blow honestly." },
	none = { "Nobody gave you a road to this. You came across the fields.", "Nobody gave you a road. Up here it turns out that nobody else has one either." },
}
local WAYS = { "body", "qi", "heart" }
M.GAIN = { body = "Strength and Endurance +2, for good", qi = "Qi +2%, for good", heart = "Will grows, Strain eases, next breakthrough +4%" }
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
function M.tally(G) local t = F(G).bk; if type(t) ~= "table" then t = {}; F(G).bk = t end; for _, w in ipairs(WAYS) do t[w] = tonumber(t[w]) or 0 end; return t end
-- the text of one breakthrough
function M.scene(G, maj, realmName)
	local r = M.R[math.clamp(maj, 1, 30)]
	local t = M.tally(G)
	local out = r[1]
	local pl = PATHL[G.path or "none"] or PATHL.none
	local tail = pl[maj >= 7 and 2 or 1]
	if t.last and LATER[t.last] and maj > 1 then tail = LATER[t.last][maj % 3 + 1] .. " " .. tail end
	return out .. NL .. NL .. tail .. ((realmName and realmName ~= "") and (NL .. NL .. "You have reached " .. realmName .. ". One breath of this moment is still yours to spend.") or "")
end
-- take one of the three ways; S may be nil in tests
function M.take(G, maj, way, S)
	local r = M.R[math.clamp(maj, 1, 30)]; local i = table.find(WAYS, way) or 3; way = WAYS[i]
	local t = M.tally(G); t[way] += 1; t.last = way
	if way == "body" then G.body = type(G.body) == "table" and G.body or {}; for _, k in ipairs({ "strength", "endurance" }) do G.body[k] = (tonumber(G.body[k]) or 1) + 2 end
	elseif way == "qi" then G.storyQi = math.clamp((tonumber(G.storyQi) or 0) + 0.02, -0.5, 3)
	else
		G.breakPill = (tonumber(G.breakPill) or 0) + 0.04; G.insight = math.clamp((tonumber(G.insight) or 0) + 8, 0, tonumber(G.insightMax) or 50)
		F(G).mindStrain = math.max(0, (tonumber(F(G).mindStrain) or 0) - 15)
		pcall(function() require(RS:WaitForChild("XianWill")).grow(G, S, 5, "You spent a breakthrough on your heart.") end)
	end
	if S then
		pcall(function() S.addLog(r[i + 1][1] .. ". " .. r[i + 1][2]) end)
		pcall(function() S.addLog("Breakthrough: " .. M.GAIN[way] .. ".") end)
		for _, k in ipairs({ "recalcMult", "recalcHp", "updateSidebar", "saveG" }) do if S[k] then pcall(S[k]) end end
	end
	return r[i + 1][2], M.GAIN[way]
end
M.WAYS = WAYS
-- what your breakthroughs have made of you, for the Cultivator page
function M.look(G)
	local t = M.tally(G); local n = t.body + t.qi + t.heart; if n == 0 then return nil end
	local top = (t.body >= t.qi and t.body >= t.heart) and "body" or t.qi >= t.heart and "qi" or "heart"
	return ({ body = "Built on the body: you spend your breakthroughs on bone and blood.", qi = "Built on Qi: every breakthrough leaves you deeper.", heart = "Built on the heart: every breakthrough leaves you quieter." })[top] .. ("  (body %d, Qi %d, heart %d)"):format(t.body, t.qi, t.heart)
end
return M
