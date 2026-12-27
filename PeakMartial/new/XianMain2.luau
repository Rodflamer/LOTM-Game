-- XianMain2 (v28 part 89): words for XianMains. The pig that would be a dragon, told to its end, and new chapters for Acts 21, 26 and 30. The shape is explained at the top of XianMain1.
local M = {}
M.arc = { mn_pg = "The Pig That Would Be a Dragon" }          -- a side story: it goes back to your own road when it's over

M.ch = {
{ "mn_pg_1", "The Office of Ascents", "village", [[It backs up. It puts its ears flat. It comes down that bank like a barrel down a stair, and it jumps.

It's a good jump, for a pig. It gets about as high as your hat.

You fish it out. It isn't discouraged. It shakes itself all over you, and it backs up again; and somebody coughs.

There's a table, under a tree. You'd taken it for a picnic. There's a man at it in a damp black coat. He's got long whiskers, and there's a little brass plate in front of him that says OFFICE OF ASCENTS, and underneath, MR LOACH.

"Name?" says Mr Loach.

You look at the pig. The pig looks at you. You say that it hasn't got one.

He writes that down. "Kind of fish?"

"It's a pig," you say.

He puts down the pen. He's quite nice about it. He turns the book round, so that you can see. It goes back a very long way. There's a column for the name, and a column for the weight, and a column that says REACHED TOP, and that one's mostly empty. "It says 'fish', you see," says Mr Loach. "Right along here. It doesn't say 'fish only'. I'll grant you that. I don't think that it ever came up."

There's a silver flash, behind him, and a splash. That's a carp. It got about a third of the way.

"I'd need a letter," says Mr Loach. He's looking at that one gold scale. You can see that it's worrying him. "If somebody who'd been up were to write and say that they'd no objection. I couldn't say no to that. But there's only been the one in my time. And she doesn't care for visitors."

The pig's sat down in front of the table. It's got its chin on the edge. It's reading the book.]],
	{ { "Ask where she lives", "\"In a reservoir,\" says Mr Loach. He says it very low, as you'd say that somebody was in prison. He draws you a map on the back of a form.", "mn_pg_2", 3, { insight = 2 } },
	{ "Put down a name for the pig", "You've got to put something. You look at it, with weed on its ear, glaring at a waterfall. \"General,\" you say. The pig gives a grunt. It's had worse.", "mn_pg_2", 4, { insight = 2 } },
	{ "Ask what a stamp would cost, just between the two of you", "He goes pink right down his whiskers. He shuts the book. \"I've had this table for sixty-one years,\" says Mr Loach. He draws you the map, in the end; but he doesn't look at you while he's doing it.", "mn_pg_2", -4, { stones = 0.5 } } } },

{ "mn_pg_2", "Two for Supper", "village", [["We don't do pigs," says the woman at the inn.

"It's house-trained."

"I don't mean that we don't let them in," she says. "I mean that it's off. We had it Tuesday."

You feel the pig go stiff against your leg.

So you're in the barn. It's raining. It's nine days to that reservoir, and this is the second. You've learned some things about it. It won't walk behind. It knows left from right. It doesn't care for songs. If you're lost, it goes and sits at the crossroads with its back to you till you've got it sorted out.

There's another pig in here. There's a whole row of them, on the other side of a gate. They're nice, ordinary pink ones. They come up to have a look, all together, breathing.

Yours goes over. It puts its nose through the bars. You can feel its Qi, humming away like a kettle; and you see it stop. It's trying to think of something to say. It's got opinions about the Emperor. It's got a sense of destiny. And they've got a turnip.

One of them gives it a shove, in a friendly way, and goes back to the turnip.

It stands there for a long time. You pretend to be asleep. When it comes back it doesn't lie down on its own side. It turns round three times, and it lies down on your feet, with a great thump; and it lets out a breath that goes on and on.

There's a chalk mark on that gate. It's got a day of the week on it. It's Friday.

You'd hoped that it couldn't read.]],
	{ { "Open the gate", "It isn't locked. They take a good deal of persuading. In the end it's yours that does it; it says something, once, very sharp; and off they all go into the rain, in a line, like recruits. You leave what money you've got on the bar. It isn't enough.", "mn_pg_3", 4, { stones = -0.5 } },
	{ "Buy the one that shoved it", "She thinks that you're a fool, and she says what it costs. You turn it loose in a beech wood in the morning. It doesn't thank you. Yours watches it go, right out of sight.", "mn_pg_3", 5, { insight = 2 } },
	{ "Tell it that it isn't one of them any more", "It opens one eye, down there on your feet. It looks at you for quite some time. You'd meant it to be a comfort.", "mn_pg_3", -3, { insight = 2 } } } },

{ "mn_pg_3", "The Last Fellow", "forest", [["You've got my pig," says a man in the road.

He's got a silk hat on, and he's missing the seat of his trousers. It's been patched, with a different cloth.

"He ate you," you say. The farmer had been quite clear about it.

"He ate my *trousers*," says the man. He's very bitter. "I had to stop a year with my aunt. My name is Pell. I'm an alchemist. I'd got a theory." He hasn't taken his eyes off that golden scale. "It's the only one there's ever been, do you see that? They're all after dragons. They go up mountains, and get themselves killed. And I thought, why not grow one? You take something that'll eat anything. You feed it the lot. You keep it up for four years; and there'd be a core in there, by the end of it, the size of a cabbage."

He's talking to you. He isn't talking to the pig. It doesn't seem to have struck him that you could.

"I wouldn't hurt him," says Pell. "It's quite quick. I'd go halves."

You think about it. That's only human; you think about half a cabbage. And then you feel something. It's warm, and it's heavy, and it's leaning on the back of your knee. It isn't growling. It's trembling, all over, very fast, and it's looking straight in front of it, like somebody on parade who's hoping that nobody'll notice.

It's known who he was since the bend in the road. You'd thought that it had slowed down because of a thistle.]],
	{ { "Tell him that the pig's name is General", "\"What's that got to do with it?\" says Pell. You say that you thought they ought to be introduced. He laughs; and he looks down; and he stops, because it's looking back.", "mn_pg_4", 5, { insight = 3 } },
	{ "Tell him to get out of the road", "He gets out of it. He's a reasonable man. He calls after you that he's got the recipe written down, and that he's in no hurry, and that you'll run out of pills before he does.", "mn_pg_4", 3, { qi = 0.1 } },
	{ "Ask how much half would come to", "He tells you. It's a great deal. You say that you'll think it over; and you walk on. The pig walks behind you, for the first time since you bought it. You don't like it at all.", "mn_pg_4", -7, { stones = 1 } } } },

{ "mn_pg_4", "What a Pill Costs", "forest", [[You run out on the sixth day.

You'd had a bag of them. You'd thought that it was a lot of pills. But it eats eleven at a go, and it's not been getting any smaller; and you turn the bag inside out, and there's some fluff.

It's fine for a day. It eats the fluff.

Then it gets thirsty. Then it gets cold. You put your coat on it, and it lies there with the sleeves hanging down, and its teeth are knocking. It can't stand to be touched. It can't stand not to be. That hum that it's always had is going up and down like a bad wheel. In the night it gets up and walks round and round a tree till it's worn a ditch.

You did that. You'd like to say that it was Pell. But he only started it; you'd been told. There was a man who'd leaned on a fence and said it to you very seriously, and you'd thought that it'd be funny.

There's a village down there, with a shop. There'd be pills. You've got a good knife that you could sell. It'd be right as rain by dinner-time.

The pig's watching you. It knows what you're thinking about. Its eyes have gone right back in its head. It'd do anything for one. It'd do sums. It'd sit up and beg.

And it isn't begging. You see that after a bit. It's got its teeth in the root of the tree, and it's holding on.]],
	{ { "Hold on to it, till it's over", "It's three nights. You talk the whole time. You tell it about where you come from, and trains. On the fourth morning it's asleep, and it's snoring, and there's nothing humming at all. It's just a pig. It's thinner. It opens an eye, and wants to know where breakfast is.", "mn_pg_5", 7, { insight = 5 } },
	{ "Go and get a few, and make them smaller each day", "You sell the knife. You cut them up with a borrowed one, a half, and then a quarter. It takes a fortnight. It counts them, every time. But it never asks for the other half.", "mn_pg_5", 4, { stones = -0.5, insight = 2 } },
	{ "Buy a whole new bag", "It's right as rain by dinner-time. It eats eleven. It doesn't look at you while it's doing it; and that root's still got the marks in it when you go by.", "mn_pg_5", -5, { qi = 0.2 } } } },

{ "mn_pg_5", "She'd Rather Not", "wilds", [[It's a very plain reservoir. There's a wall, and there's a shed, and there's a sign about swimming.

You shout. Nothing happens. You go on shouting for the best part of an hour. Then all the water in it stands up.

She's white. She goes up and up. She's got a head like a church, and whiskers on her as long as a street, and there's a duck going round and round in the wet behind her ear. She looks down at you with an eye that you could've walked into.

"If it's about the drains," says the dragon, "I've told them."

You say that it isn't about the drains.

She has a look at the pig. She puts her head right down, till her chin's on the wall, so as to see. It takes some time for the rest of her to stop arriving. And the pig stands there, no higher than her nostril, with its feet apart, and glares.

"Oh, dear," she says. "Oh, you poor love. Who's told you that it's nice?"

She was a carp. She'd been a carp in a big pool, with four hundred others, and she'd had a sister. "I was the one who could jump," says the dragon. "They all came to watch. They were so proud of me. I got to the top, and it all went gold; and I looked down, to see if they'd seen. And they'd gone. They were under the stones. They'd seen a great big thing, with teeth.

"I used to go and look over the edge at them. I'd make myself small. But the water'd go dark, you see. They'd all go down to the bottom, and wait till I'd finished. She'd have been in there somewhere." The duck's going round. "You can't un-jump," she says. "I did look into it."

She breathes out. It smells of rain.

"What do you want it *for*, love?" says the dragon.

You wait to hear, too. You've never thought to ask.]],
	{ { "Tell her about the barn, and the turnip", "She listens. She doesn't say anything. A tear comes down, and it fills the shed. \"Yes,\" says the dragon. \"That's just how it is. And you haven't even had the jump yet.\"", "mn_pg_6", 5, { insight = 4 } },
	{ "Tell her that it can speak for itself", "It can't, as a matter of fact. But it walks along that wall, and it leans its whole side against her chin, and stays there. Nobody's touched her for forty years. You go and look at the sign about swimming.", "mn_pg_6", 6, { insight = 4 } },
	{ "Ask if there's any treasure", "\"There's a bicycle,\" says the dragon. She doesn't know what it is, either. She thinks a bit less of you. So does the pig.", "mn_pg_6", -3, { stones = 1 } } } },

{ "mn_pg_6", "A Letter of No Objection", "wilds", [["I'll write it," says the dragon. "I don't think that I ought to, but I will."

You've got to hold the paper. She does it with the tip of one whisker, with her tongue out. It says: *I have no objection to this pig.* She looks at it for some time. Then she puts in, *He is very brave and I should not like him to be hurt.* Then she wants to cross that out, and you don't let her.

She's told it all that she knows about jumping. It isn't a lot. You've got to want to be somewhere else. "I was good at that," she says. "I never thought to look where."

It's had an effect on the pig. You can't tell what. It's been sitting on that wall since the morning, looking at the water. It hasn't tried to boss anyone. She's shown it how she sleeps, all wound round, with her nose in the shallow end, where there's a bit of warm; and it had gone and laid its own nose down, just by it, to see.

"You could stop here," says the dragon. She's trying to say it as if it didn't matter. "There's a shed."

It's a nice shed.

The pig gets up. It walks up to that enormous eye. They look at each other for about as long as it takes to say a grace. And then it turns round, and it goes along the wall, and down the steps, and on to the road; and it goes and sits at the crossroads, with its back to you.

"Well, that's that," says the dragon. She gives a sniff, and the level goes down by a foot. "He'll be back, I expect. When it's happened to him. They'll all go under the stones, and he'll think of me." She's holding out the letter. "Will you tell him that I'll leave the shallow end?"]],
	{ { "Ask her to come and watch", "\"Oh, I couldn't,\" she says. \"I'd only spoil it. There's my sister's children.\" She's thought of it, though. You can tell. There's a cloud follows you for three days that isn't going the same way as the others.", "mn_pg_7", 6, { insight = 3 } },
	{ "Promise that you'll tell him", "You tell him. He grunts. It's a different one, though. You haven't heard it before. You'd say that it was a pig putting something by.", "mn_pg_7", 3, { insight = 2 } },
	{ "Take the letter, and ask for a scale as well", "She gives you one. She doesn't ask what it's for. It's as big as a tray; and you find, when you try to sell it, that you can't say the words.", "mn_pg_7", -3, { stones = 1.5 } } } },

{ "mn_pg_7", "Practice", "village", [["I have no objection to this pig," reads Mr Loach. He reads it twice. He takes his spectacles off, and cleans them on his tie.

Then he finds a very small space, in between two carp, and writes it in.

It gets about. You'd have thought that people had something to do. There's a boy who comes to look on the first day; and on the second he's brought his gran, and she's brought a chair. By the end of that week the whole village is up there on the bank. It's the farmer's wife who thinks of the hay. They bring up a cartload. It practises off the hay, and then off the cart, and then off the hay on the cart.

It's as high as your chin, now. It's as high as the boy on your shoulders.

They've all got something to tell it. The blacksmith thinks that it's in the back legs. The schoolmaster's done a drawing. There's an old fellow who jumped a gate once in his youth. The pig hears every one of them out, and it tries it; and it goes up, with its ears streaming, and all of them go up on their toes; and down it comes. *Oh,* they all say. And then somebody goes in, and gives it a push up the bank.

It's a hundred feet. You all know that. No one's mentioned it.

It hasn't had a pill for a month. There's no hum. There's only that one gold scale, and it's got a bit loose. And you'd say that it had never been in such a good temper. It's stopped glaring at the waterfall. It looks round, after each go, before it's got the water out of its eyes; and what it's looking for is to see if they saw.

You think about four hundred carp.

"He'll never do it, will he?" says the boy. He's got his arms round its neck.]],
	{ { "\"No,\" you say. \"I don't think so.\"", "\"No,\" says the boy. He thinks about it. \"Can we do it again tomorrow, though?\" he says.", "mn_pg_8", 4, { insight = 4 } },
	{ "\"He might.\"", "You're looking at your boots when you say it. The boy looks at the pig. The pig looks at the two of you, and gets up, and goes and has another go.", "mn_pg_8", 2, { insight = 2 } },
	{ "Say that you're going to start charging for the seats", "You would have, too. But the gran's got hold of your ear. She says that it's their hay.", "mn_pg_8", -4, { stones = 0.8 } } } },

{ "mn_pg_8", "The Man With the Plug", "village", [[You wake up, and it's quiet.

You can't think what it is. You lie there. There's an owl. And then you've got it, and you're up, and you're running with one boot on. You can't hear the waterfall.

It's stopped. It's a black wet cliff, with a bit of a dribble down it. At the top, against the stars, there's somebody in a silk hat, with a lot of planks.

"I'd have come to the door," shouts Pell, "but you'd only have been rude!"

He's dammed it. He's quite proud of it. He'd been thinking, he tells you, while he was up there with the mallet. It wanted to be a dragon; and there wouldn't be a dragon without there was a gate; and there's no gate if there's no water. So there'd be no sense in its stopping here. "He'll be ever so low," says Pell. "He'll want his pills. I've got a bag."

He holds it up. It rattles.

You feel the pig's head go round. It can't help it.

But the pool's going down. There's a lot of mud, and it's moving. You'd never known that there were so many. They're lying on their sides, as close as spoons, with their mouths going. There are the great old ones with whiskers, and there are some no longer than your finger. That's everybody who ever jumped, and all of their families. They're flapping a little. They're looking up, all in the one direction, at a place where there isn't any gate.

Mr Loach has come out in his nightshirt. He's got the book in his arms. He's walked straight into the mud, up to the knee. "But these are all entered," he's saying. "These are all *entered*."]],
	{ { "Shout for the village", "You didn't need to. They're coming up the track in their coats, with every bucket that they've got.", "mn_pg_9", 5, { insight = 3 } },
	{ "Go up after Pell", "It's a hundred feet of wet rock. You're a third of the way when your boot goes; and you hang there, with a fish's view of it, and think, so that's what it's like. You climb down again. There isn't the time.", "mn_pg_9", 1, { qi = 0.15 } },
	{ "Offer him the pig, if he'll pull out the planks", "You say it. You can't believe that it was you. \"Done!\" shouts Pell. And the pig looks at you; and then it looks at the mud; and it gives a sort of a nod, and starts to walk. You've got to run to get in front of it. \"No,\" you say. \"No. No, I didn't mean it.\"", "mn_pg_9", -5, { insight = 2 } } } },

{ "mn_pg_9", "Buckets", "village", [[There's a stream over the other side of the hill, and it's still got water in it. But it's too far. You can see that they all know that. It's a mile, with a full bucket; and there are thousands.

"There's up," says the boy.

You all look at him.

"There's all that water, up there, behind his planks. There's a lake of it." He's pointing. "It's only that there's nobody ever goes that way. There's the goat path."

You hadn't known that there was a goat path. It goes up round the back, behind the brambles. It's quite steep. It comes out right at the top, next to a bush.

You turn round. You're going to say something about a line. And there's a pig going by.

It's got a bucket. It's got the handle in its teeth. It isn't running, as it'd spill. It's walking, fast, with its neck out, and its legs going like a clerk's; and in the bucket there's a big old carp, with whiskers, looking over the side.

It goes up through the brambles. You hear it, for a bit, breathing.

It's back in no time. It drops the bucket at Mr Loach's feet, empty, and it looks at him. He looks at it. He bends down, in his nightshirt, and he picks up two of the finger-long ones, in his hands; and he puts them in as if they were eggs.

"Two," says Mr Loach. His whiskers are trembling. He's got the pen out from somewhere. "Entered."

It's off. You get hold of a bucket, and you go after it.]],
	{ { "Carry till you drop", "You don't know how many it is. You go up, and there's a splash, and you come down. You pass the blacksmith, and the gran. You pass the pig, over and over; it's always going the other way, and it's never once put down its head.", "mn_pg_10", 7, { insight = 4, qi = 0.1 } },
	{ "Stand at the steep bit, and pass them up", "There's a place where you've got to use your hands. You get your back against a rock. Everybody who goes by puts a bucket in your arms; and you're the only one, that night, who sees all of their faces.", "mn_pg_10", 5, { insight = 5 } },
	{ "Keep a good fat one back, for after", "It's in your shirt. It's looking at you. You get as far as the bush, and you're quite alone, and nobody would know. You let it go. It hangs there in the water for a moment, before it's off, with its mouth open.", "mn_pg_10", -2, { insight = 3 } } } },

{ "mn_pg_10", "Half a Bag of Pills", "village", [[Pell hasn't stopped anybody. He's been sitting on his planks, with his hat on his knee. People have been climbing over him all night.

It's getting light. There are perhaps fifty left, down there. They're the small ones, that nobody could see till now. The rest of you have had it. The blacksmith's lying on his face. You've got no skin on your hands, and you're sitting in the path, telling yourself that you're about to get up.

It's still going. It's going very slowly. Its legs shake, and it stops at each of the bends, with its eyes shut. It never puts the bucket down.

It gets to the top, and it tips it in. It turns round. And Pell's there. He's got the bag open. He's holding one out, on the flat of his hand, as you would to a horse.

"Go on," he says. "You're done in. You've got ten more trips, and you've not got two in you. Take one. Take the lot. You'd do it at a gallop." He isn't sneering. That's what's so odd. He's got mud all up him. You think that he might be going to cry. "I made you," says Pell. "I sat up with you. When you were only so big. You used to sleep in my hat."

It puts its nose down to his hand. You can see its sides going in and out.

It'd be so easy. It'd get them all up. You wouldn't say a word; you wouldn't blame it.

It blows on it, very gently, and the pill rolls off his hand and into the grass.

And it picks up its bucket. It walks down past you, with its legs shaking; and you get up. You don't know how you do. You've just got to see where it's going.]],
	{ { "Walk next to it, and hold the other side of the handle", "It gives you a look. It lets you. It's six more trips, like that, the two of you with your hips bumping. You've never been so tired, nor so much in step with anybody.", "mn_pg_11", 7, { insight = 5 } },
	{ "Hold out an empty bucket to Pell", "He looks at it for a long time. He puts his hat on the ground. \"I've a bad back,\" says Pell. He goes down for five of them, and he talks to them the whole way up.", "mn_pg_11", 6, { insight = 5 } },
	{ "Take his bag, and throw it off the cliff", "It goes a long way down. He doesn't try to stop you. \"I'd only have made some more,\" he says. He doesn't sound as if he would.", "mn_pg_11", 2, { insight = 2 } } } },

{ "mn_pg_11", "Reached Top", "village", [[That's the last one. It's about as long as a fingernail. It had been in the boy's cap.

You're all up there, on the edge, in a row, too tired to sit down. The sun's come over the hill. It's a wide, still, brown bit of water, behind Pell's planks, and it's so full of fish that it's bubbling.

It ought to go gold, about now. You've all been thinking that. There's some of you have shut your eyes.

Nothing happens. There's a wagtail.

"Well," says the blacksmith. "It didn't jump, did it?"

The pig's lying on its side, in the grass. There's something shining, next to its nose. It's that scale. It's come off.

You go and sit by it. It doesn't open its eyes. You pick up the scale, and it's not gold; it's a sort of brass. It's what you'd get if you fed something eleven pills a day, and it had to put it somewhere. "I'm sorry," you say. You don't know which bit of it you're sorry for.

And there's somebody coughing.

Mr Loach has come up the goat path. It's taken him a while. He's never been up here; it's sixty-one years, and it had never entered his head. He's got the book. He's sat himself down on a stump, in his muddy nightshirt, and he's licked the end of the pen, and he's found the place.

"It's not for me to say about jumping," says Mr Loach. "I only fill in what's on the form. There's NAME. There's WEIGHT." His finger's going along the line. It stops. "It doesn't say how, you know," he says. "I'd never noticed that. It just says REACHED TOP." He looks at the pig over his glasses; and he looks at the water. He's beaming. His whiskers are all wet.

"How many times would you say it was?" says Mr Loach.]],
	{ { "\"Nobody counted.\"", "\"I did,\" says Mr Loach. \"I was the one at the bottom. It was a hundred and sixty-three.\" He writes it down. He does the figures very round. There's a sort of a click, like a latch.", "mn_pg_12", 5, { insight = 4 } },
	{ "Ask him to put the rest of the village in, too", "It takes up nine lines. They all want to see. The gran can't read; she puts her thumb on it, and leaves it there. When Mr Loach writes in the last of them there's a noise like a latch.", "mn_pg_12", 7, { insight = 4 } },
	{ "Tell him to put it down as a jump", "He looks at you. He's got a very straight sort of a look, for a man with weed on his ear. \"It was a great deal better than that,\" says Mr Loach. He writes, WALKED. And something goes click.", "mn_pg_12", 0, { insight = 3 } } } },

{ "mn_pg_12", "What the Gate Said", "village", [[It's in the grass. It isn't over the waterfall at all; it's at the end of the goat path, next to the bush. You'd all been hanging your coats on it.

It's just a little gate. It's wood. It's standing open; and it's all gold in there, and it's as quiet as a held breath.

Nobody says anything. The pig's got up. It's got its ears forward.

It's as if somebody had asked it something, and it was thinking. It goes up to the post and has a sniff. You can feel it from here, like the heat from a baker's. It'd be the size of a street. It'd have a voice. It could have opinions about the Emperor, and he'd have to come and hear them.

It puts one foot over.

It goes gold, that foot. It's got claws. They're beautiful.

And it looks back. You'd known that it would. It's looking along the row of you: there's the blacksmith, with his mouth open; there's the gran. There's the boy. He's got his cap in his hands, with a wet patch in it, and he's trying to look as if he was pleased.

Then there's a shadow comes over the grass; and there's a big white face looking down round the edge of a cloud. She couldn't help it. She'd only wanted to see. She's trying to make herself small. All the fish have gone down to the bottom; and they've stopped there, in a crowd, with their noses together. And one of them comes back up. It's that old one, with whiskers. It'd been in the first bucket. It puts its head right out of the water, and it looks up at all those teeth.

"Lily?" says the dragon.

The pig sees it. It looks at the two of them. It looks at its foot.

It's looking at you, now. It's waiting. It's never in its life waited for you to say.]],
	{ { "\"Go on. I'll still know you.\"", "It takes a breath. You see it make up its mind to believe you. It goes in as it does everything, head down, like a barrel down a stair.", "mn_pg_end", 5, { insight = 5, flag = "mn_pg_dragon" } },
	{ "\"You don't have to be anything.\"", "It lets that breath go. It takes back its foot. It gives it a shake, as a cat would, and it's a trotter; and it turns its back upon the whole golden business, and sits down.", "mn_pg_end", 5, { insight = 5, flag = "mn_pg_pig" } },
	{ "Say nothing. It's the pig's gate", "You keep your mouth shut. It's the hardest thing that you've done since the third night by that tree. And it gives you a nod; and it walks half way through, and stops there. It stands with two feet on the one side, and two on the other, and looks extremely pleased with itself.", "mn_pg_end", 6, { insight = 6, flag = "mn_pg_both" } } } },

-- ═════════════════════════════════════ Act 21: the river road, with the carts, before the high pass
{ "mn_a21_1", "What They Had in Their Pockets", "high_pass_road", [[You've got the front end of the last cart. It's the one with the big blanket.

Lu walks next to it. He won't ride. He's got his list, and he's reading it over, with his lips moving. You ask him what he's doing.

"I'm learning it," says Lu. "Somebody'll ask. There'll be a mother. I'd not like to have to look it up."

So he tells you. It's as good a way as any to get along a road. There was a man who'd got a ball of string, all in little ends, tied together. There was the potter's lad; he'd got a cup handle, without the cup. There was one with a letter, and it said that she'd say yes; and he'd not said a word to anybody, he'd just gone about all that last day humming. There was a woman of sixty with a bag of acorns. "I don't know why acorns," says Lu. He's stuck on that one. He's been stuck on it since it got light.

There were two who'd nothing in their pockets at all. He's put that down as well. *Nothing,* it says, and then he's put, *but the lining had been mended.*

"That's six," you say.

He walks on for a bit.

"It's Teg," says Lu. "Who did the bell. I couldn't find him, and I thought that he'd got off; and he was sitting up in the tower, with his back against it, and he'd got the rope round his hand." He's folding up the paper, very small. "He'd a watch in his pocket. It was stopped. He'd been doing it by guess, the whole time. All those years that we'd been getting up at six."

The wheel goes round. It squeaks at the same place each time.

"I think that it *was* six, though," says Lu. "I think that it was six because he rang it."]],
	{ { "Ask to be told the names, till you've got them as well", "It's a slow road. By the time that you've got to the ford you've got all seven; and the string, and the lining, and the acorns.", "mn_a21_2", 6, { insight = 3 } },
	{ "Tell him what you think the acorns were for", "\"She was going to plant them,\" you say. Lu stops dead. \"Oh,\" he says. He gets the paper out again. He writes it down, and he puts a question mark; and then he rubs out the question mark.", "mn_a21_2", 5, { insight = 3 } },
	{ "Tell him to put it away, now, and look where he's going", "He puts it away. He looks where he's going. You can see his lips, though.", "mn_a21_2", -3, { insight = 1 } } } },

{ "mn_a21_2", "Shut", "high_pass_road", [[There's a village where the river comes out of the hills. It's got a wheelwright, and you need one.

It's shut. It's the middle of the morning, and every shutter's across. There's a dog on a chain, and somebody's told it not to bark, and it's lying there with its whole face wrinkled up.

"There's somebody in," says Burr. "There's a pie on that sill. It's still smoking."

You knock at the first. You knock at the next one. "We've got people hurt," you say. "We want an axle, and some water." You can hear them listening. It's a very particular sort of a quiet. It's a whole street holding its breath.

They saw nine thousand spears go up this road. They haven't any idea which side you were on. They don't know if you won. They'll have sat in there, last night, and seen a light on that hill; and they've heard that there's a person going about who mends things in the ground, and that wherever they've been there's a war comes after.

You can't say that it isn't so.

"I could have that door down," says Dawei. They don't mean it. They're so tired that it just came out. Somebody in the second cart's started asking for water; not to anybody, only saying it.

And there's a shutter goes. It's not the front ones. It's a little one, up under a roof. There's a girl's arm comes out of it, and it's got a jug; and it lets it down, on a string, a foot at a time, till it's on the ground. There's a cloth over the top, to keep out the flies.

The arm goes in. You hear someone getting shouted at.

Then the string comes jerking up again, with nothing on it, and goes round the corner of the sill, and hangs there. It's waiting for you to tie on the empty.]],
	{ { "Tie on the jug, and wave", "It goes up. It comes down full. It's eleven jugs before they've all had some. At about the seventh there's a door opens, and it's a man with an axle over his shoulder, looking as if he'd been told to by somebody small.", "mn_a21_3", 5, { insight = 2 } },
	{ "Sit down in the road, where they can see your hands", "You all do it, one after another. You just sit there, in the dust, with your hands on your knees. It takes an hour. A bolt goes. \"You'd best bring that wheel round the back,\" says somebody.", "mn_a21_3", 4, { insight = 3 } },
	{ "Shout out who you are, and what you could do to them", "They open up. They give you everything that you ask for. The wheelwright's hands are shaking so that he hits his thumb. There isn't a jug on the string, when you look back.", "mn_a21_3", -7, { stones = 0.8 } } } },

{ "mn_a21_3", "A Man With His Boots Off", "high_pass_road", [[There's a milestone at the last flat place, and there's a grey coat sitting against it.

Everyone's stopped. Burr's got a stone in her hand. You can hear how many of them there are who've got a good reason.

He's by himself. He's quite old, for a soldier. He's got his boots off, and set side by side, and he's looking at his feet as if they'd been left there by somebody else. He sees you. He sees the carts, and the blanket on the last one. He doesn't get up. He moves his spear over with his toe until it rolls into the ditch.

"I sat down," he says. "I only meant to do up a lace."

They'd gone by, all the rest of them. There's a rule about it; you don't stop for a man who's sat down. That was yesterday.

"You'll be wanting the road," he says. He starts to shift himself over. It takes him some time. He's looking at the wheel of the last cart, going by. "Is that all of yours?" he says. "Under there?"

"It's seven," says Lu.

The man nods. "We'd have had them in a book," he says. "Number, and height." He thinks. "It said on the order that we're for home. I've done that road eleven times. That's not the way home, that they went. That's the long way round to somewhere." He rubs his foot. "I don't ask. It's just that you notice, when you've bad feet."

Nobody's put down their stone. There's a place left, in the second cart, on the end. It's where the man with the pickles had been, before he said that he'd rather walk.

You can see Lu looking at the place. He's gone quite white. He's got the list in his hand. "What've you got in your pockets?" says Lu.]],
	{ { "Give him the place in the cart", "Nobody helps him up. Nobody stops him, either. He rides as far as the first of the steep, and gets down there, and says that it's his road, that way, if he's going to have one. He's left his boots in the cart. They're very good boots. There's a boy that they fit.", "a22_entry", 7, { insight = 3 } },
	{ "Leave him some water and some bread", "You put it down on the milestone. He looks at it. \"I'd have run you through on Tuesday,\" he says. \"I know,\" you say. When you're a good way up you look back, and he's got one boot on.", "a22_entry", 3, { insight = 3 } },
	{ "Go by, and say nothing to him", "There are thirty people, all looking straight in front of them. It's a very long time before you've gone past. \"An apple,\" you hear him say, to no one, behind you. \"I've got an apple.\"", "a22_entry", -4, { insight = 2 } } } },

-- ═════════════════════════════════════ Act 26: nine days to the south, with a pair of gloves
{ "mn_a26_1", "Somebody Had Been Here, Doing Sums", "mortal_world", [[Dawei doesn't put them on. They're much too small. They carry them in an inside pocket, and every so often there's a hand goes in to see.

It isn't hard to follow Shuren. There's a pump, on the second day, with a neat little label: *Turns the other way.* It does. It's been wrong for thirty years, a woman tells you, and they'd all thought that it was them. There's a signpost, and someone's scratched out "4 miles" with the point of a knife and written "4¼".

"They can't leave a thing alone," says Dawei. They touch it. You can't tell if they're pleased.

On the third night there's an inn. The man remembers. He was very struck. "It'd be the spring. They had lovely manners, and not a coat between them and the weather. I said, 'You'll want a fire,' and they said how much was the wood; and they stood there and did it in their head. They said that it'd be better spent on somebody else." He's wiping the same cup. "I said, 'There's nobody else here.' And they looked at me as if they'd got a stitch."

He's kept something. It had been on the table, when he went to clear. He'd thought that it might be important, it was so tidy. It's a page out of a notebook. It's figures from top to bottom, very small and very straight, and you can't make head or tail of it. Dawei can.

They read it down to the end. Then they go back up to the top, and read it again.

"It's how many days it'd take," says Dawei, "if they went by way of my sister's." They fold it up. "They've carried the one. It comes out at four too many." They've got their hand in that pocket. "They *worked it out*," says Dawei. You can't think of anything to say, and nor can Xian.

There are the hens to be heard, settling down, out at the back.]],
	{ { "Ask what they'd have done, if Shuren had come", "\"I'd have shouted,\" says Dawei. \"I'd got it all ready. I'd have shouted for about a minute, I should think. And then I'd have laid another place.\"", "mn_a26_2", 5, { insight = 3 } },
	{ "Say that four days isn't very many", "\"No,\" says Dawei. \"No, it isn't, is it?\" They get up, and they pay the man for the wood. They pay him for the spring.", "mn_a26_2", 4, { insight = 3 } },
	{ "Say that it proves that Shuren doesn't care", "Dawei looks at you as though you'd held it upside down. \"They *worked it out*,\" they say again. They say it slowly, for your benefit. \"You don't know what that means. They'd have had to want to know.\"", "mn_a26_2", -2, { insight = 2 } } } },

{ "mn_a26_2", "Eleven at the Table", "mortal_world", [[You come over a rise on the sixth day, and Dawei says a word that you didn't know they knew.

It's a valley. It's green, and it's got a stream in it. There's half a dam, at the narrow end, and there's a gang of people on it, with barrows. And there's a house. It's right in the bottom, by the water, with its washing out.

"That's it," says Dawei. "That's the sum."

They'd told you. It was four thousand people who'd have water; and it was one house, that'd be in the way. They'd gone home to a wedding, after that, and counted a table.

"It's still there," says Dawei. They've started to walk rather fast.

There's a woman putting out crusts. She's not a bit surprised. There've been a lot of people through, she says, about that dam. They'd all had the papers. She'd sort of got used to it. "And then there was that one in the spring," she says. "With no gloves on. They sat on that wall. I thought, here's another. They were there the whole afternoon, looking at the house; and the children went and looked at them. I sent out some soup."

"What did they say?" says Dawei.

"They never said a word. They'd a little book. They'd write something, and cross it out. And when it was getting dark they got up, and walked right along the bottom of the hill, by themselves, pulling up those pegs; and they knocked them in again, on the other side of the barn." She points. You can see them, a line of little white pegs. They go all the way round the house, and the hen-run, and a bit of garden, like an arm. "It's another summer's work, the foreman says. He was wild. But they'd done all the figures for it, and they'd signed it."

There's a noise of chairs. There's somebody shouting for a spoon. Dawei's counting. You can see them do it, through the window.

"There's twelve," says Dawei.

"I had another one in June," says the woman.]],
	{ { "Stay to supper", "It's a squash. There's you, and Dawei, and Xian on a bucket. Somebody passes Dawei the beans; and they hold on to the dish for so long that a child asks if it's stuck.", "a26_entry", 6, { insight = 4 } },
	{ "Ask if you can take her one of the pegs", "She says that there's a spare. It's got a number on it, in that small straight hand. Dawei puts it in the one glove, and puts them both away.", "a26_entry", 4, { insight = 3 } },
	{ "Point out that four thousand people are waiting another summer", "\"They are,\" says the woman. \"I think of them, when I do the washing.\" She looks at you quite steadily. \"I'd sooner that somebody'd felt bad about it,\" she says. \"Wouldn't you?\"", "a26_entry", -1, { insight = 4 } } } },

-- ═════════════════════════════════════ Act 30: in the Gray, before the reckoning
{ "mn_a30_1", "The Back of Your Own Head", "threshold_between", [[It ought to be about twenty steps back to that spot. It's a good deal more.

The grey's gone thin on the one side. It's like walking by a fence with the sun behind it; there's a gap, and there's a gap, and you see things. You don't stop. You just see that there's somebody in there.

It's you. You know the coat. You only ever see yourself from the front, and here you are from behind, a bit to the left. You've got a bit of hair that sticks up. Nobody's ever told you.

You're falling. It's that first day. You're coming down out of the sky with your arms going; and there's a hand, at the edge, as there'd be if you were looking out of your own eyes, and it's got its fingers spread. It's trying to get hold of your collar. It misses. It tries again, the whole way down.

You'd asked it, that day, why it hadn't done something. "I'm only a voice," it had said.

And there's another. You're asleep. You're under a hedge, or it's a barn; you're so tired that you've got your boots on. There's rain coming in. It's coming in on a slant, and there's a dry patch, just the shape of you, and you can't see what's keeping it off.

There's one where you've done something that you're ashamed of. You'd got up and gone, very quickly, and you hadn't looked round. You see what you'd have seen. There's Xian, by itself, picking up what you'd knocked over; and saying something, to whoever's there, with its hat in its hand.

There are hundreds. There's one for every day. And in every one of them it's a bit too far off; and it's just about to say something, and it doesn't.]],
	{ { "Put up your hand, and flatten that bit of hair", "It springs up again. Somebody laughs, in front of you, in the grey. It's a very short one. It sounds as if it had got out by accident.", "mn_a30_2", 4, { insight = 4 } },
	{ "Stop at the one with the rain", "You stand and look at it till your eyes sting. You'd told people about that night. You'd said that you'd been lucky with the weather.", "mn_a30_2", 5, { insight = 5 } },
	{ "Look for the day when it was lying to you", "It isn't difficult to find. It's most of them. There's its face, that you never saw; and you'd been so sure that it'd be smiling.", "mn_a30_2", -1, { insight = 5 } } } },

{ "mn_a30_2", "Half a Step", "threshold_between", [["Walk in front," you say.

Xian's waiting for you, where the fence stops. It looks at you as if you'd asked it to take off its head.

"I don't do that," says Xian.

"I know. Try it."

It turns round. It's got no idea what to do with its back. It takes one step, and looks over its shoulder. "Are you there?" it says.

"I'm here."

It takes another. It goes along like someone on ice. You've dropped in behind, a bit to the left; and it's extraordinary how much you can see. It's got one shoulder higher than the other. It's got a thread hanging down from its hem. Its ears are quite small. It's never once seen the backs of them, and there's nobody that could have told it but you.

And you find that you're watching its feet. You can't help it. There's a rough bit in the grey, coming up; you've got your hand out, ready, before you know what it's doing there. You think, well, I mustn't say. It'll only make it nervous. I'll just be here.

You'd only been at it for a minute.

"It's horrible," says Xian. It's got a wobble in its voice. "There's nothing in front of me. How do you *do* it? You just go. You just put your foot out, and there's nobody there, and you go." It's holding its own elbows. "I used to think that you were being brave at me."

"There was somebody behind me," you say.

It stops. It doesn't look round. You can see its small ears go slowly pink, which you'd not have thought they could.

"Oh," says Xian. "Is that what it's like?"

It gets the rest of the way by itself. It puts its toes on the mark, and it turns; and it's got its face ready.]],
	{ { "Tell it about the thread on its hem", "\"Has that always been there?\" it says. It's horrified. \"I expect so,\" you say. You bite it off for it.", "a30_reckoning", 5, { insight = 4 } },
	{ "Say nothing about your hand", "You put it back in your pocket. It's still warm. You'll never tell it; and you see now that that isn't always a lie.", "a30_reckoning", 3, { insight = 6 } },
	{ "Tell it that it could have told you, any day, just like this", "\"Yes,\" says Xian. It doesn't look away. \"There were nine hundred and something of them. I used to pick one, in the mornings.\"", "a30_reckoning", 1, { insight = 5 } } } },
}

M.ends = {
mn_pg_end = { name = "The Pig Who Walked Up", loc = "village", text = [[They've put up a handrail.

It's for the gran. She goes up most mornings, now, with some peelings. It's a proper path; the brambles have been cut, and there's a bench at each of the bends, with a hook on it to hang your bucket. You'd not have thought that so many people would want to go up a hill. There's a woman who'd wanted to be a singer. There's a man who'd failed the examinations nine times, and he'd come to throw himself at the waterfall, like everybody else; and Mr Loach had looked at him over his spectacles, and said, "Have you tried going round?"

Pell pulled his planks out. He'd put in a sluice, first, so that it wouldn't all go at once; he's rather clever with his hands. He's got a stall. It's cabbages. There isn't a thing in them but cabbage. He says that it's a theory.

They still jump, the carp. There's nothing in the world that would stop them. But there's a pool at the top, these days, and there's a pool at the bottom, and there's a path in between with a boy and a bucket; and it turns out that you can go up and be a dragon, and come down for your tea.

{m}

There are two of them asleep in that reservoir. One's as long as a street. The other's in the shallow end, in a tin bath, with weed in it, and she's got whiskers, and she talks the entire time. You can hear it from the road. She's got forty years to catch up on.

And there's this. It's evening, and you've come to say goodbye.

You've been putting it off. You've got your own road, and it's been standing there tapping its foot for months. You've been to see everyone. You've had a pie from the blacksmith. You've tried making a speech, on your way up, and it was no good; you'd say "Well, General," and then you couldn't think what came after.

It's at the top, next to the bush. It's looking at the sun go down over the water. You sit yourself down by it, and it doesn't look round. It moves over, though, by about the width of a person.

You sit there. It's a good while.

It never did have a letter to show for it. It isn't in any of the songs. You'll be in a town some day, and somebody will tell you about carp, and how they leap, every spring, up that great white water, and how there's only one in a thousand that gets there. You'll say that you knew somebody who got there a hundred and sixty-three times.

"What sort of fish was it?" they'll say.

There's a chin on your boot. It weighs about as much as an anvil. It lets out a breath, and it goes on, and on, and on.]],
	m = { { "mn_pg_dragon", "On wash-days there's a cloud over the village, shaped like a barrel. It's black and pink. They wave a sheet at it, and it moves along a bit. It's rained on every garden by turns, since the spring, in strict order; and it goes by its own house last. It can be as big as a street, or it can be as big as a pig. It's nearly always a pig. You don't get the peelings, else." },
		{ "mn_pg_pig", "It shut the gate itself, that morning, with its behind. It's there if anyone should want it. It's never been back to look. There's some who say that it's a waste; and it gets up, when they say it, and it goes and finds them something heavy to carry." },
		{ "mn_pg_both", "It's never quite come down on either side. It's a pig as far as the ribs. It's gold after that; and it's got a tail like a river, and it can't always get it through a door. It couldn't care less. It's the only creature that there's ever been that can sit in the gateway, and scratch its back on both of the posts." },
		{ "mn_pg_10_2", "There's a hat, up on the bank, upside down. Pell leaves it there at night. It's much too small, now; there's no more than a snout goes in. But it's always warm, in the mornings, when he comes to fetch it." },
		{ "mn_pg_2_1", "It's got a garrison. They turned up in the autumn, in a line, eleven of them, all pink. They'd been living in a wood. They can't read, and they've got no sense of destiny, and they think that it's marvellous." } },
	max = 2,
	x = { "Scratch it behind the ear, and go", "It lets you. It lets you do the other one. Then it gets up, and it walks with you, in front, as far as the crossroads; and it sits down there, with its back to you, till you've got it sorted out." },
	y = { "Tell it that it was only ever going to be funny", "\"That's why I bought you,\" you say. \"I thought that it'd be funny.\" It looks at you, sideways. It was, a bit, says the look. You laugh till you've got to hold on to the bush; and you're still wiping your eyes when you get to your own road." },
	go = { "__return", "__return" } },
}

M.join = { { "a21_exit", "a22_entry", "mn_a21_1" }, { "a25_exit", "a26_entry", "mn_a26_1" }, { "pm_rest_a25", "a26_entry", "mn_a26_1" } }
M.turn = {
	{ "sd_pig_3", "Help it leap", "mn_pg_1", "It cannot possibly work. You both know that. You take hold of the back end." },
	{ "sd_pig_3", "Tell it pigs can't", "mn_pg_1", "It sulks for a week. Then you come out one morning and it's gone, and you know quite well where to look." },
	{ "sd_pig_3", "Tie your bootlace", "mn_pg_1", "It's come undone. When you look up again the pig isn't next to you any more." },
	{ "a30_hub", "Decide what Xian is to you", "mn_a30_1", "You get up. Everybody finds something to be busy with." },
}
return M
