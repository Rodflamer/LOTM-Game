-- XGMovesServer (ModuleScript under ServerScriptService.EmberGauntletsServer), 2026-11-21: the X-Gloves v4 moveset.
-- Moves are listed in ReplicatedStorage.EmberGauntlets.XGMoves (key, cooldown, charge range). The client sends
--   "MB:<id>" on key down, "MR:<id>" on key up, "AIM" (Vector3 mouse point) while a beam is up.
-- HOLD-to-charge moves fire on release (or at max charge): k = 0..1 charge -> damage / size / reach scale up.
-- Every move has an AIR version, picked when the user is flying or off the ground.
-- hook(attacker, victim, amount, kind) runs inside the main damage(): i-frames (Sky Step), Sky Guard (block + parry),
-- Breakthrough Absorb, Flame Mantle (halves damage, burns attackers), Gauntlet Overdrive (hits explode).
return function(X)
	local RS = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local DEF = require(RS:WaitForChild("EmberGauntlets"):WaitForChild("XGMoves"))
	local remote, state = X.remote, X.state
	local V = Vector3.new
	local M = {}
	local MOVES = {}

	local function lerp(a, b, k) return a + (b - a) * k end
	local function fx(name, d) remote:FireAllClients("FX", name, d) end
	local function plrOf(char) return Players:GetPlayerFromCharacter(char) end
	local function hrpOf(m) return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end
	local function isAir(char, st)
		if st.flying then return true end
		local h = char:FindFirstChildOfClass("Humanoid")
		return h and h.FloorMaterial == Enum.Material.Air
	end
	local function modeOf(st) return st.ult and "udw" or (st.awake and "dw" or "base") end
	-- movement: a flier is pushed through its flight controller, a walker through the Dash velocity
	local function push(char, st, vel, dur, stopOnContact)
		local plr = plrOf(char); if not plr then return end
		if st.flying then remote:FireClient(plr, "FlyPush", vel, dur)
		else remote:FireClient(plr, "Dash", vel, dur, stopOnContact) end
	end
	local function aimDir(char, st, allowY)
		local hrp = char.HumanoidRootPart
		local d = st.aim and (st.aim - hrp.Position) or X.facing(hrp)
		if not allowY then d = d * V(1, 0, 1) end
		if d.Magnitude < 0.1 then return X.facing(hrp) end
		return d.Unit
	end
	local function handPos(char, side)
		local h = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
		return h and h.Position or char.HumanoidRootPart.Position
	end
	local function groundBelow(pos, depth, char)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
		return workspace:Raycast(pos, V(0, -(depth or 60), 0), rp)
	end
	local function hitLine(char, origin, dir, L, R, fn)
		local seen = {}
		for s = 0, L, math.max(1, R * 0.8) do
			for _, m in ipairs(X.targetsNear(char, origin + dir * s, R)) do
				if not seen[m] then seen[m] = true; fn(m) end
			end
		end
	end
	local function aoe(char, pos, r, fn) for _, m in ipairs(X.targetsNear(char, pos, r)) do fn(m) end end
	local function away(from, m, up)
		local r = hrpOf(m)
		local d = r and (r.Position - from) * V(1, 0, 1) or Vector3.zero
		return (d.Magnitude > 0.1 and d.Unit or Vector3.zero), up
	end
	local function busy(st, t) st.busyUntil = math.max(st.busyUntil or 0, os.clock() + t) end
	local function anim(char, name, dur)
		local n = X.playAnim(char, name)
		if dur then task.delay(dur, function() if char:GetAttribute("XGAnimN") == n then char:SetAttribute("XGAnim", "") end end) end
	end

	-- =====================================================================================================  BASE
	-- Z  X-Burner: the beam FOLLOWS THE MOUSE (like the E lightning beam). Rear palm braces; recoil wind on the ground.
	function MOVES.XBurner(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local dur, L, R = lerp(1.4, 3.4, k), lerp(38, 68, k), lerp(2.2, 4.2, k)
		busy(st, dur + 0.2)
		anim(char, "BeamHold", dur + 0.15)
		if not air then X.slowSelf(char, 0, dur) end
		char:SetAttribute("XGBeam", true)
		fx("Beam", { char = char, dur = dur, L = L, R = R, air = air, kind = "xburner" })
		X.playAt("Blast", hrp, 0.9)
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < dur and char.Parent do
				local dir = aimDir(char, st, true)
				char:SetAttribute("XGAimDir", dir)
				local origin = handPos(char, "R") + dir * 1.2
				-- 2026-11-23 (user): a TWO-WAY blast - the rear palm fires the support flame straight back (shorter, half damage)
				hitLine(char, handPos(char, "L") - dir * 1.2, -dir, L * 0.5, R * 0.8, function(m)
					X.damage(char, m, (1.5 + 1.5 * k) * mult, "flame")
					X.knock(m, -dir * 16 + V(0, 5, 0))
				end)
				hitLine(char, origin, dir, L, R, function(m)
					X.damage(char, m, (3 + 3 * k) * mult, "flame")
					X.knock(m, dir * 16 + V(0, 5, 0))
				end)
				if air then push(char, st, V(0, 3, 0), 0.13) end          -- the two flames balance: a flier holds still
				task.wait(0.12)
			end
			char:SetAttribute("XGBeam", false)
		end)
	end

	-- X  Burning Axle (ground) / Axle Dive (air): jet-dash + point-blank blast
	local function axleLike(char, st, k, air, mult, big)
		local hrp = char.HumanoidRootPart
		local f = X.facing(hrp)
		local dir = air and (f + V(0, -0.9, 0)).Unit or f
		local speed = big and lerp(70, 100, k) or lerp(55, 85, k)
		local R = big and lerp(8, 14, k) or lerp(5, 8, k)
		local dmg = big and lerp(30, 58, k) or lerp(22, 38, k)
		local kb = big and lerp(90, 140, k) or lerp(70, 110, k)
		local dash = air and 0.55 or 0.38
		busy(st, 1.05)
		anim(char, "Axle")
		fx("AxleDash", { char = char, dur = dash + 0.1, big = big, dir = dir })
		task.delay(0.1, function()
			if not char.Parent then return end
			push(char, st, dir * speed, dash, true)
			X.playAt("Jet", hrp, 1.2)
			local t0 = os.clock()
			while os.clock() - t0 < dash + 0.45 and char.Parent do
				if #X.targetsNear(char, hrp.Position + dir * 2.5, R * 0.55) > 0 then break end
				if air and groundBelow(hrp.Position, 3.5, char) then break end
				task.wait(0.03)
			end
			local plr = plrOf(char); if plr then remote:FireClient(plr, "StopDash") end
			if not char.Parent then return end
			local pos = hrp.Position + dir * 3
			local hits = X.targetsNear(char, pos, R)
			for _, m in ipairs(hits) do
				X.damage(char, m, dmg * mult, "flame")
				X.knock(m, f * kb + V(0, air and 20 or 38, 0))
				if big then X.stun(m, 0.7) end
			end
			fx(big and "BigBang" or "AxleBlast", { char = char, pos = pos, dir = f, hit = #hits > 0, r = R, air = air })
			X.playAt("Blast", hrp, big and 0.8 or 1.15)
		end)
	end
	function MOVES.Axle(char, st, k, air, mult) axleLike(char, st, k, air, mult, false) end

	-- C  Sky Step: a palm-thruster dodge in the held direction (i-frames)
	function MOVES.SkyStep(char, st, k, air, mult, arg)
		local hrp = char.HumanoidRootPart
		local d = typeof(arg) == "Vector3" and arg or X.facing(hrp)
		if not air then d = d * V(1, 0, 1) end
		if d.Magnitude < 0.1 then d = X.facing(hrp) end
		d = d.Unit
		busy(st, 0.32)
		st.iUntil = os.clock() + 0.25
		anim(char, "StepDash")
		push(char, st, d * 90, 0.17, false)
		fx("SkyStep", { char = char, dir = d })
		X.playAt("Jet", hrp, 1.6)
	end

	-- V  Zero Point Seal (cold-flame cone freezes) / Frost Drop (air: freezes everything below)
	function MOVES.Zero(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		busy(st, 0.9)
		anim(char, "ZeroPush")
		X.playAt("Freeze", hrp, 1.2)
		local freeze = lerp(2, 3.5, k)
		if air then
			local hit = groundBelow(hrp.Position, 40, char)
			local pos = hit and hit.Position or hrp.Position - V(0, 12, 0)
			local R = lerp(9, 15, k)
			fx("FrostDrop", { char = char, pos = pos, r = R })
			aoe(char, pos, R, function(m)
				X.damage(char, m, lerp(8, 14, k) * mult, "ice"); X.stun(m, freeze, true); X.knock(m, V(0, -60, 0))
			end)
			return
		end
		local dir = X.facing(hrp)
		local range, cone = lerp(16, 26, k), math.cos(math.rad(lerp(32, 48, k)))
		local hits = {}
		aoe(char, hrp.Position + dir * range * 0.5, range * 0.7, function(m)
			local r = hrpOf(m)
			if r then
				local to = r.Position - hrp.Position
				if to.Magnitude <= range and to.Unit:Dot(dir) > cone then table.insert(hits, m) end
			end
		end)
		fx("ZeroFire", { char = char, dir = dir, target = hits[1], dur = freeze, range = range, k = k })
		for _, m in ipairs(hits) do X.damage(char, m, lerp(8, 14, k) * mult, "ice"); X.stun(m, freeze, true) end
	end

	-- Q  Sky Guard (hold): blocks 80%; pressed just before a hit = PARRY (attacker stunned)
	function MOVES.SkyGuard(char, st)
		st.guardT = os.clock()
		anim(char, "Guard")
		X.slowSelf(char, 6, 3)
		fx("GuardOn", { char = char })
		local t = st.guardT
		task.delay(3, function() if st.guardT == t then M.endGuard(char, st) end end)
	end
	function M.endGuard(char, st)
		if not st.guardT then return end
		st.guardT = nil
		char:SetAttribute("XGAnim", "")
		X.slowSelf(char, 16, 0.01)
		fx("GuardOff", { char = char })
	end

	-- E  Harmony Pulse: a calm ring pushes everyone back and slows them / air: a ring slams floating enemies down
	function MOVES.Pulse(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local R = lerp(10, 22, k)
		busy(st, 0.7)
		anim(char, "PulsePush")
		X.playAt("Blast", hrp, 1.5)
		fx("Pulse", { char = char, pos = hrp.Position, r = R, air = air })
		aoe(char, hrp.Position, R, function(m)
			local d = away(hrp.Position, m)
			X.damage(char, m, lerp(6, 14, k) * mult, "flame")
			if air then X.knock(m, d * 20 + V(0, -lerp(55, 85, k), 0))
			else X.knock(m, d * lerp(40, 80, k) + V(0, 18, 0)); X.stun(m, lerp(0.5, 1, k)) end
		end)
	end

	-- R  Cross Cannon: one compressed shot / air: three quick shots
	local function shot(char, from, dir, speed, range, size, dmg, pierce, mult, xs)
		local id = tostring(math.random(1, 1e9))
		fx("Shot", { char = char, from = from, dir = dir, speed = speed, range = range, size = size, id = id, x = xs })
		task.spawn(function()
			local pos, travelled, seen = from, 0, {}
			while travelled < range do
				local dt = RunService.Heartbeat:Wait()
				local step = speed * dt
				local hitAny = false
				for _, m in ipairs(X.targetsNear(char, pos + dir * step * 0.5, size + step * 0.5)) do
					if not seen[m] then
						seen[m] = true; hitAny = true
						X.damage(char, m, dmg * mult, "flame"); X.knock(m, dir * 30 + V(0, 12, 0))
					end
				end
				local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
				local wall = workspace:Raycast(pos, dir * step, rp)
				if wall and not X.targetsNear(char, wall.Position, 0.5)[1] then pos = wall.Position; break end
				pos += dir * step; travelled += step
				if hitAny and not pierce then break end
			end
			fx("ShotHit", { pos = pos, size = size, id = id, x = xs, dir = dir })
		end)
	end
	function MOVES.Cannon(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		busy(st, air and 0.6 or 0.55)
		anim(char, "PalmShot")
		local n = air and 3 or 1
		for i = 1, n do
			task.delay((i - 1) * 0.12, function()
				if not char.Parent then return end
				local dir = aimDir(char, st, true)
				local from = handPos(char, "R") + dir * 1.5
				shot(char, from, dir, 170, 95, lerp(air and 0.8 or 1.1, air and 1.4 or 2.4, k), air and lerp(6, 12, k) or lerp(10, 26, k), k > 0.6, mult)
				X.playAt("Jet", hrp, 1.9)
			end)
		end
	end

	-- T  Thruster Rise (launcher: uppercut that carries you up after the target) / air: Spiral Drill (dive kick)
	function MOVES.Rise(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local f = X.facing(hrp)
		if air then
			local dir = (f * 0.6 + V(0, -1, 0)).Unit
			busy(st, 0.9)
			anim(char, "StepDash")
			fx("Drill", { char = char, dur = 0.6 })
			push(char, st, dir * 95, 0.6, true)
			task.spawn(function()
				local t0 = os.clock()
				while os.clock() - t0 < 0.9 and char.Parent do
					if #X.targetsNear(char, hrp.Position + dir * 2, 3) > 0 or groundBelow(hrp.Position, 3.5, char) then break end
					task.wait(0.03)
				end
				local plr = plrOf(char); if plr then remote:FireClient(plr, "StopDash") end
				local pos = hrp.Position + dir * 2
				fx("DrillHit", { char = char, pos = pos, r = 7 })
				aoe(char, pos, 7, function(m)
					X.damage(char, m, lerp(14, 24, k) * mult, "flame"); X.knock(m, f * 30 + V(0, -40, 0)); X.stun(m, 0.6)
				end)
			end)
			return
		end
		busy(st, 0.85)
		anim(char, "Rise")
		fx("Rise", { char = char, k = k })
		task.delay(0.16, function()
			if not char.Parent then return end
			local cf = hrp.CFrame * CFrame.new(0, 1, -3.2)
			local up = lerp(60, 85, k)
			for _, m in ipairs(X.targetsInBox(char, cf, V(5, 7, 6))) do
				X.damage(char, m, lerp(8, 16, k) * mult, "flame"); X.knock(m, f * 6 + V(0, up, 0)); X.stun(m, 1)
			end
			push(char, st, V(0, up * 0.85, 0) + f * 6, 0.24, false)            -- you follow it up (air-combo starter)
			X.playAt("Jet", hrp, 1.1)
		end)
	end

	-- G  Pressure Stomp (both palms jet into the ground: a wind-pressure shockwave) / air: Meteor Fall
	local function slamImpact(char, st, k, mult, pos, big)
		local R = big and lerp(12, 22, k) or lerp(10, 18, k)
		fx(big and "Eruption" or "MeteorHit", { char = char, pos = pos, r = R, k = k })
		aoe(char, pos, R, function(m)
			local d = away(pos, m)
			X.damage(char, m, (big and lerp(20, 40, k) or lerp(16, 30, k)) * mult, "flame")
			X.knock(m, d * 35 + V(0, big and lerp(55, 80, k) or 50, 0)); X.stun(m, 0.8)
		end)
		X.playAt("Blast", char.HumanoidRootPart, big and 0.7 or 0.9)
	end
	local function diveDown(char, st, k, mult, big)
		local hrp = char.HumanoidRootPart
		if st.flying then X.stopFlight(char, st) end
		busy(st, 1.6)
		anim(char, "StompDown")
		fx("Meteor", { char = char, big = big })
		push(char, st, V(0, -140, 0), 1.3, false)
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 1.5 and char.Parent do
				local g = groundBelow(hrp.Position, 4.5, char)
				if g then
					local plr = plrOf(char); if plr then remote:FireClient(plr, "StopDash") end
					slamImpact(char, st, k, mult, g.Position, big)
					return
				end
				task.wait(0.03)
			end
		end)
	end
	function MOVES.Stomp(char, st, k, air, mult)
		if air then diveDown(char, st, k, mult, false); return end
		local hrp = char.HumanoidRootPart
		busy(st, 0.9)
		anim(char, "StompDown")
		task.delay(0.12, function()
			if not char.Parent then return end
			local g = groundBelow(hrp.Position, 8, char)
			local pos = g and g.Position or hrp.Position - V(0, 3, 0)
			local R = lerp(9, 18, k)
			fx("Stomp", { char = char, pos = pos, r = R, k = k })
			aoe(char, pos, R, function(m)
				local d = away(pos, m)
				X.damage(char, m, lerp(9, 18, k) * mult, "flame"); X.knock(m, d * 20 + V(0, lerp(45, 70, k), 0)); X.stun(m, 0.5)
			end)
			X.playAt("Blast", hrp, 1.3)
		end)
	end

	-- H  Breakthrough Absorb: a counter stance - absorbs the next hit and stores it (next move x1.5)
	function MOVES.Absorb(char, st)
		busy(st, 0.9)
		st.absorbUntil = os.clock() + 0.9
		anim(char, "Absorb")
		fx("AbsorbOn", { char = char, dur = 0.9 })
	end

	-- =====================================================================================================  DYING WILL
	-- Z  Twin Burner: both palms fire, the beams cross into a giant X-shaped explosion
	function MOVES.TwinBurner(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local dir = aimDir(char, st, true)
		if not air then dir = (dir * V(1, 0, 1)).Magnitude > 0.1 and (dir * V(1, 0, 1)).Unit or X.facing(hrp) end
		local L, R = lerp(45, 85, k), lerp(3, 6.5, k)
		local origin = (handPos(char, "R") + handPos(char, "L")) / 2 + dir * 1.5
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
		local wall = workspace:Raycast(origin, dir * L, rp)
		local endPos = wall and wall.Position or origin + dir * L
		L = (endPos - origin).Magnitude
		busy(st, 1.4)
		anim(char, "BeamBoth", 1.3)
		if not air then X.slowSelf(char, 0, 1.1) end
		fx("TwinBurner", { char = char, origin = origin, dir = dir, L = L, R = R, k = k, air = air, endPos = endPos })
		X.playAt("Blast", hrp, 0.75)
		task.delay(0.12, function()
			if not char.Parent then return end
			hitLine(char, origin, dir, L, R, function(m)
				X.damage(char, m, lerp(25, 55, k) * mult, "flame"); X.knock(m, dir * 60 + V(0, 30, 0))
			end)
			local ER = lerp(8, 16, k)
			aoe(char, endPos, ER, function(m)
				local d = away(endPos, m)
				X.damage(char, m, lerp(15, 30, k) * mult, "flame"); X.knock(m, d * 60 + V(0, 50, 0))
			end)
			if air then push(char, st, -dir * 40, 0.25) end
		end)
	end
	-- X  Big Bang Axle / Comet Axle
	function MOVES.BigBang(char, st, k, air, mult) axleLike(char, st, k, air, mult, true) end
	-- C  Hyper Stream: a spinning flame vortex pulls enemies in, lifts them and blows them out
	function MOVES.HyperStream(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local R = lerp(7, 13, k) * (st.streamK or 1)
		local tgt = (not air) and X.lockTarget(char, 22 + 10 * k) or nil
		local centre = air and hrp.Position or (tgt and tgt.Position or hrp.Position + X.facing(hrp) * (R + 1))
		if not air then centre = V(centre.X, hrp.Position.Y, centre.Z) end
		local dur = 1.15
		busy(st, 1.6)
		anim(char, "Cyclone")
		fx("CycloneStart", { char = char, centre = centre, radius = R, dur = dur, air = air })
		local plr = plrOf(char)
		if plr and not air then remote:FireClient(plr, "Orbit", centre, R, dur, 3) end          -- canon: round and round from the bottom to the top
		X.playAt("Jet", hrp, 1.1)
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < dur and char.Parent do
				local c = air and hrp.Position or centre
				aoe(char, c, R + 3, function(m)
					X.damage(char, m, lerp(4, 7, k) * mult, "flame"); X.stun(m, 0.35)
					local r = hrpOf(m)
					local inward = r and (c - r.Position) * V(1, 0, 1) or Vector3.zero
					X.knock(m, (inward.Magnitude > 0.5 and inward.Unit * 16 or Vector3.zero) + V(0, 12, 0))
				end)
				task.wait(0.19)
			end
			if not char.Parent then return end
			local c = air and hrp.Position or centre
			fx("CycloneEnd", { char = char, centre = c, radius = R })
			X.playAt("Blast", hrp, 1.05)
			aoe(char, c, R + 3, function(m)
				X.damage(char, m, lerp(14, 28, k) * mult, "flame"); X.knock(m, V(0, lerp(58, 80, k), 0)); X.stun(m, 0.8)
			end)
		end)
	end
	-- V  Nova Fist: the fist swells into a sun, jet-dash detonation (air: diving Nova)
	function MOVES.Nova(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local tgt = X.lockTarget(char, 30, math.cos(math.rad(60)))
		local plr = plrOf(char)
		if tgt and plr then remote:FireClient(plr, "Face", tgt.Position) end
		busy(st, 1.4)
		anim(char, "NovaFist")
		fx("NovaCharge", { char = char, dur = 0.2 })
		task.delay(0.2, function()
			if not char.Parent then return end
			local f = X.facing(hrp)
			local dir = air and (f + V(0, -0.8, 0)).Unit or f
			if tgt and tgt.Parent then
				local to = tgt.Position - hrp.Position
				if not air then to = to * V(1, 0, 1) end
				if to.Magnitude > 0.5 then dir = to.Unit end
			end
			push(char, st, dir * lerp(70, 95, k), 0.38, true)
			fx("NovaDash", { char = char, dur = 0.38 })
			local t0 = os.clock()
			while os.clock() - t0 < 0.8 and char.Parent do
				if #X.targetsNear(char, hrp.Position + dir * 2.5, 3.2) > 0 or (air and groundBelow(hrp.Position, 3.5, char)) then break end
				task.wait(0.03)
			end
			if plr then remote:FireClient(plr, "StopDash") end
			if not char.Parent then return end
			local pos = hrp.Position + dir * 3
			local R = lerp(9, 15, k)
			local hits = X.targetsNear(char, pos, R)
			for _, m in ipairs(hits) do X.damage(char, m, lerp(42, 70, k) * mult, "flame"); X.knock(m, f * lerp(110, 150, k) + V(0, 40, 0)) end
			fx("NovaBlast", { char = char, pos = pos, dir = f, radius = R, hit = #hits > 0 })
			X.playAt("Blast", hrp, 0.75); X.playAt("Blast", hrp, 1.1)
		end)
	end
	-- Q  Flame Mantle: 4 s of halved damage, attackers get burned
	function MOVES.Mantle(char, st)
		st.mantleUntil = os.clock() + 4
		busy(st, 0.5)
		anim(char, "MantleSwing")
		fx("MantleOn", { char = char, dur = 4 })
		X.playAt("Ignite", char.HumanoidRootPart, 0.9)
	end
	-- E  Gauntlet Overdrive: the next 4 hits explode
	function MOVES.Overdrive(char, st)
		st.overdrive = 4; st.noCharge = 1          -- canon (Mitena): all the flames into a single attack without charging
		busy(st, 0.5)
		anim(char, "FormShift")
		fx("OverdriveOn", { char = char })
		X.playAt("Charge", char.HumanoidRootPart, 1.4)
	end
	-- R  Sky Volley (shots scale with charge) / air: Rain Volley (from above onto the target)
	function MOVES.Volley(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local plr = plrOf(char)
		local tgt = X.lockTarget(char, 70, air and nil or math.cos(math.rad(45)))
		if tgt and plr and not air then remote:FireClient(plr, "Face", tgt.Position) end
		local n = math.floor(lerp(4, 8, k) + 0.5)
		busy(st, 0.16 * n + 0.4)
		anim(char, "Volley")
		if not air then X.slowSelf(char, 6, 0.16 * n + 0.3) end
		for i = 1, n do
			task.delay(0.12 + (i - 1) * 0.16, function()
				if not char.Parent then return end
				local side = (i % 2 == 1) and "R" or "L"
				local from = handPos(char, side) + X.facing(hrp) * 0.8
				local to = (tgt and tgt.Parent) and tgt.Position or (from + aimDir(char, st, true) * 70)
				if air and tgt and tgt.Parent then to = tgt.Position + V((math.random() - 0.5) * 3, 0, (math.random() - 0.5) * 3) end
				local travel = (to - from).Magnitude / 140
				fx("Bolt", { char = char, side = side, to = to, travel = travel })
				X.playAt("Jet", hrp, 1.9)
				task.delay(travel, function()
					for _, m in ipairs(X.targetsNear(char, to, 3)) do X.damage(char, m, lerp(5, 7, k) * mult, "flame"); X.knock(m, (to - from).Unit * 10 + V(0, 4, 0)) end
				end)
			end)
		end
	end
	-- T  Rising Sun: jet uppercut, then a PILLAR of flame (with rings) erupts under the target / air: Sunfall
	function MOVES.RisingSun(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local f = X.facing(hrp)
		local R, H = lerp(4, 7, k), lerp(25, 45, k)
		if air then
			local g = groundBelow(hrp.Position, 80, char)
			local base = g and g.Position or hrp.Position - V(0, 30, 0)
			busy(st, 1.1)
			anim(char, "PushBoth")
			fx("SunPillar", { char = char, pos = base, r = R, h = (hrp.Position - base).Magnitude, down = true })
			task.delay(0.15, function()
				for _, m in ipairs(X.targetsInBox(char, CFrame.new((hrp.Position + base) / 2), V(R * 2, (hrp.Position - base).Magnitude + 4, R * 2))) do
					X.damage(char, m, lerp(20, 40, k) * mult, "flame"); X.knock(m, V(0, -70, 0)); X.stun(m, 0.9)
				end
			end)
			return
		end
		busy(st, 1.3)
		anim(char, "Rise")
		local tgt = X.lockTarget(char, 14, math.cos(math.rad(60)))
		local spot = tgt and tgt.Position or hrp.Position + f * 5
		local g = groundBelow(spot + V(0, 5, 0), 20, char)
		local base = g and g.Position or spot - V(0, 3, 0)
		fx("Rise", { char = char, k = k })
		task.delay(0.16, function()
			for _, m in ipairs(X.targetsInBox(char, hrp.CFrame * CFrame.new(0, 1, -3.2), V(5, 7, 6))) do
				X.damage(char, m, lerp(8, 14, k) * mult, "flame"); X.knock(m, V(0, 40, 0)); X.stun(m, 1.2)
			end
		end)
		task.delay(0.4, function()
			if not char.Parent then return end
			fx("SunPillar", { char = char, pos = base, r = R, h = H })
			X.playAt("Blast", hrp, 0.7)
			for _, m in ipairs(X.targetsInBox(char, CFrame.new(base + V(0, H / 2, 0)), V(R * 2, H, R * 2))) do
				X.damage(char, m, lerp(20, 40, k) * mult, "flame"); X.knock(m, V(0, lerp(70, 100, k), 0)); X.stun(m, 1)
			end
		end)
	end
	-- G  Eruption: leap + slam -> lava cracks and a ring of flame spikes / air: dive into it
	function MOVES.Eruption(char, st, k, air, mult)
		if air then diveDown(char, st, k, mult, true); return end
		local hrp = char.HumanoidRootPart
		busy(st, 1.3)
		anim(char, "StompDown")
		push(char, st, V(0, 45, 0) + X.facing(hrp) * 8, 0.22, false)
		task.delay(0.3, function() if char.Parent then push(char, st, V(0, -110, 0), 0.4, false) end end)
		task.spawn(function()
			task.wait(0.4)
			local t0 = os.clock()
			while os.clock() - t0 < 1 and char.Parent do
				local g = groundBelow(hrp.Position, 4.5, char)
				if g then slamImpact(char, st, k, mult, g.Position, true); return end
				task.wait(0.03)
			end
		end)
	end
	-- H  Condensed Burner: a thin hyper-compressed beam, instant, pierces a long line
	function MOVES.Condensed(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local dir = aimDir(char, st, true)
		local from = handPos(char, "R") + dir * 1.2
		local L = lerp(90, 140, k)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
		local wall = workspace:Raycast(from, dir * L, rp)
		local to = wall and wall.Position or from + dir * L
		busy(st, 0.7)
		anim(char, "PalmShot")
		fx("Condensed", { char = char, from = from, to = to, k = k })
		X.playAt("Blast", hrp, 1.6)
		hitLine(char, from, dir, (to - from).Magnitude, 1.6, function(m)
			X.damage(char, m, lerp(20, 50, k) * mult, "flame"); X.knock(m, dir * 45 + V(0, 10, 0))
		end)
		if air then push(char, st, -dir * 30, 0.2) end
	end
	-- Y  Oath Flame: 6 s power-up (+30% damage / size), flames burn brighter
	function MOVES.Oath(char, st)
		st.oathUntil = os.clock() + 6
		char:SetAttribute("XGOath", workspace:GetServerTimeNow() + 6)
		busy(st, 1)
		anim(char, "OathPose")
		fx("OathOn", { char = char, dur = 6 })
		X.playAt("Ignite", char.HumanoidRootPart, 0.7)
	end

	-- =====================================================================================================  2026-11-24: canon kit
	-- Flame-Enhanced Punch
	function MOVES.FPunch(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local tgt = X.lockTarget(char, 16, math.cos(math.rad(60)))
		local plr = plrOf(char)
		if tgt and plr then remote:FireClient(plr, "Face", tgt.Position) end
		busy(st, 0.85)
		anim(char, "FlamePunch")
		fx("FPunch", { char = char, k = k, air = air })
		task.delay(0.3, function()
			if not char.Parent then return end
			local f = X.facing(hrp)
			push(char, st, f * lerp(42, 60, k), 0.14, true)
			task.wait(0.05)
			for _, m in ipairs(X.targetsInBox(char, hrp.CFrame * CFrame.new(0, 0, -5.5 - 1.5 * k), V(8, 8, 11 + 3 * k))) do
				X.damage(char, m, lerp(16, 34, k) * mult, "flame"); X.knock(m, f * lerp(55, 90, k) + V(0, 20, 0))
			end
			X.playAt("Blast", hrp, 1.25)
		end)
	end
	-- X-Stream (the Hyper X-Stream is the same technique, wider and faster)
	function MOVES.XStream(char, st, k, air, mult) st.streamK = 0.75; MOVES.HyperStream(char, st, k, air, mult * 0.75); st.streamK = nil end
	function MOVES.UStream(char, st, k, air, mult) st.streamK = 1.35; MOVES.HyperStream(char, st, k, air, mult * 1.35); st.streamK = nil end
	-- X-Cannon: two powerful X-shaped blasts, the other hand on the arm
	function MOVES.XCannon(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		busy(st, 0.85)
		anim(char, "CannonGrip")
		for i = 1, 2 do
			task.delay(0.06 + (i - 1) * 0.26, function()
				if not char.Parent then return end
				local dir = aimDir(char, st, true)
				shot(char, handPos(char, "R") + dir * 1.8, dir, 190, 120, lerp(1.6, 3, k), lerp(18, 36, k), true, mult, true)
				X.playAt("Blast", hrp, 1.5)
			end)
		end
	end
	function MOVES.ZeroDW(char, st, k, air, mult) MOVES.Zero(char, st, k * 1.3 + 0.2, air, mult) end
	function MOVES.AbsorbDW(char, st) MOVES.Absorb(char, st) end
	-- ULTIMATE: Tsuna's Hyper Dying Will kit with the whole body in flames
	function MOVES.UBurner(char, st, k, air, mult) MOVES.XBurner(char, st, k * 1.35 + 0.25, air, mult * 1.3) end
	function MOVES.UTwin(char, st, k, air, mult) MOVES.TwinBurner(char, st, k * 1.3 + 0.25, air, mult * 1.25) end
	function MOVES.UAxle(char, st, k, air, mult) MOVES.BigBang(char, st, k * 1.3 + 0.2, air, mult * 1.3) end
	function MOVES.UPunch(char, st, k, air, mult) MOVES.FPunch(char, st, k * 1.4 + 0.3, air, mult * 1.4) end
	function MOVES.UZero(char, st, k, air, mult) MOVES.Zero(char, st, k * 1.5 + 0.4, air, mult) end
	function MOVES.URevised(char, st) MOVES.Absorb(char, st); st.absorbUntil = os.clock() + 1.6 end
	function MOVES.UCondensed(char, st, k, air, mult) MOVES.Condensed(char, st, k * 1.3 + 0.2, air, mult * 1.3) end
	-- Hyper Intuition: 2.5 s in which nothing can touch you
	function MOVES.Intuition(char, st)
		busy(st, 0.35)
		st.iUntil = os.clock() + 2.5
		fx("Intuit", { char = char, dur = 2.5 })
		X.playAt("Charge", char.HumanoidRootPart, 1.6)
	end
	-- Flame Flight Rush: round the target at full flight speed, striking all the way, then one full blow
	function MOVES.Rush(char, st, k, air, mult)
		local hrp = char.HumanoidRootPart
		local tgt = X.lockTarget(char, 45, math.cos(math.rad(70)))
		local plr = plrOf(char)
		local dur = 1.0
		busy(st, dur + 0.5); st.iUntil = os.clock() + dur
		if not (tgt and plr) then          -- nobody there: one burst of flight straight ahead
			anim(char, "StepDash")
			fx("SkyStep", { char = char, dir = X.facing(hrp) })
			push(char, st, X.facing(hrp) * 130, 0.28, true)
			return
		end
		local c = tgt.Position
		anim(char, "Cyclone", dur)
		fx("Rush", { char = char, centre = c, dur = dur })
		remote:FireClient(plr, "Orbit", c, 5, dur, 4)
		local m = tgt:FindFirstAncestorOfClass("Model")
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < dur and char.Parent do
				if m then X.damage(char, m, 5 * mult, "flame"); X.stun(m, 0.3) end
				task.wait(0.12)
			end
			if not (char.Parent and m) then return end
			X.damage(char, m, lerp(26, 42, k) * mult, "flame")
			local d = away(hrp.Position, m)
			X.knock(m, d * 110 + V(0, 45, 0)); X.stun(m, 0.6)
			X.playAt("Blast", hrp, 0.8)
		end)
	end

	-- =====================================================================================================  hooks + input
	function M.hook(attacker, victim, amount, kind)
		local now = os.clock()
		local vs = state[victim]
		if vs then
			if vs.iUntil and now < vs.iUntil then return nil end
			if vs.absorbUntil and now < vs.absorbUntil then
				vs.absorbUntil = nil; vs.stored = true
				fx("Absorbed", { char = victim })
				return nil
			end
			if vs.guardT then
				if now - vs.guardT < 0.25 then
					if attacker and attacker.Parent then X.stun(attacker, 1.2) end
					fx("Parry", { char = victim })
					return nil
				end
				amount = amount * 0.2
				fx("Blocked", { char = victim, from = attacker and attacker:FindFirstChild("HumanoidRootPart") and attacker.HumanoidRootPart.Position or nil })
			end
			if vs.mantleUntil and now < vs.mantleUntil then
				amount = amount * 0.12          -- canon: the Mantello nullifies (Harmony)
				if attacker and attacker.Parent and kind ~= "mantle" then task.defer(function() X.damage(victim, attacker, 4, "mantle") end) end
			end
		end
		local as = attacker and state[attacker]
		if as and as.overdrive and as.overdrive > 0 and kind ~= "overdrive" and kind ~= "mantle" then
			as.overdrive -= 1
			local r = hrpOf(victim)
			if r then
				fx("OverdriveBoom", { pos = r.Position })
				task.defer(function()
					for _, m in ipairs(X.targetsNear(attacker, r.Position, 6)) do X.damage(attacker, m, 6, "overdrive"); X.knock(m, V(0, 25, 0)) end
				end)
			end
		end
		return amount
	end

	local function canAct(char, st)
		local h = char:FindFirstChildOfClass("Humanoid")
		return h and h.Health > 0 and char:FindFirstChild("HumanoidRootPart") and not char:GetAttribute("XGFrozen")
	end
	local function fire(char, st, d, k, arg)
		st.charging = nil
		local now = os.clock()
		st.busyUntil = now                     -- the charge's hold on busy ends here; the move sets its own
		st.last[d.id] = now
		char:SetAttribute("XGMV_" .. d.id, workspace:GetServerTimeNow() + d.cd)     -- the move panel's cooldown bar
		local mult = 1
		if st.stored then mult *= 1.5; st.stored = false; fx("StoredRelease", { char = char }) end
		if st.oathUntil and now < st.oathUntil then mult *= 1.3 end
		local air = isAir(char, st)
		fx("MoveFired", { char = char, id = d.id, air = air, k = k })
		local ok, err = pcall(MOVES[d.id], char, st, k, air, mult, arg)
		if not ok then warn("[XGMoves] " .. d.id .. ": " .. tostring(err)) end
	end

	function M.input(char, st, action, arg)
		if action == "AIM" then
			if typeof(arg) == "Vector3" then st.aim = arg end
			return
		end
		local id = action:sub(4)
		local d = DEF.BY_ID[id]
		if not (d and MOVES[id]) or d.state ~= modeOf(st) then return end
		local now = os.clock()
		if action:sub(1, 3) == "MR:" then
			if d.hold then if id == "SkyGuard" then M.endGuard(char, st) end; return end
			local c = st.charging
			if c and c.id == id then
				local held = now - c.t0
				local min, max = d.charge[1], d.charge[2]
				local k = math.clamp((held - min) / (max - min), 0, 1)
				if held < min then
					task.delay(min - held, function() if st.charging == c then fire(char, st, d, 0, c.arg) end end)
				else fire(char, st, d, k, c.arg) end
			end
			return
		end
		-- MB: key down
		if not canAct(char, st) then return end
		if now < (st.busyUntil or 0) or st.charging then return end
		if now - (st.last[id] or -1e9) < d.cd then return end
		if d.charge and st.noCharge and st.noCharge > 0 then st.noCharge = 0; fire(char, st, d, 1, arg); return end
		if d.charge then
			local c = { id = id, t0 = now, arg = arg }
			st.charging = c
			st.busyUntil = now + d.charge[2] + 0.3
			if not isAir(char, st) then X.slowSelf(char, 5, d.charge[2]) end
			X.playAnim(char, d.anim or "ChargeFwd")
			fx("ChargeStart", { char = char, id = id, max = d.charge[2], state = d.state })
			X.playAt("Charge", char.HumanoidRootPart, 1 + d.order * 0.03)
			task.delay(d.charge[2], function() if st.charging == c and char.Parent then fire(char, st, d, 1, c.arg) end end)
		else
			fire(char, st, d, 0, arg)
		end
	end

	return M
end
