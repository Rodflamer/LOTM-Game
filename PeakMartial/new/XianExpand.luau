-- XianExpand v1 (2026-12-15)
-- 1. Prologue: {name}, 35, first day unemployed, a game bought with the last of the money, a voice, a desk corner, the white room.
--    The path (Beast / Demon / Human) is chosen there, as Xian's question: "What is your karmic stance?"
-- 2. Arcs: an ending reached on an arc's FIRST node is a BAD ENDING (you die; Xian sends you back at a permanent cost).
--    Every other arc ending passes through an aftermath chapter, so no arc stops after two beats.
-- 3. Every chapter offers at least three choices. Missing ones are added in a good / neutral / dark manner, each walking
--    the same road as an existing choice (same flags, same requirements), or onward from a linear chapter.
local RS = game:GetService("ReplicatedStorage")
local E = { done = setmetatable({}, { __mode = "k" }) }
local okPR, PR = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("XianProse", 5)) end); if not okPR or type(PR) ~= "table" then PR = {} end          -- v28 part 14: novel-length telling
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end

-- ══════════════════════════════════════════════ prologue
E.PRO = {
pregame = { title = "Day One of Nothing", desc = "Thirty-five. Unemployed since nine this morning. One game, bought with the last of the money.", location = "real_world",
logText = [[{name} is thirty-five years old and, as of nine o'clock this morning, unemployed.

The box of desk things is still by the door. A cactus. A mug that says WORLD'S OKAYEST EMPLOYEE. A letter folded into quarters so you don't have to read it again.

The bank app says 41.17. Rent is due in nine days.

So, naturally, you spent 39.99 of it on a game.

It's called Path of Xian. You saw one clip of it at two in the morning three weeks ago and you haven't stopped thinking about it since. It's an investment, you tell the cactus. In your mental health.

The cactus says nothing. It's that kind of cactus.]],
choices = {
	{ title = "Install it. You've earned one good day.", desc = "Nobody else is going to give you one.", karma = 0, leadsTo = "pm_pro_boot", flag = "pro_earned" },
	{ title = "Eat the last cup noodle first. Priorities.", desc = "You'll need your strength. For sitting.", karma = 1, leadsTo = "pm_pro_boot", flag = "pro_noodle" },
	{ title = "Text your mom that you're 'between opportunities'.", desc = "She replies with a thumbs up and a praying-hands emoji. Somehow that's worse.", karma = 3, leadsTo = "pm_pro_boot", flag = "pro_mom" },
	{ title = "Try to refund it. Be responsible.", desc = "There has to be a number to call. There is always a number to call.", karma = 2, leadsTo = "pm_pro_refund", flag = "pro_refund" },
} },
pm_pro_boot = { title = "Every Cultivator Begins as Nothing", desc = "The game starts. Six hours disappear.", location = "real_world",
logText = [[The install takes four minutes. The fan in your second-hand PC screams like it's being asked to lift a car.

There's no publisher logo. No studio name. Just black, then a mountain painted in ink, then a line of text that types itself out one letter at a time:

EVERY CULTIVATOR BEGINS AS NOTHING.

"Accurate," you say, out loud, to nobody.

You play for six hours. You don't notice the sun go down. Your character is a farm boy with a stick and no Qi, and he is the first thing in weeks that feels like it's going somewhere. At some point you realise you haven't checked the bank app once.

At some point, the room got very cold.]],
choices = {
	{ title = "Keep playing. One more stage.", desc = "It's always one more stage.", karma = 0, leadsTo = "pm_pro_voice", flag = "pro_one_more" },
	{ title = "Lean closer. The ink mountain is moving.", desc = "Very slightly. Like it's breathing.", karma = 2, leadsTo = "pm_pro_voice", flag = "pro_leaned" },
	{ title = "Notice your headset light is on. It isn't plugged in.", desc = "You tell yourself it's a reflection. It isn't.", karma = 1, leadsTo = "pm_pro_voice", flag = "pro_headset" },
} },
pm_pro_voice = { title = "A Voice in the Room", desc = "A voice. Not from the speakers. From the room.", location = "real_world",
logText = [[The game pauses itself.

Not a menu. The whole screen just stops, mid-swing, your farm boy frozen with his stick in the air. The fan goes silent. The fridge goes silent. The whole apartment holds its breath.

Then a voice speaks. Not from the speakers. Not from the headset. From the room. From just behind your left ear, close enough that you feel it on your neck:

"What is your karmic stance?"

It is very calm. It sounds like it has asked this question a great many times, and it is still, somehow, interested in the answer.]],
choices = {
	{ title = "\"...Good? I'm good. I think I'm good?\"", desc = "Your voice cracks on the second 'good'.", karma = 4, leadsTo = "pm_pro_fall", flag = "pro_said_good" },
	{ title = "\"WHO SAID THAT.\"", desc = "You're standing up before you finish the sentence.", karma = 0, leadsTo = "pm_pro_fall", flag = "pro_who" },
	{ title = "\"It's a bug. It's a voice line. It's a bug.\"", desc = "You close it. Then you pull the plug, to be sure.", karma = -2, leadsTo = "pm_pro_unplug", flag = "pro_bug" },
	{ title = "Say nothing. Turn around very slowly.", desc = "There's nobody there. That is not better.", karma = 2, leadsTo = "pm_pro_fall", flag = "pro_turned" },
} },
pm_pro_fall = { title = "Exit, Stage Left", desc = "Your body has decided it is leaving. It does not take the stairs.", location = "real_world",
logText = [[Whatever you meant to do next, your body has already decided: it is leaving.

You shove back from the desk. The office chair, which has been dying for two years, picks this moment to lose a wheel. Your heel lands on the cup noodle lid. Your other foot finds the headset cable.

For one long, strange moment you are horizontal in the air, and you have time to think, very clearly: oh. So this is how those articles happen.

The corner of the desk meets your temple with a sound like a dropped melon.

The last thing you see is the screen. The game has unpaused. Your farm boy has turned around. He is looking out of the monitor, right at you, and he looks sorry.

Then nothing.]],
choices = {
	{ title = "Let go.", desc = "There is nothing. Then, slowly, there is white.", karma = 0, leadsTo = "pm_pro_white", flag = "pro_died" },
} },
pm_pro_white = { title = "The White Room", desc = "You wake up. That is the first surprise.", location = "void",
logText = [[You wake up, which is the first surprise.

There is no pain. There is no desk, no apartment, no noodle lid. There is a room, if a room can be made entirely of white: no walls you can find, no floor you can feel, a light that comes from everywhere and casts no shadow.

You are standing. You are wearing what you died in. Sweatpants. One sock.

You touch your temple. Nothing. Smooth.

"Ah," says the voice. The same one. Calm, interested, and now in front of you. "You are awake. Good. I am afraid that was my fault."]],
choices = {
	{ title = "\"Am I dead?\"", desc = "\"Yes,\" says the voice. \"Quite thoroughly. I am sorry.\"", karma = 2, leadsTo = "meet_xian", flag = "pro_asked_dead" },
	{ title = "\"You KILLED me?\"", desc = "\"I startled you. The desk killed you. But I accept the blame.\"", karma = -2, leadsTo = "meet_xian", flag = "pro_blamed" },
	{ title = "\"...Is this still the game?\"", desc = "A pause. \"In a manner of speaking. A much better one.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_asked_game" },
	{ title = "Check whether you still have the sock.", desc = "You do. Small mercies.", karma = 3, leadsTo = "meet_xian", flag = "pro_sock" },
} },
-- v22: the roads that turn away from the game still end in the white room, each in its own way
pm_pro_refund = { title = "The Responsible Thing", desc = "The refund goes through. 39.99, back where it belongs.", location = "real_world",
logText = [[The refund button is greyed out. 'This purchase cannot be refunded.' You don't remember agreeing to that.

So you do the responsible thing, which is also the most annoying thing: you call. Forty minutes of hold music, the same eight bars of something that might once have been jazz. Then a voice so tired it sounds folded says, "...Okay. Just this once."

39.99. Back in the account. The bank app says 81.16 and, for the first time today, you feel like an adult.

You put on real shoes and walk to the corner store, because adults buy groceries. On the way you make a plan out loud, quietly, like a crazy person: a CV tonight. Three applications tomorrow. No more games until you have a job. Maybe not even then. The cactus would be proud, if it were the kind of cactus that felt things.

It's dark by the time you come back up the stairs with the bag.]],
choices = {
	{ title = "Rice, eggs, and a bag of oranges. Adult food.", desc = "Vitamins. You are turning your life around.", karma = 0, leadsTo = "pm_pro_doorway", flag = "pro_groceries" },
	{ title = "Rice, eggs, and one very fancy chocolate bar. Balance.", desc = "It's not a waste if it's only two dollars. That's the rule.", karma = 0, leadsTo = "pm_pro_doorway", flag = "pro_lottery" },
	{ title = "Nothing. Walk the long way home to think.", desc = "Being responsible is easier when you don't go into shops.", karma = 0, leadsTo = "pm_pro_doorway", flag = "pro_long_walk" },
} },
pm_pro_doorway = { title = "Someone Is Home", desc = "You open your door. Someone is already inside.", location = "real_world",
logText = [[Your key sticks in the lock, the way it always does. You lean on the door with your shoulder and it gives all at once.

The lights are off. You didn't leave them off.

There is someone standing in the middle of your apartment.

Not a burglar. A burglar would move. This just stands there, by the desk, by the computer you didn't turn on, and it is white. Not white like a sheet. White like someone cut the shape of a person out of the world and there was nothing behind it but light.

It turns its head toward you, very slowly, like it is interested in the answer to a question you haven't been asked yet.

You step back. Your heel catches the box of desk things you left by the door. The mug goes one way. The cactus goes the other. You go backwards, and the doorknob is exactly where the back of your head is going to be.

You hear it before you feel it. Then you don't feel anything.

The last thing you see, upside down, is the white figure kneeling beside you. It looks sorry.]],
choices = {
	{ title = "...", desc = "There is nothing. Then, slowly, there is white.", karma = 0, leadsTo = "pm_pro_white_door", flag = "pro_died" },
} },
pm_pro_white_door = { title = "The White Room", desc = "You wake up. That is the first surprise.", location = "void",
logText = [[You wake up, which is the first surprise.

There is no pain. There is no doorway, no apartment, no groceries rolling down the stairs. There is a room, if a room can be made entirely of white: no walls you can find, no floor you can feel, a light that comes from everywhere and casts no shadow.

You are standing. You are wearing what you died in. Real shoes, for once.

You touch the back of your head. Nothing. Smooth.

"Ah," says a voice. Calm, interested, and in front of you. The figure from your apartment, except here it fits. "You are awake. Good. I am afraid that was my fault. I was waiting for you, and I forgot how I look to people who are not expecting me."]],
choices = {
	{ title = "\"Am I dead?\"", desc = "\"Yes,\" says the voice. \"Quite thoroughly. I am sorry.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_asked_dead" },
	{ title = "\"You were IN MY APARTMENT.\"", desc = "\"I was. The doorknob was not my idea. But I accept the blame.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_blamed" },
	{ title = "\"I got the refund. I was being responsible.\"", desc = "\"I know,\" it says. \"That is partly why I came.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_was_responsible" },
	{ title = "Check whether you still have the chocolate bar.", desc = "You don't. You've still got the wrapper. You must have eaten it on the stairs.", karma = 0, leadsTo = "meet_xian", flag = "pro_ticket" },
} },
pm_pro_unplug = { title = "Pull the Plug", desc = "The screen goes black. The voice does not.", location = "real_world",
logText = [[You close the game. Alt-F4. Nothing. You hold the power button. Nothing. So you crawl under the desk and yank the plug out of the wall, and the fan dies, and the screen goes black, and the apartment is dark and quiet and normal.

You sit on the floor with the plug in your hand and laugh, a little too loudly. A bug. A voice line. Obviously.

"That will not help," says the voice, from the dark, from right beside you, patient as anything.

You are up and moving before you decide to. The bathroom is the only room with a lock. You get the door shut, the bolt across, and your back against it, breathing like you've run a mile. The light over the mirror buzzes on.

In the mirror, behind your shoulder, something white is standing in the bathtub.

You spin round. The bath mat does not spin with you. It goes one way and your feet go the other, and the edge of the tub comes up to meet you like it has been waiting all day.

The last thing you see is the white thing in the tub, leaning down. It looks sorry.]],
choices = {
	{ title = "...", desc = "There is nothing. Then, slowly, there is white.", karma = 0, leadsTo = "pm_pro_white_tub", flag = "pro_died" },
} },
pm_pro_white_tub = { title = "The White Room", desc = "You wake up. That is the first surprise.", location = "void",
logText = [[You wake up, which is the first surprise.

There is no pain. There is no bathroom, no mirror, no plug still in your hand. There is a room, if a room can be made entirely of white: no walls you can find, no floor you can feel, a light that comes from everywhere and casts no shadow.

You are standing. You are wearing what you died in. Sweatpants. One sock. The bath mat is, mercifully, gone.

You touch your temple. Nothing. Smooth.

"Ah," says the voice. The same one from the dark. "You are awake. Good. I am afraid that was my fault. You cannot unplug me, by the way. Many have tried. You were the first to try a bathroom."]],
choices = {
	{ title = "\"Am I dead?\"", desc = "\"Yes,\" says the voice. \"Quite thoroughly. I am sorry.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_asked_dead" },
	{ title = "\"You were in my BATHTUB.\"", desc = "\"Briefly. The tub did the rest. But I accept the blame.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_blamed" },
	{ title = "\"So it wasn't a bug.\"", desc = "A pause. \"No. I have been called worse.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_not_bug" },
	{ title = "Check whether you still have the sock.", desc = "You do. Small mercies.", karma = 0, leadsTo = "meet_xian", flag = "pro_sock" },
} },
pm_pro_stance = { title = "What Is Your Karmic Stance?", desc = "Xian asks again. This time, nobody falls over.", location = "void",
logText = [["Every soul that crosses into that world leans," Xian says. "Toward hunger. Toward ambition. Toward order. Not good or evil. Those you will choose a thousand times a day. This is older. It is the shape you take when nobody is watching."

The white around you stirs. Three shapes rise out of it: a beast with its head low, a crowned shadow, a hand holding a brush.

"So. One more time. And this time, I promise, nobody will fall over."

"What is your karmic stance?"]],
choices = {} },
}
E.MEET = [[It takes shape slowly, the way your eyes adjust to a dark room, except the opposite.

A figure. Pure white against pure white. No face you can hold in memory. When it moves, the light moves with it.

"I am Xian," it says. "And I owe you an apology, {name}. I asked you a question in a voice you were not ready for, in a room that was not built for it. I did not mean for you to fall."

It considers you, from the hair down to whatever is on your feet, as if all of it is very interesting.

"Your old world is closed to you now. I cannot open it again. But there is another, and it is very large, and very old, and in it a person can climb as high as they are willing to climb. It is not mine. I only keep its door. You came looking for a game. What you found is real enough that every choice you make will matter."]]
E.STANCE = {
	{ "beast", "\"I take what I need, and I guard what's mine.\"", 0 },
	{ "demon", "\"I want more. I always have.\"", -3 },
	{ "human", "\"I want to build something that lasts.\"", 3 },
}

-- ══════════════════════════════════════════════ arcs: bad endings and aftermaths
-- an ending on the first node of an arc is far too early: it is a death
E.BAD = {
bx_net = { ["Keep walking"] = { "BAD ENDING: Sold by Weight", [[You keep walking. You are good at it.

Three markets later, in a town whose name you never learn, a net comes down over you from a rooftop and the world goes small and smells of hemp.

They sell you by weight, like the others. In the cage beside yours is the thing that was almost a person, the one that told you to go. It doesn't say anything this time. It doesn't need to.

You die in the cage on the ninth day, of nothing anyone bothers to name.

Then white. The same white. "That," says Xian, gently, "was one ending. It is not the one I would have chosen for you." And you are on the road again, at the market's edge, one breath before you walked past. Something in you stays caged.]], "Wake at the market's edge" } },
yx_third = {
	["Break the stone"] = { "BAD ENDING: Nothing Left to Point At", [[The stone breaks easily, as if it had been waiting to. The two arrows that pointed where you have been crumble with it. So does the road behind you.

It takes you a while to understand. Without the stone there is no way back to either half of you, and without either half there is not quite enough of you to stand on. You go thin. Then you go out, like a lamp nobody is watching.

White. Xian, sounding tired: "Nobody should be pointed at. You were right. But you were the thing it pointed at." You wake beside the stone, whole and cracked down the middle, and the stone is whole too. It will not point at you again.]], "Get up, cracked" },
	["Carve a fourth arrow"] = { "BAD ENDING: The Perfect Arrow", [[You carve slowly, because it matters. A day. A season. The fourth arrow has to point at whoever comes next, and you don't know who that is yet, so you keep correcting it.

You are still carving when your hair goes white. You are still carving when your hands stop. The arrow is perfect. It points at an empty road.

White. "Kind," says Xian. "And far too early. You spent a whole life making a door for someone else and never walked through your own." You wake at the stone with a chisel in your hand and a lifetime missing from your Qi.]], "Put the chisel down" } },
nx_coin = { ["Give the coin back"] = { "BAD ENDING: Called For You", [[The beggar takes the coin. Their fingers are very cold.

"Everyone calls it in the end," they say. "If you won't, I'll call it for you."

They flip it. It lands on its edge, on the teeth, and the teeth close.

You don't feel much. That is the strangest part.

White. "You tried to walk away from yourself," says Xian. "It almost never works." You wake on the trade road with the coin in your fist and a bite out of your Qi that will not grow back.]], "Wake on the trade road" } },
}
local function badGeneric(a, c)
	return { "BAD ENDING: " .. (a.title or "Too Soon"), "You chose to leave it there, before it had really begun: \"" .. tostring(c.title) .. "\". It follows you anyway. It catches you on a quiet road, and it is quick.\n\nWhite. \"Too soon,\" says Xian. \"Far too soon.\" You wake where you turned away, lighter by something you will not get back.", "Wake on the road" }
end
E.FALL = {
	"It is over, or over enough. The road is where you left it, patient as roads are. You stand at the edge of it for a while and let what just happened settle into whatever part of you keeps such things.",
	"Afterwards there is always the same quiet. Your hands are steady. You are not sure they should be. Somewhere behind you, the thing you chose goes on happening without you.",
	"Nobody will write this down. That is almost the worst part, and almost the best. You are the only record now, and you have not decided what kind of record you want to be.",
	"You find you are hungry, which feels like an insult. You eat anyway. Cultivators who forget to eat after the hard choices do not stay cultivators for long.",
	"The Qi in you has shifted the way a river shifts after a flood: the same water, new banks. You will be feeling out the shape of this for a long time.",
	"Xian does not speak. But for a moment, at the very edge of hearing, you think you feel it notice. Not approve. Not judge. Notice.",
}
E.FALLC = {
	{ { "Carry it quietly", "You tell no one. It sits in you like a stone in a river, and the water learns to go round it.", 0, { insight = 3 }, "quiet" },
	  { "Make something good of it", "You find the nearest person who needs a hand and give them yours. It balances nothing. It helps.", 5, { qi = 0.15 }, "good" },
	  { "Turn it into an edge", "Whatever it cost, you make sure it paid. You file the lesson to a point and keep it close.", -5, { stones = 1 }, "edge" } },
	{ { "Sit with it until it is quiet", "An hour, a night. When you stand, it stands with you, but it no longer pulls.", 0, { insight = 3 }, "quiet" },
	  { "Tell someone the truth of it", "Saying it out loud makes it smaller, and makes you more.", 5, { qi = 0.15 }, "good" },
	  { "Bury it and move on", "It is done. You do not owe it your attention, and you refuse to pay.", -5, { stones = 1 }, "edge" } },
}
function E.arcs(STEPS, A)
	local nArc, nBad = 0, 0
	for _, a in ipairs(A and A.list or {}) do
		local start = STEPS[a.start]
		if start and not start.stub then
			local depth, q, i, ends = { [a.start] = 1 }, { a.start }, 1, {}
			while q[i] do
				local id = q[i]; i += 1
				for _, c in ipairs(STEPS[id] and not STEPS[id].bespoke and STEPS[id].choices or {}) do
					if c.leadsTo == "__return" then table.insert(ends, { c = c, d = depth[id], at = id })
					elseif c.leadsTo and STEPS[c.leadsTo] and STEPS[c.leadsTo].arcTitle and not depth[c.leadsTo] then depth[c.leadsTo] = depth[id] + 1; table.insert(q, c.leadsTo) end
				end
			end
			local fid, made = a.id .. "_fallout", false
			for _, e in ipairs(ends) do
				if e.c.quiet then nBad += 1          -- part 55: walking past a memory is not a bad ending (the number still counts, saves know the others by it)
				elseif e.d <= 1 then
					nBad += 1
					local b = (E.BAD[a.id] or {})[e.c.title] or badGeneric(a, e.c)
					local bid = a.id .. "_bad" .. nBad
					STEPS[bid] = { id = bid, title = b[1], branchName = b[1], arcTitle = a.title, desc = "", logTitle = b[1], logText = b[2], location = STEPS[e.at].location or start.location,
						bespoke = true, badEnding = true, noInstants = true, noLoops = true, loops = {}, fx = { story = -0.01, karma = -2, flag = "bad_end_" .. a.id },
						choices = { { title = b[3] or "Wake on the road", desc = "Xian sends you back. Something stays broken.", karma = 0, leadsTo = "__return", flag = "died_once" } } }
					e.c.leadsTo = bid
				else
					e.c.leadsTo = fid
					if not made then
						made = true; nArc += 1
						local h = hash(a.id)
						local ch = {}
						for _, x in ipairs(E.FALLC[h % 2 + 1]) do table.insert(ch, { title = x[1], desc = x[2], karma = x[3], fx = x[4], leadsTo = "__return", flag = a.id .. "_after_" .. x[5], recap = x[2] }) end
						STEPS[fid] = { id = fid, title = "After: " .. (a.title or "the road"), branchName = "After: " .. (a.title or "the road"), arcTitle = a.title, desc = "What it leaves behind.", logTitle = "After: " .. (a.title or ""),
							logText = ((PR.FALL and #PR.FALL > 0) and PR.FALL[h % #PR.FALL + 1] or E.FALL[h % #E.FALL + 1]) .. "\n\nIt stays with you. What you do with it is the last thing it asks of you.", fall = h,
							location = start.location, bespoke = true, noInstants = true, loopCount = 2, choices = ch }
					end
				end
			end
		end
	end
	return nArc, nBad
end

-- ══════════════════════════════════════════════ at least three choices everywhere
E.POOL = {
good = {
	{ "Leave it better than you found it", "Before you go you set right what you can: a fallen pole, a cold fire, a frightened face." },
	{ "Speak for the one nobody is listening to", "There is always one. You make room for them to be heard." },
	{ "Share what you have before you move on", "It is not much. It is more than they had." },
	{ "Take the harder road so someone else won't have to", "The easy way you leave for whoever comes after." },
	{ "Keep a promise nobody would blame you for breaking", "Small, quiet, and kept." },
	{ "Bind a wound that isn't yours", "Your hands know how. Your heart takes a moment longer." },
	{ "Leave a mark for whoever walks here next", "Scratched into stone: water this way, danger that way." },
	{ "Ask what they need, and listen", "Not what you think they need. What they say." },
	{ "Give the credit away", "Let someone else be the one who did it. You know." },
	{ "Stand between the weak and what is coming", "You do not have to. That is why it counts." } },
neutral = {
	{ "Watch a while longer before you commit", "Patience shows you the one thing everyone else missed." },
	{ "Ask one more question", "The answer is not the one you expected, and it is useful." },
	{ "Write down everything you have seen", "Ink remembers what Qi forgets." },
	{ "Breathe until your head is clear", "Ten breaths. The choice is the same. You are not." },
	{ "Count the exits, then decide", "Old habit. Good habit." },
	{ "Let someone else speak first", "People tell you a great deal when you leave them a silence." },
	{ "Test the ground with a single step", "It holds. You go on." },
	{ "Trust your gut and stop arguing with it", "It has kept you alive this far." },
	{ "Study the Qi of the place", "Every place breathes. This one breathes in a way you will know again." },
	{ "Keep your face still and your thoughts your own", "Nobody here reads you today." } },
dark = {
	{ "Take what you can carry before you go", "Nobody was using it. Nobody saw." },
	{ "Make sure they remember who you are", "Fear is a kind of respect, and it keeps better." },
	{ "Learn their weakness, just in case", "You will probably never need it. Probably." },
	{ "Promise anything and mean none of it", "Words are cheap. You spend them freely." },
	{ "Leave no one behind who could follow", "Loose ends are how cultivators die." },
	{ "Let them think you are weaker than you are", "Underestimated is the safest place to stand." },
	{ "Pocket the advantage nobody is watching", "It was lying there. You were not." },
	{ "Feed on the fear in the room", "It tastes like copper, and it fills you up." },
	{ "Sell what you learned here to the highest bidder", "Information is a coin that spends twice." },
	{ "Break something they will need later", "Quietly. They will call it bad luck." } },
}
local KARMA, FX = { good = 5, neutral = 0, dark = -5 }, { neutral = { insight = 2 }, dark = { stones = 0.3 } }
local function short(s) s = tostring(s or ""); if #s > 46 then s = s:sub(1, 44) .. "..." end return s end
local function gateLoops(s)
	if s.gateLoops then return s.gateLoops end
	if s.isHub then return 0 end
	local h = hash(s.id)
	local n = math.max(#(s.loops or {}), s.loopCount or (s.major and 5) or (3 + h % 3))
	return s.long and math.min(4, n) or (h % 3 == 0 and 2 or 1)
end
local function make(s, kind, sib, toTitle)
	local p = E.POOL[kind]; local e = p[hash(s.id .. kind) % #p + 1]
	local c = { title = e[1], desc = e[2] .. (sib and ("  Same road as \"" .. (short(sib.title):gsub("[\"\u{201C}\u{201D}]", "")) .. "\".") or ("  Leads on: " .. short(toTitle) .. ".")), karma = KARMA[kind], fx = FX[kind], recap = e[2], added = true }
	if sib then c.leadsTo, c.req, c.major, c.flag, c.lockFlag, c.gate = sib.leadsTo, sib.req, sib.major, sib.flag, sib.lockFlag, sib.gate end
	return c
end
local function roads() local ok, r = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("XianRoads", 10)) end); return ok and r or { C = {} } end
function E.choices(STEPS)
	local n = 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and not s.bespoke and not s.stub and not s.isVariantNode and s.location ~= "void" and s.location ~= "real_world" and id ~= "pregame" then
			local ch = s.choices or {}
			if #ch == 0 and s.nextStep and STEPS[s.nextStep] then
				local to, g = s.nextStep, gateLoops(s)
				s.choices = {}
				local own = roads().C[id]          -- part 49: this chapter's own three choices
				if own then s.ownRoads = true end
				for i, k in ipairs({ "good", "neutral", "dark" }) do local c = own and { title = own[i][1], desc = own[i][2], recap = own[i][2], karma = KARMA[k], fx = FX[k] } or make(s, k, nil, STEPS[to].title or to); c.leadsTo = to; c.req = g > 0 and { loops = g } or nil; table.insert(s.choices, c) end
				s.nextStep = nil; n += 3
			elseif #ch >= 1 and #ch <= 2 then
				local live = {}
				for _, c in ipairs(ch) do if c.leadsTo and not (STEPS[c.leadsTo] and STEPS[c.leadsTo].badEnding) then table.insert(live, c) end end
				if #live > 0 then
					local hasG, hasD = false, false
					for _, c in ipairs(ch) do if (c.karma or 0) > 0 then hasG = true elseif (c.karma or 0) < 0 then hasD = true end end
					local want = {}
					if not hasG then table.insert(want, "good") end
					if not hasD then table.insert(want, "dark") end
					table.insert(want, "neutral")
					for _, k in ipairs(want) do
						if #s.choices >= 3 then break end
						local sib = live[1]
						for _, c in ipairs(live) do
							local kv, sv = c.karma or 0, sib.karma or 0
							if (k == "good" and kv > sv) or (k == "dark" and kv < sv) or (k == "neutral" and math.abs(kv) < math.abs(sv)) then sib = c end
						end
						table.insert(s.choices, make(s, k, sib)); n += 1
					end
				end
			end
		end
	end
	return n
end

-- ══════════════════════════════════════════════ v2: detours, so no stretch of road is a straight line
-- A chapter whose every choice leads to the same next chapter gets a side road: one of its choices (an added one
-- if it has any) turns off into a detour scene that rejoins further on. Some detours are two scenes long, and
-- where the next chapter carries no flags or rewards a detour may cut straight past it. Flags on a turned choice
-- are kept (a flag is set by the choice, wherever it leads).
E.DETOUR = {
	{ "The Long Way Round", "The direct road is watched, or flooded, or simply wrong in a way you can feel in your teeth. You take the long way. It winds through country nobody bothers to name, and every turn of it is a small decision of its own.", { "Help the farmer whose cart is stuck", "It costs you an hour and a clean robe." }, { "Read the land as you go", "You learn more from the long way than the short one ever taught." }, { "Take the toll road and skip the toll", "The keeper is asleep. You don't wake him." } },
	{ "A Stranger at the Fire", "Someone has made camp where you meant to rest. They are travel-worn, armed, and pretend not to be watching you. There is room at the fire for two, if you want it.", { "Share your food and sit", "They tell you which roads are safe this season." }, { "Sit apart and listen", "They talk in their sleep. Useful things." }, { "Take their place by the fire", "They leave without a word. They leave their pack too." } },
	{ "Rumours in a Tea House", "The tea is bad and the gossip is worse, which is to say it is excellent. Everyone here knows something about where you are going. Most of it is wrong. Not all of it.", { "Pay for the old man's tea", "He knows more than the young ones, and tells it straight." }, { "Drink slowly and say nothing", "By the third pot you know who is lying." }, { "Start a rumour of your own", "By morning the whole road will be looking the wrong way." } },
	{ "The Shortcut Nobody Takes", "A path through the hills that cuts the journey in half. The locals make a sign against bad luck when you ask about it. That is either superstition or advice.", { "Mark the path for others", "If it is safe, nobody should have to fear it again." }, { "Walk it carefully", "Something old lives here. It lets you pass." }, { "Run it and dare it to stop you", "Nothing does. You arrive breathless and early." } },
	{ "Someone Is Following", "Three turns back you noticed the same hat. Two turns back, the same limp. Whoever it is, they are not good at this, which makes them either harmless or bait.", { "Turn and ask what they need", "A runaway apprentice. You point them somewhere safe." }, { "Lose them in a crowd", "Old trick. Still works." }, { "Let them catch up in a dark place", "They won't follow anyone again." } },
	{ "A Price Asked at the Bridge", "The bridge is the only crossing for a day's walk, and the people holding it have decided it is theirs. They want something. They always want something.", { "Pay for the family behind you too", "The children wave you over." }, { "Haggle like a merchant", "You cross for half, and they respect you for it." }, { "Cross without paying", "They try to stop you. They learn." } },
	{ "An Old Debt Called In", "A face from earlier in your road, waiting where you would have to pass. They helped you once, or you helped them. Either way, they think something is owed.", { "Pay it and more", "Debts paid gladly come back as friends." }, { "Pay exactly what is owed", "Square. Clean. Nobody owes anybody." }, { "Deny you ever met", "They curse your name. Names heal." } },
	{ "A Quiet Hour", "No one needs anything from you. Nothing is chasing you. It is so unusual that you almost don't recognise it. A stream, a flat stone, an hour.", { "Spend it teaching a child to breathe", "The village kid copies your posture badly and beautifully." }, { "Spend it cultivating", "The Qi here is clean. You drink it in." }, { "Spend it plotting", "By the end of the hour you have three plans and a spare." } },
	{ "The Abandoned Shrine", "Moss on the steps, a cracked bowl, a god whose name has worn off the stone. Someone still leaves incense here, though. The ash is fresh.", { "Clean the shrine", "It takes an hour. Something in the air approves." }, { "Meditate where they prayed", "Old devotion soaks into stone. You feel it settle in you." }, { "Take the offering coins", "The god does not stop you. Gods rarely do." } },
	{ "Weather Turns", "The sky goes the colour of a bruise and the rain comes sideways. Nobody travels in this. You will have to, or wait it out with whoever else is sheltering under the same eaves.", { "Carry an old woman's bundle through it", "She tells you a story the whole way. It was worth the soaking." }, { "Wait it out and watch the others", "Shelter makes strangers honest." }, { "Push through and leave them behind", "You arrive soaked, alone, and first." } },
	{ "A Merchant's Offer", "A merchant with too many rings and too few guards falls into step beside you. They have a proposition. It is the kind of proposition that has a second, quieter proposition folded inside it.", { "Guard the caravan honestly", "Good pay, and a name worth having on this road." }, { "Hear the whole offer, accept none of it", "Now you know who is buying what, and why." }, { "Accept, then cheat the cheater", "The rings look better on you anyway." } },
	{ "The Wrong Turn", "You were sure of the road. The road was sure of something else. You end up somewhere you did not mean to be, which in your experience is where the interesting things happen.", { "Ask for directions at the nearest door", "Kindness, a meal, and a shorter way than the one you lost." }, { "Find your own way back", "You get lost twice more and learn the country thrice over." }, { "Take what the wrong place offers", "Nobody here knows your face. That is worth something." } },
}
local function stepOk(s, id)
	return type(s) == "table" and not s.bespoke and not s.stub and not s.isVariantNode and not s.badEnding and s.location ~= "void" and s.location ~= "real_world" and id ~= "pregame"
end
local function targets(s)
	local t, n = {}, 0
	for _, c in ipairs(s.choices or {}) do local to = c.leadsTo; if to and to ~= "__return" and not t[to] then t[to] = true; n += 1 end end
	if s.nextStep and not t[s.nextStep] then t[s.nextStep] = true; n += 1 end
	return t, n
end
local function only(t) for k in pairs(t) do return k end end
local function skipSafe(STEPS, N)          -- may a detour walk past N without losing anything?
	if not N or not stepOk(N, N.id) or N.isHub or N.fx or N.major or N.isArcStart then return nil end
	local t, k = targets(N); if k ~= 1 then return nil end
	for _, c in ipairs(N.choices or {}) do local loopsOnly = type(c.req) == "table" and next(c.req) == "loops" and next(c.req, "loops") == nil; if c.flag or (c.req and not loopsOnly) or c.setPath or c.major or c.gate or c.lockFlag then return nil end end
	local to = only(t); if not STEPS[to] or STEPS[to].badEnding then return nil end
	return to
end
local TAILS = { "Your own road can have you back in an hour. It isn't going anywhere.", "You had somewhere to be. You find you don't mind.", "You will get there. The road has only bent a little.", "The other road joins this one again further on, or so the signpost says.", "Nobody is waiting there yet. You can afford the hour." }          -- part 53
local function scene(STEPS, did, s, sc, to, toTitle, skipTo)
	local ch = {}
	local K, F = { 4, 0, -4 }, { { insight = 2 }, { qi = 0.08 }, { stones = 0.5 } }
	for i = 1, 3 do
		local x = sc[2 + i]
		table.insert(ch, { title = x[1], desc = x[2], karma = K[i], fx = F[i], leadsTo = to, recap = x[2], added = true })
	end
	if skipTo and STEPS[skipTo] then
		local c = ch[3]; c.leadsTo = skipTo; c.desc = c.desc .. "  You cut a corner, and miss whatever was round it."
	end
	STEPS[did] = { id = did, title = sc[1], branchName = "Detour: " .. sc[1], arcTitle = s.arcTitle, location = s.location, desc = "A side road off " .. tostring(s.title or "the road") .. ".",
		logTitle = sc[1], logText = ((PR.DETOUR and PR.DETOUR[sc[1]]) or sc[2]) .. "\n\n" .. TAILS[(function() local h = 7; for i = 1, #did do h = (h * 31 + did:byte(i)) % 1000003 end; return h end)() % #TAILS + 1],
		loops = {}, noLoops = true, noInstants = true, bespoke = true, detour = true, sideOf = sc[1], choices = ch }
end
-- part 61: you can only wander off where there is somewhere to wander to (not in a throne room, a cave or the middle of a rite), and nobody meets the same stranger twice
local OPEN = { road = true, town = true, wild = true, ruin = true }
local SHUT = { "hall", "sanctum", "convergence", "siege", "observatory", "marches", "perimeter", "falling", "sunken", "library", "within" }
function E.isOpen(loc)
	loc = tostring(loc); local ok, k = pcall(function() return require(RS.XianScene).kind(loc) end)
	if not (ok and OPEN[k]) then return false end
	for _, w in ipairs(SHUT) do if loc:find(w, 1, true) then return false end end
	return true
end
-- the people of the road, and the road itself, are met on the road. Nobody cooks pills over a fire in the middle of a rite
-- part 69: when somebody is in front of you waiting for an answer, nobody offers you a pig
local function talk(s)
	for _, c in ipairs(s.choices) do if type(c) == "table" and not c.gate and tostring(c.title):find("^[\"']") then return true end end
	return false
end
function E.sweep(STEPS)
	local n = 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and not s.arcTitle and not s.gateAct and type(s.choices) == "table" and s.location and not s.isHub and (not E.isOpen(s.location) or talk(s)) then
			local keep, main = {}, 0
			for _, c in ipairs(s.choices) do if c.genEntry or tostring(c.leadsTo):match("^sd_") or (c.gate and tostring(c.title):match("^Eat the ")) then else table.insert(keep, c); if not c.gate and c.leadsTo then main += 1 end end end
			if main >= 1 and #keep < #s.choices then n += #s.choices - #keep; s.choices = keep end
		end
	end
	return n
end
-- part 69: a page about the road is only read when the road is really walked: from one open place to another one
function E.travels(STEPS, s)
	local x = s
	for _ = 1, 6 do
		if not (x and (x.sideOf or x.braid)) then break end
		local to = x.nextOn or (x.choices and x.choices[1] and x.choices[1].leadsTo); x = to and STEPS[to] or nil
	end
	return x ~= nil and x ~= s and tostring(x.location) ~= tostring(s.location) and x.location ~= "sealed_throne_gate"          -- part 72: nobody turns off on the last steps up to the palace
end
function E.step(G, id, STEPS)
	G.flags = G.flags or {}
	for _ = 1, 3 do
		local s = STEPS[id]; if not s or not s.sideOf then return id end
		local open = E.isOpen(s.location) and E.travels(STEPS, s)
		G.flags.wayT = type(G.flags.wayT) == "table" and G.flags.wayT or {}
		local was = G.flags.wayT[s.sideOf]
		if open and (not was or was == id) then G.flags.wayT[s.sideOf] = id; return id end
		id = s.choices[1].leadsTo
	end
	return id
end
function E.branch(STEPS)
	local made, ids = 0, {}
	for id in pairs(STEPS) do table.insert(ids, id) end
	table.sort(ids)
	for _, id in ipairs(ids) do
		local s = STEPS[id]
		if stepOk(s, id) and not s.ownRoads and #(s.choices or {}) >= 2 then
			local t, k = targets(s)
			if k == 1 then
				local N = only(t)
				local NS = STEPS[N]
				if NS and not NS.badEnding then
					local h = hash(id)
					local turn
					for i = #s.choices, 1, -1 do local c = s.choices[i]; if c.added and c.leadsTo == N then turn = c break end end
					if not turn then for i = #s.choices, 1, -1 do local c = s.choices[i]; if c.leadsTo == N and not c.setPath and not c.major then turn = c break end end end
					if turn then
						local did = id .. "_way"
						local sc = E.DETOUR[made % #E.DETOUR + 1]          -- part 55: in turn, not by chance; two neighbours had the same two detours
						local toTitle = NS.branchName or NS.title or N
						if h % 4 == 0 then          -- a two-scene detour
							local d2 = id .. "_way2"
							local sc2 = E.DETOUR[(made + 5) % #E.DETOUR + 1]
							if not STEPS[d2] then scene(STEPS, d2, s, sc2, N, toTitle, skipSafe(STEPS, NS)) end
							if not STEPS[did] then scene(STEPS, did, s, sc, d2, sc2[1], nil); STEPS[did].choices[3].leadsTo = N; STEPS[did].choices[3].desc ..= "  You turn back to the main road." end
						elseif not STEPS[did] then
							scene(STEPS, did, s, sc, N, toTitle, skipSafe(STEPS, NS))
						end
						turn.leadsTo = did
						turn.desc = (tostring(turn.desc or ""):gsub("  Same road as \"[^\"]*\"%.", "")) .. "  Turns off onto a side road."
						made += 1
					end
				end
			end
		end
	end
	return made
end

function E.install(STEPS, A)
	-- safe to run again: XianGame installs once on the first render and again after the async story merge,
	-- which puts the original pregame back. Everything below is idempotent.
	for id, s in pairs(E.PRO) do s.id = id; s.branchName = s.branchName or s.title; s.logTitle = s.logTitle or s.title; s.loops = {}; s.bespoke = true; s.noInstants = true; STEPS[id] = s end
	local okD, D = pcall(function() return require(RS:FindFirstChild("XianData")) end)
	local blurb = {}
	if okD and type(D) == "table" and type(D.PATHS) == "table" then for _, x in ipairs(D.PATHS) do blurb[x.id] = x.shortDesc or x.desc end end
	local st = STEPS.pm_pro_stance; st.choices = {}
	for _, p in ipairs(E.STANCE) do
		local pid = p[1]
		table.insert(st.choices, { title = p[2], desc = "PATH OF THE " .. pid:upper() .. ".  " .. tostring(blurb[pid] or ""), karma = p[3], leadsTo = "bloodline_reveal", flag = "stance_" .. pid, setPath = pid, hidden = true, rulesDesc = true,
			recap = "You answered Xian's question. Your stance: the " .. pid .. ".", gate = function(G) return G.path == nil or G.path == "none" or G.path == pid end })
	end
	local mx = STEPS.meet_xian
	if mx then mx.logText = E.MEET; mx.bespoke = true; for _, c in ipairs(mx.choices or {}) do if c.leadsTo == "bloodline_reveal" then c.leadsTo = "pm_pro_stance" end end end
	local br = STEPS.bloodline_reveal
	if br and type(br.logText) == "string" then br.logText = br.logText:gsub("'Before you choose a path,' Xian says", "'Before you walk it,' Xian says"):gsub("Most mortals do not know this%. Most never will%.", "It is asleep. Most mortals never wake theirs.") end
	if br then for _, c in ipairs(br.choices or {}) do if c.flag == "asked_bloodline" then c.desc = "'Nothing, yet. It sleeps until you earn it. Cultivate, and one day it wakes. You will feel it when it does.'" end end end          -- part 38: a new save has no bloodline, so the text says it sleeps
	local ok1, a, b = pcall(E.arcs, STEPS, A)
	local ok2, n = pcall(E.choices, STEPS)
	local ok3, d = pcall(E.branch, STEPS)
	E.stats = { aftermaths = ok1 and a or tostring(a), bad = ok1 and b or 0, added = ok2 and n or tostring(n), detours = ok3 and d or tostring(d) }
	local ok4, sd = pcall(function() return require(RS:WaitForChild("XianSide")).install(STEPS, A) end)          -- v3: people, strange roads, ten choices
	E.stats.side = ok4 and sd or tostring(sd)
	local ok5, gd = pcall(function() return require(RS:WaitForChild("XianGen")).install(STEPS) end)          -- v4: the unwritten road (procedural side scenes)
	E.stats.gen = ok5 and gd or tostring(gd)
	local ok6, rl = pcall(function() return require(RS:WaitForChild("XianRealms")).install(STEPS) end)          -- part 42: realm-gated choices on the main road
	E.stats.realms = ok6 and rl or tostring(rl)
end
return E