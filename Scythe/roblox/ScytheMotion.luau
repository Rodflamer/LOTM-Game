-- ReplicatedStorage.ScytheMotion: the Crimson Reaper Scythe's attack choreography, shared by the server (hit timing),
-- every client (ScytheClient draws it) and the edit-mode previewer. Pure math, no instances.
--
-- RULES (learned the hard way - see Obsidian "Weapons/Scythe animation lessons"):
--   * The LEFT hand holds the shaft at GripLocal in the carry AND in every attack, and never slides along it. (A grip
--     that slid to the butt for attacks made the whole scythe telescope ~5.6 studs out on each swing - "goofy".)
--     The right hand joins RIGHT_GRIP_ALONG studs further up the shaft.
--   * Swings are centred on the BODY: the shaft is held ACROSS the front (tangent to the swing), the hands stay in
--     front of the chest, and the scythe orbits the torso like a staff spin with the blade's point leading. Nothing
--     points into the body, and the blade stays ~7-8.5 studs out.
--   * Every strike = a HELD anticipation pose (coil) -> a fast snap through ONE clean circular arc (the slash
--     crescents are fitted to that arc) -> a HELD follow-through -> recovery. Parameters are interpolated as numbers
--     (angles, heights), never by lerping two far-apart CFrames (that cuts through things).
--
-- Families:
--   H (reaps, spins, diagonals): th   swing angle around the body, degrees, + = counter-clockwise seen from above
--                                     (towards the wielder's left); 0 = hands straight in front
--                                tilt sweep-plane tilt about the body's X (deg, - = the front of the circle dips)
--                                bank sweep-plane bank about the forward axis (deg, + = the RIGHT side rises:
--                                     a diagonal that climbs to the right)
--                                h, R grip height / distance in front of the chest (UpperTorso space)
--                                roll blade roll about the shaft (deg, 0 = blade straight out from the body)
--   V (chops, rising cuts, hooks): x, y, z hand position (UpperTorso space), yaw (deg) of the shaft,
--                                phi  blade roll about the (horizontal) shaft, deg: 0 = blade forward, + = up and over
--   T (one-handed twirls):       x, y, z the right hand = the point the scythe spins round (UpperTorso space),
--                                yaw, pitch orient the spin plane (pitch -90 = a flat, helicopter plane; yaw 90 with
--                                pitch 0 = an upright plane beside the body), spin = the turn (deg). The 15-stud scythe
--                                sweeps a ~17 stud circle, so on the ground a twirl only fits OVER the head; an upright
--                                windmill only fits in the air.
-- Keys: {t, params, extras (added body offsets), ease}. extras are joint offsets (crouch, lean, step).
--
-- Attack indices: 1-5 the M1 string (Reap, Return, Crown twirl, Rising Crescent, Execution), 6-8 the M2 string,
-- 9 the launcher (M1+M2), 10 air slash + 11 air windmill (M1 in the air), 12 the air slam (M2 in the air).
-- oneHand = a twirl: the right hand holds the spin point, the left lets go.
-- Hit fields (server): box/offset or sphere, damage, knock (horizontal, - = pull toward the attacker), up,
--   launch (throw the target straight up), air (keep the target floating), slam (drive it down), stun (seconds),
--   impact (ground burst), heavy (bigger impact VFX + longer hitstop).
-- Owner-side movement (the wielder's own client): lunge {t, dur, speed} forward, rise {t, dur, speed} vertical
--   (negative = drop), hover = hold altitude during an air attack.
local M = {}
local rad = math.rad

local function orient(shaftUp, bladeDir)
	local y = shaftUp.Unit
	local b = (bladeDir - y * bladeDir:Dot(y)).Unit
	local x = -b
	return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
end
M.orient = orient

M.NAMES = { "Root", "Waist", "Neck", "RightShoulder", "RightElbow", "LeftShoulder", "LeftElbow", "RightHip", "LeftHip", "RightKnee", "LeftKnee" }
M.ABS = { RightShoulder = true, RightElbow = true, LeftShoulder = true, LeftElbow = true }   -- arms replace the animation
local FIELDS = { "pitch", "roll", "yaw", "down", "fwd" }

function M.poseRot(p)
	return CFrame.new(0, -(p.down or 0), -(p.fwd or 0)) * CFrame.Angles(0, rad(p.yaw or 0), 0) * CFrame.Angles(rad(p.pitch or 0), 0, rad(p.roll or 0))
end

function M.lerpPose(a, b, s)
	local out = {}
	for _, n in ipairs(M.NAMES) do
		local pa, pb = a[n], b[n]
		if pa or pb then
			pa, pb = pa or {}, pb or {}
			local o = {}
			for _, f in ipairs(FIELDS) do o[f] = (pa[f] or 0) + ((pb[f] or 0) - (pa[f] or 0)) * s end
			out[n] = o
		end
	end
	return out
end

local function addPose(a, b)
	local out = {}
	for _, n in ipairs(M.NAMES) do
		local pa, pb = a[n], b[n]
		if pa or pb then
			pa, pb = pa or {}, pb or {}
			local o = {}
			for _, f in ipairs(FIELDS) do o[f] = (pa[f] or 0) + (pb[f] or 0) end
			out[n] = o
		end
	end
	return out
end

local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local EASE = {
	out = function(x) x = math.clamp(x, 0, 1); return 1 - (1 - x) ^ 3 end,       -- strikes: snap, then settle
	snap = function(x) x = math.clamp(x, 0, 1); return 1 - (1 - x) ^ 4 end,      -- even sharper
	["in"] = function(x) x = math.clamp(x, 0, 1); return x ^ 3 end,
	smooth = smooth,
	hold = function(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end,  -- a held pose: tiny drift between two close keys
}

-- ------------------------------------------------------------------ grips
M.RIGHT_GRIP_ALONG = 1.6                     -- studs from the left hand (GripLocal) toward the scythe's head
local CENTRE = CFrame.new(0, -0.8, 0)        -- the swing point sits midway between the hands (gl is 0.8 stud below it)

-- ------------------------------------------------------------------ families
local CROUCH = { RightHip = {pitch = 22}, LeftHip = {pitch = 12}, RightKnee = {pitch = -38}, LeftKnee = {pitch = -30} }
local DEEP = { RightHip = {pitch = 45}, LeftHip = {pitch = 20}, RightKnee = {pitch = -70}, LeftKnee = {pitch = -45} }
local STEP_L = { LeftHip = {pitch = 30}, LeftKnee = {pitch = -20}, RightHip = {pitch = -12}, RightKnee = {pitch = -18} }   -- left foot forward
local STEP_R = { RightHip = {pitch = 30}, RightKnee = {pitch = -20}, LeftHip = {pitch = -12}, LeftKnee = {pitch = -18} }
local TUCK = { RightHip = {pitch = 55}, LeftHip = {pitch = 40}, RightKnee = {pitch = -80}, LeftKnee = {pitch = -70} }       -- legs drawn up in the air
local ARMS = { RightShoulder = {pitch = 70}, RightElbow = {pitch = 30}, LeftShoulder = {pitch = 70}, LeftElbow = {pitch = 30} }  -- IK takes over
local function P(...) local o = {}; for _, t in ipairs({...}) do o = addPose(o, t) end; return o end

local FAM = {}
-- how much of the swing the body itself turns (Root + Waist yaw); the frame below is in UpperTorso space, so it only
-- carries the REST of the swing - otherwise the hands orbit round behind the wielder (unreachable)
local function bodyTurn(atk)
	local share = atk.bodyShare or 0.5
	return share + math.min(0.3, 1 - share)
end
FAM.H = {
	frame = function(atk, p)
		return CFrame.Angles(0, rad(p.th * (1 - bodyTurn(atk))), 0) * CFrame.Angles(0, 0, rad(p.bank or 0))
			* CFrame.Angles(rad(p.tilt), 0, 0) * CFrame.new(0, p.h, -p.R)
			* atk.base * CFrame.Angles(0, rad(p.roll), 0) * CENTRE
	end,
	pose = function(atk, p)
		local share = atk.bodyShare or 0.5
		local pose = table.clone(ARMS)
		pose.Root = { yaw = p.th * share }
		pose.Waist = { yaw = p.th * math.min(0.3, 1 - share), roll = -(p.bank or 0) * 0.25 }   -- lean into a diagonal
		pose.Neck = { yaw = -p.th * 0.12 }
		return pose
	end,
}
FAM.V = {
	frame = function(atk, p)
		return CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, rad(p.yaw), 0) * atk.base * CFrame.Angles(0, rad(p.phi), 0) * CENTRE
	end,
	pose = function(atk, p)
		return table.clone(ARMS)
	end,
}
local TWIRL = orient(Vector3.new(1, 0, 0), Vector3.new(0, 1, 0))   -- shaft and blade both lie in the spin plane
local LEFT_OUT = { LeftShoulder = {pitch = 25, roll = -70}, LeftElbow = {pitch = 15} }   -- free arm out for balance
FAM.T = {
	frame = function(atk, p)
		return CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, rad(p.yaw), 0) * CFrame.Angles(rad(p.pitch), 0, 0)
			* CFrame.Angles(0, 0, rad(p.spin)) * TWIRL * CENTRE
	end,
	pose = function(atk, p)
		local pose = { RightShoulder = {pitch = 120}, RightElbow = {pitch = 20} }
		for k, v in pairs(LEFT_OUT) do pose[k] = v end
		return pose
	end,
}

-- shaft across the front with the scythe's HEAD on the right (the point leads to the left)
local ACROSS_R = orient(Vector3.new(1, 0, 0), Vector3.new(0, 0, -1))

local function H(th, tilt, bank, h, R, roll) return { th = th, tilt = tilt, bank = bank, h = h, R = R, roll = roll } end
local function V(x, y, z, yaw, phi) return { x = x, y = y, z = z, yaw = yaw, phi = phi } end
local function T(x, y, z, yaw, pitch, spin) return { x = x, y = y, z = z, yaw = yaw, pitch = pitch, spin = spin } end

-- ------------------------------------------------------------------ the attacks
M.ATTACKS = {
	-- ===== M1 string (5) =====
	[1] = { name = "Reap", fam = "H", base = ACROSS_R, dur = 0.6, wIn = 0.16, wOut = {0.42, 0.6}, trail = {0.15, 0.3},
		keys = {
			{0.00, H(-50, -8, 0, 0.1, 1.1, 20), {}},
			{0.12, H(-122, -10, 0, -0.1, 1.1, 30), P(CROUCH, { Root = {down = 0.3} }), "out"},          -- coil right, low
			{0.16, H(-127, -10, 0, -0.1, 1.1, 31), P(CROUCH, { Root = {down = 0.32} }), "hold"},        -- held
			{0.25, H(98, -14, 0, -0.1, 1.2, 0), P(STEP_L, { Root = {down = 0.15, fwd = 0.45} }), "snap"},  -- reap across
			{0.36, H(112, -12, 0, 0.0, 1.15, -8), P(STEP_L, { Root = {down = 0.12, fwd = 0.4} }), "hold"},  -- held follow-through
		},
		hits = { { t = 0.2, box = Vector3.new(16, 7, 12), offset = CFrame.new(0, -0.5, -5), damage = 11, knock = 12, up = 6 } },
		lunge = { t = 0.16, dur = 0.1, speed = 26 }, cooldown = 0.36 },
	[2] = { name = "Return", fam = "H", base = ACROSS_R, dur = 0.6, wIn = 0.16, wOut = {0.42, 0.6}, trail = {0.15, 0.3},
		keys = {
			{0.00, H(70, -8, 0, 0.1, 1.1, -5), {}},
			{0.12, H(126, -10, 0, -0.1, 1.1, -10), P(CROUCH, { Root = {down = 0.25} }), "out"},          -- coil left
			{0.16, H(130, -10, 0, -0.1, 1.1, -11), P(CROUCH, { Root = {down = 0.27} }), "hold"},
			{0.25, H(-100, -14, 0, -0.1, 1.2, 10), P(STEP_R, { Root = {down = 0.12, fwd = 0.45} }), "snap"}, -- backhand across
			{0.36, H(-115, -12, 0, 0.0, 1.15, 14), P(STEP_R, { Root = {down = 0.1, fwd = 0.4} }), "hold"},
		},
		hits = { { t = 0.2, box = Vector3.new(16, 7, 12), offset = CFrame.new(0, -0.5, -5), damage = 11, knock = 12, up = 6 } },
		lunge = { t = 0.16, dur = 0.1, speed = 26 }, cooldown = 0.36 },
	[3] = { name = "Crown", fam = "T", base = TWIRL, oneHand = true, dur = 0.85, wIn = 0.18, wOut = {0.62, 0.85}, trail = {0.2, 0.52},
		keys = {
			{0.00, T(0.6, 1.6, -0.6, 0, -65, -60), {}},
			{0.16, T(0.65, 2.18, -0.45, 0, -65, -110), { Waist = {pitch = 8}, Root = {down = -0.1} }, "out"},     -- hand up, scythe cocked
			{0.2, T(0.65, 2.18, -0.45, 0, -65, -115), { Waist = {pitch = 8}, Root = {down = -0.1} }, "hold"},
			{0.5, T(0.65, 2.18, -0.45, 0, -65, 430), P(STEP_L, { Root = {fwd = 0.3} }), "smooth"},              -- 1.5 turns overhead
			{0.62, T(0.65, 2.13, -0.45, 0, -65, 445), P(STEP_L, { Root = {fwd = 0.25} }), "hold"},
		},
		hits = {
			{ t = 0.3, sphere = 9.5, damage = 9, knock = 8, up = 6 },
			{ t = 0.44, sphere = 9.5, damage = 11, knock = 14, up = 8 },
		},
		lunge = { t = 0.2, dur = 0.16, speed = 18 }, cooldown = 0.5 },
	[4] = { name = "Rising Crescent", fam = "H", base = ACROSS_R, dur = 0.62, wIn = 0.16, wOut = {0.44, 0.62}, trail = {0.15, 0.31},
		keys = {
			{0.00, H(60, -6, 26, 0.0, 1.05, -5), {}},
			{0.12, H(112, -8, 28, 0.0, 1.0, -10), P(DEEP, { Root = {down = 0.45} }), "out"},            -- low on the left
			{0.16, H(116, -8, 28, 0.0, 1.0, -11), P(DEEP, { Root = {down = 0.47} }), "hold"},
			{0.26, H(-105, -6, 28, 0.2, 1.1, 15), P(STEP_R, { Root = {down = -0.1, fwd = 0.35}, Waist = {pitch = 10} }), "snap"},  -- climb to the right
			{0.38, H(-118, -4, 28, 0.25, 1.08, 18), P(STEP_R, { Root = {down = -0.12, fwd = 0.3}, Waist = {pitch = 12} }), "hold"},
		},
		hits = { { t = 0.21, box = Vector3.new(16, 10, 12), offset = CFrame.new(0, 0, -5), damage = 12, knock = 10, up = 14 } },
		lunge = { t = 0.16, dur = 0.1, speed = 24 }, cooldown = 0.38 },
	[5] = { name = "Execution", fam = "V", base = ACROSS_R, dur = 0.95, wIn = 0.2, wOut = {0.64, 0.95}, trail = {0.26, 0.4},
		keys = {
			{0.00, V(0.0, 0.7, -0.9, 15, 60), {}},
			{0.22, V(0.0, 2.0, -0.55, 15, 165), { Waist = {pitch = 16}, Neck = {pitch = 8}, Root = {down = -0.15} }, "out"},  -- raise overhead
			{0.27, V(0.0, 2.05, -0.55, 15, 168), { Waist = {pitch = 18}, Neck = {pitch = 9}, Root = {down = -0.16} }, "hold"},
			{0.37, V(0.0, 0.6, -1.1, 15, 0), P(DEEP, { Waist = {pitch = -26}, Root = {down = 0.6, fwd = 0.6} }), "snap"},  -- hook it down
			{0.62, V(0.0, 0.55, -1.1, 15, -3), P(DEEP, { Waist = {pitch = -24}, Root = {down = 0.55, fwd = 0.5} }), "hold"},
		},
		hits = { { t = 0.34, box = Vector3.new(9, 10, 10), offset = CFrame.new(1, -0.5, -5.5), damage = 24, knock = 50, up = 18, impact = true, heavy = true } },
		lunge = { t = 0.27, dur = 0.12, speed = 26 }, cooldown = 0.75, shake = 0.5 },

	-- ===== M2 string (3) =====
	[6] = { name = "Grim Sweep", fam = "H", base = ACROSS_R, dur = 0.72, wIn = 0.18, wOut = {0.5, 0.72}, trail = {0.18, 0.36}, m2 = true,
		keys = {
			{0.00, H(-50, -8, -8, 0.1, 1.1, 20), {}},
			{0.15, H(-135, -11, -10, -0.05, 1.05, 32), P(DEEP, { Root = {down = 0.5} }), "out"},           -- deep coil
			{0.2, H(-140, -11, -10, -0.05, 1.05, 33), P(DEEP, { Root = {down = 0.52} }), "hold"},
			{0.3, H(118, -12, -10, -0.05, 1.1, 0), P(STEP_L, { Root = {down = 0.3, fwd = 0.6} }), "snap"},
			{0.44, H(130, -11, -8, 0.0, 1.08, -8), P(STEP_L, { Root = {down = 0.25, fwd = 0.5} }), "hold"},
		},
		hits = { { t = 0.25, box = Vector3.new(20, 8, 14), offset = CFrame.new(0, -0.5, -6), damage = 16, knock = 30, up = 10, heavy = true } },
		lunge = { t = 0.2, dur = 0.14, speed = 40 }, cooldown = 0.5, shake = 0.3 },
	[7] = { name = "Hook Pull", fam = "V", base = ACROSS_R, dur = 0.7, wIn = 0.18, wOut = {0.48, 0.7}, trail = {0.2, 0.34}, m2 = true,
		keys = {
			{0.00, V(0.2, 0.6, -1.0, -20, 20), {}},
			{0.16, V(0.3, 1.0, -1.25, -25, -22), P(STEP_L, { Root = {fwd = 0.5}, Waist = {pitch = -10} }), "out"},   -- reach out, blade low
			{0.2, V(0.3, 1.0, -1.27, -25, -24), P(STEP_L, { Root = {fwd = 0.52}, Waist = {pitch = -11} }), "hold"},
			{0.3, V(0.1, 0.9, -0.7, -10, 110), { Root = {fwd = -0.2}, Waist = {pitch = 12} }, "snap"},          -- hook it back in
			{0.44, V(0.1, 0.9, -0.7, -8, 115), { Root = {fwd = -0.2}, Waist = {pitch = 12} }, "hold"},
		},
		hits = { { t = 0.25, box = Vector3.new(12, 9, 14), offset = CFrame.new(0, 0, -6), damage = 13, knock = -34, up = 8 } },   -- pull
		cooldown = 0.45 },
	[8] = { name = "Reaper's Spin", fam = "H", base = ACROSS_R, bodyShare = 1, dur = 1.05, wIn = 0.18, wOut = {0.78, 1.05}, trail = {0.24, 0.66}, m2 = true,
		keys = {
			{0.00, H(-40, -8, 0, 0.1, 1.1, 25), {}},
			{0.22, H(-95, -14, 0, -0.2, 1.4, 30), P(DEEP, { Root = {down = 0.5} }), "out"},              -- deep coil
			{0.26, H(-100, -14, 0, -0.2, 1.4, 31), P(DEEP, { Root = {down = 0.52} }), "hold"},
			{0.64, H(270, -12, 0, -0.1, 1.5, 0), P(CROUCH, { Root = {down = 0.3} }), "smooth"},          -- a full turn
			{0.76, H(285, -8, 0, 0.0, 1.4, -10), { Root = {down = 0.15} }, "hold"},
		},
		hits = {
			{ t = 0.4, sphere = 10, damage = 14, knock = 18, up = 20 },
			{ t = 0.56, sphere = 10, damage = 20, knock = 48, up = 30, heavy = true },
		},
		lunge = { t = 0.26, dur = 0.3, speed = 18 }, cooldown = 1.0, shake = 0.6 },

	-- ===== launcher: M1 + M2 together =====
	[9] = { name = "Ascension", fam = "V", base = ACROSS_R, dur = 0.7, wIn = 0.16, wOut = {0.5, 0.7}, trail = {0.16, 0.3},
		keys = {
			{0.00, V(0.0, 0.5, -0.9, 10, 30), {}},
			{0.12, V(0.1, 0.35, -1.05, 10, -12), P(DEEP, { Root = {down = 0.55}, Waist = {pitch = -12} }), "out"},   -- low, blade down in front
			{0.16, V(0.1, 0.35, -1.07, 10, -14), P(DEEP, { Root = {down = 0.56}, Waist = {pitch = -12} }), "hold"},
			{0.26, V(0.0, 2.0, -0.7, 10, 150), P(TUCK, { Waist = {pitch = 14} }), "snap"},                    -- rip upward
			{0.42, V(0.0, 2.05, -0.6, 10, 158), P(TUCK, { Waist = {pitch = 14} }), "hold"},
		},
		hits = { { t = 0.21, box = Vector3.new(10, 12, 12), offset = CFrame.new(0, 0, -5), damage = 12, launch = true, up = 58, air = true } },
		rise = { t = 0.27, dur = 0.2, speed = 48 }, cooldown = 0.5 },

	-- ===== in the air =====
	[10] = { name = "Air Slash", fam = "H", base = ACROSS_R, dur = 0.45, wIn = 0.12, wOut = {0.32, 0.45}, trail = {0.1, 0.24}, air = true,
		keys = {
			{0.00, H(-60, -4, 0, 0.1, 1.1, 20), P(TUCK)},
			{0.08, H(-115, -6, 0, 0.0, 1.1, 28), P(TUCK), "out"},
			{0.18, H(100, -10, 0, 0.0, 1.2, 0), P(TUCK), "snap"},
			{0.3, H(112, -8, 0, 0.05, 1.15, -6), P(TUCK), "hold"},
		},
		hits = { { t = 0.14, box = Vector3.new(14, 12, 12), offset = CFrame.new(0, 0, -5), damage = 9, knock = 4, up = 0, air = true } },
		hover = true, cooldown = 0.3 },
	[11] = { name = "Air Windmill", fam = "T", base = TWIRL, oneHand = true, dur = 0.55, wIn = 0.12, wOut = {0.42, 0.55}, trail = {0.1, 0.36}, air = true,
		keys = {
			{0.00, T(1.45, 0.5, -0.45, 90, 0, 60), P(TUCK)},
			{0.1, T(1.45, 0.6, -0.45, 90, 0, 100), P(TUCK, { Waist = {pitch = 10} }), "out"},                   -- blade back and up
			{0.34, T(1.45, 0.5, -0.45, 90, 0, -330), P(TUCK, { Waist = {pitch = -14} }), "smooth"},             -- over the top and through
			{0.42, T(1.45, 0.5, -0.45, 90, 0, -345), P(TUCK, { Waist = {pitch = -12} }), "hold"},
		},
		hits = { { t = 0.2, box = Vector3.new(12, 14, 12), offset = CFrame.new(0, 0, -5), damage = 10, knock = 4, up = 0, air = true } },
		hover = true, cooldown = 0.32 },
	[12] = { name = "Downfall", fam = "V", base = ACROSS_R, dur = 0.75, wIn = 0.14, wOut = {0.52, 0.75}, trail = {0.18, 0.32}, air = true, m2 = true,
		keys = {
			{0.00, V(0.0, 0.8, -0.9, 15, 60), P(TUCK)},
			{0.14, V(0.0, 2.0, -0.55, 15, 165), P(TUCK, { Waist = {pitch = 18} }), "out"},                     -- overhead
			{0.18, V(0.0, 2.05, -0.55, 15, 168), P(TUCK, { Waist = {pitch = 19} }), "hold"},
			{0.28, V(0.0, 0.4, -1.1, 15, -20), { Waist = {pitch = -28} }, "snap"},                              -- spike it down
			{0.5, V(0.0, 0.4, -1.1, 15, -22), { Waist = {pitch = -26} }, "hold"},
		},
		hits = { { t = 0.24, box = Vector3.new(12, 14, 12), offset = CFrame.new(0, -2, -5), damage = 18, slam = true, stun = 1.4, heavy = true } },
		hover = true, rise = { t = 0.36, dur = 0.25, speed = -70 }, cooldown = 0.6, shake = 0.6 },
}

-- ------------------------------------------------------------------ evaluation
local function lerpParams(a, b, s)
	local o = {}
	for k, v in pairs(a) do o[k] = v + ((b[k] or v) - v) * s end
	return o
end

-- returns pose (joint offsets), Ht (Handle frame in UpperTorso space), w (blend weight against the hold pose),
-- and the interpolated params. gl = GripLocal (the left hand's point on the shaft) - the same grip as the carry.
function M.evaluate(atk, t, gl)
	local keys = atk.keys
	local p, extras
	if t >= keys[#keys][1] then
		p, extras = keys[#keys][2], keys[#keys][3]
	else
		for k = 1, #keys - 1 do
			local k0, k1 = keys[k], keys[k + 1]
			if t < k1[1] then
				local s = (EASE[k1[4] or "smooth"])((t - k0[1]) / (k1[1] - k0[1]))
				p = lerpParams(k0[2], k1[2], s)
				extras = M.lerpPose(k0[3], k1[3], s)
				break
			end
		end
	end
	local fam = FAM[atk.fam]
	local pose = addPose(fam.pose(atk, p), extras)
	local Ht = fam.frame(atk, p) * CFrame.new(-gl)
	local w
	if t < atk.wIn then w = smooth(t / atk.wIn)
	elseif t > atk.wOut[1] then w = 1 - smooth((t - atk.wOut[1]) / (atk.wOut[2] - atk.wOut[1]))
	else w = 1 end
	return pose, Ht, w, p
end

return M
