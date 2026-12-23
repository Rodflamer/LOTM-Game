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
Cin.ART = { steps = {}, arcs = {}, acts = {}, places = {          -- v25: three paintings per place, played as a slow slideshow
	town = { "rbxassetid://99384836500181", "rbxassetid://91433284358981", "rbxassetid://97011939304830" },
	temple = { "rbxassetid://121575140454085", "rbxassetid://128381642577946", "rbxassetid://82772645363108" },
	wild = { "rbxassetid://138322578879922", "rbxassetid://129009827955154", "rbxassetid://107503447463942" },
	ruin = { "rbxassetid://85117808190115", "rbxassetid://111791027387567", "rbxassetid://138370923233040" },
	war = { "rbxassetid://110533303052398", "rbxassetid://107786965746557", "rbxassetid://109818321083759" },
	throne = { "rbxassetid://135426827392681", "rbxassetid://102660570576338", "rbxassetid://81192352651248" },
	archive = { "rbxassetid://98011748110958", "rbxassetid://107142845505919", "rbxassetid://130951633718951" },
	road = { "rbxassetid://74624505151791", "rbxassetid://82256454689807", "rbxassetid://130914325044129" },
	cave = { "rbxassetid://71455682653968", "rbxassetid://93665859595612", "rbxassetid://101730666044283" } } }
pcall(function() for k, v in pairs(require(RS:WaitForChild("XianArt")).STEPS) do Cin.ART.steps[k] = "rbxassetid://" .. v end end)          -- v27 part 4: the prologue paintings
pcall(function() for k, v in pairs(require(RS:WaitForChild("XianArtCh", 5))) do Cin.ART.steps[k] = Cin.ART.steps[k] or ("rbxassetid://" .. v) end end)          -- v28 part 36: 899 chapter paintings
pcall(function() for k, v in pairs(require(RS:WaitForChild("XianArt")).ARCS or {}) do Cin.ART.arcs[k] = "rbxassetid://" .. v end end)          -- v28: one painting per arc
Cin.TITLE = "rbxassetid://129463779815136"          -- the title-screen painting (XianNav.start)
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local GOLD, INK, DIM, RED = C3(255, 210, 120), C3(240, 234, 250), C3(170, 160, 190), C3(235, 80, 80)
-- placeholder palettes per place kind: sky, ground
local PAL = { between = { C3(92, 92, 100), C3(30, 30, 34) }, town = { C3(70, 52, 40), C3(20, 14, 12) }, temple = { C3(84, 70, 110), C3(18, 16, 30) }, wild = { C3(40, 78, 60), C3(10, 20, 16) }, ruin = { C3(70, 64, 58), C3(16, 14, 14) },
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
-- v25: living pictures. Art can be one id or a list of ids: a list plays as a slow slideshow (cross-fades), and every
-- picture drifts (a slow pan and zoom) under a light layer that suits the place: mist, embers, fireflies, dust, drips.
local FX = {          -- place kind -> { mote colour, rise (+ up / - down), count, mist colour or nil }
	town = { C3(255, 196, 120), 1, 8, C3(70, 60, 80) }, temple = { C3(255, 226, 160), 1, 10, C3(120, 110, 150) },
	wild = { C3(200, 255, 140), 0.4, 12, C3(80, 110, 100) }, ruin = { C3(220, 210, 190), 0.3, 10, C3(90, 86, 80) },
	war = { C3(255, 130, 60), 1.4, 16, nil }, throne = { C3(210, 160, 255), 0.8, 10, C3(70, 50, 100) },
	archive = { C3(240, 225, 190), 0.25, 12, nil }, road = { C3(255, 220, 150), 0.5, 8, C3(110, 96, 80) },
	cave = { C3(150, 190, 255), -1.2, 8, C3(40, 50, 80) },
	between = { C3(215, 215, 225), 0.15, 9, C3(110, 110, 120) },          -- part 41
}
local function hashOf(s) local h = 0; for i = 1, #tostring(s) do h = (h * 31 + string.byte(tostring(s), i)) % 1000003 end; return h end
local function drift(img, seed, slow)          -- a slow pan and push, forever, different per picture
	local dx = ((seed % 7) - 3) * 0.012
	local dy = (((seed // 7) % 5) - 2) * 0.01
	img.AnchorPoint = V2(0.5, 0.5); img.Size = U(1.14, 0, 1.14, 0); img.Position = U(0.5 - dx, 0, 0.5 - dy, 0)
	TS:Create(img, TweenInfo.new(slow or 16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(0.5 + dx, 0, 0.5 + dy, 0), Size = U(1.2, 0, 1.2, 0) }):Play()
end
local function life(par, kind, z, big)          -- the light layer: motes that rise (or drip) and a band of mist
	local fx = FX[kind]; if not fx then return end
	local col, rise, n, mist = fx[1], fx[2], fx[3] * (big and 2 or 1), fx[4]
	local layer = mk("Frame", par, { Name = "Life", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = z, ClipsDescendants = true })
	if mist then
		for i = 1, 2 do
			local m = mk("Frame", layer, { Size = U(1.8, 0, 0.3, 0), Position = U(-0.8 + i * 0.3, 0, 0.55 + i * 0.14, 0), BackgroundColor3 = mist, BackgroundTransparency = 0.72 + i * 0.06, BorderSizePixel = 0, ZIndex = z })
			mk("UIGradient", m, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Rotation = 90 })          -- fades top and bottom; the sides are off-screen
			TS:Create(m, TweenInfo.new(18 + i * 7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(-0.1 - i * 0.2, 0, 0.55 + i * 0.14, 0) }):Play()
		end
	end
	for i = 1, n do
		local s = (big and 3 or 2) + (i % 3)
		local x0 = ((i * 0.618034) % 1)
		local y0 = rise >= 0 and 0.75 + ((i * 0.37) % 0.3) or 0.05 + ((i * 0.37) % 0.2)
		local d = mk("Frame", layer, { AnchorPoint = V2(0.5, 0.5), Size = U(0, s, 0, s), Position = U(x0, 0, y0, 0), BackgroundColor3 = col, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z })
		corner(d, s)
		local t = (7 + (i % 5) * 1.6) / math.max(0.3, math.abs(rise))
		local y1 = y0 - 0.55 * (rise >= 0 and 1 or -1) * math.min(1, math.abs(rise) + 0.3)
		local x1 = x0 + (((i * 0.754877) % 1) - 0.5) * 0.12
		task.delay((i * 0.83) % t, function()
			while d.Parent do
				d.Position = U(x0, 0, y0, 0); d.BackgroundTransparency = 1
				TS:Create(d, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Position = U(x1, 0, y1, 0) }):Play()
				TS:Create(d, TweenInfo.new(t * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.25 }):Play()
				task.wait(t * 0.6)
				if not d.Parent then break end
				TS:Create(d, TweenInfo.new(t * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
				task.wait(t * 0.4 + 0.2)
			end
		end)
	end
	return layer
end
local function list(a) if type(a) == "table" then return a end; return a and { a } or nil end
-- a picture (or the stand-in) filling `par`, cropped; o.big for the cinema screen
local function picture(par, step, tint, o)
	o = o or {}
	local ids = list(Cin.art(step))
	if not ids or #ids == 0 then return paint(par, step, tint) end
	local holder = mk("Frame", par, { Name = "Picture", Size = U(1, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = par.ZIndex })
	local seed = hashOf(step.id)
	local first = seed % #ids
	local imgs = {}
	for i = 1, #ids do
		local id = ids[(first + i - 1) % #ids + 1]
		local img = mk("ImageLabel", holder, { BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Crop, ImageTransparency = i == 1 and 0 or 1, ZIndex = par.ZIndex })
		drift(img, seed + i * 13, o.big and 22 or 16)
		imgs[i] = img
	end
	if #imgs > 1 then          -- the slideshow: hold, then cross-fade to the next painting of this place
		task.spawn(function()
			local k = 1
			while holder.Parent do
				task.wait(o.big and 7 or 9)
				if not holder.Parent then break end
				local a, b = imgs[k], imgs[k % #imgs + 1]
				TS:Create(b, TweenInfo.new(2.2, Enum.EasingStyle.Sine), { ImageTransparency = 0 }):Play()
				TS:Create(a, TweenInfo.new(2.2, Enum.EasingStyle.Sine), { ImageTransparency = 1 }):Play()
				k = k % #imgs + 1
			end
		end)
	end
	pcall(life, holder, kindOf(step), par.ZIndex + 1, o.big)
	holder:SetAttribute("first", ids[first + 1])
	return holder, imgs[1]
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
	pcall(function()          -- v28 part 48: the same lettering as the rest of the game
		local fam = require(RS:WaitForChild("XianInk", 5)).FAMILY
		local R, B = Font.new(fam, Enum.FontWeight.Regular), Font.new(fam, Enum.FontWeight.Bold)
		sg.DescendantAdded:Connect(function(t) if t:IsA("TextLabel") or t:IsA("TextButton") then t.FontFace = t.Font == Enum.Font.Gotham and R or B; t.TextSize = math.floor(t.TextSize * 1.12 + 0.5) end end)
	end)
	local root = mk("Frame", sg, { Name = "Root", Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true })
	tw(root, 0.35, { BackgroundTransparency = 0 })
	local qte = o.qte
	local tint = qte and C3(150, 20, 20) or nil
	local stage = mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1.04, 0, 1.04, 0), BackgroundTransparency = 1, ClipsDescendants = false })
	local _, img1 = picture(stage, step, tint, { big = true })
	if img1 then img1.ImageTransparency = 1; tw(img1, 1, { ImageTransparency = 0 }) end
	tw(stage, 20, { Size = U(1.14, 0, 1.14, 0) }, Enum.EasingStyle.Linear)          -- a slow push in
	local shade = mk("Frame", root, { Size = U(1, 0, 0.6, 0), Position = U(0, 0, 0.4, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 })
	mk("UIGradient", shade, { Rotation = 90, Transparency = NumberSequence.new(1, 0.05) })
	local top = mk("Frame", root, { Size = U(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 })
	local bot = mk("Frame", root, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 })
	tw(top, 0.6, { Size = U(1, 0, 0.1, 0) }); tw(bot, 0.6, { Size = U(1, 0, 0.1, 0) })
	local alive, timerOn = true, false
	sg.Destroying:Connect(function() alive = false end)          -- part 65: a screen that is taken away takes its clock with it
	local born = S.G and S.G.flags and S.G.flags.storyStep
	local function here() return (S.G and S.G.flags and S.G.flags.storyStep) == born end          -- and a clock never chooses for a chapter you have left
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
		nextB.Text = last and (qte and "FACE THE MOMENT" or o.pick and "WHAT WILL YOU DO?" or "Close") or ("Continue   (" .. page .. " / " .. #pg2 .. ")")
	end
	nextB.MouseButton1Click:Connect(function()
		if not alive then return end
		if page < #pg2 then show() elseif qte or o.pick then panel.Visible = false; moment() else close() end
	end)
	task.delay(1.9, function()
		if not alive then return end
		tw(card, 0.6, { Position = U(0.5, 0, 0.2, 0) })
		if o.read and qte then moment() return end          -- v28 part 48: you have just read the chapter, so the clock is next
		panel.Visible = true; show()
	end)
	-- the crossroads: the clock starts once the scene is read
	moment = function()
		local q = qte or o.pick          -- v28: cinematic mode (o.pick) shows the choices over the painting, with no clock
		if qte then
			timerOn = true; x.Visible = false
			local flash = mk("Frame", root, { Size = U(1, 0, 1, 0), BackgroundColor3 = RED, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 8 }); tw(flash, 0.5, { BackgroundTransparency = 1 })
		end
		local box
		local tall = root.AbsoluteSize.Y          -- v28 part 48: on a phone the roads take the title's place and share the height there is
		local short = qte and tall < 600
		local rowH = 62
		if short then card.Visible = false; local n = 0; for _, d in ipairs(q.cards) do if not d.c.timeout then n += 1 end end; rowH = math.clamp(math.floor((tall * 0.8 - 54) / math.max(1, n)) - 8, 36, 54) end
		if qte then box = mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, short and 0.5 or 0.56, 0), Size = U(short and 0.78 or 0.62, 0, short and 0.8 or 0.6, 0), BackgroundTransparency = 1, ZIndex = 6 })
		else          -- v28: cinematic mode can have many roads, so they scroll, and the title card makes room
			card.Visible = false
			box = mk("ScrollingFrame", root, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 0.97, 0), Size = U(0.46, 0, 0.5, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6, CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = GOLD })
			mk("UIPadding", box, { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 10) })
		end
		mk("UIListLayout", box, { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = qte and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder })
		local secs = q.seconds or 10
		local clock = mk("TextLabel", box, { LayoutOrder = 1, Size = U(1, 0, 0, 30), BackgroundTransparency = 1, Text = qte and "CHOOSE" or "WHAT WILL YOU DO?", Font = Enum.Font.GothamBlack, TextSize = qte and 26 or 18, TextColor3 = qte and RED or GOLD, ZIndex = 6 })
		local barBg = mk("Frame", box, { LayoutOrder = 2, Size = U(1, 0, 0, 8), BackgroundColor3 = C3(50, 20, 20), BorderSizePixel = 0, ZIndex = 6 }); corner(barBg, 4)
		local bar = mk("Frame", barBg, { Size = U(1, 0, 1, 0), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 7 }); corner(bar, 4)
		local done, timeout = false, nil
		local function pick(d, late)
			if done or not d then return end
			done = true
			if late then S.G._storyNote = { title = "You hesitated", text = d.c.recap or "", col = RED } end
			local w = mk("Frame", root, { Size = U(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 9 }); tw(w, 0.6, { BackgroundTransparency = 1 })
			task.delay(0.35, function() close(function() if d.act and here() then d.act() end end) end)
		end
		local i = 2
		if not qte then barBg.Visible = false end
		for _, d in ipairs(q.cards) do
			local c = d.c
			if c.timeout then timeout = d
			else
				i += 1
				local open = d.st == "open"
				local k = c.karma or 0
				local col = not open and C3(70, 66, 80) or k <= -15 and C3(200, 60, 60) or k >= 15 and C3(230, 190, 90) or C3(200, 200, 215)
				local small = short or not qte          -- v28: in cinematic mode the choices are small and low, so the painting stays the scene
				local big = short and rowH >= 48          -- a phone with room to spare
				local b = mk("TextButton", box, { LayoutOrder = i, Size = U(1, 0, 0, short and rowH or small and 44 or 62), BackgroundColor3 = C3(14, 10, 16), BackgroundTransparency = 0.15, AutoButtonColor = open, Text = "", ZIndex = 6 }); corner(b, 10)
				mk("UIStroke", b, { Color = col, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
				mk("UIPadding", b, { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
				local tl = mk("TextLabel", b, { Size = U(1, 0, 0, big and 22 or small and 18 or 26), Position = U(0, 0, 0, small and 5 or 6), BackgroundTransparency = 1, Text = c.title, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
				if small then mk("UITextSizeConstraint", tl, { MaxTextSize = big and 20 or 15 }) end
				local sub = open and ((c.desc or ""):match("^[^%.!?]*[%.!?]") or c.desc or "") or ("Needs: " .. tostring(d.cwhy or "something you are not"))
				local sl = mk("TextLabel", b, { Size = U(1, 0, 0, big and 18 or small and 15 or 22), Position = U(0, 0, 0, big and 28 or small and 25 or 34), BackgroundTransparency = 1, Text = sub, Font = Enum.Font.Gotham, TextScaled = true, TextColor3 = DIM, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
				if small then mk("UITextSizeConstraint", sl, { MaxTextSize = big and 15 or 12 }) end
				b.Position = U(0, 0, 0, 30); b.BackgroundTransparency = 1; tw(b, 0.25 + i * 0.05, { BackgroundTransparency = 0.15 })
				if open then b.MouseButton1Click:Connect(function() pick(d) end) end
			end
		end
		if not qte then          -- cinematic mode: no clock, and a way back to the page
			if (o.pick.inst or 0) > 0 then mk("TextLabel", box, { LayoutOrder = 98, Size = U(1, 0, 0, 20), BackgroundTransparency = 1, Text = ("You still have %d instant action%s on the page. They never end the chapter."):format(o.pick.inst, o.pick.inst > 1 and "s" or ""), Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = DIM, ZIndex = 6 }) end
			local back = mk("TextButton", box, { LayoutOrder = 99, Size = U(0, 220, 0, 34), BackgroundColor3 = C3(30, 26, 40), Text = "Back to the page", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = DIM, ZIndex = 6 }); corner(back, 17)
			back.MouseButton1Click:Connect(function() close() end)
			return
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
			if not here() then conn:Disconnect(); close(); return end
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
