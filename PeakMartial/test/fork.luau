-- test/fork.luau (part 95): roads that split for good. Every ending of a fork can be reached, nothing on it leads back to the road it left, the life afterwards works, and what you did comes round again. lune run test/fork.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS, X, env.require(inst('XianThreads'))"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S, X = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
X.STEPS = S
local bad = 0; local function no(w) bad += 1; print("BAD", w) end
local ways = 0
for _, at in { "a21_crossroads", "a21_parley_purpose" } do local hit = false; for _, c in S[at].choices do if c.leadsTo == "mf_gc_1" then hit = true; if c.lockFlag == nil or not c.flag then no(at .. " does not lock") end end end; if hit then ways += 1 else no(at .. " has no way in") end end
local seen, q, ends = { mf_gc_1 = 1 }, { "mf_gc_1" }, {}
local i = 1; while q[i] do local s = S[q[i]]
	if s.ending then ends[q[i]] = seen[q[i]] end
	for _, c in s.choices do local to = c.leadsTo; if not S[to] then no(q[i] .. " > " .. tostring(to)) elseif not to:match("^mf_") then no(q[i] .. " leaves the fork for " .. to) elseif not seen[to] then seen[to] = seen[q[i]] + 1; table.insert(q, to) end
		if not c.flag or #tostring(c.recap) < 20 then no(q[i] .. " a choice with no result") end end
	i += 1 end
local n = 0; for id, d in ends do n += 1; print("ending", id, "after", d - 1, "chapters") end
if n ~= 4 then no("endings " .. n) end
for id in S do if id:match("^mf_") and not seen[id] then no("nobody can get to " .. id) end end
local function G(v, f) return { flags = f or {}, storyFlow = { visited = v or {} }, deeds = {}, karma = 0, path = "none", world = {} } end
for id in ends do local g = G({ crossroads = true, [id] = true }); local d = S.mf_days; local got = {}
	for k = 1, 5 do local r = d.route(g); if r then no("day goes to " .. r) end; g.flags.again = "mf_days"; d.regen(g); if g.flags.again then no("the day is cut short") end; got[k] = d.logText; if #d.logText < 60 then no(id .. " day " .. k) end end
	if not d.life then no("a day can only be spent once") end
	if got[1] == got[2] or got[2] == got[3] or got[3] == got[4] or got[4] ~= got[5] then no(id .. " days repeat") end
	if d.choices[2].gate(g) then no("a finished day is offered") end
	if S.ongoing_cultivation.route(G({ crossroads = true, [id] = true })) ~= "mf_days" then no("the old road is open") end end
if S.ongoing_cultivation.route(G({ crossroads = true })) ~= nil then no("other lives are touched") end
local late = 0
for _, l in { { "mf_gc_3", "a21_kettle_bun" }, { "mf_gc_4", "a21_cult_fight" }, { "a24_ironwood_contact", "a21_chose_turn" }, { "a24_ironwood_contact", "a21_chose_shield" }, { "a24_ironwood_contact", "a21_chose_drown" }, { "a31_council", "a21_chose_turn" }, { "a31_council", "a21_chose_shield" }, { "a31_council", "a21_chose_drown" }, { "a31_council", "a21_kettle_ask" } } do
	local s = S[l[1]]; s.regen(G()); local a = s.logText; s.regen(G(nil, { [l[2]] = true })); local b = s.logText; s.regen(G()); if #b <= #a then no("nothing comes back at " .. l[1] .. " for " .. l[2]) else late += 1 end; if s.logText ~= a then no(l[1] .. " remembers another life") end end
local c4 = S.mf_gc_6.choices[4]; if X.check(G(), c4.req) or not X.check(G(nil, { a21_kettle_ask = true }), c4.req) then no("the stream choice") end
print("ways in " .. ways .. ", chapters " .. #q .. ", endings " .. n .. ", things that come back " .. late .. ", bad " .. bad)
if bad > 0 then require("@lune/process").exit(1) end
