-- XianKinB (v28 part 81): the white tiger and the fox. Read by XianKin, which explains the fields.
local K = {}
local IRON, CROSS, TEMPLE, SAGE, OUT, CARAVAN = "ironveil_arrive", "crossroads", "temple_arrive", "sage_encounter", "outskirts_wander", "caravan_life"

K.tg = {
name = "The Tiger of the Gate", home = "tiger_gate_peak",
rarity = "Rare", weight = 16, head = 1, pace = 1.2,
pull = [[The pull comes from a gap in the mountains, with the wind in it. It's white, and it's a long way from anywhere, and something ought to be standing there. You can tell from here. It's like a missing tooth. You think: well, I'm not doing anything.

"That one does not come up very often," says Xian's voice, very faint, above you. "Sit up straight."]],
land = { "Something Falls on the High Pass", "tiger_gate_peak", [[There's one way through the mountains, and it's not wide. There's a gate on the top of it, with no doors in, and on each side of the gate there's a lump under the snow.

You've started to get heavy. It isn't unpleasant. It's all going to your feet. Your hands have shut, and they've gone round and soft, and there's something folded up in the ends of them that you'd better be careful with. There are stripes coming up along your arms, like writing when you hold a page to a fire.

You weigh about as much as a cat. You feel as if you weighed as much as a church.

"Is that it?" somebody says, down below. It's a deep, slow, grating sort of voice.

"It's a bit small," says another.

"They start small," says the first one. "Shift over. It's going to land on your head."]],
	{ { "Land on its head", "It's made of stone. You bounce. \"Told you,\" says the first voice.", "tg_wake" }, { "Turn over, and come down on your feet", "You don't know how you did that. All four of them! You stand there up to your chin in the snow, and look about for somebody to tell.", "tg_wake" }, { "Growl at the ground", "It's more of a purr with ideas. The ground comes up anyway.", "tg_wake" } },
	will = { "Turn over", "Come down exactly where you mean to", "There's a flat place, just in the middle of the gateway, and the snow's all worn away. You don't know why it ought to be there. You look at it, all the way down, and you don't let the wind have an opinion. You land on it with all four feet at once, and the whole mountain goes thud, like a door shutting." } },
arm = { "What People Leave", "tiger_gate_peak", [[There's a ledge inside the arch where people leave things, if they've got over the pass and they hadn't expected to.

It's mostly buttons. There's a wooden leg. Right at the back, under the snow, there's what the real travellers left, and the frost's kept them as good as new: a staff with a spike on the bottom of it, a long straight sword, two short knives in one sheath, and a pair of gloves with iron on the backs.

"They're yours, properly speaking," says Left.

"They're the gate's," says Right.

"Same thing," says Left. "The last one used to get up on her back legs, if it was serious. There'd be a big woman there in a white coat. Then it'd be all over, and she'd be washing her ears." There's a grinding noise. You think that it's a stone tiger being wistful. "You want to have something put by," says Left. "You can't ask a person to wait while you look for it."]],
	{ "It's for people who get tired. That's honest.", "You drag the staff out by the thong. It leaves a line in the snow right through the gate, from the one side to the other, and neither of the stone tigers will let you rub it out." }, { "They're like paws, for people who haven't any.", "You put one foot in each of the gloves. You fall over at once. \"Suits you,\" says Right. You do believe that it means it." }, { "Whoever left that had stopped needing it.", "You lie down with the sword between your paws, and look at yourself in the flat of it. You've got one ear up. It's a very straight sort of a sword." }, { "They came over together, and they stayed together.", "The knives come out of the sheath as sweet as anything. You can see where two hands have worn the grips. You go to sleep on them, one under each side of your chin." } },
learn = { "Standing Still, for Beginners", "tiger_gate_peak", [["You're fidgeting," says Right.

You aren't. You've been sitting in that gateway since sun-up. You've only looked round twice, and one of those was a bird.

"You're fidgeting inside," says Left.

They've been sitting there for eleven hundred years, the two of them, and they've got the hang of it. "It's all in the breath," says Left. "Not that we've got any. You breathe in the mountain. Not the air. Anybody can have the air. Then you breathe out the air, and you keep the mountain."

"How much of it?" you say.

"Start with a pebble," says Right.

So you do. You breathe in, and it's cold, and it's thin, and behind that there's something that isn't either. It's old. It's got no hurry in it at all. You feel it come up through the pads of your feet, and it gets to about your ribs, and it stops there, and the bird comes back, and lands on your head.

"There," says Left. "Now what've you got?"]],
	{ { "Ask them to watch, and go right down into it", "They haven't had anything new to look at for eleven hundred years.", "\"Go on,\" says Left. \"We're not going anywhere.\" You shut your eyes. You follow that pebble all the way down, to see what sort of hill it had come off.", "GO", { how = "sect", sect = "the Gate on the high pass", show = "crowd" } }, { "Say \"nothing\", and try it by yourself, later on", "You'd only feel silly.", "You go round to the far side of the rock, where the wind doesn't come. You put your chin on the stone. It's just you, and whatever it is.", "GO", { how = "sect", sect = "the Gate on the high pass", show = "alone" } }, { "\"A pebble,\" you say. It's enough for today", "It is, too. It's a very nice one.", "\"A pebble!\" says Left. \"First go!\" says Right. They go on about it until it's dark. You sit there with a bird on your head, and you don't fidget at all.", "__return", { how = "sect", sect = "the Gate on the high pass" } }, { "There's the bird again", "You were so close.", "You're round the rock and halfway up a cliff before you've noticed. \"It'll come,\" says Left, behind you. \"She chased butterflies,\" says Right. \"For years.\"", "__return", { later = true } } } },
who = "You've seen everybody who's ever gone by, and you've no idea where they were going.\n\nSo you ask the postman. He sits down on his bag in the lee of the gate, and gets out his cheese. He's got the whole country in his feet, he says; he only needs to think of a town, and one of his corns will tell him the way.",
shape = "You slept in a hay barn, on the way down, and woke up because somebody was snoring. It was you. You'd got a nose for it.\n\nIt's a person's body, and there's plenty of it. The hair's white, with some black in it that goes in stripes, and you'll have to remember not to wash your ears where anyone can see. You borrowed a coat from behind the barn door. You left them a very large trout.\n\nThe tiger's sitting down, that's all. It's inside, in the gateway, looking out. It'll get up when it's wanted.",
ask = { "Ask the stone tigers what's going on", "They've had nobody to tell for sixty years, except for each other.", "\"She wants to know what's going on,\" says Left. \"Does she?\" says Right. \"Or he?\" \"It's all the same to a gate,\" says Left. They both think about where they ought to begin. The sun's moved a good way before they've decided.", {
	{ "\"What is this place?\"", "\"Tiger Gate,\" says Left. \"It's the only way over. That's the barley country, down on the one side, and that's the salt country, down on the other. They don't get on.\" \"They don't know each other,\" says Right. \"It's the same thing,\" says Left." },
	{ "\"What happened to the last tiger?\"", "There's a long pause. \"She got old,\" says Right. \"She'd sit where you're sitting. One night she said that she was just going to stretch her legs. We could hear her going up. She'd a very nice tread.\" \"That's sixty years back,\" says Left. \"The mountain's not been the same.\"" },
	{ "\"How strong am I?\"", "\"You weigh about as much as a bag of apples,\" says Right. \"There's steps to it,\" says Left. \"We've heard them talking, as they go by. Mortal Shell, Awakened Body, Qi Condensed, Foundation Forged, Meridian Opened. There's more, higher up, and ten small ones in every big one. You've started on the second, for having claws. You'll climb a bit quicker than people do. It's the mountain; it gets in.\"" },
	{ "\"What do I do first?\"", "\"You sit in the gate,\" says Left, \"and you get something true out of everyone who comes by.\" \"The hill's gone hollow,\" says Right. \"It wants filling up again, before it falls in on somebody.\" \"How many?\" you say. They both think. \"More than it's got,\" says Left." },
	{ "\"What's that note, from the north?\"", "\"We'd thought that it was us,\" says Left. It sounds embarrassed. \"It gets in the stone. There's a throne up that way that's been shut since before we were carved, and there's something under it, asleep.\" \"It began to sing in the spring,\" says Right. \"I don't care for it. It's never the same note as the wind.\"" } } },
ch = {
{ "tg_wake", "Between Left and Right", "tiger_gate_peak", [[You wake up in a gateway, with your back against one stone tiger and your feet against another.

You're a cub. You're white, with stripes that haven't quite made up their minds. You've got paws like boxing gloves, and a tail that does what it wants to. There's a mountain going up on the left of you, and there's a mountain going up on the right, and there's a road coming up out of the clouds, and it goes under you, and down into the clouds on the other side.

There isn't anybody else. There's a very great deal of sky.

"It's looking at me," says the tiger on the left. Its mouth doesn't move. It's got a robin's nest in it.

"It's going to cry," says the one on the right.

"You're not going to cry, are you?" says Left. "Only, it freezes."

You had been going to. You've got no mother here; you've worked that out. You've got two statues, and a view. Then something says "Meh," quite close behind you, in a voice like an old boot.]],
	{ { "Turn round, very slowly", "It's a goat. She's grey, and she's enormous, and she's got one horn. She looks at the claws, and at the teeth. She looks at your nose, that's running. \"Well, I've had worse,\" says the goat, and she sits on you, to get you warm.", "tg_goat", 3 }, { "Stay exactly where you are. It's your gateway", "\"Oh, very good,\" says Left. \"Did you see that? It's stood its ground.\" \"It's fallen over,\" says Right. \"It's fallen over on its own ground,\" says Left. They both start telling you things at once, and none of it's about how to get dinner.", "tg_law", 2 }, { "Cry", "It does freeze. But somebody hears. There's a crunch, crunch, coming up through the cloud, and somebody blowing on their fingers, and a man in a blue cap comes round the bend with a big bag, and says, \"Hello! Who's put you out?\"", "tg_post", 1 } },
	wait = { "Find a rock that's in the sun, and lie on it", "There's one just off the road. It's flat, and it's the right size. It's as though somebody'd been keeping it warm.", "tg_p_rock" },
	will = { "Stay exactly", "Don't cry", "It's all lined up behind your eyes. You're as small as you've ever been, and the sky goes on for ever. You sit up. You put your two front feet together. You look down that empty road as though you'd been told to; and you go on looking till it's gone back to wherever it is that it comes from." } },
{ "tg_goat", "Brought Up by Goats", "tiger_gate_peak", [[Her name's Auntie Crag, and she's had nineteen kids, and she says that you're not even the oddest.

You learn to be a goat. It's that or be hungry. You learn how to stand on a thing the size of a saucer with four feet. You learn which moss is worth it. None of it is, you find; but you don't like to say so, and there's a stream with trout in.

The kids think that you're very slow. You can't butt. You haven't got the head for it. When you all play King of the Rock you lose, every time, to somebody called Biscuit.

Then it's autumn, and you're all of you lying out along the ledge, and there's a shadow comes over. It's an eagle, the big sort. It's looking at Biscuit. You see every goat on that ledge go flat.

You stand up. You hadn't decided to. And you open your mouth to say "Meh". It isn't "Meh". It goes right out across the valley, and it hits the mountain on the other side, and it comes back.

When you look round they've all moved a bit away from you. It isn't very far. It's about as far as you could jump.]],
	{ { "Sit down, and make yourself small", "You put your chin on the rock. You don't move for an hour. Then there's a clip, clip, clip, and there's Biscuit. He butts you, right in the ear, as hard as he can. \"King,\" says Biscuit.", "tg_law", 5 }, { "Ask Auntie Crag what you are", "\"I knew what you were,\" she says. \"I'm old. I'm not blind. I thought, if it's brought up with goats it'll think twice.\" She gives you a push with the one horn, up towards the gate. \"Go on. They've been wanting to tell you for months.\"", "tg_law", 3, { insight = 3 } }, { "Go off up the mountain, where there's nobody to frighten", "You go up till there's no more grass. You can walk on snow as if it had been told to hold you. Over your head it's piled up on the shoulder of the mountain, hundreds of feet of it, blue underneath. It makes a noise as you go by, like somebody turning over in bed.", "tg_shrug", -1 } },
	wait = { "Say \"Meh\", as well as you can", "It's not very good. They come back, by and by. You're careful after that. There's a rock by the road where a big goat can lie, and not trouble anyone.", "tg_p_rock" },
	will = { "Sit down", "Say it to the eagle, and not to them", "It's all one big noise, and it wants to go everywhere. You get hold of it. You point it. It goes up out of that ledge like a thrown stone, and there's not a goat that's so much as flicked an ear; and the eagle folds up in the middle of the air with an expression of extreme surprise, and remembers something that it had to do in the next valley." } },
{ "tg_law", "The Old Toll", "tiger_gate_peak", [["It's quite simple," says Left. "They come up here, and you ask them for something true."

"And they say it," says Right.

"And then you let them by," says Left. "That's all it's ever been."

You'd thought that there would be more biting.

"Everybody who's going over a mountain's got something that they're not saying," says Left. "It's the height. You can see your own house from here. So they'd stop, and she'd look at them, and it'd come out. It might be only small. I don't like my brother's wife. I never wanted to be a baker. And she'd say thank you; and they'd go down the other side a good bit lighter."

"It goes in the stone," says Right. "All of it. It's what holds the mountain up."

"She's sixty years gone," says Left. "They just walk through, now. They talk about the weather. It's hollow, under here. You can hear it, if you put your ear down."

You put your ear down. You can hear it.]],
	{ { "Sit in the gateway, and wait for somebody", "It's four days. Then there's a cap coming up through the cloud. You stand up. You've practised. \"Stop,\" you say. \"I want something true.\" And the postman puts down his bag, and thinks about it, and goes as red as a plum.", "tg_post", 4 }, { "Tell the mountain something true yourself", "You feel a fool. You put your mouth to the crack. \"I miss my mum,\" you say. It goes down, and down. And after a while there's a sound comes up from a very long way below; and it's the same as when somebody sits back in a chair.", "tg_shrug", 5, { insight = 4 } }, { "\"What if I just want them to go away?\"", "\"You can do that,\" says Right, slowly. \"It's a gate. There's two things that a gate does.\" Neither of them says anything else for the rest of that day.", "tg_army", -5 } },
	wait = { "It sounds like a lot of work", "\"It's mostly sitting,\" says Left. But there's a rock that's better for that. You can see the gate from there. If anybody wanted you, they could say.", "tg_p_rock" },
	will = { "Sit in", "Fill in some of the hollow", "It's a huge, dark, patient sort of emptiness. There's sixty years of nobody saying. You can't fill that. You lie down on the top of it, all the same, all forty pounds of you, and you think of every true thing that you know. You start with the small ones. By the morning there's one less crack." } },
{ "tg_post", "The Man With the Bag", "tiger_gate_peak", [[His name's Wen, and he's gone over this pass twice a week for thirty-one years.

"There's no post, by rights," he says. He's sharing his cheese with you. "They're not on speaking terms, the salt and the barley. It was something about a bridge. But there's people who married across, before. There's grandmothers." He pats the bag. "So it's not post. It's only me, going for a walk, and I happen to have some things in a bag."

You look at him. You've been told how to do it. You only look, and you wait.

He laughs. Then he doesn't. He turns the cheese round.

"I can't read," says Wen. "Thirty-one years. I know them by the shape. They'll say, what's she put? Read it out for me, my eyes are bad. And I make it up." He's looking at his boots. "I make it nice. I say, she's well, and she's thinking of you. I don't know what they put! It might be anything. I might've been telling them wrong for the whole of thirty-one years."

There's a long, low rumble under the road. It's the mountain, and it sounds as if it had eaten something that it liked.]],
	{ { "\"Give me one. I can read.\"", "You'd forgotten. It's nearly all you've got left from before. You hold it down with a paw. \"She's well,\" you read. \"She's thinking of you.\" You read the next, and the next. They're all just the same, near enough. He's got his cap over his face.", "tg_valley", 6, { insight = 4 } }, { "\"Thank you,\" you say, and let him through", "He stands there for a bit on the far side. He gives a sort of hop. He goes off down the road swinging his bag, and he's whistling; and you can hear him, coming up through the cloud, for nearly an hour.", "tg_army", 4 }, { "Go with him, and carry the bag", "He says that he couldn't possibly. He's got it off his shoulder before he's finished saying it. It's a town a day, and there's soup in most of them. You didn't know that there were so many kitchens. Nobody's ever told you that you could stop.", CARAVAN, 3 } },
	wait = { "Eat the cheese", "It's good cheese. He looks at you a little longer, in case there's something else. Then he goes on by. He leaves you the rind. You take it over to the rock.", "tg_p_rock" },
	will = { "\"Give me one", "Hear what he isn't saying", "He's stopped. You could leave it there. You go on looking, and you're not hard about it; you hold it open, like you'd hold a door for someone with their arms full. \"And I've got one of my own,\" he says, at last. \"In the bag. It's to a woman in the salt country. I've had it nine years.\"" } },
{ "tg_shrug", "The Mountain Shrugs", "tiger_gate_peak", [[It isn't anybody's fault. That's what you'll tell them, after.

There's a crack like a plate breaking. You look up. The whole of the white shoulder of the mountain has got a line drawn across it, quite thin, as if it'd been done with a ruler; and everything that's under the line is starting to move.

It doesn't look fast. It looks like a tablecloth, sliding off.

There are people on the road. It's a wedding; you can hear the bells. It's somebody from the salt side who's marrying somebody on the barley side, and they've waited for the thaw, and they've brought their aunts. There's thirty of them, and an ox in a hat. They've stopped just under the bend, to take off their scarves.

"Oh, no," says Left.

"It's sixty years' worth," says Right.

You've got just about as long as it takes to say it.]],
	{ { "Roar at the people", "You've only got the one voice, and you use the whole of it. It says GET TO THE GATE. There isn't a creature on that road that waits to find out who's talking. The ox is first. They're all in under the arch, on top of each other, when it goes by behind them like the end of the world, in white.", "tg_valley", 8 }, { "Roar at the mountain", "\"I'M HERE!\" you shout. \"I'm HERE, all right? There's somebody HERE!\" And it stops. You'd never have believed it. It hangs there over the road, with little bits trickling off the edge. It lets out a breath. Then it goes, very slowly, down the other side.", "tg_law", 7, { insight = 3 } }, { "Dig", "It's too late for anything else. It's gone quiet; and there's a flat white field where there was a road. You put your nose down. There's one. You dig. There's another. You're a very good digger, it turns out. By midnight you've got all thirty, and the aunts; and somebody's crying, and it's because there's an ox still. You go back for the ox.", "tg_army", 9, { body = 1 } } },
	will = { "Roar at the mountain", "Hold the line where it is", "It's as thin as a hair, and it's got half a mountain hanging from it. You don't touch it. You put all of yourself up there, along the length of it, and you say: wait. You can feel each separate flake wanting to go. You hold them while thirty people and an ox walk by underneath and argue about hats." } },
{ "tg_army", "Nine Thousand Boots", "tiger_gate_peak", [[You feel it before you hear it. It's in the stone: boom, boom, boom, all at once.

They come up out of the cloud in rows. They're in barley-coloured coats, with nine thousand pairs of good boots. They've got ladders. In front there's a grey-haired woman on a grey horse, and when she gets to the gate she puts up one hand, and it all stops, right back down the mountain, like a sneeze that's changed its mind.

"I'd heard there was a tiger," says General Ao. She gets down. She stands where the post stands. She's got a tired, clever, reasonable face. "I'll need to come through, in the morning. I'd sooner do it with your leave."

"What for?" you say.

"There's an army coming up the other side," she says. "They say it's because there's an army on this side." She's looking at the flat place where the snow's worn away. "I've got a flag being made," says the General. "It's got you on it. They'd follow that. You could come and see."

There's a boy in the front row, holding up his ladder. He's got it on his bad shoulder. He's looking at you as though you were the first good thing that he'd seen for a month.]],
	{ { "Go down to the camp, and see the flag", "It's silk. It's a big, white, angry thing, with its mouth open. You've never in your life looked like that. All the soldiers have got up. They've taken their hats off. It goes to your head a bit; it would to anyone's.", "tg_banner", -3 }, { "\"What's the toll?\" she asks. \"Something true,\" you say", "She laughs. She opens her mouth, and she shuts it. She looks over her shoulder at the nine thousand. \"Ask me in the morning,\" says General Ao. You sit down in the gate. It's a long night. You can see fires, on both of the sides.", "tg_gate", 4 }, { "Go and see who's on the other side", "\"You'll not find any devils,\" she says. \"I've looked.\" It's as if she wished that you would. You go down in the dark by the goat road, very quietly, and you've got snow between your toes.", "tg_valley", 3 } },
	wait = { "It isn't your quarrel", "You go back over to the rock. It's still warm. You can hear them, all night, going by.", "tg_p_rock" },
	will = { "\"What's the toll", "Make nine thousand people hear one boy's shoulder", "It hurts. He's not said so. You look at it. You go on until the man next to him looks at it, and the man next to that; and it goes back along the row like wind on barley. By the time that it's got to the end of the line there's not one of them who isn't thinking about something that aches." } },
{ "tg_banner", "The General's Tiger", "gate_camp_war", [[They've given you a tent. It's got a rug in it, with a tiger on.

You ride in front, now. You don't ride; you walk, and she rides next to you. When you go by they cheer. They've made up a song. It's got your teeth in it, and your eyes, that are like lamps, and how there's nobody can stand in front of you. It's a good tune. You've caught yourself humming it.

It's only that you'd like to know what you've done. You haven't done anything. You've been fed.

You go for a walk round the fires, in the evening, when the cheering's stopped. The boy with the ladder's writing a letter. He's got his tongue out. "How d'you spell 'glorious'?" he says to you; and he sees who he's asked, and drops the pen.

"What do you want to tell them?" you say.

He looks at the page. "That I'm cold," he says, "and that I don't know what it's for." He rubs it out. "You can't put that," says the boy. "Not with you here."

The flag's cracking away over your head in the wind, with its mouth open. It's a very good likeness. It gets more like you every day.]],
	{ { "Take the flag down", "You do it with your teeth. It tears. There's nine thousand people come out of their tents to see what that noise was, and there's a tiger, sitting in the firelight, with its own face in its mouth. \"I'm going back to the gate,\" you say. \"You can come or not. It's a mile.\"", "tg_gate", 6 }, { "Fight the General's champion for it", "\"If you want to stop them you'll have to do it in front of them,\" says General Ao. She almost sounds as though she hoped. They make a ring. The person in the white coat that's been sitting inside you all this time gets up, and rolls back her sleeves; or his.", "tg_gate", 1 }, { "Learn the second verse", "It's about what comes after. There's a palace in it. They've begun to say that the mountains weren't meant to be a wall, they were meant for a stair. You hold up your head. It's easier if you keep your mouth open.", "tg_end_banner", -10 } },
	wait = { "Go back to your tent", "It's a very soft rug. You lie down on yourself. In the morning they bring you your breakfast, and there's a cheer.", "tg_end_banner" },
	will = { "Take the flag", "Be smaller than your picture", "They're all looking at the big one. It's so much easier to look at. You sit down in the mud under it, and let them see what's there: one ear up; a scar off a goat. It's a dreadful feeling. It's like taking off your clothes at a wedding. And somebody laughs, but it's kind; and somebody else says, \"It's only young.\"" } },
{ "tg_valley", "The Other Side", "salt_valley", [[It smells of salt, and of drains, and there's washing out.

You go down through the back gardens. You'd thought that it'd be different. There's a woman banging a pot and calling somebody in. There's a dog that you'd rather not talk about. Behind the school there are eight thousand people in salt-coloured coats, sitting in rows, and they've got ladders.

You can hear their officer. He's an old man with a cold. "They're coming up the barley side," he's saying. "They've got a tiger. It's as big as a house. It's got eyes like lamps."

You're under a hedge. You look down at yourself. You've got a burr on your nose.

"Why are they coming?" says somebody in the front row. It's a girl. She's got spectacles, and a coat that's too long for her.

"Because of us," says the officer, and he sneezes.

There's an old lady on a step just by you, shelling peas. She hasn't screamed. She moves the bowl up a bit, to make room. "I had a letter from my sister, over there," she says. "She's well. She's thinking of me." She splits a pod. "I don't suppose that you go back that way?"]],
	{ { "Say yes, and take the answer with you", "It's not only hers. She goes and knocks next door. By midnight there's a sack of them, and the postman, who'd been having his supper, and has got gravy on his chin. You go back up by the goat road, the two of you, and you've got the whole valley between your shoulders.", "tg_gate", 8 }, { "Walk out in front of all eight thousand, and sit down", "There's a scream or two. Then it goes quiet. They look at you. You look at them. You've still got the burr. \"It's not very big,\" says the girl in the spectacles. \"No,\" you say. \"I'm sorry. Who told you that I was?\"", "tg_gate", 6, { insight = 3 } }, { "Keep going. There's more than two sides to a mountain", "You help her with the peas first. Then you go down through the rest of the town, and out on the road at the bottom. You're the only thing on it. Everybody else is looking up.", CROSS, -1 } },
	will = { "Walk out", "Carry what they're both afraid of, and don't give it to either", "It's the same thing. It's got the same shape, and the same teeth. You could carry it up to the General, and she'd have her battle by breakfast. You take it in your mouth like you'd take a kitten. It's heavy, and it kicks. You bring it up to the top of the pass, and you put it down in the snow; and there's nobody there to feed it." } },
{ "tg_gate", "The Gate at Dawn", "tiger_gate_peak", [[It gets light from the top down.

You're in the gateway. There's a barley army to the left of you, right down into the cloud, and there's a salt one on your right. They've all got their ladders. They can see each other's breath. There's about forty feet in it, and you're the forty feet.

You've washed your ears.

"This is it, then," says Left, under its breath.

"It's hollow right through," says Right. "I can feel it. If they all come on at once there's not going to be a pass. There'll be a hole."

General Ao's on her grey horse, and the old man's got a handkerchief. Neither of them's looking at the other one. They're both looking at you. Everybody is. There are seventeen thousand people here; and there isn't one of them who wants to be the first to put a foot down.

You think, someone ought to say something. You look round for who.

There was a flat place here with the snow worn off, before you ever came. You're sitting on it.]],
	{ { "\"Stop. I want something true. From all of you\"", "It takes them till the evening. The boy goes first. \"I'm cold,\" he says, \"and I don't know what it's for.\" The girl in the spectacles says, \"Me neither.\" And it goes back, and back, down both of the sides; and you can feel it going in under your feet, one after another, like people coming home.", "tg_end_open", 12 }, { "Shut the gate", "You've never tried it. You put your two front feet on the rock, and you tell it that they've none of them got anything to say to each other. You tell it that nobody's coming through here ever again. And the mountain puts its two hands together. It does it gently. There's plenty of time for everyone to run.", "tg_end_shut", -4 }, { "Tell them where the humming's coming from", "\"You can all hear it,\" you say. \"You've each been thinking that it's the other lot.\" They listen. Nobody's ever asked them to be quiet at the same time. It's from the north. They look north, all seventeen thousand, and somebody'd better go and see. You're the one who's standing up.", CROSS, 5, { insight = 3 } } },
	will = { "\"Stop", "Be a gate", "There are two ways to stand in a gap. You can be the thing that's in the way. You take a breath, and you keep the mountain, and you find the other one. You stand there so open that the wind goes through you, and every single person on that road can see straight through to who's on the far side. It's somebody in a coat, holding a ladder." } },
{ "tg_p_rock", "The Warm Rock", "tiger_gate_peak", [[It's a very good rock.

It gets the sun from ten until four. You can see the gate, and you can see the road. You've got big. People used to stop when they saw you, and go white, and hold on to each other. Then they saw that you didn't get up. Now they say, "There's the tiger," and they go on talking.

You hear a good deal. It's surprising what people say when they think that you're scenery. There's one who's going to leave his wife. There's one who's found a lump. They come up to the gate, and they slow down, each of them, just there, by the flat place; and they look at it as if there ought to be someone on it. Then they do up their collars, and they talk about the weather.

There's a crack in the arch. It wasn't there last year.

It's evening, and there's a man sitting on his bag, and he's got a blue cap on. He's quite old. He's not talking to you. "I only wanted to tell somebody," says Wen. He's looking at the gate. "I'd got it all ready. It's silly. You get up here, and you think that there'll be somebody."]],
	{ { "Get up", "It's a long way up. You've got pins and needles in all four legs. You walk over there, and turn round, and sit down on the flat place. It fits. \"Go on,\" you say. He's staring at you. \"I'm listening. I should have said so before.\"", "tg_post", 6 }, { "Ask him what's wrong with the arch", "He jumps about a foot. \"It's the weight,\" he says, when he can. \"It's getting to be too light. My gran used to say.\" He looks at you, and at the two stone tigers. \"They'd know,\" says Wen. \"If anyone's ever asked them.\"", "tg_law", 3, { insight = 2 } } },
	wait = { "Shut your eyes. He'll go in a minute", "He does. You hear him put the bag back on. It's still warm, just here, where the sun was.", "tg_end_rock" },
	will = { "Get up", "Get up as if it were the first morning", "There's fifty years of lying down on top of you. It isn't heavy; that's the worst of it. It's like a quilt. You put your mind under one corner. Every hair on you wants to stay. You lift; and there's cold air comes in, and you'd forgotten it, how it smells of snow, and of somebody's cheese, and of everything that might be going to happen." } },
},
ends = {
tg_end_open = { "One True Thing", "tiger_gate_peak", text = [[There's a queue tonight. There generally is.

They've built an inn. It's half on the barley side and half on the salt side, and there's a line on the floor of the bar, and nobody can remember what it's for. There's soup. They let you lie by the stove when it's bad out, as long as you don't mind the goats.

But you like to be in the gate for sundown. It's when they come. They've got a look, you'd know it anywhere. They walk up as if they were only passing. They've done up their collars.

"Something true," you say.

You've heard it all. You've heard worse than you'd have thought, and there's not much of it that you'd not have done. They look at the ground, and it comes out, and it's got a bit of a tremble in it. You say thank you. You've never told anybody. It goes in the stone.

{m}

It's solid now, right through. Left says that you could drop a moon on it.

{a}

The last one tonight's a small boy. He's on his own. He's got a blue cap on, that's far too big for him, and a bag, and he's trying to look as though he did this twice a week.

You look at him. You wait.

"I'm scared of tigers," he says.

"Thank you," you say. "So am I, a bit. I was brought up by goats."

He thinks it over. You can see it doing him good. He comes and stands next to you, in the gate, quite close, with his hand not quite on your back; and the two of you look down at all the lights coming on, on the one side, and on the other side, one after another, the same.]],
	m = { { "tg_post_1", "Wen learned to read. You taught him with a claw in the snow. It took all winter. The first letter that he ever read right through was one that he'd been carrying for nine years; and it was in his own bag; and he'd had somebody else write it for him; and he said that it wasn't bad." }, { "tg_shrug_3", "There's an ox who won't go by without stopping. It hasn't got anything to say. It just likes to stand there for a while, in its hat." }, { "tg_banner_1", "The General runs the inn. She's got the flag up over the fire, and it's been mended. Somebody's sewn its mouth shut, and given it a burr." } },
	x = { "Carry his bag as far as the bend", "He says that he couldn't possibly. It's off his shoulder before he's finished. They're all the same." }, y = { "Tell the mountain one of your own", "You put your mouth down to the stone, where there used to be a crack. \"I'm happy,\" you say. You can hear it going down. It goes on for a long time." },
	wake = "You'd have sat there till you were stone. But they've all been saying the same thing, lately, the ones who come over from the north: they say, \"I can't sleep. It's that noise.\" You've told yourself that it isn't your gate. \"There's two of us,\" says Left, one evening. \"We can manage. Go and ask it for something true.\"" },
tg_end_shut = { "The Shut Door", "tiger_gate_peak", text = [[It's very peaceful. You'll say that for it.

There isn't a road. There's a place where there was one. It goes up on the barley side as far as a wall of rock, and on the salt side it goes up as far as the back of the same rock, and you're on the top. There's grass. Nobody comes.

There wasn't a war. You think about that a good deal. There were seventeen thousand people who'd got up that morning not expecting to see another one, and they'd all gone home. They'd had to. You did that. They'll have got old by now. They'll have got grandchildren, and their knees will hurt; and that's you, that is, that's all you.

{m}

Sometimes you can hear them. If the wind's right there'll be a bell, down there on the one side, and there'll be a bell on the other. They're a little bit apart. You've thought, if somebody told them, they could get it so that they'd ring together.

{a}

There's something on the wall.

You've only just seen it. You lean out over the edge to look. It's on the salt side, a long way down, where the road stops: it's a basket. There's a letter in it. There's an old, old person sitting next to it on a rock, with her spectacles pushed up; and she's got a ladder. It isn't nearly long enough. She's leaned it up on the cliff all the same.

You look over on the barley side. You don't know why.

There's a man there. He's got one shoulder higher than the other. He's got a ladder, too.

You can see them both, from up here. They can't see each other. You're the only one in the whole world who knows.]],
	m = { { "tg_law_3", "\"There's two things that a gate does,\" Right had said to you, once. It's never said anything since. They're down in there somewhere, the both of them, in the dark, in the rock; and you hope that they're next to each other." }, { "v:tg_goat", "Biscuit comes up. A goat can get anywhere. He's got a beard. He butts you in the ear, and he looks about at all that grass, with nobody on it. \"King,\" he says. He doesn't say it as if you'd won." } },
	x = { "Go down and get the letter", "It's a very long way, for an old tiger. You carry it up in your mouth. You carry it down on the other side. \"She's well,\" you tell him, when you've got your breath. \"She's thinking of you.\"" }, y = { "Put your ear to the rock", "It's not hollow. It's only quiet. You put your paw flat on it, and give it a push, just to see; and somewhere a long way in there's something that grates, and shifts, and says, \"Is that her?\"" },
	wake = "It takes you eleven years to open it, and it had taken one morning to shut. It's only as wide as a basket. But there's a wind comes through, and it's from the north, and it's humming; and you think, there's another one. There's another poor fool who's shut themselves up in a rock, and can't find the way to say so." },
tg_end_banner = { "The Tiger on the Flag", "gate_camp_war", text = [[They need you at nine, for the parade.

You've got people who see to it. There's one who does your stripes; they've gone a bit grey, and she puts some black on them. There's a man who carries your collar on a cushion. It's got a lot of gold on it. It has to be quite big, now, to look small.

They've got the salt country, and they've got the river towns, and there's something going on with an island. It's always very nearly the last one. There's a flag on all of it. You've seen yourself on the front of a bank.

You haven't got to do anything. You've never had to bite a single person. You just go along in front, and you keep your mouth open, and they do it all themselves, behind you. It isn't as if you'd asked them to.

{m}

There's a place in the parade where you go by the old soldiers. They're in chairs. They're supposed to cheer, and mostly they do. There's one of them who never does. He's got one shoulder higher than the other. He looks at you, every year, quite politely, as though you were somebody who'd said that they'd write.

{a}

You're tired, tonight. You lie down on the rug. It's worn through, just at the face.

They've left the window open. It's snowing on the city. You can see the mountains from here, very small and white, and there's a gap in the middle of them, and it looks like a missing tooth.

You think: something ought to be standing there.

You try and shut your mouth. It's an odd thing. It's been open for such a long time that you can't quite remember how it goes.]],
	m = { { "v:tg_post", "There's no post. There's a Ministry. It's got a marble front; and there's a blue cap in a glass case, with a card, to show how it used to be done." }, { "v:tg_valley", "The peas come up from the salt side in tins. There's a picture of an old lady on them, smiling. It's not her. You'd know." } },
	x = { "Go and stand in the gap", "You leave the collar on the rug. There's nobody on the stairs. It takes you nine days, and nobody stops you, because none of them knows you. You're a good deal smaller than they'd thought." }, y = { "Ask the old soldier what he'd wanted to write", "He's not surprised to see you. He moves his chair up. \"That I was cold,\" he says, \"and I didn't know what it was for.\" He looks at you. \"You're cold,\" he says. He gets a blanket." },
	wake = "They'd never let you go. So you don't ask. There's a toy tiger in a shop window, as big as a horse, all wool and buttons; and you put the collar on that, and they take it out at nine, and nobody can tell. By then you're a long way up the north road in the snow, with your mouth shut." },
tg_end_rock = { "The Rock by the Road", "tiger_gate_peak", text = [[You can't have slept through it. You'd have thought that a thing like that would have been loud.

You'd shut your eyes, that's all. It was a nice evening. And when you opened them there wasn't an arch. There was some stone lying about, with the snow coming down on it. There was a bird's nest upside down.

It'd been getting lighter for years, people said. They'd walked about in it with their hats off. They said that it was sad, really, somebody ought to have done something; and one of them had looked round, and he'd seen you. He hadn't said it to be nasty. He'd said, "I suppose it was here the whole time."

{m}

They go round by the south these days. It's three weeks longer. You get a hawk, now and then.

It's a good rock. You've got it worn to just your shape. You've lain here for so long that there's moss come up over your feet, and it's not at all uncomfortable; and it's been a good few winters since you could say, quite honestly, where you stopped and it started.

{a}

You think about the things that they'd said. You've got them all. That's the funny part. You'd never missed one. There was the man with the lump, and the one who hadn't wanted to be a baker. You'd heard every word, and you'd lain here with your eyes shut, and they'd thought that there was no one there.

It's getting dark. There's somebody on the old road. They must have got lost. They're coming up through the snow, all bent over, feeling with a stick; and they get to where the gate was, and they stop.

They look at the flat place. They look all about.

"Hello?" they say.]],
	m = { { "tg_wake_1", "The old goat had sat down by you, at the end. She'd not been able to manage the ledge any more. \"I had nineteen,\" said Auntie Crag, \"and you were the only one of them who could've been anything you liked.\" She'd been quite cheerful about it." } },
	x = { "\"Hello,\" you say", "It comes out like a boulder moving. There's a yell. There's a stick goes flying. \"I'm sorry,\" you say. \"I'm so sorry. Don't go. It's something true, isn't it? Go on. I've got all night.\"" }, y = { "Move one foot", "It's the front one, on the left. The moss tears. It's extraordinary how much noise it makes. You'd thought that it was a part of the hill, and it's got toes." },
	wake = "You see them down safe on the other side. You're stiff as a gate. You ought to go back up. But they'd told you why they'd come by the old road, when there's a new one: they'd been following a noise. You turn your head till you've got it. You haven't lain down since, not in the sun. You don't trust yourself." },
} }

K.fo = {
name = "The Fox Who Read the Wishes", home = "lost_wish_shrine",
rarity = "Uncommon", weight = 25, head = 1, pace = 1.05,
pull = [[The pull is one small lamp in a very large wood, and a smell of fried bean curd. Somebody's left it on for someone. You can't think why that should get you by the throat. Your ears go up. You hadn't used to be able to do that.

"Ah," says Xian, from a long way off. "One of those. Count your fingers, afterwards."]],
land = { "Something Falls Into the Wish Box", "lost_wish_shrine", [[It's a small shrine, and it's falling down. There are red posts, and there are steps with ferns in them, and there's a box in front with a slot in the lid.

You've got your eye on the ferns. They look soft.

You're getting narrow. Your nose has gone on ahead to see what there is. There's a thing coming out of the bottom of your back, and you try to look round at it, and it goes the other way; and you go round after it, and you both of you go round, all the way down through the clouds, like a sycamore seed. It's a tail. It's got a white end. It's the best thing you've ever had.

You're the same colour as a biscuit. You're about as long as a loaf. And you see, with great clearness, that it isn't going to be the ferns; and that the slot's not wide; and that you're going to go through it like a letter.]],
	{ { "Breathe in", "You go through without touching the sides. It's very neat. You wish that somebody had seen.", "fo_wake" }, { "Hold on to your tail", "It's a comfort. You hold on to it with everything that you've got, and you're still holding on to it at the bottom.", "fo_wake" }, { "Make a wish", "Well, you're going past. \"I'd like not to be on my own,\" you say. It goes in ahead of you, and lands with the others.", "fo_wake" } },
	will = { "Make a wish", "Decide which of you is the real one", "There's a hand, and then it's a paw. Then it's a hand. Whatever it is that you're turning into doesn't mind; it could be anything; and it asks you, quite pleasantly, what you'd like. You could lose yourself in there. \"Me,\" you say. \"I'll be me, please. The rest can be a fox.\"" } },
arm = { "Behind the Bean Curd", "lost_wish_shrine", [["You'll be wanting something for your hands," says Grandmother Russet. "When you have them."

There's a loose board at the back of the shrine, behind where people leave the bean curd. She gets it up with her teeth. "We don't steal," says Grandmother Russet. "We mind things. If nobody comes back for a hundred years, then we've minded them long enough."

There's a walking stick, and it's got a sword's worth of weight in it. There's an actual sword, very slim, that was somebody's best. There are two daggers as thin as willow leaves. And there's a pair of gloves, in grey silk, with nothing whatever about them that you'd notice, and you notice that.

"A fox doesn't fight," she says. "A fox isn't there. But there's days when you've got to be somewhere, and be it on two legs, with your sleeves rolled up. I've had four of them. I didn't enjoy it." She pulls one ear. "I'd have enjoyed it less without a stick."]],
	{ "She said it with a sort of fondness.", "You take the stick. It's hers; you can smell it. \"Now then,\" says Grandmother Russet, sharply. \"That's got a hundred years on it at the least.\" She's looking out of the window. She's very pleased." }, { "There's nothing there. That's the point of them.", "You put the gloves on over your paws. There's nothing to see, and you go to pick up a bean, and it's in two halves. \"Ah,\" says Grandmother Russet. \"I'd wondered what those did.\"" }, { "It was somebody's best. You'd like to be worth it.", "There's a name on the sword, and it's worn right down. You don't make one up. You say, \"I'll mind it for you.\" It slides back into the sheath by itself, with a click, as if that was the right answer." }, { "They hardly weigh a thing.", "You pick up one of the daggers, and you've got them both. You put it down, and you've put down neither. It takes you most of the evening to find out where they are when you're not looking." } },
learn = { "The Leaf Trick", "lost_wish_shrine", [["Put the leaf on your head," says Grandmother Russet. "Now be a teapot."

You shut your eyes, and think about teapots. When you open them there's a fox sitting there, with a leaf on its head.

"You're trying to be the outside of it," she says. "It's no good putting on a spout. What does it do, a teapot?" You say that it pours. "What's it like, though, being one? It's full, and it's hot, and it's waiting till it's wanted." She breathes in. All eight of her tails go up like smoke. "You breathe in what it is. It's in the air. Everything leaves a bit of itself lying about. You breathe that in; and when you breathe out again, you don't let all of it go."

You try. It's not a teapot that you get. You breathe in, and it's the shrine, and the rain on it. It's all of those bits of folded paper, wanting and wanting. It goes right down inside you. It sits there and it glows.

"Oh," says Grandmother Russet. She's stopped being cross. "You're not a teapot at all, are you?"]],
	{ { "\"What am I, then?\" Let her look", "She's put her spectacles on. She's got them out of nowhere.", "\"Hold still,\" she says. \"Breathe.\" She's got your chin in her paw. She looks into your left eye, and then your right eye, and her own go very round. \"Well, go on,\" says Grandmother Russet. \"See for yourself.\"", "GO", { how = "sect", sect = "Grandmother Russet's shrine", show = "crowd" } }, { "Go out to the ferns, and find out without the leaf", "It's yours. You'd like to see it first.", "It's raining a bit. You take the leaf off, and you put it down carefully where you'll find it. There's just you left. You breathe in, and look.", "GO", { how = "sect", sect = "Grandmother Russet's shrine", show = "alone" } }, { "Be a teapot. You said that you would", "You're not going to be beaten by a teapot.", "At about two in the morning there's a clink. She comes out with a candle; and there's a teapot in the middle of the floor. It's got a tail. \"That'll pour,\" says Grandmother Russet. She puts a blanket over it.", "__return", { how = "sect", sect = "Grandmother Russet's shrine" } }, { "Eat the leaf", "It's been that kind of a day.", "\"I did that,\" she says. \"My first year.\" She puts another one on the shelf, for when you want it.", "__return", { later = true } } } },
who = "You can be anybody, when you're asking the way. It's a great help.\n\nYou're an old man at one gate, and you're a lost child at the next one, and people tell each of you something different. It's only when you put it all together, in the ditch, with your tail out, that you find there's a road in it.",
shape = "You'd put a shape on, for the road, as you've done a hundred times. In the morning you went to take it off, and it was you.\n\nIt's not anybody else's face. You went and looked at it in a horse trough. It's got hair the colour of a biscuit, and rather a pointed chin; and there's a tail, and there's nothing to be done about that but a long coat. You paid for the coat. It was with a leaf, but you've promised yourself that you'll go back.\n\nThe fox is only behind it, looking out, like somebody behind a curtain. You've just got to twitch.",
ask = { "Ask Grandmother Russet everything at once", "She's just got you out of the box by the scruff of your neck.", "\"One at a time,\" says Grandmother Russet. She's put you on the step, and she's washing your face, whether you'd like it or not. \"Hold still. You've got somebody's wish in your ear.\"", {
	{ "\"What is this place?\"", "\"It's a fox shrine. There's a town down there, Paper Bridge. They used to come up with their wishes, and we'd see to the ones we could. They've got a new temple, now, with a roof. I get the ones that they don't like to say out loud.\"" },
	{ "\"Why have you got so many tails?\"", "\"You get one for every hundred years, people say. It's not so.\" She gives your ear a good rub. \"You get it when there's something you said, and you did it. Or you can get it the other way. There's two sorts of tail, and they look the same. They don't feel the same.\" She's got eight. She doesn't say about the ninth." },
	{ "\"How strong am I?\"", "\"You're strong enough to have got the lid off. Mortal Shell, Awakened Body, Qi Condensed, Foundation Forged, Meridian Opened: that's what they call the steps, and there's more above. Ten small ones in each. A fox comes in at the second, and goes round the back of the third.\"" },
	{ "\"What am I supposed to do?\"", "\"Take one out of the box, and see to it,\" says Grandmother Russet. \"Only one. Honestly, mind; no faces. If you can do that you'll have two tails, and I'll have been wrong about you.\" She looks at you sidelong. \"I'd not mind being wrong,\" she says." },
	{ "\"What's that humming?\"", "All of the paper in the box has started to rustle. She puts her paw on the lid. \"That's a wish,\" says Grandmother Russet. \"I think so. It's from the north, and it's the biggest one that I ever heard. There's something shut up under a throne, there. I can't make out what it's asking for.\" She looks at the box. \"I can't reach that one,\" she says." } } },
ch = {
{ "fo_wake", "A Box of Other People's Wishes", "lost_wish_shrine", [[You wake up on something that rustles.

It's dark, and it smells of ink. You're a fox. You've had all night to get used to that, and you've been looking at your tail for most of it. You're lying on about four hundred pieces of folded paper; and there's a bit of light comes in through the slot, and you find that you can still read.

PLEASE LET HIM NOT NOTICE, says one.

PLEASE CAN I HAVE A DOG.

I WISH THAT I HAD SAID IT WHEN SHE WAS IN THE ROOM.

There's a yellow one, right on the top, and it's been folded and unfolded so many times that it's gone soft. It hasn't got a please. It only says, JUST ONCE MORE, AND I'D KNOW.

You've read about thirty of them before you think that you probably shouldn't. They're all so quiet. You'd thought that you were the only person in this world who was lying in the dark and wanting something.

Then the lid comes up. There's a long grey nose, and two gold eyes, and behind them there's a great deal of tail.

"That," says the nose, "is private."]],
	{ { "\"Somebody ought to do something about this one\"", "You hold up the yellow one. The gold eyes go to it, and then they come to you. They stay there for some time. \"Somebody ought,\" says the old vixen. \"It's been in there for nineteen years. Can you reach the lid?\"", "fo_dao", 5 }, { "\"I'm sorry. I fell in\"", "\"They all say that,\" she says; but she's got you by the scruff, and it doesn't hurt a bit. \"One tail,\" she says, looking you over. \"One nose. No manners. I'd better show you how it works, before you do somebody a kindness.\"", "fo_lesson", 2 }, { "Go through her legs, and run", "She lets you. You can hear her laughing. You go down four hundred steps with your ears flat, and there's a bridge at the bottom with paper lanterns on it, and there are people everywhere, and you're the only one with a tail.", "fo_face", -1 } },
	wait = { "Pull the lid down again. It's nice in here", "\"Suit yourself,\" says the nose. It's three days before you get hungry. You go down into the town, then, and sit in the first warm doorway that you find; and someone says, \"Oh, look. A cat.\"", "fo_p_cat" },
	will = { "\"Somebody ought", "Read them all, and don't look away", "It takes all of that day. There are four hundred and twelve. Some of them aren't nice. You hold every one of them up to the slot until you've got it; and something in the box, that had been rustling for as long as anybody can remember, gradually stops. They're not granted. They've only been read." } },
{ "fo_lesson", "What a Tail Is For", "lost_wish_shrine", [["Sit," says Grandmother Russet. "This is the only thing that I know, so I'll say it once."

She spreads them out behind her. There are eight. They go from red to grey to nearly white, and the lamp shines through the ends. She's got to be careful how she does it, because of the roof.

"This one's a boy who wanted to hear that his mother wasn't cross. She wasn't. I went and asked her. It was eleven days each way." She shakes out the next. "This one, I told a girl that I'd come to her wedding. That was forty years I had to wait. It was raining." She goes along the row. She's smiling. She gets to the fifth, and it's a very fine one, thick and bright, the best of the lot, and she tucks it round behind the rest.

"What did you do for that?" you say.

"I got that in one night," says Grandmother Russet. "I took a face. There was a man who'd lost his wife." She doesn't say anything for a bit. "He was so happy," she says. "You've never seen anyone so happy. Then it got light."

She's looking at the wall. "They count for just the same," she says. "It pulls, though. In the wet."]],
	{ { "Promise her that you'll only get the good sort", "\"Don't,\" says Grandmother Russet. \"That's how you start.\" But you've said it, and she's heard you. She sighs. She gives you the yellow paper. \"You'd better go and find out, then,\" she says.", "fo_dao", 5 }, { "Ask why she hasn't got nine", "The lamp goes down. \"There's one I said I'd do,\" she says, \"and then I didn't like to. It'd have meant that I'd got to go back.\" All the eight of them have gone quite flat. \"There's a night coming when they'll count us,\" says Grandmother Russet. \"You can hold my coat.\"", "fo_night", 4, { insight = 4 } }, { "Ask how you take a face", "She looks at you for a long time. \"You're bound to,\" she says. \"I did.\" She puts a leaf on your head. \"It doesn't hurt,\" says Grandmother Russet. \"I should tell you that. It ought to, and it doesn't.\"", "fo_face", -3 } },
	wait = { "You've only got the one. You'd better not risk it", "\"That's sense,\" she says. She sounds a bit flat. It's draughty up there in the evenings. There's a noodle shop down by the bridge that's got a stove.", "fo_p_cat" },
	will = { "Promise her", "Look at the fifth tail", "She's hidden it. She'd like you not to. You don't say anything; you just don't stop knowing that it's there. In a little while she brings it out again and lays it across her knees. She hasn't looked at it herself for two hundred years. \"His name was Lin,\" she says. \"I'd forgotten that I knew that.\"" } },
{ "fo_face", "Somebody Else's Face", "paper_bridge_town", [[You're a small boy with a runny nose. You're a bit pleased with it.

It wasn't hard. You'd thought about what it was like: having pockets; being looked over the top of. It had come up round you like bath water. You've gone the whole length of the Paper Bridge on two legs. A man's given you half a bun. "Mind your coat, son," he said. "It's sticking out at the back."

So you've been an old nun, and you've been a clerk. You've been the clerk's wife; and he'd come round the corner, and said, "There you are, I've been thinking. You were right about the money, I'm sorry." You'd said that it was quite all right. He'd gone off nearly dancing. You wonder what's going to happen when he gets home.

There's nothing to it! There's a different world in every one. They tell you things! They'd never have told you, if you were you.

It's evening, and you've stopped by a barrel to see who you are. You lean over it. There's a face looking up. It's got a nun's eyes, and a clerk's chin. You wait for it to go back.

It takes slightly too long.]],
	{ { "Take it off, and don't put on another till you've counted your toes", "Eighteen. That's right, for a fox. You sit under the bridge with your own tail over your nose until you've stopped shaking. You go and find the clerk's wife, and you tell her what he'd said. \"Did he?\" she says. \"Did he really?\"", "fo_dao", 5 }, { "Do somebody grand", "There's a lady in a sedan chair. By the time you've had your supper in her house, and signed three letters, and been kissed on the hand by a judge, you've got a tingle at the bottom of your back. You look round. There are two of them.", "fo_vair", -6 }, { "Keep walking, and see who you are at the next town", "You're a pedlar, and then you're a soldier. It's a good road for it. Nobody knows you, and it cuts both ways. It's a week before you find out that you've been humming, and that you're humming the same note as everybody.", CROSS, -1 } },
	wait = { "Go home as something small, and sit by a stove", "You're too tired to be anybody. You'll only be a cat, for the evening. It's easy, being a cat. No one asks it anything.", "fo_p_cat" },
	will = { "Take it off", "Find your own face with your eyes shut", "There are nine or ten of them in there, all talking. You don't push. You stand in the middle, and you wait for the one that isn't trying to be liked. It's got a pointed nose. It's sulking in a corner. \"There you are,\" you say. It bites you, and you've never been so glad of anything." } },
{ "fo_dao", "The Wish on Yellow Paper", "paper_bridge_town", [[The noodle shop's just by the bridge. There's a lamp in the window, and there are two bowls on the back table, and one of them's always empty.

"My husband went to sea," says Mrs. Dao. She's talking to the small boy who's come in out of the wet, and hasn't got any money, and has been given the big bowl anyhow. "It's nineteen years. It was for salt fish. We'd had words. It was about the shutters." She wipes the table, and goes round the empty bowl. "I said, well, go, then. I said, see if I care."

She's got a broad, plain, tired face, and forearms like a wrestler. She looks at the door each time that it opens.

"I don't want him back," says Mrs. Dao. "I'm not a fool. I know where he is. It's only that I'd like to have seen his face, just the once more. I'd have known by his face, you see, if he'd known that I didn't mean it."

You've got the yellow paper in your sleeve. There's a coat on a nail by the kitchen door. It's a man's coat. You could breathe in, from here, and you'd have him: the way he stood; the way that he'd have said it.

It wouldn't even hurt.]],
	{ { "Take his face. Just for one minute. Just at the door", "You go out as a boy, and it's raining. You come back in out of the rain. She's got her back to you. \"We're shut,\" says Mrs. Dao, and she turns round.", "fo_trick", -4 }, { "Put the paper on the table, and tell her what you are", "You take the boy off. You sit there on the stool, one fox, with a noodle on its chin. She doesn't scream. She looks at the paper. She looks at the tail. \"I'd wondered who got those,\" says Mrs. Dao. She sits down, rather hard. \"Well? Can you do it?\" And you've got to tell her.", "fo_truth", 8 }, { "Say nothing, and go and find out where he is", "It's a long road to the sea. You ask at a lot of doors, in a lot of faces. There's an old sailor, in the end. \"Dao?\" he says. \"He talked about shutters.\" He's got a box. He'd been meaning to bring it for years.", "fo_truth", 9, { insight = 3 } } },
	wait = { "Finish your noodles, and curl up by the stove", "You'll think about it in the morning. She steps over you. She puts a saucer down. \"I always wanted a cat,\" says Mrs. Dao.", "fo_p_cat" },
	will = { "Put the paper", "Want nothing, for as long as it takes her to say it", "You want to fix it. Your whole tail's itching. You put it down. You sit across from her, and you want nothing at all, not even for her to feel better; and in all that room that you've left there's something comes up, very slowly, that she's not said in nineteen years. \"I was happy,\" says Mrs. Dao. \"That's what I was so cross about.\"" } },
{ "fo_trick", "The Easiest Tail in the World", "paper_bridge_town", [[She doesn't say a word. She comes across the floor, and she takes your face in her two hands. It's his face.

They're very rough, and they're warm. She's looking and looking. It's like being read.

"You daft lump," says Mrs. Dao. "You're soaked."

And you say it. It's lying there in the coat, all ready for you. "I knew you didn't mean it, Min," you say, in his voice. "I knew it before I'd got to the bridge."

You'd thought that she'd cry. She lights up. It's as though somebody'd gone round inside her with a taper. She's twenty-five. She's laughing. She's got the shutters half off the wall to show you that she's had them mended; and she's heating the pan, and she's telling you nineteen years, all of it, in the wrong order.

You feel it come. It's at the bottom of your back. It's thick, and it's bright, and it doesn't weigh a thing.

"I'll do you an egg for breakfast," says Mrs. Dao, at last. She puts her hand on your cheek. "You'll be here for breakfast," she says. It isn't really a question. But she's looking at your face.]],
	{ { "Take it off, now, in front of her", "It's the hardest thing that you've ever done. You watch it go out of her. She sits with her hands in her lap. \"I think I knew,\" says Mrs. Dao, after a very long time. \"He never once called me Min to my face.\" And there's something at your back that comes away, like a burr.", "fo_truth", 6 }, { "Say yes", "You're there in the morning, and you're there for the one after that. She's singing, down in the kitchen. The neighbours come to look. You've got two tails under that coat, and there's an itch where there's going to be a third; and you can't find where you've put your own nose.", "fo_vair", -7 }, { "Go, while she's asleep", "You fold up the coat, and leave it on the chair. There's a letter you've written in his hand. It's a very good one. All the way up the four hundred steps you can feel it behind you, swinging, light as anything, and it pulls.", "fo_debt", -5 } },
	will = { "Take it off", "Give her the true part, and take back the rest", "It wasn't all a lie. He'd said it, to a sailor, on a boat. You could smell that in the coat. You find that one thread, and hold it, and you let all of the others go. There's a fox on the kitchen floor, and it's saying in its own voice, \"But he did know. That bit's his.\" She looks at you. She knows a true thing when she hears one." } },
{ "fo_truth", "Supper for Two", "paper_bridge_town", [["I can't do it," you say. "I could do something that looked like it."

Mrs. Dao thinks about that. There's rain on the roof.

"No," she says. "That's worse, isn't it?" She picks up the yellow paper. She folds it along the old folds, and then she folds it once more, and she puts it in the stove. You both watch it. "Nineteen years I've been going up those steps," says Mrs. Dao. "It's murder on the knees."

She's getting up. She's got her back to you, and she's doing something with a pan, and she's being quite noisy about it.

"I always do two bowls," she says to the wall. "It's habit. It only goes to waste." She bangs the pan down. "I'm not asking for anything. I'm only saying. There's generally a bowl."

You look at it. It's got a blue fish painted on the bottom. You think of a lot of paper, in the dark, going rustle.

"I could come on the seventh day," you say. "Every week. I'd come as me."

It's out, now. You feel it go into you like a nail going into a good piece of wood. It's a very small tail, when it does come. It's thin, and it's a sort of mouse colour. You wouldn't look at it twice. You go up the four hundred steps that night, and it doesn't pull at all.]],
	{ { "Go home, and get another paper out of the box", "PLEASE CAN I HAVE A DOG. You know where there's a dog. He's been sitting outside the ropemaker's for a month. It takes you twenty minutes. By the end of that winter there's a queue on the steps.", "fo_debt", 6 }, { "Bring Grandmother Russet to supper", "She says that she hasn't been down there for two hundred years. She says that her feet hurt. She changes her shape three times on the way to the door. \"I've brought a friend,\" you tell Mrs. Dao. \"I'll get the other bowl,\" says Mrs. Dao.", "fo_night", 7 }, { "Take her down to see the sea", "\"I couldn't,\" she says. \"There's the shop.\" You wait. She gets her hat. It's four days there. She stands on the beach with her shoes in her hand, and shouts something about the shutters. She goes home with the carrier. You stay for a bit. It's humming, out there, and it's from the north.", CROSS, 6 } },
	will = { "Bring Grandmother", "Mean it", "Anybody can say \"every week\". You've said that sort of thing before; there was a gym. You take hold of it with everything that you've got, and you look all the way down the row of them, the wet ones, and the ones when you're tired, and you say yes to each. It's a surprisingly long row. It doesn't stop where she does." } },
{ "fo_debt", "A Crowd on the Steps", "lost_wish_shrine", [[It's got about.

They start before it's light. They're all the way down the four hundred steps, and along the bridge. There's a man selling buns. They don't fold them up now. They've got them written out in large letters, and they hold them over their heads.

MORE.

MAKE HIM SORRY.

I WANT WHAT SHE GOT.

You'd done nineteen on the first day. You'd done the dog, and a bit of roof, and you'd found a ring in a drain. You haven't slept since. You've said "I'll see what I can do" such a lot of times, and each one's a hook. They're in you like burrs. You've got three tails, or it's four; and they're all of them being trodden on.

"You said!" somebody's shouting. "You said that you'd see!"

"They don't mean it," says Grandmother Russet. She's got her back against the door, and it's bulging. "It's only that nobody's ever listened to them. It goes to their heads."

There's one who isn't shouting. He's a child, and he's been here since yesterday. He's got his paper all squashed up in his fist, and whenever he gets near to the front somebody bigger steps in front of him.]],
	{ { "Tell them all to sit down, and take the smallest one first", "You say it on two legs, in your own face, with your tails out. It goes quiet from the front backwards. He gives you the paper. It's wet. It's a drawing of a man in a boat. \"I can't do that one,\" you say. \"But I know a lady who does a very good bowl of noodles.\" He puts his hand in yours. The next in the line folds up her sign.", "fo_night", 8, { insight = 3 } }, { "Say yes to everything, and work out later how", "It's what they want to hear. It's lovely, how their faces go. There's a gentleman in a beautiful coat, leaning on the gatepost, and he's clapping, very softly, with two fingers. \"You're a natural,\" he says.", "fo_vair", -5 }, { "Bar the door, and go out by the back", "You run until you can't hear them. It's a different wood. There's no lamp in it. You lie down on all four of your tails, and there isn't one that's comfortable.", OUT, -3 } },
	will = { "Tell them all", "Hear the one under the shouting", "MORE, it says. You don't listen to that. You go down underneath. It's a woman with a red face, and she's holding up a board; and what it's got on it is that her sister had a wish come true, and she'd stood in the kitchen and said \"how lovely\", and she'd meant to mean it. You look at her. You don't say a thing. She lowers the board." } },
{ "fo_vair", "A Cousin in a Good Coat", "paper_bridge_town", [["Call me cousin," says Vair. "We're all cousins."

He's got six tails, and he wears them up under a coat that must have cost a street. He's bought you dinner. It's in the kind of place where they put a napkin on you. He's got the sort of face that you'd trust with your purse. You think that it's perhaps his ninth or tenth.

"The old lady means well," says Vair. "Eleven days each way, though! For one?" He pours you some more tea. "I got four of these in a single winter. You find a town with a fever in it. There's not a house that isn't missing somebody. You go in at the front door as him; you stay for a week; they give you anything that you like. You're doing them a kindness." He smiles, and it's very warm. It's somebody's. "They're so happy," he says.

He's got a list. There's forty names on it. It's got addresses.

"Nine tails," says Vair, "and then you can be anybody, for as long as you want to. Nobody'll ever shut a door on you. You'll not have to be that again." He gives a little nod at you, at your own nose, and it's quite kind. "You'll not have to be some small thing in a box."]],
	{ { "Take the list", "It's just as he said. It's easy. You're a son, and you're a sister. You're somebody's captain. They come in so fast that you've got to have the coat let out. It's only that you've stopped being able to pass a mirror; it's not that there's anything in it that's bad. There's a queue.", "fo_end_nine", -14 }, { "Ask him what his own face looks like", "He laughs. He goes to show you. You see him go in after it, down behind the eyes, from room to room. He's gone for quite a while. When he comes back he's got the napkin in his hand, and he's holding it very tight. \"Do you know,\" says Vair, \"I had it only the other day.\"", "fo_night", 6, { insight = 5 } }, { "Take the list, and post it to all forty of them", "You put a note in. DEAR MADAM, IF HE COMES BACK, LOOK BEHIND HIM. He finds out in about a week. He isn't cross. He comes and stands at the end of the table with his sleeves rolled up. \"That was my winter, cousin,\" he says. \"We'd better step outside.\"", "fo_night", 5 } },
	will = { "Ask him", "Turn down the thing that you want most", "He's quite right. It's that he's so right! You'd never be in a box again. There'd always be a lamp on. You look at it for a good long time, because you'd like to be honest about it. You want it more than you've ever wanted anything. \"No, thank you,\" you say. Your voice cracks in the middle, and you've never sounded so much like yourself." } },
{ "fo_night", "The Night of Tails", "lost_wish_shrine", [[They come once in a hundred years, on the night of the first frost, and they come from everywhere.

The whole wood's lit up. You'd thought that it was lanterns. There are foxes on all the steps, red ones, and silver ones, and there's one who's come from the desert, with ears like sails. They sit in rows, and they fold their paws. There's a very old white one with a brush, and he goes along, and he counts.

"Russet," he says. "Eight."

"Eight," says Grandmother Russet. She's got her chin up. You can feel her shaking, all down the side of her that's next to you.

"It was eight last time," says the white fox. He says it gently. "And the time before. There's one that you said you'd do."

"I told him that I'd come back and say sorry," says Grandmother Russet, so low that you can hardly hear. "Lin. I'd had his wife's face on. I said it through the door. He's been two hundred years in the ground." She's looking at her paws. "I can't, now. It's gone by. I'll just have to be eight."

There's no one saying anything. The brush has come round, and it's pointing at you.

"And you?" says the white fox. "What have you got? And what do you want it to be?"]],
	{ { "\"One,\" you say. \"She can have the rest\"", "You hadn't known that you could. You reach round and take hold, and it comes away as easily as a leaf. You go down the hill with her, before it's light, to where there's a stone, with moss on it, that says LIN. She talks to it for an hour. When she turns round there are nine, and you've never seen a thing like it; and she's crying so hard that she walks into a tree.", "fo_end_one", 12 }, { "\"As many as I can get\"", "There's a sort of a breath goes along the rows. The old white fox writes it down. He doesn't look surprised. \"There's always one,\" he says. In the back row there's a very good coat, and somebody's moving up to make room.", "fo_end_nine", -10 }, { "\"I'd like to go and see who's making that wish\"", "They've all been hearing it. They've got their ears back. It's from the north, and it's the biggest wish that there's ever been, and there's nobody up there to read it. \"That's not a thing for a tail,\" says the white fox. \"No,\" you say. \"I just think that somebody ought to.\"", CROSS, 6, { insight = 3 } } },
	will = { "\"One,\"", "Tell them what each of them cost", "They only count them. You don't have to say. You stand up with your paws in the frost, and you tell it: this one's a dog; this one's every seventh day, and I missed one, I was ill. This one I took. You go right to the end. You can hear all of those thousands of tails, along the steps, being held a bit closer. The old white fox has put down his brush." } },
{ "fo_p_cat", "The Cat That Wasn't", "paper_bridge_town", [["That's never a cat," the customers say.

"It's a cat," says Mrs. Dao. "Eat your noodles."

You've got your own cushion. It's by the stove. You've got fat. You keep your tail tucked in, and nobody minds about the nose. She talks to you, in the evenings, when she's put up the shutters. She'll tell you what the fishmonger said. She puts out the two bowls on the back table, and she washes both of them up.

You've still got the yellow paper. You're lying on it. You've been going to do something about it for eleven years.

She's getting slow. She holds on to the chairs. Tonight she's put out the bowls, and she's sat down, and she's looking at the empty one; and she doesn't get up again.

"I don't think that I'll go up to the shrine this year," says Mrs. Dao. "It's my knees. I don't think there's anybody up there, do you? I think that if there'd been anyone they'd have said." She leans down, and it takes some time, and she scratches you in just the right place behind the ear. "It's a comfort to have you, though," she says.

The paper goes rustle, underneath you.]],
	{ { "\"I've got it here,\" you say", "Her hand stops. You get up off the cushion. You've got to shake each of your legs. There it is, all covered in hairs. \"I'm sorry,\" you say. \"I'm not a cat. I ought to have told you eleven years ago.\" \"I know you're not a cat,\" says Mrs. Dao. \"I've got eyes. I was waiting for you to bring it up.\"", "fo_truth", 7 }, { "Go up the four hundred steps for her", "It's the first time that you've been out in the snow for years. There's a lamp up there still. There's an old grey vixen on the top step, with a shawl on; and she looks at you, and at what you've got in your mouth. \"Took your time,\" says Grandmother Russet.", "fo_lesson", 5 } },
	wait = { "Purr", "You've learned how. It's very like. She smiles, and she shuts her eyes, and after a time you shut yours.", "fo_end_cat" },
	will = { "\"I've got", "Stop being a cat", "You'd thought it was only a thing that you did with your tail. It's gone right through. You think like a cat, by now; you think: it's warm, and it's somebody else's business. You go down after the fox. It's a very long way in. It's asleep, on a yellow piece of paper. You say, up. You say, she's asked us, and we heard her. One ear twitches." } },
},
ends = {
fo_end_nine = { "Nobody's Face", "paper_bridge_town", text = [[You're the Duke, this week. It's rather dull.

There's a glass, across the ballroom, that goes from the floor up to the ceiling, and you look very well in it. You've got nine. You had them counted. They go behind you like the smoke behind a ship, if you let them, and you don't, because people scream.

You can be anybody. It's all quite true, what he'd said. There isn't a door in the province that'd shut on you. You've been a king, and his mother. You've been every sort of beautiful. You only have to come into a room, and there's somebody in it who gives a cry, and drops their glass, and runs to you with their arms out. It's happened four times tonight.

They're so happy. You do want to say that. You've made more people happy than any fox who ever lived.

{m}

You did go back to the shrine. You went as yourself. That's to say that you'd meant to. You'd stood at the bottom of the steps, and you'd gone through your pockets; and you'd gone up, in the end, as a nun. There'd been nobody there. There'd been a box. You'd lifted up the lid of it, and it was empty; and right down in the corner there was one little biscuit-coloured hair.

{a}

It's late. They're all going home. There's a child who's been let stay up, and she's sitting on the stairs with her shoes off, and she's looking at you.

"Who are you being?" she says.

"I'm the Duke," you say. You do him very well.

"No," says the child. She's quite patient about it. "Who are you being him for?"

There's a mirror behind her. There's a duke in it. You lean in, with the candle, and you look right into his eyes, to see if there's anybody at home.]],
	m = { { "v:fo_trick", "There's a woman in a noodle shop who was happy for three weeks. You've thought about going in. You wouldn't know who to go in as." }, { "fo_vair_1", "Vair's been dead for years. You think that he has. There was somebody came and sat down next to you once, and said, \"Hello, cousin,\" and you'd neither of you been able to say who the other one was; so you'd talked about the food." } },
	x = { "\"I don't know,\" you tell her", "It's the first thing you've said for thirty years in nobody's voice. It's rather a small one. It cracks. She moves up, on the stairs, to make room." }, y = { "Blow out the candle", "It's dark. There isn't a glass, and there's no duke. You put up your hand to your face; and it isn't a hand, and what it's got hold of is a long, cold, pointed, disgusted little nose." },
	wake = "They come off one at a time, and every one of them takes a year, and it's like pulling out stitches. When you've finished there's one left. It's thin, and it's a sort of mouse colour. You sit and hold on to it. And you can hear something, now that it's so quiet in there: it's a long way north, and it's asking for something, and it hasn't got a face on either." },
fo_end_one = { "One Tail", "lost_wish_shrine", text = [[It's the seventh day, and so it's noodles.

You've got it down to eleven minutes, by the short way: down the four hundred steps, and over the bridge, and in at the back. You go as you are. There's a peg for you to hang your hat on. The shop's got her niece in it now, and the niece's children; and there's always one of them who wants to hold your tail, and you let them, as there's only the one, and it's mostly free.

There are four bowls on the back table. They're all of them full.

"You're late," says Grandmother Russet. She's got nine. She has to sit sideways. She's become quite unbearable about it.

{m}

You go up the steps again, after. It's your turn to do the box. There's never a queue. They come up on their own, about dusk, and look round to see that there's no one there, and you're there; you're sitting on the step. They say, "Is this where you...?" and you say that it is. You tell them that you can't do most of them. You tell them that right away. They generally sit down.

You do what you can. It's a good deal of walking. You've done two hundred and six; and you've not had one tail for it. Each time, just at the end, you've felt it start to come, and you've thought of someone who was one short.

{a}

There's a moon. You tip the box out on the step, and it's a thin week. There's a dog again. There's one that's just a drawing.

And there's one right at the bottom that's not been folded very well, and it's in a big, round, careful hand. You've got to hold it up to the lamp.

IS THERE ANYTHING THAT THE FOX WANTS, it says.

You read it a second time. You sit there. It's got quite cold; and your tail comes round, and it goes over your feet, all on its own.]],
	m = { { "v:fo_truth", "She'd kept on doing two bowls, right up to the end. \"It isn't for him,\" said Mrs. Dao. \"It hasn't been for him for years, you silly animal. Eat up.\"" }, { "fo_vair_2", "There's a cousin comes, some weeks. He sits at the end. He hasn't got much of a face; it's sort of a sketch. But it's his, he says, and he's working on it, and he thinks that it might be going to have freckles." } },
	x = { "Write \"No, thank you. I've got it\"", "You look at that for a bit. You cross out the \"No\"." }, y = { "Go down and see who's still got their lamp on", "They've all of them got their lamps on. They're in the noodle shop, with the shutters up, and there's a cake; and someone's shouting \"She's coming, she's coming, put it out!\" Or he is. They never have been able to agree." },
	wake = "There's one wish that isn't ever in the box. You hear it at night, when you've done the rest. It's in the north, and it's so big that it hasn't got a word in it. You told yourself that you couldn't do that one. You told it so, out loud, in case it was listening. Then you got your hat. You'd told all the others that, as well, and they'd only wanted you to sit down." },
fo_end_cat = { "The Cat by the Stove", "paper_bridge_town", text = [["Whose is the cat?" says the man with the ladder.

He's come to take down the sign. They're going to make it into a shop for hats. He's got your cushion under his arm, and he's looking about for someone to give it to.

"It came with the place," says somebody. "It was hers."

It was in the spring. She'd put up the shutters. She'd washed the two bowls, and she'd dried them, and she had sat down in her chair by the stove, with you on her feet; and she'd said, "Well, that's that, then." You'd purred. She'd always said that it was a comfort.

{m}

You were good at it. You'd like someone to have noticed. You did it for twenty-two years, and there's no cat could've done it better. You were there every single night. You never once let on.

You'd thought that she'd ask. That's what it was. You'd thought, if she really wants to know, she'll ask me. It was only at the very last that you'd looked up; and she'd been looking down at you, with such a funny kind of a smile; and you'd seen that she was thinking exactly the same.

{a}

You go and sit out on the bridge. The lanterns are lit. There's something stuck to you, underneath, just where you lie on it, and you've got to twist round to get it off.

It's gone so soft that it's nearly cloth. It's yellow. You can't read what it says any more. You don't need to.

There's a boat going by below. There's a boy on the front of it, looking up at all the lights; and he sees you; and he pulls at someone's sleeve.

"Look," he says. "Look, there's a fox."]],
	m = { { "v:fo_wake", "There's still a lamp on, at the top of the steps. You can see it from here. You'd always been able to see it from here, if you'd turned your cushion round." } },
	x = { "\"Yes,\" you say. \"There is\"", "It's the first word that you've said for twenty-two years. The boy's mouth's come open. You stand up, and you let your tail right out, all of it, in front of the whole of the Paper Bridge." }, y = { "Take the paper up to the shrine, and put it back", "It takes you until midnight. Your legs aren't what they were. You stand up on your hind feet, and put it in the slot; and there's a voice says, very quietly, behind you, \"I think that one's been answered, you know. Come in and get warm.\"" },
	wake = "You stay through the winter with the old vixen, and learn how to be one. It's late to start. You put a leaf on your head. And in the evenings, when there's nothing to be heard but paper, there's something else; and she says that it's a wish, and that it's come from the north. \"Somebody ought to do something about it,\" you say. You hear what you've said. You're down the steps before she's got the lid shut." },
} }
return K
