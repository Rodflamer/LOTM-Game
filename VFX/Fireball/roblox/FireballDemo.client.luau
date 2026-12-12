-- FireballDemo (StarterPlayerScripts, 2026-11-20): press Y to throw a test fireball from your right hand toward the
-- mouse - VISUALS ONLY, for judging the effect (no damage). Built from ReplicatedStorage.FireballVFX.
-- Flight: 70 studs/s, a slight wobble so the flame reads alive, max 140 studs; on contact the Impact plays with a
-- white-hot pop, a light pulse and a small camera kick (game-feel rules).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local VFX = RS:WaitForChild("FireballVFX")
local SPEED, RANGE = 70, 140

local fxFolder = workspace:FindFirstChild("FireballFX") or Instance.new("Folder")
fxFolder.Name = "FireballFX"; fxFolder.Parent = workspace

local function carrier(cf)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2); p.CFrame = cf; p.Parent = fxFolder
	return p
end

local function impact(pos, normal)
	local h = carrier(CFrame.lookAt(pos, pos + normal))
	local a = VFX.Impact:Clone(); a.Parent = h
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") then e:Emit(e:GetAttribute("EmitCount") or 4) end
	end
	local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 150, 60); l.Range = 22; l.Brightness = 5; l.Shadows = false; l.Parent = h
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		l.Brightness = 5 * math.max(0, 1 - t / 0.45) ^ 2
		if t > 0.45 then conn:Disconnect() end
	end)
	-- camera kick if close
	local cam = workspace.CurrentCamera
	if (cam.CFrame.Position - pos).Magnitude < 45 then
		local k0 = os.clock()
		RunService:BindToRenderStep("FireballKick", Enum.RenderPriority.Camera.Value + 3, function()
			local t = os.clock() - k0
			if t > 0.14 then RunService:UnbindFromRenderStep("FireballKick"); return end
			local s = (1 - t / 0.14) ^ 2 * 0.12
			cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
		end)
	end
	task.delay(1.6, function() h:Destroy() end)
end

local function throw(target)
	local char = player.Character
	local hand = char and char:FindFirstChild("RightHand")
	if not hand then return end
	local from = hand.Position
	local dir = (target - from); if dir.Magnitude < 0.1 then return end
	dir = dir.Unit
	local ball = carrier(CFrame.lookAt(from, from + dir))
	local orb = VFX.Orb:Clone(); orb.Parent = ball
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
			impact(hit and hit.Position or pos, hit and hit.Normal or -dir)
			for _, e in ipairs(orb:GetChildren()) do if e:IsA("ParticleEmitter") then e.Enabled = false end end
			local l = orb:FindFirstChild("Light"); if l then l.Enabled = false end
			task.delay(0.8, function() ball:Destroy() end)
			return
		end
		dist += step
		local t = os.clock() - t0
		local wob = side * math.sin(t * 9) * 0.06 + Vector3.yAxis * math.cos(t * 7) * 0.05     -- alive, not on rails
		ball.CFrame = CFrame.lookAt(pos + dir * step + wob, pos + dir * step + wob + dir)
	end)
end

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Y then throw(mouse.Hit.Position) end
end)
-- dev hook: workspace attribute FireballTest = Vector3 target fires one
workspace:GetAttributeChangedSignal("FireballTest"):Connect(function()
	local v = workspace:GetAttribute("FireballTest")
	if typeof(v) == "Vector3" then throw(v) end
end)
