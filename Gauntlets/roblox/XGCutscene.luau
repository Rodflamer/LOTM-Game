-- ReplicatedStorage.EmberGauntlets.XGCutscene (2026-11-23): the state cutscenes, rebuilt clean in the gloves' flame style.
-- User: "revamp cut scene vfx to be cleaner and fit the style". Each one is: a held BREATH (flames circling in, thin bars, a
-- slow camera) -> one BLAST (a pillar of flame cards + one ring of flame on the floor + the user's own Gale) -> the camera
-- eases back into your own view. No black cut, no white screen, no streaks or stacked rings.
-- Timings are the server's: awaken blast 0.76 s, Ultimate turn 1.5 s (2.3 s in all).
local RunService, Lighting, Players = game:GetService("RunService"), game:GetService("Lighting"), game:GetService("Players")
local Flame = require(script.Parent:WaitForChild("XGFlameFX"))
local player = Players.LocalPlayer
local V, Y = Vector3.new, Vector3.yAxis
return function(ctx)
	local FX, animate, userWind, windLoop, feetOf, charHRP, shake, palmFrame, recs = ctx.FX, ctx.animate, ctx.userWind, ctx.windLoop, ctx.feetOf, ctx.charHRP, ctx.shake, ctx.palmFrame, ctx.recs
	local function headOf(char) return char:FindFirstChild("Head") end
	local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
	local function mine(char) return char == player.Character end
	local function foot(char) return function() return feetOf(char) end end

	-- ------------------------------------------------------------ camera: shots, then ease back to the player's own view
	local busy = false
	local function shot(dur, fn, back)
		local cam = workspace.CurrentCamera
		local char = player.Character
		local hum, hrp = char and char:FindFirstChildOfClass("Humanoid"), char and charHRP(char)
		if busy or not (hum and hrp) then return end
		busy = true
		back = back or 0.4
		local home = CFrame.new(hrp.Position):ToObjectSpace(cam.CFrame)          -- where the normal camera sits, from the body
		cam.CameraType = Enum.CameraType.Scriptable
		local t0, last = os.clock(), nil
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			if t >= dur + back or not (char.Parent and hum.Health > 0) then
				conn:Disconnect(); cam.CameraType = Enum.CameraType.Custom
				if hum.Parent then cam.CameraSubject = hum end
				busy = false
				return
			end
			if t < dur then
				local ok, cf = pcall(fn, t)
				if ok and cf then cam.CFrame = cf; last = cf end
			elseif last then
				local h = CFrame.new(hrp.Position) * home
				if last.LookVector:Dot(h.LookVector) > 0.3 then cam.CFrame = last:Lerp(h, smooth((t - dur) / back))
				else cam.CFrame = h + (hrp.Position + Y * 1.5 - h.Position) * 0.35 * (1 - smooth((t - dur) / back)) end          -- facing the other way: a clean cut behind you, easing out (a swing looked broken)
			end
		end)
	end
	-- thin bars sliding in and out, a soft grade, and a tint of light (never a white screen)
	local function frame(dur, grade)
		local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 50; gui.Name = "XGCut"; gui.ResetOnSpawn = false
		local bars = {}
		for i = 0, 1 do
			local f = Instance.new("Frame"); f.BackgroundColor3 = Color3.new(0, 0, 0); f.BorderSizePixel = 0; f.AnchorPoint = Vector2.new(0, i); f.Position = UDim2.fromScale(0, i); f.Size = UDim2.fromScale(1, 0); f.Parent = gui
			bars[i + 1] = f
		end
		local wash = Instance.new("Frame"); wash.Size = UDim2.fromScale(1, 1); wash.BorderSizePixel = 0; wash.BackgroundTransparency = 1; wash.Parent = gui
		gui.Parent = player:WaitForChild("PlayerGui")
		local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting
		local cam = workspace.CurrentCamera
		local fov0 = cam.FieldOfView
		local total = dur + 0.4
		animate(total, function(x)
			local t = x * total
			local b = 0.085 * smooth(t / 0.25) * (1 - smooth((t - dur) / 0.35))
			for _, f in ipairs(bars) do f.Size = UDim2.fromScale(1, b) end
			grade(t, cc, wash, cam, fov0)
		end, function() gui:Destroy(); cc:Destroy(); cam.FieldOfView = fov0 end)
	end
	local function stage(char, dur)
		local undo = {}
		local function hide(x, prop, v) local o = x[prop]; if o ~= v then x[prop] = v; table.insert(undo, function() if x.Parent then x[prop] = o end end) end end
		for _, g in ipairs(player.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g.Name ~= "XGCut" and g.Name ~= "TouchGui" then hide(g, "Enabled", false) end end
		for _, x in ipairs(workspace:GetDescendants()) do
			if x:IsA("BillboardGui") and not x:IsDescendantOf(ctx.fx) then hide(x, "Enabled", false) end
			if x:IsA("Humanoid") and x.Parent ~= char then
				local m = x.Parent
				local r = m:FindFirstChild("HumanoidRootPart")
				local me = charHRP(char)
				if r and me and (r.Position - me.Position).Magnitude < 45 then
					for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then hide(p, "LocalTransparencyModifier", 1) elseif p:IsA("Decal") then hide(p, "Transparency", 1) end end
					local tn = require(script.Parent.XGGloveFire).tune(m)
					local g = tn.grow; tn.grow = 0; table.insert(undo, function() tn.grow = g end)
					m:SetAttribute("XGFireHush", true); table.insert(undo, function() m:SetAttribute("XGFireHush", nil) end)
				end
			end
		end
		player:SetAttribute("XGCutOn", true)
		task.delay(dur, function() player:SetAttribute("XGCutOn", nil); for _, f in ipairs(undo) do pcall(f) end end)
	end
	-- a soft lamp that follows the camera, so a close-up of the hands can be read in the dark
	local function lamp(dur, color, bright)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = V(0.1, 0.1, 0.1); p.Parent = ctx.fx
		local L = Instance.new("PointLight"); L.Color = color; L.Range = 9; L.Brightness = bright or 0.6; L.Shadows = false; L.Parent = p
		animate(dur, function() p.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(1, 1, 0.5) end, function() p:Destroy() end)
		return L
	end
	-- the fists catch fire one after another (small flames that grow), following the hands
	local function fists(char, dur, h)
		for i, side in ipairs({ "L", "R" }) do
			task.delay((i - 1) * 0.08, function()
				local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand"); if not hand then return end
				local f = Flame.new(hand, 0.2, function() return Flame.fistBase(hand) end, 1.4)
				animate(dur, function(x) f:SetHeight(0.2 + h * x) end, function() f:Destroy() end)
			end)
		end
	end
	local function brow(char, dur, h)
		local head = headOf(char); if not head then return end
		local f = Flame.new(head, 0.1, function() return head.Parent and head.Position + head.CFrame.UpVector * head.Size.Y * 0.3 + head.CFrame.LookVector * head.Size.Z * 0.5 or nil end, 0.9, function() return head.CFrame.UpVector - head.CFrame.LookVector * 0.2 end)
		animate(dur, function(x) f:SetHeight(0.1 + h * x * x) end, function() f:Destroy() end)
	end

	-- ------------------------------------------------------------ equip: the gloves form out of a flame in each palm, fists meet
	function FX.SummonGloves(d)
		local char = d.char; if not char then return end
		local parts = {}
		for _, p in ipairs(char:GetChildren()) do if p:IsA("BasePart") and p:FindFirstChild("XGWeld") then table.insert(parts, p); p.LocalTransparencyModifier = 1 end end
		animate(1.0, function(x)
			local vis = smooth((x - 0.38) / 0.3)
			for _, p in ipairs(parts) do if p.Parent then p.LocalTransparencyModifier = 1 - vis end end
		end, function() for _, p in ipairs(parts) do if p.Parent then p.LocalTransparencyModifier = 0 end end end)
		for _, side in ipairs({ "L", "R" }) do
			task.delay(0.2, function()
				local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand"); if not hand then return end
				local f = Flame.new(hand, 0.2, function() local p = palmFrame(char, side); return p and p - V(0, 0.3, 0) end, 1.3)
				animate(0.56, function(x) f:SetHeight(0.2 + 2.1 * math.sin(math.min(1, x * 1.15) * math.pi * 0.62)) end, function() f:Destroy() end)
			end)
		end
		task.delay(0.78, function()
			local l, r = palmFrame(char, "L"), palmFrame(char, "R")
			if l and r then Flame.burst((l + r) / 2, 0.85, 7, 0.2); userWind("Pulse", (l + r) / 2, charHRP(char) and charHRP(char).CFrame.LookVector or Y, 0.25, 0.3) end
		end)
	end

	-- ------------------------------------------------------------ shared by the two big cutscenes
	local GF = require(script.Parent:WaitForChild("XGGloveFire"))
	local function handOf(char, side) return char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand") end
	-- a point that follows a moving part without shaking
	local function steady(get)
		local p
		return function() local w = get(); if not w then return p end; p = p and p:Lerp(w, 0.22) or w; return p end
	end
	local function gloveCam(char, side)          -- the middle of a glove, seen from in front of the body
		local h = handOf(char, side)
		return steady(function() return h and h.Parent and h.Position or nil end)
	end
	local function part(size, color, mat, shape, parent)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Size = size; p.Color = color; p.Material = mat; if shape then p.Shape = shape end; p.Parent = parent
		return p
	end
	-- THE BULLET: brass and steel, wrapped in the same fire as the hands (rooted on its nose, tips streaming back)
	local function bullet()
		local m = Instance.new("Model"); m.Name = "XGBullet"; m.Parent = ctx.fx
		local body = part(V(0.9, 0.42, 0.42), Color3.fromRGB(176, 128, 52), Enum.Material.Metal, Enum.PartType.Cylinder, m)
		local rim = part(V(0.1, 0.47, 0.47), Color3.fromRGB(140, 98, 38), Enum.Material.Metal, Enum.PartType.Cylinder, m)
		local band = part(V(0.08, 0.44, 0.44), Color3.fromRGB(255, 190, 90), Enum.Material.Neon, Enum.PartType.Cylinder, m)
		local tip = part(V(0.9, 0.4, 0.4), Color3.fromRGB(200, 150, 70), Enum.Material.Metal, nil, m)
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = tip
		local L = Instance.new("PointLight"); L.Color = Color3.fromRGB(255, 170, 70); L.Range = 14; L.Brightness = 2; L.Shadows = false; L.Parent = tip
		local cards = {}
		for i = 1, 7 do table.insert(cards, { a = i / 7 * 6.283, at = 0.42, r = 0.17, c = Flame.cards.new({ w = 0.5, h = 1.5, fps = 26, bright = 1.7, far = 400 }) }) end
		for i = 1, 8 do table.insert(cards, { a = i / 8 * 6.283 + 0.4, at = -0.1, r = 0.24, c = Flame.cards.new({ w = 0.62, h = 2.3, fps = 24, bright = 1.6, far = 400 }) }) end
		local o = {}
		function o.set(pos, dir, spin)
			local u = dir:Cross(Y); u = u.Magnitude > 0.05 and u.Unit or Vector3.xAxis
			local v = dir:Cross(u)
			local cf = CFrame.fromMatrix(pos, dir, v) * CFrame.Angles(spin, 0, 0)
			body.CFrame = cf; rim.CFrame = cf * CFrame.new(-0.46, 0, 0); band.CFrame = cf * CFrame.new(0.36, 0, 0); tip.CFrame = cf * CFrame.new(0.42, 0, 0)
			local t = os.clock()
			for i, k in ipairs(cards) do
				local a = k.a + spin * 0.35
				local rad = u * math.cos(a) + v * math.sin(a)
				k.c:step(t); k.c:place(pos + dir * k.at + rad * k.r, (-dir + rad * (0.16 + 0.06 * math.sin(t * 17 + i * 2))).Unit, (i % 2 == 0) and rad:Cross(dir) or rad, 1, 1 + 0.14 * math.sin(t * 21 + i * 1.7))
			end
		end
		function o.destroy() m:Destroy(); for _, k in ipairs(cards) do k.c:destroy() end end
		return o
	end
	-- THE RED WORLD (the player's own screen): everything but them is gone - a flat red box, and their body a black shape
	local function redWorld(char, ground)
		local m = Instance.new("Model"); m.Name = "XGRedWorld"; m.Parent = ctx.fx
		local hrp = charHRP(char)
		local c, R, H = V(hrp.Position.X, ground.Y, hrp.Position.Z), 22, 30
		local RED = Color3.fromRGB(158, 4, 10)
		local walls = {}
		local function wall(size, pos) table.insert(walls, part(size, RED, Enum.Material.Neon, nil, m)); walls[#walls].Position = pos end
		wall(V(R * 2, 0.1, R * 2), c + V(0, 0.0, 0)); wall(V(R * 2, 0.1, R * 2), c + V(0, H, 0))
		wall(V(R * 2, H, 0.1), c + V(0, H / 2, R)); wall(V(R * 2, H, 0.1), c + V(0, H / 2, -R))
		wall(V(0.1, H, R * 2), c + V(R, H / 2, 0)); wall(V(0.1, H, R * 2), c + V(-R, H / 2, 0))
		-- hide what else stands inside the box
		local undo = {}
		local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = { char, ctx.fx }; op.MaxParts = 2000
		local function off(x)
			if x:IsA("ParticleEmitter") or x:IsA("Beam") or x:IsA("SurfaceGui") or x:IsA("BillboardGui") or x:IsA("Light") or x:IsA("Highlight") then
				if x.Enabled then x.Enabled = false; table.insert(undo, function() x.Enabled = true end) end
			elseif x:IsA("Decal") then local t0 = x.Transparency; x.Transparency = 1; table.insert(undo, function() x.Transparency = t0 end) end
		end
		local seen = {}
		for _, p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(c + V(0, H / 2, 0)), V(R * 2, H, R * 2), op)) do
			local root = p:FindFirstAncestorOfClass("Model") or p
			for _, x in ipairs(root == workspace and { p } or root:GetDescendants()) do
				if not seen[x] then
					seen[x] = true
					if x:IsA("BasePart") then local k = x.LocalTransparencyModifier; x.LocalTransparencyModifier = 1; table.insert(undo, function() x.LocalTransparencyModifier = k end)
					else off(x) end
				end
			end
		end
		for _, x in ipairs(workspace:GetDescendants()) do          -- loose emitters near the box (their parts are not always found by the box query)
			if (x:IsA("ParticleEmitter") or x:IsA("Beam")) and not seen[x] and not x:IsDescendantOf(char) and not x:IsDescendantOf(ctx.fx) then
				local p = x:FindFirstAncestorWhichIsA("BasePart")
				if p and (p.Position - c).Magnitude < 60 then seen[x] = true; off(x); if x:IsA("ParticleEmitter") then pcall(function() x:Clear() end) end end
			end
		end
		for _, pl in ipairs(Players:GetPlayers()) do local pc = pl.Character; if pc and pc ~= char then for _, x in ipairs(pc:GetDescendants()) do if x:IsA("BasePart") and not seen[x] then seen[x] = true; local k = x.LocalTransparencyModifier; x.LocalTransparencyModifier = 1; table.insert(undo, function() x.LocalTransparencyModifier = k end) end end end end
		local hl = Instance.new("Highlight"); hl.Adornee = char; hl.FillColor = Color3.new(0, 0, 0); hl.FillTransparency = 0; hl.OutlineTransparency = 1; hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = ctx.fx
		local o, done = {}, false
		function o.stop(fade)
			if done then return end
			done = true
			for _, f in ipairs(undo) do pcall(f) end
			animate(fade or 0.3, function(x)
				for _, w in ipairs(walls) do w.Transparency = x end
				hl.FillTransparency = x
			end, function() m:Destroy(); hl:Destroy() end)
		end
		return o
	end

	-- ------------------------------------------------------------ BASE -> DYING WILL (6.9 s): the flame bullet
	-- 0 the hands  1.2 the bullet  1.95 the hit, the red world  3.1 on the ground  3.3-4.3 the fire sputters  4.55 thrust off the
	-- ground on the palms, the fire spikes  5.66 lands  5.95 the new gauntlet, clenched
	function FX.AwakenSeq(d)
		local char = d.char; if not char then return end
		local hrp, head = charHRP(char), headOf(char); if not (hrp and head) then return end
		local look, right = hrp.CFrame.LookVector, hrp.CFrame.RightVector
		local function at(t, fn) task.delay(t, function() if char.Parent and hrp.Parent then fn() end end) end
		local ground = feetOf(char) or hrp.Position - V(0, 3, 0)
		local function brow() return head.Position + head.CFrame.UpVector * head.Size.Y * 0.2 + head.CFrame.LookVector * head.Size.Z * 0.5 end
		local tn = GF.tune(char)
		tn.grow, tn.surge, tn.flick, tn.L, tn.R, tn.C = 1, 0, 0, 1, 1, 1

		-- the bullet
		local bPos, bDir = nil, -look
		at(1.2, function()
			local b = bullet()
			local from = head.Position + look * 40 + right * 2.5 + V(0, 1.2, 0)
			local n = 0
			animate(0.75, function(x)
				local to = brow()
				local k = x < 0.7 and 0.62 * (x / 0.7) or 0.62 + 0.38 * ((x - 0.7) / 0.3) ^ 1.6          -- slowed on its way in, then gone in a blink
				bPos = from:Lerp(to, k); bDir = (to - from).Unit
				b.set(bPos, bDir, x * 26)
				if x * 0.75 >= n then n += 0.1; userWind("Pulse", bPos + bDir * 0.9, -bDir, 0.14, 0.25) end
			end, function() b.destroy() end)
		end)
		-- the hit
		at(1.95, function()
			local p = brow()
			Flame.cards.splash(p, look, { n = 8, size = 2.2, spread = 0.7, life = 0.3, bright = 2 })
			userWind("Pulse", p, look, 0.5, 0.1)
			shake(p, 1)
		end)
		-- the dying will fire on the brow (and a little on the hands): sputtering, dying, catching again
		at(2.05, function()
			local f = Flame.new(head, 0.5, brow, 0.9, function() return (Y + head.CFrame.LookVector * 0.15).Unit end)
			local hl, hr = handOf(char, "L"), handOf(char, "R")
			local fl, fr = hl and GF.hold(hl, 0.2), hr and GF.hold(hr, 0.2)
			animate(2.5, function(x)
				local t = 2.05 + x * 2.5
				local base = t < 2.9 and 0.9 or (t < 3.5 and 0.9 - 0.75 * (t - 2.9) / 0.6) or (t < 4.0 and 0.16) or 0.16 + 1.5 * ((t - 4.0) / 0.55) ^ 2
				local n = math.noise(t * 9, 2.1) + 0.5 * math.noise(t * 23, 7.7)
				local low = t > 2.9 and t < 4.25
				f:SetVisible(not (low and n < -0.12))                                  -- gutters out, comes back
				f:SetHeight(math.max(0.08, base * (1 + 0.5 * n)))
				local hk = t < 3.9 and 0 or (t - 3.9) / 0.65
				if fl then fl:SetHeight((low and n > 0.1) and 0.2 or hk) end
				if fr then fr:SetHeight((low and n > 0) and 0.25 or hk * 1.1) end
			end, function() f:Destroy(); if fl then fl:Destroy() end; if fr then fr:Destroy() end end)
		end)
		at(3.1, function() userWind("Pulse", ground, Y, 0.5, 0.2) end)
		-- up: the palms blow against the ground
		at(4.55, function()
			tn.surge = 1.9
			local g = feetOf(char) or ground
			for _, s in ipairs({ "L", "R" }) do
				local j = Flame.jet(function() local p = palmFrame(char, s); return p, V(0, -1, 0) end, { len = 3.2, width = 0.9, life = 0.2, n = 9 })
				animate(1.05, function(x) j:Set(3.6 * (1 - 0.6 * x)) end, function() j:Stop() end)
			end
			Flame.pillar(foot(char), 15, 5, 1.15, false)
			Flame.ring(g + V(0, 0.1, 0), Y, 1.5, 17, 0.75, { blue = false, h = 3 })
			task.delay(0.16, function() Flame.ring(g + V(0, 0.1, 0), Y, 1, 9, 0.6, { blue = false, h = 2 }) end)
			userWind("Gale", g, Y, 1.0, 0.05)
			pcall(function() require(script.Parent.XGLanding).play({ pos = g, normal = Y, k = 0.35, ground = true, char = char }) end)
			shake(hrp.Position, 1.2)
			animate(1.7, function(x) tn.surge = 1.9 * (1 - x) ^ 1.6 + 0.25 * math.max(0, math.sin(x * 22)) * (1 - x) end, function() tn.surge = 0 end)          -- spikes, then settles
		end)
		at(5.66, function() userWind("Pulse", feetOf(char) or ground, Y, 0.6, 0.15) end)
		at(6.5, function() local p = palmFrame(char, "R"); if p then userWind("Pulse", p, look, 0.2, 0.3) end; tn.surge = 0.9; animate(0.35, function(x) tn.surge = 0.9 * (1 - x) end, function() tn.surge = 0 end) end)
		if not mine(char) then return end

		-- the screen
		stage(char, 6.9); lamp(1.2, Color3.fromRGB(255, 236, 214))
		local red
		at(1.98, function() red = redWorld(char, ground) end)
		at(4.58, function() if red then red.stop(0.32) end end)
		task.delay(7, function() if red then red.stop(0.05) end end)
		frame(6.6, function(t, cc, wash, cam, fov0)
			local pre = smooth(t / 0.5) * (t < 1.95 and 1 or 0)
			local hit = (t >= 1.95 and t < 2.35) and 1 - (t - 1.95) / 0.4 or 0
			local rise = t >= 4.55 and math.max(0, 1 - (t - 4.55) / 0.8) or 0
			cc.Saturation = -0.3 * pre + 0.2 * rise; cc.Brightness = -0.06 * pre + 0.06 * rise; cc.Contrast = 0.12 * pre
			cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 226, 190), rise)
			wash.BackgroundColor3 = t < 4 and Color3.fromRGB(255, 60, 40) or Color3.fromRGB(255, 205, 120)
			wash.BackgroundTransparency = 1 - 0.5 * hit * hit - 0.2 * rise * rise
			cam.FieldOfView = t < 1.2 and fov0 - 12 * smooth(t / 0.4) or (t < 1.95 and fov0 - 12) or (t < 4.55 and fov0 - 8 - 4 * smooth((t - 3) / 1.4)) or fov0 - 4 + 12 * rise - 14 * smooth((t - 5.85) / 0.4)
		end)
		local hR = gloveCam(char, "R")
		local lie = steady(function() return head.Position end)
		shot(6.75, function(t)
			local hp, p = head.Position, hrp.Position
			if t < 1.2 then                                  -- the base glove, close: the fingers roll
				local k = smooth(t / 1.2)
				local g = hR() or p
				return CFrame.lookAt(g + look * (3.3 - 0.5 * k) + right * (2.1 - 1.9 * k) + V(0, 1.0 - 0.45 * k, 0), g + V(0, 0.08, 0))
			elseif t < 1.72 and bPos then                    -- beside the bullet as it comes in
				local k = (t - 1.2) / 0.52
				return CFrame.lookAt(bPos + bDir * (1.6 + 1.4 * k) + right * (2.6 - 0.6 * k) + V(0, 0.45, 0), bPos - bDir * 0.5)
			elseif t < 1.97 then                             -- over the bullet's shoulder: the face it is heading for
				return CFrame.lookAt(hp + look * (7.5 - 6 * (t - 1.72)) + right * 1.1 + V(0, 0.5, 0), hp)
			elseif t < 3.2 then                              -- the red world, side on: the black shape goes over
				local k = smooth((t - 1.97) / 1.23)
				return CFrame.lookAt(p + right * (9.5 - 1.2 * k) - look * 1.2 * k + V(0, 0.4 - 1.0 * k, 0), p + V(0, 0.4 - 1.4 * k, 0) - look * 2.2 * k)
			elseif t < 4.5 then                              -- low beside the head: the flame gutters
				local k = smooth((t - 3.2) / 1.3)
				local h = lie()
				return CFrame.lookAt(h + right * (6.4 - 2.2 * k) - look * (1.2 - 1.6 * k) + V(0, 1.5 - 0.5 * k, 0), h + V(0, 0.5, 0) + look * (0.9 - 0.7 * k))
			elseif t < 5.85 then                             -- up: low and wide, rising with the body
				local k = 1 - (1 - math.min(1, (t - 4.5) / 0.9)) ^ 3
				return CFrame.lookAt(p + look * (10 + 3 * k) + right * (5 - 1.5 * k) + V(0, -2.2 + 1.6 * k, 0), p + V(0, 1.2 + 1.2 * k, 0))
			end                                              -- the new gauntlet: closed one finger at a time
			local k = smooth((t - 5.85) / 0.8)
			local g = hR() or p
			return CFrame.lookAt(g + look * (2.9 - 0.4 * k) + right * (0.9 - 1.5 * k) + V(0, 0.1 + 0.2 * k, 0), g + V(0, 0.12, 0))
		end, 0.5)
	end

	-- DYING WILL -> BASE: the brow goes out, then each fist, a breath of wind
	function FX.CalmSeq(d)
		local char = d.char; if not char then return end
		local head = headOf(char)
		if head then Flame.burst(head.Position + V(0, 0.7, 0), 0.45, 5, 1.4) end
		task.delay(0.16, function()
			for _, s in ipairs({ "L", "R" }) do local p = palmFrame(char, s); if p then Flame.burst(p, 0.45, 5, 1.4) end end
		end)
		local f = feetOf(char); if f then userWind("Pulse", f, Y, 0.4, 0.25) end
		if mine(char) then frame(0.5, function(t, _, _, cam, fov0) cam.FieldOfView = fov0 - 5 * math.sin(math.clamp(t / 0.9, 0, 1) * math.pi) end) end
	end

	-- ------------------------------------------------------------ DYING WILL -> ULTIMATE (7.6 s): the sky goes still
	-- 0.5 the fingers roll in the fire  1.8 they close one by one  2.4 EVERY flame goes out  2.4-3.7 stillness, the world drains
	-- 3.0 one blue spark drifts down  3.75 it lands on the hand: the blue runs through the right glove, then the left, then the brow
	-- 4.6 the arms cross in the X  5.0 thrown open: a great X of sky flame behind the body, petals of fire falling  6.6 the hands again
	function FX.UltSeq(d)
		local char = d.char; if not char then return end
		local hrp, head = charHRP(char), headOf(char); if not (hrp and head) then return end
		local look, right = hrp.CFrame.LookVector, hrp.CFrame.RightVector
		local function at(t, fn) task.delay(t, function() if char.Parent and hrp.Parent then fn() end end) end
		local ground = feetOf(char) or hrp.Position - V(0, 3, 0)
		local tn = GF.tune(char)
		tn.grow, tn.surge, tn.flick, tn.L, tn.R, tn.C = 1, 0, 0, 1, 1, 1
		local BLUE = { outer = Color3.fromRGB(25, 80, 235), mid = Color3.fromRGB(60, 150, 255), core = Color3.fromRGB(130, 205, 255) }
		local function chest() return hrp.Position + Y * 0.4 end
		at(0.5, function() tn.R = 1.12 end)
		at(1.8, function() animate(0.6, function(x) tn.surge = 0.9 * x * x end) end)
		at(2.4, function()          -- closed: every flame goes out at once
			animate(0.12, function(x) tn.grow = 1 - x; tn.surge = 0.9 * (1 - x) end, function()
				tn.grow, tn.surge, tn.L, tn.R, tn.C = 1, 0, 0, 0, 0
				char:SetAttribute("XGFireHush", true)
			end)
			local p = palmFrame(char, "R"); if p then userWind("Pulse", p, look, 0.35, 0.2) end
		end)
		-- the spark
		local sPos
		at(2.95, function()
			local sp = part(V(0.1, 0.1, 0.1), BLUE.core, Enum.Material.Neon, Enum.PartType.Ball, ctx.fx)
			local L = Instance.new("PointLight"); L.Color = BLUE.mid; L.Range = 9; L.Brightness = 1.6; L.Parent = sp
			local f = Flame.new(sp, 0.42, function() return sp.Position end, 1.0)
			f:SetPalette(BLUE)
			local from = head.Position + look * 1.5 + right * 1.8 + Y * 7
			animate(0.82, function(x)
				local h = handOf(char, "R")
				local to = h and h.Position + Y * 0.35 or chest()
				local e = x * x * (3 - 2 * x)
				sPos = from:Lerp(to, e) + right * math.sin(x * 9) * 0.45 * (1 - x)
				sp.Position = sPos
			end, function() f:Destroy(); sp:Destroy() end)
		end)
		at(3.75, function()          -- it lands: the blue catches, hand by hand
			for _, s in ipairs({ "L", "R" }) do local sh = GF.shells[char] and GF.shells[char][s]; if sh then sh:SetPalette(BLUE) end end
			local cr = GF.shells[char] and GF.shells[char].crown; if cr then cr:SetUlt(true) end
			char:SetAttribute("XGHushHead", true); char:SetAttribute("XGFireHush", nil)
			animate(0.55, function(x) tn.R = 1 - (1 - x) ^ 3 end, function() tn.R = 1 end)
			task.delay(0.5, function() animate(0.45, function(x) tn.L = 1 - (1 - x) ^ 3 end, function() tn.L = 1 end) end)
			local h = handOf(char, "R"); if h then Flame.burst(h.Position, 0.5, 5, 1, BLUE) end
		end)
		at(4.25, function() local h = handOf(char, "L"); if h then Flame.burst(h.Position, 0.5, 5, 1, BLUE) end end)
		at(4.6, function()
			local wl = windLoop(feetOf(char) or ground, 0.6, 1)
			task.delay(0.4, function() wl() end)
			animate(0.4, function(x) tn.surge = 1.3 * x end)
			local x = Flame.holdX(function() return hrp.Parent and CFrame.lookAt(chest() + look * 1.9, chest() + look * 4) or nil end, 1.5, true)
			task.delay(0.4, function() x:Stop() end)
		end)
		at(5, function()
			Flame.cur = char
			local g = feetOf(char) or ground
			animate(0.3, function(x) tn.C = x end, function() tn.C = 1; char:SetAttribute("XGHushHead", nil) end)
			local c = chest() + Y * 1.8 - look * 1.6
			Flame.cross(c, look, 17, 1.7, true)
			task.delay(0.1, function() Flame.cross(c - look * 0.6, look, 10, 1.3, true) end)
			Flame.ring(g + V(0, 0.1, 0), Y, 2, 30, 0.95, { blue = true, h = 4 })
			task.delay(0.18, function() Flame.ring(g + V(0, 0.1, 0), Y, 1.5, 15, 0.8, { blue = true, h = 2.6 }) end)
			userWind("Gale", g, Y, 1.3, 0.05)
			userWind("Gale", c, -look, 0.8, 0.1)
			shake(hrp.Position, 2)
			animate(2, function(x) tn.surge = 2 * (1 - x) ^ 1.5 end, function() tn.surge = 0 end)
			for i = 1, 14 do          -- petals of sky flame drifting down round you
				task.delay(0.25 + i * 0.06, function()
					local a = i * 2.4
					local p = hrp.Position + V(math.cos(a), 0, math.sin(a)) * (3 + (i % 5) * 1.5) + Y * (6 + (i % 3))
					local k = Flame.cards.new({ w = 0.5, h = 0.8, fps = 20, tex = Flame.cards.BLUE, bright = 1.7, far = 400 })
					animate(1.4, function(x)
						k:step(os.clock()); k:place(p - Y * 5.5 * x + right * math.sin(x * 6 + i) * 0.5, (Y + right * 0.4 * math.cos(x * 6 + i)).Unit, look:Lerp(right, (i % 4) / 4), 1 - 0.3 * x, 1)
						k:fade(math.min(1, x / 0.15) * (1 - x * x))
					end, function() k:destroy() end)
				end)
			end
		end)
		at(6.55, function() userWind("Pulse", feetOf(char) or ground, Y, 0.7, 0.15) end)
		at(7.2, function() animate(0.4, function(x) tn.surge = 0.8 * (1 - x) end, function() tn.surge = 0 end) end)
		task.delay(8, function() char:SetAttribute("XGFireHush", nil); char:SetAttribute("XGHushHead", nil); tn.grow, tn.surge, tn.L, tn.R, tn.C = 1, 0, 1, 1, 1 end)
		if not mine(char) then return end
		stage(char, 7.8); lamp(2.4, Color3.fromRGB(255, 226, 190), 0.12)
		at(3.7, function() lamp(1.3, Color3.fromRGB(190, 215, 255), 0.35) end)
		frame(7.3, function(t, cc, wash, cam, fov0)
			local a = (t < 5 and smooth((t - 2.35) / 0.7) or 0) * (1 - 0.75 * smooth((t - 3.75) / 0.6))          -- the colour comes back with the blue
			local e = t >= 5 and math.max(0, 1 - (t - 5) / 0.9) or 0
			cc.Brightness = -0.2 * a + 0.06 * e; cc.Saturation = -0.8 * a + 0.2 * e; cc.Contrast = 0.18 * a
			cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(176, 205, 255), math.max(a * 0.7, e))
			wash.BackgroundColor3 = Color3.fromRGB(110, 180, 255); wash.BackgroundTransparency = 1 - 0.28 * e * e
			cam.FieldOfView = t < 2.4 and fov0 - 24 * smooth(t / 0.5) or (t < 3.7 and fov0 - 24 + 16 * smooth((t - 2.4) / 0.6)) or (t < 5 and fov0 - 8 - 12 * smooth((t - 3.7) / 0.6)) or fov0 + 10 * e - 12 * smooth((t - 6.6) / 0.4)
		end)
		local hR, hL = gloveCam(char, "R"), gloveCam(char, "L")
		shot(7.4, function(t)
			local hp, p = head.Position, hrp.Position
			if t < 2.4 then                                  -- the burning hand before the face, the camera sliding round it
				local k = smooth(t / 2.4)
				local g = hR() or p
				local a = math.rad(38 - 60 * k)
				return CFrame.lookAt(g + (look * math.cos(a) + right * math.sin(a)) * (2.9 - 0.7 * k) + V(0, 0.15 + 0.25 * k, 0), g + V(0, 0.12, 0))
			elseif t < 3.0 then                              -- dark: far, small and still
				local k = smooth((t - 2.4) / 0.6)
				return CFrame.lookAt(p + look * (13 + 2 * k) + right * 3 + V(0, 1.5, 0), p + V(0, 0.6, 0))
			elseif t < 3.75 and sPos then                    -- down with the spark
				return CFrame.lookAt(sPos + look * 3.2 + right * 1.6 + V(0, 0.9, 0), sPos - V(0, 0.4, 0))
			elseif t < 4.6 then                              -- across both hands as they light
				local k = smooth((t - 3.75) / 0.85)
				local a, b = hR() or p, hL() or p
				local m = a:Lerp(b, 0.15 + 0.4 * k)
				return CFrame.lookAt(m + look * (2.5 + 0.7 * k) + right * (0.8 - 1.2 * k) + V(0, 0.9, 0), m)
			elseif t < 5.0 then                              -- the X, pushing in
				local k = (t - 4.6) / 0.4
				return CFrame.lookAt(hp + look * (5.4 - 1.2 * k) + V(0, -0.7, 0), hp + V(0, -0.5, 0))
			elseif t < 6.6 then                              -- the great X behind the body: low, wide, drifting back
				local k = 1 - (1 - math.min(1, (t - 5) / 1.3)) ^ 3
				return CFrame.lookAt(p + look * (14 + 8 * k) + right * (4 - 4 * k) + V(0, -1.6 + 1.4 * k, 0), p + V(0, 3.6, 0))
			end                                              -- both gauntlets, palms up, closing
			local k = smooth((t - 6.6) / 0.7)
			local m = (hR() or p):Lerp(hL() or p, 0.5)
			return CFrame.lookAt(m + look * (3.6 - 0.5 * k) + V(0, 1.5 - 0.5 * k, 0), m + V(0, 0.1, 0))
		end, 0.55)
	end

	-- ULTIMATE -> DYING WILL: the blue lets go in one low ring, the gold is back
	function FX.UltCalm(d)
		local char = d.char; if not char then return end
		local head, f = headOf(char), feetOf(char)
		if head then Flame.burst(head.Position + V(0, 0.8, 0), 0.6, 6, 1.2, { mid = Color3.fromRGB(60, 150, 255) }) end
		if f then Flame.ring(f + V(0, 0.1, 0), Y, 1, 8, 0.5, { blue = true, h = 1.5 }); userWind("Pulse", f, Y, 0.5, 0.2) end
		if mine(char) then frame(0.5, function(t, _, _, cam, fov0) cam.FieldOfView = fov0 - 5 * math.sin(math.clamp(t / 0.9, 0, 1) * math.pi) end) end
	end

	-- ------------------------------------------------------------ KNOCKOUT (the killer's screen): one impact frame, a flower of flame, a slow drift
	local koLast = 0
	function FX.KO(d)
		local tgt = d.target
		local root = tgt and (tgt:FindFirstChild("HumanoidRootPart") or tgt:FindFirstChild("Torso"))
		local me = player.Character
		local myRoot = me and charHRP(me)
		if not (root and myRoot) or os.clock() - koLast < 2 then return end
		koLast = os.clock()
		if recs[me] then recs[me].stopUntil = os.clock() + 0.28 end
		Flame.cur = me
		local hl = Instance.new("Highlight"); hl.Adornee = tgt; hl.FillColor = Color3.new(1, 1, 1); hl.FillTransparency = 0; hl.OutlineTransparency = 1; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = ctx.fx
		task.delay(0.07, function()
			hl:Destroy()
			if root.Parent then Flame.burst(root.Position, 2.2, 10, 0.5) end
		end)
		frame(0.75, function(t, cc, _, cam, fov0)
			if t < 0.07 then cc.Saturation = -1; cc.Contrast = 0.9; cc.Brightness = -0.08
			else
				local e = math.clamp((t - 0.07) / 0.6, 0, 1)
				cc.Saturation = -0.6 * (1 - e); cc.Contrast = 0.25 * (1 - e); cc.Brightness = 0
				cam.FieldOfView = fov0 - 14 * math.sin(e * math.pi)
			end
		end)
		local p0 = root.Position
		local toT = (p0 - myRoot.Position) * V(1, 0, 1)
		toT = toT.Magnitude > 0.1 and toT.Unit or myRoot.CFrame.LookVector
		local side = toT:Cross(Y)
		task.delay(0.07, function()
			shot(0.62, function(t)
				local a = math.rad(-18 + 36 * smooth(t / 0.62))
				local look = root.Parent and root.Position or p0
				return CFrame.lookAt(look + (side * math.cos(a) - toT * math.sin(a)) * 7.5 + V(0, 1.4, 0), look)
			end, 0.35)
		end)
	end
end
