-- part 77: the weapon, breathing and element chapters (XianRoot), and the choices that are fights (XianDuel): lune run test/root_check.luau [list]
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. [==[
return { S = STEPS, X = X, req = function(n) return env.require(inst(n)) end } ]==]
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local W = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local S, R, D = W.S, W.req("XianRoot"), W.req("XianDuel")
local bad = 0; local function no(m) bad += 1; print("FAIL " .. m) end
local BAN = { "wine", "beer", "drunk", "gambl", "wager", "bets", "execut", "hanged", "tobacco", "not just", "peak martial" }
local seen, words, n = {}, 0, 0
local function chk(w, t)
	words += select(2, t:gsub("%S+", ""))
	if #t > 60 and seen[t] and not w:find("_wolf") and not w:find("_kin") and not w:find("^elm_%a+_%a+ /") then no(w .. " said twice: " .. t:sub(1, 50)) end; seen[t] = true
	if t:find("[\128-\255]") then no(w .. " not ascii") end
	if select(2, t:gsub('"', "")) % 2 ~= 0 then no(w .. " odd quotes: " .. t:sub(1, 60)) end
	if t:find("%*") or t:find("  ") then no(w .. " stars or double space") end
	for _, b in BAN do if t:lower():find("%f[%a]" .. b) then no(w .. " says " .. b) end end
end
for id, s in S do if s.root then n += 1
	chk(id, s.logText); if not s.route and #s.choices < 2 then no(id .. " has " .. #s.choices .. " choices") end
	for _, c in s.choices do chk(id .. " / " .. c.title, c.recap); chk(id .. " card", c.desc); if c.leadsTo ~= "__return" and not S[c.leadsTo] then no(id .. " leads nowhere: " .. tostring(c.leadsTo)) end end
	if id:match("^arm_") then local w = {}; for _, c in s.choices do w[c.root.arm] = true end; for k in R.WEAPONS do if not w[k] then no(id .. " has no " .. k) end end end
end end
-- walk: every origin, then a road; what comes, and when
local function road(path, start, more, pick, hops)
	local G = { path = path, karma = 0, flags = { storyStep = start }, storyFlow = { visited = {} } }; for k, v in more or {} do G.flags[k] = v end
	local out, at, seenR = {}, start, {}
	local l = { S[start] and S[start].choices[1].leadsTo }
	local i, from = 0, start
	math.randomseed(#start * 7 + pick)
	while i < hops do
		i += 1
		local c = S[from].choices or {}; local to = #c > 0 and c[(i * pick) % #c + 1].leadsTo or nil
		local asked = to
		if to == nil or to == "__return" or not S[to] or S[to].ending then asked, to = "__return", "eastern_road_day1" end
		for _ = 1, 3 do if S[to] and S[to].route then local ok, x = pcall(S[to].route, G); if ok and x and S[x] then to = x else break end end end
		if not S[to] then to = "eastern_road_day1" end
		local r = R.due(G, asked, to, S, from)
		local guard = 0
		while r do
			guard += 1; if guard > 5 then no(start .. " loops at " .. r) break end
			if not S[r] then no("no " .. r) break end
			if seenR[r] then no(start .. ": twice " .. r) end; seenR[r] = true
			R.enter(G, r); G.flags.storyStep = r
			local s = S[r]; if s.route then r = s.route(G); s = S[r] end
			table.insert(out, i .. ":" .. r)
			local x = s.choices[(i * 3 + pick) % #s.choices + 1]; if x.root then R.take(G, x.root) end
			r = x.leadsTo ~= "__return" and x.leadsTo or nil
			if r and S[r].route then R.enter(G, r); r = S[r].route(G); table.insert(out, r); r = nil end
			if not r then local b = R.on(G, s, S[to]); if b and b:find("{", 1, true) then no("unfilled " .. b) end end
		end
		G.flags.storyStep = to; from = to; if path == "beast" and not to:match("^bt_") and not to:match("^[dptf][rhgo]_") and not to:match("^op_") and not to:match("^fd_") and not to:match("^way_") then G.flags.btShape = G.flags.btShape or to end; G.flags.lifeN = (G.flags.lifeN or 0) + 1
	end
	if not G.flags.weapon then no(start .. " never got a weapon") end
	if not G.flags.cult then no(start .. " never learned") end
	print(start, pick, G.flags.weapon, G.flags.cult, G.flags.sect or "-", G.flags.elementKnown and G.flags.element or "?", table.concat(out, " "))
	return G
end
for _, o in { { "human", "hm_wake" }, { "demon", "dm_wake" }, { "beast", "bt_wake" }, { "beast", "dr_wake", { kin = "dr" } }, { "beast", "ph_wake", { kin = "ph" } }, { "beast", "tg_wake", { kin = "tg" } }, { "beast", "fo_wake", { kin = "fo" } }, { "hybrid", "hy_wake" }, { "none", "nn_wake", { noPath = true } }, { "array", "ar_wake" }, { "weaver", "wv_wake" }, { "human", "hm_wake", { hard = true } } } do
	if not S[o[2]] then no("no " .. o[2]) else for p = 1, 4 do road(o[1], o[2], o[3], p, 60) end end
end
local h = 0; for id in S do if id:match("^hz_.*_wake$") and h < 4 then h += 1; road("hybrid", id, nil, h, 60) end end
do local G = road("human", "eastern_road_day1", { lifeN = 40 }, 1, 60); if G.flags.cult ~= "before" then no("an old life forgot how to breathe") end end
local cnt = {}; for i = 1, 7000 do local e = R.roll(1000003 * i + 17); cnt[e] = (cnt[e] or 0) + 1 end; for _, e in R.ELEMENTS do if (cnt[e] or 0) < 700 then no("few " .. e) end end
print("elements", (function() local o = {}; for _, e in R.ELEMENTS do table.insert(o, e .. " " .. (cnt[e] or 0)) end return table.concat(o, ", ") end)())
-- the fights
local f, un, names, hands = 0, 0, {}, {}
for id, s in S do for _, c in s.choices or {} do if type(c.fight) == "table" then
	if c.noDuel then un += 1 else f += 1; local nm = D.foe(c, s); if #nm < 2 or #nm > 60 or nm:find("^%l") or nm:find("^With ") or nm:find("^To ") or nm:find("^Every ") or nm:find("^On ") then no("odd foe " .. nm .. " in " .. id) end; names[nm] = (names[nm] or 0) + 1; local hd = D.hand(nm); hands[hd] = (hands[hd] or 0) + 1
		if not id:match("^dp_") and require("@lune/process").args[1] == "list" then print("  F", id, "|", c.title, "|", nm, "|", hd) end end
end end end
print("fights", f, "not somebody", un, hands.fists, hands.jian, hands.staff, hands.daggers, "unnamed", names["The one in front"])
for _, r in { "lose", "left" } do for i = 1, 9 do local G = { flags = {} }; G.flags.duelSaid = i; local t = D.told(G, r, { title = "x" }, { id = "y" }, i % 2 == 0 and "The Sect Heir" or "A deserter"); chk("duel " .. r .. i .. "_wolf", t.text); if t.text:find("[%.!%?] %l") or t.text:find("^%l") then no("small letter: " .. t.text) end end end
-- a Will choice gives what the choice it stands for gives, and fights whom it fights
do
	local Will = W.req("XianWill"); local rooted, fought, wn = 0, 0, 0
	for _, will in { 0, 12, 40, 90 } do for id, s in S do
		if (s.root and not s.route) or (function() for _, c in s.choices or {} do if type(c.fight) == "table" and not c.noDuel and not id:match("^dp_") then return true end end return false end)() then
			local G = { path = "human", karma = 0, flags = { storyStep = id, lifeN = 20, will = will, weapon = "jian", cult = "sect" }, counters = {}, body = {}, storyFlow = { visited = {}, revealed = {}, choices = {} } }
			pcall(function() Will.set(G, will) end)
			local ok, L = pcall(Will.choices, G, s)
			if not ok then no("will " .. id .. ": " .. tostring(L)) else for _, w in L do if w.wlKind ~= "line" and w.wlKind ~= "own" then
				wn += 1; local o = w.of
				if s.root then if not o then no(id .. ": a Will choice stands for nothing: " .. w.title) elseif id:match("^arm_") and not (o.root and o.root.arm) then no(id .. ": no weapon from " .. w.title) else rooted += 1 end end
				if o and type(o.fight) == "table" and not o.noDuel then if D.want(G, w, s) and D.foe(w, s) == D.foe(o, s) then fought += 1 else no(id .. ": not fought: " .. w.title) end end
			end end end
		end
	end end
	print("will choices", wn, "on new chapters", rooted, "fights", fought); if rooted < 40 then no("few Will choices seen on the new chapters") end
end
print("chapters", n, "words", words, bad == 0 and "root PASS" or "root FAIL " .. bad)
