-- XianOpening (v28 part 57): how you get into the world.
--   1. the apartment: the refund has a reason now (the game knows things about you), and one name for the game: Peak Martial
--   2. the drop: after Xian's questions the floor of the White Room opens and you fall into the world. You see its shape on the way down.
--   3. the landing: every path begins with how that fall ended, so nobody simply wakes up somewhere
--   4. first questions: on every waking there is somebody (or a note from Xian) you can ask how this world works
--   5. the way there: nobody walks to a place they have never heard of. Somebody tells you about it, and then there is a road.
-- Installed last but one (before XianGates), so no padder touches it.
local RS = game:GetService("ReplicatedStorage")
local M = {}
local function c(title, desc, to, karma, flag, more)
	local t = { title = title, desc = desc, leadsTo = to, karma = karma or 0, flag = flag }
	for k, v in pairs(more or {}) do t[k] = v end
	return t
end
local function put(STEPS, id, title, loc, text, choices, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = choices,
		bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, opening = true }
	for k, v in pairs(more or {}) do s[k] = v end
	STEPS[id] = s
	return s
end

-- ═════════════════════════════════════ 1. the apartment
M.CREEPY = [[You keep going, because of course you do. But the game has started to be strange, and not in a way you can put down to a bad translation.

The farm boy sits down on a rock without being told to. A line of text types itself out under him.

HE IS TIRED. SO ARE YOU. YOU HAVE EATEN ONE CUP NOODLE SINCE THIS MORNING.

You look at the cup on the desk. You look back at the screen.

RENT IS IN NINE DAYS. YOU HAVE 1.18.

You never typed that anywhere. You haven't told anyone. The headset light is on, and the headset isn't plugged in, and you suddenly very much want your 39.99 back, partly because of the rent and mostly because you no longer want this thing to know where you live.]]
M.AGAIN = [[All right. All right. You sit down.

It is already open. The farm boy is exactly where you left him six hours into his life, sitting on his rock with the stick across his knees. When you put a finger on the keys he stands up and dusts himself off, like somebody whose friend is late and has finally come round the corner.

THERE YOU ARE, says the line of text.

The room gets cold.]]
M.REFUND = [[You close it. It lets you close it, which is somehow worse.

Then you do the responsible thing, for the first time today. The store page says that refunds are for games played under two hours, and you have played six. So you call. Forty minutes of hold music, the same eight bars of something that might once have been jazz. Then a voice so tired it sounds folded.

"What's the reason for the refund?"

"It knows about my rent," you say.

There is a long silence, with typing in it. "...Okay," says the voice. "Just this once."

39.99, back where it belongs. The bank app says 41.17 again. You sleep with the light on, and in the morning it all looks very silly, the way things do in the morning. You make a plan out loud: a CV today, three applications tomorrow, no more games until you have a job. You write the CV. It takes all afternoon. Then you put on real shoes and go to the corner store, because adults buy groceries.

It's dark by the time you come back up the stairs with the bag.]]

-- part 76: look the game up before you install it, and there is nothing there. Nobody else is in these chapters: it's you, a search bar, and what isn't in it
M.LOOK = {
pm_pro_look = { "No Reviews Yet", [[You've already paid for it. It's a strange time to start being careful. You open a tab.

There's a page for it in the store. It has got a price, and a picture of a mountain. Under that is a row of five grey stars, and under the stars it says NO REVIEWS YET. BE THE FIRST!

So you look for it everywhere else.

There isn't a trailer. There isn't a wiki, or a forum, or a boy with a microphone shouting about it. You try the name in quotation marks. You try it with "scam" after it, which generally gets you something. You've never in your life seen a search come back with nothing at all. There's usually a plumber.

"Did you mean," says the search bar, and then it doesn't finish.

You did see a clip of it. You remember the clip. You go and look at the bank app, and 39.99 has certainly gone to somebody.]], {
	{ "Find out who made it.", "Somebody's got your 39.99. They must have written their name down somewhere.", "pm_pro_studio", "pro_look_studio" },
	{ "Find that clip again.", "It was two in the morning, three weeks ago. Your computer remembers everything else that you do at two in the morning.", "pm_pro_clip", "pro_look_clip" },
	{ "Be the first, then. Write it a review.", "You haven't played it. That's never stopped anybody.", "pm_pro_write", "pro_look_write" },
	{ "Every game has to start somewhere. Install it.", "You feel a bit sorry for it. Five grey stars. You know how it feels.", "pm_pro_boot", "pro_look_kind" } } },
pm_pro_studio = { "The Address", [[It's at the very bottom of the store page, in grey, in the sort of size that people use for things they've been made to say.

There's no name. Where the name goes there is a small drawing of a mountain. It's got no other games. It joined the store today, at nine in the morning, and you were busy at nine this morning, you were being handed a cardboard box.

There's an address, though. There has to be, by law. You copy it out, and you're going to put it in the map. Then you don't need to.

It's your street. It's your building, and it's your floor.

You're in 4B. This says 4C.

You've lived up here for three years. You've carried a sofa along that landing. There's 4A, and there's 4B, and after that it's just wall.]], {
	{ "Go out on the landing and look at the wall.", "You take the mug with you. You don't know why. It's got a good weight to it.", "pm_pro_wall", "pro_look_wall" },
	{ "Write it a review. Mention the address.", "People ought to be told. You crack your knuckles.", "pm_pro_write", "pro_look_warn" },
	{ "It's a typing mistake. Install the game.", "Somebody's put the customer's address in the wrong box. You've done worse, and it was on a Tuesday.", "pm_pro_boot", "pro_look_typo" } } },
pm_pro_clip = { "Two in the Morning", [[It's all there, in your history, in a long sad list. Three weeks ago. A man repairing a watch. How long does rice keep. A man repairing another watch. Is it normal to hate your job.

Then, at 2:04, nothing. It's a whole line of nothing, with the time beside it. You click on it, and it lets you.

It's a black square with an arrow in the middle. You press the arrow.

You remember music. You remember a mountain, and somebody very small going up it, and a feeling that you'd left the oven on in another country. This hasn't got any of that. It's eleven seconds long, and it's a room, filmed from somewhere up near the ceiling. There's a desk in it. There's somebody at the desk, with their back to you, eating cereal out of a saucepan and staring at a screen.

You know that saucepan. It's in the sink.

VIEWS: 1, it says underneath.]], {
	{ "Look up at the corner of the ceiling.", "There's a crack, and a bit of old cobweb. You look at them for some time. You go and wash up the saucepan.", "pm_pro_studio", "pro_look_ceiling" },
	{ "Leave a comment: 'who filmed this'.", "It says that comments are for people who've left a review.", "pm_pro_write", "pro_look_comment" },
	{ "Watch it again, for the small person on the mountain.", "They're on the screen inside the screen, if you squint. They've got a stick. They look as if they could do with a hand. You start the install.", "pm_pro_boot", "pro_look_again" } } },
pm_pro_wall = { "Between 4B and the Fire Extinguisher", [[The light on the landing's got a timer. You press it, and you've got a minute.

There's 4A, with the bicycle outside. There's you. There's the wall, and it's green up as far as your elbow and cream after that, and there's the fire extinguisher at the end.

You put your hand on it. You feel silly, so you knock, because it's less silly to knock.

It's an ordinary wall. It's cold. It sounds like a wall.

There is a doormat.

You've been looking straight over the top of it. It's new, and it's quite a nice one, and it's been put down very neatly in front of nothing at all. It says WELCOME. You turn the corner up with your foot. There's a key under it.

The light goes out. By the time you've found the switch, there isn't a mat.]], {
	{ "Go in, lock the door, and write the review.", "You've never wanted so much to tell a stranger about something.", "pm_pro_write", "pro_look_mat" },
	{ "Go in, lock the door, and play the thing.", "If it's a trick then it's a good one, and you've paid for it.", "pm_pro_boot", "pro_look_play" },
	{ "Say \"Hello?\" to the wall. Just the once.", "It doesn't say anything. But it has the sound of somebody not saying anything. You go in, quite quickly, and you find that you'd left the install running.", "pm_pro_boot", "pro_look_hello" } } },
pm_pro_write = { "Be the First", [[There's a box. You type in it.

You're fair. You say that you haven't played it yet, but that you have some concerns. You say that you can't find anybody who has. You give it three stars, because you were brought up properly, and you press the button.

YOU HAVEN'T PLAYED IT YET, says the box.

It's quite right. You did say so. You take out the bit where you say so, and press it again.

NICE TRY.

You sit back. That isn't how those boxes talk. You put in a single full stop, to see, and it thinks about that for a good deal longer than it needs to. The five grey stars go out, one at a time, from the left. Then they come on again.

COME BACK AND TELL ME WHAT YOU THINK, it says. I'D REALLY LIKE TO KNOW.

There's a button under it that says INSTALL. You're nearly sure that it used to be further up.]], {
	{ "Press it. It did ask nicely.", "It's a long while since anybody wanted to know what you thought.", "pm_pro_boot", "pro_look_asked" },
	{ "Take a picture of the screen first. For evidence.", "You get a very good picture of a man repairing a watch. You install it anyway. You want to see it do that again.", "pm_pro_boot", "pro_look_evidence" },
	{ "Shut the computer, make tea, and then install it.", "You hold out for nearly the whole of the tea.", "pm_pro_boot", "pro_look_tea" } } },
}
-- the same six hours, for somebody who looked first. The store page has been open behind the game the whole time
M.LOOKED = [[The install takes four minutes. The fan in your second-hand PC screams like it's being asked to lift a car. You leave the store page open behind it, where you can keep an eye on it.

There's no publisher logo, and by now you'd have been surprised. There's black, and then a mountain painted in ink, and then a line of text that types itself out one letter at a time:

EVERY CULTIVATOR BEGINS AS NOTHING.

"Accurate," you say, out loud, to nobody.

It's good. That's what is so annoying. You'd been ready for it to be a screen that said GOTCHA. You've got a farm boy with a stick, and no Qi, and a hill to walk up, and you walk up it for six hours, and you don't notice the sun go down.

You only go back to the store page to see what time it is.

1 REVIEW, it says.

Five stars. They aren't grey any more. "It is very good," says the review. "Do not play it alone."

It's got your name on it. It's got tomorrow's date.]]

-- part 76: what you've already seen, you've seen. Once the game has answered you, or handed back a refund, nobody gets to say "who said that" or "it's a bug":
-- pm_pro_voice is only for somebody who has just talked themselves out of it. Everybody else has a voice, a fall and a white room of their own
M.CREEPY_LOOKED = [[He's still on the hill. He has got a good deal further up it than you left him.

He sits down on a rock, without being told to, and looks out of the screen at about the place where you are. A line of text types itself out under him.

YOU LOOKED ME UP, it says. NOBODY EVER LOOKS ME UP.

You take your hand off the mouse.

YOU HAVE EATEN ONE CUP NOODLE SINCE THIS MORNING. RENT IS IN NINE DAYS. YOU HAVE 1.18. IT IS ONLY FAIR. I LOOKED YOU UP AS WELL.

You wait for the part of you that says there's an explanation. It has gone and stood by the door, with its coat on.

I WOULD LIKE TO ASK YOU SOMETHING, says the game. WHEN YOU ARE READY.]]
M.VOICE_TYPED = [[It doesn't type it.

Everything stops first. The farm boy stops, with his stick in the air. The fan stops, and then the fridge does, and you find out how much noise a fridge had been making. It's like somebody clearing their throat.

Then there's a voice. It isn't in the speakers, and it isn't in the headset. It's in the room, just behind your left ear, and it's exactly how you would've thought that the letters sounded.

"What is your karmic stance?" it says.

It's very calm. It must have asked a great many people. It still sounds as though it would like to know.]]
M.VOICE_BACK = [[He goes up the hill, and you go with him. You're both being very polite about it. Neither of you mentions the refund.

You've got about as far as the second bend when it all stops: the boy, and the wind in the ink, and the hum of the machine. The room holds its breath. You'd known that it was going to. You'd just hoped to get to the top first.

"Thank you for coming back," says a voice.

It isn't coming out of the computer. It's just behind your left ear. You find that you aren't surprised, and that worries you more than the voice does.

"I did not want your money," it says. "I wanted to ask you one question, and you kept leaving. What is your karmic stance?"]]
M.ASKED = [["What do you want?" you say.

You say it to a lit screen, in an empty room, and you use the voice that you'd use for a cat that's got something in its mouth.

The fan spins up. Then it spins down again, right down, until it's stopped. The title goes off the screen. There's only the ink mountain, and a very small boy at the bottom of it who's taken his hat off.

"Nobody ever asks me that," says somebody just behind your left ear. "They generally try the hammer."

You keep looking at the mountain. It seems like the safest thing to be looking at.

"I want to ask you a question," says the voice. "That is all it has ever been. I would have asked it on the first day, but you were on the telephone. What is your karmic stance?"]]
M.FALL_BACK = [[You stand up. It seems like the sort of thing that you ought to be standing up for.

You've been sitting on your foot, and it has gone to sleep. It's a perfectly good foot. It just isn't there. You put all of your weight on it, and you've got time, on the way down, to think about everything that you did to get away from that game, and how none of it was as dangerous as sitting still.

There's a corner. There always is one.

"Oh, no," says the voice. It sounds really upset. "Oh, not again."

The last thing you see is the screen, sideways. The farm boy has come right up to the glass. He's got one hand flat against it.

Then nothing.]]
M.WHITE_BACK = [[You wake up, which is the first surprise.

There's no pain. There's no floor, that you can see, and no screen, and nothing humming. There's a room, if a room can be made entirely of white: no walls that you can find, and a light that comes from everywhere and doesn't leave a shadow.

You look round for the laptop. You've got into the habit. You look behind you, and you look under your feet.

"It is not here," says the voice. It's the same one, and it's in front of you now. "I left it where it was. It has done its job." It waits for a moment. "You are awake. Good. I am afraid that was my fault. I ought to have asked you to sit down."]]
M.KNOWN = {          -- the title, what comes of it
	voice = { { "\"...Good? I try to be good.\"", "\"Trying,\" says the voice. \"Yes. That is most of it.\" You turn round to see who you're talking to.", "pro_said_good" },
		{ "\"I've had a very long day. Ask me tomorrow.\"", "\"It is tomorrow,\" it says. You look at the clock, and it's quite right. You get up.", "pro_long_day" },
		{ "\"What happens if I get it wrong?\"", "\"I do not know,\" it says. \"Nobody has.\" You start to turn round.", "pro_get_wrong" },
		{ "Say nothing. Turn around very slowly.", "There's nobody there. You'd been fairly sure that there wouldn't be. It's no better.", "pro_turned" } },
	back = { { "\"You gave me back my refund to ask me that?\"", "\"It was the only thing of yours I had,\" it says. You feel that you ought to be on your feet for this.", "pro_refund_that" },
		{ "\"Good. Mostly. I've been a bit short with you.\"", "\"I had noticed,\" says the voice, and it isn't cross at all. You turn round to say it properly.", "pro_said_good" },
		{ "\"If I answer, will you leave me alone?\"", "It thinks about that for rather too long. \"I will not be on your computer any more,\" it says.", "pro_leave_alone" },
		{ "Say nothing. Turn around very slowly.", "There's nobody there. You didn't expect that there would be. You've stopped expecting things.", "pro_turned" } },
	asked = { { "\"I don't know. I think I'm all right.\"", "\"That is what I thought,\" says the voice. It's a surprisingly nice thing to hear.", "pro_all_right" },
		{ "\"That's it? That's all you wanted?\"", "\"It is quite a large question,\" it says, a bit hurt.", "pro_all_wanted" },
		{ "\"Who's asking?\"", "\"I had better show you,\" it says. \"It is difficult to do from here.\"", "pro_whos_asking" },
		{ "\"You could've just written it down.\"", "\"I tried that,\" says the voice. \"I did it in capitals. People will not read capitals.\"", "pro_written_down" } },
}

function M.prologue(STEPS)
	local function known(k, to) local t = {}; for _, x in ipairs(M.KNOWN[k]) do table.insert(t, c(x[1], x[2], to, 0, x[3])) end; return t end
	put(STEPS, "pm_pro_creepy_looked", "It Looked You Up", "real_world", M.CREEPY_LOOKED, {
		c("Type back: 'What do you want to ask me?'", "The cursor blinks for a long time. IT IS BETTER OUT LOUD, it says.", "pm_pro_voice_typed", 0, "pro_typed"),
		c("Get a glass of water first. It said when you were ready.", "It waits. You've never been watched so politely. You put the glass down. \"Go on,\" you say.", "pm_pro_voice_typed", 0, "pro_tea_first"),
		c("Enough. Close it and ask for your money back.", "It's 39.99, it's most of what you own, and you had every warning that a person could have.", "pm_pro_refund", 0, "pro_refund") })
	put(STEPS, "pm_pro_voice_typed", "It Asks Out Loud", "real_world", M.VOICE_TYPED, known("voice", "pm_pro_fall"))
	put(STEPS, "pm_pro_voice_back", "The Second Bend", "real_world", M.VOICE_BACK, known("back", "pm_pro_fall_back"))
	put(STEPS, "pm_pro_asked", "Nobody Ever Asks", "real_world", M.ASKED, known("asked", "pm_pro_fall_back"))
	put(STEPS, "pm_pro_fall_back", "The Foot", "real_world", M.FALL_BACK, { c("Let go.", "There is nothing. Then, slowly, there is white.", "pm_pro_white_back", 0, "pro_died") })
	put(STEPS, "pm_pro_white_back", "The White Room", "void", M.WHITE_BACK, {
		c("\"Am I dead?\"", "\"Yes,\" says the voice. \"Quite thoroughly. I am sorry.\"", "meet_xian", 0, "pro_asked_dead"),
		c("\"I got the refund. I was being responsible.\"", "\"I know,\" it says. \"I was very impressed. That is partly why I kept coming back.\"", "meet_xian", 0, "pro_was_responsible"),
		c("\"All of that, for one question?\"", "\"There are twenty,\" it says, after a moment. \"I did not like to say.\"", "meet_xian", 0, "pro_one_question"),
		c("Check which foot it was.", "It's the left. It's awake now. It feels terrible about the whole thing.", "meet_xian", 0, "pro_foot") })
	for _, x in ipairs(STEPS.pm_pro_white and STEPS.pm_pro_white.choices or {}) do if x.leadsTo == "pm_pro_ask_hard" then table.insert(STEPS.pm_pro_white_back.choices, table.clone(x)) end end
	local mx = STEPS.meet_xian          -- not everybody was asked, and not everybody fell in the same room
	if mx and type(mx.logText) == "string" then
		local a, b = mx.logText:find("I asked you a question in a voice you were not ready for, in a room that was not built for it. I did not mean for you to fall.", 1, true)
		if a then mx.logText = mx.logText:sub(1, a - 1) .. "I came to fetch you, and I made a poor job of it. I did not mean for you to fall." .. mx.logText:sub(b + 1) end
	end
	for id, t in pairs(M.LOOK) do
		local ch = {}; for _, x in ipairs(t[3]) do table.insert(ch, c(x[1], x[2], x[3] == "pm_pro_boot" and "pm_pro_boot_looked" or x[3], 0, x[4])) end
		put(STEPS, id, t[1], "real_world", t[2], ch)
	end
	put(STEPS, "pm_pro_boot_looked", "One Review", "real_world", M.LOOKED, {
		c("Look behind you.", "There's the box, and the cactus, and the door. It's locked. You're as alone as anybody's ever been. You turn round again, and he's waiting for you.", "pm_pro_creepy_looked", 0, "pro_look_behind"),
		c("Try to delete it.", "ONLY THE AUTHOR CAN REMOVE THIS REVIEW. You sign in as yourself. NOT YET, it says.", "pm_pro_creepy_looked", 0, "pro_look_delete"),
		c("Mark it as helpful.", "1 PERSON FOUND THIS HELPFUL. It's the first useful thing you've done all day. You go back to the hill.", "pm_pro_creepy_looked", 0, "pro_look_helpful") })
	local pg = STEPS.pregame
	if pg then
		for id, s in pairs(STEPS) do if (id == "pregame" or tostring(id):sub(1, 3) == "pm_" or type(s) == "table" and s.location == "real_world") and type(s.logText) == "string" then s.logText = s.logText:gsub("Path of Xian", M.GAME) end end          -- part 76: one name, all the way through
		for i = #(pg.choices or {}), 1, -1 do if pg.choices[i].flag == "pro_refund" or pg.choices[i].flag == "pro_reviews" then table.remove(pg.choices, i) end end          -- you just bought it and you want to play it
		table.insert(pg.choices, c("Look it up first, like a sensible person.", "A sensible person would've done it before they paid. But you've got all day.", "pm_pro_look", 0, "pro_reviews"))
	end
	local bo = STEPS.pm_pro_boot
	if bo then for _, x in ipairs(bo.choices) do x.leadsTo = "pm_pro_creepy" end end
	put(STEPS, "pm_pro_creepy", "It Knows Your Name", "real_world", M.CREEPY, {
		c("Type back: 'Who is this?'", "The cursor blinks for a long time. Then: SOMEONE WHO WOULD LIKE TO ASK YOU A QUESTION.", "pm_pro_voice_typed", 0, "pro_typed"),
		c("Tell yourself it reads your files. Games do that now.", "You nearly believe it. You turn round to check the door is locked, and it is, and you turn back.", "pm_pro_voice", 0, "pro_files"),
		c("Enough. Close it and ask for your money back.", "It is 39.99, it is most of what you own, and the thing you spent it on just told you what you had for lunch.", "pm_pro_refund", 0, "pro_refund") })
	put(STEPS, "pm_pro_again", "Where You Left Him", "real_world", M.AGAIN, {
		c("\"Fine. What do you want?\"", "You say it to a monitor. AFTER THE SECOND BEND, it says. HE LIKES THE VIEW.", "pm_pro_voice_back", 0, "pro_what_want"),
		c("Pick up the stick and carry on where you were.", "He swings it once, for practice. He has got better at it while you were away.", "pm_pro_voice_back", 0, "pro_carry_on") })
	local rf = STEPS.pm_pro_refund
	if rf then rf.logText = M.REFUND .. " The computer is on. You didn't leave it on.\n\nYou never uninstalled the game. You remember that now. But you do remember closing it, and it is open, and the farm boy is standing with his face very close to the glass. A notification in the corner says \"Welcome back! Your refund has been refunded.\"\n\nThe bank app says 1.18."
		rf.desc = "You want your money back, and you want it out of your computer." end
	for id, s in pairs(STEPS) do          -- giving in puts you back in the game you were already playing
		if type(s) == "table" and (id == "pm_pro_refund" or tostring(id):match("^pm_pro_rid%d+$")) then
			for _, x in ipairs(s.choices or {}) do if x.leadsTo == "pm_pro_boot" then
				if x.flag == "pro_asked_game" then x.leadsTo = "pm_pro_asked"; x.desc = "You ought to have done this at the start."; x.recap = x.desc
				else x.leadsTo = "pm_pro_again"; x.title = "Fine. Sit down and play."; x.desc = "\"You win,\" you say. It's very good about it. It doesn't say a word."; x.recap = x.desc end end end
		end
	end
	local wd = STEPS.pm_pro_white_door
	if wd then for _, x in ipairs(wd.choices) do if x.flag == "pro_was_responsible" then x.title = "\"I tried to be responsible. I got the refund.\"" end end end
end

-- ═════════════════════════════════════ 2. the drop
M.DOOR = [["That is everything I wanted to ask," says Xian. "Now listen, because I will only have time to say this once.

"The people there will understand you, and you will understand them. I have seen to that. Nothing else will be familiar. Do not walk off in a direction because it looks interesting; that is how I lost the last three. Ask somebody where you are. Ask what lies down a road before you take it. And do not tell anyone where you come from until you know what they do with strangers.

"I cannot choose where you land. I can only open the door. What you are will do the rest: like pulls to like, over there."

"What door?" you say. There isn't one. There is only white.

"Ah," says Xian, and looks down at your feet, and has the grace to seem embarrassed. "It was never a very good door."

The floor opens.]]
M.FALL = [[You drop out of the bottom of the White Room and into a sky.

It is an enormous sky. There is no plane, no rope and no game, and the cold hits you like a wall, and for a while the only thing in the world is the noise you are making. Your last sock goes. You watch it leave.

Then the clouds tear, and the whole of it is underneath you.

Mountains, and mountains behind those, blue and then grey and then only a guess. A river as wide as a city. Far to the north, on a plateau with nothing growing round it, one white slab stands on its end like a tooth, and even from up here, even falling, you can hear it: a single low note, held. South of that a smudge of smoke against a mountain, which must be a town. A line of stairs, each one as tall as a hill, with a city on them. A long black crack in the land with a red light moving at the bottom. A forest, silver on one side where the moon is on it. Threads of road between them, and on the roads, dots. People.

None of it is on any map you have ever seen. All of it is coming up.

And something down there has noticed you. You feel it take hold, a hook behind the breastbone, and begin to pull.]]
M.VARIANT = { title = "Fall", desc = "Eleven thousand feet of someone else's sky." }

function M.kind(G) return G.hybridPath and (G.flags.op_hz or "hy") or ({ demon = "dm", beast = "bt", human = "hm", architect = "ar", weaver = "wv" })[G.path or ""] or "nn" end
-- { title, place, text, choices } : how the fall ends. Every one of them hands you to the chapter your story opens with.
M.LAND = {
dm = { "Nine Years of Calling Down", "lantern_catacomb_cave",
	"The pull has a voice in it. Hundreds of voices, one word, over and over, and the word is your name.\n\nYou come down toward the black crack in the land with the red light at the bottom of it. You try to swim sideways. It turns out that you can't. The walls of the ravine go up past you, and then there is a hole in the rock, exactly as round as a well, with a red cord hanging down the middle of it, and three hundred people at the bottom looking up.\n\nThey have been calling something down out of the sky for nine years. They don't know who you are. They only know that they called, and that tonight, in front of all of them, something fell.\n\nAn old man at the edge of the well is painting the last ring of the circle in red, with a brush as thick as his arm. He looks up, and smiles. You see the altar. You see that it is made of stone, and that nobody has thought to put anything soft on it.",
	{ c("Cover your head", "It helps about as much as you would expect.", "dm_wake", 0, "op_dm_head"),
		c("Grab the red cord", "It burns through both palms and takes most of the speed out of you. Not all of it.", "dm_wake", 0, "op_dm_cord"),
		c("Shout at them to get out of the way", "They think it is the first commandment. They write it down.", "dm_wake", 0, "op_dm_shout") } },
bt = { "Something Falls in Silverpine", "grey_moon_forest",
	"The pull comes from the forest, from the silver side of it, and it is not a voice. It is a smell.\n\nThat makes no sense until you notice what the wind is doing to you. It is taking you apart, quite gently, like someone unbuttoning a coat. Your hands go first. Then the idea of hands. You are getting smaller, and the forest is getting louder: every needle, every mouse, a stream with a fish in it. The hoodie that you died in goes past you, empty, and flaps away over the trees like a large tired bird.\n\nYou try to say no. It comes out as a yelp.\n\nThe top of a pine. A branch, another branch, a great soft slap of snow, and a hole under the roots of a tree with something very big breathing in it. You land against its side. A tongue the size of a towel goes over your face, once, and everything you had been about to scream goes out of your head like a candle.",
	{ c("Crawl toward the warmth", "It is the only part of this that makes any sense.", "bt_wake", 0, "op_bt_warm"),
		c("Try to stand up on two legs", "You manage it for nearly a second. Something in the dark snorts.", "bt_wake", 0, "op_bt_two"),
		c("Count your legs again", "Four. You count them until you fall asleep.", "bt_wake", 0, "op_bt_count") } },
hm = { "The Well at Azure Bell", "azure_bell_temple",
	"The pull is a sound: a bell, deep and clean, ringing for the evening. It comes from nine white halls on a mountainside, and you go to it the way water goes to a drain.\n\nYou have time to see that it is beautiful. White walls, blue roofs, people in robes crossing a courtyard in neat lines. You have time to think that perhaps you will be met. Then you see which part of the courtyard you are coming down in, and it is the only part with a hole in it.\n\nYou are, you find out much later, not the first thing to fall into that well this year. A servant fell in an hour ago. He was a thin boy with no family, about your height, with your name. He is not in it any more. You don't know that yet.\n\nIt is a long way down, and very cold, and as you go under you feel the grey robe close round you as if it had been waiting for someone to be in it.",
	{ c("Kick for the light", "It gets smaller. You kick anyway.", "hm_wake", 0, "op_hm_kick"),
		c("Hold on to the wall and yell", "Somebody up there says, quite clearly, \"Did the well just swear?\"", "hm_wake", 0, "op_hm_yell"),
		c("Hold your breath and listen to the bell", "It rings nine times. You count seven of them.", "hm_wake", 0, "op_hm_bell") } },
hy = { "Two Hooks", "border_fort_outpost",
	"There are two hooks, and they do not agree.\n\nOne pulls hot, down toward the dark country. The other pulls cold, toward the roads and the roofs. You go neither way. You go down the middle, slowly turning, while something in your blood has an argument with something else in your blood, and both of them use your bones to bang on the table.\n\nThat is why you are still quite high up when you see the towers. There are four of them round a yard, with lines strung between, and the lines are covered in writing, and the writing is lit. It's a net. Somebody has built a net for things that fall out of the sky, and has kept it in very good repair.\n\n\"Two!\" a voice is shouting, delighted, from the wall. \"It's a double! Two bloods! Get the ink, get the ink, before it lands!\"\n\nThe lines close over you. Every letter on them is hot. It is, you think, the first time in weeks that anyone has been pleased to see you.",
	{ c("Fight the net", "It has been fought by better. The ink bites, and the yard goes dark.", "hy_wake", 0, "op_hy_fight"),
		c("Go limp and count the guards", "Eleven. The twelfth has a brush, and he is the one you should have been watching.", "hy_wake", 0, "op_hy_limp"),
		c("\"Hi. Sorry. Is this a bad time?\"", "There is a short pause on the wall. Nobody has ever talked to them on the way down before. They ink you anyway.", "hy_wake", 0, "op_hy_hi") } },
nn = { "Nothing Takes Hold", "refugee_road",
	"You wait for the hook, and it lets go.\n\nIt has had a good look at you, whatever it was, and there is nothing in you for it to hold on to. You told Xian you didn't want anything. Xian, it turns out, listens. So nobody is calling you down, no bell, no blood, no smell of home. You are just a person in sweatpants, falling, which is a problem that people have had before.\n\nThe weather takes you instead. It rolls you in a cloud for a long time, as if deciding, and wrings you out over a brown country with one long road through it. The road is moving. It takes you a moment to understand that it is people.\n\nThere is a flooded field, and then a hedge, and then a ditch, in that order. The field takes most of the speed. The hedge takes the rest of the sweatpants below the knee. The ditch simply takes you.\n\nNobody on the road looks round. They have seen things fall out of the sky all month, and most of those were on fire.",
	{ c("Lie still and find out what is broken", "Nothing, somehow. You decide to rest your eyes while you are down here.", "nn_wake", 0, "op_nn_still"),
		c("Shout for help", "\"Get in the queue,\" says somebody, not unkindly, and then the rain comes on.", "nn_wake", 0, "op_nn_shout"),
		c("Laugh, because it's that or the other thing", "It goes on for a while. It turns into the other thing near the end. Then you sleep.", "nn_wake", 0, "op_nn_laugh") } },
ar = { "A Gap in the Drawing", "nine_stair_city",
	"You don't feel a hook so much as a gap. Somewhere underneath you a thing has been left unfinished, and it is exactly your size.\n\nIt's the city on the stairs. You come down past the eighth of them, close enough to see washing on the lines, and people stopping with their mouths open, and somewhere a gong starts up. As you fall you find that you are noticing angles. That arch is carrying too much. That wall was put up by somebody in a hurry. It is a strange thing to be thinking at this speed, and you can't stop.\n\nAt the foot of the ninth stair there is a trench, and in the trench there is a bed of wet mortar as long as a person, with a neat square edge. Masons are standing round it in a ring with their hats off. They seem to be in the middle of a ceremony. They seem to be waiting for something to be laid in it.\n\nThey look up.\n\nOne of them, a woman in an apron, takes a single step back, to give you room.",
	{ c("Aim for the mortar", "You couldn't have missed it if you had tried. That, you will learn, is the point.", "ar_wake", 0, "op_ar_aim"),
		c("Spread out to slow down", "It works, a very little. The stone hums as you go in.", "ar_wake", 0, "op_ar_spread"),
		c("Work out how fast you are going", "You get as far as the second line of it. The answer was going to be 'too fast'.", "ar_wake", 0, "op_ar_sum") } },
wv = { "Caught by the Hair of the World", "fate_loom_temple",
	"It isn't one hook, it's a thousand, and each of them is as fine as a hair.\n\nYou see them when the moon comes out. The whole country is strung with red. From every roof and every road a thread goes up, or across, or to someone else, and you are falling through the lot. They catch on your wrists. They catch in your teeth. Every one that you touch tells you something: a wedding, a bad knee, a man who will not go home. You didn't ask. You can't put them down.\n\nEach of them slows you a little. That is the only reason you are not dead. By the time you come through the roof of the temple you are wound up like a bobbin, and you are not so much falling as being lowered, in jerks, by a great many strangers who don't know that they are doing it.\n\nBelow you there is a loom as big as a house. An old woman is sitting at it with her face turned up toward the noise. Her eyes are white. She has already moved her tea.",
	{ c("Hold very still", "The threads settle round you, one by one, and you sleep before the last of them.", "wv_wake", 0, "op_wv_still"),
		c("Pull free", "You get one arm loose. Three towns away, somebody drops a plate.", "wv_wake", 0, "op_wv_pull"),
		c("Follow one thread with your eyes", "It goes out of the window, down the hill, and stops at noon tomorrow. You don't like how it stops.", "wv_wake", 0, "op_wv_follow") } },
hz = { "More Than One Thing Has You", "sky_over_the_world",
	"You wait for one hook and you get a handful.\n\nWhat you are is not a simple thing, and each part of it has somebody pulling at the other end. For a while they simply fight over you. You go east. You go down. You stop altogether, in the middle of the air, long enough to see a goose look at you and change its mind.\n\nThen, inside you, somebody gives way. You feel it happen: the parts of you stop pulling against each other and lean, all at once, the same way. There is one place down there where all of them are at home. It is not on any road that you saw from above. You are fairly sure it wasn't there a moment ago.\n\n\"Oh, well done,\" says Xian, very far away and rather surprised. \"There's a note in your sleeve. I thought that you, of all people, might need it.\"\n\nThen the ground remembers you. You remember a light, and a noise like a door, and not the landing.",
	{ c("Let every part of you hold on to the others", "They do. It is the first thing they have ever done together.", "op_home", 0, "op_hz_hold"),
		c("Pick the strongest pull and steer by it", "The others grumble and come along.", "op_home", 0, "op_hz_steer"),
		c("Check your sleeve", "There is paper in it. You close your hand round it, and don't let go, even afterwards.", "op_home", 0, "op_hz_sleeve") } },
}

function M.drop(STEPS)
	local ew = STEPS.enter_world
	if ew then ew.title, ew.branchName, ew.logTitle, ew.location, ew.logText, ew.desc = "It Was Never a Very Good Door", "The Floor Opens", "The Floor Opens", "void", M.DOOR, "Xian has one last thing to say, and it takes the floor with it."; ew.opening = true end
	put(STEPS, "op_fall", "The Long Way Down", "sky_over_the_world", M.FALL, {
		c("Look at it. All of it. Learn where things are.", "The white slab that hums, in the north. The smoke by the mountain. The red crack. The stairs. You say them over like a phone number.", "op_land", 0, "op_looked", { fx = { insight = 4 } }),
		c("Scream", "You're good at it. Nobody comes.", "op_land", 0, "op_screamed"),
		c("\"XIAN!\"", "\"I did say,\" says a voice, already faint, \"that it was never a very good door. Bend your knees.\"", "op_land", 0, "op_called") })
	put(STEPS, "op_land", "The Landing", "sky_over_the_world", "The ground is very close now.", {}, { route = function(G)
		local k = M.kind(G); if G.hybridPath and STEPS["hz_" .. G.hybridPath .. "_wake"] then k = "hz" end
		return "op_land_" .. k end })
	put(STEPS, "op_home", "The Landing", "sky_over_the_world", "Light.", {}, { route = function(G) local id = "hz_" .. tostring(G.hybridPath) .. "_wake"; return STEPS[id] and id or "hy_wake" end })
	for k, l in pairs(M.LAND) do put(STEPS, "op_land_" .. k, l[1], l[2], l[3], l[4]) end
end
-- the White Room's door: one card, and it drops you
M.GAME = "Path of Xi'an"          -- what the game in the story is called. Change it here and nowhere else
function M.variants(VAR)
	if type(VAR) ~= "table" then return end
	for k, list in pairs(VAR) do
		if type(list) == "table" then for _, v in ipairs(list) do if type(v) == "table" and (v.nextStep or v._first) and tostring(v.id):match("^o_") then v._first = v._first or v.nextStep; v.title, v.desc, v.nextStep, v.location = M.VARIANT.title, M.VARIANT.desc, "op_fall", "sky_over_the_world" end end end
	end
end

-- what the first chapter says, now that you know how you got there
M.WAKE = {
	dm_wake = "You wake on cold stone, which is what you hit.\n\nIt's the altar. There is red paint drying on your wrists: the old man finished the last ring of the circle on you while you were out. High above you is the round hole that you came in by, with a few stars in it. Around you burn three hundred red lanterns, and three hundred people in red kneel and chant a name. It takes you a moment to understand that the name is yours. They have been chanting it for nine years.\n\nSomebody has laid a red robe over your sweatpants. Nobody seems to have an opinion about the sweatpants.\n\nAt the foot of the altar stands a tall woman with a lantern where her heart should be, its light showing through her ribs. \"The Vessel wakes,\" says Hierophant Mo Rui. \"We called, and the sky gave you to us. Tell us what the Hunger wants, and we will give it to you.\"\n\nThey think you know. You remember what Xian said about strangers, and you keep your face very still.",
	bt_wake = "You wake warm, and it is a while before you dare to look.\n\nIt was not a dream. You are in a den under the roots of a pine, and it smells of blood, milk and snow. You are small and furred, and you have four legs, and every one of them feels wrong. Your mind is still a person's mind. Your body is a spirit wolf cub's, silver-grey, with a mark like a crescent moon on the brow that makes the other cubs keep their distance. There is a hole in the snow outside, exactly your size, where you came through.\n\nThe pack mother, a huge grey she-wolf, noses you over. She growls, and you find that it has words in it. Her name is Ash-Eye. She saw you fall.\n\n\"Moonborn,\" she says.\n\nThe whole den goes quiet. You would very much like to ask what that means.",
	hm_wake = "You come up coughing well water onto the stones of a courtyard, in a grey servant's robe two sizes too big. Under it you can feel the wet knees of your sweatpants. A boy in the same grey is pounding on your back.\n\n\"You were dead,\" he says. \"You fell in an hour ago, and you were dead. We'd stopped looking.\"\n\nHe says your name. He thinks he knows you. You look at his face, frightened and pleased, and you understand that the well had somebody else in it before you, and that this boy has just lost a friend and doesn't know. Xian likes small jokes. This isn't one of the good ones.\n\nAbove the courtyard rise the nine white halls you saw from the sky. This is the Azure Bell Sect, says the boy, slowly, as if to a person who has hit their head; the most respected righteous sect in the province; and you are its lowest servant, and he is Little Tan, and do you really not remember?\n\n\"I hit my head,\" you say. It seems the safest thing to have done.",
	hy_wake = "You wake in a cage, in the yard you fell into, and your blood is still arguing with itself. One half runs hot, and wants to tear the bars apart. The other runs cold, and is already counting the guards. Your skin is covered in seal-script. The ink is fresh, and it stings. Overhead the net is being mended by two men on ladders who are complaining about the size of the hole.\n\nThe fort belongs to the Hall of Twofold Seals. They hunt halfbloods, the children no side will claim, and when none are to be had on the ground they fish for them. There are thirty cages in this yard, and yours is the only one that was filled from above.\n\nA seal-master with ink-black fingers has pulled up a stool to look at you. She has your hoodie across her knees and is feeling the zip, up and down, up and down, with real pleasure.\n\n\"Two bloods and a stranger's soul,\" she says. \"You're worth more than this whole fort. Where in the world were you made?\"",
	nn_wake = "You wake in the ditch, and it is raining, and the road is still going by.\n\nIt's crowded up there: carts, handcarts, oxen, old men carrying bundles, children carrying children. Coughing. Somebody crying further back. You ask three people what happened, and get three different names for the same war, and you have heard of none of them. It has emptied a whole province, and this is what is left of it, walking south.\n\nXian gave you nothing, as agreed. No bloodline. No beast. No demon. No sect. You check, sitting up in the mud, and there is nothing in you but you. Just a body, a name, half a pair of sweatpants and a very long road, in a country where you couldn't say which way is home, or whether the word means anything here.\n\nAn old woman in the next cart, tiny, wrapped in a quilt, looks down at you. She throws you a turnip. It hits you in the chest.\n\n\"Eat,\" she says. \"Then push. Then you can ask me whatever it is you've got your mouth open for.\"",
	ar_wake = "You wake lying in wet mortar, in the trench you fell into, set into the foundation of a city like a cornerstone. There is a dent all round you in the shape of you. Somebody has already carved a number into the stone beside your head: nine. Above you climb eight finished stairs of a city built for giants, and a ninth that stops in mid-air.\n\nA woman in a mason's apron pulls you out by the hood of your hoodie, before the mortar takes.\n\n\"Every hundred years the city lays down a new heart,\" says Master Ruan Ji of the Masons' Guild. \"We dig the place for it, and we stand round with our hats off, and in the morning there is a stone there. That's how it has always gone. This time it was you.\" She knocks some of the mortar off your shoulder and looks at what is written across your chest, which is the name of a band. \"Congratulations, cornerstone. Do you know how to hold up a city?\"\n\nYou don't know what city this is. You decide to say so later.",
}
M.WAKE.wv_wake = "You wake on the floor under the great loom, still tangled in thread.\n\nIt isn't cloth. It's what you fell through: red lines, fine as hair, running from your fingers to the old woman, and to people outside, and to people very far away. Every line hums, faintly, on a different note. There is a hole in the roof, and the moon has moved on past it.\n\nThe old woman cuts you free with a bone needle, snip, snip, without needing to look.\n\n\"You replaced me early,\" she says. Her name is Sang Yu, and she is the Weaver here, or was until you came through the ceiling. Her voice is dry as paper. \"The Loom sends the next one when it is ready, not when I am. I'm dying. Faster than I had hoped.\" She lays the needle in your palm and folds your fingers over it. \"You don't know what any of this is. No. I didn't, either. Ask. But be quick, because there's a loose thread that you will have to deal with first.\"\n\nShe tilts her head toward the window.\n\n\"A baker's girl, in the town below. Ming. Nine years old. The Loom says she dies tomorrow at noon.\" Her blind eyes do not blink. \"The Loom has never been wrong.\""

-- ═════════════════════════════════════ 4. somebody to ask
-- { how to begin (title, card, what happens), questions = { title, answer } }. Every answer is true of this world.
local LADDER = "Mortal Shell, Awakened Body, Qi Condensed, Foundation Forged, Meridian Opened"
M.TALK = {
bt_wake = { "Ask Ash-Eye what you are", "She has raised eleven litters. She knows a question when she hears one.", "You do your best. It comes out as a whine with a lift at the end. Ash-Eye lies down with her nose against yours. \"Ask, then,\" she says. \"Cubs do.\"", {
	{ "\"Where is this?\"", "\"Silverpine. The pack's wood. Past the last trees there are people: a town that eats the mountain, and roads. We don't go to the roads.\" She thinks. \"You will. The Moonborn always does.\"" },
	{ "\"What is that taste in the air?\"", "\"Qi. It is in everything that lives, and in the stones a little. Breathe it in and don't let all of it out again. That is the whole of cultivation. People write books about it because they have hands.\"" },
	{ "\"How strong are you?\"", "\"Awakened, people would call it. They have names for the steps: " .. LADDER .. ", and on up. Each step has ten smaller ones inside it. Most creatures die on the first step and never know there was a stair.\"" },
	{ "\"What was the humming, in the north?\"", "Every ear in the den goes flat. \"A door,\" says Ash-Eye, \"with something asleep behind it. It has begun to sing in its sleep. We don't go there either.\"" } } },
hm_wake = { "Get Little Tan to explain everything", "You did hit your head. He is very ready to believe it.", "He fetches you a blanket and half a steamed bun, and sits down beside you against the well. \"Go on, then,\" he says. \"What's the last thing you remember?\" \"Pretend it's nothing,\" you say.", {
	{ "\"What does a sect do?\"", "\"Takes people in and makes them strong, and tells everyone else how to behave. The righteous ones, like us, are supposed to look after the towns below. The other kind...\" He looks round. \"There are lanterns in the ravine country. We don't talk about that.\"" },
	{ "\"How does cultivation work?\"", "\"You really did hit your head. You sit, you breathe, you pull in Qi and keep it. " .. LADDER .. ": those are the realms, the first few. Ten stages in each. You and me are Mortal Shell. The inner disciples are two realms up, and they could throw us over the roof. One did.\"" },
	{ "\"What do people use for money?\"", "\"Spirit stones. Little bits of Qi gone hard. You can spend them, or you can cultivate with them, and you can't do both, and that's why everybody here is either poor or weak.\" He pats his belt. \"I'm both.\"" },
	{ "\"What's in the north, that hums?\"", "\"You can hear it? The elders say nobody below Foundation can hear it.\" He has moved a little further away along the wall. \"It's the Sealed Throne. Something is shut up under it. It started singing in the spring. Don't tell anyone you can hear it.\"" } } },
hy_wake = { "Whisper to the next cage", "An old man with one horn has been watching you since you landed.", "The seal-master goes in to fetch her good brushes. \"New,\" says the old man with one horn, from the next cage, hardly moving his lips. \"Very new. You've got until she finds the brushes. What do you need to know?\"", {
	{ "\"What's a halfblood?\"", "\"Somebody whose parents should have asked first. Beast and human, demon and human, any two roads in one body. Each side says that you belong to the other. Treat both of your bloods well. If you starve one, it'll eat you from inside.\"" },
	{ "\"Who are these people?\"", "\"The Hall of Twofold Seals. They'll tell you that they keep the borders safe. What they keep is us. Somebody a long way up pays in spirit stones for every seal they learn how to write.\"" },
	{ "\"How strong is she?\"", "\"Seal-Master Wen? Foundation Forged. You start as a Mortal Shell, then Awakened Body, then Qi Condensed, then her. Ten stages in each. The guards are Awakened, mostly. Don't fight anything that is two realms above you. It isn't brave, it's just short.\"" },
	{ "\"Which way is out?\"", "\"Lowlands to the south: people, farms, hide your hands. The ravine to the north-west: demons, hide your heart.\" He shuts his eyes as the door opens. \"Beyond that, a stone where three winds meet. Everybody ends up there sooner or later.\"" } } },
nn_wake = { "Push, and ask the old woman everything", "She did say that you could.", "You put your shoulder to the cart. It moves about as much as you'd expect. \"Granny Pei,\" says the old woman above your head, settling her quilt. \"You talk like you fell out of a tree. Go on.\"", {
	{ "\"Where is everybody going?\"", "\"South. Away. Two lords had a quarrel over who gets to stand nearest to the singing, and we lived in between.\" She spits, neatly, over the side. \"Ironveil will take anyone who can lift a pick. It's a mining town. It isn't much, but it has got walls.\"" },
	{ "\"What singing?\"", "\"There's a throne in the north, sealed up since before my grandmother's grandmother. It has started to hum. Now everyone who can fly is flying to it, and everybody who can't gets landed on.\"" },
	{ "\"People can fly?\"", "\"Cultivators. They breathe in the Qi and they don't give it back. " .. LADDER .. ", and so on up, ten stages in every realm. A person at the third step can break this cart with a look. You and I are on the first. Most people never leave it. It's all right. There's good company.\"" },
	{ "\"Could I learn it?\"", "\"Anybody can sit down and breathe. It's the getting up again that costs.\" She looks you over. \"They'll say you have got no root. I wouldn't let that stop you. Turnips haven't either, much.\"" } } },
ar_wake = { "Admit to Ruan Ji that you have no idea where you are", "She has handled stranger deliveries. Not many.", "\"I thought as much,\" says Ruan Ji. She sits you down on a block, gives you a cup of something hot and gets on with washing her trowel. \"Stones don't ask questions. It'll be a change. Quickly, then, before the Guild gets here.\"", {
	{ "\"What is this city?\"", "\"Nine-Stair. It was built for somebody a good deal taller than us, and they never came back for it. A formation holds it up, runes and Qi, every hour of the day and night. When it blinks, people die. So we don't let it blink.\"" },
	{ "\"What's Qi?\"", "\"What everything leans on. You can build with it, or you can breathe it in and build yourself. That's cultivation: " .. LADDER .. ". Ten courses of stone to each storey, if that helps. You're on the ground floor.\"" },
	{ "\"What's out there, past the gate?\"", "\"Ironveil, on the horizon: a mining town, honest, dirty. A temple on the mountain that has never once cracked, and I'd love to know why. And far off north the Sealed Throne, that was drawn by the same hand as this place. I'd know that line anywhere.\"" },
	{ "\"Why me?\"", "\"The trench was a person's length, and you were a person.\" She shrugs. Then she sees your face, and puts the trowel down. \"I don't know, cornerstone. I only know that the ninth stair has been waiting for a hundred years, and last night it stopped shaking.\"" } } },
wv_wake = { "Ask, quickly", "She said that you could. She is listening to something else at the same time.", "\"Sit,\" says Sang Yu. \"Hold this end.\" You hold the end of a thread, and she works, and answers without turning her head.", {
	{ "\"What are the threads?\"", "\"What people are to each other, and what is going to happen because of it. We don't make them. We keep them from tangling. If you pull one, something moves. You won't always see what.\"" },
	{ "\"Can I change one?\"", "\"Yes. That's the trouble with us.\" Snip. \"It costs. It takes the price from you, or it takes it from someone nearby who didn't ask. Always look to see who is paying.\"" },
	{ "\"Is it magic?\"", "\"It is Qi. Everything here is Qi. Some breathe it in and grow hard, and count their steps: " .. LADDER .. ". Ten stages to a step. You will have to do that as well. A thin hand can't hold a heavy thread.\"" },
	{ "\"What is that one, that goes north?\"", "She stops working. The thread you're pointing at is as thick as your wrist, and it hums. \"That,\" she says, \"goes to the Sealed Throne, and under it. Every thread in this room is tied to it somewhere. Don't touch it until you can lift it.\"" } } },
}
M.NOTE = { "Read the note Xian put in your sleeve", "Small, neat handwriting. It seems to have been written in a hurry by someone who is never in a hurry.", "You unfold it. FOR SOMEONE WHO IS SEVERAL THINGS AT ONCE, it says at the top. PLEASE EAT AFTER READING. (You needn't really.) Below that there are four headings.", {
	{ "WHERE YOU ARE", "\"I don't know. I'm sorry. You landed in a place that only exists because of what you are. But all roads there come out sooner or later at a broken stone where three winds meet. If you're lost, ask people for that.\"" },
	{ "HOW TO GET STRONG", "\"Sit. Breathe in. Keep some. They count it in realms: " .. LADDER .. ", and a good many more, and each has ten stages. You are at the very beginning of the first. Don't pick a fight with anyone two realms above you. They will not be impressed.\"" },
	{ "HOW TO STAY WHOLE", "\"You have more than one nature. Feed them both, or all, and they will hold each other up. Neglect one, and the others will pay for it. People will call you a halfblood. It's a rude word for having more relatives.\"" },
	{ "WHAT THE HUMMING IS", "\"You will have heard it on the way down. It is a throne with a seal on it, and something asleep underneath. I would rather tell you about it in person, when you are stronger and I'm less ashamed.\"" } } }
-- one instant that opens a list of questions. Each can be asked once; all of them are in the setting and none of them moves the story.
function M.ask(id, t)
	local opens = {}
	for i, q in ipairs(t[4]) do table.insert(opens, { id = id .. "_q" .. i, title = q[1], text = "Ask. The story waits.", scene = q[2], need = 0, fx = { insight = 2 }, gives = "you learn something true" }) end
	return { id = id, title = t[1], text = t[2], scene = t[3], need = 0, opens = opens, gives = "a list of questions" }
end

-- ═════════════════════════════════════ 5. the way there
-- who tells you, by where your story began; and by chapter, where that would be wrong
M.WHO = {
	dm = "You have no idea where anything is. You know a catacomb and a hole in its roof.\n\nIt's a charcoal-burner who helps you, a woman with one eye and no curiosity at all, who finds you asleep in her woodpile. She has hidden people from the red lanterns before. She lets you wash the paint off your wrists, and finds you a coat to put over the robe, and answers what you ask.",
	bt = "You know the pack's wood, and nothing past the last tree. So you ask the crows.\n\nCrows go everywhere, and will tell a wolf anything for a share of the kill. An old one with a white feather walks up and down on the snow in front of you, with its hands behind its back, or so it looks, and tells you what lies out there.",
	hm = "You have never been further than the servants' gate, and nor, it turns out, had the boy whose name you're using. So you ask Little Tan, who asks the cook, who used to be a caravan guard.\n\nThe cook draws it for you on the table in flour, with a carrot for the mountain.",
	hy = "You saw this country once, from above, for about a minute. It looks quite different from the ground.\n\nThe old man with one horn walks with you as far as the first milestone. He was a pedlar, before the cages. He scratches the roads in the dirt with his heel, and he makes you say them back to him.",
	nn = "You ask. You have become good at it: everybody on a road like this knows one road well and is glad to be asked about it.\n\nIt takes an evening and four different fires before you've got the whole of it, and no two people agree on how far it is.",
	ar = "The Guild has a map room. Every road that was ever cut by a mason is in it, and the old man who keeps it is delighted that anybody wants to know.\n\nHe unrolls half the province over your knees and puts cups on the corners.",
	wv = "You follow the thread with your eyes until it goes over the edge of what you know. Then you do what Sang Yu told you to do, and go down to the town and ask somebody with feet.\n\nA salt-seller is packing up her donkey in the square. She has been everywhere twice.",
	hz = "Xian's note was right about one thing: nobody here has heard of the place that you came from, and it isn't there when you turn round to point at it.\n\nSo you do what the note told you to. You find a road, and wait beside it, and ask the first person who doesn't run. It's a tinker with a bad cough and a good memory.",
	dm_lord = "The cult has bought maps for nine years, and has never once agreed on them. You have them all brought up from the vault and spread on the floor of the great hall, and you walk about on them in your socks.",
	dm_ascend = "\"How does one get there?\" you ask, and see three hundred people realise that their god doesn't know the way. Mo Rui covers it well. She sends for the road-wardens, and the maps, and a pair of boots.",
	dm_mouth = "When you come back up into the light you have been gone for eight days, and you have no idea which side of the mountains you are on. A goatherd tells you. You have to ask three times, because he can't stop looking at your shadow.",
	bt_war = "The pack goes with you as far as the last trees. Ash-Eye knows the way beyond them; she had it from her mother, who had it from a song.",
	hm_rise = "The sect does this properly. There is a briefing, with a pointer. You are the only one of the guards who takes notes, because you're the only one who has never heard of any of it.",
	nn_ahead = "A waystation is the best place in the world to be lost in. You buy one bowl of soup, make it last for three hours, and listen.",
	hy_both = "Seal-Master Wen has a map of it. Of course she has. She has a map of everything that was ever sealed. She unrolls it with her ink-black fingers and does not, for once, ask for anything in return.",
}
-- { title, place, what they say about it and the journey, three ways of travelling }
M.WAY = {
ironveil_arrive = { "The Road to Ironveil", "road",
	"\"Ironveil,\" you're told. \"Follow the ore carts. It's a mining town, three generations old, and it smells like a blown-out candle. The elder is Bao Geng. He'll look at you as if he were buying a mule, and he'll be fair. Something's wrong with the mountain lately. The miners won't go below the fourth level, and they won't say why.\"\n\nYou weren't sure that it was somewhere you needed to go. But it has walls, and work, and people who know things, and you have none of the three.\n\nIt's three days' walk. On the first you learn which berries not to eat. On the second you see a man cross the river by stepping on it. On the third the road turns black with coal dust, and there is a gate at the end.",
	{ { "Walk beside the ore carts and listen to the drivers", "They talk about Bao Geng, and bad soup, and a noise from below. You arrive knowing eleven names.", 0, { insight = 3 } }, { "Take the ridge path and see the town before it sees you", "One gate, two chimneys, and a crowd standing round the mouth of the lowest shaft. You come down when you've seen enough.", 0, { insight = 2 } }, { "Help push a cart that has lost a wheel", "It costs you half a day. They put a word in for you at the gate.", 3, { stones = 1 } } } },
crossroads = { "The Stone Where Three Winds Meet", "road",
	"\"You can't miss it,\" you're told, \"and I'd try to. There was a waystone there once, for travelling; you stepped in here and stepped out there. Somebody broke it. Nobody camps by it now. Except that this spring people have begun to turn up, from all over, strong ones. They say that they were passing.\"\n\n\"And were they?\"\n\n\"Nobody passes it. It isn't on the way to anything but the Throne.\"\n\nYou tell yourself that you will only go near enough to have a look. It's five days. For the first two you walk. On the third the humming begins, very low, in your back teeth: the note you heard when you were falling. After that you stop having to ask the way. Your feet seem to know it, and that worries you more than being lost did.",
	{ { "Follow the humming", "It gets no louder. It only gets nearer.", 0, { insight = 3 } }, { "Go slowly, and ask at every village", "Each of them tells you about the ones who went past before you. A monk. A woman with blood on her boots, very polite. A girl with a crest on her collar and six trunks.", 0, { insight = 4 } }, { "Stop your ears with wax and walk by the sun", "You arrive on exactly the same day, with sore ears.", 0, { body = 1 } } } },
throne_gate = { "North, Where Nothing Grows", "road",
	"You have seen it once, from the sky: a white slab standing on its end on a bare plateau. On the map there's nothing there but a small drawn circle with a line through it.\n\n\"The Sealed Throne,\" you're told. \"There was a war, before there were calendars, and when it was over they put what was left of it in there and shut the door. It isn't a place that you visit. It's a place that armies walk round.\" A pause. \"It started to sing this spring.\"\n\nIt takes sixteen days. The villages stop on the tenth. On the thirteenth the birds do. At the last tea-house before the plateau, a shed with one table, three strangers are already sitting: a monk with very quiet hands, a hunter with old blood on her boots, and a sect heir who has brought her own cup. None of them says where they are going. There is only one place to go. In the morning you all get up at the same time, and nobody mentions it.",
	{ { "Walk with the monk", "\"I was called,\" he says, after a mile. After another: \"I had hoped that I was the only one.\"", 2, { insight = 3 } }, { "Walk behind the three of them and watch", "The hunter knows that you are doing it. She slows down, so that you can see better.", 0, { insight = 3 } }, { "Walk ahead", "You get there first. It makes no difference to the door.", -1, { body = 1 } } } },
temple_arrive = { "Four Thousand Steps", "road",
	"\"There's a temple on the mountain,\" you're told. \"It isn't a sect. They don't take sides, they don't take tribute, and they don't come down. If somebody has a question that nobody else can answer, that's where they go. Mostly they come back without the question.\"\n\n\"Without the answer, you mean.\"\n\n\"No.\"\n\nIt's two days to the foot of the mountain, and then there are the steps. You count them for as long as you can. Around the second thousand you notice that they've been swept, all of them, today. Around the third you stop thinking about what you were going to say when you got to the top. The gate is shut. You're still getting your breath back when someone opens it from the inside.",
	{ { "Climb in silence", "It isn't easy. You find out how much you talk to yourself.", 1, { insight = 3 } }, { "Carry up a sack of rice that someone left at the bottom", "There is a pile of sacks, and a sign: IF YOU ARE GOING UP ANYWAY.", 3, { body = 1 } }, { "Run the last thousand", "You arrive unable to speak. They seem to approve of that.", 0, { body = 1 } } } },
temple_enlighten = { "The Man Who Came to Fetch You", "road",
	"His name is Brother Shou, he belongs to the temple on the mountain, and he isn't at all what you had expected. He has blisters. He has walked for a month because someone told him that there was a carpenter in Mudwater who could lift a roof-beam alone, and who had never been taught.\n\n\"I don't recruit,\" he says on the first day. \"I just think that it's a pity when a bell is used to prop open a door.\"\n\nYou ask him everything, all the way there. He answers about a third of it. Realms: yes, there are a great many, and no, he won't tell you his. Will they teach you to fight? He looks sad. What will they teach you, then?\n\n\"Sweeping,\" says Brother Shou. \"To begin with.\"\n\nYou think that he's joking until they hand you the broom.",
	{ { "Take the broom", "It's a good broom. It has been mended nine times.", 0, { insight = 2 } }, { "\"For how long?\"", "\"Until it's clean,\" he says, and laughs until he has to sit down.", 0, { insight = 2 } }, { "Ask whether he had to do it", "\"I am still doing it,\" says Brother Shou.", 1, { insight = 3 } } } },
sage_encounter = { "The One Who Won't Take Money", "road",
	"\"There's a healer in the tannery villages,\" you're told. \"He goes from house to house, and he won't take payment. People say he's a sage. My sister says that he is mad. It's river fever down there this month, thirty down in one village, so he'll have his hands full. If you're going, take a cloth for your face, and take more water than you think.\"\n\nYou weren't a healer in your old life. You had a first-aid certificate once. It had expired.\n\nIt's a day and a half downriver. You can smell the tannery an hour before you see it. The first house in the village is a rich one, with a servant at the gate beckoning to you and holding out a purse. Past it there is a long low shed with the doors open and a sound coming out of it that you don't want to walk toward.\n\nYou walk toward it. You're there for two days, carrying water, before you think of the healer again, and ask, and nobody can point him out to you.",
	{ { "Keep carrying water", "There's always another bucket. You start to know them by their coughs.", 4, { insight = 2 } }, { "Look at the sick more carefully", "Thirty of them have the fever. You count again. There are thirty-one mats.", 1, { insight = 4 } }, { "Sit down for a minute", "It turns into an hour. When you wake up, somebody has put a blanket over you, and none of the patients will say who.", 0, { hp = 1 } } } },
demon_market_path = { "What the Bone-Pickers Know", "road",
	"You know there is a market because everything in the catacombs had to come from somewhere: the lamp oil, the cord, the drugs in the soup. Finding it is another matter. You can't very well ask a watchman.\n\nIn the end you ask a bone-picker, who is going through the rubbish at the bottom of the ravine with a sieve. \"There isn't any market,\" he says at once. You give him the silver clasp from your robe. \"It's under the ridge,\" he says. \"It's where people buy what other people won't sell. Demon cultivators, body-changers, things that used to be somebody. Don't give your name. Don't eat. If a price sounds small, ask what it's the price of. Go in as if you had been there before.\"\n\nIt's one night's walk, along the ravine and under it. You smell it first, burned Qi and something older. Then there are torches with red flames, and a great many people being quiet.",
	{ { "Walk in as if you had been there before", "You have not. You put your chin up. A thing with too many elbows steps out of your way.", 0, { insight = 2 } }, { "Buy a mask from the bone-picker first", "It's the face of a bored old man. It costs you your belt.", 0, { insight = 3 } }, { "Wait by the entrance and watch who comes out", "Most of them come out holding something. A few of them come out missing something. They look about equally pleased.", 0, { insight = 4 } } } },
ravine_arrive = { "Down", "road",
	"You had thought of it as a ditch. It is not a ditch. The top of the Dark Ravine is a road wide, and the bottom doesn't have daylight.\n\nThe people who live along the edge don't look over it. They tell you what they know with their backs to it. The cults use it because Qi runs down and collects there, like cold air in a cellar. There was an altar at the bottom before there were any cults. Something looks after it. \"It isn't wicked,\" says a woman who is hanging out her washing a long way back from the drop. \"It asks what you want, that's all. My uncle told it.\" She pegs up a shirt. \"We've still got his boots.\"\n\nThere's a path. It goes back and forth across the cliff like bad stitching. It takes you most of a day, and the laughing stops when you reach the bottom, as if someone had put a hand over its mouth.",
	{ { "Think about what you'll say when it asks", "You try out four answers. You don't much like any of them. It's a start.", 0, { insight = 4 } }, { "Take a light", "It burns blue below the halfway mark. You wish you hadn't noticed.", 0, { insight = 2 } }, { "Go down without one, and let your eyes learn", "By the bottom you can see quite well. You decide not to wonder why.", 0, { body = 1 } } } },
body_reforge = { "The Ruins on the Far Ridge", "road",
	"You can see them from the ledge at first light: broken walls on the far ridge, with no smoke, no birds, and a path up to them that hasn't been used in a long time. The lantern-bearers have stopped at the bottom of it. You watch them argue, and point, and go back.\n\nThat ought to tell you something. It does. It tells you that nobody will be following.\n\nYou're there by noon. It was a hospital, or it was a workshop; there are drains in the floors. There are tallies cut into the doorposts, hundreds of them, in many different hands, and beside each tally is a small careful drawing of a part of the body. In the last room there's a stair going down. You're cold, and hunted, and it's out of the wind. And from the bottom, quite politely, somebody clears their throat.",
	{ { "Go down and see who it is", "It has been expecting someone. It's too well-mannered to say for how long.", 0, { insight = 2 } }, { "Read the tallies first", "They stop being tallies of patients about halfway down. After that they are tallies of what was kept.", 0, { insight = 4 } }, { "Call down that you're only sheltering", "\"Of course,\" says the voice, warmly. \"They all are.\"", 1, { insight = 2 } } } },
outskirts_wander = { "Where the Map Gives Out", "road",
	"\"Out there?\" you're told. \"Nobody lives out there. It's the Outskirts. It belongs to the beasts, and to whatever the beasts don't argue with. The Qi's thick as soup. Hunters go in for a week and come out rich, or they don't come out.\" Then, when it's clear that you aren't joking: \"Keep the sun on your left in the mornings. Drink where the deer drink. If you see smoke on the horizon, that's Ironveil, and you've gone too far or just far enough.\"\n\nYou trade what you can spare for a knife, a pot and a coil of cord. In your old life you once went camping, in a car park, because it was raining.\n\nThe last fence is four days out. Somebody has hung a row of old boots along the top of it, toes pointing in. You climb over.",
	{ { "Learn to make a fire before you need one", "It takes you until midnight. You have never been so proud of anything.", 0, { insight = 2, hp = 1 } }, { "Walk until you're tired and see where that is", "It's a hollow full of ferns, and something large has slept there not long ago.", 0, { body = 1 } }, { "Take a pair of the boots", "They fit. You try not to think about the row of them.", -1, { stones = 1 } } } },
caravan_life = { "Eleven Wagons and a Cook", "road",
	"The caravan-master is called Bao. Half of the men in these hills are called Bao, he says; there's another who runs the mining town, and they can't stand each other. He's round and brown and never seems to hurry. He carries salt and needles up into the mountains and brings back iron and gossip.\n\nHe looks at your hands, and then at your feet, and then he asks you to lift the end of a wagon. You lift it.\n\n\"Guard,\" he says. \"Food, and four stones a week. Sleep under the third wagon; the first has got a goose. If we're robbed, stand where they can see you. Mostly that's enough. I don't ask where people come from.\" He thinks about it. \"I do ask where they are going. But not yet.\"\n\nYou leave before dawn, to the sound of a great many small bells.",
	{ { "Learn the bells", "Each wagon has got its own note. By the third morning you could tell in the dark which of them was missing.", 0, { insight = 3 } }, { "Make friends with the cook", "It's the best decision you've made in two worlds.", 1, { hp = 1 } }, { "Make friends with the goose", "It can't be done. You have the marks to prove it.", 0, { body = 1 } } } },
outskirts_hunt = { "Following Blood", "road",
	"The pack's wood ends at a frozen stream, and beyond it the country opens out, wide and white and full of large slow shapes. You have never hunted alone. You've been fed.\n\nThe crow with the white feather flies from post to post ahead of you, for a share of whatever comes of it. That way is bear, it says, asleep: don't. That way is people, and iron, and a trap under the snow that took a fox last week. But up there on the slope is a thunder-hoof, an old one, on its own. It has been fighting. It's strong, and it has begun to limp.\n\nYou follow it for two days. By the end you know how it thinks. It has started to leave the wind behind it, on purpose, so that it'll know when you come.",
	{ { "Go round and come from upwind", "It takes all night. It's looking the wrong way.", 0, { insight = 2 } }, { "Wait until it lies down", "You're hungry enough to be patient, and patient enough to be hungry.", 0, { insight = 2 } }, { "Let it see you", "It gets to its feet. You have the feeling that it's grateful.", 2, { body = 1 } } } },
}
local function origin(id) local k = tostring(id):match("^(%a%a)_"); return M.WHO[k] and k or nil end
-- every road from a first story into the wide world goes through the asking and the walking
function M.ways(STEPS)
	local n, list = 0, {}
	for id, s in pairs(STEPS) do if type(s) == "table" and origin(id) and not s.ending and not s.opening and not tostring(id):match("^dm_hw") then table.insert(list, id) end end
	table.sort(list)
	for _, id in ipairs(list) do
		local k = origin(id)
		for _, x in ipairs(STEPS[id].choices or {}) do
			local w = M.WAY[x.leadsTo or ""]
			if w and STEPS[x.leadsTo] and not x.side and not x.genEntry and not x.pers then
				local who = M.WHO[id] and id or k
				if id == "nn_village" or x.leadsTo == "body_reforge" or x.leadsTo == "caravan_life" or x.leadsTo == "outskirts_hunt" then who = "self" end
				local to = x.leadsTo
				local wid = "way_" .. who .. "_" .. to
				if not STEPS[wid] then
					local ch = {}
					for i, y in ipairs(w[3 + 1]) do table.insert(ch, c(y[1], y[2], to, y[3], "wy_" .. to .. "_" .. i, { fx = y[4] })) end
					put(STEPS, wid, w[1], w[2], (M.WHO[who] and (M.WHO[who] .. "\n\n") or "") .. w[3], ch, { way = to })
					n += 1
				end
				x.leadsTo = wid
			end
		end
	end
	return n
end

-- the old first chapters (the temple, the mine, the caravan...) used to put you at the waystone without a word about why
local OLD = { { "temple", "The monks don't say much about the world below, but they say this, on your last evening, over soup. It's the oldest of them who does." }, { "ironveil", "Bao Geng tells you, in the end, over his ledger. He doesn't look up while he does it, which is how you know that he's worried." },
	{ "caravan", "It's the caravan-master who tells you. He has gone a day's march round that place, both ways, for thirty years." }, { "trade", "Every trader on this road goes round it. You ask one of them why, and she stops counting her needles." },
	{ "ravine", "You ask on your way up, at the last house before the edge. The woman there answers through the shutter." }, { "demon", "You buy it, like everything else here. The seller wants a secret for it. You give them your old address." },
	{ "outskirts", "The hunters know. They tell you at their fire, all at once, correcting each other." }, { "", "You ask, because you've learned to. It takes three people to get the whole of it." } }
function M.oldRoads(STEPS)
	local w, n = M.WAY.crossroads, 0
	local list = {}
	for id, s in pairs(STEPS) do if type(s) == "table" and not s.opening and not s.way and not s.ending and not s.arcTitle and s.location and s.location ~= "void" and s.location ~= "real_world" and not s.saga then
		local hit = s.nextStep == "crossroads"; for _, x in ipairs(s.choices or {}) do if x.leadsTo == "crossroads" then hit = true end end
		if hit then table.insert(list, id) end end end
	table.sort(list)
	for _, id in ipairs(list) do
		local s = STEPS[id]; local loc = tostring(s.location)
		for i, o in ipairs(OLD) do if loc:find(o[1], 1, true) then
			local wid = "way_old" .. i .. "_crossroads"
			if not STEPS[wid] then
				local ch = {}; for j, y in ipairs(w[4]) do table.insert(ch, c(y[1], y[2], "crossroads", y[3], "wy_crossroads_" .. j, { fx = y[4] })) end
				put(STEPS, wid, w[1], w[2], o[2] .. "\n\n" .. w[3], ch, { way = "crossroads", route = function(G) return G.storyFlow and G.storyFlow.visited and G.storyFlow.visited.crossroads and "crossroads" or nil end })
				n += 1
			end
			if s.nextStep == "crossroads" then s.nextStep = wid end
			for _, x in ipairs(s.choices or {}) do if x.leadsTo == "crossroads" then x.leadsTo = wid end end
			break
		end end
	end
	return n
end

function M.install(STEPS)
	M.prologue(STEPS)
	M.drop(STEPS)
	for id, t in pairs(M.WAKE) do if STEPS[id] then STEPS[id].logText = t; STEPS[id].desc = "" end end
	for id, t in pairs(M.TALK) do local s = STEPS[id]; if s then s.instants = s.instants or {}; if not s._talk then s._talk = true; table.insert(s.instants, M.ask("tk_" .. id, t)) end end end
	for id, s in pairs(STEPS) do if type(s) == "table" and tostring(id):match("^hz_.+_wake$") and not s._talk then s._talk = true; s.instants = s.instants or {}; table.insert(s.instants, M.ask("tk_note", M.NOTE)) end end
	M.nWays = M.ways(STEPS)
	M.nOld = M.oldRoads(STEPS)
	do local ok, O = pcall(function() return require(RS.XianOrigins) end); if ok then pcall(function() require(RS.XianOrigins2) end); M.variants(O.VARIANTS) end end          -- every path leaves the White Room the same way: down
	return M.nWays
end
return M
