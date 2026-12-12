-- KaguneIntro: what the equip cutscene looks like. The owner's screen (words, red, bars, camera, shake) and, for everyone near,
-- the black body and the black blood. Times are in KaguneMotion (M.T); RinKaguneClient calls begin / step / finish.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local M = require(script.Parent:WaitForChild("KaguneMotion"))
local T = M.T
local I = {}
local player = Players.LocalPlayer
local BURST, SPRAY, DRIP = "rbxassetid://113305291058394", "rbxassetid://104551807035418", "rbxassetid://71416622786217"
local BLACK = Color3.new(0, 0, 0)
local SND = { heart = { 6202853067, 0, 0.9, 1.1 }, whisper = { 133571705093198, 0, 0.55, 0.9 }, crawl = { 125314511293871, 0, 0.5, 1.25 }, gasp = { 9125572450, 0, 0.6, 0.9 }, thud = { 9113480915, 0, 0.7, 0.9 },
	crack = { 9119559518, 0, 0.8, 0.85 }, crack2 = { 9113542363, 0, 0.8, 0.8 }, squelch = { 9119560180, 0, 0.7, 0.9 }, peel = { 336824054, 3.3, 6, 0.95 }, tear = { 336824054, 1, 8, 1 }, cloth = { 136484153890348, 0, 0.45, 1 }, press = { 136484153890348, 0, 0.5, 0.7 }, knuckle = { 116173053719576, 0.1, 0.9, 0.95 }, knuckle2 = { 121653505829713, 0.1, 0.9, 1 }, wet = { 9113519976, 0, 0.55, 0.82 }, drop = { 9043357191, 0, 0.45, 1 } }
local smooth = M.smooth
local function sound(e, name)
	local b = SND[name]
	local s = Instance.new("Sound")
	s.SoundId, s.TimePosition, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance = "rbxassetid://" .. b[1], b[2], b[3], b[4] * (0.97 + math.random() * 0.06), 110
	s.Parent = e.root
	s:Play()
	table.insert(e.sounds, s)
	return s
end

---------------------------------------------------------------- black blood (everyone)
local drops, marks = {}, {}
-- real blood drips, heard where a drop lands: { id, start of the loud part, its length, volume }. Big drops land lower and louder
local PATTER = { { 9113463910, 0.88, 0.3, 1.5 }, { 9113463758, 0.9, 0.3, 1.5 }, { 9113464198, 0.5, 0.35, 2 }, { 9113464190, 1.08, 0.4, 2.4 } }
local voices, lastDrip = 0, 0
local function patter(part, big)
	local now = os.clock()
	if voices >= 14 or now - lastDrip < 0.028 + math.random() * 0.03 then return end
	lastDrip = now
	voices += 1
	local b = PATTER[math.random(#PATTER)]
	local s = Instance.new("Sound")
	s.SoundId, s.TimePosition, s.Volume = "rbxassetid://" .. b[1], b[2], b[4] * (0.35 + 0.75 * big) * (0.75 + math.random() * 0.4)
	s.PlaybackSpeed, s.RollOffMaxDistance, s.RollOffMinDistance = (1.12 - 0.55 * big) * (0.92 + math.random() * 0.16), 90, 14
	s.Parent = part
	s:Play()
	task.delay(b[3] / s.PlaybackSpeed, function()
		voices -= 1
		s:Destroy()
	end)
end
local folder
local function holder()
	if not (folder and folder.Parent) then
		folder = Instance.new("Folder")
		folder.Name, folder.Parent = "KaguneBlood", workspace
	end
	return folder
end
local function mark(pos, normal, dir, size)
	if #marks > 70 then
		local old = table.remove(marks, 1)
		old.part:Destroy()
	end
	local flat = dir - normal * dir:Dot(normal)
	flat = if flat.Magnitude > 0.1 then flat.Unit else (if math.abs(normal.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis)
	local fast = dir.Magnitude > 0.1 and math.abs(dir.Unit:Dot(normal)) < 0.75
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = Vector3.new(size, 0.02, size)
	p.CFrame = CFrame.fromMatrix(pos + normal * (0.03 + math.random() * 0.02), flat, normal) * CFrame.Angles(0, if fast then 0 else math.random() * 6.28, 0)
	local d = Instance.new("Decal")
	d.Face, d.Texture, d.Color3 = Enum.NormalId.Top, if fast then SPRAY else BURST, BLACK
	d.Parent = p
	p.Parent = holder()
	patter(p, math.clamp((size - 1.2) / 3.2, 0, 1))
	table.insert(marks, { part = p, decal = d, size = size, t = 0, life = 7 + math.random() * 4 })
end
local function drop(pos, vel, w)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size = Enum.Material.SmoothPlastic, BLACK, Vector3.new(w, w, w * 3)
	local s = Instance.new("SpecialMesh")
	s.MeshType, s.Parent = Enum.MeshType.Sphere, p
	p.CFrame = CFrame.lookAlong(pos, vel)
	p.Parent = holder()
	table.insert(drops, { part = p, pos = pos, vel = vel, w = w, t = 0 })
end
local jets = {}
local function jet(e, n)
	local a = e.jetAt
	if not a then
		a = Instance.new("Attachment")
		a.CFrame = CFrame.lookAlong(Vector3.new(0, M.UP, e.torso.Size.Z / 2 - 0.1), Vector3.zAxis) * CFrame.Angles(-math.pi / 2, 0, 0)
		a.Parent = e.torso
		e.jetAt = a
		local p = Instance.new("ParticleEmitter")
		p.Enabled, p.Texture, p.Color, p.LightEmission, p.LightInfluence = false, SPRAY, ColorSequence.new(BLACK), 0, 0
		p.Orientation, p.Lifetime, p.Speed, p.SpreadAngle = Enum.ParticleOrientation.VelocityParallel, NumberRange.new(0.2, 0.42), NumberRange.new(16, 40), Vector2.new(48, 48)
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.3, 1.5), NumberSequenceKeypoint.new(1, 1.9) })
		p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 1) })
		p.Rotation, p.Acceleration, p.Drag, p.Parent = NumberRange.new(-90), Vector3.new(0, -50, 0), 2, a
		e.jet = p
	end
	e.jet:Emit(n)
end
local function bleed(e, n, power)
	local f = e.torso.CFrame
	local o = f * Vector3.new(0, M.UP, e.torso.Size.Z / 2 + 0.1)
	for _ = 1, n do
		local a, c = math.random() * 6.28, 0.25 + math.random() * 1.1
		local d = f:VectorToWorldSpace(Vector3.new(math.cos(a) * c, math.sin(a) * c + 0.45, 1)).Unit
		drop(o + d * 0.2, d * power * (0.35 + math.random() * 0.8) + Vector3.yAxis * math.random() * power * 0.35, 0.07 + math.random() ^ 2 * 0.2)
	end
end
RunService.Heartbeat:Connect(function(dt)
	if #drops == 0 and #marks == 0 then return end
	dt = math.min(dt, 1 / 20)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { holder() }
	for _, p in Players:GetPlayers() do if p.Character then table.insert(skip, p.Character) end end
	params.FilterDescendantsInstances = skip
	for i = #drops, 1, -1 do
		local d = drops[i]
		d.t += dt
		d.vel += Vector3.new(0, -95 * dt, 0)
		local step = d.vel * dt
		local hit = workspace:Raycast(d.pos, step * 1.05, params)
		if hit or d.t > 2.5 then
			if hit then mark(hit.Position, hit.Normal, d.vel, 0.7 + d.w * (9 + math.random() * 9)) end
			d.part:Destroy()
			table.remove(drops, i)
		else
			d.pos += step
			d.part.Size = Vector3.new(d.w, d.w, d.w * math.clamp(d.vel.Magnitude * 0.16, 1.4, 6))
			d.part.CFrame = CFrame.lookAlong(d.pos, d.vel)
		end
	end
	for i = #marks, 1, -1 do
		local k = marks[i]
		k.t += dt
		local g = 1 - (1 - math.clamp(k.t / 0.09, 0, 1)) ^ 3
		k.part.Size = Vector3.new(k.size * g, 0.02, k.size * g)
		k.decal.Transparency = smooth(k.life, k.life + 1.6, k.t)
		if k.t > k.life + 1.6 then
			k.part:Destroy()
			table.remove(marks, i)
		end
	end
end)

---------------------------------------------------------------- the owner's screen
local LINES = { "it has too many legs", "there is something behind my eyes", "they are counting me", "under the skin", "it nests in the spine", "a hundred legs", "still crawling", "don't let it turn around", "get it out", "it's in the bone", "legs legs legs legs", "it wants out", "who is chewing", "it walks when i breathe", "let it out", "i can hear it thinking", "not mine not mine", "it is hungry", "open" }
local FONTS = { Enum.Font.PermanentMarker, Enum.Font.SpecialElite, Enum.Font.Creepster, Enum.Font.IndieFlower }
local function ui(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function screen(e)
	local g = ui("ScreenGui", { Name = "KaguneIntro", IgnoreGuiInset = true, DisplayOrder = 90, ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
	e.gui = g
	e.flash = ui("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, g)
	e.edges = {}
	for _, v in { { UDim2.fromScale(0.34, 1), UDim2.fromScale(0, 0), 0 }, { UDim2.fromScale(0.34, 1), UDim2.fromScale(0.66, 0), 180 }, { UDim2.fromScale(1, 0.42), UDim2.fromScale(0, 0), 90 }, { UDim2.fromScale(1, 0.42), UDim2.fromScale(0, 0.58), 270 } } do
		local f = ui("Frame", { Size = v[1], Position = v[2], BackgroundColor3 = BLACK, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2 }, g)
		ui("UIGradient", { Rotation = v[3], Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 1) }) }, f)
		table.insert(e.edges, f)
	end
	e.bars = {}
	for i = 0, 1 do e.bars[i + 1] = ui("Frame", { Size = UDim2.fromScale(1, 0), Position = UDim2.fromScale(0, i), AnchorPoint = Vector2.new(0, i), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 8 }, g) end
	e.words = ui("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 }, g)
	e.list, e.worms, e.nextWord, e.splats = {}, {}, 0.9, {}
	local lamp = Instance.new("Attachment") -- a soft key light, so the face reads in the dark
	lamp.Position, lamp.Parent = Vector3.new(1.5, 2.5, -4.5), e.root
	e.lamp = lamp
	e.light = ui("PointLight", { Range = 16, Brightness = 0, Color = Color3.fromRGB(255, 236, 224), Shadows = false }, lamp)
	e.cc = ui("ColorCorrectionEffect", { Name = "KaguneIntroCC" }, Lighting)
end
local function word(e, t, text, size, pos, life)
	if #e.list > 34 then return end
	local l = ui("TextLabel", { BackgroundTransparency = 1, Text = text, Font = FONTS[math.random(#FONTS)], TextSize = size, AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(10, 10), Rotation = math.random(-14, 14), TextColor3 = Color3.fromRGB(235, 226, 220), ZIndex = 4 }, e.words)
	table.insert(e.list, { l = l, t = t, life = life, pos = pos, rot = l.Rotation })
end
-- a centipede made of its own name: nine letters as body segments, two legs each
local function worm(e, t, y, dir, size, speed)
	local w = { t = t, y = y, dir = dir, size = size, speed = speed, seg = {} }
	local name = "CENTIPEDE"
	for i = 1, #name do
		local l = ui("TextLabel", { BackgroundTransparency = 1, Text = name:sub(i, i), Font = Enum.Font.PermanentMarker, TextSize = size, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), TextColor3 = Color3.fromRGB(240, 232, 226), ZIndex = 5 }, e.words)
		local legs = {}
		for k = 1, 2 do legs[k] = ui("Frame", { BackgroundColor3 = Color3.fromRGB(240, 232, 226), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, if k == 1 then 1 else 0), Size = UDim2.fromOffset(math.max(2, size * 0.06), size * 0.62), ZIndex = 4 }, e.words) end
		w.seg[i] = { l = l, legs = legs }
	end
	table.insert(e.worms, w)
end
local function wipe(e)
	for _, w in e.list do w.l:Destroy() end
	for _, w in e.worms do for _, s in w.seg do s.l:Destroy() s.legs[1]:Destroy() s.legs[2]:Destroy() end end
	e.list, e.worms = {}, {}
end
local function splatScreen(e, t)
	for i = 1, 11 do
		local big = i <= 3
		local s = if big then 0.5 + math.random() * 0.25 else 0.14 + math.random() * 0.26
		local side = if math.random() < 0.5 then math.random() * 0.3 else 0.7 + math.random() * 0.3
		local l = ui("ImageLabel", { BackgroundTransparency = 1, Image = if i % 3 == 0 then SPRAY else BURST, ImageColor3 = BLACK, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(side, math.random()), Size = UDim2.fromScale(0, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, Rotation = math.random(0, 359), ZIndex = 7 }, e.gui)
		table.insert(e.splats, { l = l, t = t + math.random() * 0.12, s = s * 1.5, y = l.Position.Y.Scale, x = side, drip = 0 })
	end
	for i = 1, 4 do
		local l = ui("ImageLabel", { BackgroundTransparency = 1, Image = DRIP, ImageColor3 = BLACK, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.08 + 0.28 * (i - 1), 0.03), Size = UDim2.fromScale(0, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = 7 }, e.gui)
		table.insert(e.splats, { l = l, t = t + 0.15 + math.random() * 0.2, s = 0.42 + math.random() * 0.2, y = 0.03, x = l.Position.X.Scale, drip = 1 })
	end
end
-- the red: the world is gone, only a red room is left, with the black figure and the black blood in it
local RED = Color3.fromRGB(168, 0, 10)
local function room(e)
	local f = Instance.new("Folder")
	f.Name = "KaguneRed"
	local hum = e.char:FindFirstChildOfClass("Humanoid")
	local floor = -(e.root.Size.Y / 2 + (if hum then hum.HipHeight else 2))
	local function slab(size, cf)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color, p.Size, p.CFrame, p.Parent = Enum.Material.Neon, RED, size, e.base * cf, f
	end
	slab(Vector3.new(52, 0.2, 52), CFrame.new(0, floor - 0.085, 0))
	slab(Vector3.new(52, 0.2, 52), CFrame.new(0, 26, 0))
	for k = 0, 3 do slab(Vector3.new(52, 36, 0.2), CFrame.Angles(0, math.pi / 2 * k, 0) * CFrame.new(0, 9, 25.9)) end
	f.Parent = workspace
	e.room = f
end
local function screenStep(e, t, dt)
	local red = smooth(2.2, 4.5, t) * 0.5
	if t >= T.red then red = 0.9 * (1 - smooth(T.rise + 0.4, T.up - 0.2, t)) end
	e.light.Brightness = 0.42 * smooth(0, 0.6, t) * (1 - smooth(T.red - 0.1, T.red, t)) + 0.4 * smooth(T.rise + 0.5, T.clear, t) * (1 - smooth(M.INTRO - 0.4, M.INTRO, t))
	if t >= T.red and not e.room and t < T.rise then room(e) end
	if e.room then
		local out = smooth(T.rise + 0.35, T.clear + 0.2, t)
		for _, p in e.room:GetChildren() do
			p.Transparency = out
			p.Color = RED:Lerp(Color3.fromRGB(96, 0, 6), 0.5 - 0.5 * math.sin(t * 6.4))
		end
		if out >= 1 then
			e.room:Destroy()
			e.room = nil
		end
	end
	local beat = math.max(0, math.sin(t * 6.4)) ^ 6
	local c = e.cc
	c.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 22, 30), red)
	c.Saturation, c.Contrast, c.Brightness = if e.room then 0 else -0.7 * red, if e.room then 0.05 else 0.15 * red, if t > T.red and t < T.rise then 0.02 - 0.04 * beat else -0.05 * smooth(0.5, 2, t) * (1 - smooth(8, 9, t))
	local dark = smooth(0.3, 2.2, t) * (1 - 0.75 * smooth(T.rise, T.up, t)) * (1 - smooth(M.INTRO - 0.8, M.INTRO - 0.3, t)) * (if e.room then 0.75 else 0.9)
	for _, f in e.edges do f.BackgroundTransparency = 1 - dark * (0.72 + 0.2 * beat) end
	local bar = 0.1 * smooth(0, 0.5, t) * (1 - smooth(M.INTRO - 0.5, M.INTRO - 0.1, t))
	for _, b in e.bars do b.Size = UDim2.fromScale(1, bar) end
	-- words: one, then a few, then a swarm
	local mad = smooth(0.9, 4.6, t)
	if t > e.nextWord and t < T.rip - 0.1 then
		e.nextWord = t + (if t > T.red then 0.16 else 0.62 - 0.55 * mad) * (0.6 + math.random() * 0.8)
		local big = math.random() < 0.12 + 0.1 * mad
		word(e, t, if big then "CENTIPEDE" else LINES[math.random(#LINES)], if big then math.random(54, 110) else math.random(17, 28 + math.floor(26 * mad)), UDim2.fromScale(0.06 + math.random() * 0.88, 0.18 + math.random() * 0.64), (if big then 0.16 else 0.42) + math.random() * (1 - 0.6 * mad))
	end
	e.wormAt = e.wormAt or { { 1.7, 0.24, 1, 46, 0.42 }, { 2.7, 0.8, -1, 64, 0.5 }, { 3.35, 0.5, 1, 96, 0.62 }, { 3.9, 0.3, -1, 54, 0.7 }, { 4.1, 0.66, 1, 70, 0.72 }, { 5, 0.2, -1, 60, 0.6 }, { 5.3, 0.82, 1, 80, 0.7 } }
	while e.wormAt[1] and t > e.wormAt[1][1] do
		local w = table.remove(e.wormAt, 1)
		worm(e, t, w[2], w[3], w[4], w[5])
		if w[4] > 60 then sound(e, "crawl") end
	end
	local ink = if t > T.red then BLACK else Color3.fromRGB(238, 230, 224):Lerp(Color3.fromRGB(255, 60, 54), smooth(2.4, 4.4, t))
	local tick = math.floor(t * 15)
	local fresh = tick ~= e.tick
	e.tick = tick
	local vp = e.gui.AbsoluteSize
	for i = #e.list, 1, -1 do
		local w = e.list[i]
		if t - w.t > w.life then
			w.l:Destroy()
			table.remove(e.list, i)
		else
			w.l.TextColor3 = ink
			if fresh then
				local j = 2 + 7 * mad
				w.l.Position = w.pos + UDim2.fromOffset((math.random() - 0.5) * j, (math.random() - 0.5) * j)
				w.l.Rotation = w.rot + (math.random() - 0.5) * 5 * mad
				w.l.TextTransparency = if math.random() < 0.14 then 0.75 else 0.05
			end
		end
	end
	for i = #e.worms, 1, -1 do
		local w = e.worms[i]
		local u = (t - w.t) * w.speed
		local gone = true
		for k, s in w.seg do
			local x = u * 1.35 - (k - 1) * w.size * 0.82 / vp.X - 0.06 -- head first
			if x < 1.1 then gone = false end
			local function at(q) return Vector2.new((if w.dir > 0 then q else 1 - q) * vp.X, w.y * vp.Y + math.sin(q * 15 + w.t) * vp.Y * 0.05 + math.sin(q * 41) * vp.Y * 0.012) end
			local p, q = at(x), at(x + 0.01)
			local ang = math.deg(math.atan2(q.Y - p.Y, q.X - p.X))
			s.l.Position, s.l.Rotation, s.l.TextColor3 = UDim2.fromOffset(p.X, p.Y), if w.dir > 0 then ang else ang + 180, ink
			local idx = if w.dir > 0 then 10 - k else k -- reads the right way round
			s.l.Text = ("CENTIPEDE"):sub(idx, idx)
			for side, f in s.legs do
				local sg = if side == 1 then -1 else 1
				local sw = math.sin(t * 26 - k * 1.3 + side * 2) * 24
				local up = math.rad(ang + 90)
				f.Position = UDim2.fromOffset(p.X + math.cos(up) * sg * w.size * 0.36, p.Y + math.sin(up) * sg * w.size * 0.36)
				f.Rotation, f.BackgroundColor3 = ang + sw, ink
			end
		end
		if gone then
			for _, s in w.seg do s.l:Destroy() s.legs[1]:Destroy() s.legs[2]:Destroy() end
			table.remove(e.worms, i)
		end
	end
	for _, s in e.splats do
		local a = t - s.t
		if a > 0 then
			local g = 1 - (1 - math.clamp(a / 0.07, 0, 1)) ^ 3
			s.l.Size = if s.drip == 1 then UDim2.fromScale(s.s, s.s * (0.15 + 0.85 * smooth(0, 1.4, a))) else UDim2.fromScale(s.s * g, s.s * g)
			s.l.Position = UDim2.fromScale(s.x, s.y + 0.02 * a * a * (1 - s.drip))
			s.l.ImageTransparency = smooth(T.rise - 0.1, T.rise + 1, t + (s.x - 0.5) * 0.4)
		end
	end
	local since = t - T.rip
	e.flash.BackgroundTransparency = if since > 0 and since < 0.05 then 0 elseif since >= 0.1 and since < 0.13 then 0.15 else 1
end
-- camera: { from, to, position A, position B, look A, look B, fov A, fov B, roll }, in the player's space at the start
local SHOTS = {
	{ 0, 2.35, Vector3.new(2.2, 1.6, -11.5), Vector3.new(1.2, 0.7, -9.2), Vector3.new(0, 0.1, 0), Vector3.new(0, -0.3, 0), 52, 50, 0 },
	{ 2.35, 3.5, Vector3.new(-4.2, -1.4, -7.4), Vector3.new(-3.4, -1.2, -6.4), Vector3.new(0, -0.9, 0), Vector3.new(0, -0.9, 0), 52, 49, 7 },
	{ 3.5, T.red, Vector3.new(1.2, 0.2, -5.8), Vector3.new(0.6, 0, -4.3), Vector3.new(0, -0.6, -0.4), Vector3.new(0, -0.7, -0.4), 52, 44, -6 },
	{ T.red, T.rip, Vector3.new(9.4, -0.6, 2.6), Vector3.new(7.4, -0.5, 1.8), Vector3.new(0, -0.8, 0.4), Vector3.new(0, -0.6, 0.7), 50, 45, 4 },
	{ T.rip, T.rise, Vector3.new(8, 0.6, 12), Vector3.new(10.5, 1.6, 14.5), Vector3.new(0, 1, 0), Vector3.new(0, 1.5, 0), 62, 64, -3 },
	{ T.rise, T.up + 0.15, Vector3.new(3, -1.8, -11), Vector3.new(1.8, -0.8, -12.5), Vector3.new(0, 0.5, 0), Vector3.new(0, 0.8, 0), 56, 54, 0 },
	{ T.up + 0.15, T.out + 0.2, Vector3.new(5.2, -1, -3.4), Vector3.new(4.6, -0.8, -3.6), Vector3.new(0.7, -0.7, 0), Vector3.new(0.6, -0.4, 0), 46, 44, 3 },
	{ T.out + 0.2, T.let, Vector3.new(1.4, 1.1, -7.4), Vector3.new(0.7, 1.3, -5.6), Vector3.new(0, 0.6, 0), Vector3.new(0, 1.15, 0), 46, 42, 0 },
	{ T.let, 14.15, Vector3.new(-2.2, 0.3, -7), Vector3.new(-1.5, 0.5, -6), Vector3.new(0, 0.5, -0.3), Vector3.new(0, 0.6, -0.4), 46, 42, -4 },
	{ 14.15, M.INTRO, Vector3.new(0.2, 1, -5.4), Vector3.new(0, 0.8, -4.6), Vector3.new(0, 1.2, 0), Vector3.new(0, 0.6, 0), 46, 44, 0 },
}
local function cameraStep(e, t, dt)
	local cam = workspace.CurrentCamera
	if t >= M.INTRO - 0.12 then
		if e.camWas then
			cam.CameraType, cam.FieldOfView = e.camWas, 70
			e.camWas = nil
		end
		return
	end
	if not e.camWas then return end
	for _, s in SHOTS do
		if t >= s[1] and t < s[2] then
			local x = (t - s[1]) / (s[2] - s[1])
			x = 1 - (1 - x) ^ 1.6
			local amp = 0.015 + 0.055 * smooth(0.6, T.rip, t)
			if t > T.rip then amp = 0.03 + 0.4 * math.exp(-(t - T.rip) * 4) end
			amp += 0.1 * math.exp(-math.abs(t - T.knees - 0.04) * 14)
			if t > T.rise then amp = 0.012 end
			local n = t * 13
			local off = Vector3.new(math.noise(n, 1.7), math.noise(n, 5.3), math.noise(n, 9.1)) * amp * 2
			local p, l = s[3]:Lerp(s[4], x) + off, s[5]:Lerp(s[6], x) + off * 0.4
			cam.CFrame = e.base * CFrame.lookAt(p, l) * CFrame.Angles(0, 0, math.rad(s[9] * (1 + 0.25 * math.sin(t * 1.7)) + math.noise(n * 0.8, 3) * amp * 22))
			cam.FieldOfView = s[7] + (s[8] - s[7]) * x
			return
		end
	end
end

---------------------------------------------------------------- begin / step / finish
function I.begin(set, m, root, torso, mine)
	local e = { char = set.char, root = root, torso = torso, mine = mine, sounds = {}, done = {} }
	local _, y = root.CFrame:ToOrientation()
	e.base = CFrame.new(root.Position) * CFrame.Angles(0, y, 0)
	if mine then
		screen(e)
		local cam = workspace.CurrentCamera
		if cam.CameraType == Enum.CameraType.Custom then
			e.camWas = cam.CameraType
			cam.CameraType = Enum.CameraType.Scriptable
		end
	end
	-- the mask: in the hand until it is on the face. The worn one (server) stays hidden until then
	local worn, head, hand = m:FindFirstChild("Mask"), set.char:FindFirstChild("Head"), set.char:FindFirstChild("RightHand")
	if worn and head and hand then
		worn.Transparency = 1
		local p = worn:Clone()
		p:ClearAllChildren()
		for _, c in worn:GetChildren() do if c:IsA("SurfaceAppearance") then c:Clone().Parent = p end end
		p.Anchored, p.Transparency = true, 1
		p.Parent = workspace
		local size, at = M.maskOn(head)
		e.held, e.worn = p, worn
		e.maskConn = RunService.PreRender:Connect(function()
			local t = workspace:GetServerTimeNow() - set.at
			local on = t >= T.wear + 0.25
			p.Transparency = if t < T.out - 0.05 or on then 1 else 0
			worn.Transparency = if on then 0 else 1
			if t < T.out - 0.05 or on then return end
			local grow = 0.3 + 0.7 * smooth(T.out, T.out + 0.4, t) -- it unfolds as it leaves the pocket
			p.Size = size * grow
			local inHand = CFrame.new(hand.CFrame * Vector3.new(0, -0.3, -0.35)) * root.CFrame.Rotation * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(18 * (1 - smooth(T.out, T.out + 0.5, t))), math.rad(-14), 0)
			p.CFrame = inHand:Lerp(head.CFrame * at, smooth(T.wear - 0.55, T.wear, t))
		end)
	end
	set.intro = e
	return e
end
local function once(e, name, t, at, f)
	if t >= at and not e.done[name] then
		e.done[name] = true
		if t < at + 0.6 then f() end
	end
end
function I.step(set, t, dt)
	local e = set.intro
	if e.mine then
		once(e, "heart", t, 0.35, function() e.heart = sound(e, "heart") e.heart.Looped = true end)
		once(e, "whisper", t, 1, function() sound(e, "whisper") end)
		once(e, "whisper2", t, 3.2, function() sound(e, "whisper").PlaybackSpeed = 1.2 end)
		once(e, "drop", t, T.red, function() sound(e, "drop") end)
		if e.heart then e.heart.PlaybackSpeed = 1 + 0.7 * smooth(1, 6, t) e.heart.Volume = 0.9 * (1 - smooth(T.rise, 8.8, t)) end
	end
	once(e, "gasp", t, 0.9, function() sound(e, "gasp") end)
	once(e, "knees", t, T.knees, function() sound(e, "thud") end)
	once(e, "black", t, T.red, function()
		local h = Instance.new("Highlight")
		h.FillColor, h.FillTransparency, h.OutlineTransparency, h.DepthMode = BLACK, 0, 1, Enum.HighlightDepthMode.Occluded
		h.Adornee, h.Parent = e.char, e.char
		e.hl = h
		if e.gui then wipe(e) end
	end)
	for i, at in T.stir do
		once(e, "stir" .. i, t, at, function()
			sound(e, if i % 2 == 1 then "crack" else "crack2")
			sound(e, "squelch")
			local tear = sound(e, "tear") -- skin giving way, a little more each time
			tear.TimePosition = 0.6 + 0.6 * i
			task.delay(0.42, function() if tear.Parent then tear:Stop() end end)
			jet(e, 5 + 3 * i)
			bleed(e, 5 + 3 * i, 11 + 3 * i)
		end)
	end
	once(e, "rip", t, T.rip, function()
		local peel = sound(e, "peel")
		task.delay(1.7, function() if peel.Parent then peel:Stop() end end)
		sound(e, "wet") -- a dull, meaty hit; the blood itself is heard where each drop lands (patter)
		sound(e, "crack2")
		jet(e, 46)
		bleed(e, 58, 34)
		task.delay(0.1, bleed, e, 26, 24)
		if e.gui then
			wipe(e)
			splatScreen(e, t)
		end
	end)
	if e.hl then
		e.hl.FillTransparency = smooth(T.rise + 0.5, T.clear + 0.5, t)
	end
	once(e, "pocket", t, T.pocket - 0.1, function() sound(e, "cloth") end)
	once(e, "out", t, T.out + 0.05, function() sound(e, "cloth").PlaybackSpeed = 1.2 end)
	once(e, "wear", t, T.wear - 0.1, function() sound(e, "press") end)
	once(e, "strap", t, T.let - 0.1, function() sound(e, "press").PlaybackSpeed = 0.95 end)
	once(e, "k1", t, T.crack[1], function() sound(e, "knuckle") end)
	once(e, "k2", t, T.crack[2], function() sound(e, "knuckle2") task.delay(0.12, sound, e, "knuckle") end)
	if e.gui then
		screenStep(e, t, dt)
		cameraStep(e, t, dt)
	end
	if t > T.rip and t < T.rise then -- it keeps running down
		e.leak = (e.leak or 0) - dt
		if e.leak <= 0 then
			e.leak = 0.12
			bleed(e, 2, 9)
		end
	end
end
function I.finish(set)
	local e = set.intro
	if not e then return end
	set.intro = nil
	if e.maskConn then e.maskConn:Disconnect() end
	if e.held then e.held:Destroy() end
	if e.worn and e.worn.Parent then e.worn.Transparency = 0 end
	if e.camWas then workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = e.camWas, 70 end
	for _, o in { e.gui or false, e.cc or false, e.hl or false, e.room or false, e.lamp or false } do if o then o:Destroy() end end
	if e.jetAt then task.delay(0.6, e.jetAt.Destroy, e.jetAt) end
	for _, s in e.sounds do task.delay(if s.Looped then 0 else 2, s.Destroy, s) end
end
return I
