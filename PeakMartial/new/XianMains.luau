-- XianMains (v28 part 88): small stories grown into main ones, each with its own ending, and new chapters on the roads that were too short.
-- The words are in XianMain1, XianMain2 and so on (the shape is explained at the top of XianMain1). Installed after XianThreads, so nothing pads them.
local RS = game:GetService("ReplicatedStorage")
local M = { ENDS = {} }
local FILES = { "XianMain1", "XianMain2", "XianMain3", "XianMain4", "XianMain5", "XianMain6" }
local parts = {}
for _, n in ipairs(FILES) do local ok, t = pcall(function() return require(RS:WaitForChild(n, 10)) end); if ok and type(t) == "table" then table.insert(parts, t); for id, e in pairs(t.ends or {}) do M.ENDS[id] = e end else warn("XianMains, " .. n .. ": " .. tostring(t)) end end
local function put(STEPS, id, title, loc, text, choices, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = choices,
		bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, novel = true }
	for k, v in pairs(more or {}) do s[k] = v end
	STEPS[id] = s; return s
end
function M.install(STEPS)
	local n = 0
	for _, P in ipairs(parts) do
		local function arc(id) return P.arc and P.arc[id:match("^%a+_%a+") or ""] or nil end          -- part 89: a story off your road keeps its name, and goes back
		for _, r in ipairs(P.ch) do
			local cs = {}
			for i, c in ipairs(r[5]) do
				local fx = {}; for k, v in pairs(c[5] or {}) do fx[k] = v end
				cs[i] = { title = c[1], desc = "", recap = c[2], told = true, rulesDesc = true, leadsTo = c[3], karma = c[4] or 0, fx = next(fx) and fx or nil, flag = r[1] .. "_" .. i }
			end
			put(STEPS, r[1], r[2], r[3], r[4], cs, { arcTitle = arc(r[1]) }); n += 1
		end
		for id, e in pairs(P.ends) do
			local cs = {}; for i = 1, 2 do cs[i] = { title = "", desc = "", recap = "", told = true, rulesDesc = true, leadsTo = e.go[i], side = e.go[i] == "__return" or nil, karma = 0, flag = id .. "_" .. i } end          -- XianEnds writes them
			put(STEPS, id, e.name, e.loc, e.text, cs, { ending = e.name, loopCount = 1, gateLoops = 0, arcTitle = arc(id) }); n += 1
		end
		for _, j in ipairs(P.join) do for id, s in pairs(STEPS) do if id == j[1] or id:sub(1, #j[1] + 1) == j[1] .. "_" then for _, c in ipairs(s.choices or {}) do if c.leadsTo == j[2] then c.leadsTo = j[3] end end; if s.nextStep == j[2] then s.nextStep = j[3] end end end end
		for _, t in ipairs(P.turn) do for _, c in ipairs(STEPS[t[1]] and STEPS[t[1]].choices or {}) do if type(c.title) == "string" and c.title:sub(1, #t[2]) == t[2] then c.leadsTo, c.recap, c.told = t[3], t[4], true end end end
	end
	return n
end
return M
