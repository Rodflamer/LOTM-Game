-- XianFlow v15: the whole story as ONE flow. Every chapter hangs from the road it grows out of; arcs leave the main road and come back
-- to it; curves are roads that rejoin. Your road is lit, the rest waits in the dark.
local RS, UIS = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local X, P = require(RS:WaitForChild("XianStoryX")), require(RS:WaitForChild("XianPanels"))
local K = P.kit
local mk, card, text, button, round, line = K.mk, K.card, K.text, K.button, K.round, K.line
local F = {}
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GREEN = C3(110, 230, 150)
local RED = C3(235, 70, 70)          -- v19: crossroads and the fate roads they open
local GOLD, DIM, INK, BG = C3(255, 205, 90), C3(150, 142, 170), C3(232, 226, 242), C3(13, 12, 19)
local PAL = { C3(140, 198, 63), C3(0, 162, 224), C3(241, 90, 36), C3(199, 92, 170), C3(255, 203, 5), C3(0, 146, 69), C3(110, 198, 235), C3(237, 28, 36), C3(142, 106, 66), C3(146, 39, 143), C3(215, 223, 35), C3(247, 147, 30), C3(226, 180, 140), C3(0, 128, 160) }
local DX, DY = 84, 34
-- ───────────────────────────── graph (pure: tested headless)
function F.edges(STEPS, VAR, id)
	local s = STEPS[id]; if not s then return {} end
	local out, seen = {}, {}
	local function add(to, label) if to ~= "rd_go" and type(to) == "string" and STEPS[to] and not seen[to] and to ~= id then seen[to] = true; table.insert(out, { to = to, label = label }) end end
	if s.isVariantNode then
		local ks = {}; for k in pairs(VAR or {}) do table.insert(ks, k) end; table.sort(ks)
		for _, k in ipairs(ks) do for _, v in ipairs(VAR[k]) do add(v.nextStep, v.title) end end
	end
	for _, c in ipairs(s.choices or {}) do if not c.side then add(c.leadsTo, c.title) end end          -- v4: side-story hooks are folded
	for _, i in ipairs(s.instants or {}) do add(i.leadsTo, i.title) end
	for _, cid in ipairs(s.crossOut or {}) do add(cid, "Crossroads") end          -- v19
	if s.crossroads and s.crossAt then add(s.crossAt, "Freeze") end
	add(s.nextStep, nil)
	if s.dayTo then add("fd_" .. (tostring(s.dayTo):match("^(%a+)_") or "") .. "_1", s.title) end          -- v28 part 111: the first day comes between waking and the road you chose
	return out
end
-- v28 part 111: the scenes nobody's choice points at, each hung where it really happens. from: chapter -> the chapters it grows out of
local function bare(s) return s.dayTo or tostring(s.id or ""):match("^op_land") end
local function wanders(s) return (s.way == true or s.road or s.root or s.arrival or s.returning) and not s.arcTitle end          -- it finds you on the road, wherever the road happens to be
function F.slotted(STEPS, id)
	local b = id:match("^(.+)_b[gmd]1$") or id:match("^(.+_way)2$"); if b and STEPS[b] then return b end
	if id:match("^op_land_") and STEPS.op_land then return "op_land" end
	if id:match("^elm_") and id ~= "elm_go" and STEPS.elm_go then return "elm_go" end
end
-- a scene that hands you back to the road
local function handsBack(s) for _, c in ipairs(s.choices or {}) do if c.leadsTo == "__return" and not c.side or c.leadsTo == "rd_go" then return true end end return false end
-- one graph: every arc is hung on the chapter it grows out of (what you did, else where it happens), so nothing floats alone
function F.graph(STEPS, VAR, ARCS, jumps)
	local ids = {}; for id in pairs(STEPS) do table.insert(ids, id) end; table.sort(ids)
	local out = {}; for _, id in ipairs(ids) do out[id] = F.edges(STEPS, VAR, id) end
	local function link(a, b, kind) if a == b or not out[a] or not STEPS[b] then return false end; for _, e in ipairs(out[a]) do if e.to == b then return false end end; table.insert(out[a], { to = b, label = STEPS[b].title, kind = kind }); return true end
	local fed = {}; local function feed() fed = {}; for _, id in ipairs(ids) do for _, e in ipairs(out[id]) do fed[e.to] = true end end end
	for _, j in ipairs(jumps or {}) do if not (STEPS[j[1]] and STEPS[j[1]].stub) then link(j[1], j[2]) end end          -- part 111: the way you really went, whoever wrote it
	feed()
	for _, id in ipairs(ids) do local b = not fed[id] and F.slotted(STEPS, id); if b then link(b, id) end end
	for _, id in ipairs(ids) do local k = id:match("^fd_(%a+)_%d+$"); if k and handsBack(STEPS[id]) then for _, t in ipairs(ids) do local s = STEPS[t]; if s.dayTo and s.dayTo:match("^(%a+)_") == k then link(id, s.dayTo) end end end end
	feed()
	local root = STEPS.pregame and "pregame" or STEPS.enter_world and "enter_world" or ids[1]
	local depth = {}
	local function flood(from, d0)
		if depth[from] then return end
		depth[from] = d0; local q, h = { from }, 1
		while q[h] do for _, e in ipairs(out[q[h]]) do if not depth[e.to] then depth[e.to] = depth[q[h]] + 1; table.insert(q, e.to) end end; h += 1 end
	end
	flood(root, 0)
	local world = STEPS.enter_world and depth.enter_world and "enter_world" or root
	-- part 111: a scene with no way in hangs from a chapter in the same place, as near as can be to its own part of the story. Only what has no place at all hangs from the start
	do
		local at = {}; for _, id in ipairs(ids) do local s = STEPS[id]; if depth[id] and not s.arcTitle and not s.stub and not wanders(s) and id ~= root then local l = s.location or "?"; at[l] = at[l] or {}; table.insert(at[l], id) end end
		local used, before = {}, {}
		for _, id in ipairs(ids) do if depth[id] and not STEPS[id].arcTitle and not wanders(STEPS[id]) then for _, e in ipairs(out[id]) do if not before[e.to] then before[e.to] = id end end end end
		for _, id in ipairs(ids) do local s = STEPS[id]
			if not depth[id] and not s.arcTitle and not fed[id] then
				local best, bs
				for _, e in ipairs(out[id]) do if not best and depth[e.to] and not wanders(STEPS[e.to]) then best = before[e.to] end end          -- an older save knows only where it let you go
				if not best then
				for _, c in ipairs(at[s.location or "?"] or {}) do
					local a, b = tonumber(STEPS[c].act), tonumber(s.act); local sc = (used[c] or 0) * 3 + (a and b and math.abs(a - b) * 10 or 0) + depth[c] * 0.01 + #out[c] * 0.5
					if not bs or sc < bs then best, bs = c, sc end
				end end
				if best then used[best] = (used[best] or 0) + 1; link(best, id); flood(id, depth[best] + 1) end
			end
		end
	end
	local pointed = {}; for _, id in ipairs(ids) do for _, e in ipairs(out[id]) do pointed[e.to] = true end end
	for pass = 1, 2 do for _, id in ipairs(ids) do if not depth[id] and not STEPS[id].arcTitle and (pass == 2 or not pointed[id]) then table.insert(out[world], { to = id, label = STEPS[id].title, kind = "arc" }); flood(id, 2) end end end
	local main = {}; for _, id in ipairs(ids) do if depth[id] and not STEPS[id].arcTitle then table.insert(main, id) end end
	table.sort(main, function(a, b) if depth[a] ~= depth[b] then return depth[a] < depth[b] end return a < b end)
	local byLoc, setter, load = {}, {}, {}
	for _, id in ipairs(main) do local l = STEPS[id].location or "?"; byLoc[l] = byLoc[l] or {}; table.insert(byLoc[l], id) end
	for _, id in ipairs(ids) do
		local s = STEPS[id]
		local function put(f) if type(f) == "string" and not setter[f] then setter[f] = id end end
		for _, c in ipairs(s.choices or {}) do put(c.flag); if type(c.fx) == "table" then put(c.fx.flag) end end
		for _, c in ipairs(s.instants or {}) do put(c.flag); if type(c.fx) == "table" then put(c.fx.flag) end end
		if type(s.fx) == "table" then put(s.fx.flag) end
	end
	local list = table.clone(ARCS or {}); table.sort(list, function(a, b) local x, y = a.req and a.req.realm or 0, b.req and b.req.realm or 0; if x ~= y then return x < y end return a.id < b.id end)
	local anchor, arcOf = {}, {}
	for _, a in ipairs(list) do if STEPS[a.start] then
		arcOf[a.start] = a
		local req = a.req or {}
		local at = (a.at and STEPS[a.at] and a.at) or (req.flag and setter[req.flag])          -- v28 part 33: a saga hangs on the chapter that opens it
		if at and STEPS[at].arcTitle and STEPS[at].arcTitle == a.title then at = nil end
		if not at and (req.reinc or req.nirvana) then at = world end
		if not at then
			local c = byLoc[STEPS[a.start].location or "?"] or main
			local want, best, bs = math.min(1, (req.realm or 0) / 10), nil, nil
			for i, id in ipairs(c) do local sc = (load[id] or 0) * 0.5 + math.abs((i - 1) / math.max(1, #c - 1) - want) * 2 + (#out[id] > 5 and 1 or 0); if not bs or sc < bs then best, bs = id, sc end end
			at = best or world
		end
		anchor[a.start] = at; load[at] = (load[at] or 0) + 1
		table.insert(out[at], { to = a.start, label = a.title, kind = "arc" })
	end end
	-- everything must hang from the root: a ring of arcs that only point at each other is cut open
	local ok = {}
	local function walk(from) local q, h = { from }, 1; ok[from] = true; while q[h] do for _, e in ipairs(out[q[h]]) do if not ok[e.to] then ok[e.to] = true; table.insert(q, e.to) end end; h += 1 end end
	walk(root)
	for _, a in ipairs(list) do if STEPS[a.start] and not ok[a.start] then anchor[a.start] = world; table.insert(out[world], { to = a.start, label = a.title, kind = "arc" }); walk(a.start) end end
	local kin = {}; for _, id in ipairs(ids) do local t = STEPS[id].arcTitle; if t and ok[id] and not STEPS[id].stub and not kin[t] then kin[t] = id end end          -- part 111: beside the rest of its own story, if any of that is on the map
	for _, id in ipairs(ids) do local k = kin[STEPS[id].arcTitle or ""]; if not ok[id] and k then table.insert(out[k], { to = id, label = STEPS[id].title, kind = "arc" }); walk(id) end end
	for _, id in ipairs(ids) do if not ok[id] then table.insert(out[world], { to = id, label = STEPS[id].title, kind = "arc" }); walk(id) end end
	-- an arc gives you back to the road: its endings flow into the chapter that follows the one it grew out of
	local owner = {}
	for _, a in ipairs(list) do
		local q, h = { a.start }, 1
		while q[h] do if not owner[q[h]] and STEPS[q[h]] and STEPS[q[h]].arcTitle then owner[q[h]] = a; for _, e in ipairs(out[q[h]]) do if e.kind ~= "arc" then table.insert(q, e.to) end end end; h += 1 end
	end
	local function backTo(a, n)
		local at = anchor[a.start]; if not at or n > 6 then return nil end
		if owner[at] and owner[at] ~= a then return backTo(owner[at], n + 1) end
		for _, e in ipairs(out[at]) do if e.kind ~= "arc" and not STEPS[e.to].arcTitle then return e.to end end
	end
	for _, id in ipairs(ids) do
		local a = owner[id]
		if a then for _, c in ipairs(STEPS[id].choices or {}) do if c.leadsTo == "__return" then
			local t = backTo(a, 0); if t then table.insert(out[id], { to = t, label = STEPS[t].title, kind = "home" }) end
			break
		end end end
	end
	do          -- part 111: and so does a scene that hands you back: it runs on to the chapter that follows the one it grew out of
		local from = {}; for _, id in ipairs(ids) do for _, e in ipairs(out[id]) do if e.kind ~= "home" and not from[e.to] then from[e.to] = id end end end
		for _, id in ipairs(ids) do local s = STEPS[id]
			if #out[id] == 0 and not s.arcTitle and not s.stub and handsBack(s) then
				local at, n = from[id], 0
				while at and n < 12 and not STEPS[at].arcTitle and (wanders(STEPS[at]) or handsBack(STEPS[at]) or #out[at] < 2) do at = from[at]; n += 1 end
				if at then for _, e in ipairs(out[at]) do local t = STEPS[e.to]; if e.to ~= id and e.kind ~= "arc" and e.kind ~= "home" and not t.arcTitle and not wanders(t) then link(id, e.to, "home") break end end end
			end
		end
	end
	return { out = out, root = root, anchor = anchor, arcOf = arcOf }
end
-- part 111: a story you haven't lived is as long on the map as it is in the telling: 0 to 10 small steps before its diamond
function F.tail(s)
	local n = s and s.folded or 0; if n < 2 then return 0 end
	return math.clamp(math.floor(math.log(n, 2) * 1.4 + 0.5), 1, 10)
end
function F.layout(STEPS, VAR, ARCS, jumps)
	local g = F.graph(STEPS, VAR, ARCS, jumps)
	local out, root = g.out, g.root
	-- order without loops: an edge back to a chapter still open on the way here is a return
	local state, topo, back = {}, {}, {}
	do
		local rev, st = {}, { { root, 1 } }; state[root] = 1
		while #st > 0 do
			local f = st[#st]; local e = out[f[1]][f[2]]; f[2] += 1
			if not e then state[f[1]] = 2; table.insert(rev, f[1]); table.remove(st)
			elseif state[e.to] == 1 then back[f[1] .. ">" .. e.to] = true
			elseif not state[e.to] then state[e.to] = 1; table.insert(st, { e.to, 1 }) end
		end
		for i = #rev, 1, -1 do table.insert(topo, rev[i]) end
	end
	local indeg = {}
	for _, id in ipairs(topo) do for _, e in ipairs(out[id]) do if not back[id .. ">" .. e.to] then indeg[e.to] = (indeg[e.to] or 0) + 1 end end end
	-- chains: one way in, one way on
	local nodes, at, eaten = {}, {}, {}
	for _, id in ipairs(topo) do if not eaten[id] then
		local chain, cur = {}, id
		while true do
			local o = out[cur]
			if #o == 1 and not back[cur .. ">" .. o[1].to] and not o[1].kind and indeg[o[1].to] == 1 and not g.arcOf[o[1].to] then table.insert(chain, cur); cur = o[1].to; eaten[cur] = true else break end
		end
		local n = { id = cur, chain = chain, kids = {}, outs = {}, backs = {}, x = 0, arc = g.arcOf[id], det = STEPS[cur] and STEPS[cur].detour == true, tail = F.tail(STEPS[cur]) }
		for _, c in ipairs(chain) do at[c] = n end
		at[cur] = n; table.insert(nodes, n)
	end end
	for _, n in ipairs(nodes) do for _, e in ipairs(out[n.id]) do local to = at[e.to]; if to and to ~= n then table.insert(back[n.id .. ">" .. e.to] and n.backs or n.outs, { to = to, kind = e.kind }) end end end
	-- columns: one step after the LATEST chapter that leads here, so the story always flows to the right
	local rootN, width = at[root], 0
	rootN.x = DX + #rootN.chain * 18 + 40
	for _, n in ipairs(nodes) do
		width = math.max(width, n.x)
		for _, o in ipairs(n.outs) do          -- v15: x is one step past the LATEST way in; the parent is the main road when there is one, so a detour sits beside it as a fork that rejoins
			local t = o.to; local nx = n.x + DX + (#t.chain + t.tail) * 18
			if nx > t.x then t.x = nx end
			if not t.parent or (t.parent.det and not n.det) or (t.parent.det == n.det and nx > (t.px or 0)) then t.parent = n; t.px = nx end
		end
	end
	for i, n in ipairs(nodes) do n.order = i; if n.parent then table.insert(n.parent.kids, n) end end
	local merges = {}
	for _, n in ipairs(nodes) do
		for _, o in ipairs(n.outs) do if o.to.parent ~= n then table.insert(merges, { a = n, b = o.to, home = o.kind == "home" }) end end
		for _, o in ipairs(n.backs) do table.insert(merges, { a = n, b = o.to, back = true }) end
	end
	local function colour(n, hue) n.hue = hue; for i, k in ipairs(n.kids) do colour(k, #n.kids == 1 and hue or (hue + i * 3) % #PAL + 1) end end
	colour(rootN, 1)
	local function solve(n)          -- rows relative to n; returns the space it takes per column
		local lo, hi, offs, prev = {}, {}, {}, 0
		for i, k in ipairs(n.kids) do
			local kl, kh = solve(k); local off = 0
			if i > 1 then off = prev + 1; for c, v in pairs(kl) do if hi[c] then off = math.max(off, hi[c] - v + 1) end end end
			offs[i] = off; prev = off
			for c, v in pairs(kl) do lo[c] = math.min(lo[c] or 1e9, v + off); hi[c] = math.max(hi[c] or -1e9, kh[c] + off) end
		end
		local mid = #offs > 0 and (offs[1] + offs[#offs]) / 2 or 0
		local L, H = {}, {}
		for c, v in pairs(lo) do L[c] = v - mid; H[c] = hi[c] - mid end
		for i, k in ipairs(n.kids) do k.rel = offs[i] - mid end
		for c = math.floor(((n.parent and n.parent.x or n.x - DX) + 1) / DX), math.ceil(n.x / DX) do L[c] = math.min(L[c] or 0, n.arc and -1 or 0); H[c] = math.max(H[c] or 0, 0) end
		return L, H
	end
	local bot
	local function place()
		local L, H = solve(rootN); local top = 0; bot = 0
		for c, v in pairs(L) do top = math.min(top, v); bot = math.max(bot, H[c]) end
		local function abs(n, y) n.y = y * DY; for _, k in ipairs(n.kids) do abs(k, y + k.rel) end end
		abs(rootN, 1 - top); bot = bot - top + 2
	end
	place()
	-- lean every branch toward the chapters it joins
	for _ = 1, 4 do
		local pull = {}
		for _, m in ipairs(merges) do pull[m.a] = pull[m.a] or {}; table.insert(pull[m.a], m.b.y); pull[m.b] = pull[m.b] or {}; table.insert(pull[m.b], m.a.y) end
		local function sum(n) local s, c = 0, 0; for _, y in ipairs(pull[n] or {}) do s += y; c += 1 end; for _, k in ipairs(n.kids) do local a, b = sum(k); s += a; c += b end; n.want = c > 0 and s / c or n.y; return s, c end
		sum(rootN)
		for _, n in ipairs(nodes) do table.sort(n.kids, function(a, b) if a.want ~= b.want then return a.want < b.want end return a.order < b.order end) end
		place()
	end
	return { nodes = nodes, at = at, merges = merges, anchor = g.anchor, out = out, w = width + 260, h = bot * DY + 60 }
end

-- your road: what you have lived, and one step past it. The whole story: every road, arcs folded to a single node until lived.
function F.view(STEPS, VAR, ARCS, o)
	local S, A = {}, {}
	local function seen(id) return o.seen[id] or id == o.here end
	local arcAt, inArc = {}, {}
	for _, a in ipairs(ARCS or {}) do arcAt[a.start] = a end
	local function fits(a) local r = a.req or {}; if (r.reinc or 0) > (o.reinc or 0) or (r.nirvana or 0) > (o.nirvana or 0) then return false end return a.who == "any" or a.who == o.kind or o.all end
	if o.mode == "road" then
		for id, s in pairs(STEPS) do if seen(id) then S[id] = s end end
		for _, id in ipairs({ "pregame", "enter_world" }) do if STEPS[id] then S[id] = STEPS[id] end end
		if STEPS.pregame and STEPS.enter_world then          -- the way in, whole, so nothing hangs loose
			local par, q, h = { pregame = false }, { "pregame" }, 1
			while q[h] and par.enter_world == nil do for _, e in ipairs(F.edges(STEPS, VAR, q[h])) do if par[e.to] == nil then par[e.to] = q[h]; table.insert(q, e.to) end end; h += 1 end
			local x = "enter_world"; while x and par[x] ~= nil do S[x] = STEPS[x]; x = par[x] end
		end
		local add = {}
		for id in pairs(S) do if id == o.here or not o.calm then for _, e in ipairs(F.edges(STEPS, VAR, id)) do if not S[e.to] and (id == o.here or (STEPS[id].isVariantNode == nil)) then add[e.to] = true end end end end
		if add.op_land then for id in pairs(S) do if tostring(id):match("^op_land_") then add.op_land = nil break end end end          -- part 111: a turning you have already come through isn't a road you left
		for id in pairs(add) do if STEPS[id].dayTo and seen(STEPS[id].dayTo) then add[id] = nil end end
		for id in pairs(add) do S[id] = STEPS[id] end
		for _, a in ipairs(ARCS or {}) do if S[a.start] then table.insert(A, a) end end
		-- a stub has no edges of its own, so the road stops one step past you
		for id in pairs(add) do S[id] = { id = id, title = STEPS[id].title, branchName = STEPS[id].branchName, location = STEPS[id].location, arcTitle = STEPS[id].arcTitle, choices = {}, stub = true } end
		return S, A
	end
	local lived = {}
	for id, s in pairs(STEPS) do if s.arcTitle and seen(id) then lived[s.arcTitle] = true end end
	for id, s in pairs(STEPS) do
		if (not s.arcTitle or lived[s.arcTitle]) and (o.all or not s.origin or (s.origin == o.kind and (not s.hy or s.hy == o.hy)) or seen(id)) then S[id] = s end          -- v20: other lives' beginnings show only under All paths
	end
	local cnt, flg = {}, {}          -- v28 part 33: one pass, and never build a saga chapter's choices just to fold it
	for _, x in pairs(STEPS) do local t = x.arcTitle
		if t then cnt[t] = (cnt[t] or 0) + 1
			for _, c in ipairs(rawget(x, "choices") or {}) do if type(c) == "table" and c.flag then flg[t] = flg[t] or {}; table.insert(flg[t], { flag = c.flag }) end end
		end
	end
	for _, a in ipairs(ARCS or {}) do
		local s = STEPS[a.start]
		if s and (lived[a.title] or fits(a)) then
			table.insert(A, a)
			if not lived[a.title] then
				S[a.start] = { id = a.start, title = a.title, branchName = a.title, location = s.location, arcTitle = a.title, choices = { { leadsTo = "__return", title = "back" } }, instants = flg[a.title] or {}, stub = true, folded = cnt[a.title] or 0 }
			end
		end
	end
	-- part 111: of a story you're in the middle of, you see what you lived and where it can go from there. The rest of it is one branch after the last chapter you lived
	do
		local by = {}; for id, s in pairs(S) do local t = s.arcTitle; if t and lived[t] then by[t] = by[t] or {}; table.insert(by[t], id) end end
		local when = {}; for i, j in ipairs(o.jumps or {}) do when[j[1]] = i; when[j[2]] = i end
		for t, l in pairs(by) do table.sort(l)
			local ok, q, h, last = {}, {}, 1, nil
			for _, id in ipairs(l) do if seen(id) then ok[id] = true; table.insert(q, id); if not last or (when[id] or 0) >= (when[last] or 0) then last = id end end end
			while q[h] do for _, e in ipairs(F.edges(STEPS, VAR, q[h])) do if not ok[e.to] and STEPS[e.to].arcTitle == t then ok[e.to] = true; table.insert(q, e.to) end end; h += 1 end
			local n = 0; for _, id in ipairs(l) do if not ok[id] then S[id] = nil; n += 1 end end
			if n > 0 and last then local id = "zz_rest_" .. last
				S[id] = { id = id, title = t, branchName = t, location = STEPS[last].location, arcTitle = t, choices = { { leadsTo = "__return", title = "back" } }, stub = true, folded = n }
				table.insert(A, { id = id, start = id, title = "The rest of " .. t, who = "any", at = last, req = {} })
			end
		end
	end
	-- part 111: a chapter whose every way in belongs to somebody else's life isn't on your map, and what can find you anywhere is one bundle on the road
	do
		local has, into, kin = {}, {}, {}
		for id, s in pairs(STEPS) do if type(s) == "table" and not rawget(s, "deep") then for _, e in ipairs(F.edges(STEPS, VAR, id)) do has[e.to] = true; kin[e.to] = kin[e.to] or {}; table.insert(kin[e.to], id) end end end
		for _, a in ipairs(A) do into[a.start] = true end
		local gone, n, n0 = {}, 0, 0
		local again = true
		while again do again = false
			for id, s in pairs(S) do
				if not into[id] and not s.arcTitle and not s.stub and not s.ending and id ~= "pregame" and id ~= "enter_world" and not seen(id) then
					local alive, wan = false, wanders(s) and not has[id]
					for _, k in ipairs(kin[id] or {}) do if S[k] then alive = true break elseif gone[k] == 2 then wan = true end end
					if not has[id] then
						local b = F.slotted(STEPS, id)
						if b == "elm_go" then wan = true          -- one of these thirty is yours; the rest are other people's
						elseif b then alive = S[b] ~= nil
							if not alive and gone[b] == 2 then wan = true end
							if alive and bare(s) then alive = false; for _, e in ipairs(F.edges(STEPS, VAR, id)) do if S[e.to] then alive = true end end end
						else alive = not wanders(s) and not id:match("_way$") and id ~= "rd_go" end
					elseif id == "elm_go" then wan = true end
					if not alive then S[id] = nil; gone[id] = wan and 2 or 1; if wan then n += 1 end; again = true end
				end
			end
		end
		S.rd_go = nil
		local hub = S.crossroads and "crossroads" or S.enter_world and "enter_world"
		if n > 0 and hub then
			S.zz_road = { id = "zz_road", title = "On the road", branchName = "On the road", arcTitle = "On the road", choices = {}, stub = true, folded = n }
			table.insert(A, { id = "zz_road", start = "zz_road", title = "On the road", who = "any", at = hub, req = {} })
		end
	end
	return S, A
end
-- ───────────────────────────── screen
-- every arc the map knows: the authored arcs, then the sagas (XianDeep) each hung on the chapter that opens it
function F.arcs(X)
	local list = table.clone(X.arcs and X.arcs.list or {})
	local ok, D = pcall(function() return require(RS:WaitForChild("XianDeep", 2)) end)
	if ok and type(D) == "table" and D.flowArcs then for _, a in ipairs(D.flowArcs(X.STEPS)) do table.insert(list, a) end end
	return list
end
function F.brief(s)          -- the first two sentences or so, never a wall
	local t = s.logText
	if type(t) ~= "string" then t = s.desc end
	if type(t) ~= "string" or t == "" then t = s.desc or "" end
	t = tostring(t):gsub("%s+", " ")
	if #t <= 230 then return t end
	local cut = 0
	for i in t:gmatch("()[%.!%?]['\"]? ") do if i <= 230 then cut = i end end
	if cut < 60 then cut = 225; while cut > 60 and t:sub(cut, cut) ~= " " do cut -= 1 end return t:sub(1, cut - 1) .. "..." end
	return t:sub(1, cut)
end
function F.build(ctx, Shared)
	local G, panel = ctx.G, ctx.tabPanels.storyflow
	local map, zoom, sel, mode, allPaths, key = nil, 0.85, nil, "road", false, nil
	local function visited(id) return G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id] end
	local function here() return G.flags and G.flags.storyStep or "pregame" end
	local function seen(id) return visited(id) or id == here() end
	local ticket, refreshMap = 0, nil
	local build
	build = function()
		ticket += 1
		local my = ticket
		K.wipe(panel)
		if not X.STEPS then text(panel, "Open the Journey once and the map will draw itself.", 14, DIM) return end
		do
			local vis, cnt = {}, 0; for id in pairs(G.storyFlow and G.storyFlow.visited or {}) do if X.STEPS[id] then vis[id] = true; cnt += 1 end end
			local k = table.concat({ mode, tostring(allPaths), here(), cnt, G.path or "", G.reincarnations or 0, G.nirvanas or 0 }, "|")
			if k ~= key then
				key = k
				pcall(function() require(game:GetService("ReplicatedStorage").XianOrigins).apply(X.VARIANTS) end)          -- v20
				local S, A = F.view(X.STEPS, X.VARIANTS, F.arcs(X), { mode = mode, all = allPaths, seen = vis, here = here(), kind = X.kind(G), hy = G.hybridPath, reinc = G.reincarnations, nirvana = G.nirvanas, jumps = G.storyFlow and G.storyFlow.jumps })
				map = F.layout(S, X.VARIANTS, A, G.storyFlow and G.storyFlow.jumps); map.S = S
			end
		end
		local n, tot = 0, 0; for id in pairs(X.STEPS) do tot += 1; if seen(id) then n += 1 end end
		local top = K.row(panel, 36)
		text(top, "Story map", 22, INK, BOLD, { Size = U(0, 120, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
		local en, ent = 0, 0; for id, s in pairs(X.STEPS) do if s.ending then ent += 1; if seen(id) or (type(G.world) == "table" and G.world.endings and G.world.endings[id]) then en += 1 end end end          -- v20
		text(top, n .. " of " .. tot .. " chapters   |   " .. en .. " of " .. ent .. " endings, every one true", 13, DIM, REG, { Size = U(0, 380, 1, 0), Position = U(0, 128, 0, 2), AutomaticSize = Enum.AutomaticSize.None })
		local r = mk("Frame", top, { BackgroundTransparency = 1, AnchorPoint = V2(1, 0), Position = U(1, 0, 0, 0), Size = U(0.72, 0, 1, 0) }); mk("UIListLayout", r, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		local hgt = math.max(340, panel.AbsoluteSize.Y - 112)
		local frame = round(mk("Frame", panel, { Size = U(1, 0, 0, hgt), BackgroundColor3 = BG, BorderSizePixel = 0, ClipsDescendants = true }), 10); line(frame, C3(44, 40, 58), 1)
		pcall(function() mk("ImageLabel", frame, { Name = "MapArt", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, Image = require(RS:WaitForChild("XianArt")).id("story_map"), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.72, ZIndex = 0 }) end)          -- v27: the painted silk map under the roads
		local view = mk("ScrollingFrame", frame, { Size = U(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.XY, ScrollBarThickness = 5, ScrollBarImageColor3 = C3(70, 64, 92), CanvasSize = U(0, map.w * zoom, 0, map.h * zoom), ElasticBehavior = Enum.ElasticBehavior.Never, ClipsDescendants = true })
		local sheet = mk("Frame", view, { BackgroundTransparency = 1, Size = U(0, map.w * zoom, 0, map.h * zoom) })
		local OX, OY = math.max(0, (math.max(1, panel.AbsoluteSize.X - 40) - map.w * zoom) / 2), math.max(0, (hgt - map.h * zoom) / 2); sheet.Position = U(0, OX, 0, OY)          -- a small map sits in the middle
		local function Z(v) return v * zoom end
		local function pos(id) local nd = map.at[id]; if not nd then return nil end; local i = table.find(nd.chain, id); if not i then return nd.x, nd.y end; return nd.x - DX * 0.42 - (#nd.chain - i) * 18, nd.y end
		local pop
		local function close() if pop then pop:Destroy(); pop = nil end; sel = nil end
		local function title(id) local s = X.STEPS[id]; return s and (s.branchName or s.title) or id end
		-- the card beside a chapter: only what you have lived is told
		local function pick(id, nd)
			close(); sel = id; task.defer(function() if refreshMap then refreshMap() end end)
			if not map.at[id] then return end; local qx, qy = pos(id); nd = { x = qx, y = qy }
			local s, me, known = X.STEPS[id], id == here(), seen(id)
			local c = card(sheet, me and GOLD or known and C3(110, 100, 150) or C3(60, 56, 74), 12); pop = c
			c.Size = U(0, 290, 0, 0); c.ZIndex = 20; c.Active = true
			local right = Z(nd.x) - view.CanvasPosition.X < view.AbsoluteSize.X - 330
			local below = Z(nd.y + 30) - view.CanvasPosition.Y < view.AbsoluteSize.Y * 0.55
			c.AnchorPoint = V2(right and 0 or 1, below and 0 or 1); c.Position = U(0, Z(nd.x) + (right and 18 or -18), 0, Z(nd.y + 30) + (below and 10 or -10))
			local function add(t, size, col, f) local l = text(c, t, size, col, f); l.ZIndex = 21 return l end
			local fo = map.S[id] and map.S[id].folded
			if nd and fo and id == "zz_road" then add("On the road", 14, C3(230, 190, 120), BOLD); add(fo .. " chapters that have no fixed place. They find you while you travel, and then they stand on the map where they happened.", 12, DIM, REG) return end
			if not known and fo then add("A life within the life", 14, C3(230, 190, 120), BOLD); add(fo .. " chapters. It finds you when you are who it is looking for.", 12, DIM, REG) return end
			if not known and s and s.crossroads then add("A CROSSROADS", 14, RED, BOLD); add("Ten seconds, one extreme choice, and the whole road bends. Its roads skip years of the story.", 12, DIM, REG) return end
			if not known and s and s.ending then add("AN ENDING: " .. s.ending, 14, GOLD, BOLD); add("One of many endings. There is no main story, so every ending is a true one.", 12, DIM, REG) return end          -- v20
			if not known and s and s.sagaStart then add(s.saga:upper(), 14, GOLD, BOLD); add("Where a " .. (s.origin == "none" and "rootless" or s.origin) .. " life begins, after the White Room.", 12, DIM, REG) return end
			if not known and s and s.fate then add("A road only an extreme choice opens", 14, RED, BOLD); add("Reached only from a crossroads. It skips part of the story and rejoins it later.", 12, DIM, REG) return end
			if not known then
				add("A chapter you have not reached", 14, DIM, BOLD)
				local from = {}; for k, es in pairs(map.out) do if seen(k) then for _, e in ipairs(es) do if e.to == id then table.insert(from, title(k)) end end end end
				add(#from > 0 and ("A road from " .. from[1] .. " leads here.") or "Keep walking. Your choices decide whether you ever see it.", 12, DIM, REG)
				return
			end
			add(me and "YOU ARE HERE" or s.arcTitle and s.arcTitle:upper() or "WALKED", 11, me and GOLD or GREEN, BOLD)
			add(title(id), 15, INK, BOLD)
			add(F.brief(s), 12, C3(200, 196, 214), REG)
			local ch = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[id]
			if ch then add("You chose: " .. tostring(ch.title), 12, GOLD, BOLD) end
			local open = {}
			for _, e in ipairs(map.out[id] or {}) do if e.kind ~= "home" and #open < 4 then table.insert(open, seen(e.to) and title(e.to) or (me and e.label) or nil) end end
			if #open > 0 then add("Leads to: " .. (table.concat(open, ", "):gsub("[%.!]+,", ",")), 12, DIM, REG) end
		end
		local function go(id, show)
			if not map.at[id] then return end; local qx, qy = pos(id); local nd = { x = qx, y = qy }
			local to = V2(math.clamp(Z(nd.x) - view.AbsoluteSize.X / 2, 0, math.max(0, Z(map.w) - view.AbsoluteSize.X)), math.clamp(Z(nd.y + 30) - view.AbsoluteSize.Y / 2, 0, math.max(0, Z(map.h) - view.AbsoluteSize.Y)))
			if (to - view.CanvasPosition).Magnitude < 2600 and show then game:GetService("TweenService"):Create(view, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { CanvasPosition = to }):Play(); task.delay(0.4, function() if ticket == my then pick(id, nd) end end)
			else view.CanvasPosition = to; if show then pick(id, nd) end end
		end
		local function b(s, w, col, fn) return button(r, s, col, fn, { Size = U(0, w, 0, 32), TextSize = 12 }) end
		b(mode == "road" and "My road" or "Every road", 104, C3(110, 130, 190), function() mode = mode == "road" and "all" or "road"; build() end)
		if mode == "all" then b(allPaths and "All paths" or "My path", 84, C3(90, 84, 120), function() allPaths = not allPaths; build() end) end
		b("JUMP TO MY CHAPTER", 160, GOLD, function() go(here(), true) end)
		if ctx.isAdmin or game:GetService("RunService"):IsStudio() then b("GO TO ARC (test)", 140, C3(190, 90, 80), function()          -- v26 testing door; part 36: admins and Studio only
			if pop then pop:Destroy(); pop = nil end
			local c = card(frame, C3(235, 95, 90), 12); pop = c
			c.AnchorPoint = V2(1, 0); c.Position = U(1, -12, 0, 12); c.Size = U(0, 360, 0, 0); c.ZIndex = 40; c.Active = true
			local function add(t, size, col, f) local l = text(c, t, size, col, f); l.ZIndex = 41 return l end
			add("GO TO ARC  (for testing)", 15, RED, BOLD)
			add("It takes you straight to the start of an arc, whether or not your story would have led there.", 12, C3(235, 200, 190), REG)
			local sc = mk("ScrollingFrame", c, { BackgroundTransparency = 1, BorderSizePixel = 0, Size = U(1, 0, 0, 260), CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ZIndex = 41 })
			mk("UIListLayout", sc, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
			local list = table.clone(X.arcs and X.arcs.list or {}); table.sort(list, function(a, b2) return tostring(a.title) < tostring(b2.title) end)
			for _, arc in ipairs(list) do
				local armed = false
				local bt; bt = button(sc, tostring(arc.title or arc.id) .. ((G.arcSeen and G.arcSeen[arc.id]) and "   (seen)" or ""), C3(90, 84, 120), function()
					if not armed then armed = true; bt.Text = "Click again: go to " .. tostring(arc.title or arc.id); bt.BackgroundColor3 = C3(150, 45, 55) return end
					if X.goArc(arc) then P.toast("Test arc: " .. tostring(arc.title or arc.id), GOLD); if pop then pop:Destroy(); pop = nil end; pcall(ctx.switchTab, "story") else P.toast("Open the Journey once first", RED) end
				end, { Size = U(1, -6, 0, 32), ZIndex = 42 })
			end
			button(c, "Close", C3(70, 64, 90), function() if pop then pop:Destroy(); pop = nil end end, { Size = U(1, 0, 0, 30), ZIndex = 42 })
		end) end
		b("-", 32, C3(90, 84, 120), function() zoom = math.max(0.35, zoom - 0.15); build() end); b("+", 32, C3(90, 84, 120), function() zoom = math.min(1.6, zoom + 0.15); build() end)
		local function lit(nd) if map.S[nd.id] and map.S[nd.id].stub and not seen(nd.id) then return false end; if seen(nd.id) then return true end; for _, c in ipairs(nd.chain) do if seen(c) then return true end end return false end
		local dim = function(col) return col:Lerp(BG, 0.62) end
		local function draw(nd)
			local g, on = {}, lit(nd)
			local sx = X.STEPS[nd.id] or {}
			local base = (sx.crossroads or sx.fate) and RED or PAL[(nd.hue - 1) % #PAL + 1]; local col = on and base or dim(base)
			local y, px, py = nd.y + 30, nd.parent and nd.parent.x or nd.x - 50 - #nd.chain * 18, nd.parent and nd.parent.y + 30 or nd.y + 30
			local th = math.max(2, 5 * zoom)
			local function fr(x, yy, w, h) local f = mk("Frame", sheet, { Position = U(0, Z(x), 0, Z(yy)), Size = U(0, w, 0, h), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = on and 4 or 3 }); round(f, math.ceil(th / 2)); table.insert(g, f); return f end
			if math.abs(py - y) > 1 then local a, c = math.min(py, y), math.max(py, y); fr(px, a, th, Z(c - a) + th / 2).AnchorPoint = V2(0.5, 0) end
			fr(px, y, Z(nd.x - px), th).AnchorPoint = V2(0, 0.5)
			local nc = #nd.chain
			for i = 1, nc do
				local c = nd.chain[#nd.chain - nc + i]
				local k = seen(c)
				local bb = round(mk("TextButton", sheet, { AnchorPoint = V2(0.5, 0.5), Position = U(0, Z(nd.x - DX * 0.42 - (nc - i) * 18), 0, Z(y)), Size = U(0, 16 * zoom, 0, 16 * zoom), BackgroundColor3 = k and base or dim(base), BorderSizePixel = 0, Text = "▶", TextSize = math.max(6, 8 * zoom), TextColor3 = Color3.new(1, 1, 1), Font = BOLD, AutoButtonColor = false, ZIndex = 6 }), 20)
				if c == here() then line(bb, GOLD, 3); table.insert(g, text(sheet, title(c), 11, GOLD, BOLD, { Position = U(0, Z(nd.x - DX * 0.42 - (nc - i) * 18) - 60, 0, Z(y) - 30), Size = U(0, 220, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, ZIndex = 9 })) end
				table.insert(g, bb); bb.MouseButton1Click:Connect(function() pick(c, { x = nd.x - DX * 0.42 - (nc - i) * 18, y = nd.y }) end)
			end
			for i = 1, nd.tail do          -- part 111: how long the story is
				table.insert(g, round(mk("Frame", sheet, { AnchorPoint = V2(0.5, 0.5), Position = U(0, Z(nd.x - 14 - (nd.tail - i + 0.5) * 18), 0, Z(y)), Size = U(0, 9 * zoom, 0, 9 * zoom), BackgroundColor3 = dim(base):Lerp(Color3.new(1, 1, 1), 0.18), BorderSizePixel = 0, ZIndex = 5 }), 8))
			end
			local me, known = here() == nd.id, seen(nd.id)
			local d = (#nd.outs + #nd.backs > 1 and 22 or 16) * zoom
			local bb = round(mk("TextButton", sheet, { AnchorPoint = V2(0.5, 0.5), Position = U(0, Z(nd.x), 0, Z(y)), Size = U(0, d, 0, d), BackgroundColor3 = known and C3(245, 243, 250) or C3(58, 54, 72), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 7 }), 30)
			line(bb, me and GOLD or known and base or C3(84, 80, 100), (me and 5 or 3) * zoom)
			local fo = map.S[nd.id] and map.S[nd.id].folded
			if fo then bb.Rotation = 45; local uc = bb:FindFirstChildOfClass("UICorner"); if uc then uc.CornerRadius = UDim.new(0, 4) end; bb.BackgroundColor3 = C3(74, 62, 46) end
			if sx.crossroads then          -- v19: a crossroads is a big red diamond, named even before you reach it
				bb.Rotation = 45; bb.Size = U(0, d * 1.5, 0, d * 1.5); local uc = bb:FindFirstChildOfClass("UICorner"); if uc then uc.CornerRadius = UDim.new(0, 3) end
				bb.BackgroundColor3 = known and C3(255, 130, 120) or C3(96, 30, 30)
				if zoom >= 0.5 then table.insert(g, text(sheet, "CROSSROADS", 10, RED, BOLD, { Position = U(0, Z(nd.x) - 50, 0, Z(y) + d), Size = U(0, 100, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9 })) end
			end
			if sx.ending then          -- v20: an ending is a gold star, named even before you reach it
				bb.Size = U(0, d * 1.4, 0, d * 1.4); bb.BackgroundColor3 = known and GOLD or C3(70, 58, 30); bb.Text = "★"; bb.TextScaled = true; bb.Font = BOLD; bb.TextColor3 = known and C3(90, 60, 10) or GOLD
				if zoom >= 0.5 then table.insert(g, text(sheet, "ENDING: " .. sx.ending, 10, GOLD, BOLD, { Position = U(0, Z(nd.x) - 110, 0, Z(y) + d), Size = U(0, 220, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9 })) end
			end
			if sx.sagaStart and zoom >= 0.4 and (known or me) then          -- part 38: a beginning is named once you reach it (no endgame spoilers on day one)
				 table.insert(g, text(sheet, (sx.origin == "none" and "ROOTLESS" or sx.origin:upper()) .. " BEGINS   |   " .. sx.saga:upper(), 11, GOLD, BOLD, { Position = U(0, Z(nd.x) - 20, 0, Z(y) - 34), Size = U(0, 300, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, ZIndex = 9 })) end
			table.insert(g, bb); bb.MouseButton1Click:Connect(function() if sel == nd.id then close() else pick(nd.id, nd) end end)
			if me then
				local ring = round(mk("Frame", sheet, { AnchorPoint = V2(0.5, 0.5), Position = bb.Position, Size = U(0, d * 1.2, 0, d * 1.2), BackgroundTransparency = 1, ZIndex = 5 }), 60); local st = line(ring, GOLD, 2); table.insert(g, ring)
				local ti = TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1); local TS = game:GetService("TweenService")
				TS:Create(ring, ti, { Size = U(0, d * 3, 0, d * 3) }):Play(); TS:Create(st, ti, { Transparency = 1 }):Play()
			end
			if zoom >= 0.65 and (me or known and #nd.kids == 0) then table.insert(g, text(sheet, title(nd.id), 11, me and GOLD or INK, me and BOLD or REG, { Position = U(0, Z(nd.x) + d * 0.9, 0, Z(y) - (me and 22 or 8)), Size = U(0, 220, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8 })) end
			if nd.arc and zoom >= 0.5 then table.insert(g, text(sheet, known and nd.arc.title or "", 11, known and GOLD or C3(120, 110, 90), BOLD, { Position = U(0, Z(nd.x - 50), 0, Z(y) - 26), Size = U(0, 240, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, ZIndex = 8 })) end
			return g
		end
		-- roads that rejoin: one curve each, flowing left to right into the chapter they reach
		local function curve(m)
			local a, c = m.a, m.b
			local ax, ay, bx, by = Z(a.x), Z(a.y + 30), Z(c.x), Z(c.y + 30)
			local on = lit(a) and lit(c)
			local dx = math.max(22, math.abs(bx - ax) * 0.45)
			local col = on and PAL[(a.hue - 1) % #PAL + 1]:Lerp(Color3.new(1, 1, 1), 0.25) or (sel and (a.id == sel or c.id == sel)) and C3(230, 226, 240) or (m.back and C3(54, 48, 72) or PAL[(a.hue - 1) % #PAL + 1]:Lerp(BG, 0.55))
			local ok, p = pcall(function()
				local pt = Instance.new("Path2D"); pt.Color3 = col; pt.Thickness = math.max(1, (on and 3 or 2) * zoom); pt.ZIndex = on and 2 or 1
				pt:SetControlPoints({ Path2DControlPoint.new(U(0, ax, 0, ay), U(0, -dx, 0, 0), U(0, dx, 0, 0)), Path2DControlPoint.new(U(0, bx, 0, by), U(0, -dx, 0, 0), U(0, dx, 0, 0)) })
				pt.Parent = sheet
				return pt
			end)
			return ok and { p } or {}
		end
		local live, last = {}, V2(-1e9, 0)
		for _, m in ipairs(map.merges) do m.x0, m.x1, m.y0, m.y1 = math.min(m.a.x, m.b.x), math.max(m.a.x, m.b.x), math.min(m.a.y, m.b.y) + 30, math.max(m.a.y, m.b.y) + 30; m.long = m.back and not m.jump and m.x1 - m.x0 > 1400 end
		local function refresh(force)
			local cp, sz = view.CanvasPosition - V2(OX, OY), view.AbsoluteSize
			if not force and (cp - last).Magnitude < 40 then return end
			last = cp
			local x0, x1, y0, y1 = (cp.X - 160) / zoom, (cp.X + sz.X + 160) / zoom, (cp.Y - 160) / zoom, (cp.Y + sz.Y + 160) / zoom
			local function swap(key, vis, fn) if vis and not live[key] then live[key] = fn(key) elseif not vis and live[key] then for _, f in ipairs(live[key]) do f:Destroy() end; live[key] = nil end end
			for _, nd in ipairs(map.nodes) do
				local px, py = nd.parent and nd.parent.x or 0, nd.parent and nd.parent.y or nd.y
				swap(nd, nd.x + 60 > x0 and px < x1 and math.max(nd.y, py) + 30 > y0 and math.min(nd.y, py) < y1, draw)
			end
			for _, m in ipairs(map.merges) do local want = m.jump or (lit(m.a) and lit(m.b)) or (sel and (m.a.id == sel or m.b.id == sel)) or (mode == "road" and not m.back) or (not m.home and m.x1 - m.x0 < 420 and m.y1 - m.y0 < 360) or (m.home and m.x1 - m.x0 < 300 and m.y1 - m.y0 < 260)
				swap(m, want and not m.long and m.x1 > x0 and m.x0 < x1 and m.y1 > y0 and m.y0 < y1, curve) end
		end
		refreshMap = function() if ticket == my then refresh(true) end end
		view:GetPropertyChangedSignal("CanvasPosition"):Connect(function() refresh(false) end)
		local drag
		view.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = { p = i.Position, c = view.CanvasPosition }; close() end end)
		view.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then local d = i.Position - drag.p; view.CanvasPosition = V2(math.max(0, drag.c.X - d.X), math.max(0, drag.c.Y - d.Y)) end end)
		view.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end end)
		-- floats over the map whenever your chapter is off screen
		local fl = button(frame, "Jump to my chapter", GOLD, function() go(here(), true) end, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 1, -14), Size = U(0, 190, 0, 34), ZIndex = 30, Visible = false, TextSize = 13 })
		local lg = text(frame, "There is no main road: each path wakes somewhere of its own. Gold stars are endings, all of them true. Red diamonds are crossroads.", 12, DIM, REG, { Position = U(0, 12, 0, 10), Size = U(1, -24, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, ZIndex = 30, BackgroundTransparency = 0, BorderSizePixel = 0, BackgroundColor3 = BG })
		task.delay(6, function() if lg.Parent then lg:Destroy() end end)
		task.spawn(function()
			local at = here()
			while ticket == my and frame.Parent do
				local qx, qy = pos(here())
				if qx then local p, s = V2(OX + Z(qx), OY + Z(qy + 30)) - view.CanvasPosition, view.AbsoluteSize; fl.Visible = p.X < 0 or p.Y < 0 or p.X > s.X or p.Y > s.Y end
				if panel.Visible and at ~= here() then build() return end
				task.wait(0.4)
			end
		end)
		task.defer(function() go(here(), false); refresh(true) end)
	end
	P.rebuild.storyflow = build
	F.rebuild = build
end
return F
