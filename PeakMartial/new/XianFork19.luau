-- XianFork19 (v28 part 106): words for XianMains. The second road out of Stonegate (the question is mn_sg_1, in XianFork17): you go west, after Yulan, who went up the hill at twenty-two and came down a month later at eighty. It splits in four, and it doesn't come back. The endings are in XianFork20.
-- What's true on all four: the old woman over the lane was Yulan, she never said so, and her mother always knew.
local M = {}
M.arc = {}
M.apart = "mf_"

M.ch = {
{ "mf_ya_1", "The Other Way", "stonegate_inn", [[Jian's not surprised to see you. He's still in the gate. He puts his arm down.

"West?" he says.

"She went west," you say. "You told me so. She had some soup, and she patted you on the face, and off she went. Did nobody ever go after her?"

You can see that it's never once come into his head. He's had thirty years to think about that hill. He's gone up it every night, and been turned round every night, and he's never thought of looking the other way.

"She was eighty," says Jian. "I thought that she'd... I thought that she'd just want to go."

"She was twenty-two," says Vesh.

It's quiet in there. There's the one lit window, and the cups. The scarf's on its nail by the stove, and it's gone brown all down the side that gets the steam. Five of them had gone up to find out what was there; and there was one who'd come back and could have told them, and they'd got her a chair, and given her soup, and not liked to ask.

"She'd know what it was like," says Halden. "From the inside. She'd been there for sixty years."

"In a month," says Yezi.

"She'd be a hundred and ten," says Jian.

You all think about that. Nobody says the next thing. Vesh has gone over to the west window, the big one, the one that gets the sun. She's looking down at the sill as if it might still have a hand on it.

"What sort of stick?" she says.]],
	{ { "Ask him for the scarf", "He gets it down. He has to do it in two goes. \"She said that she wouldn't be needing to match,\" says Jian, and he folds it up very small, and then he unfolds it and does it better. \"You might tell her that I've still got mine.\" He goes on holding the end of it for a bit after you've taken the rest.", "mf_ya_2", 5, { insight = 5, flag = "mf_y_scarf" } },
	{ "Ask him what it was that she'd been singing", "\"On the way up?\" He goes red. He looks to see if the kitchen door's shut. And that big man sings it to you, all through, in about the size of voice that you'd use to a baby. It's about a duck who's lost her hat. \"She'd got it from her mother,\" says Jian. \"She did all the voices. She drove us half mad with it.\"", "mf_ya_2", 4, { insight = 7, flag = "mf_y_duck" } },
	{ "Ask him to come too", "He gets his coat. He really does; he gets it on, and the hat, and he's as far as the bottom step. You see him look at the road. Then somebody in the inn drops a plate. \"I'd better just,\" says Jian. He doesn't come out again. But he's sent out a cup, by one of the boys. It's the littlest, off the end hook. It's wrapped up in a clean cloth, and it says that it's for her.", "mf_ya_2", 5, { insight = 5, flag = "mf_y_cup" } } } },

{ "mf_ya_2", "Thirty Years Cold", "trade_road", [["You can't follow a trail that's thirty years old," says Vesh. She's saying it with her nose about a foot off the road. "It's ridiculous. It's been rained on. There've been *sheep*."

She's in the best mood that you've ever seen.

It isn't marks, though. You see that by the second day. It's people. You go in at a gate, and Vesh says, "Did you ever see an old woman, with a stick, going west?" They start to say no. They stop. And then somebody at the back puts down what they were doing.

"She'd have been here for a peach," says a farmer. He'd been nine. "She asked if she could. She sat down on that wall, and she ate it, and it took her the whole of the morning. She kept on stopping to look at it." He's still got the wall. He shows you. "I'd eaten a hundred of them, that summer. I've never had one since that I didn't think about."

There's a girl who'd been let hold her stick. There's a man who'd had his baby admired, right down to its feet, for an hour and a half. He's got the baby there. He's six foot tall.

And on the ninth day there's a river, and a ferry. The ferryman's called Cobbold. He's so old that he does it sitting down.

"Oh, *her*," says Cobbold.

He lets the rope go slack. You stop, right out in the middle, with the water going by.

"She'd only the one coin," he tells you. "I was going to let her off it. But she says no, take it, I've been saving that. And I look, and it's a new one. It's that year's. And it's been held on to for so long that there's no face left on it."]],
	{ { "Stop at the wall on the way by, and have a peach", "They're not quite ripe. You all sit in a row. You've had peaches; you'd have said that you knew all about them. You try to do it as she'd have done it, as if you'd got sixty years to get back to it. It's got a *smell*. It's got a sort of a seam. Halden's started to cry a bit, quite comfortably, with juice down his sleeve.", "mf_ya_3", 4, { insight = 7, flag = "mf_y_peach" } },
	{ "Ask Cobbold what she said, going over", "\"She'd a good look at the water,\" he says. \"And she says, does it always do that? And I said, what, get along? And she says, yes. And I said that it did. *Well,* she says. *Fancy it going on doing that, the entire time.*\" He hauls on the rope. \"I'd been going to pack it in,\" says Cobbold. \"That was thirty years ago.\"", "mf_ya_3", 3, { insight = 8, flag = "mf_y_river" } },
	{ "Ask Vesh to show you how she does it", "\"You look for what isn't there,\" says Vesh. \"There's a gap in how people talk. See? They're all going along, and it's the cows, and the price of string; and then they go round something.\" She has you do the next farm by yourself. You ask about the weather. You see an old man go round it, as clear as a stone in a stream. Vesh punches you on the arm. It really hurts.", "mf_ya_3", 3, { insight = 9, flag = "mf_y_track" } } } },

{ "mf_ya_3", "The Watch", "riverbend_town", [[It's a very small shop, and everything in it's ticking.

"I've been hoping that somebody would come," says Mr Pym. He takes out his eyeglass. He's got a mark there, all round, where it goes. "I've had it ready."

It's in a drawer by itself, on a bit of velvet. It's a cheap one. It's the kind that you'd give to a girl for her birthday. It's got a daisy on it.

"She came in to have it seen to. She said that it had stopped. Well, I got the back off." He opens it up for you, with his thumbnail. There's nothing there to see but some wheels, and they're as smooth as pebbles. "I made that watch," says Mr Pym. "I'd sold it that same spring. I know my own work. There wasn't a tooth left in it. I sat down and I worked it out, on the back of a bill. You'd need to run it day and night for sixty-one years."

They tick all round you, a hundred and ten of them. They're none of them quite together.

"So I asked her," he says. "I said, madam, what's happened to this? And she says, it kept very good time. It was only that there was a lot of it."

"Did she say what it was like?" you ask him. "In there?"

"She said that it was like staying with an uncle." He thinks. "She said that he'd been ever so kind, and he'd not had the least idea what to give her for her tea. She'd got quite fond of him. And he had something heavy that he couldn't put down, so she used to hold the end of it for him, of an evening, while he had a stretch."

"And then what?"

"And then one day she'd wanted her mother," says Mr Pym.]],
	{ { "Take the watch to her", "He won't have anything for it. \"I did put new works in,\" he says. \"I had them done by the Thursday. But she'd gone on. She'd told me that there wasn't any hurry.\" It's going, in your hand. It's going like anything. It thinks that it's thirty years ago, and that somebody's coming back for it after dinner.", "mf_ya_4", 5, { insight = 6, flag = "mf_y_watch" } },
	{ "Ask him why she'd left, if he was kind", "\"I asked her that,\" says Mr Pym. He's gone round the shop, to stop one that's got ahead of itself. \"She said that he'd told her to. He'd said, have you got anybody? And she said, only my mam. And he'd gone and got her coat. She said he'd kept it brushed. He'd had it by the door since the first night, she said, in case she should want it.\"", "mf_ya_4", 4, { insight = 9, flag = "mf_y_coat" } },
	{ "Ask where she'd got to by then. Where home was", "\"Ash Ford,\" he says. \"It's down there, where the road goes. It's a day and a half.\" He's looking out at it, through all the hands. \"I did say. I said, madam, if you don't mind me asking. How old will she be, now, your mother?\" He shuts the drawer. \"Forty-four,\" says Mr Pym. \"She'd worked it out, too. She'd been standing in my doorway for an hour.\"", "mf_ya_4", 3, { insight = 8, flag = "mf_y_forty" } } } },

{ "mf_ya_4", "A Place Laid", "river_village", [[There are about thirty houses, and a ford, and some ash trees. You don't have to ask which one it is. There's a lamp in the window, and it's the middle of the day.

"You'll have come about Yulan," says the woman at the door.

She's seventy-four. She's got her sleeves rolled up. She's looked at each of the four of you, right to the back, before she's said it. She does it very quickly. You think that she must have got quicker over the years.

"Come in, then," says her mother. "You'll want your tea."

Her name's Meilan. It's a small kitchen, and as clean as a shell. There's a loaf. There's a table with a cloth; and there are three places. There's one with a cup that's been used, and there's one with a child's drawing of a horse stuck under the plate. And there's one that's only been laid. The knife's straight. There's a bit of a daisy in an eggcup.

"That's her brother's," she says, about the horse. "Well, it's his girl's. He was only four. He's got three of his own." She's cutting bread. She doesn't look at what she's cutting. "She went off with some friends, to see a mountain. She'd a new watch. I told her, you be back for the plums."

Nobody can think where to put their hands.

"I do it fresh every night," says Meilan. "It's no trouble. It's only a plate." She's got hers held up against her front, that loaf, with the knife in it. She's still got that quick look, and she's trying so hard to have it be about the butter. "Did you see her?" she says.]],
	{ { "\"No. We're looking for her, too\"", "It's true. It's just about true. \"Oh, well, then,\" says Meilan. She breathes out. She's had a great many people through that door, you can tell, and they've all been sure of something. \"You'd better have the jam.\" She sits down with you. She's so much easier. She tells you about her till it's dark: how she wouldn't have her hair done. How she'd used to bring home birds.", "mf_ya_5", 4, { insight = 6, flag = "mf_y_looking" } },
	{ "Tell her that she'd been heard singing, going up", "\"What was it?\" she says. You tell her. It's a duck. She puts down the knife. She doesn't make any noise. You can see her lips go, she's doing all of the voices; and she gets to the end of it, and she nods, as if somebody had given her back the right change. \"That's her,\" says Meilan. \"She'd be happy, then. She only ever does it when she's happy.\"", "mf_ya_5", 7, { insight = 6, flag = "mf_y_sang" } },
	{ "Go out and give her brother a hand with the roof", "He's thirty-four, and he's got nails in his mouth. His name's Tarn. You hold the ladder. He does a whole row before he says anything. \"I was four,\" says Tarn, round the nails. \"You see a lot, when you're four. You're down where people's hands are.\" He looks over the lane, at a little shut-up house with a blue door. \"You ask Mam about Mrs Next Door,\" he says.", "mf_ya_5", 4, { insight = 9, flag = "mf_y_tarn" } } } },

{ "mf_ya_5", "Mrs Next Door", "river_village", [[It's straight across. It's about eleven steps. She's got the key on her own ring, with the others.

"I keep it aired," says Meilan. "She'd nobody else."

It's got the one room, and one chair. The chair's by the window. You go over, and you sit in it, just to see. And you're looking right in at that kitchen: at the table, and the cloth, and a plate, and the daisy.

"She took it that same autumn," Meilan says. She's got a duster out. She can't be in a room and not. "I was in ever such a state. I'd been up and down that road. And there was this old lady moving in, with a stick, and nobody to carry for her; so I went over. Well, you'd have to. She was eighty if she was a day. She couldn't have told you what month it was. She never would say her name. She said to call her what I liked."

"What was she like?" says Halden, very gently.

"She was company." She does the sill. "She came in to us for her dinner on the Sunday, and then it was every Sunday. Eleven years. She was so good with Tarn. And do you know, I never once had to show her where anything was? She'd just put out her hand for it. I've got a drawer that sticks, you've got to lift it. She lifted it."

It's so quiet that you can hear Yezi not breathing.

"She went a bit, at the end. They do," says Meilan. "I was sitting with her. I'd got hold of her hand. She called me Mam."

She folds the duster in half, and then she folds it again.

"I didn't like to put her right," she says.]],
	{ { "Look in the cupboard", "There's a cup, and a plate. There's a jar, right at the back, with a lid on. It's plum stones. There must be four hundred. Every one of them's been washed. *You be back for the plums.* She'd have had them over there, on a Sunday, out of a blue bowl. She'd have brought the stone home in her cheek.", "mf_ya_6", 4, { insight = 9, flag = "mf_y_stones" } },
	{ "Ask if you can see where she's buried", "It's under the ash trees, on the side that gets the sun. It's been weeded. It's got a stone, a good one, that would have cost somebody a winter's coat. MRS NEXT DOOR, it says. And there's a line under it, and it's been cut a bit crooked. SHE WAS NO TROUBLE. Vesh has taken her hat off. \"I've tracked wolves for a year,\" says Vesh, \"and I've never found one that I wished I hadn't.\"", "mf_ya_6", 5, { insight = 7, flag = "mf_y_grave" } },
	{ "Ask if she'd ever talked to her about Yulan", "\"Oh, I did all the talking,\" says Meilan. \"She'd let me go on. I'd say, wherever do you think she's got to? And she'd say, she'll be thinking about you. She'd say, I expect that she's having her dinner.\" She's stopped, with her back to you. \"I said to her once, I only want to know if she's warm enough,\" she says. \"She said yes. She said it straight off. She said, she's ever so warm.\"", "mf_ya_6", 6, { insight = 8, flag = "mf_y_warm" } } } },

{ "mf_ya_6", "Under the Clock", "river_village", [[She's put the four of you up over there. There's blankets on the floor. You none of you lie down.

It was Yezi who found it. She's good at what people don't want looked at. It's behind the clock; and it's a letter, it's been folded and unfolded so often that it's come apart into eight. You've laid it out on the boards, and put the candle down by it.

*Dear Mam,* it says. *I was going to tell you on Sunday.*

It's got no date. There's just that; and under it there's a pencil mark, and then there's another. They go in rows. They go right down to the bottom, and over on to the back. They're one for each week. You don't need to add them up, but Halden has. It comes to eleven years.

"She came all that way," says Vesh. She's got her arms round her knees. "She walked home. It was eleven *steps*."

"What would she have said?" says Yezi. "'I'm your daughter. I'm older than you are. I've had my whole life, and you weren't in it, and it took a month.'" She's looking out of the window. "I'd have moved in over the lane," she says.

There's the lamp. There's the plate. You can see her in there, now, she's having one last go at the table. She's moved the knife. She stands back, and looks at it, with her head on one side.

She's seventy-four. She could be doing that for another twenty years.

You've got the letter. It's in eight bits, and it doesn't weigh anything at all; and there's nobody living who knows what's in it but the four of you. They've all looked round. You'd only asked if there was anything else that you could do besides go up a hill.]],
	{ { "Take it over there, and tell her", "You go in the morning, before you've had time to get it ready. It's eleven steps. You count them. She's got her hands in the bowl. She looks up, that quick look, and it goes to your face; and it goes down to what you're holding. She takes one hand out of the water, and she dries it, and it takes a long time. \"You'd better shut the door,\" says Meilan.", "mf_yb_1", 5, { insight = 8, flag = "mf_y_told" } },
	{ "Put it back behind the clock", "You fold it up along its own lines. It goes back as if it had never been out. \"It was hers to say,\" you tell them, \"and she didn't.\" Vesh thinks that you're wrong, and she says so, and she says it several times. But it's getting light; and you've seen that there's a gutter over there that wants doing. You go across. You ask if she's got a ladder.", "mf_yc_1", 4, { insight = 7, flag = "mf_y_kept" } },
	{ "\"There's sixty years of her, and it's up that hill. Take her mother to see it\"", "Nobody says anything for a moment. \"She'd come out at a hundred and thirty-five,\" says Vesh. \"She'd come out having *been*,\" you say. \"It wasn't a month. It was a whole life, and somebody was there for all of it. He'll know what she had for her tea.\" Halden's got up. He's looking about for his boots; and he's got one of yours on.", "mf_yd_1", 6, { insight = 9, flag = "mf_y_takeher" } },
	{ "Write to her. From Yulan", "It's only one. You do it on the back of a bill. *Dear Mam, I'm ever so warm.* You do it left-handed, so that it'll slope. Yezi's watching. She's told a good many lies in her time, and she'd been sorry for each of them. \"It's a kindness,\" you say. \"Yes,\" says Yezi. \"They always are.\" You give it to the carter. You see her get it, from the window. You see her sit down.", "mf_ye_1", -8, { insight = 5, flag = "mf_y_wrote" } },
	{ "Fetch Tarn, and ask him what he saw", "He comes over in his socks. He looks at the bits on the floor; and he isn't surprised, he only sits down next to them. \"She'd Yulan's hands,\" he says. \"I was four. I thought that everybody could see. I thought it was a thing that you weren't to say, like about Uncle's leg.\" He puts one of the eight bits straight. \"I've had it for thirty years. I'd like to put it down,\" says Tarn. \"Will you come over with me?\"", "mf_yb_1", 8, { insight = 9, flag = "mf_y_brother" }, { flag = "mf_y_tarn", flagText = "to have held the ladder for Tarn" } } } },

-- You tell her
{ "mf_yb_1", "The Drawer That Sticks", "river_village", [[You put it down on the cloth, all eight bits. You say it. You'd thought of a way to go round by, and there isn't one; it's nine words long, and you've said it.

She doesn't sit down. She looks at the writing. She puts one wet finger on *Dear*.

"Yes," says Meilan. "I know, dear."

The kettle's getting going. Nobody moves to see to it.

"It'd be the first Sunday," she says. "She went to that drawer. My own sister can't open that drawer. She lifted it, and she got out the good spoon, and she'd given it a rub on her front before she'd thought; and I'd my back to her. I saw it in the kettle." She's squaring the bits up, edge to edge. "And I thought, there you are. You've got so *old*. Whatever have they been doing to you?"

"You never said!" says Vesh.

"Well, nor did she. She'd gone to such a lot of trouble." It's as if it were quite an ordinary thing. "She'd have a reason. She always did have. I thought, she'll tell me on Sunday. And I'd do a bit of ham."

"Then why did you go on laying the..."

You wish that you hadn't. You're all looking at it: the knife, and the plate, and that daisy.

"I'd got one over the lane," says her mother, "and I'd got one who was coming back for the plums. She was going to be so cross with me about her hair. I'd a right to the both of them. Nobody'd *said* that I couldn't." She's got hold of the back of that third chair. She's holding it as you'd hold a gate, if there was a wind. "Only you've said it now," says Meilan.]],
	{ { "Say that you're sorry", "\"Yes, I expect you are,\" she says. She isn't unkind about it. She's gone to the window, and she's looking at that blue door. \"You're not to go,\" she says, when she hears you get up. \"Don't you dare. You've come in here and you've broken my plate. You can sit there, and you can hear about her.\" She turns round. She's got two red spots on her cheeks. \"Both of her,\" says Meilan.", "mf_yb_2", 5, { insight = 7, flag = "mf_y_sorry" } },
	{ "Help her to clear the place away", "You take the plate, and she takes the knife. You do it as you'd carry something that was full. There's a mark on the cloth, where it's been: it's a clean white ring, on all of that yellow. She puts her hand down flat, inside of it. It fits. \"I'll need a new cloth,\" says Meilan. She doesn't get one. She's still got it there when the lamp wants lighting.", "mf_yb_2", 6, { insight = 8, flag = "mf_y_cleared" } },
	{ "Move Mrs Next Door's plate into it", "It's on the shelf. It's got a blue rim, with a chip. You put it down on top of the good one; and it goes in, there's no more than a finger's difference. You hear her breath stop. She looks at the two of them, the big one and the little one, for as long as you've ever seen anybody look. \"That's her,\" says Meilan. It's hardly a voice at all. \"That's all of her in the one place.\"", "mf_yb_2", 8, { insight = 10, flag = "mf_y_plates" } } } },

{ "mf_yb_2", "Eleven Years of Sundays", "river_village", [[She wants it all over again.

She's got you to bring the other chair across. She sits in the window, with a shawl on; and she goes right back to the first one, and does each of them, in order, only this time with her in it.

"She'd that cough, in the second winter. I'd put goose fat on it. She *hated* goose fat, she used to scream the house down. And there's this poor old soul, sat there, as good as gold, with her eyes shut." She's laughing so much that she's got to hold on to you. "She let me! She let me do it twice!"

And there's the rest of the time, when she isn't laughing.

"Eleven years," says Meilan. "She could have had her own bed. I'd told her about Yulan, over and over, I'd cried down her neck. And she sat there, and she patted me. Over the *lane*!" She's got up. She's banging about. That's the third cup. "I could have *shaken* her. I'd a right to do her hair!"

It's gone round. You can't keep a thing like that in, not in thirty houses. You'd been dreading it. You go out for the water, and there's the woman from the end, at the pump. She looks at you, and she looks at her bucket.

"Has somebody told her, then?" she says.

You put yours down.

"Well, we all *knew*," says the woman from the end. "She'd got the walk. My gran went to school with that walk. We thought that Meilan didn't. We've none of us said a word, for thirty years." She's gone quite pale. "Do you mean to say that she's been keeping it from *us*?"]],
	{ { "Get them all into one kitchen", "It takes till four. There's thirty houses, and they've each brought a chair; and nobody will start. It's Tarn's littlest who does. \"Is it about Mrs Next Door being Auntie Yulan?\" she says. She's five. \"I only wondered if there'd be cake.\" You've never heard a noise like it. It goes up like a flock of birds. They're all talking, every one of them, they've each got something that they saw; and she's in the middle, turning from one to the next, holding out her apron for it.", "mf_yb_end", 8, { insight = 7, flag = "mf_y_kitchen" } },
	{ "Go with her to see about the stone", "The mason's a boy. He asks her what she'd like. She's thought about it for the whole of the way. She doesn't want the old part off. \"She *was* no trouble,\" says Meilan. \"It took me eleven years to forgive her for it.\" You leave them to it. You can hear the chisel, off and on, all day, from under the ash trees. When you go back it only says one word more; and he's had to do it quite small, to get it in at the top.", "mf_yb_end", 7, { insight = 8, flag = "mf_y_stone" } },
	{ "Ask her to do your hair", "You don't know where it came from. You've sat down on the floor with your back to her knees. She stops banging. There's a long wait; and then there's a comb. She isn't gentle. She tells you to keep still. She tells you that it's a disgrace, and whatever have you been doing, and has nobody ever; and it goes on like that, over the top of your head, right through until it's dark. You've none of you ever been told off so well.", "mf_yb_end", 7, { insight = 6, flag = "mf_y_hair" } } } },

-- You don't
{ "mf_yc_1", "The House Over the Lane", "river_village", [[You'd said that it was only for the gutter.

And then there'd been the wall, and it was too late in the year to go. The others went on. They'd got things to see to. Vesh had stood in the door with her bag on, and she'd said, "You're going to *burst*, you know"; and she'd kissed you, and gone off up the road without looking to see where she put her feet.

So there's you. You've got the blue door, and the one chair.

You go over for your dinner on a Sunday.

It's a good kitchen to be in. She tells you about Yulan. There's a new bit, every week; you'd think that there couldn't be. And you sit there, with your mouth full of ham. You know where she is. She's under the ash trees, on the side that gets the sun. You know that she'd got there, and she'd been warm. It's right up behind your teeth. You pass the mustard.

You do see her look at you, now and then. It's when you've got your head down. She's got something that she's just about to say. You see her get hold of it, and you see her decide against it, and cut you another slice.

It must have been like this. It must have been just this, for five hundred and seventy Sundays: the two of them, and the ham.

"You're very quiet," says Meilan. It's the start of the spring. She's got the blue bowl out, and it's a bit early for it. "You've not got anything on your mind?"]],
	{ { "\"No,\" you say. \"I was only thinking that it was good ham\"", "\"It wants using,\" says Meilan. She looks at you for a moment longer. And then her whole face goes soft. You can't think why it should. She gets up, and she comes round behind you, on her way to the stove; and she puts her hand flat on the top of your head, just for as long as it takes to go by. \"You're no trouble,\" she says.", "mf_yc_end", 6, { insight = 8, flag = "mf_y_ham" } },
	{ "Ask her what she'd say to Yulan, if she came in", "\"I'd say, wipe your feet,\" says Meilan. It's straight out. She thinks some more. She's got one plum, a dried one, and she's turning it over. \"I'd say that I wasn't cross. I'd want her to have that first. I'd say, you needn't tell me a thing about it, not if you'd rather not. You just sit down.\" She's looking hard at the salt. \"I'd say, I expect that you had your reasons,\" she says.", "mf_yc_end", 6, { insight = 10, flag = "mf_y_wipe" } },
	{ "Get up and lay the third place for her, so that she needn't", "You know how it goes. It's the knife, and then the plate. She's sat down. You don't think that anyone's done it for her in thirty years. You do the daisy. You're a bit out with the fork; and you see her hand come up off her lap, and stop, and go back down again. She leaves it. She has the whole of her dinner opposite a crooked fork. She never says a word.", "mf_yc_end", 7, { insight = 7, flag = "mf_y_laid" } } } },

-- You take her up there
{ "mf_yd_1", "Be Back for the Plums", "eastern_road", [["I'm not dressed for a mountain," says Meilan.

You'd told her in the garden. You'd said that there was somebody up there who'd known Yulan for sixty years. You'd not said how you knew that it was sixty. She hadn't asked you. She'd stood there, with a peg in her mouth; and she'd gone in, and got her good hat.

It's nineteen days. She's done all of it on her own feet, except for the hills. She's got a bag, and a stick, and it's not her own stick. She's got a jar with her, in a cloth. She's not said what's in it.

She does the ferry. "*There* you are," says old Cobbold, when he sees that stick, and then he sees who's got it. He won't take her money. She has a peach, on a wall. Mr Pym's come out of his shop to watch her go by, and he's got his hat off; and all of his clocks have struck, inside, they've gone off together, and it isn't anything like the hour.

And there's Jian. He's in the gate. He's seen her coming all the way up that road, with a stick, by herself, out in front.

"I got her a chair," says Jian. He's in floods. "I'm so sorry. I never *asked* her anything."

"Was that you?" says Meilan. She looks him up and down. "You're the one with the scarves. She said that you were very kind. She said that you'd got big hands, and you were careful with them." It's a full second before you see what she's told you. It's a second more before she does.

She doesn't put her hand up to her mouth. She only shuts it. She takes a better hold of that stick.

"Well?" says Yulan's mother. "Is it far?"]],
	{ { "\"You knew,\" you say", "\"I'm her mother,\" says Meilan. That's all of it. She's looking on ahead, at where the trees start. \"I didn't let on. It would have spoiled it for her. She used to go home across that lane so pleased with herself.\" You walk for a bit. \"I had her at both ends,\" she says. \"I'd like to see the middle.\"", "mf_yd_2", 7, { insight = 9, flag = "mf_y_middle" } },
	{ "Don't say anything. Give her your arm", "She takes it. She's a good deal heavier than she looks. You feel her lean, when the pull gets going, a mile or so out; she's only surprised, she thinks that it's her age. \"It wants you to come,\" you tell her. \"It would,\" says Meilan. \"If it's been sitting up there on its own, with nobody to bring it its tea.\" She's begun to go a bit faster.", "mf_yd_2", 6, { insight = 7, flag = "mf_y_arm" } },
	{ "Ask her what's in the jar", "She lets you hold it. You can feel them go round, inside, like somebody clearing their throat. \"She thought that I didn't see her take them,\" says Meilan. \"Every Sunday. She'd put it in her cheek. She'd done that since she was two.\" She has it back off you. She's done up the cloth. \"There's four hundred and twelve. I'd told her that there'd be plums. I thought that somebody up there might have a bit of ground.\"", "mf_yd_2", 7, { insight = 8, flag = "mf_y_jar" } } } },

{ "mf_yd_2", "An Hour Is About a Month", "sealed_throne_gate", [["You will be her mother," says the Warden.

It's come down to the bottom step. It's grey all over, and it's got one arm out behind it, holding on to something, in at the door. It's got a coat over the other. It's a girl's, it's got a daisy on the collar. It's been brushed.

"I told her that I would keep it by," it says, "in case she was cold, and came back for it. Was she cold?"

"No," says Meilan. "She was ever so warm."

"Oh, good," says the Warden.

They look at each other. They've got the same way of doing it, quick, and right to the back.

"I must tell you about the time," it says. "I did not tell her. I did not know, then, that you had it any different. An hour, out there, is about a month, for anybody who has come in to stop. It is quite ordinary if you are only calling. She had come in out of the rain. She was only going to stop until it had gone off." You see it look down. "She had her sixty years. I did not take them. I should like you to know that. I gave her all of them that there were."

It's got the door open, as far as it'll go. You can see in. It's a big, dark hall; and there's a chair drawn up to where a fire would be, and a rug, and somebody's been at the wall. It's all along it. It's done in chalk. It's the one face, over and over, there are hundreds. They're of a woman with her sleeves rolled up.

"She was afraid that she would lose it," says the Warden. "So she did one each month. The first of them are very like. And then I think that she was not sure; and then, near to the end, she would use the back of a spoon, and do her own."

Meilan's got her foot on the step.]],
	{ { "\"Go in for the afternoon. We'll be here\"", "It's just gone noon. She gives you her hat to hold. You sit down on the bottom step, the four of you, and Jian, who'd come after all. You've got a pie. And you see her go over that floor, by herself, to the very first of them; and she puts up her hand, and tidies a bit of its hair. Then the door swings to. It's a nice day. There's a bird. In the time that it takes Vesh to cut up the pie, that's a week.", "mf_yd_end", 7, { insight = 8, flag = "mf_y_afternoon" } },
	{ "Offer to take the weight for a bit, so that it can show her round", "\"It is quite heavy,\" it says. You get your back to it. So do the others; and there's Jian, he's got shoulders like a barn. It's like holding up a pond. You feel it let go of its end. And you hear the two of them go off, along the wall, one of them very slow, and one with a stick. \"This was a Tuesday,\" the Warden's saying. \"She had been cross with me. It was about soup.\"", "mf_yd_end", 8, { insight = 9, flag = "mf_y_pond" } },
	{ "Go in with her, as far as the chair", "You've only been gone for ten minutes. Vesh tells you so. She's got a face like paper. It was five days. You'd slept there. You'd had the soup. She'd sat in that chair, with the coat over her knees, and she'd asked it what Yulan had for her birthdays; and it had told her, and it'd gone on to the next. You'd come away when they'd got to thirty. Neither of them had seen you go.", "mf_yd_end", 7, { insight = 10, flag = "mf_y_tenmin" } } } },

-- You write to her
{ "mf_ye_1", "Dear Mam", "river_village", [[It had only been going to be the one.

She's read it to everybody. She's got it up on the shelf, against the clock. She'd put on her hat to go to the pump. *I'm ever so warm,* it says, in a slope.

"She never did cross her sevens," says Meilan. She's looking at it from quite close to. "I expect that she's learnt."

So there'd got to be another, to say where she was. You'd given her a house. You'd given her a goose, and it'd had to have a name. You'd found out what she liked by getting her mother to talk, over the ham; and you'd go home over the lane, and you'd put it in. You've got ever so good at it. You've got a bump on your finger. There's times when you've gone to the window with your pen in your mouth, to see what the weather's like where she is.

"You're enjoying it," says Yezi.

She's got her bag on. She says it so quietly. "I did that," she says. "I'd an aunt. She'd a bad hip. I used to lie in bed, and think about what I'd get her for the New Year." She's looking at the page, not at you. "You'll have to end it, some time. Have you thought how? She'll have to stop writing; or else she'll have to come home."

You say that it makes her mother happy. You can see it from here. She's got the lamp lit.

"Yes," says Yezi. She's got one glove on. She can't find where the other goes.

And there's somebody at the door. It's a man, with his hat in his hands, he's walked it from over the river. He'd heard that you were good at finding people. He's got a boy who'd gone off to be a soldier.

"He'd not have to say much," says the man.]],
	{ { "Ask him what the boy's called", "It's Ned. He'd had red hair. He was afraid of moths. You've got it down before he's finished telling you; you can hear him, he's a bit out of breath, he never did like writing. \"*Dear Dad,*\" you put. When you look up it's got dark. The man's asleep in the chair, with his mouth open. He's smiling. There's one glove on the table. The other three have gone.", "mf_ye_2", -8, { insight = 5, flag = "mf_y_ned" } },
	{ "Tell him that you don't know where the boy is. Then write it all the same", "\"I know you don't,\" says the man. He's got hold of the edge of your table. \"I know that. I'm not daft. I only want to have had one.\" So you do it with him there. He tells you when it's wrong. He says, he'd never put *father*. He takes it home, inside his shirt, and he's got his hand over it. You think that it can't be so bad, if they know. You think about that a good deal.", "mf_ye_2", -4, { insight = 9, flag = "mf_y_daft" } },
	{ "Ask Yezi to stay and help you", "She does the envelopes. She's got such a lovely hand. She does it for a month, and she never once reads what's in them. And then you come down one morning, and there's a pile, all done, there's three hundred; and she's put the same thing on every one of them, in the place where you'd have who it's from. *Nobody,* it says, in beautiful upright letters. The glove's gone.", "mf_ye_2", -6, { insight = 8, flag = "mf_y_envelopes" } } } },

{ "mf_ye_2", "The Post", "river_village", [[You've got eleven clerks. You've had to take the barn.

There's a wall of pigeon-holes. There's nobody in them who's come home. There's sons, and there's sisters, there's a whole ship; and they've all done ever so well for themselves. They've got gardens. They've most of them got a goose. You go along of a morning with your pen behind your ear, and you know every one. You know what they'd say if it snowed.

They come from four days off to give you a name. They don't cry much. They've generally brought you a cake.

And today it's raining, and there's a man in the doorway.

He's thin. He's got a coat that was somebody else's. He's about thirty; and he's got red hair, and there's a good bit of it gone.

"I'm looking for my dad," he says. "Only I've been to the house. He says that he hasn't got the time to see anyone, because he's got to write to Ned." He's laughing, in a way. He's holding on to the door. "I told him, it's *me*. I said, Dad. And he looked. And he got out this box. He says that his Ned's got a house, with a veranda. He's got a little girl who plays the flute."

The clerks have all stopped.

"He read me some," says the man. "He's ever so proud of him." The water's running down off his sleeves on to your clean floor. "I've been in a prison for nine years," he says. "I'm not very good at anything. I think that he liked the other one better."]],
	{ { "Go home with him, and tell his father", "You walk it, the three days, in the wet. You tell it on the step. You say, I made him up, I'm sorry. This is Ned. The old man looks at you; and he looks at that thin one in the coat. He's got the box in his arms. \"I *know* that you made him up,\" he says. \"I was there.\" He won't let go of it. But a moth's come in, at the lamp. And the man in the coat has gone back against the wall, with both hands over his head; and you see the lid start to slip.", "mf_ye_end", 5, { insight = 9, flag = "mf_y_moth" } },
	{ "Give him a job", "He starts on the Monday. He's the best that you've ever had. He does the soldiers. They go off every Friday, in his big, bad writing, and there's one of them goes to his father. He puts in the veranda. He never says anything about it. You came on him once, by the pigeon-holes, late on, with a candle; and he was reading what the old man had written back.", "mf_ye_end", -8, { insight = 7, flag = "mf_y_clerk" } },
	{ "Write to the old man, from Ned, to say that he's coming home", "\"*Dear Dad, I'm not how I was,*\" you put. You've never found one so hard. You take out the veranda. You take it down, a plank at a time. You let the goose go. It's eleven letters, it's the whole winter; and there he is, at the end of it, on a road, in somebody else's coat. The man takes that last one with him. He's going to post it himself. He's going to wait until he's seen it go in, and then knock.", "mf_ye_end", 4, { insight = 10, flag = "mf_y_unmade" } } } },
}

M.ends = {}
M.join = {}
M.turn = {}
return M
