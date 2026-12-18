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
	local function fits(a, b) return b.who == "any" or b.who == a.who end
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
				title = v[1]:format(b.title),
				desc = "A crossing into another story. " .. hook .. "When it ends, you come back here.",
				leadsTo = b.start, web = { arc = b.id, back = at, tone = v[2] }, hidden = true,
				gate = function(G) return W.can(G, tgt) end,
				recap = "You left " .. a.title .. " for a while, for " .. b.title .. ".",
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
return W
