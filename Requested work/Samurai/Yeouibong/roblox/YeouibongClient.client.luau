-- YeouibongClient: draws every player's Yeouibong (a concrete pole that grows, shrinks, thickens and thins), poses the body for its
-- moves (the staff is animated, both hands reach for it with IK), and for the local owner: M1 string, M2, the four hold buttons (Z shrink, X extend, C thicken, V thin) and their HUD.
-- Server: YeouibongServer. Numbers: ReplicatedStorage.Yeouibong.Data.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local TweenService = game:GetService("TweenService")
local KIT = RS:WaitForChild("Yeouibong")
local D = require(KIT:WaitForChild("Data"))
local REMOTE = KIT:WaitForChild("Remote")
local CAP = KIT:WaitForChild("Cap")
local me = Players.LocalPlayer
local NAME = "Yeouibong"
local rad = math.rad
local function ss(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end

-- ===================================================================== the staff's parts (local, anchored, moved every frame)
local FOLDER = Instance.new("Folder")
FOLDER.Name = "YeouiStaffs"
FOLDER.Parent = workspace
local function makeStaff()
	local m = Instance.new("Model")
	m.Name = "YeouiStaff"
	local shaft = Instance.new("Part")
	shaft.Name, shaft.Shape = "Shaft", Enum.PartType.Cylinder
	shaft.Material, shaft.MaterialVariant, shaft.Color = Enum.Material.Concrete, "YeouiConcrete", CAP.Color
	shaft.Anchored, shaft.CanCollide, shaft.CanQuery, shaft.CanTouch, shaft.TopSurface, shaft.BottomSurface = true, false, false, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	shaft.Parent = m
	local a, b = CAP:Clone(), CAP:Clone()
	a.Name, b.Name = "CapBack", "CapFront"
	b.CFrame = b.CFrame * CFrame.Angles(0, rad(137), 0) -- a different chip pattern faces out
	a.Parent, b.Parent = m, m
	m.Parent = FOLDER
	return m, shaft, a, b
end

-- ===================================================================== joints
-- Every joint is a Motor6D or an AnimationConstraint: part1 = part0 * C0 * Transform * C1:Inverse()
local function joint(set, name)
	local j = set.joints[name]
	if j and j.obj.Parent then return j end
	local obj = set.char:FindFirstChild(name, true)
	if not (obj and (obj:IsA("Motor6D") or obj:IsA("AnimationConstraint"))) then return nil end
	local m = obj:IsA("Motor6D")
	j = { obj = obj, c0 = if m then obj.C0 else obj.Attachment0.CFrame, c1 = if m then obj.C1 else obj.Attachment1.CFrame }
	j.fr, j.inv = j.c0.Rotation, j.c0.Rotation:Inverse()
	set.joints[name] = j
	return j
end
local function baseOf(j)
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then cur = j.base end
	j.base = cur
	return cur
end
local function write(j, t)
	j.obj.Transform = t
	j.wrote = j.obj.Transform
end
-- rotation in the parent's space (pitch + = forward for a hanging limb), added on top of what the Animator set
local function rotate(set, name, rot)
	local j = joint(set, name)
	if not j then return nil end
	write(j, (j.inv * rot * j.fr) * baseOf(j))
	return j
end
local function child(j, p0cf) return p0cf * j.c0 * j.obj.Transform * j.c1:Inverse() end -- where part1 is now

-- two-bone arm IK: shoulder -> elbow -> grip point at `target`, the elbow pushed towards `pole`. weight blends with the Animator.
local function armIK(set, side, torsoCF, target, pole, weight)
	local sh, el, wr = joint(set, side .. "Shoulder"), joint(set, side .. "Elbow"), joint(set, side .. "Wrist")
	local hand = set.char:FindFirstChild(side .. "Hand")
	if not (sh and el and wr and hand) then return end
	set.arm = set.arm or {}
	local g = set.arm[side]
	if not g then -- segment lengths from the rig itself (any avatar scale)
		local grip = hand:FindFirstChild(side .. "GripAttachment")
		g = { a = (el.c0.Position - sh.c1.Position).Magnitude, b = (wr.c0.Position - el.c1.Position).Magnitude + ((grip and grip.Position or Vector3.zero) - wr.c1.Position).Magnitude }
		set.arm[side] = g
	end
	local S = (torsoCF * sh.c0).Position
	local v = target - S
	local d = math.clamp(v.Magnitude, 0.05, g.a + g.b - 0.002)
	local u = v.Unit
	local n = pole - u * pole:Dot(u)
	n = if n.Magnitude > 1e-3 then n.Unit else u:Cross(Vector3.xAxis).Unit
	local cosA = math.clamp((g.a * g.a + d * d - g.b * g.b) / (2 * g.a * d), -1, 1)
	local E = S + u * (g.a * cosA) + n * (g.a * math.sqrt(1 - cosA * cosA))
	local T = S + u * d
	local up1, up2 = (S - E).Unit, (E - T).Unit -- each segment's +Y points back up the arm
	local x = (E - S):Cross(T - E)
	x = if x.Magnitude > 1e-4 then x.Unit else up1:Cross(n).Unit
	local function rotOf(y) local z = x:Cross(y).Unit return CFrame.fromMatrix(Vector3.zero, y:Cross(z).Unit, y, z) end
	local R1, R2 = rotOf(up1), rotOf(up2)
	write(sh, baseOf(sh):Lerp(((torsoCF * sh.c0):Inverse() * R1 * sh.c1).Rotation, weight))
	local upper = child(sh, torsoCF)
	write(el, baseOf(el):Lerp(((upper * el.c0):Inverse() * R2 * el.c1).Rotation, weight))
	local lower = child(el, upper)
	write(wr, baseOf(wr):Lerp(((lower * wr.c0):Inverse() * R2 * wr.c1).Rotation, weight))
end

-- ===================================================================== poses
-- a filled pose: hold (Vector3 in the body frame), yaw, pitch, b, ext, R / L grips, wR / wL hand weights, W / N, crouch, stride, root
local FIELDS = { "yaw", "pitch", "b", "ext", "crouch", "stride", "pf", "laW" } -- pf: elbows down-back (0) or forward-up (1); laW: free left arm pose LA
local function fill(k, prev) -- a key with everything it leaves out carried over from the key before
	local p = table.clone(prev)
	for _, f in FIELDS do if k[f] ~= nil then p[f] = k[f] end end
	if k.hold then p.hold = Vector3.new(k.hold[1], k.hold[2], -k.hold[3]) end
	if k.R ~= nil then p.R, p.wR = k.R or p.R, if k.R == false then 0 else 1 end
	if k.L ~= nil then p.L, p.wL = k.L or p.L, if k.L == false then 0 else 1 end
	if k.W then p.W = k.W end
	if k.N then p.N = k.N end
	if k.LA then p.LA = k.LA end
	if k.root then p.root = { spin = k.root.spin or p.root.spin, flip = k.root.flip or p.root.flip, up = k.root.up or p.root.up, fwd = k.root.fwd or p.root.fwd } end
	return p
end
local GUARD = fill(D.GUARD, { hold = Vector3.zero, yaw = 0, pitch = 0, b = 0.5, ext = 0, R = 0, L = 0, wR = 1, wL = 1, W = { 0, 0, 0 }, N = { 0, 0, 0 }, LA = { 0, 0, 0 }, pf = 0, laW = 0, crouch = 0, stride = 0, root = { spin = 0, flip = 0, up = 0, fwd = 0 } })
local IDLE = fill(D.IDLE, GUARD)
local RUN = fill(D.RUN, GUARD)
local FILLED = {}
for name, mv in D.MOVES do
	local list, prev = {}, GUARD
	for i, k in mv.keys do
		prev = fill(k, prev)
		prev.t = k.t
		list[i] = prev
	end
	FILLED[name] = list
end
local function lerp3(a, b, k) return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k } end
local function mix(a, b, k)
	local ra, rb = a.root, b.root
	local p = { hold = a.hold:Lerp(b.hold, k), W = lerp3(a.W, b.W, k), N = lerp3(a.N, b.N, k), LA = lerp3(a.LA, b.LA, k), R = a.R + (b.R - a.R) * k, L = a.L + (b.L - a.L) * k, wR = a.wR + (b.wR - a.wR) * k, wL = a.wL + (b.wL - a.wL) * k,
		root = { spin = ra.spin + (rb.spin - ra.spin) * k, flip = ra.flip + (rb.flip - ra.flip) * k, up = ra.up + (rb.up - ra.up) * k, fwd = ra.fwd + (rb.fwd - ra.fwd) * k } }
	for _, f in FIELDS do p[f] = a[f] + (b[f] - a[f]) * k end
	return p
end
-- each segment starts fast and lands soft, so contact poses snap in and read as held
local function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 2.6 end
local function sample(list, u)
	if u <= list[1].t then return list[1] end
	for i = 1, #list - 1 do
		local a, b = list[i], list[i + 1]
		if u <= b.t then return mix(a, b, ease((u - a.t) / math.max(b.t - a.t, 1e-3))) end
	end
	return list[#list]
end
local function wrapTo(a, ref) return ref + ((a - ref + 180) % 360 - 180) end -- the same angle, nearest to ref

-- the body frame: where everything above the root joint has been moved to (turn, flip, rise, lunge, crouch)
local function rootOff(p)
	local r = p.root
	return CFrame.new(0, r.up - math.clamp(p.crouch, 0, 1.2), -r.fwd) * CFrame.Angles(0, -rad(r.spin), 0) * CFrame.Angles(-rad(r.flip), 0, 0)
end
local function bodyOf(set, p)
	local hrp = set.char:FindFirstChild("HumanoidRootPart")
	local rj = joint(set, "Root")
	if not (hrp and rj) then return nil end
	return hrp.CFrame * rj.c0 * rootOff(p) * rj.c0:Inverse(), rj
end
local function staffDir(p) return (CFrame.Angles(0, -rad(p.yaw), 0) * CFrame.Angles(rad(p.pitch), 0, 0)).LookVector end

-- ===================================================================== sounds
local function sound(which, at, pitch)
	local s = D.SOUNDS[which]
	local snd = Instance.new("Sound")
	snd.SoundId, snd.Volume, snd.PlaybackSpeed = s.id, s.vol, pitch or (0.92 + math.random() * 0.16)
	snd.RollOffMaxDistance = 90
	snd.Parent = at
	snd:Play()
	snd.Ended:Once(function() snd:Destroy() end)
	task.delay(4, function() if snd.Parent and not snd.Looped then snd:Destroy() end end)
	return snd
end

-- ===================================================================== every staff in the game
local SETS = {}
local mine -- my set while I hold it
local function setup(char, tool)
	if SETS[char] then return end
	local m, shaft, capA, capB = makeStaff()
	local set = { char = char, tool = tool, model = m, shaft = shaft, capA = capA, capB = capB, joints = {}, t0 = os.clock(),
		L = tool:GetAttribute("L") or D.REST.L, W = tool:GetAttribute("W") or D.REST.W, freezeTill = 0, frozen = 0, grow = 0.12 }
	SETS[char] = set
	set.conns = {
		char:GetAttributeChangedSignal("YeouiAct"):Connect(function()
			local s = char:GetAttribute("YeouiAct")
			local name, at, speed = string.match(s or "", "^(%w+)|([%d%.]+)|([%d%.]+)$")
			if not name or not D.MOVES[name] then return end
			set.act, set.actAt, set.speed, set.frozen = name, tonumber(at), tonumber(speed), 0
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then sound(if D.MOVES[name].heavy then "heavy" else "swing", root, (0.9 + math.random() * 0.15) * math.clamp(set.speed, 0.75, 1.3)) end
		end),
		char:GetAttributeChangedSignal("YeouiHit"):Connect(function() -- hitstop: the swing hangs for a moment
			local heavy = set.act and D.MOVES[set.act].heavy
			local d = if heavy then 0.1 else 0.055
			set.freezeTill = os.clock() + d
			set.frozen += d
			sound("hit", set.capB, 0.85 + math.random() * 0.2)
		end),
	}
	if Players:GetPlayerFromCharacter(char) == me then mine = set end
end
local function teardown(char)
	local set = SETS[char]
	if not set then return end
	SETS[char] = nil
	for _, c in set.conns do c:Disconnect() end
	if set.grind then set.grind:Destroy() end
	set.model:Destroy()
	for _, j in set.joints do -- leave no joint bent
		if j.obj.Parent and j.wrote and j.obj.Transform == j.wrote then j.obj.Transform = j.base end
	end
	if set == mine then mine = nil end
end
local function watch(char)
	local function check()
		local t = char:FindFirstChild(NAME)
		if t and t:IsA("Tool") then setup(char, t) else teardown(char) end
	end
	char.ChildAdded:Connect(check)
	char.ChildRemoved:Connect(check)
	char.AncestryChanged:Connect(function() if not char.Parent then teardown(char) end end)
	check()
end
local function onPlayer(p)
	p.CharacterAdded:Connect(watch)
	if p.Character then watch(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end


-- the pose of a set this frame
local function wrapPose(base, p) -- base with its angles moved next to p's, so blending never unwinds a whole turn
	local g = table.clone(base)
	g.yaw, g.pitch = wrapTo(base.yaw, p.yaw), wrapTo(base.pitch, p.pitch)
	g.root = { spin = wrapTo(base.root.spin, p.root.spin), flip = wrapTo(base.root.flip, p.root.flip), up = base.root.up, fwd = base.root.fwd }
	return g
end
local function approach(x, to, rate, dt) return x + (to - x) * (1 - math.exp(-rate * dt)) end
local function current(set, dt)
	local t = os.clock()
	local hum, hrp = set.char:FindFirstChildOfClass("Humanoid"), set.char:FindFirstChild("HumanoidRootPart")
	local flat = hrp and (hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude or 0
	local moving = hum and hum.MoveDirection.Magnitude > 0.1 and flat > 2
	set.run = approach(set.run or 0, if moving and not set.act then 1 else 0, if moving then 6 else 9, dt)
	set.combat = approach(set.combat or 0, if t - (set.lastAct or -99) < D.COMBAT then 1 else 0, if set.act then 14 else 2.5, dt)
	local base = mix(IDLE, GUARD, ss(set.combat))
	local br = math.sin(t * 2.1) -- breathing
	base.hold += Vector3.new(0, br * 0.025, 0)
	base.W = { base.W[1] + br * 1.4, base.W[2] + math.sin(t * 0.7) * 2, base.W[3] + math.sin(t * 0.9) * 1.2 }
	if set.run > 0.002 then
		local r = table.clone(RUN)
		local gust = math.clamp(flat / 16, 0.4, 1.6) -- the faster you run, the harder the wind pulls on it
		r.yaw += (5 * math.sin(t * 13) + 2.5 * math.sin(t * 29 + 1)) * gust
		r.pitch += (3.5 * math.sin(t * 17 + 0.5) - 6 * (gust - 1)) * gust
		r.hold += Vector3.new(0, 0.06 * math.sin(t * 11), 0)
		r.W = { RUN.W[1] + 3 * math.sin(t * 11), RUN.W[2], RUN.W[3] }
		base = mix(wrapPose(base, r), r, ss(set.run))
	end
	if set.act then
		local mv = D.MOVES[set.act]
		local elapsed = workspace:GetServerTimeNow() - set.actAt - set.frozen + math.max(0, set.freezeTill - os.clock())
		local dur = mv.dur / set.speed
		local out = 0.2
		set.lastAct = t
		if elapsed >= dur + out then
			set.act = nil
		else
			local p = sample(FILLED[set.act], elapsed / dur)
			return mix(wrapPose(base, p), p, math.min(ss(elapsed / 0.07), 1 - ss((elapsed - dur) / out)))
		end
	end
	return base
end

-- body: before physics, every frame. Root (whole body), legs, waist, neck, then both arms reach for the staff.
local HIPDROP = 1.93 -- thigh + shin of an R15 at scale 1
RunService.PreSimulation:Connect(function(dt)
	for _, set in SETS do
		local p = current(set, dt)
		set.pose = p
		local body, rj = bodyOf(set, p)
		local hrp = set.char:FindFirstChild("HumanoidRootPart")
		local wj = joint(set, "Waist")
		if body and hrp and wj then
			write(rj, rj.inv * rootOff(p) * rj.fr)
			local c = math.clamp(p.crouch, 0, 1.2)
			local th = math.deg(math.acos(math.clamp(1 - c / HIPDROP, -1, 1))) -- knees bend so the hips can drop by c
			for side, s in { Left = 1, Right = -1 } do
				local st = p.stride * s
				rotate(set, side .. "Hip", CFrame.Angles(rad(th + st), 0, rad(-4 * s)))
				rotate(set, side .. "Knee", CFrame.Angles(rad(-2 * th), 0, 0))
				rotate(set, side .. "Ankle", CFrame.Angles(rad(th - st * 0.6), 0, 0))
			end
			rotate(set, "Waist", CFrame.Angles(-rad(p.W[1]), -rad(p.W[2]), rad(p.W[3])))
			rotate(set, "Neck", CFrame.Angles(-rad(p.N[1]), -rad(p.N[2] - p.W[2] * 0.5), rad(p.N[3])))
			local torso = child(wj, child(rj, hrp.CFrame)) -- the upper torso, from the transforms just written
			local dir = body:VectorToWorldSpace(staffDir(p))
			local holdW = body * p.hold
			local poleR = body:VectorToWorldSpace(Vector3.new(0.7, -1, 0.6):Lerp(Vector3.new(1, 0.5, -1), p.pf))
			local poleL = body:VectorToWorldSpace(Vector3.new(-0.7, -1, 0.6):Lerp(Vector3.new(-1, 0.5, -1), p.pf))
			if p.wR > 0.01 then armIK(set, "Right", torso, holdW + dir * p.R, poleR, p.wR) end
			if p.wL > 0.01 then armIK(set, "Left", torso, holdW + dir * p.L, poleL, p.wL) end
			local free = p.laW * (1 - p.wL) -- the left arm let go: thrown back (the run)
			if free > 0.01 then
				local sh, el = joint(set, "LeftShoulder"), joint(set, "LeftElbow")
				if sh then write(sh, baseOf(sh):Lerp(sh.inv * CFrame.Angles(rad(p.LA[1]), -rad(p.LA[2]), rad(p.LA[3])) * sh.fr, free)) end
				if el then write(el, baseOf(el):Lerp(el.inv * CFrame.Angles(rad(8), 0, 0) * el.fr, free)) end
			end
		end
	end
end)

-- staff: after physics, drawn where the hands were sent (so the hands land on it)
local function place(set, dt)
	local hrp = set.char:FindFirstChild("HumanoidRootPart")
	if not hrp or not set.pose then set.model.Parent = nil return end
	set.model.Parent = FOLDER
	local tool = set.tool
	if set ~= mine then -- others: ease towards what the server says
		local k = math.min(1, dt * 14)
		set.L += ((tool:GetAttribute("L") or D.REST.L) - set.L) * k
		set.W += ((tool:GetAttribute("W") or D.REST.W) - set.W) * k
	end
	set.grow = 0.12 + 0.88 * TweenService:GetValue(math.clamp((os.clock() - set.t0) / 0.38, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local p = set.pose
	local body = bodyOf(set, p)
	if not body then return end
	local L, W = set.L * set.grow, set.W
	local Lt = L + p.ext
	local dir = body:VectorToWorldSpace(staffDir(p))
	local back = body * p.hold - dir * D.backOf(p.b, L)
	local d = 2 * D.R * W
	local capH = D.CAP
	local up = if math.abs(dir.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local function frame(pos, axis) -- a CFrame whose Y axis is `axis`
		local r = axis:Cross(up).Unit
		return CFrame.fromMatrix(pos, r, axis)
	end
	set.shaft.Size = Vector3.new(math.max(0.05, Lt - 2 * capH), d, d)
	set.shaft.CFrame = frame(back + dir * (Lt / 2), dir) * CFrame.Angles(0, 0, rad(90))
	set.capA.Size, set.capB.Size = Vector3.new(d, capH, d), Vector3.new(d, capH, d)
	set.capA.CFrame = frame(back + dir * (capH / 2), -dir)
	set.capB.CFrame = frame(back + dir * (Lt - capH / 2), dir) * CFrame.Angles(0, rad(137), 0)
end

-- ===================================================================== my controls and HUD
local held = {} -- [what] = dir
local holdT = { L = 0, W = 0 } -- how long each has been held (holds speed up)
local resetting = false
local sendAt, dirty = 0, false
local hud, readout, buttons
local ACCENT = Color3.fromRGB(222, 196, 120)
local function buildHud()
	if hud then return end
	hud = Instance.new("ScreenGui")
	hud.Name, hud.ResetOnSpawn, hud.IgnoreGuiInset, hud.DisplayOrder = "YeouiHud", false, true, 5
	local box = Instance.new("Frame")
	box.Name, box.AnchorPoint, box.Position, box.Size, box.BackgroundTransparency = "Box", Vector2.new(1, 1), UDim2.new(1, -24, 1, -24), UDim2.fromOffset(#D.KEYS * 80 - 8, 72 + 30), 1
	box.Parent = hud
	readout = Instance.new("TextLabel")
	readout.Name, readout.BackgroundTransparency, readout.Size, readout.Font, readout.TextSize = "Readout", 1, UDim2.new(1, 0, 0, 22), Enum.Font.BuilderSansBold, 15
	readout.TextColor3, readout.TextXAlignment, readout.TextStrokeTransparency = Color3.fromRGB(244, 240, 234), Enum.TextXAlignment.Right, 0.6
	readout.Parent = box
	buttons = {}
	for i, k in D.KEYS do
		local b = Instance.new("TextButton")
		b.Name, b.AutoButtonColor, b.Text = k.name, false, ""
		b.Size, b.Position = UDim2.fromOffset(72, 72), UDim2.fromOffset((i - 1) * 80, 30)
		b.BackgroundColor3, b.BackgroundTransparency = Color3.fromRGB(14, 13, 15), 0.15
		local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 10) c.Parent = b
		local st = Instance.new("UIStroke") st.Color, st.Thickness, st.Transparency, st.ApplyStrokeMode = ACCENT, 1.5, 0.45, Enum.ApplyStrokeMode.Border st.Parent = b
		local key = Instance.new("TextLabel")
		key.BackgroundTransparency, key.Size, key.Position, key.Font, key.TextSize, key.TextColor3 = 1, UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 8), Enum.Font.GothamBlack, 26, ACCENT
		key.Text = k.key.Name
		key.Parent = b
		local nm = Instance.new("TextLabel")
		nm.BackgroundTransparency, nm.Size, nm.Position, nm.Font, nm.TextSize, nm.TextColor3 = 1, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 46), Enum.Font.BuilderSansBold, 14, Color3.fromRGB(214, 210, 204)
		nm.Text = k.name
		nm.Parent = b
		local sc = Instance.new("UIScale") sc.Parent = b
		local function press(on)
			if k.what == "reset" then
				if on then resetting = true end
			else
				held[k.what] = if on then k.dir else (if held[k.what] == k.dir then nil else held[k.what])
			end
			TweenService:Create(sc, TweenInfo.new(if on then 0.08 else 0.22, if on then Enum.EasingStyle.Quad else Enum.EasingStyle.Back), { Scale = if on then 0.9 else 1 }):Play()
			st.Transparency = if on then 0 else 0.45
			b.BackgroundTransparency = if on then 0 else 0.15
		end
		b.InputBegan:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then press(true) end
		end)
		b.InputEnded:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then press(false) end
		end)
		buttons[k] = press
		b.Parent = box
	end
	hud.Parent = me:WaitForChild("PlayerGui")
end
local function dropHud()
	if hud then hud:Destroy() hud, readout, buttons = nil, nil, nil end
	table.clear(held)
end

UIS.InputBegan:Connect(function(io, gp)
	if not mine then return end
	for _, k in D.KEYS do
		if io.KeyCode == k.key or io.KeyCode == k.pad then
			if gp and io.UserInputType == Enum.UserInputType.Keyboard then return end
			if buttons then buttons[k](true) end
			return
		end
	end
	if gp then return end
	if io.UserInputType == Enum.UserInputType.MouseButton1 or io.KeyCode == Enum.KeyCode.ButtonR2 then
		REMOTE:FireServer("Atk", "M1")
	elseif io.UserInputType == Enum.UserInputType.MouseButton2 or io.KeyCode == Enum.KeyCode.ButtonL2 then
		REMOTE:FireServer("Atk", "M2")
	end
end)
UIS.InputEnded:Connect(function(io)
	if not mine then return end
	for _, k in D.KEYS do
		if (io.KeyCode == k.key or io.KeyCode == k.pad) and buttons then buttons[k](false) end
	end
end)

RunService.PreRender:Connect(function(dt)
	if mine and not hud then buildHud() elseif not mine and hud then dropHud() end
	if mine then
		local s = mine
		local changed = false
		local boost = if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) then D.BOOST else 1
		for _, what in { "L", "W" } do
			holdT[what] = if held[what] then holdT[what] + dt else 0
		end
		local function accel(what) return (0.4 + D.ACCEL * math.min(holdT[what], 3) ^ 2) * boost end
		if held.L then
			local nL = math.clamp(s.L + held.L * (D.RATE.L + s.L * D.GROW) * accel("L") * dt, D.LIMIT.L[1], D.LIMIT.L[2])
			changed = changed or nL ~= s.L
			s.L = nL
		end
		if held.W then
			local nW = math.clamp(s.W * D.RATE.W ^ (held.W * accel("W") * dt), D.LIMIT.W[1], D.LIMIT.W[2])
			changed = changed or nW ~= s.W
			s.W = nW
		end
		if resetting then -- R: glide back to the drawn size
			local k = 1 - math.exp(-14 * dt)
			s.L += (D.REST.L - s.L) * k
			s.W += (D.REST.W - s.W) * k
			changed = true
			if math.abs(s.L - D.REST.L) < 0.02 and math.abs(s.W - D.REST.W) < 0.002 then s.L, s.W, resetting = D.REST.L, D.REST.W, false end
		end
		if changed then dirty = true end
		local now = os.clock()
		if dirty and (now - sendAt > 1 / 15 or not (held.L or held.W or resetting)) then
			sendAt, dirty = now, false
			REMOTE:FireServer("Size", s.L, s.W)
		end
		-- the grinding of stone while it changes
		if changed and not s.grind then
			s.grind = sound("grind", s.capB, 1)
			s.grind.Looped = true
		elseif not changed and s.grind then
			s.grind:Destroy()
			s.grind = nil
		end
		if s.grind then s.grind.PlaybackSpeed = 0.9 + 0.25 * D.speedOf(s.L, s.W) end
		if readout then
			readout.Text = string.format(if s.L < 100 then "LENGTH %.1f  ·  THICK ×%.2f  ·  SPEED %d%%  ·  SHIFT = FASTER" else "LENGTH %.0f  ·  THICK ×%.2f  ·  SPEED %d%%  ·  SHIFT = FASTER", s.L, s.W, math.floor(D.speedOf(s.L, s.W) * 100 + 0.5))
		end
	end
	for _, set in SETS do place(set, dt) end
end)
