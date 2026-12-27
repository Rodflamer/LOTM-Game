-- test/wants.luau (part 107): what do you want? Every answer has its own river, its own chair and its own ending; what is paid shuts a door; a life that was never asked goes straight on. lune run test/wants.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS, X, env.require(inst('XianThreads'))"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S, X = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
X.STEPS = S
local bad, n = 0, 0; local function ok(c, w) n += 1; if not c then bad += 1; print("BAD", w) end end
local function G(f) f = f or {}; f.elementKnown = f.element ~= nil; return { flags = f, storyFlow = { visited = {} }, deeds = {}, karma = 0, path = "none", world = {} } end
local function way(id, to) for _, c in S[id].choices do if c.leadsTo == to and not c.will then return c end end end
local function open(g, c) return X.gateOk(g, c) and (X.check(g, c.req)) == true end
local W = { "strong", "home", "why", "count", "none" }
local EARN = { strong = { cult = "sect" }, home = { element = "wind" }, why = { element = "fire" }, count = { element = "wood" }, none = { weapon = "fists" } }
local WRONG = { strong = { cult = "ditch" }, home = { element = "earth" }, why = { element = "water" }, count = { element = "fire" }, none = { weapon = "jian" } }
local SHUT = { strong = { "a25_descend", "a25_carry_grief" }, home = { "a33_decision", "a33_end_tend" }, why = { "a25_descend", "a25_shan_transcribe" }, count = { "a33_decision", "a33_end_ascend" }, none = { "a32_seam", "a32_search" } }
local function with(t, ...) local f = table.clone(t); for _, k in { ... } do f[k] = true end; return f end
local came = 0; for id, s in S do if id:match("^road_camp1") then for _, c in s.choices or {} do ok(c.leadsTo ~= "road_town_arrive", id .. " goes round the question"); if c.leadsTo == "mn_wt_1" then came += 1 end end end end; ok(came >= 3, "nobody is asked")
ok(way("a16_exit", "mn_wt_2") and not way("a16_exit", "mn_a16_1"), "the river"); ok(way("a29_exit", "mn_wt_3") and not way("a29_exit", "a30_entry"), "the hall")
ok(S.mn_wt_2.route(G()) == "mn_a16_1" and S.mn_wt_3.route(G()) == "a30_entry", "an old save is stopped")
for i, w in W do
	local L = ("abcde"):sub(i, i); local me = "want_" .. w
	ok(S.mn_wt_1.choices[i].fx.flag == me, "answer " .. w)
	ok(S.mn_wt_2.route(G({ [me] = true })) == "mn_wt_2" .. L and S.mn_wt_3.route(G({ [me] = true })) == "mn_wt_3" .. L, "route " .. w)
	local r = S["mn_wt_2" .. L].choices
	for k, f in { "wt_paid", "wt_kept", "wt_let", "wt_earned" } do ok(r[k].fx.flag == f and r[k].leadsTo == "mn_a16_1", w .. " river " .. f) end
	ok(open(G(table.clone(EARN[w])), r[4]) and not open(G(table.clone(WRONG[w])), r[4]) and not open(G(), r[4]), w .. " cultivation"); ok(type(r[4].gateWhy(G())) == "string", w .. " reason")
	local h = S["mn_wt_3" .. L].choices
	for k, f in { "wt_carry", "wt_done", "wt_own" } do ok(h[k].fx.flag == f and h[k].leadsTo == "a30_entry", w .. " hall " .. f) end
	ok(open(G({ wt_earned = true }), h[3]) and not open(G(), h[3]), w .. " own")
	local e = way("a33_decision", "mn_wt_" .. w); ok(e and e.hidden and e.major, w .. " way out")
	if e then ok(open(G({ [me] = true, wt_carry = true }), e) and open(G({ [me] = true, wt_own = true }), e), w .. " is shut to its own"); ok(not open(G({ [me] = true, wt_done = true }), e) and not open(G(), e), w .. " is open to anyone")
		for _, o in W do if o ~= w then ok(not open(G({ ["want_" .. o] = true, wt_carry = true }), e), w .. " open to " .. o) end end end
	ok(S["mn_wt_" .. w].ending and S["mn_wt_" .. w].choices[1].leadsTo == "mf_days", w .. " ending")
	local d = way(SHUT[w][1], SHUT[w][2]); ok(d, w .. " door"); if d then ok(not open(G({ [me] = true, wt_paid = true }), d), w .. " door not shut"); ok(open(G({ [me] = true, wt_kept = true }), d) and open(G({ wt_paid = true }), d), w .. " door shut to others"); ok(#d.gateWhy(G({ [me] = true, wt_paid = true })) > 20, w .. " door reason") end
	for _, l in { { "road_town_arrive", me }, { "a22_exit", me, "wt_paid" }, { "a22_exit", me, "wt_earned" } } do local s = S[l[1]]; s.regen(G()); local a = #s.logText; s.regen(G(with({}, l[2], l[3]))); ok(#s.logText > a + 60, "nothing comes back at " .. l[1] .. " " .. w); if l[3] then s.regen(G({ [me] = true })); ok(#s.logText == a, l[1] .. " half " .. w) end; s.regen(G()) end
	local seen = {}; local g = G(); g.storyFlow.visited["mn_wt_" .. w] = true; for k = 1, 3 do S.mf_days.route(g); S.mf_days.regen(g); ok(not seen[S.mf_days.logText], w .. " day " .. k); seen[S.mf_days.logText] = true end
end
for _, f in { "wt_done", "wt_carry", "wt_own" } do local s = S.a33_decision; s.regen(G()); local a = #s.logText; s.regen(G({ [f] = true })); ok(#s.logText > a, "the high room " .. f) end
for id in S do if id:match("^mn_wt_") and not S[id].ending then ok(X.midAct(id), "something can cut in at " .. id) end end
print("wants checked " .. n .. ", bad " .. bad); if bad > 0 then require("@lune/process").exit(1) end
