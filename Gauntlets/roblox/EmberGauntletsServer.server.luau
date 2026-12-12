-- X-Gloves (Ember Gauntlets), server (2026-11-20 rev 3). Our own model inspired by Reborn!'s X-Gloves.
-- Equip the "X-Gloves" tool: base gloves (black, white plated fingers, blue core) + cuffs on both arms.
--   M1   5-hit punch string (Jab, Cross, Hook, Uppercut, Straight) - plain punches, aimed where the body faces
--   M2   Flame Punch: the rear palm fires a thruster jet, the fist ignites (both forms; stronger awakened)
--   B    Awaken (long, exaggerated: crouch, arms crossed, tremble, explode) / B again: Calm
--   BASE (2026-11-20): Z X-Burner | X Burning Axle | V Zero Point Breakthrough | F Flight
--   AWAKENED = HYPER mode (inspired by the feel of Tsuna's Hyper Dying Will Mode - calm, exact, flame-propelled; our own
--   moves): Z Cyclone Drive | X Nova Fist | V Sky Volley | F Hyper Flight | passive Hyper Intuition (punches lock on,
--   one hit slipped every 6 s)
-- Choreography + hit timing: ReplicatedStorage.EmberGauntlets.XGlovesMotion (shared with the client, scythe-style).
-- Server = state, hits, damage; every client draws the rig and the VFX (EmberGauntletsRemote "FX").
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local ROOT = RS:WaitForChild("EmberGauntlets")
local TEMPLATES = ROOT:WaitForChild("Templates")
local MESHES = ROOT:FindFirstChild("Meshes")   -- 2026-11-23: unused (pure VFX); moved to ServerStorage.XGMeshes_retired
local VFX = ROOT:WaitForChild("VFX")
local SOUNDS = ROOT:WaitForChild("Sounds")
local Motion = require(ROOT:WaitForChild("XGlovesMotion"))
local A = Motion.ATTACKS
local TOOL_NAME = "X-Gloves"
local RAISE = 0.22                      -- gauntlets sit this fraction of the forearm higher up the arm
local AWAKE_M1 = 1.4                    -- awakened punches hit harder

local remote = RS:FindFirstChild("EmberGauntletsRemote") or Instance.new("RemoteEvent")
remote.Name = "EmberGauntletsRemote"; remote.Parent = RS

local CFG = {
	Toggle = { cd = 0.5 },
	Ultimate = { cd = 1, state = "awake" },     -- N in Dying Will Mode: Ultimate Dying Will Mode (2026-11-21, no moves yet)
	M1 = { cd = 0 },                     -- the string's own timing gates it
	M2 = { cd = 0 },
	Launch = { cd = 0 },                 -- M1+M2 together (Phase 4)
	-- base form specials
	-- X-Burner: HOLD Z to charge (wind gathers round you), release to fire; charge 0.5..2.2 s scales it (2026-11-20)
	XBurner = { cd = A.XBurner.cd, minCharge = 0.5, maxCharge = 2.2, fire = 1.0, length = { 40, 70 }, radius = { 4.2, 6.5 },
		dmg = { 24, 48 }, knock = { 50, 85 }, state = "base" },
	XBurnerRelease = { cd = 0, state = "base" },
	Axle = { cd = A.Axle.cd, dash = 0.4, dashAt = 0.1, speed = 62, radius = 5.5, dmg = 28, knock = 85, state = "base" },
	Zero = { cd = A.Zero.cd, windup = 0.58, range = 16, freeze = 2.5, dmg = 8, state = "base" },
	Flight = { cd = 1.0, burn = 3, tick = 0.3 },                         -- both forms (Hyper flies faster, client side)
	-- HYPER specials (awakened)
	Cyclone = { cd = A.Cyclone.cd, find = 22, radius = 7, orbit = 1.15, tick = 0.19, tickDmg = 4, finalDmg = 14, state = "awake" },
	NovaFist = { cd = A.NovaFist.cd, charge = 0.8, dash = 0.36, speed = 78, radius = 9, dmg = 42, knock = 110, state = "awake" },
	Volley = { cd = A.Volley.cd, shots = { 0.12, 0.28, 0.44, 0.6, 0.76, 0.92 }, speed = 140, range = 70, dmg = 5, state = "awake" },
}
local INTUITION_CD = 6                   -- Hyper Intuition: one hit slipped every 6 s
local LOCK_RANGE, LOCK_COS, LOCK_REACH = 16, math.cos(math.rad(70)), 12

local DESIGN_TO_LIMB = CFrame.Angles(0, math.pi, 0)
local state = {}                         -- [character] = {awake, parts, last = {}, busyUntil, m1N, m1At, flying, loop}

local function limbs(char, side)
	local n = side == "L" and "Left" or "Right"
	return char:FindFirstChild(n .. "Hand"), char:FindFirstChild(n .. "LowerArm"), n
end
local function gloveScale(hand, arm)
	local s = math.min(arm.Size.X, arm.Size.Z, arm.Size.Y * 0.8)
	if hand.Size.Y > 0.5 then s = math.max(s, hand.Size.Y / 1.3) end
	return s * 1.15                     -- a bit oversized: they read as gauntlets, not gloves (seen in Studio 2026-11-20)
end

-- ===================================================================== mounting
local function weld(host, p, c0)
	local w = Instance.new("Weld"); w.Name = "XGWeld"; w.Part0 = host; w.Part1 = p; w.C0 = c0; w.Parent = p
	p.CFrame = host.CFrame * c0
end
local function clonePart(tpl, scale)
	local p = tpl:Clone()
	p.Size = tpl:GetAttribute("BaseSize") * scale
	for _, a in ipairs({"Offset", "BaseSize", "Pivot", "Axis"}) do p:SetAttribute(a, nil) end
	return p
end

local function mountSide(char, st, want, side)
	local hand, arm, n = limbs(char, side)
	if not (hand and arm) then return end
	local s = gloveScale(hand, arm)
	local gs = Vector3.new(s, s, s)
	local hatt = hand:FindFirstChild(n .. "WristRigAttachment")
	local aatt = arm:FindFirstChild(n .. "WristRigAttachment")
	local raise = Vector3.new(0, arm.Size.Y * RAISE, 0)
	local handWrist = (hatt and hatt.Position or Vector3.new(0, hand.Size.Y / 2, 0)) + raise
	local armWrist = (aatt and aatt.Position or Vector3.new(0, -arm.Size.Y / 2, 0)) + raise
	local prefix = (want == "Awakened") and "Awk" or "Base"
	local function handCF(off) return CFrame.new(handWrist) * DESIGN_TO_LIMB * CFrame.new(off.Position * s) * off.Rotation end
	local palmT = TEMPLATES:FindFirstChild(prefix .. "Glove_" .. side .. "__Palm")
	if not palmT then return end
	local palmC0 = handCF(palmT:GetAttribute("Offset"))
	local palm = clonePart(palmT, gs); palm.Name = prefix .. "Glove_" .. side
	weld(hand, palm, palmC0); palm.Parent = char
	table.insert(st.parts, palm)
	palm:SetAttribute("XGSide", side); palm:SetAttribute("XGState", want)
	local rig = Instance.new("Folder"); rig.Name = "XGRig"; rig.Parent = palm
	for _, tpl in ipairs(TEMPLATES:GetChildren()) do
		local nm = tpl.Name
		if tpl ~= palmT and tpl:GetAttribute("State") == want and tpl:GetAttribute("Side") == side then
			if tpl:GetAttribute("Mount") == "Hand" then
				local p = clonePart(tpl, gs)
				local rest = palmC0:Inverse() * handCF(tpl:GetAttribute("Offset"))
				weld(palm, p, rest); p.Parent = char
				local seg = tpl:GetAttribute("Seg")
				if seg then
					local pv = palmC0:Inverse() * (CFrame.new(handWrist) * DESIGN_TO_LIMB * CFrame.new(tpl:GetAttribute("Pivot") * s))
					local ax = (palmC0.Rotation:Inverse() * DESIGN_TO_LIMB):VectorToWorldSpace(tpl:GetAttribute("Axis"))
					p:SetAttribute("Seg", seg); p:SetAttribute("SegParent", tpl:GetAttribute("SegParent"))
					p:SetAttribute("Pivot", pv.Position); p:SetAttribute("Axis", ax.Unit); p:SetAttribute("RestC0", rest)
					local ov = Instance.new("ObjectValue"); ov.Name = seg; ov.Value = p; ov.Parent = rig
				end
				table.insert(st.parts, p)
			else
				local ys = (arm.Size.X + arm.Size.Z) / 2
				if nm:find("^Awk") then ys = math.min(ys, arm.Size.Y / 1.12) end
				local sc = Vector3.new(arm.Size.X, ys, arm.Size.Z)
				local off = tpl:GetAttribute("Offset")
				local p = clonePart(tpl, sc)
				weld(arm, p, CFrame.new(armWrist) * DESIGN_TO_LIMB * CFrame.new(off.Position * sc) * off.Rotation); p.Parent = char
				table.insert(st.parts, p)
			end
		end
	end
	return palm
end

local function scaleEmitters(root, k)
	for _, e in ipairs(root:GetDescendants()) do
		if e:IsA("ParticleEmitter") then
			local kp = {}
			for _, p in ipairs(e.Size.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
			e.Size = NumberSequence.new(kp)
		end
	end
end

-- awakened gloves burn all the time (the reference short: soft fire wrapped round both fists)
local function addHandFlames(palm)
	-- (2026-11-22: back, on the approved ERODING fire - the client draws it from this attachment; see XGlovesClient fire3d)
	local a = VFX.HandFlames:Clone(); a.Name = "XGFlames"; a.Position = Vector3.zero; a.Parent = palm
	scaleEmitters(a, palm.Size.X / 0.9 * 1.7)       -- 2026-11-20: big enough to wrap the fist and clear the glove mesh
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and e.Name ~= "Burst" then e.Enabled = true end
		if e:IsA("PointLight") then e.Enabled = true end
	end
end

local function addForeheadFlame(char, st)
	local head = char:FindFirstChild("Head"); if not head then return end
	local k = head.Size.Y
	-- 2026-11-20: no Blender flame mesh (the user: fire models look bad until we learn fire VFX) - flipbook flames only
	local a = VFX.HandFlames:Clone(); a.Name = "XGFlames"; a.Position = Vector3.new(0, head.Size.Y * 0.45, -head.Size.Z * 0.28); a.Parent = head
	table.insert(st.parts, a)
	scaleEmitters(a, 0.8 * k)
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Glow" or e.Name == "Core") then e.Enabled = true end
	end
end

local function clear(char)
	local st = state[char]; if not st then return end
	for _, p in ipairs(st.parts) do p:Destroy() end
	st.parts = {}
	if st.intuit then st.intuit:Disconnect(); st.intuit = nil end
	if st.loop then st.loop:Destroy(); st.loop = nil end
end
local function playAt(name, parent, pitch, looped)
	do return nil end          -- 2026-11-23: all sounds are client side now (XGSound), synced to the VFX
	local src = SOUNDS:FindFirstChild(name); if not (src and parent) then return end
	local s = src:Clone(); if pitch then s.PlaybackSpeed = pitch end
	if looped then s.Looped = true end
	s.Parent = parent; s:Play()
	if not s.Looped then s.Ended:Once(function() s:Destroy() end) end
	return s
end

local function hideHands(char, hide)
	for _, side in ipairs({"L", "R"}) do
		local hand = limbs(char, side)
		if hand then
			if hide and hand:GetAttribute("EGTransparency") == nil then
				hand:SetAttribute("EGTransparency", hand.Transparency); hand.Transparency = 1
			elseif not hide and hand:GetAttribute("EGTransparency") ~= nil then
				hand.Transparency = hand:GetAttribute("EGTransparency"); hand:SetAttribute("EGTransparency", nil)
			end
		end
	end
end

local function build(char)
	local st = state[char]
	clear(char)
	local want = st.awake and "Awakened" or "Base"
	for _, side in ipairs({"L", "R"}) do
		local palm = mountSide(char, st, want, side)
		if palm and st.awake then addHandFlames(palm) end
	end
	hideHands(char, true)
	if st.awake then
		addForeheadFlame(char, st)
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then st.loop = playAt("Burn", hrp) end
		-- HYPER INTUITION (passive): the first hit taken every INTUITION_CD seconds is read before it lands - the damage
		-- is undone and the body slips sideways on a flame burst, leaving an afterimage
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			local last = hum.Health
			st.intuit = hum.HealthChanged:Connect(function(hp)
				if hp < last and hp > 0 and os.clock() - (st.intuitAt or -1e9) >= INTUITION_CD and state[char] == st and st.awake then
					st.intuitAt = os.clock()
					local lost = last - hp
					hum.Health = math.min(hum.MaxHealth, hp + lost)
					local r = char:FindFirstChild("HumanoidRootPart")
					if r then
						local side = r.CFrame.RightVector * (math.random() < 0.5 and -1 or 1)
						local plr = Players:GetPlayerFromCharacter(char)
						remote:FireAllClients("FX", "Intuition", { char = char, from = r.Position, dir = side })
						if plr then remote:FireClient(plr, "Dash", side * 70, 0.12, false) end
						playAt("Jet", r, 1.6)
					end
					return
				end
				last = hum.Health
			end)
		end
	end
	char:SetAttribute("XGAwake", st.awake)
end

local hyperLock                          -- defined with the abilities (forward declared for strike users)
-- ===================================================================== combat helpers
-- play a choreographed move: every client reads XGAnim / XGAnimT and draws it from XGlovesMotion
local function playAnim(char, name)
	char:SetAttribute("XGAnim", name); char:SetAttribute("XGAnimT", workspace:GetServerTimeNow())
	local n = (char:GetAttribute("XGAnimN") or 0) + 1; char:SetAttribute("XGAnimN", n)
	local atk = A[name]
	if atk then task.delay(atk.dur, function() if char:GetAttribute("XGAnimN") == n then char:SetAttribute("XGAnim", "") end end) end
	return n
end

local function modelOf(p, char)
	local m = p:FindFirstAncestorOfClass("Model")
	while m and not m:FindFirstChildOfClass("Humanoid") and m.Parent ~= workspace do m = m:FindFirstAncestorOfClass("Model") end
	local h = m and m:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 and m ~= char then return m end
end
-- ===================================================================== LAG COMPENSATION (2026-11-22, deep dive 2)
-- What the attacker SAW: other characters are drawn about one round trip (+ interpolation) behind the server, so a
-- punch that visibly connected on their screen can miss the target's CURRENT server position (DevForum: ~2 studs
-- walking, ~8 dashing). Every living Humanoid model's root position is recorded every Heartbeat for 1 s; when a
-- PLAYER's hitbox is checked, each target also counts if its position REWOUND by the attacker's ping (+50 ms of
-- interpolation, capped at 0.35 s) is inside the hitbox. The current-position check still runs (union = favour the
-- attacker, bounded by the cap). History is server-side, so a client can't fake it; ping comes from the engine.
-- Test hook: workspace attribute XGLagSim (seconds) overrides the ping (Studio's ping is ~0).
local HIST, tracked = {}, {}
local HIST_LEN, LAG_CAP, INTERP = 1.0, 0.35, 0.05
local function track(h)
	local m = h.Parent
	if m and m:IsA("Model") and not tracked[m] then tracked[m] = h end
end
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("Humanoid") then track(d) end end
workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") then task.defer(track, d) end end)
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for m, h in pairs(tracked) do
		local r = m.Parent and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
		if not r or not h.Parent then tracked[m] = nil; HIST[m] = nil; continue end
		local hs = HIST[m]; if not hs then hs = {}; HIST[m] = hs end
		table.insert(hs, { now, r.Position })
		while #hs > 2 and hs[1][1] < now - HIST_LEN do table.remove(hs, 1) end
	end
end)
local function rewound(m, t)
	local hs = HIST[m]; if not hs or #hs == 0 then return nil end
	if t <= hs[1][1] then return hs[1][2] end
	for i = #hs, 1, -1 do
		local a = hs[i]
		if a[1] <= t then
			local b = hs[i + 1]
			if not b then return a[2] end
			return a[2]:Lerp(b[2], (t - a[1]) / math.max(1e-4, b[1] - a[1]))
		end
	end
	return hs[#hs][2]
end
local function lagOf(char)
	local plr = Players:GetPlayerFromCharacter(char); if not plr then return 0 end
	local sim = workspace:GetAttribute("XGLagSim")
	local ping = typeof(sim) == "number" and sim or (select(2, pcall(function() return plr:GetNetworkPing() end)) or 0)
	if typeof(ping) ~= "number" then ping = 0 end
	return math.clamp(ping + INTERP, 0, LAG_CAP)
end
-- adds every target whose rewound root (with a body-sized margin) passes test(pos) to the list
local function addRewound(char, list, found, test)
	local lag = lagOf(char)
	if lag <= INTERP + 0.01 and not workspace:GetAttribute("XGLagSim") then return end
	local t = os.clock() - lag
	for m, h in pairs(tracked) do
		if m ~= char and not found[m] and h.Health > 0 and m.Parent then
			local p = rewound(m, t)
			if p and test(p) then found[m] = true; table.insert(list, m) end
		end
	end
end
local function targetsNear(char, pos, radius)
	local params = OverlapParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = {char}
	local found, list = {}, {}
	for _, p in ipairs(workspace:GetPartBoundsInRadius(pos, radius, params)) do
		local m = modelOf(p, char)
		if m and not found[m] then found[m] = true; table.insert(list, m) end
	end
	addRewound(char, list, found, function(p) return (p - pos).Magnitude <= radius + 1.5 end)
	return list
end
local function targetsInBox(char, cf, size)
	local params = OverlapParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = {char}
	local found, list = {}, {}
	for _, p in ipairs(workspace:GetPartBoundsInBox(cf, size, params)) do
		local m = modelOf(p, char)
		if m and not found[m] then found[m] = true; table.insert(list, m) end
	end
	addRewound(char, list, found, function(p)
		local l = cf:PointToObjectSpace(p)              -- body margin: ~1 stud wide/deep, 2.5 studs up/down from the root
		return math.abs(l.X) <= size.X / 2 + 1 and math.abs(l.Y) <= size.Y / 2 + 2.5 and math.abs(l.Z) <= size.Z / 2 + 1
	end)
	return list
end

local function knock(model, vel)
	local plr = Players:GetPlayerFromCharacter(model)
	if plr then remote:FireClient(plr, "Knock", vel)
	else
		local r = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		if r and not r.Anchored then
			r.AssemblyLinearVelocity = vel
			-- Phase 4: a standing NPC's Humanoid brakes a velocity knock to ~3 studs, so a hard knock is DRIVEN briefly
			local old = r:FindFirstChild("XGKnock"); if old then old:Destroy() end
			local flat = (vel * Vector3.new(1, 0, 1)).Magnitude
			if flat > 20 then
				local att = Instance.new("Attachment"); att.Name = "XGKnock"; att.Parent = r
				local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
				lv.MaxForce = 4e4; lv.VectorVelocity = vel; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = att
				Debris:AddItem(att, math.clamp(flat / 220, 0.1, 0.3))
			end
		end
	end
end

local combatHook, hitstunHook             -- Phase 4 combat (set below ABIL.M1)
local movesHook                           -- v4 moveset (XGMovesServer.hook): i-frames, guard/parry, absorb, mantle, overdrive
local function damage(attacker, model, amount, kind)
	if movesHook then amount = movesHook(attacker, model, amount, kind); if not amount then return end end
	if state[attacker] and state[attacker].ult then amount = amount * 1.2 end      -- Ultimate Dying Will: +20% damage
	amount = math.floor(amount + 0.5)
	local h = model:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then
		h:TakeDamage(amount)
		-- round 6: a KO by an X-Gloves hit -> the knockout cam on the killer's screen only
		if h.Health <= 0 then
			local kp = Players:GetPlayerFromCharacter(attacker)
			if kp then remote:FireClient(kp, "FX", "KO", { target = model }) end
		end
		local tag = Instance.new("ObjectValue"); tag.Name = "creator"; tag.Value = Players:GetPlayerFromCharacter(attacker); tag.Parent = h
		Debris:AddItem(tag, 2)
		local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
		if head then remote:FireAllClients("FX", "Dmg", { part = head, amount = amount, kind = kind }) end
	end
end

local function stun(model, dur, frozen)
	local h = model:FindFirstChildOfClass("Humanoid"); if not h then return end
	if h:GetAttribute("XGWalk") == nil then
		h:SetAttribute("XGWalk", h.WalkSpeed); h:SetAttribute("XGJump", h.JumpPower); h:SetAttribute("XGJumpH", h.JumpHeight)
	end
	h.WalkSpeed = 0; h.JumpPower = 0; h.JumpHeight = 0
	model:SetAttribute("XGFrozen", frozen or false)
	local token = (h:GetAttribute("XGStunN") or 0) + 1; h:SetAttribute("XGStunN", token)
	task.delay(dur, function()
		if h.Parent and h:GetAttribute("XGStunN") == token then
			h.WalkSpeed = h:GetAttribute("XGWalk") or 16; h.JumpPower = h:GetAttribute("XGJump") or 50; h.JumpHeight = h:GetAttribute("XGJumpH") or 7.2
			h:SetAttribute("XGWalk", nil); h:SetAttribute("XGJump", nil); h:SetAttribute("XGJumpH", nil)
			model:SetAttribute("XGFrozen", false)
		end
	end)
end

local function slowSelf(char, walk, dur)
	local h = char:FindFirstChildOfClass("Humanoid"); if not h then return end
	local old = h:GetAttribute("XGSelfWalk") or h.WalkSpeed
	h:SetAttribute("XGSelfWalk", old); h.WalkSpeed = walk
	local n = (h:GetAttribute("XGSelfN") or 0) + 1; h:SetAttribute("XGSelfN", n)
	task.delay(dur, function()
		if h.Parent and h:GetAttribute("XGSelfN") == n and h:GetAttribute("XGSelfWalk") then
			h.WalkSpeed = h:GetAttribute("XGSelfWalk"); h:SetAttribute("XGSelfWalk", nil)
		end
	end)
end

local function facing(hrp)
	local f = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
	return f.Magnitude > 0.1 and f.Unit or Vector3.new(0, 0, -1)
end

-- COUNTER HIT (round 4, fighting-game lesson): a hit that lands during the target's own startup (before its first
-- active frame) does +25% damage, a longer hitstun, and cancels their attack. NPCs / other weapons can opt in by
-- setting the model attribute XGStartupUntil (os.clock time) - also the test hook.
local function isCounter(m)
	if (m:GetAttribute("XGStartupUntil") or 0) > os.clock() then return true end
	local s = state[m]
	if not (s and s.strikeAt and s.strikeName) then return false end
	local a = A[s.strikeName]
	local h1 = a and a.hits and a.hits[1]
	return h1 ~= nil and os.clock() - s.strikeAt < h1.t
end

-- run a choreographed strike: lunge + timed box hits (server) + the move on every client
local function strike(char, st, name, opts)
	local atk = A[name]
	local hrp = char.HumanoidRootPart
	local plr = Players:GetPlayerFromCharacter(char)
	st.strikeN = (st.strikeN or 0) + 1                 -- a newer strike (M1+M2 launcher) cancels this one's pending hits
	local tok = st.strikeN
	st.strikeAt = os.clock(); st.strikeName = name
	playAnim(char, name)
	remote:FireAllClients("FX", "Move", { char = char, name = name, awake = st.awake })
	if atk.lunge and plr then
		task.delay(atk.lunge.t, function()
			if not char.Parent then return end
			local d = facing(hrp)
			if opts and opts.lockTo and opts.lockTo.Parent then
				local to = (opts.lockTo.Position - hrp.Position) * Vector3.new(1, 0, 1)
				if to.Magnitude > 0.5 then d = to.Unit end
			end
			remote:FireClient(plr, "Dash", d * atk.lunge.speed * (opts and opts.lungeK or 1), atk.lunge.dur, true, "string")   -- "string": only if they hold forward (client)
		end)
	end
	for _, hit in ipairs(atk.hits or {}) do
		task.delay(hit.t, function()
			if not char.Parent or st.strikeN ~= tok then return end
			local f = (opts and opts.lockTo and opts.lockTo.Parent and ((opts.lockTo.Position - hrp.Position) * Vector3.new(1, 0, 1)))
			f = (f and f.Magnitude > 0.5) and f.Unit or facing(hrp)
			local cf = CFrame.lookAt(hrp.Position, hrp.Position + f) * hit.offset
			local hits = targetsInBox(char, cf, hit.size)
			if opts and opts.lockTo and opts.lockTo.Parent and opts.reach
				and (opts.lockTo.Position - hrp.Position).Magnitude <= opts.reach then
				local m = modelOf(opts.lockTo, char)
				if m and not table.find(hits, m) then table.insert(hits, m) end
			end
			local dmg = (st.awake and (hit.dmgAwake or hit.dmg * AWAKE_M1)) or hit.dmg
			local counter = false
			for _, m in ipairs(hits) do
				local ctr = isCounter(m)
				if ctr then
					counter = true
					if state[m] then state[m].strikeN = (state[m].strikeN or 0) + 1 end     -- their attack is cancelled
					m:SetAttribute("XGStartupUntil", nil)
				end
				damage(char, m, ctr and dmg * 1.25 or dmg, hit.flame and "flame" or (hit.heavy and "heavy" or "hit"))
				if combatHook and combatHook(char, st, m, hit, f) then      -- Phase 4: launch / juggle / slam handle their own knock
				else
					local kv = f * (hit.knock or 0) * (st.awake and 1.25 or 1)
					knock(m, kv + Vector3.new(0, hit.up or 0, 0))
					if hitstunHook then hitstunHook(char, m, hit, kv) end
					if ctr then stun(m, hit.heavy and 0.95 or 0.75) end
				end
			end
			-- whiff recovery (Phase 4): a heavy or finishing blow that hits nothing leaves you open a moment longer
			if #hits == 0 and (hit.heavy or hit.fin) then st.busyUntil = math.max(st.busyUntil or 0, os.clock() + 0.25) end
			-- v4 Phase 1 hit-confirm cancel: a LANDED light hit lets the next one come out early (whiffs keep the full recovery)
			if #hits > 0 and not (hit.heavy or hit.fin or hit.launch or hit.slam) then st.busyUntil = math.min(st.busyUntil or 0, os.clock() + 0.07) end
			remote:FireAllClients("FX", "Hit", { char = char, name = name, pos = cf.Position, dir = f, side = hit.side,
				heavy = hit.heavy, flame = hit.flame, fin = hit.fin, palm = hit.palm, awake = st.awake, landed = #hits > 0, targets = hits, counter = counter })
			if hit.flame then playAt("Blast", hrp, #hits > 0 and 1.25 or 1.4)
			else playAt(#hits > 0 and "Hit" or "Swing", hrp, hit.heavy and 0.85 or (1 + math.random() * 0.15)) end
		end)
	end
	if atk.shake or (opts and opts.sound) then playAt(opts and opts.sound or "Swing", hrp, 0.8) end
end

-- ===================================================================== abilities
local ABIL = {}

-- nearest living target in front (HYPER lock-on); returns its root part or nil
local function lockTarget(char, range, cosMin)
	local hrp = char.HumanoidRootPart
	local f = facing(hrp)
	local best, bestD
	for _, m in ipairs(targetsNear(char, hrp.Position, range)) do
		local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if r then
			local to = (r.Position - hrp.Position) * Vector3.new(1, 0, 1)
			local d = to.Magnitude
			if d > 0.1 and (not cosMin or to.Unit:Dot(f) >= cosMin) and (not bestD or d < bestD) then best, bestD = r, d end
		end
	end
	return best
end
-- Hyper Intuition on punches: snap to face the target in front, a stronger flame-assisted step in
hyperLock = function(char)
	local r = lockTarget(char, LOCK_RANGE, LOCK_COS)
	if not r then return { lungeK = 1.5 } end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then remote:FireClient(plr, "Face", r.Position) end
	-- flame-step: the lunge grows with the gap so the body visibly arrives; the server lags the player's movement
	-- (~0.35 s), so a locked target inside LOCK_REACH counts as in the hit box
	local dist = ((r.Position - char.HumanoidRootPart.Position) * Vector3.new(1, 0, 1)).Magnitude
	return { lockTo = r, lungeK = math.clamp((dist - 2.5) / 1.0, 1.5, 9), reach = LOCK_REACH }
end

local function stopFlight(char, st)
	if not st.flying then return end
	st.flying = false
	char:SetAttribute("XGFlying", false)
	char:SetAttribute("XGBoost", false)
	if st.flyLoop then st.flyLoop:Destroy(); st.flyLoop = nil end
end

-- N (Dying Will only): Ultimate Dying Will Mode. A 2.3 s cutscene (FX.UltSeq): dark, the flame turns pure, a camera
-- orbit, then a pressure wave at 1.5 s. No moves yet (user, 2026-11-21): stat boosts only (+20% damage, faster flight).
function ABIL.Ultimate(char, st)
	if st.ult or not st.awake then return end
	local hrp = char.HumanoidRootPart
	local DUR = A.UltSeq.dur          -- 2026-11-23: the long cutscene (XGCutscene); nothing can hurt you during it
	if st.flying then stopFlight(char, st) end
	st.busyUntil = os.clock() + DUR; st.iUntil = os.clock() + DUR
	slowSelf(char, 0, DUR)
	playAnim(char, "UltSeq")
	remote:FireAllClients("FX", "UltSeq", { char = char })
	playAt("Charge", hrp, 0.55)
	task.delay(5, function()
		if not (char.Parent and state[char] == st and st.awake) then return end
		st.ult = true
		char:SetAttribute("XGUlt", true)
		playAt("Ignite", hrp, 0.6); playAt("Blast", hrp, 0.6)
		for _, m in ipairs(targetsNear(char, hrp.Position, 22)) do
			local r = m:FindFirstChild("HumanoidRootPart")
			local away = r and (r.Position - hrp.Position) * Vector3.new(1, 0, 1) or Vector3.zero
			knock(m, (away.Magnitude > 0.1 and away.Unit * 60 or Vector3.zero) + Vector3.new(0, 30, 0))
		end
	end)
end

function ABIL.Toggle(char, st)
	local hrp = char.HumanoidRootPart
	if st.ult then                      -- B in Ultimate steps back down to Dying Will
		st.ult = false
		char:SetAttribute("XGUlt", false)
		st.busyUntil = os.clock() + 0.7
		remote:FireAllClients("FX", "UltCalm", { char = char })
		playAt("Douse", hrp)
		return
	end
	if not st.awake then
		-- the awakening: crouch + cross arms (0-0.66, trembling), EXPLODE at 0.76, settle (busy for the whole thing)
		local atk = A.Awaken
		if st.flying then stopFlight(char, st) end
		st.busyUntil = os.clock() + atk.dur; st.iUntil = os.clock() + atk.dur
		slowSelf(char, 0, atk.dur)
		playAnim(char, "Awaken")
		remote:FireAllClients("FX", "AwakenSeq", { char = char })
		playAt("Charge", hrp, 0.7)
		task.delay(4.6, function()
			if not (char.Parent and state[char] == st) then return end
			st.awake = true
			build(char)
			playAt("Ignite", hrp, 0.85); playAt("Blast", hrp, 0.8)
			-- the burst shoves anyone close away
			for _, m in ipairs(targetsNear(char, hrp.Position, 12)) do
				local r = m:FindFirstChild("HumanoidRootPart")
				local away = r and (r.Position - hrp.Position) * Vector3.new(1, 0, 1) or Vector3.zero
				knock(m, (away.Magnitude > 0.1 and away.Unit * 24 or Vector3.zero) + Vector3.new(0, 12, 0))      -- calmer awakening (2026-11-21)
			end
		end)
	else
		stopFlight(char, st)
		st.busyUntil = os.clock() + A.Calm.dur * 0.6
		playAnim(char, "Calm")
		remote:FireAllClients("FX", "CalmSeq", { char = char })
		task.delay(0.28, function()
			if not (char.Parent and state[char] == st) then return end
			st.awake = false
			build(char)
			playAt("Douse", hrp)
		end)
	end
end

-- ===================================================================== Phase 4 (2026-11-21): combat strings + air combat
-- Ground M1: Jab, Cross, Hook, [Uppercut | hold Space: Rising Fist launcher | hold S: Breaker ender], Straight.
-- M2 (shift-lock): Palm Strike, Twin Palm, Flame Punch.   M1 + M2 within 0.09 s: Ascension launcher.
-- Air M1: Jab, Cross, Hook, Axe (ender).   Air M2: Meteor Slam (the floor bounces them once per combo).
-- Juggle (the scythe's model): a launched target is carried 4.2 in front / 0.6 up of the attacker while the attacker
-- hangs in the air. Each air hit extends the hold (1.2 s, a little less every hit = gravity scaling); the combo ends
-- after Motion.AIR_MAX air hits. Every hit stuns (hitstun); heavy knocks into a wall splat; whiffed heavies recover slower.
local JUGGLE_HOLD, JUGGLE_FWD, JUGGLE_UP = 1.2, 4.2, 0.6
local juggle = {}          -- [model] = { by = char, untilT, hits, att, ap, ao }
local bounced = {}         -- [model] = os.clock() of its last floor bounce
local function hrpOf(m) return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end
local function floorNear(char, depth)
	local r = hrpOf(char); if not r then return nil end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
	return workspace:Raycast(r.Position, Vector3.new(0, -(depth or 4.2), 0), rp)
end
local function juggleEnd(m)
	local j = juggle[m]; if not j then return end
	juggle[m] = nil
	if j.att then j.att:Destroy() end
	if m.Parent then m:SetAttribute("XGJuggleBy", nil); m:SetAttribute("XGJuggleUntil", nil) end
end
local function juggleSet(m, j, dur)
	j.untilT = os.clock() + dur
	local st = state[j.by]; if st then st.juggleUntil = math.max(st.juggleUntil or 0, j.untilT) end
	if Players:GetPlayerFromCharacter(m) then m:SetAttribute("XGJuggleUntil", workspace:GetServerTimeNow() + dur) end
	stun(m, dur + 0.35)
	local plr = Players:GetPlayerFromCharacter(j.by)
	if plr then remote:FireClient(plr, "AirHang", dur + 0.15) end
end
local function juggleStart(char, st, m)
	local r = hrpOf(m); if not r or r.Anchored then return end
	juggleEnd(m)
	local j = { by = char, hits = 0 }
	juggle[m] = j
	bounced[m] = nil
	if Players:GetPlayerFromCharacter(m) then
		m:SetAttribute("XGJuggleBy", char.Name)            -- a player target's own client carries itself (XGlovesClient)
	else
		local att = Instance.new("Attachment"); att.Name = "XGJuggle"; att.Parent = r
		local ap = Instance.new("AlignPosition"); ap.Mode = Enum.PositionAlignmentMode.OneAttachment; ap.Attachment0 = att
		ap.MaxForce = 1e6; ap.Responsiveness = 60; ap.MaxVelocity = 160; ap.Position = r.Position; ap.Parent = att
		local ao = Instance.new("AlignOrientation"); ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.Attachment0 = att
		ao.MaxTorque = 1e6; ao.Responsiveness = 40; ao.CFrame = r.CFrame.Rotation; ao.Parent = att
		j.att, j.ap, j.ao = att, ap, ao
		pcall(function() r:SetNetworkOwner(nil) end)      -- the server owns the dummy so the carry is smooth
	end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then remote:FireClient(plr, "Rise", Vector3.new(0, 44, 0), 0.2) end   -- you rise with them, then hang
	juggleSet(m, j, 1.5)
end
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for m, j in pairs(juggle) do
		local br = j.by.Parent and hrpOf(j.by)
		local h = m:FindFirstChildOfClass("Humanoid")
		if now > j.untilT or not m.Parent or not br or not h or h.Health <= 0 then juggleEnd(m)
		elseif j.ap then
			local f = facing(br)
			j.ap.Position = br.Position + f * JUGGLE_FWD + Vector3.new(0, JUGGLE_UP, 0)
			j.ao.CFrame = CFrame.lookAt(Vector3.zero, -f)
		end
	end
end)

-- wall splat: a hard knock that meets a wall within 0.75 s stops dead against it, stunned
local function wallWatch(char, m, kv)
	if kv.Magnitude < 30 then return end
	local r = hrpOf(m); if not r then return end
	local dir = (kv * Vector3.new(1, 0, 1)); if dir.Magnitude < 1 then return end
	dir = dir.Unit
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { m, char }
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not r.Parent or os.clock() - t0 > 0.75 then conn:Disconnect(); return end
		local hit = workspace:Raycast(r.Position, dir * 1.9, rp)
		if hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.6 and not modelOf(hit.Instance, char) then
			conn:Disconnect()
			local kd = r:FindFirstChild("XGKnock"); if kd then kd:Destroy() end
			knock(m, Vector3.new(0, -4, 0))
			stun(m, 1.0)
			remote:FireAllClients("FX", "WallSplat", { pos = hit.Position, normal = hit.Normal, target = m, by = char })
			playAt("Hit", r, 0.7)
		end
	end)
end

-- Meteor Slam: driven into the floor; the first slam of a combo bounces them back up for a follow-up
local function slamDown(char, st, m, f)
	juggleEnd(m); st.juggleUntil = 0
	local r = hrpOf(m); if not r then return end
	knock(m, Vector3.new(0, -120, 0) + f * 6)
	stun(m, 1.6)
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then remote:FireClient(plr, "Dash", Vector3.new(0, -70, 0), 0.5) end      -- you follow them down (stops at the floor)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { m, char }
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not r.Parent or os.clock() - t0 > 1.5 then conn:Disconnect(); return end
		local hit = workspace:Raycast(r.Position, Vector3.new(0, -3.4, 0), rp)
		if hit then
			conn:Disconnect()
			local first = not bounced[m] or os.clock() - bounced[m] > 4
			remote:FireAllClients("FX", "Bounce", { pos = hit.Position, target = m, first = first })
			playAt("Hit", r, 0.6)
			if first then bounced[m] = os.clock(); knock(m, Vector3.new(0, 40, 0) + f * 3) end
			stun(m, 1.2)
		end
	end)
end

combatHook = function(char, st, m, hit, f)
	if hit.launch then juggleStart(char, st, m); return true end
	if hit.slam then slamDown(char, st, m, f); return true end
	if not hit.air then return false end
	local j = juggle[m]
	if j and j.by == char then
		j.hits = j.hits + 1
		if hit.fin or j.hits >= Motion.AIR_MAX then
			juggleEnd(m); st.juggleUntil = 0
			local kv = hit.fin and f * (hit.knock or 40) or f * 8
			knock(m, kv + Vector3.new(0, hit.up or -20, 0))
			stun(m, 0.9)
			if hit.fin then wallWatch(char, m, kv) end
			local plr = Players:GetPlayerFromCharacter(char); if plr then remote:FireClient(plr, "AirHang", 0.25) end
		else
			juggleSet(m, j, JUGGLE_HOLD * 0.85 ^ (j.hits - 1))      -- gravity scaling: each air hit holds a little less
		end
		return true
	end
	knock(m, f * (hit.knock or 6) + Vector3.new(0, hit.up or 4, 0)); stun(m, 0.4)   -- an air hit on someone not in your juggle
	return true
end
hitstunHook = function(char, m, hit, kv)
	stun(m, hit.heavy and 0.6 or 0.38)
	if hit.heavy or hit.fin then wallWatch(char, m, kv) end
end

local function comboArg(arg)
	if typeof(arg) ~= "table" then return {} end
	return { space = arg.space == true, back = arg.back == true, air = arg.air == true }
end
local function inAir(char, st, a)
	if st.flying then return false end
	if (st.juggleUntil or 0) > os.clock() then return true end
	return a.air and not floorNear(char, 4.2)
end

function ABIL.M1(char, st, arg)
	local a = comboArg(arg)
	local now = os.clock()
	local juggling = (st.juggleUntil or 0) > now
	local n = (now - (st.m1At or 0) < Motion.COMBO_RESET) and (st.m1N or 0) % #Motion.M1_STRING + 1 or 1
	-- hit 4 branches on what you hold (checked first: holding Space has already lifted you off the floor)
	if n == 4 and not juggling and not st.flying and (a.space or a.back) then
		local name = a.space and "RisingFist" or "Breaker"
		st.m1N, st.m1At = 0, now
		st.busyUntil = now + A[name].cd
		strike(char, st, name, st.awake and hyperLock(char) or nil)
		return
	end
	if inAir(char, st, a) then
		st.airN = (now - (st.airAt or 0) < 1.0) and (st.airN or 0) % #Motion.AIR_STRING + 1 or 1
		st.airAt = now
		local name = Motion.AIR_STRING[st.airN]
		if st.airN == #Motion.AIR_STRING then st.airN = 0 end
		st.busyUntil = now + A[name].cd
		local plr = Players:GetPlayerFromCharacter(char)
		if plr and not juggling then remote:FireClient(plr, "AirHang", 0.6) end
		strike(char, st, name, st.awake and hyperLock(char) or nil)
		return
	end
	local name = Motion.M1_STRING[n]
	st.m1N, st.m1At = n, now
	st.busyUntil = now + A[name].cd
	strike(char, st, name, st.awake and hyperLock(char) or nil)
end

function ABIL.M2(char, st, arg)
	local a = comboArg(arg)
	local now = os.clock()
	if inAir(char, st, a) then
		if now - (st.slamAt or -1e9) < 1.2 then return end
		st.slamAt = now; st.airN = 0
		st.busyUntil = now + A.AirSlam.cd
		strike(char, st, "AirSlam", st.awake and hyperLock(char) or nil)
		playAt("Charge", char.HumanoidRootPart, 1.6)
		return
	end
	local fp = A.FlamePunch
	local n = (now - (st.m2At or -1e9) < Motion.COMBO_RESET) and (st.m2N or 0) % #Motion.M2_STRING + 1 or 1
	if n == 1 and now - (st.m2EndAt or -1e9) < (st.awake and fp.cd or fp.cdBase) then return end    -- the string's cooldown
	local name = Motion.M2_STRING[n]
	st.m2N, st.m2At = n, now
	st.m1N = 0                                   -- M2 resets the M1 string
	if name == "FlamePunch" then
		st.m2N, st.m2EndAt = 0, now
		st.busyUntil = now + 0.6
		strike(char, st, "FlamePunch", st.awake and hyperLock(char) or nil)
		playAt("Charge", char.HumanoidRootPart, 1.8)
		task.delay(fp.fx.thruster[1], function() if char.Parent then playAt("Jet", char.HumanoidRootPart, 1.35) end end)
	else
		st.busyUntil = now + A[name].cd
		strike(char, st, name, st.awake and hyperLock(char) or nil)
	end
end

-- M1 + M2 pressed together: Ascension launcher (ground); in the air it's the slam
function ABIL.Launch(char, st, arg)
	local a = comboArg(arg)
	if inAir(char, st, a) then return ABIL.M2(char, st, arg) end
	local now = os.clock()
	if now - (st.launchAt or -1e9) < 2.0 then return end
	st.launchAt = now
	st.m1N, st.m2N = 0, 0
	st.busyUntil = now + A.Ascend.cd
	strike(char, st, "Ascend", st.awake and hyperLock(char) or nil)
	playAt("Jet", char.HumanoidRootPart, 1.5)
end

-- ---------------------------------------------------------------- awakened: flight
function ABIL.Flight(char, st)
	local C = CFG.Flight
	local hrp = char.HumanoidRootPart
	if st.flying then stopFlight(char, st); playAt("Douse", hrp); return end
	st.flying = true
	char:SetAttribute("XGAnim", "")
	char:SetAttribute("XGFlying", true)
	playAt("Ignite", hrp, 1.2)
	st.flyLoop = playAt("Jet", hrp, 0.8, true)
	if st.flyLoop then st.flyLoop.Volume = 0.45 end
	remote:FireAllClients("FX", "FlightStart", { char = char })
	task.spawn(function()
		while st.flying and char.Parent do
			local v = hrp.AssemblyLinearVelocity
			local jet = v.Magnitude > 15 and -v.Unit or Vector3.new(0, -1, 0)
			for _, m in ipairs(targetsNear(char, hrp.Position + jet * 6, 4.5)) do damage(char, m, C.burn, "flame") end
			task.wait(C.tick)
		end
	end)
end

local function xFire(char, st)
	local C = CFG.XBurner
	local t0 = st.xCharge
	if not t0 then return end
	st.xCharge = nil
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	local held = math.clamp(os.clock() - t0, C.minCharge, C.maxCharge)
	local k = (held - C.minCharge) / (C.maxCharge - C.minCharge)          -- 0..1
	local function lerp(r) return r[1] + (r[2] - r[1]) * k end
	local L, R = lerp(C.length), lerp(C.radius)
	st.busyUntil = os.clock() + A.XBurnerFire.dur
	playAnim(char, "XBurnerFire")
	slowSelf(char, 0, C.fire)
	local dir = facing(hrp)
	local rh = char:FindFirstChild("RightHand")
	local origin = (rh and rh.Position or hrp.Position) + dir * 1.2
	remote:FireAllClients("FX", "XFire", { char = char, origin = origin, dir = dir, length = L, radius = R, dur = C.fire, power = k })
	playAt("Blast", hrp)
	local hit = {}
	for step = 0, L, R do
		for _, m in ipairs(targetsNear(char, origin + dir * step, R * (0.55 + 0.45 * step / L))) do
			if not hit[m] then
				hit[m] = true
				damage(char, m, math.floor(lerp(C.dmg) + 0.5), "flame")
				knock(m, dir * lerp(C.knock) + Vector3.new(0, 25, 0))
			end
		end
	end
end
-- HOLD Z: the stance holds and the user's wind gathers round you (client FX "XCharge") until release or full charge
function ABIL.XBurner(char, st)
	local C = CFG.XBurner
	local hrp = char.HumanoidRootPart
	local t0 = os.clock()
	st.xCharge = t0
	st.busyUntil = t0 + C.maxCharge + C.fire + 0.5
	playAnim(char, "XBurnerCharge")
	slowSelf(char, 0, C.maxCharge + 0.1)
	remote:FireAllClients("FX", "XCharge", { char = char, max = C.maxCharge })
	playAt("Charge", hrp)
	task.delay(C.maxCharge, function()                -- full charge fires by itself
		if st.xCharge == t0 and char.Parent then xFire(char, st) end
	end)
end
function ABIL.XBurnerRelease(char, st)
	local C = CFG.XBurner
	local t0 = st.xCharge; if not t0 then return end
	local wait = C.minCharge - (os.clock() - t0)
	if wait > 0 then
		task.delay(wait, function() if st.xCharge == t0 and char.Parent then xFire(char, st) end end)
	else xFire(char, st) end
end

function ABIL.Axle(char, st)
	local C = CFG.Axle
	local hrp = char.HumanoidRootPart
	local dir = facing(hrp)
	st.busyUntil = os.clock() + A.Axle.dur
	playAnim(char, "Axle")
	local plr = Players:GetPlayerFromCharacter(char)
	remote:FireAllClients("FX", "AxleDash", { char = char, dur = C.dash + C.dashAt })
	task.delay(C.dashAt, function()
		if plr and char.Parent then remote:FireClient(plr, "Dash", dir * C.speed, C.dash, true) end   -- true: stop on contact
		playAt("Jet", hrp, 1.2)
	end)
	task.delay(C.dashAt, function()
		local t0 = os.clock()
		while os.clock() - t0 < C.dash + 0.45 and char.Parent do      -- + the delay before the server sees the dash
			if #targetsNear(char, hrp.Position + dir * 2.5, C.radius * 0.6) > 0 then break end
			task.wait(0.03)
		end
		if plr then remote:FireClient(plr, "StopDash") end
		if not char.Parent then return end
		local pos = hrp.Position + dir * 3
		local hits = targetsNear(char, pos, C.radius)
		for _, m in ipairs(hits) do
			damage(char, m, C.dmg, "flame")
			knock(m, dir * C.knock + Vector3.new(0, 35, 0))
		end
		remote:FireAllClients("FX", "AxleBlast", { char = char, pos = pos, dir = dir, hit = #hits > 0 })
		playAt("Blast", hrp, 1.15)
	end)
end

function ABIL.Zero(char, st)
	local C = CFG.Zero
	local hrp = char.HumanoidRootPart
	local dir = facing(hrp)
	st.busyUntil = os.clock() + A.Zero.dur
	playAnim(char, "Zero")
	remote:FireAllClients("FX", "ZeroWindup", { char = char, dur = C.windup })
	playAt("Freeze", hrp, 1.2)
	task.delay(C.windup, function()
		if not char.Parent then return end
		local best, bestD
		for _, m in ipairs(targetsNear(char, hrp.Position + dir * C.range * 0.5, C.range * 0.6)) do
			local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if r then
				local to = r.Position - hrp.Position
				if to.Magnitude <= C.range and to.Unit:Dot(dir) > math.cos(math.rad(35)) and (not bestD or to.Magnitude < bestD) then best, bestD = m, to.Magnitude end
			end
		end
		remote:FireAllClients("FX", "ZeroFire", { char = char, dir = dir, target = best, dur = C.freeze })
		if best then
			damage(char, best, C.dmg, "ice")
			stun(best, C.freeze, true)
			playAt("Freeze", best:FindFirstChild("HumanoidRootPart") or hrp, 0.9)
		end
	end)
end

-- ---------------------------------------------------------------- HYPER: Cyclone Drive (Z)
-- jet into a tight orbit round the nearest target; the flame vortex left behind drags it in and lifts it, then erupts
function ABIL.Cyclone(char, st)
	local C = CFG.Cyclone
	local hrp = char.HumanoidRootPart
	local plr = Players:GetPlayerFromCharacter(char)
	local tgt = lockTarget(char, C.find)
	local centre = tgt and tgt.Position or (hrp.Position + facing(hrp) * (C.radius + 1))
	centre = Vector3.new(centre.X, hrp.Position.Y, centre.Z)
	st.busyUntil = os.clock() + A.Cyclone.dur
	playAnim(char, "Cyclone")
	remote:FireAllClients("FX", "CycloneStart", { char = char, centre = centre, radius = C.radius, dur = C.orbit })
	if plr then remote:FireClient(plr, "Orbit", centre, C.radius, C.orbit) end
	playAt("Jet", hrp, 1.1); playAt("Charge", hrp, 1.3)
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < C.orbit and char.Parent do
			for _, m in ipairs(targetsNear(char, centre, C.radius + 2.5)) do
				damage(char, m, C.tickDmg, "flame")
				stun(m, 0.35)
				local r = m:FindFirstChild("HumanoidRootPart")
				local inward = r and (centre - r.Position) * Vector3.new(1, 0, 1) or Vector3.zero
				knock(m, (inward.Magnitude > 0.5 and inward.Unit * 14 or Vector3.zero) + Vector3.new(0, 12, 0))
			end
			task.wait(C.tick)
		end
		if not char.Parent then return end
		remote:FireAllClients("FX", "CycloneEnd", { char = char, centre = centre, radius = C.radius })
		playAt("Blast", hrp, 1.05)
		for _, m in ipairs(targetsNear(char, centre, C.radius + 3)) do
			damage(char, m, C.finalDmg, "flame")
			knock(m, Vector3.new(0, 58, 0))
			stun(m, 0.8)
		end
	end)
end

-- ---------------------------------------------------------------- HYPER: Nova Fist (X)
-- the fist swells with flame while the rear palm braces as a thruster, then a jet-dash into a detonation
function ABIL.NovaFist(char, st)
	local C = CFG.NovaFist
	local hrp = char.HumanoidRootPart
	local plr = Players:GetPlayerFromCharacter(char)
	local tgt = lockTarget(char, 30, math.cos(math.rad(60)))
	if tgt and plr then remote:FireClient(plr, "Face", tgt.Position) end
	st.busyUntil = os.clock() + A.NovaFist.dur
	playAnim(char, "NovaFist")
	slowSelf(char, 0, C.charge)
	remote:FireAllClients("FX", "NovaCharge", { char = char, dur = C.charge })
	playAt("Charge", hrp, 0.8)
	task.delay(C.charge, function()
		if not char.Parent then return end
		local dir = facing(hrp)
		if tgt and tgt.Parent then
			local to = (tgt.Position - hrp.Position) * Vector3.new(1, 0, 1)
			if to.Magnitude > 0.5 then dir = to.Unit end
		end
		if plr then remote:FireClient(plr, "Dash", dir * C.speed, C.dash, true) end
		remote:FireAllClients("FX", "NovaDash", { char = char, dur = C.dash })
		playAt("Jet", hrp, 1.0)
		local t0 = os.clock()
		while os.clock() - t0 < C.dash + 0.45 and char.Parent do
			if #targetsNear(char, hrp.Position + dir * 2.5, 3.2) > 0 then break end
			task.wait(0.03)
		end
		if plr then remote:FireClient(plr, "StopDash") end
		if not char.Parent then return end
		local pos = hrp.Position + dir * 3
		local hits = targetsNear(char, pos, C.radius)
		for _, m in ipairs(hits) do
			damage(char, m, C.dmg, "flame")
			knock(m, dir * C.knock + Vector3.new(0, 40, 0))
		end
		remote:FireAllClients("FX", "NovaBlast", { char = char, pos = pos, dir = dir, radius = C.radius, hit = #hits > 0 })
		playAt("Blast", hrp, 0.75); playAt("Blast", hrp, 1.1)
	end)
end

-- ---------------------------------------------------------------- HYPER: Sky Volley (V)
-- six alternating palm shots at the target in front - calm, exact, each one travels and lands
function ABIL.Volley(char, st)
	local C = CFG.Volley
	local hrp = char.HumanoidRootPart
	local plr = Players:GetPlayerFromCharacter(char)
	local tgt = lockTarget(char, C.range, math.cos(math.rad(45)))
	if tgt and plr then remote:FireClient(plr, "Face", tgt.Position) end
	st.busyUntil = os.clock() + A.Volley.dur
	playAnim(char, "Volley")
	slowSelf(char, 6, A.Volley.dur)
	for i, t in ipairs(C.shots) do
		task.delay(t, function()
			if not char.Parent then return end
			local side = (i % 2 == 1) and "R" or "L"
			local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
			local from = (hand and hand.Position or hrp.Position) + facing(hrp) * 0.8
			local to = (tgt and tgt.Parent) and tgt.Position or (from + facing(hrp) * C.range)
			local travel = (to - from).Magnitude / C.speed
			remote:FireAllClients("FX", "Bolt", { char = char, side = side, to = to, travel = travel })
			playAt("Jet", hrp, 1.9)
			task.delay(travel, function()
				local hits = targetsNear(char, to, 3)
				for _, m in ipairs(hits) do
					damage(char, m, C.dmg, "flame")
					knock(m, (to - from).Unit * 10 + Vector3.new(0, 4, 0))
				end
			end)
		end)
	end
end

-- ===================================================================== v4 moveset (2026-11-21)
-- every new move (XGMoves: 10 base + 11 Dying Will, ground + air, hold-to-charge) runs in XGMovesServer
local Moves = require(script:WaitForChild("XGMovesServer"))({
	remote = remote, state = state, damage = damage, knock = knock, stun = stun, slowSelf = slowSelf, facing = facing,
	targetsNear = targetsNear, targetsInBox = targetsInBox, playAnim = playAnim, playAt = playAt, stopFlight = stopFlight,
	lockTarget = lockTarget,
})
movesHook = Moves.hook

-- ===================================================================== equip / input
local function equipped(char)
	state[char] = state[char] or { awake = false, parts = {}, last = {}, busyUntil = 0 }
	state[char].awake = false
	build(char)
	playAt("Equip", char:FindFirstChild("HumanoidRootPart"))
	-- the summon: palms up, fire rises, the gloves form out of it, fists bump (XGlovesMotion "Summon" + FX.SummonGloves)
	state[char].busyUntil = os.clock() + 1.0
	playAnim(char, "Summon")
	remote:FireAllClients("FX", "SummonGloves", { char = char })
	local hrp = char:FindFirstChild("HumanoidRootPart")
	task.delay(0.3, function() if hrp and hrp.Parent then playAt("Ignite", hrp, 1.4) end end)
end
-- 2026-11-23 (user): an extra lit pair on the immortal Test Dummy, to check the fire on a body you can walk round
task.spawn(function()
	local d = workspace:WaitForChild("Test Dummy", 10); if not d then return end
	task.wait(1)
	state[d] = { awake = true, parts = {}, last = {}, busyUntil = 0, display = true }
	local ok, err = pcall(build, d); if not ok then warn("dummy gauntlets", err) end
	if state[d].intuit then state[d].intuit:Disconnect(); state[d].intuit = nil end
end)
local function unequipped(char)
	if state[char] then stopFlight(char, state[char]) end
	clear(char); hideHands(char, false)
	char:SetAttribute("XGAnim", ""); char:SetAttribute("XGAwake", false); char:SetAttribute("XGUlt", false)
	state[char] = nil
end

local function watch(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then return end
	char.ChildAdded:Connect(function(c) if c:IsA("Tool") and c.Name == TOOL_NAME then equipped(char) end end)
	char.ChildRemoved:Connect(function(c) if c:IsA("Tool") and c.Name == TOOL_NAME then unequipped(char) end end)
	char.AncestryChanged:Connect(function(_, parent) if not parent then state[char] = nil end end)
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(watch)
	if plr.Character then task.spawn(watch, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, plr in ipairs(Players:GetPlayers()) do onPlayer(plr) end

remote.OnServerEvent:Connect(function(plr, action, arg)
	local char = plr.Character
	local st = char and state[char]
	-- 2026-11-22: Ultimate flight BOOST (held on the client); only while flying in Ultimate
	if action == "Boost" then
		if st and char then char:SetAttribute("XGBoost", arg == true and st.flying == true and st.awake == true) end
		return
	end
	-- 2026-11-22 (user): flying fast into anything = an impact (all clients) + impact frame (flier / player hit);
	-- the ground ends the flight
	if action == "FlyImpact" then
		if not (st and st.flying and typeof(arg) == "table" and typeof(arg.pos) == "Vector3") then return end
		local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
		local sp0 = math.clamp(tonumber(arg.speed) or 0, 0, 650)
		if (arg.pos - hrp.Position).Magnitude > 40 + sp0 * 0.6 then return end   -- the server sees the flier ~0.35 s late
		local now = os.clock()
		if now - (st.flyImpactAt or 0) < 0.35 then return end
		st.flyImpactAt = now
		local sp = math.clamp(tonumber(arg.speed) or 0, 0, 650)
		local k = math.clamp(sp / 300, 0.3, 2.1)
		local n = (typeof(arg.normal) == "Vector3" and arg.normal.Magnitude > 0.1) and arg.normal.Unit or Vector3.yAxis
		local tgt = typeof(arg.target) == "Instance" and arg.target:IsA("Model") and arg.target ~= char and arg.target:FindFirstChildOfClass("Humanoid") and arg.target or nil
		for _, p in ipairs(Players:GetPlayers()) do      -- the flier already played it (no lag on their own screen)
			if p ~= plr then remote:FireClient(p, "FX", "FlyImpact", { char = char, pos = arg.pos, normal = n, k = k, ground = arg.ground == true, target = tgt }) end
		end
		playAt("Blast", hrp, 0.8 + 0.3 * k)
		local fwd = hrp.AssemblyLinearVelocity.Magnitude > 1 and hrp.AssemblyLinearVelocity.Unit or hrp.CFrame.LookVector
		-- 2026-11-23 (user: "greatly increase the impact damage", relative to speed): 0.25 a stud/s = 30 at 120 (base), 40-81 in
		-- Dying Will, 75-150 in Ultimate; the rim of the crater takes 45% of it. The blast reaches as far as the crater does.
		local R = 4.5 + 11 * k
		for _, m in ipairs(targetsNear(char, arg.pos, R)) do
			local r = m:FindFirstChild("HumanoidRootPart")
			local far = (r and m ~= tgt) and math.clamp((r.Position - arg.pos).Magnitude / R, 0, 1) or 0
			damage(char, m, math.max(15, sp * 0.25) * (1 - 0.55 * far), "impact")
			local flat = r and (r.Position - arg.pos) * Vector3.new(1, 0, 1)
			if r then knock(m, ((flat.Magnitude > 0.2 and flat or fwd * Vector3.new(1, 0, 1) + Vector3.new(0.01, 0, 0)).Unit) * (34 + 42 * k) * (1 - 0.4 * far) + Vector3.new(0, 26 + 20 * k, 0)) end
		end
		if arg.ground == true then stopFlight(char, st) end
		return
	end
	if typeof(action) == "string" and (action == "AIM" or action:sub(1, 3) == "MB:" or action:sub(1, 3) == "MR:") then
		if st then Moves.input(char, st, action, arg) end
		return
	end
	local f = ABIL[action]
	local cfg = CFG[action]
	if not (st and f and cfg) then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or not char:FindFirstChild("HumanoidRootPart") then return end
	if char:GetAttribute("XGFrozen") then return end
	if cfg.state == "awake" and not st.awake then return end           -- HYPER moves need the awakening
	if cfg.state == "base" and st.awake then return end                -- base specials are replaced by the HYPER set
	local now = os.clock()
	-- M1+M2 together: the second press arrives as "Launch" and cancels the punch the first press just started
	if action == "Launch" and now - (st.strikeAt or -1e9) < 0.2 then st.busyUntil = 0 end
	if now < (st.busyUntil or 0) and action ~= "Flight" and action ~= "XBurnerRelease" then
		-- input buffer (game-feel pass): an M1/M2 pressed in the last 0.25 s of the current move runs the moment it ends
		local left = st.busyUntil - now
		if (action == "M1" or action == "M2" or action == "Launch") and left <= 0.25 and not st.buffered then
			st.buffered = true
			task.delay(left + 0.01, function()
				st.buffered = false
				if char.Parent and state[char] == st and os.clock() >= (st.busyUntil or 0) then f(char, st, arg) end
			end)
		end
		return
	end
	if st.flying and action ~= "Flight" and action ~= "Toggle" and action ~= "M1" and action ~= "M2" then return end
	if now - (st.last[action] or -1e9) < cfg.cd then return end
	st.last[action] = now
	if cfg.cd > 1 then char:SetAttribute("XGCD_" .. action, workspace:GetServerTimeNow() + cfg.cd) end
	f(char, st, arg)
end)
