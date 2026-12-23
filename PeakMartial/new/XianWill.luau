-- XianWill (v28 part 46): WILL, the strength to force yourself on the world.
--   * strength grows from choices that suit your personality, wounds you face, madness you overcome (or follow, if that is who you are) and using it
--   * ten stages; at each threshold your Will is ready to grow, and a Will choice lets you live through it
--   * every chapter has a Will choice (X.render asks W.choices): hold on, force a shut road, skip what comes next, turn it, or end a side story
--   * use it too often and it pulls you into one of twenty Will storylines (XianWillA, XianWillB). Every chapter there has a way out that
--     costs nothing, and the story waits where you left it. Each one runs to its own ending at the Sealed Throne
--   * at stage 8 you can take the power of the world without the realm for it
-- Saved in G.flags.will = { s strength, st stage, pull, n used, b/d/m nature, prog = {line: chapter}, done = {}, marks = {}, heal = {}, at = {} }
local RS = game:GetService("ReplicatedStorage")
local W = {}
local NL = "\n"
local C3 = Color3.fromRGB
local GOLD, DIM, INK, VIOLET = C3(255, 215, 110), C3(170, 160, 190), C3(235, 230, 245), C3(205, 145, 255)

W.STAGES = {
	{ "A Wish", 0, 1, "You can hold on to what you want. The world doesn't notice yet." },
	{ "A Resolve", 12, 3, "You can force a road one realm above you, and hurry the story a little." },
	{ "An Oath", 32, 7, "You can force a road two realms above you, and end a side story when you like." },
	{ "Iron", 65, 13, "You can force a road four realms above you, and walk past two chapters at once." },
	{ "Unbending", 110, 21, "You can force a road six realms above you, and walk past three chapters at once." },
	{ "The Weight", 170, 32, "You can force a road nine realms above you. People feel you come in." },
	{ "The Command", 245, 46, "You can force a road thirteen realms above you. The world listens when you speak." },
	{ "A Second Sky", 335, 62, "No road is too high to force. You can take the power of the world without the realm for it." },
	{ "The Law Beside the Law", 440, 80, "You can walk past seven chapters at once. The old rules move over for you." },
	{ "The Throne Inside", 560, 100, "What you want and what happens are nearly the same thing." },
}
W.REACH = { 0, 1, 2, 4, 6, 9, 13, 99, 99, 99 }          -- realms above you that a stage can force
W.SKIP = { 0, 1, 1, 2, 3, 4, 5, 6, 7, 8 }               -- chapters it can walk past
W.PULL_AT = 60          -- at this much pull a Will storyline takes hold
W.WORLD_STAGE = 8
W.NEED = { 1, 2, 3, 4, 5, 6, 7 }          -- the stage each chapter of a storyline needs (the seventh is its ending)
W.LINES, W.BY = {}, {}
local DARK = { deranged = true, feral = true, hollow = true, glutton = true, vengeful = true }

local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
local function mind() return require(RS.XianMind) end
function W.get(G)
	local f = F(G)
	if type(f.will) ~= "table" then f.will = {} end
	local w = f.will
	w.s, w.st, w.pull, w.n = tonumber(w.s) or 0, tonumber(w.st) or 1, tonumber(w.pull) or 0, tonumber(w.n) or 0
	w.b, w.d, w.m = tonumber(w.b) or 0, tonumber(w.d) or 0, tonumber(w.m) or 0
	for _, k in ipairs({ "prog", "done", "marks", "heal", "at" }) do if type(w[k]) ~= "table" then w[k] = {} end end
	return w
end
function W.stage(G) return math.clamp(W.get(G).st, 1, #W.STAGES) end
function W.ready(G) local w = W.get(G); local nx = W.STAGES[W.stage(G) + 1]; return nx ~= nil and w.s >= nx[2] end
function W.nature(G)
	local w = W.get(G)
	if w.m > 4 and w.m >= w.b and w.m >= w.d then return "mad", "Many-voiced", "Your Will speaks with more than one voice. They all want the same thing." end
	if w.b + w.d < 3 then return "plain", "Unshaped", "It hasn't decided what sort of Will it is." end
	if w.b > w.d * 1.3 then return "bright", "Bright", "You bend the world for other people's sake." end
	if w.d > w.b * 1.3 then return "dark", "Dark", "You bend the world because it is in your way." end
	return "even", "Double-edged", "It cuts both ways, and so do you."
end
-- how strongly you press on the world, 1 to 100: your stage, and how often you have used it
function W.grip(G)
	local w = W.get(G); local st = W.stage(G)
	local lo = W.STAGES[st][3]; local hi = W.STAGES[st + 1] and W.STAGES[st + 1][3] or 100
	return math.clamp(math.floor(lo + (hi - lo) * math.min(1, w.n / (st * 12)) * 0.8), 1, 100)
end
local function log(S, t) if S and S.addLog then pcall(S.addLog, t) end end
local function grow(G, S, n, why)
	local w = W.get(G)
	local before = w.s
	w.s = math.clamp(w.s + n, 0, 999)
	if w.s ~= before and why then log(S, ("WILL %s%d  %s"):format(n > 0 and "+" or "", n, why)) end
end
W.grow = grow

-- ═════════════════════════════════════ growth
-- wounds you have faced, and breakdowns you came back from, each count once
function W.sync(G, S)
	local f, w = F(G), W.get(G)
	for k, v in pairs(f) do
		if v == true and type(k) == "string" then
			local h = k:match("^tr_healed_(.+)")
			if h and not w.heal[h] then w.heal[h] = true; grow(G, S, 14, "You faced an old wound and got through it.") end
		end
	end
	if f.hardened and not w.heal._hard then w.heal._hard = true; grow(G, S, 8, "Something in you hardened.") end
	local id = mind().type(G)
	local strain = mind().strain(G)
	if strain >= 75 then w.high = true
	elseif w.high and strain < 45 then w.high = nil; w.b += 1; grow(G, S, 12, "You went to the edge of your mind and walked back.") end
	local br = tonumber(f.mindBreaks) or 0
	if br > (tonumber(w.breaks) or 0) then
		w.breaks = br
		if id and DARK[id] then w.m += 2; grow(G, S, 8, "You broke, and found you liked the pieces.") else grow(G, S, -4, "Your mind broke, and your Will slipped.") end
	end
end

local GAIN = { hold = 2, force = 5, skip = 3, turn = 3, stop = 4, line = 4, world = 6 }
local PULL = { hold = 5, force = 16, skip = 13, turn = 11, stop = 15, line = 0, world = 0 }
local STRAIN = { hold = 0, force = 5, skip = 3, turn = 3, stop = 4, line = 0, world = 8 }
-- part 57: in HARD mode a Will choice can fail. The stronger your Will (stage, and how far into it), the likelier it holds; a frayed mind makes it worse.
local ASKS = { hold = 0.1, stop = 0.05, turn = 0, skip = -0.05, force = -0.08, line = 0.15, world = -0.1 }
function W.odds(G, c, step)
	if not (F(G).hard and c and c.will) or c.evolve or c.wlTrain or c.wlLeave ~= nil or tostring(c.leadsTo):match("^wl_train_") then return nil end
	local st = W.stage(G)
	local p = 0.28 + 0.065 * (st - 1) + (ASKS[c.wlKind or "hold"] or 0)
	p -= math.max(0, (tonumber(F(G).mindStrain) or 0) - 40) / 60 * 0.2
	return math.clamp(p, 0.1, 0.95)
end
local BROKE = { "You reach for it, and it isn't there. The world looks at you for a moment, the way you'd look at a child who has pushed a mountain, and then it goes on.", "It holds for a breath. Two. Then something behind your eyes gives like a wet rope, and you are on your knees, and nothing has moved but you.",
	"You mean it. You have never meant anything so much. It turns out that the world has meant things for a good deal longer.", "It bends. You feel it bend. And then it comes back, all of it, in your face.", }
function W.try(G, c, step, S)          -- false = it broke, and you pay for having tried
	local p = W.odds(G, c, step); if not p then return true end
	if (W.roll or math.random)() < p then log(S, ("YOUR WILL HOLDS.  (%d%%)"):format(math.floor(p * 100 + 0.5))); return true end
	local f = F(G); local w = W.get(G)
	f.mindStrain = math.clamp((tonumber(f.mindStrain) or 0) + 8, 0, 99)
	G.hp = math.max(1, math.floor((G.hp or 1) * 0.6)); G.qi = math.floor((G.qi or 0) * 0.85)
	w.pull = math.clamp((w.pull or 0) + 8, 0, 100)
	grow(G, S, 1, "You failed, and learned the size of the thing.")
	local t = BROKE[(#tostring(step and step.id) * 7 + #tostring(c.title)) % #BROKE + 1]
	G._storyNote = { title = "YOUR WILL BREAKS", text = t .. "\n\nThat way is closed to you now. You will have to go by one of the others.", col = Color3.fromRGB(255, 110, 100) }
	log(S, ("YOUR WILL BREAKS.  It had %d%% to hold. Strain +8, and you are hurt."):format(math.floor(p * 100 + 0.5)))
	return false
end
function W.onChoice(G, c, step, S)
	W.sync(G, S)
	do local vok, ve = pcall(function() require(RS.XianVows).onChoice(G, c, step, S) end); if not vok then warn("XianVows: " .. tostring(ve)) end end          -- part 62: the vow you made today
	local f = F(G); local w = W.get(G)
	local M = mind(); local id = M.type(G); local dark = id and DARK[id]
	local sid = tostring(step and step.id)
	do local ook, did = pcall(function() return require(RS.XianOaths).onChoice(G, c, step, S) end); if not ook then warn("XianOaths: " .. tostring(did)) elseif did then w.pull = math.max(0, w.pull - 3); return end end          -- part 63: easy power, and your word
	local fresh = not table.find(w.at, sid)          -- the same chapter never feeds your Will twice in a row
	if fresh then table.insert(w.at, sid); while #w.at > 14 do table.remove(w.at, 1) end end
	if c.wlTrain then          -- part 54: training. Asking for more than you have left breaks something instead
		if c.wlHard then
			local strain = tonumber(f.mindStrain) or 0
			if strain >= 60 then grow(G, S, -3, "Your mind was already frayed, and you asked it for more. Something slipped.") else grow(G, S, c.wlTrain, "You asked yourself for more, and it was there.") end
			f.mindStrain = math.clamp(strain + 6, 0, 99)
		else grow(G, S, c.wlTrain, "You held.") end
		return
	end
	-- what you are, and whether you stay it
	if id and not c.otherVoice and fresh then
		local d = M.weigh(G, c)
		if c.pers and c.pers ~= "eat" then grow(G, S, 2, "You did it your own way.")
		elseif d < 0 then grow(G, S, 1) end
	end
	if M.insane(G) and fresh then
		if c.otherVoice then
			if dark then w.m += 1; grow(G, S, 5, "You followed the other voice, and it carried you.") else grow(G, S, -3, "You let another voice choose for you.") end
		elseif step and pcall(M.otherVoice, G, step) and M.otherVoice(G, step) then
			if not dark then w.b += 1; grow(G, S, 4, "You heard the other voice, and chose for yourself.") end
		end
	end
	if c.evolve then
		w.st = math.clamp(math.max(w.st, c.evolve), 1, #W.STAGES)
		if c.wlSide == "b" then w.b += 2 elseif c.wlSide == "d" then w.d += 2 end
		log(S, ("YOUR WILL GROWS: %s (stage %d of %d). %s"):format(W.STAGES[w.st][1], w.st, #W.STAGES, W.STAGES[w.st][4]))
		return
	end
	if c.wlSide == "b" then w.b += 1; if fresh then grow(G, S, 3, "You bent it gently.") end
	elseif c.wlSide == "d" then w.d += 1; if fresh then grow(G, S, 3, "You bent it hard.") end end
	if c.wlLeave then w.pull = 15; w.cur = nil; log(S, "You let go of it. The story will keep its place for you."); return end
	if not c.will then w.pull = math.max(0, w.pull - 3); return end
	-- using it
	local k = c.wlKind or "hold"
	w.n += 1
	if fresh then grow(G, S, GAIN[k] or 2, "You used your Will.") end
	w.pull = math.clamp(w.pull + math.floor((PULL[k] or 5) * (f.hard and 1.6 or 1) + 0.5), 0, 100)
	if (STRAIN[k] or 0) > 0 and not dark then f.mindStrain = math.clamp((tonumber(f.mindStrain) or 0) + STRAIN[k], 0, 99) end
	if dark and M.insane(G) then w.m += 1 elseif (c.karma or 0) > 0 then w.b += 1 elseif (c.karma or 0) < 0 then w.d += 1 end
	if k ~= "hold" and k ~= "line" and step then
		local place = tostring(step.branchName or step.title or "a chapter")
		table.insert(w.marks, 1, { k = k, at = place:sub(1, 60) }); while #w.marks > 8 do table.remove(w.marks) end
		if type(G.world) == "table" and type(G.world.facts) == "table" then table.insert(G.world.facts, 1, ("You bent the world to your Will at \"%s\"."):format(place:sub(1, 60))) end
	end
	if c.wlWorld then W.takeWorld(G) end
	if w.pull >= W.PULL_AT and k ~= "line" then log(S, "The world is leaning towards you. Something is about to answer.") end
end

-- ═════════════════════════════════════ the power of the world
function W.canTakeWorld(G)
	local f = F(G)
	return W.stage(G) >= W.WORLD_STAGE and not f.wc_world_move and not f.wc_world_move_hard and not f.cs_dead_wc and not f.wc_devoured and not f.wc_daughter
end
function W.takeWorld(G)
	local f = F(G)
	f.wc_merged, f.wc_noted, f.sp_wc_done, f.wc_by_will = true, true, true, true
	f.wc_world_small = nil
	if f.hard then f.wc_world_move_hard = true else f.wc_world_move = true end
end

-- ═════════════════════════════════════ the Will choice every chapter has
local T = {
	hold = {
		{ "Hold on to what you want", "You didn't push. You only refused to let go, and walked on with it still in your hand.", "It pulled. You held. After a while it stopped pulling.", "Your grip was the only part of you that wasn't tired." },
		{ "Plant your feet, and do it your way", "Nobody else would have noticed. But the ground under you felt a little firmer afterwards.", "There was an easier way to stand. You didn't use it.", "The moment leaned on you. You leaned back." },
		{ "Want it, quietly, with everything you have", "Nothing broke. Something listened.", "You said nothing out loud. The air moved anyway.", "It was only a thought. It had weight, and it landed." },
		{ "Do it because you chose to, not because it came next", "It was the same road. It was yours this time.", "Your feet would have gone there anyway. You made sure you went with them.", "Somebody else might call it luck, or fate. You were there. You know what it was." },
		{ "Refuse to be carried along", "You walked it, step by step, on purpose.", "The current was strong. You put a foot down, and then the other one.", "Everything around you hurried. You didn't." },
		{ "Decide first, and be afraid afterwards", "You were afraid afterwards. You had already decided.", "The fear came late, out of breath, and found the thing done.", "Your hands shook the whole time. They did what you told them." },
		{ "Mean it", "People do things all day without meaning them. You felt the difference in your teeth.", "You did a small thing with all of yourself. It didn't feel small.", "Half of it would have been enough. You gave it the other half too." },
		{ "Do not look away", "You looked until you had seen all of it. Then you moved.", "It would have been easier with your eyes shut. That was the reason not to.", "It looked back. You were still there when it stopped." },
		{ "Keep one thing in your mind until it's done", "Thoughts came and went like birds. That one stayed on its branch.", "You held on to it the way you would hold a lamp in wind.", "When it was over you found you had been holding your breath, too." },
		{ "Take the weight, and don't put it down", "It was heavy. It was heavy the whole way.", "You waited for it to get lighter. It didn't. You got used to it.", "Nobody saw you carry it. Your shoulders remember." },
	},
	skip = {
		{ "Force it to be over", "You had seen where this was going, and you would not sit through it. You put your Will against the days ahead, and they folded." },
		{ "Refuse everything that was about to happen", "The world had plans for you here. You said no, and stepped over them." },
		{ "Drag the end of this towards you", "You took hold of the far end of it, and pulled." },
		{ "Walk straight through it", "Doors, days, people with something to say. You went through all of it without slowing down." },
	},
	turn = {
		{ "Make it go the other way", "It was already leaning one way. You leaned harder." },
		{ "Make them want what you want", "You saw them change their minds. You saw that they thought it was their own idea." },
		{ "Bend what happens next", "It was going to be one thing. You looked at it, and it was another." },
	},
	stop = {
		{ "End this story here", "It had a middle and an ending waiting for you. You shut the book on it, and the road you had left was under your feet again." },
		{ "Refuse to be part of this", "They were still talking when you turned round. After a few steps, there was nobody there to have been talking." },
	},
	force = {
		{ "Do what you're not strong enough to do", "You weren't strong enough. You did it. Your ears bled for a day, and the world has a dent in it." },
		{ "Force the door that is shut to you", "It was shut. It had good reasons. You leaned on it until the reasons gave way." },
	},
}
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end
local function gateOk(G, c) if not c.gate then return true end; local ok, r = pcall(c.gate, G); return ok and r == true end
local function plain(c) return c.leadsTo and c.leadsTo ~= "__return" and not c.side and not c.genEntry and not c.web and not c.setPath and not c.cross and not c.ret and not c.pers and not c.will and not (type(c.npc) == "table" and c.npc.kill) end
local function badStop(s) return s.ending or s.badEnding or s.crossroads or s.isHub or s.isVariantNode or s.arcTitle or s.qte or s.mustChoose or s.location == "void" or s.location == "white_room" or s.location == "real_world" or s.location == "within" end
local function roads(G, step)
	local r = {}
	local X = require(RS.XianStoryX)
	for _, c in ipairs(step.choices or {}) do if plain(c) and gateOk(G, c) and not (X.isSpent and X.isSpent(G, step, c)) and W.STEPS and W.STEPS[c.leadsTo] and not mind().deadIn(G, W.STEPS[c.leadsTo].logText) then table.insert(r, c) end end
	local may = {}; for _, c in ipairs(r) do local ok, y = pcall(X.allowed, G, c, step); if ok and y == true then table.insert(may, c) end end          -- part 61: holding your ground doesn't open what your realm keeps shut (forcing it is another thing)
	if #may > 0 then return may end
	return r
end
-- walk the road ahead: where you come out, and the titles you never live through
function W.ahead(G, from, n)
	local id, lost = from, {}
	local seen = { [from] = true }
	for _ = 1, n do
		local s = W.STEPS[id]
		if not s or badStop(s) then break end
		local nx
		for _, c in ipairs(s.choices or {}) do if plain(c) and not c.major and not c.lockFlag and gateOk(G, c) and W.STEPS[c.leadsTo] then nx = c.leadsTo; break end end
		if not nx then local big = false; for _, c in ipairs(s.choices or {}) do if c.major or c.lockFlag then big = true end end; if not big then nx = s.nextStep end end
		if not nx or not W.STEPS[nx] or seen[nx] then break end
		table.insert(lost, tostring(s.branchName or s.title or "")); seen[nx] = true; id = nx
	end
	return id, lost
end
local function mk(kind, h, to, extra)
	local set = T[kind]; local t = set[h % #set + 1]
	local c = { title = "WILL: " .. t[1], desc = "", recap = t[2 + (h // #set) % (#t - 1)], rulesDesc = true, will = true, wlKind = kind, leadsTo = to, karma = 0, tag = "dominion" }
	for k, v in pairs(extra or {}) do c[k] = v end
	return c
end
-- part 61: a Will choice is about this chapter. It drives one of the choices in front of you, so it says which, and what your Will did to it
local Say = require(RS:WaitForChild("XianWillS", 10))
local function up(s) return (s:gsub("^%l", string.upper)) end
local function peopled(t, step)
	local ok, who, one = pcall(function() return require(RS.XianScene).who(step) end); if not ok or not who then who, one = "the people here", "one of them" end
	local pok, place = pcall(function() return require(RS.XianScene).placeName(step.location) end); if not pok or not place then place = "that place" end
	local m = { who = who, one = one, Who = up(who), One = up(one), place = place }
	return (t:gsub("{(%a+)}", m))
end
local function sayLine(c, step, h)          -- the line heard longest ago; the same one for as long as the chapter is open
	W._ln = W._ln or { at = {}, l = {} }
	local k = tostring(step.id) .. "|" .. tostring(c.title); local n = W._ln.at[k]
	if n and Say.LINE[n] then return n end
	local best, at; for i = 0, #Say.LINE - 1 do local x = (h // 11 + i) % #Say.LINE + 1; local p = table.find(W._ln.l, x) or 0; if not best or p < at then best, at = x, p end; if p == 0 then break end end
	if at > 0 then table.remove(W._ln.l, at) end; table.insert(W._ln.l, best); W._ln.at[k] = best
	return best
end
function W.voice(main, c, step, h, lead)
	local t = tostring(c.title or ""):gsub("%s+$", "")
	local q = t:sub(1, 1); local speech = (q == "'" or q == '"') and #t > 2
	if lead then main.title = "WILL: " .. lead .. t
	else
		local set = Say.SPEAK
		if not speech then local kok, kind = pcall(function() return tostring(step.location):find("_between", 1, true) and "between" or require(RS.XianScene).kind(step.location) end); set = table.clone(Say.DEED); if kok and step.location and not step.arcTitle and Say.DEEDAT and Say.DEEDAT[kind] then for i, x in ipairs(Say.DEEDAT[kind]) do table.insert(set, i, x) end end end          -- part 61: a saga moves about, so its place is not named
		W._vo = W._vo or { k = {}, l = {} }          -- and the wording heard longest ago comes first
		local vk = tostring(step.id) .. "|" .. t; local f = W._vo.k[vk]
		if not f then
			local at; for i = 0, #set - 1 do local x = set[(h // 5 + i) % #set + 1]; local p = table.find(W._vo.l, x) or 0; if not f or p < at then f, at = x, p end end
			if at > 0 then table.remove(W._vo.l, at) end; table.insert(W._vo.l, f); W._vo.k[vk] = f
		end
		if not speech then t = t:gsub("[%.!,]+$", ""); if t:find("[%.%?;:]") or #t > 60 then f = "{t}. Let nothing turn you" end; if t:find("%?$") then f = "{t}  Don't let go of it until you know" end end
		main.title = "WILL: " .. f:gsub("{t}", function() return t end)
	end
	local base = (c.recap or "") ~= "" and c.recap or c.desc or ""
	main.recap = (base ~= "" and (base .. NL .. NL) or "") .. peopled(Say.LINE[sayLine(c, step, h)], step)
	return main
end
-- the chapters that have their own
function W.said(G, step, list)
	local e = Say.SAY[tostring(step.id)]; if not e then return nil end
	for _, c in ipairs(list) do if c.leadsTo and gateOk(G, c) and tostring(c.title):gsub("^'", '"'):sub(1, #e[1]) == e[1] then return c, e end end
	return nil
end
local REQ_OK = { realm = true, align = true, loops = true, karma = true, loop = true }
local function forceable(G, c, step)
	if not plain(c) or not gateOk(G, c) or not (W.STEPS and W.STEPS[c.leadsTo]) then return nil end
	if mind().deadIn(G, W.STEPS[c.leadsTo].logText) then return nil end
	for k in pairs(c.req or {}) do if not REQ_OK[k] then return nil end end          -- a door that needs a thing that happened can't be willed open
	local ok = require(RS.XianStoryX).allowed(G, c, step)
	local ml; pcall(function() ml = mind().locks(G, c, step) end)
	if ok == true and not ml then return nil end
	local need = math.max(tonumber(c.power) or 0, type(c.req) == "table" and tonumber(c.req.realm) or 0)
	return math.max(0, need - (G.majorRealm or 0))
end
W.TRAIN = require(RS:WaitForChild("XianWillT", 10))          -- part 54
function W.trainAt(G, step)
	local f = F(G); local N = tonumber(f.lifeN) or 0
	if N < 4 or N - (tonumber(f.wlTrainAt) or -99) < W.TRAIN.EVERY or N - (tonumber(f.wlSideAt) or -99) < W.TRAIN.EVERY then return nil end
	if tostring(step.location) == "first_archive" then return nil end          -- part 72: there isn't a book in it to read
	local ok, kind = pcall(function() return require(RS.XianScene).kind(step.location) end)
	if not ok or not W.TRAIN.K[kind] or f["wltr_" .. kind] or not (W.STEPS and W.STEPS["wl_train_" .. kind .. "_1"]) then return nil end
	local o = type(f.wlTrO) == "table" and f.wlTrO or { n = 0, at = N }; f.wlTrO = o          -- part 65: asked in two chapters running, and then it lets you be for a while
	if o.id ~= tostring(step.id) then
		if o.n >= 2 then if N - (tonumber(o.at) or 0) < 12 then return nil end; o.n = 0 end
		o.n += 1; o.id = tostring(step.id); o.at = N
	end
	return kind
end
function W.choices(G, step)
	if type(step) ~= "table" or #(step.choices or {}) == 0 or step.id == "pregame" or step.location == "void" or step.location == "real_world" then return {} end          -- there is no world yet to force anything on
	for _, c in ipairs(step.choices) do if c.setPath then return {} end end          -- the path is not chosen by force
	local out = {}
	local f = F(G); local st = W.stage(G); local sid = tostring(step.id); local h = hash(sid)
	if step.wlEvolve or step.wlWorld or step.wlTrain or step.oath then return out end
	if step.wlLine then          -- a storyline has its own Will choice; if you are too weak for it yet, you can still hold on
		if st < (step.wlNeed or 1) then table.insert(out, { title = "WILL: Carry this away with you, and grow into it", desc = "", recap = "You weren't strong enough to finish it. You took the weight of it home with you, and lifted it every day.", rulesDesc = true, will = true, wlKind = "line", wlLeave = false, leadsTo = "__return", karma = 0 }) end
		return out
	end
	local away = f.arcReturn ~= nil or step.arcTitle ~= nil
	local quiet = step.location == "void" or step.location == "white_room" or step.location == "real_world" or step.location == "within"
	local main
	do          -- part 61: written for this chapter
		local X = require(RS.XianStoryX)
		local open = {}; for _, c in ipairs(step.choices) do if not c.will and not (X.isSpent and X.isSpent(G, step, c)) and X.allowed(G, c, step) == true then table.insert(open, c) end end
		local c, e = W.said(G, step, open)
		if c then
			main = mk("hold", h, c.leadsTo, { flag = c.flag, lockFlag = c.lockFlag, fx = c.fx, karma = c.karma, ret = c.ret, npc = c.npc, major = c.major, own = true })
			main.title = "WILL: " .. e[2]; main.recap = e[3]
			table.insert(out, main); return out
		end
	end
	if step.ending or step.crossroads or step.isHub or step.isVariantNode or quiet or step.mustChoose then
		local r = roads(G, step)[1]
		if not r then for _, c in ipairs(step.choices) do if c.leadsTo and gateOk(G, c) and not c.genEntry and not c.cross then r = c; break end end end          -- at a crossroads: hold still, never an extreme road
		if step.crossroads then          -- a crossroads: force the road that is shut to you, or go all the way down an open one
			local X = require(RS.XianStoryX)
			local shut, open
			for _, c in ipairs(step.choices) do
				if c.leadsTo and c.leadsTo ~= "__return" and not c.genEntry and gateOk(G, c) then
					if X.allowed(G, c, step) == true and not mind().locks(G, c, step) then open = open or c
					elseif st >= 2 and not shut and math.max(0, (tonumber(c.power) or 0) - (G.majorRealm or 0)) <= W.REACH[st] then shut = c end
				end
			end
			local c = shut or open
			if c then
				main = mk(shut and "force" or "hold", h, c.leadsTo, { karma = c.karma, flag = c.flag, cross = c.cross, major = c.major, tag = c.tag })
				main.desc = shut and "This road is shut to you. Open it anyway." or "Hold nothing back, and mean it."
				main.title = (shut and "WILL: Force it. " or "WILL: With everything you have. ") .. tostring(c.title)
				main.recap = ((c.recap or c.desc or "") ~= "" and ((c.recap or c.desc) .. NL .. NL) or "") .. main.recap
				r = nil
			end
		end
		if r and not main then main = W.voice(mk("hold", h, r.leadsTo, { ret = r.ret, cross = r.cross, flag = (step.crossroads or step.ending) and r.flag or nil, major = false }), r, step, h) end
	else
		-- 1. a road that is shut to you
		if st >= 2 then
			local best, gap
			for _, c in ipairs(step.choices) do
				local g = forceable(G, c, step)
				if g and g <= W.REACH[st] and (not gap or g > gap) then best, gap = c, g end
			end
			if best then
				main = mk("force", h, best.leadsTo, { karma = best.karma, flag = best.flag, lockFlag = best.lockFlag, fx = best.fx, tag = best.tag, fight = best.fight, npc = best.npc })
				main.desc = "This road is shut to you. Open it anyway."
				main.title = "WILL: Force it. " .. tostring(best.title)
				main.recap = ((best.recap or best.desc or "") ~= "" and ((best.recap or best.desc) .. NL .. NL) or "") .. main.recap
			end
		end
		local r = roads(G, step)
		-- 2. a side story you have had enough of
		if not main and away and st >= 3 and h % 2 == 0 and not step.life and f.arcReturn then main = mk("stop", h // 7, "__return"); if step.arcTitle then main.title = "WILL: Walk out of \"" .. tostring(step.arcTitle) .. "\", now, and don't come back" end end
		-- 3. the road ahead
		if not main and not away and st >= 2 and #r > 0 and h % 3 ~= 0 then
			local free; for _, c in ipairs(r) do if not c.major and not c.lockFlag and not c.fight then free = c; break end end
			if free then
				local to, lost = W.ahead(G, free.leadsTo, W.SKIP[st])
				if #lost > 0 then
					main = mk("skip", h // 7, to)
					local far = W.STEPS[to]; local name = far and tostring(far.branchName or far.title or "") or ""
					local t = tostring(free.title):gsub("[%.!,]+$", ""); if t:find("^['\"]") then t = "Say it" end
					main.title = "WILL: " .. t .. ", and don't stop for what comes of it"
					main.recap = main.recap .. NL .. NL .. "What would have happened next now never will: " .. table.concat(lost, "; ") .. "."
				end
			end
		end
		if not main and st >= 2 and #r > 1 then          -- 4. the road that leads somewhere else
			local a = r[1]
			for i = #r, 2, -1 do if r[i].leadsTo ~= a.leadsTo and not r[i].major and not r[i].lockFlag and not r[i].fight then main = mk("turn", h // 7, r[i].leadsTo, { flag = r[i].flag, npc = r[i].npc }); W.voice(main, r[i], step, h, "It was going the other way. Turn it:  "); break end end
		end
		if not main then
			local pick; for _, c in ipairs(r) do if not c.major and not c.lockFlag and not c.fight then pick = c; break end end
			pick = pick or r[1]
			if not pick then for _, c in ipairs(step.choices) do if c.leadsTo == "__return" and gateOk(G, c) and not (type(c.npc) == "table" and c.npc.kill) then pick = c; break end end end
			if pick then main = mk("hold", h, pick.leadsTo, { flag = pick.flag, lockFlag = pick.lockFlag, fx = pick.fx, karma = pick.karma, ret = pick.ret, fight = pick.fight, npc = pick.npc }); W.voice(main, pick, step, h) end          -- part 55: npc, or a person's story never moved on and they introduced themselves again
		end
	end
	if main then
		local ok, bad = pcall(function() return mind().insane(G) and DARK[mind().type(G) or ""] end)
		if ok and bad then main.recap = main.recap .. NL .. NL .. "The other voice laughed all the way through it. So did you." end
		table.insert(out, main)
	end
	if not away and not quiet and not step.ending and not step.crossroads and not step.isHub and not step.npc and not step.life then          -- part 54: a place to train it, about every six chapters, each kind of place once a life
		local kind = W.trainAt(G, step)
		if kind then table.insert(out, { title = "WILL: " .. W.TRAIN.K[kind][2], desc = "Train your Will here. You can stop whenever you like, and you come back to this chapter.", recap = "You decided to find out how much of you there was.", rulesDesc = true, will = true, wlKind = "line", leadsTo = "wl_train_" .. kind .. "_1", ret = step.id, karma = 0 }) end
	end
	local N = tonumber(f.lifeN) or 0
	if not away and not quiet and not step.ending and not step.crossroads and not step.isHub and N - math.max(tonumber(f.wlTrainAt) or -99, tonumber(f.wlSideAt) or -99) >= W.TRAIN.EVERY then          -- part 55: one Will scene, then the story goes on
		if W.ready(G) and W.STEPS["wl_grow_" .. (st + 1)] then
			table.insert(out, { title = "WILL: Let your Will grow", desc = "", recap = "You stopped walking, and turned round to face it.", rulesDesc = true, will = true, wlKind = "line", leadsTo = "wl_grow_" .. (st + 1), ret = step.id, karma = 0 })
		end
		if W.canTakeWorld(G) and W.STEPS.wl_world_1 and N - (tonumber(f.wlWorldAt) or -99) >= 40 then
			table.insert(out, { title = "WILL: Take the power of the world, ready or not", desc = "", recap = "You put your hand flat on the ground, and reached down.", rulesDesc = true, will = true, wlKind = "line", leadsTo = "wl_world_1", ret = step.id, karma = 0 })
		end
	end
	return out
end

-- ═════════════════════════════════════ pulled in
function W.nextLine(G, id)
	local w = W.get(G); local st = W.stage(G)
	local open = {}
	for _, L in ipairs(W.LINES) do
		if not w.done[L.key] then
			local p = w.prog[L.key]
			if p and st >= W.NEED[p + 1] then return L.key, p end          -- one you left, and can now go on with
			if not p then table.insert(open, L) end
		end
	end
	if #open == 0 then return nil end
	local ok, tp = pcall(function() return mind().type(G) end)
	local want = {}
	if ok and tp and DARK[tp] and mind().insane(G) then want.choir = true end
	if type(F(G).trauma) == "table" and next(F(G).trauma) then want.wounds = true end
	for _, L in ipairs(open) do if want[L.key] then return L.key, 1 end end
	return open[hash(tostring(id) .. w.n) % #open + 1].key, 1
end
function W.due(G, id, STEPS)
	local st = STEPS[id]; local f = F(G)
	if type(st) ~= "table" or f.arcReturn or st.arcTitle or badStop(st) or id == "pregame" or tostring(id):match("^hard_") or st.arrival or st.skipDetour or st.returning or st.life or st.npc then return nil end
	local w = W.get(G)
	if w.pull < W.PULL_AT then return nil end
	local key, p = W.nextLine(G, id)
	if not key then w.pull = 30; return nil end
	local to = "wl_" .. key .. "_" .. p
	if not STEPS[to] then return nil end
	w.pull = 25; w.cur = key
	local old = type(G._storyNote) == "table" and type(G._storyNote.text) == "string" and G._storyNote.text ~= "" and (G._storyNote.text .. NL .. NL) or ""          -- what you just chose is told first
	G._storyNote = { title = "YOUR WILL PULLS THE WORLD OUT OF SHAPE", text = old .. (p > 1 and "You have been here before. It kept your place." or "You have forced the world too often, and now it has begun to answer.") .. NL .. NL .. "This is \"" .. W.BY[key].name .. "\". You can let go of it in any chapter, and your own road will be where you left it.", col = VIOLET }
	return to
end

-- ═════════════════════════════════════ building the chapters
local function step(STEPS, id, title, loc, text, arc, choices, o)
	local s = { id = id, title = title, branchName = title, location = loc, desc = text, logTitle = title, logText = text, choices = choices, arcTitle = arc,
		novel = true, onlyWritten = true, bespoke = true, tenDone = true, noInstants = true, noLoops = true, loops = {}, gateLoops = 0, deep = true, skipDetour = nil }
	for k, v in pairs(o or {}) do s[k] = v end
	STEPS[id] = s
	return s
end
function W.install(STEPS)
	W.STEPS = STEPS
	if #W.LINES == 0 then
		for _, n in ipairs({ "XianWillA", "XianWillB" }) do
			local d = require(RS:WaitForChild(n, 10))
			for _, L in ipairs(d.LINES or d) do
				local x = { key = L[1], name = L[2], ending = L[3], places = L[4], ch = L[5], fin = L[6] }
				table.insert(W.LINES, x); W.BY[x.key] = x
			end
		end
	end
	local n = 0
	for _, L in ipairs(W.LINES) do
		local arc = "Will: " .. L.name
		local last = #L.ch
		for i, c in ipairs(L.ch) do
			local id = ("wl_%s_%d"):format(L.key, i)
			local to = i < last and ("wl_%s_%d"):format(L.key, i + 1) or ("wl_%s_end"):format(L.key)
			local need = W.NEED[i + 1]
			local function gate(G) return W.stage(G) >= need end
			local function gateWhy() return ("needs your Will to reach %s (stage %d). Let go for now; this will wait for you"):format(W.STAGES[need][1], need) end
			local function pick(t, r, o) local x = { title = t, desc = "", recap = r, rulesDesc = true, leadsTo = to, gate = gate, gateWhy = gateWhy, wlFree = true, karma = 0 }; for k, v in pairs(o) do x[k] = v end; return x end
			step(STEPS, id, c[1], L.places[math.min(#L.places, 1 + (i - 1) * #L.places // last)], c[2], arc, {
				pick(c[3], c[4], { wlSide = "b", karma = 5, flag = ("wl_%s_%db"):format(L.key, i) }),
				pick(c[5], c[6], { wlSide = "d", karma = -5, flag = ("wl_%s_%dd"):format(L.key, i) }),
				pick("WILL: " .. c[7], c[8], { will = true, wlKind = "line", tag = "dominion", flag = ("wl_%s_%dw"):format(L.key, i) }),
				{ title = "Let go, and go back to your own road", desc = "", recap = "You opened your hand. It was as easy as that. The road you had left was just behind you.", rulesDesc = true, leadsTo = "__return", wlFree = true, wlLeave = true, side = true, karma = 0 },
			}, { wlLine = L.key, wlNeed = need, route = function(G) local w = W.get(G); w.prog[L.key] = math.max(i, tonumber(w.prog[L.key]) or 0); w.cur = L.key; return nil end })
			n += 1
		end
		step(STEPS, ("wl_%s_end"):format(L.key), L.fin[1], "sealed_throne_interior", L.fin[2], arc, {
			{ title = "Live on in the world you bent", desc = "", recap = "Your story has its ending. The world does not. New trouble is already on the road.", rulesDesc = true, leadsTo = "og_after", cross = true, flag = "ending_wl_" .. L.key, karma = 0, wlFree = true },
			{ title = "Wake on the road you left, with all of this inside you", desc = "", recap = "It happened. It will go on having happened. And here is your own road, just as it was.", rulesDesc = true, leadsTo = "__return", side = true, flag = "ending_wl_" .. L.key, karma = 0, wlFree = true },
		}, { ending = L.ending, wlEnd = L.key, route = function(G)
			local w = W.get(G); w.done[L.key] = true; w.cur = nil; w.pull = 0
			-- the last line answers how you went through it
			local b, d = 0, 0; for i = 1, last do if F(G)[("wl_%s_%db"):format(L.key, i)] then b += 1 end; if F(G)[("wl_%s_%dd"):format(L.key, i)] then d += 1 end end
			local s = STEPS[("wl_%s_end"):format(L.key)]; s.tail = d > b and L.fin[4] or L.fin[3]; s.logText = L.fin[2] .. NL .. NL .. s.tail
			return nil
		end })
		n += 1
	end
	for _, kind in ipairs(W.TRAIN.ORDER) do          -- part 54: training scenes
		local K = W.TRAIN.K[kind]
		for i, b in ipairs(K[3]) do
			local id = ("wl_train_%s_%d"):format(kind, i); local g = W.TRAIN.GROW[i]; local to = i < 3 and ("wl_train_%s_%d"):format(kind, i + 1) or "__return"
			step(STEPS, id, b[1], "within", b[2], K[1], {
				{ title = b[3], desc = ("Your Will grows by %d."):format(g[1]), recap = b[4], rulesDesc = true, leadsTo = to, karma = 0, wlFree = true, wlTrain = g[1] },
				{ title = b[5], desc = ("Your Will grows by %d. It costs you blood, and Strain. If your Strain is 60 or more, it will go wrong."):format(g[2]), recap = b[6], rulesDesc = true, leadsTo = to, karma = 0, wlFree = true, wlTrain = g[2], wlHard = true, fx = { hp = -8 },
					gate = b.realm and function(G) return (G.majorRealm or 0) >= b.realm end or nil, gateWhy = b.realm and function(G) return b.why .. " You are at stage " .. ((G.minorRealm or 0) + 1) .. " of 10." end or nil },          -- part 61: some things a mortal's body can't do, however much they want to
				{ title = "Stop here", desc = "", recap = W.TRAIN.STOP[(hash(kind) + i) % #W.TRAIN.STOP + 1], rulesDesc = true, leadsTo = "__return", side = true, karma = 0, wlFree = true, wlTrain = 1 },
			}, { wlTrain = kind, route = function(G)
				local f = F(G); STEPS[id].location = f.storyLocation or "road"          -- you train where you stand
				f["wltr_" .. kind] = true; f.wlTrainAt = tonumber(f.lifeN) or 0
				return nil
			end })
			n += 1
		end
	end
	local B = require(RS.XianWillB)
	for k, e in pairs(B.EVOLVE) do
		step(STEPS, "wl_grow_" .. k, e[1], "within", e[2], "Your Will Grows", {
			{ title = e[3], desc = "", recap = e[4], rulesDesc = true, leadsTo = "__return", evolve = k, wlSide = "b", karma = 2, wlFree = true },
			{ title = e[5], desc = "", recap = e[6], rulesDesc = true, leadsTo = "__return", evolve = k, wlSide = "d", karma = -2, wlFree = true },
			{ title = "Not yet", desc = "", recap = "It will keep.", rulesDesc = true, leadsTo = "__return", side = true, karma = 0, wlFree = true },
		}, { wlEvolve = k, route = function(G) local f = F(G); f.wlSideAt = tonumber(f.lifeN) or 0; return nil end }); n += 1
	end
	for i, c in ipairs(B.WORLD) do
		local ch
		if i < 3 then ch = {
			{ title = i == 1 and "WILL: Reach for it" or "WILL: Say it again: no", desc = "", recap = i == 1 and "Your hand went into the light up to the elbow, and then to the shoulder." or "\"No,\" you said, and something that had never once been refused stopped to listen.", rulesDesc = true, will = true, wlKind = "line", leadsTo = "wl_world_" .. (i + 1), karma = 0 },
			{ title = "Let go of it", desc = "", recap = "You let go. It didn't hold it against you. It'll be there.", rulesDesc = true, leadsTo = "__return", side = true, karma = 0, wlFree = true } }
		else ch = {
			{ title = "WILL: Hold her, and the whole world with her", desc = "", recap = "You have no realm for this. You have it anyway. She sleeps in the sky you made, and when you move, the hills feel it." .. NL .. NL .. "The power of the world is yours: a new move is in your moveset.", rulesDesc = true, will = true, wlKind = "world", wlWorld = true, flag = "wl_took_world", leadsTo = "__return", karma = 0 },
			{ title = "Put her back, gently", desc = "", recap = "You laid her down where you found her. \"You could have,\" she said, half asleep. You know.", rulesDesc = true, leadsTo = "__return", karma = 12, wlSide = "b", wlFree = true } } end
		step(STEPS, "wl_world_" .. i, c[1], i == 3 and "within" or "abyss_mouth_cave", c[2], "The Power of the World", ch, { wlWorld = i, route = function(G) local f = F(G); f.wlSideAt = tonumber(f.lifeN) or 0; f.wlWorldAt = f.wlSideAt; return nil end }); n += 1
	end
	W.count = n
	return n
end

-- ═════════════════════════════════════ the Stats page
local VERB = { force = "forced a shut road at", skip = "refused what came next at", turn = "turned the story at", stop = "ended a story at", world = "took the world at" }
function W.card(p, ctx)
	local G = ctx.G
	pcall(W.sync, G)
	local w = W.get(G); local st = W.stage(G); local S = W.STAGES[st]; local nx = W.STAGES[st + 1]
	local function new(cl, par, props) local x = Instance.new(cl); for k, v in pairs(props) do x[k] = v end; x.Parent = par; return x end
	local f = new("Frame", p, { Name = "WillCard", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C3(24, 20, 34), BackgroundTransparency = 0.15, BorderSizePixel = 0 })
	new("UICorner", f, { CornerRadius = UDim.new(0, 10) })
	new("UIPadding", f, { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
	new("UIListLayout", f, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local n = 0
	local function t(s, size, col, font) n += 1; return new("TextLabel", f, { LayoutOrder = n, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = font or Enum.Font.Gotham, TextSize = size, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col, Text = s }) end
	local function bar(name, a, col)
		n += 1
		local bg = new("Frame", f, { Name = name, LayoutOrder = n, Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = C3(40, 34, 52), BorderSizePixel = 0 }); new("UICorner", bg, { CornerRadius = UDim.new(0, 6) })
		local fl = new("Frame", bg, { Size = UDim2.new(math.clamp(a, 0, 1), 0, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0 }); new("UICorner", fl, { CornerRadius = UDim.new(0, 6) })
	end
	t("Will", 16, INK, Enum.Font.GothamBold)
	t(("%s   (stage %d of %d)"):format(S[1], st, #W.STAGES), 20, GOLD, Enum.Font.Garamond)
	t(nx and ("Strength %d / %d"):format(w.s, nx[2]) or ("Strength %d"):format(w.s), 14, INK)
	bar("Strength", nx and (w.s - S[2]) / (nx[2] - S[2]) or 1, C3(190, 140, 255))
	if W.ready(G) then t("Your Will is ready to grow. Look for the choice in your next chapter on the main road.", 13, C3(110, 230, 150)) end
	t(S[4], 13, DIM)
	local g = W.grip(G)
	t(("Your hold on the world: %d%%"):format(g), 14, INK)
	bar("Grip", g / 100, GOLD)
	t(g >= 80 and "The world moves when you do." or g >= 46 and "The world listens, and often gives way." or g >= 21 and "The world gives way when you push." or g >= 7 and "The world has started to notice you." or "The world hardly feels you.", 13, DIM)
	local _, nn, nt = W.nature(G)
	t("Nature: " .. nn .. ". " .. nt, 13, DIM)
	t(("Strain on the world: %d%%"):format(w.pull), 14, INK)
	bar("Pull", w.pull / W.PULL_AT * 0.6, C3(235, 120, 110))
	t(("At %d%% a Will storyline pulls you in. Choices without Will let it settle. You can let go of a storyline in any chapter."):format(W.PULL_AT), 13, DIM)
	local dn, going = 0, {}
	for _, L in ipairs(W.LINES) do if w.done[L.key] then dn += 1 elseif w.prog[L.key] then table.insert(going, ("%s (%d of %d)"):format(L.name, w.prog[L.key], #L.ch)) end end
	t(("Will storylines finished: %d of %d"):format(dn, #W.LINES), 13, INK)
	if #going > 0 then t("Waiting for you: " .. table.concat(going, ", "), 13, DIM) end
	if F(G).wc_by_will then t("You carry the power of the world, and you had no realm for it. You took it anyway.", 13, GOLD) end
	if #w.marks > 0 then
		local o = {}; for i = 1, math.min(5, #w.marks) do local m = w.marks[i]; table.insert(o, "You " .. (VERB[m.k] or "pushed at") .. " \"" .. tostring(m.at) .. "\"") end
		t("Where you bent it:" .. NL .. table.concat(o, NL), 13, DIM)
	end
	t("Will grows when you act like yourself, face old wounds, come back from madness (or follow it, if that is who you are), and when you use it. You can also train it every day under Cultivate, in Breath & Vow.", 12, DIM)
	return f
end
return W
