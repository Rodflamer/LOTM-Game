-- ReplicatedStorage.EmberGauntlets.XGCards (2026-11-23): FLAME CARDS - fire that lives in the WORLD, not facing the camera.
-- User: "stop solely making vfx that faces the camera". A card is an invisible thin part carrying a flipbook on both faces
-- (SurfaceGui, unlit, additive-bright), so it has a real direction: turn the camera and you see it from the side. Several
-- crossed cards round a surface read as a volume of fire without any mesh.
-- The art is our own procedural soft flame (Gauntlets/vfx_tex/tsuna/make.py): pale rim, gold body, orange heart.
local RunService = game:GetService("RunService")
local M = {}
M.GOLD, M.BLUE = "rbxassetid://132914292399608", "rbxassetid://111671388304494"
local folder = workspace:FindFirstChild("XGlovesFX") or Instance.new("Folder")
folder.Name = "XGlovesFX"; folder.Parent = workspace
local FR, PX = 16, 256
local pool = {}          -- finished cards are kept and re-used (moves throw a lot of them; making SurfaceGuis is the costly part)
-- o = { w, h, fps, tex, bright, phase, alpha }
function M.new(o)
	o = o or {}
	local c = { w = o.w or 1, h = o.h or 1, fps = o.fps or 18, phase = o.phase or math.random() * FR, alpha = o.alpha or 1, frame = -1 }
	local old = table.remove(pool)
	while old and not old.part.Parent do old = table.remove(pool) end
	local p = old and old.part or Instance.new("Part")
	if old then
		c.part, c.imgs, c.guis = p, old.imgs, old.guis
		for _, g in ipairs(c.guis) do g.Brightness = o.bright or 1.7; g.MaxDistance = o.far or 160; g.Enabled = true end
		for _, i in ipairs(c.imgs) do i.Image = o.tex or M.GOLD; i.ImageTransparency = 1 - c.alpha end
	else
	p.Name = "FlameCard"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Transparency = 1; p.Size = Vector3.new(c.w, c.h, 0.05); p.Parent = folder
	c.part, c.imgs, c.guis = p, {}, {}
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local g = Instance.new("SurfaceGui")
		g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; g.CanvasSize = Vector2.new(128, 128)
		g.LightInfluence = 0; g.Brightness = o.bright or 1.7; g.MaxDistance = o.far or 160; g.Adornee = p; g.Parent = p
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency = 1; i.Size = UDim2.fromScale(1, 1); i.Image = o.tex or M.GOLD
		i.ImageRectSize = Vector2.new(PX, PX); i.ImageTransparency = 1 - c.alpha; i.Parent = g
		table.insert(c.imgs, i); table.insert(c.guis, g)
	end
	end
	-- root = world position of the flame's base, up = where it points, across = the direction its width runs along
	function c:place(root, up, across, kw, kh)
		if self.dead then return end
		local h, w = self.h * (kh or 1), self.w * (kw or 1)
		local x = across - up * across:Dot(up)
		if x.Magnitude < 0.01 then x = up:Cross(Vector3.xAxis); if x.Magnitude < 0.01 then x = up:Cross(Vector3.zAxis) end end
		local sz = p.Size          -- resizing a part is costly: only when it really changed
		if math.abs(sz.X - w) > 0.06 or math.abs(sz.Y - h) > 0.06 then p.Size = Vector3.new(w, h, 0.05) end
		p.CFrame = CFrame.fromMatrix(root + up * (h * 0.46), x.Unit, up)
	end
	function c:step(t)
		if self.dead then return end
		local f = math.floor((t * self.fps + self.phase) % FR)
		if f ~= self.frame then
			self.frame = f
			local off = Vector2.new((f % 4) * PX, math.floor(f / 4) * PX)
			for _, i in ipairs(self.imgs) do i.ImageRectOffset = off end
		end
	end
	function c:fade(a) if not self.dead and a ~= self.lastA then self.lastA = a; for _, i in ipairs(self.imgs) do i.ImageTransparency = 1 - a end end end
	function c:texture(t) if self.dead then return end for _, i in ipairs(self.imgs) do i.Image = t end end
	function c:show(v) if self.dead then return end for _, g in ipairs(self.guis) do g.Enabled = v end end
	function c:destroy()
		if self.dead then return end
		self.dead = true
		if #pool < 140 and p.Parent then
			for _, g in ipairs(self.guis) do g.Enabled = false end
			table.insert(pool, { part = p, imgs = self.imgs, guis = self.guis })
		else p:Destroy() end
	end
	return c
end

-- one-shot: a splash of cards bursting from a point along a direction (hits, muzzle pops). Volume from every side.
-- o = { n, size, spread 0..1 (0 = a spear along dir, 1 = a flat flower), life, tex, bright }
function M.splash(pos, dir, o)
	local n, size, spread, life = o.n or 5, o.size or 1.6, o.spread or 0.6, o.life or 0.2
	local u = dir:Cross(math.abs(dir.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
	local v = dir:Cross(u)
	local cards, roll = {}, math.random() * math.pi * 2
	for i = 1, n do
		local a = roll + i / n * math.pi * 2
		local rad = u * math.cos(a) + v * math.sin(a)
		local tan = v * math.cos(a) - u * math.sin(a)
		local k = 0.8 + math.random() * 0.4
		local c = M.new({ w = size * 0.62 * k, h = size * k, fps = 30, tex = o.tex, bright = o.bright or 2 })
		-- alternate: fins (edge toward the axis) and petals (flat to the axis) so no view is edge-on to all of them
		cards[i] = { c = c, up = (dir * (1 - spread) + rad * (0.25 + spread)).Unit, across = (i % 2 == 0) and tan or (tan * 0.6 + dir - rad * 0.3), rad = rad }
	end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local x = (os.clock() - t0) / life
		if x >= 1 then conn:Disconnect(); for _, k in ipairs(cards) do k.c:destroy() end return end
		local g = 1 - (1 - math.min(1, x / 0.4)) ^ 3
		for _, k in ipairs(cards) do
			k.c:step(os.clock()); k.c:place(pos + k.up * size * 0.12 * g, k.up, k.across, (0.35 + 0.65 * g) * (1 - 0.5 * x), 0.3 + 0.7 * g)
			k.c:fade(math.clamp(1.25 * (1 - x), 0, 1))
		end
	end)
end
return M
