-- XianMains (v28 part 88): small stories grown into main ones, each with its own ending, and new chapters on the roads that were too short.
-- The words are in XianMain1, XianMain2 and so on (the shape is explained at the top of XianMain1). Installed after XianThreads, so nothing pads them.
local RS = game:GetService("ReplicatedStorage")
local M = { ENDS = {} }
local FILES = { "XianMain1", "XianMain2", "XianMain3", "XianMain4", "XianMain5", "XianMain6", "XianFork1", "XianFork2", "XianFork3", "XianFork4", "XianFork5", "XianFork6", "XianFork7", "XianFork8", "XianFork9", "XianFork10", "XianFork11", "XianFork12", "XianFork13", "XianFork14", "XianFork15", "XianFork16", "XianFork17", "XianFork18", "XianFork19", "XianFork20", "XianFork21", "XianFork22", "XianMain7", "XianMain8" }
local parts = {}
for _, n in ipairs(FILES) do local ok, t = pcall(function() return require(RS:WaitForChild(n, 10)) end); if ok and type(t) == "table" then table.insert(parts, t); for id, e in pairs(t.ends or {}) do M.ENDS[id] = e end else warn("XianMains, " .. n .. ": " .. tostring(t)) end end
local function put(STEPS, id, title, loc, text, choices, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = choices,
		bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, novel = true }
	for k, v in pairs(more or {}) do s[k] = v end
	STEPS[id] = s; return s
end
-- part 95: what you did a long way back is still there when you get here. Each line goes in front of the words it names, and only if it's true of you
local function has(G, w) for f in w:gmatch("[^+]+") do if not (G and G.flags and G.flags[f]) then return false end end return true end          -- part 107: "a+b" is both of them
function M.late(s, l)
	if not s then return end
	if not s.lateLines then
		s.lateLines = {}; local base, old = s.logText, s.regen
		s.regen = function(G)
			if old then old(G); base = s.logText end
			local t = base
			for _, x in ipairs(s.lateLines) do
				if has(G, x[2]) then local i = t:find(x[3], 1, true); if i then t = t:sub(1, i - 1) .. x[4] .. "\n\n" .. t:sub(i) end end
			end
			s.logText = t
		end
	end
	table.insert(s.lateLines, l)
end
-- part 95: a road that has ended is still your life. The first day is about how it ended; after that there's whoever comes to the door, one saga after another
function M.afterwards(STEPS, A)
	local day, go = STEPS[A.id], STEPS[A.go]
	if not day then return end
	local function which(G) local v = G.storyFlow and G.storyFlow.visited or {}; for id in pairs(A.first) do if v[id] then return id end end end
	local function text(G) local n = tonumber(G.flags.forkDay) or 1; local w = A.first[which(G) or ""]; if type(w) == "table" then return w[math.max(1, n)] or A.rest end; return n <= 1 and w or A.days[n - 1] or A.rest end
	day.life = true          -- the same two ways to spend a day, every day
	day.route = function(G) G.flags.forkDay = (tonumber(G.flags.forkDay) or 0) + 1; return nil end
	day.regen = function(G) if G.flags.again == A.id then G.flags.again = nil end; day.logText = text(G) end
	day.choices[2].gate = function(G) return (tonumber(G.flags.forkDay) or 1) <= #A.days + 1 end
	day.choices[2].gateWhy = function() return "You know how that day goes. Somebody's at the door." end
	if not go then go = put(STEPS, A.go, day.title, day.location, "There's somebody at the door, out of breath.", { { title = "Get your boots", desc = "", recap = "They're where you left them.", flag = A.go .. "_1", told = true, leadsTo = A.id, karma = 0 } }, { life = true }) end
	go.route = function(G)
		local X = require(RS:WaitForChild("XianStoryX")); G.arcClock = 99; G.flags.cutN = 9
		local id = X.nextArc(G, A.id)
		if id then
			local r = X.STEPS and X.STEPS[id]
			if r and r.route then local ok, to = pcall(r.route, G); if ok and to and X.STEPS[to] then id = to end end
			G.flags.cutN = 0; return id
		end
		day.route(G); return A.id
	end
	local on = STEPS.ongoing_cultivation          -- nothing else may send you back to a road that has shut
	if on then local was = on.route; on.route = function(G) if which(G) then day.route(G); return A.id end; if was then return was(G) end end end
end
function M.install(STEPS)
	local n = 0
	for _, P in ipairs(parts) do
		local function arc(id) return P.arc and P.arc[id:match("^%a+_%a+") or ""] or nil end          -- part 89: a story off your road keeps its name, and goes back
		for _, r in ipairs(P.ch) do
			local cs = {}
			for i, c in ipairs(r[5]) do
				local fx = {}; for k, v in pairs(c[5] or {}) do fx[k] = v end
				cs[i] = { title = c[1], desc = "", recap = c[2], told = true, rulesDesc = true, leadsTo = c[3], karma = c[4] or 0, fx = next(fx) and fx or nil, flag = r[1] .. "_" .. i, req = not (c[6] and c[6].can) and c[6] or nil, gate = c[6] and c[6].can, gateWhy = c[6] and c[6].can and function() return c[6].why end or nil, hidden = c[6] and c[6].can and not c[6].why or nil }
			end
			put(STEPS, r[1], r[2], r[3], r[4], cs, { arcTitle = arc(r[1]), apart = P.apart and r[1]:sub(1, #P.apart) == P.apart or nil }); n += 1
		end
		for id, e in pairs(P.ends) do
			local cs = {}; for i = 1, 2 do cs[i] = { title = "", desc = "", recap = "", told = true, rulesDesc = true, leadsTo = e.go[i], side = e.go[i] == "__return" or nil, karma = 0, flag = id .. "_" .. i } end          -- XianEnds writes them
			put(STEPS, id, e.name, e.loc, e.text, cs, { ending = e.name, loopCount = 1, gateLoops = 0, arcTitle = arc(id) }); n += 1
		end
		for _, j in ipairs(P.join) do for id, s in pairs(STEPS) do if id == j[1] or id:sub(1, #j[1] + 1) == j[1] .. "_" then for _, c in ipairs(s.choices or {}) do if c.leadsTo == j[2] then c.leadsTo = j[3] end end; if s.nextStep == j[2] then s.nextStep = j[3] end end end end
		for _, t in ipairs(P.turn) do for _, c in ipairs(STEPS[t[1]] and STEPS[t[1]].choices or {}) do if type(c.title) == "string" and c.title:sub(1, #t[2]) == t[2] then c.leadsTo, c.recap, c.told = t[3], t[4], true end end end
		for _, a in ipairs(P.add or {}) do local s, c = STEPS[a[1]], a[2]; if s then          -- part 95: a way on to another road. part 101: the third thing is what it shuts behind you (a21_left if it isn't said; false: nothing)
			local fx = {}; for k, v in pairs(c[5] or {}) do fx[k] = v end
			table.insert(s.choices, { title = c[1], desc = "", recap = c[2], told = true, rulesDesc = true, leadsTo = c[3], karma = c[4] or 0, fx = fx, flag = a[1] .. "_" .. c[3], req = not (c[6] and c[6].can) and c[6] or nil, gate = c[6] and c[6].can, hidden = c[6] and c[6].can and true or nil, major = a[3] ~= false or (c[6] and c[6].can and true) or nil, lockFlag = a[3] == nil and "a21_left" or a[3] or nil })
		end end
		for id, f in pairs(P.route or {}) do if STEPS[id] then STEPS[id].route = f end end          -- part 107: a chapter that's a different one for each person
		for _, x in ipairs(P.shut or {}) do for _, c in ipairs(STEPS[x[1]] and STEPS[x[1]].choices or {}) do if c.leadsTo == x[2] and not c.will then          -- part 107: what you did a long way back has shut this
			local g, w = c.gate, c.gateWhy
			c.gate = function(G) return not has(G, x[3]) and (not g or g(G)) end
			c.gateWhy = function(G) if has(G, x[3]) then return x[4] end; return w and w(G) or nil end
		end end end
		for _, l in ipairs(P.late or {}) do M.late(STEPS[l[1]], l) end
		if P.after then M.hub = P.after; M.afterwards(STEPS, P.after) end
		for id, t in pairs(P.first or {}) do M.hub.first[id] = t end          -- part 96: another road that ends in the same life afterwards; a list has a text for every day
	end
	return n
end
return M
