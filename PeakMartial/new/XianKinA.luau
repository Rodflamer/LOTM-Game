-- XianKinA (v28 part 81): the dragon and the phoenix. Read by XianKin, which explains the fields.
-- chapters: { id, title, place, text, choices = { title, what comes of it, where to, karma, fx }, wait = the one who does nothing, will = { how the choice begins, the Will choice, what comes of it } }
local K = {}
local IRON, CROSS, TEMPLE, SAGE, OUT, CARAVAN = "ironveil_arrive", "crossroads", "temple_arrive", "sage_encounter", "outskirts_wander", "caravan_life"

K.dr = {
name = "The Small Dragon", home = "dry_river_village",
rarity = "Legendary", weight = 5, head = 2, pace = 1.5,
pull = [[The pull hasn't got a voice. It's got a smell: it's rain, a lot of it, that ought to have been here years ago and hasn't come. You've never smelled anything so sorry for itself. You lean towards it without meaning to, and your legs get out of the way.

"Oh," says somebody, a long way over your head. It's Xian. It sounds as though it had put down whatever it was holding. "I did not think that there were any of those left."]],
land = { "Something Falls in Nine Wells", "dry_river_village", [[It's a brown valley with a brown line down the middle of it, and the line used to be a river.

You notice the change when you try to put your arms out, and there isn't very much out for them to go. You're getting longer. You're getting a good deal thinner. There's a whisker on each side of your nose, and they've begun to steer. All down your back something's coming up in rows, small and neat and blue, like tiles on a roof.

You think that this may be rather splendid. You think that you might be about to be enormous.

Then you see how big the bucket is that you're heading for, and you're still going to fit.]],
	{ { "Coil up", "You make a sort of knot of yourself. It's a good knot. You'll be quite some time getting out of it.", "dr_wake" }, { "Try to fly", "You're nearly sure that dragons can. You wave everything you've got. A crow stops to watch.", "dr_wake" }, { "Roar", "What comes out is \"meep\". You decide that nobody heard.", "dr_wake" } },
	will = { "Try to fly", "Slow down, because you've decided to", "It isn't flying. But for as long as a breath takes the air gets thick and careful round you, as if it'd remembered an old order. Then it forgets again. It was enough to save the bucket." } },
arm = { "The Bottom of the Third Well", "dry_river_village", [[There's a thing that people do in Nine Wells. When something's too good to throw away and too sad to look at, it goes down the third well.

Nobody minds if you have a look. You go down the wall like a drip. There's a doll at the bottom, and a wedding shoe, and a whole heap of what was going to be sold when the river trade came back: a boatman's staff, a sword with a fish on the hilt, a pair of gutting knives, and some leather wraps for somebody's hands.

You've got hands. They're each about the size of a daisy.

"Take one down to the mud and sleep on it," Auntie Lo calls from the top. "That's what my gran said. A dragon's got a big shape folded up inside the small one, and another one next to it with feet. When you want them you'll want something to hold."]],
	{ "It's twenty times as long as you are.", "You wind yourself round the staff from one end to the other, and you go up it like a vine. It's the first thing you've met here that's the right shape for you." }, { "They're very soft. They smell of rope.", "You go to sleep in the left one. In the morning the leather's gone the blue of your back, and it's stitched itself up along the seams." }, { "There's a fish on it. You know how he feels.", "You put your chin on the flat of the sword. It's got a cold, clean, underwater sort of smell, and it's not rusted at all, not in nine years." }, { "They're a pair. That seems friendly.", "You take one knife down, and the other comes after it on its own, clink, clink, over the stones, like a duckling." } },
learn = { "How to Drink Without Water", "dry_river_village", [[You've been trying to make it rain by being angry at the sky. It's given you a sore neck.

"You're holding it like a sneeze," says somebody. It's the oldest of the carp. There's one pool left in the whole of the river, no bigger than a table, and there are eleven carp in it, and they take turns. "My great-grandfather went up the falls. He told us how it's done. It isn't jumping. Everyone thinks it's jumping."

"What is it?" you say.

"You breathe in," says the carp, "and it isn't air. There's water in everything. It's only shy." She blows a bubble. "Then you don't let it all out again. That's the part that's hard. You'll want to show somebody."

You try it. There's dust in it, and heat, and then right at the back there's something cool that comes along your whiskers, one drop at a time, and sits down inside you as though it'd been looking for a chair.]],
	{ { "Look into the pool, with all the carp watching", "They've shuffled up. There's a row of round mouths.", "\"Oh, she's going to do it here,\" says one, or \"he is\"; carp aren't particular. You put your nose right down to the water.", "GO", { how = "sect", sect = "the last pool of the Slow River", show = "crowd" } }, { "Go up the bank, and find out what you are by yourself", "It's the kind of thing that ought to be private.", "You find a flat stone that's still warm. You shut your eyes, and go down after the cool thing, to see what it's sitting on.", "GO", { how = "sect", sect = "the last pool of the Slow River", show = "alone" } }, { "Practise till dark. That's plenty for a day", "It's only one drop at a time. You've got time.", "By dark you've got about a cupful. You carry it home without spilling, and you don't show anybody, and it's awful.", "__return", { how = "sect", sect = "the last pool of the Slow River" } }, { "Go back to being angry at the sky", "You nearly had it, that last time.", "\"She'll be back,\" says the carp. \"They've all got to have the sore neck first.\"", "__return", { later = true } } } },
who = "You know one valley, and most of that's mud. So you ask the carp.\n\nWater's been everywhere, and it talks in its sleep. The oldest of them puts her chin on the edge of the pool and tells you what the river used to say, on its way back from the sea, about the places that it had been.",
shape = "There was rain on the way, the soft sort, and you went to sleep in it. When you woke up you'd got knees.\n\nIt's a person's body, more or less. It's got dark blue hair that won't ever quite dry, and there are two small bumps on the forehead that you'll have to keep a hat on. You found some clothes on a scarecrow. You left him a good shower.\n\nThe dragon's still there. It's gone round and round you, just inside the skin, with its tail in its mouth. It'll come out if you call.",
ask = { "Ask Auntie Lo where you are", "She's stopped trying to get you with the ladle, which is a start.", "She pulls up a stool, and sits down so that your eyes are level with hers. \"You talk,\" she says. \"Well, that's soup off. Go on, then.\"", {
	{ "\"What is this place?\"", "\"Nine Wells. There's eight of them dry, and the ninth's locked. We had a river. Barges, it had. There was a man used to juggle on them.\" She looks out at the brown. \"It went off nine years ago, in one night, and it never left a note.\"" },
	{ "\"Are there other dragons?\"", "\"There was one. Every river had one, my gran said, like every house has a cat. Ours was called Grandfather Silt. Nobody's seen him since I was so high. He used to come up at weddings.\"" },
	{ "\"How strong am I?\"", "She prods you with a spoon. \"I've had stronger noodles. They go by steps, those that cultivate: Mortal Shell, Awakened Body, Qi Condensed, Foundation Forged, Meridian Opened, and there's more. Ten little ones to each. A dragon starts on the third, on account of being a dragon, and goes up them like a cat up a curtain. There's nothing quicker. Don't let it go to your head.\"" },
	{ "\"What is it that you want me to do?\"", "She doesn't have to think. \"Get the river back,\" says Auntie Lo. \"There's forty of us left, and there's a year's water in the hills, if that. After that we'll have to go, and there'll be no Nine Wells.\" She looks at the size of you. \"I'm only telling you what it is,\" she says. \"I'm not saying that you've got to.\"" },
	{ "\"What's the humming, in the north?\"", "\"You can feel that as well? It makes the lids rattle. There's a throne up there with a seal on it, and something underneath that's having a dream.\" She gives the stove a wipe. \"It started the same spring the river stopped. I've always thought that was funny. Not funny.\"" } } },
ch = {
{ "dr_wake", "The Rain Barrel", "dry_river_village", [[You wake up in the last inch of water in a rain barrel, wearing your own tail as a hat.

You're about as long as a skipping rope. You're blue. You've got four feet, each with five very small and serious claws, and whiskers that tell you things: the barrel's oak; it's ten in the morning; somebody large is coming with a ladle.

A face goes over the top like a moon. It's an old woman, brown and creased as a walnut. She looks at you. You look at her. There's a pot boiling somewhere, with onions in it.

"Eel," she says, with great happiness, and the ladle comes down.

You used to have a flat, and a kettle, and opinions about television. You've got perhaps a second and a half.]],
	{ { "\"Good morning!\"", "She drops the ladle. She picks it up again. \"Good morning,\" says the old woman, because she's been properly brought up; and then she goes and takes the onions off the heat. \"Nine years,\" she's saying to herself. \"Nine years, and it comes in the barrel.\"", "dr_well", 3 }, { "Bite the ladle", "It's a good ladle, and now it's got a row of tiny holes in it. She holds it up to the light. She looks at your teeth, and your whiskers, and your twenty claws, and sits down on the step. \"You're not an eel,\" she says.", "dr_well", -2 }, { "Go over the side, and run for the river", "You go across the yard like a dropped ribbon, and through a fence, and down a bank, and there's the river. It isn't there. There's only the place where one had been.", "dr_mud", 0 } },
	wait = { "Lie very still, and be a stick", "She's got bad eyes, after all. \"Stick,\" she says, sadly. She doesn't throw you out. She says that it's a pretty one.", "dr_p_barrel" },
	will = { "\"Good morning", "Have another go at that roar", "You breathe in all the way down to your tail. You think of the biggest thing you know. It's still not a roar. But every lid in the kitchen gets up off its pot, and hangs there, and comes down again very quietly." } },
{ "dr_well", "Eight Dry and One Locked", "dry_river_village", [[By noon you're on a cushion in the square, and the whole of Nine Wells has come out to see you not do anything.

There are forty of them. There were four hundred. They've put on their good clothes. Somebody's brought out a drum, and it's so dry that it's cracked, and he's holding it all the same. At the front there's a girl of about eight called Pim. She's got a cup with a string tied to it, so as not to lose it.

"Go on," says Auntie Lo, out of the side of her mouth.

You shut your eyes and think about weather. You think as hard as you can. Your whiskers curl. And you sneeze.

It rains. It rains six drops. You hear them, tock, tock, on the stones, and nobody says anything at all. Then Pim holds out her cup, and she's got one of them, and she carries it across the square with both hands to the little dead tree in the middle, and tips it in.]],
	{ { "Promise them the rest", "It's out of your mouth before you've thought. Forty faces come up like flowers. You've got absolutely no idea how you're going to do it, and Pim's already told the tree.", "dr_mud", 5 }, { "Ask who's got the key to the ninth well", "It goes quiet in a different way. \"That'd be the Magistrate,\" says Auntie Lo. \"It's a copper a cup.\" She nods up the hill, at the only green garden in the valley.", "dr_dam", 1 }, { "Ask who's in charge of the rain", "They look at each other. They look up. \"There's an Office,\" says the man with the drum. \"My uncle wrote to it.\" It turns out that he'd written every month, for nine years, and that he'd never had a stamp to put on it.", "dr_office", 2 } },
	wait = { "Bow, and get down off the cushion", "They clap. They're kind people. They say it's a lovely thing to have about the place, in any case, and they find you a barrel with a lid.", "dr_p_barrel" },
	will = { "Promise them", "Ask the six drops to stay", "They're already going. The stone's drinking them. You say wait, and you mean it, and they stop. There are six bright beads in a row on the hot ground, not drying. They're still there at sunset. People come and look at them the way that you'd look at a baby." } },
{ "dr_mud", "The House Under the River", "mud_palace_cave", [[There's a door in the bed of the river. It's round, and it's made of clay, and it's got a knocker in the shape of a fish.

You go under it, like a letter. There's a hall. There are pillars made of roots, and a floor of blue pebbles set out in waves, and all of it's got a skin of dust on it, and at the end there's something that you'd taken for a hill.

It opens one eye. It's as big as a cartwheel, and it's the brown of old tea.

"I'm asleep," says Grandfather Silt.

"You aren't," you say.

"I'm resting," says the dragon of the Slow River. "I've been resting for nine years. They can carry their own water. Did they send you? Did they say please?" He shuts the eye. "They didn't say please. They used to put a lamp on the water, at midsummer, with my name on it. It got to be a small lamp. Then it was a candle. Then somebody said wasn't it a waste of a candle."]],
	{ { "Sit down next to him", "You don't say anything. You're about as long as one of his eyelashes. After an hour or so he says, \"It wasn't only the candle,\" and he tells you about the paper that he'd signed.", "dr_ledger", 3 }, { "\"There's a girl up there watering a dead tree with one drop.\"", "The eye opens again. It looks at you for a very long time. \"Is it the pear?\" says Grandfather Silt. \"By the well? I planted that.\" The whole hall's started, very slightly, to shake.", "dr_dig", 5 }, { "Tell him he's a selfish old puddle", "It rings down the hall. Dust falls off the ceiling. You think that you've probably been alive for long enough. \"Yes,\" says the dragon, at last. \"But there's a paper that says so. Go and read it, if you're so clever. It's upstairs.\" He looks at the roof. He means a long way upstairs.", "dr_office", -2 } },
	wait = { "Curl up in the warm place under his chin", "He pretends he hasn't noticed. It's dry and it's quiet, and nobody up there knows you're here. You sleep for the most of a season.", "dr_p_barrel" },
	will = { "Sit down", "Make him look at you", "He's got his eye shut. You stand in front of it, all two foot of you, and you don't knock, and you don't shout. You go on being there, as hard as you can. It takes until evening. \"You're very loud,\" says Grandfather Silt, \"for a tadpole.\" But he's looking." } },
{ "dr_office", "The Rain Office", "cloud_office_peak", [[You get up there by going from cloud to cloud, and there are fewer of them than you'd think. The last one's got a brass plate on it. RAIN, it says. PLEASE WIPE YOUR FEET.

There's a queue. There's a mountain in front of you, with a complaint about snow. There are two winds who aren't talking to each other. It takes three days, and then you're looking over the edge of a counter at a clerk made mostly of mist, with a pen behind each ear.

"Slow River, Slow River," says Clerk Drizzle. They run a finger down a book as long as a street. "Here. You're not down for any. It's been given up. It's all been signed for." They turn the page round to let you see. "Nine years, one river, all rights to rain, dew, fog and drizzle. No relation. And there's a year left to run."

"Who signed it?" you say.

"I can't tell you that," says Clerk Drizzle. They cough. They get up and go to see about a kettle, and leave the book open.]],
	{ { "Read the name", "It's in brown ink, very shaky, with a wave underneath it. You'd thought that it would be the Magistrate's. It isn't. It says SILT.", "dr_ledger", 0, { insight = 4 } }, { "Borrow the stamp", "It's on the end of a chain. It says GRANTED. You're only small, and it's only a small chain. You go down through the clouds holding it over your head, and behind you someone's saying, quite mildly, \"Oh dear. Oh, I say.\"", "dr_flood", -5 }, { "Go to the back of the queue, and do it properly", "It takes eleven more days, and four forms. The winds make it up. The mountain lends you a pencil. At the end of it Clerk Drizzle blows their nose, and stamps the thing, and says that nobody's ever filled in the part about why.", "dr_dig", 6, { insight = 3 } } },
	wait = { "Take a ticket, and sit down", "Your number's a very big one. You watch the others go up. There's a pot plant. After a while you find that you're one of the things that's always been there.", "dr_p_barrel" },
	will = { "Go to the back", "Look at the clerk until they remember what rain's for", "\"There's a procedure,\" they say. You don't say anything. You think of the little tree. You think of it so clearly that Clerk Drizzle puts a hand up to their cheek, and it's wet, and they stand there and look at it as if it had come in by the wrong door." } },
{ "dr_ledger", "What He Bought With It", "mud_palace_cave", [["It was for a wedding," says Grandfather Silt.

He isn't looking at you. He's drawing in the dust with one claw, and it's a boat.

"There was a ferrywoman. She had a voice like a gate. She'd shout at me: move over, you great lump, I've got sheep on. Forty years, she shouted. She never once brought me a lamp." He draws an oar. "And she was getting married, up at the top village, to a man with a hat. And she'd said, it's a pity you can't come. She'd said, you'd have liked the dancing.

"So I went up there and I asked them what it would cost to have legs. For one night. And they said, nine years of rain. I said, whose? And they said, sign here."

It's very quiet. You can hear the dust.

"I danced with her," says the dragon. "She knew it was me. She said that I was treading on her feet. I thought, I'll put it right in the morning. And in the morning I saw what I'd done; and I came in here, and I shut the door."]],
	{ { "\"Then come up and tell them that.\"", "\"They'd hate me,\" he says. \"They might,\" you say. \"They'd know, though.\" He thinks about it. Then the hill at the end of the hall puts out one foot, and there are nine years of mud on it, and it's shaking.", "dr_dig", 6 }, { "Tell him that you'll carry the last year for him", "\"You can't,\" says Grandfather Silt. \"You'd have nothing. You'd be a lizard with ideas.\" But he moves over; and he shows you where it hurts, and how to get your back under it. There's something hard comes up in your throat, like a word.", "dr_pearl", 8, { insight = 3 } }, { "Keep it to yourself. It might be useful", "A dragon that'll sell nine years of rain for a dance could be got to sell a good deal else. You feel the thought go down inside you, small and cold and round. It's got a shine on it.", "dr_pearl", -8 } },
	will = { "\"Then come up", "Forgive him, before anyone's told you if you may", "It isn't yours to do. It's Pim's, and the man's with the drum. You do your own bit of it, all the same, on the spot, as hard as you'd lift a thing. And the old dragon makes a noise that you hadn't known that hills could make." } },
{ "dr_dam", "The Only Green Garden", "dry_river_village", [[The Magistrate's got peacocks.

He's got a lawn, too, and a pond with a bridge over it that doesn't go anywhere. Behind the house there's a wall as high as a church. You put your ear to it. It's cold, and there's something on the other side of it, leaning.

It isn't the river. It's only what comes down out of the hills in spring: the snow-water, that'd always gone to the wells. It's enough. It'd have been enough the whole time.

"It's perfectly legal," says somebody. Magistrate Quan's come out in his slippers. He's a tidy man, and he looks tired. "I built it the first year. I thought, if nobody saves it, there'll be none. And I was right. Then it had to be paid for. Then there had to be a guard." He looks at you, and he works something out. "You're the little dragon," he says. "How much would you want to stay up here?"

There's a big man in a tin hat, coming across the grass with a net.]],
	{ { "\"Open it a bit. Once a day. For nothing.\"", "\"They'd break it down,\" he says. \"They'd have it dry in a week.\" You ask him if he's ever asked them. He looks at his slippers. In the end he comes down the hill with you, for the first time in six years, carrying the key as though it was hot.", "dr_dig", 7 }, { "Fight the man in the tin hat", "You've been wanting something to be simple. The big shape that's folded up inside you puts its feet on the ground, and stands up, and it's got something in its hands.", "dr_flood", -2 }, { "Name a price", "\"Ah,\" says the Magistrate. He looks relieved, and a bit sad. He'd thought that you might be a different sort of thing. There's a cushion by the pond, and it's silk. From up here you can hardly see the village.", "dr_pearl", -9, { stones = 5 } } },
	wait = { "Have a paddle first", "It's so cold, and so clean. You'll think about it tomorrow. They bring you a small fish on a dish.", "dr_p_barrel" },
	will = { "\"Open it", "Lean on the wall from this side", "There's a whole winter pushing at it from the other. You put your nose on the stone and push back, and you're not trying to break it. You want it to know that somebody's there. A thin bright line comes down between two blocks, and runs off across the lawn towards the village, on its own." } },
{ "dr_flood", "All of It at Once", "dry_river_village", [[It works. It's a pity about that.

You'd wanted water to come, and it's coming. It's coming round the bend of the valley with a noise like a hundred carts, brown, and as high as a house. It's got a barn in it. It's been wanting to come down here for nine years and nobody's told it to go gently.

They're all standing in the square with their cups.

"Oh," says Auntie Lo.

Pim's in the river bed. She'd gone down to see if the fish were pleased. She's standing in the middle of all that cracked mud with her cup on its string, looking up the valley, with her mouth open, and you can see that she thinks it's wonderful.

You're two foot long. It's got a barn in it. And you find out that what's folded up inside you isn't small.]],
	{ { "Get in front of it", "You don't stop it. Nobody could stop it. You get your whole long back across the valley, and you turn its head, like a horse's; and it goes roaring by on both sides of one small girl, and she's got her cup held out. She gets it full.", "dr_dig", 10, { body = 1 } }, { "Get the girl", "You go down that bank like a thrown rope, and have her by the collar, and up, and up. The rest of them have got on to the temple roof. You sit there all together and watch the kitchens go by. Nobody's lost. Everything else is.", "dr_dig", 6 }, { "Tell it to stop", "You say it in a voice that you'd not known that you had. And it does. It stands there, all of it, shaking, a brown wall with a barn in it, waiting for you to say what next. They're all looking at you, and nobody's looking at the water.", "dr_pearl", -4 } },
	will = { "Get in front", "Ask it what it wants", "There's no time for it. You do it anyhow. You put your forehead against that whole howling hill of water and you say, what is it? And it's so surprised that it slows down. Nobody's ever asked. It only wanted to go home." } },
{ "dr_dig", "Forty Spades", "dry_river_village", [[It isn't magic. You'd rather hoped that it would be.

There's nine years of silt in the bed, and it's set like brick. Somebody's got to dig. So they dig: forty people and a dragon the size of a barge, who's no good at it, and keeps saying so. Grandfather Silt's got a hat on. Auntie Lo lent it to him. She'd stood in front of him with her arms folded for the whole of one evening while he told them about the dance, and then she'd said, "Well, was it a good band?"

You do the corners. It's what you're the right size for.

On the ninth day the man with the drum's mended it with a pig's bladder. On the tenth, Magistrate Quan comes down in his boots, and asks if there's a spare spade, and nobody says a word, and somebody gives him one. He's terrible at it too.

And on the eleventh night you lie down in what you've dug, and you put your ear on the ground, and there's something coming.]],
	{ { "Wake everyone up", "They come down in their nightshirts with lamps. You all stand along both the banks, not breathing. It comes round the bend about as fast as a cat walks, and about as high, and it goes by, and it says shh, shh, shh.", "dr_end_river", 8 }, { "Follow it down, to see where it goes", "It's got somewhere to be. You go along beside it in the dark, through the next valley and the next. By the morning there's a road, and a cart, and a man who's never seen a dragon. \"Is that yours?\" he says, looking at the river. \"No,\" you say. \"It's only that I'm going the same way.\"", CROSS, 3 }, { "Go and see what else is dry", "You leave before the speeches. Auntie Lo's put you up some dumplings, and a hat. \"There's miners over at Ironveil,\" she says. \"There's nothing so dry as a miner.\"", IRON, 2 } },
	will = { "Wake everyone", "Hold the first of it back until they're all there", "It's come such a long way, and it doesn't want to wait. You lay your chin across it. You can feel the whole of the river stacking up behind your teeth. You wait until the last of them's got down the bank, and it's Pim, with one shoe. Then you let go." } },
{ "dr_pearl", "Something in Your Throat", "dry_river_village", [[It comes up in the night. You think that you're choking. Then there's a click against your teeth, and it's lying on the ground in front of you, and there isn't any need for a lamp.

It's a pearl. It's the size of a hen's egg. There's weather going on in it: you can see the clouds, very small, and the rain coming down slantwise on some tiny hill.

"Oh, dear," says one of the carp. "They get those. It's when they've swallowed something, and it won't go down, so they've put a shine on it."

You pick it up. Thunder walks about, a long way off, and looks to see where you want it. You could have the rain on in this field and off in that one. You could have it on a Tuesday. Every farmer from here to the sea would know what your name was. They'd say it first thing in the morning, looking up.

There's a light in Auntie Lo's kitchen. She's put the ladle out on the step, with some water in it, in case you want a drink.]],
	{ { "Give it to the river", "It goes down through the cracked mud as if it was cream. For a bit there's nothing. Then there's a sort of a sigh, right along the valley, from one end to the other, and your throat doesn't hurt.", "dr_end_river", 10 }, { "Keep it", "It fits exactly into your hand. You hadn't noticed that you'd got such a big hand. You look down at the village, and there are clouds coming up behind you, and they're in rows.", "dr_end_price", -12 }, { "Swallow it again, and go and find out what it's for", "It goes down easier the second time. You can feel it there under your heart as you walk, turning over, like somebody who can't get to sleep. There's a place in the north that hums, and it hums back.", CROSS, 0, { insight = 3 } } },
	will = { "Give it", "Look at what's in the middle of it", "It's only shine, most of it. You keep on looking, down through all the weather, although it doesn't want you to. And right in the middle, no bigger than a grain of sand, there's the thing you'd swallowed. It's that you'd been so afraid that you'd never be anything but small." } },
{ "dr_p_barrel", "A Nice Thing to Have About the Place", "dry_river_village", [[They're very good to you.

You've got a barrel. It's got a lid for when it's hot. Every morning somebody comes and puts in half a cup, and it's half a cup that they haven't got; and you go round and round in it, and they say, "Look at that. Look at its little feet." You do your sneeze at midsummer. It's six drops, or sometimes it's seven.

The years go by. You don't seem to get any bigger, or perhaps it's the barrel. There are thirty people, and then there are twenty. Pim's grown tall. She's got the cup still, on its string; she's too old to be holding it, and she holds it.

She comes and leans on the edge, one evening. She doesn't say anything about your feet.

"I'm going to have to go too," she says. "There's no water. I thought I'd ask you first." She's got her chin on her arms. "Did you ever try?"]],
	{ { "\"No,\" you say. \"Help me out of this.\"", "She does. It takes the two of you, and the barrel goes over, and there's half a cup of water running off down the hill. You look which way it goes. \"There's a door down there,\" you say. \"In the mud. I've known about it for years.\"", "dr_mud", 5 }, { "Ask her to carry you up the hill", "She puts you round her neck. You're not heavy. All the way up she's telling you what she'll say to the Magistrate, and all the way up you can feel something in you starting, stiffly, to unfold.", "dr_dam", 3 } },
	wait = { "\"It's a very nice barrel,\" you say", "She looks at you. She isn't cross. It'd have been better if she was. She puts her half a cup in, and strokes you once along the back with one finger, and goes home to pack.", "dr_end_barrel" },
	will = { "\"No", "Be bigger than the barrel", "It's been round you such a long time that you'd thought it was your outside. You breathe in. There's a creak. There's another. The iron band goes with a noise like a bell, and there you are in the middle of a lot of planks, in the sun, with nothing round you at all." } },
},
ends = {
dr_end_river = { "The River That Came Back", "dry_river_village", text = [[There's a barge coming, and there's a man on it who can juggle.

He isn't the same one. This is a grandson. He's got five oranges up, and he's watching them, and so he hasn't seen what the barge is going over. You keep very still. You're quite good at being the bottom of a river these days. You're brown on top, and there's weed on you, and a family of ducks that thinks you're an island.

{m}

There are four hundred people in Nine Wells again, and none of them can remember which of the wells it was that was locked. They've a mill. They've a bridge that goes somewhere. In the square there's a pear tree that's far too big for it, and nobody will hear of having it cut. If you ask them about the dry years they'll tell you all about it, and they'll get most of it wrong. They say that the dragon was as long as the sky.

{a}

It's midsummer. You can hear them coming down the bank, and shushing each other. Then there's a light on the water over your head, and another, and then there are so many that it's like looking up at a town. Every one's got a name on it. They've put his on, and they've put yours. One of them's only a stub of candle, in a cup, with a bit of string on it.

It comes down the middle, on its own, turning round and round. The old lady who's put it in is standing up to her knees, holding her skirts up, to see how far it'll go.

You let it get nearly to the bend. Then you lift up one whisker, very carefully, and you steer it out to sea.]],
	m = { { "dr_flood_1", "There's a mark on the temple wall, up under the roof, to show how high it came. They measure their children against it. You've got a mark as well, all down one side, where you'd leaned; and it aches before rain, and you've got fond of it." }, { "dr_ledger_1", "Grandfather Silt's gone down to the wide part near the sea, where there's a ferrywoman's granddaughter who shouts. He says that he can't stand the noise. He's not missed a day." }, { "dr_dam_1", "Quan kept the key. It doesn't open anything. He's got it on the wall over his bed, he told you once, so that he'd see it when he woke up and be glad that he hadn't got a wall." } },
	x = { "Come up for a minute, and let them see you", "You put your head out among the lanterns. There's one gasp, from four hundred people, and then a small boy says, \"It's got a duck on it.\"" }, y = { "Go down to the sea with the candle", "It's a long way, and it doesn't go out. When you get there you can taste salt, and you can taste a low, long sort of note coming in underneath it, from the north." },
	wake = "A river's always going somewhere. You hold out for a good many years. But that note's been in the water for a while now, and it makes the ducks nervous, and one spring you give yourself a shake from nose to tail and put the ducks down gently on the bank." },
dr_end_price = { "The Price of Rain", "cloud_office_peak", text = [[It'll be the barley people first. They always get here early.

You've got a proper hall for it now. It's made of cloud, and it's got pillars. You lie along the back wall, and there's a good deal of you, and you go twice round the room. The pearl's on a stand. There's a rope for them to queue behind.

It's fair. You'd like that to be understood. There's a scale of charges, and it's written up by the door. So much for a shower, and so much for a day of it, and there's a very reasonable rate for dew. Nobody's gone dry who could pay. There's not a river between the mountains and the sea that doesn't get up when you tell it to and lie down when you say.

{m}

They don't look at the sky any more, down there. You noticed it a year or two back. They used to look up in the mornings and frown, and lick a finger, and argue. They look at a piece of paper now. You've got it all down on a piece of paper.

{a}

There's somebody at the end of the queue. She's old, and she isn't in the book. She's got a cup, with a string on it, and she's holding it in both hands.

"I'm not buying," she says, when she's got to the front. She has to put her head back to see you. "I only wanted to ask you something. You did six drops once. Do you remember? It was on a hot day. You didn't know that you were going to." She holds up the cup. It's empty. "I just wondered if you could still do one that you didn't mean."

The clerk's coughing. There are the barley people to get through.

You shut your eyes, and you try to think if you can.]],
	m = { { "dr_dam_3", "Quan used to come. He'd stand and look at the pillars. \"It has to be paid for, you see,\" he said once. \"And then you've got to have a guard.\" You'd thought that he was agreeing with you." }, { "dr_ledger_3", "Grandfather Silt never did get up. You know what he'd signed, and he knows that you know, and you've neither of you ever mentioned it. You've put him down in the book under fixtures." } },
	x = { "Try", "It takes you the whole of the afternoon. The barley people have gone home. She's still there. There's a tickle, right at the end of your nose." }, y = { "Look for her in the book", "There's a page for Nine Wells. There's nothing on it but a brown ring, about the size of a cup, and you can't think how it got there." },
	wake = "It's a very quiet hall when they've all gone. You've got every cloud there is, and none of them has anything to say to you. So when the pearl begins to hum one night, on its stand, on one long low note that you never set it to, you're ashamed at how glad you are. You take it down. You leave the rope undone." },
dr_end_barrel = { "The Dragon in the Barrel", "dry_river_village", text = [[The last to go is Auntie Lo, and she'd said that she wouldn't.

They've got her up on the cart, between the stove and the clock. She's very small these days. She's arguing. "It wants its lid on at noon," she's telling them, "or its nose peels. And you're not to shout; it doesn't care for it." Her great-nephew says yes, Auntie. He's looking at the road.

There's a half a cup left on the edge for you. She'd have done that before she had her own.

{m}

And then there's nobody. It's peaceful. You'd always thought that you liked it peaceful. You've got the whole of the square, and the little dead tree. You go round, and you go round. In the evening the shadows of the empty houses come across the stones, one after another, and they all get to you in the end.

You think about a door. It was in the mud. You think about a hill, with a green garden on it. They're not far; they're neither of them as much as a mile. You'd always meant to go and see.

{a}

It isn't that anything went wrong. You can't find the place where it went wrong, and you've looked. Nobody was ever unkind to you. You never did one bad thing. You were a nice thing to have about.

It's a hot night, and there's no wind. You're looking up at the stars, over the edge, with your chin on the wood where Pim used to put hers, and your nose starts to tickle.

It's nine drops. It's the best that you've ever done. You hear them all, tock, tock, going across the square in the dark, and you look round to see who saw.]],
	m = { { "v:dr_p_barrel", "Pim writes. There's a pedlar brings it. She's got a stall, in a town with a fountain in the middle that nobody even looks at. She doesn't say that you should have come. She always puts, at the bottom, how much it's rained." } },
	x = { "Get out of the barrel", "It's easy. That's what you can't get over, afterwards. You put one foot on the edge, and then the other foot, and you're out." }, y = { "See if the tree caught any", "You have to climb out to look. You're halfway across the square before you've noticed. One of the nine's landed just at the bottom of the trunk, and there's something there, and it's extremely small, and it's green." },
	wake = "You sit down next to it. You sit there for nine days, and give it what you've got. Then you go down to the river bed, and follow it the way that everybody's gone, because somebody ought to tell them." },
} }

K.ph = {
name = "The Ember Bird", home = "kiln_hill_town",
rarity = "Epic", weight = 9, head = 1, pace = 1.4,
pull = [[The pull's a hot spot, about as big as a plum, on the top of a cold hill. Everything round it is going out. You'd like to put your hands about it, to keep the wind off. You reach; and they've got feathers on.

"There is only ever one of those at a time," says a voice, high up and getting higher. It's Xian. "Nobody has been it for sixty years. Try not to set light to anyone."]],
land = { "Something Falls on Kiln Hill", "kiln_hill_town", [[There's a hill with chimneys on it, forty of them, and only one's got any smoke.

You've gone very light. You'd been falling like a sack, and now you're falling like a sock, and then it's like a leaf, this way and then that way. You look at your arm to find out why. It's got a sort of fluff on it, orange, and it's alight.

It doesn't hurt. You'd like to be clear about that, because you scream for some time before you notice.

You're getting smaller. The more you burn the less there is of you; and it's all quite cheerful, like paper going up a flue. There goes the hoodie. There go your knees. The chimney's coming up, round and black, with a kind of breath coming out of it, and the last thing that you think with a full-sized head is that it must be nice and warm in there.]],
	{ { "Tuck everything in", "You go down like a marble down a pipe. Something shuts round you, smooth and close and dark, and it's a very good fit.", "ph_wake" }, { "Try to put yourself out", "You pat at it. There's more of it. In the end you give up, and it's a relief to both of you.", "ph_wake" }, { "Sing", "You don't know why. It's one that they used to play in the supermarket. Every dog on Kiln Hill sits up.", "ph_wake" } },
	will = { "Sing", "Keep one thing from burning", "It's all going, and you can't hold on to everything. You pick. You pick what your mum's kitchen smelled like on a Sunday, and you shut your whole self round that like a fist. The rest goes up the chimney. That doesn't." } },
arm = { "Seconds", "kiln_hill_town", [[Behind the last kiln there's a shed for whatever didn't come out right.

They call them seconds. There are ten thousand cups with a lean to them, and a teapot with two spouts. "We're not only pots," says Master Oda. "My mother did metal, when there was the heat." She pulls back a sheet. "She did these for a phoenix. It was going to be coming back, she said. It'd want something. She'd no idea what they like."

There's a staff, with a bronze cap on it. There's a sword that's got a ripple in the blade like hot air. There's a pair of little curved knives, and there's a pair of plain bands, to go round the hands.

You're standing on her wrist. You look at your feet. They've each got three toes.

"You'll have the other shape, too," she says. "It'll come up when it's needed, she said, and go down after, like a flame does. They were all of them people, now and again."]],
	{ "It would do for a perch.", "You try it as one. It's just right. Then the bronze goes warm under your toes, and there's a bright line runs down the staff from the one end to the other, and it stays there." }, { "They're plain. You like that.", "You put your beak through one of the bands. It shuts up small, all by itself, until it's a ring about your ankle, and it's as if it had been holding its breath for sixty years." }, { "It looks hot. It isn't. Yet.", "You breathe on the sword. The ripple starts to move. Master Oda puts out a hand to the wall, and says, \"She got it right, then. She always said that she'd got it wrong.\"" }, { "They're the shape of your claws.", "You put a foot on each of the knives. They ring, one high and one low, and all the leaning cups on all those shelves ring back." } },
learn = { "Keeping It In", "kiln_hill_town", [[You've set light to a curtain. It's the third.

"It's got nowhere to go, that's all that's the matter with it," says Tull. He's the last apprentice. He's got no eyebrows, and that's only partly you. He's sitting in the mouth of the old kiln with his chin on his knees. "She taught me this for the firing. You'd think that you'd want to blow on it. You don't. You breathe in with it, and you wait, and then you let out less than you took."

"And where does the rest go?" you say.

"It stays in the brick," says Tull. "That's what a kiln is. It isn't the fire. It's the bit that remembers it was hot."

You try. You breathe in, and all the small flames on you lie down flat like grass. You wait. You let out less. And there's something warm that hasn't gone out with it. It's in your chest, low down. It turns round once or twice, and it settles.]],
	{ { "Go into the kiln, and show him", "He's got a bucket. He says that it isn't for you.", "He gives you the thumbs up, from behind the bucket. You walk in to where it's darkest, and turn round, and let the warm thing look out through your eyes.", "GO", { how = "sect", sect = "the potters of Kiln Hill", show = "crowd" } }, { "Go in when he's asleep, and find out on your own", "You've had enough of people losing eyebrows.", "It's very black in there, and it smells of every fire that there's ever been. You put yourself down in the middle of the floor. All right, you say to the warm thing. What are you?", "GO", { how = "sect", sect = "the potters of Kiln Hill", show = "alone" } }, { "Do it again, until he says that you can stop", "He's a good teacher. He's only had the one pupil.", "He forgets to say it. You're both asleep in the kiln by midnight, and there's no curtain burned; and all the bricks are warm in the morning, right through to the outside.", "__return", { how = "sect", sect = "the potters of Kiln Hill" } }, { "It's no good. Let it burn", "It's going to in any case.", "\"All right,\" says Tull. He goes and gets the ladder, and takes down what's left of the curtains. \"Whenever you like,\" he says.", "__return", { later = true } } } },
who = "You know one hill. You've seen a good deal of its chimneys.\n\nIt's the clay-carriers who tell you. They come up from the river twice a year with their donkeys, and they've been to every town that's got a floor. They let you ride on the lead donkey's head. It keeps his ears warm.",
shape = "You burned down very low on the way, one night, and thought nothing of it. In the morning there was somebody sitting in the ash, and it was you, and you'd got elbows.\n\nIt's a person's body. The hair's the colour of a hot coal, and it lifts a bit when you're annoyed. There aren't any feathers, but if you roll up your sleeve there's a sort of a pattern. You got some clothes off a line, and singed them.\n\nThe bird hasn't gone out. It's banked, that's all, down behind the ribs. You only have to breathe on it.",
ask = { "Ask Master Oda what you are", "She's holding you in a pair of tongs, but she's doing it kindly.", "She puts you down on the wheel, where it's flat. She puts on a second pair of spectacles over the first pair. \"I'll tell you what I know,\" says Master Oda. \"It isn't long.\"", {
	{ "\"What is this place?\"", "\"Kiln Hill. There was a time that you couldn't get a decent plate anywhere without it came from here. There were forty kilns. We'd a blue that nobody else could get.\" She looks at her thumbs. \"We can't get it either, now. It wants heat. Wood's not been burning hot for a hundred years. It burns like it's tired.\"" },
	{ "\"Am I a chicken?\"", "\"I had wondered,\" she says. \"No. You're the Ember Bird. There's one at a time, and there hasn't been one. My mother's mother saw the last. It sat in number three like you'd sit in a bath.\"" },
	{ "\"How strong am I?\"", "\"You've broken my good tongs. They have steps for it, cultivators: Mortal Shell, Awakened Body, Qi Condensed, Foundation Forged, Meridian Opened, and on up, with ten stages in every one. You came out of the shell on the second step, and you'll go up the rest like a flame up a flue; it's in the blood. So did I, my mother said, but that was temper.\"" },
	{ "\"What am I meant to do?\"", "\"Keep one kiln lit till the spring,\" says Master Oda. \"That's all. We've got the one, and it's going. If it goes out there's nobody left alive who could start it.\" She takes off the top pair of spectacles, and wipes them. \"And don't let it eat you,\" she says. \"The last one never would be told.\"" },
	{ "\"What's humming?\"", "She stops the wheel with her foot. You both listen. All along the shelves the cups are touching each other, very lightly. \"It's in the north,\" says Master Oda. \"There's a sealed door that something's asleep behind. My cracks have been getting worse since it began. You can't tell a pot not to listen.\"" } } },
ch = {
{ "ph_wake", "Number Forty in the Third Firing", "kiln_hill_town", [[You wake up in the dark, folded in three, with your feet in your ears.

There's a wall all round you. It's smooth, and it's warm, and if you push with the hard thing on the front of your face it goes tick. You push again. It goes tick, tick, crack; and there's a line of light, and a voice.

"That's never one of mine," it says.

You fall out onto a shelf. On the one side of you there's a row of thirty-nine teapots. On the other there's a very old woman with clay up to her elbows and two pairs of spectacles, and next to her there's a lad with a list.

"Forty teapots," he's reading out. "I put in thirty-nine. I thought I'd miscounted."

You're about as big as a bun. You're damp, and you're bright orange, and you can't stand up. You open your mouth to explain, and there's a small, neat flame comes out and sets fire to the list.]],
	{ { "Hop into the kiln, where it's warm", "They both shout. You go straight past them and in at the door, and sit down in the last of the embers, and wriggle. And that tired red glow gets up, and stretches, and goes yellow. It goes white. \"Tull,\" says the old woman, very quietly. \"Get the blue.\"", "ph_kiln", 3 }, { "Apologise about the list", "It comes out as a cheep, with some smoke. The lad looks at what's left of the paper. He starts to laugh. \"It's all right,\" he says. \"It was only the one page.\" He's got no eyebrows, you notice. He looks as if he hadn't laughed for a bit.", "ph_kiln", 4 }, { "Make for the window", "You've got wings; you've checked. It's not flying, so much as falling with interruptions. But the wind up here comes from the top of the mountain, and there's something on it. It smells like you do.", "ph_nest", 0 } },
	wait = { "Go back to sleep among the teapots", "It's been a long day. \"It wants its mother,\" says the old woman. \"Put it in with the hens.\"", "ph_p_hens" },
	will = { "Hop into", "Stand up", "Your legs are like two bits of wet string. You look at them. You were a person once, and had a bus pass, and you're not going to be introduced to anybody lying down. You get one foot flat, and you get the other one flat, and you stand there among the teapots, steaming." } },
{ "ph_kiln", "The Old Blue", "kiln_hill_town", [[It comes out on the third morning, and nobody says a word.

It's a bowl, that's all. Master Oda's got it in both hands. It's blue. It's the blue you get at the top of the sky about a quarter of an hour after you ought to have gone in. She turns it round in the light. There's a tear going down beside her nose, and it stops at the clay, and goes round.

"That's what she used to tell us about," says Master Oda. "I thought that she'd made it up."

You've been sitting in number three like a bath. You're black all over, and very pleased. By the end of that week there are four chimneys going. By the end of the month there are eleven. There's bread. People have come home. They touch the wall of the kiln as they go by, where you are, just with one finger.

And a carriage has come up the hill with glass sides to it, and there's nobody in it but a cushion.]],
	{ { "Go and see who it's for", "There's a person standing next to it in a long grey coat, with beautiful gloves. They're looking at the smoke, and they're counting. \"Ah,\" they say, when they see you. \"There you are. I've got a place all ready.\"", "ph_vane", 0 }, { "Stay in the kiln, and give them everything you've got", "Fifteen chimneys. Twenty. You could do forty! You don't stop to eat. You've begun to go white at the edges, and there's a singing in your ears, and nobody's noticed that the shed's too hot to touch.", "ph_fire", 2 }, { "Ask what became of the last one", "Master Oda puts the bowl down. \"It went up the mountain,\" she says. \"One autumn. It looked tired. There's a nest, people say. Nobody goes. It didn't seem polite.\"", "ph_nest", 2, { insight = 3 } } },
	wait = { "Get out before anyone wants anything else", "It's lovely, but it's a lot. There's a henhouse behind the wood stack, and it's dim in there, and nobody's counting.", "ph_p_hens" },
	will = { "Go and see", "Burn at exactly this, and no hotter", "There's a kind of a hill inside you, and it all wants to run down it. You put your heels in. This much, you say, and you hold it there, for a day and a night, like somebody carrying a full cup up a stair. The next bowl's got a skin on it like still water." } },
{ "ph_nest", "The Nest on Cold Lamp", "cold_lamp_peak", [[You walk most of it. You can fly for as long as you can hold your breath.

The nest's right on top. It's made of iron and cinnamon bark, and it's as wide as a room, and there's snow in it. In the middle there's a jar with a lid on.

"You're late," says the jar.

You look in. It's ash. It's grey, and very fine, and it's got a voice like a page being turned over.

"I was you," says the ash. "Before. Mind your feet, that's my tail." You move your feet. "I kept a bit back, to tell you. Somebody kept a bit back for me. It isn't dying, that's the first thing. People make such a face. It's more like when you put your coat on, and it's inside out, and you have to take it off and start again. You go all the way up, and you're a very fine sight, and then you're a bun on a shelf. You don't get to keep much."

There's a bit of a silence. The wind goes over the top of the jar, and it hoots.

"I'd have liked to have kept more," it says.]],
	{ { "Ask it what it wishes it'd kept", "\"Names,\" says the ash, at once. \"I warmed that hill for three hundred years, and I can't tell you what one of them was called.\" It thinks. \"There was a lad with no eyebrows,\" it says. \"There always is.\"", "ph_moult", 4, { insight = 5 } }, { "Carry it down with you", "It's not heavy. It complains about the view all the way. When you get to the bottom there's frost on the road, and it's only September, and every chimney on Kiln Hill's gone out.", "ph_winter", 5 }, { "\"How do I get to keep it all?\"", "The wind stops. \"Ah,\" says the ash. \"Well. There's a way. You don't ever let go of any. You get in somewhere that hasn't got a draught, and you stay there.\" It sounds sorry that it said it. \"There's a person with a coat who comes and asks,\" it says.", "ph_vane", -4 } },
	wait = { "Sit in the nest and look at the view", "There's a great deal of it. You put your head under your wing. When you wake up it's spring, and you've gone brown, and a woman with a basket's saying that she wondered where that hen had got to.", "ph_p_hens" },
	will = { "Ask it", "Remember something of its for it", "You can't, of course. It isn't yours. You shut your eyes and go looking all the same, down past the bun, and down past the egg, where it's dark. And there's a hand there, with clay on it, a long time ago. \"Hello, Marrow,\" someone's saying. You tell the ash. It doesn't say anything for ages. \"That's what they called me,\" it says." } },
{ "ph_vane", "Somebody With Beautiful Gloves", "kiln_hill_town", [[Their name's Vane. They never raise their voice.

"I keep the last of things," says Vane. They've been given the good chair. The whole of Kiln Hill's standing round the walls. "There's a house. It's warm, and it's quite safe. I have the last white peacock, and the last of the talking pears. Do you know how many Ember Birds have been caught out in the rain? I do. I've got the dates."

They put a box on the table, and open it. It's full of spirit stones. You hear forty people breathe in.

"It'll go out," Vane says to you. They're not being unkind. That's the awful part; they've got tears in their eyes. "You will. You'll burn right up for these people, and be ash by the spring, and they'll be sorry, and they'll be cold. With me you'd never have to. I'd keep you exactly as you are."

Nobody's looking at you. Then Tull does. He's gone white. "We could mend the roofs," somebody mutters, at the back. "We could mend all of the roofs."]],
	{ { "Go with them, so that the hill can have the box", "It goes very quiet. Master Oda says, \"No,\" and nobody hears. You hop on to the cushion. The glass shuts with a click like a good purse. Tull runs behind the carriage as far as the bridge.", "ph_house", 5 }, { "\"I'd like to be asked what I want.\"", "It's only a small voice, with some smoke in it. Vane shuts the box. \"What do you want?\" says Master Oda, before anybody else can. And you find that you've got to go out and stand on the hill in the cold for a bit, and think.", "ph_moult", 3, { insight = 3 } }, { "\"Exactly as I am? For ever?\"", "\"For ever,\" says Vane. They've taken off one of the gloves. They hold out their hand, and it's shaking. You think of being a bun on a shelf. You think of not knowing anybody's name. You step up on to the wrist.", "ph_end_gold", -8 } },
	will = { "\"I'd like", "Look at the box until it's only a box", "It's a lot of money. You can feel it pulling at every person in that room, like a drain. You don't look at Vane. You look at the box. You look at it so steadily that they all begin to look at it as well, one after another; and it's a wooden one, and it's not very big." } },
{ "ph_house", "The House of the Last Things", "feather_house_town", [[It's the kindest prison that you've ever seen.

There's a glass room for each of you. There are labels, in lovely writing. The white peacock's got a mirror. The talking pears are on a small tree under a lamp, and they talk about what the weather's like, and it's always the same, and they always agree. Everything's dusted. Vane comes round every evening with a candle, and stops at each of the doors, and says goodnight to it by its name.

It's been a while. You're not sure how long. You haven't grown, and you've not burned down. There isn't any draught.

"One gets used to it," says something in the next room. It's a unicorn, quite a small one, going grey about the nose. "There was a hill that I used to go to, when it was wet. I can't recall why I'd want to go somewhere wet." It leans its head on the glass. "Your light's gone a funny colour," it says. "It was orange when you came. It's more of a yellow, now. It's what you'd call a paint."]],
	{ { "Get hot enough to crack the glass", "You breathe in, and don't let any of it out. It goes white, it goes ping, and there's a hole. The air that comes through it's cold, and it's got rain in it. All along the corridor there's something getting to its feet.", "ph_open", 3 }, { "Wait for Vane, and ask them to stop outside for a minute", "They do. They sit down on the floor, in the good coat. \"I had a dog,\" says Vane, after a time, to the candle. \"I was seven. I thought, never again.\" It's nearly morning before they've finished. When they get up they've forgotten to lock the door.", "ph_open", 8, { insight = 3 } }, { "Get used to it", "It's true, one does. Somebody comes to paint your portrait. You're on the cover of the guide. When you try to think of a lad with no eyebrows, what you get's a label, and there isn't anything written on it.", "ph_end_gold", -5 } },
	will = { "Wait for", "Go back to being orange", "You'd thought it was the lamp. It's you. You go down into yourself, and it's all been tidied. You pull a drawer out, and tip it over. There's a burnt list in it, and a bucket, and the smell of a Sunday. And the light comes up the walls, and it isn't like paint at all." } },
{ "ph_open", "Opening the Windows", "feather_house_town", [[None of them wants to go first.

There are all the doors, standing open, and there's a wind blowing right through the House of the Last Things that hasn't been allowed in for thirty years. It's turning over the labels. The peacock's got one foot out. He looks at the mirror, and looks at the garden, and there's such a lot of garden.

Vane's sitting on the stairs with the candle. It's gone out. "They'll be rained on," says Vane. "Something will eat the pears."

"Yes," says one of the pears.

"I expect that it will," says another one, and it sounds quite excited. "I wonder what!"

It's the first time that they've ever not agreed.

You're standing on the banister. You've got rather large, and you hadn't noticed: your tail goes nearly to the floor. They're all looking up at you, everything there's only one of. You're the only person that they know who's done it before: gone out, you mean, and come back in.]],
	{ { "Go out first, and stand in the rain", "It hisses. It's horrible! You hop up and down in it, going \"ow\", and there's steam coming off you like a laundry; and you look back, and there's a small grey unicorn standing on the step with its face turned up. \"Oh,\" it's saying. \"This is why.\"", "ph_moult", 7 }, { "Ask Vane to come too", "\"I haven't got a coat for it,\" they say. They're wearing one. You wait. By and by they take off the gloves, finger by finger, and leave them on the stair. Their hands are quite ordinary. They're cold. You lend them a wing.", "ph_winter", 9 }, { "Leave them to it, and take the road", "You've opened the door. You can't do their walking for them. You go up over the roof in one long red line, and the last thing you hear's the peacock, screaming like a gate, for joy.", CROSS, 2 } },
	will = { "Go out first", "Be the fire that they're not afraid of", "They've only ever seen you behind glass. You come down the stairs. You take everything that's in you that jumps and spits, and you ask it to sit; and it's a big, slow, kitchen sort of a warmth that goes out ahead of you along the floor. One by one they come and stand in it, and it's no distance after that to the door." } },
{ "ph_fire", "Nobody Told It to Stop", "kiln_hill_town", [[It was only going to be the glaze shed.

You can't remember it, very well. You'd been so hot, and it'd felt so much like being good at something. Then somebody'd shouted, "That's enough!" And it wasn't enough; there was so much more! And the roof went up like a hat.

Now it's morning. They've stopped passing the buckets. There's a black place on Kiln Hill where there used to be nine houses, and it's steaming, and people are walking about in it and picking things up and looking at them. Everyone's been counted. They're all here. They've counted twice.

Tull's sitting on a wall with his arm in a wet towel. He'll have the use of it. He'd gone in for the blue bowl, and he'd got it out; and he's holding it in his lap, and there's a crack in it from the top to the bottom.

You're under a cart. You're not much bigger than you were when you hatched. You're trying as hard as you can to be cold.]],
	{ { "Come out from under the cart", "It's about twelve steps. They all watch you do it. You get to where Tull is, and stand there, and you can't think of a word. He looks at you. He moves over on the wall. \"She's going to make me teach you,\" he says. \"Properly. I hope you know what you've done.\"", "ph_winter", 6 }, { "Help to build it up again, and don't go near the kilns", "You carry nails. You can manage one at a time. For a whole month you don't light so much as a candle; and one evening they've got the last roof on, and somebody says, \"It's perishing in here,\" and they all look round, rather shyly, at you.", "ph_moult", 5, { body = 1 } }, { "Go, before you do it again", "You leave by night. You go where there isn't anything to catch: over the wet moors, and along the stony roads. They'd put out a lamp for you. You saw it from the hill. You thought that it was somebody looking for you, to shout.", OUT, -1 } },
	will = { "Come out", "Hold yourself in the middle of your own hand", "It wants to be big again. It says that it's sorry, and it wants to show you how sorry it is, and it's got its foot in the door. You don't shout at it. You close round it, and hold it, until it's stopped shaking. It's only small, really. Nobody'd ever told it that it was allowed to be." } },
{ "ph_winter", "The Long Frost", "kiln_hill_town", [[It's the kind of cold that's got a sound. It creaks.

The river's gone solid, and the birds have come down off the roofs and walked in at the doors. They're all in number three, the whole of Kiln Hill, a hundred and six people and the donkeys. It's the biggest kiln. They've bricked up the arch, and left a hole to look out of. They've burned the carts. They've burned the shelves. Last night it was the benches; and nobody's burned a pot, although a pot wouldn't have burned; somebody asked.

You're in the middle. You've been in the middle for nine days. They sit round you in rings, with the little ones at the front, and they change over every hour, so that everybody gets a turn.

"There's a month of it yet," says Master Oda. She's got her feet in a donkey. She's looking at you through both pairs of spectacles, and then she isn't. "You've gone very thin," she says.

You had thought that nobody could tell. You can see the bricks through your wing.]],
	{ { "Go on until it's spring", "You don't make anything of it. You just don't stop. You learn them all by name, going round the ring, so as to have something to do; all one hundred and six, and the donkeys. There's a morning when somebody says, \"Listen,\" and it's dripping.", "ph_moult", 10 }, { "Ask them all to breathe with you", "It's how a kiln works, Tull told you. It isn't the fire. So they breathe in, a hundred and six of them, and they wait, and they let out less. And after an hour the bricks have got hold of it. You can sit back. You can sit right back. It's them that's warm. You've just got time to be glad of it before you go out, like a candle does, and start again.", "ph_end_kiln", 8, { insight = 3 } }, { "Fly south, and bring back something to burn", "You go up through the hole like a spark. You're gone for two days. There's a timber town, and a man who's never seen a phoenix, and he sends forty carts. By the time you've led them back up the hill you're no bigger than a match.", "ph_end_brown", 9 } },
	will = { "Ask them all", "Tell the cold that it can't come in", "It's right up against the bricks. It's not wicked. It's only very big, and it's got nowhere else to be. You go to the hole and look it in the face, and say no. You go on saying it. In the morning there's frost on everything on that hill, as thick as a mattress, apart from one round, bare, dripping place with a hundred and six people in it." } },
{ "ph_moult", "The Warm Days Before", "cold_lamp_peak", [[You know what it is. The ash told you.

Everything's got rather bright. Your feathers have come in at last, the long ones, and they're every colour that there is between a peach and a poppy. When you go over a field the corn turns round to look. You can feel it in your bones, like when you've got a present for someone and can't keep your face straight. It won't be long. It might be a week.

You've come up here to think. You can see it all: the hill, and its chimneys, and there's the glass roof of a house a long way off. North of that there's a white stone standing on its end. It's humming. You find that you're humming along.

You've got a very great deal of fire, and it's got to go somewhere. That's all that it comes to. It'll go, whatever you do. You just get to say where.

"I did mine up here, by myself," says the ash in the jar. "With a view. I thought that it'd be more dignified." The wind hoots. "I don't recommend it," it says.]],
	{ { "Put it into the kilns, all forty", "You go down the hill with your tail out behind you like a bride's. They've all come out to see. You go in at the door of number one, and out at the back; and in at number two. By the time you get to forty you're walking, and you're a small damp orange thing like a bun, and behind you there's a noise like a great many cats.", "ph_end_kiln", 9 }, { "Give it away, a bit at a time, to whoever's cold", "It takes you all that winter. It's a stove here, and it's a pair of feet there. There's an old man who only wanted to see his wife's picture by a good light. You keep looking to see how much there is left; and one day you look, and it's fine, there isn't any.", "ph_end_brown", 11 }, { "Take it north, to the humming", "You can't think of a colder place, or of anything that wants waking up so gently. You start before it's light. You can feel it going, a feather here and a feather there, all along the road, and you're glad of the company.", CROSS, 3 } },
	will = { "Give it away", "Keep hold of the names", "It takes everything. That's how it goes. You've been told. You go down through the light, one last time, with your arms full. Master Oda. Tull. The peacock. You say them over and over, and it burns off all the rest of you, and you don't let go of one." } },
{ "ph_p_hens", "Duchess, Pepper, Mrs. Tibbs and You", "kiln_hill_town", [[There are eleven hens, and they've got a system.

Duchess goes first. She's got a bad eye, and she's very fair. There's a place on the perch for you between Mrs. Tibbs and the wall. If you keep your feathers flat there's no light to speak of; it's only as if somebody'd left a stove door open. The others like it. They've been laying all winter. Nobody on the hill's got any idea why.

You scratch when they scratch. You run when they run. You've found out that there's a lot to be said for corn. You've got quite round.

You can hear them through the wall, sometimes, at the kilns. There used to be four of them that'd smoke, and then there were two. The lad comes to do the eggs. He's stopped whistling.

This morning he's sitting on the bucket, and he's got his face in his hands. "She's let the last one go out," says Tull. He's telling Duchess. He tells her most things. "She said that there wasn't any point." Duchess looks at him with her good eye. Then she turns herself round, all the way, and looks at you.]],
	{ { "Get down off the perch", "It's a very long way, for a round bird. You walk past them all. Mrs. Tibbs moves her feet. You go out of the little door, and across the yard, and you stop keeping your feathers flat; and behind you Tull's kicked over the bucket.", "ph_kiln", 6 }, { "Go where the wind's been coming from", "You're over the wall before you've thought. You'd forgotten that you could. There's a mountain. There's always been a mountain, and you'd kept your back to it.", "ph_nest", 2 } },
	wait = { "Look at your corn", "Duchess goes on looking. Then she shuts her eye. She doesn't ever put you off the perch. She doesn't ever look round at you again, either.", "ph_end_hen" },
	will = { "Get down", "Stop keeping your feathers flat", "You've done it for so long that they've stuck. You start with one, at the back, where nobody'll see. It comes up like a match. Then there's another. And all those hens turn round on the perch with their beaks open, and it's as bright as noon in there, and every last one of them's got a shadow." } },
},
ends = {
ph_end_kiln = { "The Kiln That Never Went Cold", "kiln_hill_town", text = [[They've got a sign up, at the bottom of the hill. It says MIND THE BIRD.

You do get under people's feet. You're about as big as a bun again. You can't fly, and you can't sing, and you've set fire to a visiting bishop. They only say, "It's its first year." There's a basket for you by the door of number three, and there's another by the door of number nineteen, and so on. There's forty of them. You've got a round.

It's all going. You can see it from the river, all of those chimneys, and at night it's like a town that's got its own sunset. They say that you could stop feeding them for a week and they'd not notice. They've got it in the brick.

{m}

There's a blue plate in every house from here to the sea. They're a bit proud of the crack. It started by accident; there was a bowl; and now the good ones have all got it, one gold line from the top to the bottom. People ask for it.

{a}

You don't remember a thing about it, of course. You weren't there. That was another bird, a big one, with a tail.

But there's a lad who does the lists. He's not a lad; he's got white hair, and he hasn't any eyebrows, and he's in charge. And this evening he's come and sat down in the mouth of the kiln, with his chin on his knees. He's looking at you sideways. He's looked at you like that before.

"I don't suppose," he says. He scratches his ear. "No. You wouldn't."

You're only a week old. You can't stand up very well. You open your mouth, and a small, neat flame comes out, and it's got a word in it.

"Tull," you say.]],
	m = { { "ph_nest_1", "There's a jar over the door. It's got a lid. Somebody wrote names on it, a good many, very small, all the way round, and they've left a space." }, { "v:ph_winter", "Whoever was a child that winter still sits in the same place, when they come in to get warm. They don't talk about it. They leave a gap in the middle." }, { "ph_open_2", "There's a person called Vane who does the garden. They're no good at it. They let everything get rained on, and they stand there and get rained on too, looking amazed." } },
	x = { "Do it again", "\"Tull,\" you say. He's laughing, and it's running down his face. \"Master Oda,\" you say. \"Mrs. Tibbs.\" You've got such a lot of them to get through." }, y = { "Burn his list", "It goes up beautifully. He watches it. \"That's you, all right,\" he says." },
	wake = "It takes you a good many years to get your tail. You're in no hurry. But the cups have never stopped ringing, up on the shelves, on that one note; and there's an autumn when it's got so loud that they've had to put felt between them. \"Go on, then,\" says Tull. He's very old. \"See what it wants. You know the way back.\"" },
ph_end_gold = { "The Gold Room", "feather_house_town", text = [[THE EMBER BIRD, it says on the label. THE ONLY ONE. PLEASE DO NOT TAP.

They come on Sundays. They bring their children. You sit on the gold branch, with your best side to the glass, and they all go "ah", like a wave going up a beach. You're magnificent. You've got every feather that you ever had. There isn't a mark on you.

There's a book you can buy about you. You've seen it, open on somebody's arm. It's got a very good picture of a hill, with chimneys. You'd looked at that for quite some time. It had seemed to you that you'd left something there.

{m}

You're not unhappy. You'd know. There's a sort of bell that Vane rings when it's time to shut, and there's a cloth that goes over the lamp. Vane's an old, old person now, all coat. They still stop at every door. They stop at yours the longest.

{a}

"You haven't changed," says Vane tonight. They say it every night, and it always makes them smile.

This time they don't. They've put their hand on the glass. They've got very thin, and you can nearly see the candle through it. "I'd thought that it would be enough," they say. "If there was one thing that didn't." They look at you for a bit longer. "I can't remember," says Vane, "what you sounded like."

You open your beak, to show them.

You've been so very careful. There hasn't been a draught for such a long time. You go down to where it's always been, the bun, and the list, and the small neat flame; and you can hear yourself in there, going from room to room, and looking.]],
	m = { { "ph_vane_3", "You'd stepped up on to the wrist on your own two feet. You like to be fair about that. Nobody made you." }, { "v:ph_house", "The unicorn's in the next room. You'd used to talk. It leans on the glass on its side, and you lean on yours, and it's the same as talking, only shorter." } },
	x = { "Go on looking", "You look in every room. You look under the gold. It's in the very last place, at the back, about as big as a plum, and when you breathe on it, it hurts." }, y = { "Tap on the glass", "You've never done it from this side. Vane jumps. You do it again: tick, tick. You'd know that sound anywhere. It's what you do when you want to get out of an egg." },
	wake = "It isn't quick. It takes thirty years to get out of a room like that, even when the door's been open for most of them. But there's a night with a note in it, low, from the north, that sets every pane in the house buzzing; and one after another, all down the corridor, very politely, they crack." },
ph_end_hen = { "The Best Hen on Kiln Hill", "kiln_hill_town", text = [[You had a ribbon, once. It was at the harvest fair. It said FIRST, on it, and it was for legs.

You're nineteen years old, and that's no age for a hen. Nobody's mentioned it. There've been a good many Duchesses since. You've trained up the last four. There's a system; it takes some explaining, and you explain it. You get the place by the wall. You've earned that.

It's very quiet up here now. There was a noise that the hill used to make in the evenings, a sort of roar, a long way in, like a sleeping animal. You'd got so used to it that it was a week before you noticed that it'd stopped. There's grass growing out of number three. You had a dust-bath there, only last Tuesday, in the sun.

{m}

The lad went to be a carter. He came to say goodbye. He'd picked you up, and held you against his coat, and he'd said, "You're always so warm." He'd stood there. He'd had the oddest look on his face. He'd looked at you, and he'd looked at the cold chimneys, and he'd opened his mouth.

You'd looked at your corn.

{a}

It's snowing. It's come early. They've all bunched up along the perch, with their feathers out, and you're at the end, and it's as if someone's left a stove door open. There's a chick got in under your wing. She's new. She hasn't learned yet what one doesn't ask.

"Why're you on fire?" she says.

You can hear them all listening. It's gone so quiet. The snow's coming down on Kiln Hill, on the forty chimneys, one flake after another, and none of it's melting.

"It's nothing," you say. "It's only a bit."]],
	m = { { "v:ph_p_hens", "Mrs. Tibbs knew. She never said. On the last night she'd moved over, so as to be right up against you, and she'd said, into your neck, that she'd always thought it was a shame." } },
	x = { "\"It's rather a lot, actually,\" you say", "It's out before you can stop it. \"Can I see?\" says the chick. And you've never in nineteen years been asked." }, y = { "Tell her to go to sleep", "She does, quite soon. You don't. You lie awake, and look at the wall; and there's a light on it, and it's moving, and it's you." },
	wake = "You get down off the perch at some point in the small hours. You tell yourself that you only want to stretch your legs. They were very good legs. The snow goes hiss, wherever you put them; and when you look back there's a line of round green places, going right across the yard and out at the gate." },
ph_end_brown = { "An Ordinary Brown Bird", "road", text = [[There's a brown bird that lives in the hedge by the turning for Kiln Hill, and nobody'd look at it twice.

It's you. You've got a rather nice speckle, underneath. You can fly as well as anybody, and that's a good deal better than you could when it was all tail. You eat what there is. You've been wet, and you've been cold, and there was a very bad morning with a cat. You've never had so much to do.

You hadn't known that you could be done with it. The ash never said. It's possible that nobody's tried. You'd thought that when the last of it went there'd be a dark, and a shelf, and a crack of light; and instead there was only a wet Wednesday, with you in it, feeling a bit light.

{m}

People go by. You know most of them. There's a woman who hums, and she had a stove off you. There's a man who's got a picture in his coat. When it's a hard winter they all say the same thing, along this road: they say that they don't know why it is, but it never seems to get into the house.

{a}

There's a child sitting on the milestone this evening. She's waiting for somebody, and they're late, and it's getting dark. She's trying not to be frightened. She's got her hands up her sleeves.

You look inside. You know what you'll find, and there's nothing there. You gave it all away. There's some berry.

You go and sit on the milestone, all the same, up against her sleeve. You put out your feathers. It isn't much. You're an ounce and a half, and you're just as warm as a brown bird is.

She doesn't move, so as not to scare you. After a bit you hear her let out her breath.

"Hello," she whispers. "You're nice and warm."]],
	m = { { "v:ph_winter", "A hundred and six people came out of a kiln one spring, blinking. You were on the roof. You counted them. No one looked up, and it was the proudest that you've ever been in your life." }, { "ph_moult_2", "The old man had cried when he saw her face by a good light. He'd said that he'd got the nose wrong, all this time. He'd said that he was so glad to know." } },
	x = { "Stay till they come for her", "It's her grandfather, with a lantern, running. He's got no eyebrows. \"I'm so sorry,\" he's calling, \"I'm so sorry, the donkey.\" You get up into the hedge. He holds up the light, and looks at the hedge, and he goes on looking." }, y = { "Sing her the one from the supermarket", "It's all you've ever known all the way through. She laughs. In the north, a very long way off, there's something that's been holding one low note for a thousand years, and just for a moment it goes up at the end." },
	wake = "You'd have been quite happy with the hedge. But you wake one spring with an itch at the end of a wing, and there's one feather come in wrong. It's red. \"Oh, no,\" you say. \"Oh, honestly.\" And you find that you're looking north, and that you're not cross at all." },
} }
return K
