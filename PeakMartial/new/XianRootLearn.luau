-- XianRootLearn (v28 part 77): the scenes where you learn to breathe, for XianRoot. { title, place, text, choices { title, card, what comes of it, to, op } }
local STONE = "elm_go"
return {
hm = { "Cold Water, Before Breakfast", "azure_bell_temple", [[Nothing gets done in this sect in under a month, and in the meantime there are floors. So you ask. You ask while you're scrubbing, which is the best time: nobody's careful of what they say in front of a bucket.

Servants aren't taught, says the cook. Servants aren't stopped, says the cook's sister. The new disciples have their first lesson in the lower yard, before breakfast, and there's a low wall. Little Tan's been going for two years. He's got a cushion hidden there.

So you sit on a wall in the dark. "In through the nose," says a bored young man, in the yard, to thirty children. "It'll feel like nothing. Then it'll feel like cold water. Don't chase it." You try it. It feels like nothing. You try it for eleven mornings.

On the twelfth there's cold water running down the inside of your back, and it stops just under your ribs, and stays.

"You," says the bored young man. He's looking straight at the wall. "And the one with the cushion. If you're going to do it, do it properly. There's a bowl at the front. You put your hand in, and we see what you are."]], {
	{ "Go down and put your hand in the bowl", "Thirty children turn round. You've got soap on your knees.", "It's a plain white bowl with water in it. \"Outer yard,\" says the young man, and writes down your name before you've even touched it. \"Somebody will tell the kitchens.\" You push up your sleeve.", STONE, { how = "sect", sect = "the Azure Bell", show = "crowd" } },
	{ "Take the lessons, and leave the bowl alone", "You'd rather not have that on a list.", "\"Suit yourself,\" he says. \"It'll come out by itself, one day, and I hope that you're not indoors.\" But he moves the children up to make room for two. You're outer yard now. It comes with a different grey.", "__return", { how = "sect", sect = "the Azure Bell" } },
	{ "Put your hand in, but stay a servant", "You'd learn more from behind a bucket.", "He's never been asked that before. He looks it up. There's no rule against it. \"Nobody's ever wanted to,\" he says. So you leave your name off the list and put your hand in the bowl.", STONE, { how = "wall", show = "crowd" } },
	{ "Keep to the wall, and say nothing", "You've got the trick of it. You don't need him to know.", "\"There's no one there,\" says Little Tan loudly, which isn't his best work. But the young man's got thirty children to see to. You go on sitting on the wall. It goes on running down your back, cold and quiet, and it's yours.", "__return", { how = "wall" } } } },
dm = { "What the Lamp-Boy Knew", "lantern_hall_shrine", [[There are nine days to go until the full moon, and it dawns on you that they all think you can already do this.

You can't ask Mo Rui. A god doesn't ask how. So you ask the boy who does the lamps, because nobody's ever looked at him, and he isn't going to be the one to say so.

"What, breathing?" he says. He's got his ladder over his shoulder. "You just do it at the lamp. My gran showed me. You breathe in when it leans to you, and you breathe out when it leans away. After a bit it's you that's doing the leaning." He has a think. "And then your fingers go warm. And then they tell you off for not finishing the corridor."

You sit up with a lamp for six nights. On the seventh the flame leans over, and something goes down your throat with it that isn't air. It's warm. It goes all the way down and finds a place to sit.

In the inner shrine there's a lantern that's never lit. They say that it burns for each person once, and shows what's in them. You've got the key. You've got all the keys.]], {
	{ "Light it in front of everyone", "If you're going to be a god, you may as well find out which.", "They pack the shrine to the doors. Mo Rui holds the taper. She's holding it very straight, and she's looking at your hands. You breathe in, and the wick leans over to you.", STONE, { how = "sect", sect = "the Red Lanterns", show = "crowd" } },
	{ "Go down at night and light it by yourself", "Some things, a god ought to know before Mo Rui does.", "You take your shoes off for the stairs. There's nobody there but the dust, and the lamp-boy, who's asleep behind the altar with a bun. You breathe out. The wick turns to look at you.", STONE, { how = "lamp", show = "alone" } },
	{ "Leave it dark, and go on practising", "You've got the breathing. The rest will keep.", "You put the key back on its nail. It's something to have one thing in this place that they haven't got a song about. The lamp in your room's leaning over as you come in, like a dog.", "__return", { how = "lamp" } },
	{ "Give it up. Let them think that you're holding back", "It's worked so far.", "You blow the lamp out. \"Not today,\" you tell the boy, and he shrugs. He says that the corridor will still be there. It's true, and you find that you mind more than you'd expected.", "__return", { later = true } } } },
bt = { "Where the Pack Goes to Be Quiet", "grey_moon_forest", [[You've been asking the wrong ones. The young wolves say that you get strong by winning. Iron-Tooth says that you get strong by being him.

It's the oldest who tells you. He's got no teeth, and nobody's quite sure of his name. "Come and be quiet," he says. "You're very loud. You're loud when you're asleep."

There's a pool that doesn't freeze. The old ones go there at moonset and lie round it with their chins on their paws, and that's all. You'd thought it was their joints. But you lie down, and he says, "Now breathe in, and don't give all of it back," and you've heard that before, and hadn't listened.

It's snow, at first. It's just cold. Then there's something under the cold that's as old as the wood is, and it goes in at your nose and all the way down to your tail, and it sits there, humming.

"There," he says. "That's the pack. Not them. That." The pool's gone quite still. "It'll show you what you are, if you look in. It showed me. I was that surprised."]], {
	{ "Look into the pool, with the old ones watching", "They've all shuffled over to leave you a place.", "\"She's one of the quiet ones, then,\" somebody says, or he is, or you are; wolves don't fuss about it. You put your nose right over the edge.", STONE, { how = "sect", sect = "the Silverpine pack", show = "crowd" } },
	{ "Come back when they've gone, and look by yourself", "It's not that you're shy.", "They're a long time going. There's a lot of getting up to be done, and it's done in turns. Then there's just you, and the moon going down in the water, and you lean over it.", STONE, { how = "sect", sect = "the Silverpine pack", show = "alone" } },
	{ "Lie there till it's light. That's enough", "You've been very loud. You can hear it now.", "Nobody says anything. When you wake up the sun's on you, and they've gone, and the humming hasn't. There's a place worn in the moss next to the pool. It's just about your size.", "__return", { how = "sect", sect = "the Silverpine pack" } },
	{ "Go back to the young ones", "It's a lot of lying down.", "\"It'll keep,\" says the old wolf. He's already got his eyes shut. \"It's kept this long.\" You run all the way back, and you've never heard such a noise.", "__return", { later = true } } } },
ar = { "The Load You Can't See", "guild_workshop_town", [[The masons have got a way of standing. You noticed it on your first morning. They'll be holding up something that nobody ought to be able to hold up, and chatting.

You ask. It's generally the best way, with masons.

"Well, you don't lift it," says a man with a lintel. "You let it go through you. In at the top, out at the feet. And while it's going through, you keep a bit." That's all it is, they say. That's the whole of it. They're surprised you didn't know. Everyone else in the world does it sitting down, they've heard, with their eyes shut, and how anybody gets anything built they couldn't tell you.

So they stand you under an arch and take the props out.

It's an ordinary Tuesday, and there are nine tons of arch on your head. You breathe in. It goes through you. It goes on going through you, down into the stair, and the hill, and you keep a bit.

"There," they say. They're all grinning. Ruan Ji's come out with a little steel hammer on a cushion. "New masons get rung," she says. "It tells us what you're made of. You needn't."]], {
	{ "Let her ring you, here, in front of the shop", "They've all put their tools down.", "\"That makes you Guild,\" says Ruan Ji. \"Mind your ears.\" She taps you on the breastbone, once, no harder than you'd knock at a door.", STONE, { how = "sect", sect = "the Masons' Guild", show = "crowd" } },
	{ "Borrow the hammer, and do it by yourself", "You'd like to be the first to hear it.", "She gives it to you without a word. She did hers in a coal cellar, she says. You go up to the top of the ninth stair, where there's nobody at all, and hold it by the end.", STONE, { how = "sect", sect = "the Masons' Guild", show = "alone" } },
	{ "\"I'll wait. I'd like to know what I'm for, first.\"", "It's a good arch. You can stay under it a while.", "\"That's the right order,\" says Ruan Ji. She sounds as if hardly anyone gets it. They write you into the Guild book all the same, with a space next to your name.", "__return", { how = "sect", sect = "the Masons' Guild" } },
	{ "Put the props back, please", "You had one good idea today and it was that one.", "They do it at once, and they're very nice about it. Somebody tells you about a man who took four years. You go and sit down, and your head goes on feeling tall.", "__return", { later = true } } } },
wv = { "Pull, and Let Go", "fate_loom_temple", [["You've been holding your breath," says Sang Yu, "since you got here."

You hadn't noticed. She's lying on the bed in the corner with her eyes shut and her hands going, doing something to a thread that you can't see.

"Everyone thinks that it's magic," she says. "It's a loom. There's a pull and there's a letting go. You breathe in, and the whole world comes a very little way toward you. You breathe out, and you let it back. If you do that long enough, a bit of it gets fond of you and stays." She opens one eye. "That's cultivation. They've got a great many books about it. I've read them. They could have done with an editor."

You try. She corrects your shoulders by pulling on something, from right across the room.

And then it comes. It's no more than a hair. It goes in with your breath, and it winds itself once round something behind your ribs, and it's fast.

"Good," says Sang Yu. "Now you've got an end. Hold it up to the light, if you like, and see what colour it is. I never could wait."]], {
	{ "Hold it up, and let her see", "She's got both eyes open now.", "She's got herself up on one elbow to look, and she oughtn't. \"The Loom's got its weaver, then,\" she says. \"Go on, go on.\" You lift your hand into the moonlight.", STONE, { how = "sect", sect = "the Loom", show = "crowd" } },
	{ "Take it outside, and look at it alone", "It's yours. You'd like that to be true for a minute longer.", "\"Quite right,\" she says, and lies down again. There's a step, outside the back door, where somebody's always left a cup. You sit down next to it and open your hand.", STONE, { how = "sect", sect = "the Loom", show = "alone" } },
	{ "Leave it wound up", "You've seen what happens when people pull at things here.", "Sang Yu starts to laugh. She laughs until she has to stop. \"Forty years,\" she says, \"and you're the first with any sense.\" You can feel it there, that night, going gently round.", "__return", { how = "sect", sect = "the Loom" } },
	{ "\"I don't want it to be fond of me.\"", "You've got enough holding on to you.", "You let it all go back. The old woman doesn't say anything for a bit. \"No,\" she says. \"That's fair.\" You breathe the way you always have, and it's a very long evening.", "__return", { later = true } } } },
road = { "Everyone Has a Cousin", "waystation_inn", [[You need to know how it's done. It's become fairly plain, by now, that there are the people who can and there's everybody else, and who it is that gets walked on.

So you buy a bowl of noodles, and you make it last, and you ask.

Everybody's got a cousin. The carter's cousin went to the Reedwater School. They take anybody: they've got a gate, and a stone, and they teach you for nothing if you'll cut reeds. The cook's cousin did it all out of a book, and he's selling the book. There's an old man at the ferry, says somebody, who used to be terribly important, and he'll show you if he likes the look of you. He's never liked the look of anyone.

"Or you just go and sit up on a hill," says a very old woman, by the stove. "My husband did. You breathe in, and you don't give it all back. It's not hard. It's only that you've got to keep still."

"What happened to him?" you say.

"He came down," she says. "He was ever so well."]], {
	{ "Go to the Reedwater School, and see about the stone", "They take anybody. You're anybody.", "It's two days, the carter says, and follow the smell. He draws it for you on the table in soy sauce. Then the cook comes and wipes the table, and he draws it again.", "lrn_reed" },
	{ "Go and sit up on a hill", "It's free, and there's a view.", "\"Take a blanket,\" says the old woman by the stove. She takes hold of your wrist. \"And something to eat. He forgot. I had to go up there with a pie.\"", "lrn_alone" },
	{ "Try the old man at the ferry", "He's got to like somebody some day.", "They wish you luck, and they really mean it. The carter gives you his umbrella to take with you. You ask if it's going to rain. \"No,\" says the carter.", "lrn_ferry" },
	{ "Buy the book from the cook's cousin", "How bad can it be?", "It turns out that the cousin's in the kitchen. He brings it out wrapped in a towel. It's called THE ONE TRUE BREATH, and somebody's written \"Volume Two\" on it, and somebody else has crossed that out.", "lrn_book" },
	{ "Not yet. You've got enough to be going on with", "It's only breathing. It'll be there tomorrow.", "You finish the noodles. Nobody presses you. As you go out, a man no bigger than you are is lifting the back end of a cart to look for a coin that he's dropped. You think about that for several miles.", "__return", { later = true } } } },
late = { "The Boy Who Went Over the Wall", "roadside_camp", [[It's the boy who settles it.

He can't be more than thirteen. He's running, and there are two men after him, and there's a wall in front of him that's twice as high as a house. You've time to think, oh dear. And he breathes in, and he goes up it like a cat. He sits on the top and eats the apple.

The two men look at the wall. After a while they look at you, as though you might've done something.

You wait until they've gone. "How do you do that?" you say.

"Do what?" says the boy. And then, when he sees that you mean it, "What, can't you?" He looks you over. He isn't being rude. He's worried. "How've you been managing?"

He tells you what he knows. There's a school down by the reeds; they've got a stone. There's an old man at the ferry who'll throw you in the river. Or you can work it out by yourself up a hill, like he did. He'd been stuck up there anyway, because of a goat.]], {
	{ "Go to the school by the reeds", "It'd be nice to be told, for once.", "\"They'll make you cut reeds,\" says the boy. He tosses you what's left of the apple. It's mostly core, but you can see that it was kindly meant.", "lrn_reed" },
	{ "Find a hill", "Preferably without a goat.", "\"It's just sitting,\" says the boy. \"You keep on sitting until you're cross, and then you go on after that.\" It's the best advice you'll get from anyone, though you won't know it until about Thursday.", "lrn_alone" },
	{ "Go and be thrown in the river", "You could do with a wash.", "\"He doesn't like people,\" says the boy. \"Take him an onion.\" He won't say why. But he gives you an onion.", "lrn_ferry" },
	{ "\"I've managed this long.\"", "You have, too. More or less.", "\"You have,\" says the boy. He doesn't argue. He just drops down off the wall, from twice the height of a house, and lands beside you as lightly as a leaf; and he looks at your boots, and at your knees, and says that he hopes it keeps up.", "__return", { later = true } } } },
last = { "It Doesn't Wait to Be Asked", "roadside_camp", [[In the end, it's a cold.

You've been wet for three days. You lie down under a hedge, and you can't get warm, and some time after midnight your teeth stop knocking together and you understand that it's not a good sign.

You're too tired to be frightened. You just breathe. In, because you've got to. Out, because it goes. You think about the flat, and the cactus. You breathe in, and it doesn't seem worth the trouble to let all of it out again, so you don't.

Something stays.

It's the size of a pea. You lie as still as you can and hold your whole self round it, like somebody with a match in a wind. You breathe in, and it's a bean. By the time that there's any light, there's steam coming up off your coat, and a robin's come to sit on you because you're the only warm thing in the field.

So that's how it's done. Everybody's been telling you since you got here, and you'd thought that there'd be more to it.]], {
	{ "Follow it down, and see what it is", "It's got a shape, now you're looking. It's nearly got a colour.", "The robin gets off. You don't blame it. You go down after the warm thing, the way you'd go down a cellar stair, with one hand on the wall.", STONE, { how = "hedge", show = "alone" } },
	{ "Say thank you, and get up", "You don't want to frighten it.", "You say it out loud, to a hedge. Then you get up, and you've slept two hours in a ditch, and you could walk for a week. You'll have to find out about the rest of it some other day.", "__return", { how = "hedge" } } } },
hard = { "What They Wouldn't Tell You", "roadside_camp", [[Nobody will tell you. You've asked. They stop talking when you come in, and they put the lids on things.

At the Reedwater School there's a stone at the gate, for anyone at all, and it says so, on a board: FOR ANYONE AT ALL. They see you coming down the hill, and by the time you're there somebody's crossing it out.

So you do what you did when you were eight, and wanted to know what they'd got you for your birthday. You go round the back and you get up a tree.

It's a good tree. You can see the whole class from it. "In," says the teacher, "and don't give it all back." Forty people breathe in. So do you. It rains, only on the tree. A wasp comes. You stay up there for nine days, and on the ninth there's something in your chest like a hot stone, and it hurts, and you wouldn't give it back for anything.

The world's spent a good deal of trouble on keeping this from you. You can see why. It's easy.]], {
	{ "Climb down at night and put your hand on their stone", "FOR ANYONE AT ALL, it said.", "There's nobody at the gate. There's a dog, and it opens its mouth to bark, and thinks about it, and lies down. You lay your palm on the stone, in the rain, in the dark.", STONE, { how = "tree", show = "alone" } },
	{ "Walk in at noon and do it while they watch", "You want to see their faces.", "They don't stop you. They just go back, all forty of them, until there's a wall behind them. Your boots are very loud on the gravel. You put your hand flat on the stone, and you look up.", STONE, { how = "tree", show = "crowd" } },
	{ "Take what you've learned, and go", "You've got it now. Let them keep the stone.", "In the morning they find a wet place under the tree, with a wasp in it, on its back. There's a word scratched in the bark. It's only THANKS. It keeps them awake for a week.", "__return", { how = "tree" } } } },
reed = { "Forty Cushions and a Stone", "reedwater_school_shrine", [[You smell it before you see it: mud, and green, and somebody burning the rice.

The Reedwater School is a long shed on legs in the middle of a marsh. There's a gate with no wall on either side of it. There's a stone next to the gate, up to your waist, worn hollow on the top. A woman's sitting beside it, cutting reeds. She's Teacher Ho. She looks at your boots and hands you a knife.

"Reeds first," she says. "It's not a test. It's just that we've run out of roof."

You cut reeds for five days. In the evenings there are forty cushions, and none of them match. There's a grandmother, and there are two brothers who don't speak. "In," says Teacher Ho, "and don't give it all back." That's the entire lesson. It's the same one each night. On the fourth night the grandmother begins to cry, and says that it's nothing, it's only that it's there.

On the fifth it's there for you as well. It's cool, and it's green, and it goes down and lies still, like something at the bottom of a pond.

"Well, there you are," says Teacher Ho. "There's the stone, if you'd like to know what sort. There's a cushion, if you'd like to stop."]], {
	{ "Take a cushion, and touch the stone", "You pick the one with a duck on it.", "\"You needn't live here,\" says Teacher Ho. \"Go where you like. Only come back at New Year, and bring something for the roof.\" Everybody comes out to see. The brothers stand next to each other to do it, by mistake.", STONE, { how = "sect", sect = "the Reedwater School", show = "crowd" } },
	{ "Take a cushion, and leave the stone for now", "You've never belonged to a marsh before.", "\"There's no hurry,\" says Teacher Ho. \"It's a stone.\" She writes your name on the duck, on the back, in ink that won't wash out. You're to come back at New Year, and bring something for the roof.", "__return", { how = "sect", sect = "the Reedwater School" } },
	{ "Touch the stone, and be on your way", "You're grateful. You're just not a joiner.", "\"I thought not,\" says Teacher Ho. \"You've got a leaving sort of face. I had one.\" She holds the reeds back out of your way, so that you can get at it.", STONE, { how = "reeds", show = "crowd" } } } },
alone = { "Three Nights with a View", "outskirts", [[It's an ordinary sort of hill. You choose it because there's a flat bit at the top.

The first night you're cold, and you think about food. The second night you're colder, and you think about everything that you've ever said to anyone. In, and you don't give it all back. It's simple enough. You do it four thousand times. An owl comes to look and tells the others.

On the third night you get cross. You didn't ask for this. You wanted a game. You're cross with Xian, and the hill, and the man who sold you the chair, and you sit there with your eyes shut, breathing in as if you'd like to have the whole sky and not leave them any.

And it comes.

There's no fuss about it. There's a sort of click, like a latch. The wind's still blowing, but now a little of it's blowing in here, and going round, and it doesn't leave.

You open your eyes. The hill's exactly the same, and you can feel it, all of it, as you'd feel a cat on your feet. There's something else as well. It's right underneath, waiting its turn.]], {
	{ "Go after it", "It's three in the morning. There's nobody to see you fall over.", "You shut your eyes again. You follow the breath down past the cold and the crossness, and there it is, with its back to you. You tap it on the shoulder.", STONE, { how = "alone", show = "alone" } },
	{ "Leave it for another night. Go and find breakfast", "You're very tired, and quite proud.", "You go down the hill with your blanket on your head. There's a farm. The farmer's wife takes one look at you, and gets out the big pan. \"Up there, was it?\" she says. \"My uncle did that.\"", "__return", { how = "alone" } } } },
ferry = { "The Old Man at the Ferry", "ferry_docks", [[He's sitting on an upturned boat, peeling an onion. He doesn't look round.

"No," he says.

You hadn't said anything yet. You sit down. You've come a fair way, and it's a nice bit of river. After an hour or so he holds out half of the onion, and you take it, and eat it, because it'd be rude not to. It's horrible. You say thank you.

That's the thing that does it. "Forty years," says the old man. "They come down here and kneel in the mud, and call me Venerable. Nobody ever eats the onion." And he picks you up by the collar and throws you in the river.

It's cold, and it's deep, and it's got hold of your legs. "Don't fight it!" he's shouting. "Breathe in!" You're under water. You breathe in. And it isn't water that comes.

He fishes you out with the boat-hook. You lie there and drip. There's something going round and round behind your ribs, as quiet as a mill.

"That's it," says the old man. "There isn't any more. I used to have eleven hundred disciples, and that's all that I ever told them, only it took longer." He pats your cheek. "You've a bit of colour now. Want to know which?"]], {
	{ "\"Which?\"", "You've still got an eel in your sleeve.", "\"Look down,\" he says. The river's stopped, all round the two of you, as flat as a plate. It's never seen that before either. You look down.", STONE, { how = "teacher", show = "alone" } },
	{ "Shake your head. Ask if there's another onion", "You'd rather find out by yourself.", "He laughs till he's got to sit down. There's another onion. You eat it together and watch the river go by, and he tells you about his disciples, all eleven hundred. He only liked the one.", "__return", { how = "teacher" } } } },
book = { "The One True Breath, Volume Two", "roadside_camp", [[It's a dreadful book.

It says to breathe through your elbows. It says to face the direction of your enemies, and there's a table to help you to work out where that is. There's a chapter on soup. Halfway through there's a drawing of a man with an arrow going in at his nose and coming out at his foot, and whoever had it before you has written in the margin: NO.

They've written a good deal in the margin. You start to read that instead.

"Not elbows," it says. "I tried. Just breathe in. Keep a little." Then, further on, in different ink: "It works. It really does. I'm in the shed and it works." On the last page there's only, "Whoever's got this next: it isn't the book. It's that you sat still for long enough to read it."

You look up. It's dark. You've been reading for hours without a lamp.

You can see every word. There's something behind your ribs, going in and out with the pages, and it's giving off a light of its own.]], {
	{ "Look at the light", "It's not a big one. It's enough to read by.", "You put the book down, open, on the grass. You put your hand flat on your chest. It's shining out between your fingers, and there's a colour in it.", STONE, { how = "book", show = "alone" } },
	{ "Write something in the margin, and shut the book", "It's only manners.", "You haven't got much room. You put, \"Under a hedge, on the road, and it works.\" You leave it on the next milestone, in its towel. By the time that you look back, somebody's already stopped.", "__return", { how = "book" } } } },
}
