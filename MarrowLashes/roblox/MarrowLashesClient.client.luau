-- MarrowLashesClient: moves every worn set of tendrils on this client.
-- Each joint is a small spring on its DIRECTION, in world space, weaker towards the tip: turning whips them, stopping makes
-- them swing through. Standing = slow sway round the rest pose. Moving = the wind of the run pushes them back, more towards
-- the tip, with a flutter that travels outwards and gusts that differ per tendril.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local M = require(RS:WaitForChild("MarrowLashes"):WaitForChild("LashMotion"))
local player = Players.LocalPlayer
local N, TOP, FAR = M.BONES, 44, 170
local SETS = {}

local function setup(m)
	local char = m.Parent
	if SETS[m] or not (char and char:IsDescendantOf(workspace)) then return end
	local set = { char = char, at = m:GetAttribute("OutAt") or 0, v = 0, arms = {}, t = 0, joints = {} }
	local k = 0
	for _, n in { "UR", "UL", "LR", "LL" } do
		local p = m:WaitForChild(n, 5)
		if not p then return end
		local bones, seg, b = {}, {}, p:WaitForChild("B00", 5)
		while b do
			table.insert(bones, b)
			local c = b:FindFirstChild(("B%02d"):format(#bones))
			if c then seg[#bones] = c.CFrame.Position.Magnitude end
			b = c
		end
		if #bones < N then return end
		seg[N] = seg[N - 1]
		local key = n:sub(1, 1)
		local a = { part = p, bones = bones, seg = seg, side = if n:sub(2, 2) == "R" then 1 else -1, rest = {}, run = {}, dir = {}, vel = {}, phase = k * 1.7, socket = M.SOCKET[n], sa = p:FindFirstChildOfClass("SurfaceAppearance") }
		for i = 1, N do
			local s = (i - 0.5) / N
			local r, q = M.dir(M.REST[key], s), M.dir(M.RUN[key], s)
			a.rest[i], a.run[i] = Vector3.new(r.X * a.side, r.Y, r.Z), Vector3.new(q.X * a.side, q.Y, q.Z)
			a.vel[i] = Vector3.zero
		end
		a.pose = {}
		for pn, pk in M.POSE do
			a.pose[pn] = {}
			for i = 1, N do
				local r = M.dir(pk[key], (i - 0.5) / N)
				a.pose[pn][i] = Vector3.new(r.X * a.side, r.Y, r.Z)
			end
		end
		k += 1
		table.insert(set.arms, a)
	end
	local function act()
		local n, at = string.match(m:GetAttribute("Act") or "", "^(%a+)|([%d%.]+)$")
		if n then set.act, set.actAt = n, tonumber(at) end
	end
	m:GetAttributeChangedSignal("Act"):Connect(act)
	SETS[m] = set
end
CS:GetInstanceAddedSignal("MarrowLashes"):Connect(function(m) task.spawn(setup, m) end)
CS:GetInstanceRemovedSignal("MarrowLashes"):Connect(function(m) SETS[m] = nil end)
for _, m in CS:GetTagged("MarrowLashes") do task.spawn(setup, m) end

local function solve(set, torso, root, hum, dt, grow)
	local vel = root.AssemblyLinearVelocity
	local speed = vel.Magnitude
	set.v += (math.clamp(speed / TOP, 0, 1.25) - set.v) * math.min(1, dt * 7)
	set.t += dt
	local v, t = math.min(set.v, 1), set.t
	local frame = root.CFrame.Rotation
	local wind = if speed > 1 then -vel.Unit else frame:VectorToWorldSpace(Vector3.zAxis)
	local back = torso.CFrame * CFrame.new(0, M.UP, torso.Size.Z / 2)
	local floor = root.Position.Y - root.Size.Y / 2 - hum.HipHeight + 0.22
	local grounded = hum.FloorMaterial ~= Enum.Material.Air
	local mid = root.Position
	for ai, a in set.arms do
		local pos = back * a.socket
		local up = back.UpVector
		local parent = a.part.CFrame
		local prev
		local gust = 0.75 + 0.5 * math.noise(t * 1.3, ai * 7.3)
		local pa, pb, px, pk
		if set.act then pa, pb, px, pk = M.clip(set.act, workspace:GetServerTimeNow() - set.actAt - (ai - 1) * 0.035) end -- the four go one after another
		for i = 1, N do
			local s = (i - 0.5) / N
			local e = M.smooth(0, 0.8, s)
			-- idle: a slow wave that travels to the tip
			local calm = 1 - 0.85 * v
			local w1 = math.sin(t * 1.25 + a.phase - s * 4.2) * 0.30 * e * calm
			local w2 = math.sin(t * 0.9 + a.phase * 1.3 - s * 4.8 + 1) * 0.22 * e * calm
			local d = frame:VectorToWorldSpace(a.rest[i]:Lerp(a.run[i], M.smooth(0.02, 0.55, v)))
			-- wind: pushes harder towards the tip, flutters faster the faster you go
			if v > 0.02 then
				d = d:Lerp(wind, 0.62 * v * M.smooth(0.1, 0.75, s) * gust)
				local side = wind:Cross(Vector3.yAxis)
				side = if side.Magnitude > 0.1 then side.Unit else frame.RightVector
				local f = (0.03 + 0.24 * e) * v
				local ph = t * (9 + 5 * v) + a.phase * 2 - s * 7.5
				d += side * math.sin(ph) * f + Vector3.yAxis * math.sin(ph * 0.83 + 1.1) * f * 0.8
				d += Vector3.yAxis * math.noise(t * 2.1, ai * 3.1, s * 1.5) * 0.35 * v * e
			end
			d = CFrame.fromAxisAngle(Vector3.yAxis, w1) * CFrame.fromAxisAngle(frame.RightVector, w2) * d
			d = d.Unit
			local stiff = 1
			if px then -- an animation pose on top of the normal movement
				local from = if pa then frame:VectorToWorldSpace(a.pose[pa][i]) else d
				local to = if pb then frame:VectorToWorldSpace(a.pose[pb][i]) else d
				d = (from:Lerp(to, px) + d * 1e-3).Unit
				stiff = pk
			end
			-- spring on the direction
			local cur = a.dir[i]
			if not cur then
				cur = frame:VectorToWorldSpace(Vector3.new(0.25 * a.side, if a.socket.Y > 0 then 0.35 else -0.2, 1)).Unit
			end
			local k = (190 - 150 * s) * stiff
			local acc = (d - cur) * k - a.vel[i] * (2 * math.sqrt(k) * (if stiff > 1 then 0.6 else 0.42))
			a.vel[i] += acc * dt
			cur += a.vel[i] * dt
			cur = cur.Unit
			-- no kinks between neighbours
			if prev then
				local dot = math.clamp(prev:Dot(cur), -1, 1)
				local ang = math.acos(dot)
				if ang > 0.5 then
					local ax = prev:Cross(cur)
					cur = if ax.Magnitude > 1e-3 then CFrame.fromAxisAngle(ax.Unit, 0.5) * prev else prev
				end
			end
			-- keep off the floor and out of the body
			local len = a.seg[i] * grow
			local out = cur
			if grounded then
				local dip = floor - (pos.Y + out.Y * len)
				if dip > 0 then out = (out + Vector3.yAxis * (dip / math.max(len, 0.05))).Unit end
			end
			if s > 0.2 then
				local rel = pos - mid
				local flat = rel * Vector3.new(1, 0, 1)
				if rel.Y > -1.2 and rel.Y < 2.6 and flat.Magnitude < 1.45 and flat.Magnitude > 0.05 then
					out = (out + flat.Unit * (1.45 - flat.Magnitude) * 0.9).Unit
				end
			end
			a.dir[i] = cur
			-- carry the back of the tendril along the curve
			if prev then
				local ax = prev:Cross(out)
				if ax.Magnitude > 1e-4 then up = CFrame.fromAxisAngle(ax.Unit, math.asin(math.clamp(ax.Magnitude, -1, 1))) * up end
			end
			local z = (up - out * up:Dot(out))
			z = if z.Magnitude > 1e-3 then z.Unit else frame.LookVector
			local x = out:Cross(z)
			local cf = CFrame.fromMatrix(pos, x, out, z)
			local bone = a.bones[i]
			bone.Transform = (parent * bone.CFrame):Inverse() * cf
			parent = cf
			pos += out * len
			prev, up = out, z
		end
	end
end

-- the runner: lean into it, arms swept back (added on top of the normal animations)
local function joint(set, name)
	local j = set.joints[name]
	if j and j.obj.Parent then return j end
	local obj = set.char:FindFirstChild(name, true)
	if not (obj and (obj:IsA("Motor6D") or obj:IsA("AnimationConstraint"))) then return nil end
	local fr = if obj:IsA("Motor6D") then obj.C0.Rotation else obj.Attachment0.CFrame.Rotation
	j = { obj = obj, fr = fr, inv = fr:Inverse() }
	set.joints[name] = j
	return j
end
local function baseOf(j)
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then cur = j.base end
	j.base = cur
	return cur
end
local function write(j, cf)
	j.obj.Transform = cf
	j.wrote = j.obj.Transform
end
local rad = math.rad
local function body(set, hum)
	local w = M.smooth(0.35, 0.95, set.v)
	if hum.FloorMaterial == Enum.Material.Air then w *= 0.5 end
	set.bw = (set.bw or 0) + (w - (set.bw or 0)) * 0.15
	w = set.bw
	if w < 0.01 then return end
	local wa, ne = joint(set, "Waist"), joint(set, "Neck")
	if wa then write(wa, (wa.inv * CFrame.Angles(rad(-20 * w), 0, 0) * wa.fr) * baseOf(wa)) end
	if ne then write(ne, (ne.inv * CFrame.Angles(rad(14 * w), 0, 0) * ne.fr) * baseOf(ne)) end
	for _, side in { "Right", "Left" } do
		local q = if side == "Right" then 1 else -1
		local sh, el = joint(set, side .. "Shoulder"), joint(set, side .. "Elbow")
		if sh and el then
			local bob = math.sin(set.t * 17 + q) * 3
			write(sh, baseOf(sh):Lerp(sh.inv * CFrame.Angles(0, 0, rad(16 * q)) * CFrame.Angles(rad(-34 + bob), 0, 0) * sh.fr, 0.8 * w))
			write(el, baseOf(el):Lerp(el.inv * CFrame.Angles(rad(16), 0, 0) * el.fr, 0.8 * w))
		end
	end
end

RunService.PreSimulation:Connect(function(dt)
	dt = math.min(dt, 1 / 20)
	local now, cam = workspace:GetServerTimeNow(), workspace.CurrentCamera.CFrame.Position
	for m, set in SETS do
		local root, torso, hum = set.char:FindFirstChild("HumanoidRootPart"), set.char:FindFirstChild("LowerTorso"), set.char:FindFirstChildOfClass("Humanoid")
		if not m.Parent then
			SETS[m] = nil
		elseif root and torso and hum and (root.Position - cam).Magnitude < FAR then
			local g = math.clamp((now - set.at) / 0.6, 0, 1)
			local grow = math.max(0.03, 1 + 2.4 * (g - 1) ^ 3 + 1.4 * (g - 1) ^ 2) -- bursts out, slight overshoot
			local steps = if dt > 1 / 45 then 2 else 1
			for _ = 1, steps do solve(set, torso, root, hum, dt / steps, grow) end
			body(set, hum)
			local pulse = 1.05 + 0.45 * math.sin(set.t * (3.2 + 4 * set.v)) ^ 2 -- the veins beat faster on the run
			for _, a in set.arms do
				if a.sa then a.sa.EmissiveStrength = pulse end
			end
		end
	end
	-- a little more view at full speed, only for yourself
	local mine
	for _, set in SETS do if set.char == player.Character then mine = set end end
	local c = workspace.CurrentCamera
	if c.CameraType == Enum.CameraType.Custom then
		if mine then
			c.FieldOfView = 70 + 10 * M.smooth(0.3, 1, mine.v)
			mine.fov = true
			_G.LashFov = true
		elseif _G.LashFov then
			c.FieldOfView, _G.LashFov = 70, nil
		end
	end
end)

-- test hook (Studio): workspace attribute LashTest = "Strike" | "Coil" | "Guard" | "Slam" plays that clip on yourself
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("LashTest"):Connect(function()
		local n = string.match(workspace:GetAttribute("LashTest") or "", "^%a+")
		local m = player.Character and player.Character:FindFirstChild("Lashes")
		if m and n then m:SetAttribute("Act", n .. "|" .. workspace:GetServerTimeNow()) end
	end)
end
