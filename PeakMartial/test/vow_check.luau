-- test/vow_check.luau: breath and vows (part 62). Run from PeakMartial/: lune run test/vow_check.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local bad, will = 0, 0
local function ok(c, w) if not c then bad += 1; print("FAIL " .. w) end end
local now, toasts = 20000 * 86400, 0
local RS = { XianWill = "W", XianFate = "F", XianPanels = "P" }
local mods = { W = { grow = function(_, _, n) will += n end }, F = { isKill = function(c) return tostring(c.title):lower():find("^kill") ~= nil end }, P = { toast = function() toasts += 1 end } }
local env = setmetatable({ game = { GetService = function() return RS end }, require = function(k) return mods[k] end, os = { time = function() return now end }, Color3 = { fromRGB = function() return 0 end }, task = { spawn = function(f) f() end }, warn = function(e) ok(false, e) end }, { __index = getfenv and getfenv() or _G })
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall" } do env[k] = ({ math = math, string = string, table = table, pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, pcall = pcall })[k] end
local V = luau.load(fs.readFile("new/XianVows.luau"), { environment = env, debugName = "vows" })()
local function new(k) local G = { flags = {}, body = { endurance = 1 }, karma = k or 0 }; return G end

-- breath: someone who follows the ring with a human delay, somebody sloppy, and three people who aren't trying
local function sit(delay, wob, help, seed, how)
	local r = seed; local function R() r = (r * 1103515245 + 12345) % 2147483648; return r / 2147483648 end
	local s, hist, held, j = V.B.new(help), {}, false, 0
	while true do
		table.insert(hist, { s.t, math.sin(s.ph) > 0, s.r - s.c })
		if how == "hold" then held = true elseif how == "none" then held = false elseif how == "mash" then if R() < 0.1 then held = not held end
		else
			if R() < 0.02 then j = (R() - 0.5) * wob end
			local want = s.t - delay - j; local h; for i = #hist, 1, -1 do if hist[i][1] <= want then h = hist[i]; break end end
			if h then held = h[2]; if how == "eye" then if h[3] > 0.07 then held = false elseif h[3] < -0.07 then held = true end end end
		end
		if not V.B.step(s, 1 / 60, held, R) then return s.t end
	end
end
local function avg(...) local n, lo, hi = 0, 99, 0; for i = 1, 40 do local a = { ... }; local t = sit(a[1], a[2], a[3], i * 7919, a[4]); n += t; lo, hi = math.min(lo, t), math.max(hi, t) end; return n / 40, lo, hi end
for _, c in { { "good, watching", 0.2, 0.1, 0, "eye", 45, 60.2 }, { "average, watching", 0.35, 0.4, 0, "eye", 22, 60.2 }, { "average, trained", 0.35, 0.4, 0.8, "eye", 25, 60.2 }, { "rhythm only", 0.15, 0.3, 0, "beat", 10, 60.2 }, { "sloppy", 0.7, 1.2, 0, "beat", 3, 45 }, { "always held", 0, 0, 0, "hold", 0, 9.9 }, { "never pressed", 0, 0, 0, "none", 0, 9.9 }, { "mashing", 0, 0, 0, "mash", 0, 24 } } do
	local a, lo, hi = avg(c[2], c[3], c[4], c[5]); print(("%-18s %.1f s (%.1f to %.1f)"):format(c[1], a, lo, hi)); ok(a >= c[6] and a <= c[7], "breath " .. c[1])
end
do local G = new(); will = 0
	V.sat(G, 6); ok(will == 0 and V.sitsLeft(G) == 3, "a short sit costs nothing")
	V.sat(G, 60); V.sat(G, 30); V.sat(G, 11); ok(will == 7 and V.sitsLeft(G) == 0, "three sits " .. will)
	V.sat(G, 60); ok(will == 7, "a fourth is practice"); now += 86400; ok(V.sitsLeft(G) == 3, "new day"); V.sat(G, 60); ok(will == 11 and V.sitsLeft(G) == 2, "counts again") end

-- vows
local plain, S = { title = "Walk on" }, { addLog = function() end }
local breaker = { blood = { title = "Kill him" }, hand = { title = "Fight", fight = { name = "x" } }, hide = { title = "Lie", karma = -3 }, still = { title = "Hold", will = true }, cold = { title = "Help", karma = 4 } }
for _, v in V.LIST do
	ok(#v.kept == 3 and #v.broke == 2, v.id .. " lines")
	local G = new(v.id == "cold" and -50 or 0); will = 0
	ok(V.take(G, v.id) and not V.take(G, "blood"), v.id .. " taken once")
	if v.bad then
		for _ = 1, v.n - 1 do V.onChoice(G, plain, nil, S) end; ok(V.current(G) ~= nil and will == 0, v.id .. " still on"); V.onChoice(G, { goOn = true }, nil, S); ok(V.current(G) ~= nil, "going on isn't a choice"); V.onChoice(G, plain, nil, S); ok(will == 6 and not V.current(G), v.id .. " kept " .. will)
		local H = new(); will = 0; V.take(H, v.id); ok(V.warn(H, breaker[v.id]) ~= nil and V.warn(H, plain) == nil, v.id .. " warns"); V.onChoice(H, breaker[v.id], nil, S); ok(will == -4 and not V.canTake(H), v.id .. " broken")
	elseif v.need then
		for _ = 1, v.need do V.onChoice(G, { title = "a", karma = 2 }, nil, S, true) end; ok(will == 6, v.id .. " done " .. will)
		local H = new(); will = 0; V.take(H, v.id); for _ = 1, v.n do V.onChoice(H, plain, nil, S) end; ok(will == -4, v.id .. " ran out")
	else local _, _, r = V.sat(G, 26); ok(r and will == 8, "breath vow " .. will) end
end
do local H = new(); V.take(H, "blood"); will = 0; V.onChoice(H, { title = "Spar", fight = { name = "x" } }, nil, S); ok(will == 0, "a fight isn't a killing"); V.finish(H, nil, false, true); ok(will == -2, "let go") end
do local G = new(); will = 0; local got = {}          -- ten days, one after another, then a gap
	for d = 1, 10 do local o = V.offers(G); ok(#o == 3, "three offers"); for _, x in o do ok(x.id ~= G.flags.steady.prev and x.id ~= "cold", "offer " .. x.id); got[x.id] = true end; V.take(G, "blood"); G.flags.steady.vow = "blood"; for _ = 1, 12 do V.onChoice(G, plain, nil, S) end; now += 86400 end
	ok(will == 6 + 7 + 8 + 9 + 10 * 6, "streak " .. will); now += 3 * 86400; will = 0; V.take(G, "blood"); for _ = 1, 12 do V.onChoice(G, plain, nil, S) end; ok(will == 6, "a gap starts again"); local n = 0; for _ in got do n += 1 end; ok(n >= 6, "all offered " .. n) end
do local seen = {}; for _, v in V.LIST do for _, t in { v.kept, v.broke } do for _, l in t do ok(not seen[l], "twice: " .. l); seen[l] = true end end end; for _, t in V.ENDS do for _, l in t do ok(not seen[l], "twice"); seen[l] = true end end end
print(bad == 0 and "vow_check: PASS" or "vow_check: " .. bad .. " FAIL")
