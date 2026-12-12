-- KairosServer: the Kairos Spine (an original time-slow implant). While the KairosSpine tool is equipped the implant is welded
-- to the back. E asks for a KAIROS BURST: the server owns sync, strain, the burst, the slow on everyone else and the blackout.
-- Character attributes the clients draw from: KairosOn (server time the burst began, or nil), KairosIntro (cutscene start),
-- KairosSync / KairosStrain (0-100), KairosBlackout (server time), KairosSeen (the cutscene played this life).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local K = RS:WaitForChild("Kairos")
local D = require(K:WaitForChild("Data"))
local REMOTE = K:WaitForChild("Remote")
local NAME = "KairosSpine"

local function toolOf(char) local t = char and char:FindFirstChild(NAME) return if t and t:IsA("Tool") then t else nil end
local state = {} -- [player] = { sync, strain, lastEnd, lastStart, speedWas }
local slowed = {} -- [humanoid] = { walk, jump } for everyone frozen by someone's burst
local bursting = {} -- [player] = true

-- the implant, built from the kit and welded on
local function putOn(char)
	if char:FindFirstChild("KairosImplant") then return end
	local ut, lt = char:FindFirstChild("UpperTorso"), char:FindFirstChild("LowerTorso")
	if not (ut and lt) then return end -- R15 only
	local m = Instance.new("Model")
	m.Name = "KairosImplant"
	local k = ut.Size.Y / 1.6
	local segs = {}
	for i, sd in D.SEGMENTS do
		local seg = K.Kit.Segment:Clone()
		local onLower = sd.y < -0.75
		local host = if onLower then lt else ut
		local pos = Vector3.new(0, (if onLower then sd.y + 1.0 else sd.y) * k, sd.z * ut.Size.Z + 0.05 * sd.s) -- sunk into the back: most of each vertebra is under the skin, the armour and blade break through
		-- the spine's direction here (up), from the next segment
		local nb = D.SEGMENTS[math.min(i + 1, #D.SEGMENTS)]
		local pb = D.SEGMENTS[math.max(i - 1, 1)]
		local up = Vector3.new(0, pb.y - nb.y, -(pb.z - nb.z)).Unit
		local fwd = Vector3.new(0, 0, -1) -- the vertebra's -Z points out of the back = +Z of the torso
		local right = up:Cross(fwd).Unit -- so the vertebra's -Z (its outside) faces out of the back
		local rel = CFrame.fromMatrix(pos, right, up, right:Cross(up).Unit)
		local pcf = seg.PrimaryPart.CFrame -- read before any part is moved onto the body
		for _, p in seg:GetChildren() do
			if p.Name == "Scar" then -- v4: the vertebrae sit in the metal back now, no scar ring round each one
				p:Destroy()
				continue
			end
			local off = pcf:ToObjectSpace(p.CFrame)
			p.Size *= sd.s
			local w = Instance.new("Weld")
			w.Name = "Mount"
			w.Part0, w.Part1, w.C0 = host, p, rel * CFrame.new(off.Position * sd.s) * off.Rotation
			w.Parent = p
			p.CFrame = host.CFrame * w.C0
		end
		seg.Name = "Seg" .. i
		seg:SetAttribute("Base", rel.Position)
		seg:SetAttribute("Lower", onLower)
		local a = Instance.new("Attachment") a.Name = "L" a.Position = Vector3.new(-0.13 * sd.s, 0, -0.02) a.Parent = seg.PrimaryPart
		local b = Instance.new("Attachment") b.Name = "R" b.Position = Vector3.new(0.13 * sd.s, 0, -0.02) b.Parent = seg.PrimaryPart
		local wl = Instance.new("Attachment") wl.Name = "WL" wl.Position = Vector3.new(-0.27 * sd.s, 0, 0.02) wl.Parent = seg.PrimaryPart
		local wr = Instance.new("Attachment") wr.Name = "WR" wr.Position = Vector3.new(0.33 * sd.s, 0, 0.02) wr.Parent = seg.PrimaryPart
		seg.Parent = m
		segs[i] = seg
	end
	-- neural conduits (lit) and exposed wiring between neighbouring segments
	for i = 1, #segs - 1 do
		local a, b = segs[i].PrimaryPart, segs[i + 1].PrimaryPart
		for _, side in { "L", "R" } do
			local beam = Instance.new("Beam")
			beam.Name = "Conduit"
			beam.Attachment0, beam.Attachment1 = a[side], b[side]
			beam.Width0, beam.Width1, beam.FaceCamera, beam.LightEmission, beam.LightInfluence = 0.045 * D.SCALE, 0.045 * D.SCALE, true, 1, 0
			beam.Color = ColorSequence.new(D.COLORS.idle)
			beam.Transparency = NumberSequence.new(0.15)
			beam.Segments = 2
			beam.Parent = a
		end
		for j, side in { "WL", "WR" } do
			local beam = Instance.new("Beam")
			beam.Name = "Wire"
			beam.Attachment0, beam.Attachment1 = a[side], b[side]
			beam.Width0, beam.Width1, beam.FaceCamera, beam.LightInfluence = 0.035 * D.SCALE, 0.035 * D.SCALE, true, 1
			beam.Color = ColorSequence.new(D.COLORS.wire)
			beam.CurveSize0, beam.CurveSize1 = 0.05 * (if j == 1 then 1 else -1), -0.03
			beam.Texture = ""
			beam.Parent = a
		end
	end
	for i, md in D.MODULES do
		local mod = K.Kit.Module:Clone()
		local seg = segs[md.seg]
		local host = seg.PrimaryPart.Mount.Part0
		local rel = seg.PrimaryPart.Mount.C0 * CFrame.new(md.x * k, 0, -0.03 * D.SCALE) * CFrame.Angles(0, 0, math.rad(md.rot))
		local mcf = mod.PrimaryPart.CFrame
		for _, p in mod:GetChildren() do
			local off = mcf:ToObjectSpace(p.CFrame)
			p.Size *= D.SCALE
			off = CFrame.new(off.Position * D.SCALE) * off.Rotation
			local w = Instance.new("Weld")
			w.Name = "Mount"
			w.Part0, w.Part1, w.C0 = host, p, rel * off
			w.Parent = p
			p.CFrame = host.CFrame * w.C0
		end
		mod.Name = "Module" .. i
		mod.Parent = m
	end
	-- v4: the back itself is machine. Synthetic-skin plates in the player's own skin colour, seam lines, synthetic muscle,
	-- and a scar where it meets the real skin. Kit.Back pieces carry Host (Upper/Lower) and Rel (offset on a default R15 torso).
	local back = Instance.new("Model")
	back.Name = "BackPlate"
	local skin = ut.Color
	local ks = { Upper = ut.Size / Vector3.new(2, 1.6, 1), Lower = lt.Size / Vector3.new(2, 0.4, 1) }
	for _, src in K.Kit.Back:GetChildren() do
		local hostName = src:GetAttribute("Host")
		local host = if hostName == "Lower" then lt else ut
		local sk = ks[hostName]
		local rel = src:GetAttribute("Rel")
		local p = src:Clone()
		p.Size *= sk
		if p.Name == "Plate" then p.Color = skin:Lerp(Color3.new(1, 1, 1), 0.04)
		elseif p.Name == "Scar" then p.Color = skin:Lerp(Color3.fromRGB(70, 25, 20), 0.45) end
		local w = Instance.new("Weld")
		w.Name = "Mount"
		w.Part0, w.Part1, w.C0 = host, p, CFrame.new(rel.Position * sk) * rel.Rotation
		w.Parent = p
		p.CFrame = host.CFrame * w.C0
		p.Parent = back
	end
	back.Parent = m
	m.Parent = char
end
local function takeOff(char)
	local m = char:FindFirstChild("KairosImplant")
	if m then m:Destroy() end
end

-- everyone else nearly freezes while anyone is bursting
local function refreshSlow()
	local any = next(bursting) ~= nil
	for _, p in Players:GetPlayers() do
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			if any and not bursting[p] then
				if not slowed[hum] then slowed[hum] = { walk = hum.WalkSpeed, jump = hum.JumpPower, jh = hum.JumpHeight } end
				hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = D.OTHERS_SPEED, D.OTHERS_JUMP, 0
			elseif slowed[hum] then
				local s = slowed[hum]
				slowed[hum] = nil
				hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = s.walk, s.jump, s.jh
			end
		end
	end
end

local function stopBurst(plr, why)
	local s = state[plr]
	local char = plr.Character
	if not (s and bursting[plr]) then return end
	bursting[plr] = nil
	s.lastEnd = os.clock()
	if char then
		char:SetAttribute("KairosOn", nil)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and s.speedWas then hum.WalkSpeed = s.speedWas end
		if hum and (s.actUntil or 0) > 0 then -- stopped during the activation: free them again
			hum.JumpPower, hum.AutoRotate = s.jumpWas or hum.JumpPower, if s.arWas == nil then true else s.arWas
		end
	end
	s.speedWas = nil
	s.actUntil = 0
	refreshSlow()
end
local function blackout(plr, howLong)
	local char, s = plr.Character, state[plr]
	if not (char and s) then return end
	stopBurst(plr, "blackout")
	s.strain = math.max(s.strain, D.BLACKOUT) -- the bar reads 100% for the whole blackout
	char:SetAttribute("KairosStrain", D.BLACKOUT)
	char:SetAttribute("KairosBlackout", workspace:GetServerTimeNow())
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		local w, j = hum.WalkSpeed, hum.JumpPower
		hum.WalkSpeed, hum.JumpPower = 0, 0
		hum.PlatformStand = true
		task.delay(howLong or D.BLACKOUT_TIME, function()
			if hum.Parent then
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				hum.WalkSpeed, hum.JumpPower = w, j
			end
			s.strain = D.STRAIN_AFTER
			if char.Parent then char:SetAttribute("KairosBlackout", nil) end
		end)
	end
end
local function beginBurst(plr, char, hum, s, psy)
	if not (char.Parent and toolOf(char)) then return end
	s.kickPending = os.clock() - (s.lastEnd or -99) < D.RECHAIN -- added when the activation is over
	s.lastStart = os.clock()
	-- someone else's burst had slowed this player: take their real speed back before saving it
	local sw = slowed[hum]
	if sw then
		slowed[hum] = nil
		hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = sw.walk, sw.jump, sw.jh
	end
	bursting[plr] = true
	s.speedWas = s.speedWas or hum.WalkSpeed
	-- the activation cutscene: rooted, and the spine's sync and strain hold until it is over (none when the spine takes over)
	s.actUntil = if psy then 0 else os.clock() + D.ACT.WORLD
	s.t0 = if psy then os.clock() - 5 else s.actUntil
	if s.actUntil > 0 then
		s.jumpWas, s.arWas = hum.JumpPower, hum.AutoRotate
		hum.WalkSpeed, hum.JumpPower, hum.AutoRotate = 0, 0, false
	else
		hum.WalkSpeed = D.SPEED[2]
	end
	char:SetAttribute("KairosOn", workspace:GetServerTimeNow())
	refreshSlow()
end

-- cyberpsychosis: the spine takes over, flat out, and cannot be stopped; then a long blackout
local function psycho(plr)
	local char, s = plr.Character, state[plr]
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and s) or s.psycho then return end
	s.psycho = true
	char:SetAttribute("KairosPsycho", workspace:GetServerTimeNow())
	if bursting[plr] then s.t0, s.actUntil = os.clock() - 5, math.min(s.actUntil or 0, os.clock()) else beginBurst(plr, char, hum, s, true) end
	task.delay(D.PSYCHO_TIME, function()
		if state[plr] ~= s then return end
		s.psycho, s.burns, s.sync = false, 0, 0
		if char.Parent then
			char:SetAttribute("KairosPsycho", nil)
			char:SetAttribute("KairosBurns", 0)
		end
		blackout(plr, D.PSYCHO_BLACKOUT)
	end)
end

local function startBurst(plr)
	local char, s = plr.Character, state[plr]
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and s and toolOf(char)) or bursting[plr] then return end
	if char:GetAttribute("KairosBlackout") or char:GetAttribute("KairosIntro") then return end
	if s.sync < D.MIN_SYNC or os.clock() - (s.lastEnd or -99) < D.RECOVERY * 0.5 then return end
	local function go() beginBurst(plr, char, hum, s, false) end
	local intro = D.CUTSCENE == "always" or (D.CUTSCENE == "first" and not char:GetAttribute("KairosSeen"))
	if intro then -- the installation cutscene, then the first burst
		char:SetAttribute("KairosSeen", true)
		char:SetAttribute("KairosIntro", workspace:GetServerTimeNow())
		local w, j, ar = hum.WalkSpeed, hum.JumpPower, hum.AutoRotate
		hum.WalkSpeed, hum.JumpPower, hum.AutoRotate = 0, 0, false
		task.delay(D.INTRO, function()
			if not char.Parent then return end
			char:SetAttribute("KairosIntro", nil)
			hum.WalkSpeed, hum.JumpPower, hum.AutoRotate = w, j, ar
			s.speedWas = w
			go()
		end)
	else
		go()
	end
end

REMOTE.OnServerEvent:Connect(function(plr, what)
	if what == "Burst" then
		local s = state[plr]
		if bursting[plr] then
			if s and not s.psycho and os.clock() >= (s.actUntil or 0) then stopBurst(plr) end -- not mid-activation, and never in cyberpsychosis
		else
			startBurst(plr)
		end
	end
end)

-- sync, strain and the speed build-up
RunService.Heartbeat:Connect(function(dt)
	for plr, s in state do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hum) then continue end
		local testStrain = workspace:GetAttribute("KairosTestStrain") -- test hook: set it to put your strain there once
		if testStrain then s.strain = testStrain workspace:SetAttribute("KairosTestStrain", nil) end
		if bursting[plr] and os.clock() < (s.actUntil or 0) then
			hum.WalkSpeed = 0 -- the activation: rooted, nothing drains yet
		elseif bursting[plr] then
			if (s.actUntil or 0) > 0 then -- the activation just ended: free to move, and back-to-back bursts kick strain now
				s.actUntil = 0
				hum.JumpPower, hum.AutoRotate = s.jumpWas or hum.JumpPower, if s.arWas == nil then true else s.arWas
				if s.kickPending then s.kickLeft = D.STRAIN_KICK end
				s.kickPending = false
			end
			if not s.psycho then s.sync = math.max(0, s.sync - D.SYNC_DRAIN * dt) end
			s.strain = s.strain + D.STRAIN_RATE * dt
			if (s.kickLeft or 0) > 0 then -- the back-to-back kick fills in over ~1.4 s
				local k = math.min(s.kickLeft, D.KICK_RATE * dt)
				s.strain += k
				s.kickLeft -= k
			end
			if s.psycho then s.strain = math.min(s.strain, D.BLACKOUT - 1) end
			local k = math.clamp((os.clock() - s.t0) / 5, 0, 1)
			hum.WalkSpeed = D.SPEED[1] + (D.SPEED[2] - D.SPEED[1]) * k
			if not s.psycho then
				if s.strain >= D.BLACKOUT then blackout(plr) elseif s.sync <= 0 then stopBurst(plr) end
			end
		else
			s.kickLeft = 0
			if os.clock() - (s.lastEnd or -99) > D.RECOVERY then s.sync = math.min(D.SYNC_MAX, s.sync + D.SYNC_REFILL * dt) end
			if not char:GetAttribute("KairosBlackout") and os.clock() - (s.lastEnd or -99) > D.COOL_WAIT then s.strain = math.max(0, s.strain - D.STRAIN_COOL * dt) end
		end
		-- attributes change only in steps of 1, so they don't flood the network
		local sy, st = math.floor(s.sync + 0.5), math.floor(s.strain + 0.5)
		if char:GetAttribute("KairosSync") ~= sy then char:SetAttribute("KairosSync", sy) end
		if char:GetAttribute("KairosStrain") ~= st then char:SetAttribute("KairosStrain", st) end
		-- cyberpsychosis: each trip into SPINAL BURN counts; cooling right down clears the count
		local hot = s.strain >= D.STRAIN_WARN
		if hot and not s.hot and not s.psycho then
			s.burns = (s.burns or 0) + 1
			char:SetAttribute("KairosBurns", s.burns)
			if s.burns >= D.PSYCHO_BURNS then psycho(plr) end
		end
		s.hot = hot
		if s.strain < D.PSYCHO_RESET and (s.burns or 0) > 0 and not s.psycho then
			s.burns = 0
			char:SetAttribute("KairosBurns", 0)
		end
	end
end)

local function onCharacter(plr, char)
	bursting[plr] = nil
	state[plr] = { sync = D.SYNC_MAX, strain = 0 }
	refreshSlow()
	char.ChildAdded:Connect(function(c) if c.Name == NAME and c:IsA("Tool") then putOn(char) end end)
	char.ChildRemoved:Connect(function(c)
		if c.Name == NAME and c:IsA("Tool") and not toolOf(char) then stopBurst(plr) takeOff(char) end
	end)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then hum.Died:Connect(function() stopBurst(plr) end) end
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(function(c) onCharacter(plr, c) end)
	if plr.Character then onCharacter(plr, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(plr) stopBurst(plr) state[plr] = nil bursting[plr] = nil refreshSlow() end)
for _, p in Players:GetPlayers() do onPlayer(p) end
