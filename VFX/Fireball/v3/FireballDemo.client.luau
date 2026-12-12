-- FireballDemo v3 (StarterPlayerScripts, 2026-11-22): press Y to throw a test fireball from your right hand toward the
-- mouse - VISUALS ONLY (no damage). Built from ReplicatedStorage.FireballVFX (v3: the approved ERODING fire, see
-- VFX/Fireball/v3). v3 change here: the ball's trail flames are laid ALONG THE PATH between frames (an emitter only
-- spawns where the ball is on each frame, so at low frame rates the comet broke into separate blobs).
-- Charge (0.35 s): flame tongues pulled into the hand, a converging spinning ring, the ball forming and a light
-- ramping up; then the release pop at the hand. Flight: 75 studs/s, slight wobble, max 140 studs.
-- Impact: emitters honour EmitCount/EmitDelay; light pulse; camera kick if close; on a surface a scorch mark
-- (fades after 2 s) and a few Blender rock meshes flung with AssemblyLinearVelocity in the surface's colour.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local VFX = RS:WaitForChild("FireballVFX")
local ROCKS = RS:FindFirstChild("PowerChargeVFX") and RS.PowerChargeVFX:FindFirstChild("Rocks")
local SPEED, RANGE = 75, 140
local CHARGE_TIME = 0.35
local TRAIL_STEP = 0.55              -- studs between trail flames (v3)
local EMBER_TEX = "rbxassetid://70767769219559"
local charging = false

local fxFolder = workspace:FindFirstChild("FireballFX") or Instance.new("Folder")
fxFolder.Name = "FireballFX"; fxFolder.Parent = workspace

local function carrier(cf)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2); p.CFrame = cf; p.Parent = fxFolder
	return p
end

local function fire(att, only)
	for _, e in ipairs(att:GetChildren()) do
		if e:IsA("ParticleEmitter") and (not only or only[e.Name]) then
			local n = (only and only[e.Name] ~= true and only[e.Name]) or e:GetAttribute("EmitCount") or 4
			local d = e:GetAttribute("EmitDelay") or 0
			if d > 0 then task.delay(d, function() if e.Parent then e:Emit(n) end end) else e:Emit(n) end
		end
	end
end

local function scorch(pos, normal)
	local tan = normal:Cross(Vector3.yAxis); if tan.Magnitude < 0.1 then tan = normal:Cross(Vector3.xAxis) end
	tan = tan.Unit
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1
	local s = 5 + math.random() * 1.5
	p.Size = Vector3.new(s, 0.05, s)
	p.CFrame = CFrame.fromMatrix(pos + normal * 0.04, tan, normal) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	local d = Instance.new("Decal"); d.Texture = VFX:GetAttribute("ScorchTexture"); d.Face = Enum.NormalId.Top; d.Parent = p
	p.Parent = fxFolder
	task.delay(2, function()
		TweenService:Create(d, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		task.delay(2.6, function() p:Destroy() end)
	end)
end

local function rocks(pos, normal, surface)
	if not ROCKS then return end
	local list = ROCKS:GetChildren()
	for i = 1, 7 do
		local r = list[math.random(#list)]:Clone()
		for _, c in ipairs(r:GetChildren()) do c:Destroy() end
		local k = 0.32 + math.random() * 0.23
		r.Size = r.Size * k
		r.Anchored = false; r.CanCollide = true; r.CanQuery = false; r.CanTouch = false; r.Massless = false
		if surface and surface:IsA("BasePart") then r.Color = surface.Color; r.Material = surface.Material end
		r.CFrame = CFrame.new(pos + normal * 0.8) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		r.Parent = fxFolder
		local side = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
		side = side.Magnitude > 0.01 and side.Unit or Vector3.xAxis
		r.AssemblyLinearVelocity = normal * (26 + math.random() * 14) + side * (12 + math.random() * 12)
		-- hot rock: a few ember sparks shed for the first half second (no Trail)
		local em = Instance.new("ParticleEmitter"); em.Texture = EMBER_TEX; em.LightInfluence = 0; em.LightEmission = 1; em.Brightness = 3
		em.Rate = 30; em.Lifetime = NumberRange.new(0.2, 0.35); em.Speed = NumberRange.new(0, 1)
		em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0) })
		em.Color = ColorSequence.new(Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 100, 25)); em.Parent = r
		task.delay(0.5, function() em.Enabled = false end)
		r.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 30
		task.delay(1.6 + math.random() * 0.5, function()
			TweenService:Create(r, TweenInfo.new(0.4), { Size = r.Size * 0.05, Transparency = 1 }):Play()
			task.delay(0.45, function() r:Destroy() end)
		end)
	end
end

local function kick(pos, amount)
	local cam = workspace.CurrentCamera
	if (cam.CFrame.Position - pos).Magnitude > 50 then return end
	local k0 = os.clock()
	RunService:BindToRenderStep("FireballKick", Enum.RenderPriority.Camera.Value + 3, function()
		local t = os.clock() - k0
		if t > 0.16 then RunService:UnbindFromRenderStep("FireballKick"); return end
		local s = (1 - t / 0.16) ^ 2 * amount
		cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
	end)
end

local function impact(pos, normal, surface)
	local h = carrier(CFrame.lookAt(pos + normal * 1.0, pos + normal * 2))  -- lifted so the floor doesn't cut the burst
	local a = VFX.Impact:Clone(); a.Parent = h
	fire(a)
	local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 160, 70); l.Range = 24; l.Brightness = 6; l.Shadows = false; l.Parent = h
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		l.Brightness = 6 * math.max(0, 1 - t / 0.4) ^ 2
		if t > 0.4 then conn:Disconnect() end
	end)
	if surface then scorch(pos, normal); rocks(pos, normal, surface) end
	kick(pos, 0.24)
	task.delay(1.8, function() h:Destroy() end)
end

local function launch(target, fromPos)
	local char = player.Character
	local hand = char and char:FindFirstChild("RightHand")
	if not hand then return end
	local from = fromPos or hand.Position
	local dir = (target - from); if dir.Magnitude < 0.1 then return end
	dir = dir.Unit
	-- release pop: a small flash + specks at the hand
	local pop = carrier(CFrame.lookAt(from, from + dir))
	local pa = VFX.Impact:Clone(); pa.Parent = pop
	fire(pa, { Pop = 1, Specks = 6 })
	task.delay(0.8, function() pop:Destroy() end)

	local ball = carrier(CFrame.lookAt(from, from + dir))
	local orb = VFX.Orb:Clone(); orb.Parent = ball
	-- trail: the Flames emitter is driven by hand, one flame every TRAIL_STEP studs along the path
	local trail = orb:FindFirstChild("Flames")
	local trailAt = Instance.new("Attachment"); trailAt.Parent = ball
	if trail then trail.Parent = trailAt; trail.Rate = 0 end
	local lastTrail = from
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { char, fxFolder }
	local dist, t0 = 0, os.clock()
	local side = dir:Cross(Vector3.yAxis); side = side.Magnitude > 0.1 and side.Unit or Vector3.xAxis
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		local step = SPEED * dt
		local pos = ball.Position
		local hit = workspace:Raycast(pos, dir * step, params)
		if hit or dist > RANGE then
			conn:Disconnect()
			impact(hit and hit.Position or pos, hit and hit.Normal or -dir, hit and hit.Instance)
			for _, e in ipairs(orb:GetChildren()) do if e:IsA("ParticleEmitter") then e.Enabled = false end end
			local l = orb:FindFirstChild("Light"); if l then l.Enabled = false end
			task.delay(0.8, function() ball:Destroy() end)
			return
		end
		dist += step
		local t = os.clock() - t0
		local wob = side * math.sin(t * 9) * 0.05 + Vector3.yAxis * math.cos(t * 7) * 0.04
		ball.CFrame = CFrame.lookAt(pos + dir * step + wob, pos + dir * step + wob + dir)
		if trail then
			local now = ball.Position
			local seg = now - lastTrail
			local n = math.floor(seg.Magnitude / TRAIL_STEP)
			for i = 1, n do
				trailAt.WorldPosition = lastTrail + seg * (i / n)
				trail:Emit(1)
			end
			if n > 0 then lastTrail = now end
		end
	end)
end

-- the charge sits a little out from the hand (to the side and forward) so the arm doesn't hide it from behind
local function chargeCF(hand, char)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return hand.CFrame end
	return CFrame.new(hand.Position + root.CFrame.RightVector * 0.9 + root.CFrame.LookVector * 0.7 + Vector3.new(0, 0.4, 0))
end

-- charge at the hand, then launch. getTarget is read at RELEASE so the aim follows the mouse during the charge.
local function throw(getTarget)
	if charging then return end
	local char = player.Character
	local hand = char and char:FindFirstChild("RightHand")
	if not hand then return end
	charging = true
	-- emitters on ATTACHMENTS (on a Part carrier they barely spawned in testing). Tongues are emitted by the script from
	-- random points on a 2.5-stud sphere, each aimed at the hand, so they pull inward.
	local cp = carrier(chargeCF(hand, char))
	local centre = Instance.new("Attachment"); centre.Parent = cp
	local shell = Instance.new("Attachment"); shell.Parent = cp
	for _, e in ipairs(VFX.Charge:GetChildren()) do e:Clone().Parent = (e.Name == "Tongues") and shell or centre end
	local core = centre:FindFirstChild("Core")
	local tongues = shell:FindFirstChild("Tongues")
	local acc, last = 0, os.clock()
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 150, 60); light.Range = 12; light.Brightness = 0; light.Shadows = false; light.Parent = cp
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = math.clamp((os.clock() - t0) / CHARGE_TIME, 0, 1)
		if hand.Parent then cp.CFrame = chargeCF(hand, char) end
		local now = os.clock(); acc += 110 * (now - last); last = now
		while acc >= 1 and tongues do
			acc -= 1
			local d = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			d = d.Magnitude > 0.01 and d.Unit or Vector3.yAxis
			local c = cp.Position
			shell.WorldCFrame = CFrame.lookAt(c + d * 2.5, c)
			tongues:Emit(1)
		end
		if core then core.Size = NumberSequence.new(0.3 + 1.0 * a * a) end
		light.Brightness = 2.5 * a
		if a >= 1 then
			conn:Disconnect()
			for _, e in ipairs(cp:GetDescendants()) do if e:IsA("ParticleEmitter") then e.Enabled = false end end
			light.Enabled = false
			task.delay(0.3, function() cp:Destroy() end)
			charging = false
			launch(getTarget(), cp.Position)
		end
	end)
end

UIS.InputBegan:Connect(function(input, gp)
	do local _c = game:GetService("Players").LocalPlayer.Character; if not (_c and _c:FindFirstChild("Magic")) then return end end -- 2026-11-21: only with the Magic tool equipped
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Y then throw(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).hit(mouse) end) end
end)
-- dev hook: workspace attribute FireballTest = Vector3 target fires one
workspace:GetAttributeChangedSignal("FireballTest"):Connect(function()
	local v = workspace:GetAttribute("FireballTest")
	if typeof(v) == "Vector3" then throw(function() return v end) end
end)
