-- XianMain7 (v28 part 107): words for XianMains. What do you want? You're asked once, early on the main road, and by nobody but you. It finds you again in Act 16 with an offer and a price, and in Act 29 you meet the you who got it. If you've carried it all that way it's a sixth way out of the High Room (the five endings are in XianMain8).
-- want_strong / want_home / want_why / want_count / want_none: what you said. wt_paid / wt_kept / wt_let / wt_earned: what you did about it. wt_carry / wt_done: whether it's still yours at the end.
-- a choice can ask { can = function(G), why = "words" }: your element, your weapon, or who taught you to breathe.
local RS = game:GetService("ReplicatedStorage")
local function el(...) local want = { ... }; return function(G) return G.flags.elementKnown == true and table.find(want, require(RS:WaitForChild("XianRoot")).element(G)) ~= nil end end
local WANTS = { "strong", "home", "why", "count", "none" }
local function want(G) for _, w in ipairs(WANTS) do if G.flags["want_" .. w] then return w end end end
local M = {}
M.arc = {}

M.ch = {
{ "mn_wt_1", "The Fourth Night", "eastern_road", [[It's your turn to sit up.

There's not much to it. You keep the fire in, and you listen. There's Halden, who sleeps on his back, like a man on a tomb. There's Vesh, who doesn't seem to be asleep, and is. Yezi's got her face to the dark.

You've worked them out, more or less. He wants to know who paid. She wants to know what's frightened the deer. Yezi wants something too, and she's not saying, and you'd back hers against the other two put together.

Nobody's asked you again. They've been so nice about it.

So you have a go at it yourself. You lay it all out in front of the fire, as if you were packing. You've got boots that were somebody else's. You've got one trick, with your breath, that you're proud of. You came into this world through a floor. You'd been standing on it, and then you hadn't; and there was all that air, and it went on for such a time, and not one person in the whole sky knew that you were in it.

And you've got up every morning since, and gone the way that everybody else was going. You're going up a mountain. You've told people so. You said it as though it were your idea.

What for?

There's a log that's burned right through in the middle. You ought to see to it.

It's very quiet. It's the sort of quiet where you could say it out loud, and nobody would ever know. What do you want?]],
	{ { "To be so strong that nobody can ever drop you again", "There it is. It's got its fists up. You hadn't known that you were still falling; you've been doing it for weeks, underneath, with your boots on. You pick up the log in your bare hand and put it back, to see. It hurts quite a lot. You do it again.", "road_town_arrive", 0, { insight = 5, flag = "want_strong" } },
	{ "To go home", "It's only two words. You'd been stepping round them. There's a kettle, there, that you'd left on. There's a coat on a hook. You find that you can do the whole of the hall, with your eyes shut, right down to the switch. You sit there and turn the light on and off until it's Vesh's go.", "road_town_arrive", 0, { insight = 5, flag = "want_home" } },
	{ "To know why it was you", "There must have been others. There's a whole world of people who are good at things. You weren't even dressed for it. \"Why me?\" you say. It's quite loud. Halden says, \"Mm?\" and you tell him it's nothing. You've got hold of the end of it now, though. You can feel it go off into the dark, a long way, and it's tied to something.", "road_town_arrive", 0, { insight = 6, flag = "want_why" } },
	{ "For somebody to notice, if you didn't come back", "You go red. There's nobody up, and you go red to the ears. It's such a small one. You look at the three of them, all in a heap, and you count: one, two, three. You do that every night. You'd thought that everybody did. You wonder what it'd be like to be somebody's four.", "road_town_arrive", 2, { insight = 6, flag = "want_count" } },
	{ "You don't know. Leave it, and see to the fire", "You look, you really do. You feel about in there as you would for a key. There's nothing in that pocket. It's not a nasty feeling; it's only draughty. \"I'll let you know,\" you say, to nobody. You put the log right. It's a good fire. You can want that, for now.", "road_town_arrive", 0, { insight = 7, flag = "want_none" } } } },

-- the river, Act 16: it's come to find you
{ "mn_wt_2", "One More Landing", "ninefold_ferry_docks", [[There's one more landing before the bend.]],
	{ { "Tie up there", "It's gone twice round a post.", "mn_wt_2a", 0 }, { "Tie up at the end", "It's gone under the planks, and stopped there.", "mn_wt_2b", 0 }, { "Tie up by the lamp", "It's sitting on the lamp.", "mn_wt_2c", 0 }, { "Tie up by the nets", "It's got itself in somebody's nets.", "mn_wt_2d", 0 }, { "Tie up by the shop", "It's looking in at a window.", "mn_wt_2e", 0 }, { "Don't stop", "You go by.", "mn_a16_1", 0 } } },

{ "mn_wt_2a", "Nine Spoonfuls", "ninefold_ferry_docks", [[There's one more landing before the bend, and there's a cart on it that's gone through the planks.

You get your back under the axle. You've not thought about it, it's just that there was a cart, and you. It comes up a foot. It stays there, for as long as it takes for eleven soldiers to pull out a mule; and then your knees tell you that they've finished, and you both sit down.

"That's a waste, that is," says the quartermaster.

He's got a jar. It's brown, and it's got a wax top. "That's for captains," he says. "I've no captains left. They've all been made generals." He's scraping at the wax. "It's nine spoonfuls. You'd not have needed the eleven. You'd have picked it up with the mule in it." It smells like the inside of a bell. "You'd never get knocked down again. I've seen a man on it walk through a house."

You've gone rather still. It's as if he'd said your name.

It's been sitting there all this time, just under your ribs, with its fists up. You'd told a fire about it, on a road. You can be as brave as you like. There's still a floor under you, and you've still got one ear open for it.

"What does it do?" you say.

"It takes out the part that gets tired." He's honest. You'll always give him that. "Only it's the same part, you see. That gets sorry, and that gets full up. It doesn't seem to grow back." He wipes a spoon on his sleeve. "They're ever so *calm*," says the quartermaster.]],
	{ { "Hold out your hand for the spoon", "It doesn't taste of anything. That's what you notice first, and then you notice that nothing else does. You pick up the cart. You put it down where it's wanted. They're cheering. It's a nice sound; you know that it is. \"Did it hurt?\" says Xian, in the boat. \"No,\" you say. It goes on looking at you. You eat your supper. It could have been anybody's.", "mn_a16_1", -6, { insight = 3, flag = "wt_paid" } },
	{ "\"No, thanks. I'll get there tired\"", "\"It'll take you years,\" he says. You expect that it will. You get back under the axle, as there's a second cart. It's worse than the first. You can feel every bit of you that isn't strong enough, one at a time, like a roll-call; and they all answer. You sleep that night as though you'd been dropped from a height, and you don't dream about it.", "mn_a16_1", 5, { insight = 8, flag = "wt_kept" } },
	{ "Look at the calm ones, and find that you don't want it any more", "There's one by the wall. He's got arms like a bridge. A little girl's holding up a drawing for him to see, and he's looking at it; and he goes on looking, until she takes it away. \"I had it wrong,\" you tell Xian. You'd thought that it was falling that you minded. You undo your fists, on the river, and there's hardly anything in them.", "mn_a16_1", 4, { insight = 10, flag = "wt_let" } },
	{ "Do the first form that your sect taught you, all night, on the broken planks", "It's the dullest one. It's only standing. They'd had you do it in a yard till you could have wept. You do it over the hole, on what's left of the boards, with the river going by underneath, and each time that one gives you put your weight on the next. By the morning there are two boards. You're standing on them. The quartermaster puts the lid back on his jar. \"Well, I'm blowed,\" he says.", "mn_a16_1", 6, { insight = 14, flag = "wt_earned" }, { can = function(G) return G.flags.cult == "sect" or G.flags.cult == "teacher" end, why = "Needs somebody to have taught you to breathe" } } } },

{ "mn_wt_2b", "The Hall Light", "ninefold_ferry_docks", [[There's one more landing before the bend, and there's a shed on the end of it with a smell of toast.

You'd know it anywhere. It isn't just toast. It's your toast. It's been done on the one side too long, since that toaster's always done that.

"It's a thin bit," says the woman who minds the shed. She's shelling peas. "We get all sorts. It was a beach, last week. You can look, if you like. There's no charge for a look."

There's a door at the back, standing up by itself. There's a keyhole. You get down on your knees.

It's the hall.

It's all just as you'd done it by the fire, only you'd got the lampshade wrong. There's your coat, on the hook. There's a letter on the mat, with your name on it, and it's for a library book. And someone's humming, in the kitchen. They've got the tap on. You can see an elbow.

You'd thought that you'd shout. You've got your mouth open, and there's nothing in it.

"They'll not hear you," says the woman. She says it to the peas. "It wants something from this side to hold it open. A day will do it. You'd get as long as it takes to say one thing; and you'd not have had the day." She looks you over. "It takes the one with the most in it, mostly. Was there a fire? There's generally a fire."

There was. There were three people asleep round it, and you'd counted them.

The tap goes off. The elbow's stopped. It's as if whoever it is had thought that they'd heard something.]],
	{ { "Give it the day. Call out", "\"I'm all right!\" you say. It's all that you can think of. And there's a face, there's the whole of a face, turning round, and it's got a tea towel; and the door's just wood. You kneel there until your feet go. \"That was well worth it,\" you tell Xian, on the boat. \"What did it cost you?\" it says. You think. You think quite hard. \"I don't know,\" you say. \"I expect it was only some day or other.\"", "mn_a16_1", 0, { insight = 6, flag = "wt_paid" } },
	{ "Look for as long as you can, and don't say anything", "You see them come out into the hall. They put your coat straight. They do it as you'd do it if you did it every day. And they go back in; and you've still got your fire, you've got all of it, there's Halden on his back. You've got the both of them. It hurts like anything. You find that you wouldn't swap it. \"I'm coming,\" you say to the keyhole, much too quietly.", "mn_a16_1", 5, { insight = 9, flag = "wt_kept" } },
	{ "Shut the cover over the keyhole", "It's got a little brass one, on a pin. It swings down. You'd thought that it'd be like shutting a lid on yourself. But there's the river, when you turn round, and it's evening. Xian's trying to catch a pea. Somebody'd been humming, in there. They'd been humming; they were getting on. \"That's all I wanted, I think,\" you say. You're surprised to hear it.", "mn_a16_1", 4, { insight = 9, flag = "wt_let" } },
	{ "Send it through by what's in you: a draught, a crackle", "You don't call. You put your palm on the wood, and you think of the tap. It's not such a different river. It goes in under that door as though it had been asked to tea; and there's the kitchen window, all steamed up, and there's nobody near it. And it writes. You can see it do it, back to front. I AM ALL RIGHT. The tea towel goes on the floor. You've not paid for a thing. The woman's dropped her peas.", "mn_a16_1", 6, { insight = 14, flag = "wt_earned" }, { can = el("water", "wind", "lightning"), why = "Needs water, wind or lightning in you" } } } },

{ "mn_wt_2c", "Everything That Came Down the River", "ninefold_ferry_docks", [[There's one more landing before the bend, and there's a man on it with a book, who asks your name, and then says, "I've got you."

He's the water-bailiff. He writes down whatever comes past. There's three hundred years of it in there, and it's mostly logs. "It isn't all river," he says. "Look at this. I can't account for this at all."

It's a page near the back. It isn't his writing; it isn't anybody's, it's as if the paper had thought of it. It's names. There are forty-one. They're from all over, you can tell, there's hardly two of them the same shape. And there's a word against each, very small. *No answer,* it says. *No answer. No answer.* It goes all the way down.

And there's you. You're the last.

*Answered,* it says.

There's a bit more, after it. There's a whole line. It's got a blot on it as big as a plum.

You'd thought that it would be a prophecy. You'd thought of a birthmark, or a star. You put your finger on that word, and it's dry, and you go quite cold; you remember it. There'd been a question. It had come up in front of you, one ordinary evening, and you could have gone to bed.

"It'll come up if you wet it," says the bailiff. "I've done it with logs. You'd get to read what's under there. The once. Only it runs, that ink, it'd take the rest of the page along with it." He's got his thumb by the forty others. He's holding it just clear of them. "I don't know who they were," he says. "I've got it into my head that I'm the only one who's got them down."]],
	{ { "Wet it", "It comes up like a face in a pond. *Would keep on asking,* it says. You read it four times. And then there's only a wet page, and it's going grey from the top. You'd got as far as the third name. It'd begun with an R. The bailiff's blotting at it with his cuff. \"It's all right,\" he keeps on saying. \"It's all right. It was only names.\"", "mn_a16_1", -5, { insight = 10, flag = "wt_paid" } },
	{ "Leave it. Write out the forty-one somewhere safe", "It takes you till it's dark. You do them on the back of your map. You say each one as you put it down; it doesn't seem right not to. When you've finished you know every name in the world of the people who weren't you, and you don't know why, and you're so angry with that blot that you could bite it. \"You'll find out,\" says Xian. \"You are extremely persistent.\" It says that very oddly.", "mn_a16_1", 6, { insight = 9, flag = "wt_kept" } },
	{ "Shut the book. It was only that you'd answered", "That's all it is. There was a knock, and you went. You'd wanted there to be a reason that came from outside, with a seal on it. \"It could have been any of them,\" you say. \"It could,\" says the bailiff. You find that you feel about a stone lighter. There's nothing that you've got to live up to. You can just be who came to the door.", "mn_a16_1", 4, { insight = 11, flag = "wt_let" } },
	{ "Hold a light behind the page", "You've got one. You've had it since you found out what you were. You put your hand flat at the back of the paper, and you let it come up, ever so low, so as not to scorch; and there it all is, the wrong way round, blot and everything. *Would keep on asking.* You laugh out loud. The forty-one are still there. The bailiff's got his face right down by the glow of it. He's reading them, too. His lips are moving.", "mn_a16_1", 6, { insight = 15, flag = "wt_earned" }, { can = el("fire", "lightning", "metal"), why = "Needs fire, lightning or metal in you" } } } },

{ "mn_wt_2d", "A Bit of Blue Cord", "ninefold_ferry_docks", [[There's one more landing before the bend. You get out to stretch your legs, and you sit down behind some nets, where it's warm; and when you wake up, the boat's gone.

You could shout. It's only just round the corner. You can see the top of the mast.

And you don't. You stay where you are. You're ashamed of yourself, rather. You only want to see how long it'll be.

"You're one short," says a girl.

She's got a blue cord on her wrist. They've all got one, there's a whole village of them, mending nets. "Mam's just lost one of the little ones behind the smokehouse," she says. "She'll have him in a second." She doesn't even look up; and there's a shout, and there he is, by the ear. "It's the cord. You always know where everybody is. If you fell in the river there'd be forty people in after you before you'd got your hat wet."

You look at your wrist.

"You could have one," she says. "There's plenty of blue. You'd feel us, and we'd feel you. It doesn't matter how far off you are." She's got a bit in her pocket. She's holding it out, and it's just string. It's what you'd told a fire about. It's the whole of it, and it's about eight inches long. "It doesn't come off," says the girl. "I ought to say. Gran went over the hills once, to be by herself, for a day. She got as far as that tree."

There's nobody coming, on the river. The mast's gone round the bend.]],
	{ { "Hold out your wrist", "She ties it. It's like walking into a kitchen. They're all in there, forty-one of them. They've got cold hands, and toothache, and one of them's in love; and every head on that landing's come up, and they're smiling at you. You've never been so found in your life. You turn round, after a bit, to be by yourself with it. You turn round again. There isn't a side of you that hasn't got somebody on it.", "mn_a16_1", 2, { insight = 5, flag = "wt_paid" } },
	{ "\"Not that way,\" you say. Stay sitting, and wait", "It's an hour. It's an hour and ten minutes. You're quite sure, by then, and you've got it all worked out; and there's a noise like a cow in a bath. It's Xian. It's rowing. It's got one oar, and its hat's gone, and it's soaked to the neck. \"I counted,\" it says. It can hardly speak. \"I counted, and there was only me.\" Nobody'd tied it to you. You help it in with the oar.", "mn_a16_1", 6, { insight = 11, flag = "wt_kept" } },
	{ "Get up, and run along the bank, and shout", "You'd been going to sit there and be missed. What a silly thing to do to anybody. \"Oi!\" you yell. \"I'm here! I'm over here!\" You go right through a bed of nettles. They've not even noticed; Xian's telling the core about herons. You get in, and you're all over mud. \"I got left behind,\" you say. It turns out that you can just tell people.", "mn_a16_1", 4, { insight = 10, flag = "wt_let" } },
	{ "Put your own post in, next to theirs", "They've got a row of them, down by the water, one for each person, with a notch for every year. You find a bit of ash. You push it into the mud, and you let what's in you go down after it; and it takes. There's a leaf on it before you've got your hand away. \"That's me,\" you tell the girl. \"It'll drop if I do.\" She gives it a good hard look. She gets her knife out, and puts in the first notch. You can go anywhere you like.", "mn_a16_1", 6, { insight = 14, flag = "wt_earned" }, { can = el("earth", "wood"), why = "Needs earth or wood in you" } } } },

{ "mn_wt_2e", "Wants, Nearly New", "ninefold_ferry_docks", [[There's one more landing before the bend, and there's a shop on it. WANTS, it says over the door. NEARLY NEW.

They're in jars. There's a whole wall. TO BE EMPEROR, there's a good few of those. A BOY CALLED SIM. TO SEE THE SEA. TO HAVE SAID SOMETHING. They've got a glow to them, like lamps with a cloth over. People have brought them in, when they'd finished with them, or when they'd been told to be sensible.

"And what are you after?" says the woman.

It's what they all ask. You've been asked it by a monk, and a queen, and a door. Everyone you've met on this road's been pulled along by something, as you'd pull a dog; and they turn round, and they look at you, kindly, and say, and you? You've been saying that you'd let them know.

"Oh, I *see*," the woman says. She's come round the counter. She's looking at your chest, a bit to the left. "You've not got one. There's just the place where it goes." She's got her glasses on. "It's lovely and dry in there. I haven't seen an empty one in years. They fill them up when they're six." She's got quite pink. "I could do you a very nice exchange. You'd pick any one off the wall, and it'd go straight in. You'd wake up in the morning and know just what to get out of bed for. And I'd have the space."

You look along the shelf. They all look back.

You'd be like everybody else. You'd have something to say.]],
	{ { "Pick one", "You have TO SEE THE SEA. It's on the bottom, at the back; you'd felt sorry for it. It goes in with a click. And you're standing in the road, and it's all got a direction to it, there's a pull, it's wonderful; it's like getting your ears back. You're half way to the boat before you wonder who she was. She'd got it so exact. She'd wanted to go in her yellow dress.", "mn_a16_1", 0, { insight = 4, flag = "wt_paid" } },
	{ "\"It isn't for sale. I'm using it\"", "\"For what?\" says the woman. \"I don't know,\" you say. \"That's what it's for.\" You'd never thought of it like that until you'd said it. She's cross. She offers you two. You go out, and there's a wind getting up off the river; and it goes in, just there, a bit to the left, and right round, and out. You'd always minded that. It's got a smell of rain in it, and somebody's supper.", "mn_a16_1", 5, { insight = 12, flag = "wt_kept" } },
	{ "\"I'd like some soup, please,\" you say", "She's only got the one pan. It's leek. You have it at the counter, among all those jars. She asks if there's anything else, and you have a think. \"Bread,\" you say. You've been going about as if it had to be a big one. You've wanted things all day long. You wanted that fish. You'd just never thought that they counted. You write one out for her: A SECOND HELPING. She puts it in the window.", "mn_a16_1", 5, { insight = 10, flag = "wt_let" } },
	{ "Show her your bare hands", "You've never carried anything in them. They'd offered you a staff, once, and a sword; and you'd looked, and you'd kept your hands. You put them on the counter, the right way up. \"I like to have them free,\" you say. She looks for a long time. She takes her glasses off. She goes along the wall, and she takes down one jar, a little plain one, and puts it in the stove. \"That was mine,\" says the woman. She's rubbing her chest, a bit to the left. \"Ooh,\" she says. \"It's *draughty*.\"", "mn_a16_1", 6, { insight = 15, flag = "wt_earned" }, { can = function(G) return G.flags.weapon == "fists" end, why = "Needs you to have kept your bare hands" } } } },

-- the hall, Act 29: the one who got it
{ "mn_wt_3", "One Who Hasn't Gone", "hall_of_unspent_futures", [[They've nearly all put up their chairs.]],
	{ { "Look by the door", "It's standing up.", "mn_wt_3a", 0 }, { "Look by the coats", "It's got a coat on.", "mn_wt_3b", 0 }, { "Look by the desk", "It's writing something down.", "mn_wt_3c", 0 }, { "Look by the lamp", "It can't get through.", "mn_wt_3d", 0 }, { "Look by the window", "It's only a chair.", "mn_wt_3e", 0 }, { "Go on", "You go by.", "a30_entry", 0 } } },

{ "mn_wt_3a", "The One Who Never Fell", "hall_of_unspent_futures", [[You've got stuck in the doorway, the pair of you; and that's how you come to look back.

There's one who hasn't put up a chair. It's you. It's standing in the middle of the hall, on the bare floor, with its arms by its sides.

It's magnificent. You'd never have thought that you'd got those shoulders in you. It isn't doing anything, and you can feel the building lean on it. You'd told a fire once what you wanted. Well, there it is. It got there.

"Go on," it says. "Push me."

You give it a push. You might as well have pushed a hill.

"Nobody can," it says. "There was a mountain that fell on me, and I waited till it had finished." It isn't boasting. It's only telling you. It's got your voice, and there's nothing the matter with it, and you can't think why you want to go and get it a blanket. "Is there still a floor, out there?" it says.

"Yes," you say.

"I've stopped noticing. I think that I might be what's holding it up." It's looking at your boots; they're wet. They've got a hole. "You've fallen over," it says, "haven't you? Lately?"

"Tuesday," you tell it.

"What was it like?" says the strongest person that you'll ever be.]],
	{ { "\"I still want it. All of it. I'll have the falling over, too\"", "It thinks about it. It's a long time since anybody asked it for something. And it puts out its hand, and it's as heavy as a church; and it goes into yours, and it doesn't knock you down. You feel your heels go into the floor. \"Oh,\" it says, from somewhere about your shoulders. \"*Cold feet.*\" It sounds delighted.", "a30_entry", 4, { insight = 12, flag = "wt_carry" } },
	{ "Sweep its feet from under it", "It's a mean little trick. Burr had shown you. It goes down like a tree, flat on its back, with its mouth open; and there's dust; and it lies there, looking up at the ceiling. And it starts to laugh. It can't stop. You leave it there. You find that you're walking like somebody who's put down two buckets. You don't need it. You know how to get up.", "a30_entry", 3, { insight = 14, flag = "wt_done" } },
	{ "Stand next to it, and take half", "You did it your own way. You did it on two planks, over a river. You get in beside it and you put your back where it's got its back; and you both feel the weight go across, it goes over like a sleeping child. It hasn't had one side free in all its life. It wiggles its fingers. \"I'd thought you had to do it by *yourself*,\" it says.", "a30_entry", 6, { insight = 16, flag = "wt_own" }, { flag = "wt_earned", flagText = "to have got there without paying, on the river" } } } },

{ "mn_wt_3b", "The One Who Went Home", "hall_of_unspent_futures", [[You've got stuck in the doorway, the pair of you; and that's how you come to look back.

There's one who hasn't put up a chair. It's you. It's by the pegs, in a coat, with a shopping bag.

You know that coat. It's got older. It's got a new lining.

"I'm only waiting for the rain to stop," it says.

It looks well. It's got a bit of grey. It tells you about the hall, they've had it done; there's a cat. It's got ever so good at toast. You ask it things, you can't stop, and it's got the answer to every one. It's got a photograph. You look at that photograph until you can't see it.

"I never say," it tells you. "You can't, can you? They'd be so nice. I was only gone for the evening. They'd kept my supper warm." It shifts the bag to its other hand. "I had a go at the breathing, once, in the bath. It doesn't do anything there."

There's a noise outside, on the salt. It's nothing. It's an ox.

And it's turned round. It's quick, it's got its weight on its back foot, it's got its hand out, so, with the fingers down. The shopping's gone everywhere. It stands there. It's sixty years old, in a good coat, with an orange rolling away from it.

"I count them," it says. "When I can't sleep. There was one on his back, like a man on a tomb." It's looking at you as you'd look in at a keyhole. "How *are* they all?"]],
	{ { "\"I'm still coming. Leave the light on\"", "\"I will,\" it says. It does up your top button for you. It's got such careful hands. \"You'll want both,\" it says. \"I ought to tell you that. Whichever side of it you're on. I don't know what anybody can do about it.\" It gives you the photograph. You're a good way down the passage before you find that there's a key in with it.", "a30_entry", 4, { insight = 12, flag = "wt_carry" } },
	{ "Tell it how they all are", "It takes a long time. You sit on the floor, with the oranges. You tell it about every one of them, and it laughs, and it wants to know what they had for supper. And when you've finished, you hear what you've been doing. You've been telling it about home. \"Oh,\" you say. \"Yes,\" it says. \"I thought it might be.\" It picks up its bag. The rain's stopped. You don't watch it go.", "a30_entry", 5, { insight = 14, flag = "wt_done" } },
	{ "\"There's a way to write,\" you say. \"I found it\"", "You show it. It's in the steam, or it's in the draught; it's a crackle on a switch. You did it from a shed, with your hand flat on a door, and it never cost you a day. It's got its good glove off. It breathes on the window. It's sixty, and its finger's shaking, and it writes, HOW ARE THEY ALL. And there's an answer. It's in your writing, back to front. It's rather long.", "a30_entry", 6, { insight = 16, flag = "wt_own" }, { flag = "wt_earned", flagText = "to have got there without paying, on the river" } } } },

{ "mn_wt_3c", "The One Who Was Told", "hall_of_unspent_futures", [[You've got stuck in the doorway, the pair of you; and that's how you come to look back.

There's one who hasn't put up a chair. It's you. It's at a desk, with a green lamp, and there's paper up to its elbows.

"It's all here," it says. "Do sit down."

It knows why. It's got the whole of it. It knows who, and what they'd had for breakfast; it knows about a draught in a corridor, four thousand years back, that slammed a door. It's got it on cards. It tells you. It goes on for some time. You keep on thinking that you're coming to the end; and there's another card, and that's why there was *that*.

"And so it was me," you say, when it's stopped for breath.

"It had to be," it says. "It couldn't have been anybody else. I've been right through it." It squares up the edges. You'd have thought it would look happy. It looks like someone who's done all the crossword. "I can tell you what you're going to say next, if you like. It isn't hard. It's all because of something."

It's got a smear of ink on its chin. You had that on your chin last week.

"Did you ever go and see them?" you ask it. "The other forty?"

It stops. It looks through the cards. It goes through them twice.

"I didn't have a reason to," it says.]],
	{ { "\"I still want to know. I'll just go and ask people, instead\"", "\"They won't tell you the truth,\" it says. \"They don't know it.\" \"No,\" you say. \"I'll ask them what they had for breakfast, too.\" It's got its pen up to write that down. It's not got a card for it. You can see it wanting to know what'll happen; it's as if somebody'd opened a window. It gives you the lamp. \"Tell me,\" it says. \"Tell me what they *say*.\"", "a30_entry", 5, { insight = 13, flag = "wt_carry" } },
	{ "Blow out its lamp", "It's black dark. There's a bit of a squeak. \"I can't see,\" it says; and then it says, \"I don't know where the door is.\" You can hear it get up. It's bumped into something. \"I don't know what this *is*,\" it says, and it's got a hand on it, and its voice has gone all high and light, like a child's under a table. You leave it to find out. You're not going to ask any more, either. You're going to go and see.", "a30_entry", 2, { insight = 14, flag = "wt_done" } },
	{ "Give it the names", "You've got them. You held a light behind the page, that's all, and there they were, and there they stayed. You say them out loud, the forty-one. It hasn't got one of them. It's got the draught, and the door, and it'd never once written down who else was in the corridor. It's put its pen down. \"Say the one with the R again,\" it says. It pulls out a clean sheet, and it writes at the top: *Dear.*", "a30_entry", 7, { insight = 17, flag = "wt_own" }, { flag = "wt_earned", flagText = "to have got there without paying, on the river" } } } },

{ "mn_wt_3d", "The One Everybody Knew", "hall_of_unspent_futures", [[You've got stuck in the doorway, the pair of you; and that's how you come to look back.

There's one who hasn't put up a chair. It can't get to it. It's you, and there's such a crowd.

They've got it by the sleeves. They've got it by the hand. They all want to know if it's eaten. There's a bell on a string round its neck, and whenever it moves, forty people look up; and it smiles at them, every one, it's got a smile for each, and it knows all their names.

"Oh, hello!" it says to you, over somebody's hat. "It's me! Are you all right? Has anyone counted you?"

"Not lately," you say.

You see them hear it. You see them all turn round, with their nice faces, and start to come over; and it's got its hand up, quick as anything. "No, no," it says. "That one's with me." And they go back. It looks down at you. Its smile's still on. It's got it on as you'd have a shoe on.

"They'd come for me from the ends of the earth," it says. It isn't complaining. "They have done. I went out to look at the moon." There's somebody doing its scarf up. "I always wanted," it says, and somebody says, *What, love? What did you want?* and it says, "Nothing! It's lovely."

And very low, without moving its mouth, it says to you: "What's it like, being late?"]],
	{ { "\"I still want it. Only I'd like to be let out, now and then\"", "It hadn't known that you could ask. You can see it take that in. It says it, out loud, to the whole lot of them: \"I'm going to look at the moon. I'll be an hour.\" There's a dreadful hush. And an old woman says, \"Take a coat, then.\" That's all! It's got its coat on. It's crying. It gives you the bell as it goes by, and you put a bit of rag in it, and you put it in your pocket.", "a30_entry", 5, { insight = 13, flag = "wt_carry" } },
	{ "Count it yourself", "You go up to it. You put one finger on its chest. \"One,\" you say. And then you put it on your own, and you say that again. It's the same one. You don't know how you'd missed that. You'd gone round every fire that you ever sat at, and you'd added them all up, and come out one short, every night, and lain there wondering who'd notice. \"All there,\" you say. You sleep like a top.", "a30_entry", 4, { insight = 15, flag = "wt_done" } },
	{ "Show it the leaf", "It's in your hatband. It's an ash leaf, it's as green as the day that you put in the post. \"There's a girl on a river who looks at that tree when she does the nets,\" you tell it. \"That's all that she does. If it's got leaves on she goes in to her tea.\" It's holding on to the stalk. It's holding it so carefully. \"And she *lets* you?\" it says. \"She puts a notch in,\" you say, \"at the New Year.\"", "a30_entry", 6, { insight = 16, flag = "wt_own" }, { flag = "wt_earned", flagText = "to have got there without paying, on the river" } } } },

{ "mn_wt_3e", "The Empty Chair", "hall_of_unspent_futures", [[You've got stuck in the doorway, the pair of you; and that's how you come to look back.

There's one chair that's still out. There's nobody in it.

You go and look, as anybody would. All the rest had a you. There was the one who'd kept bees, and the one with the crown. There was the one who'd stopped at the first inn and never gone any further; they'd all wanted something, and gone after it, and that's who they turned into. There's a card on this one, on a bit of string. It's got your name on, and nothing underneath.

"That is the one who did not know," says Xian.

"What happened to it?"

"I do not think that it has happened." Xian's come up on your other side. It's got its hands behind its back. "They could not do you a future for it. They did try. They said that there was nothing to start from." It puts its head on one side. "I have looked at a great many chairs. I have never seen the archive leave one out."

It's just a chair. It's got a bit of a wobble. There's a window next to it that isn't next to any of the others; and it isn't showing you anything. It's weather. It's a road, with nobody on it, going round behind a hill.

You told a fire that you'd let it know. That's years ago. You've met everyone in the world, just about, and you've seen what each of them wanted, and where it got them.

"And do you?" says Xian. It sounds as if it's holding its breath. "Know?"]],
	{ { "\"No,\" you say. \"And I'd like to go on not\"", "You give the chair a push, and it wobbles. You take the card off. You turn it over, and there's nothing on the back; and you put it in your pocket, with your string and your pencil. Xian's let out its breath. \"I was afraid that you were going to say something sensible,\" it says. The window's still open. You go and put your head out. It smells of rain.", "a30_entry", 4, { insight = 14, flag = "wt_carry" } },
	{ "\"Yes,\" you say. \"I think I'd like to see how it all comes out\"", "It isn't much. You're almost embarrassed. \"With you,\" you say. \"And that lot. I want to be there for it.\" You'd been waiting for something with a trumpet; and it's this, and you've been doing it since the second day. You put the chair up on the table yourself. \"I'll write it on the card,\" says Xian. It hasn't got a pen. It takes hold of your sleeve, instead.", "a30_entry", 5, { insight = 14, flag = "wt_done" } },
	{ "Sit down in it", "It's comfortable. You've got nothing in your hands. You put them on your knees, the right way up. You sit there, and the window does its weather, and for the first time in this whole enormous building there's nobody telling you who you might have been. And it comes, you know. It isn't a want. It's just a sort of leaning, as a plant does. You look which way. You get up, and you go and see.", "a30_entry", 6, { insight = 17, flag = "wt_own" }, { flag = "wt_earned", flagText = "to have shown a shopkeeper your bare hands" } } } },
}

-- which of the five it is: whatever you said by the fire. A life that was never asked goes straight on
M.route = {
	mn_wt_2 = function(G) local w = want(G); return w and "mn_wt_2" .. ("abcde"):sub(table.find(WANTS, w), table.find(WANTS, w)) or "mn_a16_1" end,
	mn_wt_3 = function(G) local w = want(G); return w and "mn_wt_3" .. ("abcde"):sub(table.find(WANTS, w), table.find(WANTS, w)) or "a30_entry" end,
}
M.ends = {}
M.join = { { "road_camp1", "road_town_arrive", "mn_wt_1" }, { "a16_exit", "mn_a16_1", "mn_wt_2" }, { "a29_exit", "a30_entry", "mn_wt_3" } }
M.turn = {}
return M
