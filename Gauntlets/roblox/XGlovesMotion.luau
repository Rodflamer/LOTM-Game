-- ReplicatedStorage.EmberGauntlets.XGlovesMotion: the X-Gloves choreography, shared by the server (hit timing, lunges,
-- cooldowns) and every client (draws the rig). Pure data + math, no instances. Built the way the scythe taught
-- (Obsidian "Weapons/Scythe animation lessons"): every strike = a HELD anticipation (coil) -> a fast SNAP -> a HELD
-- follow-through -> recovery; parameters (hand targets, body angles) are interpolated as numbers, never CFrames.
--
-- Keys: {t, r = right-hand target, l = left-hand target (UpperTorso space, studs for a 1.55-tall torso, -Z = forward),
--        rp / lp = which way that PALM faces (UpperTorso space; the wrist turns to aim it - fire comes out of the palm),
--        body = additive joint offsets {Joint = {pitch, roll, yaw (deg), down, fwd (studs)}},
--        fr / fl = finger pose "Fist" | "Open" | "Relax", ease = how this key is reached, shake = tremble while held}
-- A key without r / l / rp / lp / fr / fl keeps the previous value. wIn = blend-in time, wOut = {start, end} blend-out.
-- Hits (server): {t, size (box), offset (CFrame from the root, -Z forward), dmg, dmgAwake, knock, up, heavy, flame}.
-- lunge = {t, dur, speed}: the owner's client pushes the body forward (like the scythe's lunges).
local M = {}
local V = Vector3.new

M.NAMES = { "Root", "Waist", "Neck", "RightHip", "LeftHip", "RightKnee", "LeftKnee" }
local FIELDS = { "pitch", "roll", "yaw", "down", "fwd" }
local function add(...)
	local out = {}
	for _, t in ipairs({ ... }) do
		for j, p in pairs(t) do
			local o = out[j] or {}
			for _, f in ipairs(FIELDS) do if p[f] then o[f] = (o[f] or 0) + p[f] end end
			out[j] = o
		end
	end
	return out
end
M.add = add

-- body building blocks (same signs as ScytheMotion: +pitch on a hip swings the leg forward, - on a knee bends it;
-- +pitch on Waist / Neck leans back, - leans forward; + yaw on Waist turns the chest to the left)
local CROUCH = { RightHip = {pitch = 22}, LeftHip = {pitch = 12}, RightKnee = {pitch = -38}, LeftKnee = {pitch = -30} }
local DEEP = { RightHip = {pitch = 48}, LeftHip = {pitch = 40}, RightKnee = {pitch = -78}, LeftKnee = {pitch = -70} }
local STEP_L = { LeftHip = {pitch = 30}, LeftKnee = {pitch = -20}, RightHip = {pitch = -12}, RightKnee = {pitch = -18} }
local STEP_R = { RightHip = {pitch = 30}, RightKnee = {pitch = -20}, LeftHip = {pitch = -12}, LeftKnee = {pitch = -18} }
local WIDE = { RightHip = {roll = 14, pitch = 10}, LeftHip = {roll = -14, pitch = 10}, RightKnee = {pitch = -22}, LeftKnee = {pitch = -22} }

local GUARD_R, GUARD_L = V(0.55, 0.35, -0.95), V(-0.55, 0.3, -1.0)       -- fists up by the chin
local FWD, BACK, DOWN = V(0, 0, -1), V(0, 0, 1), V(0, -1, 0)
M.GUARD_R, M.GUARD_L = GUARD_R, GUARD_L

local function guardKey(t, ease) return { t, r = GUARD_R, l = GUARD_L, body = {}, fr = "Fist", fl = "Fist", ease = ease or "smooth" } end
local function settleKey(t) return guardKey(t, "settle") end        -- back to guard with a small overshoot (v4 Phase 1)

M.ATTACKS = {
	-- ======================= M1 string: five plain punches (no fire), aimed where the body faces =======================
	-- v4 overhaul Phase 1 (2026-11-21): rebuilt on the fighting-game rules - 1-frame anticipation on lights, a snap that
	-- overshoots, the contact pose HELD 3-4 frames, a quick recoil, then a settle into guard with a small overshoot.
	-- Steady rhythm: contact at 0.09 / 0.11 / 0.14 / 0.17 / 0.28 s. Lead / rear hands alternate, hips + shoulders lead,
	-- the off fist pulls back to the chest on every punch (counter-pull).
	Jab = { dur = 0.42, wIn = 0.04, wOut = { 0.3, 0.42 }, cd = 0.26,
		keys = {
			guardKey(0),
			{ 0.04, l = V(-0.6, 0.33, -0.72), body = { Waist = {yaw = 6}, Root = {down = 0.05} }, ease = "out" },                     -- coil (1 frame)
			{ 0.09, l = V(-0.2, 0.46, -2.1), r = V(0.42, 0.22, -0.42), body = add(STEP_L, { Waist = {yaw = -24}, Root = {fwd = 0.2} }), ease = "snap" },
			{ 0.19, l = V(-0.21, 0.45, -2.04), body = add(STEP_L, { Waist = {yaw = -22}, Root = {fwd = 0.18} }), ease = "hold" },   -- contact held
			{ 0.25, l = V(-0.45, 0.4, -1.3), body = add(STEP_L, { Waist = {yaw = -10}, Root = {fwd = 0.12} }), ease = "out" },      -- recoil
			settleKey(0.38),
		},
		hits = { { t = 0.09, size = V(4.5, 5, 5), offset = CFrame.new(-0.4, 0, -3), dmg = 4, knock = 6, side = "L" } },
		lunge = { t = 0.03, dur = 0.06, speed = 16 } },
	Cross = { dur = 0.46, wIn = 0.04, wOut = { 0.33, 0.46 }, cd = 0.28,
		keys = {
			guardKey(0),
			{ 0.05, r = V(0.66, 0.33, -0.55), body = add(CROUCH, { Waist = {yaw = -10} }), ease = "out" },
			{ 0.11, r = V(0.18, 0.46, -2.15), l = V(-0.44, 0.2, -0.42), body = add(STEP_L, { Waist = {yaw = 36}, Root = {fwd = 0.34} }), ease = "snap" },
			{ 0.21, r = V(0.19, 0.45, -2.08), body = add(STEP_L, { Waist = {yaw = 33}, Root = {fwd = 0.32} }), ease = "hold" },
			{ 0.27, r = V(0.42, 0.4, -1.3), body = add(STEP_L, { Waist = {yaw = 16}, Root = {fwd = 0.2} }), ease = "out" },
			settleKey(0.42),
		},
		hits = { { t = 0.11, size = V(4.5, 5, 5), offset = CFrame.new(0.4, 0, -3), dmg = 4, knock = 7, side = "R" } },
		lunge = { t = 0.05, dur = 0.06, speed = 18 } },
	Hook = { dur = 0.5, wIn = 0.05, wOut = { 0.36, 0.5 }, cd = 0.32,
		keys = {
			guardKey(0),
			{ 0.06, l = V(-1.15, 0.42, -0.55), body = add(CROUCH, { Waist = {yaw = 16} }), ease = "out" },
			{ 0.14, l = V(0.12, 0.46, -1.5), r = V(0.42, 0.24, -0.42), body = add(STEP_L, { Waist = {yaw = -44}, Root = {fwd = 0.24, down = 0.08} }), ease = "snap" },
			{ 0.24, l = V(0.16, 0.45, -1.46), body = add(STEP_L, { Waist = {yaw = -41}, Root = {fwd = 0.22, down = 0.08} }), ease = "hold" },
			{ 0.3, l = V(-0.35, 0.42, -1.2), body = add(STEP_L, { Waist = {yaw = -18}, Root = {fwd = 0.14} }), ease = "out" },
			settleKey(0.46),
		},
		hits = { { t = 0.14, size = V(6, 5, 5), offset = CFrame.new(0, 0, -3), dmg = 5, knock = 9, side = "L" } },
		lunge = { t = 0.08, dur = 0.06, speed = 14 } },
	Uppercut = { dur = 0.54, wIn = 0.05, wOut = { 0.4, 0.54 }, cd = 0.36,
		keys = {
			guardKey(0),
			{ 0.08, r = V(0.5, -0.6, -0.75), body = add(CROUCH, { Root = {down = 0.38}, Waist = {pitch = -12, yaw = -10} }), ease = "out" },
			{ 0.17, r = V(0.15, 1.5, -1.2), l = V(-0.48, 0.14, -0.38), body = add(STEP_L, { Root = {down = -0.15, fwd = 0.22}, Waist = {pitch = 16, yaw = 22} }), ease = "snap" },
			{ 0.28, r = V(0.15, 1.47, -1.17), body = add(STEP_L, { Root = {down = -0.12, fwd = 0.2}, Waist = {pitch = 13, yaw = 16} }), ease = "hold" },
			{ 0.34, r = V(0.35, 0.9, -1.0), body = add(STEP_L, { Root = {fwd = 0.12}, Waist = {pitch = 6, yaw = 8} }), ease = "out" },
			settleKey(0.5),
		},
		hits = { { t = 0.17, size = V(5, 7, 5), offset = CFrame.new(0.3, 0.5, -3), dmg = 6, knock = 4, up = 26, side = "R" } },
		lunge = { t = 0.11, dur = 0.06, speed = 14 } },
	Straight = { dur = 0.78, wIn = 0.05, wOut = { 0.58, 0.78 }, cd = 0.68, shake = 0.35,
		keys = {
			guardKey(0),
			{ 0.16, r = V(0.88, 0.35, 0.55), l = V(-0.4, 0.32, -1.25), body = add(CROUCH, { Waist = {yaw = -32}, Root = {down = 0.3} }), ease = "out" },
			{ 0.22, r = V(0.9, 0.35, 0.58), ease = "hold" },                                                                          -- held anticipation
			{ 0.28, r = V(0.2, 0.4, -2.3), l = V(-0.7, 0.02, 0.28), body = add(STEP_L, { Waist = {yaw = 36}, Root = {fwd = 0.62, down = 0.15} }), ease = "snap" },
			{ 0.44, r = V(0.2, 0.39, -2.24), body = add(STEP_L, { Waist = {yaw = 33}, Root = {fwd = 0.57, down = 0.14} }), ease = "hold" },
			{ 0.52, r = V(0.38, 0.4, -1.55), body = add(STEP_L, { Waist = {yaw = 18}, Root = {fwd = 0.35, down = 0.08} }), ease = "out" },
			settleKey(0.72),
		},
		hits = { { t = 0.28, size = V(5.5, 6, 6), offset = CFrame.new(0.3, 0, -3.4), dmg = 9, knock = 48, up = 12, heavy = true, side = "R" } },
		lunge = { t = 0.22, dur = 0.1, speed = 32 } },

	-- ======================= M2: Flame Punch (both forms) - the rear palm fires a thruster jet, the fist ignites ========
	FlamePunch = { dur = 0.9, wIn = 0.06, wOut = { 0.66, 0.9 }, cdBase = 1.4, cd = 0.95, shake = 0.6,
		keys = {
			guardKey(0),
			{ 0.18, r = V(0.85, 0.4, 0.6), l = V(-0.45, 0.2, -1.3), lp = FWD, fl = "Open",
				body = add(CROUCH, { Waist = {yaw = -34}, Root = {down = 0.38} }), ease = "out" },
			{ 0.27, r = V(0.87, 0.4, 0.62), ease = "hold", shake = true },
			{ 0.35, r = V(0.2, 0.45, -2.25), l = V(-0.8, -0.25, 0.95), lp = BACK,
				body = add(STEP_L, { Waist = {yaw = 32}, Root = {fwd = 0.75, down = 0.12} }), ease = "snap" },
			{ 0.52, r = V(0.21, 0.43, -2.16), body = add(STEP_L, { Waist = {yaw = 30}, Root = {fwd = 0.7, down = 0.12} }), ease = "hold" },
			{ 0.62, r = V(0.4, 0.42, -1.5), l = V(-0.6, 0.0, 0.4), lp = false, fl = "Fist", body = add(STEP_L, { Waist = {yaw = 16}, Root = {fwd = 0.45, down = 0.06} }), ease = "out" },   -- recoil (v4 P2)
			{ 0.84, r = GUARD_R, l = GUARD_L, lp = false, fl = "Fist", body = {}, ease = "settle" },
		},
		hits = { { t = 0.36, size = V(7, 7, 8), offset = CFrame.new(0.3, 0, -4), dmg = 14, dmgAwake = 20, knock = 42, up = 12,
			heavy = true, flame = true, side = "R" } },
		lunge = { t = 0.3, dur = 0.14, speed = 42 },
		fx = { thruster = { 0.3, 0.55, "L" }, fistFire = { 0.14, 0.6, "R" } } },

	-- ======================= base-form specials (2026-11-20: moved from awakened to base) =======================
	XBurner = { dur = 2.35, wIn = 0.12, wOut = { 2.1, 2.35 }, cd = 9,
		keys = {
			guardKey(0),
			{ 0.28, r = V(0.2, 0.25, -1.95), rp = FWD, l = V(-0.8, -0.45, 0.95), lp = V(0, -0.25, 1), fr = "Open", fl = "Open",
				body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.28} }), ease = "out" },
			{ 1.0, r = V(0.2, 0.25, -1.92), body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.3} }), ease = "hold", shake = true },
			{ 1.08, r = V(0.2, 0.3, -2.0), body = add(STEP_L, { Waist = {yaw = 10, pitch = 6}, Root = {down = 0.25, fwd = -0.25} }), ease = "snap" },   -- recoil
			{ 2.0, r = V(0.2, 0.28, -1.98), ease = "hold", shake = true },
			{ 2.3, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },
	-- X-Burner as HOLD Z (2026-11-20): XBurnerCharge holds the stance for as long as Z is held (the server ends it),
	-- XBurnerFire is the recoil + hold + recovery played on release
	XBurnerCharge = { dur = 3.0, wIn = 0.12, wOut = { 2.9, 3.0 }, cd = 9,
		keys = {
			guardKey(0),
			{ 0.28, r = V(0.2, 0.25, -1.95), rp = FWD, l = V(-0.8, -0.45, 0.95), lp = V(0, -0.25, 1), fr = "Open", fl = "Open",
				body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.28} }), ease = "out" },
			{ 2.95, r = V(0.2, 0.25, -1.92), body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.32} }), ease = "hold", shake = true },
		} },
	XBurnerFire = { dur = 1.3, wIn = 0.02, wOut = { 1.05, 1.3 }, cd = 9,
		keys = {
			{ 0, r = V(0.2, 0.25, -1.92), rp = FWD, l = V(-0.8, -0.45, 0.95), lp = V(0, -0.25, 1), fr = "Open", fl = "Open",
				body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.32} }) },
			{ 0.08, r = V(0.2, 0.3, -2.0), body = add(STEP_L, { Waist = {yaw = 10, pitch = 6}, Root = {down = 0.25, fwd = -0.25} }), ease = "snap" },
			{ 0.95, r = V(0.2, 0.28, -1.98), ease = "hold", shake = true },
			{ 1.25, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },
	Axle = { dur = 1.1, wIn = 0.06, wOut = { 0.85, 1.1 }, cd = 7,
		keys = {
			guardKey(0),
			{ 0.1, r = V(0.75, 0.25, 0.5), l = V(-0.8, -0.4, 0.95), lp = BACK, fl = "Open",
				body = add(CROUCH, { Waist = {yaw = -26}, Root = {down = 0.3} }), ease = "out" },
			{ 0.38, r = V(0.77, 0.25, 0.52), ease = "hold" },
			{ 0.46, r = V(0.22, 0.3, -1.75), rp = FWD, fr = "Open", body = add(STEP_L, { Waist = {yaw = 28}, Root = {fwd = 0.45} }), ease = "snap" },
			{ 0.75, r = V(0.22, 0.3, -1.72), ease = "hold", shake = true },
			{ 1.05, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },
	Zero = { dur = 1.3, wIn = 0.1, wOut = { 1.05, 1.3 }, cd = 11,
		keys = {
			guardKey(0),
			{ 0.25, r = V(0.16, 0.42, -1.5), l = V(-0.16, 0.42, -1.5), rp = FWD, lp = FWD, fr = "Open", fl = "Open",
				body = add(STEP_L, { Root = {down = 0.18} }), ease = "out" },
			{ 0.5, r = V(0.15, 0.42, -1.55), l = V(-0.15, 0.42, -1.55), ease = "hold", shake = true },
			{ 0.58, r = V(0.15, 0.45, -1.75), l = V(-0.15, 0.45, -1.75), body = add(STEP_L, { Root = {down = 0.2, fwd = 0.2} }), ease = "snap" },
			{ 1.0, ease = "hold" },
			{ 1.25, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },

	-- ======================= HYPER mode (awakened, 2026-11-20): calm, precise, flame-propelled =======================
	-- inspired by the feel of Tsuna's Hyper Dying Will Mode; our own moves and names.
	-- Cyclone Drive (Z): both palms thrust behind, body leans into a tight orbit round the target; arms balance the turn
	Cyclone = { dur = 1.6, wIn = 0.08, wOut = { 1.35, 1.6 }, cd = 10,
		keys = {
			guardKey(0),
			{ 0.14, r = V(0.95, -0.55, 0.7), l = V(-0.95, -0.55, 0.7), rp = V(0.2, -0.3, 1), lp = V(-0.2, -0.3, 1), fr = "Open", fl = "Open",
				body = add(CROUCH, { Waist = {pitch = -22, roll = 10}, Root = {down = 0.2} }), ease = "out" },
			{ 0.6, r = V(1.05, -0.35, 0.55), l = V(-0.85, -0.7, 0.85), body = add(CROUCH, { Waist = {pitch = -24, roll = 16}, Root = {down = 0.25} }), ease = "smooth" },
			{ 1.05, r = V(0.85, -0.7, 0.85), l = V(-1.05, -0.35, 0.55), body = add(CROUCH, { Waist = {pitch = -24, roll = 18}, Root = {down = 0.25} }), ease = "smooth" },
			{ 1.2, r = V(0.6, 1.2, -0.6), l = V(-0.6, 1.2, -0.6), rp = V(0, 1, -0.3), lp = V(0, 1, -0.3),            -- both palms up: the vortex erupts
				body = add(WIDE, { Waist = {pitch = 16}, Neck = {pitch = 12} }), ease = "snap" },
			{ 1.55, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },
	-- Nova Fist (X): rear palm braced behind as a thruster, the front fist swells with flame (held), then a jet-dash
	NovaFist = { dur = 1.55, wIn = 0.08, wOut = { 1.3, 1.55 }, cd = 11, shake = 0.8,
		keys = {
			guardKey(0),
			{ 0.2, r = V(0.95, 0.3, 0.75), l = V(-0.75, -0.35, 1.0), lp = BACK, fl = "Open",
				body = add(DEEP, { Waist = {yaw = -38, pitch = -10}, Root = {down = 0.55} }), ease = "out" },
			{ 0.75, r = V(0.98, 0.32, 0.78), ease = "hold", shake = true },
			{ 0.85, r = V(0.15, 0.45, -2.35), l = V(-0.85, -0.3, 1.05), body = add(STEP_L, { Waist = {yaw = 36}, Root = {fwd = 0.8, down = 0.15} }), ease = "snap" },
			{ 1.2, r = V(0.15, 0.44, -2.3), ease = "hold" },
			{ 1.5, r = GUARD_R, l = GUARD_L, lp = false, fl = "Fist", body = {}, ease = "smooth" },
		} },
	-- Sky Volley (V): alternating palm shots, calm and exact - each palm snaps forward open, the other draws back
	Volley = { dur = 1.35, wIn = 0.06, wOut = { 1.15, 1.35 }, cd = 7,
		keys = {
			guardKey(0),
			{ 0.12, r = V(0.3, 0.4, -1.95), rp = FWD, fr = "Open", l = V(-0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = 14} }), ease = "snap" },
			{ 0.28, l = V(-0.3, 0.4, -1.95), lp = FWD, fl = "Open", r = V(0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = -14} }), ease = "snap" },
			{ 0.44, r = V(0.3, 0.4, -1.95), l = V(-0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = 14} }), ease = "snap" },
			{ 0.6, l = V(-0.3, 0.4, -1.95), r = V(0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = -14} }), ease = "snap" },
			{ 0.76, r = V(0.3, 0.4, -1.95), l = V(-0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = 14} }), ease = "snap" },
			{ 0.92, l = V(-0.3, 0.4, -1.95), r = V(0.6, 0.2, -0.5), body = add(STEP_L, { Waist = {yaw = -14} }), ease = "snap" },
			{ 1.3, r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Fist", fl = "Fist", body = {}, ease = "smooth" },
		} },

	-- ======================= Summon (equip): palms up, fire rises, the gloves form, fists clench and bump ============
	Summon = { dur = 1.25, wIn = 0.1, wOut = { 1.0, 1.25 }, cd = 1.0,
		keys = {
			{ 0, r = V(0.85, -0.75, -0.35), l = V(-0.85, -0.75, -0.35), body = {}, fr = "Relax", fl = "Relax" },
			{ 0.3, r = V(0.38, -0.05, -1.0), l = V(-0.38, -0.05, -1.0), rp = V(0, 1, 0), lp = V(0, 1, 0), fr = "Open", fl = "Open",
				body = { Neck = {pitch = -14}, Waist = {pitch = -4} }, ease = "out" },
			{ 0.62, r = V(0.36, 0.0, -1.02), l = V(-0.36, 0.0, -1.02), ease = "hold", shake = true },
			{ 0.78, r = V(0.1, 0.3, -1.05), l = V(-0.1, 0.3, -1.05), rp = false, lp = false, fr = "Fist", fl = "Fist",
				body = add(CROUCH, { Waist = {pitch = -8}, Neck = {pitch = 4} }), ease = "snap" },                    -- fists bump
			{ 0.95, r = V(0.12, 0.3, -1.04), l = V(-0.12, 0.3, -1.04), ease = "hold" },
			{ 1.2, r = GUARD_R, l = GUARD_L, body = {}, ease = "smooth" },
		} },

	-- ======================= Awakening: exaggerated (crouch, cross the arms, tremble -> explode upward) ============
	Awaken = { dur = 2.1, wIn = 0.15, wOut = { 1.85, 2.1 }, cd = 2.2,
		keys = {
			{ 0, r = V(0.85, -0.75, -0.35), l = V(-0.85, -0.75, -0.35), body = {}, fr = "Relax", fl = "Relax" },
			{ 0.32, r = V(-0.32, 0.62, -0.62), l = V(0.32, 0.58, -0.68), fr = "Fist", fl = "Fist",                 -- arms crossed (an X) before the face
				body = add(DEEP, { Waist = {pitch = -24}, Neck = {pitch = -20}, Root = {down = 0.75} }), ease = "out" },
			{ 0.66, r = V(-0.3, 0.64, -0.6), l = V(0.3, 0.6, -0.66),
				body = add(DEEP, { Waist = {pitch = -26}, Neck = {pitch = -22}, Root = {down = 0.8} }), ease = "hold", shake = true },
			{ 0.76, r = V(1.55, 1.05, 0.15), l = V(-1.55, 1.05, 0.15), rp = V(0.5, 0.85, 0), lp = V(-0.5, 0.85, 0), fr = "Open", fl = "Open",
				body = add(WIDE, { Waist = {pitch = 26}, Neck = {pitch = 22}, Root = {down = -0.2} }), ease = "snap" },         -- explode
			{ 1.35, r = V(1.5, 1.0, 0.12), l = V(-1.5, 1.0, 0.12),
				body = add(WIDE, { Waist = {pitch = 22}, Neck = {pitch = 18}, Root = {down = -0.15} }), ease = "hold", shake = true },
			{ 1.75, r = V(0.75, -0.35, -0.75), l = V(-0.75, -0.35, -0.75), rp = false, lp = false, fr = "Fist", fl = "Fist",
				body = add(WIDE, { Root = {down = 0.15} }), ease = "smooth" },                                                      -- fists down, ready
		} },
	Calm = { dur = 0.8, wIn = 0.1, wOut = { 0.55, 0.8 }, cd = 0.9,
		keys = {
			guardKey(0),
			{ 0.25, r = V(0.6, -0.95, -0.35), l = V(-0.6, -0.95, -0.35), fr = "Open", fl = "Open", body = { Waist = {pitch = -10}, Neck = {pitch = -8} }, ease = "out" },
			{ 0.6, r = V(0.8, -0.8, -0.3), l = V(-0.8, -0.8, -0.3), fr = "Relax", fl = "Relax", body = {}, ease = "smooth" },
		} },
}

M.M1_STRING = { "Jab", "Cross", "Hook", "Uppercut", "Straight" }
M.COMBO_RESET = 1.2

-- ------------------------------------------------------------------ sampling (client)
local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local EASE = {
	out = function(x) x = math.clamp(x, 0, 1); return 1 - (1 - x) ^ 3 end,
	snap = function(x) x = math.clamp(x, 0, 1) - 1; return 1 + 2.4 * x ^ 3 + 1.4 * x ^ 2 end,   -- back-out: ~7% overshoot, then settles (2026-11-21 polish)
	settle = function(x) x = math.clamp(x, 0, 1) - 1; return 1 + 1.8 * x ^ 3 + 0.8 * x ^ 2 end,   -- gentler back-out (~3%) for the return to guard
	hold = smooth, smooth = smooth,
	fall = function(x) x = math.clamp(x, 0, 1); return x * x * (0.6 + 0.4 * x) end,          -- gravity: slow, then all at once
}
-- returns: r, l (targets), rp, lp (palm dirs or nil), body (pose table), fr, fl, shake, weight
function M.sample(atk, t)
	local keys = atk.keys
	-- resolve carried values per key once
	if not atk._resolved then
		local cur = { r = GUARD_R, l = GUARD_L, rp = false, lp = false, fr = "Relax", fl = "Relax", body = {} }
		for _, k in ipairs(keys) do
			for _, f in ipairs({ "r", "l", "rp", "lp", "fr", "fl", "body" }) do
				if k[f] == nil then k[f] = cur[f] else cur[f] = k[f] end
			end
		end
		atk._resolved = true
	end
	local a, b = keys[1], keys[#keys]
	local s = 1
	if t <= keys[1][1] then b = keys[1]; s = 1
	elseif t >= keys[#keys][1] then a = keys[#keys]; b = a; s = 1
	else
		for i = 1, #keys - 1 do
			if t <= keys[i + 1][1] then a, b = keys[i], keys[i + 1]; s = (EASE[b.ease or "smooth"] or smooth)((t - a[1]) / (b[1] - a[1])); break end
		end
	end
	local function lerpV(x, y) if x and y then return x:Lerp(y, s) end; return (s < 0.5 and x) or y end
	local body = {}
	for _, n in ipairs(M.NAMES) do
		local pa, pb = a.body[n], b.body[n]
		if pa or pb then
			pa, pb = pa or {}, pb or {}
			local o = {}
			for _, f in ipairs(FIELDS) do o[f] = (pa[f] or 0) + ((pb[f] or 0) - (pa[f] or 0)) * s end
			body[n] = o
		end
	end
	local w = 1
	if t < atk.wIn then w = smooth(t / atk.wIn) end
	if t > atk.wOut[1] then w = 1 - smooth((t - atk.wOut[1]) / (atk.wOut[2] - atk.wOut[1])) end
	local rp = (a.rp and b.rp) and a.rp:Lerp(b.rp, s) or ((s < 0.5 and a.rp) or b.rp)
	local lp = (a.lp and b.lp) and a.lp:Lerp(b.lp, s) or ((s < 0.5 and a.lp) or b.lp)
	return a.r:Lerp(b.r, s), a.l:Lerp(b.l, s), rp or nil, lp or nil, body,
		(s < 0.5 and a.fr or b.fr), (s < 0.5 and a.fl or b.fl), (b.shake and s > 0.5) or (a.shake and s <= 0.5), w
end


-- ======================= v4 moveset poses (2026-11-21): reusable stances for the 21 new moves =======================
do
	local A2 = M.ATTACKS
	local function pose(dur, keys) return { dur = dur, wIn = 0.06, wOut = { math.max(0.05, dur - 0.2), dur }, cd = 0.5, keys = keys } end
	-- charging a palm move: front palm forward, rear palm back as a brace, low stance, trembling (held until release)
	A2.ChargeFwd = pose(4, {
		guardKey(0),
		{ 0.22, r = V(0.3, 0.2, -1.5), rp = FWD, l = V(-0.7, -0.4, 0.6), lp = BACK, fr = "Open", fl = "Open",
			body = add(STEP_L, { Root = {down = 0.3}, Waist = {yaw = 12} }), ease = "out" },
		{ 3.95, r = V(0.3, 0.2, -1.45), body = add(STEP_L, { Root = {down = 0.34}, Waist = {yaw = 12} }), ease = "hold", shake = true },
	})
	-- charging a two-hand move: palms cupped low by the hip, wide deep stance
	A2.ChargeLow = pose(4, {
		guardKey(0),
		{ 0.25, r = V(0.55, -0.45, -0.25), l = V(0.1, -0.4, -0.3), rp = V(-1, 0.3, 0), lp = V(1, 0.3, 0), fr = "Open", fl = "Open",
			body = add(WIDE, { Root = {down = 0.45}, Waist = {yaw = 25, pitch = -6} }), ease = "out" },
		{ 3.95, ease = "hold", shake = true },
	})
	-- palm shot: the front palm snaps forward
	A2.PalmShot = pose(0.75, {
		{ 0, r = V(0.3, 0.2, -1.45), rp = FWD, l = V(-0.7, -0.4, 0.6), lp = BACK, fr = "Open", fl = "Open", body = add(STEP_L, { Root = {down = 0.3} }) },
		{ 0.06, r = V(0.15, 0.35, -2.1), body = add(STEP_L, { Root = {down = 0.25, fwd = 0.25}, Waist = {yaw = 20} }), ease = "snap" },
		{ 0.36, r = V(0.17, 0.33, -2.0), body = add(STEP_L, { Root = {down = 0.24, fwd = 0.22}, Waist = {yaw = 17} }), ease = "hold" },   -- living hold (v4 P2)
		{ 0.46, r = V(0.4, 0.3, -1.35), l = V(-0.6, -0.1, 0.1), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(STEP_L, { Root = {down = 0.12, fwd = 0.12} }), ease = "out" },
		settleKey(0.72),
	})
	-- double-palm push (pulse, zero, sunfall)
	A2.PushBoth = pose(0.85, {
		{ 0, r = V(0.55, -0.45, -0.25), l = V(0.1, -0.4, -0.3), fr = "Open", fl = "Open", body = add(WIDE, { Root = {down = 0.45} }) },
		{ 0.07, r = V(0.3, 0.3, -1.9), l = V(-0.3, 0.3, -1.9), rp = FWD, lp = FWD, body = add(STEP_L, { Root = {down = 0.2, fwd = 0.3} }), ease = "snap" },
		{ 0.45, r = V(0.32, 0.28, -1.82), l = V(-0.32, 0.28, -1.82), body = add(STEP_L, { Root = {down = 0.19, fwd = 0.27} }), ease = "hold" },
		{ 0.56, r = V(0.45, 0.22, -1.25), l = V(-0.45, 0.22, -1.25), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(STEP_L, { Root = {down = 0.1, fwd = 0.15} }), ease = "out" },
		settleKey(0.82),
	})
	-- stomp / slam: both palms driven at the ground, deep squat
	A2.StompDown = pose(1.0, {
		{ 0, r = V(0.6, 0.9, -0.4), l = V(-0.6, 0.9, -0.4), fr = "Open", fl = "Open", body = add(CROUCH, { Root = {down = 0.2} }) },
		{ 0.12, r = V(0.55, -1.25, -0.55), l = V(-0.55, -1.25, -0.55), rp = DOWN, lp = DOWN,
			body = add(DEEP, { Root = {down = 1.0}, Waist = {pitch = -18} }), ease = "snap" },
		{ 0.6, r = V(0.56, -1.2, -0.52), l = V(-0.56, -1.2, -0.52), body = add(DEEP, { Root = {down = 0.95}, Waist = {pitch = -16} }), ease = "hold", shake = true },
		{ 0.72, r = V(0.6, -0.4, -0.6), l = V(-0.6, -0.4, -0.6), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(CROUCH, { Root = {down = 0.4}, Waist = {pitch = -6} }), ease = "out" },
		settleKey(0.96),
	})
	-- guard: forearms crossed in front of the face (held)
	A2.Guard = pose(4, {
		{ 0.08, r = V(0.15, 0.55, -0.9), l = V(-0.15, 0.45, -0.95), rp = V(-0.4, 0, -1), lp = V(0.4, 0, -1), fr = "Fist", fl = "Fist",
			body = add(CROUCH, { Root = {down = 0.25}, Neck = {pitch = -8} }), ease = "snap" },
		{ 3.95, ease = "hold" },
	})
	-- absorb / overdrive: open palm held out, other fist at the hip
	A2.Absorb = pose(1.0, {
		{ 0.06, r = V(0.25, 0.35, -1.4), rp = FWD, l = V(-0.6, -0.3, 0.2), fr = "Open", fl = "Fist", body = add(STEP_L, { Root = {down = 0.2} }), ease = "snap" },
		{ 0.78, r = V(0.27, 0.33, -1.34), body = add(STEP_L, { Root = {down = 0.18} }), ease = "hold" },
		settleKey(0.98),
	})
	-- sky step: lean into the burst, both palms back as thrusters
	A2.StepDash = pose(0.45, {
		{ 0.03, r = V(0.7, -0.3, 0.8), rp = BACK, l = V(-0.7, -0.3, 0.8), lp = BACK, fr = "Open", fl = "Open", body = add(CROUCH, { Waist = {pitch = -14} }), ease = "snap" },
		{ 0.3, r = V(0.68, -0.25, 0.72), l = V(-0.68, -0.25, 0.72), body = add(CROUCH, { Waist = {pitch = -11} }), ease = "hold" },
		settleKey(0.44),
	})
	-- rise: crouch, then a rising palm-jet uppercut (launcher)
	A2.Rise = pose(0.9, {
		guardKey(0),
		{ 0.08, r = V(0.5, -0.6, -0.6), rp = V(0, 1, 0), l = V(-0.7, -0.6, 0.6), lp = DOWN, fl = "Open", body = add(DEEP, { Root = {down = 0.8} }), ease = "out" },
		{ 0.18, r = V(0.15, 1.7, -0.9), body = add(STEP_L, { Root = {down = -0.2}, Waist = {pitch = 14} }), ease = "snap" },
		{ 0.55, r = V(0.17, 1.64, -0.86), body = add(STEP_L, { Root = {down = -0.18}, Waist = {pitch = 12} }), ease = "hold" },
		{ 0.66, r = V(0.4, 0.9, -0.8), l = V(-0.6, -0.2, 0.2), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(STEP_L, { Waist = {pitch = 5} }), ease = "out" },
		settleKey(0.88),
	})
	-- arms up: both palms to the sky (mantle, oath)
	A2.ArmsUp = pose(1.1, {
		guardKey(0),
		{ 0.18, r = V(0.55, 1.9, -0.2), l = V(-0.55, 1.9, -0.2), rp = V(0, 1, 0), lp = V(0, 1, 0), fr = "Open", fl = "Open",
			body = add(WIDE, { Waist = {pitch = 8}, Neck = {pitch = 14} }), ease = "out" },
		{ 0.85, r = V(0.58, 1.84, -0.24), l = V(-0.58, 1.84, -0.24), ease = "hold", shake = true },
		settleKey(1.08),
	})
	-- beam hold: the X-Burner stance held for the beam's duration
	A2.BeamHold = pose(4, {
		{ 0, r = V(0.2, 0.25, -1.92), rp = FWD, l = V(-0.8, -0.45, 0.95), lp = V(0, -0.25, 1), fr = "Open", fl = "Open",
			body = add(STEP_L, { Waist = {yaw = 14}, Root = {down = 0.32} }) },
		{ 0.08, r = V(0.2, 0.3, -2.0), body = add(STEP_L, { Waist = {yaw = 10, pitch = 6}, Root = {down = 0.25, fwd = -0.25} }), ease = "snap" },
		{ 3.95, ease = "hold", shake = true },
	})
end

-- ======================= Phase 4 (2026-11-21): combat strings - launcher, knockback ender, M2 palm string, air string, slam
-- hit flags: launch = carry the target up (juggle), air = an air-string hit (extends the juggle), slam = drive down + floor
-- bounce, fin = a finisher (gets the one fire burst; strings stay light)
do
	local A2 = M.ATTACKS
	local AIR = { RightHip = {pitch = 38}, RightKnee = {pitch = -62}, LeftHip = {pitch = 18}, LeftKnee = {pitch = -48} }
	M.AIR_BODY = AIR
	local function gEnd(t) return { t, r = GUARD_R, l = GUARD_L, rp = false, lp = false, body = {}, fr = "Fist", fl = "Fist", ease = "smooth" } end
	local function airGuard(t) return { t, r = GUARD_R, l = GUARD_L, rp = false, lp = false, body = AIR, fr = "Fist", fl = "Fist", ease = "smooth" } end
	A2.Straight.hits[1].fin = true
	A2.FlamePunch.hits[1].fin = true
	-- v4 overhaul Phase 2 (2026-11-21): every string move follows the M1 rules - anticipation, a snap that overshoots,
	-- contact HELD, a quick recoil, then a settle into guard (sEnd / airSettle). No dead holds; holds drift slightly.
	local function sEnd(t) local k = gEnd(t); k.ease = "settle"; return k end
	local function airSettle(t) local k = airGuard(t); k.ease = "settle"; return k end
	-- M1 hit 4 + hold Space: Rising Fist - drop low, a rising uppercut that carries you up with the target
	A2.RisingFist = { dur = 0.6, wIn = 0.05, wOut = { 0.45, 0.6 }, cd = 0.42,
		keys = {
			guardKey(0),
			{ 0.07, r = V(0.5, -0.7, -0.7), l = V(-0.65, -0.5, 0.5), lp = DOWN, fl = "Open", body = add(DEEP, { Root = {down = 0.7}, Waist = {pitch = -10} }), ease = "out" },
			{ 0.16, r = V(0.15, 1.75, -0.95), l = V(-0.55, -0.1, 0.2), body = add(STEP_L, { Root = {down = -0.25, fwd = 0.2}, Waist = {pitch = 16, yaw = 14}, Neck = {pitch = 10} }), ease = "snap" },
			{ 0.3, r = V(0.16, 1.7, -0.9), body = add(STEP_L, { Root = {down = -0.22, fwd = 0.18}, Waist = {pitch = 14, yaw = 12}, Neck = {pitch = 9} }), ease = "hold" },
			{ 0.38, r = V(0.35, 1.0, -0.8), l = V(-0.55, 0.2, -0.6), lp = false, fl = "Fist", body = add(STEP_L, { Root = {fwd = 0.12}, Waist = {pitch = 6, yaw = 6} }), ease = "out" },
			sEnd(0.56),
		},
		hits = { { t = 0.16, size = V(5, 7, 5), offset = CFrame.new(0.3, 0.5, -3), dmg = 6, launch = true, fin = true, side = "R" } },
		lunge = { t = 0.09, dur = 0.06, speed = 14 } }
	-- M1 hit 4 + hold S: Breaker - a wound-up full-body straight that ends the string and blasts them away (wall splat)
	A2.Breaker = { dur = 0.78, wIn = 0.06, wOut = { 0.58, 0.78 }, cd = 0.68, shake = 0.4,
		keys = {
			guardKey(0),
			{ 0.14, r = V(0.95, 0.5, 0.45), l = V(-0.5, 0.3, -1.1), body = add(CROUCH, { Waist = {yaw = -40}, Root = {down = 0.35} }), ease = "out" },
			{ 0.2, r = V(0.97, 0.5, 0.48), body = add(CROUCH, { Waist = {yaw = -42}, Root = {down = 0.37} }), ease = "hold" },              -- held anticipation
			{ 0.26, r = V(0.25, 0.25, -2.35), l = V(-0.75, 0.0, 0.35), body = add(STEP_L, { Waist = {yaw = 40, pitch = -6}, Root = {fwd = 0.7, down = 0.25} }), ease = "snap" },
			{ 0.42, r = V(0.26, 0.24, -2.27), body = add(STEP_L, { Waist = {yaw = 37, pitch = -5}, Root = {fwd = 0.66, down = 0.24} }), ease = "hold" },
			{ 0.5, r = V(0.42, 0.32, -1.55), l = V(-0.6, 0.15, -0.3), body = add(STEP_L, { Waist = {yaw = 18}, Root = {fwd = 0.4, down = 0.12} }), ease = "out" },
			sEnd(0.72),
		},
		hits = { { t = 0.26, size = V(5.5, 6, 6), offset = CFrame.new(0.3, 0, -3.4), dmg = 10, knock = 64, up = 8, heavy = true, fin = true, side = "R" } },
		lunge = { t = 0.2, dur = 0.1, speed = 30 } }
	-- M2 string (shift-lock): Palm Strike -> Twin Palm -> Flame Punch
	A2.PalmStrike = { dur = 0.52, wIn = 0.05, wOut = { 0.38, 0.52 }, cd = 0.4,
		keys = {
			guardKey(0),
			{ 0.08, r = V(0.75, 0.3, 0.2), rp = FWD, fr = "Open", body = add(CROUCH, { Waist = {yaw = -22}, Root = {down = 0.3} }), ease = "out" },
			{ 0.14, r = V(0.2, 0.35, -2.12), l = V(-0.5, -0.2, 0.05), body = add(STEP_L, { Waist = {yaw = 32}, Root = {fwd = 0.42, down = 0.2} }), ease = "snap" },
			{ 0.26, r = V(0.21, 0.34, -2.05), body = add(STEP_L, { Waist = {yaw = 30}, Root = {fwd = 0.4, down = 0.19} }), ease = "hold" },
			{ 0.32, r = V(0.45, 0.32, -1.4), rp = false, fr = "Fist", body = add(STEP_L, { Waist = {yaw = 14}, Root = {fwd = 0.24, down = 0.1} }), ease = "out" },
			sEnd(0.48),
		},
		hits = { { t = 0.14, size = V(5, 5.5, 6), offset = CFrame.new(0.3, 0, -3.2), dmg = 7, dmgAwake = 9, knock = 12, palm = true, side = "R" } },
		lunge = { t = 0.08, dur = 0.07, speed = 20 } }
	A2.TwinPalm = { dur = 0.62, wIn = 0.05, wOut = { 0.46, 0.62 }, cd = 0.48,
		keys = {
			guardKey(0),
			{ 0.1, r = V(0.6, -0.3, 0.1), l = V(-0.6, -0.3, 0.1), rp = FWD, lp = FWD, fr = "Open", fl = "Open",
				body = add(WIDE, { Root = {down = 0.45}, Waist = {pitch = -6} }), ease = "out" },
			{ 0.17, r = V(0.32, 0.3, -1.98), l = V(-0.32, 0.3, -1.98), body = add(STEP_L, { Root = {down = 0.2, fwd = 0.45}, Waist = {pitch = 4} }), ease = "snap" },
			{ 0.32, r = V(0.33, 0.29, -1.92), l = V(-0.33, 0.29, -1.92), body = add(STEP_L, { Root = {down = 0.19, fwd = 0.43}, Waist = {pitch = 3} }), ease = "hold" },
			{ 0.39, r = V(0.45, 0.25, -1.3), l = V(-0.45, 0.25, -1.3), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(STEP_L, { Root = {down = 0.1, fwd = 0.25} }), ease = "out" },
			sEnd(0.58),
		},
		hits = { { t = 0.17, size = V(6, 5.5, 6), offset = CFrame.new(0, 0, -3.3), dmg = 8, dmgAwake = 11, knock = 18, palm = true, side = "R" } },
		lunge = { t = 0.1, dur = 0.08, speed = 22 } }
	-- M1 + M2 together: Ascension - both palms jet upward under the target, you rise with it
	A2.Ascend = { dur = 0.7, wIn = 0.05, wOut = { 0.52, 0.7 }, cd = 0.5,
		keys = {
			guardKey(0),
			{ 0.07, r = V(0.45, -0.6, -0.9), l = V(-0.45, -0.6, -0.9), rp = V(0, 1, -0.3), lp = V(0, 1, -0.3), fr = "Open", fl = "Open",
				body = add(DEEP, { Root = {down = 0.75}, Waist = {pitch = -12} }), ease = "out" },
			{ 0.15, r = V(0.35, 1.62, -1.0), l = V(-0.35, 1.62, -1.0), body = add(STEP_L, { Root = {down = -0.2, fwd = 0.2}, Waist = {pitch = 14}, Neck = {pitch = 10} }), ease = "snap" },
			{ 0.36, r = V(0.37, 1.56, -0.95), l = V(-0.37, 1.56, -0.95), body = add(STEP_L, { Root = {down = -0.18, fwd = 0.18}, Waist = {pitch = 12}, Neck = {pitch = 8} }), ease = "hold" },
			{ 0.44, r = V(0.5, 0.9, -0.8), l = V(-0.5, 0.9, -0.8), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(STEP_L, { Waist = {pitch = 5} }), ease = "out" },
			sEnd(0.66),
		},
		hits = { { t = 0.15, size = V(6, 7, 6), offset = CFrame.new(0, 0.5, -3), dmg = 7, launch = true, fin = true, side = "R" } },
		lunge = { t = 0.07, dur = 0.07, speed = 18 } }
	-- air string (M1 in the air): jab, cross, hook, then an axe-handle ender that knocks them away
	A2.AirJab = { dur = 0.38, wIn = 0.04, wOut = { 0.27, 0.38 }, cd = 0.25,
		keys = { airGuard(0),
			{ 0.04, l = V(-0.6, 0.35, -0.7), body = add(AIR, { Waist = {yaw = 8} }), ease = "out" },
			{ 0.09, l = V(-0.2, 0.42, -2.08), r = V(0.42, 0.22, -0.42), body = add(AIR, { Waist = {yaw = -24} }), ease = "snap" },
			{ 0.18, l = V(-0.21, 0.41, -2.02), body = add(AIR, { Waist = {yaw = -22} }), ease = "hold" },
			{ 0.23, l = V(-0.45, 0.38, -1.3), body = add(AIR, { Waist = {yaw = -10} }), ease = "out" },
			airSettle(0.34) },
		hits = { { t = 0.09, size = V(5, 6, 5.5), offset = CFrame.new(-0.3, 0, -3), dmg = 4, air = true, side = "L" } } }
	A2.AirCross = { dur = 0.4, wIn = 0.04, wOut = { 0.29, 0.4 }, cd = 0.27,
		keys = { airGuard(0),
			{ 0.05, r = V(0.66, 0.35, -0.5), body = add(AIR, { Waist = {yaw = -12} }), ease = "out" },
			{ 0.1, r = V(0.18, 0.42, -2.12), l = V(-0.44, 0.18, -0.42), body = add(AIR, { Waist = {yaw = 34} }), ease = "snap" },
			{ 0.2, r = V(0.19, 0.41, -2.05), body = add(AIR, { Waist = {yaw = 31} }), ease = "hold" },
			{ 0.25, r = V(0.42, 0.38, -1.3), body = add(AIR, { Waist = {yaw = 14} }), ease = "out" },
			airSettle(0.36) },
		hits = { { t = 0.1, size = V(5, 6, 5.5), offset = CFrame.new(0.3, 0, -3), dmg = 4, air = true, side = "R" } } }
	A2.AirHook = { dur = 0.45, wIn = 0.05, wOut = { 0.33, 0.45 }, cd = 0.3,
		keys = { airGuard(0),
			{ 0.06, l = V(-1.18, 0.42, -0.55), body = add(AIR, { Waist = {yaw = 14} }), ease = "out" },
			{ 0.13, l = V(0.14, 0.45, -1.5), r = V(0.42, 0.22, -0.42), body = add(AIR, { Waist = {yaw = -42} }), ease = "snap" },
			{ 0.23, l = V(0.18, 0.44, -1.46), body = add(AIR, { Waist = {yaw = -39} }), ease = "hold" },
			{ 0.29, l = V(-0.35, 0.42, -1.2), body = add(AIR, { Waist = {yaw = -16} }), ease = "out" },
			airSettle(0.41) },
		hits = { { t = 0.13, size = V(6.5, 6, 5.5), offset = CFrame.new(0, 0, -3), dmg = 5, air = true, side = "L" } } }
	A2.AirAxe = { dur = 0.62, wIn = 0.05, wOut = { 0.46, 0.62 }, cd = 0.5, shake = 0.35,
		keys = { airGuard(0),
			{ 0.12, r = V(0.35, 1.7, 0.1), l = V(-0.35, 1.7, 0.1), body = add(AIR, { Waist = {pitch = 12}, Neck = {pitch = 8} }), ease = "out" },
			{ 0.16, r = V(0.36, 1.74, 0.14), l = V(-0.36, 1.74, 0.14), body = add(AIR, { Waist = {pitch = 14}, Neck = {pitch = 9} }), ease = "hold" },   -- held at the top
			{ 0.21, r = V(0.15, -0.35, -1.72), l = V(-0.15, -0.35, -1.72), body = add(AIR, { Waist = {pitch = -26} }), ease = "snap" },
			{ 0.36, r = V(0.16, -0.3, -1.66), l = V(-0.16, -0.3, -1.66), body = add(AIR, { Waist = {pitch = -23} }), ease = "hold" },
			{ 0.44, r = V(0.4, 0.2, -1.1), l = V(-0.4, 0.2, -1.1), body = add(AIR, { Waist = {pitch = -8} }), ease = "out" },
			airSettle(0.58) },
		hits = { { t = 0.21, size = V(6, 7, 6), offset = CFrame.new(0, -0.5, -3), dmg = 8, knock = 50, up = -12, heavy = true, fin = true, air = true, side = "R" } } }
	-- air M2: Meteor Slam - both fists hammered down, the target is driven into the floor and bounces once
	A2.AirSlam = { dur = 0.75, wIn = 0.05, wOut = { 0.55, 0.75 }, cd = 0.6, shake = 0.5,
		keys = { airGuard(0),
			{ 0.13, r = V(0.4, 1.8, 0.3), l = V(-0.4, 1.8, 0.3), body = add(AIR, { Waist = {pitch = 16} }), ease = "out" },
			{ 0.17, r = V(0.41, 1.84, 0.34), l = V(-0.41, 1.84, 0.34), body = add(AIR, { Waist = {pitch = 18} }), ease = "hold" },
			{ 0.22, r = V(0.2, -1.25, -1.2), l = V(-0.2, -1.25, -1.2), body = add(AIR, { Waist = {pitch = -36} }), ease = "snap" },
			{ 0.42, r = V(0.21, -1.18, -1.15), l = V(-0.21, -1.18, -1.15), body = add(AIR, { Waist = {pitch = -32} }), ease = "hold", shake = true },
			{ 0.5, r = V(0.4, -0.2, -0.9), l = V(-0.4, -0.2, -0.9), body = add(AIR, { Waist = {pitch = -12} }), ease = "out" },
			airSettle(0.7) },
		hits = { { t = 0.22, size = V(7, 8, 7), offset = CFrame.new(0, -1.5, -2.8), dmg = 10, dmgAwake = 14, slam = true, heavy = true,
			fin = true, air = true, flame = true, side = "R" } } }
	M.AIR_STRING = { "AirJab", "AirCross", "AirHook", "AirAxe" }
	M.M2_STRING = { "PalmStrike", "TwinPalm", "FlamePunch" }
	M.AIR_MAX = 6              -- gravity scaling: the juggle ends after this many air hits
end

-- v6 (2026-11-22 combat animation pass): HEAD STABILISATION. Fighters keep their eyes on the target: when the waist
-- whips a punch round, the neck turns back against it (~45% of the yaw, ~35% of the pitch), so the head leads less and
-- the hit reads as aimed. Applied to every key that turns the waist and doesn't pose the neck itself.
for _, atk in pairs(M.ATTACKS) do
	for _, k in ipairs(atk.keys or {}) do
		local b = k.body
		local w = b and b.Waist
		if w and not b.Neck and ((w.yaw or 0) ~= 0 or (w.pitch or 0) ~= 0) then
			b.Neck = { yaw = -0.45 * (w.yaw or 0), pitch = -0.35 * (w.pitch or 0) }
		end
	end
end


-- ======================= 2026-11-23: poses rebuilt for the flame-card moves (user: "adjust all animations to fit the new fire
-- design so nothing looks clunky"). Every charge ends in the pose its move starts from; both palms really point where they fire;
-- the cutscene poses (Awaken, UltSeq) are here too. Finger poses: Wave (rolling), ClenchSeq (one finger at a time), Seal, Half.
do
	local A2 = M.ATTACKS
	local UP = V(0, 1, 0)
	local function pose(dur, keys, wIn) return { dur = dur, wIn = wIn or 0.1, wOut = { math.max(0.05, dur - 0.22), dur }, cd = 0.5, keys = keys } end
	local function K(t, ease, p) p[1] = t; p.ease = ease; return p end
	local FIST_R, FIST_L = V(0.95, 0.12, 0.72), V(-0.32, 0.32, -1.65)
	local COCK = add(CROUCH, { Waist = {yaw = -34, pitch = -5}, Root = {down = 0.42} })
	A2.ChargeFist = pose(4, {
		guardKey(0),
		K(0.26, "out", { r = FIST_R, l = FIST_L, lp = FWD, fr = "Fist", fl = "Open", body = COCK }),
		K(1.4, "smooth", { r = FIST_R + V(0.06, -0.06, 0.12), l = FIST_L + V(0, 0.04, -0.08), body = add(COCK, { Waist = {yaw = -5}, Root = {down = 0.12} }) }),
		K(3.95, "hold", { shake = true }),
	})
	A2.Axle.keys[1] = K(0, nil, { r = FIST_R, l = FIST_L, lp = FWD, fr = "Fist", fl = "Open", body = COCK })
	A2.Axle.wIn = 0.02
	A2.NovaFist.keys[1] = K(0, nil, { r = FIST_R, l = FIST_L, lp = FWD, fr = "Fist", fl = "Open", body = COCK })
	A2.NovaFist.wIn = 0.02
	-- X-Burner / cannon: gather both palms at the hip, then one palm forward and one straight back (the two-way stance)
	local TW_R, TW_L = V(0.25, 0.28, -1.75), V(-0.62, -0.02, 1.2)
	local TWB = add(STEP_L, { Waist = {yaw = 16}, Root = {down = 0.34} })
	A2.ChargeFwd = pose(4, {
		guardKey(0),
		K(0.16, "out", { r = V(0.5, -0.35, -0.35), l = V(-0.45, -0.35, -0.3), rp = V(-0.8, 0.5, -0.2), lp = V(0.8, 0.5, -0.2), fr = "Half", fl = "Half", body = add(CROUCH, { Root = {down = 0.25}, Waist = {pitch = -8} }) }),
		K(0.42, "settle", { r = TW_R, l = TW_L, rp = FWD, lp = BACK, fr = "Open", fl = "Open", body = TWB }),
		K(1.6, "smooth", { r = TW_R + V(0, 0.03, -0.1), l = TW_L + V(0, 0.02, 0.1), body = add(TWB, { Root = {down = 0.08} }) }),
		K(3.95, "hold", { shake = true }),
	})
	A2.BeamHold = pose(4, {
		K(0, nil, { r = TW_R, l = TW_L, rp = FWD, lp = BACK, fr = "Open", fl = "Open", body = TWB }),
		K(0.09, "snap", { r = V(0.22, 0.34, -2.05), l = V(-0.6, 0.08, 1.5), body = add(STEP_L, { Waist = {yaw = 12, pitch = 5}, Root = {down = 0.3, fwd = -0.12} }) }),
		K(0.5, "smooth", { r = V(0.22, 0.32, -2.0), l = V(-0.6, 0.04, 1.46), body = add(STEP_L, { Waist = {yaw = 14, pitch = 3}, Root = {down = 0.36, fwd = -0.05} }) }),
		K(3.95, "hold", { shake = true }),
	}, 0.02)
	A2.PalmShot.keys[1] = K(0, nil, { r = TW_R, l = TW_L, rp = FWD, lp = BACK, fr = "Open", fl = "Open", body = TWB })
	-- XX-Burner: arms crossed at the wrists (the X), then both palms thrown forward
	local CX = add(WIDE, { Root = {down = 0.34}, Neck = {pitch = -8} })
	A2.ChargeX = pose(4, {
		guardKey(0),
		K(0.3, "out", { r = V(-0.22, 0.55, -1.1), l = V(0.22, 0.48, -1.18), rp = V(-0.4, 0.25, -1), lp = V(0.4, 0.25, -1), fr = "Half", fl = "Half", body = CX }),
		K(1.6, "smooth", { r = V(-0.26, 0.6, -1.02), l = V(0.26, 0.53, -1.1), body = add(CX, { Root = {down = 0.12}, Waist = {pitch = -6} }) }),
		K(3.95, "hold", { shake = true }),
	})
	A2.BeamBoth = pose(4, {
		K(0, nil, { r = V(-0.24, 0.58, -1.05), l = V(0.24, 0.5, -1.12), rp = V(-0.4, 0.25, -1), lp = V(0.4, 0.25, -1), fr = "Half", fl = "Half", body = CX }),
		K(0.1, "snap", { r = V(0.42, 0.36, -2.1), l = V(-0.42, 0.36, -2.1), rp = V(-0.12, 0, -1), lp = V(0.12, 0, -1), fr = "Open", fl = "Open", body = add(STEP_L, { Root = {down = 0.3, fwd = 0.1}, Waist = {pitch = 5} }) }),
		K(0.5, "smooth", { r = V(0.42, 0.34, -2.02), l = V(-0.42, 0.34, -2.02), body = add(STEP_L, { Root = {down = 0.38, fwd = -0.1}, Waist = {pitch = 2} }) }),
		K(3.95, "hold", { shake = true }),
	}, 0.02)
	-- Zero Point: the hand seal (fingertips together before the face), then the seal thrust out
	A2.ChargeSeal = pose(4, {
		guardKey(0),
		K(0.3, "out", { r = V(0.16, 0.42, -1.15), l = V(-0.16, 0.42, -1.15), rp = V(-0.75, 0.1, -0.65), lp = V(0.75, 0.1, -0.65), fr = "Seal", fl = "Seal", body = { Neck = {pitch = -8}, Root = {down = 0.12} } }),
		K(3.95, "hold", { shake = true }),
	})
	A2.ZeroPush = pose(1.0, {
		K(0, nil, { r = V(0.16, 0.42, -1.15), l = V(-0.16, 0.42, -1.15), rp = V(-0.75, 0.1, -0.65), lp = V(0.75, 0.1, -0.65), fr = "Seal", fl = "Seal", body = { Neck = {pitch = -8}, Root = {down = 0.12} } }),
		K(0.1, "snap", { r = V(0.2, 0.42, -2.0), l = V(-0.2, 0.42, -2.0), rp = FWD, lp = FWD, fr = "Open", fl = "Open", body = add(STEP_L, { Root = {down = 0.22, fwd = 0.3} }) }),
		K(0.6, "hold", { r = V(0.22, 0.4, -1.94), l = V(-0.22, 0.4, -1.94), body = add(STEP_L, { Root = {down = 0.2, fwd = 0.27} }) }),
		settleKey(0.95),
	}, 0.02)
	-- Zero Point Revised: one palm out, the other hand turned in behind it - the fire is taken in, not blocked
	A2.Absorb = pose(1.05, {
		guardKey(0),
		K(0.12, "snap", { r = V(0.12, 0.5, -1.65), rp = FWD, l = V(-0.12, 0.2, -1.05), lp = BACK, fr = "Open", fl = "Half", body = add(STEP_L, { Root = {down = 0.2}, Neck = {pitch = -6} }) }),
		K(0.82, "smooth", { r = V(0.12, 0.48, -1.5), l = V(-0.12, 0.22, -0.95), body = add(STEP_L, { Root = {down = 0.26} }) }),
		settleKey(1.02),
	})
	-- Sky Harmony: palms face each other round the flame, then thrown wide
	A2.ChargePulse = pose(4, {
		guardKey(0),
		K(0.28, "out", { r = V(0.42, 0.12, -1.1), l = V(-0.42, 0.12, -1.1), rp = V(-1, 0, 0), lp = V(1, 0, 0), fr = "Half", fl = "Half", body = add(CROUCH, { Root = {down = 0.22}, Neck = {pitch = -10} }) }),
		K(1.5, "smooth", { r = V(0.3, 0.14, -1.06), l = V(-0.3, 0.14, -1.06) }),
		K(3.95, "hold", { shake = true }),
	})
	A2.PulsePush = pose(0.9, {
		K(0, nil, { r = V(0.32, 0.14, -1.06), l = V(-0.32, 0.14, -1.06), rp = V(-1, 0, 0), lp = V(1, 0, 0), fr = "Half", fl = "Half", body = add(CROUCH, { Root = {down = 0.22} }) }),
		K(0.1, "snap", { r = V(1.75, 0.35, -0.75), l = V(-1.75, 0.35, -0.75), rp = V(1, 0, -0.5), lp = V(-1, 0, -0.5), fr = "Open", fl = "Open", body = add(WIDE, { Waist = {pitch = 12}, Neck = {pitch = 8}, Root = {down = 0.02} }) }),
		K(0.5, "hold", { r = V(1.7, 0.3, -0.75), l = V(-1.7, 0.3, -0.75), body = add(WIDE, { Waist = {pitch = 9}, Neck = {pitch = 6}, Root = {down = 0.06} }) }),
		settleKey(0.88),
	}, 0.02)
	-- risers: coiled low, fist by the hip
	local LOW = add(DEEP, { Root = {down = 0.75}, Waist = {yaw = -18, pitch = -12} })
	A2.ChargeUpper = pose(4, {
		guardKey(0),
		K(0.28, "out", { r = V(0.6, -0.9, -0.15), l = V(-0.55, 0.15, -1.1), lp = DOWN, fr = "Fist", fl = "Open", body = LOW }),
		K(3.95, "hold", { shake = true }),
	})
	A2.Rise.keys[1] = K(0, nil, { r = V(0.6, -0.9, -0.15), l = V(-0.55, 0.15, -1.1), lp = DOWN, fr = "Fist", fl = "Open", body = LOW })
	-- slams: both palms gather overhead
	local OVER = add(WIDE, { Waist = {pitch = 10}, Neck = {pitch = 10}, Root = {down = -0.05} })
	A2.ChargeUp = pose(4, {
		guardKey(0),
		K(0.3, "out", { r = V(0.42, 1.85, -0.35), l = V(-0.42, 1.85, -0.35), rp = V(-0.6, 0.6, -0.3), lp = V(0.6, 0.6, -0.3), fr = "Half", fl = "Half", body = OVER }),
		K(3.95, "hold", { shake = true }),
	})
	A2.StompDown.keys[1] = K(0, nil, { r = V(0.42, 1.85, -0.35), l = V(-0.42, 1.85, -0.35), fr = "Half", fl = "Half", body = OVER })
	A2.ChargeBoth = pose(4, {
		guardKey(0),
		K(0.26, "out", { r = V(1.15, -0.1, -0.75), l = V(-1.15, -0.1, -0.75), rp = FWD, lp = FWD, fr = "Open", fl = "Open", body = add(WIDE, { Root = {down = 0.25} }) }),
		K(3.95, "hold", { shake = true }),
	})
	A2.Volley.keys[1] = K(0, nil, { r = V(1.15, -0.1, -0.75), l = V(-1.15, -0.1, -0.75), rp = FWD, lp = FWD, fr = "Open", fl = "Open", body = add(WIDE, { Root = {down = 0.25} }) })
	-- Sky Mantle: the cape is swept across the body and flung out
	A2.MantleSwing = pose(1.0, {
		guardKey(0),
		K(0.16, "out", { r = V(-0.55, 0.55, -0.8), rp = BACK, l = V(-0.8, -0.3, 0.2), fr = "Half", fl = "Fist", body = add(CROUCH, { Waist = {yaw = 26}, Root = {down = 0.2} }) }),
		K(0.3, "snap", { r = V(1.85, 0.55, -0.35), rp = V(0.6, 0, -0.8), l = V(-0.8, -0.35, 0.3), fr = "Open", body = add(WIDE, { Waist = {yaw = -24}, Root = {down = 0.08} }) }),
		K(0.66, "hold", { r = V(1.8, 0.5, -0.35), body = add(WIDE, { Waist = {yaw = -20} }) }),
		settleKey(0.98),
	})
	-- Cambio Forma: the fist is raised, closed one finger at a time, and driven down
	A2.FormShift = pose(1.25, {
		guardKey(0),
		K(0.16, "out", { r = V(0.28, 0.62, -1.15), rp = BACK, l = V(-0.05, 0.1, -0.95), lp = V(0.4, 0.6, -0.5), fr = "Open", fl = "Half", body = { Neck = {pitch = -4} } }),
		K(0.2, nil, { fr = "ClenchSeq" }),
		K(0.62, "hold", { fr = "ClenchSeq" }),
		K(0.74, "snap", { r = V(0.6, -0.35, -1.15), rp = false, l = V(-0.6, -0.35, -1.15), lp = false, fr = "Fist", fl = "Fist", body = add(WIDE, { Root = {down = 0.45}, Waist = {pitch = -8} }) }),
		K(1.0, "hold", { body = add(WIDE, { Root = {down = 0.42}, Waist = {pitch = -6} }) }),
		settleKey(1.23),
	})
	-- Oath Flame: fist over the heart, head bowed, then raised to the sky
	A2.OathPose = pose(1.5, {
		guardKey(0),
		K(0.2, "out", { r = V(-0.18, 0.28, -0.72), rp = BACK, l = V(-0.9, -0.95, 0.05), fr = "Fist", fl = "Fist", body = { Neck = {pitch = -18}, Waist = {pitch = -5} } }),
		K(0.55, "hold", {}),
		K(0.68, "snap", { r = V(0.4, 1.95, -0.25), rp = false, body = add(WIDE, { Waist = {pitch = 10}, Neck = {pitch = 16}, Root = {down = -0.08} }) }),
		K(1.2, "hold", { r = V(0.42, 1.9, -0.28), shake = true }),
		settleKey(1.48),
	})

	-- X-Cannon (canon: "from the hand with the other hand on the arm")
	local GR, GL = V(0.28, 0.4, -1.55), V(0.05, 0.22, -0.95)
	local GB = add(STEP_L, { Waist = {yaw = 20}, Root = {down = 0.32} })
	A2.ChargeGrip = pose(4, {
		guardKey(0),
		K(0.26, "out", { r = GR, rp = FWD, l = GL, lp = V(0.8, 0.2, -0.4), fr = "Open", fl = "Half", body = GB }),
		K(3.95, "hold", { shake = true }),
	})
	A2.CannonGrip = pose(1.0, {
		K(0, nil, { r = GR, rp = FWD, l = GL, lp = V(0.8, 0.2, -0.4), fr = "Open", fl = "Half", body = GB }),
		K(0.06, "snap", { r = V(0.24, 0.46, -2.0), l = V(0.06, 0.3, -1.3), body = add(STEP_L, { Waist = {yaw = 14, pitch = 8}, Root = {down = 0.28, fwd = -0.2} }) }),
		K(0.26, "out", { r = GR, l = GL, body = GB }),
		K(0.33, "snap", { r = V(0.24, 0.46, -2.0), l = V(0.06, 0.3, -1.3), body = add(STEP_L, { Waist = {yaw = 14, pitch = 8}, Root = {down = 0.28, fwd = -0.25} }) }),
		K(0.6, "hold", {}),
		settleKey(0.96),
	}, 0.02)
	-- ---------------------------------------------------------------- CUTSCENES
	local HANG_R, HANG_L = V(0.85, -0.85, -0.25), V(-0.85, -0.85, -0.25)
	local AIRL = { RightHip = {pitch = 22}, RightKnee = {pitch = -40}, LeftHip = {pitch = 6}, LeftKnee = {pitch = -22} }
	-- AWAKENING (6.9 s): the hands are shown -> the flame bullet strikes the brow (1.95) -> falls (3.1) -> the fire sputters ->
	-- thrust off the ground on the palms (4.55) -> floats -> lands (5.6) -> the new gauntlets are shown and clenched
	A2.Awaken = { dur = 6.9, wIn = 0.2, wOut = { 6.6, 6.9 }, cd = 7, keys = {
		{ 0, r = HANG_R, l = HANG_L, body = {}, fr = "Relax", fl = "Relax" },
		{ 0.4, r = V(0.42, 0.3, -1.2), rp = V(-0.25, 0.75, 0.6), fr = "Wave", body = { Neck = {pitch = -12} }, ease = "smooth" },
		{ 1.2, r = V(0.42, 0.34, -1.2), fr = "Wave", ease = "hold" },
		{ 1.5, r = HANG_R, rp = false, fr = "Relax", body = { Neck = {pitch = 2} }, ease = "smooth" },                            -- looks up
		{ 1.93, body = { Neck = {pitch = 3} }, ease = "hold" },
		{ 2.02, r = V(1.15, -0.35, -0.75), l = V(-1.15, -0.35, -0.75), fr = "Open", fl = "Open", body = { Neck = {pitch = 34}, Waist = {pitch = 20}, Root = {fwd = -0.25, pitch = 6}, RightKnee = {pitch = -14}, RightHip = {pitch = 10} }, ease = "snap" },
		{ 2.5, r = V(1.25, -0.2, -0.85), l = V(-1.25, -0.2, -0.85), fr = "Relax", fl = "Relax", body = { Neck = {pitch = 26}, Waist = {pitch = 16}, Root = {fwd = -0.6, pitch = 18, down = 0.1}, RightKnee = {pitch = -24}, RightHip = {pitch = 14}, LeftKnee = {pitch = -18} }, ease = "smooth" },
		{ 3.1, r = V(1.65, 0.35, -0.2), l = V(-1.6, 0.1, -0.15), body = { Neck = {pitch = 6}, Waist = {pitch = 2}, Root = {fwd = -1.6, pitch = 86, down = 1.45}, RightKnee = {pitch = -16}, RightHip = {pitch = 10}, LeftKnee = {pitch = -4} }, ease = "fall" },
		{ 3.22, body = { Neck = {pitch = 12}, Root = {fwd = -1.6, pitch = 80, down = 1.25}, RightKnee = {pitch = -22}, RightHip = {pitch = 16}, LeftKnee = {pitch = -10}, LeftHip = {pitch = 6} }, ease = "out" },
		{ 3.36, r = V(1.6, 0.3, 0.1), l = V(-1.55, 0.05, 0.1), body = { Neck = {pitch = 2}, Root = {fwd = -1.6, pitch = 88, down = 1.5}, RightKnee = {pitch = -12}, RightHip = {pitch = 8}, LeftKnee = {pitch = -2} }, ease = "smooth" },
		{ 3.95, fr = "Wave", ease = "hold" },
		{ 4.3, fr = "Fist", fl = "Fist", body = { Neck = {pitch = -6}, Root = {fwd = -1.6, pitch = 86, down = 1.45}, RightKnee = {pitch = -30}, RightHip = {pitch = 22}, LeftKnee = {pitch = -20}, LeftHip = {pitch = 14} }, ease = "smooth" },
		{ 4.52, r = V(0.95, -0.75, 0.75), l = V(-0.95, -0.75, 0.75), rp = V(0, -0.2, 1), lp = V(0, -0.2, 1), fr = "Open", fl = "Open", ease = "out", shake = true },          -- palms set against the ground
		{ 4.72, r = V(0.95, -1.05, 0.6), l = V(-0.95, -1.05, 0.6), rp = V(0, -1, 0.2), lp = V(0, -1, 0.2), body = add(AIRL, { Neck = {pitch = 20}, Waist = {pitch = 18}, Root = {fwd = -0.5, pitch = 22, down = -1.2} }), ease = "snap" },
		{ 5.0, r = V(1.05, -0.95, 0.05), l = V(-1.05, -0.95, 0.05), rp = DOWN, lp = DOWN, body = add(AIRL, { Neck = {pitch = 14}, Waist = {pitch = 10}, Root = {pitch = -4, down = -1.9} }), ease = "out" },
		{ 5.4, body = add(AIRL, { Neck = {pitch = 4}, Waist = {pitch = 4}, Root = {pitch = -2, down = -1.75} }), ease = "smooth", shake = true },
		{ 5.66, r = V(0.8, -0.6, -0.4), l = V(-0.8, -0.6, -0.4), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(DEEP, { Root = {down = 0.6}, Waist = {pitch = -10}, Neck = {pitch = -8} }), ease = "fall" },
		{ 5.95, r = V(0.36, 0.58, -1.15), rp = BACK, fr = "Open", body = { Root = {down = 0.05}, Neck = {pitch = -4} }, ease = "smooth" },
		{ 6.1, fr = "ClenchSeq", ease = "hold" }, { 6.5, fr = "ClenchSeq", ease = "hold" },
		{ 6.85, r = GUARD_R, l = GUARD_L, rp = false, fr = "Fist", body = {}, ease = "smooth" },
	} }
	-- ULTIMATE (7.6 s): the fingers roll and close one by one -> every flame goes out, stillness -> a blue spark lands on the hand
	-- and runs finger to finger, hand to hand -> the arms cross in the X -> thrown open (5.0)
	A2.UltSeq = { dur = 7.6, wIn = 0.25, wOut = { 7.3, 7.6 }, cd = 8, keys = {
		{ 0, r = HANG_R, l = HANG_L, body = {}, fr = "Relax", fl = "Relax" },
		{ 0.5, r = V(0.32, 0.66, -1.12), rp = V(-0.1, 0.15, 1), fr = "Wave", body = { Neck = {pitch = -6} }, ease = "smooth" },
		{ 1.75, r = V(0.32, 0.7, -1.1), fr = "Wave", ease = "hold" },
		{ 1.8, fr = "ClenchSeq" }, { 2.35, r = V(0.3, 0.68, -1.08), fr = "ClenchSeq", ease = "hold", shake = true },
		{ 2.75, r = HANG_R, rp = false, fr = "Relax", body = { Neck = {pitch = -24}, Waist = {pitch = -6} }, ease = "smooth" },                     -- head bowed, arms down
		{ 3.45, body = { Neck = {pitch = -26}, Waist = {pitch = -7} }, ease = "hold" },
		{ 3.95, r = V(0.34, 0.45, -1.2), rp = V(-0.1, 0.5, 0.9), fr = "Half", body = { Neck = {pitch = -12}, Waist = {pitch = -2} }, ease = "smooth" },
		{ 4.3, l = V(-0.34, 0.45, -1.2), lp = V(0.1, 0.5, 0.9), fl = "Half", fr = "Wave", ease = "smooth" },
		{ 4.62, r = V(-0.3, 0.62, -0.92), l = V(0.3, 0.56, -1.0), rp = false, lp = false, fr = "Fist", fl = "Fist", body = add(CROUCH, { Root = {down = 0.4}, Waist = {pitch = -14}, Neck = {pitch = -12} }), ease = "out" },
		{ 4.98, r = V(-0.34, 0.64, -0.88), l = V(0.34, 0.58, -0.95), body = add(CROUCH, { Root = {down = 0.5}, Waist = {pitch = -18}, Neck = {pitch = -14} }), ease = "hold", shake = true },
		{ 5.1, r = V(1.6, 0.85, 0.15), l = V(-1.6, 0.85, 0.15), rp = V(0.5, 0.3, -0.8), lp = V(-0.5, 0.3, -0.8), fr = "Open", fl = "Open", body = add(AIRL, { Waist = {pitch = 22}, Neck = {pitch = 16}, Root = {down = -1.1} }), ease = "snap" },
		{ 6.2, r = V(1.5, 0.6, 0.0), l = V(-1.5, 0.6, 0.0), body = add(AIRL, { Waist = {pitch = 12}, Neck = {pitch = 6}, Root = {down = -1.5} }), ease = "smooth" },
		{ 6.55, r = V(0.8, -0.6, -0.4), l = V(-0.8, -0.6, -0.4), rp = false, lp = false, fr = "Half", fl = "Half", body = add(CROUCH, { Root = {down = 0.3} }), ease = "fall" },
		{ 6.85, r = V(0.4, 0.3, -1.25), l = V(-0.4, 0.3, -1.25), rp = UP, lp = UP, fr = "Wave", fl = "Wave", body = { Neck = {pitch = -10} }, ease = "smooth" },
		{ 7.15, fr = "ClenchSeq", fl = "ClenchSeq", ease = "hold" }, { 7.35, fr = "Fist", fl = "Fist", ease = "hold" },
		{ 7.58, r = GUARD_R, l = GUARD_L, rp = false, lp = false, body = {}, ease = "smooth" },
	} }
end

return M
