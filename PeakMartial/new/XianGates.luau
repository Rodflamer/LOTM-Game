-- XianGates (v28 part 56): from Act 16 on, every second act asks for a realm. Until you have it the story waits in a chapter of its own,
-- where you can cultivate, help people you have not met, or walk the unwritten road. A life with no path cannot break through, so nothing is asked of it.
-- G.flags.gateR = the realm the last gate asked for. The next one never asks for more than one realm above it, so an old save is not shut out for days.
local RS = game:GetService("ReplicatedStorage")
local M = {}
M.NEED = { [16] = 2, [18] = 3, [20] = 4, [22] = 5, [24] = 6, [26] = 7, [28] = 8, [30] = 9, [32] = 10 }          -- G.majorRealm, counted from 0
M.NAMES = { [0] = "Mortal Shell", "Awakened Body", "Qi Condensed", "Foundation Forged", "Meridian Opened", "Qi Sea Formed", "Golden Core", "Nascent Soul", "Spirit Refining", "Void Tribulation", "Immortal Ascension", "True Immortal" }
local FIRST = 1

function M.need(G, a)
	local n = M.NEED[a]; if not n then return nil end
	if G.path == nil or G.path == "none" then return nil end
	local r = math.min(n, (tonumber(G.flags.gateR) or FIRST) + 1)
	return r + (G.flags.hard and 1 or 0)
end
function M.open(G, a) local n = M.need(G, a); return n == nil or (G.majorRealm or 0) >= n end
-- called by the story each time you are about to enter a chapter
function M.due(G, id, STEPS)
	do          -- while a gate waits for you, every way back leads to it: not to the old acts, and not to a day of nothing
		local w, v = G.flags.gateAt, G.storyFlow and G.storyFlow.visited or {}
		if w and v["a" .. w .. "_entry"] then G.flags.gateAt = nil; w = nil end
		local act = tonumber(tostring(id):match("^a(%d+)_"))
		if w and STEPS["gate_" .. w] and (id == "ongoing_cultivation" or act and act < w and v[id] and STEPS[id] and not STEPS[id].arcTitle) then return "gate_" .. w end
	end
	local a = tonumber(tostring(id):match("^a(%d+)_entry$")); if not a or not M.NEED[a] then return nil end
	if G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id] then return nil end
	if not M.open(G, a) then G.flags.gateAt = a; return STEPS["gate_" .. a] and "gate_" .. a or nil end
	G.flags.gateAt = nil
	G.flags.gateR = math.max(tonumber(G.flags.gateR) or 0, math.min(M.NEED[a], (tonumber(G.flags.gateR) or FIRST) + 1)); G.flags.gateDry = nil
	return nil
end

-- part 57: nobody should walk into a gate without having been told. From two acts before it, the story says what is coming and why
M.WHY = { [16] = "the thread in the south goes straight through anything lighter", [18] = "the way goes down through black water, and nobody weaker has come up again", [20] = "the Second Archive presses the weak to their knees at its door",
	[22] = "the high pass has to be climbed carrying the wounded", [24] = "the desert drinks the Qi out of anyone who hasn't enough", [26] = "the monastery's stair is as long as you are short",
	[28] = "the Third Archive moves away from anything it can move", [30] = "the gray between the worlds has no floor for the weak", [32] = "the last chamber answers you with your own heartbeat, and it is loud" }
local function dist(G, n)
	local k = n - (G.majorRealm or 0); return k .. (k == 1 and " realm" or " realms") .. " away"          -- major realms only: a count of stages read as noise
end
function M.ahead(G, step)
	local a = step and tonumber(step.act); if not a and step and type(step.gateAct) ~= "number" and G.flags then a = tonumber(tostring(G.flags.mainAt):match("^a(%d+)_")) end
	if not a or step.gateAct or step.location == "void" or step.location == "real_world" then return nil end
	for g = a + 1, a + 2 do
		local n = M.need(G, g)
		if n and not (G.storyFlow and G.storyFlow.visited and G.storyFlow.visited["a" .. g .. "_entry"]) then
			if (G.majorRealm or 0) >= n then return nil end
			return ("THE ROAD AHEAD.  Act %d can't be started before %s: %s. You are %s (%s)."):format(g, M.NAMES[n] or ("realm " .. (n + 1)), M.WHY[g] or "it asks for strength", M.NAMES[G.majorRealm or 0] or "beyond names", dist(G, n))
		end
	end
end
function M.warn(G, to)          -- a small note on the very choice that leads to a shut gate
	local a = tonumber(tostring(to):match("^a(%d+)_entry$")); if not a then return nil end
	local n = M.need(G, a); if not n or (G.majorRealm or 0) >= n or (G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[to]) then return nil end
	return "asks for " .. (M.NAMES[n] or ("realm " .. (n + 1))) .. ", " .. dist(G, n)
end

-- a breakthrough just happened: if the story was waiting for it, say so
function M.notice(G)
	local a = G.flags and G.flags.gateAt; if not a or not M.open(G, a) or not M.T[a] then return end
	task.delay(4, function() pcall(function() require(RS.XianPanels).toast("The road is open: " .. M.T[a][3], Color3.fromRGB(255, 215, 110), 8) end) end)
	return true
end

local T = {
	[16] = { "The String You Cannot Hold", "Something is pulling at the weave from the south. You put out your hand to it, the way you would to a rope, and it goes straight through you.\n\nYou try again. The second time it takes the skin off your palm.\n\n\"It isn't refusing you,\" says Xian. \"It hasn't noticed you. There is too little of you yet for it to catch on.\"\n\nSo the south will have to wait. The string goes on humming, just past the edge of what you can hold.",
		"Follow the pull south", "It leans, and this time you lean back." },
	[18] = { "Nine Steps Into the Water", "The thread goes down over the edge of the land and into black water. You go after it.\n\nNine steps. On the tenth your ears close and your chest forgets what it is for. You come out on your hands and knees, and it is a while before you can tell the sky from the ground.\n\nAn old eel-fisher has been watching from her boat. \"The ones who come back up,\" she says, \"had more in them than air.\"",
		"Go down into the water", "Your breath holds. So does the rest of you." },
	[20] = { "The Weight at the Door", "The road to the Second Archive ends at a line in the dust. On this side of it there are footprints. On the other side there are none.\n\nYou step over. The air comes down on your shoulders like a hand, politely, and keeps coming until you are kneeling.\n\n\"It was built to let the right people in,\" says Xian. \"It decides by weight.\"\n\nYou crawl back. There is a place in the lee of the rocks where somebody, a long time ago, waited too. They left a kettle.",
		"Cross the line in the dust", "The hand comes down. You stay standing." },
	[22] = { "Below the Snow Line", "They are carrying the wounded up the high pass in turns. You take a turn. You take the next one as well, and halfway through it your knees go.\n\nNobody says anything. Riv takes the pole out of your hands, not unkindly, and points with her chin at a shepherd's hut below the snow line.\n\n\"We'll be slow,\" she says. \"You'll catch us up. But not like this. Up there I can carry them or I can carry you.\"",
		"Climb after them", "The poles are where they left them. Your knees hold." },
	[24] = { "The Last Well", "This is the last well before the sand. The woman who keeps it looks at your tongue, your wrists and the soles of your feet, and shakes her head.\n\n\"The desert drinks,\" she says. \"Water first. Then Qi. I have sent forty like you out there. I can show you where most of them are.\"\n\nShe hangs a tin cup on the nail with your name scratched on it. It is, she says, a loan.",
		"Walk out onto the sand", "She takes your cup down from its nail and fills it one more time." },
	[26] = { "The Stair Without a Top", "You have been climbing since morning. The same pine has gone past eleven times. The same bronze bell has breathed at you, eleven times, from its lowest branch.\n\nA boy is sweeping the steps. He has only ever swept the one.\n\n\"It's as long as you are short,\" he says, and seems to feel that this is helpful. Then, more kindly: \"Go down. Grow a bit. It really isn't very far, for some people.\"",
		"Climb the stair", "The pine goes past once." },
	[28] = { "A Place That Will Not Stay", "You find it at dawn: pale dust, no horizon. By the time you have picked up your pack it is somewhere else.\n\nYou find it again at noon. You run. You are quite close when it goes.\n\n\"It moves away from anything it can move,\" says Xian. \"You are still something it can move.\"\n\nYou sit down where it was. For a moment, before the wind fills them in, there are the marks of your own feet, and they all point the wrong way.",
		"Walk into the empty place", "It pulls. You do not go anywhere, and so neither does it." },
	[30] = { "Not Yet the Gray", "The ground thins under you, and for the length of one breath you see the gray: no floor, no sky, the place you came in by.\n\nThen it puts you back. It does it the way you would lift a child down from a wall.\n\nXian is silent for longer than you like. \"The first time, I held you up in there. I did the whole of it. This time you must stand by yourself, and I would rather you didn't find out how far down it goes.\"",
		"Step through where the ground is thin", "There is no floor. You stand on it." },
	[32] = { "The Chamber Listens", "There is one more door, and it isn't even shut.\n\nYou stop a pace short of it, because your own heartbeat has begun to come back to you off the walls, and each time it is louder. By the fifth beat there is blood in your ears, quite black in this light. By the seventh you have the sense to step away.\n\n\"Everything that was ever strong enough to end the world was put down in there,\" says Xian. \"It will not hurt you on purpose. Come back when you can stand next to it.\"",
		"Go in", "Your heart beats once. The chamber lets it pass." },
}
M.T = T
-- part 61: a gate reads you its whole story once. After that it's somewhere that you're living, and what you get is a day of it
local DAYS = {
	"You try it again, first thing, before you're properly awake, in case it was only being strict about the evenings.\n\nIt wasn't. You go and see to breakfast.",
	"Somebody else has come up the road to try. You watch them put out a hand, and stop, and look at the hand. You move over on the log. Neither of you says anything for a while.\n\n\"How long have you been here?\" they ask.\n\nYou tell them. They sit down.",
	"You're a little nearer. You can tell, because it's begun to hurt in a different place.\n\nIt's an odd thing to be pleased about. You're pleased about it all morning.",
	"You breathe in for eight and hold it, and let it go for eight. Around the four hundredth you stop counting. Around the thousandth there's a bird on your knee.\n\nYou don't get any stronger that day, that you can see. The bird seems to think it went well.",
	"\"You could just not,\" says Xian. \"Nobody would mind. There's a very nice valley, two days back.\"\n\nYou think about the valley. You ask if Xian's trying to help.\n\n\"I'm trying to find out,\" says Xian, \"if you'd go.\"",
	"It rains for three days. You've built a sort of roof. It's your fourth, and it's the first one that has understood what's wanted of it.\n\nYou sit under it with your legs crossed, and what's in front of you waits, and so do you. You're getting to be better at it than it is.",
	"You dream that you're through. You're on the other side, and everyone's there, and there's soup.\n\nWhen you wake up you lie still for a bit. Then you do your breathing. You're surprised at how little you mind.",
	"There's a mark on the ground where you stood the first time. You go and stand on it. You remember being angry.\n\nYou'd thought that it was a wall. It's more of a height. You've been growing up beside it, like a child against a door.",
	"A pedlar comes by with needles and news. The needles are good. According to the news it's all happening without you, a long way off, to people that you know.\n\nYou buy two needles. You mend your coat with very small stitches, and then you sit down, and go on.",
	"You forget to try. It's evening before you think of it.\n\nYou'd been splitting wood, and there was the sound of it, and the smell, and nothing else that you wanted. You stand there with the axe. Something in your chest has moved over, and made room.",
}
function M.text(G, st, t)
	local n = tonumber(G.flags.gateN) or 1; local k = "gateS" .. st.gateAct
	if not G.flags[k] then G.flags[k] = n end
	if M.open(G, st.gateAct) then return n == G.flags[k] and t or "You put out your hand, the way that you do every morning. And it's different.\n\nYou take it back, and look at it. Then you go and pack your things, not very tidily. You find that you've got to say goodbye to a log." end
	if n == G.flags[k] then return t end
	return DAYS[n % #DAYS + 1]
end
local function word(G) local r = G.majorRealm or 0; return M.NAMES[r] or "beyond names" end
function M.install(STEPS)
	for a, t in pairs(T) do
		local id = "gate_" .. a
		local first = { title = t[3], desc = t[4], karma = 0, leadsTo = "a" .. a .. "_entry", recap = t[4] }
		first.gate = function(G) return M.open(G, a) end
		first.gateWhy = function(G) local n = M.need(G, a) or 0; return "Reach " .. (M.NAMES[n] or ("realm " .. (n + 1))) .. " first. You are " .. word(G) .. ", stage " .. ((G.minorRealm or 0) + 1) .. "." end
		local people = { title = "Ask who needs a hand while you wait", desc = "Somebody always does.", karma = 2, leadsTo = "gate_saga", recap = "You asked who needed a hand." }
		people.gate = function(G) return not G.flags.gateDry end; people.gateWhy = function() return "Nobody here needs you just now." end
		STEPS[id] = { id = id, title = t[1], branchName = t[1], logTitle = t[1], location = "road", noPlace = true, desc = "The road goes on. You can't, yet.", logText = t[2], life = true, gateAct = a,
			bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, ownRoads = true,
			choices = { first,
				{ title = "Sit down and cultivate", desc = "It is the only way through. The road will keep.", karma = 0, leadsTo = "gate_sit", recap = "You sat down where you were and began to breathe." },
				people,
				{ title = "Walk a road with no name for a while", desc = "Nobody has written down where it goes.", karma = 0, leadsTo = "gen_scene", ret = id, recap = "You took a road with no name, and let the other one wait." } } }
	end
	local function back(G) local at = tostring(G.flags.storyStep); if STEPS[at] and STEPS[at].gateAct then return at end; return G.flags.gateAt and STEPS["gate_" .. G.flags.gateAt] and "gate_" .. G.flags.gateAt or nil end          -- you may come here out of a side story
	local function stub(id, route) STEPS[id] = { id = id, title = "The road waits", branchName = "The road waits", logTitle = "The road waits", location = "road", desc = "", logText = "The road waits.", life = true, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, ownRoads = true,
		choices = { { title = "Go on", desc = "", karma = 0, leadsTo = "ongoing_cultivation" } }, route = route } end
	stub("gate_sit", function(G)
		local at = back(G) or "ongoing_cultivation"
		task.defer(function() pcall(function() require(RS.XianShared).ctx.switchTab("cultivate") end) end)
		return at
	end)
	stub("gate_saga", function(G)
		local at = back(G); if not at then return "ongoing_cultivation" end
		local X = require(RS:WaitForChild("XianStoryX"))
		G.arcClock = 99; G.flags.cutN = 9
		local id = X.nextArc(G, at)
		if not id then G.flags.gateDry = true; return at end
		local r = STEPS[id]
		if r and r.route then local ok, to = pcall(r.route, G); if ok and to and STEPS[to] then id = to end end
		G.flags.cutN = 0; return id
	end)
end
return M
