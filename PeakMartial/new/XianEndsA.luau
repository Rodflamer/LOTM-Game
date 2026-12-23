-- XianEndsA (v28 part 70): the last chapters of the beginnings (Architect, Beast, Demon, Human). Read by XianEnds.
-- text: the chapter. {m}: up to two lines that remember what you did (m = { condition, line }; "v:id" = you were there, else a flag).
-- {a}: what became of the people of this life. x / y: the two ways to go on, each { what you choose, what it leads to }.
-- wake: how the road picks you up again when the chapter has run on past your own life.
local E = {}

E.ar_end_city = { text = [[The last pipe is the one behind Headman Dou's house.

It has taken ninety years to get down to it. You turned four in the first year, and six in the next, and then there was a bad winter and you turned one. The Guild works in shifts that never end. It always did. It's only that now they're undoing it.

{m}

There's a ninth stair, too. The masons started from the top and the farmers started from the bottom, and they met in the middle, more or less. It has a bend in it. Ruan Ji had herself carried up in a chair to see. She looked at it for some time with her glasses on, and then with them off. "It's not straight," she said, very loudly, so that a hundred thousand people should hear. She went up it every day until she died.

{a}

So it's only you, this morning, and the new Headman, who's a great-grandson, and some hens. He's brought a chair for you. You don't need a chair. You sit in it.

You put your hand on the stone lip of the thing, where the runes are. It has been drinking since before anybody's grandfather. You can feel it swallow. You turn it, the way that you'd turn a sleeper over, and it stops; and it thinks about it; and then it lets out its breath.

It smells of rain and bread. It's all the breakfasts of the city, coming down.

A very old woman's walking along the edge of the paddy with a stick. The rice comes up to her elbows and it's gold as far as you can see. She was a little girl here once, and quite grey. She's got a flower for you. She holds it out, and you both look at it, because you both remember the last one.

You take it. You carry it home up nine stairs in your fist.

It's still a flower when you get there.]],
	m = { { "o_ar_promise", "You'd promised them. You had stood in the grey water and said it out loud, and then you'd gone up the mountain and found out how long it was going to take. Nobody down here ever mentioned it. They only used to ask, each spring, how many." },
		{ "o_ar_shared", "The plan's up on the wall of the Guild hall, under glass, where you hung it on the day that you brought it down. Every apprentice has to copy it out. One in ten finds a mistake, and it's always the same one, and you've never told them that it was yours." },
		{ "o_ar_price", "You told these people once that it was the price of the city. You've never been able to un-say it. You have only been able to pay it back." } },
	x = { "Put the flower in water", "It lasts for eleven days. You draw it, before it goes, on the back of the plan." },
	y = { "Leave the turning of the pipes to the Guild, and go", "They'll manage. They've got the drawing, and they've got ninety years, and nobody's hurrying them." },
	wake = "But that is the end of the story, and you're only at the second autumn. There are ten pipes turned, and Ruan Ji's down there now, shouting at one. She doesn't need you for the shouting." }

E.ar_end_ruin = { text = [[A hundred thousand people is a great many, if you're holding the stairs that they're walking down.

You've got your back against the cornerstone, and both your hands flat behind you, and the whole Nine-Stair City is sitting on your shoulders like a child who wants to see the parade. They go by you all night. They've got lanterns. They've got grandmothers in barrows. There's a man with a birdcage under each arm, and an hour later there he is again, going the other way, because he has forgotten the seed.

"Hurry up," you tell him. It comes out as a sort of creak.

{m}

At about the fourth hour Ruan Ji comes down with her apron on. She's got a bowl. She looks at your hands, which are busy, and she gets a spoon out of her pocket and feeds you soup, one spoon at a time, scowling, with the eighth stair groaning overhead. "It would have stood another century," she says. "If you hadn't come." She scrapes round the bowl. "It'd have drunk the whole valley by then. Open."

It gets to be grey, and then pink. There's nobody on the steps. There's one shoe.

"That's the lot," says Ruan Ji. She has counted them. She goes and stands a long way off, in a turnip field, and she turns round so that she can watch. She has worked on it since she was six.

So you let go.

It isn't a crash. It comes down like somebody sitting down who has been on their feet for a thousand years. It goes on and on. You're lying in the ditch with your arms over your head, laughing, or something like it, and there's dust in your teeth, and the pipes have stopped. You'd never known what the valley sounded like without them. There are frogs.

{a}

It'll be a hill, in time, with trees on it. The children from Lowfield will play up there. They'll scrape the moss off one of the stones, and find a nine on it; and there'll be a dent beside it, just the size of a person lying down, and they'll take turns to see who fits.]],
	m = { { "o_ar_broke", "It was you who broke the pipes. You had thought that it would learn to stand by itself. You can hear exactly how wrong you were; it's about an inch from your left ear." },
		{ "o_ar_alone", "You'd told them that there wasn't time to argue about it. You go through that conversation again, about once for every thousand people, and it gets shorter." },
		{ "v:ar_drain", "There's a string of people coming up the hill as well, against the crowd. They're grey, and they're from Lowfield, and they have brought ropes. They tie them round whatever looks loose. Nobody had asked them." } },
	x = { "Go and help them look for the man with the birdcages", "He's in a barn, with both of them. He'd like to know whether you've got any seed." },
	y = { "Lie in the ditch until you can feel your arms, and then go", "It takes until Thursday." } }

E.ar_end_stone = { text = [[She comes at the same time every evening. You know her by the left heel, which drags.

She sits down on the third step of the temple, just over your face, and she takes the cloth off her supper. "Dumplings," says Ruan Ji to the floor. "They've put too much ginger in." You can't smell it. You've been stone for some while now. But you can feel the bowl, when she puts it down; it's a small warm ring, about over your eyebrow.

She tells you all of it. Who's cracked what, and who's marrying who. She tells you when she's made Guild-mother, and when she stops, and when the stairs get to be too many, and somebody has to help her up them. The heel gets slower. There's a stick.

And there's an evening when it's a different foot. It's quick, and young. It stands there. It puts down a bowl on the third step, and it says, feeling a fool, "She said that you'd want to know." It doesn't sit.

{m}

You hold.

It isn't so bad. You've got a street across your shins, and a fountain running by your left hand. You have the market on your chest every fifth day. You can tell a feast from a funeral by how they put their feet. You know everybody in the city by weight. There are babies, and you feel them get heavier, and learn to jump; and then for a long time they walk; and then there are four people walking in step, with something carried in between.

Nobody knows that you're here. They did, and then their children sort of did, and now it's only a thing about that step. You mustn't tread on it. You leave something, if you're passing: a flower, or a bun. They couldn't tell you why. Their grandmothers did it.

{a}

It's ten thousand years. You don't do a thing, in all that time. You couldn't say that you'd once made up your mind.

And every evening, at about the time for supper, there's one place on the third step that's a little bit warm.]],
	m = { { "o_ar_climbed_out", "You had been out, once. You'd had a season of it: sky, and soup, and people to stand next to. You think about it a good deal. It's surprising how long you can make one season last." },
		{ "v:ar_drain", "Down at the far end of you, where the pipes go, there's a place where it's always cold. You know what that is. You were there, on legs. You'd meant to do something about it." } },
	x = { "Listen to the thing underneath you", "You've had it in your back since the first week. You'd thought that it was the fountain." },
	y = { "Move one finger", "It takes most of a year. There's a crack in the fishmonger's, and he never does find out why." },
	wake = "But all that's a long way off yet. This is the second year, and it's Ruan Ji on the step, and she's got her mouth full. \"There's something singing down there,\" she says. \"It's further down than you are. It puts my teeth on edge.\" She raps on you with her spoon. \"You're not set, you know. You only think that you are. Go and see what it wants.\" You come up through the flagstones like somebody getting out of bed." }

E.ar_end_tower = { text = [[The immortals come to dinner.

They've never had to call on anybody before, and they aren't sure what you do. They stand about at the gate, on the clouds, holding their sleeves out of the wet. One of them has brought a pear. Behind you there are nine stairs of white stone, and every lamp's lit, and there's music on the seventh. There isn't a crack in it. It's the finest thing that people have ever made.

Ruan Ji goes down the steps to meet them. She's got a new apron. She has been practising what to say since she was a girl, and when it comes to it she just says, "Well, you'd better come in."

You see to it that the floor's warm. You're the heart of the place; it's the sort of thing that you do. You can feel them all go by: silk slippers, and Ruan Ji's bad heel, and the little ones who've been allowed to stay up. There's dancing. It goes right through you, like rain on a roof. You have never been so many people so happy.

{m}

It's a great success. They come every year.

{a}

It's some time in the first century that you think of looking down.

You'd always meant to. There's been a lot to do. You go along the pipes, all ten thousand of them, right to the ends, to where the farms were. You're not worried. You only want to see how they're getting on.

You feel about. You think that you must have got the wrong pipe. You try the next.

You used to know the weight of that valley. There was an ox. There was a man called Dou, who'd shrug. You keep quite still, and you listen as hard as a city can; and up on the seventh somebody drops a glass, and a hundred people laugh.

You've got a flower, somewhere. A child gave it you. You had it in your pocket, back when there was a pocket. You remember that it went to dust as soon as you'd taken hold of it, and that she hadn't been surprised.]],
	m = { { "v:ar_drain", "Headman Dou used to say that the city needed to drink. He'd said that everyone said so. You find that you're saying it yourself, on and off, in time to the music." },
		{ "o_ar_kept", "You never did show the Guild that other plan, the one that was up there in the air, with the pipes going the other way. You've told yourself that it wouldn't have worked. It's the only thing in the building that isn't true." } },
	x = { "Go down and look, on your own feet", "It takes you nine days to walk across it. You don't see a bird. When you get back you can't eat." },
	y = { "Ask one of the immortals what's under the ground", "\"We don't go down there,\" it says. It has gone a very odd colour. \"There's something that sings.\"" },
	wake = "You can hear it from up here, now that you've started listening: one note, a very long way beneath the farms. A heart isn't meant to go out. But Ruan Ji's built the place so well that it'll run for a while without one, and you've never asked her for anything. She lets you out by the kitchens. She doesn't ask where you're going, and she can't look at you." }

E.bt_end_feral = { text = [[There was a word for this. It's white, and it comes down.

You've got it nearly. You stand on the ridge with your nose up and you hold the edge of it in your teeth, and it's gone, and it doesn't matter. It's cold on your tongue. It smells of tomorrow.

You brought them such a long way. It was past the last road, and past that little stone house with the bowl in front of it, and through a river. Some of them were old. You remember that there was a reason. There were men in it, and iron. You go round behind that thought, sometimes, and give it a sniff. It hasn't got any smell left.

{m}

There's no name for this forest. Nobody's been here to give it one. The trees are so big that they've got weather. The bear has her cubs by the warm rocks. The owl's up there, with one eye open, and then a different one. In the evening they all come down to drink, and nobody eats anybody until they've finished.

You used to dream in talk. It was mostly you, explaining. Then it was only a voice, and then it was the sort of noise that a voice makes in another room. Now you dream about running. It's the same thing as being awake, and there's more moon.

{a}

There's one thing left. It's in the hollow under the split pine, right at the back, where you've been sleeping on it. It's grey, and it's gone into holes. It has got a sort of metal track down the middle, with teeth, and if you put your claw to it, it goes up and down. Zip. You did that for most of a winter. You couldn't have said why it was so funny.

This spring a cub finds it, and drags it out on to the snow. She looks at you. She wants to know what it's for.

You think about that. You honestly do. The wind's coming over the ridge with the whole of the world in it, and all of it is news.

You take one sleeve, and she takes the other, and you pull.]],
	m = { { "v:bt_wake", "There was a grey one who used to put her nose under your chin. She'd called you something, on the first night, and everybody went quiet. You go and lie on the place where she is, now and then. You keep it warm." },
		{ "o_bt_girl", "There'd been one of them who put her arrow down. You still leave two-legged tracks alone, if they're small and there's only one set. You don't remember making that a rule." } },
	x = { "Chase the cub", "She's faster than you. She wasn't last year." },
	y = { "Stop, with one foot up, and listen", "It isn't a sound that you've got a place for. It's under the snow, and under the ground, and it's only the one note." },
	wake = "It would have been so easy to stay lost. You nearly did it. But you've been hearing that note for six nights, and on the seventh a word comes up in your head, all by itself, like a bubble in a pond. The word is \"what\". And after it, one by one, looking rather embarrassed, come all the others." }

E.bt_end_king = { text = [[They bring the salt on the first warm day, and they bring it backwards.

You never asked them to. It's only that somebody told them once that you mustn't look the Wolf Tyrant in the face, and so there's an old man and two boys, coming up the track from Ironveil with their behinds towards you, pulling a sledge, and falling over things. You lie on your rock. You wait. It takes them most of the morning.

It's a good year. The hunting roads have grown over. There's a cage at the edge of the trees with a birch coming up through the bars, and a wren in it, who goes in and out. No one's come over the river with an iron collar since the Night of Teeth. There are cubs in this forest who are going grey, and they've never heard a trap.

{m}

They used to have a song about you. It was very old. It was all about how the Moonborn would come, one day, and it had forty verses of what things would be like when you did. Nobody sings it any more. You asked the bear about it. She was quite shy. "Well," she said. "You came."

{a}

The old man has got to the flat stone where they leave it. He's shaking. He sets down the bag, and he feels round for the edge with his foot.

One of the boys looks round.

He's about seven. He's got no front teeth. He looks straight up at you, with the sun behind you, and all the grey kings lying about under the trees; and you can see that he's going to be telling people about this until he's ninety. You could show him your teeth. It'd save trouble. It's what they come for.

You think of a thing that you had once: a small lit window, with a person going to and fro in it, getting the supper. It was yours. You'd had hands.

The boy lifts one of his. He doesn't wave it. He just holds it up, so that you can see that there's nothing in it.

You put your chin down on your paws, and you shut your eyes, so that he can get a proper look.]],
	m = { { "o_bt_took_town", "You had gone in at that last gate. You know what was behind it. There's a piece of the song that you'd sooner they had kept: it was the part where you were kind." },
		{ "v:bt_war", "Ash-Eye wore the mark of that collar till she died. The fur came in white. She used to say that it was the only jewellery she'd ever been given." } },
	x = { "Leave a tooth on the flat stone, for the boy", "He'll have it on a string by tonight. In three years' time it'll have been two feet long." },
	y = { "Give the rock to the bear, and go and see what's past the river", "\"Is it for long?\" she says. She has already sat down on it." } }

E.bt_end_moon = { text = [[It's the longest night, and you've come up early, to tread down the grass for her.

You do it on both sides. You're in your other shape, with the knees, and it's cold for it. The lights are coming on down in the town. There's the smith's. There's the one that's always last, with the baby; except it's not a baby now, it's got a lamp of its own.

She said it two winters ago. "I know what you are." She said it out at the lights. And then she sat there with her chin on her fist, as if she'd told you the time. You hadn't answered. You'd got everything ready to say, and you looked at it, and it was so much smaller than the quiet was. You moved over, a bit. She put half of her blanket on you.

{m}

You wait. The moon gets up over the ridge. You've trodden it all very flat.

There's somebody coming up the hill. It's a quick step, and it stops in the wrong places. It's got the bow on its back. It's got her way of holding its elbows. It gets to the top, and it's a girl of about nineteen, with a red nose, and she looks at the place in the grass, and at you.

She's been told. You can see her going over it. She mustn't talk, and she mustn't stare, and she's to sit on the left.

She sits on the left. After a bit she takes out half a pie, in a cloth. She puts it down between the two of you, exactly in the middle, like someone moving a counter in a game.

It was always pie. You'd thought that it was only because she was hungry.

{a}

They go on hunting one another, down there. There'll be a wolfskin on a door, and there'll be a man who doesn't come home. You never did a thing about it. You could have. You'll have to have that, along with the rest.

But the girl's got your end of the blanket. She's put it round you without looking, and tucked it in, rather hard, as you'd do it to a grandfather. You both watch the lights go out. You've got to a hundred and four winters of it before anybody down there thinks to look up at the hill, and wonder why there's never been any trouble on that one.]],
	m = { { "o_bt_never_spoke", "You've never said one word to her. You used to think that you were keeping something back. It was years before you noticed that she'd got all of it." },
		{ "v:bt_lone", "The first time, there had been a spring in between you, and an arrow. She'd put it down so slowly. You still think that it's the bravest thing you've ever watched a person do." } },
	x = { "Say something", "\"Good pie,\" you say. It comes out as mostly growl. She goes as red as a lamp, and she looks straight ahead, and she's so pleased that you can hear it." },
	y = { "Point at the ground, and see if she can hear it as well", "She listens with her mouth open. She shakes her head. But she gives you the rest of the pie, for the road." },
	wake = "That's how it goes on. But you've heard something under the hill on this one night that wasn't there on any of the others; and next year's a year away; and you'll be back for it." }

E.bt_end_truce = { text = [[The bear's been put next to the town elder. It was that or next to the butcher.

It has taken eleven winters to get the two of them on the same side of a table, and it's a very large table, and it's outdoors. It goes all the way down the middle of Ironveil. There's one end that's got chairs, and there's one end that's just got straw. The full moon's coming up over the smithy. Everyone's being most polite. You can hear the teeth in it.

"Tell her," says the bear, "that her soup is thin."

You tell her. The elder bangs her stick. "Tell her that her cousin was in my beehives again."

The girl with the bow is doing the straw end. She's thirty now. She's got grey in her hair already, from this, and a scar on her chin, from a badger who hadn't been listening. She used to turn all the insults into something nicer. She gave it up in about the sixth year. It turns out that they like to have them as they are.

{m}

You ate with each lot of them for ten years. You'd get up from the one table with your fur coming through, and go and sit down at the other one with straw in your hair, and each of them used to sniff at you, and shift up. You belonged about half as much as you'd have liked. You've been told that it's a gift.

{a}

There's a crash. Somebody's cub has got up on the table. It's a wolf, it's about four months old, and it's walking down the middle through all of the dishes, and it's looking at the lamps. Every hunter in the place has stopped with his spoon up. You can see one or two hands go to where there used to be a knife.

It gets as far as a very small child, in a bib. They look at each other.

The child thinks about it. She picks up her bread, and tears it in two; and she looks at the two bits; and she gives it the smaller one.

Nobody breathes. And then the bear starts to laugh. It's a dreadful noise. It's like a landslip, and two windows go, and the elder has got hold of her arm, and she's laughing so much that she's lost her stick.

They never did make you king. There's just the gate, down at the end of the street; it was your idea to take it off its hinges. They use it for the table.]],
	m = { { "o_bt_no_king", "You had let the strong ones argue about who was to be king. They still haven't settled it. The bear says that it's the best part of the whole arrangement." },
		{ "o_bt_bridge_oath", "You'd sworn to it at the one gate you could have broken. There are people here tonight, passing the salt, who were on the other side of it with their eyes shut." } },
	x = { "Go round again with the soup", "It is thin. You don't pass that on." },
	y = { "Give the girl with the bow your chair, and slip out", "She's known for a week. She has put a bun in your pocket. \"They'll manage,\" she says. \"They've got so much to complain about.\"" } }

E.dm_end_dynasty = { text = [[There's a school in what used to be the well square, and you're visiting it.

They've all been washed. There are forty of them in red smocks, cross-legged, with their hands on their knees. They do the First Hunger for you. They breathe in, and the lamp on the teacher's desk goes down a little; they breathe out, and it comes up. It's very nicely done. Then a small boy with a cold tells you the names of the nine. He gets them right.

"And who gave us the Hunger?" says the teacher. She's sweating.

"You did," says the boy. He's looking at your boots.

There's a red lantern on every gate from the coast to the mountains. It has been ten years. The roads are good. You did that; there's a man whose whole work is ditches. Nobody's gone hungry since the second winter. There isn't one person in the whole country who's chained up to a wall. It's in the law. You wrote it yourself, and you know why, and you've never said.

{m}

There were some people who didn't care for it. There always are. They're looked after. The Hunger has them, and the family gets a letter, and so much a month. It's quite a good sum. You signed for it.

{a}

"Has anyone got a question?" you say. It's what one says.

They haven't. You can feel the teacher not breathing. And then there's a girl at the end, who's got thin wrists, and she's got her hand half up. She's looking at it as if it had gone off by itself.

"My uncle's in the north," she says. "He writes that it's the worst time that there's ever been. He says it's like night." She's thinking it out. "But it's Tuesday. We have noodles."

Nobody moves. The man with the ditches is looking hard out of the window.

They're waiting to see what your face will do. You used to have so many things to say about this. You look at her; and what you're thinking is that you'll have to see that somebody writes that down, and that it's going to be you, and what the form is called.

"Yes," you say. "It is Tuesday."]],
	m = { { "o_dm_freed", "There was a girl on the steps, once, with her foot chained to the wall, and you'd let her go. It was one of the first things that you ever did here. You think about it at about this time of day. She'd be the same age as the teacher." },
		{ "o_dm_massacre", "You came here by way of Five Rivers Pass. They've planted it with apple trees. They do extraordinarily well." },
		{ "o_dm_terms", "At Five Rivers Pass you had taken their terms, when you could have had all of them. It's in the primer. There's a woodcut, and you look very tall." } },
	x = { "Find out what became of the uncle", "He's got a letter coming. You take it out of the pile. You haven't got anything to put in its place." },
	y = { "Leave your seal on the teacher's desk, and go out by the back", "She'll think it's a test. She'll sit and look at it until dark. By then you're out past the last lantern, and it's extremely quiet." } }

E.dm_end_idol = { text = [[There's a war about your thumb.

It's the left one. It's lying along your knee, with the tip of it slightly up. In the Eastern Temple they hold that this means mercy. In the South they've got a very old scroll that says that it was always flat. There are two armies. They meet at a river, and they both shout your name; and you feel each one of them go out, as you might feel somebody blowing on your hand.

You don't do anything. You've got quite good at it.

They wash you on feast days. They've put a roof on you, and then another roof on that. There are people who've walked for a year to be here, and they get up to the rail at last, and it's their turn, and they look at you; and what they say, nearly all of them, in a whisper, is "Please." You used to wait for the end of the sentence.

{m}

Mo Rui was old, and then she was carried in, and then she was a statue, on your right. It's not at all like her. She used to put her forehead down on the step every morning, and tell you what you'd decided. She had such a happy voice. You think, now, that she knew. You think that she may have been the only one of them who really did talk to you, since she was the only one who never thought that you were going to answer.

{a}

There's a library about it. It's got four floors. "The Silence of the First Day." "Whether the God Has Blinked." There's a school that says you're testing them, and there's one that says you're asleep. There's a boy who sweeps up at night, who hasn't read any of it. He leans on his broom.

"I don't think that you want anything," he says. "I think you got here, and everyone was looking, and you didn't know what to do. And then it had been too long."

He waits, for a bit, to be polite.

You're the largest thing in the south. There are ten thousand lamps lit. Everything that you'd need for it is right there: there's a tongue, there's breath. It'd only be the one word.

He nods. He finishes the step. He takes the light with him.]],
	m = { { "o_dm_watched_rite", "You had watched it, that first one. You could have got up. It's odd how small it was, looking back: one stone room, one old man with a brush. You could have stopped the entire thing by asking for a glass of water." },
		{ "o_dm_silent", "They've carved the three days over the door. You remember them quite well. You'd been waiting for somebody to tell you that it was a mistake." } },
	x = { "Move your thumb", "There's nobody there to see it. It's the best thing that you have done for ages." },
	y = { "Get up", "Both your knees go off like doors. You stand there in the dark in a paper crown. Nothing happens to you at all." },
	wake = "It'll go on for hundreds of years, and it won't matter that you've gone. That's what you find out. It's only the fourth winter; you go out past the pilgrims in the sweeper's spare coat, and in the morning Mo Rui puts her forehead to the step, before an empty chair, and tells it what it wants. And then she smiles. She thinks that it's never been so clear." }

E.dm_end_lanterns = { text = [[It's the last one. It's lying on its side in the ditch, on the hill road, and it's still lit.

There were three hundred at midnight. Now it's that grey time when you can see your hands, and you'd as soon you couldn't. Half of the roofs are off. There's a cow on the smithy. The old men are sitting along the wall of the well in a row with their pitchforks across their knees, and nobody's told them yet that they can stop.

"Is that it?" says one of them.

You go over and look. There's a red paper lantern, and there's half an inch of candle. It's got a very small flame, and it's leaning towards you. Everything that's lit leans to you a bit. You've stopped noticing.

{m}

It was all of them at once, in the dark, up against the inside of your ribs. "Let me out. It's only one hill. It's only forty old men. You'd be the size of the sky." And you had said that you were busy. It was perfectly true. You'd had a gate to hold.

"Well?" it says now. It's hoarse. It's been a long night for everyone. "I'd have thought that you would be crowing."

"I'm tired," you say.

"So am I," says the Hunger; and it sounds quite surprised.

{a}

They'll take the catacombs down for the stone. It's good black stone, and there's a well-house wanted. They'll put up a plaque, and it'll take them a month to agree on it, and in the end it won't say anything about you. It'll say LIAN, and under that, PUT ASH ON THE DOORS. You're asked if you mind. You say that that's just how it was.

She's coming up the road now. She's got a grey smear right across her forehead and no eyebrows. She's got a loaf. She sits down in the ditch, and tears it, and there's a moment while she looks at you, and at what's looking out of you, and she makes up her mind; and she tears your half in half.

"Does it eat bread?" says Lian.

You've never asked. You both of you wait, to see what it'll say.

The lantern burns down to the paper. It gives a sort of cough. And over the hill, not hurrying, there's the ordinary sun.]],
	m = { { "o_dm_held_gate", "You had held the gate. It isn't there any more, there's only the two posts, and you're finding it hard to let go of the left one." } },
	x = { "Give it the crust", "It's quiet for so long that you think you've hurt it. \"There's salt in that,\" it says." },
	y = { "Put a roof back on something, and then go", "You do four. You aren't good at it. They'll leak in all the same places for a hundred years, and nobody will hear a word against them." } }

E.dm_end_sovereign = { text = [[You open the door from this side.

It comes up through you like the tide coming into a cave. You were a person on a ledge, with a lantern; and then you're the ledge, and the cave, and the mountain on it; you're under every floor in the world, looking up through the cracks. You're the size of the sky. Every hunger that there is, is yours. There's a baby in a town by the sea who wants its milk, and you want it so much that the waves stand up.

It's one moment. You'd been told that. Nobody had told you that it would be the best one.

{m}

And then you're the voice.

It's less. It's a good deal more than you were, and it's less than that. The thing itself has gone by you, going up; you can hear the Throne crack, a year before its time, like a plate. It never looked back. It had been in there for so long, and it was so lonely, and it had told you all about it. You had thought that you'd be going together.

You're what it talks with, that's all. You go into them at night, when they're asleep. It's got an age named after it now. There's a man in a burnt town with his face to the wall, and you come up through the dark behind his eyes, warm, and kind, and very large. "You could have it all back," you say. "You'd only have to open the door." They nearly always cry. You sound so sorry for them.

{a}

They write it down, the clever ones. They compare. It's the same voice for everybody, and it always says the same things. And there's one old woman, who isn't clever, but she's had it every night for sixty years, and she's told her daughter something that isn't in any of the books.

She says that if you don't answer it, it doesn't go away. It hangs about. It stops doing the voice. It'll ask you, after a while, if there's a light on where you are. It'll ask what you had for your supper.

She tells it. She thinks that there's no harm in that. "Soup," she says, into the dark. "Barley. I'd burned it a bit."

And there's a sort of silence, she says, like someone standing at a window.]],
	m = { { "o_dm_listen", "You'd asked them what the Hunger was, on the very first day. They told you for a month, with murals. Nobody ever thought to mention that it was lonely." },
		{ "o_dm_freed", "There's one who never hears you. She used to have a chain on her ankle. You go by there most nights, all the same, and look in; she sleeps like a stone, with the door wide open." } },
	x = { "Stay by the old woman's window", "She leaves a bowl on the sill. You couldn't eat it. You're there every night, until it's cold." },
	y = { "Find out if there's any of you left over", "There's a bit. It's about the size that you used to be. It's still sitting on that ledge with the lantern, with its mouth open." },
	wake = "It's what the dark had shown you, down there: the whole of the age, every night of it, in the time that it takes to blink. You've got your hand on the door. It's open the width of one finger. Something has gone out through that, and it won't be got back, and the Throne has a crack in it that wasn't there this morning. You take your hand away. You climb up for three days, without a light, and it doesn't call after you. You'd almost sooner that it did." }

E.hm_end_justice = { text = [[You read them out on the last night of the year. It takes until two in the morning.

You didn't think that anyone would come. The first time it was you, and Little Tan with a rug round him, and the laundry girl's mother, who'd walked up from the town. You stood in the Hall of the Bell with the book. It's a plain grey book. "Aled, kitchen," you read. "Bo, kitchen. Bo, stables." The elders had come in at the back by then. They'd each got a look as if they had only been passing.

Now you can't get everyone in. They stand down the stairs, with lamps.

{m}

It had cost something; people forget that. Elder Qing had asked them to weigh it, one servant a year against a province, and he had been right about the province. They came down out of the passes that same winter with the snow behind them. And the sect stood there in its blue silk, and it hadn't got a founder under the mountain any longer to do it for them, and it was ashamed; and it went out and fought. There are nineteen new names from that. You read those as well. You put them in with the others, in the order that they went. Nobody's ever said that you shouldn't.

You'd gone down to him, that morning, with the key. He was two hundred years older than he'd meant to be. He'd got no idea. "Is it still the same people?" the founder said. He could hardly whisper. "They used to bring me my tea. I thought that they'd changed the girl." So you told him. You sat with him, and he cried without any water. "Thank you," he said, about noon; and there wasn't anybody there.

{a}

They wanted you to be Sect Master, after. You've got a room by the back stairs, next to the brooms, with a desk in it. There's a line outside it most days. They come in, great tall disciples with swords, and they stand on one leg. They say, "I only wanted to see that you've got me down right."

"Tan, second courtyard," you read. It's nearly the end. He always comes and stands where you can see him. He's in the book, just the once, on a line all by itself, in different ink. It says, "Pulled me out."

You turn the page. The next one's blank. You've never liked to say how you feel about that page. You leave it open for a bit, so that everybody can have a look at it.]],
	m = { { "o_hm_blackmail", "You'd nearly sold it. You had gone to him first, with the proof under your robe, and named a price. That's in the book too. It's on the inside of the cover." },
		{ "o_hm_silent_trial", "There was one day when you were asked, straight out, and you said nothing. You read that date aloud. You don't explain it." },
		{ "v:hm_secret", "The robes are in the cedar chest, washed, and folded the way that you'd found them. There's one that would've been yours. It's two sizes too big." } },
	x = { "Shut the book, and help to stack the chairs", "An elder takes the other end of the bench. He's not done it before. You show him which way it goes through the door." },
	y = { "Give Little Tan the book to mind", "He holds it as you'd hold a baby. \"What if I spell it wrong?\" he says. You tell him that they'd sooner be spelt wrong." } }

E.hm_end_master = { text = [[The new Sect Master of the Azure Bell is late, because of the floor.

They're all waiting for you in the great hall. There are four hundred people in blue silk and a delegation. You were on your way. You'd got the hat on. But there's a corner, just by the third pillar, where whoever does it now goes round instead of into; and you know that corner. You did it for two years. You had to go back for the broom.

It lives in your study, behind the door. The elders think that it's a symbol.

{m}

It rang for you. You'd only put your hand on it to see if it was cold. It went through you like a drink of water, and when you turned round there was a whole hall of people on their knees, and the only one who was still standing up was Little Tan, with a tray. "Well, I can't," he'd said. "I've got the cups."

So servants go in for the tournament now, every year, and nobody has to be drowned first. Two of them have won it. The old well's got lamps round it. You learned everybody's name, and then you made the elders do it. It took them a year. You used to stop them in the corridor. "Who's that?" you'd say. "With the bucket?" There's one who still writes them on his cuff.

And it's the strongest sect in the province. It wasn't what you were doing it for. It just turns out that there'd been about three hundred people up here whom no one had ever asked.

{a}

You get into the corner. You get it properly, with the side of the bristles. There's somebody behind you.

He's new. He's about fourteen, and he's in the grey, two sizes too big, and he's carrying a mop, and he's horrified. He can see the hat.

"You missed a bit," you tell him.

He looks at the corner. He looks at you, and the four hundred people through the door. You can see it going on in him: you can see just how frightened he is, and then, coming up slowly from underneath, something else.

"I hadn't got to it yet," he says.

There. You could nearly cheer. You hold out the broom, so that he can see the grip; it's worn down in two places, with your hands. "This one's better for corners," you say. "Bring it back."]],
	m = { { "o_hm_complicit", "You'd known about the well for a long time before you did anything. You had been doing well. You put the lamps there yourself, and you light them yourself, and if anyone thinks that it's modesty you let them." },
		{ "o_hm_pill", "There was a pill, once, at a bad time. You've told the juniors about it. You told them how good it was, too, because nobody had told you that." } },
	x = { "Go in and be bowed to", "The hat's on sideways. Nobody says so. Little Tan does it with his eyebrows, from the back." },
	y = { "Send in the boy with a note, and go down the back stairs", "The note says, \"Ask him what he'd do.\" It's the best meeting they've had in years." } }

E.hm_end_people = { text = [[It's flat. It's meant to be an A, and it's nowhere near.

They've got it up in the square on three poles. They had cast it that winter in a hole in the riverbank, out of the tithe: every copper that Bell Town hadn't sent up the mountain. It's got a lean on it. You can see a coin in one place, with the head still showing. And there's all of the town, in its good clothes, standing about in the slush, and old Feng has just given it a whack with his stick. It goes donk.

There's an awful silence. Everybody looks at you.

Then the noodle woman starts to clap. She's crying. "It sounds like my husband," she says.

{m}

It rings for drill, and for harvest, and if there's a cow in the river. It rang all of one night, the year of the flood, and people followed it home. There was a man from a sect in the east who offered to come and tune it. They were very nice to him. They gave him his lunch.

The one on the mountain was always the better bell. Nobody minds. There are fewer of them up there each year; it was a school for a while, and then it was mostly a library, and there's a tea house now, by the gate, for the view. Gu Han does the cakes. He's good at it. You can still see how he'd hold a sword.

{a}

It came down the hill by itself, after that. You couldn't have kept it in if you'd tried. You'd showed the ferryman how to breathe, because of his back; and he showed his sister. There's a grandmother in Weir Lane who can walk up a wall. She does it for the gutters. One or two of them went bad. You had to go and see to that, and you've never felt so tired. But mostly you gave some farmers the secret of the immortals, and what they did with it was get the hay in.

You're on the bench outside the noodle shop. Your broth's going cold. There are some children at the bell, having a turn. They're supposed to be in lessons. There's a very small one who can't reach, and she's been hanging on the rope with both feet off the ground, and it won't budge, and all of a sudden she breathes in, from the right place. You see it happen.

Donk.

It knocks her flat on her back. She lies there in the snow, with her arms out. She looks as though somebody has told her the most enormous joke.

"Again," she says.]],
	m = { { "o_hm_negotiated", "Nobody had died of it. People don't put up statues for that. You had stood out in the road with your broom and talked at Gu Han until his horse got bored." },
		{ "o_hm_cracked", "You'd rung the one on the mountain so hard that it cracked from lip to crown, and that was the end of the sect as anyone had known it. Somebody came down with a barrow, a month later, very stiff, and asked if the town would like the pieces." },
		{ "o_hm_fought_sect", "There are eleven names on the inside of the bell, where you can't read them unless you lie down. You've done that. Everybody has, once." },
		{ "o_hm_well", "You'd come down here with nothing but what you knew about a well. You told it in the noodle shop, in a whisper. You remember how nobody finished their bowl." } },
	x = { "Give her a leg up", "She does it eleven more times. The noodle woman comes out and shouts at the pair of you." },
	y = { "Pay for the broth, and go and see about a noise that you've been hearing", "It isn't the bell, and it isn't the other bell. It's lower down than that. The noodle woman won't take your money. She never has." } }

E.hm_end_well = { text = [[This is Little Tan's, the rest of it. You only had the beginning.

He had pulled you out, that first morning, and thumped you on the back till you coughed. He'd had the bunk under yours. And then he had got his blue robe, and he'd stopped saying hello. He used to go round by the other side of the yard. He'd heard things, you see, in blue, and he couldn't think what to do with his face.

You went quietly. Elder Qing waited while you found somewhere to lean your broom. He gave you his arm, because of the ice. You could have shouted; half the sect was in that yard. Little Tan was coming down the steps with his sword on. He saw who it was, and he saw which way you were going. He stopped, and he looked very hard at his own boots.

You thought: he's frightened. You didn't like to embarrass him.

{m}

In the morning there's your broom, up against the well, quite neatly.

He stands and looks at it. Somebody calls him. He's late for sword drill, and he takes the broom, in his blue robe, and he does the yard. He does all of it. He's never told a soul what it was that went, that day; he only noticed that he couldn't hear the bell any more. It was ringing. He could see it move.

Nobody writes down a servant. If you ask up there, there was never anyone of that name. The founder lived until the next spring but one.

{a}

He got on. It's a funny thing to do, if you can't hear. They made him an elder at forty. He was very quiet, and very correct, and never late; and there was something about how he'd look at you while you were speaking, as if he was waiting for you to say the other thing. Elder Qing retired. They say that he'd asked for it. They say that he'd asked on his knees.

And now Little Tan's Sect Master. It's his first day. They're all in the great hall, with the hat. He isn't there.

He's out in the yard, with his sleeves rolled up. He has got a barrow, and he's filling in the well. He won't be helped. It takes him until dark, stone after stone, and he's not young; and the whole Azure Bell Sect stands round the edge in its silk, and doesn't ask.

When it's done he goes and gets the broom. It's been behind his door for thirty years. He sweeps up round it, all of the grit, into the corners and out again, the way that he'd once watched somebody do it from the other side of the yard.

Then he sits down on the edge, and he says hello.]],
	m = { { "o_hm_forgot", "You'd known what was down there. You had made up your mind to forget it, and you'd very nearly managed." },
		{ "o_hm_head_down", "You'd kept your head down. Everyone had told you to. It's good advice; you can see, from here, exactly how far it goes." } },
	x = { "Say it back", "It's thirty years off, and through all that stone. He looks up, though. He looks up as if it had been the bell." },
	y = { "Find out where the water goes", "It doesn't go anywhere that Elder Qing knows about. You had been counting on dying. It's a great shock to come out in a river." },
	wake = "The old man had taken all that he needed, and he was tidy, and he put what was left of you down the shaft. He never thought to ask where the water went. It goes under the mountain for four miles, and it comes up in some reeds. You lie there with your hair full of duckweed. There's nobody of your name in the world; nobody's even looking for you; and there is something in the ground, singing. Little Tan will be out there with your broom by now. You ought to go back and tell him. You think that it'd only put him in the same water. And then you think that that's a coward's reason, and that you'll have to go and get brave enough to knock on his door." }

E.cxw_away2 = { keep = true, text = [[The letter finds you a year later. The ferryman's brought it. He won't say who paid him.

"They looked cold," he says. He's got the youngest on his shoulders, the one that bites.

You've got a net across your knees. You know who it's from before you have it open. It's in very small writing, as though he were ashamed of taking up the room; and he's started on the back of something, a list of lamp-oil, and gone round the edges.

They'd got to the Throne without you, the monk says. He isn't complaining. There's somebody there called the Warden, who's been very decent about blankets. There's a crack. There is a chair, and somebody's got to be sitting in it, and for a while there somebody was. He doesn't say which of them. He says, "She slept for four days after, and doesn't like to be asked."

It isn't holding. He's gone over that sentence twice, with the brush nearly dry. The sky above the place has started to bend, he says; it looks like a spoon in a glass of water. The birds go round it.

There's a line about the weather, then. There's a line where he's plainly tried to make a joke, and has crossed it out.

And then right down at the bottom, by itself, he's written something slowly. You can see him stop and think in between the words.

"We are not asking you to have been there. We are asking you to come now."

You read it, and then you fold it up along his folds. The river's going by. It's a good river. It has never once wanted to know what you did before.

"Bad news?" says the ferryman.

"I don't know," you say. "I think that somebody's kept me a place."

The little one's looking at you, over his hair. She takes her thumb out. She gives the matter some thought. She leans down, a long way, and she doesn't bite.]] }

E.cxx_home2 = { keep = true, text = [[It comes back on a Tuesday, in the supermarket, by the frozen peas.

It's your teeth, first. They're humming. You think that it's the freezer. You've got a basket with an onion in it, and the good sort of noodles, that aren't good; and you're standing there with the door open, letting all the cold out, and there's a pull, just behind your breastbone. It's the shape of a thread. You had cut it. You'd been so careful. You'd thought that you had got it all.

There's a woman waiting to get at the sweetcorn.

It's Lanqiao. It's coming through as clear as the cold. There's water in the streets, and it's brown, and it's up to the second step. You've sat on that step. There are people on the roofs. There's somebody handing down a child, and somebody underneath with their arms up, who can't swim.

And they're saying your name. It's only the one person. They're saying it over and over, not very loudly, and they aren't calling; it's more how you'd say something to get to the end of a bad night. It's got a small careful sound to it. You know that voice. You know his handwriting.

"Are you all right?" says the woman.

You've been very good at this. You got up when it rang. You bought the onions. You had put your grey hoodie through the wash four times, and it still smells of smoke, and you never told a single person why you'd stand outside sometimes, last thing, and look at the bins, and try to breathe.

You'd gone the first time because the floor gave way. Nobody asked you. You had a voice in your ear the whole way down.

There isn't any voice. There's no guide, no white room, there's nobody at all who's going to push you. It's twenty to six. There's a song on about the summer. It's just you, and a freezer, and you could shut the door.

You put down the basket. "I think that I've left something on," you say.]] }
return E
