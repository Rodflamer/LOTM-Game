-- XianForest v15: eight woods. Hunt (quick or by hand), forage for herbs, track and catch pets. Vigour comes back by itself.
local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local Core, P, Life, B, Art = require(RS:WaitForChild("XianCore")), require(RS:WaitForChild("XianPanels")), require(RS:WaitForChild("XianLife")), require(RS:WaitForChild("XianBattle")), require(RS:WaitForChild("XianRealmArt"))
local K, k = P.kit, Art.kit
local mk, card, text, button, row, bar, wipe, round, line = K.mk, K.card, K.text, K.button, K.row, K.bar, K.wipe, K.round, K.line
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
local F = {}
local ctx, G, panels, Shared
local function rc(r) return (ctx.XianData.RARITY_COLORS and ctx.XianData.RARITY_COLORS[r]) or C3(180, 180, 180) end
local function changed() for _, f in ipairs({ ctx.recalcMult, ctx.recalcHp, ctx.updateSidebar, ctx.saveG }) do pcall(f) end end
-- the wood, drawn: near and far trees, drifting light
function F.scene(par, w, h)
	local W = Life.WOODS[w]; local c = C3(W[6][1], W[6][2], W[6][3])
	local s = round(mk("Frame", par, { Size = U(1, 0, 0, h), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }), 10)
	mk("UIGradient", s, { Color = ColorSequence.new(c:Lerp(C3(20, 22, 40), 0.75), c:Lerp(C3(16, 20, 26), 0.35)), Rotation = 90 })
	k.disc(s, 180, -50, 30, c:Lerp(Color3.new(1, 1, 1), 0.7), { z = 1, t = 0.2 })
	for layer = 1, 3 do
		local col = c:Lerp(C3(10, 14, 18), 0.35 + layer * 0.18)
		for i = -12, 12 do
			local x, hgt = i * 78 + layer * 27, 90 + ((i * 37 + layer * 53) % 60) - layer * 4
			k.seg(s, x, 120, x, 120 - hgt, 5 + layer * 2, col, { z = 1 + layer })
			if w % 2 == 1 then for j = 0, 2 do k.disc(s, x + (j - 1) * 16, 120 - hgt - 6 + (j % 2) * 10, 20 + layer * 3, col, { z = 1 + layer }) end
			else for j = 0, 3 do k.box(s, x, 120 - hgt + j * 17, 30 + j * 13, 30 + j * 13, col, { rot = 45, z = 1 + layer, r = 4 }) end end
		end
	end
	k.box(s, 0, 128, 2400, 60, c:Lerp(C3(8, 10, 12), 0.75), { z = 5 })
	local m = k.motes(s, 18, c:Lerp(Color3.new(1, 1, 1), 0.65), 2, 6)
	return s, function(T) for i, o in ipairs(m) do local q = (T * 0.07 + o.k) % 1; o.f.Position = k.at(-700 + ((i * 97 + T * 9) % 1400), 100 - q * 190 + math.sin(T + i) * 8); o.f.BackgroundTransparency = 0.3 + 0.6 * math.abs(math.sin(T * 1.4 + i)) end end
end
function F.build(c, sh)
	ctx, G, panels, Shared = c, c.G, c.tabPanels, sh
	local p = panels.forest
	local w, tab, busy, meet, log = nil, "Wood", false, nil, {}
	local tick, T, acc = nil, 0, 0
	Run.Heartbeat:Connect(function(dt) if not p.Visible or not tick then return end; T += dt; acc += dt; if acc < 0.05 then return end; acc = 0; if not pcall(tick, T) then tick = nil end end)
	local function say(t, col) table.insert(log, 1, { t, col or INK }); while #log > 6 do table.remove(log) end end
	local build
	local function win(kk)
		return function()
			P.count("hunt")
			local out = { }
			local st = math.floor(26 * 2.2 ^ math.min(G.majorRealm or 0, 20) * kk * Core.incomeMult(G) * (1 + w * 0.12)); G.spiritStones = (G.spiritStones or 0) + st
			table.insert(out, "+" .. Core.fmt(st) .. " stones")
			local h = Life.herb(G, w, 1 + (math.random() < 0.4 and 1 or 0)); if h ~= "" then table.insert(out, h) end
			local XQ = require(RS.XianQuests)
			if math.random() < 0.22 + (Core.hasSign(G, "reap") and 0.15 or 0) then G.inventory = G.inventory or {}; for _, i in ipairs(XQ.rollLoot(0.7 + w * 0.2, 1)) do table.insert(G.inventory, i); table.insert(out, i.name) end end
			for _, id in ipairs(Life.forest(G).out) do if Life.petXp(Life.forest(G).pets[id], 2) then P.toast(Life.PETBY[id][2] .. " grew to level " .. Life.forest(G).pets[id].lv, GREEN) end end
			return out
		end
	end
	local function hunt(quick)
		if busy then return end
		if not Life.spend(G, 2) then P.toast("Too tired. Vigour returns over time.", RED) return end
		local XC = require(RS.XianCombat)
		local atk, hp = math.max(1, XC.getPlayerAtk(G)), G.hpMax or 50
		local foe, kk = Life.beast(G, w, atk, hp)
		if quick then
			local hm = (G.flags and G.flags.hard) and 1.25 or 1          -- v27: HARD foes are stronger here too
			local won, n = B.quick(B.me(G, P, Core, XC), { name = foe.name, hp = math.floor(foe.maxHp * hm), max = math.floor(foe.maxHp * hm), atk = math.max(1, math.floor(foe.atk * hm)) })
			if won then P.count("fight"); Core.addMastery(G, 8); say(foe.name .. " falls in " .. n .. " rounds:  " .. table.concat(win(kk)(), ", "), GREEN) else say("The " .. foe.name:lower() .. " was too much. You limp home.", RED) end
			changed(); build()
		else
			B.open(ctx, P, Core, { mission = true, id = "forest", name = Life.WOODS[w][1], npcTemplate = { difficulty = 1 }, onWin = function() local o = win(kk)(); say("You beat the " .. foe.name:lower() .. ":  " .. table.concat(o, ", "), GREEN); changed(); build(); return o end, onLose = function() say("You were carried out of the wood.", RED); build() end }, foe)
		end
	end
	build = function()
		wipe(p); tick = nil
		local f = Life.forest(G)
		w = w or 1; for i, x in ipairs(Life.WOODS) do if (G.majorRealm or 0) >= x[2] and not meet and tab == "Wood" and not F.picked then w = i end end
		text(p, "Forest", 22, INK, BOLD)
		pcall(function() local PA = require(RS:WaitForChild("XianArt")); local wk = ({ "wood_whisper", "wood_redroot", "wood_mistfang", "wood_frostpine", "wood_thunder", "wood_sunken", "wood_starfall", "wood_nameless" })[w]; PA.banner(p, tab == "Pets" and "forest2" or (wk and PA.id(wk) and wk) or ("forest" .. math.clamp(math.ceil(w * 3 / #Life.WOODS), 1, 3)), 200, tab ~= "Pets" and Life.WOODS[w] and Life.WOODS[w][1] or nil) end)          -- v27: deeper woods, deeper paintings
		local r = row(p, 32); mk("UIListLayout", r, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		for _, n in ipairs({ "Wood", "Pets" }) do local b = button(r, n, tab == n and GOLD or C3(70, 64, 92), function() tab = n; build() end, { Size = U(0, 112, 1, 0), TextSize = 12 }); if tab ~= n then b.TextColor3 = DIM end end
		if tab == "Pets" then
			local n = 0; for _ in pairs(f.pets) do n += 1 end
			text(p, ("%d of %d found     %d of 3 walking with you"):format(n, #Life.PETS, #f.out), 13, GOLD, BOLD)
			text(p, "The three beside you lend their traits, stronger with every level. Feed them herbs, or take them hunting.", 12, DIM)
			for pass = 1, 3 do for _, x in ipairs(Life.PETS) do
				local o = f.pets[x[1]]; local out = table.find(f.out, x[1])
				if (pass == 1 and out) or (pass == 2 and o and not out) or (pass == 3 and not o) then
					if o then
						local q = card(p, rc(x[3]), 10); local rr = row(q, 40)
						text(rr, x[2] .. "   level " .. o.lv, 15, rc(x[3]), BOLD, { Size = U(1, -250, 0, 20), AutomaticSize = Enum.AutomaticSize.None }); text(rr, x[6], 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -250, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
						button(rr, out and "Beside you" or "Call", out and GREEN or GREY, function() if not Life.petToggle(G, x[1]) then P.toast("Three are already with you", RED) end; changed(); build() end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 116, 0, 32) })
						button(rr, "Feed", C3(120, 160, 90), function()
							local A = G.alchemy and G.alchemy.ingredients or {}
							for _, h in ipairs(Life.HERBS) do if (A[h] or 0) > 0 then local _, up = Life.feedPet(G, x[1], h); P.toast(x[2] .. " ate a " .. h .. (up and "  and grew!" or ""), GREEN); changed(); build() return end end
							P.toast("You have no herbs", RED)
						end, { AnchorPoint = V2(1, 0.5), Position = U(1, -124, 0.5, 0), Size = U(0, 100, 0, 32) })
						local kk = 0.7 * (1 + 0.05 * (o.lv - 1)); local tx = {}; for _, t in ipairs(Core.traits({ id = x[1], name = x[2], rarity = x[3], traits = x[4] })) do table.insert(tx, ("%s +%.1f%%"):format(t.name, t.v * kk * 100)) end
						text(q, x[3] .. "     " .. table.concat(tx, "     "), 12, GREEN, BOLD); bar(q, GOLD, 5).Size = U(o.lv >= 30 and 1 or (o.xp or 0) / Life.petNeed(o.lv), 0, 1, 0)
					else local q = card(p, nil, 8); text(q, "Not yet met     " .. x[3] .. "     " .. Life.WOODS[x[5]][1], 13, C3(110, 104, 130), BOLD) end
				end
			end end
			return
		end
		-- which wood
		local rr = mk("Frame", p, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", rr, { CellSize = U(0.25, -6, 0, 36), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
		for i, x in ipairs(Life.WOODS) do
			local open = (G.majorRealm or 0) >= x[2]
			button(rr, open and x[1] or ("Realm " .. (x[2] + 1)), i == w and GOLD or open and C3(90, 110, 90) or C3(50, 46, 62), function() if open and not busy then w = i; F.picked = true; meet = nil; build() end end, { TextSize = 12, LayoutOrder = i })
		end
		local host = mk("Frame", p, { BackgroundTransparency = 1, Size = U(1, 0, 0, 230) })
		local s; s, tick = F.scene(host, w, 230)
		text(s, Life.WOODS[w][1], 20, Color3.new(1, 1, 1), BOLD, { Position = U(0, 16, 0, 12), Size = U(0.7, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.None, ZIndex = 20, TextStrokeTransparency = 0.6 })
		text(s, Life.WOODS[w][3], 13, C3(224, 226, 232), REG, { Position = U(0, 16, 0, 36), Size = U(0.8, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, ZIndex = 20, TextStrokeTransparency = 0.7 })
		local en = text(s, "", 13, GOLD, BOLD, { AnchorPoint = V2(1, 0), Position = U(1, -16, 0, 14), Size = U(0, 220, 0, 20), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 20, TextStrokeTransparency = 0.6 })
		local base = tick
		tick = function(TT) base(TT); local ff = Life.forest(G); en.Text = "Vigour " .. ff.e .. " / " .. Life.ENERGY .. (ff.e < Life.ENERGY and ("    +1 in " .. math.max(0, Life.REGEN - (os.time() - ff.at)) .. " s") or "") end
		if meet then
			local x = meet
			local q = card(p, rc(x[3]), 14); text(q, "You meet a " .. x[2], 18, rc(x[3]), BOLD); text(q, x[6], 13, INK); text(q, x[3] .. "     " .. (Core.traitText({ id = x[1], name = x[2], rarity = x[3], traits = x[4] })), 12, GREEN, BOLD)
			local A = G.alchemy and G.alchemy.ingredients or {}; local herb = A["Spirit Herb"] or 0
			local r2 = row(q, 38)
			for i, b in ipairs({ { "Hold out a hand", 0 }, { "Offer 2 herbs", 2 }, { "Offer 5 herbs", 5 } }) do
				local ok = herb >= b[2]
				button(r2, ("%s   %.0f%%"):format(b[1], Life.catchChance(G, x, b[2]) * 100), ok and GOLD or GREY, function()
					if not ok then P.toast("Not enough Spirit Herb", RED) return end
					if b[2] > 0 then A["Spirit Herb"] -= b[2] end
					meet = nil
					if Life.catch(G, x, b[2]) then P.toast(x[2] .. " will come with you", rc(x[3]), 5); say(x[2] .. " joined you.", rc(x[3])); P.count("pet") else say(x[2] .. " looked at you for a while, and left.", DIM) end
					changed(); build()
				end, { Size = U(1 / 3, -6, 1, 0), Position = U((i - 1) / 3, (i - 1) * 3, 0, 0), TextSize = 12 })
			end
			button(q, "Leave it be", GREY, function() meet = nil; build() end)
		else
			local r2 = row(p, 48)
			for i, b in ipairs({ { "Quick hunt\n2 vigour", RED, function() hunt(true) end }, { "Hunt by hand\n2 vigour", C3(200, 110, 70), function() hunt(false) end }, { "Search for herbs\n1 vigour", C3(100, 170, 90), function()
				if not Life.spend(G, 1) then P.toast("Too tired. Vigour returns over time.", RED) return end
				P.count("forage"); local h = Life.herb(G, w, 2 + math.random(0, 2)); say("You find " .. h .. ".", GREEN)
				if math.random() < 0.06 then local st = math.floor(60 * 2.2 ^ math.min(G.majorRealm or 0, 20) * Core.incomeMult(G)); G.spiritStones = (G.spiritStones or 0) + st; say("And, under the roots, " .. Core.fmt(st) .. " stones.", GOLD) end
				changed(); build()
			end }, { "Track a pet\n3 vigour", C3(110, 130, 220), function()
				if not Life.spend(G, 3) then P.toast("Too tired. Vigour returns over time.", RED) return end
				if math.random() < 0.22 then say("Tracks, and then a stream, and then no tracks.", DIM); build() return end
				meet = Life.track(G, w); changed(); build()
			end } }) do button(r2, b[1], b[2], b[3], { Size = U(0.25, -6, 1, 0), Position = U((i - 1) / 4, (i - 1) * 2, 0, 0), TextSize = 13 }) end
		end
		if #log > 0 then local q = card(p, nil, 12); for i, l in ipairs(log) do text(q, l[1], 13, l[2], REG, { TextTransparency = (i - 1) * 0.12 }) end end
		local A = G.alchemy and G.alchemy.ingredients or {}; local o = {}; for _, h in ipairs(Life.HERBS) do table.insert(o, h .. " " .. (A[h] or 0)) end
		text(p, table.concat(o, "     "), 12, DIM)
	end
	P.rebuild.forest = build
	p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then build() end end)
end
return F
