-- XianGame3: starts everything once XianGame is ready.
local RS, Players = game:GetService("ReplicatedStorage"), game:GetService("Players")
local Shared = require(RS:WaitForChild("XianShared", 30))
local t0 = os.clock()
repeat task.wait(0.1) until (Shared.ctx and Shared.ready2) or os.clock() - t0 > 40
local ctx = Shared.ctx
if not ctx then warn("XianGame3: no context") return end
local P = require(RS:WaitForChild("XianPanels"))
ctx.cultivateOnce = Shared.cultivateOnce
ctx.checkSectRankUp = Shared.checkSectRankUp
P.build(ctx)
local G, kit = ctx.G, P.kit
local GOLD, GREEN, RED = Color3.fromRGB(255, 205, 90), Color3.fromRGB(110, 230, 150), Color3.fromRGB(235, 95, 90)

P.rebuild.story = function() if Shared.storyRender and not require(RS.XianStoryX).busy() then Shared.storyRender() end end
local T, Nav, Flow = require(RS:WaitForChild("XianTabs")), require(RS:WaitForChild("XianNav")), require(RS:WaitForChild("XianFlow"))
local Home, Forest = require(RS:WaitForChild("XianHome")), require(RS:WaitForChild("XianForest"))
for _, id in ipairs({ "realms", "body", "forest", "chronicle", "wounds" }) do Home.page(ctx, id) end
do local ok, e = pcall(function() require(RS:WaitForChild("XianChronicle")).build(ctx) end); if not ok then warn("XianGame3 chronicle: " .. tostring(e)) end end          -- v18
do local ok, e = pcall(function() require(RS:WaitForChild("XianWounds")).build(ctx, Shared) end); if not ok then warn("XianGame3 wounds: " .. tostring(e)) end end          -- part 54
pcall(function() game:GetService("GuiService").TouchControlsEnabled = false end)          -- part 56: nobody walks here; on a phone the stick lay over Continue
pcall(function() require(RS:WaitForChild("XianNow")).start() end)          -- part 57
do local ok, e = pcall(function() require(RS:WaitForChild("XianMarket")).start(ctx) end); if not ok then warn("XianGame3 market: " .. tostring(e)) end end          -- part 58
do local ok, e = pcall(function() require(RS:WaitForChild("XianVowPage")).start(ctx) end); if not ok then warn("XianGame3 vows: " .. tostring(e)) end end          -- part 62
do local ok, e = pcall(function() require(RS:WaitForChild("XianMusic")).start(ctx, Shared) end); if not ok then warn("XianGame3 music: " .. tostring(e)) end end          -- part 54
for n, f in pairs({ tabs = function() T.build(ctx, Shared); Home.build(ctx, Shared); Forest.build(ctx, Shared) end, flow = function() Flow.build(ctx, Shared) end, nav = function() Nav.build(ctx, Shared) end }) do if n ~= "nav" then local ok, e = pcall(f); if not ok then warn("XianGame3 " .. n .. ": " .. tostring(e)) end end end
do local ok, e = pcall(Nav.build, ctx, Shared); if not ok then warn("XianGame3 nav: " .. tostring(e)) end end
Shared.chooseLife = function() task.spawn(function() local ok, e = pcall(Nav.start, ctx, Shared, true); if not ok then warn("XianGame3 life: " .. tostring(e)) end end) end
task.spawn(function() local ok, e = pcall(Nav.start, ctx, Shared); if not ok then warn("XianGame3 start: " .. tostring(e)) end end)

do local ok, e = pcall(function() require(RS:WaitForChild("XianRealmArt")).mount(ctx) end); if not ok then warn("XianGame3 art: " .. tostring(e)) end end
do local ok, e = pcall(function() require(RS:WaitForChild("XianDress")).mount(ctx) end); if not ok then warn("XianGame3 dress: " .. tostring(e)) end end          -- v28: painted tabs
-- story quests still listen for the flags the old chapters set
task.spawn(function()
	local ok, XQ = pcall(require, RS:WaitForChild("XianQuests", 30)); if not ok then return end
	while true do
		task.wait(4)
		G.quests = G.quests or {}; for _, k in ipairs({ "active", "completed", "notifications" }) do if type(G.quests[k]) ~= "table" then G.quests[k] = {} end end
		for _, q in ipairs(XQ.QUESTS) do if q.source == "story" and q.triggerFlag and G.flags and G.flags[q.triggerFlag] and not G.quests.active[q.id] and not G.quests.completed[q.id] and not G.quests.notifications[q.id] then G.quests.notifications[q.id] = true; ctx.addLog("New quest: " .. q.name) end end
	end
end)
-- milestones
do
	local Mi = require(RS:WaitForChild("XianMiles")); local SX = require(RS:WaitForChild("XianStoryX"))
	Shared.miles = { ready = function() return Mi.ready(G) end, reset = function() Mi.reset(G) end }
	task.spawn(function()
		repeat task.wait(1) until Shared.loaded and G._gameHasStarted
		local first = true
		while true do
			Mi.arcs(SX.arcs and SX.arcs.list)
			local new = Mi.check(G)
			if #new > 3 or first then if #new > 0 then P.toast(#new .. (#new == 1 and " milestone reached. Claim it under Quests" or " milestones reached. Claim them under Quests"), GREEN, 5) end else for _, m in ipairs(new) do P.toast("Milestone: " .. m.name, GREEN, 4) end end
			first = false
			if #new > 0 then pcall(ctx.saveG) end
			pcall(function() require(RS.XianFate).sectTick(G, ctx) end)          -- v27: sects throw out (or hunt) those who drift too far
			task.wait(2)
		end
	end)
end
-- admin
local cmd = RS:WaitForChild("XianAdminCmd", 20)
local apply = RS:WaitForChild("XianAdminApply", 20)
local Core = require(RS:WaitForChild("XianCore"))
local function refresh() for _, f in ipairs({ ctx.recalcMult, ctx.recalcHp, ctx.updateArt, ctx.updateSidebar, ctx.saveG }) do pcall(f) end; for id, fn in pairs(P.rebuild) do if ctx.tabPanels[id] and ctx.tabPanels[id].Visible then pcall(fn) end end end
local DO; DO = {
	stones = function(v) G.spiritStones = math.max(0, (G.spiritStones or 0) + v) end, realm = function(v) G.majorRealm = math.clamp(math.floor(v), 0, 30); G.minorRealm = 0; G.qi = 0 end, stage = function(v) G.minorRealm = math.clamp(math.floor(v), 0, 9); G.qi = 0 end,
	karma = function(v) G.karma = math.clamp(v, -250, 250) end, talent = function(v) G.talent = math.clamp(math.floor(v), 1, 10000) end, insight = function(v) G.insight = math.clamp(v, 0, G.insightMax or 50) end,
	path = function(v) if v == "beast" or v == "demon" or v == "human" or v == "none" then G.path = v end end, rerolls = function(v) for _, k in ipairs({ "elementRerolls", "bloodlineRerolls", "clanRerolls", "weaponRerolls" }) do G[k] = (G[k] or 0) + v end end,
	house = function(v) Core.abode(G).level = math.clamp(math.floor(v), 1, 10) end, facilities = function(v) for h, l in ipairs(Core.Life.UPS) do if h <= (tonumber(v) or 10) then for _, u in ipairs(l) do Core.Life.yard(G)[u[1]] = true end end end end, vigour = function() Core.Life.forest(G).e = 30 end, pets = function() for _, x in ipairs(Core.Life.PETS) do Core.Life.forest(G).pets[x[1]] = { lv = 5, xp = 0, n = 1 } end end, constitutions = function() for _, c in ipairs(Core.Life.CON) do Core.Life.conData(G).own[c[1]] = 1 end end,
	meridians = function(v) G.meridians = math.max(0, math.floor(v)) end, work = function(v) Core.work(G).level = math.clamp(math.floor(v), 0, 100) end, mastery = function(v) Core.weaponData(G).mastery = math.clamp(math.floor(v), 0, 50) end, refine = function(v) Core.weaponData(G).refine = math.clamp(math.floor(v), 0, 20) end,
	harmony = function(v) G.hybridLevel = math.clamp(math.floor(v), 0, 30) end, contribution = function(v) G.contribution = math.max(0, (G.contribution or 0) + v) end, reincarnations = function(v) G.reincarnations = math.max(0, math.floor(v)) end, nirvanas = function(v) G.nirvanas = math.max(0, math.floor(v)) end,
	story = function(v) if type(v) == "string" and #v < 60 then G.flags.storyStep = v; if Shared.storyRender then Shared.storyRender() end end end,
	storyorig = function(v) if type(v) == "string" and #v < 60 then G.flags.hard = nil; G.flags.storyStep = v; if Shared.storyRender then Shared.storyRender() end end end,          -- v28 part 21: original story only
	storyhard = function(v) if type(v) == "string" and #v < 60 then G.flags.hard = true; G.flags.storyStep = v; if Shared.storyRender then Shared.storyRender() end end end,
	heal = function() G.hp = G.hpMax end, qi = function() G.qi = Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) - 1 end,          -- v28 part 21: storyorig / storyhard above
	paths = function() G.pathsExperienced = { "beast", "demon", "human", "architect", "weaver" } end, essence = function(v) G.essence = math.max(0, (G.essence or 0) + v) end,
	storyreset = function()
		local f = {}; for k, v in pairs(G.flags or {}) do if k == "tutorialDone" or k == "tutorial11" or k == "quiet" then f[k] = v end end
		f.storyStep = "pregame"; G.flags = f
		G.storyProg, G.arcSeen, G.echoSeen, G.deeds, G.arcClock, G.storyQi = {}, {}, {}, {}, 0, 0
		G.storyFlow = { visited = {}, revealed = {}, choices = {} }
		if Shared.storyRender then Shared.storyRender() end
		if Shared.miles then Shared.miles.reset() end
		pcall(Flow.rebuild)
	end,
	resetorig = function() DO.storyreset(); G.flags.hard = nil; if Shared.storyRender then Shared.storyRender() end end,
	resethard = function() DO.storyreset(); G.flags.hard = true; if Shared.storyRender then Shared.storyRender() end end,
	arcs = function() G.arcSeen = {}; G.arcClock = 9 end, tutorial = function() P.tutorial(true) end,
}
Shared.storyReset = function() G._undo = nil; DO.storyreset(); P.toast("Story reset. Everything else is kept.", GOLD) end
Shared.arcTestDeath = function()          -- v26: death on a "Go to arc" test run
	G._undo = nil; DO.storyreset()
	G.majorRealm, G.minorRealm, G.qi = 0, 0, 0
	for _, f in ipairs({ ctx and ctx.recalcMult, ctx and ctx.recalcHp, ctx and ctx.updateSidebar, ctx and ctx.saveG }) do if f then pcall(f) end end
	P.toast("You died on a test arc. Your story and cultivation start over.", RED, 8)
end
pcall(function() require(RS:WaitForChild("XianFate")).onWarDeath = function()          -- part 57: HARD: a lost war is a lost life
	G._undo = nil; DO.resethard(); G.majorRealm, G.minorRealm, G.qi = 0, 0, 0
	for _, f in ipairs({ ctx and ctx.recalcMult, ctx and ctx.recalcHp, ctx and ctx.updateSidebar, ctx and ctx.saveG }) do if f then pcall(f) end end
end end)
ctx.arcTestDeath = Shared.arcTestDeath          -- v22: Settings > Reset story
local eraseCard          -- part 64: set by the admin panel
if apply then apply.OnClientEvent:Connect(function(kind, a, b)
	if kind == "eraseask" then if eraseCard then eraseCard(a) end return
	elseif kind == "erased" then P.toast(b == true and ("Erased: " .. tostring(a) .. " starts again from the very beginning.") or type(b) == "string" and b or ("Nothing was erased: " .. tostring(a) .. "'s save could not be reached. Try again."), b == true and GREEN or RED, 8) return end
	if kind == "set" and DO[a] then DO[a](b); refresh(); P.toast("Admin: " .. a .. " " .. tostring(b or ""), GOLD)
	elseif kind == "say" then P.toast(tostring(a), GOLD, 8)
	elseif kind == "event" and a == "end" then Shared.event = nil; P.toast("Server event ended", GOLD, 4)
	elseif kind == "event" then Shared.event = { luck = (a == "luck" or a == "both") and b or nil, qi = (a == "qi" or a == "both") and b or nil, till = os.clock() + 600 }; P.toast((a == "luck" and "Server luck event" or a == "both" and "Server luck and Qi event" or "Server Qi event") .. " x" .. tostring(b) .. " for 10 minutes", GREEN, 6) end
end) end
local function adminPanel()
	local pg = Players.LocalPlayer.PlayerGui
	if pg:FindFirstChild("XianAdmin11") or not cmd then return end
	for _, d in ipairs(pg:GetDescendants()) do if d.Name == "XianAdminPanel" then d:Destroy() end end
	local sg = kit.mk("ScreenGui", pg, { Name = "XianAdmin11", DisplayOrder = 90, ResetOnSpawn = false, IgnoreGuiInset = true })
	local open = kit.button(sg, "ADMIN", Color3.fromRGB(200, 100, 255), nil, { Size = UDim2.new(0, 70, 0, 24), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10) })
	local f = kit.round(kit.mk("Frame", sg, { Size = UDim2.new(0.92, 0, 0.84, 0), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = Color3.fromRGB(14, 9, 26), Visible = false, Active = true, Draggable = true }), 10); kit.line(f, Color3.fromRGB(200, 100, 255), 1.5)
	local s = kit.mk("ScrollingFrame", f, { Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }); kit.mk("UIListLayout", s, { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
	kit.mk("UISizeConstraint", f, { MaxSize = Vector2.new(460, 680), MinSize = Vector2.new(260, 220) })          -- v28 part 21: fits any screen, scrolls inside
	open.MouseButton1Click:Connect(function() f.Visible = not f.Visible end)
	local function fit(b) if typeof(b) == "Instance" and b:IsA("GuiButton") then b.TextScaled = true; b.TextWrapped = true; kit.mk("UITextSizeConstraint", b, { MaxTextSize = 12, MinTextSize = 7 }) end return b end
	local head = kit.mk("Frame", s, { BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 26) })
	local ttl = kit.text(head, "ADMIN", 17, Color3.fromRGB(215, 150, 255), Enum.Font.GothamBold); if typeof(ttl) == "Instance" then ttl.Size = UDim2.new(1, -34, 1, 0) end
	fit(kit.button(head, "X", RED, function() f.Visible = false end, { Size = UDim2.new(0, 28, 0, 24), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0) }))
	local target = Players.LocalPlayer
	local who = kit.text(s, "", 13, GOLD, Enum.Font.GothamBold)
	local list = kit.row(s, 30); kit.mk("UIListLayout", list, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), Wraps = true }); list.AutomaticSize = Enum.AutomaticSize.Y
	local function players()          -- v28 part 21: pick any player, or ALL PLAYERS; every give below goes to the target
		kit.wipe(list); who.Text = "Giving to: " .. (target == "ALL" and "ALL PLAYERS in this server" or target.Name .. (target == Players.LocalPlayer and " (you)" or ""))
		fit(kit.button(list, "ALL PLAYERS", target == "ALL" and GOLD or GREEN, function() target = "ALL"; players() end, { Size = UDim2.new(0.31, 0, 0, 26) }))
		for _, pl in ipairs(Players:GetPlayers()) do fit(kit.button(list, pl.Name, pl == target and GOLD or Color3.fromRGB(110, 100, 140), function() target = pl; players() end, { Size = UDim2.new(0.31, 0, 0, 26) })) end
	end
	players(); Players.PlayerAdded:Connect(players); Players.PlayerRemoving:Connect(function() task.wait(); if target ~= "ALL" and not target.Parent then target = Players.LocalPlayer end; players() end)
	local box = kit.round(kit.mk("TextBox", s, { Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = Color3.fromRGB(28, 20, 46), TextColor3 = Color3.new(1, 1, 1), PlaceholderText = "value (1000, 1e9, demon, a message...)", Text = "", Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false }), 6)
	local function section(name, items)
		kit.text(s, name, 12, Color3.fromRGB(170, 160, 200), Enum.Font.GothamBold)
		local g = kit.mk("Frame", s, { BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); kit.mk("UIGridLayout", g, { CellSize = UDim2.new(0.5, -4, 0, 30), CellPadding = UDim2.new(0, 4, 0, 4) })
		for _, it in ipairs(items) do
			fit(kit.button(g, it[1], it[4] or Color3.fromRGB(150, 110, 220), function()
				local v = box.Text
				if it[3] == "n" then v = tonumber(v); if not v then P.toast("Type a number in the box", RED) return end
				elseif it[3] == "s" then if v == "" then P.toast("Type a value in the box", RED) return end
				else v = it[3] end
				cmd:FireServer(it[2], it[5] and Players.LocalPlayer or target, v)
			end, { TextSize = 11 }))
		end
	end
	section("PROGRESS", { { "Realm (0-30)", "realm", "n" }, { "Stage (0-9)", "stage", "n" }, { "Fill Qi", "qi" }, { "Talent", "talent", "n" }, { "Insight", "insight", "n" }, { "Karma", "karma", "n" }, { "Path", "path", "s" }, { "Reincarnations", "reincarnations", "n" }, { "Nirvanas", "nirvanas", "n" } })
	section("ECONOMY", { { "Give stones", "stones", "n" }, { "Give rerolls", "rerolls", "n" }, { "Give essence", "essence", "n" }, { "Contribution", "contribution", "n" }, { "Meridians", "meridians", "n" }, { "Work level", "work", "n" }, { "House tier", "house", "n" }, { "Yards to house", "facilities", "n" }, { "Full vigour", "vigour" }, { "All pets", "pets" }, { "Constitutions", "constitutions" } })
	section("COMBAT AND HYBRID", { { "Mastery", "mastery", "n" }, { "Refine", "refine", "n" }, { "Heal", "heal" }, { "Harmony", "harmony", "n" }, { "Walk all paths", "paths" } })
	section("ORIGINAL STORY (normal mode)", { { "Jump to chapter id", "storyorig", "s" }, { "Restart original story", "resetorig", nil, RED } })
	section("HARD STORY (the world hates you)", { { "Jump to chapter id", "storyhard", "s", Color3.fromRGB(150, 60, 70) }, { "Restart hard story", "resethard", nil, RED } })
	section("STORY TOOLS", { { "Reset arcs", "arcs" }, { "Show tutorial", "tutorial" } })
	section("GLOBAL (every player in this server)", { { "Announce", "@say", "s", GREEN }, { "Luck x2, 10 min", "@luck", 2, GREEN }, { "Qi x2, 10 min", "@qi", 2, GREEN }, { "Luck+Qi x3, 10 min", "@both", 3, GREEN }, { "End server event", "@endevent", nil, GREEN }, { "Heal everyone", "@allheal", nil, GREEN } })
	section("MODERATION (target)", { { "Kick target", "@kick", "s", RED }, { "Make admin", "@grant", nil, RED }, { "Remove admin", "@revoke", nil, RED } })
	-- part 64: erase one player's data. The first press only asks the server who that is; the second, on the card that then opens, does it
	kit.text(s, "ERASE DATA (owner only)", 12, Color3.fromRGB(170, 160, 200), Enum.Font.GothamBold)
	local ebox = kit.round(kit.mk("TextBox", s, { Name = "EraseWho", Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = Color3.fromRGB(46, 18, 26), TextColor3 = Color3.new(1, 1, 1), PlaceholderText = "username or id (empty = the player picked above)", Text = "", Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false }), 6)
	local eb = fit(kit.button(s, "Erase data...", RED, function()
		if ebox.Text == "" and target == "ALL" then P.toast("Pick one player, or type a name. Everyone at once isn't possible here.", RED, 5) return end
		cmd:FireServer("@eraseask", target ~= "ALL" and target or nil, ebox.Text)
	end, { Size = UDim2.new(1, -6, 0, 30) })); eb.Name = "EraseAsk"
	eraseCard = function(w)
		local old = sg:FindFirstChild("EraseCard"); if old then old:Destroy() end
		local c = kit.round(kit.mk("Frame", sg, { Name = "EraseCard", Size = UDim2.new(0.9, 0, 0, 210), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = Color3.fromRGB(30, 10, 16), Active = true, ZIndex = 20 }), 10); kit.line(c, RED, 2); kit.mk("UISizeConstraint", c, { MaxSize = Vector2.new(400, 210) })
		local function put(t, y, h, size, col, font) return kit.mk("TextLabel", c, { BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, y), Size = UDim2.new(1, -28, 0, h), Text = t, TextColor3 = col, Font = font or Enum.Font.Gotham, TextSize = size, TextWrapped = true, ZIndex = 21 }) end
		put("Erase " .. w.name .. "?", 12, 26, 19, RED, Enum.Font.GothamBold)
		local r = ctx.MAJOR_REALMS and ctx.MAJOR_REALMS[(w.realm or 0) + 1]
		put(w.has and ("Id " .. w.id .. ". " .. (r and r.name or "Realm " .. tostring(w.realm)) .. ", " .. w.lives .. (w.lives == 1 and " rebirth." or " rebirths.")) or ("Id " .. w.id .. ". There is no save, only what may be left in the backup and the Ranks."), 42, 34, 13, GOLD)
		put("The save, its backup and their places in the Ranks are deleted for good. Game passes and donations stay. If they're playing, they're sent out. This can't be undone.", 78, 66, 13, Color3.fromRGB(225, 215, 220))
		local y = fit(kit.button(c, "Erase for good", RED, function() c:Destroy(); ebox.Text = ""; cmd:FireServer("@erase", nil, w.id) end, { Size = UDim2.new(0.5, -20, 0, 38), Position = UDim2.new(0, 14, 1, -52), ZIndex = 21 })); y.Name = "Yes"
		local no = fit(kit.button(c, "Keep it", Color3.fromRGB(110, 100, 140), function() c:Destroy() end, { Size = UDim2.new(0.5, -20, 0, 38), Position = UDim2.new(0.5, 6, 1, -52), ZIndex = 21 })); no.Name = "No"
	end
	kit.text(s, "Pick ALL PLAYERS above to give anything to everyone. Everything you press is logged on the server.", 11, Color3.fromRGB(140, 130, 160))
end
local show = RS:WaitForChild("AdminShow", 20)
if show then show.OnClientEvent:Connect(adminPanel) end
if cmd then cmd:FireServer("@hello") end
print("Xian v11 panels ready")
