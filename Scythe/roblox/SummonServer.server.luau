-- Crimson Reaper Scythe (server side).
--  * Equip / unequip: stamps ScytheSummon / ScytheDesummon (server time) on the character so every client plays the
--    summon and de-summon (StarterPlayerScripts.ScytheClient); the wielder runs (WalkSpeed 28) while it is out.
--  * Input comes from the wielder's client over ReplicatedStorage.ScytheRemote ("M1", "M2", "LAUNCH" = both at once;
--    the tool's own Activated is off - ManualActivationOnly - so the client can tell M1, M2 and M1+M2 apart):
--      ground M1  -> the 5-hit M1 string     (attacks 1-5)
--      ground M2  -> the 3-hit M2 string     (attacks 6-8)
--      M1+M2      -> Ascension, the launcher (attack 9): throws the target up, the wielder jumps after it
--      air M1     -> air slashes             (attacks 10/11, alternating): the target keeps floating
--      air M2     -> Downfall                (attack 12): spikes the target into the ground and stuns it
--    Choreography, hit timings and hitboxes live in ReplicatedStorage.ScytheMotion (shared with the clients).
--  * Every hit is BROADCAST to all clients (ScytheRemote "Hit", model, dir, heavy, move) so each one plays the impact,
--    flinch and flash - every hit, not just the first (a tag removed and re-added in one frame never replicated).
--    A player victim's own client applies the movement (the server can't push a player-owned body); NPCs are moved
--    here. The attacker gets a hitstop (ScytheStopAt / ScytheStopDur / ScytheStopBank).
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Motion = require(RS:WaitForChild("ScytheMotion"))
local Remote = RS:WaitForChild("ScytheRemote")
local tool = script.Parent
tool.ManualActivationOnly = true
local RUN_SPEED = 28
local SUMMON_LOCK = 1.05
local COMBO_RESET = 1.4
local M1_STRING, M2_STRING, AIR_STRING = { 1, 2, 3, 4, 5 }, { 6, 7, 8 }, { 10, 11 }
local owner, busyUntil = nil, 0
local m1N, m1At, m2N, m2At, airN = 0, -math.huge, 0, -math.huge, 0

tool.Equipped:Connect(function()
	local char = tool.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	owner = char
	if not char:GetAttribute("ScytheSavedSpeed") then char:SetAttribute("ScytheSavedSpeed", hum.WalkSpeed) end
	hum.WalkSpeed = RUN_SPEED
	m1N, m2N, airN = 0, 0, 0
	char:SetAttribute("ScytheSummon", workspace:GetServerTimeNow())
end)

tool.Unequipped:Connect(function()
	local char = owner
	owner = nil
	if not (char and char.Parent) then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local saved = char:GetAttribute("ScytheSavedSpeed")
	if hum and saved then hum.WalkSpeed = saved end
	char:SetAttribute("ScytheSavedSpeed", nil)
	char:SetAttribute("ScytheDesummon", workspace:GetServerTimeNow())
end)

-- ------------------------------------------------------------------ hitstop
local function hitstop(char, dur)
	local now = workspace:GetServerTimeNow()
	local at, d = char:GetAttribute("ScytheStopAt"), char:GetAttribute("ScytheStopDur")
	local bank = char:GetAttribute("ScytheStopBank") or 0
	if at and d and at >= (char:GetAttribute("ScytheAttackAt") or 0) then bank += math.min(d, now - at) end   -- earlier stop of this attack
	char:SetAttribute("ScytheStopBank", bank)
	char:SetAttribute("ScytheStopAt", now)
	char:SetAttribute("ScytheStopDur", dur)
end
local function stopTotal(char, atAt)
	local now = workspace:GetServerTimeNow()
	local at, d = char:GetAttribute("ScytheStopAt"), char:GetAttribute("ScytheStopDur")
	if not (at and d) or at < atAt then return 0 end
	return (char:GetAttribute("ScytheStopBank") or 0) + math.clamp(now - at, 0, d)
end

-- ------------------------------------------------------------------ moving a victim (NPCs here, players on their client)
-- move = { vel = Vector3, dur = seconds, hold = seconds of floating after it, stun = seconds }
local function applyMove(root, move)
	-- a new move replaces the previous one (a float still holding the body would fight a slam)
	for _, old in ipairs(root:GetChildren()) do if old.Name == "ScytheMove" then old:Destroy() end end
	local att = Instance.new("Attachment"); att.Name = "ScytheMove"; att.Parent = root
	local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.MaxForce = 1e6
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = move.vel
	lv.Parent = root
	task.delay(move.dur, function()
		if move.hold and move.hold > 0 and lv.Parent then
			lv.VectorVelocity = move.holdVel or Vector3.zero   -- hang in the air for the air combo (or settle after a slam)
			task.delay(move.hold, function() lv:Destroy(); att:Destroy() end)
		else
			lv:Destroy(); att:Destroy()
		end
	end)
end

local function stun(model, hum, secs)
	local untilT = workspace:GetServerTimeNow() + secs
	if not model:GetAttribute("ScytheStunUntil") or model:GetAttribute("ScytheStunUntil") < workspace:GetServerTimeNow() then
		model:SetAttribute("ScytheStunWalk", hum.WalkSpeed)
		model:SetAttribute("ScytheStunJump", hum.UseJumpPower and hum.JumpPower or hum.JumpHeight)
	end
	model:SetAttribute("ScytheStunUntil", untilT)
	hum.WalkSpeed = 0
	if hum.UseJumpPower then hum.JumpPower = 0 else hum.JumpHeight = 0 end
	task.delay(secs + 0.02, function()
		if (model:GetAttribute("ScytheStunUntil") or 0) > workspace:GetServerTimeNow() then return end   -- re-stunned since
		local w, j = model:GetAttribute("ScytheStunWalk"), model:GetAttribute("ScytheStunJump")
		if w then hum.WalkSpeed = w end
		if j then if hum.UseJumpPower then hum.JumpPower = j else hum.JumpHeight = j end end
		model:SetAttribute("ScytheStunWalk", nil); model:SetAttribute("ScytheStunJump", nil)
	end)
end

local slamParams = RaycastParams.new(); slamParams.FilterType = Enum.RaycastFilterType.Exclude
-- how far a body has to fall before its feet touch the floor (other characters don't count as floor)
local function dropToFloor(model, root, hum)
	local ignore = { model }
	for _ = 1, 4 do
		slamParams.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -60, 0), slamParams)
		local m = hit and hit.Instance:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then table.insert(ignore, m)
		else
			local standing = root.Size.Y / 2 + (hum and hum.HipHeight or 2)
			return hit and math.max(0, root.Position.Y - hit.Position.Y - standing) or 20
		end
	end
	return 20
end

local function moveFor(h, dir, model, root, hum)
	if h.launch or h.air then
		return nil                     -- launched / air-hit targets are CARRIED by the juggle, not pushed
	elseif h.slam then
		-- drive it down only until it lands: pushing on into the floor makes the physics fling the body back up
		local drop = root and dropToFloor(model, root, hum) or 10
		-- then a short gentle downward settle instead of letting go (the floor would fling it back up)
		return { vel = Vector3.new(0, -70, 0) + dir * 5, dur = math.clamp(drop / 70, 0.02, 0.3), hold = 0.25, holdVel = Vector3.new(0, -6, 0), stun = h.stun }
	else
		local heavy = h.heavy or h.impact
		return { vel = dir * (h.knock or 20) * 0.65 + Vector3.new(0, (h.up or 10) * 0.35, 0), dur = heavy and 0.16 or 0.13, stun = h.stun }
	end
end

-- ------------------------------------------------------------------ the juggle
-- From the launcher hit until the air combo ends, the target is CARRIED in a spot just in front of the attacker
-- (rising with them, hanging there between hits). Every air hit extends it; Downfall, a ground attack or the timer
-- ends it. NPCs are carried here (AlignPosition); a player's own client carries itself (ScytheJuggleBy / Until).
-- The attacker hovers for as long as it lasts (ScytheAirUntil, flown by the wielder's own client).
local JUGGLE_OFFSET = CFrame.new(0, 0.6, -4.2)
local juggles = {}
local function endJuggle(victim)
	juggles[victim] = nil
	if victim.Parent then
		victim:SetAttribute("ScytheJuggleBy", nil); victim:SetAttribute("ScytheJuggleUntil", nil)
		local root = victim:FindFirstChild("HumanoidRootPart")
		if root then for _, n in ipairs({ "ScytheJuggle", "ScytheJuggleAtt" }) do local o = root:FindFirstChild(n); if o then o:Destroy() end end end
	end
end
local function setJuggle(victim, attacker, secs)
	local untilT = workspace:GetServerTimeNow() + secs
	juggles[victim] = { by = attacker, untilT = untilT }
	victim:SetAttribute("ScytheJuggleBy", attacker.Name)
	victim:SetAttribute("ScytheJuggleUntil", untilT)
	attacker:SetAttribute("ScytheAirUntil", math.max(attacker:GetAttribute("ScytheAirUntil") or 0, untilT))
end
local function endJugglesBy(attacker)
	for v, j in pairs(juggles) do if j.by == attacker then endJuggle(v) end end
	attacker:SetAttribute("ScytheAirUntil", 0)
end
game:GetService("RunService").Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	for v, j in pairs(juggles) do
		local hum = v:FindFirstChildOfClass("Humanoid")
		local aroot = j.by.Parent and j.by:FindFirstChild("HumanoidRootPart")
		if now > j.untilT or not v.Parent or not hum or hum.Health <= 0 or not aroot then
			endJuggle(v)
		elseif not Players:GetPlayerFromCharacter(v) then
			local root = v:FindFirstChild("HumanoidRootPart")
			if root then
				for _, o in ipairs(root:GetChildren()) do if o.Name == "ScytheMove" then o:Destroy() end end
				local att = root:FindFirstChild("ScytheJuggleAtt")
				if not att then att = Instance.new("Attachment"); att.Name = "ScytheJuggleAtt"; att.Parent = root end
				local ap = root:FindFirstChild("ScytheJuggle")
				if not ap then
					ap = Instance.new("AlignPosition"); ap.Name = "ScytheJuggle"; ap.Mode = Enum.PositionAlignmentMode.OneAttachment
					ap.Attachment0 = att; ap.MaxForce = 1e6; ap.Responsiveness = 45; ap.Parent = root
				end
				ap.Position = (aroot.CFrame * JUGGLE_OFFSET).Position
			end
		end
	end
end)

local function doHits(char, h)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local heavy = (h.heavy or h.impact) and true or false
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local parts = h.sphere and workspace:GetPartBoundsInRadius(root.Position, h.sphere, params)
		or workspace:GetPartBoundsInBox(root.CFrame * h.offset, h.box, params)
	local hit = {}
	for _, part in ipairs(parts) do
		local model = part:FindFirstAncestorOfClass("Model")
		local hum = model and model:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and not hit[model] then
			hit[model] = true
			hum:TakeDamage(h.damage)
			local vr = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
			local dir = vr and (vr.Position - root.Position) * Vector3.new(1, 0, 1) or Vector3.zero
			dir = dir.Magnitude > 0.1 and dir.Unit or root.CFrame.LookVector
			local move = moveFor(h, dir, model, vr, hum)
			if h.stun then stun(model, hum, h.stun) end
			if h.launch then setJuggle(model, char, 1.5)
			elseif h.air then setJuggle(model, char, 1.2)
			elseif h.slam then endJuggle(model) end
			-- server-owned bodies (NPCs) are moved here; a player's own client moves its character
			if move and vr and not vr.Anchored and not Players:GetPlayerFromCharacter(model) then applyMove(vr, move) end
			model:SetAttribute("ScytheHitAt", workspace:GetServerTimeNow())
			Remote:FireAllClients("Hit", model, dir, heavy, move)
		end
	end
	if next(hit) then hitstop(char, heavy and 0.1 or 0.065) end
end

local function startAttack(char, idx)
	local atk = Motion.ATTACKS[idx]
	local now = workspace:GetServerTimeNow()
	busyUntil = now + atk.cooldown
	if idx == 12 then
		char:SetAttribute("ScytheAirUntil", 0)                         -- Downfall: stop hovering, drop with the slam
	elseif atk.air then
		char:SetAttribute("ScytheAirUntil", math.max(char:GetAttribute("ScytheAirUntil") or 0, now + atk.dur + 0.4))
	elseif idx ~= 9 then
		endJugglesBy(char)                                               -- back on the ground: the juggle is over
	end
	char:SetAttribute("ScytheStopBank", 0)
	char:SetAttribute("ScytheAttackIdx", idx)
	char:SetAttribute("ScytheAttackAt", now)
	task.spawn(function()
		for _, h in ipairs(atk.hits) do
			-- the swing's own clock: real time minus any hitstop so far (a freeze pushes the later hits back with it)
			while workspace:GetServerTimeNow() - now - stopTotal(char, now) < h.t do
				task.wait()
				if char:GetAttribute("ScytheAttackAt") ~= now then return end
			end
			if owner == char and char.Parent and char:GetAttribute("ScytheAttackAt") == now then doHits(char, h) end
		end
	end)
end

local function canAttack(char, now)
	return char and char.Parent and now >= busyUntil and now - (char:GetAttribute("ScytheSummon") or 0) >= SUMMON_LOCK
end

local airParams = RaycastParams.new(); airParams.FilterType = Enum.RaycastFilterType.Exclude
local function airborne(char)
	local root, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
	if not (root and hum) then return false end
	-- only real ground counts: skip other characters (a target floating below in an air combo is not a floor)
	local ignore = { char }
	local hit
	for _ = 1, 4 do
		airParams.FilterDescendantsInstances = ignore
		hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), airParams)
		local m = hit and hit.Instance:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then table.insert(ignore, m) else break end
	end
	local standing = root.Size.Y / 2 + hum.HipHeight
	return not hit or (root.Position.Y - hit.Position.Y) > standing + 2   -- (lunges/crouches move the root ~1 stud; real air is ~10)
end

Remote.OnServerEvent:Connect(function(player, what, clientAir)
	local char = owner
	if not char or player.Character ~= char then return end
	local now = workspace:GetServerTimeNow()
	if not canAttack(char, now) then return end
	-- an air move when the juggle's air window is open (covers the launcher: the wielder's position reaches the server
	-- ~0.1-0.2 s late), or when the client AND the server both see the wielder off the ground (a lunge can make the
	-- client report "air" for a moment on its own)
	local inAir = (char:GetAttribute("ScytheAirUntil") or 0) > now or (clientAir == true and airborne(char))
	if what == "LAUNCH" then
		if inAir then startAttack(char, 12) else startAttack(char, 9) end
		m1N, m2N = 0, 0
	elseif what == "M1" then
		if inAir then
			airN = airN % #AIR_STRING + 1
			startAttack(char, AIR_STRING[airN])
		else
			m1N = (now - m1At < COMBO_RESET) and (m1N % #M1_STRING + 1) or 1
			m1At = now
			startAttack(char, M1_STRING[m1N])
		end
	elseif what == "M2" then
		if inAir then
			startAttack(char, 12)
			airN = 0
		else
			m2N = (now - m2At < COMBO_RESET) and (m2N % #M2_STRING + 1) or 1
			m2At = now
			startAttack(char, M2_STRING[m2N])
		end
	end
end)
