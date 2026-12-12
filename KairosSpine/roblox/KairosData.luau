-- KairosData (ReplicatedStorage.Kairos.Data): every number of the Kairos Spine, shared by server and client.
-- The Kairos Spine is an original take on a time-slow implant (studied from Cyberpunk: Edgerunners, see Obsidian):
-- an artificial second spine. E = KAIROS BURST: your time runs ahead of everyone else's.
local D = {}
D.KEY, D.PAD = Enum.KeyCode.E, Enum.KeyCode.ButtonX

-- the burst
D.SYNC_MAX = 100       -- "sync" = how long the spine can hold the burst
D.SYNC_DRAIN = 6.5     -- per second while bursting (~15 s from full; halved 2026-11-26, user: 2x longer)
D.SYNC_REFILL = 22     -- per second, once the recovery wait is over
D.RECOVERY = 3         -- seconds after a burst before sync refills and before it can burst again
D.MIN_SYNC = 15        -- needed to start a burst
D.SPEED = { 58, 86 }   -- your WalkSpeed during the burst: from, to (it builds up over the burst)
D.OTHERS_SPEED = 0.4   -- everyone else's WalkSpeed while a burst is on: all but frozen
D.OTHERS_JUMP = 0

-- strain: "spinal burn". Bursts heat the spine; back-to-back bursts heat it fast.
D.STRAIN_RATE = 5.5    -- per second while bursting (one full 15 s burst: ~85, tremors but no blackout; halved 2026-11-26)
D.STRAIN_KICK = 11     -- added (over STRAIN_KICK / KICK_RATE s, so the bar visibly fills) when a burst starts within RECHAIN seconds of the last one ENDING (two full bursts back to back = blackout)
D.RECHAIN = 6
D.KICK_RATE = 8        -- per second: the kick fills in, it never jumps the bar straight past 100
D.STRAIN_COOL = 4      -- per second when not bursting, starting COOL_WAIT seconds after a burst ends
D.COOL_WAIT = 2
D.STRAIN_WARN = 65     -- tremors, overheating glow, shaking camera
D.BLACKOUT = 100       -- you black out: the burst cuts, you collapse
D.BLACKOUT_TIME = 3.2
D.STRAIN_AFTER = 55    -- strain left after waking up

-- the first burst of each life plays the installation cutscene (the player's own character): "first" / "always" / "never"
D.CUTSCENE = "never" -- an implant: no install scene; equipping flashes the X-ray instead
D.INTRO = 4.8          -- seconds; the player is rooted for this long

-- the activation, every burst (your camera only), shown like David's on a Roblox body: a red muscle X-ray of the back,
-- the spine lighting cyan, the skeleton, a white flash, the whole skeleton and skull in green, black, then the world
-- stops. The player is rooted and sync/strain hold until WORLD.
D.ACT = { MUSCLE = 0.22, SPINE = 0.5, BONES = 0.78, GREEN = 0.84, BLACK = 1.14, WORLD = 1.24 }
D.ACT_FACE = D.ACT.SPINE -- the real implant lights neck to tail over this long (everyone sees it)
D.ACT_WORLD = D.ACT.WORLD

-- cyberpsychosis: go into SPINAL BURN (strain >= STRAIN_WARN) PSYCHO_BURNS times without the strain cooling below
-- PSYCHO_RESET in between, and the spine takes over: a burst you cannot stop for PSYCHO_TIME, then a long blackout
D.PSYCHO_BURNS = 3
D.PSYCHO_RESET = 25
D.PSYCHO_TIME = 10
D.PSYCHO_BLACKOUT = 6

-- after-images (every client draws them for every bursting player)
-- one every `step` studs moved; they hang in the air while the owner (or you) is bursting, then go oldest first
D.GHOST = { step = 1.8, minGap = 0.02, alpha = 0.42, alphaOld = 0.82, taper = 70, fade = 0.5, stagger = 0.012, pool = 90 }
function D.ghostHue(n) local x = 0.5 - 0.5 * math.cos(n * 0.16) return 0.33 + 0.57 * x end -- green .. pink and back

-- the implant on the back: 11 segments from the base of the neck to the lower back, offsets in UpperTorso space
-- (x, y = up from the UpperTorso centre, z = out of the back), s = size scale. Lower ones weld to the LowerTorso.
-- Proportioned like a compact spinal implant (2026-11-26): it sits on the upper and middle back, from the base of the neck down
-- to about the bottom of the shoulder blades' reach, slim and close-set, not the whole back.
D.SCALE = 0.55   -- every piece's size (the Blender pieces are 1.0)
D.COUNT = 9      -- segments
D.SPAN = 1.55    -- studs from the first segment to the last (default R15 avatar)
D.SEGMENTS = {}
for i = 0, D.COUNT - 1 do
	local t = i / (D.COUNT - 1)
	local zb = 3.95 - D.SPAN * t -- from the top of the UpperTorso (base of the neck) down the upper back (make_kairos_v3.py)
	local yb = -0.5 - 0.035 * math.sin(math.pi * t)
	D.SEGMENTS[i + 1] = { y = zb - 3.2, z = -yb, s = D.SCALE * (1 - 0.25 * math.abs(t - 0.4) / 0.6) }
end
D.MODULES = { { seg = 3, x = -0.3, rot = -8 }, { seg = 7, x = 0.3, rot = 8 } } -- off centre: upper left, lower right
D.COLORS = {
	idle = Color3.fromRGB(40, 200, 120), burst = Color3.fromRGB(90, 255, 170), hot = Color3.fromRGB(255, 120, 40), burn = Color3.fromRGB(255, 40, 30),
	conduit = Color3.fromRGB(70, 255, 160), wire = Color3.fromRGB(14, 14, 16),
}
D.SOUNDS = {
	on = 9120059060, heartbeat = 2936916615, off = 9119378273, clank = 9119559518, spark = 9113542363, servo = 9118654761, gasp = 9125572450, thud = 9113480915,
	alarm = 90279464325430, ring = 104870956904213, crackle = 106390294846250, glitch = 119121567196332, scream = 6038167027,
}
return D
