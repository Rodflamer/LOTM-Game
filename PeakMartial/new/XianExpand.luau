-- XianExpand v1 (2026-12-15)
-- 1. Prologue: {name}, 35, first day unemployed, a game bought with the last of the money, a voice, a desk corner, the white room.
--    The path (Beast / Demon / Human) is chosen there, as Xian's question: "What is your karmic stance?"
-- 2. Arcs: an ending reached on an arc's FIRST node is a BAD ENDING (you die; Xian sends you back at a permanent cost).
--    Every other arc ending passes through an aftermath chapter, so no arc stops after two beats.
-- 3. Every chapter offers at least three choices. Missing ones are added in a good / neutral / dark manner, each walking
--    the same road as an existing choice (same flags, same requirements), or onward from a linear chapter.
local RS = game:GetService("ReplicatedStorage")
local E = { done = setmetatable({}, { __mode = "k" }) }
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end

-- ══════════════════════════════════════════════ prologue
E.PRO = {
pregame = { title = "Day One of Nothing", desc = "Thirty-five. Unemployed since nine this morning. One game, bought with the last of the money.", location = "real_world",
logText = [[{name} is thirty-five years old and, as of nine o'clock this morning, unemployed.

The box of desk things is still by the door. A cactus. A mug that says WORLD'S OKAYEST EMPLOYEE. A letter folded into quarters so you don't have to read it again.

The bank app says 41.17. Rent is due in nine days.

So, naturally, you spent 39.99 of it on a game.

It's called Peak Martial. You saw one clip of it at two in the morning three weeks ago and you haven't stopped thinking about it since. It's an investment, you tell the cactus. In your mental health.

The cactus says nothing. It's that kind of cactus.]],
choices = {
	{ title = "Install it. You've earned one good day.", desc = "Nobody else is going to give you one.", karma = 0, leadsTo = "pm_pro_boot", flag = "pro_earned" },
	{ title = "Eat the last cup noodle first. Priorities.", desc = "You'll need your strength. For sitting.", karma = 1, leadsTo = "pm_pro_boot", flag = "pro_noodle" },
	{ title = "Text your mom that you're 'between opportunities'.", desc = "She replies with a thumbs up and a praying-hands emoji. Somehow that's worse.", karma = 3, leadsTo = "pm_pro_boot", flag = "pro_mom" },
	{ title = "Try to refund it. Be responsible.", desc = "The refund button is greyed out. 'This purchase cannot be refunded.' You don't remember agreeing to that.", karma = 2, leadsTo = "pm_pro_boot", flag = "pro_refund" },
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
pm_pro_voice = { title = "What Is Your Karmic Stance?", desc = "A voice. Not from the speakers. From the room.", location = "real_world",
logText = [[The game pauses itself.

Not a menu. The whole screen just stops, mid-swing, your farm boy frozen with his stick in the air. The fan goes silent. The fridge goes silent. The whole apartment holds its breath.

Then a voice speaks. Not from the speakers. Not from the headset. From the room. From just behind your left ear, close enough that you feel it on your neck:

"What is your karmic stance?"

It is very calm. It sounds like it has asked this question a great many times, and it is still, somehow, interested in the answer.]],
choices = {
	{ title = "\"...Good? I'm good. I think I'm good?\"", desc = "Your voice cracks on the second 'good'.", karma = 4, leadsTo = "pm_pro_fall", flag = "pro_said_good" },
	{ title = "\"WHO SAID THAT.\"", desc = "You're standing up before you finish the sentence.", karma = 0, leadsTo = "pm_pro_fall", flag = "pro_who" },
	{ title = "\"It's a bug. It's a voice line. It's a bug.\"", desc = "You reach for the mouse to close it. Your hand is shaking too hard.", karma = -2, leadsTo = "pm_pro_fall", flag = "pro_bug" },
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
	{ title = "...", desc = "There is nothing. Then, slowly, there is white.", karma = 0, leadsTo = "pm_pro_white", flag = "pro_died" },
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
pm_pro_stance = { title = "What Is Your Karmic Stance?", desc = "Xian asks again. This time, nobody falls over.", location = "void",
logText = [["Every soul that enters my world leans," Xian says. "Toward hunger. Toward ambition. Toward order. Not good or evil. Those you will choose a thousand times a day. This is older. It is the shape you take when nobody is watching."

The white around you stirs. Three shapes rise out of it: a beast with its head low, a crowned shadow, a hand holding a brush.

"So. One more time. And this time, I promise, nobody will fall over."

"What is your karmic stance?"]],
choices = {} },
}
E.MEET = [[It takes shape slowly, the way your eyes adjust to a dark room, except the opposite.

A figure. Pure white against pure white. No face you can hold in memory. When it moves, the light moves with it.

"I am Xian," it says. "And I owe you an apology, {name}. I asked you a question in a voice you were not ready for, in a room that was not built for it. I did not mean for you to fall."

It considers you. Sweatpants. One sock.

"Your old world is closed to you now. I cannot open it again. But I have another, and it is very large, and very old, and in it a person can climb as high as they are willing to climb. You came looking for a game. What you found is real enough that every choice you make will matter."]]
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
				if e.d <= 1 then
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
							logText = E.FALL[h % #E.FALL + 1] .. "\n\nWhat happened in " .. (a.title or "that place") .. " stays with you. What you do with it is the last thing it asks of you.",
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
	local c = { title = e[1], desc = e[2] .. (sib and ("  Same road as \"" .. short(sib.title) .. "\".") or ("  Leads on: " .. short(toTitle) .. ".")), karma = KARMA[kind], fx = FX[kind], recap = e[2], added = true }
	if sib then c.leadsTo, c.req, c.major, c.flag, c.lockFlag, c.gate = sib.leadsTo, sib.req, sib.major, sib.flag, sib.lockFlag, sib.gate end
	return c
end
function E.choices(STEPS)
	local n = 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and not s.bespoke and not s.stub and not s.isVariantNode and s.location ~= "void" and s.location ~= "real_world" and id ~= "pregame" then
			local ch = s.choices or {}
			if #ch == 0 and s.nextStep and STEPS[s.nextStep] then
				local to, g = s.nextStep, gateLoops(s)
				s.choices = {}
				for _, k in ipairs({ "good", "neutral", "dark" }) do local c = make(s, k, nil, STEPS[to].title or to); c.leadsTo = to; c.req = g > 0 and { loops = g } or nil; table.insert(s.choices, c) end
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
		table.insert(st.choices, { title = p[2], desc = "PATH OF THE " .. pid:upper() .. ".  " .. tostring(blurb[pid] or ""), karma = p[3], leadsTo = "bloodline_reveal", flag = "stance_" .. pid, setPath = pid, hidden = true,
			recap = "You answered Xian's question. Your stance: the " .. pid .. ".", gate = function(G) return G.path == nil or G.path == "none" or G.path == pid end })
	end
	local mx = STEPS.meet_xian
	if mx then mx.logText = E.MEET; mx.bespoke = true; for _, c in ipairs(mx.choices or {}) do if c.leadsTo == "bloodline_reveal" then c.leadsTo = "pm_pro_stance" end end end
	local br = STEPS.bloodline_reveal
	if br and type(br.logText) == "string" then br.logText = br.logText:gsub("'Before you choose a path,' Xian says", "'Before you walk it,' Xian says") end
	local ok1, a, b = pcall(E.arcs, STEPS, A)
	local ok2, n = pcall(E.choices, STEPS)
	E.stats = { aftermaths = ok1 and a or tostring(a), bad = ok1 and b or 0, added = ok2 and n or tostring(n) }
end
return E
