-- XianPast (v28 part 76): the life you had before this one, and who remembers it.
--   * Reincarnation: the world is a wheel, and it has come round. Xian remembers everything. The people don't, but they lock the door, or leave it open, and can't say why.
--   * Nirvana: the fire took you off the wheel. Xian remembers. Nothing else has ever heard of you.
--   * What you were like decides what you meet: friend, known, hate, or fear (you ended the world once).
--   * End the world, and it is afraid of you: in HARD it will offer to stop hating you. Mend it well enough, and it will offer that too.
-- Saved in G.flags.lives = { n, wrecks, log = { the last five lives }, said = { key = 1 }, seen = { key = 1 } }. It goes with you through both.
local RS = game:GetService("ReplicatedStorage")
local M = {}
for _, n in ipairs({ "XianPastT", "XianPastR" }) do for k, v in pairs(require(RS:WaitForChild(n))) do M[k] = v end end
local NL = "\n\n"
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
local function count(t) local n = 0; for _ in pairs(type(t) == "table" and t or {}) do n += 1 end return n end
local function rank(k) return require(RS:WaitForChild("XianCore")).align(k).rank end
function M.lives(G)
	local f = F(G); local L = type(f.lives) == "table" and f.lives or {}
	L.n = tonumber(L.n) or 0; L.wrecks = tonumber(L.wrecks) or 0
	for _, k in ipairs({ "log", "said", "seen" }) do L[k] = type(L[k]) == "table" and L[k] or {} end
	f.lives = L; return L
end
function M.last(G) local l = type(F(G).lives) == "table" and F(G).lives.log; return type(l) == "table" and l[#l] or nil end

-- ═════════════════════════════════════ how a life is remembered
M.PRIO = { "a33_end_wreck", "a33_end_tend", "a33_end_ascend", "a33_end_layd", "a33_end_seek", "rb_wreck", "mf_gh_end", "mf_gr_end", "mf_ga_end", "mf_gs_end", "mf_ws_end", "mf_wl_end", "mf_wn_end", "mf_wi_end", "mf_lj_end", "mf_lo_end", "mf_ll_end", "mf_ls_end", "mf_sw_end", "mf_sh_end", "mf_st_end", "mf_sl_end", "mf_tc_end", "mf_ts_end", "mf_tl_end", "mf_tr_end", "mf_eb_end", "mf_ec_end", "mf_ed_end", "mf_ee_end", "mf_kb_end", "mf_kc_end", "mf_kd_end", "mf_ke_end", "mf_nb_end", "mf_nc_end", "mf_nd_end", "mf_ne_end", "mf_ib_end", "mf_ic_end", "mf_id_end", "mf_ie_end", "mf_yb_end", "mf_yc_end", "mf_yd_end", "mf_ye_end", "mn_wt_strong", "mn_wt_home", "mn_wt_why", "mn_wt_count", "mn_wt_none", "mf_rb_end", "mf_rc_end", "mf_rd_end", "mf_re_end" }
M.WEIGHT = { mf_rb_end = 3, mf_rc_end = 5, mf_rd_end = 4, mf_re_end = -2, mn_wt_strong = 4, mn_wt_home = 3, mn_wt_why = 4, mn_wt_count = 4, mn_wt_none = 5, mf_yb_end = 3, mf_yc_end = 2, mf_yd_end = 4, mf_ye_end = -3, mf_ib_end = 4, mf_ic_end = 2, mf_id_end = 3, mf_ie_end = -5, mf_nb_end = 2, mf_nc_end = 5, mf_nd_end = -1, mf_ne_end = 1, mf_kb_end = 4, mf_kc_end = 4, mf_kd_end = -3, mf_ke_end = 2, mf_eb_end = 3, mf_ec_end = 1, mf_ed_end = -4, mf_ee_end = 3, mf_tc_end = -2, mf_ts_end = 3, mf_tl_end = 1, mf_tr_end = 3, mf_sw_end = 3, mf_sh_end = 3, mf_st_end = 3, mf_sl_end = -3, mf_lj_end = 3, mf_lo_end = -3, mf_ll_end = 3, mf_ls_end = 3, mf_ws_end = 3, mf_wl_end = 2, mf_wn_end = -4, mf_wi_end = 3, mf_gh_end = 3, mf_gr_end = -4, mf_ga_end = 2, mf_gs_end = 2, a33_end_tend = 3, a33_end_layd = 1, a33_end_ascend = -1, dm_end_sovereign = -3, dm_end_idol = -1, dm_end_lanterns = 2, wv_end_spider = -2, wv_end_mended = 2, bt_end_truce = 2, dr_end_river = 2, dr_end_price = -2, ph_end_kiln = 2, ph_end_brown = 2, tg_end_open = 2, tg_end_banner = -3, fo_end_one = 2, fo_end_nine = -2, bt_end_feral = -1, hm_end_people = 2, hm_end_master = -1, ar_end_city = 1, wl_crown_end = 1, wl_famine_end = 2 }
function M.ending(G)
	local v = G.storyFlow and G.storyFlow.visited or {}
	for _, id in ipairs(M.PRIO) do if v[id] then return id end end
	local ok, E = pcall(function() return require(RS:WaitForChild("XianEnds")).END end); local got = {}
	if ok then for id in pairs(E) do if v[id] then table.insert(got, id) end end end
	table.sort(got); return got[1]
end
function M.toneOf(G, id)
	local f, d = F(G), type(G.deeds) == "table" and G.deeds or {}
	local s = rank(G.karma) - math.min(3, count(f.voiceKilled)) + (M.WEIGHT[id or ""] or (id or ""):match("_uni$") and 2 or (id or ""):match("_pow$") and -2 or 0)
	if f.wc_ruin_more then s -= 3 end
	local m, r = (tonumber(d.mercy) or 0) + (tonumber(d.bond) or 0), (tonumber(d.ruthless) or 0) + (tonumber(d.dominion) or 0)
	if m >= 12 and m > r * 2 then s += 1 elseif r >= 12 and r > m * 2 then s -= 1 end
	if f.wrecked and s < 4 then return "fear" end          -- it takes a great deal to be forgiven for that, and it can be done
	return s >= 3 and "friend" or s <= -3 and "hate" or "known"
end
-- XianLives.begin calls this before anything is wiped. "keep" is what the next life starts with
function M.close(G, keep)
	local old = F(G); local L = M.lives(G); local v = G.storyFlow and G.storyFlow.visited or {}
	local id = M.ending(G); local d = {}
	if type(old.voiceKilled) == "table" then for n in pairs(old.voiceKilled) do if type(n) == "string" and #n < 40 then table.insert(d, n) end end; table.sort(d) end
	local e = { p = G.path or "none", hy = G.hybridPath, e = id, t = M.toneOf(G, id), d = d[1], dn = #d, r = require(script.Parent:WaitForChild("XianCore")).storyRealm(G), hard = old.hard and true or nil, how = "reborn",
		far = v.a33_exit and 4 or (v.epilogue or v.ninth_thread_activation or v.the_world_rebuilt) and 3 or v.crossroads and 2 or 1, m = tonumber(type(G.deeds) == "table" and G.deeds.mercy) or 0 }
	L.n += 1; table.insert(L.log, e); while #L.log > 5 do table.remove(L.log, 1) end
	keep.lives = L; keep.hard = old.hard and true or nil; keep.pro_asked_hard = old.hard and old.pro_asked_hard or nil          -- a grudge doesn't end because you did
	keep.storyStep = M.start(L, e)
	return e
end
function M.burn(G) local L = M.lives(G); local e = L.log[#L.log]; if e then e.how = "nirvana"; F(G).storyStep = M.start(L, e) end end          -- XianSystems.doNirvana, afterwards
function M.start(L, e)
	local kind = e.how == "nirvana" and "nv" or e.t
	if kind == "nv" then
		if not L.seen["nv_" .. e.t] then return "rb_nv_" .. e.t end
		for i = 1, 2 do if not L.seen["nv_more" .. i] then return "rb_nv_more" .. i end end
		return "rb_nv_more2"
	end
	for i = 1, 3 do if not L.seen[kind .. i] then return "rb_" .. kind .. i end end
	return "rb_" .. kind .. 3
end
function M.tone(G) local e = M.last(G); if F(G).wrecked then return "fear" end; return e and (e.how == "nirvana" and "nv" or e.t) or nil end
function M.docile(G) local e = M.last(G); return F(G).wrecked and true or e and e.t == "fear" or false end
-- may the world be asked to stop? It has to be afraid of you, or to owe you something
function M.offer(G) return F(G).hard == true and (M.docile(G) or (M.last(G) or {}).t == "friend") end

-- ═════════════════════════════════════ what Xian says about it
function M.memory(G)
	local e, L = M.last(G), M.lives(G); if not e then return "" end
	local out = {}
	local function say(key, tab) if #out < 3 and (L.said[key] == nil or L.said[key] == L.n) and M.MEM[key] then L.said[key] = L.n; local s = M.MEM[key]; if tab then s = s:gsub("{(%a)}", tab) end; table.insert(out, s) return true end end
	local id = tostring(e.e or "")
	local k = e.t == "fear" and "wreck" or M.MEM[id] and id or id:match("_(pow)$") or id:match("_(uni)$") or id:match("^(%a%a)_") or "far" .. math.min(3, tonumber(e.far) or 1)
	say(M.MEM[k] and k or "far" .. math.min(3, tonumber(e.far) or 1))
	if (tonumber(e.dn) or 0) > 0 and e.d and e.t ~= "fear" then say((e.dn == 1) and "dead1" or "dead2", { d = tostring(e.d), D = tostring(e.d):gsub("^%l", string.upper), n = tostring(e.dn - 1) })
	elseif (tonumber(e.m) or 0) >= 12 and e.t ~= "hate" and e.t ~= "fear" then say("mercy") end
	if e.how ~= "nirvana" and G.path and G.path ~= "none" then say(G.path == e.p and "same" or "path") end
	if F(G).hard and not M.offer(G) then say("hard") end
	return table.concat(out, NL)
end

-- ═════════════════════════════════════ the works
M.EVERY = 9
local function told(t, r, to, k, more) local x = { title = t, desc = r, recap = r, rulesDesc = true, told = true, leadsTo = to, karma = k or 0 }; for a, b in pairs(more or {}) do x[a] = b end return x end
local function page(STEPS, id, title, loc, text, ch, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = ch, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, novel = true }
	for a, b in pairs(more or {}) do s[a] = b end
	STEPS[id] = s; return s
end
local function dark(G) return (tonumber(G.karma) or 0) <= -60 end
function M.lift(G) local f = F(G); f.hard = nil; f.pro_asked_hard = nil; f.rb_forgiven = true end
function M.install(STEPS)
	local n = 0
	for key, w in pairs(M.WHITE) do
		local ch = {}
		for i, x in ipairs(w[3]) do ch[i] = told(x[1], x[2], "enter_world", x[3], { flag = "rb_" .. key .. "_" .. i }) end
		if not key:match("^nv") then table.insert(ch, told("\"How does it work? Coming back?\"", "\"Badly,\" says Xian. \"I will show you.\"", "rb_wheel", 0, { hidden = true, gate = function(G) return not M.lives(G).seen.wheel end })) end
		if key:match("fear") or key:match("friend") then table.insert(ch, told("Ask if the world's still angry with you", "\"Ah,\" says Xian. \"I think that it would like to tell you that itself.\"", "rb_yield_w", 0, { hidden = true, gate = M.offer })) end
		page(STEPS, "rb_" .. key, w[1], "void", w[2]:gsub("{m}\n\n", ""), ch, { opening = true, white = key }); n += 1
	end
	page(STEPS, "rb_wheel", "A Drawing of a Circle", "void", M.WHEEL, {
		told("\"So I could put it right.\"", "\"You could put something right,\" says Xian. \"I should start with something small.\"", "enter_world", 3), told("\"Has anybody ever got off?\"", "\"There is a fire,\" says Xian. \"I do not recommend it. I only sweep up.\"", "enter_world", 0) }, { opening = true, white = "wheel" })
	page(STEPS, "rb_yield_w", "It Would Like to Say Something", "void", (M.YIELD.white:gsub("{why}\n\n", "")), {
		told("Hold still, and let it", "HARD MODE ends here. You hold out your hand.", "rb_lifted_w", 5), told("\"No. Leave it. I'm used to it.\"", "The moss draws back. It doesn't seem to know what to do. It's got to go on hating you, now, and it's got to do it while it's scared stiff.", "enter_world", 0) }, { opening = true, white = "yield" })
	page(STEPS, "rb_lifted_w", "Only Your Hand", "void", M.LIFTED, { told("\"Thank you.\"", "It doesn't know where to look. It goes out through the floor, the way you'll be going.", "enter_world", 3), told("Show Xian", "Xian looks at both sides of it. \"That is very clean,\" it says.", "enter_world", 0) }, { opening = true, route = function(G) M.lift(G) return nil end })
	for tone, list in pairs(M.ROAD) do for _, r in ipairs(list) do
		local id, ch = "rb_" .. tone .. "_" .. r[1], {}
		for i, x in ipairs(r[4]) do ch[i] = told(x[1], x[2], "rd_go", x[3], { flag = id .. "_" .. i }) end
		if tone == "fear" or tone == "friend" then table.insert(ch, told("Look at the name on your hand", "You've had it there so long. You hold it up to the light. And something, somewhere, clears its throat.", "rb_yield_r", 0, { hidden = true, gate = M.offer })) end
		page(STEPS, id, r[2], "roadside_camp", r[3], ch, { way = true, road = true, past = tone }); n += 1
	end end
	page(STEPS, "rb_yield_r", "The Rain Leaves Off", "roadside_camp", (M.YIELD.road:gsub("{why}\n\n", "")), {
		told("Hold out your hand", "HARD MODE ends here. It goes very gently.", "rb_lifted_r", 5), told("Put your hand in your pocket", "It stays where it is for a bit. Then it goes up again, and it rains on you, but you can tell that its heart's not in it.", "rd_go", 0) }, { way = true, road = true, past = "yield" })
	page(STEPS, "rb_lifted_r", "Only Your Hand", "roadside_camp", M.LIFTED, { told("Thank it", "It goes off across the fields, quite fast, raining on nothing in particular.", "rd_go", 3), told("Go and find an innkeeper", "He's got a room. He's got two. He wants to know if you'd like the one with the window.", "rd_go", 0) }, { way = true, road = true, past = "yield", route = function(G) M.lift(G) return nil end })
	-- the end of the world
	local back = { told("Hold out your hands for it", "It looks at them. It looks for a long while. Then it tips the crumb in, and shuts your fingers over it, and holds them shut. \"Breathe on it,\" says Xian. \"No. As if it was somebody's eye.\"", "rb_on", 10), told("\"Do what you like.\"", "\"I would like this,\" says Xian. It turns its back on you to do it, with its shoulders up. You can just see a bit of blue, round the edge.", "rb_on", -5) }
	page(STEPS, "rb_wreck", "Nothing in the Way", "sealed_throne_interior", M.WRECK, { told("Look for something to stand on", "There isn't anything. You stand there anyhow.", "rb_after", 0), told("Shout", "It doesn't come back. It hasn't got anything to come back off.", "rb_after", 0) }, { ending = "Nothing in the Way", lastChapter = true })
	page(STEPS, "a33_end_wreck", "The Last Knot", "ninefold_ferry_docks", M.WRECK33, { told("Drink the soup", "It's very good. It wants salt. There's nobody to pass it.", "rb_after", 0), told("Put the bowl down where somebody'll find it", "You look for a place. You go on looking.", "rb_after", 0) }, { ending = "The Last Knot", lastChapter = true, act = 33 })
	page(STEPS, "rb_after", "Under the Table", "within", M.AFTER, back, { opening = true, route = function(G) local f = F(G); if not f.wrecked then f.wrecked = true; M.lives(G).wrecks += 1 end return nil end })
	page(STEPS, "rb_on", "Four in the Afternoon", "within", "It's four in the afternoon.", {}, { opening = true, route = function(G)
		local v = G.storyFlow and G.storyFlow.visited or {}; local to = v.a33_end_wreck and "a33_exit" or "abyss_signal"
		if F(G).hard and not F(G).rb_asked then F(G).rb_asked = true; F(G).rdTo = to; return "rb_yield_r" end
		return to end })
	local function add(id, ch, at) local s = STEPS[id]; if s and s.choices then for _, c in ipairs(s.choices) do if c.leadsTo == ch.leadsTo then return end end; table.insert(s.choices, at or #s.choices + 1, ch) end end
	local once = function(G) return dark(G) and not F(G).wrecked end
	local why = function() return "A much darker name than yours. Or you've done this already" end
	add("evil_formation_power", told("Move your thumb", "THE WORLD ENDS. You've thought about it for so long that it's hardly like deciding.", "rb_wreck", -60, { major = true, flag = "rb_ended", gate = once, gateWhy = why }))
	add("a33_decision", told("Go down to the water, and undo the last knot", "THE WORLD ENDS. You leave your hat on the chair.", "a33_end_wreck", -60, { major = true, flag = "a33_chose_wreck", lockFlag = "a33_path_wreck", gate = function(G) local f = F(G); return once(G) and not (f.a33_path_tend or f.a33_path_ascend or f.a33_path_layd or f.a33_path_seek) end, gateWhy = why }), 5)
	local w = STEPS.re_first_wake          -- you've been met already, in the White Room: this is a few days on
	if w then w.title, w.branchName, w.logTitle = "Somebody on a Rock", "Somebody on a Rock", "Somebody on a Rock"
		w.logText = "Xian's sitting on a rock by the side of the road, with its chin on its knees. It looks as if it's been there since breakfast.\n\n\"I forgot to ask you something,\" it says. \"I thought of it as soon as you had gone. There was only the hole.\"\n\nYou sit down as well. Your hands still feel like somebody else's gloves.\n\n\"People bring something with them, when they come round,\" says Xian. \"They do not always know that they have. It gets in at the bottom of the bag.\" It nods at you; at about where your bag would be, if it was on the inside. \"What did you bring?\"" end
	M.count = n; return n
end
-- what a page says, once it knows whose life this is
function M.text(G, st, t)
	if st.white then
		if st.white == "yield" then return M.why(G, M.YIELD.white, "w") end
		local L = M.lives(G); L.seen[st.white] = L.seen[st.white] or L.n
		local w = M.WHITE[st.white]; if not w then return nil end
		local m = M.memory(G); return (w[2]:gsub("{m}\n\n", function() return m ~= "" and m .. NL or "" end))
	end
	if st.id == "rb_yield_r" then return M.why(G, M.YIELD.road, "") end
	local e = M.last(G); if not e then return nil end
	if st.id == "enter_world" then return e.how == "nirvana" and M.DOORS.nirvana or M.DOORS.reborn end
	if st.id == "op_fall" then return M.FALLS[e.how == "nirvana" and "nirvana" or e.t] end
	return nil
end
function M.why(G, t, w) local k = M.docile(G) and "fear" or "friend"; return (t:gsub("{why}", function() return M.WHY[w .. k] end)) end
-- a cut in the road: the world has something to say to you
local OFF = { void = true, real_world = true, within = true }
local function plain(s) return s and not (s.opening or s.way or s.ending or s.arcTitle or s.crossroads or s.npc or s.life or s.skipDetour or s.arrival or s.returning or s.wound or s.gateAct or s.isVariantNode or s.badEnding) end
function M.due(G, id, STEPS, fromId, ret)          -- ret: you're on the way back from a side story. Between two acts, and there, is where the road has room
	local tone = M.tone(G); local f = F(G)
	if not tone or f.arcReturn or not (G.storyFlow and G.storyFlow.visited and G.storyFlow.visited.crossroads) then return nil end
	local a, b = STEPS[fromId or ""], STEPS[id]
	if not a or not (ret or plain(a)) or not plain(b) or a == b or OFF[a.location or "void"] or OFF[b.location or "void"] then return nil end
	local Sc = require(RS:WaitForChild("XianScene"))
	if Sc.placeName(a.location) == Sc.placeName(b.location) or Sc.nextDoor(a.location, b.location) then return nil end
	if not require(RS:WaitForChild("XianSense")).calm(b) then return nil end
	local N = tonumber(f.lifeN) or 0
	if N - (tonumber(f.rbAt) or -99) < M.EVERY * ((tonumber(f.rbN) or 0) + 1) then return nil end
	local L = M.lives(G)
	for _, r in ipairs(M.ROAD[tone] or {}) do local key = tone .. "_" .. r[1]
		if not L.seen[key] then L.seen[key] = L.n; f.rbAt = N; f.rbN = (tonumber(f.rbN) or 0) + 1; f.rdTo = id; return "rb_" .. key end end
	return nil
end
function M.on(G, st) local l = M.ON[M.tone(G) or "known"]; return l[(tonumber(F(G).rbN) or 1) % #l + 1] end
-- the world minds its manners: a line for the way, now and then, each of them once in a life
function M.line(G)
	if not M.docile(G) then return nil end
	local f = F(G); f.rbL = (tonumber(f.rbL) or 0) + 1; if f.rbL % 7 ~= 3 then return nil end
	return M.LINES[(f.rbL - 3) / 7 + 1]
end
return M
