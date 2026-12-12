-- RinKaguneClient: moves every worn kagune and its owner's body on this client, and reads the keys (M1 strikes, F shield).
-- Each joint is a small spring on its DIRECTION, in world space, weaker towards the tip: turning whips them, stopping makes
-- them swing through. Clips (KaguneMotion) are played on top, base first and tip last, so a strike runs out along the tendril.
-- The body stays low: a crouch on planted feet (leg IK), a loping run, and twitches that never quite stop.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local RunService = game:GetService("RunService")
local KIT = RS:WaitForChild("RinKagune")
local M = require(KIT:WaitForChild("KaguneMotion"))
local REMOTE = KIT:WaitForChild("Remote")
local Intro = require(KIT:WaitForChild("KaguneIntro"))
local player = Players.LocalPlayer
local N, TOP, FAR = M.BONES, 44, 170
local SETS = {}
local rad, smooth = math.rad, M.smooth
local puff

local SOUND = { swing = { 9120715547, 0.42, 0.4, 0.85 }, heavy = { 132239386768492, 0.04, 0.4, 0.8 }, up = { 9114374973, 0.34, 0.4, 0.75 }, block = { 79476956608476, 0, 0.5, 0.8 }, thud = { 82235785832022, 0, 0.4, 0.8 } }
local function sound(part, name)
	local b = SOUND[name]
	local s = Instance.new("Sound")
	s.SoundId, s.TimePosition, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance = "rbxassetid://" .. b[1], b[2], b[3], b[4] * (0.94 + math.random() * 0.12), 120
	s.Parent = part
	s:Play()
	task.delay(2.5, s.Destroy, s)
end
local function play(set, name, at)
	set.act, set.actAt = name, at or workspace:GetServerTimeNow()
	local root = set.char:FindFirstChild("HumanoidRootPart")
	if root then
		if name == "Shield" then sound(root, "up")
		elseif name == "A4" then task.delay(0.42, sound, root, "heavy")
		elseif name == "AirSlam" then task.delay(0.28, sound, root, "heavy")
		elseif name == "Launch" then sound(root, "up")
		elseif M.ACTS[name] then task.delay(0.15, sound, root, "swing") end
	end
end

local function setup(m)
	local char = m.Parent
	if SETS[m] or not (char and char:IsDescendantOf(workspace)) then return end
	local set = { char = char, at = m:GetAttribute("OutAt") or 0, v = 0, arms = {}, t = 0, joints = {}, flash = 0, fidget = 6 + math.random() * 5, fall = 0, w = { idle = 0, run = 0, clip = 0, low = 0, move = 0, walk = 0 }, gait = 0, dash = 0, cyc = 0, bank = 0, brake = 0 }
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
		local len = 0
		for _, l in seg do len += l end
		local a = { len = len, name = n, part = p, bones = bones, seg = seg, side = if n:sub(2, 2) == "R" then 1 else -1, dir = {}, vel = {}, phase = k * 1.7, socket = M.SOCKET[n], sa = p:FindFirstChildOfClass("SurfaceAppearance"), pose = {}, str = 1, strV = 0 }
		a.stretch = {}
		for pn, pk in M.POSE do a.pose[pn], a.stretch[pn] = M.resolve(pk, n, len) end
		a.rest, a.run = a.pose.Rest, a.pose.Run
		for i = 1, N do a.vel[i] = Vector3.zero end
		k += 1
		table.insert(set.arms, a)
	end
	local rp = m:FindFirstChild("Root")
	if rp then set.rootPart, set.rootSize = rp, rp.Size end
	-- floor to knee and the length of the thigh, for kneeling
	local function att(part, n) local p = char:FindFirstChild(part) local x = p and p:FindFirstChild(n) return x and x.Position.Y or 0, p end
	local lk, ll = att("LeftLowerLeg", "LeftKneeRigAttachment")
	local la = att("LeftLowerLeg", "LeftAnkleRigAttachment")
	local fa, ft = att("LeftFoot", "LeftAnkleRigAttachment")
	local uh, uk = att("LeftUpperLeg", "LeftHipRigAttachment"), att("LeftUpperLeg", "LeftKneeRigAttachment")
	set.kneel = if ll and ft then math.max(0, (lk - la) + fa + ft.Size.Y / 2 - ll.Size.Z * 0.46) + (uh - uk) * 0.02 else 0.7
	set.leg = if ll and ft then { math.max(uh - uk, 0.2), math.max(lk - la, 0.2) } else { 0.8, 0.8 }
	set.ray = RaycastParams.new()
	set.ray.FilterType, set.ray.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { char }
	SETS[m] = set
	local troot, ttorso = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("LowerTorso")
	if m:GetAttribute("Intro") and troot and ttorso and workspace:GetServerTimeNow() - set.at < M.INTRO then
		play(set, "Intro", set.at)
		Intro.begin(set, m, troot, ttorso, char == player.Character)
		m.Destroying:Connect(function() Intro.finish(set) end)
	else
		play(set, "Release", set.at + 0.02)
	end
	m:GetAttributeChangedSignal("Act"):Connect(function()
		local n, at = string.match(m:GetAttribute("Act") or "", "^(%w+)|([%d%.]+)$")
		if not n then return end
		if set.char == player.Character and set.mineAt and os.clock() - set.mineAt < 0.6 and set.act == n then return end -- already playing: pressed here
		play(set, n, tonumber(at))
	end)
	local function block()
		local on = m:GetAttribute("Block") == true
		if set.char == player.Character and set.want ~= nil and set.want ~= on then return end -- our own newer press wins
		set.block = on
	end
	m:GetAttributeChangedSignal("Block"):Connect(block)
	block()
	m:GetAttributeChangedSignal("BlockHit"):Connect(function()
		set.hit = 1
		set.flash = 1
		set.parry, set.parryAt = (set.parry or 0) % 4 + 1, workspace:GetServerTimeNow() -- one of the four lashes out and knocks it aside, a different one each time
		local root = set.char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		sound(root, "block")
		sound(root, "thud")
		local back = -root.CFrame.LookVector
		for _, a in set.arms do -- the whole shield is driven back and springs out again
			for i = 1, N do
				local s = i / N
				a.vel[i] += (back + Vector3.yAxis * (math.random() - 0.5)) * 13 * smooth(0.25, 0.7, s)
			end
			a.strV -= 1.6
		end
		if set.char == player.Character then
			root.AssemblyLinearVelocity += back * M.BLOCK.push
			set.kick = 1
		end
	end)
	m:GetAttributeChangedSignal("InAt"):Connect(function()
		set.inAt = m:GetAttribute("InAt")
		Intro.finish(set)
	end)
	m:GetAttributeChangedSignal("Hit"):Connect(function() -- hitstop: the strike hangs for a moment
		local now = workspace:GetServerTimeNow()
		local d = if set.act == "A4" or set.act == "AirSlam" then 0.11 else 0.06
		set.frozen, set.actAt = now + d, (set.actAt or now) + d
		set.flash = math.max(set.flash, 0.5)
	end)
end
CS:GetInstanceAddedSignal("RinKagune"):Connect(function(m) task.spawn(setup, m) end)
CS:GetInstanceRemovedSignal("RinKagune"):Connect(function(m)
	local set = SETS[m]
	if set then
		Intro.finish(set)
		for _, j in set.joints do -- leave no joint bent: the normal animation may not move all of them
			if j.obj.Parent and j.wrote and j.obj.Transform == j.wrote then j.obj.Transform = j.base end
		end
	end
	SETS[m] = nil
end)
for _, m in CS:GetTagged("RinKagune") do task.spawn(setup, m) end

-- dust: streaks kicked back along the ground and a low puff, in the colour of the floor
local puffs
local function seq(...)
	local t = {}
	for _, k in { ... } do table.insert(t, NumberSequenceKeypoint.new(k[1], k[2], k[3] or 0)) end
	return NumberSequence.new(t)
end
function puff(at, fwd, n, size)
	if not (puffs and puffs.Parent) then
		puffs = Instance.new("Part")
		puffs.Name, puffs.Anchored, puffs.CanCollide, puffs.CanQuery, puffs.CanTouch, puffs.Transparency, puffs.Size = "KaguneDust", true, false, false, false, 1, Vector3.one
		puffs.Parent = workspace
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { puffs }
	for _, p in Players:GetPlayers() do if p.Character then table.insert(skip, p.Character) end end
	params.FilterDescendantsInstances = skip
	local hit = workspace:Raycast(at + Vector3.new(0, 2, 0), Vector3.new(0, -9, 0), params)
	if not hit then return end
	local col = if hit.Instance:IsA("Terrain") then workspace.Terrain:GetMaterialColor(hit.Material) else hit.Instance.Color
	col = col:Lerp(Color3.fromRGB(196, 182, 164), 0.8)
	local a = Instance.new("Attachment")
	a.WorldCFrame = CFrame.lookAlong(hit.Position + hit.Normal * 0.15, (-fwd + hit.Normal * 0.35).Unit) * CFrame.Angles(-math.pi / 2, 0, 0)
	a.Parent = puffs
	local function em(props)
		local e = Instance.new("ParticleEmitter")
		e.Enabled, e.LightEmission, e.LightInfluence, e.Color = false, 0, 0.45, ColorSequence.new(col)
		for k, v in props do e[k] = v end
		e.Parent = a
		return e
	end
	local grit = em({ Texture = "rbxassetid://73763954273175", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Orientation = Enum.ParticleOrientation.VelocityParallel, Lifetime = NumberRange.new(0.28, 0.5), Speed = NumberRange.new(18 * size, 36 * size), SpreadAngle = Vector2.new(30, 9), Drag = 5,
		Size = seq({ 0, 0.5 * size }, { 0.4, 1.7 * size }, { 1, 2.4 * size }), Squash = seq({ 0, 1.4 }, { 1, 0.5 }), Transparency = seq({ 0, 0.15 }, { 0.5, 0.5 }, { 1, 1 }) })
	local low = em({ Texture = "rbxassetid://73763954273175", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Lifetime = NumberRange.new(0.55, 0.95), Speed = NumberRange.new(5 * size, 13 * size), SpreadAngle = Vector2.new(60, 22), Drag = 4, Acceleration = Vector3.new(0, 2, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		Size = seq({ 0, 0.8 * size }, { 0.35, 2.4 * size }, { 1, 3.4 * size }), Transparency = seq({ 0, 0.25 }, { 0.4, 0.5 }, { 1, 1 }) })
	grit:Emit(math.ceil(n * 0.7))
	low:Emit(math.ceil(n * 0.5))
	game:GetService("Debris"):AddItem(a, 1.4)
end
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
	local clip = set.act and M.CLIPS[set.act]
	local now = workspace:GetServerTimeNow()
	local T = if clip then now - set.actAt else 0
	if set.frozen and now < set.frozen then T += now - set.frozen + (if set.act == "A4" or set.act == "AirSlam" then 0.11 else 0.06) T = math.max(T, 0) end
	local intro = set.act == "Intro"
	local thrash = if intro then 0.5 * smooth(4.7, 6, T) * (1 - smooth(6.15, 6.25, T)) + 0.85 * smooth(6.3, 6.5, T) * (1 - smooth(6.8, 7.5, T)) else 0
	local lively = if clip then 1 else 0
	local tense = if set.act == "Shield" then 1 else 0
	local over = clip ~= nil
	local flatV = vel * Vector3.new(1, 0, 1)
	local going = grounded and flatV.Magnitude > 2 and not clip
	set.gait += ((if going then 1 else 0) - set.gait) * math.min(1, dt * (if going then 7 else 10))
	local fast = smooth(0.35, 0.95, set.v)
	local fwd = if flatV.Magnitude > 2 then flatV.Unit else frame.LookVector
	set.fwd = (set.fwd or fwd):Lerp(fwd, math.min(1, dt * 10))
	local rightV = set.fwd:Cross(Vector3.yAxis)
	local ST, RU, UP = M.STEP.walk, M.STEP.run, M.STEP.runUpper
	local upw = smooth(0.45, 0.8, set.v) -- the upper pair joins in when running
	for ai, a in set.arms do
		local pos = back * a.socket
		-- stepping: the tip lands ahead, stays where it is while the body passes over it, leaves behind and swings through
		local upper = ai <= 2
		local gw = set.gait * (if upper then upw else 1)
		local function sv(n) return if upper then UP[n] else ST[n] + (RU[n] - ST[n]) * fast end
		local gd, gs, stance
		if gw > 0.02 and grow > 0.95 then
			local duty = sv("duty")
			local ph = (set.cyc + (if (a.side > 0) == upper then 0.5 else 0)) % 1 -- diagonal pairs together
			local F, B, lift, pull = sv("ahead"), sv("behind"), 0, 0
			local f
			stance = ph < duty
			if stance then
				f = F - (F + B) * ph / duty
			else
				local z = (ph - duty) / (1 - duty)
				f = -B + (F + B) * smooth(0, 1, z)
				lift = math.sin(z * math.pi) ^ 0.8 * sv("lift")
				pull = math.sin(z * math.pi)
			end
			local tip = Vector3.new(root.Position.X, 0, root.Position.Z) + set.fwd * f + rightV * a.side * (sv("wide") - 0.5 * pull)
			local gy = floor
			if stance then
				a.gy = a.gy or floor
				local hit = workspace:Raycast(Vector3.new(tip.X, root.Position.Y + 1.5, tip.Z), Vector3.new(0, -8, 0), set.ray)
				if hit then a.gy += (hit.Position.Y + 0.12 - a.gy) * math.min(1, dt * 20) else a.gy += (floor - a.gy) * math.min(1, dt * 20) end
				gy = a.gy
			else
				gy = a.gy or floor
			end
			tip = Vector3.new(tip.X, gy + lift, tip.Z)
			local out = rightV * a.side
			local knee = if upper then 3.6 else 3.4 - 0.4 * fast -- how high the bend stands over the hips
			local p1 = pos + out * 2.4 - set.fwd * (if upper then 0.2 else 0.9) + Vector3.yAxis * knee * (if upper then 0.95 else 0.75)
			local p2 = tip + out * (0.5 - 0.9 * pull * fast) - set.fwd * (if upper then 0.9 else 0.3 + 0.6 * pull - 1.2 * fast) + Vector3.yAxis * (knee * (if upper then 0.9 else 0.95) + 0.4)
			local pts, acc, total = { pos }, { 0 }, 0
			for k = 1, 20 do
				local u = k / 20
				local q = (1 - u) ^ 3 * pos + 3 * (1 - u) ^ 2 * u * p1 + 3 * (1 - u) * u * u * p2 + u ^ 3 * tip
				total += (q - pts[k]).Magnitude
				pts[k + 1], acc[k + 1] = q, total
			end
			gd = {}
			local k, last = 1, pos
			for i = 1, N do
				local l = total * i / N
				while k < 20 and acc[k + 1] < l do k += 1 end
				local q = pts[k]:Lerp(pts[k + 1], math.clamp((l - acc[k]) / math.max(acc[k + 1] - acc[k], 1e-4), 0, 1))
				local dq = q - last
				gd[i] = if dq.Magnitude > 1e-4 then dq.Unit else Vector3.yAxis
				last = q
			end
			gs = math.clamp(total / a.len, 0.75, 1.9)
			if stance and a.was == false and gw > 0.8 then -- a tip comes down
				if fast > 0.5 and not upper then puff(tip, set.fwd, 2, 0.6) end
			end
			a.was = stance
		end
		local up = back.UpVector
		local parent = a.part.CFrame
		local prev
		local gust = 0.75 + 0.5 * math.noise(t * 1.3, ai * 7.3)
		-- an occasional single twitch while standing
		local tw = math.max(0, math.noise(t * 0.8, ai * 11.7) - 0.2) * 5
		local strTo = 1
		local g1, g2 = 1 + 0.9 * math.noise(t * 0.4, ai * 5.9), 1 + 0.9 * math.noise(t * 0.36, ai * 8.3 + 40)
		for i = 1, N do
			local s = (i - 0.5) / N
			local e = smooth(0, 0.8, s)
			-- idle: a slow wave that travels to the tip
			local calm = 1 - 0.85 * v
			-- two waves of different speed run out along it, each swelling and fading by itself, and the last third curls and uncurls
			local w1 = (math.sin(t * 1.15 + a.phase - s * 5.4) * 0.30 * g1 + math.sin(t * 1.9 + a.phase * 2.1 - s * 8.5) * 0.10 * g2 + math.sin(t * 19 - s * 10) * 0.16 * tw) * e * calm
			local w2 = (math.sin(t * 0.95 + a.phase * 1.3 - s * 5 + 1) * 0.28 * g2 + math.sin(t * 1.55 + a.phase * 1.7 - s * 7.5) * 0.10 * g1 + math.sin(t * 0.7 + a.phase * 2.3) * 0.42 * smooth(0.55, 1, s)) * e * calm
			local d = frame:VectorToWorldSpace(a.rest[i]:Lerp(a.run[i], smooth(0.02, 0.55, v)))
			-- wind: pushes harder towards the tip, flutters faster the faster you go
			if v > 0.02 then
				d = d:Lerp(wind, 0.62 * v * smooth(0.1, 0.75, s) * gust)
				local side = wind:Cross(Vector3.yAxis)
				side = if side.Magnitude > 0.1 then side.Unit else frame.RightVector
				local f = (0.02 + 0.12 * e) * v -- (the steps move it now)
				local ph = t * (9 + 5 * v) + a.phase * 2 - s * 7.5
				d += side * math.sin(ph) * f + Vector3.yAxis * math.sin(ph * 0.83 + 1.1) * f * 0.8
				d += Vector3.yAxis * math.noise(t * 2.1, ai * 3.1, s * 1.5) * 0.35 * v * e
			end
			d = CFrame.fromAxisAngle(Vector3.yAxis, w1) * CFrame.fromAxisAngle(frame.RightVector, w2) * d
			-- the upper pair answers every step: a bend that runs out to the tip, left and right in turn
			if set.gait > 0.02 and ai <= 2 and upw < 0.98 then
				local st = set.cyc * math.pi * 2 + (if a.side > 0 then math.pi else 0) - s * 4.5
				d += (frame.RightVector * math.sin(st) * 0.26 + Vector3.yAxis * math.sin(st * 2 + 0.7) * 0.16) * e * set.gait * (1 - upw)
			end
			d = d.Unit
			local stiff = 1
			if gd then
				d = (d:Lerp(gd[i], gw) + d * 1e-3).Unit
				stiff = 1 + (5 + 5 * fast) * gw
			end
			if clip then
				-- base first, tip last; the four go a hair apart
				local pa, pb, px, pk = M.clip(set.act, T - (ai - 1) * 0.012, a.name, s)
				if px then
					over = false
					local ra, rb = pa and a.pose[pa], pb and a.pose[pb]
					local from = if ra then frame:VectorToWorldSpace(ra[i]) else d
					local to = if rb then frame:VectorToWorldSpace(rb[i]) else d
					if tense > 0 then -- a held shield is never quite still
						to += frame.UpVector * math.sin(t * 7 + a.phase - s * 6) * 0.03 + frame.RightVector * math.sin(t * 5.3 + a.phase * 2 - s * 5) * 0.03
					end
					d = (from:Lerp(to, px) + d * 1e-3).Unit
					stiff = math.max(pk, if gd and not pa and not pb then stiff else 0)
					-- a held pose is never a statue: the same waves run through it, less the harder it strikes
					local fl = math.clamp((4 - pk) / 2.6, 0, 1) * (1 - 0.85 * tense) * (if pa or pb then 1 else 0)
					if fl > 0.01 then
						local ground = (if M.PLANTED[pa] then 1 - px else 0) + (if M.PLANTED[pb] then px else 0)
						local amp = fl * (smooth(0.05, 0.7, s) * (1 - ground) + 0.55 * math.sin(math.pi * s) * ground)
						d = (d + frame.RightVector * (math.sin(t * 2.1 + a.phase - s * 6) * 0.30 + math.sin(t * 3.3 + a.phase * 1.9 - s * 9) * 0.09) * amp + (frame.UpVector * 0.8 + frame.LookVector * 0.6) * (math.sin(t * 1.7 + a.phase * 1.4 - s * 5.2) * 0.28) * amp).Unit
					end
					if thrash > 0 then
						d = (d + (frame.RightVector * math.noise(t * 5.5, ai * 4.1, s * 2.2) + Vector3.yAxis * math.noise(t * 6.1, ai * 7.7, s * 2.4) + frame.LookVector * math.noise(t * 5, ai * 2.3, s * 2)) * thrash * 1.6 * e).Unit
					end
					if tense > 0 and set.parry == ai then -- the parry
						local f = (now - set.parryAt) / 0.42 - s * 0.25
						if f > 0 and f < 1 then
							local w = math.sin(f ^ 0.7 * math.pi) * 0.9
							d = (d:Lerp(frame:VectorToWorldSpace(a.pose[if f < 0.3 then "Sweep1" else "Sweep2"][i]), w) + d * 1e-3).Unit
							stiff = 9
						end
					end
					if i == 8 then
						local sa, sb = ra and a.stretch[pa] or 1, rb and a.stretch[pb] or 1
						strTo = sa + (sb - sa) * px
					end
				end
			end
			-- spring on the direction
			local cur = a.dir[i]
			if not cur then
				cur = frame:VectorToWorldSpace(Vector3.new(0.25 * a.side, if a.socket.Y > 0 then 0.35 else -0.2, 1)).Unit
			end
			if prev and stiff < 2.2 then d = (d + prev * 0.22 * smooth(0.1, 0.5, s)).Unit end -- each joint follows the one before it
			local k = (if stiff > 2 then 190 - 82 * s else 165 - 135 * s) * stiff -- loose at the tip, so it trails behind
			local acc = (d - cur) * k - a.vel[i] * (2 * math.sqrt(k) * (if stiff > 2 then 0.62 elseif stiff > 1 then 0.5 else 0.4))
			a.vel[i] += acc * dt
			cur += a.vel[i] * dt
			cur = cur.Unit
			-- no kinks between neighbours
			if prev then
				local dot = math.clamp(prev:Dot(cur), -1, 1)
				local ang = math.acos(dot)
				local most = 0.5 + 0.32 * tense + 0.18 * lively
				if ang > most then
					local ax = prev:Cross(cur)
					cur = if ax.Magnitude > 1e-3 then CFrame.fromAxisAngle(ax.Unit, most) * prev else prev
				end
			end
			-- keep off the floor and out of the body
			local len = a.seg[i] * a.str * (0.035 + 0.965 * math.clamp(i - N * (1 - grow), 0, 1)) -- the tip leaves the body first; what is still inside is folded up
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
		if gs then strTo += (gs - 1) * gw * (if strTo == 1 then 1 else 0) end
		a.strV += ((strTo - a.str) * 320 - a.strV * 25) * dt
		a.str = math.clamp(a.str + a.strV * dt, 0.75, 2.4)
	end
	if clip and over and T > 0.1 then set.act = nil end
end

-- the body, added on top of the normal animations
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
local function add(set, name, rot, pos)
	local j = joint(set, name)
	if not j then return end
	local from = if j.stamp == set.t then j.wrote else baseOf(j) -- several layers in one frame add up
	j.stamp = set.t
	local n = (j.inv * rot * j.fr) * from
	write(j, if pos then CFrame.new(j.inv * pos) * n else n)
end
-- sets a joint outright (weight = how much of it), in the same frame as add()
local function put(set, name, rot, weight)
	local j = joint(set, name)
	if not j then return end
	local from = if j.stamp == set.t then j.wrote else baseOf(j)
	j.stamp = set.t
	write(j, from:Lerp(j.inv * rot * j.fr, weight))
end
-- twitches: each value snaps to a target, hangs there for a moment and drifts back
local TW = { "np", "ny", "nr", "wp", "wy", "wr", "Rp", "Re", "Lp", "Le" }
local function rnd(a, b) return a + math.random() * (b - a) end
local function sgn() return if math.random() < 0.5 then -1 else 1 end
local function twitch(set, dt, amt)
	local tw = set.tw
	if not tw then
		tw = { x = {}, v = {}, to = {}, till = {}, neck = 1, arm = 2, fit = 4, left = 0, shiver = 0 }
		for _, n in TW do tw.x[n], tw.v[n], tw.to[n], tw.till[n] = 0, 0, 0, 0 end
		set.tw = tw
	end
	local function kick(n, to, hold) tw.to[n], tw.till[n] = to, hold end
	tw.neck -= dt
	tw.arm -= dt
	tw.fit -= dt
	if tw.neck <= 0 then -- the head snaps over, sometimes several times in a row
		local s = sgn()
		kick("nr", rnd(10, 24) * s, rnd(0.08, 0.4))
		kick("ny", rnd(4, 20) * sgn(), rnd(0.08, 0.4))
		kick("np", rnd(-12, 8), rnd(0.06, 0.2))
		if tw.left > 0 then
			tw.left -= 1
			tw.neck = rnd(0.07, 0.13)
		else
			tw.left = if math.random() < 0.4 then math.random(2, 4) else 0
			tw.neck = rnd(0.6, 2)
		end
	end
	if tw.arm <= 0 then -- an arm jerks
		local n = if math.random() < 0.5 then "R" else "L"
		kick(n .. "p", rnd(8, 24) * sgn(), rnd(0.04, 0.1))
		kick(n .. "e", rnd(14, 42), rnd(0.05, 0.12))
		kick("wr", rnd(2, 6) * sgn(), 0.06)
		tw.arm = rnd(0.8, 2.4)
	end
	if tw.fit <= 0 then -- a shudder through the whole body and all four tendrils
		tw.shiver = 1
		kick("wp", rnd(-14, -7), 0.16)
		kick("wy", rnd(6, 14) * sgn(), 0.12)
		for _, a in set.arms do
			local d = Vector3.new(rnd(-1, 1), rnd(-0.2, 1), rnd(-1, 1))
			for i = 4, N do a.vel[i] += d * 9 * amt * (i / N) end
		end
		set.flash = math.max(set.flash, 0.4 * amt)
		tw.fit = rnd(3, 6)
	end
	tw.shiver = math.max(0, tw.shiver - dt * 1.7)
	for _, n in TW do
		tw.till[n] -= dt
		local held = tw.till[n] > 0
		local k = if held then 1300 else 70
		local to = if held then tw.to[n] else 0
		tw.v[n] += ((to - tw.x[n]) * k - tw.v[n] * 2 * math.sqrt(k) * (if held then 0.6 else 1)) * dt
		tw.x[n] += tw.v[n] * dt
	end
	local sh, t = tw.shiver * 5 + 0.7, set.t
	local o = {}
	for i, n in TW do o[n] = (tw.x[n] + math.noise(t * 19, i * 5.3) * sh) * amt end
	return o
end
-- one leg: where the ankle is under the hip (fwd, height over the rest position), bent with two-bone IK; the foot stays flat plus toe
local function leg(set, side, fwd, lift, drop, wide, out, pelvis, toe, weight)
	local a, b = set.leg[1], set.leg[2]
	local sg = if side == "Right" then 1 else -1
	local h = a + b - drop - lift
	local roll = math.atan2(wide, h)
	h = h / math.cos(roll)
	local d = math.clamp(math.sqrt(fwd * fwd + h * h), math.abs(a - b) + 0.05, (a + b) * 0.998)
	local knee = math.pi - math.acos(math.clamp((a * a + b * b - d * d) / (2 * a * b), -1, 1))
	local hip = math.atan2(fwd, h) + math.acos(math.clamp((a * a + d * d - b * b) / (2 * a * d), -1, 1))
	put(set, side .. "Hip", CFrame.Angles(-pelvis, 0, 0) * CFrame.Angles(0, 0, roll * sg) * CFrame.Angles(0, -out * sg, 0) * CFrame.Angles(hip, 0, 0), weight)
	put(set, side .. "Knee", CFrame.Angles(-knee, 0, 0), weight)
	put(set, side .. "Ankle", CFrame.Angles(knee - hip + toe, 0, 0) * CFrame.Angles(0, 0, -roll * sg), weight)
end
local function mixn(p, x) return p[1] + (p[2] - p[1]) * x end
local function body(set, root, hum, dt)
	local w = set.w
	local air = hum.FloorMaterial == Enum.Material.Air
	local k = math.min(1, dt * (if set.inAt then 16 else 9))
	local run = if set.inAt then 0 else smooth(0.35, 0.95, set.v) * (if air then 0.5 else 1) -- put away: the body straightens up
	w.run += (run - w.run) * k
	local still = (1 - smooth(0.02, 0.22, set.v)) * (if air then 0 else 1)
	w.idle += (still - w.idle) * k
	w.low += ((if air or hum.Sit or set.inAt then 0 else 1) - w.low) * k
	local flat = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	w.move += (smooth(0.8, 4, flat.Magnitude) - w.move) * k
	local fast = smooth(0.15, 0.95, set.v)
	local L = M.LOW
	local phase = set.cyc + flat.Magnitude / mixn(L.cycle, fast) * dt * (if flat:Dot(root.CFrame.LookVector) < -0.5 * flat.Magnitude then -1 else 1)
	set.cyc = phase % 1
	local turn = set.cyc * math.pi * 2
	local go = w.run * w.move
	w.walk += ((if air or set.inAt then 0 else w.move * (1 - w.run)) - w.walk) * k
	-- lean into turns, tip back on the brakes
	local yaw = root.AssemblyAngularVelocity.Y
	set.bank += (math.clamp(yaw * 2.2, -14, 14) * w.run - set.bank) * math.min(1, dt * 8)
	local dv = (set.v - (set.v0 or set.v)) / math.max(dt, 1e-3)
	set.v0 = set.v
	set.brake += (math.clamp(-dv * 9, -6, 16) - set.brake) * math.min(1, dt * 10)
	-- clip
	local q, c = M.IDLE, 0
	if set.act and M.BODY[set.act] then
		local b = M.body(set.act, workspace:GetServerTimeNow() - set.actAt)
		if b then q, c = b, 1 end
	end
	w.clip += (c - w.clip) * math.min(1, dt * (if c > w.clip then 22 else 9))
	if c > 0 then set.lastQ = q else q = set.lastQ or q end
	local x = w.clip
	local I, R = M.IDLE, M.RUNARMS
	local stand = w.low * (1 - w.run)
	local keep = x * q.cr * (1 - q.full) * stand -- how much of the hunch the strikes keep
	local KEEP = { wp = 0.5, np = 0.75, nr = 0.5 }
	local wk = w.walk * (1 - x)
	local function mixed(n) return (I[n] + (M.WALK[n] - I[n]) * w.walk) * stand * (1 - x) + q[n] * x + I[n] * (KEEP[n] or 0) * keep end
	local breath = (math.sin(set.t * 3.1) + 0.35 * math.sin(set.t * 6.2 + 1)) * 1.6 * stand * (1 - x) -- fast and shallow
	local tw = twitch(set, dt, if set.act == "Intro" then 0 else (M.TWITCH.idle * stand + M.TWITCH.run * w.run) * (1 - x) + M.TWITCH.clip * x)
	local cw = w.low * (1 - x + x * q.cr) * (1 - math.min(1, math.max(q.k, q.hang, q.up) * x)) -- the legs
	local pelvis = ((L.pelvis + (L.walkPelvis - L.pelvis) * wk) * (1 - w.run) + L.runPelvis * w.run) * cw
	local shake = (set.hit or 0) * 8 -- a blocked hit rocks the body back a little
	set.hit = math.max(0, (set.hit or 0) - dt * 4)
	local rs = 1 - 0.6 * x
	add(set, "Waist", CFrame.Angles(0, rad(mixed("wy") + tw.wy + math.sin(turn) * (3 * go + 6 * wk) * rs), 0) * CFrame.Angles(rad(mixed("wp") + breath + R.wp * w.run * rs + tw.wp + math.cos(turn * 2) * (1.5 * go + 1.6 * wk) * rs + set.brake * (1 - x) + shake), 0, 0) * CFrame.Angles(0, 0, rad(mixed("wr") + set.bank + tw.wr + math.sin(turn + 0.4) * (3 * go + 4.5 * wk) * rs)))
	add(set, "Neck", CFrame.Angles(0, rad(mixed("ny") + tw.ny - math.sin(turn) * (2 * go + 4 * wk) * rs), 0) * CFrame.Angles(rad(mixed("np") - 0.6 * breath + R.np * w.run * rs + tw.np - math.cos(turn * 2 + 0.6) * (1.5 * go + 2.5 * wk) * rs), 0, 0) * CFrame.Angles(0, 0, rad(mixed("nr") - set.bank * 0.6 + tw.nr + math.sin(turn - 1) * (2 * go + 5 * wk) * rs))) -- the head lolls
	for _, side in { "Right", "Left" } do
		local s = if side == "Right" then 1 else -1
		local n = side:sub(1, 1)
		local sh, el = joint(set, side .. "Shoulder"), joint(set, side .. "Elbow")
		if sh and el then
			local swing = math.sin(turn * 2 - 0.8 * s) * 3 -- running: they trail and flap a little
			local hang = math.sin(turn - 0.7 + (if s > 0 then 0 else math.pi - 0.3)) * 9 -- walking: they only hang and swing late
			local bob, bend = swing * go + hang * wk + tw[n .. "p"], tw[n .. "e"] + 4 * math.sin(turn * 2 + s) * go
			local function tgt(m) -- idle and run blended, then the clip
				local low = I[m] + (M.WALK[m] - I[m]) * w.walk
				low += (R[m] - low) * w.run
				return low + (q[m] - low) * x
			end
			local weight = math.max(0.92 * stand, 0.92 * w.run) * (1 - x) + x
			if weight > 0.01 then
				local rot = CFrame.Angles(0, rad(tgt(n .. "y") * s - q.wy * x), 0) * CFrame.Angles(0, 0, rad(tgt(n .. "r") * s)) * CFrame.Angles(rad(tgt(n .. "p") + bob + breath), 0, 0) * CFrame.Angles(0, rad(tgt(n .. "t") * s), 0)
				write(sh, baseOf(sh):Lerp(sh.inv * rot * sh.fr, weight))
				write(el, baseOf(el):Lerp(el.inv * CFrame.Angles(rad(math.max(0, tgt(n .. "e") + bend)), 0, 0) * el.fr, weight))
			end
		end
	end
	if set.act == "Intro" then -- rocking, then shaking
		local t = workspace:GetServerTimeNow() - set.actAt
		local rock = smooth(2, 2.6, t) * (1 - smooth(4.4, 4.6, t))
		local shiver = smooth(1.2, 2, t) * (1 - smooth(6.1, 6.2, t)) * (1 + 1.4 * smooth(4.6, 6, t))
		add(set, "Waist", CFrame.Angles(rad(math.sin(t * 5.2) * 5 * rock + math.noise(t * 22) * 5 * shiver), rad(math.noise(t * 20, 4) * 4 * shiver), rad(math.sin(t * 2.6) * 4 * rock)))
		add(set, "Neck", CFrame.Angles(rad(math.noise(t * 24, 9) * 8 * shiver), rad(math.noise(t * 25, 2) * 10 * shiver), 0))
	end
	if cw > 0.005 then -- the crouch and the steps
		local len = set.leg[1] + set.leg[2]
		local drop = len * ((L.drop + (L.walkDrop - L.drop) * wk) * (1 - w.run) + L.runDrop * w.run) + len * (L.bounce * go + 0.03 * wk) * math.cos(turn * 2 + 0.8) + 0.012 * breath + q.dip * x
		local lift = len * L.runUp * w.run * (1 + 0.16 * math.cos(turn * 2 + 1.2)) -- running: hung between the four tendrils
		add(set, "Root", CFrame.Angles(rad(pelvis), rad(math.sin(turn) * -2 * go), rad(math.sin(turn + 0.4) * 2 * go)), Vector3.new(0, (lift - drop * (1 - w.run)) * cw, 0))
		local duty, cycle = mixn(L.duty, fast), mixn(L.cycle, fast)
		for _, s in { "Left", "Right" } do
			local lame = if s == "Right" then L.limp else 1
			local p = (set.cyc + (if s == "Right" then 0.47 else 0)) % 1
			local reach = math.min(L.reach * len, cycle * duty / 2) * lame
			local f, up, toe
			if p < duty then
				f, up, toe = reach * (1 - 2 * p / duty), 0, -0.5 * smooth(0.6, 1, p / duty)
			else
				local z = (p - duty) / (1 - duty)
				f, up, toe = -reach * math.cos(z * math.pi), math.sin(z * math.pi) ^ 0.8 * len * mixn(L.lift, fast), -0.5 * (1 - z) ^ 1.5
			end
			local mv = w.move
			f = L.feet[s] * len * (1 - mv) + f * mv
			leg(set, s, f, up * mv, drop, L.wide * len * (1 - 0.7 * math.max(w.run, wk)), rad(L.kneesOut * (1 - math.max(w.run, 0.7 * wk))), rad(pelvis / math.max(cw, 0.05)), toe * mv - (if s == "Right" then 0.35 * (1 - mv) else 0),cw * (1 - w.run))
			if w.run > 0.01 then
				local R = L.runLegs
				local sw = math.sin(turn + (if s == "Right" then math.pi else 0)) * 7
				put(set, s .. "Hip", CFrame.Angles(-rad(pelvis / math.max(cw, 0.05)), 0, 0) * CFrame.Angles(0, 0, rad(if s == "Right" then 3 else -3)) * CFrame.Angles(rad(R.hip + sw + (if s == "Right" then 9 else 0)), 0, 0), cw * w.run)
				put(set, s .. "Knee", CFrame.Angles(rad(R.knee + (if s == "Right" then -12 else 0) - sw), 0, 0), cw * w.run)
				put(set, s .. "Ankle", CFrame.Angles(rad(R.ankle), 0, 0), cw * w.run)
			end
		end
	end
	local kn, hang, up = q.k * x, q.hang * x, q.up * x
	if kn > 0.005 or hang > 0.005 or up > 0.005 then
		for _, s in { "Left", "Right" } do
			local sg = if s == "Right" then 1 else -1
			add(set, s .. "Hip", CFrame.Angles(rad(12 * kn + (if sg > 0 then 10 else 2) * hang), 0, rad(7 * sg * kn)))
			add(set, s .. "Knee", CFrame.Angles(rad(-102 * kn - (if sg > 0 then 24 else 12) * hang), 0, 0))
			add(set, s .. "Ankle", CFrame.Angles(rad(-58 * kn - 24 * hang), 0, 0))
		end
		add(set, "Root", CFrame.identity, Vector3.new(0, up - set.kneel * kn, 0))
	end
	local st = q.st * x * w.idle * (1 - 0.65 * cw)
	if st > 0.01 then -- left foot forward, knees bent, hips down
		add(set, "LeftHip", CFrame.Angles(rad(30 * st), 0, rad(-5 * st)))
		add(set, "LeftKnee", CFrame.Angles(rad(-40 * st), 0, 0))
		add(set, "LeftAnkle", CFrame.Angles(rad(10 * st), 0, 0))
		add(set, "RightHip", CFrame.Angles(rad(-14 * st), 0, rad(7 * st)))
		add(set, "RightKnee", CFrame.Angles(rad(-22 * st), 0, 0))
		add(set, "RightAnkle", CFrame.Angles(rad(34 * st), 0, 0))
		add(set, "Root", CFrame.identity, Vector3.new(0, -0.24 * st, 0))
	end
end
-- what the set does by itself: leap, land, fidget, shield up and down
local function auto(set, root, hum, dt)
	local air = hum.FloorMaterial == Enum.Material.Air
	local vy = root.AssemblyLinearVelocity.Y
	local free = set.act == nil
	if set.act == "Intro" then
		if workspace:GetServerTimeNow() - set.actAt >= M.INTRO then set.act = nil end
		set.wasAir = air
		return
	end
	if set.act == "Launch" then -- the push: dust where the four tips dig in
		local T = workspace:GetServerTimeNow() - set.actAt
		if T >= M.DASH.push and T < M.DASH.push + 0.3 and set.dusted ~= set.actAt then
			set.dusted = set.actAt
			sound(root, "thud")
			set.flash, set.dash = 1, 1
			local back, right = -root.CFrame.LookVector, root.CFrame.RightVector
			for _, o in { { 2.4, 2.2 }, { -2.4, 2.2 }, { 2, 3 }, { -2, 3 } } do
				puff(root.Position + right * o[1] + back * o[2], root.CFrame.LookVector, 12, 1.25)
			end
			puff(root.Position + back * 0.8, root.CFrame.LookVector, 14, 1.1)
		end
		return
	end
	if set.block then
		if set.act ~= "Shield" then play(set, "Shield") end
	elseif set.act == "Shield" then
		play(set, "Unfold")
	elseif free and air and not set.wasAir and vy > 15 then
		play(set, "Leap")
	elseif (free or set.act == "Leap") and not air and set.wasAir and set.fall < -42 then
		play(set, "Land")
		sound(root, "thud")
	elseif free and not air and set.v < 0.03 then
		set.fidget -= dt
		if set.fidget <= 0 then
			set.fidget = 5 + math.random() * 5
			set.fits = (set.fits or 0) + 1
			play(set, if set.fits % 2 == 1 then "Fidget" else "Fidget2")
		end
	elseif set.act ~= "Launch" and (set.act == "Fidget" or set.act == "Fidget2") and set.v > 0.06 then
		set.act = nil
	end
	set.fall = if air then math.min(vy, set.wasAir and set.fall or 0) else 0
	set.wasAir = air
end

RunService.PreSimulation:Connect(function(dt)
	dt = math.min(dt, 1 / 20)
	local now, cam = workspace:GetServerTimeNow(), workspace.CurrentCamera.CFrame.Position
	for m, set in SETS do
		local root, torso, hum = set.char:FindFirstChild("HumanoidRootPart"), set.char:FindFirstChild("LowerTorso"), set.char:FindFirstChildOfClass("Humanoid")
		if not m.Parent then
			continue -- the removed signal clears it
		elseif root and torso and hum and (root.Position - cam).Magnitude < FAR then
			local grow
			local it = now - set.at
			if set.intro then -- forced out in three jerks, then torn free
				grow = 0.07 * smooth(4.85, 4.98, it) + 0.1 * smooth(5.3, 5.42, it) + 0.14 * smooth(5.75, 5.88, it) + 0.02 * math.noise(it * 8) * smooth(4.9, 5.1, it) * (1 - smooth(6.1, 6.2, it))
				grow = math.max(0, grow) + (1 - 0.31) * smooth(6.19, 6.4, it)
			else
				grow = 1 - (1 - math.clamp((it - 0.14) / 0.34, 0, 1)) ^ 2.4 -- they come out after the hunch
			end
			if set.inAt then grow *= math.max(0, 1 - ((now - set.inAt) / 0.3) ^ 2) end
			if set.rootPart then
				local rs = if set.intro then math.max(0.02, 0.45 * smooth(4.7, 5.9, it) + 0.55 * smooth(6.18, 6.34, it)) else math.max(0.02, grow)
				if rs ~= set.rs then
					set.rs = rs
					set.rootPart.Size = set.rootSize * Vector3.new(0.35 + 0.65 * rs, 0.35 + 0.65 * rs, rs)
					set.rootPart.Transparency = if rs < 0.03 then 1 else 0
				end
			end
			if not set.inAt then auto(set, root, hum, dt) end
			local steps = if dt > 1 / 45 then 2 else 1
			for _ = 1, steps do solve(set, torso, root, hum, dt / steps, grow) end
			body(set, root, hum, dt)
			if set.intro then
				Intro.step(set, it, dt)
				if it >= M.INTRO + 0.05 or hum.Health <= 0 then Intro.finish(set) end
			end
			set.flash = math.max(0, set.flash - dt * 3)
			local pulse = 1.05 + 0.45 * math.sin(set.t * (3.2 + 4 * set.v)) ^ 2 + (if set.act == "Shield" then 0.35 else 0) + 2 * set.flash
			for _, a in set.arms do
				if a.sa then a.sa.EmissiveStrength = pulse end
			end
		end
	end
	-- a little more view at full speed and a small kick on a blocked hit, only for yourself
	local mine
	for _, set in SETS do if set.char == player.Character and not set.inAt then mine = set end end
	local c = workspace.CurrentCamera
	if mine and (mine.kick or 0) > 0 then
		mine.kick = math.max(0, mine.kick - dt * 7)
		local hum = mine.char:FindFirstChildOfClass("Humanoid")
		if hum then hum.CameraOffset = Vector3.new(0, 0.12 * mine.kick, 0.3 * mine.kick) end
	end
	if c.CameraType == Enum.CameraType.Custom then
		if mine then
			mine.dash = math.max(0, mine.dash - dt * 2.2)
			c.FieldOfView = 70 + 10 * smooth(0.35, 1, mine.v) + 9 * mine.dash ^ 2
			_G.LashFov = true
		elseif _G.LashFov then
			c.FieldOfView, _G.LashFov = 70, nil
		end
	end
end)

-- running: a double tap of W (or a double flick of the stick). The tendrils brace, shove, and the dash eases into the run
local runAt, tapAt, stillAt, pushAt = 0, 0, 0, 0
local running = false
local function mineNow()
	for m, set in SETS do if set.char == player.Character and not set.inAt then return set, m end end
	return nil
end
local function stopRun()
	if not running then return end
	running = false
	REMOTE:FireServer("Run", false)
end
local function startRun()
	local set = mineNow()
	if not set or running or set.block or set.act == "Intro" or set.act == "Release" then return end
	local hum = set.char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or hum.FloorMaterial == Enum.Material.Air then return end
	running, runAt, stillAt = true, os.clock(), 0
	set.mineAt = os.clock()
	play(set, "Launch")
	REMOTE:FireServer("Run", true)
end
local lastMove, flickAt = 0, 0
RunService.PreSimulation:Connect(function(dt)
	local set = mineNow()
	local hum = set and set.char:FindFirstChildOfClass("Humanoid")
	if not hum then
		running = false
		return
	end
	local mv = hum.MoveDirection.Magnitude
	if UIS:GetLastInputType() ~= Enum.UserInputType.Keyboard and mv > 0.85 and lastMove < 0.2 then -- a stick pushed out twice
		if os.clock() - flickAt < 0.4 then startRun() end
		flickAt = os.clock()
	end
	if mv > 0.85 or mv < 0.2 then lastMove = mv end
	if not running then return end
	local t = os.clock() - runAt
	local top = M.STAGES.RinKagune1.speed
	if t > M.DASH.push and t < M.DASH.push + M.DASH.time then -- the dash
		local x = (t - M.DASH.push) / M.DASH.time
		hum.WalkSpeed = M.DASH.speed + (top - M.DASH.speed) * x * x * (3 - 2 * x)
		if t < M.DASH.push + 0.1 and mv < 0.1 then hum:Move(set.char.HumanoidRootPart.CFrame.LookVector) end
	elseif t >= M.DASH.push + M.DASH.time and t < M.DASH.push + M.DASH.time + 0.1 then
		hum.WalkSpeed = top
	end
	stillAt = if mv < 0.1 then stillAt + dt else 0
	if set.block or hum.Health <= 0 or (t > 0.6 and stillAt > 0.18) then stopRun() end
end)

-- keys
local LOCK = { A1 = 0.42, A2 = 0.46, A3 = 0.5, A4 = 1.0, AirSlam = 0.75 }
local ORDER = { "A1", "A2", "A3", "A4" }
local nextAt, step, lastAt, buffered = 0, 0, 0, 0
local function mine()
	for m, set in SETS do if set.char == player.Character and not set.inAt then return set, m end end
	return nil
end
local function strike()
	local set = mine()
	if not set or set.block or set.act == "Intro" then return end
	local now = os.clock()
	if now < nextAt then
		buffered = now
		return
	end
	buffered = 0
	local hum, root = set.char:FindFirstChildOfClass("Humanoid"), set.char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and hum.Health > 0) then return end
	local name
	if hum.FloorMaterial == Enum.Material.Air then
		name, step = "AirSlam", 0
	else
		step = if now - lastAt > 1.25 then 1 else step % 4 + 1
		name = ORDER[step]
	end
	lastAt, nextAt = now, now + LOCK[name]
	set.mineAt = now
	play(set, name)
	REMOTE:FireServer("Act", name)
end
local function shield(on)
	local set = mine()
	if not set or (on and set.act == "Intro") then return end
	set.want, set.block = on, on
	REMOTE:FireServer("Block", on)
end
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.W then
		if os.clock() - tapAt < 0.32 then startRun() end
		tapAt = os.clock()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		strike()
	elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then
		shield(true)
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then shield(false) end
end)
UIS.WindowFocusReleased:Connect(function() shield(false) end)
RunService.Heartbeat:Connect(function()
	if buffered > 0 and os.clock() >= nextAt then
		if os.clock() - buffered < 0.3 then strike() else buffered = 0 end
	end
end)

-- test hook (Studio): workspace attribute LashTest = a clip name plays it on yourself
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("LashTest"):Connect(function()
		local n = string.match(workspace:GetAttribute("LashTest") or "", "^%w+")
		local set = mine()
		if set and n and M.CLIPS[n] then play(set, n) end
	end)
end
