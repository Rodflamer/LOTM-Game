-- XianPanels v11: the rebuilt tabs (Abode, Arsenal, Sect duties, Stones, Work, Hybrid, Stats, Bloodline), toasts, hotkeys,
-- offline gains, goal tracker, tutorial. Built by XianGame3 after XianGame2 has finished. Nothing here runs every frame:
-- each panel refreshes when it is opened, when you press something in it, or once a second while it is on screen.
local RS = game:GetService("ReplicatedStorage")
local UIS, Tween, Players = game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("Players")
local Core = require(RS:WaitForChild("XianCore"))
local Life = require(RS:WaitForChild("XianLife")); Life.attach(Core); Core.Life = Life
local P = {}
local ctx, G, C, panels
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK, CARD = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(21, 19, 30)
local NL = string.char(10)

-- ═══════════════════════════════════════════════ small UI kit
local function mk(cls, par, props) local o = Instance.new(cls); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = par; return o end
local function round(o, r) mk("UICorner", o, { CornerRadius = UDim.new(0, r or 8) }); return o end
local function line(o, col, t) return mk("UIStroke", o, { Color = col or C3(60, 50, 84), Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function grad(o, a, b, rot) return mk("UIGradient", o, { Color = ColorSequence.new(a, b), Rotation = rot or 90 }) end
-- v26: every tab's text is drawn larger. The player's A-/A+ setting (G.world.ui.text, shared with the Journey tab) scales it; the default is 1.15.
local function tscale() local u = G and type(G.world) == "table" and G.world.ui; return (u and tonumber(u.text)) or 1.15 end
local function text(par, s, size, col, font, p)
	local t = mk("TextLabel", par, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = font or REG, TextSize = math.floor((size or 14) * tscale() + 0.5), LineHeight = 1.1, TextColor3 = col or INK, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Text = s })
	for k, v in pairs(p or {}) do t[k] = v end
	return t
end
local function card(par, col, padn)
	local f = round(mk("Frame", par, { BackgroundColor3 = CARD, BorderSizePixel = 0, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }), 10)
	line(f, col or C3(44, 40, 58), col and 1.4 or 1)
	local n = padn or 12
	mk("UIPadding", f, { PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n), PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n) })
	mk("UIListLayout", f, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	return f
end
local function row(par, h) local f = mk("Frame", par, { BackgroundTransparency = 1, Size = U(1, 0, 0, h) }); return f end
local function bar(par, col, h)
	local t = round(mk("Frame", par, { BackgroundColor3 = C3(28, 22, 44), BorderSizePixel = 0, Size = U(1, 0, 0, h or 8) }), 4)
	local f = round(mk("Frame", t, { BackgroundColor3 = col, BorderSizePixel = 0, Size = U(0, 0, 1, 0) }), 4)
	return f
end
local function button(par, s, col, fn, p)
	local b = round(mk("TextButton", par, { BackgroundColor3 = col:Lerp(C3(0, 0, 0), 0.45), BorderSizePixel = 0, AutoButtonColor = false, Size = U(1, 0, 0, 36), Font = BOLD, TextSize = math.floor(13 * tscale() + 0.5), TextColor3 = Color3.new(1, 1, 1), Text = s, TextWrapped = true }), 7)
	line(b, col, 1.2)
	for k, v in pairs(p or {}) do b[k] = v end
	b.MouseEnter:Connect(function() Tween:Create(b, TweenInfo.new(0.1), { BackgroundColor3 = col:Lerp(C3(0, 0, 0), 0.25) }):Play() end)
	b.MouseLeave:Connect(function() Tween:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = col:Lerp(C3(0, 0, 0), 0.45) }):Play() end)
	if fn then b.MouseButton1Click:Connect(fn) end
	return b
end
local function wipe(panel) for _, c in ipairs(panel:GetChildren()) do if not (c:IsA("UIListLayout") or c:IsA("UIPadding")) then c:Destroy() end end end
local function head(panel, a, b, col)
	text(panel, (a:lower():gsub("^%l", string.upper):gsub(" %l", string.upper)), 22, INK, BOLD)
	if b then text(panel, b, 13, DIM, REG) end
end
local function rarityCol(r) return (ctx.XianData.RARITY_COLORS and ctx.XianData.RARITY_COLORS[r]) or C3(180, 180, 180) end
local live = {}          -- tab id -> refresh fn, run once a second while that tab is visible
local function changed() pcall(ctx.recalcMult); pcall(ctx.recalcHp); pcall(ctx.updateSidebar); pcall(ctx.saveG) end

-- ═══════════════════════════════════════════════ toasts
local toastHost
function P.toast(s, col, life)
	if G and G.flags and G.flags.quiet and col ~= RED then return end
	if not toastHost then
		local sg = mk("ScreenGui", Players.LocalPlayer.PlayerGui, { Name = "XianToasts", ResetOnSpawn = false, DisplayOrder = 60, IgnoreGuiInset = true })
		toastHost = mk("Frame", sg, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 62), Size = U(0, 360, 0, 300) })
		mk("UIListLayout", toastHost, { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center })
	end
	local n = 0; for _, c in ipairs(toastHost:GetChildren()) do if c:IsA("CanvasGroup") then n += 1; if n > 4 then c:Destroy() end end end
	local g = round(mk("CanvasGroup", toastHost, { BackgroundColor3 = C3(14, 10, 24), BackgroundTransparency = 0.05, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1 }), 8)
	line(g, col or GOLD, 1.4)
	mk("UIPadding", g, { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
	text(g, s, 13, col or INK, BOLD, { TextXAlignment = Enum.TextXAlignment.Center })
	Tween:Create(g, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
	task.delay(life or 3.2, function() if g.Parent then Tween:Create(g, TweenInfo.new(0.3), { GroupTransparency = 1 }):Play(); task.wait(0.32); g:Destroy() end end)
end

-- ═══════════════════════════════════════════════ ABODE: the house is drawn, and grows with every tier
local PAL = { { C3(120, 92, 58), C3(176, 146, 84) }, { C3(116, 128, 70), C3(150, 168, 88) }, { C3(112, 74, 52), C3(140, 60, 48) }, { C3(112, 112, 120), C3(76, 84, 110) }, { C3(60, 132, 104), C3(44, 170, 130) },
	{ C3(170, 178, 200), C3(90, 120, 190) }, { C3(150, 120, 190), C3(110, 70, 190) }, { C3(214, 176, 92), C3(190, 70, 60) }, { C3(236, 226, 196), C3(230, 170, 60) }, { C3(250, 240, 255), C3(150, 110, 255) } }
local function block(par, x, y, w, h, col, z, r, rot)          -- x,y = centre bottom, in fractions of a 100 x 60 stage
	local f = mk("Frame", par, { AnchorPoint = V2(0.5, 1), Position = U(x / 100, 0, y / 60, 0), Size = U(w / 100, 0, h / 60, 0), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z or 2, Rotation = rot or 0 })
	if r then round(f, r) end
	return f
end
P.HOUSE_ART = { "rbxassetid://101979426800256", "rbxassetid://90818187209323", "rbxassetid://118387687291854", "rbxassetid://103803601242775", "rbxassetid://135851813498709", "rbxassetid://139599835457518", "rbxassetid://77390425549737", "rbxassetid://105294604596175", "rbxassetid://119790086045321", "rbxassetid://90670491237101" }          -- v25: tier -> rbxassetid. A painted house replaces the drawn one; the yard you build still stands in front
function P.drawHouse(par, tier, h, low)          -- low: the house stands back and leaves a yard in front
	local art = P.HOUSE_ART[tier]
	if art then
		local s = round(mk("Frame", par, { Size = U(1, 0, 0, h or 190), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ClipsDescendants = true }), 10)
		local img = mk("ImageLabel", s, { AnchorPoint = V2(0.5, 0.5), Position = U(0.49, 0, 0.5, 0), Size = U(1.1, 0, 1.1, 0), BackgroundTransparency = 1, Image = art, ScaleType = Enum.ScaleType.Crop, ZIndex = 1 })
		game:GetService("TweenService"):Create(img, TweenInfo.new(18, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(0.51, 0, 0.49, 0), Size = U(1.16, 0, 1.16, 0) }):Play()
		local fl = mk("Frame", s, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0.45, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 })
		mk("UIGradient", fl, { Rotation = 90, Transparency = NumberSequence.new(1, 0.35) })          -- a darker foreground so the yard reads
		return s
	end
	local s = round(mk("Frame", par, { Size = U(1, 0, 0, h or 190), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }), 10)
	local night = tier >= 7
	grad(s, night and C3(26, 14, 60) or C3(58, 74, 128), tier >= 9 and C3(190, 130, 220) or tier >= 5 and C3(240, 190, 170) or C3(206, 176, 140), 90)
	local wall, roof = PAL[tier][1], PAL[tier][2]
	local moon = block(s, 82, 20, 9, 15, C3(255, 244, 214), 1, 99); moon.SizeConstraint = Enum.SizeConstraint.RelativeYY; moon.Size = U(0.22, 0, 0.22, 0); moon.BackgroundTransparency = 0.1
	for i, m in ipairs({ { 14, 44, 46 }, { 46, 46, 60 }, { 84, 44, 44 } }) do local b = block(s, m[1], 64, m[3], m[2], C3(40, 36, 70):Lerp(C3(90, 80, 130), i / 5), 1, 0, 45); b.SizeConstraint = Enum.SizeConstraint.RelativeYY; b.BackgroundTransparency = 0.15 end
	local base = low or 54; local kf = low and low / 54 or 1
	if tier >= 8 then          -- the palace floats
		base = low and low - 1 or 46
		for i = 1, 4 do block(s, 50, base + 2 + i * (low and 7 or 2.4), low and 100 - i * 4 or 62 - i * 11, low and 9 or 3, C3(84, 70, 100):Lerp(C3(40, 30, 60), i / 5), 2, 4) end
	else
		local g = block(s, 50, 60, 100, 60 - base + 1, tier >= 6 and C3(150, 158, 190) or C3(52, 78, 52), 2); if tier >= 6 then g.BackgroundTransparency = 0.25 end
	end
	for i = 1, (tier >= 6 and 6 or 0) do local c = block(s, i * 17 - 8, base + 4 + (i % 2) * 2, 22, 5, C3(240, 240, 255), 4, 99); c.BackgroundTransparency = 0.45 end
	local function storey(cx, y, w, hgt, z, doors)
		block(s, cx, y, w, hgt, wall, z, 2)
		local n = math.max(2, math.floor(w / 9))
		for i = 0, n do block(s, cx - w / 2 + i * (w / n), y, 1, hgt, wall:Lerp(C3(0, 0, 0), 0.35), z + 1) end
		for i = 1, n do local lit = block(s, cx - w / 2 + (i - 0.5) * (w / n), y - hgt * 0.18, w / n * 0.5, hgt * 0.52, C3(255, 216, 130), z + 1, 1); lit.BackgroundTransparency = (i % 2 == 0) and 0.1 or 0.35 end
		if doors then block(s, cx, y, 5, hgt * 0.75, C3(54, 26, 22), z + 2, 2) end
		local rf = block(s, cx, y - hgt, w + 10, 3.4, roof, z + 2, 3); grad(rf, roof:Lerp(Color3.new(1, 1, 1), 0.25), roof:Lerp(C3(0, 0, 0), 0.25))
		block(s, cx - (w + 10) / 2 + 1, y - hgt - 0.6, 5, 2, roof, z + 2, 2, 18); block(s, cx + (w + 10) / 2 - 1, y - hgt - 0.6, 5, 2, roof, z + 2, 2, -18)
		block(s, cx, y - hgt - 2.6, w * 0.72, 2.6, roof:Lerp(C3(0, 0, 0), 0.15), z + 1, 2)
	end
	local floors = ({ 1, 1, 1, 2, 2, 3, 3, 3, 4, 4 })[tier]
	local w = ({ 18, 22, 28, 30, 32, 32, 34, 36, 36, 38 })[tier]
	if tier >= 3 then storey(22, base, 14 + tier * 0.4, 8, 3) end
	if tier >= 5 then storey(78, base, 14 + tier * 0.4, 8, 3) end
	local y = base
	for f = 1, floors do storey(50, y, w - (f - 1) * 6, (10 - f) * kf, 4 + f * 2, f == 1); y -= (10 - f + 4) * kf end
	block(s, 50, y + 2, 1.2, 4, GOLD, 16, 2)
	for i = 1, low and 0 or math.min(6, tier) do local l = block(s, 20 + i * (60 / 7) , base - 1 - (i % 2) * 2, 1.6, 2.6, C3(255, 120, 60), 15, 3); l.BackgroundTransparency = 0.05; mk("UIStroke", l, { Color = C3(255, 200, 120), Thickness = 2, Transparency = 0.5 }) end
	if tier >= 5 then for _, x in ipairs({ 8, 92 }) do block(s, x, base, 1.4, 12, C3(80, 56, 44), 3); local t = block(s, x, base - 6, 11, 10, tier >= 7 and C3(230, 150, 220) or C3(240, 140, 160), 4, 99); t.BackgroundTransparency = 0.15 end end
	if tier >= 9 then for i = 1, 3 do local hl = block(s, 50, 30 + i * 8, 40 + i * 16, 18 + i * 8, Color3.new(1, 1, 1), 1, 99); hl.BackgroundTransparency = 1; mk("UIStroke", hl, { Color = roof, Thickness = 2, Transparency = 0.35 + i * 0.15 }) end end
	return s
end
-- facility art: the same plot, richer at 1-4 / 5-9 / 10-14 / 15-20

-- ═══════════════════════════════════════════════ ARSENAL: weapon soul, refining, mastery, ultimate, artifacts
Core.SLOTS = { { id = "ring", name = "Ring", icon = "戒", stats = { "qi", "luck" } }, { id = "pendant", name = "Pendant", icon = "佩", stats = { "brk", "qi" } }, { id = "robe", name = "Robe", icon = "袍", stats = { "hp", "qi" } }, { id = "boots", name = "Boots", icon = "靴", stats = { "atk", "hp" } }, { id = "seal", name = "Seal", icon = "印", stats = { "stones", "qi" } }, { id = "cauldron", name = "Cauldron", icon = "鼎", stats = { "atk", "stones" } } }
local ARTV = { qi = 0.02, hp = 0.04, atk = 0.03, luck = 0.03, brk = 0.004, stones = 0.05 }
local ARTN = { qi = "Qi", hp = "Vitality", atk = "Attack", luck = "Luck", brk = "Breakthrough", stones = "Stone income" }
function P.forgeCost() local n = G.forged or 0; return math.floor(1500 * 1.12 ^ n * 1.8 ^ math.min(G.majorRealm or 0, 16)) end
function P.forge()
	local c = P.forgeCost(); if (G.spiritStones or 0) < c then return nil, "Need " .. Core.fmt(c) .. " stones" end
	G.spiritStones -= c; G.forged = (G.forged or 0) + 1
	G.pity = G.pity or {}; G.pity.art = G.pity.art or {}
	local r = Core.rollRarity(G.pity.art, Core.luck(G))
	local s = Core.SLOTS[math.random(1, #Core.SLOTS)]; local rk = Core.rank(r)
	local it = { slot = s.id, rarity = r, name = ({ "Cracked", "Plain", "Fine", "Runed", "Starlit", "Celestial", "Sovereign", "Primordial", "Heavenly" })[rk] .. " " .. s.name, v = {} }
	for i, st in ipairs(s.stats) do if i == 1 or rk >= 3 then it.v[st] = math.floor(ARTV[st] * rk ^ 1.35 * (0.85 + math.random() * 0.3) * 10000) / 10000 end end
	G.artBag = G.artBag or {}; table.insert(G.artBag, it)
	P.trimArtBag()
	return it
end
local function artLine(it) local t = {}; for s, v in pairs(it.v) do table.insert(t, ("%s +%.1f%%"):format(ARTN[s], v * 100)) end return table.concat(t, "   ") end
local function score(it) local n = 0; for s, v in pairs(it.v) do n += v / (ARTV[s] or 1) end return n end
-- v26: artifacts live in the inventory too. The bag holds ART_MAX; past that the WEAKEST spare melts for stones
-- (never the one you just made), so a full bag never stops you getting more.
P.ART_MAX = 120
function P.meltValue(it) return math.floor(P.forgeCost() * 0.04 * Core.rank(it.rarity)) end
function P.trimArtBag()
	local bag = G.artBag or {}
	while #bag > P.ART_MAX do
		local wi, ws = 1, math.huge
		for i = 1, #bag - 1 do local sc = score(bag[i]); if sc < ws then wi, ws = i, sc end end
		local it = table.remove(bag, wi); local v = P.meltValue(it)
		G.spiritStones = (G.spiritStones or 0) + v
		P.toast("Bag full: melted " .. it.name .. " for " .. Core.fmt(v) .. " stones", DIM)
	end
end
function P.equipArt(it)
	G.artEq = G.artEq or {}; G.artBag = G.artBag or {}
	local cur = G.artEq[it.slot]; G.artEq[it.slot] = it
	for i, x in ipairs(G.artBag) do if x == it then table.remove(G.artBag, i) break end end
	if cur then table.insert(G.artBag, cur) end
end
function P.meltArt(it)
	for i, x in ipairs(G.artBag or {}) do if x == it then table.remove(G.artBag, i); local v = P.meltValue(it); G.spiritStones = (G.spiritStones or 0) + v; return v end end
	return 0
end
P.artLine, P.artScore = artLine, score
function P.arsenal()
	local p = panels.artifact
	local function build()
		wipe(p)
		head(p, "ARSENAL", "Your weapon soul, its ultimate, and the artifacts you wear.")
		local w, d, st = G.weapon, Core.weaponData(G), Core.weaponStats(G)
		local c = card(p, w and rarityCol(w.rarity) or nil)
		if not w then text(c, "No weapon soul yet", 16, INK, BOLD); text(c, "Roll one under Fortune, Weapon.", 12, DIM); button(c, "GO TO FORTUNE", GOLD, function() ctx.switchTab("gacha") end)
		else
			local r = row(c, 70)
			local ic = round(mk("TextLabel", r, { Size = U(0, 70, 0, 70), BackgroundColor3 = rarityCol(w.rarity):Lerp(C3(0, 0, 0), 0.7), Text = w.icon or "剑", Font = BOLD, TextSize = 28, TextColor3 = rarityCol(w.rarity) }), 10); line(ic, rarityCol(w.rarity), 2)
			local i = mk("Frame", r, { BackgroundTransparency = 1, Position = U(0, 82, 0, 0), Size = U(1, -82, 1, 0) }); mk("UIListLayout", i, { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center })
			text(i, w.name .. (d.refine > 0 and ("  +" .. d.refine) or ""), 17, rarityCol(w.rarity), BOLD)
			text(i, ("%s %s     Qi x%.2f     ATK +%.0f%%     Crit %.0f%%"):format(w.rarity, w.weaponType or "weapon", st.qi, st.atk * 100, st.crit * 100), 12, INK)
			local need = Core.masteryNeed(d.mastery)
			text(i, d.mastery >= 50 and "Mastery 50 (perfect)" or ("Mastery %d   %s / %s"):format(d.mastery, Core.fmt(d.xp), Core.fmt(need)), 11, DIM)
			bar(i, GOLD, 6).Size = U(math.clamp(d.xp / need, 0, 1), 0, 1, 0)
			text(c, "Mastery grows when you cultivate, fight and train with it in the story.", 11, DIM)
			local ch = Core.refineChance(G)
			button(c, d.refine >= st.cap and ("REFINED TO THE LIMIT OF A " .. w.rarity:upper() .. " WEAPON (+" .. st.cap .. ")") or ("REFINE to +%d     %s stones     %.0f%% chance     +8%% weapon power"):format(d.refine + 1, Core.fmt(Core.refineCost(G)), ch * 100), GOLD, function()
				P.count("refine"); local ok, why = Core.refine(G); P.toast(ok and (w.name .. " is now +" .. d.refine) or why, ok and GREEN or RED); changed(); build()
			end)
			local u = Core.ult(G)
			local uc = card(p, C3(230, 110, 80))
			text(uc, "ULTIMATE     " .. u.name, 16, C3(255, 170, 110), BOLD)
			text(uc, ("Form %d of 3     x%.1f damage     charge %d (fills as you fight)"):format(u.form, u.mult, u.charge), 12, INK)
			for k, f in ipairs(Core.ULT_FORMS) do
				local names = Core.ULTS[(w.weaponType == "saber") and "sabre" or w.weaponType or "sword"] or Core.ULTS.sword
				text(uc, ("%s  Form %d  %s     mastery %d     x%.1f"):format(d.mastery >= f.mastery and "●" or "○", k, names[k], f.mastery, f.mult * st.ult), 12, d.mastery >= f.mastery and GREEN or DIM)
			end
		end
		do          -- v28 part 31: the moveset, five moves from your elements, your weapon and the basics
			local okB, XB = pcall(require, RS:WaitForChild("XianBattle", 5))
			if okB and XB.moveset then
				local mc = card(p, C3(130, 195, 255))
				text(mc, "MOVESET", 16, C3(130, 195, 255), BOLD)
				text(mc, "Every element you own teaches four moves, and your weapon teaches four. Rarer elements and weapons hit harder. You carry five into every fight.", 12, DIM)
				local cur = XB.moveset(G, XB.els(P))
				for i, m in ipairs(cur) do local pc = XB.pct(m); text(mc, ("%d.  %s%s     %s"):format(i, m.name, pc ~= "" and ("   " .. pc) or "", m.src or ""), 13, INK) end
				local open = false
				local eb = button(mc, "EDIT MOVESET", C3(70, 100, 160), function()
					if open then return end; open = true
					XB.picker(mc, P.kit, G, XB.els(P), function() changed(); build() end)
				end)
				eb.Name = "PMT_EditMoves"
			end
		end
		text(p, "ARTIFACTS", 14, GOLD, BOLD)
		G.artEq = G.artEq or {}; G.artBag = G.artBag or {}
		for _, s in ipairs(Core.SLOTS) do
			local it = G.artEq[s.id]
			local k = card(p, it and rarityCol(it.rarity) or nil, 9)
			text(k, s.icon .. "  " .. s.name .. "     " .. (it and it.name or "empty"), 13, it and rarityCol(it.rarity) or DIM, BOLD)
			if it then text(k, artLine(it), 12, GREEN) end
		end
		button(p, "FORGE AN ARTIFACT     " .. Core.fmt(P.forgeCost()) .. " stones", GOLD, function()
			local it, why = P.forge()
			if not it then P.toast(why, RED) return end
			P.count("refine"); P.toast(it.name .. "  (" .. it.rarity .. ")", rarityCol(it.rarity))
			local cur = G.artEq[it.slot]
			if not cur or score(it) > score(cur) then P.equipArt(it) end
			changed(); build()
		end)
		if #G.artBag > 0 then
			button(p, "MELT " .. #G.artBag .. " SPARE ARTIFACTS for stones", C3(150, 120, 90), function()
				local t = 0; for _, it in ipairs(G.artBag) do t += P.meltValue(it) end
				G.artBag = {}; G.spiritStones = (G.spiritStones or 0) + t; P.toast("+" .. Core.fmt(t) .. " stones", GREEN); changed(); build()
			end)
		end
	end
	build(); P.rebuild.artifact = build
end

-- ═══════════════════════════════════════════════ SECT DUTIES: 3 daily + 1 weekly, counted as you play, and a contribution shop
local DUTY = {
	{ id = "cultivate", text = "Cultivate %d times", n = { 120, 250, 500 }, xp = 25 }, { id = "work", text = "Finish %d jobs", n = { 6, 12, 20 }, xp = 30 }, { id = "stage", text = "Break through %d stages", n = { 3, 6, 10 }, xp = 35 },
	{ id = "fight", text = "Win %d battles", n = { 1, 2, 4 }, xp = 45 }, { id = "loop", text = "Finish %d loop actions", n = { 2, 4, 6 }, xp = 35 }, { id = "stones", text = "Invest in %d upgrades", n = { 2, 4, 8 }, xp = 30 }, { id = "refine", text = "Refine or forge %d times", n = { 1, 3, 5 }, xp = 30 },
}
function P.count(id, n)
	G.counters = G.counters or {}; G.counters[id] = (G.counters[id] or 0) + (n or 1)
	if id == "cultivate" then pcall(function() require(game:GetService("ReplicatedStorage").XianLoad).press(G) end) end          -- part 63: training weights
	for _, q in ipairs(G.sectDuties and G.sectDuties.list or {}) do if q.id == id and not q.claimed then local was = q.have; q.have = math.min(q.need, q.have + (n or 1)); if was < q.need and q.have >= q.need then P.toast("Sect duty complete: " .. q.text, GREEN) end end end
end
local function duties()
	local day = math.floor(os.time() / 86400)
	local s = G.sectDuties
	if not s or s.day ~= day then
		local rnd = Random.new(day * 7 + (Players.LocalPlayer.UserId % 1000))
		local pool, list, tier = table.clone(DUTY), {}, math.clamp(1 + math.floor((G.majorRealm or 0) / 6), 1, 3)
		for i = 1, 4 do local d = table.remove(pool, rnd:NextInteger(1, #pool)); local need = d.n[tier] * (i == 4 and 5 or 1); table.insert(list, { id = d.id, text = d.text:format(need), need = need, have = 0, xp = d.xp * tier * (i == 4 and 6 or 1), weekly = i == 4 or nil }) end
		if s and s.list and s.week == math.floor(day / 7) then for _, q in ipairs(s.list) do if q.weekly then list[4] = q end end end
		G.sectDuties = { day = day, week = math.floor(day / 7), list = list, streak = (s and s.day == day - 1 and s.allDone) and (s.streak or 0) + 1 or (s and s.day == day - 1 and s.streak) or 0 }
	end
	return G.sectDuties
end
local SHOP = { { "Element reroll", 60, "elementRerolls" }, { "Bloodline reroll", 140, "bloodlineRerolls" }, { "Weapon reroll", 120, "weaponRerolls" }, { "Tribulation pill (+15% next realm)", 90, nil, function() G.breakPill = (G.breakPill or 0) + 0.15 end }, { "Spirit Stone chest", 40, nil, function() local n = math.floor(400 * 2.2 ^ math.min(G.majorRealm or 0, 20) * Core.incomeMult(G)); G.spiritStones = (G.spiritStones or 0) + n; P.toast("+" .. Core.fmt(n) .. " stones", GREEN) end } }
P.SHOP, P.duties = SHOP, duties
function P.claimDuty(q, d)
	q.claimed = true
	local xp = math.floor(q.xp * (1 + Core.abodeBonus(G, "sect")) * (1 + 0.05 * math.min(10, d.streak or 0)))
	G.sect.xp = (G.sect.xp or 0) + xp; G.contribution = (G.contribution or 0) + xp
	local all = true; for _, x in ipairs(d.list) do if not x.claimed and not x.weekly then all = false end end
	if all and not d.allDone then d.allDone = true; G.contribution += 30; P.toast("All daily duties done: +30 contribution", GOLD) end
	P.toast("+" .. xp .. " contribution", GREEN)
end

-- ═══════════════════════════════════════════════ STONES + WORK
function P.work()
	local host, box = panels.jobs, nil
	local lvlL, f
	local function build()
		if box then box:Destroy() end
		box = card(host, C3(100, 200, 140)); box.LayoutOrder = -1
		local w = Core.work(G)
		lvlL = text(box, "", 15, C3(130, 230, 170), BOLD); f = bar(box, GREEN, 8)
		text(box, "Every job raises mastery: +1.5% Qi and +3% stone income per level, and +5% Qi every ten levels. Jobs in a row build a streak (up to +50% pay).", 12, DIM)
		text(box, "", 12, GOLD, BOLD).Name = "Streak"
	end
	local hd = mk("Frame", host, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = -2 }); mk("UIListLayout", hd, { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }); head(hd, "Work", "Honest pay, and mastery that outlives you.")
	build()
	live.jobs = function()
		local w = Core.work(G); lvlL.Text = ("Mastery %d     Qi x%.2f     income x%.2f"):format(w.level, Core.workMult(G), Core.incomeMult(G))
		f.Size = U(math.clamp(w.xp / Core.workNeed(w.level), 0, 1), 0, 1, 0)
		box.Streak.Text = ("Streak %d     next job pays x%.2f     jobs done %d"):format(w.streak, 1 + math.min(0.5, w.streak * 0.05), w.done)
	end
	live.jobs()
	-- the job board: XianData.JOBS existed but nothing ever used it
	G.jobs = G.jobs or { workCount = 0 }
	local jb = mk("Frame", host, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = -1 }); mk("UIListLayout", jb, { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
	text(jb, "Job board", 15, INK, BOLD)
	local running, rows = nil, {}
	local autoB
	local drawnAt
	local function start(j, i)
		if running then P.toast("You are already at work: " .. running.name, RED) return end
		if (G.majorRealm or 0) < (j.unlockRealm or 0) then P.toast("Needs realm " .. (j.unlockRealm + 1), RED) return end
		running = j
		local dur = math.max(2, math.min(20, (j.cooldown or 6)))
		task.spawn(function()
			local t = 0
			while t < dur do t += task.wait(); if rows[i] then rows[i].f.Size = U(math.min(1, t / dur), 0, 1, 0) end end
			running = nil
			local pay = P.jobPay(j.income)
			G.spiritStones = (G.spiritStones or 0) + pay; G.jobs.workCount = (G.jobs.workCount or 0) + 1
			if rows[i] then rows[i].f.Size = U(0, 0, 1, 0); rows[i].pay.Text = "+" .. Core.fmt(pay); P.toast(j.name .. "   +" .. Core.fmt(pay) .. " stones", GREEN) end
			pcall(ctx.updateSidebar); live.jobs()
			if G.autoWork == j.id then task.wait(0.2); start(j, i) end
		end)
	end
	local function drawJobs()
		drawnAt = G.majorRealm or 0; rows = {}; autoB = nil
		for _, c in ipairs(jb:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		for i, j in ipairs(ctx.XianData.JOBS or {}) do
			if (j.unlockRealm or 0) <= (G.majorRealm or 0) + 3 then
				local open = (G.majorRealm or 0) >= (j.unlockRealm or 0)
				local k = card(jb, open and C3(80, 130, 100) or nil, 9); local r = row(k, 44)
				mk("TextLabel", r, { BackgroundTransparency = 1, Size = U(0, 40, 1, 0), Text = j.icon or "工", Font = BOLD, TextSize = 20, TextColor3 = open and GOLD or DIM })
				local info = mk("Frame", r, { BackgroundTransparency = 1, Position = U(0, 48, 0, 0), Size = U(1, -230, 1, 0) }); mk("UIListLayout", info, { Padding = UDim.new(0, 1) })
				text(info, j.name .. (open and "" or "   realm " .. (j.unlockRealm + 1)), 13, open and INK or DIM, BOLD); text(info, j.desc or "", 11, DIM)
				local pay = text(info, "about " .. Core.fmt(math.floor(j.income * Core.incomeMult(G))) .. " stones", 11, GREEN, BOLD)
				rows[i] = { f = bar(k, GREEN, 5), pay = pay }
				if open then
					button(r, "WORK", C3(100, 200, 140), function() start(j, i) end, { AnchorPoint = V2(1, 0.5), Position = U(1, -88, 0.5, 0), Size = U(0, 80, 0, 34) })
					local ab; ab = button(r, G.autoWork == j.id and "AUTO: ON" or "AUTO", G.autoWork == j.id and GOLD or C3(90, 84, 110), function()
						if Core.work(G).level < 5 then P.toast("Auto work opens at Work mastery 5", RED) return end
						if G.autoWork == j.id then G.autoWork = nil; ab.Text = "AUTO" else G.autoWork = j.id; ab.Text = "AUTO: ON"; if autoB and autoB ~= ab then autoB.Text = "AUTO" end; autoB = ab; start(j, i) end
					end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 80, 0, 34), TextSize = 11 })
				end
			end
		end
	end
	drawJobs()
	local tick0 = live.jobs
	live.jobs = function() tick0(); if drawnAt ~= (G.majorRealm or 0) and not running then drawJobs() end end
	P.rebuild.jobs = live.jobs
end
-- called by the job code with the base pay; returns what to pay
function P.jobPay(base)
	local w = Core.work(G)
	if os.clock() - (w.last or 0) < 90 then w.streak = math.min(20, w.streak + 1) else w.streak = 0 end
	w.last = os.clock()
	local up = Core.addWork(G, 1 + (G.majorRealm or 0) * 0.15)
	if up > 0 then P.toast("Work mastery " .. w.level, GREEN); pcall(ctx.recalcMult) end
	P.count("work")
	return math.floor(base * Core.incomeMult(G) * (1 + math.min(0.5, w.streak * 0.05)))
end

-- ═══════════════════════════════════════════════ HYBRID

-- ═══════════════════════════════════════════════ STATS: where every multiplier comes from
-- ═══════════════════════════════════════════════ BLOODLINE + ELEMENT rank perks

-- ═══════════════════════════════════════════════ shared inputs for Core.breakdown
function P.mySect() if not G.sect or G.sect.name == "None" then G.sectData = nil return nil end; if G.sectData and G.sectData.name == G.sect.name then return G.sectData end; for _, s in ipairs(ctx.XianData.SECTS) do if s.id == G.sect.id or s.name == G.sect.name then G.sectData = s return s end end end
local elById
function P.extra(only)
	local XS, XD = ctx.XianSystems, ctx.XianData
	if not elById then elById = {}; for _, l in ipairs({ XS.ELEMENTS or {}, XD.EXTRA_ELEMENTS or {}, XD.DEMONIC_ELEMENTS or {} }) do for _, e in ipairs(l) do elById[e.id] = e end end end
	local els = {}
	for _, e in ipairs(G.elements or {}) do local x = type(e) == "table" and e or elById[e]; if x then table.insert(els, x) end end
	if only then return { elements = els } end
	local function safe(fn, d) local ok, v = pcall(fn); return (ok and type(v) == "number") and v or d end
	return { now = tick(), elements = els, incomeUpgrades = XD.INCOME_UPGRADES, clan = safe(function() return XS.getClanQiMult(G) end, 1), bloodQi = safe(function() return XS.getBloodlineQiMult(G) end, 1), reinc = safe(function() return XS.getReincQiBonus(G) end, 1),
		sect = Core.sectMult(G, P.mySect()), awaken = (P.awakenUntil and os.clock() < P.awakenUntil) and Core.BLOOD.awaken[math.max(1, Core.bloodRank(G))] or 1, surge = G._qiSurgeActive and tick() < (G._qiSurgeEnd or 0) }
end
Core.elemSource = function(g) if not ctx or g ~= G then return {} end return P.extra(true).elements end
function P.recalc() G.qiMultiplier = (Core.breakdown(G, P.extra())) * P.artBonus("qi", 1); return G.qiMultiplier end
function P.artBonus(stat, base) local n = base or 0; for _, it in pairs(G.artEq or {}) do n += it.v[stat] or 0 end return n end

-- ═══════════════════════════════════════════════ quality of life
local function pg0() return Players.LocalPlayer.PlayerGui end
function P.qol()
	-- offline gains
	local now = os.time()
	if G.lastSeen and now - G.lastSeen > 300 and G.path ~= "none" then
		local secs = now - G.lastSeen
		local _, s = Core.offline(G, secs, G.qiMultiplier or 1); local q = 0          -- v3: no Qi while away, only Spirit Stones
		if q > 0 or s > 0 then
			G.qi = (G.qi or 0) + q; G.spiritStones = (G.spiritStones or 0) + s
			task.spawn(function() while not G._gameHasStarted do task.wait(0.3) end; task.wait(0.6)          -- v3: after the title screen, not on top of it
			local sg = mk("ScreenGui", Players.LocalPlayer.PlayerGui, { Name = "XianOffline", DisplayOrder = 70, IgnoreGuiInset = true, ResetOnSpawn = false })
			local dim = mk("TextButton", sg, { Text = "", AutoButtonColor = false, Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.45 })
			local f = card(dim, GOLD, 18); f.AnchorPoint = V2(0.5, 0.5); f.Position = U(0.5, 0, 0.5, 0); f.Size = U(0, 340, 0, 0)
			text(f, "While you were away", 20, GOLD, BOLD, { TextXAlignment = Enum.TextXAlignment.Center })
			text(f, ("%s away (up to 8 hours count)"):format(Core.time(secs)), 12, DIM, REG, { TextXAlignment = Enum.TextXAlignment.Center })
			text(f, (q >= 1 and ("+" .. Core.fmt(q) .. " Qi" .. NL) or "") .. "+" .. Core.fmt(s) .. " Spirit Stones", 17, GREEN, BOLD, { TextXAlignment = Enum.TextXAlignment.Center })
			button(f, "CONTINUE", GOLD, function() sg:Destroy() end)
			end)
		end
	end
	G.lastSeen = now
	task.spawn(function() while task.wait(10) do G.lastSeen = os.time() end end)
	-- herbs from the garden
	task.spawn(function()
		while task.wait(300) do
			local n = Core.abodeBonus(G, "herbs")
			if n > 0 then
				G.alchemy = G.alchemy or { pillsCrafted = 0, ingredients = {} }; G.alchemy.ingredients = G.alchemy.ingredients or {}
				for _ = 1, n do local k = ({ "Spirit Herb", "Spirit Herb", "Fire Root", "Ice Petal", "Moon Lotus", "Thunder Moss", "Blood Ginseng", "Void Essence", "Star Sand", "Dragon Tear" })[math.min(10, 1 + math.floor(math.random() ^ 1.8 * 10))]; G.alchemy.ingredients[k] = (G.alchemy.ingredients[k] or 0) + 1 end
				P.toast("Your garden: +" .. n .. " herbs", GREEN)
			end
		end
	end)
	-- hotkeys: 1-9 = row one tabs, Shift+1-9 = row two, hold C (or the button) to keep cultivating, H = help
	P.hot = {}
	local R1 = { "cultivate", "story", "quest", "inventory", "storyflow", "jobs", "alchemy", "store" }
	local R2 = { "gacha", "bloodline", "reincarnation", "reinctree", "abode", "artifact", "stats", "hybrid", "leaderboard" }
	local NUM = { One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6, Seven = 7, Eight = 8, Nine = 9 }
	UIS.InputBegan:Connect(function(i, gp)
		if gp or UIS:GetFocusedTextBox() then return end
		local n = NUM[i.KeyCode.Name]
		if n and P.hot[n] then P.hot[n]() end
		if i.KeyCode == Enum.KeyCode.H then P.tutorial(true) end
	end)
	task.spawn(function() while task.wait(0.1) do if UIS:IsKeyDown(Enum.KeyCode.C) and not UIS:GetFocusedTextBox() and ctx.cultivateOnce then pcall(ctx.cultivateOnce) end end end)
	-- goal tracker
	local sg = mk("ScreenGui", Players.LocalPlayer.PlayerGui, { Name = "XianGoals", DisplayOrder = 8, ResetOnSpawn = false })
	local g = round(mk("TextButton", sg, { AnchorPoint = V2(1, 1), Position = U(1, -12, 1, -12), Size = U(0, 250, 0, 46), BackgroundColor3 = C3(14, 10, 24), BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "" }), 8); line(g, C3(120, 100, 60), 1.2)
	local gt = text(g, "", 12, GOLD, BOLD, { Position = U(0, 10, 0, 5), Size = U(1, -20, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextScaled = true }); mk("UITextSizeConstraint", gt, { MaxTextSize = 12, MinTextSize = 8 }); local gs = text(g, "", 11, DIM, REG, { Position = U(0, 10, 0, 22), Size = U(1, -20, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd })
	local goTab
	g.MouseButton1Click:Connect(function() if goTab then ctx.switchTab(goTab) end end)
	local function goal()
		if G.path == nil or G.path == "none" then return "Finish the prologue", "Story: day one of unemployment goes badly", "story" end
		local pp = (G.reincarnations or 0) > 0 and 99 or (G.majorRealm or 0) * 10 + (G.minorRealm or 0)          -- v2: goals follow the tabs as they unlock
		if pp < 2 then return "Cultivate to Stage " .. (pp < 1 and "II" or "III"), math.floor((G.qi or 0) / Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) * 100) .. "% to the next stage" .. (game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch and "" or ". Hold C"), "cultivate" end
		if not G.weapon then return "Discover your weapon soul", "Fortune, then Weapon: the first roll is free", "gacha" end
		if not G.bloodline then return "Awaken a bloodline", "Fortune, then Bloodline", "gacha" end
		if (G.elementRerolls or 0) > 0 and #(G.elements or {}) == 0 then return "Roll your first element", "Fortune", "gacha" end
		if pp >= 8 and (not G.sect or G.sect.name == "None") then return "Join a sect", "Only members get sect quests", "quest" end
		if G.sectMissions then for _, q in ipairs(G.sectMissions.list or {}) do if not q.done then return "Fight a sect mission", q.name, "quest" end end end
		local ok = pp >= 5 and Core.canUpgradeHouse(G); if ok then return "Upgrade your house", "You can afford the next tier", "abode" end
		for _, u in ipairs(pp >= 5 and Life.UPS[Core.abode(G).level] or {}) do if Life.canUp(G, u[1]) then return "Build a " .. u[2]:lower(), "Abode tab", "abode" end end
		-- v26: the Meridians tab is gone, so it is no longer suggested
		for _, q in ipairs(G.sectDuties and G.sectDuties.list or {}) do if q.have >= q.need and not q.claimed then return "Claim a sect duty", q.text, "quest" end end
		if #Life.options(G) == 0 and (G.reincarnations or 0) > 0 then return "Walk a second path", "Two paths fuse into a hybrid", "hybrid" end
		return "Cultivate", math.floor((G.qi or 0) / Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) * 100) .. "% to the next stage", "cultivate"
	end
	task.spawn(function() while task.wait(1) do
		sg.Enabled = G._gameHasStarted == true
		local a, b, t = goal(); gt.Text = "NEXT   " .. a; gs.Text = b; goTab = t
		for id, fn in pairs(live) do if panels[id] and panels[id].Visible then pcall(fn) end end
	end end)
	for _, panel in pairs(panels) do local u = panel:FindFirstChildOfClass("UIPadding"); if u then u.PaddingBottom = UDim.new(0, 120) end end      -- nothing hides behind the log or the tracker
	-- rebuild a tab when it is opened (cheap, and always fresh)
	for id, panel in pairs(panels) do panel:GetPropertyChangedSignal("Visible"):Connect(function() if panel.Visible then task.delay(0.4, function() if panel.Visible and not pg0():FindFirstChild("XianTutorial") then pcall(P.tip, id) end end) end; if panel.Visible and P.rebuild[id] then local ok, e = pcall(P.rebuild[id]); if not ok then warn("XianPanels " .. id .. ": " .. tostring(e)) end end end) end
end
-- ═══════════════════════════════════════════════ tab tips (v15): the first time a tab opens, three lines on what it is for
P.TIPS = {
	cultivate = { "Cultivate", "Press CULTIVATE" .. (game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch and "" or " or hold C") .. ". Qi only grows while you cultivate.", "Fill the bar to climb a stage. Every tenth stage is a tribulation: the chance is shown before you face it." },
	story = { "Journey", "Click to read on. At the end of a chapter your choices appear; a grey one tells you what it needs. Some chapters also offer extra actions for rewards.", "Choices change karma, open or close roads, and people remember them. Some lead somewhere you cannot come back from." },
	chronicle = { "Chronicle", "Everyone you met, the dead you left, your debts and your reputation. The world remembers all of it.", "The three MENACES live here too. Cruelty, dark power and infamy feed them; loop actions calm them. At 10 one breaks loose." },
	wounds = { "Old wounds", "Losing a fight, or a person, can leave a wound. Wounds shut some story choices.", "Go back and fight what hurt you. Fear makes it a little stronger than it really was; each try makes it smaller." },
	storyflow = { "Story map", "Every chapter is a dot. Lit roads are the ones you walked.", "Forks are choices; curves are roads that rejoin. Tap a dot you have lived to recall it." },
	library = { "Secrets", "Each sealed page shows only a name. The name is a clue to what you must live through.", "Once you have, spend Insight to understand it. Each one adds 2% Qi for good." },
	gacha = { "Fortune", "Roll for elements, a bloodline, a weapon soul and a clan. The odds are exact and pity guarantees rare rolls.", "Every roll leaves ESSENCE. Save it to buy a roll that cannot land below Epic, Legendary or Mythic." },
	alchemy = { "Alchemy", "Gather herbs, then craft pills: Qi boosts, tribulation help, permanent body gains.", "Your alchemy rank raises success and quality. Experiment with three herbs to discover hidden recipes." },
	artifact = { "Arsenal", "Refine your weapon soul for power, raise mastery by using it, and unlock its ultimate forms.", "Forge artifacts for six slots. Better ones equip themselves; melt the rest for stones." },
	abode = { "Abode", "Your house. Each tier and each room adds a lasting bonus.", "Nothing built here is lost on rebirth." },
	jobs = { "Work", "Honest jobs pay Spirit Stones and raise work mastery, which also raises Qi.", "Jobs back to back build a streak. Auto work opens at mastery 5." },
	incomeugrade = { "Meridians", "Spend Spirit Stones to temper your meridians.", "Each rank is permanent Qi, and it survives rebirth." },
	body = { "Body", "Six stats. Strength adds Qi per press, agility shortens the cooldown, the rest change battle and insight.", "Train them in loops and with pills." },
	quest = { "Quests", "Goals that pay out for things you are doing anyway.", "Claim them here. A red dot on this tab means one is ready to claim." },
	inventory = { "Inventory", "Everything you carry: items from the story, battles and quests.", "Use or absorb what you do not need." },
	realms = { "Realms", "The whole climb, thirty realms of it.", "The next realm's tribulation odds are shown on Cultivate." },
	sect = { "Sect", "Join one for daily duties, missions and a contribution shop.", "Only members get sect quests, and each sect has its own." },
	forest = { "Forest", "Tame spirit beasts. Each one gives a lasting bonus.", "Stronger beasts need a stronger you." },
	reincarnation = { "Rebirth", "When a life tops out, start a stronger one.", "You keep your blood, house, meridians, secrets and deeds." },
	reinctree = { "Path tree", "Spend rebirth points on permanent perks.", "Points come from each rebirth." },
	hybrid = { "Hybrid", "Walk two paths, then fuse them.", "Feed both halves evenly and harmony grows twice as fast." },
	leaderboard = { "Ranks", "See who climbs fastest.", "" },
}
function P.tip(id)
	local t = P.TIPS[id]
	if not t or not G or not G._gameHasStarted then return end
	G.flags = G.flags or {}
	if G.flags["tip_" .. id] or G.flags.tipsOff then return end
	local pg = Players.LocalPlayer.PlayerGui
	local old = pg:FindFirstChild("XianTip"); if old then old:Destroy() end
	local sg = mk("ScreenGui", pg, { Name = "XianTip", DisplayOrder = 75, IgnoreGuiInset = true, ResetOnSpawn = false })
	local f = card(sg, GOLD, 14); f.AnchorPoint = V2(1, 1); f.Position = U(1, -18, 1, -56); f.Size = U(0, 380, 0, 0); f.BackgroundColor3 = C3(16, 12, 28)          -- part 36: bottom right, off the choices
	text(f, "NEW  " .. t[1]:upper(), 13, GOLD, BOLD)
	text(f, t[2], 13, INK)
	if t[3] ~= "" then text(f, t[3], 12, DIM) end
	local r = row(f, 30)
	local function done(all) G.flags["tip_" .. id] = true; if all then G.flags.tipsOff = true end; pcall(ctx.saveG); sg:Destroy() end
	button(r, "GOT IT", GOLD, function() done(false) end, { Size = U(0.5, -4, 1, 0) })
	button(r, "No more tips", C3(110, 100, 130), function() done(true) end, { Size = U(0.5, -4, 1, 0), Position = U(0.5, 4, 0, 0), TextSize = 12 })
	f.Position = U(1, 400, 1, -56); Tween:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = U(1, -18, 1, -56) }):Play()
end

-- ═══════════════════════════════════════════════ tutorial: short, shows the tab it talks about, skippable
local TUT = {
	{ "Welcome to Peak Martial", "You died at your desk. Now you start over as a cultivator. Two things drive everything: CULTIVATE to grow stronger, and the STORY to decide who you become. New tabs open as you grow. Press H any time to see this again.", "story" },
	{ "Cultivate", "Press CULTIVATE" .. (game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch and "" or " or hold C") .. " to gather Qi. Qi never grows by itself: you only gain it while cultivating. Fill the bar to reach the next stage. Ten stages make a realm, and each new realm is a TRIBULATION: a chance you can see, raised by Insight, pills and your bloodline.", "cultivate" },
	{ "Your stats", "Left side: QI is your progress. VITALITY is your health in battle. INSIGHT raises tribulation odds and buys Secrets. KARMA is your alignment, from Saint to Fiend, and it opens or locks story choices. Spirit Stones are money.", "cultivate" },
	{ "Story", "Click to read on. At the end of a chapter your CHOICES appear, and they decide where you go; a grey one tells you what it needs. Some chapters also offer extra actions. They are optional: LOOPS pay out Qi, stones and insight while they run, and INSTANTS happen once. If one of them closes a choice, it warns you first.", "story" },
	{ "Arcs, endings, death", "Personal arcs about your path and your past will cut into the main road. Most end in an aftermath you choose. Turn away too soon and you can die: Xian brings you back, but it costs permanent Qi. The Story map shows every road.", "story" },
	{ "Fortune", "Roll for a WEAPON SOUL, BLOODLINE, ELEMENTS and a CLAN. Your first weapon roll is free. Rarity runs from Common to Divine, the odds are shown exactly, and bad-luck protection guarantees a good roll in the end. Arsenal refines your weapon.", "gacha" },
	{ "Growing stronger", "MERIDIANS turn Spirit Stones into permanent Qi. BODY trains six stats. WORK pays stones. ABODE is your house: every tier and room is a bonus. Later come SECT (duties, missions), FOREST (spirit beasts) and ALCHEMY (pills).", "cultivate" },
	{ "Quests and rebirth", "QUESTS and milestones pay for things you would do anyway. When a life tops out, REBIRTH starts a stronger one and keeps your blood, house and deeds. Walk two paths and fuse them into a HYBRID. The NEXT box, bottom left, always knows a good step.", "quest" },
}
-- v17 (2026-12-16): the forced tour. The screen dims, one real button glows, the player must click it. One line per tab, every tab once.
P.TOUR = {
	cultivate = "Press CULTIVATE" .. (game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch and "" or " or hold C") .. ". Qi only grows while you cultivate. Fill the bar to climb.",
	realms = "All thirty realms. Each new realm is a tribulation, and its odds are shown first.",
	body = "Six stats. Strength adds Qi per press, agility cuts the cooldown.",
	incomeugrade = "Spend Spirit Stones on permanent Qi. It survives rebirth.",
	abode = "Your house. Every tier and room is a lasting bonus.",
	forest = "Tame spirit beasts. Each one gives a bonus.",
	alchemy = "Buy herbs, brew pills, experiment to find hidden recipes.",
	story = "Your life. Read, run LOOPS for rewards, pick CHOICES. People remember what you did.",
	chronicle = "Everyone you met and what you did to them. Your three menaces build up here.",
	storyflow = "Every road as a map. Lit dots are the ones you walked.",
	library = "Sealed secrets. The name is a clue to what you must live through.",
	quest = "Goals that pay for things you do anyway. A red dot means one is ready.",
	sect = "Join a sect for duties, missions and its own shop.",
	jobs = "Honest work pays Spirit Stones.",
	gacha = "Roll for a weapon soul, bloodline, elements and clan. Every roll gives Essence.",
	artifact = "Refine your weapon soul and forge artifacts.",
	reincarnation = "When a life tops out, start a stronger one.",
	reinctree = "Spend rebirth points on permanent perks.",
	hybrid = "Walk two paths, then fuse them.",
	stats = "Who you are: the people you met and the marks you carry.",
	inventory = "Everything you carry.",
	leaderboard = "See who climbs fastest.",
	store = "Passes and boosts.",
	updates = "What changed in each update.",
}
local function cinePause(sg, pg)          -- v28 part 25: the tutorial and cinematic mode can't share the screen; pause cinematic mode until the tour ends
	local c = pg:FindFirstChild("XianCinema"); if c then c:Destroy() end
	if G.flags and G.flags.cineMode then
		G.flags.cineMode = nil
		local back = false
		local function restore() if back then return end; back = true; G.flags.cineMode = true end
		sg.Destroying:Connect(restore); sg.AncestryChanged:Connect(function() if not sg.Parent then restore() end end)
	end
end
function P.tutorial(force)
	G.flags = G.flags or {}
	if not force and (G.flags.tutorialDone or G.flags.tutorial11) then return end
	local pg = Players.LocalPlayer.PlayerGui
	if pg:FindFirstChild("XianTutorial") then return end
	local okN, N = pcall(require, game:GetService("ReplicatedStorage"):WaitForChild("XianNav", 5))
	if not okN or type(N) ~= "table" or not N.gb or not N.sr then return P.tutorialCards(force) end
	local vet = (G.reincarnations or 0) > 0 or (G.nirvanas or 0) > 0
	local canSkip = true          -- part 36: everyone can skip
	-- steps: one per group (its button opens its first tab), then one per other tab in it
	local steps = { { kind = "intro" } }
	for gi, g in ipairs(N.GROUPS) do
		for k, t in ipairs(g[3]) do if P.TOUR[t[1]] and ctx.tabPanels[t[1]] and N.open(G, t[1]) then          -- part 36: only tabs that are open now; the rest get a tip when they open
			table.insert(steps, { kind = k == 1 and "group" or "tab", gi = gi, id = t[1], label = k == 1 and g[1] or t[2], title = g[1] .. "   ›   " .. t[2], body = P.TOUR[t[1]], later = not N.open(G, t[1]) })
		end end
	end
	table.insert(steps, { kind = "outro" })
	local total = #steps - 2
	G._tour = true; pcall(N.redraw)
	local sg = mk("ScreenGui", pg, { Name = "XianTutorial", DisplayOrder = 80, IgnoreGuiInset = ctx.gui and ctx.gui.IgnoreGuiInset or false, ResetOnSpawn = false })
	cinePause(sg, pg)
	local sh = {}
	for j = 1, 4 do sh[j] = mk("TextButton", sg, { Text = "", AutoButtonColor = false, BackgroundColor3 = C3(4, 3, 10), BackgroundTransparency = 0.3, BorderSizePixel = 0, Size = U() }) end
	local oldTip = pg:FindFirstChild("XianTip"); if oldTip then oldTip:Destroy() end
	local ring = mk("Frame", sg, { BackgroundTransparency = 1, Visible = false }); round(ring, 10)
	local st = mk("UIStroke", ring, { Color = GOLD, Thickness = 3 })
	Tween:Create(st, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 }):Play()
	local f = card(sg, GOLD, 16); f.AnchorPoint = V2(0.5, 1); f.Position = U(0.5, 0, 1, -24); f.Size = U(0, 460, 0, 0); mk("UISizeConstraint", f, { MaxSize = V2(460, 400) }); f.BackgroundColor3 = C3(14, 10, 26)
	local ttl = text(f, "", 17, GOLD, BOLD); local bd = text(f, "", 14, INK); local hint = text(f, "", 12, DIM)
	local r = row(f, 34)
	local target, i = nil, 0
	local function hole()
		if target and target.Parent and target.Visible and target.AbsoluteSize.X > 0 then
			local p, s = target.AbsolutePosition - sg.AbsolutePosition, target.AbsoluteSize          -- AbsolutePosition is measured under the top bar
			local x0, y0, x1, y1 = p.X - 6, p.Y - 6, p.X + s.X + 6, p.Y + s.Y + 6
			sh[1].Position, sh[1].Size = U(0, 0, 0, 0), U(1, 0, 0, y0)
			sh[2].Position, sh[2].Size = U(0, 0, 0, y1), U(1, 0, 1, -y1)
			sh[3].Position, sh[3].Size = U(0, 0, 0, y0), U(0, x0, 0, y1 - y0)
			sh[4].Position, sh[4].Size = U(0, x1, 0, y0), U(1, -x1, 0, y1 - y0)
			ring.Visible = true; ring.Position = U(0, x0, 0, y0); ring.Size = U(0, x1 - x0, 0, y1 - y0)
		else
			sh[1].Position, sh[1].Size = U(), U(1, 0, 1, 0); for j = 2, 4 do sh[j].Size = U() end; ring.Visible = false
		end
	end
	local hb = game:GetService("RunService").RenderStepped:Connect(hole)
	local function close()
		hb:Disconnect(); G._tour = nil
		G.flags.tutorialDone = true; G.flags.tutorial11 = true; G.flags.tourDone = true
		for _, s2 in ipairs(steps) do if s2.id then G.flags["tip_" .. s2.id] = true end end          -- part 36: tabs that open later still get their tip
		pcall(ctx.saveG); sg:Destroy(); pcall(ctx.switchTab, "story"); pcall(N.redraw)
	end
	local function findSub(label) for _, b in ipairs(N.sr:GetChildren()) do if b:IsA("TextButton") and b.Text == label then return b end end end
	local step
	local function btn(label, col, fn, w, x) return button(r, label, col, fn, { Size = U(w, -4, 1, 0), Position = U(x, x > 0 and 4 or 0, 0, 0) }) end
	step = function(k)
		i = k; target = nil
		for _, c in ipairs(r:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local s = steps[k]
		if s.kind == "intro" then
			ttl.Text = vet and "How to play" or "A quick tour"; bd.Text = "Every open tab, one line each. Click the button that glows. New tabs explain themselves when they open."; hint.Text = ""
			if canSkip then btn("SKIP", C3(110, 100, 130), close, 0.4, 0); btn("START", GOLD, function() step(2) end, 0.6, 0.4) else btn("START", GOLD, function() step(2) end, 1, 0) end
			return
		elseif s.kind == "outro" then
			ttl.Text = "That is everything"; bd.Text = "Tabs that open later appear as you grow. The NEXT box, bottom left, always knows a good step. Press H to see this again."; hint.Text = ""
			btn("BEGIN", GOLD, close, 1, 0)
			return
		end
		ttl.Text = s.title; bd.Text = s.body .. (s.later and "  (Opens as you grow.)" or "")
		hint.Text = ("%d / %d     click   %s"):format(k - 1, total, s.label)
		local nx = btn("NEXT", GOLD, function() if i == k then step(k + 1) end end, canSkip and 0.6 or 1, canSkip and 0.4 or 0); nx.Visible = false
		if canSkip then btn("SKIP TOUR", C3(110, 100, 130), close, 0.4, 0) end
		task.spawn(function()
			local t0, done = os.clock(), false
			while sg.Parent and i == k and not done do
				local b = s.kind == "group" and N.gb[s.gi] and N.gb[s.gi].b or findSub(s.label)
				if b and b.Visible and b.AbsoluteSize.X > 0 then
					target = b
					local cn = b.MouseButton1Click:Connect(function()
						if i ~= k or done then return end; done = true
						pcall(ctx.switchTab, s.id)
						task.delay(0.15, function() if i == k and sg.Parent then step(k + 1) end end)
					end)
					while sg.Parent and i == k and not done and b.Parent and b.Visible do task.wait(0.1) end
					cn:Disconnect(); if target == b then target = nil end
				else
					if os.clock() - t0 > 2.5 then nx.Visible = true end          -- never a soft lock: no button, then a NEXT
					task.wait(0.1)
				end
			end
		end)
	end
	step(1)
end
function P.tutorialCards(force)
	G.flags = G.flags or {}
	local vet = (G.reincarnations or 0) > 0 or (G.nirvanas or 0) > 0
	if not force and (G.flags.tutorialDone or G.flags.tutorial11) then return end
	local pg = Players.LocalPlayer.PlayerGui
	if pg:FindFirstChild("XianTutorial") then return end
	local sg = mk("ScreenGui", pg, { Name = "XianTutorial", DisplayOrder = 80, IgnoreGuiInset = true, ResetOnSpawn = false })
	cinePause(sg, pg)
	local f = card(sg, GOLD, 16); f.AnchorPoint = V2(0.5, 1); f.Position = U(0.5, 0, 1, -24); f.Size = U(0, 460, 0, 0); mk("UISizeConstraint", f, { MaxSize = V2(460, 400) }); f.BackgroundColor3 = C3(14, 10, 26)
	local t = text(f, "", 18, GOLD, BOLD); local b = text(f, "", 14, INK); local dots = text(f, "", 12, DIM)
	local r = row(f, 36)
	local i = 1
	local function close() G.flags.tutorialDone = true; G.flags.tutorial11 = true; for _, s in ipairs(TUT) do G.flags["tip_" .. s[3]] = true end; pcall(ctx.saveG); sg:Destroy() end
	local nextB
	local function show() local s = TUT[i]; t.Text = s[1]; b.Text = s[2]; dots.Text = string.rep("● ", i) .. string.rep("○ ", #TUT - i); pcall(ctx.switchTab, s[3]); nextB.Text = i == #TUT and "BEGIN" or "NEXT" end
	button(r, vet and "SKIP (you have lived before)" or "SKIP", C3(110, 100, 130), close, { Size = U(0.4, -4, 1, 0) })
	button(r, "BACK", C3(110, 100, 130), function() if i > 1 then i -= 1; show() end end, { Size = U(0.2, -4, 1, 0), Position = U(0.4, 2, 0, 0) })
	nextB = button(r, "NEXT", GOLD, function() if i < #TUT then i += 1; show() else close(); ctx.switchTab("story") end end, { Size = U(0.4, 0, 1, 0), Position = U(0.6, 0, 0, 0) })
	show()
end

-- ═══════════════════════════════════════════════ tribulation prompt
function P.tribulation(onDone)
	local pg = Players.LocalPlayer.PlayerGui
	if pg:FindFirstChild("XianTrib") then return end
	local ask = require(game:GetService("ReplicatedStorage"):WaitForChild("XianBreak")).ask((G.majorRealm or 0) + 1)
	if G.gamepasses and G.gamepasses.autoBreak and not (G.flags and G.flags.autoBreakOff) then          -- part 54: the Auto Breakthrough pass
		local ok = Core.tryRealm(G)
		G._autoBroke = ok or nil
		P.toast(ok and ask[2] or (ask[3] .. " You gather yourself to try again."), ok and GREEN or RED, 4)
		if not ok then G.tribSnooze = os.clock() + 6 end
		task.defer(onDone, ok); return
	end
	local sg = mk("ScreenGui", pg, { Name = "XianTrib", DisplayOrder = 65, IgnoreGuiInset = true, ResetOnSpawn = false })
	local f = card(sg, C3(150, 120, 255), 18); f.AnchorPoint = V2(0.5, 0.5); f.Position = U(0.5, 0, 0.45, 0); f.Size = U(0, 380, 0, 0)
	local nxt = (G.majorRealm or 0) + 1          -- part 54: lightning only from Nascent Soul on; before that each realm asks for its own thing
	f.Size = U(0, 440, 0, 0)
	text(f, (ctx.MAJOR_REALMS[nxt + 1] or { name = "Breakthrough" }).name:upper(), 20, C3(190, 170, 255), BOLD, { TextXAlignment = Enum.TextXAlignment.Center })
	text(f, ask[1], 15, INK, REG, { TextXAlignment = Enum.TextXAlignment.Center })
	local c = Core.breakChance(G)
	text(f, ("Chance %.0f%%"):format(c * 100), 26, c > 0.6 and GREEN or C3(255, 180, 90), BOLD, { TextXAlignment = Enum.TextXAlignment.Center })
	local L = { ("Insight %d / %d"):format(G.insight or 0, G.insightMax or 50), ("Bloodline +%.0f%%"):format(Core.BLOOD.brk[math.max(1, Core.bloodRank(G))] * 100), ("Yard +%.1f%%"):format(Core.abodeBonus(G, "brk") * 100) }
	if (G.breakPill or 0) > 0 then table.insert(L, ("Pill +%.0f%%"):format(G.breakPill * 100)) end
	if (G.breakPity or 0) > 0 then table.insert(L, ("Past failures +%d%%"):format(G.breakPity * 8)) end
	text(f, table.concat(L, "     "), 12, DIM, REG, { TextXAlignment = Enum.TextXAlignment.Center })
	text(f, "Failing costs a quarter of your Qi, and makes the next attempt 8% likelier.", 12, DIM, REG, { TextXAlignment = Enum.TextXAlignment.Center })
	button(f, "FACE IT", C3(150, 120, 255), function()
		sg:Destroy()
		local ok, _, free = Core.tryRealm(G)
		if ok then P.toast(ask[2], GREEN, 4) else P.toast(free and (ask[3] .. " Your blood pays the price.") or (ask[3] .. " A quarter of your Qi scatters."), RED, 4) end
		onDone(ok)
	end)
	button(f, "Prepare more", C3(110, 100, 130), function() sg:Destroy(); G.tribSnooze = os.clock() + 12; onDone(nil) end)
end

function P.build(c)
	ctx, G, C, panels = c, c.G, c.C, c.tabPanels
	P.rebuild = {}
	for _, n in ipairs({ "arsenal" }) do local ok, e = pcall(P[n]); if not ok then warn("XianPanels " .. n .. ": " .. tostring(e)) end end
	local ok, e = pcall(P.qol); if not ok then warn("XianPanels qol: " .. tostring(e)) end
end
P.kit = { mk = mk, card = card, text = text, button = button, row = row, bar = bar, wipe = wipe, head = head, round = round, line = line }
return P
