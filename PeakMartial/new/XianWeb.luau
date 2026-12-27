-- XianWeb (v28 phase C): the story as a web, not a string of pearls.
-- Before this, 157 of 237 story arcs touched fewer than 2 other arcs: each side arc hung off the main road on its own.
-- Install: every arc gets 2 crossings into related arcs (shared places, words, people), placed on its middle chapters.
-- Taking a crossing plays the other arc; when that arc ends you come BACK to the chapter you left (branch and bottleneck),
-- then that arc's own ending returns you to the main road as before. Crossings nest up to 3 deep.
local RS = game:GetService("ReplicatedStorage")
local W = {}
local MAXDEPTH = 3

local STOP = {}
for w in ("the a an of and to in on at with for from your you is it its this that are was be by or as not no into out up down who what"):gmatch("%a+") do STOP[w] = true end
local function words(s, into)
	for w in tostring(s or ""):lower():gmatch("%a+") do if #w > 3 and not STOP[w] then into[w] = (into[w] or 0) + 1 end end
	return into
end
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end

-- how a crossing reads: each has its own tone, so it strains or steadies different personalities (XianMind reads the words)
local VERBS = {
	{ "Follow the rumour of %s", "curious" },
	{ "Someone here knows the way to %s. Ask them", "social" },
	{ "Slip away alone toward %s", "solitary" },
	{ "Buy a guide to %s", "greedy" },
	{ "Lie your way onto the road to %s", "deceit" },
	{ "Charge off after %s before anyone can stop you", "reckless" },
	{ "Wait and watch. %s may come to you", "cautious" },
	{ "Prove yourself where %s begins", "proud" },
}

-- part 65: a crossing is written as part of the sentence: "toward the Merchant's Price", never "toward Zhou the Third, Elsewhere"
local function called(t, first)
	t = tostring(t):gsub(", Elsewhere$", ""):gsub("^Trial: ", "the trial of ")
	if first then return (t:gsub("^%l", string.upper)) end
	return (t:gsub("^The ", "the "):gsub("^A ", "a "):gsub("^An ", "an "))
end
local function wording(v, t)
	if v == VERBS[2] and t:find("^The Way of ") then v = VERBS[1] end          -- nobody "knows the way to the Way"
	local at = v[1]:find("%s", 1, true)
	return (v[1]:format(called(t, at > 2 and v[1]:sub(at - 2, at - 2) == ".")))
end
-- stories that only their own moment may open: hard mode's, the elders who hunt you, and an old friend met again years later
local function shut(b) local id = tostring(b.id); return id:find("^hard_") or id == "fate_hunt" or id:find("^cameo_") end

function W.install(STEPS, arcs)
	if W.done or not arcs or not arcs.list then return W.stats end
	local list, byId = {}, {}
	for _, a in ipairs(arcs.list) do if STEPS[a.start] and a.title then table.insert(list, a); byId[a.id] = a end end
	table.sort(list, function(x, y) return tostring(x.id) < tostring(y.id) end)          -- the same crossings every session, whatever order the arcs loaded in
	-- the chapters of each arc, its words, its middle chapters
	for _, a in ipairs(list) do
		a._steps, a._w = {}, {}
		for id, s in pairs(STEPS) do if s.arcTitle == a.title then table.insert(a._steps, id) end end
		table.sort(a._steps)
		local st = STEPS[a.start]
		words(a.title, a._w); words(st.desc, a._w); words(st.location, a._w); words(st.location, a._w)
		local mids = {}
		for _, id in ipairs(a._steps) do
			local s = STEPS[id]
			if id ~= a.start and not s.ending and not s.crossroads and s.choices and #s.choices > 0 then
				local inner = false
				for _, c in ipairs(s.choices) do if c.leadsTo and STEPS[c.leadsTo] and STEPS[c.leadsTo].arcTitle == a.title then inner = true break end end
				if inner then table.insert(mids, id) end
			end
		end
		if #mids == 0 then mids = { a.start } end
		a._mids = mids
		a._in = 0
	end
	local function fits(a, b) return not shut(b) and (b.who == "any" or b.who == a.who) end
	-- a crossing must be takeable when you stand at it: the other arc may not ask for a higher realm, or a story flag this arc does not already ask for
	local function realm(x) return x.req and x.req.realm or 0 end
	local function open(a, b)
		if realm(b) > realm(a) then return false end
		local bf, af = b.req and b.req.flag, a.req and a.req.flag
		if bf and bf ~= af then return false end
		return true
	end
	local made = 0
	for _, a in ipairs(list) do
		local cands = {}
		for _, b in ipairs(list) do
			if b ~= a and fits(a, b) and open(a, b) then
				local sc = 0; for w, n in pairs(a._w) do if b._w[w] then sc += math.min(n, b._w[w]) end end
				sc = sc * 3 - b._in * 2 + (hash(a.id .. b.id) % 100) / 100
				table.insert(cands, { b, sc })
			end
		end
		table.sort(cands, function(x, y) return x[2] > y[2] end)
		for k = 1, math.min(2, #cands) do
			local b = cands[k][1]; b._in += 1
			local at = a._mids[(k - 1) % #a._mids + 1]
			if #a._mids > 2 then at = a._mids[(hash(a.id .. k) % #a._mids) + 1] end
			local s = STEPS[at]
			local v = VERBS[(hash(a.id .. b.id) % #VERBS) + 1]
			local bs = STEPS[b.start]
			local hook = tostring(bs.desc or ""):gsub("%s+$", "")
			if hook == "" then hook = tostring(bs.logText or ""):match("^%s*([^\n]-[%.!?])") or "" end
			if hook ~= "" then hook = hook .. " " end
			local tgt, ret = b, at
			table.insert(s.choices, {
				title = wording(v, b.title),
				desc = "A crossing into another story. " .. hook .. "When it ends, you come back here.",
				leadsTo = b.start, web = { arc = b.id, back = at, tone = v[2] }, hidden = true,
				gate = function(G) return W.can(G, tgt) end,
				recap = a.title == b.title and "You turned off, by a road you hadn't noticed before." or "You left " .. a.title .. " for a while, for " .. b.title .. ".",
			})
			made += 1
		end
	end
	-- the rule check: every arc crosses at least 2 others
	local outN = {}; local short = 0
	for _, a in ipairs(list) do
		local seen, n = {}, 0
		for _, id in ipairs(a._steps) do for _, c in ipairs(STEPS[id].choices or {}) do local t = c.leadsTo and STEPS[c.leadsTo]; if t and t.arcTitle and t.arcTitle ~= a.title and not seen[t.arcTitle] then seen[t.arcTitle] = true; n += 1 end end end
		outN[a.id] = n; if n < 2 then short += 1 end
	end
	W.done = true
	W.stats = { arcs = #list, crossings = made, short = short }
	return W.stats
end

local function stack(G) local s = G.flags.webStack; if type(s) ~= "string" or s == "" then return {} end; return string.split(s, "|") end
function W.can(G, arc)
	G.arcSeen = G.arcSeen or {}
	if G.arcSeen[arc.id] then return false end
	if #stack(G) >= MAXDEPTH then return false end
	local own = arc.need or (arc.cast and arc.test)          -- part 65: a story with its own condition keeps it, whichever road you come by
	if own then local ok, r = pcall(own, G); if not ok or not r then return false end end
	local X = require(RS.XianStoryX)
	local ok, r = pcall(X.check, G, arc.req)
	return ok and r and true or false
end
function W.why(G, arc)
	G.arcSeen = G.arcSeen or {}
	if G.arcSeen[arc.id] then return "you have already walked that story" end
	if #stack(G) >= MAXDEPTH then return "finish the stories you are already in" end
	local X = require(RS.XianStoryX)
	local ok, _, why = pcall(X.check, G, arc.req)
	return ok and why or nil
end
-- the player takes a crossing: remember where to come back to
function W.take(G, c)
	if not c.web then return end
	G.arcSeen = G.arcSeen or {}; G.arcSeen[c.web.arc] = true
	local s = stack(G); table.insert(s, c.web.back)
	G.flags.webStack = table.concat(s, "|")
end
-- an arc ended: if we crossed into it, go back to where we came from
function W.pop(G)
	local s = stack(G); if #s == 0 then return nil end
	local back = table.remove(s)
	G.flags.webStack = #s > 0 and table.concat(s, "|") or nil
	return back
end

-- v28 phase C: no thin decisions. A chapter that offers only one or two ways on gets up to three, as different APPROACHES to the
-- same road (branch and bottleneck): each leads where an existing choice leads, but costs or gives something different, carries its
-- own tone for XianMind, and is remembered (flag w_<chapter>_<approach>) for later chapters to read.
local APPROACH = {
	{ "watch", "Watch for a while before you move", "You hang back and look. Who stands near whom, what the place is hiding.", { insight = 1 }, "cautious" },
	{ "ask", "Ask the people here what they know", "A few questions, a little patience, and the place tells you more than it meant to.", { insight = 1, karma = 1 }, "social" },
	{ "alone", "Go on alone, the quiet way", "You slip off before anyone can make it their business.", { qi = 0.05 }, "solitary" },
	{ "pay", "Pay someone to make it easier", "Stones change hands, and doors that were stuck come open.", { stones = -0.5, insight = 1 }, "greedy" },
	{ "bluff", "Talk your way through it", "You tell a story about yourself. Some of it is even true.", { karma = -1, stones = 0.3 }, "deceit" },
	{ "rush", "Rush it before you can change your mind", "No plan, just speed. It works, mostly.", { qi = 0.08 }, "reckless" },
	{ "train", "Stop and train first, then go", "An hour of forms in the cold, and your body is readier for what comes.", { body = 1 }, "proud" },
	{ "pray", "Say a word for the dead of this place, then go", "Nobody hears it but you. That is enough.", { karma = 2 }, "kind" },
}
local function skipStep(id, s)
	if s.ending or s.crossroads or s.isHub or s.onlyWritten or not s.choices then return true end
	if tostring(id):find("^pm_") or id == "pregame" then return true end
	local loc = tostring(s.location or ""):lower()
	return loc:find("real", 1, true) or loc:find("void", 1, true) or loc:find("white", 1, true)
end
local HAND = {          -- v28: hand-written third ways for the two off-world chapters that had only two
	cxx_home1 = { title = "Tell someone. Anyone.", desc = "Your mother, an old friend, a stranger online. Nobody believes you. Saying it out loud makes it real anyway.", leadsTo = "cxx_home2", karma = 1, flag = "home_told" },
	wt_2 = { title = "Tear the ledger in half", desc = "'Then stop counting.' For the first time, Xian laughs.", leadsTo = "__return", karma = 0, flag = "o_wt_tear" },
}
function W.widen(STEPS)
	if W.widened then return W.widened end
	for id, h in pairs(HAND) do
		local s = STEPS[id]
		if type(s) == "table" and type(s.choices) == "table" then
			local has = false; for _, c in ipairs(s.choices) do if c.title == h.title then has = true end end
			if not has then table.insert(s.choices, table.clone(h)) end
		end
	end
	local n, added = 0, 0
	local ids = {}; for id in pairs(STEPS) do table.insert(ids, id) end; table.sort(ids)
	for _, id in ipairs(ids) do
		local s = STEPS[id]
		if type(s) == "table" and not skipStep(id, s) then
			local open = {}
			for _, c in ipairs(s.choices) do if type(c) == "table" and not c.hidden and not c.web and c.leadsTo and (STEPS[c.leadsTo] or c.leadsTo == "__return") then table.insert(open, c) end end
			if #open >= 1 and #open < 3 then
				n += 1
				local used = {}; for _, c in ipairs(open) do used[c.title] = true end
				local k = 0
				for j = 0, #APPROACH - 1 do
					if #open + k >= 3 then break end
					local a = APPROACH[((hash(id) + j * 3) % #APPROACH) + 1]
					if not used[a[2]] then
						used[a[2]] = true; k += 1
						local base = open[((k - 1) % #open) + 1]
						local fx = table.clone(a[4]); fx.flag = "w_" .. id .. "_" .. a[1]
						table.insert(s.choices, { title = a[2], desc = a[3], leadsTo = base.leadsTo, fx = fx, woven = a[1], tone = a[5],
							karma = base.karma, gate = base.gate, req = base.req, recap = base.recap, fight = base.fight })
						added += 1
					end
				end
			end
		end
	end
	W.widened = { steps = n, choices = added }
	return W.widened
end
return W
