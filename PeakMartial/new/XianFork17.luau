-- XianFork17 (v28 part 105): words for XianMains. The third fork, and the first one early on: the road out of Stonegate. mn_sg_1 is the question ("what if we didn't go up?"), and it's on the main road. Then the first of its four roads: you go back, and hold the enquiry that nobody ever held. It splits in four, and it doesn't come back. The endings are in XianFork18.
local M = {}
M.arc = {}
M.apart = "mf_"

M.ch = {
{ "mn_sg_1", "Everybody Goes Up", "eastern_road", [[It's Vesh who walks into the back of you.

"What?" she says.

You don't know yet. You've turned round, that's all. You can see the whole of the town from here: the wall, and the gate that's been mended so often, and all those little clean windows. Jian's still there. He's got one hand half up, as if he'd thought of waving and then thought better of it.

"There were five of them with matching scarves," you say. You've each been told a bit of it, in that town. You'd none of you laid it out in a row. "And there were five before that, who'd bought the big lamp. There were forty with banners. There was a man and his wife, and they'd left their umbrella."

"Yes," says Halden.

"They all went up."

"Well, yes," says Vesh.

"Everybody who's ever heard of it. They get their bags on, and they're ever so cheerful, and they go up. And then somebody else hears of it." You look at your own bag. It's got a coil of good rope on it. "Has nobody ever tried anything else?"

Nobody says anything. It's so quiet that you can hear the plums settle. Yezi's three steps back, the same as always; and she's put her bag down on the road.

"Such as what?" says Vesh.

It's a very good question. You look up the road, and you look down it. It's surprising how many ways there are to face, once you've stopped.]],
	{ { "\"Nothing. Come on\"", "\"Good,\" says Vesh, and she's off. She has been wanting to get to those trees since Tuesday. But you catch her looking round at you, twice, before dinner; and it isn't as if you'd said something silly. It's as if you'd left a gate open.", "eastern_road_day1", 0, { insight = 2, flag = "sgq_nothing" } },
	{ "Wave to Jian, and go on up", "You put up your hand. It's a long way. He puts his own up, right up, as high as it'll go, and he keeps it there. You think that nobody can have done that, the last time. When you look round from the first bend, it's still up.", "eastern_road_day1", 2, { insight = 2, flag = "sgq_waved" } } } },

{ "mf_ia_1", "Until When", "stonegate_outpost", [[They're having their breakfast. They both get up, and there's another soup gone.

"You went," says the first one. "We saw you go. We'd got the window open."

"We've come about the notice," you say.

You have to move the duck. It's brown underneath, and the pin's gone into the wood; and Vesh gets it out with her second-best knife. You put it on the table, between the bowls. The five of you stand and look down at it, and then somebody breathes, and it's six, because the other one's been frightened to.

Eastern sector. Closed until it's been looked into.

"So who was meant to look into it?" you say.

"The Outer Elder."

"And who does it if there isn't one?"

They don't know. They've got the face of people who've been asked what holds up the sky. It's Yezi who answers. She does it from the doorway, with her hood up, to the stove.

"Whoever has the paper," she says. "It's the ninth rule of the outer hall. *An enquiry belongs to the hand that holds it.* It was so that nobody could say that they'd left it on somebody's desk." They're both staring at her. "I had to copy them out," says Yezi. "All two hundred. I'd been asking questions."

She comes over. She picks up the notice by its two top corners, as you'd pick up something asleep, and she gives it to you.

It weighs nothing at all. There's a crumb on it.

"There," says Yezi. "You've been sixty-one years. I should start."

The first one's got his arm up. You ask him what it is. "I'm Wendle, please," he says. "He's Tobin. It's only, if there's going to be things written down."]],
	{ { "Prop the door open, and put a chair out in front of the table", "It's a door that you have to lift. You put a brick to it. Then there's just the one chair, by itself, in the middle of the floor, with the light on it. Anyone going by could see it. They do go by. They go by quite slowly, several times.", "mf_ia_2", 5, { insight = 5, flag = "mf_i_chair" } },
	{ "Write up on the board what it is that you want to know", "WHAT'S UP THERE, you write. You think about it. AND WHO KNEW, you write under it. Tobin does the capitals over again in red, and he puts a border. By noon there's a crowd across the street, all looking at the sky, and one man reading it out to the others with his hat off.", "mf_ia_2", 3, { insight = 7, flag = "mf_i_board" } },
	{ "Take the washing off the speaking formation", "There are five socks. You lift the last one off, and it hums, and all of a sudden a voice says \"...*hello*? Is that Stonegate?\" It sounds as if it had been saying it for some time. Everybody looks at you. \"This is the enquiry,\" you say. There's such a long quiet. \"What enquiry?\" says the voice.", "mf_ia_2", 2, { insight = 6, flag = "mf_i_socks" } } } },

{ "mf_ia_2", "The Drawer", "stonegate_outpost", [[Nobody comes.

You've got a table and a pot of ink. You've got Halden, with his sleeves turned back, to write it all down. You sit there for the whole of the first day; and they come to the door, all right, they come one after another. They've brought you your dinner. You've had nine of them by the evening. There's a pie each. Not one of them's said a word about the mountain, and they've all of them asked if you were warm enough.

"They'd sooner feed us than tell us," says Vesh, on the second day. She's on her fourth pie. "It's a good system. I'd never complain."

And on the third day it's raining, and the old man from the supply shop comes in at the door backwards. He's got a drawer. It's the entire drawer, he's had it out of the counter. He puts it down on the table, and wipes his hands on his front, and he doesn't sit.

"Lidgate," he says. "I've brought what they left."

He takes it out a bit at a time and lays it in rows. There's a comb. There's one good boot, that wanted a heel. There's a letter with no stamp, and a fiddle peg, and somebody's spectacles. *I'll pick it up on my way back.* There's sixty years of it. Every single thing's got a ticket on a string.

"I told him, you know," says Mr Lidgate. "The Outer Elder. He came the same autumn. He'd got a beard, and he sat me down on the flour, and I was twelve. I told him what that lad had said to me. *Don't tell anyone that it's there. And tell everybody that it needs them.*" He's lining up the comb. "And he'd a little book out, to put it in. And he looked at it for a bit; and he wrote down one of them."

Halden's pen has stopped.

"Which?" you say.

"Well, you've got it there," says the old man. "It's been up on the wall."]],
	{ { "Give him a receipt for every single thing", "It takes the whole afternoon. *One comb. One boot, left.* You sign each of them. He reads every one, and folds it, and puts it away inside his hat. He hasn't got anything to look after now. He stands there in the rain with an empty drawer. \"It shuts so easily,\" he says. He pushes it in and out of nothing.", "mf_ia_3", 6, { insight = 5, flag = "mf_i_receipt" } },
	{ "Ask him what he'd have written down, if he'd had the book", "He doesn't have to think. \"The other one,\" he says. \"I'd have written down the other one, and I'd have written it ever so big.\" He's seventy-three. His chin's shaking. \"I did say it to him twice. I thought that he mightn't have heard.\" You give him the pen, and you turn Halden's page round to face him.", "mf_ia_3", 5, { insight = 7, flag = "mf_i_twelve" } },
	{ "Post the letter", "It's to a Mrs Fairlie, at a mill. It's been waiting for forty-four years. \"She'll have moved,\" says Vesh. She takes it, though. She goes four miles down the west road in the wet, until she's found a carter. She's back by dark. \"He says there's a Fairlie at that mill still,\" she says. She won't look at you. \"He says it's all girls.\"", "mf_ia_3", 7, { insight = 5, flag = "mf_i_letter" } } } },

{ "mf_ia_3", "Edda", "stonegate_outpost", [[There's a queue.

It started an hour after the old man went home. It goes right round the trough. Everybody's got something. There's a woman whose uncle used to hear singing; and there's a man who's kept a leaf in a tin for thirty years, because it had come down off that hill in the winter, and it was green. They'd each of them thought that they were the only one. You can hear them finding out, all along the wall. It sounds like rain coming.

Jian's doing the tea for them. He's been up and down that queue eleven times. He's never once stopped at the end of it.

And the next one's eight. You can't see her over the table, until Tobin's found her a box.

"Edda," says her mother. She's got both hands on her shoulders. "She'd had a fever. She's only come to say that she had a fever."

Edda's got a kite with her, and she's got her drawings, in a roll. She puts them down in front of you. It's a great deal of green. And there it is in the middle, enormous, with its arms round its knees, and it's got a hat on.

"That's so it'd look as if it was going somewhere," says Edda.

"What did you talk about?"

"I did the kite. It hadn't seen one. It said what was it for, and I said it isn't *for* anything, and it liked that. It made me say it again." She's got one eye on Halden, to see that he's keeping up. "Then I taught it Ten Fat Geese. It's not very good at the end part. It doesn't like them to go."

Her mother's hands have got tighter.

"Is it in trouble?" says Edda.

You look down at that paper. *Looked into.* You'd never thought of how that would sound, from the inside. "No," you say.

"Only nobody else has been," Edda says. "It said so. So I don't know who's told on it."]],
	{ { "Ask her to teach you the song", "You do all ten. You do the noises. You've got the whole queue doing it by the sixth goose, right out to the trough, and there's a very old man on the one-foot part who hasn't been told that it's only pretend. It gets down to one goose. You all find that you've slowed up. Nobody much wants to sing the last line.", "mf_ia_4", 6, { insight = 5, flag = "mf_i_song" } },
	{ "Tell her mother that it wasn't a fever", "\"I know it wasn't,\" says her mother. It's out before she can get hold of it. \"She came home *dry*. It'd rained for the three days. I felt her coat.\" She sits down on the box with Edda, there isn't room, and she's got her all in her lap, kite and all. \"I thought that if I said so,\" she says into the top of her head, \"it'd want her back.\"", "mf_ia_4", 5, { insight = 7, flag = "mf_i_fever" } },
	{ "Ask her what it said when she had to go", "\"It said, have you got everything,\" says Edda. \"And I had. So then it said, when are you coming again. And I said Thursday.\" She goes rather red. \"I wasn't *let*. There's been six Thursdays.\" Halden has put that down. He goes over it a second time, to make it blacker. You see him write *owed* in the margin.", "mf_ia_4", 4, { insight = 8, flag = "mf_i_thursday" } } } },

{ "mf_ia_4", "Somebody's Aunt", "stonegate_outpost", [[The sect has sent somebody. She comes in at the west gate on a small grey mule, by herself, on the ninth day, and she stands in the queue.

She's there for two hours. Jian gives her a tea. It's only when she's got to the front that Tobin sees what's on her collar, and he goes the colour of the wall.

"Examiner Thrale," she says. "Outer hall. No, do sit. I haven't come to stop you." She's about sixty, and she's ever so neat. She looks at your chair, and the brick, and Halden's three hundred pages with a stone on the top. "I came to see who it was. I'd thought that it would be somebody angry."

Then she looks at the hood, by the stove. It's been getting lower and lower.

"I understand," says the Examiner, "that I've got a bad hip."

There's an awful silence.

"They had a letter, you see, to ask if there was an aunt," she says. "It had to go to somebody. It came to me. So I wrote back, and I said that yes, there was, and she was being very little trouble." She lowers herself into the witness's chair. She does it with a good deal of care, and one hand on her side. "I thought that I'd better practise," says Examiner Thrale.

It's a queer noise that Yezi makes. You've never heard her laugh before. She does it as if it might be against a rule.

"I taught her to read," the Examiner tells you. "She was five. She got hold of the book, and she turned over two pages at once to see what they didn't want her to look at." She's unbuckled a flat leather case. She takes out one sheet, very old, with one edge as straight as a knife. "This is the page out of your library. I've had it for thirty years. I was sent to burn it."

You none of you touch it.

"I should say that there's a second thing," she says, "and it's worse. We've been paid."]],
	{ { "Swear her in, the same as anybody else", "Tobin does it. He's got to hold the book out to her, and it's shaking so much that she has to catch it. She swears to say what she knows. She looks at that for a while, as if somebody had given her back a glove. \"In forty years,\" says the Examiner, \"I've never once been asked to do that. I've only ever asked.\"", "mf_ia_5", 5, { insight = 7, flag = "mf_i_sworn" } },
	{ "Fetch her a cushion for the hip", "\"There's nothing the matter with it,\" she says. You put it behind her all the same. Yezi's brought it over. She does it up at the back, and pats it, and she goes on standing there by the chair with one hand on the rail. It's nought steps. You're the only one who's counting.", "mf_ia_5", 6, { insight = 4, flag = "mf_i_aunt" } },
	{ "Read the page out", "It's the three who came back. *They will not take their boots off, for they say they are expected.* There's a lot more, and it's all been about how to make them stop; but you've to go back to that. *They have asked us for blankets. They ask it every day. They say, it has not enough for thirty-seven.*", "mf_ia_5", 3, { insight = 9, flag = "mf_i_page" } } } },

{ "mf_ia_5", "Who Paid", "stonegate_library", [[You've had to move it up to the grain store. There's two hundred people want to hear. They've got all of the stools out, and there are children along the beams.

It was a chest of silver. It came every autumn. It started a hundred and eight years ago; and there'd been one for the sect, and one for Halden's temple, and one for some people in the south who'd only been asked to stop selling a map. *For not saying,* it had down against it in the books. And in all of that time nobody had ever put down who it was from.

"I asked, once," says the Examiner. "I was nineteen. I was given a mule, and a great deal of travelling."

"It'd be Gran who fetched it," says somebody.

It's Dao. She's right at the back. She's gone white. She's got her hat off, and she's holding it by the brim. "It's on the round," she says. "It was. Three days out, and pick up at the white stone. She'd never look in it, she said it wasn't hers to. I've been doing it for fifteen years, and there's never been a thing there, and I still go." She swallows. "There'd be deer, she told me. There'd be four of them, stood in a row, and they'd wait till she'd got it on the mule, and then they'd go back up."

It's so quiet that you can hear the mouse.

"There was a note," says the Examiner. "There was one in with the silver, every time. We filed them." She's put the whole case on the table. It's full. They're all the same size, they're tied up in tens, and it's one small, neat hand from the first of them to the last. "I don't believe that anyone's ever read them out."

Halden's seen that hand before. He'd had his finger on it, in the account book. *Site, entry to.*

He unties the string. He holds the first of them up to the lamp.

*They will keep coming up,* it says. *I can hold it, or I can see to them. I cannot do the two. Would you please ask them not to. I have put in some money.*]],
	{ { "Read out all of them, right to the end", "It takes until two in the morning. Nobody goes home. *This one sang.* *This one was only a boy, and I have sent him down.* They get shorter. There's one that only says *Snow.* You've all got hold of somebody by then. And the last one's fifteen years old. *This is all that there is,* it says. *I am sorry that it is spoons.*", "mf_ia_6", 6, { insight = 8, flag = "mf_i_aloud" } },
	{ "Find the one from thirty years ago, and give it to Jian", "He takes it over to the window. He's got to hold it a long way off. *There were five,* he reads out, in the end. *I kept three, for they would not be sent. I have turned two round. The tall one had only come so as to have been. I liked his scarf. I should not like him to get hurt.* He reads that last bit again. He does it without any sound.", "mf_ia_6", 7, { insight = 7, flag = "mf_i_jian" } },
	{ "Ask if anybody ever wrote back", "The Examiner opens her mouth. She looks in the case. She does really look; she goes right down to the bottom of it, and along the seam. \"No,\" she says. There'd been ninety-three autumns. You see it go along all those stools, one after another, like a draught. Somebody's started to feel in their pockets for a pencil.", "mf_ia_6", 5, { insight = 9, flag = "mf_i_wrote" } } } },

{ "mf_ia_6", "What You Find", "stonegate_library", [[You've got the notice back. It's on the table in front of you. There's an inch and a half at the bottom, under *looked into*, and it's been left blank for sixty-one years.

"You've to put what you find," says Tobin. "And then whoever it is signs it, and then it's so."

They've all come. They've brought their dinners with them. There's Mr Lidgate with his hat full of paper; and there's Edda, asleep, on somebody's coats. The Examiner's put her cap on, as it's official. Jian's at the back, by the ladder. You've asked him twice if he's got anything that he'd like to say, and he's asked you twice if you'd like more tea.

It ought to be easy. You know what's up there. You know who knew.

"It's asked us not to come," says Halden slowly. "It asked us very nicely. It gave us everything that it had."

"It asked Edda when she was coming *back*," says Vesh.

"Both. It said both to that lad." Mr Lidgate's got hold of the table. "Don't tell, and do. I've had it going round in my head since I was twelve years old. You can't do both!"

No. You can't, on an inch and a half.

There's that pull. You feel it down here, now that you know what it is. It goes by under the floor, very slow, to the east, like somebody drawing in a breath and not wanting anyone to notice. You think of a small, neat hand that's going over the spoons. You've got the pen. It's got a drip on it.

They've all stopped eating.]],
	{ { "Write: Open", "It's only four letters. You'd not have thought that they could make so much noise. There's a stool goes over, and somebody says \"Oh, *well* then\"; and Dao has gone down that ladder without touching it. You can hear her out in the square. She's shouting to the mule. When you all get down there Vesh has already had one side of the gate off its hinges.", "mf_ib_1", 6, { insight = 8, flag = "mf_i_open" } },
	{ "Write: Closed. It asked us to", "Nobody likes it. You didn't, writing it. You see them look at it, and one or two of them have started to put on their coats. \"But it's lonely,\" says Mr Lidgate. \"I know,\" you say. \"It's told us that, as well. And then it's told us what it wants us to do about it.\" There's a long wait. \"Then somebody had better go and stand there,\" says Jian, \"and be civil.\"", "mf_ic_1", 4, { insight = 9, flag = "mf_i_closed" } },
	{ "Write: Not finished", "\"You can't put that,\" says Wendle. You've put it. \"But we've had everyone.\" \"We haven't had it,\" you tell him. \"We've had two hundred people on what it's like, and nobody's asked it for its side.\" The Examiner's looking at those two words with her head tilted. \"It'll never end, you know,\" she says. \"You do see that?\" She's taken her cap off again. She looks about nineteen.", "mf_id_1", 5, { insight = 8, flag = "mf_i_unfinished" } },
	{ "Give it to the Examiner, and let the sect put what it likes", "You hold it out. It's a weight off, you can feel it go. It isn't your mountain. They've got a hall for this sort of thing, and carpets. She doesn't take it. She looks at you, and she looks quite old. \"I had rather hoped,\" says Examiner Thrale, \"that you wouldn't.\" And then she does take it, since she has to; and nobody in that room will look at you, except for the mouse.", "mf_ie_1", -10, { insight = 3, flag = "mf_i_gave" } },
	{ "Say that you're stopping for the day, as there's one who's owed a Thursday", "You put down the pen. It's a Wednesday. \"There's somebody who was told that she'd be back,\" you say, \"and it's been waiting for six weeks, and I'm not writing a word till it's been let have its turn.\" There's a bit of a stir. Somebody's woken Edda. \"I'll need my kite,\" says Edda. And so there you are; and you've not put anything at all, and Tobin has written it down. *Not finished.*", "mf_id_1", 8, { insight = 9, flag = "mf_i_adjourned" }, { flag = "mf_i_thursday", flagText = "to have asked Edda what it said when she left" } } } },

-- Open
{ "mf_ib_1", "Three Days Up", "eastern_road", [[You'd meant that people could go if they liked. You hadn't thought that they'd all like to at once.

There are a hundred and sixty of them. They're all along that road, back to the last bend; there are prams. They've brought chairs. Someone's got a goose. There's a man who's come in his slippers, because he'd only looked out to see what the noise was, and that was yesterday.

And Dao's in front, with the mule. She walks as you'd walk downstairs in your own house in the dark. On the third morning she stops. There's a white stone by the road, up to your knee, and it's worn quite hollow on the top.

"That's it," she says. "I've never been past it."

She puts her hand in the hollow. It fits. She goes past it.

It's about twenty yards on that you feel it bend down.

You've heard about this. It's got a hundred and sixty people to look at, and it does it properly, it does them one by one. It goes along the row as you'd go along a shelf. You can see each of them stop, and stand up straight, and go a bit pink. Nobody's turned round. It gets to the end; and it comes back, and it does them again. You can feel it. It can't make it out. It's got all of them turned over, and it's looking on the underneath; and there's nothing there but the one thing, and it's the same one all the way along.

"What did you put?" Vesh says to the man in slippers, out of the side of her mouth.

"I only thought I'd see how it was," says the man.

And there's Jian. He's stopped on the other side of the stone. He's got a tray of cups.]],
	{ { "Go back over, and take the other end of the tray", "\"It knows me,\" says Jian. You've got hold of your end. You start walking backwards, so he's got to come, or drop it. He shuts his eyes. You feel it lean down, and stop, and look; and it looks for such a long time that the cups have begun to ring. And then it's got out of the way. It's done it so fast that you both fall over the step. \"It said *mind*,\" Jian says. There are tears running down into his ears.", "mf_ib_2", 8, { insight = 6, flag = "mf_i_tray" } },
	{ "Give the mule the silver to carry. It's going back up", "The sect hadn't spent it. That's the queer thing. They'd not liked to. It was all in a cellar, with the notes, ninety-three chests of it; and the Examiner has brought what would go on a cart. It's mostly cups. There's a baby's rattle. On the very top there's a bundle done up in a cloth, and it chinks; and nobody's let the children play with those.", "mf_ib_2", 6, { insight = 7, flag = "mf_i_spoons" } },
	{ "Ask who's thought to bring a blanket", "Everybody has. They've all of them brought two. *It has not enough for thirty-seven,* it had said, and nobody had mentioned it to anyone else, they'd each just gone home and stripped the bed. There's a heap as high as the cart. \"That's three hundred,\" says Wendle. He's counted them twice. \"I suppose that it could do a fort,\" says Tobin.", "mf_ib_2", 6, { insight = 5, flag = "mf_i_blankets" } } } },

{ "mf_ib_2", "I Had Asked", "sealed_throne_gate", [[It's seen you coming. It's had since breakfast.

It's standing out on its front step. You'd thought that it'd be bigger, or else that it'd be smaller. It's about as tall as a tall door, and it's grey with dust, and it's been trying to get the worst of it off with its hand. It's looking down the hill at the whole of Stonegate, with prams.

"I had asked," it says. It's got a very quiet voice. "I did ask. I am sorry. Was it not clear?"

Nobody knows what to say. They've talked of nothing else for three days, and they've all got it ready; and it's gone. There's a hundred and sixty people looking at their feet.

"I have not got the cups," says the Warden.

You can see in, past it. It's a great dark hall, and it's clean, and it's got nothing in it at all. There are thirty-seven pegs along the one wall. There's a scarf on one of them. It might have been red. Somebody's washed it, and gone on washing it.

And you can feel what it's holding. It's got one arm behind it, in at the door, as you'd keep a foot on a dog. It's got it by itself. It's had it all this time, with that one arm; and it's been standing here, trying to be polite to you with the other.

"You will have to go back before it is dark," the Warden says. "I cannot hold it, and see to you. It is not that I would not have liked to." It's looking at the chairs. It can't stop looking at them. "Are those," it says, "to sit on?"]],
	{ { "\"Where would you like them?\"", "It doesn't know. It's never had to think. It takes one from the man in slippers, and it carries it in, and puts it down in the middle of that enormous floor. It steps back. It moves it an inch. \"There?\" says the Warden. By supper there are a hundred and sixty of them, all facing in. There's a lean to that hall that wasn't there this morning. Everybody's got one shoulder against something; and they've not noticed.", "mf_ib_end", 7, { insight = 7, flag = "mf_i_chairs" } },
	{ "Send Edda up first. It's Thursday", "She goes up the steps by herself. She's got the kite. She stops in front of it, and she looks at its head. \"Where's your hat?\" says Edda. \"I did not have one,\" says the Warden. \"I was only drawn with it.\" She's thought of that. She's got it up her jumper. It's got to kneel right down for her to reach; and that's when you see Vesh, and Halden, and about nine others, go quietly by on either side, and put their backs to the door.", "mf_ib_end", 9, { insight = 6, flag = "mf_i_hat" } },
	{ "Say that you'll do the holding, and it can do the seeing to", "\"It is quite heavy,\" it tells you. There are forty of you with your hands on it, by then. There's the cooper, he's got arms like legs. \"I'll say when,\" says the cooper. And it lets go. It does it one finger at a time. It stands there with its arm out, still in that shape. It looks at its hand. \"Would anybody,\" says the Warden, all in a rush, \"like to be shown round?\"", "mf_ib_end", 8, { insight = 8, flag = "mf_i_holding" } } } },

-- Closed
{ "mf_ic_1", "Being Civil", "stonegate_town", [[You've got a stool, and an umbrella. It isn't yours. You've promised the library that you'll give it back, if they should ever call for it.

You sit in the gate. It's a good gate, now. Vesh hung it. It shuts with one finger.

She'd stopped a month. She isn't made for a stool. Halden's got his notes to write up, and Yezi's gone home with her aunt to have a word with some people about a cellar. They all write. So there's you; and there's Wendle and Tobin, turn about, with their collars done up.

And the first lot come in the spring. There are six. You can hear them before you see them. They're singing, and they've got a lamp that must have cost a year's wages, and they're so very pleased with their boots.

"Morning!" says the one in front. "Is this the way up?"

"Yes," you say. "It's shut, though."

"Who says?"

It's got to be you who tells them. That's the job. You'd thought that you'd be keeping people out; and it isn't that, there's a hinge that does that. It's that there's six of them, and they've sold their cow. You've to look each of them in the face, and give them the real reason, all of it, from the beginning. And they're to be let mind.

"There's somebody up there," you tell them, "who's asked not to have callers. I'm sorry. It's been a hard few years for it. It said to say thank you for thinking of it."

You see the smile go. It goes from the back one to the front.

"But we've come *four hundred miles*," she says.]],
	{ { "Let them shout, and then give them their soup", "They do shout. It's a relief, almost. They call you a good many things, and you agree with several. Then it's dark; and Jian's come over the square with the big pan. The one in front eats with her back to you. She's crying into it. \"Is it lonely?\" she says, after a time. You tell her yes. \"Then what's the *matter* with you?\" she says. You haven't got an answer to that, either. You give her some bread.", "mf_ic_end", 4, { insight = 7, flag = "mf_i_soup" } },
	{ "Fetch the notes, and let them read those for themselves", "You've got them in a box under the stool. They pass them along. It takes the whole of the afternoon, and nobody sings. They come to the spoons. The lad on the end's got a grandmother, he tells you, who's just like that. He doesn't say any more. In the morning they've gone, and they've left you the lamp. There's a ticket on it. *For if it ever changes its mind.*", "mf_ic_end", 5, { insight = 9, flag = "mf_i_notes" } },
	{ "Ask them if they'd like to send up a letter", "It had only just come to you. They sit all along the wall, and chew the pencil. It's hard to know how to start. One of them's put *Dear Sir or Madam*, and then rubbed out both. Dao takes them. She's gone six days. And when she's back there's something in the pannier, wrapped in a leaf, and it's a small, neat hand. *I have had six letters,* it says. *I did not know that one could have so many. I have only read the one. I am making them last.*", "mf_ic_end", 8, { insight = 8, flag = "mf_i_letters" } } } },

-- Not finished
{ "mf_id_1", "The Next Valley", "stonegate_outpost", [[It can't come down. You know that much. It's got its hands full.

So you've sent the mule up, with the speaking formation on its back, and a rug over that to keep the rain off. Dao's left it on the white stone. There's a card propped against it. *Please speak here,* it says, in Tobin's capitals. *Any time. There's no hurry.* You've got the other half of it on the table, by the ink. It hums. It's been humming for eleven days.

And there's still a queue.

You'd thought that it'd stop. You'd had everyone in Stonegate, some of them twice. But you go to the door; and it's right round the trough, and it's out at the west gate. You don't know any of them. They've got a different sort of hat.

"We're from over at Marrick," says the woman at the front. "It's about the bridge."

"What about it?"

"Well, that's just what we'd like to know," she says. "There's a bridge. It's a very good one. It doesn't go anywhere. It stops halfway, and it's been swept. My mother told me never to ask." She's holding on to her bag with both hands. "Only we heard that there was somebody who'd look into things."

There's a man behind her with a bell in a barrow, and it's got a sock round the clapper. There's two old brothers who haven't spoken for forty years, and they've each come to find out why. There's a boy with a locked box.

You look at Halden. He's on his fourth bottle of ink. He's got the look of someone who's come down for turnips, and found that the door's been left on the latch.

"It's all the one enquiry, really," says Halden. "Isn't it? If you think about it."]],
	{ { "\"Put them all down. We'll get to everybody\"", "You do mean it, at the time. It's four hundred and six by the end of the week. You've got them on the stairs. There's an awful lot that people have been told not to ask. You'd never have known that there was so much of it; it's been under every floor, like water. You find out about the bridge, though. She writes to tell you. It was for swinging your legs off.", "mf_id_2", 6, { insight = 9, flag = "mf_i_takeall" } },
	{ "Give Wendle a table of his own, and one to Tobin", "\"I couldn't,\" says Wendle. \"I had my report upside down. That was *me*.\" You put the pen in his hand. The boy with the box has got to the front; and you see the two of them look at each other, over that lid. They're about the same age. \"What do you think's in it?\" says Wendle. It turns out to be the right thing to ask. It takes them till Tuesday. It's a whole other box.", "mf_id_2", 7, { insight = 6, flag = "mf_i_wendle" } },
	{ "Take them one at a time, and see each of them right through to the end", "It's slow. It's one a day, and sometimes it's one a week. You had those two brothers for a month. It was a wheelbarrow; and then it wasn't the wheelbarrow, it was who had told their father; and under that it was only that they'd each been waiting to be asked. They went home on the one mule. You've got the wheelbarrow. They couldn't either of them bear to take it.", "mf_id_2", 7, { insight = 7, flag = "mf_i_inorder" } } } },

{ "mf_id_2", "The Last Witness", "stonegate_outpost", [[It's twenty past three in the morning. There's just you, and the stove.

The humming stops.

You'd got so used to it that it wakes you. You lift up your head, there's a page stuck to it, and you look at the thing on the table. You can hear wind. You can hear a mule, a good way off, eating something.

"Is this the right end?" says somebody.

It's ever so quiet. It sounds like a person who's come into a shop when there's no one there.

"Yes," you say. You've knocked over the ink.

"I have read the card," it says. "It said that there was no hurry. I hope that I have not left it too long. I had to wait until it was not pulling. It has been very good tonight. I think that it is asleep." You hear it move, there's a scrape, it's sitting down; and it's on its own front step, it's got to be, with one hand in at the door behind it. "The deer brought it up for me," it says. "They are very good." "I heard that there was a queue," says the Warden.

"There was. You're at the front."

"Oh," it says.

You've got a pen. You've got the back of a page. You ought to have Tobin, for the book, and Halden to take it down; and there's two hundred people who'd never forgive you. You could shout. You'd only have to put your head out of the window.

"What is it that I am to say?" the Warden asks you. "I have not done it before. I have generally been the one who stood by the door." There's a wait. You hear it breathe in. "I ought to say that I did tell people not to come. And then I told them to. It was very wrong. I do not know what they can have thought."]],
	{ { "\"What would you like?\"", "It's so long that you think you've lost it. You look underneath, for the sock. \"I have had that one ready for a great while,\" the Warden says. \"I have had it all in order. And now that you have asked, it has gone, and there is only a small one.\" You wait. \"I would like it to be somebody else's turn to look at the wall,\" it says. \"Not for always. While I had a sit.\" You write that down. It comes to one line.", "mf_id_end", 8, { insight = 9, flag = "mf_i_wants" } },
	{ "Don't ask it anything. Put another log on, so that it can hear", "It hears. \"Is that a fire?\" it says. It doesn't say any more for some time. And then it tells you about the silver, and it tells you about a boy who sang. It tells you what the wall's like, all the way along. It goes on until it's light. You haven't written a word. There's a small sound, when the first cart goes by; and it says, \"I have been talking.\" It says it as you'd say, I've been flying.", "mf_id_end", 7, { insight = 8, flag = "mf_i_log" } },
	{ "Tell it that you'd thought the same. That you'd wanted both", "\"When?\" says the Warden. You tell it. There was a white room; and there'd been a voice, and you'd have given anything for it to go away, and then it had. \"Yes,\" it says. \"Yes. It is that.\" You've each got hold of your own end. You can feel it, right down the line, like two people carrying a table. \"What did you put,\" the Warden says, \"in the end? On the paper?\" You look. \"Not finished,\" you tell it. \"Oh, *good*,\" it says.", "mf_id_end", 7, { insight = 10, flag = "mf_i_both" } } } },

-- The sect
{ "mf_ie_1", "The Ninth Rule", "stonegate_outpost", [[They're ever so nice about it.

You'd thought that they'd be angry. They've sent a carriage. There's a hall with a carpet, there's a fire at each end; and there are nine of them, all in a row, and they've each got a kind word. It's the most thorough piece of work that they've ever seen. It's got an index. They pass it along, from one to another, and it goes out of a door at the end.

"And what will you put?" you say.

"All in good time," says the one with the most collar.

They've got a bit of paper with the ninth rule on it. An enquiry belongs to the hand that holds it. It's in their hand now, he tells you; so that's all quite in order, and you're not to worry. And there's just one thing more.

It's a room at the top of the stairs. It's got a view. There's a desk, and a chair with arms, and a coat on the back of the door. There's sixty-one years of dust, and somebody's drawn a finger through it this morning, to see.

"There hasn't been an Outer Elder for some time," he says. "It wants a person who'd be thorough."

You look out of the window. You can see right down into the yard. The others are there, with the bags. Halden's sitting on his. Vesh is doing something to a strap that doesn't need it. And there's Yezi. She's got her collar off. She's holding it out to the Examiner, over her two hands, like something that she'd found in the road; and the Examiner takes it, and she folds it very small.

None of them's looking up. You think that they must know which window.

"You'd be able to look into *anything*," says the man behind you.]],
	{ { "Sit down. Only to see how it feels", "It's a very good chair. It's been made for somebody just your size. You put your hands on the arms, and there's a worn place, on each of them, that's the size of your hands. You hear the gate go. When you've got up, and you've found the catch on that window, there's nobody down there at all. There's a boy sweeping. \"There,\" says the man, and he shuts it for you. \"There's a draught.\"", "mf_ie_2", -8, { insight = 4, flag = "mf_i_sat" } },
	{ "Ask to see the page about the forty, as it's your enquiry", "\"Of course,\" he says. \"Of course you must.\" It's with the binders. It's with the under-binder. He'll have it sent up. He's got it written down on a slip, he shows you; and it's got a number, and a place to sign, and there's a little brass spike on the desk for it to go on. It's the first thing that you put there. You can see right through to the bottom. It's got room for a great many.", "mf_ie_2", -4, { insight = 6, flag = "mf_i_slip" } },
	{ "Keep one of the notes. Put it in your shoe", "You'd had it out of the case before you knew. It's only the last one. You can feel it, when you walk, under your heel; it's no thicker than a leaf. *I am sorry that it is spoons.* You say that yes, you'd be honoured. You go down to dinner. There's a soup, and it's got a crest on. You look at what you've been given to eat it with, and you find that you aren't hungry.", "mf_ie_2", -3, { insight = 7, flag = "mf_i_shoe" } } } },

{ "mf_ie_2", "For Not Saying", "stonegate_outpost", [[You've had the beard since the spring. Everybody has one, up here. It hooks on over the ears.

You've been thorough. You've looked into the kitchens, and the candles. You've looked into the correct height for a collar, and it's gone up on every wall between here and the sea. It's queer how the day fills. You had been going to get to the mountain. It's on the list. It's always the next one but two.

And it's autumn; and there's a man come up from the gate with a box.

"It's for the Outer Elder," he says. "It was on the old mule round. They've not had one for years."

It's not a big box. It's got a leaf stuck to it. You have him put it on the desk. You wait for him to go.

It's a door knocker.

It's brass. It's in the shape of a hand. It's been polished until there are hardly any fingers. There are four screws with it, twisted up in a bit of paper, so that they shouldn't get lost; and you know the writing before you've got it flat.

*I heard that there had been people asking,* it says. *It was kind of them. I expect that it will bring some more. I have not any silver now, nor the spoons. This is off the front. I do not need it, if they are not to come.*

*Would you please go on not saying.*

It's a nice, quiet room. There's the fire. There's the big book, that the clerk's left open at the place, *autumn*, with a pen lying down the middle. There's ninety-three years of it, on the one side, and all in the same three words. You've only got to do the date.]],
	{ { "Sign for it", "You've got a good clear hand. You blot it. It looks just like all of the others. That's the thing that you'll remember: you go back up the page to see where yours starts, and you can't find it. The clerk comes in for the book. \"Anything, sir or madam?\" he says, to the beard. \"No,\" you hear it say. \"Nothing to report.\"", "mf_ie_end", -10, { insight = 4, flag = "mf_i_signed" } },
	{ "Send it back up, with nothing to say who from", "You do it yourself. You go down in the dark, in your stockings, and you put it on the mail cart. You'd got as far as a pencil. *Dear,* you'd put. You stood there. You had thought of the whole hall of them, looking at you; and you'd crossed it out. So it will get its knocker. It'll have it out of the box, up there, and look in the lid. It'll look on the back. It'll think that it hadn't been enough.", "mf_ie_end", -5, { insight = 7, flag = "mf_i_sentback" } },
	{ "Put it on your own door", "On the inside. You don't know why. You put the four screws in with a paper knife. It's a small cold hand, at about the height of your chest, and it's curled over as if it had got hold of something. You sit and look at it, over the desk. Nobody ever knocks on that side. There was one night when the wind got up, and it did it by itself, twice; and you said \"Come in.\" You said it straight away. You'd stood up.", "mf_ie_end", -4, { insight = 8, flag = "mf_i_knocker" } } } },
}

M.ends = {}
M.join = {}
M.turn = {}
return M
