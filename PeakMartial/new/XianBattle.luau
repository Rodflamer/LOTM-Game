-- XianBattle v13: turn battles you can read. The foe shows its next move; Focus pays for your answers. Rules are pure (tested headless).
local B = {}
B.FOCUS = 6
B.ARTS = {
	{ id = "strike", name = "Strike", cost = 0, desc = "Solid hit. Gain 1 extra Focus." },
	{ id = "twin", name = "Twin Strike", cost = 1, desc = "Two fast hits, each can crit." },
	{ id = "guard", name = "Guard", cost = 0, desc = "Take 35% and counter attacks." },
	{ id = "element", name = "Element Art", cost = 2, desc = "" },
	{ id = "breathe", name = "Circulate", cost = 2, desc = "Restore 20% vitality." },
	{ id = "burst", name = "Qi Burst", cost = 3, desc = "One huge blow." },
}
B.INTENT = {
	strike = { "Attack", 1, "It will attack." }, heavy = { "Heavy blow", 2, "A heavy blow is coming. Guard it." },
	guard = { "Guarding", 0, "It is guarding: your hits are halved." }, gather = { "Gathering Qi", 0, "It is gathering Qi. Strike hard now, guard next." },
	release = { "Release", 2.4, "It will release all its Qi. Guard!" },
}
local FAM = {
	{ "burn", { "fire", "flame", "ember", "lava", "magma", "sun", "ash", "blaze" }, "Burns for three rounds." },
	{ "stun", { "lightning", "thunder", "storm", "time", "sound" }, "May stun the foe." },
	{ "chill", { "ice", "frost", "snow", "water", "mist", "river", "ocean", "rain" }, "Weakens its next attack." },
	{ "drain", { "dark", "shadow", "void", "blood", "death", "chaos", "poison", "moon", "yin" }, "Drains vitality." },
	{ "mend", { "light", "wood", "nature", "life", "holy", "yang", "star" }, "Heals you a little." },
}
function B.family(name)
	local n = string.lower(name or "")
	for _, f in ipairs(FAM) do for _, w in ipairs(f[2]) do if string.find(n, w, 1, true) then return f[1], f[3] end end end
	return "pierce", "Breaks through guards."
end
local function nextIntent(s)
	if s.intent == "gather" then return "release" end
	local r = s.rnd()
	return r < 0.5 and "strike" or r < 0.74 and "heavy" or r < 0.88 and "guard" or "gather"
end
-- me: hp max atk crit ult(nil or {name mult charge}) rank family regen steal revive     foe: name hp max atk
function B.new(me, foe, o)
	o = o or {}
	return { me = me, foe = foe, focus = 2 + (me.tide and 3 or 0), round = 1, charge = 0, burn = 0, chill = false, rounds = o.rounds, rnd = o.rnd or math.random, intent = "strike" }
end
function B.can(s, id)
	if s.over then return false end
	if id == "ult" then return s.me.ult ~= nil and s.charge >= s.me.ult.charge end
	for _, a in ipairs(B.ARTS) do if a.id == id then return s.focus >= a.cost end end
	return false
end
local function r0(x) return math.max(1, math.floor(x)) end
function B.act(s, id, fmt)
	if not B.can(s, id) then return nil end
	fmt = fmt or tostring
	local me, foe, out = s.me, s.foe, { dealt = 0, taken = 0, lines = {} }
	local function say(t, k) table.insert(out.lines, { t, k or "n" }) end
	local function hit(m, pierce, label)
		local crit = s.rnd() < me.crit
		local d = r0(me.atk * m * (0.9 + s.rnd() * 0.2) * (crit and 1.8 or 1) * ((s.intent == "guard" and not pierce) and 0.5 or 1))
		foe.hp = math.max(0, foe.hp - d); out.dealt += d; out.crit = out.crit or crit
		if me.steal > 0 then me.hp = math.min(me.max, me.hp + d * me.steal) end
		say(("%s hits for %s%s"):format(label, fmt(d), crit and ", critical" or ""), crit and "g" or "n")
	end
	local guard, stun = false, false
	for _, a in ipairs(B.ARTS) do if a.id == id then s.focus -= a.cost end end
	if id == "strike" then hit(1, false, "Strike"); s.focus += 1
	elseif id == "twin" then hit(0.75, false, "First strike"); hit(0.75, false, "Second strike")
	elseif id == "guard" then guard = true; say("You raise your guard", "b")
	elseif id == "burst" then hit(2.3, false, "Qi Burst")
	elseif id == "breathe" then local h = me.max * 0.2; me.hp = math.min(me.max, me.hp + h); say("You restore " .. fmt(r0(h)), "b")
	elseif id == "element" then
		hit(1.3, me.family == "pierce", "Element Art")
		if me.family == "burn" then s.burn = 3 elseif me.family == "stun" then stun = s.rnd() < 0.45 elseif me.family == "chill" then s.chill = true
		elseif me.family == "drain" then me.hp = math.min(me.max, me.hp + me.max * 0.07) elseif me.family == "mend" then me.hp = math.min(me.max, me.hp + me.max * 0.08) end
	elseif id == "ult" then s.charge = 0; hit(me.ult.mult, true, me.ult.name) end
	if id ~= "ult" then s.charge = math.min(me.ult and me.ult.charge or 100, s.charge + (18 + (me.rank or 0) * 2) * (1 + (me.mind or 0))) end
	if foe.hp > 0 and s.burn > 0 then s.burn -= 1; local d = r0(me.atk * 0.35); foe.hp = math.max(0, foe.hp - d); out.dealt += d; say("Fire burns for " .. fmt(d), "g") end
	-- the foe's turn
	local I = B.INTENT[s.intent]
	if foe.hp > 0 then
		if stun then say(foe.name .. " is stunned", "b")
		elseif I[2] > 0 then
			if s.rnd() < 0.08 then say("You slip past " .. foe.name, "b")
			else
				local d = r0(foe.atk * I[2] * (0.85 + s.rnd() * 0.3) * (guard and 0.35 or 1) * (s.chill and 0.5 or 1) * (1 - (me.guard or 0)))
				if me.iron then me.iron = false; d = 0; say("Iron Hour: the blow does nothing", "b") end
				me.hp = math.max(0, me.hp - d); out.taken = d; s.chill = false
				say(("%s: %s for %s"):format(foe.name, I[1]:lower(), fmt(d)), "r")
			end
			if guard and me.hp > 0 then hit(I[2] > 1 and 0.9 or 0.5, true, "Counter") end
		end
	end
	if me.hp > 0 and me.regen > 0 then me.hp = math.min(me.max, me.hp + me.max * me.regen) end
	if me.hp <= 0 and me.revive then me.revive = false; me.hp = me.max * 0.3; say("Your bloodline refuses to die", "g") end
	s.focus = math.min(B.FOCUS, s.focus + 1)
	if foe.hp <= 0 then s.over = "won" elseif me.hp <= 0 then s.over = "lost" elseif s.rounds and s.round >= s.rounds then s.over = "won"; say("You endured " .. s.rounds .. " rounds", "g") end
	s.round += 1; s.intent = nextIntent(s)
	return out
end

function B.instinct(s)
	if B.can(s, "ult") and s.intent ~= "heavy" and s.intent ~= "release" then return "ult" end
	if s.intent == "heavy" or s.intent == "release" then return "guard" end
	if s.me.hp < s.me.max * 0.4 and B.can(s, "breathe") then return "breathe" end
	if s.intent == "guard" then return (s.me.family == "pierce" and B.can(s, "element")) and "element" or "strike" end
	if B.can(s, "burst") then return "burst" end
	return B.can(s, "twin") and "twin" or "strike"
end
function B.me(G, P, Core, XC)
	local br, ws = Core.bloodRank(G), Core.weaponStats(G)
	return { hp = G.hpMax or 50, max = G.hpMax or 50, atk = math.max(1, XC.getPlayerAtk(G)), crit = ws.crit, ult = Core.ult(G), rank = ws.rank, family = (B.family(G.elementAffinity and G.elementAffinity.name)), regen = br >= 6 and 0.02 or 0, revive = br >= 7, tide = Core.hasSign(G, "tide"), iron = Core.hasSign(G, "iron"), guard = math.min(0.6, Core.traitB(G, "guard") + Core.hyB(G, "guard") + Core.conB(G, "guard")), mind = Core.traitB(G, "mind") + Core.conB(G, "mind"), steal = math.min(0.6, Core.traitB(G, "drain") + Core.hyB(G, "drain") + Core.conB(G, "drain") + (br >= 8 and 0.1 or 0)) }
end
function B.quick(me, foe) local s = B.new(me, foe); local n = 0; while not s.over and n < 60 do n += 1; B.act(s, B.instinct(s)) end return s.over == "won", n, s end

-- ═════════════════════════════════ the screen
function B.open(ctx, P, Core, quest, npc)
	local RS, Tween = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
	local K, G = P.kit, ctx.G
	local mk, card, text, button, row, bar, round, line = K.mk, K.card, K.text, K.button, K.row, K.bar, K.round, K.line
	local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
	local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
	local GOLD, GREEN, RED, BLUE, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(130, 195, 255), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
	local XC, XQ = require(RS.XianCombat), require(RS.XianQuests)
	local gui = ctx.tabPanels.cultivate:FindFirstAncestorOfClass("ScreenGui")
	local old = gui:FindFirstChild("XBattle"); if old then old:Destroy() end
	G.quests = G.quests or {}; for _, k in ipairs({ "active", "completed", "notifications" }) do if type(G.quests[k]) ~= "table" then G.quests[k] = {} end end
	local _, famText = B.family(G.elementAffinity and G.elementAffinity.name)
	local s = B.new(B.me(G, P, Core, XC),
		{ name = npc.name, hp = math.floor(npc.currentHp * ((G.flags and G.flags.hard) and 1.25 or 1)), max = math.floor(npc.maxHp * ((G.flags and G.flags.hard) and 1.25 or 1)), atk = math.max(1, math.floor(npc.atk * ((G.flags and G.flags.hard) and 1.25 or 1))) }, { rounds = quest.surviveRounds })          -- v27: HARD foes hit harder
	local ov = mk("TextButton", gui, { Name = "XBattle", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(4, 3, 9), BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "", ZIndex = 200 })
	local box = mk("ScrollingFrame", ov, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1, -32, 1, -24), BackgroundColor3 = C3(15, 14, 21), BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = U(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 201 })
	round(box, 12); line(box, C3(60, 54, 80), 1); mk("UISizeConstraint", box, { MaxSize = V2(760, 560) })
	mk("UIPadding", box, { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) })
	mk("UIListLayout", box, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	text(box, quest.name, 20, INK, BOLD)
	local hp = row(box, 60)
	local function side(x, name, col)
		local f = round(mk("Frame", hp, { Position = U(x, x > 0 and 5 or 0, 0, 0), Size = U(0.5, -5, 1, 0), BackgroundColor3 = C3(22, 20, 31), BorderSizePixel = 0 }), 10)
		mk("UIPadding", f, { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		text(f, name, 14, col, BOLD, { Size = U(0.6, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		local v = text(f, "", 13, INK, BOLD, { Size = U(0.4, 0, 0, 18), Position = U(0.6, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
		local b = bar(f, col, 10); b.Parent.Position = U(0, 0, 0, 28)
		return { f = f, v = v, b = b }
	end
	local A, Z = side(0, "You", GREEN), side(0.5, npc.name, RED)
	local ic = card(box, RED, 10); local it = text(ic, "", 14, RED, BOLD)
	local fr = row(box, 20); text(fr, "Focus", 13, BLUE, BOLD, { Size = U(0, 60, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	local pips = {}
	for i = 1, B.FOCUS do pips[i] = round(mk("Frame", fr, { AnchorPoint = V2(0, 0.5), Position = U(0, 40 + i * 22, 0.5, 0), Size = U(0, 14, 0, 14), BackgroundColor3 = BLUE, BorderSizePixel = 0 }), 7) end
	local gr = mk("Frame", box, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", gr, { CellSize = U(1 / 3, -6, 0, 62), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local btn, act = {}, nil
	for i, a in ipairs(B.ARTS) do
		local b = button(gr, "", a.cost > 0 and C3(70, 100, 160) or GREY, function() act(a.id) end, { LayoutOrder = i, ClipsDescendants = true })
		text(b, a.name, 14, INK, BOLD, { Position = U(0, 10, 0, 8), Size = U(1, -70, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false })
		text(b, a.cost > 0 and (a.cost .. " Focus") or "free", 12, a.cost > 0 and BLUE or DIM, BOLD, { Position = U(0, 10, 0, 8), Size = U(1, -20, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
		text(b, a.id == "element" and famText or a.desc, 12, C3(200, 198, 214), REG, { Position = U(0, 10, 0, 27), Size = U(1, -20, 0, 32), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Top })
		btn[a.id] = b
	end
	local ub = s.me.ult and button(box, "", C3(255, 140, 80), function() act("ult") end, { Size = U(1, 0, 0, 40), TextSize = 14 }) or nil
	local uf = ub and round(mk("Frame", ub, { BackgroundColor3 = C3(255, 140, 80), BackgroundTransparency = 0.65, BorderSizePixel = 0, Size = U(0, 0, 1, 0) }), 7) or nil
	local lg = mk("Frame", box, { BackgroundTransparency = 1, Size = U(1, 0, 0, 112), ClipsDescendants = true }); mk("UIListLayout", lg, { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
	local lines = {}
	local COL = { n = INK, g = GOLD, b = BLUE, r = RED }
	local function say(t, k)
		table.insert(lines, 1, text(lg, t, 13, COL[k] or INK, REG, { ZIndex = 202 }))
		while #lines > 6 do table.remove(lines):Destroy() end
		for i, l in ipairs(lines) do l.LayoutOrder = i; l.TextTransparency = (i - 1) * 0.12 end
	end
	local foot = row(box, 36)
	local fb = button(foot, quest.mission and "Withdraw" or "Flee   -3 karma", GREY, nil, { Size = U(0, 180, 1, 0) })
	local function pop(f, t, col)
		local l = text(f, t, 20, col, BOLD, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 160, 0, 24), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, ZIndex = 220 })
		Tween:Create(l, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Position = U(0.5, 0, 0, -6), TextTransparency = 1, TextStrokeTransparency = 1 }):Play(); task.delay(0.8, function() l:Destroy() end)
	end
	for _, d in ipairs(box:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 202 end end
	for _, b in pairs(btn) do for _, t in ipairs(b:GetChildren()) do if t:IsA("GuiObject") then t.ZIndex = 203 end end end
	if uf then uf.ZIndex = 201; ub.ZIndex = 202 end
	local function draw()
		local function s1(X, c, m) X.v.Text = Core.fmt(math.ceil(c)) .. " / " .. Core.fmt(m); Tween:Create(X.b, TweenInfo.new(0.2), { Size = U(math.clamp(c / m, 0, 1), 0, 1, 0) }):Play() end
		s1(A, s.me.hp, s.me.max); s1(Z, s.foe.hp, s.foe.max)
		local I = B.INTENT[s.intent]
		it.Text = s.over and (s.over == "won" and "Victory" or "Defeat") or (I[3] .. (s.rounds and ("    Endure: round %d of %d"):format(s.round, s.rounds) or ""))
		it.TextColor3 = s.over == "won" and GREEN or (s.over or I[2] >= 2) and RED or I[2] == 0 and BLUE or GOLD
		local st = ic:FindFirstChildOfClass("UIStroke"); if st then st.Color = it.TextColor3 end
		for i, p in ipairs(pips) do p.BackgroundTransparency = i <= s.focus and 0 or 0.8 end
		for id, b in pairs(btn) do local on = B.can(s, id); b.BackgroundTransparency = on and 0 or 0.6; for _, t in ipairs(b:GetChildren()) do if t:IsA("TextLabel") then t.TextTransparency = on and 0 or 0.55 end end end
		if ub then
			local k = s.charge / s.me.ult.charge
			ub.Text = k >= 1 and ("ULTIMATE   " .. s.me.ult.name) or ("%s   %d%%"):format(s.me.ult.name, math.floor(k * 100)); ub.BackgroundTransparency = k >= 1 and 0 or 0.5
			Tween:Create(uf, TweenInfo.new(0.2), { Size = U(math.clamp(k, 0, 1), 0, 1, 0) }):Play()
		end
	end
	local function finish()
		if s.over == "won" then
			pcall(P.count, "fight"); Core.addMastery(G, 15)
			if quest.onWin then for _, l in ipairs(quest.onWin() or {}) do say(l, "g") end; fb.Text = "Close"; for _, f in ipairs({ ctx.updateSidebar, ctx.saveG }) do pcall(f) end return end
			G.inventory = G.inventory or {}
			local got = {}
			for _, i in ipairs(XQ.rollLoot(quest.npcTemplate and quest.npcTemplate.difficulty or 1, Core.hasSign(G, "reap") and 3 or 2)) do table.insert(G.inventory, i); table.insert(got, i.name) end
			G.spiritStones = (G.spiritStones or 0) + (quest.rewardSS or 0)
			say("Won " .. Core.fmt(quest.rewardSS or 0) .. " stones" .. (#got > 0 and (", " .. table.concat(got, ", ")) or ""), "g")
			G.quests.completed = G.quests.completed or {}; G.quests.completed[quest.id] = { completedAt = os.time() }; G.quests.active[quest.id] = nil
		else
			G.quests.active[quest.id] = nil; if quest.onLose then quest.onLose() end
			if G.flags and G.flags.arcTest and ctx.arcTestDeath then task.defer(ctx.arcTestDeath) end          -- v26: dying on a test arc resets story and cultivation
			say(quest.mission and "You are carried home. Nothing is lost." or "You lost. Grow stronger and return.", "r")
		end
		for _, f in ipairs({ ctx.updateSidebar, ctx.saveG }) do pcall(f) end
		fb.Text = "Close"
		for _, id in ipairs({ "sect", "quest" }) do if P.rebuild[id] then pcall(P.rebuild[id]) end end
	end
	local busy = 0
	act = function(id)
		if os.clock() < busy or not B.can(s, id) then return end
		busy = os.clock() + 0.22
		local o = B.act(s, id, Core.fmt); if not o then return end
		Core.addMastery(G, 3)
		for _, l in ipairs(o.lines) do say(l[1], l[2]) end
		if o.dealt > 0 then pop(Z.f, "-" .. Core.fmt(o.dealt), o.crit and GOLD or INK) end
		if o.taken > 0 then pop(A.f, "-" .. Core.fmt(o.taken), RED) end
		if s.over then finish() end
		draw()
	end
	fb.MouseButton1Click:Connect(function()
		if not s.over then G.quests.active[quest.id] = nil; if not quest.mission then G.karma = math.clamp((G.karma or 0) - 3, -250, 250) end end
		ov:Destroy()
	end)
	if npc.description and npc.description ~= "" then say(npc.description, "n") end
	draw()
	return s
end
return B
