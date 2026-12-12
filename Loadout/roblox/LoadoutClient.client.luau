-- LoadoutClient (StarterPlayerScripts): the universal UI. Reworked 2026-11-24.
--   * HUD: one dock, bottom centre (clear of the phone's thumbstick and jump button): the weapon tile (key 1, click or tap
--     to equip / put away), the weapon's name, the HP bar. Cooldowns sit above it. Low HP reddens the screen's edges.
--   * Weapon screen on joining and from the WEAPONS button (or M): a big turning preview (drag it), every move with its
--     key, a strip of all weapons. Arrow keys move along the strip, Enter equips. Laid out for the screen it is on.
-- The HUD takes the colour and lettering of whatever you carry (THEMES). Roblox's backpack and health bars are off; the
-- server (LoadoutServer) only ever gives the weapon you chose.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local LOADOUT = RS:WaitForChild("Loadout")
local Catalog = require(LOADOUT:WaitForChild("WeaponCatalog"))
local Displays = LOADOUT:WaitForChild("Displays")
local remote = LOADOUT:WaitForChild("LoadoutRemote")
local byId, indexOf = {}, {}
for i, w in ipairs(Catalog) do byId[w.id], indexOf[w.id] = w, i end

task.spawn(function() -- the default backpack and health bars make way
	for _ = 1, 20 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		end)
		if ok then break end
		task.wait(0.5)
	end
end)

-- ===================================================================== style
local rgb = Color3.fromRGB
local INK, INK2, LINE, TEXT, MUTED, BONE, WHITE = rgb(9, 8, 10), rgb(24, 22, 26), rgb(84, 78, 84), rgb(244, 240, 234), rgb(184, 178, 178), rgb(214, 204, 186), Color3.new(1, 1, 1)
local HEAD, BODY, BOLD = Enum.Font.Oswald, Enum.Font.BuilderSans, Enum.Font.BuilderSansBold
local THEMES = {
	["X-Gloves"] = { role = "Flame fighter", accent = rgb(255, 132, 34), deep = rgb(52, 20, 6), font = Enum.Font.GothamBlack, hp = { rgb(226, 70, 30), rgb(255, 176, 70) } },
	Gravewrought = { role = "Harbinger", accent = rgb(255, 24, 24), deep = rgb(36, 4, 4), font = Enum.Font.GrenzeGotisch, hp = { rgb(110, 8, 8), rgb(255, 40, 34) } },
	RinKagune1 = { role = "Predator", accent = rgb(226, 30, 70), deep = rgb(44, 4, 18), font = Enum.Font.GrenzeGotisch, hp = { rgb(130, 8, 50), rgb(240, 50, 70) } },
	ShockRam = { role = "Breacher", accent = rgb(150, 84, 255), deep = rgb(24, 14, 44), font = Enum.Font.Michroma, hp = { rgb(110, 60, 220), rgb(230, 130, 70) } },
	CrimsonReaperScythe = { role = "Reaper", accent = rgb(220, 36, 58), deep = rgb(38, 4, 12), font = Enum.Font.Fondamento, hp = { rgb(130, 8, 26), rgb(226, 40, 60) } },
	TwinHandCannons = { role = "Gunslinger", accent = rgb(162, 86, 255), deep = rgb(24, 10, 46), font = HEAD, hp = { rgb(110, 40, 220), rgb(226, 90, 255) } },
	JesterDeck = { role = "Magician", accent = rgb(232, 190, 90), deep = rgb(44, 10, 16), font = Enum.Font.Garamond, hp = { rgb(176, 24, 44), rgb(240, 196, 96) } },
	Yeouibong = { role = "Wanderer", accent = rgb(222, 196, 120), deep = rgb(30, 26, 20), font = Enum.Font.GothamBlack, hp = { rgb(150, 120, 60), rgb(236, 210, 140) } },
	Magic = { role = "Spellcaster", accent = rgb(150, 110, 255), deep = rgb(22, 14, 48), font = Enum.Font.Merriweather, hp = { rgb(80, 60, 220), rgb(150, 200, 255) } },
	["3bullet Revolver"] = { role = "Marksman", accent = rgb(62, 196, 112), deep = rgb(8, 30, 18), font = Enum.Font.SpecialElite, hp = { rgb(150, 28, 20), rgb(62, 196, 112) } },
}
local PLAIN = { role = "", accent = BONE, deep = rgb(22, 18, 20), font = HEAD, hp = { rgb(200, 44, 44), rgb(255, 120, 70) } }
local function themeOf(id) return id and THEMES[id] or PLAIN end
local function onColor(c) -- text that reads on a fill
	local function lin(x) return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4 end
	return if 0.2126 * lin(c.R) + 0.7152 * lin(c.G) + 0.0722 * lin(c.B) > 0.2 then rgb(14, 10, 10) else WHITE
end

local function new(class, props, children)
	local o = Instance.new(class)
	for k, v in props or {} do if k ~= "Parent" then o[k] = v end end
	for _, c in children or {} do c.Parent = o end
	if props and props.Parent then o.Parent = props.Parent end
	if o:IsA("GuiObject") and not (props and props.BorderSizePixel) then o.BorderSizePixel = 0 end
	return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(color, th, tr) return new("UIStroke", { Color = color, Thickness = th, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function label(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.TextColor3 = props.TextColor3 or TEXT
	props.Font = props.Font or BODY
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end
local function keycap(props, textSize)
	props.Font, props.TextSize, props.TextColor3, props.BackgroundTransparency = HEAD, textSize, props.TextColor3 or TEXT, 0
	props.BackgroundColor3, props.TextXAlignment = props.BackgroundColor3 or INK2, Enum.TextXAlignment.Center
	local k = label(props)
	corner(4).Parent = k
	return k
end
local function nseq(...)
	local t = {}
	for _, p in { ... } do table.insert(t, NumberSequenceKeypoint.new(p[1], p[2])) end
	return NumberSequence.new(t)
end
local function tween(o, t, props, style, dir) TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play() end
-- a bar with a slanted end: a hard edge in a rotated gradient, moved along by its offset
local SLANT = nseq({ 0, 0 }, { 0.4975, 0 }, { 0.5025, 1 }, { 1, 1 })
local function slanted(parent, color, tr, z)
	local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = tr, ZIndex = z, Parent = parent })
	return f, new("UIGradient", { Rotation = -28, Transparency = SLANT, Offset = Vector2.new(0.49, 0), Parent = f })
end

-- 3D preview of a weapon (ReplicatedStorage.Loadout.Displays.<id>). VIEW: some models reach past their box (posed bones): distance, how far down to look
local VIEW = { RinKagune1 = { 1.35, 0.24 } }
local function viewport(parent, id, props, zoom)
	local vp = new("ViewportFrame", props)
	vp.BackgroundTransparency, vp.Ambient, vp.LightColor = 1, rgb(205, 198, 208), rgb(255, 245, 235)
	vp.LightDirection = Vector3.new(-1, -1.4, -0.8)
	local src, turn = Displays:FindFirstChild(id), nil
	if src then
		local world = new("WorldModel", { Parent = vp })
		local m = src:Clone()
		m.Parent = world
		local cf, size = m:GetBoundingBox()
		local cam = new("Camera", { FieldOfView = 30, Parent = vp })
		vp.CurrentCamera = cam
		local view = VIEW[id] or { 1, 0 }
		local look = cf.Position - Vector3.new(0, view[2] * size.Y, 0)
		-- the camera turns, not the parts: one property a frame instead of up to 80
		local dist = size.Magnitude * 0.5 / math.tan(math.rad(15)) * (zoom or 1) * view[1]
		local dir, light = Vector3.new(0.35, 0.25, 1).Unit, vp.LightDirection
		cam.CFrame = CFrame.lookAt(look + dir * dist, look)
		turn = function(yaw, pitch)
			local r = CFrame.Angles(0, -yaw, 0) * CFrame.Angles(-pitch, 0, 0)
			cam.CFrame = CFrame.lookAt(look + r * dir * dist, look, r * Vector3.yAxis)
			vp.LightDirection = r * light
		end
	end
	vp.Parent = parent
	return vp, turn
end

local function myWeapon() return player:GetAttribute("Weapon") end
local function equippedTool()
	local id = myWeapon()
	return id and player.Character and player.Character:FindFirstChild(id)
end

-- ===================================================================== HUD
local edges = new("ScreenGui", { Name = "XHudEdges", ResetOnSpawn = false, DisplayOrder = 4, IgnoreGuiInset = true, Parent = gui })
local edge = {}
for i, e in { { UDim2.fromScale(0.22, 1), UDim2.new(), 0 }, { UDim2.fromScale(0.22, 1), UDim2.fromScale(0.78, 0), 180 }, { UDim2.fromScale(1, 0.26), UDim2.new(), 90 }, { UDim2.fromScale(1, 0.26), UDim2.fromScale(0, 0.74), -90 } } do
	edge[i] = new("Frame", { Size = e[1], Position = e[2], BackgroundColor3 = rgb(140, 0, 8), BackgroundTransparency = 1, Parent = edges }, { new("UIGradient", { Rotation = e[3], Transparency = nseq({ 0, 0 }, { 0.5, 0.75 }, { 1, 1 }) }) })
end
local hud = new("ScreenGui", { Name = "XHud", ResetOnSpawn = false, DisplayOrder = 5, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = gui })
local dock = new("Frame", { Name = "Dock", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(460, 76), BackgroundTransparency = 1, Parent = hud })
local dockScale = new("UIScale", { Parent = dock })
local wash = new("Frame", { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, 70, 1, 0), BackgroundColor3 = INK, Parent = dock }, { new("UIGradient", { Transparency = nseq({ 0, 0.1 }, { 0.6, 0.2 }, { 1, 1 }) }) })
local slot = new("TextButton", { Name = "WeaponSlot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(38, 38), Size = UDim2.fromOffset(76, 76), BackgroundColor3 = INK, BackgroundTransparency = 0.05, AutoButtonColor = false, Text = "", ClipsDescendants = false, Parent = dock }, { corner(4) })
local slotStroke = stroke(LINE, 1.5)
slotStroke.Parent = slot
local slotGlow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BONE, Parent = slot }, { corner(4), new("UIGradient", { Rotation = 90, Transparency = nseq({ 0, 0.92 }, { 0.5, 0.65 }, { 1, 0.95 }) }) })
local slotIcon = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = slot })
local slotKey = keycap({ Text = "1", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(24, 24), ZIndex = 3, Parent = slot }, 16)
local nameLabel = label({ Text = "No weapon", Font = HEAD, TextSize = 27, Position = UDim2.fromOffset(92, -2), Size = UDim2.fromOffset(360, 30), TextTruncate = Enum.TextTruncate.AtEnd, Parent = dock })
local sub = label({ Text = "", TextSize = 18, TextColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(252, 54), Size = UDim2.fromOffset(200, 20), Parent = dock })
local bar = new("Frame", { Name = "HP", Position = UDim2.fromOffset(92, 31), Size = UDim2.fromOffset(364, 18), BackgroundTransparency = 1, Parent = dock })
slanted(bar, rgb(38, 34, 38), 0.15, 1)
local _, ghostG = slanted(bar, rgb(255, 238, 222), 0.15, 2)
local hpFill, hpG = slanted(bar, WHITE, 0, 3)
for i = 1, 3 do new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(i / 4, 0.5), Size = UDim2.new(0, 2, 1.1, 0), Rotation = 28, BackgroundColor3 = INK, BackgroundTransparency = 0.45, ZIndex = 4, Parent = bar }) end
local hpText = label({ Text = "100", Font = HEAD, TextSize = 22, RichText = true, Position = UDim2.fromOffset(92, 53), Size = UDim2.fromOffset(150, 22), Parent = dock })

local hp = { f = 1, shown = 1, ghost = 1, wait = 0, shake = 0 }
local function bindHealth(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	local function upd()
		local f = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		if f < hp.f - 0.001 then hp.wait, hp.shake = 0.35, math.min(1, 0.35 + (hp.f - f) * 3) end
		hp.f = f
		hpText.Text = string.format('%d<font color="#a8a2a2" size="18"> / %d</font>', math.ceil(hum.Health), math.floor(hum.MaxHealth))
	end
	hum.HealthChanged:Connect(upd)
	hum:GetPropertyChangedSignal("MaxHealth"):Connect(upd)
	upd()
	hp.shown, hp.ghost, hp.shake = hp.f, hp.f, 0
end
player.CharacterAdded:Connect(bindHealth)
if player.Character then task.spawn(bindHealth, player.Character) end
RunService.RenderStepped:Connect(function(dt)
	if not hud.Enabled then return end
	local quiet = hp.shown == hp.f and hp.ghost == hp.f and hp.shake == 0
	if quiet and hp.f >= 0.3 and hp.drawn == hp.f then return end
	hp.drawn = if quiet then hp.f else nil
	hp.shown += (hp.f - hp.shown) * math.min(1, dt * 18)
	if math.abs(hp.f - hp.shown) < 0.0015 then hp.shown = hp.f end
	hp.wait = math.max(0, hp.wait - dt)
	if hp.ghost < hp.shown then hp.ghost = hp.shown elseif hp.wait <= 0 then hp.ghost += (hp.shown - hp.ghost) * math.min(1, dt * 7) end
	if math.abs(hp.ghost - hp.shown) < 0.002 then hp.ghost = hp.shown end
	hpG.Offset, ghostG.Offset = Vector2.new(hp.shown * 1.02 - 0.53, 0), Vector2.new(hp.ghost * 1.02 - 0.53, 0)
	hp.shake = math.max(0, hp.shake - dt * 4)
	local t = os.clock()
	bar.Position = UDim2.fromOffset(92 + math.sin(t * 70) * 5 * hp.shake, 31)
	local low = if hp.f > 0 then math.clamp((0.3 - hp.f) / 0.2, 0, 1) else 0
	local beat = low * (0.75 + 0.25 * math.sin(t * 5))
	for _, e in edge do e.BackgroundTransparency = 1 - 0.6 * beat end
	hpFill.BackgroundColor3 = WHITE:Lerp(rgb(255, 170, 170), low * (0.5 + 0.5 * math.sin(t * 5)))
end)

-- the weapon tile
local slotScale = new("UIScale", { Parent = slot })
local click = new("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.35, Parent = slot })
local shownId, shownEq, shownTouch
local function refreshSlot()
	local id, eq, touch = myWeapon(), equippedTool() ~= nil, UIS.TouchEnabled and not UIS.KeyboardEnabled
	if id == shownId and eq == shownEq and touch == shownTouch then return end
	local w, th = id and byId[id], themeOf(id)
	if shownId ~= id then
		slotIcon:ClearAllChildren()
		if w then viewport(slotIcon, id, { Size = UDim2.fromScale(1, 1) }, 0.9) end
		nameLabel.Text, nameLabel.Font = w and w.name or "No weapon", th.font
		hpG.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.hp[1]:Lerp(th.hp[2], 0.35)), ColorSequenceKeypoint.new(0.5, th.hp[2]), ColorSequenceKeypoint.new(1, th.hp[2]) })
	end
	shownId, shownEq, shownTouch = id, eq, touch
	local lift = dock:FindFirstChild("Cooldowns")
	if lift then -- clears the X-Gloves boost bar / the jester's hand of cards
		lift.Position = UDim2.fromOffset(92, -12 - (id == "X-Gloves" and 74 or id == "JesterDeck" and 250 or 0) / dockScale.Scale)
	end
	sub.Text = if not w then "Choose a weapon to carry" elseif eq then th.role elseif touch then "Tap to equip" else "Press 1 to equip"
	sub.TextColor3 = if eq then th.accent:Lerp(WHITE, 0.35) else MUTED
	slotStroke.Color, slotStroke.Thickness = if eq then th.accent else LINE, if eq then 2.5 else 1.5
	slotKey.BackgroundColor3, slotKey.TextColor3 = if eq then th.accent else INK2, if eq then onColor(th.accent) else TEXT
	slotGlow.BackgroundColor3 = th.accent
	slotKey.Visible = not touch
	wash.BackgroundColor3 = if eq then th.deep:Lerp(INK, 0.45) else INK
end
local function slotPop(drawing) -- a quick overshoot, a click that rises on drawing and falls on putting away
	slotScale.Scale = 1
	tween(slotScale, 0.06, { Scale = drawing and 1.12 or 0.92 })
	task.delay(0.06, tween, slotScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	click.PlaybackSpeed = drawing and 1.25 or 0.85
	click:Play()
end
local function toggleWeapon()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local id = myWeapon()
	if not (hum and id) then return end
	if char:FindFirstChild(id) then
		hum:UnequipTools()
		slotPop(false)
	else
		local t = player.Backpack:FindFirstChild(id)
		if t then
			hum:EquipTool(t)
			slotPop(true)
		end
	end
end

-- WEAPONS button (top left)
local menuBtn = new("TextButton", { Name = "Menu", Position = UDim2.fromOffset(16, 12), Size = UDim2.fromOffset(146, 40), BackgroundColor3 = INK, AutoButtonColor = false, Text = "", Parent = hud }, { new("UIGradient", { Transparency = nseq({ 0, 0.15 }, { 0.6, 0.3 }, { 1, 1 }) }) })
local menuMark = new("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = BONE, Parent = menuBtn })
label({ Text = "WEAPONS", Font = HEAD, TextSize = 21, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), Parent = menuBtn })
local menuKey = keycap({ Text = "M", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 98, 0.5, 0), Size = UDim2.fromOffset(24, 24), Parent = menuBtn }, 15)
menuBtn.MouseEnter:Connect(function() tween(menuMark, 0.12, { Size = UDim2.new(0, 7, 1, 0) }) end)
menuBtn.MouseLeave:Connect(function() tween(menuMark, 0.2, { Size = UDim2.new(0, 3, 1, 0) }) end)

-- ===================================================================== cooldowns, above the dock
-- Any weapon can show one: a character attribute "<prefix>CD_<Move>" = server time the move is ready again.
local MOVE_NAMES = {
	XBurner = { "Z", "X-Burner" }, Axle = { "X", "Burning Axle" }, Zero = { "V", "Zero Point" }, Flight = { "F", "Flight" },
	Cyclone = { "Z", "Cyclone Drive" }, NovaFist = { "X", "Nova Fist" }, Volley = { "V", "Sky Volley" }, Shuffle = { "R", "Shuffle" },
}
local cdPanel = new("Frame", { Name = "Cooldowns", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(92, -12), Size = UDim2.fromOffset(366, 84), BackgroundTransparency = 1, Parent = dock },
	{ new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, Wraps = true, VerticalAlignment = Enum.VerticalAlignment.Bottom }) })
local bars = {}
local function makeBar(attr, readyAt)
	local th = themeOf(myWeapon())
	local move = attr:match("CD_(.+)$") or attr
	local known = MOVE_NAMES[move]
	local key, name = known and known[1] or "", known and known[2] or (move:gsub("(%l)(%u)", "%1 %2"))
	local f = new("Frame", { Size = UDim2.fromOffset(115, 38), BackgroundColor3 = INK, BackgroundTransparency = 0.2, Parent = cdPanel }, { corner(4) })
	local k = keycap({ Text = key, Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(24, 24), Visible = key ~= "", Parent = f }, 18)
	local nx = key ~= "" and 35 or 8
	label({ Text = name, Font = BOLD, TextSize = 15, Position = UDim2.fromOffset(nx, 2), Size = UDim2.new(1, -nx - 4, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local t = label({ Text = "", Font = HEAD, TextSize = 16, TextColor3 = MUTED, Position = UDim2.fromOffset(nx, 16), Size = UDim2.new(1, -nx - 4, 0, 16), Parent = f })
	local fill = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = th.accent, Parent = f })
	bars[attr] = { frame = f, fill = fill, time = t, key = k, accent = th.accent, readyAt = readyAt, total = math.max(0.5, readyAt - workspace:GetServerTimeNow()) }
end
local function watchCooldowns(char)
	for a, b in bars do
		b.frame:Destroy()
		bars[a] = nil
	end
	local function check(attr)
		if not attr:find("CD_") then return end
		local v = char:GetAttribute(attr)
		if type(v) ~= "number" or v - workspace:GetServerTimeNow() <= 0.05 then return end
		if bars[attr] then bars[attr].frame:Destroy() end
		makeBar(attr, v)
	end
	char.AttributeChanged:Connect(check)
	for attr in char:GetAttributes() do check(attr) end
end
player.CharacterAdded:Connect(watchCooldowns)
if player.Character then task.spawn(watchCooldowns, player.Character) end

-- ===================================================================== weapon screen
local sel = new("ScreenGui", { Name = "XWeaponSelect", ResetOnSpawn = false, DisplayOrder = 20, IgnoreGuiInset = true, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = gui })
new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, Parent = sel })
-- The big preview is a REAL model in front of the camera, far above the map: Roblox redraws a ViewportFrame only about 15 times
-- a second, so it always looked choppy. Behind it stands a wall with the theme's gradient.
local HOME, FOV = CFrame.new(0, 9000, 0), 40
local set3d = new("Folder", { Name = "WeaponStage" })
local wall = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic, Color = INK, Size = Vector3.new(230, 100, 0.2), CFrame = HOME * CFrame.new(0, 0, -120) * CFrame.Angles(0, math.pi, 0), Parent = set3d })
local wallGui = new("SurfaceGui", { Face = Enum.NormalId.Front, LightInfluence = 0, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 4, Parent = wall })
local backG = new("UIGradient", { Rotation = 28, Color = ColorSequence.new(INK), Parent = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Parent = wallGui }) })
-- key, fill and two rims, placed round the model; LIT = how strongly a weapon is lit (pale ones bloom, black ones vanish)
local LIT = { ["X-Gloves"] = 0.55, ShockRam = 0.28, TwinHandCannons = 0.8, Magic = 0.5, JesterDeck = 1, CrimsonReaperScythe = 5, RinKagune1 = 1.7, Gravewrought = 5 }
local DARK = { CrimsonReaperScythe = true, RinKagune1 = true, Gravewrought = true } -- these get a thin outline in their colour
local lamps = {}
for _, l in { { Vector3.new(-0.9, 1, 1.3), 1.6 }, { Vector3.new(1.3, -0.2, 1.1), 0.8 }, { Vector3.new(-1.2, 0.7, -0.9), 1.6 }, { Vector3.new(1.2, 0.9, -0.9), 1.6 } } do
	local p = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.2, Parent = set3d })
	table.insert(lamps, { part = p, at = l[1], b = l[2], light = new("PointLight", { Range = 40, Brightness = l[2], Color = rgb(255, 250, 244), Shadows = false, Parent = p }) })
end
local outline = new("Highlight", { FillTransparency = 1, OutlineTransparency = 0.35, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false, Parent = set3d })
local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = sel })
local title = label({ Text = "Choose your weapon", Font = HEAD, Parent = page })
local close = new("TextButton", { AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = INK2, BackgroundTransparency = 0.3, AutoButtonColor = true, Font = BOLD, TextColor3 = TEXT, Text = "Close", Parent = page }, { corner(4) })
local stage = new("Frame", { BackgroundTransparency = 1, Active = true, Parent = page })
local wName = label({ Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = page })
local wTag = label({ Text = "", Font = BOLD, Parent = page })
local wDesc = label({ Text = "", TextColor3 = MUTED, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = page })
local moves = new("ScrollingFrame", { BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = page })
local equip = new("TextButton", { AutoButtonColor = true, Font = HEAD, Modal = true, Text = "", Parent = page }, { corner(4) })
local strip = new("ScrollingFrame", { BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = page },
	{ new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal }), new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }) })

local selected, turn
local spin = { yaw = 0, pitch = 0, vel = 0.6, drag = nil }
local tiles = {}
local small = false
local pages = {} -- [weapon id] = its list of moves, kept once built
local function buildMoves(w)
	for id, f in pages do f.Visible = id == w.id end
	moves.CanvasPosition = Vector2.zero
	if pages[w.id] then return end
	local list = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
	pages[w.id] = list
	new("UIListLayout", { Padding = UDim.new(0, small and 8 or 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	new("UIPadding", { PaddingRight = UDim.new(0, 12), Parent = list })
	local n, section = 0, nil
	local colW = 46
	for _, a in w.abilities do colW = math.max(colW, 18 + #a.key * 9) end
	local function nextN() n += 1 return n end
	local function text(props, parent)
		props.AutomaticSize, props.Size, props.TextWrapped, props.TextYAlignment, props.LayoutOrder, props.Parent = Enum.AutomaticSize.Y, UDim2.new(1, 0, 0, 0), true, Enum.TextYAlignment.Top, nextN(), parent
		return label(props)
	end
	text({ Text = w.summon, TextSize = small and 16 or 19, TextColor3 = TEXT }, list)
	for _, a in w.abilities do
		local head, body = a.text:match("^(%u[%a ]-): (.+)$") -- "Base: ...", "Dying Will: ..." become headings
		if head ~= "Base" and head ~= "Dying Will" and head ~= "From Dying Will" then head, body = nil, a.text end
		if head and head ~= "From Dying Will" and head ~= section then
			section = head
			text({ Text = head, Font = HEAD, TextSize = small and 20 or 25, TextColor3 = w.accent:Lerp(WHITE, 0.3) }, list)
		end
		if head == "From Dying Will" then body = a.text end
		body = body:gsub("^%l", string.upper)
		local row = new("Frame", { LayoutOrder = nextN(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = list })
		local kw = math.max(36, 18 + #a.key * 9)
		keycap({ Text = a.key, Size = UDim2.fromOffset(kw, 30), TextColor3 = w.accent:Lerp(WHITE, 0.4), Parent = row }, 20)
		local col = new("Frame", { Position = UDim2.fromOffset(colW + 14, 0), Size = UDim2.new(1, -colW - 14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = row }, { new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) })
		text({ Text = a.name, Font = BOLD, TextSize = small and 17 or 20 }, col)
		text({ Text = body, TextSize = small and 16 or 18, TextColor3 = MUTED }, col)
	end
	list.Parent = moves
end
local function refreshEquip()
	local w = byId[selected]
	if not w then return end
	local mine = myWeapon() == w.id
	equip.BackgroundColor3, equip.TextColor3 = if mine then INK2 else w.accent, if mine then TEXT else onColor(w.accent)
	equip.Text = if mine then "You carry this" else "Equip " .. w.name
	close.Visible = myWeapon() ~= nil
	for id, t in tiles do
		local on = id == selected
		t.line.BackgroundColor3, t.line.Size = byId[id].accent, UDim2.new(1, 0, 0, if on then 4 else 0)
		t.frame.BackgroundTransparency = if on then 0.1 else 0.5
		t.stroke.Color, t.stroke.Transparency = if on then byId[id].accent else LINE, if on then 0 else 0.5
		t.name.TextColor3 = if on then TEXT else MUTED
		t.mine.Visible = myWeapon() == id
	end
end
local stages = {} -- [weapon id] = its model, parts and their places in it
local function pick(id)
	if selected == id and turn then refreshEquip() return end
	selected = id
	local w, th = byId[id], themeOf(id)
	for vid, v in stages do v.model.Parent = if vid == id then set3d else nil end
	if not stages[id] and Displays:FindFirstChild(id) then
		local mod = Displays[id]:Clone()
		local cf, size = mod:GetBoundingBox()
		local v = { model = mod, parts = {}, rel = {}, r = size.Magnitude * 0.5, down = (VIEW[id] or { 1, 0 })[2] * size.Y, zoom = (VIEW[id] or { 1, 0 })[1] }
		local c = CFrame.new(cf.Position - Vector3.new(0, v.down, 0))
		for _, p in mod:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
				table.insert(v.parts, p)
				table.insert(v.rel, c:ToObjectSpace(p.CFrame))
			end
		end
		mod.Parent = set3d
		stages[id] = v
	end
	turn, spin.yaw, spin.pitch, spin.vel = stages[id], -0.5, 0, 0.6
	for _, l in lamps do l.light.Brightness = l.b * (LIT[id] or 1) end
	outline.Enabled, outline.Adornee, outline.OutlineColor = DARK[id] == true, if DARK[id] and stages[id] then stages[id].model else nil, w.accent:Lerp(WHITE, 0.15)
	wName.Text, wName.Font, wName.TextColor3 = w.name, th.font, TEXT
	wTag.Text, wTag.TextColor3 = w.tagline, w.accent:Lerp(WHITE, 0.3)
	wDesc.Text = w.description
	backG.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.deep:Lerp(th.accent, 0.24)), ColorSequenceKeypoint.new(0.32, th.deep:Lerp(th.accent, 0.13)), ColorSequenceKeypoint.new(0.62, INK), ColorSequenceKeypoint.new(1, INK) })
	moves.ScrollBarImageColor3 = w.accent
	buildMoves(w)
	refreshEquip()
	local t = tiles[id]
	if t then
		local x = t.frame.AbsolutePosition.X - strip.AbsolutePosition.X
		if x < 0 or x + t.frame.AbsoluteSize.X > strip.AbsoluteSize.X then strip.CanvasPosition = Vector2.new(math.max(0, strip.CanvasPosition.X + x - strip.AbsoluteSize.X / 2), 0) end
	end
end
for i, w in Catalog do
	local f = new("TextButton", { LayoutOrder = i, BackgroundColor3 = themeOf(w.id).deep:Lerp(rgb(60, 56, 62), 0.45), AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = strip }, { corner(4) })
	local st = stroke(LINE, 1, 0.5)
	st.Parent = f
	new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = w.accent, Parent = f }, { corner(4), new("UIGradient", { Rotation = 90, Transparency = nseq({ 0, 0.94 }, { 0.5, 0.74 }, { 1, 0.97 }) }) }) -- a glow behind, so dark weapons read
	local icon = new("Frame", { Size = UDim2.new(1, 0, 1, -22), BackgroundTransparency = 1, Parent = f })
	task.delay(0.1 * i, viewport, icon, w.id, { Size = UDim2.fromScale(1, 1) }, 0.9)
	local name = label({ Text = w.name, Font = BOLD, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -5), Size = UDim2.new(1, -8, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	local mine = keycap({ Text = "Carried", BackgroundColor3 = w.accent, TextColor3 = onColor(w.accent), Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(58, 20), Visible = false, ZIndex = 3, Parent = f }, 15)
	local line = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), ZIndex = 3, Parent = f })
	tiles[w.id] = { frame = f, stroke = st, name = name, line = line, mine = mine }
	f.Activated:Connect(function() pick(w.id) end)
	f.MouseEnter:Connect(function() if selected ~= w.id then tween(f, 0.12, { BackgroundTransparency = 0.25 }) end end)
	f.MouseLeave:Connect(function() if selected ~= w.id then tween(f, 0.2, { BackgroundTransparency = 0.5 }) end end)
end

local function layout()
	local vs = workspace:GetAttribute("UITestSize") or workspace.CurrentCamera.ViewportSize -- (the attribute is for testing other screens)
	local W, H = vs.X, vs.Y
	local narrow = W < H -- a phone held upright
	local was = small
	small = H < 560 or W < 900
	dockScale.Scale = math.clamp(math.min(W / 640, H / 640), 0.7, 1.15)
	local inset = GuiService:GetGuiInset().Y
	local px = if small then 16 else math.clamp(W * 0.04, 32, 72)
	local top, gap = inset + (if small then 2 else 10), if small then 10 else 20
	title.TextSize = if small then 26 else 46
	title.Position, title.Size = UDim2.fromOffset(px, top), UDim2.fromOffset(W - px * 2 - 130, title.TextSize + 8)
	close.TextSize = if small then 17 else 20
	close.Position, close.Size = UDim2.fromOffset(W - px, top), UDim2.fromOffset(if small then 84 else 110, if small then 34 else 42)
	local y0 = top + title.TextSize + 8 + gap * 0.6
	local sh = if small then 72 else 116
	local yStrip = H - sh - (if small then 12 else 28)
	strip.Position, strip.Size = UDim2.fromOffset(px, yStrip), UDim2.fromOffset(W - px * 2, sh)
	local n = #Catalog
	local tw = if small then 104 else math.clamp((W - px * 2 - 4 - 8 * (n - 1)) / n, 120, 190)
	for _, t in tiles do
		t.frame.Size = UDim2.fromOffset(tw, sh - 4)
		t.name.TextSize = if small then 14 else 17
	end
	local bh = if small then 42 else 56
	equip.TextSize = if small then 20 else 27
	local nameSize, yEnd = if small then 34 else 66, yStrip - gap
	wName.TextSize, wTag.TextSize, wDesc.TextSize = nameSize, if small then 17 else 22, 18
	wDesc.Visible = not small
	if narrow then
		local hStage = (yEnd - y0) * 0.36
		stage.Position, stage.Size = UDim2.fromOffset(px, y0), UDim2.fromOffset(W - px * 2, hStage)
		wName.Position, wName.Size = UDim2.fromOffset(px, y0 + hStage), UDim2.fromOffset(W - px * 2, nameSize + 6)
		wTag.Position, wTag.Size = UDim2.fromOffset(px, y0 + hStage + nameSize + 6), UDim2.fromOffset(W - px * 2, 20)
		local ym = y0 + hStage + nameSize + 36
		moves.Position, moves.Size = UDim2.fromOffset(px, ym), UDim2.fromOffset(W - px * 2, yEnd - bh - gap - ym)
		equip.Position, equip.Size = UDim2.fromOffset(px, yEnd - bh), UDim2.fromOffset(W - px * 2, bh)
	else
		local rw = math.clamp(W * 0.38, 280, 560)
		local lw = W - px * 2 - rw - gap * 1.6
		local dh = if small then 0 else math.clamp(16 * 1.3 * math.ceil(330 / (math.min(lw, 720) / 8.2)), 74, 132)
		local yDesc = yEnd - dh
		local yTag = yDesc - (if small then 22 else 34)
		local yName = yTag - nameSize - 8
		stage.Position, stage.Size = UDim2.fromOffset(px, y0), UDim2.fromOffset(lw, yName - y0 - 4)
		wName.Position, wName.Size = UDim2.fromOffset(px, yName), UDim2.fromOffset(lw, nameSize + 8)
		wTag.Position, wTag.Size = UDim2.fromOffset(px, yTag), UDim2.fromOffset(lw, 22)
		wDesc.Position, wDesc.Size = UDim2.fromOffset(px, yDesc), UDim2.fromOffset(math.min(lw, 720), dh)
		moves.Position, moves.Size = UDim2.fromOffset(W - px - rw, y0), UDim2.fromOffset(rw, yEnd - bh - gap - y0)
		equip.Position, equip.Size = UDim2.fromOffset(W - px - rw, yEnd - bh), UDim2.fromOffset(rw, bh)
	end
	if was ~= small then
		for _, f in pages do f:Destroy() end
		table.clear(pages)
		if selected then buildMoves(byId[selected]) end
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
workspace:GetAttributeChangedSignal("UITestSize"):Connect(layout)
layout()

-- while the screen is up the camera stands in front of the model, far above the map: the place's effects are not drawn behind it
local camWas
local function cutscene() return gui:FindFirstChild("KaguneIntro") ~= nil or player:GetAttribute("XGCutOn") end
local function stageOff()
	set3d.Parent = nil
	if not camWas then return end
	local cam = workspace.CurrentCamera
	if cam.CFrame.Y > 5000 then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		cam.CFrame = if root then CFrame.lookAlong(root.Position, camWas.LookVector) * CFrame.new(0, 2, 12) else camWas
		cam.CameraType, cam.FieldOfView = Enum.CameraType.Custom, 70
	end
	camWas = nil
end
RunService:BindToRenderStep("WeaponStage", Enum.RenderPriority.Camera.Value + 20, function(dt)
	if not sel.Enabled or cutscene() then return end
	local cam = workspace.CurrentCamera
	if cam.CFrame.Y < 5000 then camWas = cam.CFrame end
	if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
	cam.FieldOfView, cam.CFrame = FOV, HOME
	if set3d.Parent ~= workspace then set3d.Parent = workspace end
	if not turn then return end
	if not spin.drag then
		spin.vel += (0.6 - spin.vel) * math.min(1, dt * 1.5)
		spin.yaw += spin.vel * dt
		spin.pitch += (0 - spin.pitch) * math.min(1, dt * 1.5)
	end
	-- the model goes where the stage is on the screen, at the distance that fills it
	local vs, ap, as = cam.ViewportSize, stage.AbsolutePosition, stage.AbsoluteSize
	local inset = GuiService:GetGuiInset()
	local mid = ap + as / 2 + inset
	local t = math.tan(math.rad(FOV / 2))
	local d = turn.r * turn.zoom * 0.92 / (t * math.max(60, math.min(as.X, as.Y)) / vs.Y)
	local x, y = (mid.X / vs.X * 2 - 1) * t * vs.X / vs.Y, (1 - mid.Y / vs.Y * 2) * t
	local at = HOME * CFrame.new(x * d, y * d, -d) * CFrame.Angles(0.24 + spin.pitch, 0, 0) * CFrame.Angles(0, spin.yaw, 0)
	for _, l in lamps do
		l.part.CFrame = HOME * CFrame.new(Vector3.new(x * d, y * d, -d) + l.at * math.max(turn.r, 1.5))
		l.light.Range = math.max(turn.r, 1.5) * 4
	end
	local cfs = table.create(#turn.rel)
	for i, r in turn.rel do cfs[i] = at * r end
	workspace:BulkMoveTo(turn.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end)
local function shut()
	sel.Enabled = false
end
local function openMenu()
	pick(myWeapon() or selected or Catalog[1].id)
	sel.Enabled = true
	page.Position = UDim2.fromOffset(0, 14)
	tween(page, 0.22, { Position = UDim2.new() })
end
local function confirm()
	if selected and myWeapon() ~= selected then remote:FireServer("Select", selected) end
	click.PlaybackSpeed = 1.1
	click:Play()
	shut()
end
equip.Activated:Connect(confirm)
close.Activated:Connect(shut)
local function toggleMenu()
	if cutscene() then return end
	if not sel.Enabled then openMenu() elseif myWeapon() then shut() end
end
menuBtn.Activated:Connect(toggleMenu)
sel:GetPropertyChangedSignal("Enabled"):Connect(function()
	if not sel.Enabled then stageOff() end
end)
-- drag the preview to turn it
stage.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then spin.drag = i.Position end
end)
UIS.InputChanged:Connect(function(i)
	if spin.drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - spin.drag
		spin.drag = i.Position
		spin.yaw += d.X * 0.012
		spin.pitch = math.clamp(spin.pitch + d.Y * 0.008, -0.9, 0.9)
		spin.vel = 0
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then spin.drag = nil end
end)
slot.Activated:Connect(toggleWeapon)
UIS.InputBegan:Connect(function(input, gp)
	local k = input.KeyCode
	if sel.Enabled then
		if k == Enum.KeyCode.Right or k == Enum.KeyCode.Left then
			local i = (indexOf[selected] or 1) + (if k == Enum.KeyCode.Right then 1 else -1)
			pick(Catalog[(i - 1) % #Catalog + 1].id)
		elseif k == Enum.KeyCode.Return then
			confirm()
		end
	end
	if gp then return end
	if k == Enum.KeyCode.M then
		toggleMenu()
	elseif k == Enum.KeyCode.One and not sel.Enabled then
		local t = equippedTool()
		if t and t.Name == "JesterDeck" then return end -- the deck uses 1/2/3 to pick cards (click the tile to put it away)
		toggleWeapon()
	end
end)
RunService.Heartbeat:Connect(function(dt)
	refreshSlot()
	local show = not sel.Enabled and not cutscene() -- out of the way of the weapon screen and the cutscene
	hud.Enabled, edges.Enabled = show, show
	local now = workspace:GetServerTimeNow()
	for attr, b in bars do
		local left = b.readyAt - now
		if left <= 0 then -- ready: the key lights up, then the chip goes
			bars[attr] = nil
			local f = b.frame
			b.time.Text, b.fill.Visible = "Ready", false
			b.key.BackgroundColor3, b.key.TextColor3 = b.accent, onColor(b.accent)
			task.delay(0.35, function()
				for _, d in f:GetDescendants() do if d:IsA("TextLabel") then tween(d, 0.2, { TextTransparency = 1, BackgroundTransparency = 1 }) end end
				tween(f, 0.2, { BackgroundTransparency = 1 })
				task.wait(0.22)
				f:Destroy()
			end)
		else
			b.fill.Size = UDim2.new(math.clamp(left / b.total, 0, 1), 0, 0, 3)
			b.time.Text = string.format(left >= 10 and "%.0f s" or "%.1f s", left)
		end
	end
end)
local function themed()
	menuMark.BackgroundColor3 = themeOf(myWeapon()).accent
	refreshEquip()
end
player:GetAttributeChangedSignal("Weapon"):Connect(themed)
themed()
menuKey.Visible = UIS.KeyboardEnabled

if not myWeapon() then openMenu() end -- on joining: pick a weapon first

-- dev hook (Play only): workspace attribute LoadoutTestPick = weapon id picks it like the EQUIP button
workspace:GetAttributeChangedSignal("LoadoutTestPick"):Connect(function()
	local id = workspace:GetAttribute("LoadoutTestPick")
	if type(id) == "string" and byId[id] then
		remote:FireServer("Select", id)
		shut()
	end
end)
