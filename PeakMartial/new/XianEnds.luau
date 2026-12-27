-- XianEnds (v28 part 70): every ending is the last chapter of its own telling of the novel.
-- The texts are in XianEndsA (the beginnings), XianEndsB (the Will storylines) and XianEndsC (the hybrids).
-- An ending remembers what you did on the way there ({m}), says what became of the people of this life ({a}), and has its own two ways
-- of going on. When a chapter has run on past your own life, "wake" says where the road picks you up again.
local RS = game:GetService("ReplicatedStorage")
local M = { END = {} }
local NL = "\n"
for _, n in ipairs({ "XianEndsA", "XianEndsA2", "XianEndsB", "XianEndsC", "XianEndsC2", "XianEndsK", "XianEndsM" }) do
	local ok, t = pcall(function() return require(RS:WaitForChild(n, 10)) end)
	if ok and type(t) == "table" then for id, e in pairs(t) do if id == "DECIDE" then M.DECIDE = e else M.END[id] = e end end else warn("XianEnds, " .. n .. ": " .. tostring(t)) end
end
-- "o_flag", "v:chapter you were in", "good" / "bad" (karma), "r:9" (major realm at least 9); a leading "!" turns it round
function M.holds(G, cond)
	if not G then return false end
	local no = cond:sub(1, 1) == "!"; if no then cond = cond:sub(2) end
	local v = G.storyFlow and G.storyFlow.visited or {}
	local r
	if cond:sub(1, 2) == "v:" then r = v[cond:sub(3)] and true or false
	elseif cond:sub(1, 2) == "r:" then r = require(script.Parent:WaitForChild("XianCore")).grown(G) >= (tonumber(cond:sub(3)) or 99)
	elseif cond == "good" then r = (tonumber(G.karma) or 0) >= 60
	elseif cond == "bad" then r = (tonumber(G.karma) or 0) <= -60
	else r = (G.flags or {})[cond] and true or false end
	return r ~= no
end
local function plain(t, a, b) local i, j = t:find(a, 1, true); if not i then return t end; return t:sub(1, i - 1) .. b .. t:sub(j + 1) end
function M.text(G, id, step)
	local e = M.END[id]; if not e then return nil end
	local t = e.text
	for _, x in ipairs(e.alt or {}) do if M.holds(G, x[1]) then t = plain(t, x[2], x[3]) end end
	local got = {}
	for _, x in ipairs(e.m or {}) do if #got < (e.max or 2) and M.holds(G, x[1]) then table.insert(got, x[2]) end end
	t = plain(t, "{m}" .. NL .. NL, #got > 0 and table.concat(got, NL .. NL) .. NL .. NL or "")
	local af
	if G and step and t:find("{a}", 1, true) then local ok, w = pcall(function() return require(RS:WaitForChild("XianDepth")).afterword(G, step, true) end); if ok and type(w) == "string" and w ~= "" then af = w end end
	do local ok, w = pcall(function() return G and require(RS:WaitForChild("XianThreads")).last(G) end); if ok and type(w) == "string" then af = af and af .. NL .. NL .. w or w end end          -- part 75: what you carried, and who came along
	t = plain(t, "{a}" .. NL .. NL, af and af .. NL .. NL or "")
	return (t:gsub("^%s+", ""):gsub("%s+$", ""))
end
function M.install(STEPS)
	local n = 0
	for id, e in pairs(M.END) do
		local s = STEPS[id]
		if s then
			s.logText = M.text(nil, id, s); s.novel = true; s.lastChapter = true
			s.regen = function(G) s.logText = M.text(G, id, s) .. (s.tail and (NL .. NL .. s.tail) or "") end
			if not e.keep and s.choices and #s.choices >= 2 then
				for i, k in ipairs({ e.x, e.y }) do
					local c = s.choices[i]
					if k and c then
						c.title = k[1]; c.desc = ""; c.rulesDesc = true; c.told = true
						c.recap = k[2] .. (e.wake and c.leadsTo ~= "__return" and (NL .. NL .. e.wake) or "")
					end
				end
			end
			n += 1
		end
	end
	for key, d in pairs(M.DECIDE or {}) do          -- part 71: the deciding night of a mixed-blood road offers what you would really do there
		local f = "o_hz_" .. key .. "_"
		local say = { [f .. "uni"] = { d[1], d[2] }, [f .. "pow"] = { d[3], d[4] }, [f .. "let"] = { nil, d[5] },
			[f .. "ruled"] = { nil, "You tell the others in you to be quiet, and they are. So when the trouble comes, there's only the one of you there to meet it." } }
		for _, sid in ipairs({ "reckon", "rise" }) do
			local s = STEPS["hz_" .. key .. "_" .. sid]
			if s then
				local all = { s.wait }; for _, c in ipairs(s.choices or {}) do table.insert(all, c) end
				for _, c in pairs(all) do local w = type(c) == "table" and c.flag and say[c.flag]; if w and not (c.told and not w[1]) then
					if w[1] then c.title = w[1]; c.desc = ""; c.rulesDesc = true end
					c.recap = w[2]; c.told = true
				end end
			end
		end
	end
	M.count = n
	return n
end
return M
