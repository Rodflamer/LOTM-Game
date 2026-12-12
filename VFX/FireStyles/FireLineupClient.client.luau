-- StarterPlayerScripts.FireLineupClient (2026-11-21, X-Gloves overhaul Phase 3)
-- The 10 fire styles on workspace.FireStyleLineup: each posed dummy wears the Awakened gloves; this draws its style's
-- hand fire (looping) and fires a short demo burst every few seconds, only while you are near the lineup.
-- House rules: one clean read per style, no Trail instances, no black smoke lines, LightInfluence 0 on glows.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local root = workspace:WaitForChild("FireStyleLineup")
local stationsF = root:WaitForChild("Stations")
local Fire3D = require(RS:WaitForChild("EmberGauntlets"):WaitForChild("Fire3D"))
local HandFlames = RS.EmberGauntlets:WaitForChild("VFX"):WaitForChild("HandFlames")
local ASSETS = RS:WaitForChild("FireStyleAssets", 30)

local V = Vector3.new
local fx = workspace:FindFirstChild("FireLineupFX") or Instance.new("Folder"); fx.Name = "FireLineupFX"; fx.Parent = workspace
local T = {
	pewflame = "rbxassetid://136255468090954", pewburst = "rbxassetid://120848560427846", crescent = "rbxassetid://106318558216273",
	streak = "rbxassetid://82895092147127", firestrip = "rbxassetid://100316640081425", glow = "rbxassetid://118734239312179",
	toonflame = "rbxassetid://106204489320819", toonburst = "rbxassetid://131958228124492", ring = "rbxassetid://112886548269748",
	speck = "rbxassetid://70767769219559",
}
local WHITE, CORE, GOLD, ORANGE = Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 250, 230), Color3.fromRGB(255, 200, 85), Color3.fromRGB(255, 140, 40)

-- ------------------------------------------------------------------ helpers
local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(a, b) return b and ColorSequence.new(a, b) or ColorSequence.new(a) end
local function carrier(cf, size)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Transparency = 1; p.Size = size or Vector3.one * 0.2; p.CFrame = cf; p.Parent = fx
	return p
end
local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence = 0; e.LightEmission = 1; e.Rate = 0
	for k, v in pairs(props) do e[k] = v end
	e.Parent = parent
	return e
end
local function attach(part, cf) local a = Instance.new("Attachment"); a.CFrame = cf or CFrame.new(); a.Parent = part; return a end
local function animate(dur, fn, done)
	local t0 = os.clock(); local c
	c = RunService.RenderStepped:Connect(function()
		local x = math.min(1, (os.clock() - t0) / dur)
		local ok = pcall(fn, x)
		if x >= 1 or not ok then c:Disconnect(); if done then pcall(done) end end
	end)
	return c
end
-- lineup v2: a light is mostly FAKE LIGHT - a glow card on the floor under it - plus a dim PointLight (they painted bands)
local function light(parent, color, range, bright)
	local l = Instance.new("PointLight"); l.Color = color; l.Range = range * 0.7; l.Brightness = bright * 0.45; l.Shadows = false; l.Parent = parent
	task.defer(function()
		local p = parent:IsA("Attachment") and parent.WorldPosition or (parent:IsA("BasePart") and parent.Position)
		if not p then return end
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { fx }
		local hit = workspace:Raycast(p, V(0, -12, 0), rp)
		if not hit then return end
		local h = Instance.new("Part"); h.Anchored = true; h.CanCollide = false; h.CanQuery = false; h.CanTouch = false; h.Transparency = 1
		h.Size = Vector3.one * 0.2; h.CFrame = CFrame.fromMatrix(hit.Position + V(0, 0.05, 0), Vector3.xAxis, Vector3.yAxis); h.Parent = fx
		local e = Instance.new("ParticleEmitter"); e.Texture = "rbxassetid://118734239312179"; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.EmissionDirection = Enum.NormalId.Top; e.Speed = NumberRange.new(0.01); e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 1.2; e.ZOffset = -0.5
		e.Rate = 4; e.Lifetime = NumberRange.new(0.7, 0.9); e.Color = ColorSequence.new(color)
		local r = math.min(range * 0.35, 4)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, r * 0.9), NumberSequenceKeypoint.new(1, r) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(0.7, 0.65), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = h
		l.AncestryChanged:Connect(function(_, par) if not par then h:Destroy() end end)
		parent.AncestryChanged:Connect(function(_, par) if not par then h:Destroy() end end)
	end)
	return l
end
-- a one-shot flat ring lying in the plane whose normal is n
local function ringFlash(pos, n, r, color, life)
	local rt = n:Cross(Vector3.zAxis); if rt.Magnitude < 0.1 then rt = n:Cross(Vector3.xAxis) end
	local h = carrier(CFrame.fromMatrix(pos, rt.Unit, n.Unit))
	local e = emitter(attach(h), { Texture = T.ring, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Lifetime = NumberRange.new(life or 0.35), Brightness = 3, Color = CS(color),
		Size = NS({ 0, r * 0.2, 0.4, r * 0.85, 1, r }), Transparency = NS({ 0, 0, 0.6, 0.4, 1, 1 }) })
	e:Emit(1)
	task.delay((life or 0.35) + 0.2, function() h:Destroy() end)
end
local function glowFlash(pos, size, color, life)
	local h = carrier(CFrame.new(pos))
	local e = emitter(attach(h), { Texture = T.glow, Lifetime = NumberRange.new(life or 0.18), Brightness = 4, Color = CS(color),
		Size = NS({ 0, size * 0.6, 1, size }), Transparency = NS({ 0, 0, 1, 1 }) })
	e:Emit(1)
	task.delay((life or 0.18) + 0.2, function() h:Destroy() end)
end

-- ------------------------------------------------------------------ station data
local function stationInfo(st)
	local d = st:WaitForChild("Dummy")
	local gl = d:WaitForChild("Gloves")
	local S = { st = st, d = d, i = st:GetAttribute("Index"), palm = {}, arm = {}, gloveParts = { L = {}, R = {} } }
	for _, side in ipairs({ "L", "R" }) do
		S.palm[side] = gl:WaitForChild("Glove_" .. side)
		S.arm[side] = d:WaitForChild((side == "L" and "Left" or "Right") .. "LowerArm")
	end
	for _, p in ipairs(gl:GetChildren()) do
		if p:IsA("BasePart") then
			local side = (p.Name:find("_L") or p.Name:find("Glove_L")) and "L" or "R"
			if p.Name:find("_R") then side = "R" end
			table.insert(S.gloveParts[side], p)
		end
	end
	S.look = d.HumanoidRootPart.CFrame.LookVector
	S.right = d.HumanoidRootPart.CFrame.RightVector
	S.floorY = st.Pedestal.Position.Y + st.Pedestal.Size.Y / 2
	S.front = st.Pedestal.Position + V(0, st.Pedestal.Size.Y / 2, 0) + S.look * 1.6
	function S.fist(side) return S.palm[side].Position end
	function S.front(side) return S.palm[side].Position + S.look * 0.5 + V(0, 0.12, 0) end   -- outside the glove (v2)
	return S
end

-- ------------------------------------------------------------------ the 10 styles: start(S) -> stop(), demo(S)
local STYLES = {}

-- 1 PEW GOLD: the v3 HandFlames (bright additive flipbook fire, gold crescents)
STYLES[1] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side) + V(0, 0.2, 0)))
			local a = HandFlames:Clone(); a.Parent = c
			for _, e in ipairs(a:GetChildren()) do
				if e:IsA("ParticleEmitter") and e.Name ~= "Burst" then e.Enabled = true end
				if e:IsA("PointLight") then e.Enabled = true end
			end
			table.insert(made, c)
		end
		return function() for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 1.2
		local h = carrier(CFrame.new(p))
		local a = attach(h)
		local b = emitter(a, { Texture = T.pewburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.4, 0.55), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(180, 180), Brightness = 1.8, LightEmission = 0.6,
			Size = NS({ 0, 1.3, 1, 1.9 }), Rotation = NumberRange.new(-25, 25), Drag = 6 })
		local cr = emitter(a, { Texture = T.crescent, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90),
			Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(26, 38), Drag = 9, SpreadAngle = Vector2.new(180, 180), Brightness = 3,
			Color = CS(GOLD), Size = NS({ 0, 0.9, 1, 1.4 }), Transparency = NS({ 0, 0, 0.6, 0.2, 1, 1 }) })
		b:Emit(6); cr:Emit(9)
		glowFlash(p, 3.5, CORE, 0.12)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 2 3D SHELL: the current Fire3D nested shells
STYLES[2] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 1.5, function() return S.fist(side) - V(0, 0.3, 0) end, 1.6)
			table.insert(made, { c, f })
		end
		return function() for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy() end end
	end,
	demo = function(S) Fire3D.burst(S.fist("R") + S.look * 1.4, 1.3, 8, 0.6) end,
}

-- 3 EMBER CRYSTAL: faceted flame crystals (Blender, like the Ice Stomp): a crown round each fist + an eruption demo
local function crystal(kind, height, cf)
	local tpl = ASSETS and ASSETS:FindFirstChild("Crystal") and ASSETS.Crystal:FindFirstChild(kind)
	if not tpl then return nil end
	local p = tpl:Clone()
	local k = height / tpl:GetAttribute("H")
	p.Size = tpl.Size * k
	p.CFrame = cf * CFrame.new(0, p.Size.Y / 2, 0)              -- cf = base of the shard, Y up the shard
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Parent = fx
	return p
end
local KINDS = { "FlameShardA", "FlameShardC", "FlameShardB", "FlameShardD" }
STYLES[3] = {
	start = function(S)
		local parts, conns = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local base = S.fist(side)
			for k = 1, 6 do
				local az = k / 6 * math.pi * 2 + (side == "L" and 0.4 or 0)
				local tilt = math.rad(k % 2 == 0 and 30 or 48)
				local H = (k % 2 == 0) and 1.5 or 1.05
				local cf = CFrame.new(base) * CFrame.Angles(0, az, 0) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, -0.15, 0)
				local p = crystal(KINDS[(k % 4) + 1], H, cf)
				if p then table.insert(parts, { p = p, cf = cf, H = H, ph = k }) end
			end
			local c = carrier(CFrame.new(base))
			light(c, Color3.fromRGB(255, 150, 60), 9, 1.6)
			emitter(attach(c), { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), Rate = 5,
				Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(35, 35), Acceleration = V(0, 3, 0),
				Color = CS(GOLD, ORANGE), Size = NS({ 0, 0.25, 1, 0 }), Brightness = 3, EmissionDirection = Enum.NormalId.Top })
			table.insert(parts, { p = c })
		end
		-- breathing: each crystal swells a little out of phase (a living fire, frozen into crystal)
		local t0 = os.clock()
		table.insert(conns, RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, m in ipairs(parts) do
				if m.cf then
					local s = 1 + 0.07 * math.sin(t * 5 + m.ph * 1.3)
					local tpl = ASSETS.Crystal[m.p:GetAttribute("Kind")]
					m.p.Size = tpl.Size * (m.H * s / tpl:GetAttribute("H"))
					m.p.CFrame = m.cf * CFrame.new(0, m.p.Size.Y / 2, 0)
				end
			end
		end))
		return function() for _, c in ipairs(conns) do c:Disconnect() end; for _, m in ipairs(parts) do m.p:Destroy() end end
	end,
	demo = function(S)
		-- a small Ice-Stomp-style eruption: three clusters grow out along the floor in front, big ones first, then sink back
		local made = {}
		local clusters = { { 2.2, 0, 1.6 }, { 3.6, -1.1, 2.3 }, { 3.9, 1.2, 2.0 } }
		for ci, cl in ipairs(clusters) do
			local root0 = V(S.front.X, S.floorY, S.front.Z) + S.look * (cl[1] - 1.6) + S.right * cl[2]
			local n = 5
			for k = 1, n do
				local az = k / n * math.pi * 2 + ci
				local tilt = math.rad(k == 1 and 4 or (22 + (k % 3) * 9))
				local H = (k == 1 and cl[3] * 1.35 or cl[3] * (0.55 + (k % 3) * 0.15))
				local cf = CFrame.new(root0) * CFrame.Angles(0, az, 0) * CFrame.Angles(tilt, 0, 0)
				local p = crystal(KINDS[(k % 4) + 1], H, cf)
				if p then
					local tpl = ASSETS.Crystal[p:GetAttribute("Kind")]
					local delay = (ci - 1) * 0.07 + (k == 1 and 0 or 0.03)
					local full = tpl.Size * (H / tpl:GetAttribute("H"))
					p.Size = full * 0.05; p.CFrame = cf * CFrame.new(0, p.Size.Y / 2, 0)
					task.delay(delay, function()
						animate(0.12, function(x)
							local e = 1 + 2.7 * (x - 1) ^ 3 + 1.7 * (x - 1) ^ 2          -- Back Out
							p.Size = full * math.max(0.05, e); p.CFrame = cf * CFrame.new(0, p.Size.Y / 2, 0)
						end)
					end)
					table.insert(made, { p = p, cf = cf, full = full })
				end
			end
			task.delay((ci - 1) * 0.07, function() ringFlash(root0 + V(0, 0.08, 0), Vector3.yAxis, 3.2, ORANGE, 0.35) end)
		end
		glowFlash(S.front + V(0, 0.6, 0), 4, CORE, 0.12)
		task.delay(1.5, function()
			animate(0.22, function(x)
				for _, m in ipairs(made) do m.p.Size = m.full * math.max(0.02, 1 - x); m.p.CFrame = m.cf * CFrame.new(0, m.p.Size.Y / 2, 0) end
			end, function() for _, m in ipairs(made) do m.p:Destroy() end end)
		end)
	end,
}

-- 4 TOON CEL: flat cel-shaded fire (hard bands baked in the texture, NOT additive)
STYLES[4] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local a = attach(c)
			emitter(a, { Texture = T.toonflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookFramerate = NumberRange.new(14), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				LightEmission = 0, Brightness = 1.4, Rate = 20, Lifetime = NumberRange.new(0.4, 0.6), Speed = NumberRange.new(1.5, 3),
				EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(12, 12), Rotation = NumberRange.new(-6, 6),
				Size = NS({ 0, 1.3, 0.3, 2.3, 1, 0.9 }), Transparency = NS({ 0, 0, 0.8, 0, 1, 1 }), ZOffset = 0.6 })
			emitter(a, { Texture = T.speck, LightEmission = 0, Brightness = 1.5, Rate = 4, Lifetime = NumberRange.new(0.5, 0.8),
				Speed = NumberRange.new(2.5, 4), SpreadAngle = Vector2.new(30, 30), EmissionDirection = Enum.NormalId.Top, Color = CS(Color3.fromRGB(255, 220, 90)),
				Size = NS({ 0, 0.22, 1, 0 }) })
			table.insert(made, c)
		end
		return function() for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 1.5
		local h = carrier(CFrame.new(p)); local a = attach(h)
		local b = emitter(a, { Texture = T.toonburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			LightEmission = 0, Brightness = 1.5, Lifetime = NumberRange.new(0.5, 0.6), Rotation = NumberRange.new(-180, 180), Size = NS({ 0, 2.6, 1, 3 }) })
		local b2 = emitter(a, { Texture = T.toonburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			LightEmission = 0, Brightness = 1.5, Lifetime = NumberRange.new(0.4, 0.55), Speed = NumberRange.new(4, 7), SpreadAngle = Vector2.new(180, 180),
			Rotation = NumberRange.new(-180, 180), Size = NS({ 0, 1.2, 1, 1.5 }), Drag = 4 })
		b:Emit(1); b2:Emit(4)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 5 DYING WILL (the Jx9 video): the gloves glow like hot metal, white-hot fists, soft wispy licks peeling up off the arms
STYLES[5] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			for _, gp in ipairs(S.gloveParts[side]) do              -- hot-metal glow: a ForceField skin over each glove part
				local sk = gp:Clone()
				for _, c in ipairs(sk:GetChildren()) do c:Destroy() end
				if sk:IsA("MeshPart") then sk.TextureID = "" end
				sk.Size = gp.Size * 1.03; sk.CFrame = gp.CFrame; sk.Material = Enum.Material.Neon; sk.Color = Color3.fromRGB(255, 120, 35)
				sk.Transparency = 0.5; sk.CanCollide = false; sk.CanQuery = false; sk.CastShadow = false; sk.Anchored = true; sk.Parent = fx
				table.insert(made, sk)
			end
			local fist = carrier(CFrame.new(S.fist(side) + S.look * 0.55))
			emitter(attach(fist), { Texture = T.glow, Rate = 12, Lifetime = NumberRange.new(0.25, 0.35), LockedToPart = true, Brightness = 4, ZOffset = 1.5,
				Color = CS(Color3.fromRGB(255, 248, 225)), Size = NS({ 0, 2.2, 1, 2.6 }), Transparency = NS({ 0, 0.15, 1, 1 }) })
			light(fist, Color3.fromRGB(255, 150, 60), 11, 2.2)
			table.insert(made, fist)
			-- wispy licks over the forearm + glove surface (Box shape needs a Part parent)
			local arm = S.arm[side]
			local box = carrier(arm.CFrame, arm.Size * V(2.1, 1.4, 2.1))
			emitter(box, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookFramerate = NumberRange.new(22), FlipbookStartRandom = true, Shape = Enum.ParticleEmitterShape.Box,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Rate = 48, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(0.5, 1.5), Acceleration = V(0, 7, 0), Drag = 1,
				LightEmission = 0.8, Brightness = 2.4, Color = CS(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 95, 25)), ZOffset = 0.5,
				Size = NS({ 0, 0.5, 0.3, 1.2, 1, 0.3 }), Transparency = NS({ 0, 1, 0.15, 0.2, 0.7, 0.45, 1, 1 }), Rotation = NumberRange.new(-15, 15) })
			emitter(box, { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
				Shape = Enum.ParticleEmitterShape.Box, Rate = 5, Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(1, 2), Acceleration = V(0, 6, 0),
				Brightness = 3, Color = CS(GOLD, ORANGE), Size = NS({ 0, 0.2, 1, 0 }) })
			table.insert(made, box)
		end
		return function() for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 0.8
		glowFlash(p, 6, Color3.fromRGB(255, 252, 240), 0.14)
		ringFlash(p, S.look, 4.5, Color3.fromRGB(255, 170, 70), 0.3)
	end,
}

-- 6 SKY FLAME: pure blue-white flame (Fire3D with a blue palette)
local SKY = { outer = Color3.fromRGB(40, 110, 255), mid = Color3.fromRGB(120, 195, 255), core = Color3.fromRGB(240, 250, 255) }
STYLES[6] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 1.6, function() return S.fist(side) - V(0, 0.3, 0) end, 1.5)
			f:SetPalette(SKY)
			emitter(attach(c), { Texture = T.glow, Rate = 6, Lifetime = NumberRange.new(0.4, 0.6), Brightness = 2, Color = CS(Color3.fromRGB(110, 180, 255)),
				Size = NS({ 0, 2.2, 1, 2.6 }), Transparency = NS({ 0, 0.7, 1, 1 }) })
			table.insert(made, { c, f })
		end
		return function() for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 1.2
		local h = carrier(CFrame.new(p))
		local cr = emitter(attach(h), { Texture = T.crescent, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90),
			Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(26, 38), Drag = 9, SpreadAngle = Vector2.new(180, 180), Brightness = 3,
			Color = CS(Color3.fromRGB(150, 210, 255)), Size = NS({ 0, 0.9, 1, 1.4 }), Transparency = NS({ 0, 0, 0.6, 0.2, 1, 1 }) })
		cr:Emit(10)
		glowFlash(p, 4, Color3.fromRGB(220, 240, 255), 0.14)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 7 INK BRUSH: fire drawn as tapered calligraphy strokes curling up off the fist (orange stroke + white-hot inner stroke)
-- a0/a1 axes: Attachment's X axis = the curve direction; build the CFrame so its X axis points along bowDir
local function strokeX(from, to, bowDir, width, life, color)
	local h = carrier(CFrame.new(from))
	local a0, a1 = attach(h), attach(h)
	local beams = {}
	for k, spec in ipairs({ { width, color, 0 }, { width * 0.26, CORE, 1 } }) do
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 16
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = k == 1 and 2.6 or 2; b.Color = CS(spec[2]); b.ZOffset = spec[3]
		b.Width0 = spec[1]; b.Width1 = 0; b.Parent = h
		table.insert(beams, b)
	end
	local bd = bowDir.Unit
	local up = math.abs(bd.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis
	local function axisCF(p) local z = bd:Cross(up).Unit; local y = z:Cross(bd); return CFrame.fromMatrix(p, bd, y, z) end
	local bow = (to - from).Magnitude * 0.5
	animate(life, function(x)
		local grow = math.min(1, x * 3.2)
		local tip = from + (to - from) * grow
		a0.WorldCFrame = axisCF(from); a1.WorldCFrame = axisCF(tip)
		for _, b in ipairs(beams) do
			b.CurveSize0 = bow * grow; b.CurveSize1 = bow * 0.5 * grow
			local f = math.max(0, (x - 0.45) / 0.55)
			b.Transparency = NS({ 0, f, 0.75, 0.1 + 0.9 * f, 1, 1 })
		end
	end, function() h:Destroy() end)
end
STYLES[7] = {
	start = function(S)
		local alive = true
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			emitter(attach(c), { Texture = T.glow, Rate = 8, Lifetime = NumberRange.new(0.3, 0.4), Brightness = 3, Color = CS(Color3.fromRGB(255, 215, 140)),
				Size = NS({ 0, 1.3, 1, 1.5 }), Transparency = NS({ 0, 0.45, 1, 1 }), LockedToPart = true })
			table.insert(made, c)
			task.spawn(function()
				while alive do
					local f = S.fist(side) + V((math.random() - 0.5) * 0.6, -0.1, (math.random() - 0.5) * 0.6)
					local side3 = S.right * (math.random() - 0.5) * 1.4
					local to = f + V(0, 1.6 + math.random() * 1.0, 0) + side3 * 0.5
					strokeX(f, to, side3 + S.look * (math.random() - 0.5) + V(0.05, 0.02, 0), 0.32 + math.random() * 0.12, 0.5, Color3.fromRGB(255, 140, 35))
					task.wait(0.09 + math.random() * 0.06)
				end
			end)
		end
		return function() alive = false; for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		-- one big crescent brush slash in front of the fist
		local c = S.fist("R") + S.look * 1.8
		strokeX(c - S.right * 2.6 - V(0, 1.2, 0), c + S.right * 2.6 + V(0, 1.6, 0), S.look + V(0, 0.4, 0), 0.85, 0.55, Color3.fromRGB(255, 150, 40))
		glowFlash(c, 3, CORE, 0.12)
	end,
}

-- 8 SKY RINGS: three thin fire rings orbit each fist like a gyroscope (each ring = two curved beams = a circle)
local function ringBeams(parent)
	local a = {}
	for k = 1, 4 do a[k] = attach(parent) end
	local bs = {}
	for k = 1, 2 do
		local b = Instance.new("Beam"); b.Attachment0 = a[k * 2 - 1]; b.Attachment1 = a[k * 2]; b.Segments = 20; b.FaceCamera = true
		b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 1.2; b.TextureSpeed = 2.5
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.5; b.Color = CS(Color3.fromRGB(255, 225, 140), Color3.fromRGB(255, 150, 40))
		b.Width0 = 0.16; b.Width1 = 0.16; b.Parent = parent
		table.insert(bs, b)
	end
	-- set(centre, u, v, r): a circle in the plane (u, v)
	return function(c, u, v, r, w)
		local k = r * 4 / 3
		local P0, P1 = c + u * r, c - u * r
		-- top half bulges toward +v, bottom half toward -v; the curve direction is each attachment's X axis
		local function cfAt(p, dir) local z = dir:Cross(u); if z.Magnitude < 0.01 then z = dir:Cross(Vector3.yAxis) end; z = z.Unit; return CFrame.fromMatrix(p, dir, z:Cross(dir), z) end
		a[1].WorldCFrame = cfAt(P0, v); a[2].WorldCFrame = cfAt(P1, v)
		a[3].WorldCFrame = cfAt(P0, -v); a[4].WorldCFrame = cfAt(P1, -v)
		bs[1].CurveSize0 = k; bs[1].CurveSize1 = -k
		bs[2].CurveSize0 = k; bs[2].CurveSize1 = -k
		if w then for _, b in ipairs(bs) do b.Width0 = w; b.Width1 = w end end
	end, bs
end
STYLES[8] = {
	start = function(S)
		local made, sets = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			emitter(attach(c), { Texture = T.glow, Rate = 7, Lifetime = NumberRange.new(0.3, 0.4), Brightness = 3, Color = CS(Color3.fromRGB(255, 220, 150)),
				Size = NS({ 0, 1.1, 1, 1.3 }), Transparency = NS({ 0, 0.4, 1, 1 }), LockedToPart = true })
			light(c, Color3.fromRGB(255, 170, 70), 9, 1.5)
			table.insert(made, c)
			for k = 1, 3 do table.insert(sets, { set = ringBeams(c), side = side, k = k }) end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, s in ipairs(sets) do
				local c = S.fist(s.side)
				local R = CFrame.Angles(t * (0.9 + s.k * 0.35), t * (1.4 - s.k * 0.3) + s.k * 2.1, t * 0.6 * s.k)
				s.set(c, R.RightVector, R.UpVector, 0.95 + s.k * 0.22)
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local c = S.fist("R") + S.look * 0.6
		local h = carrier(CFrame.new(c))
		local set, bs = ringBeams(h)
		local u = S.right; local v = Vector3.yAxis
		animate(0.45, function(x)
			local e = 1 - (1 - x) ^ 3
			set(c + S.look * (e * 2), u, v, 1.2 + e * 4.5, 0.35 * (1 - x) + 0.05)
			for _, b in ipairs(bs) do b.Transparency = NS({ 0, x, 1, x }) end
		end, function() h:Destroy() end)
		glowFlash(c, 3, CORE, 0.12)
	end,
}

-- 9 THRUSTER: rocket-exhaust jets out of the back of each glove, with shock diamonds
STYLES[9] = {
	start = function(S)
		local made, jets = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			table.insert(made, c)
			local a0, a1 = attach(c), attach(c)
			local outer = Instance.new("Beam"); outer.Attachment0 = a0; outer.Attachment1 = a1; outer.FaceCamera = true; outer.Segments = 6
			outer.Texture = T.firestrip; outer.TextureMode = Enum.TextureMode.Stretch; outer.TextureSpeed = 4; outer.LightEmission = 1; outer.LightInfluence = 0
			outer.Brightness = 3; outer.Color = CS(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 110, 30)); outer.Width0 = 1.0; outer.Width1 = 0.08
			outer.Transparency = NS({ 0, 0.1, 0.7, 0.3, 1, 1 }); outer.Parent = c
			local core = outer:Clone(); core.Texture = ""; core.Color = CS(Color3.fromRGB(235, 245, 255), Color3.fromRGB(140, 200, 255)); core.Width0 = 0.18; core.Width1 = 0
			core.Brightness = 3; core.ZOffset = 1; core.Transparency = NS({ 0, 0.25, 0.6, 0.6, 1, 1 }); core.Parent = c
			local diamonds = {}
			for k = 1, 4 do
				local p = Instance.new("Part"); p.Shape = Enum.PartType.Ball; p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(200, 230, 255)
				p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Parent = fx
				table.insert(diamonds, p); table.insert(made, p)
			end
			emitter(attach(c), { Texture = T.glow, Rate = 10, Lifetime = NumberRange.new(0.2, 0.3), Brightness = 3, LockedToPart = true,
				Color = CS(Color3.fromRGB(200, 225, 255)), Size = NS({ 0, 1.2, 1, 1.4 }), Transparency = NS({ 0, 0.35, 1, 1 }) })
			table.insert(jets, { side = side, a0 = a0, a1 = a1, d = diamonds, boost = 0 })
		end
		local t0 = os.clock()
		local function jdir(side) return (V(0, -1, 0) + S.right * (side == "R" and 0.55 or -0.55) - S.look * 0.25).Unit end   -- down + out of the wrist
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, j in ipairs(jets) do
				local dir = jdir(j.side)
				local L = (2.1 + 0.15 * math.sin(t * 47 + (j.side == "L" and 1 or 0))) * (1 + j.boost)
				local p = S.fist(j.side) + dir * 0.45
				j.a0.WorldPosition = p; j.a1.WorldPosition = p + dir * L
				for k, d in ipairs(j.d) do
					local f = 0.22 + (k - 1) * 0.2
					local s = (0.26 - k * 0.035) * (0.85 + 0.25 * math.sin(t * 60 + k * 2)) * (1 + j.boost * 0.6)
					d.Size = V(s, s, s * 1.8); d.CFrame = CFrame.lookAt(p + dir * L * f, p + dir * (L * f + 1)); d.Transparency = 0.1 + k * 0.12
				end
			end
		end)
		S.thruster = jets
		return function() conn:Disconnect(); S.thruster = nil; for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		if not S.thruster then return end
		for _, j in ipairs(S.thruster) do animate(0.5, function(x) j.boost = 1.4 * math.sin(math.min(1, x * 1.6) * math.pi * 0.5) * (1 - x) end, function() j.boost = 0 end) end
		for _, side in ipairs({ "L", "R" }) do
			local dir = (V(0, -1, 0) + S.right * (side == "R" and 0.55 or -0.55) - S.look * 0.25).Unit
			ringFlash(S.fist(side) + dir * 0.7, dir, 2.2, Color3.fromRGB(190, 225, 255), 0.3)
		end
	end,
}

-- 10 MAGMA: the gloves turn to molten rock (CrackedLava, glowing cracks) and drip lava that splashes on the pedestal
STYLES[10] = {
	start = function(S)
		local saved, made, alive = {}, {}, true
		for _, side in ipairs({ "L", "R" }) do
			for _, gp in ipairs(S.gloveParts[side]) do
				local sa = gp:FindFirstChildOfClass("SurfaceAppearance")
				saved[gp] = { gp.Material, gp.Color, gp:IsA("MeshPart") and gp.TextureID or nil, sa }
				if sa then sa.Parent = nil end
				if gp:IsA("MeshPart") then gp.TextureID = "" end
				gp.Material = Enum.Material.CrackedLava; gp.Color = Color3.fromRGB(255, 120, 40)
			end
			local c = carrier(CFrame.new(S.fist(side)))
			local l = light(c, Color3.fromRGB(255, 110, 30), 10, 1.8)
			emitter(attach(c), { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), Rate = 6,
				Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(1.5, 3), SpreadAngle = Vector2.new(40, 40), Acceleration = V(0, 2, 0),
				EmissionDirection = Enum.NormalId.Top, Color = CS(ORANGE, Color3.fromRGB(255, 80, 20)), Brightness = 3, Size = NS({ 0, 0.18, 1, 0 }) })
			table.insert(made, c)
			-- molten drops: fall, splash on the pedestal
			task.spawn(function()
				while alive do
					task.wait(0.25 + math.random() * 0.35)
					if not alive then break end
					local start = S.fist(side) + V((math.random() - 0.5) * 0.5, -0.45, (math.random() - 0.5) * 0.5)
					local d = Instance.new("Part"); d.Shape = Enum.PartType.Ball; d.Material = Enum.Material.Neon; d.Color = Color3.fromRGB(255, 130, 30)
					d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CastShadow = false; d.Size = Vector3.one * (0.14 + math.random() * 0.1); d.Parent = fx
					local vy, y = 0, start.Y
					local t0 = os.clock()
					local conn
					conn = RunService.RenderStepped:Connect(function(dt)
						vy -= 40 * dt; y += vy * dt
						local s = d.Size.X
						d.Size = V(s, s * (1 + math.min(1.2, -vy * 0.04)), s)               -- stretch as it falls
						d.CFrame = CFrame.new(start.X, y, start.Z)
						if y <= S.floorY + 0.05 or os.clock() - t0 > 2 then
							conn:Disconnect(); d:Destroy()
							ringFlash(V(start.X, S.floorY + 0.06, start.Z), Vector3.yAxis, 0.9, Color3.fromRGB(255, 120, 30), 0.3)
						end
					end)
				end
			end)
		end
		return function()
			alive = false
			for gp, v in pairs(saved) do
				if gp.Parent then gp.Material = v[1]; gp.Color = v[2]; if v[3] then gp.TextureID = v[3] end; if v[4] then v[4].Parent = gp end end
			end
			for _, c in ipairs(made) do c:Destroy() end
		end
	end,
	demo = function(S)
		-- a molten splash flung off the right fist
		local p = S.fist("R") + S.look * 0.6
		for k = 1, 7 do
			local v0 = (S.look * (6 + math.random() * 4) + S.right * (math.random() - 0.5) * 8 + V(0, 6 + math.random() * 4, 0))
			local d = Instance.new("Part"); d.Shape = Enum.PartType.Ball; d.Material = Enum.Material.Neon; d.Color = Color3.fromRGB(255, 140, 35)
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CastShadow = false; d.Size = Vector3.one * 0.25; d.Parent = fx
			local pos, vel = p, v0
			local conn
			conn = RunService.RenderStepped:Connect(function(dt)
				vel = vel + V(0, -40 * dt, 0); pos = pos + vel * dt
				d.CFrame = CFrame.lookAt(pos, pos + vel); d.Size = V(0.22, 0.22, 0.22 + math.min(0.5, vel.Magnitude * 0.03))
				if pos.Y <= 0.75 then conn:Disconnect(); d:Destroy(); ringFlash(V(pos.X, 0.78, pos.Z), Vector3.yAxis, 1.1, Color3.fromRGB(255, 120, 30), 0.35) end
			end)
		end
		glowFlash(p, 3.5, Color3.fromRGB(255, 200, 120), 0.14)
	end,
}

-- ================================================================== STYLES 11-20 (2026-11-21): ten completely different looks
local FIRE_MESHES = RS.EmberGauntlets.Fire3D:WaitForChild("FireMeshes")
local function neon(shape, color, size, parent)
	local p = Instance.new("Part"); p.Shape = shape or Enum.PartType.Block; p.Material = Enum.Material.Neon; p.Color = color; p.Size = size
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = parent or fx
	return p
end
local function beamBetween(parent, a0, a1, w, color, bright, tex)
	local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 1
	b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = bright or 3; b.Color = CS(color); b.Width0 = w; b.Width1 = w
	if tex then b.Texture = tex; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 1; b.TextureSpeed = 2 end
	b.Parent = parent
	return b
end
local function forearm(S, side)              -- elbow + wrist points of a posed dummy arm
	local la = S.arm[side]
	return la.Position + la.CFrame.UpVector * la.Size.Y * 0.5, la.Position - la.CFrame.UpVector * la.Size.Y * 0.5
end

-- 11 FIRE WISPS: little fire spirits looping round each fist, each shedding a short flame tail (particles, no Trail)
STYLES[11] = {
	start = function(S)
		local made, wisps = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			for k = 1, 4 do
				local c = carrier(CFrame.new(S.fist(side)))
				local a = attach(c)
				emitter(a, { Texture = T.glow, Rate = 30, Lifetime = NumberRange.new(0.12), LockedToPart = true, Brightness = 3, ZOffset = 1,
					Color = CS(Color3.fromRGB(255, 225, 160)), Size = NS({ 0, 0.7, 1, 0.6 }), Transparency = NS({ 0, 0.2, 1, 1 }) })
				-- each wisp is a small real 3D flame; moving, it sheds its curls and licks behind it as a tail
				local f3 = Fire3D.new(c, 0.8, nil, 1.1); f3.lightK = 0.2; f3:SetHeight(0.8)
				table.insert(made, { Destroy = function() f3:Destroy() end })
				table.insert(made, c); table.insert(wisps, { c = c, side = side, k = k, ph = math.random() * 6 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, w in ipairs(wisps) do
				local a = t * (3.4 + w.k * 0.4) + w.ph                            -- fast enough to stretch a flame tail
				local r = 1.35 + 0.35 * math.sin(t * 1.7 + w.k)                  -- outside the glove
				local off = V(math.cos(a) * r, 0.6 * math.sin(a * 2 + w.k) + 0.4, math.sin(a) * r)
				w.c.CFrame = CFrame.new(S.fist(w.side) + off)
			end
		end)
		S.wisps = wisps
		return function() conn:Disconnect(); S.wisps = nil; for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local tgt = S.fist("R") + S.look * 6 + V(0, 0.5, 0)
		for k = 1, 4 do
			task.delay(k * 0.06, function()
				local from = S.fist("R")
				local h = carrier(CFrame.new(from))
				emitter(attach(h), { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
					Rate = 80, Lifetime = NumberRange.new(0.2), LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.5, 1, 0.05 }) })
				local side = S.right * ((k % 2 == 0) and 1 or -1) * 1.5
				animate(0.3, function(x)
					local p = from:Lerp(tgt, x) + side * math.sin(x * math.pi) + V(0, math.sin(x * math.pi) * 0.8, 0)
					h.CFrame = CFrame.new(p)
				end, function() glowFlash(tgt, 2.4, CORE, 0.12); task.delay(0.3, function() h:Destroy() end) end)
			end)
		end
	end,
}

-- 12 PHOENIX FEATHERS: long flame feathers fan back off each forearm like a wing and beat slowly
STYLES[12] = {
	start = function(S)
		local made, feathers = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			for k = 1, 5 do
				local a0, a1 = attach(h), attach(h)
				local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 12
				b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Stretch; b.TextureSpeed = 1.5
				b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.4
				b.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 220)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 80)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 30)) })
				b.Transparency = NS({ 0, 0.2, 0.7, 0.15, 1, 1 })
				b.Width0 = 0.18; b.Width1 = 0.55; b.Parent = h
				table.insert(feathers, { a0 = a0, a1 = a1, b = b, side = side, k = k })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, f in ipairs(feathers) do
				local elbow, wrist = forearm(S, f.side)
				local base = wrist:Lerp(elbow, (f.k - 1) / 5)
				local out = (f.side == "R" and S.right or -S.right)
				local beat = 0.25 * math.sin(t * 2.4)
				local ang = (f.k - 3) * 0.32
				local dir = (out * (0.85 + beat) + V(0, 0.75 + ang, 0) - S.look * 0.15).Unit   -- out and up, clear of the glove
				local L = 2.7 - math.abs(f.k - 3) * 0.3 + (S.flare or 0)
				f.a0.WorldCFrame = CFrame.lookAt(base, base + V(0, 1, 0)); f.a1.WorldCFrame = CFrame.lookAt(base + dir * L, base + dir * L + V(0, 1, 0))
				f.b.CurveSize0 = L * 0.25; f.b.CurveSize1 = -L * 0.15
				f.b.Width1 = 0.75 + (S.flare or 0) * 0.3
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		animate(0.6, function(x) S.flare = 1.4 * math.sin(x * math.pi) end, function() S.flare = 0 end)
		local p = S.fist("R")
		local h = carrier(CFrame.new(p))
		local e = emitter(attach(h), { Texture = T.crescent, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90),
			Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(10, 18), Drag = 3, SpreadAngle = Vector2.new(70, 70), Acceleration = V(0, 4, 0),
			EmissionDirection = Enum.NormalId.Top, Color = CS(Color3.fromRGB(255, 210, 110), ORANGE), Brightness = 3, Size = NS({ 0, 0.8, 1, 0.4 }),
			Transparency = NS({ 0, 0, 0.7, 0.3, 1, 1 }) })
		e:Emit(10)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 13 PLASMA ARC: fire-lightning crackling between the knuckles and the forearm (re-shaped every few frames)
local function arcPoints(a, b, n, jitter)
	local pts = { a }
	local d = b - a
	local u = d:Cross(Vector3.yAxis); if u.Magnitude < 0.05 then u = d:Cross(Vector3.xAxis) end; u = u.Unit
	local v = d:Cross(u).Unit
	for i = 1, n - 1 do
		local t = i / n
		table.insert(pts, a + d * t + (u * (math.random() - 0.5) + v * (math.random() - 0.5)) * jitter * math.sin(t * math.pi) * 2)
	end
	table.insert(pts, b)
	return pts
end
STYLES[13] = {
	start = function(S)
		local made, arcs = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			emitter(attach(h), { Texture = T.glow, Rate = 10, Lifetime = NumberRange.new(0.1, 0.16), Brightness = 4, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 210, 150)), Size = NS({ 0, 1.2, 1, 1.5 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			light(h, Color3.fromRGB(255, 170, 90), 8, 1.5)
			for k = 1, 3 do
				local atts = {}
				for i = 1, 6 do atts[i] = attach(h) end
				local bs = {}
				for i = 1, 5 do
					table.insert(bs, beamBetween(h, atts[i], atts[i + 1], 0.1, Color3.fromRGB(255, 248, 225), 4))
					local g = beamBetween(h, atts[i], atts[i + 1], 0.45, Color3.fromRGB(255, 140, 50), 2); g.ZOffset = -0.2
					g.Transparency = NumberSequence.new(0.3)
					table.insert(bs, g)
				end
				table.insert(arcs, { atts = atts, bs = bs, side = side, k = k, next = 0 })
			end
		end
		local conn = RunService.RenderStepped:Connect(function()
			local now = os.clock()
			for _, a in ipairs(arcs) do
				if now > a.next then
					a.next = now + 0.05 + math.random() * 0.06
					local elbow, wrist = forearm(S, a.side)
					local axis = (elbow - wrist).Unit
					local outv = axis:Cross(V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)); if outv.Magnitude < 0.05 then outv = axis:Cross(Vector3.xAxis) end
					outv = outv.Unit
					local from = S.fist(a.side) + outv * 0.8 + axis * -0.2
					local to = wrist:Lerp(elbow, 0.4 + math.random() * 0.7) + outv * (0.8 + math.random() * 0.3)
					local pts = arcPoints(from, to, 5, 0.3)
					for i, att in ipairs(a.atts) do att.WorldPosition = pts[i] end
					local on = math.random() < 0.8
					for _, b in ipairs(a.bs) do b.Enabled = on end
				end
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local from = S.fist("R"); local to = from + S.look * 7
		local h = carrier(CFrame.new(from))
		local atts = {}
		for i = 1, 9 do atts[i] = attach(h) end
		local bs = {}
		for i = 1, 8 do
			table.insert(bs, beamBetween(h, atts[i], atts[i + 1], 0.14, Color3.fromRGB(255, 248, 225), 4))
			local g = beamBetween(h, atts[i], atts[i + 1], 0.6, Color3.fromRGB(255, 140, 50), 2); g.ZOffset = -0.2; table.insert(bs, g)
		end
		local nextT = 0
		animate(0.35, function(x)
			if os.clock() > nextT then
				nextT = os.clock() + 0.04
				local pts = arcPoints(from, to, 8, 0.7)
				for i, a in ipairs(atts) do a.WorldPosition = pts[i] end
			end
			for _, b in ipairs(bs) do b.Transparency = NumberSequence.new(x) end
		end, function() h:Destroy() end)
		glowFlash(to, 3, Color3.fromRGB(255, 230, 190), 0.12)
	end,
}

-- 14 SOLAR CORONA: a small sun held in each fist, with prominence loops arcing off its surface
STYLES[14] = {
	start = function(S)
		local made, loops, suns = {}, {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = S.fist(side) + S.look * 0.6
			local core = neon(Enum.PartType.Ball, Color3.fromRGB(255, 248, 225), Vector3.one * 0.42)   -- v2: small white-hot core, not a yellow blob
			local shell = neon(Enum.PartType.Ball, Color3.fromRGB(255, 110, 15), Vector3.one * 1.15); shell.Material = Enum.Material.ForceField
			core.CFrame = CFrame.new(c); shell.CFrame = CFrame.new(c)
			local h = carrier(CFrame.new(c))
			emitter(attach(h), { Texture = T.glow, Rate = 8, Lifetime = NumberRange.new(0.4, 0.5), Brightness = 2, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 160, 60)), Size = NS({ 0, 2, 1, 2.3 }), Transparency = NS({ 0, 0.75, 1, 1 }) })
			light(h, Color3.fromRGB(255, 170, 70), 9, 0.8)
			table.insert(made, core); table.insert(made, shell); table.insert(made, h)
			table.insert(suns, { core = core, shell = shell, c = c })
			for k = 1, 4 do
				local a0, a1 = attach(h), attach(h)
				local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 14
				b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 0.8; b.TextureSpeed = 1.6
				b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.6; b.Color = CS(Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 140, 40))
				b.Width0 = 0.22; b.Width1 = 0.22; b.Parent = h
				table.insert(loops, { a0 = a0, a1 = a1, b = b, c = c, k = k, ph = math.random() * 6 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, s in ipairs(suns) do
				local p = 1 + 0.05 * math.sin(t * 9)
				s.core.Size = Vector3.one * 0.45 * p; s.shell.Size = Vector3.one * 1.2 * (2 - p)
			end
			for _, l in ipairs(loops) do
				local a = l.ph + t * 0.6 + l.k * 1.6
				local n = V(math.cos(a), math.sin(a * 1.3) * 0.8, math.sin(a)).Unit
				local side = n:Cross(Vector3.yAxis); if side.Magnitude < 0.1 then side = Vector3.xAxis end; side = side.Unit
				local p0 = l.c + (n + side * 0.45).Unit * 0.5; local p1 = l.c + (n - side * 0.45).Unit * 0.5
				local rise = 1.1 + 0.4 * math.sin(t * 2 + l.k)
				local function cf(p) local z = n:Cross(side); return CFrame.fromMatrix(p, n, side, z) end
				l.a0.WorldCFrame = cf(p0); l.a1.WorldCFrame = cf(p1)
				l.b.CurveSize0 = rise; l.b.CurveSize1 = -rise
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		local c = S.fist("R") + S.look * 0.6
		ringFlash(c, S.look, 5, Color3.fromRGB(255, 190, 80), 0.4)
		glowFlash(c, 4.5, Color3.fromRGB(255, 250, 230), 0.15)
		local h = carrier(CFrame.new(c))
		local e = emitter(attach(h), { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
			Lifetime = NumberRange.new(0.3, 0.5), Speed = NumberRange.new(14, 22), Drag = 4, SpreadAngle = Vector2.new(180, 180), Brightness = 3,
			Color = CS(GOLD, ORANGE), Size = NS({ 0, 0.35, 1, 0 }) })
		e:Emit(24)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 15 FIRE LOTUS: flame-tongue petals (Fire3D's FireLick mesh) open round each fist like a flower, two rings, turning slowly
STYLES[15] = {
	start = function(S)
		local made, petals = {}, {}
		local lick = FIRE_MESHES:FindFirstChild("FireLick")
		for _, side in ipairs({ "L", "R" }) do
			for ring = 1, 2 do
				for k = 1, 7 do
					local p = lick:Clone(); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
					p.Material = Enum.Material.Neon
					p.Color = ring == 1 and Color3.fromRGB(255, 150, 40) or Color3.fromRGB(255, 240, 200)
					p.Transparency = ring == 1 and 0.35 or 0.1
					p.Parent = fx
					table.insert(made, p)
					table.insert(petals, { p = p, side = side, ring = ring, k = k, base = lick.Size })
				end
			end
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 160, 60), 8, 1.2); table.insert(made, h)
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, q in ipairs(petals) do
				local c = S.fist(q.side) + V(0, -0.1, 0)
				local az = q.k / 7 * math.pi * 2 + t * (q.ring == 1 and 0.5 or -0.7) + (q.ring - 1) * 0.45
				local open = (q.ring == 1 and 58 or 32) + 8 * math.sin(t * 2.2 + q.k) + (S.bloom or 0) * 40
				local H = (q.ring == 1 and 1.5 or 1.0) * (1 + (S.bloom or 0) * 0.5)
				local k = H / q.base.Y
				q.p.Size = q.base * k
				q.p.CFrame = CFrame.new(c) * CFrame.Angles(0, az, 0) * CFrame.Angles(math.rad(open), 0, 0) * CFrame.new(0, q.p.Size.Y / 2, 0)
				q.p.Transparency = (q.ring == 1 and 0.35 or 0.1) + (S.bloom or 0) * 0.5
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		animate(0.6, function(x) S.bloom = math.sin(x * math.pi) end, function() S.bloom = 0 end)
		glowFlash(S.fist("R"), 3.5, CORE, 0.14)
	end,
}

-- 16 BLACK FLAME: dark (non-additive) flames with a crimson burning edge
STYLES[16] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side) + V(0, 0.65, 0))); local a = attach(c)   -- starts ABOVE the glove (inside it, it vanishes)
			local common = { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookFramerate = NumberRange.new(20), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Rate = 26, Lifetime = NumberRange.new(0.45, 0.65), Speed = NumberRange.new(1.5, 2.8), EmissionDirection = Enum.NormalId.Top,
				SpreadAngle = Vector2.new(10, 10), Rotation = NumberRange.new(-8, 8) }
			local rim = table.clone(common)
			rim.LightEmission = 1; rim.Brightness = 3; rim.Color = CS(Color3.fromRGB(255, 60, 30), Color3.fromRGB(200, 20, 20)); rim.ZOffset = -0.3
			rim.Size = NS({ 0, 1.1, 0.3, 2.1, 1, 0.75 }); rim.Transparency = NS({ 0, 1, 0.1, 0.05, 0.8, 0.3, 1, 1 })
			emitter(a, { Texture = T.glow, Rate = 8, Lifetime = NumberRange.new(0.4, 0.5), LockedToPart = true, Brightness = 3, ZOffset = -1,
				Color = CS(Color3.fromRGB(255, 40, 25)), Size = NS({ 0, 2.8, 1, 3.2 }), Transparency = NS({ 0, 0.4, 1, 1 }) })
			emitter(a, rim)
			local body = table.clone(common)
			body.LightEmission = 0; body.Brightness = 1; body.Color = CS(Color3.fromRGB(14, 8, 12)); body.ZOffset = 0.2
			body.Size = NS({ 0, 1.0, 0.3, 1.9, 1, 0.68 }); body.Transparency = NS({ 0, 1, 0.1, 0, 0.8, 0.15, 1, 1 })
			emitter(a, body)
			emitter(a, { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), Rate = 5,
				Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(35, 35), EmissionDirection = Enum.NormalId.Top,
				Brightness = 3, Color = CS(Color3.fromRGB(255, 60, 40)), Size = NS({ 0, 0.18, 1, 0 }) })
			light(c, Color3.fromRGB(200, 30, 30), 8, 1)
			table.insert(made, c)
		end
		return function() for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 1.5
		local h = carrier(CFrame.new(p)); local a = attach(h)
		local rim = emitter(a, { Texture = T.pewburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.45, 0.55), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180), Drag = 5, Brightness = 3, ZOffset = -0.3,
			Color = CS(Color3.fromRGB(255, 50, 30)), Size = NS({ 0, 1.6, 1, 2.2 }) })
		local body = emitter(a, { Texture = T.pewburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.45, 0.55), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180), Drag = 5, LightEmission = 0, Brightness = 1,
			Color = CS(Color3.fromRGB(14, 8, 12)), Size = NS({ 0, 1.35, 1, 1.9 }) })
		rim:Emit(5); body:Emit(5)
		ringFlash(p, S.look, 3.5, Color3.fromRGB(255, 40, 30), 0.3)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 17 VOXEL FIRE: retro fire built from glowing cubes that rise, spin, shrink and cool white -> gold -> orange -> red
local VOX = { Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 220, 100), Color3.fromRGB(255, 150, 40), Color3.fromRGB(230, 60, 20) }
local function voxCol(x)
	local f = math.clamp(x, 0, 0.999) * 3
	local i = math.floor(f) + 1
	return VOX[i]:Lerp(VOX[i + 1], f - (i - 1))
end
STYLES[17] = {
	start = function(S)
		local alive, made = true, {}
		local cubes = {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 160, 60), 8, 1.2); table.insert(made, h)
			task.spawn(function()
				while alive do
					local p = neon(Enum.PartType.Block, VOX[1], Vector3.one * (0.22 + math.random() * 0.16))
					table.insert(cubes, { p = p, t = 0, life = 0.55 + math.random() * 0.3, pos = S.fist(side) + V((math.random() - 0.5) * 0.7, -0.2, (math.random() - 0.5) * 0.7),
						vel = V((math.random() - 0.5) * 0.8, 2.6 + math.random() * 1.6, (math.random() - 0.5) * 0.8), s0 = p.Size.X, spin = V(math.random(), math.random(), math.random()) * 4 })
					task.wait(0.035)
				end
			end)
		end
		local conn = RunService.RenderStepped:Connect(function(dt)
			for i = #cubes, 1, -1 do
				local c = cubes[i]
				c.t += dt
				local x = c.t / c.life
				if x >= 1 then c.p:Destroy(); table.remove(cubes, i)
				else
					c.pos += c.vel * dt
					local s = c.s0 * (1 - x * 0.85)
					c.p.Size = Vector3.one * s
					c.p.CFrame = CFrame.new(c.pos) * CFrame.Angles(c.spin.X * c.t, c.spin.Y * c.t, c.spin.Z * c.t)
					c.p.Color = voxCol(x)
				end
			end
		end)
		S.voxBurst = function(p, n)
			for k = 1, n do
				local q = neon(Enum.PartType.Block, VOX[1], Vector3.one * (0.3 + math.random() * 0.25))
				local d = (S.look * 1.2 + V(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 2).Unit
				table.insert(cubes, { p = q, t = 0, life = 0.5 + math.random() * 0.3, pos = p, vel = d * (8 + math.random() * 8), s0 = q.Size.X, spin = V(math.random(), math.random(), math.random()) * 8 })
			end
		end
		return function() alive = false; conn:Disconnect(); S.voxBurst = nil; for _, c in ipairs(cubes) do c.p:Destroy() end; for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) if S.voxBurst then S.voxBurst(S.fist("R") + S.look * 0.8, 36); glowFlash(S.fist("R") + S.look, 2.5, CORE, 0.1) end end,
}

-- 18 FLAME VORTEX: a mini fire tornado standing on each fist (three helix strands widening upward + rising flames)
STYLES[18] = {
	start = function(S)
		local made, strands = {}, {}
		local SEG = 22
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			for k = 1, 3 do
				local atts = {}
				for i = 0, SEG do atts[i] = attach(h) end
				local bs = {}
				for i = 0, SEG - 1 do
					local b = beamBetween(h, atts[i], atts[i + 1], 0.2, Color3.fromRGB(255, 200, 90), 2.5)
					b.Segments = 1; b.Color = CS(Color3.fromRGB(255, 235, 170):Lerp(Color3.fromRGB(255, 110, 30), i / SEG))
					b.Width0 = 0.07 + 0.12 * i / SEG; b.Width1 = 0.07 + 0.12 * (i + 1) / SEG
					b.Transparency = NumberSequence.new(i / SEG * 0.7)
					table.insert(bs, b)
				end
				table.insert(strands, { atts = atts, side = side, k = k })
			end
			local box = carrier(CFrame.new(S.fist(side) + V(0, 1.1, 0)), V(0.7, 2, 0.7))
			emitter(box, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookStartRandom = true, Shape = Enum.ParticleEmitterShape.Box, Rate = 18, Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(2, 3.5),
				EmissionDirection = Enum.NormalId.Top, LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.4, 0.4, 0.7, 1, 0.2 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			table.insert(made, box)
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			local grow = 1 + (S.surge or 0)
			for _, s in ipairs(strands) do
				local c = S.fist(s.side)
				for i = 0, SEG do
					local f = i / SEG
					local a = t * 7 + s.k * 2.094 + f * 7
					local r = (0.45 + 0.9 * f) * grow
					s.atts[i].WorldPosition = c + V(math.cos(a) * r, f * 3 * grow, math.sin(a) * r)
				end
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) animate(0.8, function(x) S.surge = math.sin(x * math.pi) * 1.0 end, function() S.surge = 0 end) end,
}

-- 19 FIREFLY SWARM: no flames at all - a swarm of glowing embers circling and blinking round each glove
STYLES[19] = {
	start = function(S)
		local made, flies = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 170, 60), 7, 0.8); table.insert(made, h)
			emitter(attach(h), { Texture = T.glow, Rate = 5, Lifetime = NumberRange.new(0.6, 0.8), Brightness = 1.5, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 180, 80)), Size = NS({ 0, 2.4, 1, 2.6 }), Transparency = NS({ 0, 0.8, 1, 1 }) })
			for k = 1, 22 do
				local p = neon(Enum.PartType.Ball, Color3.fromRGB(255, 200, 90), Vector3.one * (0.07 + math.random() * 0.06))
				table.insert(made, p)
				table.insert(flies, { p = p, side = side, r = 0.7 + math.random() * 1.1, sp = (0.8 + math.random() * 1.6) * (math.random() < 0.5 and -1 or 1),
					tilt = math.random() * math.pi, ph = math.random() * 6, blink = 3 + math.random() * 6, h = (math.random() - 0.3) * 1.4 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, f in ipairs(flies) do
				local a = f.ph + t * f.sp
				local r = f.r * (1 + 0.15 * math.sin(t * 1.3 + f.ph))
				local off = CFrame.Angles(f.tilt, 0, 0):VectorToWorldSpace(V(math.cos(a) * r, 0, math.sin(a) * r)) + V(0, f.h + 0.2 * math.sin(t * 2 + f.ph), 0)
				local pos = S.fist(f.side) + off + S.look * ((S.dart or 0) * 5 * (0.6 + 0.4 * math.sin(f.ph)))
				f.p.CFrame = CFrame.new(pos)
				f.p.Transparency = 0.15 + 0.7 * (0.5 + 0.5 * math.sin(t * f.blink + f.ph)) ^ 4
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) animate(0.9, function(x) S.dart = math.sin(x * math.pi) end, function() S.dart = 0 end) end,
}

-- 20 RUNE CIRCLE: a spinning fire magic circle (two rings + a hexagram of fire lines) under each fist, flames rising off its rim
STYLES[20] = {
	start = function(S)
		local made, circles = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			local outer, ob = ringBeams(h); local inner, ib = ringBeams(h)
			for _, b in ipairs(ob) do b.Width0 = 0.1; b.Width1 = 0.1 end
			for _, b in ipairs(ib) do b.Width0 = 0.07; b.Width1 = 0.07 end
			local tri = {}
			for i = 1, 6 do tri[i] = attach(h) end
			local lines = {}
			for i = 1, 6 do
				local b = beamBetween(h, tri[i], tri[(i + 1) % 6 + 1], 0.06, Color3.fromRGB(255, 210, 120), 3)     -- i -> i+2: a hexagram
				table.insert(lines, b)
			end
			local rimC = S.fist(side) + S.look * 0.9
			local rim = carrier(CFrame.lookAt(rimC, rimC + S.look), V(2.4, 2.4, 0.1))
			emitter(rim, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookStartRandom = true, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Rate = 14, Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(1, 2), EmissionDirection = Enum.NormalId.Top,
				LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.25, 0.4, 0.45, 1, 0.1 }) })
			light(h, Color3.fromRGB(255, 160, 60), 8, 1.2)
			table.insert(made, rim)
			table.insert(circles, { outer = outer, inner = inner, tri = tri, side = side })
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			local s = 1 + (S.flash or 0) * 2
			for _, c in ipairs(circles) do
				local cen = S.fist(c.side) + S.look * 0.9                       -- stood up in front of the fist, facing the viewer
				local e1, e2 = S.right, Vector3.yAxis
				local function inPlane(a) return e1 * math.cos(a) + e2 * math.sin(a), -e1 * math.sin(a) + e2 * math.cos(a) end
				local u1, v1 = inPlane(t * 0.8); c.outer(cen, u1, v1, 1.2 * s)
				local u2, v2 = inPlane(-t * 1.3); c.inner(cen, u2, v2, 0.85 * s)
				for i = 1, 6 do
					local a = t * 0.8 + i / 6 * math.pi * 2
					c.tri[i].WorldPosition = cen + (e1 * math.cos(a) + e2 * math.sin(a)) * 0.85 * s
				end
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		animate(0.7, function(x) S.flash = math.sin(x * math.pi) end, function() S.flash = 0 end)
		glowFlash(S.fist("R") + S.look * 0.9, 3, CORE, 0.12)
	end,
}

-- ================================================================== LINEUP v2 (2026-11-22, user: "rework the fire vfx lineups and use
-- the new vfx lessons to improve all of them and change the styles for something usable")
-- * every style has a palette (core / body / edge) and ONE shared punch demo built on the impact rules: an empty frame,
--   a one-two flash (white pop over a longer body-coloured glow), the SHAPE (high-speed + high-drag fire bits flung out in
--   a ring round the punch line + one flat ring) and the LINGER (a glow card on the floor = fake light). Randomised a little.
-- * every light() is now mostly a glow card on the floor (+ a dim PointLight)
-- * 7 styles that could not be used on the gloves in a real fight were replaced (Ink Brush, Sky Rings, Magma - it
--   retextured the gloves -, Black Flame, Voxel, Firefly Swarm, Rune Circle) by usable ones: Knuckle Flare, Crimson Core,
--   Twin Tone, Afterburner, Spiral Wrap, Spark Storm, Jet Torch.
local PAL = {
	[1] = { CORE, GOLD, ORANGE },
	[2] = { CORE, GOLD, ORANGE },
	[3] = { Color3.fromRGB(255, 240, 200), Color3.fromRGB(255, 170, 60), Color3.fromRGB(230, 80, 20) },
	[4] = { Color3.fromRGB(255, 245, 200), Color3.fromRGB(255, 190, 60), Color3.fromRGB(240, 90, 30) },
	[5] = { CORE, Color3.fromRGB(255, 180, 70), Color3.fromRGB(255, 110, 30) },
	[6] = { Color3.fromRGB(240, 250, 255), Color3.fromRGB(130, 200, 255), Color3.fromRGB(50, 120, 255) },
	[7] = { WHITE, Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 150, 50) },
	[8] = { Color3.fromRGB(255, 225, 180), Color3.fromRGB(255, 90, 40), Color3.fromRGB(190, 20, 20) },
	[9] = { CORE, GOLD, ORANGE },
	[10] = { Color3.fromRGB(210, 235, 255), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 110, 30) },
	[11] = { CORE, GOLD, ORANGE },
	[12] = { CORE, Color3.fromRGB(255, 190, 80), Color3.fromRGB(255, 100, 30) },
	[13] = { Color3.fromRGB(255, 250, 240), Color3.fromRGB(255, 170, 90), Color3.fromRGB(255, 90, 40) },
	[14] = { Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 120, 30) },
	[15] = { CORE, Color3.fromRGB(255, 180, 90), Color3.fromRGB(255, 110, 60) },
	[16] = { Color3.fromRGB(230, 245, 255), Color3.fromRGB(255, 190, 80), Color3.fromRGB(255, 120, 40) },
	[17] = { CORE, GOLD, ORANGE },
	[18] = { CORE, Color3.fromRGB(255, 170, 60), Color3.fromRGB(240, 90, 30) },
	[19] = { CORE, Color3.fromRGB(255, 200, 100), Color3.fromRGB(255, 120, 40) },
	[20] = { CORE, Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 120, 35) },
}
local function fire3dPal(p) return { core = p[1], mid = p[2], outer = p[3] } end

-- a glow card lying on the pedestal (the LINGER beat / fake light)
local function floorCard(S, pos, r, color, life)
	local h = carrier(CFrame.fromMatrix(V(pos.X, S.floorY + 0.06, pos.Z), Vector3.xAxis, Vector3.yAxis))
	local e = emitter(attach(h), { Texture = T.glow, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Lifetime = NumberRange.new(life), Brightness = 1.6, Color = CS(color), ZOffset = -0.5,
		Size = NS({ 0, r * 0.7, 0.2, r, 1, r * 1.1 }), Transparency = NS({ 0, 0.25, 0.4, 0.5, 1, 1 }) })
	e:Emit(1)
	task.delay(life + 0.2, function() h:Destroy() end)
end

-- THE shared punch demo (impact rules), in the style's palette
local function impactDemo(S, pal, k)
	k = k or 1
	local p = S.fist("R") + S.look * 1.3
	task.delay(1 / 30, function()                                  -- anticipation by absence: one empty frame
		glowFlash(p, 2.4 * k, pal[1], 0.06)                         -- one: the white pop
		glowFlash(p, 4.0 * k, pal[2], 0.22)                         -- two: the longer body-coloured glow under it
		local h = carrier(CFrame.new(p))
		local e = emitter(attach(h), { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Front,
			SpreadAngle = Vector2.new(6, 6), Speed = NumberRange.new(26 * k, 50 * k), Drag = 10, Lifetime = NumberRange.new(0.2, 0.42),
			Brightness = 3, Color = CS(pal[1], pal[3]), Size = NS({ 0, 0.22 * k, 0.35, 0.3 * k, 1, 0 }) })
		local u = S.right; local w = S.look:Cross(u).Unit
		local n = math.random(12, 16)
		for i = 1, n do
			local a = i / n * math.pi * 2 + math.random() * 0.35
			local out = (u * math.cos(a) + w * math.sin(a) + S.look * (0.2 + math.random() * 0.3)).Unit
			h.CFrame = CFrame.lookAt(p, p + out)
			e:Emit(1)
		end
		ringFlash(p, S.look, 2.6 * k, pal[2], 0.3)
		floorCard(S, p, 3.2 * k, pal[2], 0.8)
		task.delay(1, function() h:Destroy() end)
	end)
end

-- a persistent flickering glow card under a fist (idle fake light)
local function idleCard(S, side, r, color)
	local p = S.fist(side)
	local h = carrier(CFrame.fromMatrix(V(p.X, S.floorY + 0.05, p.Z), Vector3.xAxis, Vector3.yAxis))
	emitter(attach(h), { Texture = T.glow, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Lifetime = NumberRange.new(0.7, 0.9), Rate = 4, Brightness = 2.2, Color = CS(color), ZOffset = -0.5,
		Size = NS({ 0, r * 0.9, 0.5, r, 1, r * 0.95 }), Transparency = NS({ 0, 1, 0.3, 0.4, 0.7, 0.45, 1, 1 }) })
	return h
end

-- 7 KNUCKLE FLARE: compact white-hot fists with short flare licks - fast-combat fire that never hides the punch
STYLES[7] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 1.1, function() return S.front(side) - V(0, 0.25, 0) end, 1.05)
			f:SetPalette(fire3dPal(PAL[7]))
			emitter(attach(carrier(CFrame.new(S.front(side)))), { Texture = T.glow, Rate = 6, Lifetime = NumberRange.new(0.25, 0.35), Brightness = 3, Color = CS(WHITE),
				Size = NS({ 0, 1.3, 1, 1.6 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			table.insert(made, { c, f, idleCard(S, side, 1.6, PAL[7][2]) })
		end
		return function() for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy(); m[3]:Destroy() end end
	end,
}
-- 8 CRIMSON CORE: deep crimson fire round a gold-white heart - the angry, darker palette (still additive and readable)
STYLES[8] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 1.5, function() return S.fist(side) - V(0, 0.3, 0) end, 1.6)
			f:SetPalette(fire3dPal(PAL[8]))
			table.insert(made, { c, f, idleCard(S, side, 2.2, PAL[8][2]) })
		end
		return function() for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy(); m[3]:Destroy() end end
	end,
}
-- 10 TWIN TONE: orange fire with a pale-BLUE heart - two colours + a touch of the complement (the anime punch)
STYLES[10] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 1.35, function() return S.fist(side) - V(0, 0.3, 0) end, 1.5)
			f:SetPalette({ core = Color3.fromRGB(255, 240, 210), mid = PAL[10][2], outer = PAL[10][3] })
			local a = attach(carrier(CFrame.new(S.front(side))))
			emitter(a, { Texture = T.glow, Rate = 8, Lifetime = NumberRange.new(0.3, 0.45), Brightness = 3, Color = CS(Color3.fromRGB(150, 200, 255)),
				Size = NS({ 0, 1.2, 1, 1.45 }), Transparency = NS({ 0, 0.25, 1, 1 }) })
			emitter(a, { Texture = T.speck, Rate = 10, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(40, 40),
				Acceleration = V(0, 3, 0), Brightness = 3, Color = CS(Color3.fromRGB(200, 230, 255), Color3.fromRGB(90, 160, 255)), Size = NS({ 0, 0.12, 1, 0 }) })
			table.insert(made, { c, f, idleCard(S, side, 2.0, PAL[10][2]) })
		end
		return function() for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy(); m[3]:Destroy() end end
	end,
}
-- shared: three soft cones (glow texture stretched along a beam) from p along dir - a high-pressure jet
local function jetCones(parent)
	local a0 = attach(parent)
	local cones = {}
	for i, spec in ipairs({ { 1.0, 1.0, 0.35, -0.2 }, { 0.72, 0.72, 0.15, 0 }, { 0.42, 0.42, 0, 0.2 } }) do
		local a1 = attach(parent)
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 6
		b.Texture = T.glow; b.TextureMode = Enum.TextureMode.Stretch; b.TextureLength = 1
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2 + i * 0.4; b.ZOffset = spec[4]
		b.Transparency = NS({ 0, spec[3], 0.6, spec[3] + 0.1, 1, 1 }); b.Parent = parent
		table.insert(cones, { b = b, a1 = a1, wk = spec[1], lk = spec[2], ph = math.random() * 6 })
	end
	local o = {}
	function o.color(pal) for i, c in ipairs(cones) do c.b.Color = CS(({ pal[3], pal[2], pal[1] })[i]) end end
	function o.set(pos, dir, L, W, t)
		a0.WorldPosition = pos
		for _, c in ipairs(cones) do
			local fl = 1 + 0.1 * math.sin(t * 43 + c.ph) + 0.05 * math.sin(t * 71 + c.ph * 2)
			c.a1.WorldPosition = pos + dir * L * c.lk * fl
			c.b.Width0 = W * c.wk; c.b.Width1 = W * c.wk * 0.12
		end
	end
	return o
end
-- 16 AFTERBURNER: an exhaust from the back of each glove with three shock diamonds - the flight look
STYLES[16] = {
	start = function(S)
		local made, jets = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local j = jetCones(c); j.color(PAL[16])
			local dia = {}
			for k = 1, 3 do
				local d = Instance.new("Part"); d.Shape = Enum.PartType.Ball; d.Material = Enum.Material.ForceField; d.Color = Color3.fromRGB(255, 225, 160)
				d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false; d.Parent = c
				dia[k] = d
			end
			table.insert(jets, { side = side, j = j, dia = dia })
			table.insert(made, c)
		end
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock()
			for _, x in ipairs(jets) do
				local sgn = x.side == "R" and 1 or -1
				local dir = (S.right * sgn * 0.75 - V(0, 0.65, 0) - S.look * 0.25).Unit
				local p = S.fist(x.side) + dir * 0.7
				x.j.set(p, dir, 4.4, 1.5, t)
				for k, d in ipairs(x.dia) do
					local s = (0.42 - k * 0.08) * (1 + 0.12 * math.sin(t * 30 + k))
					d.Size = V(s, s, s * 1.6); d.CFrame = CFrame.lookAt(p + dir * (0.5 + k * 0.75), p + dir * 2) * CFrame.Angles(0, 0, t * 5)
					d.Transparency = 0.2 + k * 0.15
				end
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
}
-- 17 SPIRAL WRAP: three fire ribbons spiral up the forearm from the knuckles + a small fist flame (the hand-fire wrap)
STYLES[17] = {
	start = function(S)
		local made, wraps = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local f = Fire3D.new(c, 0.8, function() return S.fist(side) - V(0, 0.2, 0) end, 1.2)
			local rib = {}
			for k = 1, 3 do
				local a0, a1 = attach(c), attach(c)
				local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 16
				b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 1.6; b.TextureSpeed = 2.2 + k * 0.3
				b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.4; b.Width0 = 0.4; b.Width1 = 0.16
				b.Transparency = NS({ 0, 0.85, 0.15, 0.2, 0.85, 0.3, 1, 1 }); b.Parent = c
				rib[k] = { a0 = a0, a1 = a1, b = b }
			end
			table.insert(wraps, { side = side, rib = rib })
			table.insert(made, { c, f, idleCard(S, side, 1.8, GOLD) })
		end
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock()
			for _, w in ipairs(wraps) do
				local elbow, wrist = forearm(S, w.side)
				local fist = S.fist(w.side)
				local ax = (elbow - fist).Unit
				local u = ax:Cross(Vector3.yAxis); u = u.Magnitude > 0.1 and u.Unit or Vector3.xAxis
				local v = ax:Cross(u)
				for k, r in ipairs(w.rib) do
					local a = t * 2.2 + k * math.pi * 2 / 3
					local R0, R1 = 0.95, 1.05             -- outside the bracer (it covers the whole forearm)
					r.a0.WorldCFrame = CFrame.fromMatrix(fist + (u * math.cos(a) + v * math.sin(a)) * R0, -u * math.sin(a) + v * math.cos(a), ax)
					local a2 = a + math.pi * 1.3
					r.a1.WorldCFrame = CFrame.fromMatrix(elbow + (u * math.cos(a2) + v * math.sin(a2)) * R1, -u * math.sin(a2) + v * math.cos(a2), ax)
					r.b.CurveSize0 = 0.9; r.b.CurveSize1 = -0.9
				end
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m[2]:Destroy(); m[1]:Destroy(); m[3]:Destroy() end end
	end,
}
-- 19 SPARK STORM: hot sparks streaming up the forearm round a white-hot fist - a light, fast look that reads in motion
STYLES[19] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local elbow, wrist = forearm(S, side)
			local mid = (elbow + S.fist(side)) / 2
			local len = (elbow - S.fist(side)).Magnitude
			local box = carrier(CFrame.lookAt(mid, elbow) * CFrame.Angles(math.pi / 2, 0, 0), V(2.1, len, 2.1))
			emitter(box, { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Rate = 36, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(25, 25),
				Acceleration = V(0, 9, 0), Drag = 1.5, Brightness = 3, Color = CS(PAL[19][1], PAL[19][3]), Size = NS({ 0, 0.1, 0.4, 0.16, 1, 0 }) })
			local c = carrier(CFrame.new(S.front(side)))
			emitter(attach(c), { Texture = T.glow, Rate = 7, Lifetime = NumberRange.new(0.3, 0.4), Brightness = 3, Color = CS(PAL[19][1]),
				Size = NS({ 0, 1.2, 1, 1.45 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			table.insert(made, box); table.insert(made, c); table.insert(made, idleCard(S, side, 1.6, PAL[19][2]))
		end
		return function() for _, m in ipairs(made) do m:Destroy() end end
	end,
}
-- 20 JET TORCH: a high-pressure torch straight down from each palm and the pressure rippling across the floor (hover look)
STYLES[20] = {
	start = function(S)
		local made, jets = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side)))
			local j = jetCones(c); j.color(PAL[20])
			table.insert(jets, { side = side, j = j, next = 0 })
			table.insert(made, c); table.insert(made, idleCard(S, side, 2.4, PAL[20][2]))
		end
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock()
			for _, x in ipairs(jets) do
				local p = S.fist(x.side)
				local L = math.max(0.5, p.Y - S.floorY - 0.1)
				x.j.set(p, V(0, -1, 0), L, 0.95, t)
				if t >= x.next then
					x.next = t + 0.45 + math.random() * 0.15
					ringFlash(V(p.X, S.floorY + 0.08, p.Z), Vector3.yAxis, 1.8 + math.random() * 0.6, PAL[20][2], 0.45)
				end
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
}

-- every style's demo = the shared punch impact in its palette (Ember Crystal keeps its eruption as the signature first)
for i, st in pairs(STYLES) do
	local own = st.demo
	st.demo = function(S)
		if i == 3 and own then pcall(own, S) end
		impactDemo(S, PAL[i] or { CORE, GOLD, ORANGE }, i == 3 and 1.1 or 1)
	end
end

-- ------------------------------------------------------------------ run: on while you are near the lineup
local infos, stops = {}, {}

for _, st in ipairs(stationsF:GetChildren()) do
	local ok, S = pcall(stationInfo, st)
	if ok and S.i and STYLES[S.i] then infos[S.i] = S else warn("FireLineup station", st.Name, S) end
end
-- Roblox has a particle budget: all 10 styles at once starve some emitters (seen 2026-11-21: Toon Cel vanished).
-- So only the stations near you run: walk along the line and each style lights up as you reach it.
local NEAR = 15
local on = {}
local function setStation(i, want)
	if (on[i] or false) == want then return end
	on[i] = want
	if want then
		local ok, stop = pcall(STYLES[i].start, infos[i])
		if ok then stops[i] = stop else warn("FireLineup start", i, stop) end
	elseif stops[i] then pcall(stops[i]); stops[i] = nil end
end
task.spawn(function()
	local n = 0
	while true do
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		n += 1
		for i, S in pairs(infos) do
			local pd = S.st:FindFirstChild("Pedestal"); if not pd then continue end   -- not loaded yet on this client
			local ped = pd.Position
			local near = hrp ~= nil and math.abs(hrp.Position.X - ped.X) < NEAR and math.abs(hrp.Position.Z - ped.Z) < 40
			setStation(i, near)
			-- a demo every 6 s per running station, staggered
			if near and (n + i * 2) % 24 == 0 then local ok, err = pcall(STYLES[i].demo, S); if not ok then warn("FireLineup demo", i, err) end end
		end
		task.wait(0.25)
	end
end)
-- dev hook: workspace attribute FireDemo = "<index>|<anything>" plays that station's demo now
workspace:GetAttributeChangedSignal("FireDemo"):Connect(function()
	local v = workspace:GetAttribute("FireDemo")
	local i = typeof(v) == "string" and tonumber((v:split("|"))[1])
	if i and infos[i] then pcall(STYLES[i].demo, infos[i]) end
end)
