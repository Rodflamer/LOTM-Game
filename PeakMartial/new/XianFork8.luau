-- XianFork8 (v28 part 98): the four last chapters of the road away in the night, the days after them, the ways in, and what you did before coming round again. The road itself is in XianFork7.
local M = {}
M.arc = {}
M.ch = {}

M.ends = {
mf_sw_end = { name = "The Good Ship Bath", loc = "ninefold_ferry_docks", text = [[She's been round the world three times. Geng was right. It does go round.

She's not the same ship. There've been so many new planks put in that there's an argument about it, every winter, down in the galley. But they've always taken out the old wool, and pushed it back in; so it's the same in the cracks, where it matters. You can lie in your bunk with your ear to it. Mind your head, she says. Budge up. There's somebody not had any pudding.

They look out for you, on the little islands. There's a stick put up, and a rag. You'll be a day out, and you'll smell bread. You've got their letters in a bucket. You've brought a schoolmistress, and a cow; you're to take off a young man who can't stand his brother, and put him down again next door.

{m}

You did think that you'd be found. You used to look behind you. There was a grey ship, once, with guns on it, in a fog, a very long way from anywhere. They'd lost their charts. They'd been out of water for a week. You towed them home. There was a good bit of the way when nobody said much; and there was one of their boys who'd asked if he could have a go at the bell.

Nin's got the wheel. She's forty-four. She doesn't count them any more, going up the plank. She only looks to see that there's a place left.

{a}

It's getting on for dark. You're in your chair, by the plum tree; there's a tub, and it does quite well. There's a bit of a wind.

There's a boat. It's not much of one. It's got somebody in it, rowing, with their back to you, all wrong. They're going round and round. You couldn't say what they were running from. They've got a cat in a basket.

They look over their shoulder, and see the side of the ship going up and up, and two thousand handkerchiefs, with the last of the sun in them.]],
	m = { { "mf_s_corrin", "Corrin Ash did the log. He'd got a beautiful hand for it. He'd never tell you what he put. You looked, after he'd gone; it was forty years of it, every day, in ink. All here, it says. All here. All here." },
		{ "mf_s_stayed", "They built a lighthouse, on that beach. You heard about it from a herring-boat. There's nothing there to run into. It was one man, by himself, with a barrow. It's lit at six, and it's got a sort of a cough in it. You go by there every year and give him three on the bell." },
		{ "mf_s_shoved", "You go by that beach, each time round, and somebody'll always go up to the front to look. You've never seen a lantern. You put a boat down, all the same, and wait an hour. There's a doughnut left, on a stone." },
		{ "mf_s_isles", "It's thirty-one islands, on your round. Thirty-one, you said, when they'd told you; and you'd had to go and sit down. She'd had thirty-one of the other sort." },
		{ "mf_s_waved", "The woman with the knees never did set foot on land again. She'd tried it, once, at a harbour. She'd said that it was very hard, and that it kept still at you." },
		{ "mf_s_pip", "It's all over that one island, now. They're good plums. There's a board that's been nailed up, and it says, Help yourselves; and there've been eleven different people who've been over it in fresh paint." },
		{ "mf_s_mabbs", "Mrs Mabbs ran the galley. She'd a poker, and she never hit a soul with it. She used to point it at people, and say, \"You. Sit.\" There's a whole generation can't see a poker without getting hungry." } },
	max = 3,
	x = { "Put down the ladder", "\"I'm not stopping,\" they call up. \"I've only got the one cat.\" It's Nin who leans over. She's got her elbows on the rail. \"There's a hook,\" she says. You watch them look at the ladder. It takes a bit of time. It always does. You've got the kettle on." },
	y = { "Go down and get them yourself", "You're told that you're not to, with your knees. You go down it like a sack. You put your hand out across a yard of black water; and there's a cold wet one gets hold of it, and doesn't seem to know what comes after that. \"You step,\" you tell them. \"That's all there is. I'll mind the cat.\"" },
	go = { "mf_days", "mf_days" } },

mf_sh_end = { name = "A Light at the Back", loc = "riverbend_town", text = [[You never saw a single one of them again. You'd like to be able to say that you had.

You were the Cawleys' cousin. And then there wasn't a Mr Cawley, or a Mrs; there was their girl, and then hers. You were there for the measles. You've put up the same shelf four times. You forgot, for whole weeks, that you'd ever been anybody else. You'd be out at the back, with the pegs in your mouth, and a big dark shape would go across you, like a bird's shadow; and it'd be a river that you'd once turned over with your hands.

They stopped coming. It was one year in three, and then it was only a letter. You think that they'd got mixed up. You'd ask any man on that coast if he was a real one, and he'd scratch his head, and say that there'd been a cousin.

{m}

You lit it, every night. It was thirty-eight years. There's a ring burnt in the sill. You never knew if it was any use. You'd look at it, and it was just a candle, looking at a wall.

{a}

And tonight the dog's got out.

It's gone up behind the house, on the hill. You never go up there. You've got your slippers on. It's a steep little path, and it's nearly dark, and you're puffing; you've got him by the collar, and you turn round, so as to have a sit down.

You'd never seen the backs of them before.

You'd only ever seen the fronts. They're all dark, at the front. It's just a road. But you're up behind it; and you can see all of the coast, right the way up, till it goes round into the night. And it's six o'clock.

There's one. There's the next to it. They're so small. There's another coming on, and there's a whole street, one after the other, as though there were somebody walking along inside with a match. It goes on, and it goes on. It goes on past where you could possibly have thought.

The dog's looking at you. You've made some sort of a noise.]],
	m = { { "mf_s_light", "She'd only told eleven people, by that gate, the night you all went off. You've wondered, since, how many they'd told. You'd thought that it'd die out by the Sunday." },
		{ "mf_s_think", "\"You'll have to think that they are.\" You'd said that to a child in the dark. You'd made it sound as if you knew how. You've done it yourself, every night since; it's like holding up a wall, and never being told if there's anybody under it." },
		{ "mf_s_niece", "Nin went off to teach, at nineteen. She went four villages along. She'd kept that last stone, and she put it in your hand on the step. \"You're one,\" she said. She was never any good at it, she'd told you, when it was only one." },
		{ "mf_s_lit", "That man with the pencil came back. He'd got no board. He stood in the lane. He'd wanted to know what you put them in, was it a saucer?" },
		{ "mf_s_chair", "He was a good neighbour, that one from the horses. He did everyone's hedges. He'd lost his paper, he used to say, with all the names on; it was in the pond, with a brick on it, he'd lost it very carefully." },
		{ "mf_s_dark", "It was late, that one time. It was ten past. It's bothered you for years. You've heard that there was a woman, three streets off, who couldn't see yours but had always thought she'd know; and she'd lit hers again, at ten past, for whoever it was." },
		{ "mf_s_thread", "There's your yard of wool. It's in the pocket of the good coat. You've had it out, on bad days. You'd used to think that it'd say where they were, and it's only ever said, Wrap up." } },
	max = 3,
	x = { "Count them", "You can't do it. You get to six hundred, and they run. And there's somebody a bit further along the hill. She's an old woman, sitting on a stile, with her chin on her fists; she's got no coat on, she must have come out in a hurry. Her lips are moving. \"Two thousand and fifty-nine,\" she says, quite crossly, to nobody. And she looks round." },
	y = { "Run back down. Yours isn't lit", "You go down it on your slippers, and partly on your back. You're through the scullery. You can't find the matches, and they're in your hand. It catches. It's such a poor little thing! You put it up on the sill, in the ring; and you sit there, blowing like a horse, and you think of it from the hill. That's one. That's the next." },
	go = { "mf_days", "mf_days" } },

mf_st_end = { name = "At the Pace of the Slowest", loc = "high_pass_road", text = [[It's you in front, these days.

They were very nice about it. There was a bit of a cough, one spring, and somebody'd put the broom by your bed. You do a stride, and you have a rest. There are nineteen thousand people behind you. You can hear them, back round the bend, having their tea.

There's no hurry. That's what you hadn't known, all those years. You'd been everywhere at a run. You'd never once seen a snail finish.

They've put you on the maps. It's a dotted line, with a question mark. There are towns that've been shifted over, to be nearer. There are two kings who'd got an army each, all drawn up, on either side of a road; and you'd come round the corner in between, with your broom. It took nine days to go by. You can't have a battle with washing in it. By the end of the week they were holding each other's horses.

{m}

It comes round again. It's a different road, every time, and you don't choose it, you only go where it's flat; and there's a morning, in the autumn, when it looks as if you knew that tree.

It's a hill. There's a stream at the bottom, that's nobody's. There's a gap, with a stone gone, for a goat.

{a}

You all stop. You'd not told them to.

It's fifty years. It ought to be a heap. It's a long roof, with every tile on it, and it's got a light in all of the windows. You can see right in. There's the beds pulled about. There's a row of hats, on sticks, and somebody's been along and put them straight.

There's a smell of beans.

There's a notice on the gate, in a careful hand, gone brown, under glass. They've just stepped out, it says. Please don't touch the pan.

You're leaning on your broom. It's ten to six.]],
	m = { { "mf_s_log", "He'd said that any slower and he'd be with you. You'd heard that he'd gone back. He'd told someone that he had something on the stove. He'd done it for thirty-one years; and he'd showed a girl from the village how to trim the wicks." },
		{ "mf_s_doughnut", "There's a clean stone by the gate. There's a doughnut on it. It's this morning's." },
		{ "mf_s_tree", "You've still got that scarf that he'd put on the branch. You'd never said a word to him. You'd stayed a tree. You find that you've been carrying on with that conversation ever since, out loud, over the sweeping; and he's got to be very good company." },
		{ "mf_s_pursuit", "The officer's still in pursuit. She's written in every quarter, for fifty years. They stopped answering in the ninth. She's got the bakery. \"One of these days,\" she says to you, \"I'll have you\"; and she gives you the end of the loaf." },
		{ "mf_s_horses", "You've still got the horses. It's their great-grandchildren. They're no good for anything else; they can't be got to go in front of a person." },
		{ "mf_s_stopped", "There's a hedge, up on the salt road, where you'd all sat down for eleven days. It's got primroses in it. You go by at a whisper. There's always somebody's left him a broom." },
		{ "mf_s_broom", "It's had nine new heads, that broom, and four handles. It's the same broom. He'd given it you, and he'd waved you on with his whole arm. You can feel it, still, in the small of your back." },
		{ "mf_s_cover", "\"You run, and I cover you,\" you'd told them once. You'd meant it, too. You think of that, sometimes, going along at the front of nineteen thousand people, at about the speed of moss. You never did run. You've never been so well covered." } },
	max = 3,
	x = { "Go up, and see if they're done", "It's a hundred and four steps. You have a rest on every one. You've got nineteen thousand people behind you, going up at your pace, and not one of them says a word. You get the lid off. You try one. \"Another five minutes,\" you say; and there's a sort of a sigh that goes down the hill, and right along the road, as far as the bend." },
	y = { "Sweep the bottom step, and go by", "You do the corners. You put it all to one side, nicely. They're looking up at it, as they go past, with the light on their faces. \"Who lives there?\" says a small boy. You think about it. \"We do,\" you say. \"We've just stepped out.\" There's the bell. It's a bit quick. There's a sort of a bleat, after the fourth." },
	go = { "mf_days", "mf_days" } },

mf_sl_end = { name = "The Green Door", loc = "high_pass_road", text = [[It was a very good place. You were quite right about it.

You've got a stream. You've got a field, that gets the sun. You've grown so many beans that you've had to dig them back in. You're as strong as you ever were. There's not a thing up here that could hurt you. You've done it so well; and there's nobody that you could show it to but a goat, and it isn't yours. It only comes by.

You keep the door open. You said that you would. The snow comes in, as far as the table, and you sweep it out.

There's the boot. It's on the step, just where it was put. You've oiled it, every autumn. It's got no smaller, and you'd thought that it might; you'd thought, he'll have grown.

{m}

You went back, the first spring. You did go. It was just rock, and water coming down. You went every year, till you'd got too stiff to. You used to stand at the bottom, and shout up. You'd shout out the numbers. You'd found out that you could remember all of it, who'd come next to whom, going over a stream, with a hand on each other's coat. Three hundred and seven. Three hundred and eight. You never could do the last. You'd get to it, and you'd have to stop there. It was you.

{a}

Xian comes. It never says when. It sits on the step, next to the boot, and it tells you what day it is. It won't come in.

"There is a thing," says Xian, tonight. It's got frost on its hat. It's looking up at the pass, where it's all gone blue. "I did not like to say. I may have it wrong. I came by it on the way."

It stops.

"They are very slow," says Xian. "I do not think that you ought to count on it before the summer. They have got a bath."

You've stood up. You've knocked the plates over.

It's a long way off. It's no more than a sort of a thickness in the wind. It's got a part in it for a good many people; and it goes up, at the end, and then it waits for whoever's behind.]],
	m = { { "mf_s_blister", "\"I'll be right behind,\" he'd said. You'd known it wasn't so. He'd known that you did. He'd had his head bent down over his laces, so that you'd not have to see him being nice about it." },
		{ "mf_s_oneback", "You'd carried him as far as the last hut, the boy. He'd got down, there. He'd said that he could see you'd go quicker. You'd felt how light your back was, going down the other side; it's never stopped feeling light. You put a sack on it, some days, to be able to stand up." },
		{ "mf_s_point", "You'd seen it, from the top. You'd seen your own road getting narrower, all the way up to your feet. It's a hard thing, to have been told, and to have gone down the other side." },
		{ "mf_s_goback", "\"In the spring,\" you'd both said. It's up on the wall, in charcoal, next to where you count the plates. It's been gone over so many times that it's cut into the wood." },
		{ "mf_s_song", "You've worked out the whole of that song. You do the one part, and you leave a gap for the next. You've got so you can nearly hear them. It takes you twenty minutes, to sing it, and most of it's gaps." },
		{ "mf_s_again", "\"I'd do it again,\" you'd said, on that step. You'd gone on saying it, for about nine years. You used to say it to the goat." },
		{ "mf_s_green", "You'd told a little boy that it was green. You'd only said it to keep him walking. You've painted it fresh every spring, in case he should ask." } },
	max = 3,
	x = { "Put some beans on", "You'll want a bigger pan. You'll want, what, two thousand plates. You've got four. You're running in and out, and you've got a chair in each hand, and you can't think where you were going with them. Xian's looking in at you, from the step. It looks at its feet, and it wipes them, one, and then the other. \"I could carry something,\" says Xian. It comes in." },
	y = { "Go up and meet them", "You get as far as the first bend, and you're running. And you stop. You stand there, in the road, with your heart going. You make yourself do it. You put one foot down, and you wait; you put down the other. It's what somebody'd do with a hip. You've got a boot under your arm. It's the longest way that you ever went, and you don't get there one minute sooner than they do." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards belong to the same house as the grey coat's (M.after in XianFork2): these are the days for these four
M.first = {
	mf_sw_end = { [[It doesn't keep still, and then it does. You've been put ashore for your health.

You've got a room over a chandler's. You walk about it with your feet apart. You've been down to the harbour twice already; there's a crowd on the quay, with their bags, and they all look at you as if you'd know when it's in.]],
		[[You've been told to rest, so you've been resting. It takes it out of you.

There's a bucket come, with your name on. It's got letters in it. It's got a plum, in a sock. "You're not missing anything," Nin's put. "We've had a wedding, and it sank, but only the cake."]],
		[[You wake up, and there's nothing breathing. You put your hand on the wall, and it's a wall.

"There was a road along the top of that cliff," says Xian. It's got a rope tied round its middle, in case. "There were some houses. They were quite good doors, and they have shut. I expect that we shall get washed up on them, another time." It looks at the floor. "I do not trust this," it says. "It is not going anywhere."]] },
	mf_sh_end = { [[You've had a visitor. She stopped till two in the morning. You'd neither of you much to say.

She's gone home. It's only four villages. There are some people out at the front, though, in the road; and it's funny, they've gone and come to the front, as if it were just a house.]],
		[[You go and buy candles. The man gives you a dozen, and he won't look at you, and he won't take the money.

"It's for the cat," you say.

"They do get through them," says the man. He's got a bit of grey wool, sticking out of his top pocket. He pushes it in with his thumb.]],
		[[You dream that you're going from house to house, in the dark, and that you're expected.

"I had a yard of it too, you know," says Xian. "Nobody asked where I had been put. I was at the vicarage. I was somebody's uncle." It's quiet. "You might have built that boat. You might have kept on walking. Those ones have shut; I looked, from the hill. They were the only windows that were dark. I should leave them a light, for the next time round."]] },
	mf_st_end = { [[They've gone on ahead. It's only as far as the ford. You said that you'd do the step.

You've got your broom, and a flask. It's strange to be behind. You can see where they've been; there's the fire, banked, with a turf on top. There are some other people coming along the road, looking at the ground, as if they'd dropped something.]],
		[[You've come about a mile. It's been a very good day.

You've seen a beetle. You've been passed by three lots of travellers, and a snail that you know. The officer's come back to see if you're all right. "I've got my eye on you," she says. She's brought you a cushion.]],
		[[You dream that you're running, and there's nobody there, and you're glad to wake up.

"You did, once," says Xian. It's walking beside the bed. It's got into the way of it. "It was another road, and it was over a pass. I should not go and look. And there was a boat." It does a step, and has a rest. "They are shut. One cannot go down every road at the pace of the slowest. It would take several lives. I have looked into it, and I believe that is the idea."]] },
	mf_sl_end = { [[There are people in your house. There's one asleep in the sink.

You've been round them all, in the night, with a lamp. You did it with your shoes in your hand. You only touched them on the shoulder. You've got to go and stand outside every so often, and hold on to something; and there's somebody out there already, on the road, asking if there's room.]],
		[[There's a man come and sat on the step. He'll be forty. He's got a bad heel. He's got one boot.

He looks at the other. He puts it on. He does it up, and he stamps, twice. "It's a bit small," he says. You can't say anything. "I said I'd catch you up," says the man. "I had to do my lace."]],
		[[You dream that you're first. You wake up shouting, and there are eleven people who tell you to budge up.

"I am in here now," says Xian. It's got its feet on your legs. They're like ice. "I should like to stay in. There were three other ways to go, from that cliff, and you were not alone on any of them. They have shut." It pulls up the blanket. "I would try one of those. When we are next born. I will remind you. I will be quite rude."]] },
}

M.add = {
	{ "a21_crossroads", { "Go down now, and get everybody up, and be gone by the morning", "You've been going through it as if you'd got to choose what to lose. It's only a house. You say it out loud, to see, and the bench doesn't seem to mind. It's three days till he moves, and it's one night to the river; and there's nobody'd think of it, because nobody'd ever leave. \"Burr,\" you say. \"How quiet can a goat be?\"", "mf_sa_1", 5, { insight = 3, flag = "mf_night" } } },
	{ "a21_parley_dawei", { "\"Give me tonight. And don't look at the back of the hill\"", "\"I shall have a cold,\" says Corrin Ash, after a bit. \"I'll be in bed with it. I expect that I'd have the blind down.\" He's got up. He's looking for his hat, and it's on his head. \"I'd have to come after you, you know. In the end.\" \"How fast?\" says Dawei. They're looking at each other. \"I've never been a very good walker,\" says Corrin Ash.", "mf_sa_1", 6, { insight = 3, flag = "mf_night" } } },
}

M.late = {
	{ "mf_sa_2", "mn_a20_4_2", "It hums, when you put your finger on it.", "It knows you. You'd held it up, once, in the dark, like washing, for a child and somebody else to go under. You'd thought that you were only getting it out of the way. It gives a bit, in your hand. It's just how somebody shifts over in bed." },
	{ "mf_sa_3", "mn_a20_3_2", "You do your walking by night.", "\"I never lost one that had a wall,\" Burr told you, when you'd asked her about the stones. She hasn't got one now. So she goes round, all night long, up one side of you and down the other, with a stick; you see her go by every quarter of an hour. \"I'm it,\" says Burr." },
	{ "mf_sa_4", "a21_kettle_ask", "You don't say anything. You're a tree.", "\"I was asked something, a while ago,\" he says to the boot. \"It was dark. Somebody wanted to know if I wanted to be there. I'd said no, and I went on standing there. I thought it over for three days.\" He's threading the needle. He's got to have several goes. \"I do want to be here,\" says Corrin Ash. \"It's a funny place to have found it.\"" },
	{ "mf_sa_5", "mn_a20_3_3", "You never asked any of them.", "You'd put up forty feet of wall, one time, all by yourself, before supper; and they'd had it down in the night, and done it over. \"It was straighter, yours,\" says Burr. \"But it was only yours.\" She's looking at the lanterns. \"This one's all over the place,\" she says. She sounds very pleased." },
	{ "mf_sa_6", "mn_a20_4_3", "Nin's got her slate. She isn't writing on it.", "\"I'm over here,\" you'd said, once, to a whole hill, with your arms held out. You'd told it to look at you instead. You'd thought that nothing could ever look at you as hard as that did. It hadn't got eyes, though. It hadn't got its boots on the wrong feet." },
}

M.join = {}
M.turn = {}
return M
