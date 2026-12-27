-- XianMain8 (v28 part 107): words for XianMains. The five endings of what you wanted (XianMain7), the days after them, the doors that what you paid has shut, and who noticed.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mn_wt_strong = { name = "The Floor", loc = "ninefold_ferry_docks", text = [[It's the ferry. It's a Thursday, in the wet, and it's the seventh rope.

You're there before it's finished going. You'd felt it, up in that room, through your boots. There's the boat, side on, with sixty people in it, and all that brown water coming down; and you walk in as far as your chest, and you put your back to it, and you stop.

That's all that you do. You stop. And so does everything else.

It's what you'd wanted. You'd said so to a fire. You'd be so strong that nobody could ever drop you; and here's a whole river having a go, and it can't. You wait to feel it. You've waited such a time.

And somebody treads on your head.

She's about six. She's got one shoe. She's going along the ropes, and over your shoulder, and down your arm, to where her mother is. She never looks. You wouldn't. You don't look at a floor.

{m}

You're there until it's dark. They all go over you, one after another, with their hens. And you think of that sky. You'd fallen such a long way, and there hadn't been anything there; and you'd been so frightened, for so long, that you'd never once turned it round and looked at the other side. It wasn't that you'd wanted not to fall. You'd wanted there to have been somebody underneath.

{a}

You don't go back up to the room. There's a bridge in the north that only takes one cart. There's a cliff with a school on it. You've got a list. You go about, and you get there, mostly, a bit before; and people say that it's a funny thing, it ought to have come down, they can't think what was holding it up.

There's one tonight. It's a long way off, it's only just started. You can hear it. There's all that air; and somebody's in it, with their arms going, in one boot, who hasn't the least idea where they are.

You look up. You get yourself underneath.]],
	m = { { "wt_paid", "You'd had the nine spoonfuls. You don't feel the cold. You'd like to, for this. You stand there in it, calm as a post, and you think, very carefully, one word at a time, that you're glad; and right down at the bottom there's a thing about as big as a pea, that's sorry, and it's yours." },
		{ "wt_earned", "It's the dullest form there is. It's only standing. You'd done it over a hole, once, all night. You can feel those two planks yet." },
		{ "wt_kept", "You're so tired. You've never minded it less. You'd told a man with a jar that you'd get there like this, and here you are." },
		{ "wt_let", "You'd put it down, on this same river, and it had come after you. It'd undone its fists by then. It only wanted something to hold." },
		{ "wt_own", "There's somebody in there next to you. You can feel a shoulder. It's got its feet well apart, and it's wiggling its toes in the mud." },
		{ "a21_chose_shield", "You'd stood in a gate like this, once, with a column running at you. You'd thought that it was the gate you were looking after." } },
	max = 3,
	x = { "Catch them", "It's not like catching a ball. It's more like being a bed. There's a thump, and you both go down in some nettles. They've got hold of your collar. They're looking at you with eyes like plates. \"I fell through the floor,\" they say. \"Yes,\" you say. \"I know. You're on it.\"" },
	y = { "Put down a mattress, and go and stand where they can see you", "You think that it may be nicer, to have a face to look at. You wave. You can see them see you, right up there, no bigger than a crumb; and their arms stop going. That's all it wanted. They come down the rest of the way quite quietly, with their eyes on you, like somebody coming down a stair." },
	go = { "mf_days", "mf_days" } },

mn_wt_home = { name = "The Kettle", loc = "lanqiao_rebuilt_threshold", text = [[It's behind the chair. You'd taken it for a cupboard.

It isn't grand. It's got a brass cover on a pin, and it smells of toast. They're laughing, down on the steps, they've started on the soup. You put your hat on the chair. You take it off again, and put it on your head, and then you think what you'd look like; and you hold it.

You open the door, and there's the hall.

It's so small. There's a letter on the mat. There's the light, and you put your hand out, without looking; and your hand's got a scar on it that the switch has never seen.

You'd left the kettle on. It's just coming to the boil.

"You were quick," says somebody, from the kitchen.

You can't say anything. You've been up mountains. You've had it out with three houses, and you've had breakfast with a god. You stand on that bit of carpet with your boots on. You get as far as the door; and there's the tea towel, and there's the whole of that face.

"You've caught the sun," it says. And it looks at you properly.

{m}

You tell it all. You'd thought that you wouldn't. You'd met somebody in a hall who never had. It takes until it's light, and there's a good deal of toast; and nobody says that you must have been dreaming. You've got your boots on the table. They've got mud on them that isn't from here. "And who's minding them now?" says that face. "That one on his back?"

{a}

You go to bed in your own bed. You can't sleep. You lie there and you count, and you come to the end of it; and you get up, and go down the hall in your socks, and there's your coat.

It's still there. It's behind the coat. It's got a bit of a draught coming under it, with river in it, and leek soup.

You stand there, in the dark, with one hand on the switch, and the other on the latch.]],
	m = { { "wt_paid", "\"You shouted,\" they tell you. \"Through the wall. I nearly dropped the pot.\" They want to know what you'd been doing, that day. You open your mouth. There'd been a road, you think. There were three people asleep, and you've got the three, but there's no fire. There's only a sort of clean place where it's been." },
		{ "wt_earned", "It's on the window, over the sink. They've not cleaned it. I AM ALL RIGHT, back to front. They've put a bit of tape round it." },
		{ "wt_kept", "\"I had the oddest feeling,\" they say. \"I thought that there was somebody at the keyhole.\" You say yes. You say, you'd straightened my coat." },
		{ "wt_let", "You'd shut the cover on it, once, and gone back to the boat. You'd been quite sure. You'd meant it, too. It had just gone on being true underneath." },
		{ "wt_own", "There's a photograph in your pocket of somebody with a bit of grey, and there's a letter with it, in the same writing as yours. They look at it for a long time. \"You'll want your hair cut before then,\" they say." },
		{ "want_home", "You do the light. On, and off, and on. It makes that click. You'd got the lampshade wrong for years." } },
	max = 3,
	x = { "Prop it open with your boot", "It's only a boot. It does very well. There's a bit of noise comes through, at night, and you've had a duck in the bath. Mu's been to tea. He thinks that the toaster's a marvel. You go over in the mornings, by way of the coats, and you're home by six; and there's a face at each end that puts its head out, and says, \"Oh, it's you.\"" },
	y = { "Hang your coat on it, and go and put the kettle on", "You leave the hook where it is. You'll see it, every time that you go by. You make two cups. And you're standing at the window, waiting for it to draw; and your hand's come up, by itself, so, with the fingers down, and you breathe in. It goes lower down. There's nothing in this world to answer it. You think that you'll do it anyway. On the sill, very slowly, the geranium turns round to look." },
	go = { "mf_days", "mf_days" } },

mn_wt_why = { name = "Would Keep On Asking", loc = "lanqiao_rebuilt_threshold", text = [[There's a pen on the windowsill. You could swear that it wasn't there when you sat down.

There's a page, too. It's got forty-one names on it, and then there's yours; and there's a line ruled under. And below that it's clean.

So that's how it's done. You'd thought that there'd be a machine.

You turn it over, and you turn it back. It's just a list. Somebody had sat here, at a table a good deal like this one, when it was all coming down round their ears, and they'd thought, who'd come? They'd put down whoever came into their head. They hadn't known one thing about you. They'd asked, that's all; and they'd gone on down the list, with nobody answering, until somebody did.

It isn't a reason. You've come the whole way round the world for it, and it's got a hole in it the size of a plum; and you start to laugh. Why me? you'd said to a fire. And there'd been forty-one other people, that same night, with a light on their faces, and a question. And they'd each said, not now. And gone to bed. And they'd been perfectly all right.

{m}

You don't pick up the pen. You look at it.

There'll be a next time. There's bound to be, it's that sort of world. It'll want somebody. And there's a person now, somewhere, having their supper; they've got no idea. You could just write them down. It would take them by the front of the shirt.

You dip it, in the end. You don't put a name. You rule a line, down the side, as straight as you can; and you make another column. You've got to write very small to get it all in at the top.

Would you like to? You can say no. It's a long way down, and here is what I know about it.

{a}

It takes you eleven years to do the bit underneath. You keep on having to go and ask people.]],
	m = { { "wt_paid", "The page is grey, from the top. You'd done that. You'd wanted to see what it said about you; and there was somebody whose name began with an R. You've put a line in for each of them. You leave them blank. You say sorry to every one, and then, since that isn't any use to them, you go and look." },
		{ "wt_earned", "You know those forty-one by heart. You'd read them by your own light, from the back. You wrote to all of them, in the end. Nine wrote back. One of them's a dentist. She'd often wondered." },
		{ "wt_kept", "You've still got them on the back of your map. You never did find out what's under that blot. You've got it up on the wall, in a frame. It's the best thing that anybody's ever not told you." },
		{ "wt_let", "You'd shut that book. You'd said that it didn't matter. You'd been out of the door for as long as it takes to say so, and you'd thought, but who ruled it?" },
		{ "wt_own", "There's a letter on the pile that begins with Dear. It's your writing. It's to the one with the R." },
		{ "rc_honest_unsure", "\"I've got my own reasons,\" you'd told three people, once. \"I'm still sorting them out.\" You'd like them to know that you're getting on with it." } },
	max = 3,
	x = { "Leave the pen where the next one will find it", "You put it back on the sill. You put a new nib in. There's a person who comes up here, years on; they've wet feet, and they sit in the chair, and they get up again. They see the page. They read it all, right down through the small print; and they read who it was that wrote it. \"Why them?\" they say, out loud. You'd have liked that very much." },
	y = { "Go down and ask somebody what they had for breakfast", "It's Mu. He had an egg. He's surprised that you'd want to know. He thinks about it; and he says it wasn't a very good one, he'd let it go on too long, since he was looking at the river. And why was he looking at the river? you say. He's shut his book. He's moved over. \"Well, now,\" says Mu. It's getting dark. You've got your chin on your hands. You could do this for ever." },
	go = { "mf_days", "mf_days" } },

mn_wt_count = { name = "All There", loc = "lanqiao_rebuilt_threshold", text = [[You go for a walk.

It isn't a test. You'd not do that again. It's only that you'd looked out of that window, and there was a hill you'd never been up; and you put your hat on, and you didn't say. You went out by the back.

It's a good hill. It's farther than it looked. There's a bit of a wood, and there's a stream with a plank; and it gets dark, as it will, and you turn round. And you've not got the least idea which way it is.

You sit down on a stone. You're not frightened. You've slept in worse. But it comes and sits by you, that old thing, it's got its cold nose in your hand. It had been there by the fire, that night, when you'd counted them all up. One, two, three. You'd fallen the whole way down the sky, and nobody'd known that you were in it.

Well, you think. They'll be having their soup.

And there's a light.

It's a long way down. It's very small, and it's going along by the river. There's another behind it. There's one on the bridge. They're coming out like stars, there's a whole string, they're all along the bottom of the hill; and you see them stop, and spread out, and start to come up.

You stand up. You can hear them. They've brought saucepans.

{m}

"There were twenty-six bowls," says Mu. He's got to you first. He's no breath left, and he's got odd shoes on. "I'd put out twenty-seven. I always do the bowls. And I thought, well, that's not right." He's got you by the sleeve. "I counted them twice," says Mu.

{a}

You can't speak. They're all round you, with their lamps, they're all telling you off. Someone's put a coat on you. Someone's put another coat on top. And they go down, in a long line, with a good deal of falling over; and at the front there's a voice going along, counting heads, as you do with children, out loud, so as to be sure.

It gets to the end. It stops.

"And me," says the voice. "I always forget me. All there."]],
	m = { { "wt_paid", "They'd come from the river, too. They'd felt it on their wrists: it had gone cold. They'd walked for three days before you'd ever put your hat on. You'd felt them coming. You'd been trying so hard, all the way up that hill, to have it feel like being by yourself." },
		{ "wt_earned", "There's a girl with a knife in her belt who's come up on the ferry. She'd been doing the nets. There was a leaf come down, she says. It was only the one. It was only autumn. She'd thought that she'd just see." },
		{ "wt_kept", "Xian's got no hat. It's soaked to the neck. There's a perfectly good plank over that stream. \"I counted,\" it says." },
		{ "wt_let", "\"You might have said!\" they tell you. You might. You know that you can, you'd worked it out in a bed of nettles. You'd just forgotten, for an afternoon; and it turns out that you're allowed." },
		{ "wt_own", "You've got your old friend by the hand, the one with the scarf. It's looking at the moon. It's an hour late, and nobody's said a thing." },
		{ "mn_a22_1_1", "One of those lamps is on the end of a bit of oak. You know it. You'd sawn it off your own staff, up a mountain, for whoever was next." } },
	max = 3,
	x = { "Tell them that you only went to look at a hill", "\"Which one?\" they say. You point. They all hold up their lamps to see. \"Oh, that one,\" somebody says. \"There's a better one behind.\" And they're off, they're arguing, it turns out that they've every one of them got a hill; and there's a list, by the end of supper, with a pencil on a string. It says where you've gone, and when you think that you'll be back. You're always late. There's a column for that." },
	y = { "Take the count, on the way down", "\"I'll do it,\" you say. You've had the practice. You go along the line, in the dark, and you touch each of them on the shoulder; and you say it, and they say it back. One. Two. Three. You've done it at every fire you ever sat by. You get to the last of them. You put your finger on your own coat; and before you can say anything there are twenty-six people who've said it for you." },
	go = { "mf_days", "mf_days" } },

mn_wt_none = { name = "No Particular Reason", loc = "endless_road", text = [[You look at the ways out of that room, and they're all very good.

You could keep a door. You could be as big as the sky. They've each got such a lot to be said for them; and you stand there, and you wait to be pulled. You've seen it happen to everybody else. And there's that place, a bit to the left. It's got a wind in it.

"Well?" says Mu, when you've come down.

"I think that I'll go for a walk," you say.

"Where to?"

"I don't know," you tell him; and he looks at you, over the top of his glasses. And he goes and gets you some bread.

{m}

And that's all it was. There isn't any more to it. You'd told a fire, once, that you'd let it know; and you go by that place again, in the spring. There's a black ring in the grass. You sit down there. You've got plenty of time.

You've met everybody in the world, very nearly. You've met the ones who got it, whatever it was. They'd go quiet, after. They'd look round, as if they'd come into a room for something. And they'd say to you, what did you want, then? In the end? And you'd say that you'd never found out. They were so sorry for you. And you'd been up since five, since there was a heron.

{a}

"I have been thinking," says Xian. It's come along. You'd never asked it to; it was only that when you looked, it had its boots on. "I asked you eleven questions, in that white room. I wrote down what you said. It was my whole work, to find out what people wanted, and then I would know which way they would go." It pokes the ash. "I never once knew which way you would go."

"Was it annoying?" you say.

"It was the only part that I looked forward to," says Xian.

There's a road, just there. It goes round behind a hill. There's nobody on it.

"What is there?" says Xian.

You get up. You've got crumbs on you.]],
	m = { { "wt_paid", "You've got somebody's want in there. TO SEE THE SEA. It's been a good one. You'd taken it there, the first summer, in a yellow dress that you'd got off a stall; you'd held it up by the shoulders and let it have a look. It went out like a lamp. You had chips. And the wind came back in." },
		{ "wt_earned", "You've still got nothing in your hands. There was a woman who'd put hers in the stove, to be like that. You'd seen her on the ferry. She was going the other way. She waved with both." },
		{ "wt_kept", "\"What do you use it for?\" somebody'd asked you, about that gap. You've thought of a good many answers, since. It whistles, in a high wind. It's very good for getting other people's troubles into." },
		{ "wt_let", "You'd like a second helping. You'd like it to stop raining. You'd like to know what that bird is. You've got through nine or ten thousand of them, and there wasn't a single one that needed a trumpet." },
		{ "wt_own", "You'd sat in the chair that was yours, and there'd been no one in it. It was comfortable. You think that you may have been sitting in it ever since." },
		{ "want_none", "\"I'll let you know,\" you say to the ring in the grass. You pat it. It's quite cold. It doesn't seem to have been waiting up." } },
	max = 3,
	x = { "\"Let's see\"", "You go round the hill. There's a gate, and it's tied up with string; and there's another hill. There's a man with a ladder who wants somebody to hold the bottom of it. There's a village with a goose in charge. Nobody's ever heard of you. \"And what brings you here?\" they say. You and Xian have a look at each other. \"Nothing,\" you tell them. It's such a lovely word. They're already moving up." },
	y = { "Stop here a bit", "\"I've not finished sitting,\" you say. So Xian gets the fire going, in the same black ring. It gets dark. There's a noise in the wood that's either an owl or a gate. You're warm all down the one side. You could go on tomorrow; you could go back. You think about it, and there's no hurry in it anywhere. \"This is what I would have written down,\" says Xian. \"If you had said it.\"" },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the forks' (M.after in XianFork2)
M.first = {
	mn_wt_strong = { [[There's a crack in the kitchen ceiling. You were looking at it for a good while before you noticed that you'd got your hand up.

It's holding. You had your tea with the other one.]],
		[[You fell off the step. It was the frost.

You lay there on your back, and had a look at the sky. It's a long way up. You didn't mind it at all.]],
		[["I should like to try something," says Xian. It's got up on the table. It's got its back to you, and its eyes tight shut, and its arms out. "I dropped you," it says. "I never said. I had the lever. I have thought about it every day." You put your cup down. "I believe that one is meant to lean," says Xian, and it leans. It's no weight at all. "Oh," it says, from about the level of your chin. "*That* is what it is for."]] },
	mn_wt_home = { [[You went to the shop, and you bowed to the man. You'd got your fist in your palm and everything.

He bowed back. He's asked if you do classes.]],
		[[There's leek soup on the stove. You didn't make it. There's a note. It says, *there was some over.*

It's had a duck stood on it.]],
		[[There's somebody in the hall. It's got its hat in its hands. It's looking at the switch.

"May I?" says Xian. It turns it on. It turns it off. "You did this in your sleep," it says. "On the road. Your finger went up and down. I had it in my notes for a year, and I could not think what it was." It turns it on again. It looks up at the lampshade for a long time. "It is a very nice hall," says Xian. "I am sorry that I took you out of it. I did not see the coat."]] },
	mn_wt_why = { [[Somebody asked you a question this morning. They wanted to know if this was the way to the mill.

You were there for two hours. You both know a great deal more about mills.]],
		[[There's a letter from the dentist. She says that she's got a Thursday free, in March. She says, what should she bring?

You put, *boots*.]],
		[["I have one," says Xian. It's put its hand up. "I never ask. I was always the one with the list." You tell it to go on. It's gone quite pale. It's got eleven sheets of them, you can see that, it's had them in its coat; and it goes through the lot, and it puts them away. "What is it like?" says Xian. "Being you?" You think about that. You draw up a chair. "How long have you got?" you say.]] },
	mn_wt_count = { [[You were late to breakfast. You'd only been looking at a snail.

There were four people on the step with their coats on.]],
		[[You put the bowls out. You did it without counting, and you'd got it right.

There was one over, when you looked. You left it there. There generally is somebody.]],
		[[It's gone ten, and Xian isn't in.

You've got the lamp lit before you know it. You've got two coats. You're half way down the lane, and there it is, on the wall, with its chin on its knees. "I wished to see how long it would be," says Xian. It's ashamed of itself. It won't look at you. "It was six minutes," it says. You give it the coat. You sit up on the wall next to it, till it's stopped shaking. "One," you say. "Two."]] },
	mn_wt_none = { [[You got up. There wasn't any reason to.

It was a very good morning. You'd have been sorry to miss it.]],
		[[A man came by selling purposes. He'd got a case of them.

You bought the case. It's just right for eggs.]],
		[["I have wanted something," says Xian. "I think. It was about four o'clock." It's sat you down for it. It's got its hands folded. "It was not to do with the work. It was not useful. I was looking at the pond, and it was simply there." It's in a dreadful state. "What was it?" you say. Xian looks at the floor. "I wanted to put my feet in," it says. You're up already. You've got its boots by the heels.]] },
}

local function carried(w) return function(G) return G.flags["want_" .. w] == true and (G.flags.wt_carry == true or G.flags.wt_own == true) end end
M.add = {
	{ "a33_decision", { "Go down to the river. Something's about to fall", "You've felt it through your boots. You take the stairs four at a time.", "mn_wt_strong", 6, { insight = 10 }, { can = carried("strong") } }, false },
	{ "a33_decision", { "There's a door behind the chair", "You'd taken it for a cupboard. It's got a draught, and the draught's got toast in it.", "mn_wt_home", 4, { insight = 10 }, { can = carried("home") } }, false },
	{ "a33_decision", { "Look at the pen on the windowsill", "It wasn't there before. There's a page with it, and it's got your name on.", "mn_wt_why", 5, { insight = 10 }, { can = carried("why") } }, false },
	{ "a33_decision", { "Go up a hill that you've never been up, and see", "You put your hat on. You go out by the back.", "mn_wt_count", 4, { insight = 10 }, { can = carried("count") } }, false },
	{ "a33_decision", { "None of them. Go for a walk", "You wait a moment longer, to be fair to them. And then you go down and look for your boots.", "mn_wt_none", 4, { insight = 10 }, { can = carried("none") } }, false },
}

-- what you paid with, you haven't got any more: { chapter, the way that's shut, what you wanted + what you did, why }
M.shut = {
	{ "a25_descend", "a25_carry_grief", "want_strong+wt_paid", "You'd have to be able to be sorry. That went on a spoon, on the river" },
	{ "a33_decision", "a33_end_tend", "want_home+wt_paid", "You gave away the day by the fire. You can't think why you'd stay" },
	{ "a25_descend", "a25_shan_transcribe", "want_why+wt_paid", "You've seen what you do to other people's pages" },
	{ "a33_decision", "a33_end_ascend", "want_count+wt_paid", "There are forty-one people on the end of your wrist" },
	{ "a32_seam", "a32_search", "want_none+wt_paid", "The place where you used to not know has got somebody else's want in it" },
}

M.late = {
	{ "road_town_arrive", "want_strong", "So there you are, in the middle of the square", "You pick them up. You don't need to, there's a barrow. You see how many you can do. It's something that you've started doing." },
	{ "road_town_arrive", "want_home", "So there you are, in the middle of the square", "Somebody's making toast. You've stopped dead in the road. It isn't the same. It's nothing like it." },
	{ "road_town_arrive", "want_why", "So there you are, in the middle of the square", "The man on the gate had asked your business. He'd asked the other three as well. You'd like to know why he'd asked you first." },
	{ "road_town_arrive", "want_count", "So there you are, in the middle of the square", "One's gone, and two's gone, and Yezi's looking at a hat. You've counted before you knew that you were going to." },
	{ "road_town_arrive", "want_none", "So there you are, in the middle of the square", "They knew just where they were going, both of them. You saw it take them by the front of the coat. You stand there, and you see if there's anything that takes hold of yours." },
	{ "a22_exit", "want_strong+wt_paid", "You start down.", "\"Aren't you cold?\" says Dawei. You've got your coat open. It's blowing hard enough to take your hat, and you look at your hands, and they're blue. \"No,\" you say. They do up your buttons for you. You see them look at Wei Lan." },
	{ "a22_exit", "want_strong+wt_earned", "You start down.", "The wind's got hold of Wei Lan. It's got her right up on her toes. You're next to her, with your feet apart, only standing; and she comes up against your shoulder, and she stops there. \"Thank you, dear,\" she says. \"It's like having a wall.\"" },
	{ "a22_exit", "want_home+wt_paid", "You start down.", "\"What was the first of them like?\" says Dawei. \"The first fire. There's always the one that you remember.\" You open your mouth to tell them. You've got the second. You've got every one of them after that. You look for it all the way down to the snow." },
	{ "a22_exit", "want_home+wt_earned", "You start down.", "You breathe out, and it hangs there; and it's got a bit of writing in it. You'd not done that. It's back to front. *AND WRAP UP,* it says. It's gone before anybody else sees." },
	{ "a22_exit", "want_why+wt_paid", "You start down.", "There are names on some of the stones. They've been scratched on, for people who didn't get this far. You read them. You don't touch them. You've put your hands right up inside your sleeves." },
	{ "a22_exit", "want_why+wt_earned", "You start down.", "You've put on forty-one more. They're only little ones. It's taken you most of an hour. \"Who are they?\" says Dawei. \"I don't know,\" you say. \"I know what they're called.\"" },
	{ "a22_exit", "want_count+wt_paid", "You start down.", "You've gone off behind a rock, just to look at it by yourself. And there's somebody with toothache. There's somebody who's burned the porridge, and they're all of them wondering why your feet are cold. You come out again. It's a very big view, and there are forty-two people in it." },
	{ "a22_exit", "want_count+wt_earned", "You start down.", "There'll be snow on the river, by now. There's an ash tree there, by the landing. You give it a bit of a push, in your mind, as you'd wave. You couldn't say how you know, but it's got a robin on it." },
	{ "a22_exit", "want_none+wt_paid", "You start down.", "\"Is it the sea?\" you say. You've said it before you know. You're leaning right out. You can't have said it in your own voice, since they've both turned to look at you; and it goes through you, a bit to the left, how much you'd wanted it to be. You don't even like boats." },
	{ "a22_exit", "want_none+wt_earned", "You start down.", "\"What is it that you're after, dear?\" says Wei Lan. \"I've been meaning to ask. I like to know what I'm walking behind.\" You show her your hands. She looks into them for a good while. \"Well,\" she says, \"it's a change.\"" },
	{ "a33_decision", "wt_done", "You can only do the one.", "You'd had something ready to say, here. You'd been saving it, since a fire on a road, when you'd had other people's boots on. You feel for it. There's only the place, and it's warm, as if something had just got up." },
	{ "a33_decision", "wt_carry", "You can only do the one.", "And there's the other thing. You said it to a fire, once, when there was nobody up. It's come all this way with you, and it's never asked for anything. It's got its hand up now." },
	{ "a33_decision", "wt_own", "You can only do the one.", "And there's the other thing. You said it to a fire, once, when there was nobody up. You didn't buy it, and you didn't put it down. It isn't asking you. It's only standing there, with its coat on, waiting to see if you're ready." },
}

M.join = {}
M.turn = {}
return M
