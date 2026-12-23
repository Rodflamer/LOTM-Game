-- XianNav v13: the clean shell. Six groups instead of twenty-one loose tabs, a quiet sidebar, the log on demand.
local RS, Players, Tween = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("TweenService")
local Core, P = require(RS:WaitForChild("XianCore")), require(RS:WaitForChild("XianPanels"))
local K = P.kit
local mk, text, button, bar, round, line = K.mk, K.text, K.button, K.bar, K.round, K.line
local N = {}
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242)
local BG1, BG2 = C3(12, 11, 18), C3(17, 15, 25)
N.GROUPS = {
	{ "Cultivate", C3(150, 120, 255), { { "cultivate", "Cultivate" }, { "steady", "Breath & Vow" }, { "realms", "Realms" }, { "body", "Body" }, { "abode", "Abode" }, { "forest", "Forest" }, { "alchemy", "Alchemy" }, { "incomeugrade", "Meridians" } } },
	{ "Story", C3(255, 190, 90), { { "story", "Journey" }, { "chronicle", "Chronicle" }, { "storyflow", "Story map" }, { "library", "Secrets" } } },
	{ "Quests", C3(110, 220, 150), { { "quest", "Quests" }, { "sect", "Sect" }, { "wounds", "Old wounds" }, { "jobs", "Work" } } },
	{ "Fortune", C3(255, 130, 150), { { "gacha", "Rolls" }, { "market", "Merchant" }, { "artifact", "Arsenal" } } },
	{ "Rebirth", C3(200, 120, 255), { { "reincarnation", "Rebirth" }, { "reinctree", "Path tree" }, { "hybrid", "Hybrid" } } },
	{ "Self", C3(110, 200, 230), { { "stats", "Cultivator" }, { "inventory", "Inventory" }, { "leaderboard", "Ranks" }, { "store", "Store" }, { "updates", "Updates" } } },          -- part 57: Meridians, Sect and Updates are back in the menu; the ink menu had no way to any of them
}
-- v2 (2026-12-15): tabs open as you grow, breakthroughs land on screen (idle Qi removed in v3)
N.GATE = { wounds = 999, chronicle = 2, inventory = 1, quest = 1, realms = 2, incomeugrade = 2, body = 3, jobs = 3, leaderboard = 3, artifact = 3, abode = 5, storyflow = 5, library = 8, sect = 8, forest = 10, alchemy = 10, reincarnation = 20, reinctree = 20, hybrid = 20 }
N.NEWS = { wounds = "Old wounds: what hurt you is waiting, and can be beaten", chronicle = "Chronicle: everyone you met, everything you did, and what is hunting you", inventory = "Inventory: everything you carry", quest = "Quests: goals that pay out", realms = "Realms: the road ahead, all thirty of them", incomeugrade = "Meridians: turn Spirit Stones into permanent Qi", body = "Body: train six stats that change how you cultivate", jobs = "Work: earn Spirit Stones on the side", leaderboard = "Ranks: see who climbs fastest", artifact = "Arsenal: refine your weapon soul", abode = "Abode: build a house; every room is a bonus", storyflow = "Story map: every road you could take", library = "Secrets: spend Insight on lore and techniques", sect = "Sect: duties, missions and allies", forest = "Forest: tame spirit beasts", alchemy = "Alchemy: brew pills", reincarnation = "Rebirth: start a stronger life", reinctree = "Path tree: spend rebirth points", hybrid = "Hybrid: fuse two paths" }
function N.open(G, id)
	if G._tour then return true end          -- v17: the guided tour shows every tab once
	local vet = (G.reincarnations or 0) > 0 or (G.nirvanas or 0) > 0
	if G.path == nil or G.path == "none" then return id == "story" or id == "updates" or (vet and id ~= "cultivate") end          -- part 57: a new life used to shut every tab you had until a path was chosen
	if vet then return true end
	if id == "wounds" and G.flags and type(G.flags.trauma) == "table" and next(G.flags.trauma) then return true end          -- part 54: opens with your first wound
	local need = N.GATE[id]; if not need then return true end
	if G.flags and G.flags.tabOpen and G.flags.tabOpen[id] then return true end
	return math.max((G.majorRealm or 0) * 10 + (G.minorRealm or 0), (tonumber(G.bestRealm) or 0) * 10) >= need          -- the best realm you ever stood in counts: a tab, once earned, stays
end
-- part 57: a shut tab stays in the menu, dimmed, and says what opens it. Returns a short note for the menu and a full line for a tap
function N.why(G, id, ctx)
	if N.open(G, id) then return nil end
	if G.path == nil or G.path == "none" then return nil, "Choose your path in the story first. Then this opens as you grow" end
	if id == "wounds" then return "locked", "Opens when something in the story leaves a wound on you" end
	local need = N.GATE[id] or 0; local maj, mn = need // 10, need % 10
	local realm, stage = (ctx.MAJOR_REALMS[maj + 1] or { name = "a higher realm" }).name, tostring(ctx.MINOR_STAGES[mn + 1] or "")
	return maj > 0 and "Realm " .. (maj + 1) or stage, "Opens at " .. realm .. (stage ~= "" and ", " .. stage or "") .. ". Cultivate to get there"
end
function N.pop(big, title, sub)
	local pg = Players.LocalPlayer:FindFirstChild("PlayerGui"); if not pg then return end
	local old = pg:FindFirstChild("XianPop"); if old then old:Destroy() end
	local sg = mk("ScreenGui", pg, { Name = "XianPop", DisplayOrder = 70, IgnoreGuiInset = true, ResetOnSpawn = false })
	if big then local fl = mk("Frame", sg, { Size = U(1, 0, 1, 0), BackgroundColor3 = C3(255, 240, 200), BackgroundTransparency = 0.4, BorderSizePixel = 0 }); Tween:Create(fl, TweenInfo.new(0.9), { BackgroundTransparency = 1 }):Play() end
	local f = mk("Frame", sg, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.38, 0), Size = U(0, 560, 0, big and 130 or 96), BackgroundTransparency = 1 })
	local sc = mk("UIScale", f, { Scale = 0.6 })
	local t1 = mk("TextLabel", f, { BackgroundTransparency = 1, Size = U(1, 0, 0, big and 64 or 48), Font = BOLD, TextSize = big and 56 or 40, TextColor3 = GOLD, Text = title, TextStrokeTransparency = 0.4 })
	local t2 = mk("TextLabel", f, { BackgroundTransparency = 1, Position = U(0, 0, 0, big and 68 or 52), Size = U(1, 0, 0, 24), Font = BOLD, TextSize = 18, TextColor3 = INK, Text = sub, TextStrokeTransparency = 0.5 })
	Tween:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(big and 2.2 or 1.2, function()
		if not sg.Parent then return end
		for _, l in ipairs({ t1, t2 }) do Tween:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play() end
		Tween:Create(sc, TweenInfo.new(0.5), { Scale = 1.15 }):Play()
		task.wait(0.55); sg:Destroy()
	end)
end
local lastMaj, lastMin, lastBreath, breathAcc, primed = nil, nil, 0, 0, false
function N.tick(G, gb, drawSub, ctx, Shared)
	G.flags = G.flags or {}
	for i, g in ipairs(N.GROUPS) do local any = false; for _, t in ipairs(g[3]) do if N.open(G, t[1]) then any = true end end; if gb[i] and gb[i].b.Visible ~= any then gb[i].b.Visible = any end end
	if G.path and G.path ~= "none" then
		local changed = false
		G.flags.tabOpen = G.flags.tabOpen or {}
		local fresh = {}
		for id in pairs(N.GATE) do
			if not G.flags.tabOpen[id] and N.open(G, id) then G.flags.tabOpen[id] = true; changed = true; if primed then table.insert(fresh, id) end end
		end
		if #fresh == 1 then pcall(P.toast, "NEW   " .. (N.NEWS[fresh[1]] or fresh[1]), GOLD, 5)          -- part 38: many new tabs at once make ONE toast, not a stack
		elseif #fresh > 1 then local nm = {}; for _, id in ipairs(fresh) do table.insert(nm, (tostring(N.NEWS[id] or id):match("^[^:]+"))) end; local more = #nm - 3; if more > 0 then for _ = 1, more do table.remove(nm) end end; pcall(P.toast, "NEW TABS   " .. table.concat(nm, ", ") .. (more > 0 and (" and " .. more .. " more") or ""), GOLD, 6) end
		if changed then pcall(drawSub) end
	end
	local maj, mn = G.majorRealm or 0, G.minorRealm or 0
	if primed and lastMaj and (maj > lastMaj or (maj == lastMaj and mn > lastMin)) then
		local rn = (ctx.MAJOR_REALMS[maj + 1] or { name = "" }).name
		if maj > lastMaj then N.pop(true, "BREAKTHROUGH", rn); pcall(function() require(RS:WaitForChild("XianMind")).breakthrough(ctx, maj) end) else N.pop(false, tostring(ctx.MINOR_STAGES[mn + 1] or ("Stage " .. (mn + 1))):upper(), rn) end
	end
	lastMaj, lastMin = maj, mn
	primed = Shared.loaded == true and G._gameHasStarted == true
	if primed then G.counters = G.counters or {}; if not G.counters.q54 then G.counters.q54 = 1; if (G.counters.cultivate or 0) > 0 then G.qi = math.min((G.qi or 0) * 100, require(RS:WaitForChild("XianCore")).qiNeed(maj, mn) * 0.99) end end end          -- part 54: Qi is counted in numbers a hundred times bigger; a save keeps its place in the stage
	-- v3: no idle Qi. Qi only comes from cultivating (pressing, holding C, or the Auto-Cultivate pass) and story rewards.
end
function N.build(ctx, Shared)
	local G, panels = ctx.G, ctx.tabPanels
	local content = panels.cultivate.Parent
	local main = content.Parent
	local old = main:FindFirstChild("Tab_cultivate", true)
	local outer = old and old.Parent.Parent
	if outer then for _, c in ipairs(outer:GetChildren()) do if c:IsA("Frame") and c:FindFirstChild("Tab_cultivate") or c:IsA("Frame") and c:FindFirstChild("Tab_gacha") then c.Visible = false end end end
	for _, d in ipairs(main:GetDescendants()) do if d:IsA("TextButton") and d.Text == "x Mults" then d.Visible = false end end
	-- ───────── top bar
	local top = mk("Frame", main, { Name = "XNav", Size = U(1, 0, 0, 92), BackgroundColor3 = BG1, BorderSizePixel = 0, ZIndex = 40 })
	for _, d in ipairs(main:GetDescendants()) do if d:IsA("TextButton") and d.Text == "Settings" then d.ZIndex = 60; d.AnchorPoint = V2(1, 0); d.Position = U(1, -12, 0, 12); d.Size = U(0, 84, 0, 30); d.BackgroundColor3 = BG2; d.Parent = top end end
	pcall(function() require(game:GetService("ReplicatedStorage"):WaitForChild("XianChat")).build(ctx, top) end)
	if outer then
		for _, d in ipairs(outer:GetChildren()) do          -- the Settings sheet lived inside the hidden bar
			if d:IsA("Frame") and d:FindFirstChildOfClass("UIListLayout") and d.AutomaticSize == Enum.AutomaticSize.Y and d.Size.X.Offset == 240 then
				d.Parent = main; d.AnchorPoint = V2(1, 0); d.Position = U(1, -12, 0, 50); d.Size = U(0, 280, 0, 0)
				d.ZIndex = 90; for _, x in ipairs(d:GetDescendants()) do if x:IsA("GuiObject") then x.ZIndex = 91 end end
				for _, x in ipairs(d:GetDescendants()) do if x:IsA("TextLabel") and x.Text == "tap to enter code..." then x:GetPropertyChangedSignal("Visible"):Connect(function() x.Visible = false end); x.Visible = false end end
				local function opt(s, o) return button(d, s, C3(90, 84, 120), nil, { Size = U(1, 0, 0, 34), TextSize = 13, ZIndex = 91, LayoutOrder = o }) end
				local q = opt("", -2); local function qt() q.Text = "Pop-up messages   " .. ((G.flags or {}).quiet and "OFF" or "ON") end; qt()
				q.MouseButton1Click:Connect(function() G.flags = G.flags or {}; G.flags.quiet = not G.flags.quiet or nil; qt(); pcall(ctx.saveG) end)
				opt("How to play", -1).MouseButton1Click:Connect(function() d.Visible = false; P.tutorial(true) end)
				do          -- v22: Settings > Reset story / Reset all progress, each after a clear warning and a second click
					local function ask(title, body, yesText, onYes)
						d.Visible = false
						local sg = mk("Frame", main, { Name = "XResetConfirm", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 0.35, ZIndex = 300, Active = true })
						local bx = mk("Frame", sg, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 420, 0, 230), BackgroundColor3 = C3(22, 14, 26), BorderSizePixel = 0, ZIndex = 301 })
						mk("UICorner", bx, { CornerRadius = UDim.new(0, 12) }); mk("UIStroke", bx, { Color = C3(200, 70, 80), Thickness = 1.5 })
						mk("TextLabel", bx, { BackgroundTransparency = 1, Position = U(0, 20, 0, 16), Size = U(1, -40, 0, 26), Text = title, TextColor3 = C3(255, 140, 140), Font = Enum.Font.GothamBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 302 })
						mk("TextLabel", bx, { BackgroundTransparency = 1, Position = U(0, 20, 0, 50), Size = U(1, -40, 0, 96), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C3(225, 215, 235), ZIndex = 302, Text = body })
						local yes = mk("TextButton", bx, { AnchorPoint = V2(0, 1), Position = U(0, 20, 1, -18), Size = U(0.5, -26, 0, 40), Text = yesText, BackgroundColor3 = C3(150, 45, 55), TextColor3 = C3(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true, ZIndex = 302 })
						local no = mk("TextButton", bx, { AnchorPoint = V2(1, 1), Position = U(1, -20, 1, -18), Size = U(0.5, -26, 0, 40), Text = "Cancel", BackgroundColor3 = C3(70, 64, 90), TextColor3 = C3(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true, ZIndex = 302 })
						mk("UICorner", yes, { CornerRadius = UDim.new(0, 8) }); mk("UICorner", no, { CornerRadius = UDim.new(0, 8) })
						local armed = false
						no.MouseButton1Click:Connect(function() sg:Destroy() end)
						yes.MouseButton1Click:Connect(function()
							if not armed then armed = true; yes.Text = "Click again to confirm"; yes.BackgroundColor3 = C3(200, 40, 50); return end
							onYes(sg, yes, no)
						end)
					end
					local sb = opt("Reset story", 49); sb.BackgroundColor3 = C3(110, 70, 40)
					sb.MouseButton1Click:Connect(function()
						ask("Restart the story?", "Your story goes back to the very first chapter: chapters, choices, endings seen, arcs and story milestones. Your realm, items, karma, passes and everything else stay as they are.", "Yes, restart the story", function(sg)
							sg:Destroy()
							if Shared.storyReset then Shared.storyReset() end
						end)
					end)
					local bb = opt("Restore an earlier save", 49.5); bb.BackgroundColor3 = C3(50, 70, 110)          -- v28
					bb.MouseButton1Click:Connect(function()
						local r = game:GetService("ReplicatedStorage"):FindFirstChild("XianRemotes"); r = r and r:FindFirstChild("XianRestoreBackup")
						if not r then bb.Text = "Could not reach the server"; return end
						local ok, has, day = pcall(function() return r:InvokeServer() end)
						if not (ok and has) then bb.Text = tostring(day or "Could not reach the server"); return end
						ask("Go back to your " .. tostring(day) .. " save?", "Each day you play, the game keeps a copy of your save as it was when you first joined that day (UTC). Restoring puts that copy back, and everything since is lost. You will be sent out and can rejoin straight away.", "Yes, restore it", function(sg, yes, no)
							yes.Text = "Restoring..."; yes.Active = false; no.Visible = false
							local ok2, done, msg = pcall(function() return r:InvokeServer("RESTORE") end)
							if not (ok2 and done) then yes.Text = tostring(msg or "Restore failed"); no.Visible = true end
						end)
					end)
					local rb = opt("Reset all progress", 50); rb.BackgroundColor3 = C3(120, 40, 50)
					rb.MouseButton1Click:Connect(function()
						ask("Erase all your progress?", "Your realm, items, story, endings, lives and everything else will be deleted, and you will start again from the very beginning. This cannot be undone.\n\nGame passes you bought stay yours.", "Yes, erase everything", function(_, yes, no)
							yes.Text = "Erasing..."; yes.Active = false; no.Visible = false
							local r = game:GetService("ReplicatedStorage"):FindFirstChild("XianRemotes"); r = r and r:FindFirstChild("XianResetData")
							if r then r:FireServer("ERASE") else yes.Text = "Could not reach the server" end
						end)
					end)
				end
				for _, x in ipairs(d:GetChildren()) do if x:IsA("TextLabel") and x.Text == "SETTINGS" then x.LayoutOrder = -3; x.Text = "Settings"; x.TextColor3 = Color3.new(1, 1, 1) end end
				for _, x in ipairs(d:GetDescendants()) do if x:IsA("TextLabel") and (x.Text == "Compact Tab Bar" or x.Text == "Show Event Log") then x.Parent:Destroy() end end
			end
		end
		outer.Visible = false
	end
	mk("Frame", top, { Size = U(1, 0, 0, 1), Position = U(0, 0, 1, -1), BackgroundColor3 = C3(44, 40, 58), BorderSizePixel = 0, ZIndex = 9 })
	local gr = mk("Frame", top, { BackgroundTransparency = 1, Size = U(1, -100, 0, 46), Position = U(0, 12, 0, 4), ZIndex = 9 }); mk("UIListLayout", gr, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center })
	local sr = mk("ScrollingFrame", top, { ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = U(), AutomaticCanvasSize = Enum.AutomaticSize.X, BorderSizePixel = 0, BackgroundTransparency = 1, Size = U(1, -24, 0, 34), Position = U(0, 12, 0, 52), ZIndex = 9 }); mk("UIListLayout", sr, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center })
	local gb, owner, lastIn, curG, curT = {}, {}, {}, nil, nil
	for i, g in ipairs(N.GROUPS) do for _, t in ipairs(g[3]) do owner[t[1]] = i end end
	local dots = {}
	local function badge(id)
		if id == "quest" then if Shared.miles and Shared.miles.ready() > 0 then return true end; for _, v in pairs(G.quests and G.quests.notifications or {}) do if v then return true end end
		elseif id == "sect" or id == "quest" then for _, q in ipairs(G.sectDuties and G.sectDuties.list or {}) do if q.have >= q.need and not q.claimed then return true end end
		elseif id == "gacha" then return (G.elementRerolls or 0) + (G.bloodlineRerolls or 0) + (G.weaponRerolls or 0) + (G.clanRerolls or 0) > 0
		elseif id == "forest" then return G.forest ~= nil and (G.forest.e or 0) >= 30 elseif id == "abode" then return (Core.canUpgradeHouse(G)) elseif id == "reinctree" then return (G.reincPoints or 0) > 0 end
		return false
	end
	local function drawSub()
		sr.CanvasPosition = V2(0, 0)
		for _, c in ipairs(sr:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local g = N.GROUPS[curG]; dots = {}
		for _, t in ipairs(g[3]) do if N.open(G, t[1]) or t[1] == curT then
			local on = t[1] == curT
			local b = round(mk("TextButton", sr, { AutoButtonColor = false, BackgroundColor3 = on and g[2]:Lerp(C3(0, 0, 0), 0.62) or BG2, BorderSizePixel = 0, Size = U(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, Font = BOLD, TextSize = 15, TextColor3 = on and Color3.new(1, 1, 1) or DIM, Text = t[2], ZIndex = 10 }), 14)
			mk("UIPadding", b, { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
			if on then line(b, g[2], 1.2) end
			local d = round(mk("Frame", b, { AnchorPoint = V2(0.5, 0.5), Position = U(1, 8, 0, 6), Size = U(0, 7, 0, 7), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 11, Visible = false }), 9); dots[t[1]] = d
			b.MouseButton1Click:Connect(function() ctx.switchTab(t[1]) end)
		end end
	end
	local gd = {}
	for i, g in ipairs(N.GROUPS) do
		local b = round(mk("TextButton", gr, { AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Size = U(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Font = BOLD, TextSize = 16, TextColor3 = DIM, Text = g[1], ZIndex = 10 }), 8)
		mk("UIPadding", b, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		local u = mk("Frame", b, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 1, 0), Size = U(0, 0, 0, 3), BackgroundColor3 = g[2], BorderSizePixel = 0, ZIndex = 10 }); round(u, 2)
		local d = round(mk("Frame", b, { AnchorPoint = V2(0.5, 0.5), Position = U(1, 4, 0, 14), Size = U(0, 7, 0, 7), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 11, Visible = false }), 9)
		gb[i] = { b = b, u = u }; gd[i] = d
		local function open() ctx.switchTab(lastIn[i] or g[3][1][1]) end
		b.MouseButton1Click:Connect(open); P.hot[i] = open
	end
	local function sync(id)
		local i = owner[id]; if not i then return end
		curT = id; lastIn[i] = id
		if i ~= curG then curG = i end
		for j, x in ipairs(gb) do x.b.TextColor3 = j == i and Color3.new(1, 1, 1) or DIM; Tween:Create(x.u, TweenInfo.new(0.18), { Size = U(j == i and 0.7 or 0, 0, 0, 3) }):Play() end
		drawSub()
	end
	for id in pairs(owner) do local pn = panels[id]; if pn then pn:GetPropertyChangedSignal("Visible"):Connect(function() if pn.Visible then sync(id) end end); if pn.Visible then sync(id) end end end
	if not curG then sync("cultivate") end
	content.Position = U(0, 0, 0, 92); content.Size = U(1, 0, 1, -92)
	content:GetPropertyChangedSignal("Position"):Connect(function() if content.Position.Y.Offset ~= 92 then content.Position = U(0, 0, 0, 92); content.Size = U(1, 0, 1, -92) end end)
	for _, p in pairs(panels) do if p:IsA("ScrollingFrame") then p.BackgroundTransparency = 1; p.ScrollBarImageColor3 = C3(70, 64, 92); local pd = p:FindFirstChildOfClass("UIPadding"); if pd then pd.PaddingLeft, pd.PaddingRight, pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 20), UDim.new(0, 20), UDim.new(0, 16), UDim.new(0, 60) end end end
	-- ───────── sidebar
	local side = ctx.BG:FindFirstChild("Sidebar")
	if side then
		for _, c in ipairs(side:GetChildren()) do if c:IsA("GuiObject") then c.Visible = false; c:GetPropertyChangedSignal("Visible"):Connect(function() if c.Name ~= "XSide" and c.Visible then c.Visible = false end end) end end
		side.BackgroundColor3 = BG1
		local s = mk("Frame", side, { Name = "XSide", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 20 })
		mk("UIPadding", s, { PaddingTop = UDim.new(0, 70), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingBottom = UDim.new(0, 12) }); mk("UIListLayout", s, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
		local function T(str, sz, col, f) return text(s, str, sz, col, f, { ZIndex = 21 }) end
		local realm, stage = T("", 18, INK, BOLD), T("", 12, DIM)
		local L = {}
		local function stat(key, name, col)
			local r = mk("Frame", s, { BackgroundTransparency = 1, Size = U(1, 0, 0, 34), ZIndex = 21 })
			text(r, name, 11, DIM, BOLD, { ZIndex = 21, Size = U(0.4, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.None })
			local v = text(r, "", 13, INK, BOLD, { ZIndex = 21, Size = U(0.8, 0, 0, 16), Position = U(0.2, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
			local h = mk("Frame", r, { BackgroundTransparency = 1, Position = U(0, 0, 0, 22), Size = U(1, 0, 0, 6), ZIndex = 21 }); local f = bar(h, col, 6); f.ZIndex = 22; f.Parent.ZIndex = 21
			L[key] = { v = v, f = f }
		end
		stat("qi", "QI", C3(150, 120, 255)); stat("hp", "VITALITY", GREEN); stat("ins", "INSIGHT", C3(110, 180, 255)); stat("kar", "KARMA", GOLD)
		mk("Frame", s, { Size = U(1, 0, 0, 1), BackgroundColor3 = C3(44, 40, 58), BorderSizePixel = 0, ZIndex = 21 })
		local rows = {}
		for _, n in ipairs({ "Spirit Stones", "Qi multiplier", "Attack", "Path", "Sect" }) do
			local r = mk("Frame", s, { BackgroundTransparency = 1, Size = U(1, 0, 0, 18), ZIndex = 21 })
			text(r, n, 12, DIM, REG, { ZIndex = 21, Size = U(0.5, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None }); rows[n] = text(r, "", 12, INK, BOLD, { ZIndex = 21, Size = U(0.65, 0, 1, 0), Position = U(0.35, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
		end
		local foot = mk("Frame", side, { Name = "XSide", AnchorPoint = V2(0, 1), Position = U(0, 12, 1, -12), Size = U(1, -24, 0, 96), BackgroundTransparency = 1, ZIndex = 22 }); mk("UIListLayout", foot, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom })
		local gg = Players.LocalPlayer.PlayerGui:FindFirstChild("XianGoals"); local gbtn = gg and gg:FindFirstChildOfClass("TextButton")
		if gbtn then gbtn.AnchorPoint = V2(0, 0); gbtn.Position = U(); gbtn.Size = U(1, 0, 0, 52); gbtn.ZIndex = 23; for _, d in ipairs(gbtn:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 24 end end; gbtn.Parent = foot end
		local want = false
		local sentIdx, sentAt = -1, 0
		local lg = ctx.logFrame
		local lb = button(foot, "Event log", C3(70, 64, 92), function() want = not want; if lg then lg.Visible = want end end, { ZIndex = 23, Size = U(1, 0, 0, 30), LayoutOrder = 2, TextSize = 12 })
		if lg then lg.Visible = false; lg.AnchorPoint = V2(0, 1); lg.Position = U(0, side.AbsoluteSize.X + 16, 1, -12); lg.Size = U(0, 420, 0, 190); lg.BackgroundColor3 = BG2; lg:GetPropertyChangedSignal("Visible"):Connect(function() if lg.Visible and not want then lg.Visible = false elseif not lg.Visible then want = false end end) end
		task.spawn(function()
			while s.Parent do
				local need = Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0); local a = Core.align(G.karma)
				realm.Text = (ctx.MAJOR_REALMS[(G.majorRealm or 0) + 1] or { name = "?" }).name; stage.Text = (ctx.MINOR_STAGES[(G.minorRealm or 0) + 1] or "") .. ((G.minorRealm or 0) >= 9 and ("     tribulation %.0f%%"):format(Core.breakChance(G) * 100) or "")
				local function set(k, v, f, col) L[k].v.Text = v; L[k].f.Size = U(math.clamp(f, 0, 1), 0, 1, 0); if col then L[k].f.BackgroundColor3 = col; L[k].v.TextColor3 = col end end
				set("qi", Core.fmt(math.floor(G.qi or 0)) .. " / " .. Core.fmt(need), (G.qi or 0) / need); set("hp", Core.fmt(G.hp or 0) .. " / " .. Core.fmt(G.hpMax or 1), (G.hp or 0) / math.max(1, G.hpMax or 1)); set("ins", math.floor(G.insight or 0) .. " / " .. (G.insightMax or 50), (G.insight or 0) / math.max(1, G.insightMax or 50)); set("kar", a.name, math.abs(G.karma or 0) / 250, Color3.fromRGB(a.col[1], a.col[2], a.col[3]))
				G.atk = Core.atk(G.majorRealm, G.minorRealm, G.talent, G.body and G.body.strength); rows["Spirit Stones"].Text = Core.fmt(G.spiritStones or 0); rows["Qi multiplier"].Text = "x" .. Core.fmt(G.qiMultiplier or 1); rows.Attack.Text = Core.fmt(G.atk or 0); rows.Path.Text = (G.hybridPath and Core.HYBRIDS[G.hybridPath] and Core.HYBRIDS[G.hybridPath].name) or (G.path or "none"):gsub("^%l", string.upper); rows.Sect.Text = G.sect and G.sect.name or "None"
				for i, g in ipairs(N.GROUPS) do local any = false; for _, t in ipairs(g[3]) do local b = badge(t[1]); any = any or b; if dots[t[1]] and i == curG then dots[t[1]].Visible = b end end; gd[i].Visible = any end
				local idx = (G.majorRealm or 0) * 15 + (G.minorRealm or 0)          -- nothing ever sent the realm to Ranks
				if Shared.loaded and idx > 0 and idx ~= sentIdx and os.clock() - sentAt > 20 then sentIdx, sentAt = idx, os.clock(); pcall(function() game:GetService("ReplicatedStorage").TrackStat:FireServer("realm", idx) end) end
				pcall(N.tick, G, gb, drawSub, ctx, Shared)
				task.wait(0.3)
			end
		end)
	end
	-- every page: same title, and room under the last card
	for id in pairs(owner) do local pn = panels[id]; if pn then
		for _, c in ipairs(pn:GetChildren()) do
			if c:IsA("TextLabel") and c.TextSize >= 18 and c.TextXAlignment == Enum.TextXAlignment.Center then c.TextXAlignment = Enum.TextXAlignment.Left; c.TextSize = 22; c.TextColor3 = Color3.fromRGB(232, 226, 242); c.Text = (c.Text:lower():gsub("^%l", string.upper):gsub(" %l", string.upper)) end
		end
		local pad = pn:FindFirstChildOfClass("UIPadding"); if pad and id ~= "storyflow" and pad.PaddingBottom.Offset < 40 then pad.PaddingBottom = UDim.new(0, 44) end
	end end
	-- Journey: the page is the story, not its headings
	local st = panels.story
	for _, c in ipairs(st:GetChildren()) do
		if c:IsA("TextLabel") then c.Visible = false
		elseif c:IsA("Frame") and c.AutomaticSize == Enum.AutomaticSize.None and c.Size.Y.Offset <= 54 and c.Size.Y.Scale == 0 then c.Visible = false end
	end
	-- Cultivate: what the sidebar already says goes away
	local drop = { "SPIRIT CURRENCY", "All 30 Realms", "Qi ", "ATK " }
	for _, c in ipairs(panels.cultivate:GetChildren()) do
		if c:IsA("GuiObject") and not (c:IsA("TextButton") and c.Text == "CULTIVATE") then
			local l = c:IsA("TextLabel") and c or c:IsA("TextButton") and c or c:FindFirstChildWhichIsA("TextLabel", true)
			local tx = l and l.Text or ""
			for _, d in ipairs(drop) do if tx:find(d, 1, true) and c.AbsoluteSize.Y < 60 then c.Visible = false; c:GetPropertyChangedSignal("Visible"):Connect(function() if c.Visible then c.Visible = false end end) end end
		end
	end
	local adm = Players.LocalPlayer.PlayerGui:FindFirstChild("XianAdmin11")
	N.ctx = ctx
	N.gb, N.sr, N.redraw = gb, sr, function() for i, g in ipairs(N.GROUPS) do local any = false; for _, t in ipairs(g[3]) do if N.open(G, t[1]) then any = true end end; if gb[i] then gb[i].b.Visible = any end end; pcall(drawSub) end
end
-- ───────── start: returning players continue; only a new life chooses a path
function N.start(ctx, Shared, again)          -- again: after Nirvana, choose a path without rejoining
	-- v3 (2026-12-15): same scenery and title layout as the intro (XianTitleArt), so the intro lifts straight onto it
	local G = ctx.G
	local gui = ctx.gui
	local sm = gui:FindFirstChild("StartMenu"); if not again and G._gameHasStarted then return end
	if sm and not again then sm.Visible = false; sm:GetPropertyChangedSignal("Visible"):Connect(function() if sm.Visible then sm.Visible = false end end) end
	local Z = 230
	local f = mk("Frame", gui, { Name = "XStart", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(9, 8, 15), BorderSizePixel = 0, ZIndex = 200 })
	local art do          -- v28: no drawn scenery under the title painting (it showed while the painting loaded)
		local okT, CinT = pcall(function() return require(RS:WaitForChild("XianCinema")) end)
		art = (okT and CinT and CinT.TITLE) and { stop = function() end } or require(RS:WaitForChild("XianTitleArt")).build(f, 200)
	end
	do          -- v24: the painted key art over the drawn scenery, and a soft dark band so the title and buttons stay readable
		local okC, Cin = pcall(function() return require(RS:WaitForChild("XianCinema")) end)
		if okC and Cin and Cin.TITLE then
			mk("ImageLabel", f, { Name = "KeyArt", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, Image = Cin.TITLE, ScaleType = Enum.ScaleType.Crop, ZIndex = 215 })
			local band = mk("Frame", f, { Name = "Band", AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 0), Size = U(0, 860, 1, 0), BackgroundColor3 = C3(6, 5, 10), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 220 })
			mk("UIGradient", band, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0), NumberSequenceKeypoint.new(0.78, 0), NumberSequenceKeypoint.new(1, 1) }) })
		end
	end
	local function lbl(s, size, col, y, font, tr)
		return mk("TextLabel", f, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, y, 0), Size = U(1, 0, 0, size + 8), Font = font or BOLD, TextSize = size, TextColor3 = col, Text = s, TextTransparency = tr or 0, ZIndex = Z })
	end
	local cal = lbl("武道巅峰", 64, Color3.new(1, 1, 1), 0.33); mk("UIGradient", cal, { Rotation = 90, Color = ColorSequence.new(C3(255, 238, 196), C3(220, 150, 70)) })
	lbl("PEAK  MARTIAL", 48, C3(236, 230, 246), 0.44)
	mk("Frame", f, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.495, 0), Size = U(0, 260, 0, 1), BorderSizePixel = 0, BackgroundColor3 = C3(220, 172, 100), ZIndex = Z })
	local subt = lbl("A CULTIVATION STORY", 15, C3(210, 200, 228), 0.53, REG, 0.1)
	mk("TextLabel", f, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 1, -12), Size = U(1, 0, 0, 16), Font = REG, TextSize = 11, TextColor3 = C3(150, 140, 170), Text = (game.PlaceVersion > 0 and ("build " .. game.PlaceVersion .. "     ") or "") .. "press H in game for How to play", ZIndex = Z })
	do          -- v23: the update log, readable before you play
		local okU, UP = pcall(function() return require(RS:WaitForChild("XianUpdates")) end)
		if okU and UP then
			local wb = button(f, "WHAT'S NEW   " .. tostring(UP.LATEST):match("^(v%d+)"), C3(150, 142, 170), function() UP.show(f, Z + 50) end, { AnchorPoint = V2(1, 0), Position = U(1, -18, 0, 18), Size = U(0, 190, 0, 40), TextSize = 14, ZIndex = Z + 2 })
			local sc = mk("UIScale", wb, {})
			wb.MouseEnter:Connect(function() Tween:Create(sc, TweenInfo.new(0.12), { Scale = 1.05 }):Play() end)
			wb.MouseLeave:Connect(function() Tween:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
		end
	end
	local box = mk("Frame", f, { AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0.58, 0), Size = U(0, 640, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = Z }); mk("UIListLayout", box, { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local c = { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = Z + 2 }
	local wait0 = text(box, "Opening your life...", 13, DIM, REG, c)
	local load0 = not Shared.loaded and mk("ImageLabel", f, { Name = "LoadArt", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, Image = require(RS:WaitForChild("XianArt")).id("loading"), ScaleType = Enum.ScaleType.Crop, ZIndex = 217 }) or nil          -- v27: a painting while the save loads
	local t0 = os.clock(); while not Shared.loaded and os.clock() - t0 < 12 do task.wait(0.1) end
	wait0:Destroy()
	if load0 then Tween:Create(load0, TweenInfo.new(1.2), { ImageTransparency = 1 }):Play(); task.delay(1.3, function() load0:Destroy() end) end
	local cover = mk("Frame", gui, { Size = U(1, 0, 1, 0), BackgroundColor3 = C3(9, 8, 15), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 300 })
	local function go(path)
		if path then G.path = path; G.stageV = 10; G.flags = G.flags or {}; G.flags.noPath = path == "none" or nil end
		Tween:Create(cover, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play(); task.wait(0.36)
		G._gameHasStarted = true; ctx.BG.Visible = true; pcall(ctx.recalcMult); pcall(ctx.recalcHp); pcall(ctx.updateArt); pcall(ctx.updateSidebar)
		if path then ctx.addLog(path == "none" and "NO PATH: nothing given, everything earned. Your journey begins." or ("PATH OF " .. path:upper() .. ": your journey begins.")); pcall(ctx.saveG) end
		if Shared.storyRender then pcall(Shared.storyRender) end; ctx.switchTab("story")
		pcall(art.stop); f:Destroy(); if sm then sm:Destroy() end
		Tween:Create(cover, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play(); task.delay(0.55, function() cover:Destroy() end)
		if path and not again then P.tutorial(false) end
	end
	local function big(label, fn)
		local b = button(box, label, GOLD, fn, { Size = U(0, 320, 0, 54), TextSize = 19, ZIndex = Z + 2, LayoutOrder = 5 })
		local sc = mk("UIScale", b, {})
		b.MouseEnter:Connect(function() Tween:Create(sc, TweenInfo.new(0.12), { Scale = 1.05 }):Play() end)
		b.MouseLeave:Connect(function() Tween:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
		return b
	end
	if (G.path and G.path ~= "none") or (not again and G.flags and G.flags.noPath) then          -- v21: a life with no path is still a life
		subt.Text = "WELCOME BACK"
		local card = round(mk("Frame", box, { Size = U(0, 420, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C3(16, 13, 26), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = Z + 1, LayoutOrder = 1 }), 12); line(card, C3(130, 104, 64), 1.2)
		mk("UIPadding", card, { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }); mk("UIListLayout", card, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local pn = (G.hybridPath and Core.HYBRIDS[G.hybridPath] and Core.HYBRIDS[G.hybridPath].name) or (G.path == "none" and "No") or (G.path:gsub("^%l", string.upper))
		local a = Core.align(G.karma)
		text(card, ("%s PATH     LIFE %d"):format(pn:upper(), (G.reincarnations or 0) + 1), 12, GOLD, BOLD, c)
		text(card, (ctx.MAJOR_REALMS[(G.majorRealm or 0) + 1] or { name = "" }).name .. "   " .. (ctx.MINOR_STAGES[(G.minorRealm or 0) + 1] or ""), 21, INK, BOLD, c)
		text(card, a.name .. " karma", 12, C3(a.col[1], a.col[2], a.col[3]), REG, c)
		big("CONTINUE", function() go() end)
	elseif not again and (G.reincarnations or 0) == 0 and (G.nirvanas or 0) == 0 then          -- a first life starts with the prologue; the path is chosen in the white room
		G.path = "none"
		text(box, "Day one of unemployment. Day one of everything else.", 14, C3(225, 215, 240), REG, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = Z + 2, LayoutOrder = 1 })
		big("BEGIN", function() go() end)
	else
		subt.Text = (G.nirvanas or 0) > 0 and "YOU ARE ASH. CHOOSE WHAT TO BECOME." or "A NEW LIFE. CHOOSE ITS PATH."
		local r = mk("Frame", box, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = Z + 2, LayoutOrder = 1 }); mk("UIListLayout", r, { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
		for _, x in ipairs(ctx.XianData.PATHS) do if (G.reincarnations or 0) >= (x.unlockReinc or 0) then
			local b = round(mk("ImageButton", r, { AutoButtonColor = false, Image = require(RS:WaitForChild("XianArt")).id(x.id) or "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, BackgroundColor3 = x.color:Lerp(C3(0, 0, 0), 0.75), BorderSizePixel = 0, Size = U(0, 190, 0, 170), ZIndex = Z + 2 }), 12); line(b, x.color, 1.4)          -- v27: the painting of the path behind its card
			mk("UIPadding", b, { PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }); mk("UIListLayout", b, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
			local cc = { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = Z + 3 }
			text(b, x.icon or "", 34, x.color, BOLD, cc); text(b, x.id:gsub("^%l", string.upper), 18, INK, BOLD, cc); text(b, (x.shortDesc or x.desc), 12, DIM, REG, cc)
			b.MouseButton1Click:Connect(function() go(x.id) end)
		end end
		do          -- v21: no path is a path too
			local col = C3(170, 165, 185)
			local b = round(mk("ImageButton", r, { AutoButtonColor = false, Image = require(RS:WaitForChild("XianArt")).id("none") or "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, BackgroundColor3 = col:Lerp(C3(0, 0, 0), 0.8), BorderSizePixel = 0, Size = U(0, 190, 0, 170), ZIndex = Z + 2, LayoutOrder = 99 }), 12); line(b, col, 1.4)
			mk("UIPadding", b, { PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }); mk("UIListLayout", b, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
			local cc = { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = Z + 3 }
			text(b, "無", 34, col, BOLD, cc); text(b, "No Path", 18, INK, BOLD, cc); text(b, "Nothing given, everything earned. Wake as nobody on a refugee road.", 12, DIM, REG, cc)
			b.MouseButton1Click:Connect(function() go("none") end)
		end
	end
end
return N
