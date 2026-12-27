-- XianFork9 (v28 part 101): words for XianMains. The second real fork, at the Empty Throne: somebody asks what happens if there isn't a chair. The first road of it: you take the chair to bits, and give the bits away. It splits in four, and it doesn't come back. The endings are in XianFork10.
local M = {}
M.arc = {}
M.apart = "mf_"

M.ch = {
{ "mn_tq_1", "What If There Isn't a Chair", "sealed_throne_interior", [[It goes so quiet that you can hear the lamps.

"Say that again," says the Hunter.

You'd rather not. It had only been a thought. They've been going round and round it, who's to sit there, and for how long, and whether they'd get a cushion. You'd been looking at the thing itself. It's got four legs and a back. Somebody must have made it, on some particular afternoon.

"I only said, what if there wasn't one."

The Monk opens his mouth. He shuts it again. The Sect Heir's stopped with her pencil on the paper, and it's making a dot, and the dot's getting bigger.

"There would still be the weight," says the Warden.

"I know. I'm not asking about the weight."

It turns its head to look at the chair. It's knelt in front of that chair for ten thousand years, and you've the oddest feeling that it has only now looked at it.

"It was put there so that they would know where to find the person," it says slowly. "That was all. It was so that nobody should have to go and look." It stops. "It has been a very long time since anybody asked me one that I did not have the answer to."

Heaven's still leaning, and the Abyss, and the smell of soup. They don't seem to mind what you say. You think that they'd lean on whatever was there.]],
	{ { "\"I only wondered\"", "\"Well, don't,\" says the Hunter. She's gone and put her back against the wall. But you see her look at the chair again, sideways, as you'd look at a dog that had just said good morning.", "throne_deliberation", 0, { insight = 2, flag = "tq_wondered" } },
	{ "\"Who'd carry it, then?\"", "\"Whoever was nearest,\" says the Warden. \"I should think that they do already, a little. They would call it something else.\" The Monk says that his mother used to call it Mondays. Nobody laughs. You all go back to counting on your fingers; it's not the same, though, now that somebody's said it.", "throne_deliberation", 1, { insight = 3, flag = "tq_nearest" } } } },

{ "mf_tb_1", "A Hundred and Twelve", "sealed_throne_interior", [[It's the Monk who finds how it comes apart. He was a mason before he was anything else, and he can't leave a joint alone.

"There's a peg," he says. He's lying on his back under the seat, with only his feet showing. "Who'd have thought it? There's a *peg*."

It isn't one chair. You see that as soon as the first bit's in your hand. Somebody made a stool, once, with three legs. And the next one had put a fourth on it, as it wobbled. The one after that had had a bad back. They'd each of them mended it, all the way along, with whatever they'd got; and it's only from the front, with the light on it, that you'd ever have thought it was made of stars.

Every piece is worn in a different place. There's one that's got teeth-marks. There's a slat that's been stroked, along the top, by somebody's thumb, until it's as thin as a leaf.

The Hunter lays them out in rows on the floor. She's very careful about it. She doesn't say why.

"A hundred and eleven," says the Sect Heir. She goes back and does them over. "It ought to be a hundred and twelve. It's a hundred and twelve generations."

You all look at the Warden. It's got its hands on its thighs, in the clean place in the dust. It's got something under one of them.

"It was loose," says the Warden. "I was only minding it."

You've pulled out the last peg. And there it all is, at once, Heaven on your neck and the Abyss round your ankles; there's nowhere for it to go. It's looking for a chair. It goes round the room like a big blind dog, bumping into people. It puts its nose in your hand, and there's a chair leg in it.

It lies down.]],
	{ { "Let the Warden keep the one it's got", "\"I should not know what to do with it,\" it says. You say that you don't suppose anybody did, to begin with. It looks at its hand for a long time. Then it closes it, one finger after another, as though it were being shown how.", "mf_tb_2", 5, { insight = 4, flag = "mf_t_warden" } },
	{ "Put your thumb where the thumb's been, on the thin one", "It fits. There's somebody there; it's no more than the warm that's left in a seat. They'd been frightened of the evenings. They'd had a tune. You keep that one back, in your shirt, and you don't mention it.", "mf_tb_2", 2, { insight = 6, flag = "mf_t_thumb" } },
	{ "Get the sack, before anybody changes their mind", "They go in with a clatter, like kindling. \"Mind,\" says the Monk, \"*mind*,\" at every one. You sling it up on your shoulder. You'd thought that you would fall over. It's about as heavy as a wet coat; you could go a long way with that, you think, if you had to.", "mf_tb_2", -1, { insight = 4, flag = "mf_t_sack" } } } },

{ "mf_tb_2", "It's Friday", "sealed_throne_road", [[You've been round them all, and they've each taken one.

The Monk took a peg. He's going back to his temple, with it in his sleeve; he's got forty people who've been sitting still for years, he says, and never been told what for. The Sect Heir's got a bit of the back. She's written down which bit. "I'm going to have to tell my grandmother that it was never a throne," she says. "I'm going to *enjoy* it." And the Hunter's got the piece with the teeth-marks. She turned it over, and she put it down her boot, next to the knife.

"What do I do with it?" she says.

"You'll get a sort of pull. It's like somebody getting hold of your sleeve."

"And what do I do?"

"Pull back."

She thinks about it. "That's all?"

"I think that it's all that it ever was," you say.

They go off down three different roads. You'd have liked it to be longer. The Hunter looks round, at the bend; she's got her hand up to wave, and she stops, with her head on one side, and you see her lean. It's only a very little. It's as you'd lean on a door, so that somebody inside can get the bolt across. Then she grins all over her face, and she's gone.

There's a hundred and eight in the sack.

The Warden's come as far as the gate. It's got one foot over the sill, and it's looking at the foot. There's a man going by, with a ladder.

"Good morning," says the Warden. It has clearly been practising. "It is Tuesday."

"It's Friday, mate," says the man.

You watch it go in. It takes a while to get to the bottom.

"*Friday*," says the Warden.]],
	{ { "Ask it if it wants to come", "\"I was made to answer questions,\" it says. It looks up the road, and down it. \"I find that I have got one.\" It comes with you for eleven days. It asks everyone you meet what the time is, and it thanks them, and it's no use at all with the sack.", "mf_tb_3", 5, { insight = 4, flag = "mf_t_friday" } },
	{ "Leave the gate open behind you", "There's nothing in there now but some lamps. You prop it, with a stone. When you look back, from the bridge, there's a goat has gone in; and there's the Warden, on the step, in the sun, with its face turned up, being asked something by a very small girl.", "mf_tb_3", 3, { insight = 3, flag = "mf_t_gate" } },
	{ "Go fast, while the weather holds", "You can feel it, over the hills, on both sides. It hasn't noticed yet. It's like carrying a full bowl over somebody asleep. You do nine miles before you've let your breath out.", "mf_tb_3", 0, { insight = 3, flag = "mf_t_fast" } } } },

{ "mf_tb_3", "Mrs Pobjoy's Shelf", "river_village", [[You'd thought that you'd have to look for the right sort of person.

You'd got a list. You wanted them steady, and wise, and not after anything. You go by a good many doors, on the first day, and by the evening you've still got a hundred and eight, and your shoulder hurts, and there's a woman shouting at you from a yard.

"Is that wood?" she says. "Is it any *good*?"

She's called Mrs Pobjoy. She's wanted a shelf up over that sink for eleven years. You start to explain. You get as far as Heaven, and she says yes, yes, but is it straight? She's got it out of your hand. She's got a nail in her mouth.

It goes up over the sink. She puts a jug on it.

"There," says Mrs Pobjoy; and she stops, and she looks at her sleeve.

You've been afraid of this bit. You've been wondering what you'd say.

"Oh, get *off*," says Mrs Pobjoy to the Abyss. She gives it a shove, with her hip, the way she'd shut a drawer. She goes back to the potatoes. "Does it do that much?" she says.

"About once a day."

"It'll have to wait its turn, then," says Mrs Pobjoy.

So you tear up the list. You do forty in a month. It's a cricket bat, and a wedge for a door, and the seat of a swing. There's a boy who has got one for the mast of a boat, in a puddle; the whole of the sky leans on him one dinner-time, and he says that he's *busy*.

And there's a duke. He has you stopped, on the road. He's called Wilmot, he's got very good boots, and he's heard. He'd like to buy all of them. He's not a bad man, he says; he'd only like to be sure that they'd gone to someone responsible. He's brought a cart.]],
	{ { "Give him one, like everybody else", "\"One,\" says the duke. He holds it as if it were a fish. You tell him that he'll get a pull. He'll have to do it himself, you say; it doesn't work if you send a man. You hear, long after, that he's had it put into his own chair, underneath, where nobody'd know, and that he's taken to getting up early.", "mf_tb_4", 4, { insight = 4, flag = "mf_t_duke" } },
	{ "Tell him that Mrs Pobjoy got in first", "\"Who's she?\" says the duke. You say that she's holding up a corner of the world, just at the moment, with a jug on it. He turns the cart round. He goes and has a look, they tell you; he stands in her yard with his hat off. She has him chop some kindling.", "mf_tb_4", 3, { insight = 4, flag = "mf_t_pobjoy" } },
	{ "Sell him three. You've got to eat", "It's a lot of money. You count it, that night, and you count what's in the sack. It wasn't yours to sell; but then it wasn't anybody's. You buy boots. They're very comfortable, and you hear them the whole way.", "mf_tb_4", -6, { insight = 3, flag = "mf_t_sold" } } } },

{ "mf_tb_4", "The Man Who Put It Down", "refugee_road", [[You see it from the ridge, and you think that there's something wrong with your eyes.

It's a village, called Nether Sallow, and it's on a slant. The hill's level. It's only the village that isn't. All the chimneys lean over the one way; there's a pond that's gone up at one end, like soup in a bowl when you tip it. There's a cow on the roof of the chapel, chewing. Everybody's sitting along the top of a wall, in a row, with their feet braced. It'd happened at breakfast. They're all there; they've counted. They've been there for two days, and they've got a sort of rota for the kettle.

"It's Ezra Dunnock that you'll want," says the end one. "He's stopping indoors. He won't look at us."

You have to go up his garden on your hands and knees.

He's got it on the table. It's a nice bit, from one of the arms. He'd been using it to prop the window.

"She was poorly," says Ezra Dunnock. "My wife. It was three nights, and I'd not slept, and it kept on *pulling* at me. I said, not now. I said, can't you see that I've got my hands full? And I put it down in the grass. It was just while I got her some water." He's holding his own wrist. "She's better. She's out there on that wall. It was only while I got her some water."

You don't know what to say to him. You'd never told them. You'd said, pull back; you'd said that it was easy. You'd thought it such a clever thing to have found out, that anyone could do it. It hadn't crossed your mind that then it'd be anyone, all of the time, with a pan boiling over.

The window's come down. The whole house creaks.

"I'll take it up again," he says. "I will. I only want you to tell me what I do the next time."]],
	{ { "\"You shout for next door\"", "You go along the wall, and ask who lives nearest. It turns out that they'd have been glad to. They'd heard her coughing, and they hadn't liked to ask. By the evening there's a string, out of his window and in at theirs, with a tin on it. The pond goes down, all in one go, like somebody sitting back.", "mf_tb_5", 7, { insight = 6, flag = "mf_t_string" } },
	{ "Take it from him, and hold it yourself while he sleeps", "You do it for three nights, sitting on his step. You level the place up an inch at a time, so as not to spill anybody. He sleeps like a stone. You've got ninety houses in your one hand; and you think, quite clearly, *it'd be easier if it were just me.* It frightens you. You give it him back on the Thursday.", "mf_tb_5", 4, { insight = 6, flag = "mf_t_three" } },
	{ "Tell him that he shouldn't have put it down", "It's true. He nods. He goes on nodding for a good while after you've stopped. He picks it up, and it all comes level, and the cow gets down by herself. Nobody on the wall says a word to him. He's very careful with it, after that. He doesn't go out.", "mf_tb_5", -7, { insight = 4, flag = "mf_t_blamed" } } } },

{ "mf_tb_5", "Somebody's Been Collecting", "riverbend_town", [[You've done them all. You had the last one off your hands in the spring, and you thought you'd just go back along the road and see how everybody was getting on.

The swing's gone.

"A lady came for it," they tell you. "She was ever so nice. She'd a paper about Nether Sallow." It's the same at the next place. She'd sat down with them. She'd asked if it wasn't rather a lot, on top of everything else; and somebody'd burst into tears, and said that it was. She'd given them a new door-wedge. She'd thought of that.

There's a pale mark over Mrs Pobjoy's sink. "I'd have told her where to put it," says Mrs Pobjoy. "But I was at my sister's. It was him that let her have it." Her husband's gone out to look at the pig. "I keep on shoving," she says. "I'll be stood here, and I shove, and there's nothing there. I nearly went over."

You find her in a barn, outside of Riverbend. She's about fifty, with her sleeves rolled up, and glue on her chin. She's called Lettice Gannet, and she was on that wall.

"I had the baby with me," she says. "I'm not cross with Ezra. I'd have put it down as well. That's just what I'm saying." She pushes the hair out of her eyes, and gets glue on that. "You gave it to people who've got enough to do. It's a wicked thing to give to someone who's tired. I thought, there ought to be one person, and they ought to have nothing else on; and the rest of us could sleep."

She's got it nearly all together. She's better at it than any of them were. It's got four good legs, and arms; it doesn't wobble. It's standing in the straw, with the sun coming down on it through a hole in the roof, and you'd swear that it was made of stars.

There's a cushion.

"I wasn't going to steal it," says Lettice Gannet. "I was going to sit there."]],
	{ { "Ask her who'd be minding the baby", "\"My mother,\" says Lettice. She says it straight off; she'd worked it out. And then she doesn't say anything. She rubs at the arm of the chair with her cuff. \"I'd be able to feel her,\" she says. \"Wouldn't I? I'd feel if she was all right. It said that, in the paper.\"", "mf_tb_6", 4, { insight = 6, flag = "mf_t_baby" } },
	{ "Tell her that you'd thought of it too, on Ezra's step", "\"It'd be so much *tidier*,\" says Lettice Gannet, and you say yes. You're both sitting in the straw by now. It's a relief, to say it to somebody. You look at that cushion, the two of you, like a couple of children outside a baker's.", "mf_tb_6", 1, { insight = 7, flag = "mf_t_tidier" } },
	{ "\"They gave you them. All of them? Did anybody say no?\"", "\"There was one,\" she says. \"There's a little boy, with a boat.\" She'd offered him a proper one, with a sail. He'd said that he couldn't, thank you, as it was his turn. She'd thought about that a good deal, going home.", "mf_tb_6", 5, { insight = 7, flag = "mf_t_boat" } } } },

{ "mf_tb_6", "Nearly a Chair", "riverbend_town", [[It comes that night. You suppose it had been going to.

You've stopped for supper. There's a wind gets up; and it isn't wind. The lamp's hanging out from its hook, sideways, as stiff as a stick. The straw's all gone up to one end of the barn. It's Heaven, and it's leaned, and there's hardly anybody left who's leaning back.

There's a man with a peg, far away up north, with forty people holding on to his sleeves. There's somebody with her heels dug into a hill, swearing. There's a child, with a boat. You can feel every one of them. And it's not going to be enough.

"It's one bit short," says Lettice Gannet. She's shouting. She's got her arms round the thing to keep it from sliding. "I've got the place for it, it's just the last one, it's the back rail. Have you *got* it?"

It's in your hand. You'd kept one, too. You'd never told anybody. You'd told yourself that you were only minding it.

You look at it. It wants to go in. It's pulling like a fish. It'd make such a small noise, that peg, going home, and then it'd stop; and there'd be someone good in the chair, who'd come here of her own accord, with a cushion. There's not one of those hundred and twelve who'd ever had a cushion.

There's a saw, on the wall. There's the stove, and it's lit.

And the door's banging, and there's the road; and you know where they live. You know every one of them. You know whose shelf it was.]],
	{ { "Give her the rail", "It's a small noise. It's just as you thought. And the wind stops, and the lamp comes down, and swings. Lettice sits. She puts back her head. \"Oh,\" she says. \"Oh, is that all of them? Oh, look. They're all *asleep*.\"", "mf_tc_1", -3, { insight = 5, flag = "mf_t_rail" } },
	{ "Take down the saw", "\"It's not that there's too many people holding it,\" you tell her. You've got to yell. \"There aren't *enough*.\" She stares at you. You see her look at the chair; it's the best thing that she's ever made. She looks at it for about as long as it takes to say it. She gets hold of the other end of the saw.", "mf_ts_1", 7, { insight = 7, flag = "mf_t_saw" } },
	{ "Put it in the stove, and then the rest", "\"What'll *hold* it?\" screams Lettice Gannet. You say that you don't know. You say that you don't think anyone's ever tried it. You've got a leg under each arm. It burns blue. It burns as if it'd been waiting to, all this time, and had been too polite to bring it up.", "mf_tl_1", -2, { insight = 7, flag = "mf_t_burn" } },
	{ "Take it apart again, and start walking them home", "You've got the pegs out by ten. You take half, and she takes half. You run. You go all down that valley in the dark with your arms full, banging on people's doors. \"It's *yours*,\" you're shouting, \"it's yours, I'm sorry, somebody thought that you were tired.\" There's a window goes up. \"I *am* tired,\" says Mrs Pobjoy. \"Give it here.\"", "mf_tr_1", 6, { insight = 6, flag = "mf_t_home" } },
	{ "Tie a string to it, and throw the other end out of the door", "It's the tin that you're thinking of, on Ezra's window. You haven't got a tin. You don't look to see who's there. You throw it out into the dark, and you hang on, and you shout for next door; and for a bit there's nothing. Then it goes tight. And it goes tighter. \"How many of you *are* there?\" bawls Lettice. She's got the saw down before you've asked her. There's going to have to be a piece for every one of them.", "mf_ts_1", 9, { insight = 8, flag = "mf_t_threw" }, { flag = "mf_t_string", flagText = "a string, from one window to the next, that you once put up at Nether Sallow" } } } },

-- the chair goes back together
{ "mf_tc_1", "Somebody Good", "riverbend_town", [[She's wonderful at it. You've got to say so.

You've never known such a summer. The rain comes on Wednesdays. The river goes by just under the lip of the bank, as though it had been asked to. There's a whole street in Riverbend that'd had the damp for sixty years, and it's gone. People stand about outside their doors, of an evening, with their hands hanging down.

You bring her soup. She drinks it with her eyes half shut. She's smiling.

"There's a man in Heshan who's dropped a plate," says Lettice. "It's all right. I got it."

"You caught a *plate*?"

"It was his mother's." She looks thinner. She looks very happy. "I thought that it'd be heavy," she says. "It isn't. It's only that there's such a lot of it. I keep wanting to tell somebody; and then there's something else wants doing."

They've put up a rail, so that people can't touch her. It was only sensible. There were some who'd come and hang on her hands. They've taken off the barn, and built something better, with pillars. It's got somebody on the door. It's you.

They bring the baby on Sundays. She's walking. She's got hold of the rail, with both fists, and she's bouncing. "Up," she says. "Up. Up."

"In a minute, my lamb," says Lettice Gannet. She doesn't open her eyes. There's a boat out past the islands, in a fog. "Mummy's just got to do this."]],
	{ { "Lift the child over the rail", "There's a rule. You're the one who's supposed to say it. She goes across that floor like a clockwork mouse, and she gets up on her mother's lap, and puts her thumb in. Something goes over, a long way off; you both hear it. \"Oh dear,\" says Lettice. She's holding on to that child with both arms. It's a whole minute before she lets anyone take her.", "mf_tc_2", 5, { insight = 6, flag = "mf_t_lifted" } },
	{ "Tell Lettice that somebody else could catch the plates", "\"Who?\" she says. She isn't being proud. She really does look; you can see her go right round the world, house after house. \"They've all got so *out of practice*,\" says Lettice.", "mf_tc_2", 2, { insight = 7, flag = "mf_t_practice" } },
	{ "Say that it's time, and walk them to the door", "\"Say bye-bye,\" says the grandmother. The little girl looks at the rail. \"Bye-bye, chair,\" she says. You hold the door for them. It's a very heavy door, and it shuts without a sound; they'd been so pleased with that.", "mf_tc_2", -6, { insight = 4, flag = "mf_t_byebye" } } } },

{ "mf_tc_2", "Out of Practice", "riverbend_town", [[It's a little thing that you notice first. There's a woman, on the steps, whose bag has split.

There are onions going everywhere, all down the street. There must be forty people. They've all stopped, and they're all watching the onions, and they've got such a nice, trusting look. They're waiting for it to be seen to.

It is, of course. There's a kind of flicker. The onions think better of it, and they roll back up. "Bless her," say the people. They go on.

You stand there. You'd put out your hand. You'd got it out in front of you, with the fingers spread; and you find that you don't know what you'd been going to do with it.

You go by Mrs Pobjoy's, on your day off. She's in bed. There's nothing the matter with her. She's only sat down, she says, one day, and nobody'd seemed to need her to get up. The jug's on the floor. "I used to have a *hip* on me," says Mrs Pobjoy.

And there's nobody who's cross. There's nobody who shouts for next door. You walk home through it. There's a whole country of people being caught, one after the other, before they've fallen; and you think that you've never heard it so quiet. You've heard it once. It was in a hall with some lamps.

"I'm so tired," says Lettice that night. She says it in a whisper, as if someone might hear. "I only thought that I'd have a turn. I didn't think. I can't put it down, can I? There's nobody would know what to do." She's got no colour in her eyes. They're like the bottoms of old bottles. "What day is it?" says Lettice Gannet.]],
	{ { "Tell her that it's Tuesday", "It's a Saturday. She'd wanted so much to be told something. \"Tuesday,\" she says. She lies back. She says it over to herself, once or twice, like someone patting a pocket. You sit there with her. You find that you've knelt down.", "mf_tc_end", -4, { insight = 6, flag = "mf_t_tuesday" } },
	{ "Tell her to drop something. Only something small", "\"I couldn't,\" says Lettice. You say, an onion. You see her think about it. You see her hold her breath. And you hear it, right down at the end of the street, one bump, and another, and somebody saying a word that you haven't heard for years. There's a sound of running feet. Lettice has got both hands over her mouth. She's laughing so hard that the pillars shake.", "mf_tc_end", 8, { insight = 8, flag = "mf_t_onion" } },
	{ "Ask her if she's sorry", "She takes the question seriously. She goes all round it. \"I'm sorry for me,\" says Lettice. \"I don't know if that counts. There was a boat, tonight, with nineteen in it, and they've all got home, and they're having their tea.\" She shuts her eyes. \"What would *you* have done?\" she says. You held the rail. You remember just how it went in.", "mf_tc_end", 1, { insight = 7, flag = "mf_t_sorry" } } } },

-- a splinter each
{ "mf_ts_1", "Sawdust", "riverbend_town", [[It won't be cut. You'd not expected that.

It isn't that it's hard. You get the saw on it, you and Lettice, at the two ends; and every time you lean, it leans. It pushes just as much as you do. You're both red in the face, and the whole of Heaven's coming down on the roof, and you're getting nowhere at all.

"Stop," says somebody. "*Stop*. You're bullying it."

It's a very old man in a nightcap. He's got a lantern. There's a street behind him, in its coats. They'd felt the barn go past.

He's called Isaac Cobb, and he's made coffins, and cradles, and a good many tables. He puts his palm on the seat. He waits. He's got his eyes shut, and his lips are moving.

"It's been told that it's one thing," says Isaac Cobb. "Nobody's ever asked it. You've got to go along the grain." He looks round. "How many of us is there?"

"In here?" says Lettice.

"No," says the old man. "*Of* us."

Nobody knows. It goes back, from one to another, out of the door and down the street, and you hear it getting smaller. *How many of us is there?* There's a woman holding a baby up. "Do you count *her*?" she calls.

And the wind drops, for a moment, as if it would like to hear that as well.

Isaac Cobb's got out his knife. It's got a blade like a sliver of the moon, he's sharpened it so many times. He sets it to the wood. He doesn't push. He only tells it where; and a long, clean curl comes up, as thin as onion skin, with the light going through it.

"Next," says Isaac Cobb.]],
	{ { "Go first, so that the rest can see how it's done", "It goes in under your thumbnail, near enough. It's no more than a splinter. You wait for it. It's a tug that you'd hardly notice; it's like a child's got hold of your little finger. You pull back. \"What's it like?\" they all say. You're trying to think of the word. \"It's *company*,\" you say.", "mf_ts_2", 6, { insight = 7, flag = "mf_t_company" } },
	{ "Send the first one to the baby", "There's an argument. She can't agree to it, says somebody, she's four weeks old. \"She didn't agree to the *rest* of it,\" says her mother. The baby's got the shaving in her fist. She waves it about. There's a corner of the sky, no bigger than a hat, that goes up again; and she's *delighted*.", "mf_ts_2", 6, { insight = 7, flag = "mf_t_infant" } },
	{ "Hold the lantern for him, till he's done", "It takes nineteen days. He won't stop, and he won't be hurried. You hold the light, and you shift from one foot to the other, and you see everybody in that country go by with a hand out. He says the same to each of them. He says, \"Mind, it's sharp.\"", "mf_ts_2", 5, { insight = 6, flag = "mf_t_lantern" } } } },

{ "mf_ts_2", "The Day That It Leaned", "nine_stair_city", [[You're buying a hat when it comes.

It's four years on. There's a splinter in everyone that you know. They've got them in lockets, and sewn into hems. Most people have forgotten; it's just that thing you do, about dinner-time, when you stop on the stairs and lean a bit.

It's all three, this time. It's Heaven, and the Abyss, and that warm one that you'd always thought was on your side. They've never all of them gone the same way before. The whole street goes white. The hats come off their pegs, every one, and hang there.

And the hat-seller says, "Oh, no you *don't*." She's put her shoulder down.

You feel it go. It's like being in a crowd when somebody shouts *heave*. There's a man up a ladder. There's a judge, who's stopped in the middle of what he was saying. There's a girl who's got nine stone of flour on her back, she's got no hands, and she's doing it with her *chin*. There's somebody in a prison, and somebody in a bath. There's a boat, in a puddle, going up and down. It goes on out; it goes on till it's people that you'll never see, who don't talk as you do, who've got a different word for soup.

None of them's strong. You can feel that. It's thirty million people, and there's not one of them who's any good at it.

It holds. It creaks. You're all of you standing there, in the road, with your faces screwed up, and your backsides stuck out; and it goes on holding.

It stops, after about a minute.

The hats drop. Nobody says anything. You're all looking at one another. "Well," says the hat-seller. She's gone pink. She's shaking. "Did you *feel* that? Was that *us*?"]],
	{ { "Shake hands with everybody in the street", "It isn't enough. It turns into something else, there's a man crying on a tax-collector; and somebody's fetched a drum. You don't get home until the morning. You've still not got a hat. You've got eleven invitations, and a cake.", "mf_ts_end", 7, { insight = 8, flag = "mf_t_shook" } },
	{ "Ask who it was that wasn't leaning", "You'd felt that, too. There'd been some gaps. There's an old fellow, over by the wall, who's gone scarlet. \"I'd my hands full,\" he says. \"That's all right,\" says the hat-seller. \"I had yours.\" He looks at her. He's looking at her as if she'd got a lamp behind her. \"I'll have yours tomorrow,\" he says.", "mf_ts_end", 8, { insight = 8, flag = "mf_t_yours" } },
	{ "Go and tell the Warden what day it was", "It's on its step. It's got a cat. \"I felt something,\" says the Warden. It's got its piece in its hand still, held quite tight. \"I thought, that is nobody. That is nobody whom I know. And I have known all of them.\" You tell it that it's a Monday. \"Is it?\" says the Warden. \"I shall want to write that down.\"", "mf_ts_end", 6, { insight = 9, flag = "mf_t_monday" } } } },

-- nothing holds it
{ "mf_tl_1", "What It Did Next", "riverbend_town", [[It's gone by the morning. There's a bit of blue ash, and a peg that wouldn't catch.

You're lying on the floor of the barn, the two of you, holding on to the leg of the stove. You've had your eyes shut for some hours. It's very quiet.

"Are we dead?" says Lettice Gannet.

"I don't think so. I've got a crick in my neck."

You let go with one hand.

It hasn't fallen in. That's the first thing. Heaven came down, all right. It'd been leaning on that chair since there was a chair, and then there wasn't, and it came through as you do when somebody opens the door that you've got your shoulder to. It went right across the yard, and into the duck-pond; and the Abyss came up the other way, at a run, and they'd met.

You go and look. You've got hold of each other's sleeves.

There's somebody sitting on the edge of the pond, wringing out their hem. They're very tall. They're clean, in a way that you've not seen before, as if they'd been ruled. They look terribly embarrassed. There's someone else next to them, low down, like a heap of coats with the night in it. It's got a duck.

"I say," says the tall one, "I'm so sorry. Was that *yours*?"

"We didn't know that there was anybody *in* here," says the heap.

They've been pushing at that door, the one from the one side, and the other from the other, for ten thousand years. They'd neither of them ever thought of knocking. They'd each supposed that the other was the wall.]],
	{ { "Ask them in for some breakfast", "The tall one eats an egg. It's got tears in its eyes. \"It isn't the same shape *twice*,\" it says. The heap's found the warm bit of the floor, by the stove, and it's asleep. Lettice puts down a saucer. She says that she can't think what else you'd do.", "mf_tl_2", 6, { insight = 7, flag = "mf_t_breakfast" } },
	{ "\"You might have knocked\"", "\"We did,\" says the heap, humbly. \"We thought that we did. Was that not what knocking is?\" You think of all of them, sitting there, one after the other, with that on their shoulders. You think of the one with the thumb. You've got to go and stand in the yard for a bit.", "mf_tl_2", 3, { insight = 8, flag = "mf_t_knocked" } },
	{ "Tell them that they'll have to go back", "\"Oh, yes,\" says the tall one. \"Rather.\" It gets up. They both of them turn round, to look for the door. You all of you look. There's a good deal of sky there; and there's no edge on it anywhere. \"Bother,\" says the tall one.", "mf_tl_2", -2, { insight = 5, flag = "mf_t_goback" } } } },

{ "mf_tl_2", "Which Way's Down", "mortal_world", [[It's not at all what you'd call convenient.

Down isn't always there. It's mostly there. But you'll be on the stairs, some mornings, and it'll have gone and had a lie-in, and you've got to hold on to the banister till it comes. Rivers go where they fancy. There's one that used to go by a mill, and it's taken up with a wood; the miller rows out to it every day, and they talk about it. The stars come down in the winter, for the warm. You've got to shake out your boots.

There are some who hate it. There's a man comes thirty miles to tell you. He'd had a wall, he says. He'd built it himself. He'd laid it with a line. "I'd like to be able to put a thing *down*," he says, "and have it be there." He isn't shouting. You wish that he would.

And there's a city that has let go of the ground, and gone up about forty feet, and nobody can say that it's any the worse. The children go off the edge on strings. There are people in the market who've got too many elbows, and very nice manners, and want to know what money's *for*. There's a lad from down below who's walking out with a girl from the bakery; he's got to go in backwards, on account of the light.

Nobody's holding it up. That's what you can't get over. You lie awake, and you feel for it, the way that you'd feel for a tooth. There's no weight. There's a sort of jostling. It's like a bed with too many in, when they've all left off shoving, and somebody's sighed, and found the place for their knees.

"I keep on waiting for it to go wrong," says Lettice.

"It's gone wrong," you say. "I think that this is it."]],
	{ { "Go and help the man put up his wall", "It takes a fortnight, since it won't keep still. You've got to ask each stone. You put it to them that he'd like somewhere to lean. In the end there's about four yards that'll stop where it's put, to oblige him. He sits with his back against it. \"That's a *wall*,\" he says to you. He can't say any more.", "mf_tl_end", 8, { insight = 8, flag = "mf_t_wall" } },
	{ "Learn to walk without looking down", "It's like dancing with someone who hasn't told you which dance. You put out your foot; and you wait, politely, and something comes up to meet it. It nearly always does. You'd been stamping about on it, all your life, and never once said thank you.", "mf_tl_end", 5, { insight = 9, flag = "mf_t_walk" } },
	{ "Tell him that it's better this way", "\"Is it?\" he says. He turns his cap round. \"It'll be better for some. I expect you're one of them.\" He goes off home. He's walking with his arms out, like somebody on ice. You'd burnt it. You hadn't asked a soul. You'd been so taken up with there not being a chair, that it hadn't struck you that you'd just sat in one.", "mf_tl_end", -5, { insight = 8, flag = "mf_t_better" } } } },

-- somebody goes round
{ "mf_tr_1", "Whose Is This", "river_village", [[It takes you till harvest to get them all back.

You'd thought that they would be angry. There's one or two who are. There's one shuts the door on you. But there's an old boy who takes that bit of slat out of your hand, and he holds it against his waistcoat. "I missed it," he says. "I felt so silly. I'd been *complaining* of it for a year."

Lettice Gannet does the one side of the river, and you do the other. She's got to go into every house, and say that it was her. She does it standing up straight. When you meet, on the bridge, she's as white as paper. "They keep on giving me *tea*," she says.

And you see what it was that you'd got wrong. You're on Ezra's step, when you see it. You'd gone round, the first time, like somebody with a sack of kittens. You'd been so pleased, every time there was one fewer. You'd never thought to ask how any of them were. You'd have been the first person in the whole of that business to go back.

So you go back.

You've got a bit of chalk, and you've got a flask. You go in, and you say, "How's it been?" They'll say, "Oh, fine." You don't say anything. You look at the shelf. You've got to give them time to put the kettle on. And then they'll say, "Well, there *was* one night."

You sit up with it, sometimes, so that they can go to a wedding. You plane one down, where it's rubbing. There's two sisters who want to swap.

It's a hundred and twelve doors, and it takes a year to go round; and by the time that you've got to the end, it's a year since you saw the first.]],
	{ { "Teach them each other's names, as you go", "You say it on the step, while you're doing up your boots. \"There's a Mrs Pobjoy, over the hill, she's got the same trouble.\" You think nothing of it. And then you find that there's a letter got there before you. And then there's one that's had a card from someone that you've never told them about.", "mf_tr_2", 7, { insight = 7, flag = "mf_t_names" } },
	{ "Chalk a mark by the door, so that you'll know the next time", "It's a little chair. It's got four strokes. You put a tick by it for a good year, and a ring if they'll need you sooner. The children draw the rest. There's one place where it's got a cat on, and a crown; and there's one where someone's put, quite small, down at the bottom, *come sooner*.", "mf_tr_2", 5, { insight = 6, flag = "mf_t_chalk" } },
	{ "Do it by yourself. You'd rather", "Lettice has offered. She'd be good. You say that you've got your own way of doing it, and she looks at you, and she says, \"Is it a chair?\" You laugh. You think about that for about nine miles.", "mf_tr_2", -3, { insight = 8, flag = "mf_t_mine" } } } },

{ "mf_tr_2", "Under the Sink", "river_village", [[It's the eleventh time round. Mrs Pobjoy's front door is open, and there are a lot of boots in the hall.

She'd been eighty-six. She'd gone up to have a lie-down. Her husband's in the kitchen, in his good coat, with his hands on his knees. They've all come; there's a great crowd of them, there are the daughters, and there's a man you don't know, who's very upset, in a duke's hat.

"I didn't like to touch it," says Mr Pobjoy.

It's over the sink, where it always was. There's the jug. There isn't anybody holding it. You look out of the window, quickly, at the chimneys.

They're straight.

You can't make it out. You put your hand up to the shelf. It pulls, just as it ought to; and there's something pulls back. It isn't you. It's lower down than you are. You bend. You get right down on the floor, in your good trousers, and you open the little door.

There's a girl in there, about six, in among the scrubbing brushes. She's got a black frock on. She's got her back against the wall and both of her feet up on the pipe, and she's scarlet.

"It wouldn't *wait*," says the girl. "Everybody was talking."

"How long have you been in here?"

"Since *Thursday*," she says. "I come out for my tea."

She's called Amabel. "Gran showed me," she says. "You use your hip. I haven't got any, so I do it with my feet." There's a tear, going down along her nose. She can't spare a hand for it. "Is it my turn?" says Amabel. "Nobody's *said*."]],
	{ { "Say it. Say it properly, so that they all hear", "You stand her on a chair. It's just a kitchen one. You say, \"This is Amabel's.\" There's a sort of rustle goes through the room; they've all got up. It's the duke who takes his hat off first. She wipes her nose on her arm. \"You needn't *stop*,\" says Amabel. \"It's only a shelf.\"", "mf_tr_end", 9, { insight = 9, flag = "mf_t_amabel" } },
	{ "Get in with her, and take the other side", "It's a tight fit. You've got a mop in your ear. You put your feet up next to hers. \"You have a cry,\" you tell her. \"I've got it.\" She looks at you, to see if you're any good. Then she does. It goes on for a while. \"All right,\" says Amabel, in the end. \"I'll have it back now.\"", "mf_tr_end", 8, { insight = 8, flag = "mf_t_under" } },
	{ "Take the shelf down. She's only six", "You've got it as far as the hall. She hasn't made a sound. She's come out, and she's standing there on the mat, holding on to where it was. You've seen a face like that. It was a woman, with a pale mark over her sink. You go back in, and you hold the nails for her. It takes her nine goes to hit one.", "mf_tr_end", 4, { insight = 9, flag = "mf_t_nails" } } } },
}

M.ends = {}
M.join = {}
M.turn = {}
return M
