-- XianThreads (v28 part 75): the threads that run through a life. Story only: nothing here draws anything.
--   1. KEEPSAKES: small things people gave you, or that you picked up. They come along, they turn up again, and the last chapter remembers them
--   2. NIGHTS: between two places there's a fire. On the first journey (acts 4 to 15) it's yours, and the three on that road with you. After that it's somebody else's: met there, left there (part 79)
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
	{ "thread", "f:nt_bags_1", { "You've still got the blue thread. It's gone round your button twice, and it's a good deal dirtier than when Vesh gave it to you.", "A button comes off, and you've got just the thing for it. It's blue. You think about it, and you put the button in your pocket, and you leave the thread where it is." },
		"Vesh's half of the blue thread is on her bow, above the grip. She's had to change the string nine times. She's never changed that." },
	{ "spoon", "f:nt_bags_2", { "You eat with Halden's spoon. It's got a bite out of one side. You've got used to it, and other spoons feel a bit too sure of themselves.", "You lose the spoon. You turn out the bag, and both boots. It's behind your ear. It's been there since breakfast." },
		"There's a wooden spoon with a bite out of it. Halden wouldn't have it back. He says that it's got used to you." },
	{ "cup", "f:nt_bags_3", { "You're still carrying Yezi's cup. It's wrapped up in your spare socks. It's come further than she has. You aren't being brave with it.", "The bag goes down hard, on a stone. You unroll the socks with your eyes shut. It's all right. You have to sit down for a bit." },
		"The cup with the gold rim went home by post, in seven socks. It's got a chip. Yezi writes back that it's always had the chip." },
	{ "book", "c:village_hall|Take the last book", { "The book from the empty village is at the bottom of your bag. You've read it so often that you know who had the bad leg, and who was cross about the goose.", "It rains right through the bag. You dry the village's book out a page at a time, by the fire, and you find a bit that you'd missed: somebody had drawn the well." },
		"The village has got its book back. Somebody had put in a new page before they returned it. It just says that the beans were very good." },
	{ "moss", "c:village_plots|Cut a little of the moss", { "You kept back a bit of that moss, in a pot lid, with some water on it. You'd thought that it would die. It's got a flower.", "The moss has filled up the lid, and started on the bag. You explain to it about the bag." },
		"There's spirit moss on a good many roofs, now, and nobody can think who started it. It began in a pot lid." },
	{ "bucket", "v:stonegate_dao_merchant", { "You've still got that bucket. It's carried water, and turnips, and for one night a hedgehog. The handle pinches. She did say.", "Somebody offers you good money for the bucket. You're surprised to find that you aren't selling." },
		"There's a bucket from Stonegate, with a plant in it. The handle still pinches." },
	{ "token", "c:cxw_blood1|Take the heir's sect token", { "It's in your pocket, the jade one. You keep finding that you've been holding it.", "You take out the jade token, to look at, and you clean it on your sleeve. There's a bit that won't come clean." },
		"The jade token went back to the one it came from. She turned it over, and looked at the other side, and hung it up on the hook where it used to go." },
	{ "strip", "v:cxw_kin2", { "There's still a strip of shirt tied round your hand. It's gone grey, and it doesn't hold anything together any more. None of you was ever going to take theirs off.", "The scar on your palm itches when it's going to rain. You look round, the first time. There'll be three other people, a long way off, all rubbing their hands." },
		"Four people have got the same scar, and the same bit of old shirt put away in a drawer." },
	{ "string", "v:cxt_shield2", { "You've got a bit of string on your wrist. The other end isn't tied to anything. It's in case.", "Somebody asks you about the string. You say that a friend's got the other end. It's very nearly true." },
		"There's a bit of string round one wrist that has never come off. The other end's tied to something now." },
	{ "straw", "v:cxt_broken2", { "You find some straw in your cuff. It's from inside the Throne. You'd have thought that it'd be something grander, and then again you're glad it isn't.", "There's one piece of that straw left. You've been using it as a bookmark, and you haven't got a book." },
		"The chair's been mended, with a wedge and a belt. They put in fresh straw every spring." },
}

-- ═════════════════════════════════════ 2. nights: { key, first act, title, text with {m}, { what you did -> what they say }, three choices { title, what comes of it, karma, fx, who } }
T.NIGHTS = {
{ "bags", 4, "Everything You Own", [[It's Vesh who says that you ought to count the food, and she does it by picking up everybody's bag and tipping it out.

It makes one heap. You all look at it.

There isn't much of you, laid out on a blanket. There are nine onions. There's a hat that nobody owns up to. Halden's got two books and a wooden spoon with a bite out of it. Vesh's got a bag of feathers, and a stone, and she's still got that bit of blue thread that she picked off a thorn. Yezi has six handkerchiefs, ironed, and one cup with a gold rim, rolled up in a seventh.

{m}

"Three days," says Vesh, about the onions. She starts putting things back, and she isn't being careful about whose is whose. "Everybody carry something of somebody else's," she says. "Then you'll think twice about falling in a river."]],
	{ { "v:stonegate_dao_merchant", "\"Whose is the bucket?\" says Yezi. It's yours. You'd rather not go into it." }, { nil, "Yours is the smallest pile. Somebody pushes an onion over to it, so that it doesn't look so bare." } },
	{ { "Carry the thread for Vesh", "She bites it in two, and winds one half round your top button. \"That's not for mending,\" she says. \"That's so I'd know you. If I only found the coat.\"", 1, { insight = 2 }, "riv" },
	{ "Carry the spoon for Halden", "He gives it to you handle first. \"It was a very hard dumpling,\" says Halden. He watches you put it in your sleeve. \"I've had that for thirty years. I don't think that I've ever told anybody it was a dumpling.\"", 1, { insight = 2 }, "shan" },
	{ "Carry the cup for Yezi", "She holds it out, and she doesn't let go. You both stand there, holding a cup. \"It was my mother's,\" says Yezi. \"You aren't to be brave with it.\" Then she does let go.", 1, { insight = 2 }, "feng" } } },

{ "watch", 4, "The Second Watch", [[Halden's got the second watch, and he does it with his eyes shut.

You lie there, and you can hear him not singing. He's humming it down his nose, so as not to wake anybody. He gets as far as the high bit, and stops, and goes back and has another run at it.

"You can come and sit," says Halden. "You're breathing like a person who's awake."

It's cold. He's got half a blanket, and he gives you half of the half. There's nothing out there but some trees.

{m}

"They'd ring a bell for this, at the temple," he says, by and by. "Two in the morning. You'd all get up, and stand there. I used to wonder what we thought was going to happen." He looks at Vesh, who's got her mouth open, and at Yezi, asleep as straight as a ruler. "I think it's just so that there'd be somebody up," says Halden.]],
	{ { "c:road_camp1|Tell them what Xian told you", "\"That white room of yours,\" he says. \"Was there anywhere to sit down?\" You say that there wasn't. He shakes his head over it. \"No,\" says Halden. \"They never think of that.\"" }, { "c:road_camp1|Tell them some of it", "\"You left a hole in your story,\" he says. \"I've been walking round it. I don't mind it. I only thought you'd like to know that I know where the edge is.\"" }, { "c:road_camp1|I have my own reasons", "\"I never did ask you about your reasons,\" he says. \"I'm not asking now. I'm only mentioning how well I've done.\"" }, { nil, "He doesn't ask you what you were lying awake about. He moves the pot a bit nearer to your feet." } },
	{ { "Take the watch, and let him sleep", "He's gone before you've finished saying it, sitting up, with his mouth open. You look at some trees until it gets light. You find out why it's better if somebody's up. It's that it might as well be you.", 3, { insight = 3 }, "shan" },
	{ "Ask him to sing it properly", "He looks both ways, like a boy at an orchard wall. Then he sings it. It's dreadful. Vesh says, \"Is it dying?\" in her sleep, and Yezi smiles without opening her eyes. She knows the words.", 2, { insight = 2 }, "shan" },
	{ "Sit there, and don't say anything", "It gets a bit less dark, and then a bit less. A bird says one thing. \"There,\" says Halden, as if you had both been working on it.", 1, { insight = 3 }, "shan" } } },

{ "boots", 5, "Somebody Else's Boots", [[You wake up, and your boots have gone.

Vesh's got them. She's sitting with her back to you, and she's got one of them upside down between her knees, and a mouthful of nails.

"You walk on the outsides," she says, round the nails. "I could follow you across a stone floor. I could follow you in the dark. I've been listening to it for a month, and it's driving me out of my mind."

You say that you're sorry.

"It's how somebody walks when they think they're going to be told to move." She bangs one in. She's cut a piece off her own quiver, for the sole; you can see where it came from. She doesn't look up.

{m}

"There," says Vesh. She holds it up to the light, and squints along it. "Now you're nobody in particular. If you were anybody else I'd have charged you."]],
	{ { "c:village_tracks|Go along the first few in your socks", "\"And then you go and take them off,\" she says, \"and walk about in somebody's garden in your socks.\" She's quiet for two nails. \"That was all right, that was.\"" }, { "bad", "\"There were people running from you, back there,\" she says. \"I read it, when we came past after. They'd got their children by the wrists.\" Bang. \"I'm not saying anything. I'm saying that I can read.\"" }, { "good", "\"People come out to look at you, after you've gone past,\" she says. \"Did you know? I see where they've stood. They come right down to the gate.\"" }, { nil, "\"I had a brother who walked like that,\" she says. It's the first that you've heard of a brother. She bangs in two more, and you don't hear any more about him." } },
	{ { "Walk up and down for her", "You go as far as the tree, and back. She listens with her head on one side. \"Again,\" says Vesh. You do it six times. On the sixth she nods, and she looks so pleased that she has to go and shout at the fire.", 1, { body = 1 }, "riv" },
	{ "Ask who told her to move", "She takes the last nail out of her mouth, and looks at it. \"Everybody,\" says Vesh. \"So I got good at being gone first.\" She chucks you the boot. \"I haven't felt like it lately,\" she says. \"It's a nuisance.\"", 2, { insight = 4 }, "riv" },
	{ "Mend her quiver, while she isn't looking", "You're bad at it. You do it with string. She finds it at breakfast, and turns it round and round. She doesn't undo it. All that week, whenever she reaches back for an arrow, you hear her swear at the knot.", 3, { insight = 2 }, "riv" } } },

{ "aunt", 5, "A Letter to an Aunt", [[Yezi's writing to her aunt. She does it every tenth day, on her knee, with a proper brush.

"She hasn't got an aunt," Vesh tells you, not very quietly.

"I am aware of that," says Yezi.

It's so that there'll be some, she says. If the sect sends somebody to look through her desk, there ought to be letters. So the aunt's got a house, with a plum tree, and she's got a bad hip, and views. She disapproves of ferries. By now there's a neighbour as well, who plays the flute, and things have been getting rather warm between them.

{m}

She blows on the ink. She looks at what she's put, and you see her not like it.

"It's only that I've run out of things for her to say back," says Yezi. "She always asks if I'm eating. I put that in every time. I don't know what aunts say after that."]],
	{ { "c:stonegate_departure_baifeng|by yourself", "\"I told her what you said, about it being eight years,\" says Yezi. \"She thought that it was forward of you. She's thinking about it, though.\"" }, { "c:stonegate_departure_baifeng|pay it back", "\"She wants to know if it's been paid yet,\" says Yezi. \"I've said that we're still working out the sum.\"" }, { nil, "She lets you see a page of it. You're in it. You're taller, and you've got a better coat." } },
	{ { "Write the aunt's answer for her", "You do it with your left hand, so that it'll look old. You put: I should think that you're tired, and it's all right if you don't win. You sign it with a plum. She reads it standing up. She folds it very small. The next day she tells you that your spelling's a disgrace.", 3, { insight = 3 }, "feng" },
	{ "Ask what the neighbour's called", "\"Mr Bo,\" says Yezi, at once. She's thought about it. By the time the fire's out you've got him a boat, and a wronged brother, and Vesh says that if he doesn't propose by the new moon she's going to go round there herself.", 1, { insight = 2 }, "feng" },
	{ "Tell her what yours used to say", "You tell her about the phone, and how it would ring on a Sunday. She'd say, is that you? as though it might not be. Yezi thinks about that. She picks the brush up, and puts it in. \"Is that you?\" she says, trying it. \"Yes,\" she says. \"That's very good.\"", 2, { insight = 3 }, "feng" } } },

{ "after", 16, "What You'd Do After", [[It rains so hard that you have to stop, and there's one rock, and it isn't a big rock. There are two people under it already. They move up.

One of them's a postwoman, with her bag on her knees. The other's a man who's walking home with a door. He's got it propped up at the front, and it's keeping off the worst.

"When it's all done with," says the postwoman. She's been looking at the rain for an hour. "When you've got there, wherever it is, and you've done it. What'll you do? The next day, I mean. In the morning."

"Hang this," says the man. He doesn't have to think. "And then I'll go out of it, and come in again."

She'd like to get a letter. She's carried about forty thousand. She'd like to be sitting there with her boots off, and hear somebody else come up the path.

{m}

The rain goes on. Somebody's elbow is in your ear. You'll never see either of them again, and you all know it, and it makes it a good deal easier to ask.]],
	{ { "v:cxx_home2", "\"You've been home, and come away again,\" says the postwoman, to you. She's only looking at your boots. \"I can always tell. They face both ways.\"" }, { "v:cxw_away1", "\"You go last,\" she says to you. \"You look as if you'd had a river, once, and somebody talked you out of it.\"" }, { nil, "\"You go last,\" she says to you. \"Yours'll be odd.\"" } },
	{ { "'I'd have people round to dinner.'", "\"Which people?\" says the man with the door. You start to count, and you go on for longer than you'd thought. By the time that it stops you've got a table, and a yard, and he's told you which side to put the hinges. It's a good house. It'd take about a week to build.", 4, { insight = 3 } },
	{ "'I'd go home. Only to see.'", "Nobody says anything. Then the postwoman gets out a pencil, and asks how one would write to you there. You tell her. She puts down all of it, the number, and the street. \"I don't do that round,\" she says. \"But I'll ask.\"", 1, { insight = 4 } },
	{ "'I don't know. I never got that far.'", "\"No,\" says the postwoman. \"I made mine up just now.\" The man looks at the pair of you with real disgust. \"I've had mine for years,\" he says, and he pats the door.", 0, { insight = 4 } } } },

{ "salt", 16, "The Matter of the Salt", [[It's about salt. It really is, to begin with.

They're drovers, the two of them, and they've been married for forty years. They'd seen you going by in the dusk, and they'd shouted that there was plenty.

"You've put it in twice," says the wife.

"I have put it in once," says her husband, "and then I put in some more."

Ten minutes later they're both on their feet. They've been walking since before it was light. It isn't about salt any longer; it's about who said that there'd be a bridge, and who always has to be right, and how it is that some people can eat a thing without a word of thanks since the year of the big snow. She says that she never asked anyone to cook for her in her life. He says no, that's just what he means.

{m}

It goes quiet, the way it does when somebody's gone a step further than they'd meant. The bullocks have all turned round to look. You're sitting there with a full bowl on your knee.]],
	{ { "bad", "\"And we've got that one here,\" she says, pointing at you with the spoon, \"that everybody's told us about, down the valley, and I said that we should ask them over, and I'm beginning to think that you put the salt in out of fright!\"" }, { nil, "\"Well, ask somebody who's got no side in it!\" she says, and she points at you with the spoon. \"Go on!\"" } },
	{ { "Eat it. Have some more", "It's like a mouthful of the sea. You finish it, and you hold your bowl out. Your eyes are running. They're both watching you do it. It's the wife who goes first, down her nose; and then he has to sit down.", 2, { body = 1 } },
	{ "Tell the husband that he's right", "He'd got his mouth open for the next thing, and he shuts it. She goes off and stands by a bullock. After a bit she comes back, and holds out her bowl to him, and says something to it. \"What?\" he says. \"I SAID IT'S GOOD SOUP,\" she says. \"It isn't,\" he says. \"It's got far too much salt in it.\"", 1, { insight = 2 } },
	{ "Tell the wife that she's right", "He puts the spoon down. He looks old. She sees it as soon as you do. \"It's not that bad,\" she says. She gets it down her, all of it, scowling at him over the rim. When you go by them in the morning he's asleep on her shoulder, and she's holding an egg, very carefully, for when he wakes up.", 1, { insight = 2 } } } },

{ "again", 17, "Would You Do It Again", [[There's a woman who mends the road. She's got a brazier, and a heap of stones, and a hammer, and she's still at it when it gets dark. She doesn't look round.

"Would you do it again?" she says.

You ask her what.

"Any of it. I've been thinking. I look at a rut, and I can tell you what was in the cart. He stopped here. He went round that. I can't ever tell if he was sorry." She turns a stone over, and hits it. "So I thought that I'd ask the next one who came by."

{m}

She's got a kettle on. She pushes a bucket over to you with her foot, for a seat.

"You don't have to have an answer," she says. "I only wanted to see if you'd stop and look back."]],
	{ { "v:cxt_seized1", "\"There was a time when we were all down on our knees,\" she says. \"Five months of it. I had a mile of road to do, and I did it like that. I've often wondered who that was.\" She's got her eye on you. \"I got a very good finish on it.\"" }, { "v:cxt_broken1", "\"There was a chair somewhere that had stood for ten thousand years,\" she says, \"and somebody was in the room with it for one afternoon. It put a crack in my road from here to the river. I'm not complaining. It's work.\"" }, { "bad", "\"You've come up from the valley,\" she says. \"I know what they say about you, down there. And you walked round my wet patch. I don't know what to do with the two halves.\"" }, { "good", "\"You keep stopping,\" she says. \"I've been watching you come, since noon. You stopped for the lame dog, and you stopped for that old man's hat. I just want to know if you know that you're doing it.\"" }, { nil, "\"You go straight down the middle,\" she says. \"I don't get many. They're either very stupid, or they've thought about it.\"" } },
	{ { "'Yes. I'd do it the same.'", "She looks at you then. She takes a good long time over it. \"All right,\" she says. She gives you the other hammer. \"Then you can do as far as the post.\"", 0, { insight = 4 } },
	{ "'Not all of it. No.'", "You say which bit. It takes you a while to get it out. She doesn't tell you that it's all right. She fills up your cup. \"I went back once,\" she says. \"To see if I could put something right. It was all just grass.\" She gives you a stone to hold. It's warm, from the fire.", 3, { insight = 4 } },
	{ "'I don't look back. It slows you down.'", "\"No, it doesn't,\" she says. \"I do it all day.\" She picks up the next stone, and turns it round to find the place. \"That's just what people say when there's something on the road,\" she says.", -1, { insight = 3 } } } },

{ "dream", 18, "What You Said in Your Sleep", [[You wake up standing. You've got somebody by the front of the shirt.

It's the old groom. It's his stable; he lets people have the straw for nothing, if it's wet. He's just waiting. He's got his hands held out from his sides, open, so that you can see there's nothing in them.

"There we are," he says.

You let go. All along the wall there are people sitting up, with straw in their hair. They're very carefully not looking at you. One of them's got a small boy, and she's put her hand over his ears.

{m}

"You've been at it for about an hour," says the groom. "I thought that you'd get to the end of it by yourself. They do, mostly. Then you started to say please."

It's still dark. It's raining a little, on the roof, not on you. Your hands won't stop. He gives you the end of a halter to hold. There's a horse on the other end, a big one, and it's warm.]],
	{ { "v:cxf_open1", "You can still smell it, that cold, like the inside of a stone. You'd had the door open again. You'd been trying to tell it that you were sorry." }, { "v:cxf_self1", "You had been a river again. You'd been looking everywhere for your feet." }, { "v:cxt_seized1", "You'd been back in the chair. They had all been kneeling, and you had said get up, get up, and none of them had got any faces." }, { nil, "It was the floor. It's always the floor, giving way, and the long bit afterwards. This time you'd had hold of somebody's hand." } },
	{ { "Tell them what it was", "It sounds stupid, out loud. It sounds like nothing. Nobody says that it's nothing. \"I get one about a staircase,\" says a man with a tray of combs. \"I get geese,\" says the small boy. It goes all the way down the wall. Around four o'clock you find that you've been asleep on somebody, and you never do find out who.", 3, { insight = 3 } },
	{ "Say that you're sorry about the shirt", "\"It was a bad shirt,\" says the groom. He looks at the front of it. There are four holes there, in a row. He says that they'll let the air in. \"I had them off a sergeant, last week,\" he says. \"He got the other side. I'm very nearly even.\"", 2, { insight = 3 } },
	{ "Stand there with the horse until it's light", "It's got its chin on your shoulder. It weighs about as much as a trunk. Whenever you start to shake it breathes out, down your neck, as if to say that it's heard all that. In the morning the groom won't take anything. \"You held my horse,\" he says.", 0, { insight = 3 } } } },

{ "birthday", 19, "A Candle in a Turnip", [[It just comes out. You're doing up a strap, and you say, "I think that it's my birthday."

There's a family at the next fire. They're moving house, and they've got it all with them, on a cart, with a grandmother on top. They all stop.

You've been counting, on and off. You might be a week out. You'd be thirty-six. You were thirty-five, and you'd got a cake in the fridge, with a price on it, and then you'd got a white room.

"And you're telling us at supper?" says the mother. She's known you for about ten minutes.

There's a sort of a scuffle. You get sent to look at the view. There isn't one, it's dark. Behind you there's whispering, and something falls in the fire, and the grandmother says a word.

{m}

When they let you turn round, there's a turnip. It's got a candle stuck in the top. It's leaning. There are five children behind it, in a row, in order of size.

"You blow it out," you tell them. "And you wish for something. And you're not allowed to say."

"Why ever not?" says the smallest. They all look at the turnip with a good deal more respect.]],
	{ { "v:cxx_home2", "You had one while you were back there. Nobody had known. You'd bought yourself a bun." }, { nil, "\"What do they usually have?\" somebody hisses. \"I don't know! Food!\"" } },
	{ { "Wish for something", "You shut your eyes. You'd thought that you would have to look for one, and it's right there at the front. It goes out in one. \"Did it work?\" says the smallest. You look at them all, with their faces lit up from underneath. You say that you think it might have been going for a while.", 3, { hp = 1 } },
	{ "Let all of them have a go", "You light it again six times. One of them wishes out loud, he can't help it; it's for a dog. The mother takes nearly a minute. The grandmother has it brought up to her on the cart, and blows so hard that the turnip goes over, and she won't tell anybody what it was.", 4, { hp = 1 } },
	{ "Ask them when theirs are", "They all shout at once. It's a good while before you see that there's one of them who hasn't. She came with the cart, she tells you; they found her under it, and nobody knows. She says that it doesn't bother her. \"You can go halves on this one,\" you say. She looks at the turnip for a long time. \"Which half?\" she says.", 4, { insight = 3 } } } },

{ "list", 22, "The List", [[He used to be a schoolmaster. He's got a very small fire, very well laid, and he's writing something by it, on his knee, with a proper brush.

You'd thought that it was a diary. It's names.

"It's only the ones that I'm sure of," he says. He turns it round to let you see. "People do one thing for you, on a road, and then you go round a corner. I'm seventy-four. I thought that I'd go round again, the other way, and say so." There's an innkeeper there, who once took down his cups. There's a man with a goose. There's a girl with a kite, eight, no name, and he's left a space. She'll be fifty by now, he says.

{m}

"I used to tell the children that you can't thank everyone," he says. He blows on the page. "I expect that I was busy."

About a third of them have been ticked. By some of them there's a small, neat cross, and he's put the flowers that he took.

He holds the brush out to you. There's some room left at the bottom.]],
	{ { "bad", "There's a second page. He didn't mean you to see it. It's the ones that he ought to say sorry to. It's longer. \"I'm doing those first,\" says the schoolmaster. \"I don't know if you've ever thought of it. It's a good deal of walking.\"" }, { nil, "There's somebody there called Kettle. You ask. \"An old woman at a toll-house,\" he says. \"I never got her name. She'd got the water on.\"" } },
	{ { "Put in somebody of your own", "It takes you about a second. You write it down, and you sit there, and then you've thought of another. In the end you have to turn it over, and go up the side. \"I'll look out for them,\" says the schoolmaster. He means it.", 4, { insight = 4 } },
	{ "Put him in", "\"You can't put me,\" he says, \"I haven't done anything.\" You say that he let you sit down. He looks at it. Then he takes his smallest brush and he writes yours in, underneath, and puts a little line under it. \"I've left it wet,\" he says. \"It'll want a day or two.\"", 4, { insight = 3 } },
	{ "Give him the brush back", "\"No,\" says the schoolmaster. \"It's harder than it looks.\" He doesn't seem to mind. When you wake up he's gone, very early, the other way. He's torn you off a clean sheet, and left it under a stone.", 0, { insight = 3 } } } },

{ "map", 24, "The Mapmaker", [[She's got it spread out on the ground, with a boot on each corner.

She's never been anywhere, she says. She's got a bad hip. She sits at the side of the road, and she asks people where they've been, and gives them some soup, and puts it in. It isn't like a real map. There aren't any borders on it, and north's more or less where she was sitting. There's a big brown ring. "That's a lake," says the mapmaker. "No, it isn't. I put my cup down."

"Go on, then," she says. She licks the pencil. "From the beginning."

So you tell her. It takes most of the night. There's a line that goes through all of it. It goes back on itself. It goes round in a circle, twice. It's got a sort of a knot in it.

{m}

"I had a man here who made real ones," says the mapmaker. "For a king. They were beautiful. You could have framed them." She wets her thumb, and she gets a crumb off the mountains. "He asked me the way to the privy."]],
	{ { "v:stonegate_hub", "There's a small duck, up in one corner. That's Stonegate. You'd told her about the bucket, and she's put that in as well." }, { "v:cxw_away1", "Your line comes in from the side. It starts at a river, a long way off, by itself. She's done that part in a different pencil. \"I had to guess at that bit,\" she says. \"I put in some fish.\"" }, { nil, "It starts with a hill, and one dot. There's nobody else on that part of the paper at all." } },
	{ { "Show her where she's gone wrong", "\"That's never west,\" you say. You have to get the lantern. A carter comes over to be right about it, and then there's his wife, with a ruler. By midnight there are four sets of handwriting on it, and it's no use to anybody else in the world.", 2, { insight = 4 } },
	{ "Ask what's past the edge", "\"I've got some more paper,\" says the mapmaker. She shows you. She's been sitting on it, to keep it flat. There's a good deal of it. \"You'll be back this way,\" she says. \"Or somebody will.\"", 2, { insight = 4 } },
	{ "Look for the other lines, near yours", "There are hundreds. You hadn't seen them for looking at your own. They come in, and they run along beside it for an inch or two, and then they go off to wherever it was that they were going. There isn't one bit of yours that hasn't got somebody next to it. \"Everybody says that,\" says the mapmaker. \"They always think that they were by themselves.\"", 3, { insight = 3 } } } },

{ "last", 31, "Nobody Mentions It", [[Nobody mentions it. You all know. It's in how carefully everyone's washing up.

Hobb's made the good soup. He's used all of it, the last of the ginger, and that bit of dried fish that he brought from the salt. He says that it wouldn't have kept. Teng's sharpened everything. She's done the arrows, and the knives, and she's got hold of Lark's hairpins.

You can hear the whole camp doing it, all the way down the hill, hundreds of them, being busy.

They're not yours, these people. They've got a pump to see to, and a bench, and somebody's mother. There's one of them you met last winter, and there's one you met on a Thursday. They've come this far, and by the end of the week they'll all have gone home. There's a place on the log, between two of them. You've been standing up. They've just each moved over by about an inch.

"Well," says Hobb, after a while.

"Don't," says Teng.

"I was only going to say that there's some left."

So you all have some more.]],
	{},
	{ { "Tell them what they've been to you", "You make a mess of it. You start in the wrong place. You get as far as the first bowl of soup, and you have to stop. \"Yes,\" says Hobb, \"we know,\" and blows his nose; and Teng says, \"I didn't! Go on, what about the soup?\"", 4, { hp = 1 } },
	{ "Say that you'll see them at breakfast", "\"What are we having?\" says Lark. \"Porridge,\" says Hobb. He thinks. \"I've only the one onion.\" \"Then we'll want eggs,\" says Ansel, and he writes it down. It's on a list now. You all feel a good deal better.", 3, { hp = 1 } },
	{ "Take the first watch, and the second", "You sit up. They all say that they won't sleep, and they're gone in ten minutes. There's nothing out there. You keep the fire in. You think: it's just so that there'd be somebody up. And about two in the morning there's a rustling, and Lark comes and sits down, and doesn't say anything at all, and she's asleep again before you've thought of an answer.", 3, { insight = 4 } } } },
}
T.EVERY = 6          -- chapters of your own road between one night and the next
T.ON = { "You're up before the sun, and nobody talks much until the first hill. Then you're in {b}.", "It's another two days to {b}. Somebody hums for most of it.", "You bury the fire, and shake out the blankets, and go on. By the end of the week you've come to {b}.", "In the morning it's all as it was. It's only that you're walking a bit closer together. That's how you come to {b}.", "You go on to {b}. Nobody says anything about last night. Somebody's put a better strap on your bag.", "Nobody's lost, and nobody's bleeding, and there's a road. It takes you to {b}." }

-- ═════════════════════════════════════ 3. daily life: what the tabs did since the story last looked. {x} is the name of it
T.LIFE = {
	realm = { crew = { "\"You've changed,\" says Vesh. She walks all the way round you. \"You're the same size. You just take up more.\" It's {x}, you tell her. She says that it'll be murder on your boots.", "You've come up into {x}, and you'd meant to mention it. You don't need to. Halden had put a second blanket away, that you used to need, and he'd never said a word.", "It's {x} now. You crack a cup, picking it up. Then you crack another. For three days Yezi hands you things as though you were a small child, or a very large one." },
		alone = { "You're not used to it yet. It's {x}, and there's more of you than there was. You keep ducking under doors that you'd have cleared by a foot.", "Dogs have started to get up when you go by. They don't bark. It's {x}, and they noticed before you did.", "You sleep less, since {x}, and you hear more. There's a mouse in the wall of every inn in the world." } },
	house = { crew = { "You've got a house. It's the {x}, and it's a long way behind you, and you've told them all about it. \"And there's a door?\" says Yezi. There's a door. Vesh wants to know which way it faces.", "There's a letter about the {x}. They want to know where you'd like the shelves. You all have a view on it. It's the most peaceful argument that you've had for a month." },
		alone = { "You've got the {x} to go back to, these days. You find that you think about it at odd times: which step creaks, and if anyone's shut the window.", "Someone at an inn asks where you're from. You've got your mouth open to say one thing, and you hear yourself say the {x}. You walk on it all the next day, that word, from." } },
	pets = { crew = { "There are more of you than there were. It's {x}, and it's decided that it belongs to Vesh. Vesh says that she doesn't care for animals who follow people about. She's saved it the fat off her dinner.", "{x} won't walk behind Halden. It goes in front, and sits down, and waits for him, and looks at the sun. He's started to apologise to it." },
		alone = { "You've got company, now: {x}. It's had a good look through your bag. It's slept on your hat. It seems to think that it's you who has been taken in.", "{x} is ahead of you on the road. It stops at every bend, to see if you're coming. Nobody's done that for you for a long time." } },
	weapon = { crew = { "Vesh's had a look at it. It's called {x}, and she turns it over, and tries the weight, and sniffs it. \"Well, somebody loved it,\" she says. She gives it back to you the right way round.", "You're still getting used to {x}. You catch it on a branch. You catch it on Halden. \"No, no,\" he says, \"it's I who should look where you're going.\"" },
		alone = { "It hangs differently, {x}. You've had to learn how to sit down again. An old man on a wall watches you go through a gate with it, and he says, \"New, is it?\" quite kindly.", "You keep putting your hand down to see if {x} is there. It always is. You think that by the winter you'll have stopped." } },
	jobs = { crew = { "You've been picking up work, wherever there's any. You come back in the evenings with sore hands and a few stones, and Halden's kept you some. \"What was it today?\" he says. He really wants to know. It was buckets.", "Between one place and the next, you've been earning your keep. Yezi has never had a job. She asks you a great many questions about it. She'd like to know who tells you when you can stop." },
		alone = { "You've been working, in between. It isn't the sort of thing that gets into songs. You've carried, and swept, and somebody's grandmother paid you in pears. You sleep like a stone, and you've got enough for the road.", "They know your face, now, at a few back doors. \"Oh, good, it's you,\" says a cook, and she gives you the heavy end. You're surprised by how much you like it." } },
	sect = { crew = { "So you've gone and joined the {x}. Yezi wants to know everything: who keeps the keys, and if they count the spoons. Vesh wants to know if you've got to wear the hat.", "The {x} has written to you, about your duties. Halden reads it over your shoulder. \"They've spelt 'obedience' wrong,\" he says, \"so I should think that you'll be all right.\"" },
		alone = { "You belong to the {x}, these days. It's got a handshake. You keep forgetting which hand.", "Somebody sees the mark of the {x} on your sleeve, and moves up for you on the bench. You're not sure if it's respect. It's a good seat, though." } },
	pills = { crew = { "You smell of it, they say. You've been at the furnace again, and it's in your hair. You've got a dozen little pills to show for it, rolling round in a box. Vesh has tried one. She's not blinked since Tuesday.", "Your last batch went off with a bang. You've got no eyebrows. Everyone's being very good about it. Yezi lends you her pencil." },
		alone = { "Your fingers have gone yellow, from the herbs. You've been making pills, whenever you can get a fire that keeps still. The first lot could have been used on a road. These ones you'd very nearly swallow.", "You stop to look at a weed, and you know what it's called, and what it's good for, and what it'll do to you if you're greedy. It used to be only a lot of green." } },
	forged = { crew = { "You've been forging. Halden's got the first one that came out right, on a bit of cord round his neck, and nobody's told him what it was meant to be. He thinks it's a duck.", "There's a burn on your arm in the shape of a pair of tongs. Vesh thinks that it's the best thing about you." },
		alone = { "You've got a hammer blister in a new place. You've been at somebody's forge again. You like how it won't let you think about anything else.", "Things turn out a bit straighter than they did, off the anvil. There's an old smith who used to wince. The other day he only looked away." } },
}

-- ═════════════════════════════════════ the works
local ACTS = { [4] = true, [5] = true }; for a = 16, 33 do ACTS[a] = a ~= 30 and a ~= 17 end
local function actOf(s, id) return tonumber(tostring(id or s.id):match("^a(%d+)_")) or tonumber(s.act) end
-- acts 4 to 15: are the three of the first journey on the road with you? From act 16 nobody is; it only says that this is a road, with fires on it
function T.crew(G, st)
	local a = st and actOf(st); if not a or not (ACTS[a] or st.id == "a17_entry") or st.arcTitle then return false end
	local v = G.storyFlow and G.storyFlow.visited or {}
	if a < 16 and (not v.road_day1 or v.cxw_blood1 or v.path_world_outside or v.world_crisis_1) then return false end          -- part 83: the three of them go home from the palace steps
	if a >= 16 then return true end
	local dead = F(G).voiceKilled; if type(dead) == "table" then for w in pairs(dead) do w = tostring(w); if w:find("Halden") or w:find("Vesh") or w:find("Yezi") then return false end end end
	return true
end
-- who you've sat with: { riv = n, shan = n, feng = n }, and the one you've sat with most
function T.bond(G)
	local b, f = { riv = 0, shan = 0, feng = 0 }, F(G)
	for _, n in ipairs(T.NIGHTS) do for j, c in ipairs(n[6]) do if f["nt_" .. n[1] .. "_" .. j] then
		if not c[5] then continue elseif c[5] == "all" then for k in pairs(b) do b[k] += 1 end else b[c[5]] += 2 end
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
	eastern_road_day1 = { "^stonegate_departure" }, eastern_road_day2 = { "^eastern_road_village$" }, a17_entry = { "^mn_a16_3$" }, a22_entry = { "^mn_a21_3$" }, a23_entry = { "^mn_a22_3$" }, a24_entry = { "^a23_exit", "open" },
	a32_entry = { "^pm_rest_a31", "last", "^a31_exit" },
}
local OPEN = { birthday = true, list = true, map = true }
local BARE = { [18] = true, [23] = true, [24] = true, [28] = true, [29] = true, [32] = true }          -- salt, glass and sand: no trees to sit under
function T.seam(fromId, id) local s = T.SEAMS[tostring(id)]; return s and (tostring(fromId):match(s[1]) or s[3] and tostring(fromId):match(s[3])) and s or nil end
T.LEAD = { "It gets dark before you're there. There's a light, a little way off the road.", "You see the smoke first, and then you see who's under it.", "You're still a few miles short when your feet stop." }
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
	local gone = kind == "last" and type(f.voiceKilled) == "table" and (f.voiceKilled.Hobb or f.voiceKilled.Teng or f.voiceKilled.Lark or f.voiceKilled.Ansel); if gone then return nil end          -- no supper with somebody missing that nobody mentions
	for _, n in ipairs(T.NIGHTS) do
		if not f["nt_" .. n[1]] and actOf(b) >= n[2] and (n[2] >= 16) == (actOf(b) >= 16) and (n[1] == "last") == (kind == "last") and (kind ~= "open" or OPEN[n[1]]) then
			f.ntSeam = seam and true or nil; f.ntLead = ret and T.LEAD[(tonumber(f.ntN) or 0) % #T.LEAD + 1] or nil
			f["nt_" .. n[1]] = true; f.ntAt = N; f.rdTo = id; f.ntN = (tonumber(f.ntN) or 0) + 1
			return "nt_" .. n[1]
		end
	end
	return nil
end
T.ONS = { "You bury the fire, and shake out the blankets, and go on.", "Nobody says anything about last night. Somebody's put a better strap on your bag.", "In the morning it's all as it was. It's only that you're walking a bit closer together." }
T.LATE = { "They've gone, by the time that you're up. They've left you the kettle, with something in it.", "You go one way in the morning, and they go the other. You all wave. You go on doing it for longer than you'd need to.", "You never did ask what anybody was called.", "You're up before the sun, and it's a mile before you find that somebody's put bread in your pocket.", "You look back from the top of the rise. There's a bit of smoke, and you can't see who it belongs to any more." }
T.LATEON = { " Then you're in {b}.", " It's another two days to {b}.", " By the end of the week you've come to {b}." }
function T.on(G, st)
	local n, a = tonumber(F(G).ntN) or 1, actOf(st)
	local function to(l) return (l:gsub("{b}", function() return require(RS.XianScene).placeName(st.location) end)) end
	if a and a >= 32 then return T.ONS[1] end          -- the morning of the last day: nobody has gone home yet
	if a and a >= 16 then return T.LATE[n % #T.LATE + 1] .. (F(G).ntSeam and "" or to(T.LATEON[n % #T.LATEON + 1])) end
	if F(G).ntSeam then return T.ONS[n % #T.ONS + 1] end
	return to(T.ON[n % #T.ON + 1])
end

local function lifeNow() return {} end
-- what has changed in your life since the story last looked. The systems it looked at are gone; new ones can report here: return kind, name
function T.news(G) return nil end
-- a line for the way there: what you've been doing, or something you carry. Never two in a row, and each of them once in a life
function T.step(G, fromId, id, STEPS)
	local f = F(G); f.thread = nil; f.thN = (tonumber(f.thN) or 0) + 1
	local a, b = STEPS[fromId or ""], STEPS[id]
	if type(f.thLife) ~= "table" then f.thLife = lifeNow(G) end
	f.thHad = type(f.thHad) == "table" and f.thHad or {}; for _, x in ipairs(T.has(G)) do f.thHad[x[1]] = f.thHad[x[1]] or f.thN end          -- a thing has to have been yours for a while before you've "still" got it
	if a and a.night or b and b.apart then return nil end          -- part 95: nobody from the long road walks on a road of its own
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
-- the last chapter: who writes to you from the first road, and what came all this way in your bag
local LAST = {
	riv = "There's a letter from Vesh. It's one line. She's slept in the same bed, it says, two nights running, and she left her boots by it, and she went out, just to see, and came back, and there they were.",
	shan = "Halden's written, on the back of a hymn. He's got his stove. It's a big one, with a bench round it. Every year there's somebody new who's afraid of him, for about a day.",
	feng = "There's a card from Yezi, in very small writing. She's got a door that isn't locked on either side. She had it put in specially. People keep telling her that it's come open.",
}
function T.last(G)
	local out, l = {}, T.has(G)
	local b, best = T.bond(G); local dead = F(G).voiceKilled
	local name = { riv = "Vesh", shan = "Halden", feng = "Yezi" }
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
