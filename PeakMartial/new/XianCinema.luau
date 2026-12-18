-- XianCinema v1 (v19): the movie screen. Any chapter can be watched full screen: letterbox bars, its picture (or a
-- painted placeholder until art exists), a title card, then the text a page at a time. CROSSROADS (XianCross) are
-- played here against a countdown.
--
-- ART: put uploaded image ids in Cin.ART ("rbxassetid://123456"). The most specific match wins:
--   steps[chapter id]  ->  arcs[personal arc title]  ->  acts[act number]  ->  places[place kind]
--   place kinds: town, temple, wild, ruin, war, throne, archive, road, cave   (XianStoryX.place turns a location into one)
-- A chapter with art shows a wide screen above its text; tap it to watch. Without art it shows a small "Watch" link.
-- Best image shape: 16:9 or wider, at least 1280 px wide; keep faces and the subject in the middle third (it is cropped).
local RS, TS, RunS, Players = game:GetService("ReplicatedStorage"), game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Players")
local Cin = {}
Cin.ART = { steps = {}, arcs = {}, acts = {}, places = {          -- v24 (2026-12-17): the nine place paintings
	town = "rbxassetid://99384836500181", temple = "rbxassetid://121575140454085", wild = "rbxassetid://138322578879922",
	ruin = "rbxassetid://85117808190115", war = "rbxassetid://110533303052398", throne = "rbxassetid://135426827392681",
	archive = "rbxassetid://98011748110958", road = "rbxassetid://74624505151791", cave = "rbxassetid://71455682653968" } }
Cin.TITLE = "rbxassetid://129463779815136"          -- the title-screen painting (XianNav.start)
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local GOLD, INK, DIM, RED = C3(255, 210, 120), C3(240, 234, 250), C3(170, 160, 190), C3(235, 80, 80)
-- placeholder palettes per place kind: sky, ground
local PAL = { town = { C3(70, 52, 40), C3(20, 14, 12) }, temple = { C3(84, 70, 110), C3(18, 16, 30) }, wild = { C3(40, 78, 60), C3(10, 20, 16) }, ruin = { C3(70, 64, 58), C3(16, 14, 14) },
	war = { C3(110, 40, 30), C3(22, 8, 6) }, throne = { C3(90, 60, 130), C3(14, 8, 24) }, archive = { C3(60, 74, 110), C3(10, 14, 26) }, road = { C3(96, 76, 52), C3(22, 16, 10) }, cave = { C3(36, 40, 60), C3(6, 6, 12) } }

local function mk(cls, par, p) local i = Instance.new(cls); for k, v in pairs(p or {}) do i[k] = v end; i.Parent = par; return i end
local function corner(i, r) mk("UICorner", i, { CornerRadius = UDim.new(0, r or 8) }) end
local function tw(i, t, p, style) local x = TS:Create(i, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p); x:Play(); return x end
local function X() return require(RS:WaitForChild("XianStoryX")) end
local function kindOf(step) local ok, k = pcall(function() return X().place(step.location) end); return ok and k or "wild" end
local function nice(s) return (tostring(s or ""):gsub("_", " ")):upper() end

function Cin.art(step)
	local A = Cin.ART
	local loc = tostring(step.location or "")
	local offWorld = loc:find("real", 1, true) or loc:find("void", 1, true)          -- v24: no mountain painting in an apartment
	return A.steps[step.id] or (step.arcTitle and A.arcs[step.arcTitle]) or (step.act and A.acts[step.act]) or (not offWorld and A.places[kindOf(step)]) or nil
end

-- the painted stand-in: the place's colours, drifting mist, the place name very large and very faint
local function paint(par, step, tint)
	local p = PAL[kindOf(step)] or PAL.wild
	local sky, ground = tint and p[1]:Lerp(tint, 0.45) or p[1], tint and p[2]:Lerp(tint, 0.25) or p[2]
	local f = mk("Frame", par, { Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = par.ZIndex })
	mk("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(sky, ground) })
	mk("TextLabel", f, { Size = U(1, 0, 0.6, 0), Position = U(0, 0, 0.2, 0), BackgroundTransparency = 1, Text = nice(step.location), Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 0.9, ZIndex = par.ZIndex })
	for i = 1, 3 do
		local m = mk("Frame", f, { Size = U(1.6, 0, 0.22, 0), Position = U(-0.6 + i * 0.2, 0, 0.35 + i * 0.13, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.86 + i * 0.03, BorderSizePixel = 0, ZIndex = par.ZIndex })
		mk("UIGradient", m, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) })
		TS:Create(m, TweenInfo.new(14 + i * 5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(-0.2 - i * 0.1, 0, 0.35 + i * 0.13, 0) }):Play()
	end
	local v = mk("Frame", f, { Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = par.ZIndex })          -- vignette
	mk("UIGradient", v, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.3, 1), NumberSequenceKeypoint.new(0.7, 1), NumberSequenceKeypoint.new(1, 0.2) }) })
	return f
end
-- a picture (or the stand-in) filling `par`, cropped
local function picture(par, step, tint)
	local id = Cin.art(step)
	if id then return mk("ImageLabel", par, { Size = U(1, 0, 1, 0), BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Crop, ZIndex = par.ZIndex }) end
	return paint(par, step, tint)
end

-- ───────────────────────────── in the Story tab
function Cin.strip(S, step)
	local par = S.instCol
	if Cin.art(step) then
		local f = mk("ImageButton", par, { Size = U(1, 0, 0, 140), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AutoButtonColor = false, ClipsDescendants = true })
		corner(f, 8); mk("UIStroke", f, { Color = GOLD, Transparency = 0.6, Thickness = 1 })
		picture(f, step)
		local pl = mk("TextLabel", f, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 150, 0, 40), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Text = "▶   WATCH", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = GOLD, ZIndex = 3 }); corner(pl, 20)
		f.MouseButton1Click:Connect(function() Cin.play(S, step) end)
		return f
	end
	local b = mk("TextButton", par, { Size = U(1, 0, 0, 20), BackgroundTransparency = 1, Text = "▶  Watch this chapter on the cinema screen", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C3(200, 170, 110), TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false })
	b.MouseButton1Click:Connect(function() Cin.play(S, step) end)
	return b
end

-- ───────────────────────────── the screen
-- o.qte = { cards = { {c=choice, st="open"|..., act=fn, cwhy=...} }, seconds = n }
function Cin.play(S, step, o)
	o = o or {}
	local lp = Players.LocalPlayer; if not lp then return end
	local pg = lp:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild("XianCinema"); if old then old:Destroy() end
	local sg = mk("ScreenGui", pg, { Name = "XianCinema", IgnoreGuiInset = true, DisplayOrder = 60, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local root = mk("Frame", sg, { Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true })
	tw(root, 0.35, { BackgroundTransparency = 0 })
	local qte = o.qte
	local tint = qte and C3(150, 20, 20) or nil
	local stage = mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1.04, 0, 1.04, 0), BackgroundTransparency = 1, ClipsDescendants = false })
	local pic = picture(stage, step, tint)
	if pic:IsA("ImageLabel") then pic.ImageTransparency = 1; tw(pic, 1, { ImageTransparency = 0 }) end
	tw(stage, 20, { Size = U(1.14, 0, 1.14, 0) }, Enum.EasingStyle.Linear)          -- a slow push in
	local shade = mk("Frame", root, { Size = U(1, 0, 0.6, 0), Position = U(0, 0, 0.4, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 })
	mk("UIGradient", shade, { Rotation = 90, Transparency = NumberSequence.new(1, 0.05) })
	local top = mk("Frame", root, { Size = U(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 })
	local bot = mk("Frame", root, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 })
	tw(top, 0.6, { Size = U(1, 0, 0.1, 0) }); tw(bot, 0.6, { Size = U(1, 0, 0.1, 0) })
	local alive, timerOn = true, false
	local function close(after)
		if not alive then return end
		alive = false
		tw(root, 0.3, { BackgroundTransparency = 1 })
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then tw(d, 0.25, { TextTransparency = 1, BackgroundTransparency = 1 })
			elseif d:IsA("ImageLabel") then tw(d, 0.25, { ImageTransparency = 1 })
			elseif d:IsA("Frame") then tw(d, 0.25, { BackgroundTransparency = 1 }) end
		end
		task.delay(0.32, function() sg:Destroy(); if after then after() end end)
	end
	local x = mk("TextButton", top, { AnchorPoint = V2(1, 0.5), Position = U(1, -16, 0.5, 0), Size = U(0, 90, 0, 30), BackgroundColor3 = C3(30, 26, 40), Text = "Close  X", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = DIM, ZIndex = 6 }); corner(x, 15)
	x.MouseButton1Click:Connect(function() if not timerOn then close() end end)
	-- title card
	local card = mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.45, 0), Size = U(0.8, 0, 0, 120), BackgroundTransparency = 1, ZIndex = 4 })
	mk("UIListLayout", card, { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local over = qte and "CROSSROADS" or step.ending and "AN ENDING, AND A TRUE ONE" or step.arcTitle and ("PERSONAL ARC   " .. nice(step.arcTitle)) or step.act and ("ACT " .. step.act) or step.fate and "A ROAD OF YOUR OWN MAKING" or step.saga and nice(step.saga) or "YOUR STORY"
	local l1 = mk("TextLabel", card, { LayoutOrder = 1, Size = U(1, 0, 0, 18), BackgroundTransparency = 1, Text = over .. "   |   " .. nice(step.location), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = qte and RED or GOLD, TextTransparency = 1, ZIndex = 4 })
	local l2 = mk("TextLabel", card, { LayoutOrder = 2, Size = U(1, 0, 0, 52), BackgroundTransparency = 1, Text = step.branchName or step.title or "", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = INK, TextTransparency = 1, ZIndex = 4 })
	mk("UITextSizeConstraint", l2, { MaxTextSize = 46 })
	local rule = mk("Frame", card, { LayoutOrder = 3, Size = U(0, 0, 0, 2), BackgroundColor3 = qte and RED or GOLD, BorderSizePixel = 0, ZIndex = 4 })
	task.delay(0.35, function() tw(l1, 0.8, { TextTransparency = 0 }); tw(l2, 1, { TextTransparency = 0 }); tw(rule, 1.2, { Size = U(0.3, 0, 0, 2) }) end)
	-- the text, a page at a time
	local body = ""; pcall(function() body = X().text(S.G, step) end)
	local pg2 = {}
	for para in (body .. "\n\n"):gmatch("(.-)\n%s*\n") do para = para:gsub("^%s+", ""):gsub("%s+$", ""); if para ~= "" then table.insert(pg2, para) end end
	if #pg2 == 0 then pg2 = { "" } end
	local panel = mk("Frame", root, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 0.88, -10), Size = U(0.72, 0, 0.3, 0), BackgroundTransparency = 1, ZIndex = 4, Visible = false })
	local para = mk("TextLabel", panel, { Size = U(1, 0, 1, -44), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 18, TextWrapped = true, TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 4 })
	mk("UITextSizeConstraint", para, { MaxTextSize = 20, MinTextSize = 12 }); para.TextScaled = true
	local nextB = mk("TextButton", panel, { AnchorPoint = V2(1, 1), Position = U(1, 0, 1, 0), Size = U(0, 220, 0, 36), BackgroundColor3 = qte and C3(120, 30, 30) or C3(60, 48, 24), Text = "", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = INK, ZIndex = 4 }); corner(nextB, 18)
	local page = 0
	local moment
	local function show()
		page += 1
		para.TextTransparency = 1; para.Text = pg2[page]; tw(para, 0.5, { TextTransparency = 0 })
		local last = page >= #pg2
		nextB.Text = last and (qte and "FACE THE MOMENT" or "Close") or ("Continue   (" .. page .. " / " .. #pg2 .. ")")
	end
	nextB.MouseButton1Click:Connect(function()
		if not alive then return end
		if page < #pg2 then show() elseif qte then panel.Visible = false; moment() else close() end
	end)
	task.delay(1.9, function()
		if not alive then return end
		tw(card, 0.6, { Position = U(0.5, 0, 0.2, 0) })
		panel.Visible = true; show()
	end)
	-- the crossroads: the clock starts once the scene is read
	moment = function()
		timerOn = true; x.Visible = false
		local flash = mk("Frame", root, { Size = U(1, 0, 1, 0), BackgroundColor3 = RED, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 8 }); tw(flash, 0.5, { BackgroundTransparency = 1 })
		local box = mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.56, 0), Size = U(0.62, 0, 0.6, 0), BackgroundTransparency = 1, ZIndex = 6 })
		mk("UIListLayout", box, { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
		local secs = qte.seconds or 10
		local clock = mk("TextLabel", box, { LayoutOrder = 1, Size = U(1, 0, 0, 30), BackgroundTransparency = 1, Text = "CHOOSE", Font = Enum.Font.GothamBlack, TextSize = 26, TextColor3 = RED, ZIndex = 6 })
		local barBg = mk("Frame", box, { LayoutOrder = 2, Size = U(1, 0, 0, 8), BackgroundColor3 = C3(50, 20, 20), BorderSizePixel = 0, ZIndex = 6 }); corner(barBg, 4)
		local bar = mk("Frame", barBg, { Size = U(1, 0, 1, 0), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 7 }); corner(bar, 4)
		local done, timeout = false, nil
		local function pick(d, late)
			if done or not d then return end
			done = true
			if late then S.G._storyNote = { title = "You hesitated", text = d.c.recap or "", col = RED } end
			local w = mk("Frame", root, { Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 9 }); tw(w, 0.6, { BackgroundTransparency = 1 })
			task.delay(0.35, function() close(function() if d.act then d.act() end end) end)
		end
		local i = 2
		for _, d in ipairs(qte.cards) do
			local c = d.c
			if c.timeout then timeout = d
			else
				i += 1
				local open = d.st == "open"
				local k = c.karma or 0
				local col = not open and C3(70, 66, 80) or k <= -15 and C3(200, 60, 60) or k >= 15 and C3(230, 190, 90) or C3(200, 200, 215)
				local b = mk("TextButton", box, { LayoutOrder = i, Size = U(1, 0, 0, 62), BackgroundColor3 = C3(14, 10, 16), BackgroundTransparency = 0.15, AutoButtonColor = open, Text = "", ZIndex = 6 }); corner(b, 10)
				mk("UIStroke", b, { Color = col, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
				mk("UIPadding", b, { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
				mk("TextLabel", b, { Size = U(1, 0, 0, 26), Position = U(0, 0, 0, 6), BackgroundTransparency = 1, Text = c.title, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
				local sub = open and ((c.desc or ""):match("^[^%.!?]*[%.!?]") or c.desc or "") or ("Needs: " .. tostring(d.cwhy or "something you are not"))
				mk("TextLabel", b, { Size = U(1, 0, 0, 22), Position = U(0, 0, 0, 34), BackgroundTransparency = 1, Text = sub, Font = Enum.Font.Gotham, TextScaled = true, TextColor3 = DIM, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
				b.Position = U(0, 0, 0, 30); b.BackgroundTransparency = 1; tw(b, 0.25 + i * 0.05, { BackgroundTransparency = 0.15 })
				if open then b.MouseButton1Click:Connect(function() pick(d) end) end
			end
		end
		local t0 = os.clock()
		local conn
		conn = RunS.Heartbeat:Connect(function()
			if done or not alive then conn:Disconnect(); return end
			local left = secs - (os.clock() - t0)
			local f = math.clamp(left / secs, 0, 1)
			bar.Size = U(f, 0, 1, 0)
			bar.BackgroundColor3 = f < 0.3 and RED or GOLD
			clock.Text = ("CHOOSE   %d"):format(math.max(0, math.ceil(left)))
			if f < 0.3 then clock.TextTransparency = 0.5 - 0.5 * math.cos(os.clock() * 12) * 0.6 end
			if left <= 0 then conn:Disconnect(); pick(timeout or qte.cards[1], true) end
		end)
	end
	return sg
end

-- ───────────────────────────── a crossroads in the choice column
function Cin.crossCards(S, step, cards)
	local par = S.choiceCol
	local secs = step.qte and step.qte.seconds or 10
	local f = mk("Frame", par, { Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C3(30, 10, 14), BorderSizePixel = 0 }); corner(f, 8)
	mk("UIStroke", f, { Color = RED, Thickness = 2 })
	mk("UIPadding", f, { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
	mk("UIListLayout", f, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local function t(s, size, col, font, o) return mk("TextLabel", f, { LayoutOrder = o, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true, Text = s, TextSize = size, TextColor3 = col, Font = font or Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }) end
	t("CROSSROADS", 12, RED, Enum.Font.GothamBold, 1)
	t(("A few roads. One breath. When you face this moment you get %d seconds to choose. Each extreme road bends the whole story and skips part of it. Waiting until the time runs out is a choice too."):format(secs), 13, C3(230, 214, 220), nil, 2)
	local scr = mk("ImageButton", f, { LayoutOrder = 3, Size = U(1, 0, 0, 110), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AutoButtonColor = false, ClipsDescendants = true }); corner(scr, 6)
	picture(scr, step, C3(150, 20, 20))
	local go = mk("TextLabel", scr, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 230, 0, 44), BackgroundColor3 = C3(120, 24, 24), Text = "FACE THE MOMENT", Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = INK, ZIndex = 3 }); corner(go, 22)
	TS:Create(go, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundColor3 = C3(200, 50, 50) }):Play()
	local function start() Cin.play(S, step, { qte = { cards = cards, seconds = secs } }) end
	scr.MouseButton1Click:Connect(start)
	local n = 0; for _, d in ipairs(cards) do if not d.c.timeout then n += 1 end end
	t(("%d roads wait behind this door. You will see them only when you face it."):format(n), 11, DIM, nil, 4)
end
return Cin
