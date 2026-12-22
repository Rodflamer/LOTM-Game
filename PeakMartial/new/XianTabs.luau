-- XianTabs v13: the clean tab set. Each builder wipes its panel and draws it from scratch; rebuilt when opened or changed.
local RS, Players, Tween = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("TweenService")
local Core, P = require(RS:WaitForChild("XianCore")), require(RS:WaitForChild("XianPanels"))
local PA = require(RS:WaitForChild("XianArt"))          -- v27: Codex paintings
local K = P.kit
local mk, card, text, button, row, bar, wipe, round, line = K.mk, K.card, K.text, K.button, K.row, K.bar, K.wipe, K.round, K.line
local T = {}
local ctx, G, panels, Shared
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
local NL = string.char(10)
local function rc(r) return (ctx.XianData.RARITY_COLORS and ctx.XianData.RARITY_COLORS[r]) or C3(180, 180, 180) end
local function changed() for _, f in ipairs({ ctx.recalcMult, ctx.recalcHp, ctx.updateSidebar, ctx.saveG }) do pcall(f) end end
local function title(p, a, b) text(p, a, 22, INK, BOLD); if b then text(p, b, 13, DIM) end end
-- a row of small pills that switch a sub page
local sub = {}
local function pills(p, key, list, build)
	local r = row(p, 32); mk("UIListLayout", r, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	sub[key] = sub[key] or list[1]
	for _, n in ipairs(list) do
		local on = sub[key] == n
		local b = button(r, n, on and GOLD or C3(70, 64, 92), function() sub[key] = n; build() end, { Size = U(0, 112, 1, 0), TextSize = 12 }); if not on then b.TextColor3 = DIM end
	end
	return sub[key]
end
local function kv(par, a, b, col) local r = row(par, 20); text(r, a, 13, DIM, REG, { Size = U(0.6, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None }); text(r, b, 13, col or INK, BOLD, { Size = U(0.4, 0, 1, 0), Position = U(0.6, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right }) end
local function grid(par, cw, ch) local f = mk("Frame", par, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", f, { CellSize = U(0, cw, 0, ch), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder }); return f end
local function fold(par, label, fill)          -- a closed section that draws itself the first time it is opened
	local c = card(par, nil, 10); local open, body = false, nil
	local h = mk("TextButton", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 22), Text = "", AutoButtonColor = false })
	local t = text(h, "+  " .. label, 13, INK, BOLD, { Size = U(1, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	h.MouseButton1Click:Connect(function()
		open = not open; t.Text = (open and "-  " or "+  ") .. label
		if open and not body then body = mk("Frame", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIListLayout", body, { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }); fill(body) end
		if body then body.Visible = open end
	end)
end

-- ═════════════════════════════════ FORTUNE: one clean roller for elements, bloodline, weapon and clan
local FORT = {
	Elements = { icon = "元", key = "el", rer = "elementRerolls", list = function() return G.path == "demon" and ctx.XianData.DEMONIC_ELEMENTS or ctx.XianSystems.ELEMENTS end, roll = function() return ctx.XianSystems.rollElement(G) end, blurb = "Every element you collect stays with you. Duplicates count for a quarter.", perk = Core.ELEM.text, multi = true,
		rank = function() local _, _, b = Core.breakdown(G, P.extra()); return b end, give = function(x) table.insert(G.elements, x.id) end },
	Bloodline = { icon = "血", key = "blood", rer = "bloodlineRerolls", list = function() return ctx.XianSystems.BLOODLINES end, roll = function() return ctx.XianSystems.rollBloodline(G) end, blurb = "You carry one bloodline. A new roll lets you keep either.", perk = Core.BLOOD.text, cur = function() return G.bloodline end, rank = function() return Core.bloodRank(G) end, give = function(x) G.bloodline = x end },
	Weapon = { icon = "兵", key = "weapon", rer = "weaponRerolls", list = function() return ctx.XianData.WEAPONS end, roll = function() return ctx.XianSystems.rollWeapon(G) end, blurb = "Your weapon soul. Changing it keeps half of your mastery.", cur = function() return G.weapon end, rank = function() return Core.weaponRank(G) end, give = function(x) local m = G.weaponData and G.weaponData.mastery or 0; G.weapon = x; G.weaponData = { refine = 0, mastery = math.floor(m / 2), xp = 0 } end },
	Clan = { icon = "族", key = "clan", rer = "clanRerolls", list = function() return ctx.XianSystems.CLANS end, roll = function() return ctx.XianSystems.rollClan(G) end, blurb = "Your martial family. A clan that shares your weapon type is stronger.", cur = function() return G.clan end, rank = function() return Core.rank(G.clan and G.clan.rarity) end, give = function(x) G.clan = x end },
}
local busy = false
local function reveal(host, x, done, which)
	busy = true
	local f = round(mk("Frame", host, { Size = U(1, 0, 0, 96), BackgroundColor3 = C3(14, 11, 22), BorderSizePixel = 0, ClipsDescendants = true }), 10); local s = line(f, GREY, 2)
	local t = text(f, "", 20, DIM, BOLD, { Size = U(1, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center })
	for i = 1, 9 do local r = Core.RARITIES[math.random(1, math.min(9, i))]; t.Text = r; t.TextColor3 = rc(r); s.Color = rc(r); task.wait(0.035 + i * 0.012) end
	local r = Core.rank(x.rarity); local col = rc(x.rarity)
	t.Text = (x.icon or "") .. "  " .. x.name .. NL .. x.rarity; t.TextColor3 = col; s.Color = col
	local fl = mk("Frame", f, { Size = U(1, 0, 1, 0), BackgroundColor3 = col, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 3 })
	Tween:Create(fl, TweenInfo.new(0.35 + r * 0.06), { BackgroundTransparency = 1 }):Play()
	if r >= 6 then P.toast(x.rarity:upper() .. ": " .. x.name, col, 5) end
	local ak = PA.id(PA.rollKey(x, which) or "")          -- v27: the painting of what you rolled
	if ak then
		f.Size = U(1, 0, 0, 150)
		local im = mk("ImageLabel", f, { AnchorPoint = V2(1, 0.5), Position = U(1, -10, 0.5, 0), Size = U(0, 130, 0, 130), BackgroundTransparency = 1, Image = ak, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, ZIndex = 2 }); round(im, 10); line(im, col, 2)
		t.Size = U(1, -150, 1, 0)
		Tween:Create(im, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
	end
	task.wait(0.35 + r * 0.06 + (ak and 0.9 or 0)); busy = false; done()
end
function T.gacha()
	local p = panels.gacha
	local build
	build = function()
		wipe(p); title(p, "Fortune", "Chances are exact and pity protects you. Rank is what matters: each one lists what it does.")
		local SECTIONS = { "Elements", "Bloodline", "Weapon", "Clan" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		local F = FORT[which]
		G.elements = G.elements or {}; G.pity = G.pity or {}; local py = G.pity[F.key] or {}
		local cur = F.cur and F.cur()
		local rank = F.rank()
		local c = card(p, cur and rc(cur.rarity) or nil, 16)
		do local ak = F.multi and G.elementAffinity and PA.rollKey(G.elementAffinity, which) or (not F.multi and cur and PA.rollKey(cur, which)); if ak then PA.banner(c, ak, 120) end end          -- v27
		if F.multi then
			text(c, #G.elements .. " collected", 20, INK, BOLD)
			if G.elementAffinity then text(c, "Affinity: " .. G.elementAffinity.name .. "  (" .. G.elementAffinity.rarity .. ")", 13, rc(G.elementAffinity.rarity), BOLD) end
		elseif cur then
			text(c, (cur.icon or F.icon) .. "   " .. cur.name, 20, rc(cur.rarity), BOLD); text(c, cur.rarity .. (cur.weaponType and ("   " .. cur.weaponType) or ""), 13, DIM)
			if cur.desc then text(c, cur.desc:sub(1, 220), 13, INK) end
			do local a, g = Core.traitText(cur); text(c, a, 13, GREEN, BOLD); if g then text(c, g, 13, rc(cur.rarity), BOLD) end end
		else text(c, "None yet", 20, DIM, BOLD) end
		text(c, F.blurb, 13, DIM)
		local host = mk("Frame", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIListLayout", host, {})
		local function choose(x)
			G.pity[F.key] = G.pity[F.key] or {}; G.pity[F.key].pend = x          -- kept until answered, even across tabs and rejoins
					wipe(host)
					local o = card(host, rc(x.rarity), 12); text(o, "New:  " .. x.name .. "   " .. x.rarity, 16, rc(x.rarity), BOLD); do local a, g = Core.traitText(x); text(o, a, 12, GREEN, BOLD); if g then text(o, g, 12, rc(x.rarity), BOLD) end end; text(o, "Now:  " .. cur.name .. "   " .. cur.rarity, 13, rc(cur.rarity)); do local a, g = Core.traitText(cur); text(o, a .. (g and ("     " .. g) or ""), 12, DIM) end
					local r2 = row(o, 36)
					button(r2, "KEEP THE NEW ONE", GREEN, function() local n2 = Core.giveEssence(G, cur); P.toast("+" .. n2 .. " essence", GOLD); G.pity[F.key].pend = nil; F.give(x); changed(); build() end, { Size = U(0.5, -4, 1, 0) })
					button(r2, "KEEP MINE", GREY, function() local n2 = Core.giveEssence(G, x); G.pity[F.key].pend = nil; P.toast("+" .. n2 .. " essence", GOLD); changed(); build() end, { Size = U(0.5, -4, 1, 0), Position = U(0.5, 4, 0, 0) })
		end
		local n = G[F.rer] or 0
		local first = not F.multi and not cur
		local can = n > 0 or first
		button(c, can and (first and "ROLL  (first one is free)" or ("ROLL     " .. n .. " left")) or "No rolls left. Earn them from quests, sect duties and story", can and GOLD or GREY, function()
			if busy or not can then return end
			if G.pity[F.key] and G.pity[F.key].pend then P.toast("Choose which one to keep first", RED) return end
			if not first then G[F.rer] -= 1 end
			G.pity[F.key] = G.pity[F.key] or {}; G.pity[F.key].twice = Core.hasSign(G, "fate") or nil
			local x = F.roll()
			reveal(host, x, function()
				do local ne = Core.giveEssence(G, x); P.toast("+" .. ne .. " essence", GOLD) end          -- v15: every roll leaves essence
				local dup = F.multi and table.find(G.elements, x.id) or cur and cur.id == x.id
				if not F.multi and cur and not dup then G.pity[F.key].pend = x; changed(); build() return end
				if dup then local n2 = Core.giveEssence(G, x, 2); P.toast(x.name .. " again: +" .. n2 .. " essence", rc(x.rarity)) end
				if not F.multi and dup then changed(); build()
				elseif F.multi or not cur then F.give(x); ctx.addLog(which .. ": " .. x.name .. " (" .. x.rarity .. ")"); changed(); build()
				else
					choose(x)
				end
			end, which)
		end, { Size = U(1, 0, 0, 44), TextSize = 15 })
		text(c, ("Guaranteed:  Epic in %d    Legendary in %d    Mythic in %d    Divine in %d"):format(math.max(1, Core.PITY.epic - (py.epic or 0)), math.max(1, Core.PITY.legend - (py.legend or 0)), math.max(1, Core.PITY.mythic - (py.mythic or 0)), math.max(1, Core.PITY.divine - (py.divine or 0))), 12, GOLD)
		do
			local ec = card(p, nil, 12); text(ec, "Essence   " .. Core.fmt(G.essence or 0), 15, INK, BOLD); text(ec, "Every roll leaves essence behind (more for rarer rolls), and the one you turn down leaves more. Spend it on a roll that cannot go low.", 12, DIM)
			local er = row(ec, 38)
			for i, e in ipairs(Core.ESSROLL) do
				local ok = (G.essence or 0) >= e[2]
				button(er, e[1] .. "     " .. e[2], ok and GOLD or GREY, function()
					if busy or (G.essence or 0) < e[2] then return end
					if G.pity[F.key] and G.pity[F.key].pend then P.toast("Choose which one to keep first", RED) return end
					G.essence -= e[2]; Core.forceFloor = e[3]
					G.pity[F.key] = G.pity[F.key] or {}
					local x = F.roll(); Core.forceFloor = nil
					if not F.multi and cur then G.pity[F.key].pend = x end; pcall(ctx.saveG)
					reveal(host, x, function()
						do local ne = Core.giveEssence(G, x); P.toast("+" .. ne .. " essence", GOLD) end
						if cur and not F.multi then build() return end
						if F.multi or not cur then F.give(x); ctx.addLog(which .. ": " .. x.name .. " (" .. x.rarity .. ")"); changed(); build() else P.toast(x.name .. "   " .. x.rarity, rc(x.rarity), 5); choose(x) end
					end, which)
				end, { Size = U(1 / 3, -6, 1, 0), Position = U((i - 1) / 3, (i - 1) * 3, 0, 0), TextSize = 12 })
			end
		end
		if which == "Bloodline" and Core.BLOOD.awaken[math.max(1, rank)] > 0 then
			local left = (G.awakenReady or 0) - os.time()
			button(p, left > 0 and ("Awakening ready in " .. Core.time(left)) or ("AWAKEN     x%.2f Qi for 60 s"):format(Core.BLOOD.awaken[rank]), left > 0 and GREY or RED, function() if (G.awakenReady or 0) > os.time() then return end; G.awakenReady = os.time() + 600; P.awakenUntil = os.clock() + 60; P.toast("Your blood wakes", RED); changed(); task.delay(60.2, changed); build() end)
		end
		if not F.multi and cur and G.pity[F.key] and G.pity[F.key].pend then choose(G.pity[F.key].pend) end
		-- what ranks do
		fold(p, "What each rank does", function(b)
			for i, r in ipairs(Core.RARITIES) do
				local tx = F.perk and F.perk[i] or (which == "Weapon" and ("Qi x%.2f   ATK +%d%%   crit %d%%   refine to +%d   ultimate x%.2f"):format(Core.WEAP.qi[i], Core.WEAP.atk[i] * 100, Core.WEAP.crit[i] * 100, Core.WEAP.cap[i], Core.WEAP.ult[i])) or ("Qi x%.2f, more with your own weapon type"):format(1 + ({ 0.5, 1.25, 1.75, 3.5, 6, 9.5, 15.5, 24.5, 38.5 })[i] * 0.5)
				text(b, r .. ":  " .. tx .. (i >= 7 and "   + signature" or "") .. (i >= 8 and not F.multi and "   + survives Nirvana" or ""), 12, i == rank and GREEN or rc(r), i == rank and BOLD or REG)
			end
		end)
		-- rates: ONE list, grouped by rarity
		local list, by = F.list(), {}
		for _, x in ipairs(list) do by[x.rarity] = by[x.rarity] or {}; table.insert(by[x.rarity], x) end
		fold(p, "Chances  (" .. #list .. " in the pool)", function(b)
			local w, tot = Core.weights(Core.luck(G), by)
			for i = #Core.RARITIES, 1, -1 do
				local r = Core.RARITIES[i]
				if by[r] then
					local names = {}; for _, x in ipairs(by[r]) do table.insert(names, x.name) end
					text(b, ("%s   %.3f%%"):format(r, w[r] / tot * 100), 13, rc(r), BOLD); for _, x in ipairs(by[r]) do local a, g = Core.traitText(x); text(b, x.name .. "     " .. a .. (g and ("     " .. g) or ""), 12, DIM) end
				end
			end
		end)
		if F.multi and #G.elements > 0 then
			fold(p, "Your collection", function(b)
				local cnt = {}; for _, e in ipairs(P.extra().elements) do cnt[e.id] = cnt[e.id] or { e = e, n = 0 }; cnt[e.id].n += 1 end
				local arr = {}; for _, v in pairs(cnt) do table.insert(arr, v) end; table.sort(arr, function(a, c2) return Core.rank(a.e.rarity) > Core.rank(c2.e.rarity) end)
				for _, v in ipairs(arr) do text(b, (v.e.icon or "") .. "  " .. v.e.name .. "   " .. v.e.rarity .. (v.n > 1 and ("   x" .. v.n) or ""), 13, rc(v.e.rarity)) end
			end)
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	P.rebuild.gacha = build; build()
end

-- ═════════════════════════════════ SECT: duties and missions belong to YOUR sect
-- theme = words the generator uses, so a Blood Devil never gets a Jade Heart's errands
local THEME = {
	blood_devil = { "blood", "the Blood Pool", "a fleeing physician", "Drain a blood vein", "crimson" }, void_abyss = { "void", "the Lightless Shaft", "a lamp-bearer", "Sit in total darkness", "black" }, slaughter_dao = { "killing", "the Field of Knives", "a retired general", "Count the fallen", "red" }, devil_emperor = { "fear", "the Kneeling Road", "a village that stood up", "Collect homage", "violet" }, chaos_devil = { "chaos", "the Broken Altar", "a lawgiver", "Undo one law", "ash" },
	iron_fang = { "fang", "the Iron Den", "a hunter with a net", "Sharpen the pack's claws", "grey" }, wild_hunt = { "the hunt", "the Long Run", "a stag with a crown", "Run the prey to dawn", "green" }, primal_roar = { "the roar", "Echo Canyon", "a silent giant", "Wake the canyon", "amber" }, ancient_beast = { "old blood", "the Bone Garden", "a grave robber", "Tend the ancestors' bones", "ivory" }, heaven_beast = { "the sky beast", "the Cloud Nest", "an egg thief", "Guard the nest", "white" },
	jade_heart = { "mercy", "the Jade Ward", "a plague spirit", "Sit with the sick", "jade" }, heavenly_dao = { "the Dao", "the Silent Hall", "a false prophet", "Copy the Dao script", "gold" }, seven_stars = { "the stars", "the Star Terrace", "a fallen astrologer", "Chart the seventh star", "silver" }, mortal_saint = { "humility", "the Common Well", "a proud saint", "Carry water for strangers", "brown" }, iron_will = { "will", "the Standing Stones", "your own double", "Stand until sunrise", "iron" },
	void_array = { "arrays", "the Null Array", "an array breaker", "Mend the null line", "indigo" }, heaven_seal = { "seals", "the Nine Seals", "a seal forger", "Renew a seal", "gold" }, grand_array = { "formations", "the Grand Plan", "a saboteur", "Walk the perimeter", "teal" }, dao_formation = { "formation law", "the Dao Compass", "a lawless surveyor", "Align the compass", "blue" }, sky_pillar = { "pillars", "the Sky Pillar", "a stone eater", "Raise one course of stone", "grey" },
	fate_loom = { "fate", "the Loom House", "a thread thief", "Untangle a life", "violet" }, soul_tapestry = { "souls", "the Tapestry", "a moth of memory", "Darn a memory", "rose" }, void_weaver = { "the unwoven", "the Empty Frame", "a pattern that woke", "Weave nothing, well", "black" }, heaven_needle = { "needles", "the Needle Spire", "a heretic tailor", "Stitch a wound in the sky", "silver" }, eternal_thread = { "the thread", "the First Spool", "a man who should be dead", "Follow the oldest thread", "red" },
}
function T.sectInfo() if not G.sect or G.sect.name == "None" then return nil end for _, s in ipairs(ctx.XianData.SECTS) do if s.id == G.sect.id or s.name == G.sect.name then return s, THEME[s.id] or { "the sect", "the sect grounds", "a rival", "Serve the sect", "grey" } end end end
local DUTYTEXT = { cultivate = "Breathe %d times at %s", work = "Finish %d jobs for the sect stores", stage = "Break through %d stages in the name of %s", fight = "Win %d battles for %s", loop = "%s (finish %d loop actions)", stones = "Invest in %d upgrades for the sect's honour", refine = "Offer %d refinements or forgings to %s" }
function T.dutyText(id, n) local s, t = T.sectInfo(); if not s then return id end
	if id == "cultivate" then return DUTYTEXT.cultivate:format(n, t[2]) elseif id == "stage" or id == "fight" or id == "refine" then return DUTYTEXT[id]:format(n, id == "refine" and t[2] or t[1]) elseif id == "loop" then return DUTYTEXT.loop:format(t[4], n) end
	return DUTYTEXT[id] and DUTYTEXT[id]:format(n) or id
end
local RANKT = { { "Patrol", "walk %s and answer what comes out", 0.75 }, { "Hunt", "bring down %s", 0.95 }, { "Trial", "face %s in front of the elders", 1.2 } }
local function missions()
	local s, t = T.sectInfo(); if not s then return nil end
	local day = math.floor(os.time() / 86400)
	local m = G.sectMissions
	if not m or m.day ~= day or m.sect ~= s.id then
		m = { day = day, sect = s.id, list = {} }
		for i, r in ipairs(RANKT) do
			m.list[i] = { id = ("sm_%s_%d_%d"):format(s.id, day, i), name = r[1] .. ": " .. (i == 1 and t[2] or t[3]), desc = "For the " .. s.name .. ", " .. r[2]:format(i == 1 and t[2] or t[3]) .. ".", diff = r[3], xp = 20 * i * i, done = false }
		end
		G.sectMissions = m
	end
	return m, s, t
end
local function fight(q, s, t)
	local XC = require(RS:WaitForChild("XianCombat"))
	local tpl = { name = (q.diff > 1 and "Elder's shadow of " or "") .. (t[3]:gsub("^%l", string.upper)), majorRealm = G.majorRealm or 0, minorRealm = math.min(9, (G.minorRealm or 0)), bloodline = q.diff > 1 and "Rare" or "Common", difficulty = q.diff, description = "Sent against the " .. s.name .. "." }
	local npc = XC.buildNPC(tpl)
	-- scaled to what you really have, so a mission is a fight and not a wall
	local atk = math.max(5, XC.getPlayerAtk(G)); npc.maxHp = math.floor(atk * 6 * q.diff); npc.currentHp = npc.maxHp; npc.atk = math.max(1, math.floor((G.hpMax or 50) * 0.11 * q.diff))
	require(RS:WaitForChild("XianBattle")).open(ctx, P, Core, { mission = true, id = q.id, name = q.name, npcTemplate = tpl, rewardSS = math.floor(120 * 2.2 ^ math.min(G.majorRealm or 0, 20) * q.diff * Core.incomeMult(G)) }, npc)
end
local RANKS = { { "Outer Disciple", 0 }, { "Inner Disciple", 100 }, { "Core Disciple", 300 }, { "Deacon", 700 }, { "Elder", 1500 }, { "Grand Elder", 3500 } }
local SHOP = P.SHOP
-- player-owned sects are written (XianSects) but closed
T.SECTS_OPEN = false
function T.ownSects(p)
	local c = card(p, C3(230, 180, 60), 0); c.ClipsDescendants = true
	local tape = mk("Frame", c, { Size = U(1, 0, 0, 18), BackgroundColor3 = C3(240, 190, 50), BorderSizePixel = 0, ClipsDescendants = true })
	for i = 0, 40 do mk("Frame", tape, { AnchorPoint = V2(0.5, 0.5), Position = U(0, i * 34, 0.5, 0), Size = U(0, 14, 0, 46), Rotation = 35, BackgroundColor3 = C3(26, 22, 20), BorderSizePixel = 0 }) end
	local b = mk("Frame", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIListLayout", b, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }); mk("UIPadding", b, { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
	text(b, "Player sects     under construction", 16, C3(255, 210, 100), BOLD)
	text(b, "Found your own sect, name it, take disciples and fill its treasury. The gate is taped shut while it is being tested.", 13, DIM)
	button(b, "Closed for now", GREY, function() P.toast("Caution: player sects are not open yet", C3(255, 190, 70)) end)
end
function T.sectBody(p, build)          -- v26: the sect lives inside the Quests tab now
	do
		local s, t = T.sectInfo()
		if not s then
			if T.SECTS_OPEN then T.ownSects(p) end; title(p, "Sects", "You are a wanderer. Join a sect to receive its duties, missions and shop. Only its members may take its quests.")
			local mine = G.path ~= "none" and G.path or nil
			for pass = 1, 2 do
				for _, x in ipairs(ctx.XianData.SECTS) do
					if (pass == 1) == (x.path == mine) then
						local ok, why = ctx.XianSystems.canJoinSect(G, x)
						local c = card(p, pass == 1 and GOLD or nil, 12)
						text(c, (x.icon or "") .. "   " .. x.name, 17, INK, BOLD); text(c, x.path:gsub("^%l", string.upper) .. " sect" .. (pass == 1 and "   (your path)" or ""), 12, pass == 1 and GOLD or DIM, BOLD)
						if x.alignTag then text(c, x.alignTag .. ((x.alignKind == "good" and "  (drift into evil and they expel you)") or (x.alignKind == "evil" and "  (go soft and they expel you)") or "  (stray too far either way and they expel you)"), 12, x.alignKind == "good" and C3(130, 195, 255) or x.alignKind == "evil" and C3(235, 95, 90) or DIM, BOLD) end          -- v27
						text(c, (x.desc:match("^[^%.]+%.") or x.desc), 13, DIM)
						local gd, bd = Core.sectFacts(x); text(c, table.concat(gd, "    "), 13, GREEN, BOLD); if #bd > 0 then text(c, table.concat(bd, "    "), 12, RED) end
						if why then text(c, (why:gsub("⚠ ", "")), 12, C3(255, 170, 90)) end
						button(c, ok and "JOIN" or (why or "Locked"), ok and GOLD or GREY, function()
							if not ok then return end
							if (G.sectLeaveAt or 0) > os.time() then P.toast("You left a sect recently. Wait " .. Core.time(G.sectLeaveAt - os.time()), RED) return end
							G.sect = { id = x.id, name = x.name, rank = 1, xp = 0, rankMultiplier = 1, locked = false, pactBonusActive = false }
							G.sectDuties, G.sectMissions = nil, nil
							ctx.addLog("You joined the " .. x.name); P.toast("Welcome to the " .. x.name, GOLD); changed(); build()
						end)
					end
				end
			end
			return
		end
		title(p, s.name, (s.desc:match("^[^%.]+%.") or s.desc))
		for _, q in ipairs(missions().list) do
			if not q.done and G.quests and G.quests.completed and G.quests.completed[q.id] then q.done = true; local xp = math.floor(q.xp * (1 + Core.abodeBonus(G, "sect"))); G.sect.xp += xp; G.contribution = (G.contribution or 0) + xp; P.toast("Mission complete: +" .. xp .. " contribution", GREEN) end
		end
		local rk = math.clamp(G.sect.rank or 1, 1, #RANKS)
		while RANKS[rk + 1] and (G.sect.xp or 0) >= RANKS[rk + 1][2] do rk += 1; G.sect.rank = rk; P.toast("You are now " .. RANKS[rk][1], GOLD) end
		G.sect.rankMultiplier = ({ 1, 1.15, 1.35, 1.6, 2, 2.8 })[rk]
		local h = card(p, GOLD, 12)
		kv(h, RANKS[rk][1], RANKS[rk + 1] and (Core.fmt(G.sect.xp or 0) .. " / " .. RANKS[rk + 1][2]) or "highest rank", GOLD)
		bar(h, GOLD, 8).Size = U(RANKS[rk + 1] and math.clamp(((G.sect.xp or 0) - RANKS[rk][2]) / (RANKS[rk + 1][2] - RANKS[rk][2]), 0, 1) or 1, 0, 1, 0)
		kv(h, "Contribution", Core.fmt(G.contribution or 0), GREEN); kv(h, "Sect Qi", ("x%.2f"):format(Core.sectMult(G, s)), GREEN)
		local SECTIONS = { "Duties", "Missions", "Shop", "Sect" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		if which == "Duties" then
			local d = P.duties()
			text(p, "New duties in " .. Core.time(86400 - os.time() % 86400) .. "     Streak " .. (d.streak or 0), 12, DIM)
			for _, q in ipairs(d.list) do
				local c = card(p, q.claimed and nil or q.have >= q.need and GREEN or nil, 12); local r = row(c, 40)
				text(r, (q.weekly and "Weekly: " or "") .. T.dutyText(q.id, q.need), 14, q.claimed and DIM or INK, BOLD, { Size = U(1, -130, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
				local b = mk("Frame", r, { BackgroundTransparency = 1, Position = U(0, 0, 0, 26), Size = U(1, -130, 0, 10) }); bar(b, q.have >= q.need and GREEN or GOLD, 7).Size = U(q.have / q.need, 0, 1, 0)
				local ready = q.have >= q.need and not q.claimed
				button(r, q.claimed and "Done" or ready and ("Claim +" .. q.xp) or (Core.fmt(q.have) .. " / " .. Core.fmt(q.need)), ready and GREEN or GREY, function() if ready then P.claimDuty(q, d); changed(); build() end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 116, 0, 34) })
			end
		elseif which == "Missions" then
			local m = missions()
			text(p, "Three fights a day, sent by your own elders. Losing costs nothing but pride.", 12, DIM)
			for _, q in ipairs(m.list) do
				local c = card(p, q.done and nil or GOLD, 12)
				text(c, q.name, 15, q.done and DIM or INK, BOLD); text(c, q.desc, 13, DIM); text(c, "Contribution " .. q.xp .. "    Spirit Stones    difficulty " .. ("x%.2f"):format(q.diff), 12, GREEN)
				button(c, q.done and "Done today" or "FIGHT", q.done and GREY or RED, function() if not q.done then fight(q, s, t) end end)
			end
		elseif which == "Shop" then
			for _, it in ipairs(SHOP) do local ok = (G.contribution or 0) >= it[2]; button(p, it[1] .. "     " .. it[2], ok and GOLD or GREY, function() if not ok then return end; G.contribution -= it[2]; if it[3] then G[it[3]] = (G[it[3]] or 0) + 1 end; if it[4] then it[4]() end; P.toast("Bought: " .. it[1], GREEN); changed(); build() end) end
		else
			local c = card(p); for i, r in ipairs(RANKS) do kv(c, r[1], i == rk and "you" or (r[2] .. " xp"), i == rk and GOLD or i < rk and GREEN or DIM) end
			local e = card(p); local gd, bd = Core.sectFacts(s); text(e, table.concat(gd, "    "), 13, GREEN, BOLD); if #bd > 0 then text(e, table.concat(bd, "    "), 12, RED) end
			button(p, G.sect.locked and "BREAK THE PACT AND LEAVE  (-20 karma)" or "LEAVE THE SECT", RED, function()
				if G.sect.locked then G.karma = math.clamp((G.karma or 0) - 20, -250, 250) end
				G.sect = { name = "None", rank = 1, xp = 0, rankMultiplier = 1 }; G.sectDuties, G.sectMissions = nil, nil; G.sectLeaveAt = os.time() + 1800; changed(); build()
			end)
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
end
function T.sect() local p = panels.sect; local build; build = function() wipe(p); T.sectBody(p, build) end; P.rebuild.sect = build; build() end

-- ═════════════════════════════════ QUESTS
function T.quest()
	local p = panels.quest
	local build
	build = function()
		wipe(p); title(p, "Quests", nil)
		local SECTIONS = { "Story", "Sect", "Milestones" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		G.quests = G.quests or {}; for _, k in ipairs({ "active", "completed", "notifications", "sectCooldowns" }) do if type(G.quests[k]) ~= "table" then G.quests[k] = {} end end
		if which == "Story" then
			local XQ, XC = require(RS:WaitForChild("XianQuests")), require(RS:WaitForChild("XianCombat"))
			local any = false
			for _, q in ipairs(XQ.QUESTS) do
				if q.source == "story" and (G.quests.notifications[q.id] or G.quests.active[q.id] or G.quests.completed[q.id] or (q.triggerFlag and G.flags and G.flags[q.triggerFlag])) then
					any = true
					local done = G.quests.completed[q.id]
					local npc = XC.buildNPC(q.npcTemplate); local dl, dc = XC.getDifficulty(npc, G.hpMax or 50, XC.getPlayerAtk(G))
					local c = card(p, done and nil or dc, 12)
					text(c, q.name, 16, done and DIM or INK, BOLD); text(c, q.desc, 13, DIM); text(c, npc.name .. "    " .. dl .. "    HP " .. Core.fmt(npc.maxHp) .. "    ATK " .. Core.fmt(npc.atk), 12, dc, BOLD)
					button(c, done and "Complete" or "FIGHT", done and GREY or RED, function() if done then return end; G.quests.notifications[q.id] = nil; G.quests.active[q.id] = { status = "fighting" }; require(RS:WaitForChild("XianBattle")).open(ctx, P, Core, q, XC.buildNPC(q.npcTemplate)) end)
				end
			end
			if not any then text(p, "The story gives quests as you live it. None yet.", 14, DIM) end
		elseif which == "Sect" then
			T.sectBody(p, build)          -- v26: no separate Sect tab
		else
			if which == "Milestones" then
				local M = require(RS:WaitForChild("XianMiles"))
				local X = require(RS:WaitForChild("XianStoryX")); M.arcs(X.arcs and X.arcs.list); M.check(G)
				local d = M.data(G); local dn, cl = 0, 0
				for _, m in ipairs(M.list) do if d.done[m.id] then dn += 1 end; if d.claimed[m.id] then cl += 1 end end
				local h = card(p, GOLD, 14); kv(h, "Reached", dn .. " / " .. #M.list, GOLD); bar(h, GOLD, 8).Size = U(dn / #M.list, 0, 1, 0)
				local rdy = dn - cl
				button(h, rdy > 0 and ("CLAIM ALL   " .. rdy) or "Nothing to claim", rdy > 0 and GREEN or GREY, function() local n = 0; for _, m in ipairs(M.list) do if M.claim(G, m) then n += 1 end end; if n > 0 then P.toast(n .. " milestones claimed", GREEN); changed(); build() end end)
				for _, c in ipairs(M.cats) do
					local all, a, r = {}, 0, 0
					for _, m in ipairs(M.list) do if m.cat == c.id then table.insert(all, m); if d.done[m.id] then a += 1; if not d.claimed[m.id] then r += 1 end end end end
					fold(p, c.name .. "     " .. a .. " / " .. #all .. (r > 0 and ("     " .. r .. " to claim") or ""), function(b)
						text(b, c.line, 12, DIM)
						local ord = {}; for pass = 1, 3 do for _, m in ipairs(all) do local s = d.done[m.id] and (d.claimed[m.id] and 3 or 1) or 2; if s == pass then table.insert(ord, m) end end end
						for _, m in ipairs(ord) do
							local done, got = d.done[m.id], d.claimed[m.id]
							local k = card(b, done and not got and GREEN or nil, 10); local rr = row(k, 38)
							text(rr, m.name, 14, got and DIM or INK, BOLD, { Size = U(1, -130, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
							text(rr, m.desc, 12, DIM, REG, { Position = U(0, 0, 0, 20), Size = U(1, -130, 0, 16), AutomaticSize = Enum.AutomaticSize.None })
							local ok, v = pcall(m.cur, G); v = math.min(m.need, math.max(ok and tonumber(v) or 0, d.best[m.id] or 0))
							local bt; bt = button(rr, got and "Done" or done and "Claim" or (Core.fmt(v) .. " / " .. Core.fmt(m.need)), done and not got and GREEN or GREY, function() if M.claim(G, m) then P.toast(m.name .. " claimed", GREEN); changed(); bt.Text = "Done"; bt.BackgroundTransparency = 0.6 end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 118, 0, 32) })
							if not got then if m.need > 1 and not done then bar(k, GOLD, 5).Size = U(v / m.need, 0, 1, 0) end; text(k, M.rewardText(Core, G, m), 12, GREEN) end
						end
					end)
				end
				return
			end
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	P.rebuild.quest = build; build()
end

-- ═════════════════════════════════ MERIDIANS AND TECHNIQUES (replaces two old, overlapping upgrade lists)
function T.incomeugrade()
	local p = panels.incomeugrade
	local build
	build = function()
		wipe(p); title(p, "Meridians", "Press Spirit Stones into your own body. You have " .. Core.fmt(G.spiritStones or 0) .. ".")
		local n = G.meridians or 0
		local c = card(p, C3(120, 200, 220), 14); text(c, "Meridian Tempering   " .. n, 18, C3(140, 220, 240), BOLD); text(c, ("Qi x%.2f   ->   x%.2f     no limit"):format(Core.meridianMult(n), Core.meridianMult(n + 1)), 13, INK)
		local r = row(c, 38)
		for i, k in ipairs({ 1, 10, 0 }) do
			local cost = 0; for j = 0, math.max(0, k - 1) do cost += Core.meridianCost(n + j) end
			button(r, k == 0 and "MAX" or ("+" .. k .. "    " .. Core.fmt(cost)), GOLD, function()
				local b = 0; while (k == 0 or b < k) and b < 500 and (G.spiritStones or 0) >= Core.meridianCost(G.meridians or 0) do G.spiritStones -= Core.meridianCost(G.meridians or 0); G.meridians = (G.meridians or 0) + 1; b += 1 end
				if b > 0 then P.count("stones", b); changed(); build() else P.toast("Need " .. Core.fmt(Core.meridianCost(G.meridians or 0)), RED) end
			end, { Size = U(1 / 3, -4, 1, 0), Position = U((i - 1) / 3, (i - 1) * 2, 0, 0) })
		end
		text(p, "Techniques", 16, INK, BOLD)
		for _, x in ipairs(Core.TECHS) do
			local l = Core.tech(G, x.id); local ok, why, cost = Core.canTech(G, x)
			local k = card(p, l > 0 and C3(80, 110, 130) or nil, 10); local rr = row(k, 44)
			text(rr, x.name .. "   " .. l .. " / 20", 14, INK, BOLD, { Size = U(1, -150, 0, 20), AutomaticSize = Enum.AutomaticSize.None }); text(rr, x.desc .. "   now +" .. ("%g%%"):format(l * x.per * 100) .. "   next +" .. ("%g%%"):format((l + 1) * x.per * 100), 12, DIM, REG, { Position = U(0, 0, 0, 22), Size = U(1, -150, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
			button(rr, ok and Core.fmt(cost) or why, ok and GOLD or GREY, function() if Core.buyTech(G, x) then P.count("stones"); changed(); build() end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 136, 0, 36) })
		end
	end
	P.rebuild.incomeugrade = build; build()
end

-- ═════════════════════════════════ REBIRTH + NIRVANA + PATH TREE
function T.reincarnation()
	local p = panels.reincarnation
	local pick
	local build
	build = function()
		wipe(p); title(p, "Rebirth", "End this life on purpose and begin a stronger one. The story starts again, and remembers.")
		local SECTIONS = { "Reincarnate", "Nirvana", "Past lives" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		if which == "Reincarnate" then
			PA.banner(p, "reincarnate", 150)          -- v27
			local a, b = ctx.XianSystems.getReincReq(G.reincarnations or 0)
			local now, need = (G.majorRealm or 0) * 15 + (G.minorRealm or 0), a * 15 + (b or 0)
			local ok = now >= need
			local c = card(p, ok and GREEN or nil, 14); kv(c, "Lives lived", tostring((G.reincarnations or 0) + 1)); kv(c, "Needed", (ctx.MAJOR_REALMS[a + 1] and ctx.MAJOR_REALMS[a + 1].name or ("Realm " .. a + 1)) .. "  " .. (ctx.MINOR_STAGES[(b or 0) + 1] or ""), ok and GREEN or GOLD); bar(c, ok and GREEN or GOLD, 8).Size = U(math.clamp(now / math.max(1, need), 0, 1), 0, 1, 0)
			text(c, "You keep: bloodline, clan, elements, weapon, house, meridians, techniques, work mastery, artifacts, sect rank, half your deeds." .. NL .. "You lose: realm, Qi, karma (half), insight. Story and instants begin again." .. NL .. "You gain: +12% Qi for every life, 2 path points, a new talent roll.", 13, DIM)
			text(p, "Next life", 15, INK, BOLD)
			for _, x in ipairs(ctx.XianData.PATHS) do
				local locked = (G.reincarnations or 0) + 1 < (x.unlockReinc or 0)
				local rule; for _, r in ipairs(ctx.XianData.PATH_KARMA_RULES or {}) do if r.from == G.path and r.to == x.id and r.debuff then rule = r end end
				local k = card(p, pick == x.id and x.color or nil, 10)
				text(k, (x.icon or "") .. "   " .. x.name, 15, locked and DIM or x.color, BOLD); text(k, locked and ("Opens after " .. x.unlockReinc .. " rebirths") or x.desc, 12, DIM)
				if rule and not locked then text(k, rule.desc or "", 12, C3(255, 150, 90)) end
				if not locked then button(k, pick == x.id and "CHOSEN" or "CHOOSE", pick == x.id and GREEN or GREY, function() pick = x.id; build() end) end
			end
			button(p, not ok and "Not strong enough yet" or not pick and "Choose a path first" or "REINCARNATE", ok and pick and RED or GREY, function()
				if not (ok and pick) then return end
				local from = G.path
				local function go()
					ctx.XianSystems.applyReincarnation(G); G._prevPath = from; G.path = pick
					for _, r in ipairs(ctx.XianData.PATH_KARMA_RULES or {}) do if r.from == from and r.to == pick and r.debuff then G.taintBreakthroughs = (r.breaksBurn or 5); G.taintDebuffMult = r.qiMult or 0.8 end end
					G.insight = 1; G.insightMax = 50 + Core.treeB(G, "mind"); G.talent = math.clamp(math.max(G.talent or 1, Core.treeB(G, "bone")) + (G.sectData and G.sectData.talentFlat or 0), 1, 10000)
					local e = ctx.XianSystems; if G.hybridPath then P.toast("Hybrid: " .. (Core.HYBRIDS[G.hybridPath] and Core.HYBRIDS[G.hybridPath].name or G.hybridPath), GOLD, 5) end
					pick = nil; changed(); pcall(ctx.updateArt); pcall(function() RS.TrackStat:FireServer("reinc", G.reincarnations) end)
					if Shared.storyRender then Shared.storyRender() end; ctx.switchTab("story")
				end
				if Shared.playCutscene then Shared.playCutscene("reinc", GOLD, go) else go() end
			end, { Size = U(1, 0, 0, 46), TextSize = 15 })
		elseif which == "Nirvana" then
			PA.banner(p, "nirvana", 150)          -- v27
			local okk, why = ctx.XianSystems.canNirvana(G); local req = ctx.XianSystems.getNirvanaReincReq(G.nirvanas or 0)
			local ok = okk and (G.majorRealm or 0) >= 30
			local c = card(p, ok and C3(255, 140, 70) or nil, 14); kv(c, "Nirvanas", tostring(G.nirvanas or 0), GOLD); kv(c, "Rebirths", (G.reincarnations or 0) .. " / " .. req, (G.reincarnations or 0) >= req and GREEN or GOLD); kv(c, "Realm", "31  (The One Before Creation)", (G.majorRealm or 0) >= 30 and GREEN or GOLD)
			text(c, "Nirvana burns path, sect, bloodline, clan, elements, weapon and house. It leaves your rebirths, meridians, techniques, work mastery, secrets and fates, and a fire that multiplies everything after it, for ever. Its stories open only to those who have done it.", 13, DIM)
			button(c, ok and "ENTER NIRVANA" or (why or "Not yet"), ok and RED or GREY, function()
				if not ok then return end
				local function go() ctx.XianSystems.doNirvana(G); Core.abode(G); G.path = "none"; changed(); pcall(function() RS.TrackStat:FireServer("nirvana", G.nirvanas) end); if Shared.storyRender then Shared.storyRender() end; ctx.switchTab("story"); if Shared.chooseLife then Shared.chooseLife() end end
				if Shared.playCutscene then Shared.playCutscene("nirvana", C3(255, 140, 70), go) else go() end
			end, { Size = U(1, 0, 0, 46) })
		else
			local F = { mercy = "the Open Hand", dominion = "the Shape on the Throne", hunger = "What the Dark Was Afraid Of", control = "the Still Point", truth = "the Mirror That Walks", bond = "the Many", knowledge = "the Reader of the Last Page", guile = "the Hand Nobody Saw", sacrifice = "the One Who Stayed at the Gate", harmony = "Neither and Both", ruthless = "the Quiet After", wild = "the Unfenced" }
			local any; for f, n in pairs(F) do local st = G.flags and (G.flags["fate_" .. f] and "this life" or G.flags["past_" .. f] and "a past life"); if st then any = true; kv(card(p, nil, 10), n, st, GOLD) end end
			if not any then text(p, "No fate yet. Late in a life, what you did most becomes your name.", 14, DIM) end
			local c = card(p); kv(c, "Paths walked", table.concat((function() local w = Core.Life.walked(G); return #w > 0 and w or { "none" } end)(), ", ")); for t, n in pairs(G.deeds or {}) do if n > 0 then kv(c, "Deeds of " .. t, tostring(n)) end end
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	P.rebuild.reincarnation = build; build()
end
function T.reinctree()
	local p = panels.reinctree
	local build
	build = function()
		wipe(p); Core.migrateTree(G)
		title(p, "Path Tree", "Points " .. (G.reincPoints or 0) .. "     two for every rebirth     five levels in a tier open the next")
		PA.banner(p, "rebirth_tree", 150)          -- v27
		for tier = 1, 4 do
			local open = tier == 1 or Core.treeTier(G, tier - 1) >= Core.TREE_GATE
			text(p, ("Tier %d     %d levels     %d point%s each"):format(tier, Core.treeTier(G, tier), tier, tier > 1 and "s" or ""), 14, open and GOLD or DIM, BOLD)
			local g = grid(p, 224, 96)
			for _, n in ipairs(Core.TREE) do if n.tier == tier then
				local l = G.tree[n.id] or 0
				local ok, why = Core.canTree(G, n)
				local f = round(mk("Frame", g, { BackgroundColor3 = l > 0 and C3(26, 34, 30) or C3(21, 19, 30), BorderSizePixel = 0 }), 10); line(f, l >= 10 and GREEN or open and C3(80, 74, 104) or C3(40, 36, 52), 1)
				mk("UIPadding", f, { PaddingTop = UDim.new(0, 9), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), PaddingBottom = UDim.new(0, 9) })
				text(f, n.name .. "   " .. l .. "/10", 14, open and INK or DIM, BOLD)
				local function v(k) return n.flat and ("+" .. k * n.per) or ("+%.1f%%"):format(k * n.per * 100) end
				text(f, n.desc .. "  " .. v(l) .. (l < 10 and ("  ->  " .. v(l + 1)) or ""), 12, l > 0 and GREEN or DIM, REG, { Position = U(0, 0, 0, 20), Size = U(1, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.None })
				button(f, ok and "Learn" or why, ok and GOLD or GREY, function() if not Core.canTree(G, n) then return end; G.reincPoints -= n.tier; G.tree[n.id] = l + 1; if n.id == "mind" then G.insightMax = 50 + Core.treeB(G, "mind") end; changed(); build() end, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 24), TextSize = 12 })
			end end
		end
	end
	P.rebuild.reinctree = build; build()
end

-- ═════════════════════════════════ INVENTORY + ALCHEMY
function T.inventory()
	local p = panels.inventory
	local build
	build = function()
		wipe(p); title(p, "Inventory", nil); G.inventory = G.inventory or {}
		PA.banner(p, "inventory", 130)          -- v27
		local SECTIONS = { "All", "Pills", "Manuals", "Weapons", "Artifacts", "Boosts" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		if which == "Artifacts" then          -- v26: artifacts are part of the inventory
			G.artEq = G.artEq or {}; G.artBag = G.artBag or {}
			text(p, ("WORN   (%d spare in the bag, up to %d; past that the weakest melts for stones)"):format(#G.artBag, P.ART_MAX), 13, GOLD, BOLD)
			for _, sl in ipairs(Core.SLOTS) do
				local it = G.artEq[sl.id]; local c = card(p, it and rc(it.rarity) or nil, 10)
				text(c, sl.icon .. "  " .. sl.name .. "     " .. (it and it.name or "empty"), 14, it and rc(it.rarity) or DIM, BOLD)
				if it then text(c, P.artLine(it), 12, GREEN) end
			end
			if #G.artBag == 0 then text(p, "No spare artifacts. Forge them in the Arsenal.", 14, DIM) return end
			text(p, "SPARE", 13, GOLD, BOLD)
			local list = table.clone(G.artBag); table.sort(list, function(a, b) return P.artScore(a) > P.artScore(b) end)
			for _, it in ipairs(list) do
				local c = card(p, rc(it.rarity), 10); local r = row(c, 40)
				local cur = G.artEq[it.slot]; local better = not cur or P.artScore(it) > P.artScore(cur)
				text(r, it.name .. "   (" .. it.rarity .. ")" .. (better and "   BETTER" or ""), 14, rc(it.rarity), BOLD, { Size = U(1, -240, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
				text(r, P.artLine(it), 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -240, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
				button(r, "Wear", GOLD, function() P.equipArt(it); P.toast("Wearing " .. it.name, GREEN); changed(); build() end, { AnchorPoint = V2(1, 0.5), Position = U(1, -120, 0.5, 0), Size = U(0, 110, 0, 34) })
				button(r, "Melt", C3(150, 120, 90), function() local v = P.meltArt(it); P.toast("+" .. Core.fmt(v) .. " stones", GREEN); changed(); build() end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 34) })
			end
			return
		end
		if which == "Boosts" then
			local now, any = tick(), false
			for _, b in ipairs(G.activeBoosts or {}) do if b.endsAt > now then any = true; kv(card(p, nil, 10), b.name, "+" .. math.floor((b.qiMultBonus or 0) * 100) .. "% Qi    " .. Core.time(b.endsAt - now), GREEN) end end
			if not any then text(p, "No boost is running. Craft pills in Alchemy.", 14, DIM) end
			return
		end
		local stack, order = {}, {}
		for _, it in ipairs(G.inventory) do
			local ty = it.type or "special"
			if which == "All" or (which == "Pills" and (ty == "pill" or ty == "consumable")) or (which == "Manuals" and (ty == "manual" or ty == "special")) or (which == "Weapons" and ty == "weapon") then
				local k = it.id or it.name; if not stack[k] then stack[k] = { it = it, n = 0 }; table.insert(order, k) end; stack[k].n += 1
			end
		end
		if #order == 0 then text(p, "Nothing here yet. Battles and the story leave things behind.", 14, DIM) end
		for _, k in ipairs(order) do
			local s = stack[k]; local it = s.it; local ty = it.type or "special"
			local c = card(p, rc(it.rarity), 10); local r = row(c, 40)
			text(r, it.name .. (s.n > 1 and ("   x" .. s.n) or ""), 14, rc(it.rarity), BOLD, { Size = U(1, -140, 0, 20), AutomaticSize = Enum.AutomaticSize.None }); text(r, it.desc or ty, 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -140, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd })
			button(r, ty == "weapon" and "Absorb" or ty == "manual" and "Study" or "Use", GOLD, function()
				local d = it.data or {}
				if ty == "weapon" then
					if not G.weapon then P.toast("You need a weapon soul to absorb it into", RED) return end
					local xp = 15 * Core.rank(it.rarity) ^ 2; Core.addMastery(G, xp); P.toast("+" .. xp .. " weapon mastery", GREEN)
				else
					local did = false
					if (d.qiMultBonus or 0) > 0 then G.activeBoosts = G.activeBoosts or {}; local f = 1 + Core.abodeBonus(G, "pill"); table.insert(G.activeBoosts, { id = it.id, name = it.name, qiMultBonus = d.qiMultBonus * f, endsAt = tick() + (d.duration or 900) * f, desc = it.desc }); did = true end
					if d.permQiBonus then G.storyQi = math.clamp((G.storyQi or 0) + math.min(0.05, d.permQiBonus * 0.05), -0.5, 3); did = true end
					if d.permHpBonus then G.achHp = (G.achHp or 0) + math.min(0.05, d.permHpBonus); did = true end
					if d.permAtkBonus then G.achAtk = (G.achAtk or 0) + math.min(0.05, d.permAtkBonus); did = true end
					if d.permElBonus then G.storyQi = math.clamp((G.storyQi or 0) + 0.01, -0.5, 3); did = true end
					if not did then G.insight = math.min(G.insightMax or 50, (G.insight or 0) + 2) end
					P.toast("Used " .. it.name, GREEN)
				end
				for i, x in ipairs(G.inventory) do if x == it then table.remove(G.inventory, i) break end end
				changed(); build()
			end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 34) })
		end
		end
		for _, w in ipairs(SECTIONS) do if w ~= "All" then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	P.rebuild.inventory = build; build()
end
-- ═════════════════════════════════ ALCHEMY v2 (2026-12-15): ten herbs, a craft rank, success and quality rolls, a furnace,
-- hidden recipes found by experiment, and a herb market.
-- herb: name, tier, where it comes from, market price (x realm scale)
local HERBS = {
	{ "Spirit Herb", 1, "garden, forest, wild loops", 1 }, { "Fire Root", 1, "garden, forest, battle", 1.5 }, { "Ice Petal", 2, "garden, forest, caves", 2.5 }, { "Moon Lotus", 2, "story herbs, market", 3 }, { "Thunder Moss", 3, "story herbs, market", 5 },
	{ "Blood Ginseng", 3, "story herbs, market", 6 }, { "Void Essence", 4, "forest, ruins, story", 10 }, { "Star Sand", 4, "story herbs, rare", 14 }, { "Dragon Tear", 5, "forest, legendary drops", 25 }, { "Phoenix Plume", 5, "story herbs, very rare", 40 },
}
T.HERBS = HERBS
local function body(n) G.body = G.body or {}; for _ = 1, n do local st = ({ "strength", "agility", "endurance", "perception", "spiritRes", "qiAffinity" })[math.random(1, 6)]; G.body[st] = (G.body[st] or 1) + 1 end end
local function perm(x) G.storyQi = math.clamp((G.storyQi or 0) + x, -0.5, 3) end
-- { name, realm, ingredients, qi bonus, seconds, what it does, effect(q), difficulty 1-10, hidden }
local PILLS = {
	{ "Minor Qi Pill", 0, { ["Spirit Herb"] = 2 }, 0.5, 300, "+50% Qi", nil, 1 },
	{ "Fire Elixir", 1, { ["Fire Root"] = 2, ["Spirit Herb"] = 1 }, 0.8, 420, "+80% Qi", nil, 2 },
	{ "Body Tempering Pill", 1, { ["Fire Root"] = 2, ["Thunder Moss"] = 1 }, 0, 0, "+2 body stats (more at high quality)", function(q) body(math.max(1, math.floor(2 * q + 0.5))) end, 3 },
	{ "Frost Condensate", 2, { ["Ice Petal"] = 3 }, 0.4, 600, "+40% Qi, full vitality", function() G.hp = G.hpMax end, 2 },
	{ "Clear Mind Pill", 2, { ["Ice Petal"] = 1, ["Spirit Herb"] = 3 }, 0, 0, "+15 insight", function(q) G.insight = math.min(G.insightMax or 50, (G.insight or 0) + math.floor(15 * q)) end, 2 },
	{ "Moonlight Dew", 2, { ["Moon Lotus"] = 2, ["Ice Petal"] = 1 }, 0.6, 600, "+60% Qi, +5 insight", function(q) G.insight = math.min(G.insightMax or 50, (G.insight or 0) + math.floor(5 * q)) end, 3 },
	{ "Foundation Pill", 2, { ["Spirit Herb"] = 3, ["Moon Lotus"] = 1, ["Fire Root"] = 1 }, 0, 0, "+0.4% Qi, permanent", function(q) perm(0.004 * q) end, 4 },
	{ "Tribulation Pill", 3, { ["Fire Root"] = 2, ["Ice Petal"] = 2 }, 0, 0, "+12% next realm breakthrough", function(q) G.breakPill = (G.breakPill or 0) + 0.12 * q end, 4 },
	{ "Thunder Vein Pill", 3, { ["Thunder Moss"] = 2, ["Spirit Herb"] = 2 }, 0, 0, "+10 weapon mastery", function(q) if G.weapon then Core.addMastery(G, math.floor(10 * q)) end end, 4 },
	{ "Blood Ginseng Broth", 3, { ["Blood Ginseng"] = 1, ["Spirit Herb"] = 2 }, 0.9, 600, "+90% Qi, full vitality", function() G.hp = G.hpMax end, 4 },
	{ "Heart-Cleansing Pill", 4, { ["Moon Lotus"] = 2, ["Spirit Herb"] = 2 }, 0, 0, "+15 karma: washes a little of what you did", function(q) G.karma = math.clamp((G.karma or 0) + math.floor(15 * q), -250, 250) end, 5 },
	{ "Thousand Sense Pill", 5, { ["Star Sand"] = 1, ["Ice Petal"] = 2, ["Moon Lotus"] = 1 }, 0, 0, "+40 insight", function(q) G.insight = math.min(G.insightMax or 50, (G.insight or 0) + math.floor(40 * q)) end, 6 },
	{ "Void Catalyst", 5, { ["Void Essence"] = 2 }, 2, 180, "+200% Qi", nil, 6 },
	{ "Star Marrow Pill", 6, { ["Star Sand"] = 2, ["Dragon Tear"] = 1 }, 0, 0, "+1% Qi, permanent", function(q) perm(0.01 * q) end, 7 },
	{ "Dragon Marrow Pill", 8, { ["Dragon Tear"] = 1, ["Fire Root"] = 3 }, 1.2, 900, "+120% Qi", nil, 7 },
	{ "Nine-Turn Pill", 9, { ["Phoenix Plume"] = 1, ["Dragon Tear"] = 1, ["Star Sand"] = 2 }, 0, 0, "+25% next breakthrough, +2% Qi permanent", function(q) G.breakPill = (G.breakPill or 0) + 0.25 * q; perm(0.02 * q) end, 9 },
	{ "Supreme Pill", 10, { ["Dragon Tear"] = 2, ["Void Essence"] = 2, ["Spirit Herb"] = 4 }, 3, 900, "+300% Qi", nil, 9 },
	{ "Phoenix Rebirth Pill", 12, { ["Phoenix Plume"] = 2, ["Blood Ginseng"] = 2 }, 4, 900, "+400% Qi, full vitality", function() G.hp = G.hpMax end, 10 },
	-- hidden: found only by experiment
	{ "Blood Sacrifice Pill", 4, { ["Blood Ginseng"] = 1, ["Void Essence"] = 1, ["Fire Root"] = 1 }, 2.5, 240, "+250% Qi, -15 karma", function() G.karma = math.clamp((G.karma or 0) - 15, -250, 250) end, 5, true },
	{ "Dream of Ash", 2, { ["Fire Root"] = 1, ["Void Essence"] = 1, ["Moon Lotus"] = 1 }, 0, 0, "+4 body stats", function(q) body(math.floor(4 * q + 0.5)) end, 5, true },
	{ "Silent Thunder Elixir", 4, { ["Thunder Moss"] = 1, ["Ice Petal"] = 1, ["Star Sand"] = 1 }, 2, 300, "+200% Qi, +15 mastery", function(q) if G.weapon then Core.addMastery(G, math.floor(15 * q)) end end, 6, true },
	{ "Ghost Lotus Pill", 3, { ["Moon Lotus"] = 1, ["Void Essence"] = 1, ["Blood Ginseng"] = 1 }, 0, 0, "+30 insight, +1% Qi permanent, -5 karma", function(q) G.insight = math.min(G.insightMax or 50, (G.insight or 0) + 30); perm(0.01 * q); G.karma = math.clamp((G.karma or 0) - 5, -250, 250) end, 6, true },
	{ "Heaven-Defying Pill", 14, { ["Phoenix Plume"] = 1, ["Star Sand"] = 1, ["Thunder Moss"] = 1 }, 0, 0, "+5% Qi permanent, +40% next breakthrough", function(q) perm(0.05 * q); G.breakPill = (G.breakPill or 0) + 0.4 * q end, 10, true },
}
local QUAL = { { "Flawed", 0.7, C3(150, 140, 130) }, { "Common", 1, INK }, { "Fine", 1.35, C3(120, 200, 255) }, { "Perfect", 1.8, GOLD } }
local function A() G.alchemy = G.alchemy or { pillsCrafted = 0 }; local a = G.alchemy; a.ingredients = a.ingredients or {}; a.known = a.known or {}; a.xp = a.xp or 0; a.furnace = a.furnace or 1; a.failed = a.failed or 0; return a end
local function rankOf(xp) return math.min(10, 1 + math.floor(math.sqrt(xp / 12))) end
local function nextXp(r) return 12 * r * r end
local function chance(x) local a = A(); return math.clamp(0.92 - (x[8] - rankOf(a.xp)) * 0.12 + (a.furnace - 1) * 0.04, 0.12, 0.98) end
local function furnaceCost(l) return math.floor(150 * 3 ^ l * 2.2 ^ math.min(G.majorRealm or 0, 20)) end
local function herbPrice(h) return math.floor(h[4] * 40 * 2.2 ^ math.min(G.majorRealm or 0, 20)) end
local function craft(x)
	local a = A(); local f = 1 + Core.abodeBonus(G, "pill")
	for h, n in pairs(x[3]) do a.ingredients[h] -= n end
	if math.random() > chance(x) then
		a.failed += 1; a.xp += x[8]; P.toast("The furnace coughs black smoke. " .. x[1] .. " failed (+" .. x[8] .. " alchemy xp)", RED, 4); return
	end
	local r = math.random() + (rankOf(a.xp) - x[8]) * 0.06 + (a.furnace - 1) * 0.05
	local qi = r > 1.05 and 4 or r > 0.75 and 3 or r > 0.2 and 2 or 1
	local Q = QUAL[qi]
	a.pillsCrafted = (a.pillsCrafted or 0) + 1; a.xp += x[8] * 2; a.best = math.max(a.best or 0, qi)
	if x[4] > 0 then G.activeBoosts = G.activeBoosts or {}; table.insert(G.activeBoosts, { id = x[1], name = Q[1] .. " " .. x[1], qiMultBonus = x[4] * f * Q[2], endsAt = tick() + x[5] * f }) end
	if x[7] then x[7](Q[2]) end
	P.toast(Q[1]:upper() .. "  " .. x[1] .. " taken", Q[3], 4)
end
function T.alchemy()
	local p = panels.alchemy
	local build
	build = function()
		wipe(p); local a = A(); local f = 1 + Core.abodeBonus(G, "pill"); local rk = rankOf(a.xp)
		title(p, "Alchemy", "Rank " .. rk .. "     pills " .. (a.pillsCrafted or 0) .. "     failed " .. a.failed .. "     furnace " .. a.furnace .. "     house x" .. ("%.2f"):format(f))
		do local c = card(p, nil, 10); local nx = rk < 10 and nextXp(rk) or a.xp; text(c, ("Alchemy rank %d   %d / %d xp"):format(rk, a.xp, nx), 13, INK, BOLD); bar(c, GOLD).Size = U(math.clamp(a.xp / math.max(1, nx), 0, 1), 0, 1, 0); text(c, "Each pill has a difficulty. Rank above it means fewer failures and better quality: Flawed, Common, Fine, Perfect.", 12, DIM) end
		local g = grid(card(p, nil, 10), 150, 22)
		for _, h in ipairs(HERBS) do local n = a.ingredients[h[1]] or 0; text(g, h[1] .. "  " .. n, 12, n > 0 and GREEN or DIM, BOLD) end
		local SECTIONS = { "Recipes", "Experiment", "Herbs", "Furnace" }          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		if which == "Recipes" then
			for _, x in ipairs(PILLS) do
				if x[9] and not a.known[x[1]] then continue end
				local ok = (G.majorRealm or 0) >= x[2]; local cost = {}
				for h, n in pairs(x[3]) do if (a.ingredients[h] or 0) < n then ok = false end; table.insert(cost, n .. " " .. h) end
				local k = card(p, ok and C3(110, 150, 110) or nil, 10); local r = row(k, 58)
				text(r, (x[9] and "SECRET  " or "") .. x[1] .. "    " .. x[6], 14, x[9] and GOLD or INK, BOLD, { Size = U(1, -130, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
				text(r, table.concat(cost, ", ") .. (x[5] > 0 and ("    " .. Core.time(x[5] * f)) or ""), 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -130, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
				text(r, ("difficulty %d     success %d%%"):format(x[8], math.floor(chance(x) * 100)), 11, x[8] > rk and RED or GREEN, BOLD, { Position = U(0, 0, 0, 39), Size = U(1, -130, 0, 16), AutomaticSize = Enum.AutomaticSize.None })
				button(r, (G.majorRealm or 0) < x[2] and ("Realm " .. x[2] + 1) or "Craft", ok and GREEN or GREY, function()
					if not ok then return end
					craft(x); changed(); build()
				end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 34) })
			end
			local hid, found = 0, 0; for _, x in ipairs(PILLS) do if x[9] then hid += 1; if a.known[x[1]] then found += 1 end end end
			text(p, ("Secret recipes found: %d / %d. Try three herbs together under Experiment."):format(found, hid), 12, GOLD)
		elseif which == "Experiment" then
			local c = card(p, GOLD, 12); text(c, "Throw three different herbs into the furnace. A true combination becomes a secret recipe. A false one still teaches you something.", 13, INK)
			a.pick = a.pick or {}
			local gg = grid(c, 150, 30)
			for _, h in ipairs(HERBS) do
				local on = table.find(a.pick, h[1]); local n = a.ingredients[h[1]] or 0
				button(gg, h[1] .. " (" .. n .. ")", on and GOLD or (n > 0 and C3(70, 64, 92) or GREY), function()
					local i = table.find(a.pick, h[1]); if i then table.remove(a.pick, i) elseif #a.pick < 3 and n > 0 then table.insert(a.pick, h[1]) end; build()
				end, { TextSize = 11 })
			end
			text(c, "In the furnace: " .. (#a.pick > 0 and table.concat(a.pick, " + ") or "nothing yet"), 13, GOLD, BOLD)
			button(c, #a.pick == 3 and "LIGHT THE FURNACE" or "Pick three herbs", #a.pick == 3 and GOLD or GREY, function()
				if #a.pick < 3 then return end
				for _, h in ipairs(a.pick) do if (a.ingredients[h] or 0) < 1 then a.pick = {}; build() return end end
				for _, h in ipairs(a.pick) do a.ingredients[h] -= 1 end
				local set = {}; for _, h in ipairs(a.pick) do set[h] = true end
				local hit, best = nil, 0
				for _, x in ipairs(PILLS) do if x[9] then local n, m = 0, 0; for h in pairs(x[3]) do m += 1; if set[h] then n += 1 end end; if n == m and m == 3 then hit = x end; best = math.max(best, n) end end
				a.pick = {}; a.xp += 3
				if hit and not a.known[hit[1]] then a.known[hit[1]] = true; P.toast("SECRET RECIPE: " .. hit[1], GOLD, 6); ctx.addLog("Alchemy: discovered " .. hit[1])
				elseif hit then P.toast("You already know this one: " .. hit[1], DIM, 4)
				else P.toast(best >= 2 and "Two of those wanted each other. The third did not." or "Nothing takes. The smoke smells of failure (+3 xp)", best >= 2 and GOLD or DIM, 5) end
				changed(); build()
			end, { Size = U(1, 0, 0, 40) })
		elseif which == "Herbs" then
			for _, h in ipairs(HERBS) do
				local k = card(p, nil, 10); local r = row(k, 40); local n = a.ingredients[h[1]] or 0; local pr = herbPrice(h)
				text(r, h[1] .. "   tier " .. h[2] .. "   have " .. n, 14, INK, BOLD, { Size = U(1, -240, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
				text(r, "From: " .. h[3], 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -240, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
				local canBuy = h[2] <= 3 and (G.spiritStones or 0) >= pr
				button(r, h[2] <= 3 and ("Buy  " .. Core.fmt(pr)) or "Not sold", canBuy and GOLD or GREY, function()
					if not canBuy then return end; G.spiritStones -= pr; a.ingredients[h[1]] = (a.ingredients[h[1]] or 0) + 1; changed(); build()
				end, { AnchorPoint = V2(1, 0.5), Position = U(1, -118, 0.5, 0), Size = U(0, 110, 0, 34), TextSize = 12 })
				button(r, "Sell  " .. Core.fmt(math.floor(pr * 0.4)), n > 0 and GREEN or GREY, function()
					if (a.ingredients[h[1]] or 0) < 1 then return end; a.ingredients[h[1]] -= 1; G.spiritStones = (G.spiritStones or 0) + math.floor(pr * 0.4); changed(); build()
				end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 34), TextSize = 12 })
			end
		else
			local c = card(p, nil, 12); text(c, "Furnace level " .. a.furnace .. " / 6", 16, INK, BOLD)
			text(c, ("Each level: +4%% success and better quality. Now: +%d%% success."):format((a.furnace - 1) * 4), 12, DIM)
			if a.furnace < 6 then
				local cost = furnaceCost(a.furnace); local ok = (G.spiritStones or 0) >= cost
				button(c, "Upgrade furnace  " .. Core.fmt(cost) .. " stones", ok and GOLD or GREY, function() if (G.spiritStones or 0) < cost then return end; G.spiritStones -= cost; a.furnace += 1; P.toast("Furnace level " .. a.furnace, GOLD); changed(); build() end, { Size = U(1, 0, 0, 40) })
			end
			text(c, "Best pill quality so far: " .. (a.best and QUAL[a.best][1] or "none"), 12, a.best and QUAL[a.best][3] or DIM)
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	P.rebuild.alchemy = build; build()
end

-- ═════════════════════════════════ SECRETS (the library): real hidden rules of the game, found by living, opened with insight
local SEC = {
	{ "On Breath", {
		{ "The held key", "Cultivate 200 times", function() return (G.counters and G.counters.cultivate or 0) >= 200 end, "Hold C anywhere to keep cultivating. It never misses the moment the button returns." },
		{ "The floor under talent", "Reincarnate once", function() return (G.reincarnations or 0) >= 1 end, "Talent is rolled again each life, but its effect grows slower and slower. A perfect talent is worth about sixteen times a poor one, and a full house is worth more." },
		{ "The patience of heaven", "Fail a tribulation", function() return (G.breakPity or 0) >= 1 or (G.majorRealm or 0) >= 6 end, "Every failed tribulation adds 8% to the next, and it does not fade until you succeed. Failing on purpose at a low cost is a real strategy." },
		{ "Insight is a shield", "Reach 40 insight", function() return (G.insight or 0) >= 40 end, "Full insight is worth 12% on a tribulation. Spend it on secrets only after you have broken through." },
		{ "Resonance", "Collect 5 elements", function() return #(G.elements or {}) >= 5 end, "Only your BEST element decides resonance. Every other element still adds Qi, and duplicates add a quarter." } } },
	{ "On Roads", {
		{ "The closed door", "Close a choice with an instant", function() for _, v in pairs(G.storyProg or {}) do if type(v) == "table" and next(v.closed or {}) then return true end end end, "An instant can only close a choice when three or more exist. In two-choice chapters you are always safe." },
		{ "The third decision", "Finish one personal arc", function() return G.arcSeen and next(G.arcSeen) ~= nil end, "A personal arc may interrupt you after every second decision. The best one that fits you is chosen, so changing your alignment changes your next chapter." },
		{ "One vow", "Choose a Road", function() for f in pairs(G.flags or {}) do if tostring(f):match("^rd_") then return true end end end, "Roads open at the second realm and are exclusive for the whole life. The reckoning at the eighth realm only offers the way you took." },
		{ "The shape of a life", "Do 20 deeds", function() local n = 0 for _, v in pairs(G.deeds or {}) do n += v end return n >= 20 end, "Fates open at the thirteenth realm and need one kind of deed done often. Only the first one you accept is yours." },
		{ "They remember", "Rebirth with a fate", function() for f in pairs(G.flags or {}) do if tostring(f):match("^past_") then return true end end end, "A fate from a past life leaves shrines. Finding one gives permanent Qi." },
		{ "Extremes", "Reach Saintly or Demonic", function() return math.abs(Core.align(G.karma).rank) >= 5 end, "Good and evil give the same Qi, two percent per rank. Neutral gives none. Choices of twenty karma or more are closed to those deep on the other side." } } },
	{ "On Power", {
		{ "The last refinement", "Refine to +5", function() return Core.weaponData(G).refine >= 5 end, "Each failed refinement adds 6% to the next. The forge in your house adds both power and chance." },
		{ "Third form", "Weapon mastery 10", function() return Core.weaponData(G).mastery >= 10 end, "The third form of every ultimate opens at mastery 25. Weapons found in battle can be absorbed for mastery: a Legendary is worth over fifty presses." },
		{ "Blood wakes", "Own an Epic bloodline", function() return Core.bloodRank(G) >= 4 end, "Awakening lasts 60 seconds and multiplies after everything else. Use it with a pill and a full Qi pill stack." },
		{ "Both halves", "Reach harmony 3", function() return (G.hybridLevel or 0) >= 3 end, "A hybrid fed evenly grows twice as fast as one fed on one side. Story instants for hybrids feed the weaker half by themselves." },
		{ "Kin", "Have a clan and a weapon", function() return G.clan and G.weapon end, "If your clan's weapon type matches your weapon soul, the clan bonus rises. It is worth rerolling the smaller of the two." } } },
	{ "On Wealth", {
		{ "The honest streak", "Work mastery 5", function() return Core.work(G).level >= 5 end, "Jobs finished within 90 seconds of each other build a streak, up to +50% pay. Auto work keeps it alive while you read." },
		{ "Compound stones", "Meridian 10", function() return (G.meridians or 0) >= 10 end, "Meridians grow a little faster than they look: each rank adds more than the last. Cheap early, and never wasted by rebirth." },
		{ "Sleep", "Build a bamboo grove", function() return Core.Life.yard(G).grove == true end, "Eight hours of absence count, but only for Spirit Stones. Qi never grows by itself: it is only ever cultivated." },
		{ "The cap of the house", "Own a Timber Courtyard", function() return Core.abode(G).level >= 3 end, "Nothing built in a yard is ever lost. A bigger house only gives it more room, and better things to stand beside." },
		{ "Contribution", "Join a sect", function() return T.sectInfo() ~= nil end, "Claiming every daily duty pays 30 extra and raises the streak, which raises all duty rewards by 5% a day up to ten days." } } },
	{ "Forbidden", {
		{ "The Unnamed", "Walk three paths", function() local w = Core.Life.walked(G); return #w >= 3 end, "A walker of three paths can evolve a two-path hybrid into the Tri-Path Sovereign without losing harmony." },
		{ "The gap in heaven", "Own a Divine bloodline", function() return Core.bloodRank(G) >= 9 end, "The first failed tribulation of each realm costs a Divine bloodline nothing at all." },
		{ "What fire keeps", "Enter Nirvana", function() return (G.nirvanas or 0) >= 1 end, "Nirvana burns what you own, not what you are: meridians, techniques, secrets, work and fates remain, and there are stories only ash can read." },
		{ "The player", "Open twenty secrets", function() local n = 0 for _ in pairs(G.secrets or {}) do n += 1 end return n >= 20 end, "Xian knows there is someone holding the one who holds the sword. In the next life, when the white light comes, listen to the first sentence again." } } },
}
-- v14: a sealed secret shows only its hint name. The requirement is never written; the name is the clue.
local HINT = {
	{ "The Calloused Palm", "The Second Cradle", "The Scorched Attempt", "A Mind Filled to the Brim", "Five Colours of Heaven" },
	{ "The Door You Shut", "A Story Only Yours", "The Vow at the Fork", "Twenty Footprints", "A Fate Carried Over", "The Far End of the Scale" },
	{ "Five Times Through the Fire", "The Weapon That Knows Your Hand", "Blood of Rare Colour", "Two Rivers, One Bed", "Family and Steel" },
	{ "The Seasoned Labourer", "Ten Opened Channels", "Rustling in the Yard", "Beams of Timber", "Robes of a Sect" },
	{ "Feet on Three Roads", "Blood of the Heavens", "What Rises From Ash", "The Twentieth Page" },
}
function T.secretCount() local n, t = 0, 0; for i, s in ipairs(SEC) do for j in ipairs(s[2]) do t += 1; if G.secrets and G.secrets[i .. "_" .. j] then n += 1 end end end return n, t end
function T.library()
	local p = panels.library
	local build
	build = function()
		wipe(p); G.secrets = G.secrets or {}
		local n, t = T.secretCount()
		title(p, "Hall of Secrets", "True things about this world that nobody tells you. Each sealed page shows only a name. Live what it hints at, then pay insight to understand it.")
		local c = card(p, GOLD, 12); kv(c, "Understood", n .. " / " .. t, GOLD); kv(c, "Comprehension", ("Qi +%d%%"):format(n * 2), GREEN); kv(c, "Insight", math.floor(G.insight or 0) .. " / " .. (G.insightMax or 50)); bar(c, GOLD, 8).Size = U(n / t, 0, 1, 0)
		for i, s in ipairs(SEC) do
			text(p, s[1], 16, INK, BOLD)
			for j, x in ipairs(s[2]) do
				local k = i .. "_" .. j
				local okk, met = pcall(x[3]); met = okk and met
				local got = G.secrets[k]
				local cost = 4 + i * 2
				local cc = card(p, got and GOLD or met and GREEN or nil, 11)
				local hint = (HINT[i] and HINT[i][j]) or "A sealed page"
				text(cc, got and x[1] or hint, 15, got and GOLD or met and INK or DIM, BOLD)
				text(cc, got and x[4] or met and "You have lived this. Spend insight to understand it." or "Sealed. Its name is the only clue.", 13, got and INK or met and GREEN or DIM)
				if met and not got then button(cc, "UNDERSTAND     " .. cost .. " insight", (G.insight or 0) >= cost and GOLD or GREY, function() if (G.insight or 0) < cost then P.toast("Not enough insight", RED) return end; G.insight -= cost; G.secrets[k] = true; P.toast("You understand: " .. x[1], GOLD); changed(); build() end) end
			end
		end
	end
	P.rebuild.library = build; build()
end

-- ═════════════════════════════════ STATS: one page, no duplicates
function T.stats()
	local p = panels.stats
	local build
	build = function()
		wipe(p)
		local total, L = Core.breakdown(G, P.extra()); total *= P.artBonus("qi", 1)
		title(p, "Cultivator", nil)
		fold(p, "Scroll of realms", function(b) task.spawn(function() require(RS:WaitForChild("XianRealmArt")).scroll(ctx, b, K) end) end)
		local a = Core.align(G.karma)
		local c = card(p, nil, 14)
		kv(c, "Realm", (ctx.MAJOR_REALMS[(G.majorRealm or 0) + 1] or { name = "?" }).name .. ", " .. (ctx.MINOR_STAGES[(G.minorRealm or 0) + 1] or "")); kv(c, "Path", (G.hybridPath and Core.HYBRIDS[G.hybridPath] and Core.HYBRIDS[G.hybridPath].name) or (G.path or "none"):gsub("^%l", string.upper)); kv(c, "Alignment", a.name .. ("  (%+d)"):format(a.rank), Color3.fromRGB(a.col[1], a.col[2], a.col[3]))
		kv(c, "Talent", Core.fmt(G.talent or 1) .. " / 10K"); kv(c, "Vitality", Core.fmt(G.hp or 0) .. " / " .. Core.fmt(G.hpMax or 0)); local ok, atk = pcall(function() return require(RS.XianCombat).getPlayerAtk(G) end); kv(c, "Attack in battle", ok and Core.fmt(atk) or "?"); kv(c, "Realm breakthrough", ("%.0f%%"):format(Core.breakChance(G) * 100)); kv(c, "Luck", ("%+.0f%%"):format(Core.luck(G) * 100)); kv(c, "Lives / Nirvanas", ((G.reincarnations or 0) + 1) .. " / " .. (G.nirvanas or 0))
		text(p, "Qi multiplier     x" .. Core.fmt(total), 18, C3(130, 235, 235), BOLD); text(p, "About " .. math.max(1, math.ceil(Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) / Core.gain(G, total))) .. " presses per stage. Everything below multiplies.", 13, DIM)
		text(p, ("You cultivate %.1f times as fast as an ordinary cultivator of your realm."):format(Core.speed(G, total)), 13, Core.speed(G, total) >= 1 and C3(130, 235, 180) or DIM, BOLD)
		text(p, "The body can only take in so much: twice the bonuses is a third faster, ten times is 2.6 times as fast. Pills and surges count in full.", 12, DIM)
		do          -- v28: the breakdown in groups (what you were born with, what you trained, what you lived, where you belong, boosts)
			local f = P.artBonus("qi", 1); if f > 1 then table.insert(L, { name = "Artifacts", mult = f }) end
			local GROUPS = {
				{ "Born with", { "Talent", "Bloodline", "Blood awakening", "Constitution", "Affinity", "Traits", "Hybrid lineage", "Path" } },
				{ "Trained", { "Body", "Meridian", "Techniques", "Path tree", "Work mastery", "Old stone", "Elements", "Weapon soul" } },
				{ "Lived", { "Story deeds", "Quests", "Secrets", "Alignment", "Demonic taint", "Reincarnation", "Nirvana", "grudge" } },
				{ "Where you belong", { "Sect", "Clan", "Abode" } },
				{ "Boosts", { "Pills", "Qi Surge", "Artifacts" } },
			}
			local gl = {}; for i = 1, #GROUPS + 1 do gl[i] = {} end
			for _, x in ipairs(L) do
				local gi = #GROUPS + 1
				for _, i in ipairs({ 2, 1, 3, 4, 5 }) do for _, w in ipairs(GROUPS[i][2]) do if x.name:find(w, 1, true) then gi = i break end end; if gi <= #GROUPS then break end end          -- "Path tree" before "Path"
				table.insert(gl[gi], x)
			end
			for i = 1, #GROUPS + 1 do
				local items = gl[i]
				if #items > 0 then
					local prod = 1; for _, x in ipairs(items) do prod *= x.mult end
					local d = card(p, nil, 14)
					kv(d, (GROUPS[i] and GROUPS[i][1] or "Other"):upper(), ("x%.2f"):format(prod), C3(130, 235, 235))
					table.sort(items, function(x, y) return x.mult > y.mult end)
					for _, x in ipairs(items) do kv(d, "   " .. x.name, ("x%.2f"):format(x.mult), x.mult >= 1 and GREEN or RED) end
				end
			end
		end
		pcall(function() require(RS:WaitForChild("XianMind")).card(p, ctx, build) end)          -- v28 phase B: who you are
		do local wok, we = pcall(function() require(RS:WaitForChild("XianWill")).card(p, ctx) end); if not wok then warn("XianWill.card: " .. tostring(we)) end end          -- v28 part 46: Will
		do          -- v16: the people of your road, and the marks your choices left
			local NAMES = { pebble = "Pebble, the gate orphan", huo = "Old Huo, the burned alchemist", lan = "Lan Qiu, the disgraced sword", zhou = "Zhou the Third, merchant heir", monk = "Brother Nothing, the blind monk", ash = "Ash-Mother, keeper of lost children" }
			local any = false
			local pc = card(p, nil, 14); text(pc, "People of your road", 16, INK, BOLD)
			for _, id in ipairs({ "pebble", "huo", "lan", "zhou", "monk", "ash" }) do
				local n = G.npcs and G.npcs[id]
				if n and n.met then
					any = true
					local b = n.bond or 0
					local state = n.dead and "Dead, by your hand" or (n.stage or 1) > 3 and "Their story with you is told" or ("Chapter " .. (n.stage or 1) .. " of 3")
					local feel = n.dead and "" or b >= 5 and "devoted" or b >= 2 and "warm" or b >= 0 and "wary" or "bitter"
					kv(pc, NAMES[id], state .. (feel ~= "" and ("  |  " .. feel) or ""), n.dead and RED or b >= 2 and GREEN or b < 0 and C3(255, 150, 90) or INK)
				end
			end
			if not any then text(pc, "Nobody yet. The road is full of people; some choices on the Journey lead to them, and they can change everything.", 12, DIM) end
			local MARKS = { f_debt = "Unpaid debts follow you", f_falsename = "You travel under a false name", f_vow = "You swore a vow to the sky", f_grudge = "You settled a grudge in blood", f_kindness = "Strangers remember your kindness", f_thief = "You stole a manual", f_dog = "A stray dog follows you", f_carried = "You carried a stranger", f_liar = "You spread lies", f_unseen = "You leave no trace", dk_ledger = "You carry the Red Ledger", dk_sovereign = "You are a demon sovereign", dk_atoned = "You are seeking atonement", dk_shadow = "You sold your shadow", dk_ghostwed = "You married a ghost", dk_pig = "You raise a spirit pig", dk_cult = "You founded a cult", killed_someone = "Blood on your hands" }
			local ms = {}; for f, t in pairs(MARKS) do if G.flags and G.flags[f] then table.insert(ms, t) end end
			if #ms > 0 then table.sort(ms); local mc = card(p, nil, 14); text(mc, "Marks you carry", 16, INK, BOLD); text(mc, table.concat(ms, NL), 13, DIM); text(mc, "The road brings marks back. Expect to meet them again.", 11, GOLD) end
		end
		if #(G.constitution or {}) > 0 then text(p, "Constitutions", 16, INK, BOLD); for _, x in ipairs(G.constitution) do local k = card(p, nil, 10); text(k, x.name, 14, rc(x.rarity), BOLD); text(k, x.desc or "", 12, DIM) end end
	end
	P.rebuild.stats = build; build()
end
-- ═════════════════════════════════ RANKS
local lbData, lbHook = {}, false
function T.leaderboard()
	local p = panels.leaderboard
	local CATS = { { "realm", "Realm" }, { "reinc", "Rebirths" }, { "nirvana", "Nirvanas" }, { "donators", "Supporters" } }
	local names = {}; for i, c in ipairs(CATS) do names[i] = c[2] end
	local build
	build = function()
		wipe(p); title(p, "Ranks", "The top twenty of every server. Refreshed every ten minutes.")
		local SECTIONS = names          -- v26: no tabs inside a tab; every section is drawn one under another
		local function section(which)
		local id = "realm"; for _, c in ipairs(CATS) do if c[2] == which then id = c[1] end end
		local list = lbData[id] or {}
		if #list == 0 then text(p, "Nobody stands here yet.", 14, DIM) end
		for i, e in ipairs(list) do
			local me = e.name == Players.LocalPlayer.Name
			local c = card(p, me and GOLD or nil, 10); local r = row(c, 20)
			local col = i == 1 and GOLD or i == 2 and C3(205, 210, 220) or i == 3 and C3(205, 140, 85) or DIM
			text(r, tostring(i), 14, col, BOLD, { Size = U(0, 34, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
			text(r, e.name or "?", 14, me and GOLD or INK, BOLD, { Position = U(0, 40, 0, 0), Size = U(0.55, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
			local v = id == "realm" and (((ctx.MAJOR_REALMS[math.floor((tonumber(e.value) or 0) / 15) + 1] or {}).name or "?") .. ", " .. (ctx.MINOR_STAGES[(tonumber(e.value) or 0) % 15 + 1] or "")) or id == "donators" and (Core.fmt(tonumber(e.value) or 0) .. " R$") or Core.fmt(tonumber(e.value) or 0)
			text(r, v, 14, col, BOLD, { AnchorPoint = V2(1, 0), Position = U(1, 0, 0, 0), Size = U(0.4, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
		end
		end
		for _, w in ipairs(SECTIONS) do if true then text(p, string.upper(w), 15, GOLD, BOLD); section(w) end end
	end
	if not lbHook then
		lbHook = true
		local ev = RS:FindFirstChild("LeaderboardUpdate"); if ev then ev.OnClientEvent:Connect(function(d) lbData = d or {}; if p.Visible then build() end end) end
		local get = RS:FindFirstChild("GetLeaderboard")
		if get then task.spawn(function() for _, c in ipairs(CATS) do local ok, d = pcall(function() return get:InvokeServer(c[1]) end); if ok and d then lbData[c[1]] = lbData[c[1]] or d end end; if p.Visible then build() end end) end
	end
	P.rebuild.leaderboard = build; build()
end

function T.updates()
	local p = panels.updates
	local build
	build = function()
		wipe(p); title(p, "Updates", nil)
		for _, u in ipairs(T.LOG) do local c = card(p, nil, 14); text(c, u[1], 17, GOLD, BOLD); for i = 2, #u do text(c, u[i], 13, INK) end end
	end
	P.rebuild.updates = build; build()
end
T.LOG = require(RS:WaitForChild("XianUpdates")).LOG          -- v23: the log lives in XianUpdates and is read from the title screen
-- ═════════════════════════════════ WORK: board only (the upgrade list moved to Meridians)
function T.build(c, shared)
	ctx, G, panels, Shared = c, c.G, c.tabPanels, shared
	wipe(panels.jobs); P.work()
	for _, n in ipairs({ "gacha", "sect", "quest", "incomeugrade", "reincarnation", "reinctree", "inventory", "alchemy", "library", "stats", "leaderboard", "updates" }) do
		local ok, e = pcall(T[n]); if not ok then warn("XianTabs " .. n .. ": " .. tostring(e)) end
	end
end
return T
