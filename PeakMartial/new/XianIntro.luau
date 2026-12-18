-- XianIntro v5 (2026-12-18, painted cold open when XianArt has "intro"). v4 (2026-12-15): Peak Martial cold open. Same scenery as the title screen (XianTitleArt), so it dissolves
-- straight into it. Click, tap, Space or Enter skips. It also covers the few seconds the save takes to load.
local Players, TS, RS, UIS = game:GetService("Players"), game:GetService("TweenService"), game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
if pg:GetAttribute("XianIntroShown") then return end          -- once per session, not on every respawn
pg:SetAttribute("XianIntroShown", true)
local Art = require(RS:WaitForChild("XianTitleArt"))
local C3, U, V2 = Color3.fromRGB, UDim2.new, Vector2.new
local sg = Instance.new("ScreenGui"); sg.Name = "XianIntroScreen"; sg.DisplayOrder = 999; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = pg
local art = { stop = function() end }          -- v28: the drawn scenery is built only when there is no painting (it flashed between the intro and the title screen)
-- v27 part 4: the painted cold open sits over the drawn one once its image is imported (XianArt "intro")
local paint do
	local ok, PA = pcall(function() return require(RS:WaitForChild("XianArt", 5)) end)
	local id = ok and PA and PA.id("intro")
	if not id then          -- v28: no intro painting yet? use the title painting, so the cold open never shows the old flat drawing
		local okC, Cin = pcall(function() return require(RS:WaitForChild("XianCinema", 5)) end)
		id = okC and Cin and Cin.TITLE or nil
	end
	if id then
		paint = Instance.new("ImageLabel"); paint.Name = "IntroArt"; paint.BackgroundTransparency = 1; paint.AnchorPoint = Vector2.new(0.5, 0.5); paint.Position = UDim2.new(0.5, 0, 0.5, 0)
		paint.Size = UDim2.new(1.06, 0, 1.06, 0); paint.Image = id; paint.ScaleType = Enum.ScaleType.Crop; paint.ZIndex = 10; paint.Parent = sg
		TS:Create(paint, TweenInfo.new(14, Enum.EasingStyle.Sine), { Size = UDim2.new(1.14, 0, 1.14, 0) }):Play()
		local band = Instance.new("Frame"); band.Name = "Band"; band.AnchorPoint = Vector2.new(0.5, 0); band.Position = UDim2.new(0.5, 0, 0, 0); band.Size = UDim2.new(0, 860, 1, 0)
		band.BackgroundColor3 = Color3.fromRGB(6, 5, 10); band.BackgroundTransparency = 0.3; band.BorderSizePixel = 0; band.ZIndex = 11; band.Parent = sg          -- keeps the title readable over the painting
		local bg = Instance.new("UIGradient"); bg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0), NumberSequenceKeypoint.new(0.78, 0), NumberSequenceKeypoint.new(1, 1) }); bg.Parent = band
	end
end
if not paint then art = Art.build(sg, 1) end
task.spawn(function() pcall(function() local Cin = require(RS:WaitForChild("XianCinema", 5)); if Cin and Cin.TITLE then game:GetService("ContentProvider"):PreloadAsync({ Cin.TITLE }) end end) end)          -- v28: the title painting is ready when the intro lifts
local function lbl(s, size, col, y, font)
	local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.AnchorPoint = V2(0.5, 0.5); l.Position = U(0.5, 0, y, 0); l.Size = U(1, 0, 0, size + 8)
	l.Font = font or Enum.Font.GothamBold; l.TextSize = size; l.TextColor3 = col; l.Text = s; l.TextTransparency = 1; l.ZIndex = 20; l.Parent = sg
	return l
end
local cal = lbl("武道巅峰", 64, C3(255, 255, 255), 0.33)
local g = Instance.new("UIGradient"); g.Rotation = 90; g.Color = ColorSequence.new(C3(255, 238, 196), C3(220, 150, 70)); g.Parent = cal
local ttl = lbl("PEAK  MARTIAL", 48, C3(236, 230, 246), 0.44)
local rule = Instance.new("Frame"); rule.AnchorPoint = V2(0.5, 0.5); rule.Position = U(0.5, 0, 0.495, 0); rule.Size = U(0, 0, 0, 1); rule.BorderSizePixel = 0; rule.BackgroundColor3 = C3(220, 172, 100); rule.ZIndex = 20; rule.Parent = sg
local sub = lbl("A CULTIVATION STORY", 15, C3(210, 200, 228), 0.53, Enum.Font.Gotham)
local skip = lbl("click to skip", 12, C3(170, 160, 190), 0.95, Enum.Font.Gotham)
local veil = Instance.new("TextButton"); veil.Text = ""; veil.AutoButtonColor = false; veil.Size = U(1, 0, 1, 0); veil.BackgroundColor3 = C3(9, 8, 15); veil.BorderSizePixel = 0; veil.ZIndex = 30; veil.Parent = sg
local done = false
veil.MouseButton1Click:Connect(function() done = true end)
UIS.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.Return then done = true end end)
local function tw(o, t, p, style) TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play() end
tw(veil, 1.1, { BackgroundTransparency = 1 })
task.wait(0.45)
local sc = Instance.new("UIScale"); sc.Scale = 1.12; sc.Parent = cal
tw(cal, 1.2, { TextTransparency = 0 }); tw(sc, 1.4, { Scale = 1 })
task.wait(0.35); tw(ttl, 1.0, { TextTransparency = 0 })
task.wait(0.25); tw(rule, 0.9, { Size = U(0, 260, 0, 1) }, Enum.EasingStyle.Quint)
task.wait(0.2); tw(sub, 1.0, { TextTransparency = 0.1 })
task.wait(0.3); tw(skip, 1.0, { TextTransparency = 0.4 })
local t0 = os.clock()
while not done and os.clock() - t0 < 2.4 do task.wait(0.05) end
local function ready() local gui = pg:FindFirstChild("XianGui"); return gui and gui:FindFirstChild("XStart") end
local t1 = os.clock()
while not ready() and os.clock() - t1 < 10 do task.wait(0.1) end
-- the title screen underneath has the same scenery and the same words in the same places: lift the cover and it is just there
tw(skip, 0.3, { TextTransparency = 1 })
task.wait(0.3)
if paint then TS:Create(paint, TweenInfo.new(0.9), { ImageTransparency = 1 }):Play(); task.wait(0.9) end          -- dissolve into the title painting
art.stop(); sg:Destroy()
