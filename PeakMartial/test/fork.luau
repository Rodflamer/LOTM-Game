-- test/fork.luau (part 95): roads that split for good. Every ending of a fork can be reached, nothing on it leads back to the road it left, the life afterwards works, and what you did comes round again. lune run test/fork.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS, X, env.require(inst('XianThreads'))"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S, X = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
X.STEPS = S
local bad = 0; local function no(w) bad += 1; print("BAD", w) end
local ways, tall, n, ends, seen = 0, 0, 0, {}, {}
local ROADS = { { at = { "a21_crossroads", "a21_parley_purpose" }, first = "mf_gc_1", ends = 4 }, { at = { "a21_crossroads", "a21_parley_dawei" }, first = "mf_wa_1", ends = 4 }, { at = { "a21_crossroads", "a21_parley_dawei" }, first = "mf_la_1", ends = 4 }, { at = { "a21_crossroads", "a21_parley_dawei" }, first = "mf_sa_1", ends = 4 }, { at = { "mn_tq_1" }, first = "mf_tb_1", ends = 4, lock = "throne_left" }, { at = { "mn_tq_1" }, first = "mf_ea_1", ends = 4, lock = "throne_left" }, { at = { "mn_tq_1" }, first = "mf_ka_1", ends = 4, lock = "throne_left" }, { at = { "mn_tq_1" }, first = "mf_na_1", ends = 4, lock = "throne_left" }, { at = { "mn_sg_1" }, first = "mf_ia_1", ends = 4, lock = "stone_left" }, { at = { "mn_sg_1" }, first = "mf_ya_1", ends = 4, lock = "stone_left" } }
for _, R in ROADS do
	for _, at in R.at do local hit = false; for _, c in S[at].choices do if c.leadsTo == R.first then hit = true; if c.lockFlag ~= (R.lock or "a21_left") or not c.flag then no(at .. " does not lock") end end end; if hit then ways += 1 else no(at .. " has no way in to " .. R.first) end end
	local mine, q, e = { [R.first] = 1 }, { R.first }, 0
	local i = 1; while q[i] do local s = S[q[i]]
		if s.ending then ends[q[i]] = mine[q[i]]; e += 1; print("ending", q[i], "after", mine[q[i]] - 1, "chapters") end
		if not s.apart and not s.ending and q[i] ~= "mf_days_go" then no(q[i] .. " is not a road of its own") end
		for _, c in s.choices do local to = c.leadsTo; if not S[to] then no(q[i] .. " > " .. tostring(to)) elseif not to:match("^mf_") then no(q[i] .. " leaves the fork for " .. to) elseif not mine[to] then mine[to] = mine[q[i]] + 1; table.insert(q, to) end
			if not c.flag or #tostring(c.recap) < 20 then no(q[i] .. " a choice with no result") end end
		if seen[q[i]] and not q[i]:match("^mf_days") then no("two roads meet at " .. q[i]) end
		if not seen[q[i]] then tall += 1 end; seen[q[i]] = true
		i += 1 end
	if e ~= R.ends then no(R.first .. " endings " .. e) end; n += e
end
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
for _, l in { { "mf_gc_3", "a21_kettle_bun" }, { "mf_gc_4", "a21_cult_fight" }, { "a24_ironwood_contact", "a21_chose_turn" }, { "a24_ironwood_contact", "a21_chose_shield" }, { "a24_ironwood_contact", "a21_chose_drown" }, { "a31_council", "a21_chose_turn" }, { "a31_council", "a21_chose_shield" }, { "a31_council", "a21_chose_drown" }, { "a31_council", "a21_kettle_ask" }, { "mf_wa_1", "a21_cult_fight" }, { "mf_wa_2", "mn_a20_1_3" }, { "mf_wa_4", "mn_a20_2_1" }, { "mf_wa_4", "mn_a20_2_2" }, { "mf_wd_1", "mn_a20_1_1" }, { "mf_la_1", "a21_cult_flee" }, { "mf_la_2", "mn_a20_3_1" }, { "mf_la_3", "mn_a20_2_3" }, { "mf_la_4", "mn_a20_4_1" }, { "mf_la_6", "mn_a20_1_2" }, { "mf_sa_2", "mn_a20_4_2" }, { "mf_sa_3", "mn_a20_3_2" }, { "mf_sa_4", "a21_kettle_ask" }, { "mf_sa_5", "mn_a20_3_3" }, { "mf_sa_6", "mn_a20_4_3" }, { "mn_tq_1", "asked_alternative" }, { "mf_tb_1", "gate_uncertain" }, { "mf_tb_1", "gate_ambitious" }, { "mf_tb_2", "rev_asked_warden_want" }, { "mf_tb_2", "set_full_terms" }, { "mf_tb_3", "rev_asked_last" }, { "mf_tb_4", "rev_asked_prep" }, { "mf_tb_4", "refused_terms" }, { "mf_tb_5", "asked_sit_now" }, { "mf_tb_6", "cross_alliance" }, { "mf_tb_6", "cross_compete" }, { "mf_tb_6", "studied_murals" }, { "mf_ea_1", "gate_honest" }, { "mf_ea_1", "warned_heir" }, { "mf_ea_2", "set_survival_terms" }, { "mf_ea_2", "cross_neutral" }, { "mf_ea_3", "asked_why_failing" }, { "mf_ea_4", "asked_warden_name" }, { "mf_ea_4", "rev_asked_gain" }, { "mf_ea_5", "gate_repair" }, { "mf_ea_5", "examined_warden" }, { "mf_ea_6", "asked_throne_want" }, { "mf_ea_6", "listened_warden" }, { "mf_ea_6", "rev_asked_temporary" }, { "mf_ka_1", "studied_murals" }, { "mf_ka_1", "asked_alternative" }, { "mf_ka_2", "rev_asked_temporary" }, { "mf_ka_2", "asked_warden_name" }, { "mf_ka_3", "cross_alliance" }, { "mf_ka_3", "refused_terms" }, { "mf_ka_4", "rev_asked_last" }, { "mf_ka_5", "gate_repair" }, { "mf_ka_5", "gate_honest" }, { "mf_ka_6", "asked_throne_want" }, { "mf_ka_6", "rev_asked_prep" }, { "mf_ka_6", "cross_compete" }, { "mf_ya_1", "sir_not_ready" }, { "mf_ya_1", "sir_not_unhappy" }, { "mf_ya_2", "rd_asked_riv" }, { "mf_ya_3", "sslr_warden_wanted_help" }, { "mf_ya_4", "slm_noted_missing" }, { "mf_ya_5", "rc_honest_unsure" }, { "mf_ya_6", "rc_told_partial" }, { "mf_yc_1", "sik_thanked_staying" }, { "mf_yd_1", "sdg_declined" }, { "mf_ye_1", "rd_asked_bai" }, { "mn_sg_1", "slm_noted_missing" }, { "mf_ia_1", "so_trained" }, { "mf_ia_1", "son_took_copy" }, { "mf_ia_2", "sslr_warden_wanted_help" }, { "mf_ia_3", "sik_thanked_staying" }, { "mf_ia_4", "slm_noted_expedition" }, { "mf_ia_4", "rd_asked_bai" }, { "mf_ia_5", "sdg_accepted_guide" }, { "mf_ia_6", "rc_told_truth" }, { "mf_ia_6", "sijr_called" }, { "mf_ib_1", "sir_not_ready" }, { "mf_ib_2", "sir_not_unhappy" }, { "mf_id_1", "sijr_understand" }, { "mf_ie_1", "sijr_necessary" }, { "mn_tq_1", "sgq_nothing" }, { "mn_tq_1", "sgq_waved" }, { "mf_na_1", "set_full_terms" }, { "mf_na_1", "gate_uncertain" }, { "mf_na_1", "gate_ambitious" }, { "mf_na_2", "set_survival_terms" }, { "mf_na_3", "asked_sit_now" }, { "mf_na_3", "listened_warden" }, { "mf_na_4", "rev_asked_gain" }, { "mf_na_5", "asked_why_failing" }, { "mf_na_5", "rev_asked_warden_want" }, { "mf_na_6", "rev_asked_council" }, { "mf_na_6", "warned_heir" }, { "mf_nb_1", "mf_n_key" } } do
	local s = S[l[1]]; s.regen(G()); local a = s.logText; s.regen(G(nil, { [l[2]] = true })); local b = s.logText; s.regen(G()); if #b <= #a then no("nothing comes back at " .. l[1] .. " for " .. l[2]) else late += 1 end; if s.logText ~= a then no(l[1] .. " remembers another life") end end
local c4 = S.mf_gc_6.choices[4]; if X.check(G(), c4.req) or not X.check(G(nil, { a21_kettle_ask = true }), c4.req) then no("the stream choice") end
local c5 = S.mf_wa_6.choices[4]; if X.check(G(), c5.req) or not X.check(G(nil, { a21_kettle_bun = true }), c5.req) then no("the bun choice") end
local c6 = S.mf_la_6.choices[5]; if X.check(G(), c6.req) or not X.check(G(nil, { a21_kettle_first = true }), c6.req) then no("the going first choice") end
local c7 = S.mf_sa_6.choices[5]; if X.check(G(), c7.req) or not X.check(G(nil, { a21_cult_flee = true }), c7.req) then no("the pack light choice") end
local c8 = S.mf_tb_6.choices[5]; if X.check(G(), c8.req) or not X.check(G(nil, { mf_t_string = true }), c8.req) then no("the string choice") end
for id, s in S do for _, c in s.choices or {} do if tostring(c.title):find("%*%a") then no("stars on a button in " .. id) end end end          -- buttons are shown as written
do local c = S.mf_ya_6.choices[5]; if X.check(G(), c.req) or not X.check(G(nil, { mf_y_tarn = true }), c.req) then no("Tarn's choice") end end
local c12 = S.mf_ia_6.choices[5]; if X.check(G(), c12.req) or not X.check(G(nil, { mf_i_thursday = true }), c12.req) then no("the Thursday choice") end
local c11 = S.mf_na_6.choices[5]; if X.check(G(), c11.req) or not X.check(G(nil, { mf_n_neighbours = true }), c11.req) then no("the neighbours' choice") end
local c10 = S.mf_ka_6.choices[5]; if X.check(G(), c10.req) or not X.check(G(nil, { mf_k_amos = true }), c10.req) then no("the boy's choice") end
local c9 = S.mf_ea_6.choices[5]; if X.check(G(), c9.req) or not X.check(G(nil, { mf_e_letters = true }), c9.req) then no("the letters choice") end
for _, at in { "throne_deliberation", "throne_paths_open" } do local hit; for _, c in S[at].choices do if c.leadsTo == "mn_tq_1" then hit = c end end; if not hit or hit.lockFlag or hit.major or hit.req then no("the question at " .. at) end end
for _, at in { "a21_crossroads", "mn_tq_1", "mn_sg_1", "stonegate_departure" } do for _, c in S[at].choices do if not S[c.leadsTo] then no(at .. " > " .. tostring(c.leadsTo)) end end end
for _, id in { "throne_deliberation", "throne_paths_open", "mn_tq_1", "mn_sg_1" } do if not X.midAct(id) then no("something can cut in at " .. id) end end
print("ways in " .. ways .. ", chapters " .. tall .. ", endings " .. n .. ", things that come back " .. late .. ", bad " .. bad)
if bad > 0 then require("@lune/process").exit(1) end
