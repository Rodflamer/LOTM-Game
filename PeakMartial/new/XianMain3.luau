-- XianMain3 (v28 part 90): words for XianMains. A dead man's name, told to its end, and new chapters for Act 17 and the road out of it. The shape is explained at the top of XianMain1.
local M = {}
M.arc = { mn_nm = "A Dead Man's Name" }

M.ch = {
{ "mn_nm_1", "Twelve for Supper", "town", [[It's a big kitchen, and it's full of wet black coats.

They've hung them on everything. There's one on the clock. There are twelve people sitting round a dead man's table, and now that they've got their hoods off you can see that there isn't one of them under sixty. One's got his feet in a basin. One's asleep.

"We don't do it here," says the old woman with one arm. Her name's Hanne. She's got her elbow on the table, and she's looking at you as you'd look at a wall that you'd come a long way to see. "It's got to be done properly. There's a chair. You'll come up to the house, and sit in it, and be asked."

"Asked what?"

"Why you shut the door," says Hanne.

Nobody else says anything. The one with the basin has stopped moving his toes.

You tell her that you're not him. You've told her once already tonight. She nods. "He'd be sixty-six," she says. "I can see your hands. I'm not a fool." She pulls the bread over, and holds it still against her chest, and cuts it. She's had a good many years to get neat at that. "He's gone and died. I never thought of that. I'd thought of nearly everything else. We've been forty-one years looking for Tobias Wren, and there's nothing up on that hill but a stone; and there's you, in his coat, saying that it's yours."

She pushes a slice across.

"So it's yours," says Hanne. "Where does he keep the butter?"

You don't know. You've lived in this house for a month, and you get up, and you open three cupboards, one after another, with twelve people watching.]],
	{ { "Go on looking till you find it", "It's in a crock on the window-sill, where it's cold. You put it down in front of her. \"There,\" says Hanne. \"You're getting the hang of him.\"", "mn_nm_2", 3, { insight = 2 } },
	{ "Say that you're sorry about the seven years of rain it took them", "It wasn't seven, says the one with the basin. It was nearer thirty, if you counted Marl's knees. Somebody laughs. It's stopped very quickly, as though it had been let out by mistake.", "mn_nm_2", 4, { insight = 2 } },
	{ "Work out how far it is to the back door", "It's nine steps. There's a very small old lady sitting against it, with her knitting. \"I shouldn't, dear,\" she says. She hasn't looked up.", "mn_nm_2", -3, { qi = 0.1 } } } },

{ "mn_nm_2", "Weather", "town", [[You go up for the diary. Hanne comes, too, and brings the lamp.

She won't touch it. She sits on the end of his bed, with her back very straight. "Read it to me," she says.

So you do. He'd been funny, when he was young; you'd noticed that. There's a page about a goat. There's a lot about somebody called Pike, who snored. It's all in a quick, sloping sort of hand, with the ink flying off the ends of the words. And then there's a day in the last month of the year, and it only says, *Snow. Went up on the wall with H. to look at it.*

You turn over. And after that it's weather.

It's nothing else. It's forty years of it. *Dull. Rain by noon. Wind in the north.* He's gone and got himself a different hand to write it in, small and upright, like railings. You'd skipped all that, when you read it by yourself. You'd been after the sword-work.

But you've got to turn every page now, with her sitting there. And you see that there's one day in every year that's got a second line. It's the ninth of the twelfth month. It's always the same words.

*Ten past four.*

He's put it forty times. In some of them he's gone over it, till the pen went through. The last one's from last winter. It's got very shaky, and it runs downhill, and he's written underneath, *I think I could have given it till quarter past.*

You don't look up at once.

"H.," you say.

"There were a lot of people whose names began with H.," says Hanne. She gets up, and she takes the lamp. You hear her going down, one stair at a time, in the light; and you sit there with the book in the dark.]],
	{ { "Put the diary in your coat", "You'll want it. You put it in on the left. It's a coat that's been made for somebody who carried a book there; it goes in as if it had been waiting.", "mn_nm_3", 3, { insight = 3 } },
	{ "Take it down, and leave it by her plate", "It's there in the morning, just where you'd put it. But there's a bit of black wool in it, about half way through, at the page about the goat.", "mn_nm_3", 6, { insight = 3 } },
	{ "Copy out the sword-work, while you've got the chance", "It's very good sword-work. You do it by the window. You get to the end, and you find that you've put the date and the weather at the top.", "mn_nm_3", -2, { qi = 0.2 } } } },

{ "mn_nm_3", "The Way He Walked", "forest", [[It's eleven days. They go at the speed of the slowest, and they take it in turns to be the slowest.

They've been on the road together since before you were born. They don't so much talk as finish things off. There's a pot that's only allowed to be carried by Ketch. There's a song that nobody's to sing since what happened at the ferry. When it rains they all put their left hands up to their hoods at the same moment, except for Hanne, and somebody does hers.

You walk in the middle. On the second day there's an argument, and it's about whether you're walking right.

"He'd more of a roll to him," says Pike. He's the one with the feet.

"He'd a stone in his shoe, that's all that was. He'd never stop and take it out."

"You try it," says the small old lady. Her name's Bessa. "With a bit of a roll."

You only do it to be civil. You go along for ten yards, as though you'd got a stone in your shoe. And nobody says a word. You look round, and they've stopped, all of them, in the road. Marl's got his hand flat on the front of his coat.

"That's him," says Pike. It comes out quite high. "Oh, that's him. Going for the milk."

You'd thought that they'd hate it. They're looking at you as if somebody had opened a window. And then Hanne walks straight through the lot of them, and past you, with her chin up. "He owes me a hat," she says, without turning round. "He sat on it. You can tell him that from me."

"I'm sorry about the hat," you say.

You hadn't meant to. It just seemed to be your turn. She misses a step.]],
	{ { "Keep on walking like that", "It's not so hard. By the afternoon you've forgotten that you're doing it. That night, when you take off your boots, there's a stone in the left one.", "mn_nm_4", 2, { insight = 3, flag = "nm_walk" } },
	{ "Go back to your own walk, and let them see you do it", "It's quite difficult to find. It takes you a few goes. Bessa pats your arm. \"No, that's better, dear,\" she says. \"One was plenty.\"", "mn_nm_4", 4, { insight = 3 } },
	{ "Ask what else he'd have said, and learn it", "They're so glad to tell you. It comes in from all sides. You've got a dozen of his jokes by supper; and you notice which of them makes Hanne put down her spoon.", "mn_nm_4", -3, { insight = 2 } } } },

{ "mn_nm_4", "What Happened at the House", "forest", [[It's Marl who tells you. He can't sleep, for his knees, and you've got the watch.

"There were nineteen of us went out," he says. "It was a rescue. There was a village up the back of the mountain, and it had gone quiet, with the snow. We were the strong ones. We were ever so pleased with ourselves. And he was on the door.

"It's a big door. It's the only one there is; it's a house for keeping things out. We were to be back by three. And he'd leant out, and he'd said to Hanne, 'I'll keep it on the latch for you.'" Marl's rubbing his leg. "We never got to the village. The whole top of the mountain came down. It wasn't only snow. There was a cold in it, a live one, from under the ice; it went through you as if you'd been a hedge. And we turned round, and ran.

"We could see the light. That's what I can't get past. It was wide open, and he was standing in it, waving his arm. I'd have been two hundred yards off. I could hear him. He was shouting our names, one after another, over and over, as you'd call in cows.

"And then he shut it."

The fire settles. You can hear the rest of them, breathing. They're not all of them asleep.

"We knocked," says Marl. "Well, you would. We knocked till it was light. There was a bit of a hollow, by the step, and we got down in that, on top of each other; and in the morning there were twelve of us. And he'd gone. He'd gone out by the kitchen window, before anyone was up."

He looks at you. He's got a very mild sort of a face.

"I've always wanted to ask him if he heard," says Marl.]],
	{ { "\"Yes. I heard.\"", "You don't know who said it. It was in your mouth. Marl shuts his eyes, and lets out his breath. \"Thank you,\" he says. In a minute or two he's asleep, sitting up, for the first time since you met him.", "mn_nm_5", 5, { insight = 4, flag = "nm_heard" } },
	{ "\"I don't know, Marl. I wasn't there.\"", "\"No,\" says Marl. \"No. I keep forgetting.\" He pats your knee. He sits it out with you, till the light comes, so that you'll have somebody.", "mn_nm_5", 4, { insight = 3 } },
	{ "Ask whether he'd ever thought that there might have been a reason", "\"There's always a reason,\" says Marl. He says it quite gently. \"There's seven people under a wall up there. I've never met a reason that was as big as that.\"", "mn_nm_5", 1, { insight = 3 } } } },

{ "mn_nm_5", "The First of the Month", "village", [[There's a village at the foot, and there's a bakery, and there's a woman in it who won't take Hanne's money.

"You never do," says Hanne.

"I never will," says the woman. She'd have been a baby, forty-one years ago. Her mother was the fourth of the seven. She's filling up a basket. "I've no need. I've had my envelope."

You've got your hand in the left side of your coat.

They've all got their backs to you, looking at buns. "What envelope?" you say.

It comes on the first of the month. It always has. There's no name on it. There's money in it, not a great deal, but it's never once been late; it was how her gran kept the shop, and it was how the smith's boys had shoes. There are seven houses that get one. They'd thought that it was the sect. And they'd said thank you to the sect, once; and the sect had looked at its feet, and had said not to mention it.

"It hasn't come this month," says the woman. "Nor last. I'm not complaining. I only hope that there's nobody ill."

There's a page at the back of that diary. You'd thought that it was the coal. It's seven little columns, with a tick, and a tick, and a tick, as straight as a hem, going back further than the paper does; he'd stuck in more. It's got a sum at the bottom. It's what the house had cost him, and the money that he'd had, and he'd worked out how old he could afford to get.

He'd got it right, too. It came out to this autumn.

"What've you got there?" says Hanne. She's turned round.]],
	{ { "Show her", "She reads it, with the flour coming down like snow in the light from the window. She reads all seven of the names. \"That doesn't make it any better,\" says Hanne. She's holding on to the counter. \"He needn't think that that makes it better.\"", "mn_nm_6", 6, { insight = 4 } },
	{ "Shut the book, and pay the seven envelopes yourself", "You go back, when it's dark. It's most of what you'd found in the house. You push them under the doors. There's one where a light comes on, and you've got to run, at your age, in a dead man's boots, giggling.", "mn_nm_6", 7, { stones = -1.5, insight = 4, flag = "nm_paid" } },
	{ "Say that it's the coal", "\"Hm,\" says Hanne. She holds out her hand for a bun. You've got a feeling that she can read upside down.", "mn_nm_6", -3, { insight = 2 } } } },

{ "mn_nm_6", "In by the Kitchen Window", "wilds", [[It's the biggest door that you've ever seen, and there's a flowerbed in front of it.

"We don't use it," says a lad with a bucket.

They never have, not since. It was shut at ten past four, on that afternoon, and there wasn't anybody who cared to be the one to open it. There's ivy right across. There's a blackbird's nest on the hinge. The whole of that great sect, with its three hundred swords, goes in and out by the kitchen window. There are some steps, and a rail for the old people. They've got it all worked out. There's a box for your boots.

You stand and look. You've got the twelve of them in a row, behind you. They're not talking.

It's black oak, as thick as a mattress. About half way up, it's a different colour. It's paler. It's all over little dents. They're close together, and they go right across, from the one side to the other. Some of them are quite low down.

You put your hand up. It's where your knuckles would come.

"They wanted to sand it," says Pike. "Years back. We said no."

There's somebody watching from the steps. It's a stout woman of about fifty, in an apron, with a ladle. She's the cook. She's gone as white as the flour on her; and it isn't the twelve that she's looking at. They come every winter. It's you. It's the coat. It's how you're standing, with your weight on the one foot, as if there was a stone in the other shoe.

"Toby?" she says.

And she drops the ladle, and puts both hands over her mouth, and goes in through that window head first.]],
	{ { "Go after her", "There's a scullery, and there's a larder, and there's a door with the bolt across. \"I promised that I wouldn't,\" she says, through the wood. \"I was only six. You go away. I promised.\"", "mn_nm_7", 3, { insight = 4 } },
	{ "Lay your hand flat on the door", "It's as cold as a well. You can't have felt anything. But you'd say that there was somebody on the other side, an inch and a half off, with a hand just there.", "mn_nm_7", 4, { insight = 4 } },
	{ "Pick up the ladle, and wipe it", "You take it in with you, and hang it on its hook. Nobody's told you which one. There are nine of them, and it's the only one that's empty. It goes on looking at you all through dinner.", "mn_nm_7", 3, { insight = 2 } } } },

{ "mn_nm_7", "The Chair", "wilds", [[It's an ordinary kitchen chair. They've put it in the very middle of the hall.

They do this every winter. You'd not understood that. On the ninth of the twelfth month, at four in the afternoon, they all come in and sit down round the walls; and the twelve stand up, one at a time, and say what they've got to say. They say it to the chair. There's never been anybody in it.

So there's a sort of a gasp when you sit.

It creaks. There's a very old man facing you, up on a step, in a blanket. That's Master Orme. He's ninety-three. He was the head of the house then, and he's the head of it now, and he's looking at you as though you were a stair that had moved.

"Is this a joke, Hanne?" says Master Orme.

"He's dead," says Hanne. "This is who's got his name. You can't put on a man's name, and wear it, and eat off his plates, and leave the washing-up. That's what I say."

They think it over. You can see it go round the walls. Nobody's able to find the rule against it.

And then they begin. Pike's first. He's got it by heart, he's done it forty times; you can see that he's always looked at a certain knot, in the wood of the back. He looks up, and there's a face there. He stops. He's got a bit of paper, and he can't find the place. "You were my friend," says Pike. That's not on the paper. "You had the top bunk."

It takes a long time. You hear all twelve. You'd thought that it'd be shouting.

And the cook's come in, at the back, with her apron over her arm. She's looking at the Master. And the Master shakes his head at her, just once.]],
	{ { "Look every one of them in the eye", "It's the hardest work that you've ever done sitting down. By the ninth your neck's stiff. But there's not one of them who has to say it to the wood.", "mn_nm_8", 7, { insight = 5 } },
	{ "Watch the Master", "He's very good. He nods in all the right places. But he's looking at the clock; and when it gets round to ten past, you see him shut his eyes, a moment before it strikes.", "mn_nm_8", 3, { insight = 5 } },
	{ "Say that you'll answer tomorrow", "\"That's what he'd have said,\" says Marl. There's a rustle, and it's very nearly a laugh. \"He never did his washing up, either.\"", "mn_nm_8", 1, { insight = 3 } } } },

{ "mn_nm_8", "Dilly Was Six", "wilds", [["You'll have to help me with these," says the cook, "or I shan't be able to say it."

It's sprouts. It's gone midnight. She's got a mountain of them, and two knives.

"There were sixty of us," she says. Her name's Dilly. "Children. They took in a lot, in those days. We'd been put in the hall, with that big door, since it had the fire. And it was open, for the others to come home. And the cold came in.

"You could see it. It came along the floor, like milk. There was a boy called Sam, who was nearest, and he'd got a paper windmill, and he stopped in the middle of laughing. He didn't fall over. He just stopped. And then it was the next one."

She cuts a cross in the bottom of a sprout, very carefully.

"Toby got his back against it. He'd got one foot on the post, and he was holding it open; and he was trying to stop it coming in, with only himself. He'd gone all blue. He was shouting for them. He'd got the whole lot by heart, all the nineteen, and he'd get to the end, and start again. And he'd look round at us. And he'd look out. I was the one on the end. I'd got hold of his coat.

"The Master had been telling him to for ten minutes. He'd *ordered* him. I don't think that Toby could hear.

"And I said, 'Toby, I can't feel my feet.'"

She puts down the knife.

"That's all," says Dilly. "I've got both of them. Look. I've danced on them. I've had three children. All sixty of us got up the next morning, and Sam finished his laugh." She's crying, quite quietly, on to the sprouts. "They told us that we weren't ever to say. I've made those twelve their dinner, every winter of my life, and I give them extra, and they think that I'm just a nice woman."]],
	{ { "Hold her hand", "It's cold, and it smells of cabbage. \"It was a green coat,\" says Dilly, after a while. \"I've never told anybody that. It was that one.\" She's got hold of your cuff.", "mn_nm_9", 6, { insight = 5 } },
	{ "Do the rest of the sprouts", "You do them all. She sits with her feet up on a stool, and looks at them. \"He did an awful lot of peeling,\" says Dilly. \"For somebody with a sword.\"", "mn_nm_9", 5, { insight = 4 } },
	{ "Ask her why she never told them, all those years", "You say it more sharply than you'd meant. \"Because I'd have had to say who it was for,\" says Dilly. \"Would you? Would you walk up to Hanne, and say, it was my feet?\"", "mn_nm_9", 0, { insight = 5 } } } },

{ "mn_nm_9", "The Blanket", "wilds", [[There's a light under the Master's door. "Come in," he says. "I've been expecting you since about ten o'clock."

He's in bed. He's a lot smaller without the step.

"You've been peeling," says Master Orme. "I can smell it. So I'll not waste your time. I gave the order. It was the right order. I'd give it again; and I've never had one whole night's sleep.

"They were at the kitchen window in the morning, twelve of them. They'd got nothing left. I've seen people look like that. They lie down, and turn their faces to the wall, and in a week you're digging. There's no medicine for it. And Hanne said, 'Who shut it?'" He's pleating the edge of the blanket. "I could have said, 'I did.' I was the Master. You can't hate the Master; it's like hating the hill. You'd only be sad. Or I could've said, 'It was for the children.' And then they couldn't hate anyone at all.

"And Toby was standing there. He was twenty-five. He'd not spoken since. He looked at Hanne's sleeve. And he said, 'It was me. I got frightened.'

"He looked at me, over her shoulder. And I let him."

There's a clock going.

"It got them up," says Master Orme. "They were out on that road by the spring. They've not had a day's illness. They've had one another, and a good long walk, and somebody to be angry at. It was the best thing that he ever gave them, and it cost him the whole of his life; and I've sat in that hall forty times, and watched it work."

He looks at you. He's got very pale, wet eyes.

"You could give them another year of it," he says. "You'd only have to say that you got frightened."]],
	{ { "\"What'll they do when there's nobody left to be angry with?\"", "\"I don't know,\" says the Master. \"I've been hoping to be dead.\" He gives you a sort of a smile. He's got three teeth. \"I'll tell you who doesn't know, either. It's Hanne. That's why she's put you in a chair.\"", "mn_nm_10", 4, { insight = 6 } },
	{ "\"You should have told her yourself.\"", "\"Yes,\" says the Master. He doesn't say anything else. When you look back from the door he's got his feet out of bed, and he's looking at them, and at the floor, as if it was a long way down.", "mn_nm_10", 5, { insight = 5 } },
	{ "Tuck him in, and say nothing", "You do the blanket round his feet. He's as light as a bird. \"He'd have done that,\" says Master Orme. He turns his face to the wall; and then he thinks better of it, and turns it back.", "mn_nm_10", 4, { insight = 4 } } } },

{ "mn_nm_10", "Ten Past Four", "wilds", [["Well?" says Hanne.

It's four o'clock. They're all there. They've brought the lamps in early. You sit down in the chair, and it creaks; and you put your hands on your knees, and see that you've done it as he does, with the thumbs in.

There are twelve of them in front of you in a row. They've got their good black on. Bessa's put away her knitting. You know which of them snores. You know who can't have onions. You've got Marl's spare gloves in your pocket, that he'd made you take, and never said anything about it.

"You're Tobias Wren," says Hanne, "of the Long Stair. You were on the door. There were nineteen of us outside it, that you'd known since you were small, and you shut it. I'd like to know why."

You can hear the ivy, tapping on the outside of the door.

She isn't angry. You see it, all at once, as you'd see the bottom of a pond. She's not been angry for years. She's only been very careful not to stop walking. She'd found his grave, that day in the rain, and she'd stood there with a spade in her one hand; and she'd turned round, and gone down that hill as fast as she could, and got hold of the first person that she could find who'd say that they were him.

And there's Dilly, by the wall. She's got her shoes off. You don't think that she knows.

And there's the Master, with his blanket. His mouth's moving. He's counting.

You've got a dead man's coat on. It's warm. You've had it on for six weeks. There's a book on the left side of it, up against your ribs, and you could swear that it was knocking.

It's nine minutes past.]],
	{ { "\"It was me. I got frightened.\"", "You say it to her, just as he'd have said it. It's quite easy. And Hanne looks at you for a very long time. \"No,\" she says. \"You always were a dreadful liar, Toby.\"", "mn_nm_11", 4, { insight = 5, flag = "nm_guilty" } },
	{ "Tell them what was on the other side of the door", "You tell it all. You tell about the milk on the floor, and the windmill. You don't say whose feet. You don't have to; there's somebody walking out across the boards with her shoes in her hand, and she gets hold of Hanne's sleeve, the empty one.", "mn_nm_11", 6, { insight = 5, flag = "nm_truth" } },
	{ "Take off the coat, hang it on the chair, and stand up with the twelve", "You go round to their side of it. You turn, and look at what they're looking at. It's a green coat on a chair. \"I didn't know him,\" you say. \"I'd have liked to.\" And you hear Marl begin to cry.", "mn_nm_11", 5, { insight = 6, flag = "nm_self" } } } },

{ "mn_nm_11", "The Other Side of It", "wilds", [["Somebody fetch me an axe," says Hanne. "For the ivy."

It takes nine of them. It's been painted over, on the inside, and there's a dresser in front. The Master's come down off his step. He's got his shoulder to it, next to Pike's, in his nightshirt; he's saying something, under his breath, to nobody who's there, and it's "I did. It was me. I gave it." Pike's heard him. Pike's looked at him, sideways, for quite a time. And then he's moved up, to make room.

"They'll have to be moved," says Bessa. "The blackbirds."

"They've gone," says the lad with the bucket. "They went in the summer. I put a stuffed one there. I thought that it'd be company."

And it gives.

You'd expected a noise. It just swings. It's been hung so well that a child could do it, and there's the whole of the outside: there's the snow, and a big low sun, and all of the mountain, gone pink. It's quite mild.

It's the back of it that they're looking at. The sun's shining on it for the first time in forty-one years.

It's pencil. It's just about as high as a man's face would be, if he'd got his forehead against the wood. It's quick, and it slopes, and it goes across in a column. It's names. There are nineteen. There's a time by each of them, and it's the same time; and then it's been crossed out, and there's another. *Quarter past. Half past. Five. Six.* He'd stood there. He'd been listening for who was knocking.

There are twelve that he's put a tick to. He's put it at seven in the morning. And he's gone over the ticks, again and again, until they're shining.

"He heard," says Marl.]],
	{ { "Read out the nineteen", "You read them as he'd have said them, one after another, like calling in cows. After each of them somebody says, \"Here.\" There are seven where nobody does; and then it's Dilly, and she says it for all of them.", "mn_nm_12", 7, { insight = 6 } },
	{ "Go outside, and shut it, and knock", "They look at you as though you'd gone mad. You stand there on the step, in the cold. You knock. There's a bit of a pause; and it's Hanne who opens it. \"There you are,\" says Hanne. Her voice isn't very steady. \"What time do you call this?\"", "mn_nm_12", 6, { insight = 6 } },
	{ "Leave them to it, and go and see about the dinner", "Somebody's got to. It's the sprouts. You put them on, and you lay twelve places; and you look at it, and go and get one more.", "mn_nm_12", 5, { insight = 4 } } } },

{ "mn_nm_12", "Mr Sallow Reads It Again", "town", [["This is most irregular," says the lawyer.

He's brought it, though. He's got it in a tin box. His name's Mr Sallow, and he was the one who'd read the whole of that will, from the beginning to the end, to four rows of empty chairs, since that was what he'd been paid for. He'd had a cold.

It's the big front room, in the house on the hill. They've lit the fire. And Mr Sallow comes in, with his head down, looking for his spectacles; and he's got as far as the table before he looks up.

There isn't a chair to be had.

There are the twelve, in front. There's the Master, with a rug. There are seven families from the village at the foot, all scrubbed, with their hats on their knees; the woman's brought buns. And at the back, and up the stairs, and sitting along both of the window-sills, there are some people whom you've never seen in your life. They're all just about fifty. There's a stout one with a paper windmill. Dilly had written to them. All sixty had come.

"Oh," says Mr Sallow. He's got to take his spectacles off again. "Oh, I say. He'd have been so embarrassed."

He reads it. It isn't long. He'd left it all, the house and the plates, and what there was of the money, and it doesn't say to whom. It never had. You'd not been listening, that day, at the window; you'd only heard that there was nobody there. It says, *To anyone who comes.*

They've all turned round. They're looking at you. You're standing by the door, as there's no more room, and you've got your hand on the latch.

"There's still the matter of the name," says Mr Sallow.]],
	{ { "Give it back", "\"I only borrowed it,\" you say. Mr Sallow has a form. You sign it, with your own, and it looks very odd to you. They're putting it on the stone tomorrow. There'd only been a date.", "mn_nm_end", 5, { insight = 5, flag = "nm_back" } },
	{ "Ask if you could keep a bit of it", "Nobody minds. They talk it over. Pike thinks that you ought to have the roll in the walk. Bessa says the jokes. Hanne says that you can have the hat that he owes her, if you ever find one.", "mn_nm_end", 4, { insight = 5, flag = "nm_keep" } },
	{ "Ask them to tell you about him, first, from the start", "Mr Sallow puts the lid on his ink. It's three in the morning before anybody thinks to look at the clock; and it's got to quarter past four, and gone straight on, and nobody had noticed.", "mn_nm_end", 6, { insight = 6, flag = "nm_told" } } } },

-- ═════════════════════════════════════ Act 17: between the ridge and Heshan Gate, and out over the salt
{ "mn_a17_1", "Not Us", "contested_border_marches", [[Somebody's painted it on the gate. NOT US, it says, and there's an arrow, pointing up the road.

They'd done it for both sides. It's in brown on the west, and in blue on the east, so that nobody'd be offended. It hasn't worked. There's the gate, and there isn't any more of a farm than that.

It's still hot. There's a woman going up and down where the kitchen was, with a rake. She isn't upset. She's past it; she's got to that place on the other side, where you're only tidying. "Mind the step," she says. There's still a step.

It's called Little Ford. You ask, as somebody ought to. She tells you that it had eleven houses and a pump, and that they'd had a very good year for beans.

"Which of them was it?" you say.

"Tuesday was the brown ones," she says. "They thought that the blue ones had been. And they had; they'd come on the Monday, for eggs." She finds a spoon, and looks at it, and puts it in her apron. "They were quite nice about it, on the Tuesday. They helped me out with the dresser. There was one of them kept on saying that he was sorry, and he'd got a torch."

It's going, up there, right overhead. You can feel it in your teeth. It's lovelier than it was on the ridge. She's got her face turned up to it, with the soot on it, and she's leaning on the rake.

"I didn't mind it, at first," she says. "I used to sing to it, when I did the washing. It was company. I thought, well, somebody's happy."

Xian's gone and got very interested in the pump.

There's a cat, on what's left of the wall. It's looking at you, as if it knew.]],
	{ { "Tell her that it was you", "It takes a bit of saying. She listens, leaning on the rake. \"You mended it,\" she says. \"Was it broken?\" She thinks. She holds out the rake. \"You can do over there, then,\" she says. You do over there till it's dark.", "mn_a17_2", 6, { insight = 4 } },
	{ "Help her to look for the spoons", "There ought to be six. You find five. Xian finds the last, down the pump. It holds it out to her without a word, and wipes its hand on its coat, and wipes it again.", "mn_a17_2", 5, { insight = 3 } },
	{ "Say that it's a dreadful thing, and go on", "\"Yes,\" she says. \"It's a pity about the beans.\" You don't look up, for the next mile. It's following you. It's got a very pure sort of a tone.", "mn_a17_2", -3, { insight = 3 } } } },

{ "mn_a17_2", "The Only Tree", "contested_border_marches", [[There's one tree left on that side of the town, and there are two soldiers under it.

One's in brown, and one's in blue. They've got a cloth spread out between them, and they're having their dinner.

"You've not seen this," says the blue one. She's got a spear, and it's propped in the tree next to his, with their hats on.

They explain. It's quite simple. The last sentry on the one side's got to stand just here; and so has the last on the other. It's the shade. They'd been told to challenge anybody that they saw, and they'd done it, the first day. They'd both of them shouted "Who goes there?" at the same time. It had gone on from that. He gets better cheese. She's got a brother who sends her plums.

You're looking at him. You can't help it. He's about sixteen; he's got a brown coat with the cuffs turned back twice. He's got ears on him like the handles on a jug.

"You're not Jory?" you say. "Abel Rudd's grandson?"

He's stopped chewing.

"He's all right," you say. "He's got the boat tied up. He opened the door." You don't know what else to put in. "He sent you some socks."

The boy doesn't say anything. He looks down at his feet. He's got sacking on them, done up with string; and you see him think about a pair of socks, going up and down a river in the dark, among all those people, looking for him. He hasn't asked if you've got them. He's got his mouth pressed very tight.

"What sort?" says Jory, when he can.

There's a horn, off to the west, and then there's another, to the east. They both of them look round. They start putting things back in the cloth, quite fast; and each of them, without looking, is putting the best bits on the other one's side.]],
	{ { "\"Grey. With a red toe.\"", "\"She did those,\" says Jory. \"That was my nan. She couldn't ever stop in time.\" He laughs, and it goes wrong half way. The girl's got her hand flat on his back. She's looking hard at the horizon, in case of the enemy.", "mn_a17_3", 6, { insight = 3 } },
	{ "Give him your own", "You sit down on the grass and pull them off. They're none too clean. He puts them on, over the top of the sacking, and then he doesn't seem to know how to stand. You've got a blister by the time you get to the gate. You're rather proud of it.", "mn_a17_3", 7, { insight = 2 } },
	{ "Tell them both to go home", "\"Which way?\" says the girl. She isn't being rude. She'd really like to know. There's an army on every side of that tree, and it's only the two of them who aren't in it, and it's only until the bell goes.", "mn_a17_3", 2, { insight = 4 } } } },

{ "mn_a17_3", "The Queue", "contested_border_marches", [[You can't get into Heshan Gate. There's a queue.

It goes right back to the bridge. It's people with beds on their heads. There's a man with a door; it's only the door, he hasn't got the rest. They've all come in from the eleven villages, and it's a copper each, and there's a clerk at a table who has to write everybody down.

It isn't that he's unkind. It's just that there are three columns. There's EAST, and WEST, and TRADE.

"What are you?" says the clerk.

"I keep bees," says the old man in front of you.

"Yes, but which side of the river?"

"They go where they like," says the old man.

The clerk rubs his eyes. He's been here since it got light. He's got ink right up his arm. You can see down the page, and it's East, and West, and East; and there are some that he's done very small, along the edge of the paper, where there isn't any column, and he's turned the book so that the captain won't see. There are a great many of those. They're going right round the outside, like a border.

And there's a child behind you, who's been counting out loud. She's got as far as four hundred and she's started again. She's by herself. She's got a hen.

"Is it a copper for the hen, too?" she says. She's looking at you, since you've got a face. She holds out her hand, and opens it. She's got the one.

It's stopped raining. They're all looking up, all down that line, with the beds on their heads. It's only the note. You see what they've got on their faces, and you'd rather have been shot at. They think that it's something that's going to help.]],
	{ { "Pay for the hen", "It's only a copper. The clerk writes it down. He does it very seriously; he asks the hen its name. It goes in the margin with all the others. It's the only time that you see him smile.", "a17_hub", 5, { insight = 2 } },
	{ "Take the pen, and rule him another column", "He lets you. He looks at it. He doesn't know what to put at the top. The old man leans over, and has a think, and says, \"PEOPLE.\" It fills up so fast that he's got to turn the page.", "a17_hub", 6, { insight = 4 } },
	{ "Go round to the front, and tell him that you're expected", "He lets you straight in. He's sorry to have kept you. It's when you've got to the other side of the gate that you hear her start again, at one.", "a17_hub", -4, { insight = 2 } } } },

{ "mn_a17_4", "The Last of the Green", "contested_border_marches", [[There's less of it every day. First there aren't any trees; and then there aren't any hedges, and then somebody's built a wall round one bush.

You've got a pain in your back from walking away from something.

"You could say it, you know," says Xian. "It's only me."

You don't say it. You go on for another mile. It's flat, and it's bright, and there's a crust on the ground that breaks like the top of a pie. You keep on thinking that you can hear somebody a bit behind you; and it's always the same thing, it's a boy putting plums into a cloth. You'd been there for a few days. You don't know how it came out for him. You don't suppose that you'll ever know. It's not the sort of war that anybody writes to you about.

"I used to think that it'd be the monsters," you say.

"What would?"

"That I'd dream about."

Xian doesn't answer. It's carrying your bag. It's been doing it since the wall with the beans on it, and it's not said so, and you'd only just noticed how light you were.

And there's a bell. It's a flat sort of a clank. There's a string of mules, standing in the very middle of nothing, with sacks on. And there's a voice going along, quite loud and rather bored, about the correct fall for a nine-inch pipe.

It's an old woman, with a book. She doesn't stop till she's got to the bottom of the page. She looks at you over the top of it. She looks at the crust on your boots, and she has a look at your face; and she's plainly seen a good many come out by that road.

"You'll want to walk next to Dolly," she says. "She doesn't ask."]],
	{ { "Walk next to Dolly", "She's a grey mule with a notch in her ear. She doesn't ask. Somewhere about the third day you find that you've been telling her for an hour, and that Bo's been reading rather more loudly than she needs to.", "a18_entry", 5, { insight = 4 } },
	{ "Ask what a nine-inch pipe is for", "\"It takes things away,\" says Bo, \"so that you don't have to live in them.\" She licks her thumb. \"It's a very good book. I'll start again, shall I? You won't have followed.\"", "a18_entry", 4, { insight = 3 } },
	{ "Take the bag back from Xian", "\"I've got it,\" says Xian. \"I know that you have,\" you say. You have one of the handles each. It's a good deal harder to walk like that, and neither of you lets go.", "a18_entry", 6, { insight = 4 } } } },
}

M.ends = {
mn_nm_end = { name = "Every Chair Taken", loc = "town", text = [[There's a stone up on that hill, now, with a name on it.

It's a plain one. They'd argued about what else to put. Pike had wanted a verse. The village had wanted something about the envelopes. The Master would've had the whole thing cut in it, with the times, and his own name at the bottom, where anyone could see; and he'd been quite hard to talk out of it. It was Hanne who settled it. She'd gone up there by herself, with a chisel, one evening, and she'd come down with dust in her hair.

TOBIAS WREN, it says. And underneath: HE LEFT IT ON THE LATCH.

{m}

They don't walk any more. You'd wondered what would happen, when they stopped. You'd been afraid of it, and so had the Master; and what happened was that they took their boots off. They've got the house. It was left to them, after all, as they'd come. There are twelve hooks in the hall, and twelve cups, and there's a row about the bathroom that's been going on since the spring. Ketch lets other people carry the pot. Somebody's started up that song again, the one from the ferry. It turned out that it was quite a good song.

It's never locked. There isn't a rule about it. It's just that there's always one of them sitting up; and if you should be on that road, on a dirty night, you'll see a light, and it'll be wide open, and there'll be somebody standing there and waving an arm.

{a}

And there's the other door, up on the mountain. They use that, too. They had to move the flowerbed. The little ones run in and out of it all day long and let the heat out. They're always being told. There's a bit of the back that nobody's allowed to paint; it's got pencil on it, and there are some new marks, lower down, in crayon, where they've put in how tall they are.

You stop until the snow. You've got your own way to go, and you've put it off.

It's the ninth, as it happens. It's the twelfth month. They've all come up to the wall, to look at the weather. It's blowing quite hard. You've got your bag, and you've got your own name, and it still feels a bit stiff round the collar.

"It's getting on for four," says Hanne.

She's next to you. She's got her elbow on the stone. She's bought herself a hat, and it's a terrible one. She looks out, over all that white, for some time. You don't think that it's you whom she's talking to.

"I'd have shut it, you know," says Hanne. "I'd have shut it at four."

There's a bell goes, down in the hall. It's only somebody's dinner. She puts up her hand, and holds on to that hat; and it strikes, and it goes on by.]],
	m = { { "nm_guilty", "Nobody's ever believed it, about being frightened. She said it out in front of them all: that he'd been a liar from a boy, that he'd lied about the hat, and he'd lied about that, and she'd known since the day that he said it. She'd just never been able to think why. She'd had to walk for forty-one years so as not to ask." },
		{ "nm_truth", "Dilly sits next to Hanne now, at meals. They hadn't known what to say to each other. For a month they hadn't said a thing. And then Hanne had come in out of the wet, one night, and sat down, and put her one hand round Dilly's foot, and held it there until it was warm." },
		{ "nm_self", "There's a green coat in the hall, on a hook of its own. They don't talk to it. They did think that they might. But people put things in the pockets as they go by. There's a plum in there, today, and half a joke, on a bit of paper." },
		{ "nm_paid", "The envelopes still go. It's on the first of the month. The seven houses don't need them; and they put in a bit, each of them, and send it on to somebody who does, and don't say who it's from. Nobody's got any idea how far it's got." },
		{ "nm_heard", "Marl sleeps. He sleeps like a cat, all over the house, in anybody's chair. He said that somebody'd told him what he wanted to know, one night, by a fire. He can't remember who. He rather thinks that it was Toby." },
		{ "nm_keep", "And you'll be walking along by yourself, some days, with nobody looking, and you'll find that you've got a bit of a roll." } },
	max = 2,
	x = { "Leave the door on the latch behind you", "You don't look round until the bend. It's open. There are thirteen of them in it, you'd have said, with the light behind them; and you count again, and you leave it at that." },
	y = { "Ask Hanne if you can write to her", "\"I can't stand letters,\" says Hanne. \"Put in the weather.\" You're a mile down the road before you find that there's an envelope in your pocket. There's no name on it. It's the first of the month tomorrow." },
	go = { "__return", "__return" } },
}

M.join = { { "a17_entry", "a17_hub", "mn_a17_1" }, { "a17_exit", "a18_entry", "mn_a17_4" }, { "a17_exit_way", "a18_entry", "mn_a17_4" } }
M.turn = {
	{ "sd_name_4", "Fight them as him", "mn_nm_1", "You get as far as his third form. The old woman's got two fingers on your wrist, and she's looking quite sorry. \"He did that one better,\" she says. \"Is there anything to eat?\"" },
	{ "sd_name_4", "Tell them the truth", "mn_nm_1", "They hear you out. Somebody laughs. \"We've been forty-one years walking,\" says the old woman. \"Can we at least sit down?\"" },
	{ "sd_name_4", "Give them his grave", "mn_nm_1", "They go up there with a spade. You run; and you've got as far as the gate when you see them coming down again, in the rain, very slowly. They haven't dug. There's one of them being held up by the others. You go back, and you put the kettle on." },
	{ "a17_exit_way", "Take the offering coins", "mn_a17_4", "The god does not stop you. Gods rarely do. They clink, all the way to the edge of the grass." },
}
return M
