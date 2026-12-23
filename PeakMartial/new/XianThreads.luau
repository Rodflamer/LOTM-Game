-- XianThreads (v28 part 75): the threads that run through a life. Story only: nothing here draws anything.
--   1. KEEPSAKES: small things people gave you, or that you picked up. They come along, they turn up again, and the last chapter remembers them
--   2. NIGHTS: between two places there's a fire, and the three who walk with you. They talk about what you really did. Who you sit by is remembered
--   3. DAILY LIFE: what you do in the tabs (work, a house, a pet, a sword, pills, a sect, a new realm) is part of the book, told now and then on the road
-- Saved in G.flags: nt_<key>, nt_<key>_<choice>, ntAt, ntN, thread, thN, thAt, thSaid, thLife.
local RS = game:GetService("ReplicatedStorage")
local T = {}
local NL = "\n\n"
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
-- "v:chapter you were in", "c:chapter|part of the choice you took", "f:flag", "good", "bad"; a leading "!" turns it round
function T.holds(G, cond)
	if not cond then return true end
	local no = cond:sub(1, 1) == "!"; if no then cond = cond:sub(2) end
	local sf = type(G.storyFlow) == "table" and G.storyFlow or {}
	local k, r = cond:sub(1, 2), false
	if k == "v:" then r = sf.visited and sf.visited[cond:sub(3)] and true or false
	elseif k == "c:" then local id, w = cond:sub(3):match("^(.-)|(.+)$"); local c = sf.choices and sf.choices[id]; r = type(c) == "table" and tostring(c.title):find(w, 1, true) ~= nil
	elseif k == "f:" then r = F(G)[cond:sub(3)] and true or false
	elseif cond == "good" then r = (tonumber(G.karma) or 0) >= 60
	elseif cond == "bad" then r = (tonumber(G.karma) or 0) <= -60 end
	return r ~= no
end

-- ═════════════════════════════════════ 1. keepsakes: { key, how you came by it, { on the road x2 }, the last chapter }
T.THINGS = {
	{ "thread", "f:nt_bags_1", { "You've still got the blue thread. It's gone round your button twice, and it's a good deal dirtier than when Riv gave it to you.", "A button comes off, and you've got just the thing for it. It's blue. You think about it, and you put the button in your pocket, and you leave the thread where it is." },
		"Riv's half of the blue thread is on her bow, above the grip. She's had to change the string nine times. She's never changed that." },
	{ "spoon", "f:nt_bags_2", { "You eat with Shan's spoon. It's got a bite out of one side. You've got used to it, and other spoons feel a bit too sure of themselves.", "You lose the spoon. You turn out the bag, and both boots. It's behind your ear, and nobody had liked to say." },
		"There's a wooden spoon with a bite out of it, and it's in use." },
	{ "cup", "f:nt_bags_3", { "You're still carrying Bai Feng's cup. It's wrapped up in your spare socks. She's never once asked if it's all right. She looks at the socks, though.", "The bag goes down hard, on a stone, and everyone stops walking. You unroll the socks. It's all right. Bai Feng says that she hadn't been worried in the least, and sits down." },
		"The cup with the gold rim never did get broken. It's got a chip. Bai Feng says that it's always had the chip." },
	{ "book", "c:village_hall|Take the last book", { "The book from the empty village is at the bottom of your bag. You've read it so often that you know who had the bad leg, and who was cross about the goose.", "It rains right through the bag. You dry the village's book out a page at a time, by the fire, and you find a bit that you'd missed: somebody had drawn the well." },
		"The village has got its book back. Somebody had put in a new page before they returned it. It just says that the beans were very good." },
	{ "moss", "c:village_plots|Cut a little of the moss", { "You kept back a bit of that moss, in a pot lid, with some water on it. You'd thought that it would die. It's got a flower.", "The moss has filled up the lid, and started on the bag. You explain to it about the bag." },
		"There's spirit moss on a good many roofs, now, and nobody can think who started it. It began in a pot lid." },
	{ "bucket", "v:stonegate_dao_merchant", { "You've still got that bucket. It's carried water, and turnips, and for one night a hedgehog. The handle pinches. She did say.", "Somebody offers you good money for the bucket. You're surprised to find that you aren't selling." },
		"There's a bucket from Stonegate, with a plant in it. The handle still pinches." },
	{ "token", "c:cxw_blood1|Take the heir's sect token", { "It's in your pocket, the jade one. You keep finding that you've been holding it.", "You take out the jade token, to look at, and you clean it on your sleeve. There's a bit that won't come clean." },
		"The jade token went back to the one it came from. She turned it over, and looked at the other side, and hung it up on the hook where it used to go." },
	{ "strip", "v:cxw_kin2", { "There's still a strip of shirt tied round your hand. It's gone grey, and it doesn't hold anything together any more. None of you has taken theirs off.", "The scar on your palm itches when it's going to rain. You look round the first time, and there are three other people all rubbing their hands." },
		"Four people have got the same scar, and the same bit of old shirt put away in a drawer." },
	{ "string", "v:cxt_shield2", { "You've got a bit of string on your wrist. The other end isn't tied to anything. It's in case.", "Somebody asks you about the string. You say that a friend's got the other end. It's very nearly true." },
		"There's a bit of string round one wrist that has never come off. The other end's tied to something now." },
	{ "straw", "v:cxt_broken2", { "You find some straw in your cuff. It's from inside the Throne. You'd have thought that it'd be something grander, and then again you're glad it isn't.", "There's one piece of that straw left. You've been using it as a bookmark, and you haven't got a book." },
		"The chair's been mended, with a wedge and a belt. They put in fresh straw every spring." },
}

-- ═════════════════════════════════════ 2. nights: { key, first act, title, text with {m}, { what you did -> what they say }, three choices { title, what comes of it, karma, fx, who } }
T.NIGHTS = {
{ "bags", 4, "Everything You Own", [[It's Riv who says that you ought to count the food, and she does it by picking up everybody's bag and tipping it out.

It makes one heap. You all look at it.

There isn't much of you, laid out on a blanket. There are nine onions. There's a hat that nobody owns up to. Shan's got two books and a wooden spoon with a bite out of it. Riv's got a bag of feathers, and a stone, and she's still got that bit of blue thread that she picked off a thorn. Bai Feng has six handkerchiefs, ironed, and one cup with a gold rim, rolled up in a seventh.

{m}

"Three days," says Riv, about the onions. She starts putting things back, and she isn't being careful about whose is whose. "Everybody carry something of somebody else's," she says. "Then you'll think twice about falling in a river."]],
	{ { "v:stonegate_dao_merchant", "\"Whose is the bucket?\" says Bai Feng. It's yours. You'd rather not go into it." }, { nil, "Yours is the smallest pile. Somebody pushes an onion over to it, so that it doesn't look so bare." } },
	{ { "Carry the thread for Riv", "She bites it in two, and winds one half round your top button. \"That's not for mending,\" she says. \"That's so I'd know you. If I only found the coat.\"", 1, { insight = 2 }, "riv" },
	{ "Carry the spoon for Shan", "He gives it to you handle first. \"It was a very hard dumpling,\" says Shan. He watches you put it in your sleeve. \"I've had that for thirty years. I don't think that I've ever told anybody it was a dumpling.\"", 1, { insight = 2 }, "shan" },
	{ "Carry the cup for Bai Feng", "She holds it out, and she doesn't let go. You both stand there, holding a cup. \"It was my mother's,\" says Bai Feng. \"You aren't to be brave with it.\" Then she does let go.", 1, { insight = 2 }, "feng" } } },

{ "watch", 4, "The Second Watch", [[Shan's got the second watch, and he does it with his eyes shut.

You lie there, and you can hear him not singing. He's humming it down his nose, so as not to wake anybody. He gets as far as the high bit, and stops, and goes back and has another run at it.

"You can come and sit," says Shan. "You're breathing like a person who's awake."

It's cold. He's got half a blanket, and he gives you half of the half. There's nothing out there but some trees.

{m}

"They'd ring a bell for this, at the temple," he says, by and by. "Two in the morning. You'd all get up, and stand there. I used to wonder what we thought was going to happen." He looks at Riv, who's got her mouth open, and at Bai Feng, asleep as straight as a ruler. "I think it's just so that there'd be somebody up," says Shan.]],
	{ { "c:road_camp1|Tell them what Xian told you", "\"That white room of yours,\" he says. \"Was there anywhere to sit down?\" You say that there wasn't. He shakes his head over it. \"No,\" says Shan. \"They never think of that.\"" }, { "c:road_camp1|Tell them some of it", "\"You left a hole in your story,\" he says. \"I've been walking round it. I don't mind it. I only thought you'd like to know that I know where the edge is.\"" }, { "c:road_camp1|I have my own reasons", "\"I never did ask you about your reasons,\" he says. \"I'm not asking now. I'm only mentioning how well I've done.\"" }, { nil, "He doesn't ask you what you were lying awake about. He moves the pot a bit nearer to your feet." } },
	{ { "Take the watch, and let him sleep", "He's gone before you've finished saying it, sitting up, with his mouth open. You look at some trees until it gets light. You find out why it's better if somebody's up. It's that it might as well be you.", 3, { insight = 3 }, "shan" },
	{ "Ask him to sing it properly", "He looks both ways, like a boy at an orchard wall. Then he sings it. It's dreadful. Riv says, \"Is it dying?\" in her sleep, and Bai Feng smiles without opening her eyes. She knows the words.", 2, { insight = 2 }, "shan" },
	{ "Sit there, and don't say anything", "It gets a bit less dark, and then a bit less. A bird says one thing. \"There,\" says Shan, as if you had both been working on it.", 1, { insight = 3 }, "shan" } } },

{ "boots", 5, "Somebody Else's Boots", [[You wake up, and your boots have gone.

Riv's got them. She's sitting with her back to you, and she's got one of them upside down between her knees, and a mouthful of nails.

"You walk on the outsides," she says, round the nails. "I could follow you across a stone floor. I could follow you in the dark. I've been listening to it for a month, and it's driving me out of my mind."

You say that you're sorry.

"It's how somebody walks when they think they're going to be told to move." She bangs one in. She's cut a piece off her own quiver, for the sole; you can see where it came from. She doesn't look up.

{m}

"There," says Riv. She holds it up to the light, and squints along it. "Now you're nobody in particular. If you were anybody else I'd have charged you."]],
	{ { "c:village_tracks|Go along the first few in your socks", "\"And then you go and take them off,\" she says, \"and walk about in somebody's garden in your socks.\" She's quiet for two nails. \"That was all right, that was.\"" }, { "bad", "\"There were people running from you, back there,\" she says. \"I read it, when we came past after. They'd got their children by the wrists.\" Bang. \"I'm not saying anything. I'm saying that I can read.\"" }, { "good", "\"People come out to look at you, after you've gone past,\" she says. \"Did you know? I see where they've stood. They come right down to the gate.\"" }, { nil, "\"I had a brother who walked like that,\" she says. It's the first that you've heard of a brother. She bangs in two more, and you don't hear any more about him." } },
	{ { "Walk up and down for her", "You go as far as the tree, and back. She listens with her head on one side. \"Again,\" says Riv. You do it six times. On the sixth she nods, and she looks so pleased that she has to go and shout at the fire.", 1, { body = 1 }, "riv" },
	{ "Ask who told her to move", "She takes the last nail out of her mouth, and looks at it. \"Everybody,\" says Riv. \"So I got good at being gone first.\" She chucks you the boot. \"I haven't felt like it lately,\" she says. \"It's a nuisance.\"", 2, { insight = 4 }, "riv" },
	{ "Mend her quiver, while she isn't looking", "You're bad at it. You do it with string. She finds it at breakfast, and turns it round and round. She doesn't undo it. All that week, whenever she reaches back for an arrow, you hear her swear at the knot.", 3, { insight = 2 }, "riv" } } },

{ "aunt", 5, "A Letter to an Aunt", [[Bai Feng's writing to her aunt. She does it every tenth day, on her knee, with a proper brush.

"She hasn't got an aunt," Riv tells you, not very quietly.

"I am aware of that," says Bai Feng.

It's so that there'll be some, she says. If the sect sends somebody to look through her desk, there ought to be letters. So the aunt's got a house, with a plum tree, and she's got a bad hip, and views. She disapproves of ferries. By now there's a neighbour as well, who plays the flute, and things have been getting rather warm between them.

{m}

She blows on the ink. She looks at what she's put, and you see her not like it.

"It's only that I've run out of things for her to say back," says Bai Feng. "She always asks if I'm eating. I put that in every time. I don't know what aunts say after that."]],
	{ { "c:stonegate_departure_baifeng|by yourself", "\"I told her what you said, about it being eight years,\" says Bai Feng. \"She thought that it was forward of you. She's thinking about it, though.\"" }, { "c:stonegate_departure_baifeng|pay it back", "\"She wants to know if it's been paid yet,\" says Bai Feng. \"I've said that we're still working out the sum.\"" }, { nil, "She lets you see a page of it. You're in it. You're taller, and you've got a better coat." } },
	{ { "Write the aunt's answer for her", "You do it with your left hand, so that it'll look old. You put: I should think that you're tired, and it's all right if you don't win. You sign it with a plum. She reads it standing up. She folds it very small. The next day she tells you that your spelling's a disgrace.", 3, { insight = 3 }, "feng" },
	{ "Ask what the neighbour's called", "\"Mr Bo,\" says Bai Feng, at once. She's thought about it. By the time the fire's out you've got him a boat, and a wronged brother, and Riv says that if he doesn't propose by the new moon she's going to go round there herself.", 1, { insight = 2 }, "feng" },
	{ "Tell her what yours used to say", "You tell her about the phone, and how it would ring on a Sunday. She'd say, is that you? as though it might not be. Bai Feng thinks about that. She picks the brush up, and puts it in. \"Is that you?\" she says, trying it. \"Yes,\" she says. \"That's very good.\"", 2, { insight = 3 }, "feng" } } },

{ "after", 16, "What You'd Do After", [[It rains so hard that you have to stop, and there's one rock, and it isn't a big rock. You get under it in a row with your knees up.

There's nothing to do. It's coming down in front of you like a curtain in a poor sort of theatre.

"When it's all done with," says Shan. "What would you do? The next day, I mean. In the morning."

"Sleep in the same bed," says Riv. She doesn't have to think. "Two nights. The same one. I'd leave my boots by it, and I'd go out, and I'd come back, and they'd be there."

"I should like a door that isn't locked on either side," says Bai Feng. Everyone's a bit surprised, and so is she.

Shan would have a stove. It'd be a big one, with a bench round it, and there'd be somebody new every year who was afraid of him.

{m}

The rain goes on. Somebody's elbow is in your ear. They've all turned round, as far as they can, and they're looking at you.]],
	{ { "v:cxx_home2", "\"You've been,\" says Riv. \"You went home. And then you came back.\" She's looking at your face. \"I've never known what to say to you about that,\" says Riv." }, { "v:cxw_away1", "\"You had that river,\" says Shan. \"I've thought about it. I made you come away from a river.\"" }, { nil, "\"You go last,\" says Riv to you. \"Yours'll be odd.\"" } },
	{ { "'I'd have you all round to dinner.'", "\"Where?\" says Riv. You say that you hadn't thought. \"Well, think,\" she says. \"I'll need to know how far it is.\" By the time that it stops you've got a table, and a yard, and there's been a fight about where Shan's stove is going. It's a good house. It'd take about a week to build.", 4, { insight = 3 }, "all" },
	{ "'I'd go home. Only to see.'", "Nobody says anything. Then Shan says, \"You'd want sandwiches,\" and Bai Feng asks how one would write to you there. She wants to get it down. Riv doesn't join in. Later on you find that she's put her blanket on your side.", 1, { insight = 4 }, "all" },
	{ "'I don't know. I never got that far.'", "\"No,\" says Bai Feng. \"I made mine up just now.\" \"So did I,\" says Shan. Riv looks at the pair of them with real disgust. \"I've had mine for years,\" says Riv.", 0, { insight = 4 }, "all" } } },

{ "salt", 16, "The Matter of the Salt", [[It's about salt. It really is, to begin with.

"You've put it in twice," says Riv.

"I have put it in once," says Shan, "and then I put in some more."

Ten minutes later they're both on their feet. You've been walking since before it was light. Nobody's got a dry sock. It isn't about salt any longer; it's about who said that there'd be a bridge, and who always has to be right, and how it is that some people can eat a thing without a word of thanks for eleven weeks. Riv says that she's never asked anyone to cook for her in her life. Shan says no, that's just what he means.

{m}

It goes quiet, the way it does when somebody's gone a step further than they'd meant.

Bai Feng's holding her bowl on her knee. She hasn't started. She looks at you.]],
	{ { "bad", "\"And you needn't look like that,\" says Riv, turning on you. \"We've all been treading round you for a week! Nobody wants to be the one who says it, so we're having it out about the soup!\"" }, { nil, "\"It's all very well for you,\" says Riv, turning on you. \"You eat anything!\"" } },
	{ { "Eat it. Have some more", "It's like a mouthful of the sea. You finish it, and you hold your bowl out. Your eyes are running. They're both watching you do it. It's Riv who goes first, down her nose; and then Shan has to sit down.", 2, { body = 1 }, "all" },
	{ "Tell Shan that he's right", "He'd got his mouth open for the next thing, and he shuts it. Riv goes off and stands by a tree. After a bit she comes back, and holds out her bowl to him, and says something to it. \"What?\" says Shan. \"I SAID IT'S GOOD SOUP,\" says Riv. \"It isn't,\" says Shan. \"It's got far too much salt in it.\"", 1, { insight = 2 }, "shan" },
	{ "Tell Riv that she's right", "Shan puts the spoon down. He looks old. She sees it as soon as you do. \"It's not that bad,\" she says. She gets it down her, all of it, scowling at him over the rim; and in the morning she's been out, and found him an egg.", 1, { insight = 2 }, "riv" } } },

{ "again", 17, "Would You Do It Again", [[Riv's plucking something. She doesn't look round.

"Would you do it again?" she says.

You ask her what.

"Any of it. I've been thinking. I look at a track and I can tell you what he did, whoever he is. He stopped here. He went round that. I can't ever tell if he was sorry." There are feathers all down her front. "So I thought that I'd ask one."

{m}

The fire spits. She's got to the wing, and it's fiddly.

"You don't have to have an answer," says Riv. "I only wanted to see if you'd stop and look back."]],
	{ { "v:cxt_seized1", "\"You had us all on the floor,\" she says. \"I've never brought it up. I could smell the polish.\"" }, { "v:cxw_blood1", "\"I've still got the limp,\" she says, \"when it's wet. From you. I'm not cross. I just think, he could have gone round.\" She wipes her nose on her wrist. \"I say 'he'. It's how you say it, about tracks.\"" }, { "v:cxt_broken1", "\"There was a chair that had stood there for ten thousand years,\" she says, \"and you were in the room with it for one afternoon.\"" }, { "v:cxf_stolen1", "\"You had me in your head for twenty days,\" she says. \"Me and the rest. I've wondered if you heard anything. I hope that you didn't hear anything.\"" }, { "bad", "\"There's a good few people behind us who'd have something to say about you,\" she says. \"I've eaten your cooking. I don't know what to do with the two halves.\"" }, { "good", "\"You keep stopping for people,\" she says. \"It's cost us a week, I worked it out. I'm not complaining. I just want to know if you know that you're doing it.\"" }, { nil, "\"You're hard to read,\" she says. \"You go straight down the middle of the road. I've known deer like that. They were either very stupid or they'd thought about it.\"" } },
	{ { "'Yes. I'd do it the same.'", "She looks at you then. She takes a good long time over it. \"All right,\" says Riv. She passes you the bird. \"Then you can do the other wing.\"", 0, { insight = 4 }, "riv" },
	{ "'Not all of it. No.'", "You say which bit. It takes you a while to get it out. She doesn't tell you that it's all right. She moves up, on the log. \"I went back once,\" says Riv. \"To see if I could put something right. It was all just grass.\" She gives you a handful of feathers to hold.", 3, { insight = 4 }, "riv" },
	{ "'I don't look back. It slows you down.'", "\"No, it doesn't,\" says Riv. \"I do it all day.\" She holds the bird up by its feet, and turns it round. \"That's just what people say when there's something on the road,\" she says.", -1, { insight = 3 }, "riv" } } },

{ "dream", 18, "What You Said in Your Sleep", [[You wake up standing. You've got somebody by the front of the shirt.

It's Shan. He's just waiting. He's got his hands held out from his sides, open, so that you can see there's nothing in them.

"There we are," he says.

You let go. The others are sitting up. Nobody's got their weapon out, and you notice that, and you notice how carefully they aren't looking at where they've put them down.

{m}

"You've been at it for about an hour," says Shan. "I thought that you'd get to the end of it by yourself. Then you started to say please."

It's still dark. It's raining a little, on the leaves, not on you. Your hands won't stop. He picks up the pot and gives you that to hold, because it's heavy, and it's warm.]],
	{ { "v:cxf_open1", "You can still smell it, that cold, like the inside of a stone. You'd had the door open again. You'd been trying to tell it that you were sorry." }, { "v:cxf_self1", "You had been a river again. You'd been looking everywhere for your feet." }, { "v:cxt_seized1", "You'd been back in the chair. They had all been kneeling, and you had said get up, get up, and none of them had got any faces." }, { nil, "It was the floor. It's always the floor, giving way, and the long bit afterwards. This time you'd had hold of somebody's hand." } },
	{ { "Tell them what it was", "It sounds stupid, out loud. It sounds like nothing. Nobody says that it's nothing. \"I get one about a staircase,\" says Bai Feng. \"I get geese,\" says Riv. You all sit there, with the pot going round. Around four o'clock you find that you've been asleep on somebody.", 3, { insight = 3 }, "all" },
	{ "Say that you're sorry about the shirt", "\"It was a bad shirt,\" says Shan. He looks at the front of it. There are four holes there, in a row. He never does mend them. He says that they let the air in. You see him put his fingers in them, sometimes, when he's thinking.", 2, { insight = 3 }, "shan" },
	{ "Go and walk it off, by yourself", "You go down as far as the stream. When you turn round there's a small light, a good way back, keeping its distance. It stops when you stop. It's Bai Feng, with a lantern, and she's looking very hard at a tree. \"I was admiring this,\" she says.", 0, { insight = 3 }, "feng" } } },

{ "birthday", 19, "A Candle in a Turnip", [[It just comes out. You're doing up a strap, and you say, "I think that it's my birthday."

They all stop.

You've been counting, on and off. You might be a week out. You'd be thirty-six. You were thirty-five, and you'd got a cake in the fridge, with a price on it, and then you'd got a white room.

"And you're telling us at supper?" says Bai Feng.

There's a sort of a scuffle. You get sent to look at the view. There isn't one, it's dark. Behind you there's whispering, and something falls in the fire, and Riv says a word.

{m}

When they let you turn round, there's a turnip. It's got a candle stuck in the top. It's the end of the one that Shan reads by. It's leaning.

"You blow it out," you tell them. "And you wish for something. And you're not allowed to say."

"Why ever not?" says Shan. They all look at the turnip with a good deal more respect.]],
	{ { "v:cxx_home2", "You had one while you were back there. Nobody had known. You'd bought yourself a bun." }, { "f:nt_bags_2", "\"Where's the spoon? They've got the spoon!\" \"Well, I can't ask for it, can I?\" says Shan. \"It's a surprise!\"" }, { nil, "\"What do they usually have?\" somebody hisses. \"I don't know! Food!\"" } },
	{ { "Wish for something", "You shut your eyes. You'd thought that you would have to look for one, and it's right there at the front. It goes out in one. \"Did it work?\" says Riv. You look at the three of them, with their faces all lit up from underneath. You say that you think it might have been going for a while.", 3, { hp = 1 }, "all" },
	{ "Let all of them have a go", "You light it again three times. Shan wishes out loud, he can't help it; it's for the dumpling to have been softer. Bai Feng takes nearly a minute. Riv blows so hard that the turnip goes over, and she won't tell anybody what it was, and she's in a good mood for two days.", 4, { hp = 1 }, "all" },
	{ "Ask them when theirs are", "Bai Feng's is on the first of the year, with fireworks, and she's hated every one. Shan was left on a step, so he's got a choice of two. Riv doesn't know. She says that it doesn't bother her. \"You can go halves on this one,\" you say. She looks at the turnip for a long time. \"Which half?\" says Riv.", 4, { insight = 3 }, "riv" } } },

{ "list", 22, "The List", [[Bai Feng keeps a list. You've seen her at it, last thing, when the brushes ought to have been put away. You'd thought that it was the money.

It's names.

"It's only the ones that I'm sure of," she says. She turns it round to let you see. It's in her best hand, very small. "People do one thing for you, on a road, and then you go round a corner. I thought that somebody ought to have it written down." The innkeeper's there, who took down his cups. There's the man with the goose. There's a girl with a kite, eight, no name, and she's left a space.

{m}

"I had a tutor," says Bai Feng, "who used to say that you can't thank everyone." She blows on the page. "I expect that he was busy."

She holds the brush out to you. There's some room left at the bottom.]],
	{ { "bad", "There's a second page. She didn't mean you to see it. It's a list too, and it's only of the ones who came to harm by you. She takes it back quickly. \"That's just for the sums to come out,\" says Bai Feng." }, { nil, "There's somebody there called Kettle. You ask. \"The old woman at the toll-house,\" says Bai Feng. \"She'd got the water on.\"" } },
	{ { "Put in somebody that she's missed", "It takes you about a second. You write it down, and you sit there, and then you've thought of another. In the end you have to turn it over, and go up the side.", 4, { insight = 4 }, "feng" },
	{ "Put in the three of them", "\"You can't put us,\" says Bai Feng, \"we're still here.\" You say that that's what it's for. She looks at it. Then she takes her smallest brush and she writes yours in, at the end, and puts a little line under it. \"I've left it wet,\" she says. \"It'll want a day or two.\"", 4, { insight = 3 }, "feng" },
	{ "Give her the brush back", "\"No,\" says Bai Feng. \"It's harder than it looks.\" She doesn't seem to mind. But she leaves the page open, that night, by the fire, with a stone on it, and the ink where you could reach.", 0, { insight = 3 }, "feng" } } },

{ "map", 24, "Shan's Map", [[Shan's got it spread out on the ground, with a boot on each corner.

It isn't a real map. He's been doing it as you go. There aren't any borders on it, and north's more or less where he was sitting. There's a big brown ring. "That's the ferry," says Shan. "I put my cup down." There's a corner with toothmarks in it. There's a place where it's been wet, and dried, and nobody says what that was, and you all look at something else.

There's a line that goes through all of it. It goes back on itself. It goes round in a circle, twice. It's got a sort of a knot in it.

"That's us," he says. He's rather proud of it.

{m}

"I drew maps for eleven years, you know, in that library," says Shan. "I'd never been to one of them. They were beautiful. You could have framed them." He wets his thumb, and he gets a crumb off the mountains. "You couldn't have found your way to the privy."]],
	{ { "v:stonegate_hub", "There's a small duck, up in one corner. That's Stonegate. He's put in the bucket." }, { "v:cxw_away1", "Your line comes in from the side. It starts at a river, a long way off, by itself, and it's in a different ink. \"I had to guess at that bit,\" says Shan. \"I put in some fish.\"" }, { nil, "It starts with a hill, and four dots. One of the dots is a good way off from the other three. In the next bit it's closer." } },
	{ { "Show him where he's gone wrong", "\"That's never west,\" you say. You have to get the lantern. Riv comes over to be right about it, and Bai Feng comes over with a ruler. By midnight there are four sets of handwriting on it, and it's no use to anybody else in the world.", 2, { insight = 4 }, "shan" },
	{ "Ask what's past the edge", "\"I've got some more paper,\" says Shan. He shows you. He's been carrying it the whole way, in between his two shirts, to keep it flat. There's a good deal of it. He'd thought of that, right back at the beginning.", 2, { insight = 4 }, "shan" },
	{ "Find the four dots, near the start", "You put your finger on the one that's by itself. It's gone a bit grey; he's rubbed it out, you can see, and moved it over. He's done it more than once. \"I kept getting that wrong,\" says Shan. \"I don't know why I put you so far off.\"", 3, { insight = 3 }, "shan" } } },

{ "last", 31, "Nobody Mentions It", [[Nobody mentions it. You all know. It's in how carefully everyone's washing up.

Shan's made the good soup. He's used all of it, the last of the ginger and that bit of dried fish that he's been saving for a year. He says that it wouldn't have kept. Riv's sharpened everything. She's done the arrows, and the knives, and she's got hold of Bai Feng's hairpins. Bai Feng has done everybody's collars.

You can hear the whole camp doing it, all the way down the hill, hundreds of them, being busy.

{m}

"Well," says Shan, after a while.

"Don't," says Riv.

"I was only going to say that there's some left."

So you all have some more. You've had supper with these people more times than you can count. It's got so that nobody asks who sits where.]],
	{ { "b:riv", "Riv's next to you. She generally is, by now. She's got her shoulder up against yours, quite hard, like somebody leaning on a door. \"I'm not saying anything,\" she says. You say that you hadn't heard her say anything. \"Good,\" says Riv." }, { "b:shan", "Shan gives you the bit off the bottom of the pot. It's always been the best bit. It comes to you that he's done it every single night since that first stream, and that you'd thought it was luck." }, { "b:feng", "There's tea next to you. You never see her put it there. It's got the handle turned round to your side. You look up, and Bai Feng's studying the sky as if someone had asked her to mark it." }, { nil, "There's a place on the log, between two of them. You've been standing up. Nobody says anything about it. They've just each moved over by about an inch." } },
	{ { "Tell them what they've been to you", "You make a mess of it. You start in the wrong place. You get as far as the first onion, and you have to stop. \"Yes,\" says Shan, \"we know,\" and blows his nose; and Riv says, \"I didn't! Go on, what about the onion?\"", 4, { hp = 1 }, "all" },
	{ "Say that you'll see them at breakfast", "\"What are we having?\" says Riv. \"Porridge,\" says Shan. He thinks. \"I've only the one onion.\" \"Then we'll want eggs,\" says Bai Feng, and she writes it down. It's on a list now. You all feel a good deal better.", 3, { hp = 1 }, "all" },
	{ "Take the first watch, and the second", "You sit up. They all say that they won't sleep, and they're gone in ten minutes. There's nothing out there. You keep the fire in. You think: it's just so that there'd be somebody up. And about two in the morning there's a rustling, and all three of them come and sit down, one after another, and nobody makes any remark.", 3, { insight = 4 }, "all" } } },
}
T.EVERY = 6          -- chapters of your own road between one night and the next
T.ON = { "You're up before the sun, and nobody talks much until the first hill. Then you're in {b}.", "It's another two days to {b}. Somebody hums for most of it.", "You bury the fire, and shake out the blankets, and go on. By the end of the week you've come to {b}.", "In the morning it's all as it was. It's only that you're walking a bit closer together. That's how you come to {b}.", "You go on to {b}. Nobody says anything about last night. Somebody's put a better strap on your bag.", "Nobody's lost, and nobody's bleeding, and there's a road. It takes you to {b}." }

-- ═════════════════════════════════════ 3. daily life: what the tabs did since the story last looked. {x} is the name of it
T.LIFE = {
	realm = { crew = { "\"You've changed,\" says Riv. She walks all the way round you. \"You're the same size. You just take up more.\" It's {x}, you tell her. She says that it'll be murder on your boots.", "You've come up into {x}, and you'd meant to mention it. You don't need to. Shan had put a second blanket away, that you used to need, and he'd never said a word.", "It's {x} now. You crack a cup, picking it up. Then you crack another. For three days Bai Feng hands you things as though you were a small child, or a very large one." },
		alone = { "You're not used to it yet. It's {x}, and there's more of you than there was. You keep ducking under doors that you'd have cleared by a foot.", "Dogs have started to get up when you go by. They don't bark. It's {x}, and they noticed before you did.", "You sleep less, since {x}, and you hear more. There's a mouse in the wall of every inn in the world." } },
	house = { crew = { "You've got a house. It's the {x}, and it's a long way behind you, and you've told them all about it. \"And there's a door?\" says Bai Feng. There's a door. Riv wants to know which way it faces.", "There's a letter about the {x}. They want to know where you'd like the shelves. You all have a view on it. It's the most peaceful argument that you've had for a month." },
		alone = { "You've got the {x} to go back to, these days. You find that you think about it at odd times: which step creaks, and if anyone's shut the window.", "Someone at an inn asks where you're from. You've got your mouth open to say one thing, and you hear yourself say the {x}. You walk on it all the next day, that word, from." } },
	pets = { crew = { "There are more of you than there were. It's {x}, and it's decided that it belongs to Riv. Riv says that she doesn't care for animals who follow people about. She's saved it the fat off her dinner.", "{x} won't walk behind Shan. It goes in front, and sits down, and waits for him, and looks at the sun. He's started to apologise to it." },
		alone = { "You've got company, now: {x}. It's had a good look through your bag. It's slept on your hat. It seems to think that it's you who has been taken in.", "{x} is ahead of you on the road. It stops at every bend, to see if you're coming. Nobody's done that for you for a long time." } },
	weapon = { crew = { "Riv's had a look at it. It's called {x}, and she turns it over, and tries the weight, and sniffs it. \"Well, somebody loved it,\" she says. She gives it back to you the right way round.", "You're still getting used to {x}. You catch it on a branch. You catch it on Shan. \"No, no,\" he says, \"it's I who should look where you're going.\"" },
		alone = { "It hangs differently, {x}. You've had to learn how to sit down again. An old man on a wall watches you go through a gate with it, and he says, \"New, is it?\" quite kindly.", "You keep putting your hand down to see if {x} is there. It always is. You think that by the winter you'll have stopped." } },
	jobs = { crew = { "You've been picking up work, wherever there's any. You come back in the evenings with sore hands and a few stones, and Shan's kept you some. \"What was it today?\" he says. He really wants to know. It was buckets.", "Between one place and the next, you've been earning your keep. Bai Feng has never had a job. She asks you a great many questions about it. She'd like to know who tells you when you can stop." },
		alone = { "You've been working, in between. It isn't the sort of thing that gets into songs. You've carried, and swept, and somebody's grandmother paid you in pears. You sleep like a stone, and you've got enough for the road.", "They know your face, now, at a few back doors. \"Oh, good, it's you,\" says a cook, and she gives you the heavy end. You're surprised by how much you like it." } },
	sect = { crew = { "So you've gone and joined the {x}. Bai Feng wants to know everything: who keeps the keys, and if they count the spoons. Riv wants to know if you've got to wear the hat.", "The {x} has written to you, about your duties. Shan reads it over your shoulder. \"They've spelt 'obedience' wrong,\" he says, \"so I should think that you'll be all right.\"" },
		alone = { "You belong to the {x}, these days. It's got a handshake. You keep forgetting which hand.", "Somebody sees the mark of the {x} on your sleeve, and moves up for you on the bench. You're not sure if it's respect. It's a good seat, though." } },
	pills = { crew = { "You smell of it, they say. You've been at the furnace again, and it's in your hair. You've got a dozen little pills to show for it, rolling round in a box. Riv has tried one. She's not blinked since Tuesday.", "Your last batch went off with a bang. You've got no eyebrows. Everyone's being very good about it. Bai Feng lends you her pencil." },
		alone = { "Your fingers have gone yellow, from the herbs. You've been making pills, whenever you can get a fire that keeps still. The first lot could have been used on a road. These ones you'd very nearly swallow.", "You stop to look at a weed, and you know what it's called, and what it's good for, and what it'll do to you if you're greedy. It used to be only a lot of green." } },
	forged = { crew = { "You've been forging. Shan's got the first one that came out right, on a bit of cord round his neck, and nobody's told him what it was meant to be. He thinks it's a duck.", "There's a burn on your arm in the shape of a pair of tongs. Riv thinks that it's the best thing about you." },
		alone = { "You've got a hammer blister in a new place. You've been at somebody's forge again. You like how it won't let you think about anything else.", "Things turn out a bit straighter than they did, off the anvil. There's an old smith who used to wince. The other day he only looked away." } },
}

-- ═════════════════════════════════════ the works
local ACTS = { [4] = true, [5] = true, [9] = true }; for a = 16, 33 do ACTS[a] = a ~= 30 and a ~= 17 end          -- in act 17 the company is split in two
local function actOf(s, id) return tonumber(tostring(id or s.id):match("^a(%d+)_")) or tonumber(s.act) end
-- are the three of them walking with you here?
function T.crew(G, st)
	local a = st and actOf(st); if not a or not (ACTS[a] or st.id == "a17_entry") or st.arcTitle then return false end
	local v = G.storyFlow and G.storyFlow.visited or {}
	if a < 16 and (not v.road_day1 or v.cxw_blood1) then return false end
	local dead = F(G).voiceKilled; if type(dead) == "table" then for w in pairs(dead) do w = tostring(w); if w:find("Shan") or w:find("Riv") or w:find("Bai Feng") then return false end end end
	return true
end
-- who you've sat with: { riv = n, shan = n, feng = n }, and the one you've sat with most
function T.bond(G)
	local b, f = { riv = 0, shan = 0, feng = 0 }, F(G)
	for _, n in ipairs(T.NIGHTS) do for j, c in ipairs(n[6]) do if f["nt_" .. n[1] .. "_" .. j] then
		if c[5] == "all" then for k in pairs(b) do b[k] += 1 end else b[c[5]] += 2 end
	end end end
	local best, top; for _, k in ipairs({ "riv", "shan", "feng" }) do if b[k] > (top or 1) then best, top = k, b[k] end end
	return b, best
end
function T.has(G) local out = {}; for _, x in ipairs(T.THINGS) do if T.holds(G, x[2]) then table.insert(out, x) end end return out end
local function fillNight(G, n)
	local m = ""
	local _, best = T.bond(G)
	for _, x in ipairs(n[5]) do
		local ok; if x[1] and x[1]:sub(1, 2) == "b:" then ok = best == x[1]:sub(3) else ok = T.holds(G, x[1]) end
		if ok then m = x[2]; break end
	end
	return (n[4]:gsub("{m}", function() return m end))
end
function T.install(STEPS)
	local c = 0
	for _, n in ipairs(T.NIGHTS) do
		local id, ch = "nt_" .. n[1], {}
		for j, y in ipairs(n[6]) do ch[j] = { title = y[1], desc = y[2], recap = y[2], rulesDesc = true, told = true, leadsTo = "rd_go", karma = y[3], fx = y[4], flag = id .. "_" .. j } end
		STEPS[id] = { id = id, title = n[3], branchName = n[3], logTitle = n[3], location = "roadside_camp", desc = "", logText = fillNight({ flags = {} }, n), choices = ch, night = n,
			bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, way = true, road = true, novel = true,
			before = function(G) return type(F(G).ntLead) == "string" and F(G).ntLead or nil end }
		c += 1
	end
	T.count = c
	return c
end
function T.text(G, st) return st.night and fillNight(G, st.night) or nil end
local OFF = { void = true, real_world = true, within = true }
local function outside(X, l) return l and not OFF[l] and X.place(l) ~= "between" and not l:find("sealed_throne_int", 1, true) and not l:find("memory", 1, true) and not l:find("prison", 1, true) and not l:find("threshold", 1, true) end
-- a real journey, and nobody in the middle of anything
local function plainStep(s) return s and not (s.opening or s.way or s.ending or s.arcTitle or s.crossroads or s.npc or s.life or s.skipDetour or s.arrival or s.returning or s.wound or s.gateAct or s.isVariantNode or s.badEnding) end
-- the places on the long road where the story leaves room for a night: where you're coming from, where you're going. "open" is a place with no trees, "last" is the night before the end of it
T.SEAMS = {
	eastern_road_day1 = { "^stonegate_departure" }, eastern_road_day2 = { "^eastern_road_village$" }, a17_entry = { "^a16_exit" }, a22_entry = { "^a21_exit" }, a23_entry = { "^a22_exit" }, a24_entry = { "^a23_exit", "open" },
	a32_entry = { "^pm_rest_a31", "last", "^a31_exit" },
}
local OPEN = { birthday = true, list = true, map = true }
local BARE = { [18] = true, [23] = true, [24] = true, [28] = true, [29] = true, [32] = true }          -- salt, glass and sand: no trees to sit under
function T.seam(fromId, id) local s = T.SEAMS[tostring(id)]; return s and (tostring(fromId):match(s[1]) or s[3] and tostring(fromId):match(s[3])) and s or nil end
T.LEAD = { "The others have got a fire going, by the time that you've caught them up.", "You find them again by the smoke.", "They've kept you a place by the fire. Nobody asks where you've been." }
function T.due(G, id, STEPS, fromId, ret)
	local seam = not ret and T.seam(fromId, id)
	local a, b = STEPS[fromId or ""], STEPS[id]
	if not a or not b or a == b or not (seam or ret) or not T.crew(G, b) or F(G).arcReturn then return nil end
	if ret then          -- on the way back from somebody else's story
		local X, Sc = require(RS.XianStoryX), require(RS.XianScene)
		if not plainStep(b) or tostring(id):match("^pm_rest") or tostring(id):match("^stonegate") or tostring(id):find("camp", 1, true) then return nil end
		if not outside(X, b.location) or (X.APART or {})[b.location] or Sc.placeName(a.location) == Sc.placeName(b.location) then return nil end
	end
	if ret and not T.SEAMS[id] and not tostring(id):match("^a%d+_hub$") then return nil end          -- anywhere else you'd be walking back into the middle of something
	local kind = (seam or T.SEAMS[id] or {})[2] or ret and BARE[actOf(b)] and "open"
	local f = F(G); local N = tonumber(f.lifeN) or 0
	if kind ~= "last" and N - (tonumber(f.ntAt) or -99) < (seam and 2 or T.EVERY) or ret and N - (tonumber(f.rdAt) or -99) < 3 then return nil end
	for _, n in ipairs(T.NIGHTS) do
		if not f["nt_" .. n[1]] and actOf(b) >= n[2] and (n[1] == "last") == (kind == "last") and (kind ~= "open" or OPEN[n[1]]) then
			f.ntSeam = seam and true or nil; f.ntLead = ret and T.LEAD[(tonumber(f.ntN) or 0) % #T.LEAD + 1] or nil
			f["nt_" .. n[1]] = true; f.ntAt = N; f.rdTo = id; f.ntN = (tonumber(f.ntN) or 0) + 1
			return "nt_" .. n[1]
		end
	end
	return nil
end
T.ONS = { "You bury the fire, and shake out the blankets, and go on.", "Nobody says anything about last night. Somebody's put a better strap on your bag.", "In the morning it's all as it was. It's only that you're walking a bit closer together.", "You're up before the sun, and nobody talks much until it's warm.", "Somebody hums, for most of the next day." }
function T.on(G, st) if F(G).ntSeam then return T.ONS[(tonumber(F(G).ntN) or 1) % #T.ONS + 1] end; local l = T.ON[(tonumber(F(G).ntN) or 1) % #T.ON + 1]; return (l:gsub("{b}", function() return require(RS.XianScene).placeName(st.location) end)) end

local function lifeNow(G)
	local Core = require(RS.XianCore); local w = {}; pcall(function() w = Core.work(G) end)
	local pets = {}; for id in pairs(type(G.forest) == "table" and type(G.forest.pets) == "table" and G.forest.pets or {}) do pets[id] = true end
	return { realm = tonumber(G.majorRealm) or 0, house = type(G.abode) == "table" and tonumber(G.abode.level) or 1, jobs = tonumber(w.done) or 0, weapon = type(G.weapon) == "table" and G.weapon.name or nil,
		sect = type(G.sect) == "table" and G.sect.name ~= "None" and G.sect.name or nil, pills = type(G.alchemy) == "table" and tonumber(G.alchemy.pillsCrafted) or 0, forged = tonumber(G.forged) or 0, pets = pets }
end
local function realmName(G) local X = require(RS.XianData); local r = X.REALMS and X.REALMS[(tonumber(G.majorRealm) or 0) + 1]; return type(r) == "table" and r.name or nil end
-- what has changed since the story last looked: kind, the name of it
function T.news(G)
	local f, n = F(G), lifeNow(G); local o = f.thLife
	if type(o) ~= "table" then f.thLife = n; return nil end
	local got, x
	if n.realm > (o.realm or 0) and realmName(G) then got, x = "realm", realmName(G); o.realm = n.realm
	elseif n.house > (o.house or 1) then got, x = "house", require(RS.XianCore).HOUSES[n.house].name; o.house = n.house
	elseif n.sect and n.sect ~= o.sect then got, x = "sect", n.sect; o.sect = n.sect
	elseif n.weapon and n.weapon ~= o.weapon then got, x = "weapon", n.weapon; o.weapon = n.weapon
	elseif n.jobs >= (o.jobs or 0) + 12 then got = "jobs"; o.jobs = n.jobs
	elseif n.pills >= (o.pills or 0) + 6 then got = "pills"; o.pills = n.pills
	elseif n.forged >= (o.forged or 0) + 4 then got = "forged"; o.forged = n.forged end
	if not got then
		o.pets = type(o.pets) == "table" and o.pets or {}
		for id in pairs(n.pets) do if not o.pets[id] then local p = require(RS.XianLife).PETBY[id]; o.pets[id] = true; if p then got, x = "pets", p[2]; break end end end
	end
	if (got == "weapon" or got == "pets") and x and not tostring(x):match("^[Tt]he ") then x = "the " .. x end
	return got, x
end
-- a line for the way there: what you've been doing, or something you carry. Never two in a row, and each of them once in a life
function T.step(G, fromId, id, STEPS)
	local f = F(G); f.thread = nil; f.thN = (tonumber(f.thN) or 0) + 1
	local a, b = STEPS[fromId or ""], STEPS[id]
	if type(f.thLife) ~= "table" then f.thLife = lifeNow(G) end
	f.thHad = type(f.thHad) == "table" and f.thHad or {}; for _, x in ipairs(T.has(G)) do f.thHad[x[1]] = f.thHad[x[1]] or f.thN end          -- a thing has to have been yours for a while before you've "still" got it
	if a and a.night then return nil end
	if type(f.lastIds) == "string" and table.find(string.split(f.lastIds, "|"), id) then return nil end          -- a chapter you're only coming back to isn't read out again, and nor would this be
	if not a or not b or a == b or not plainStep(b) or f.again == id or f.arcReturn or tostring(id):match("^wl_") or f.thN - (tonumber(f.thAt) or -99) < 4 then return nil end
	if G.path == "beast" and not f.btShape then return nil end          -- four legs, and no pockets
	local X, Sc = require(RS.XianStoryX), require(RS.XianScene)
	if not outside(X, a.location) or not outside(X, b.location) or Sc.placeName(a.location) == Sc.placeName(b.location) or Sc.nextDoor(a.location, b.location) then return nil end
	if not require(RS.XianSense).calm(b) then return nil end
	f.thSaid = type(f.thSaid) == "table" and f.thSaid or {}
	local crew = T.crew(G, b); local line
	local k, x = T.news(G)
	if k then for _, who in ipairs(crew and { "crew", "alone" } or { "alone" }) do for i, l in ipairs(T.LIFE[k][who]) do local key = k .. who .. i
		if not line and not f.thSaid[key] then f.thSaid[key] = 1; line = l:gsub("{x}", function() return tostring(x) end) end end end end
	if not line and (crew or not next(STEPS)) then
		local l = T.has(G); for i = 0, #l - 1 do local e = l[(f.thN + i) % #l + 1]
			for j, s in ipairs(e[3]) do local key = e[1] .. j; if not line and not f.thSaid[key] and f.thN - (tonumber(f.thHad[e[1]]) or f.thN) >= 8 and (j == 1 or f.thN - (tonumber(f.thSaid[e[1] .. (j - 1)]) or 0) >= 12) then f.thSaid[key] = f.thN; line = s end end end
	end
	if not line then return nil end
	f.thAt = f.thN; f.thread = { to = id, text = line:sub(1, 1):upper() .. line:sub(2) }
	return f.thread.text
end
-- the last chapter: who, and what, came all this way with you
local LAST = {
	riv = "Riv sleeps in the same bed, two nights running. She leaves her boots by it. In the morning she goes out, just to see, and comes back, and there they are.",
	shan = "Shan's got his stove. It's a big one, with a bench round it. Every year there's somebody new who's afraid of him, for about a day.",
	feng = "Bai Feng's got a door that isn't locked on either side. She had it put in specially. People keep telling her that it's come open.",
}
function T.last(G)
	local out, l = {}, T.has(G)
	local b, best = T.bond(G); local dead = F(G).voiceKilled
	local name = { riv = "Riv", shan = "Shan", feng = "Bai Feng" }
	if best and b[best] >= 4 and not (type(dead) == "table" and dead[name[best]]) then table.insert(out, LAST[best]) end
	local t = {}; for i = 1, math.min(2, #l) do table.insert(t, l[i][4]) end
	if #t > 0 then table.insert(out, table.concat(t, " ")) end
	return #out > 0 and table.concat(out, NL) or nil
end
-- the end of the long road has no "{a}" of its own: it goes in front of this paragraph
T.PUT = { a33_exit = "There's a ferry going over." }
function T.put(G, id, t)
	local w = T.PUT[id]; local l = w and T.last(G); if not l then return t end
	local i = t:find(w, 1, true); if not i then return t end
	return t:sub(1, i - 1) .. l .. NL .. t:sub(i)
end
return T
