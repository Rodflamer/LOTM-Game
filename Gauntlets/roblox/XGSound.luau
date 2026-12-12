-- ReplicatedStorage.EmberGauntlets.XGSound (2026-11-23): every X-Gloves sound, client side.
-- User: "revamp sfx for all the moves and flight and make them sound fluid and play when appropriate".
-- * Sounds play off the same FX events that draw the VFX, so ear and eye land on the same beat (the server's 10 shared
--   clips are off: playAt in EmberGauntletsServer returns nil).
-- * Every clip was MEASURED in Play (PlaybackLoudness): its start skips the silence at its head (the old Jet had 1.2 s of
--   it, the old Ignite 0.28 s) and its volume is levelled by its peak, so roles mix evenly.
-- * Loops fade in and out, charges climb in pitch as they fill, flight follows the real speed.
local Players, RunService, Tween = game:GetService("Players"), game:GetService("RunService"), game:GetService("TweenService")
local ROOT = script.Parent
local M = {}
-- role -> variants { id, start (s of head silence to skip), peak loudness }
local BANK = {
	ignite = { { 9114447022, 0.28, 116 }, { 100453569471578, 0.07, 577 }, { 103911273184692, 0.26, 407 } },
	burst = { { 88150772224918, 0.04, 534 }, { 71835143192892, 0.04, 475 }, { 9125616715, 0.02, 174 } },
	lick = { { 9114463208, 0.26, 163 }, { 9114463219, 0.32, 175 } },
	puff = { { 90859028474173, 0, 121 }, { 99265113726181, 0.28, 352 } },
	whomp = { { 9120696702, 0.64, 384 } },
	boom = { { 93530870983093, 0, 494 }, { 9125484367, 0.02, 389 } },
	sub = { { 1837830050, 0, 428 } },
	bang = { { 9114362114, 0, 148 }, { 9114361853, 0, 114 } },
	rumble = { { 1835337001, 0.17, 147 } },
	dash = { { 9120715547, 0.39, 304 }, { 9113080773, 0.45, 218 }, { 9114374973, 0.32, 224 } },
	swing = { { 132239386768492, 0.04, 540 } },
	swish = { { 9120715547, 0.42, 304 }, { 9114374973, 0.34, 224 } },
	pass = { { 9125404581, 0.17, 75 }, { 9119417993, 0.5, 132 } },
	zip = { { 9119467870, 0.26, 115 } },
	hit = { { 132504023010884, 0, 458 }, { 79476956608476, 0, 393 }, { 96359585058783, 0.04, 664 } },
	heavy = { { 82235785832022, 0, 772 }, { 72849255100295, 0.09, 926 } },
	slam = { { 74149238738530, 0.02, 280 }, { 115163143171771, 0, 635 } },
	rocks = { { 1741599172, 0.02, 401 }, { 9116327452, 0.58, 121 } },
	icecrack = { { 9114858583, 0.19, 388 }, { 9114858588, 0.39, 393 } },
	iceform = { { 80536376961252, 0, 131 } },
	shatter = { { 5859341051, 0, 348 }, { 77180791455569, 0.02, 92 } },
	suck = { { 9118840222, 0.4, 377 } },
	guard = { { 126809328894734, 0.13, 253 } },
	block = { { 9119074309, 0.11, 423 }, { 85804143195525, 0, 759 } },
	parry = { { 9116653976, 0, 482 } },
	chime = { { 9114369623, 0.17, 95 } },
	douse = { { 9118884046, 0.88, 241 }, { 9118884310, 0.75, 108 } },
	cape = { { 9113819190, 0.07, 249 }, { 9113819689, 0.04, 196 } },
	spin = { { 9120061288, 0.13, 472 } },
	charge = { { 87894569924328, 0, 136 } },
	-- loops
	beamL = { { 9065033389, 0, 536 } },
	jetL = { { 111725129353875, 0, 459 } },
	windL = { { 88113568272089, 0, 210 } },
	crackleL = { { 126691995859099, 0, 206 } },
	humL = { { 9125566550, 0, 150 } },
}
local group = Instance.new("SoundGroup"); group.Name = "XGSfx"; group.Volume = 1
local comp = Instance.new("CompressorSoundEffect"); comp.Threshold = -16; comp.Ratio = 4; comp.Attack = 0.01; comp.Release = 0.18
comp.GainMakeup = 2; comp.Parent = group
group.Parent = game:GetService("SoundService")
local folder = workspace:FindFirstChild("XGlovesFX") or workspace
local rng = Random.new()
local lastPick, lastAt, voices = {}, setmetatable({}, { __mode = "k" }), 0

local function host(where)          -- a part / attachment, or a world position (a small anchored carrier)
	if typeof(where) == "Instance" then return where end
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Position = where; p.Parent = folder
	return p, true
end
local function make(role, where, o)
	local list = BANK[role]; if not (list and where) then return end
	local i = rng:NextInteger(1, #list)
	if #list > 1 and i == lastPick[role] then i = i % #list + 1 end
	lastPick[role] = i
	local b = list[i]
	local parent, own = host(where)
	local s = Instance.new("Sound")
	s.Name = "XG_" .. role; s.SoundId = "rbxassetid://" .. b[1]; s.SoundGroup = group
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 14; s.RollOffMaxDistance = o.far or 180
	s.PlaybackSpeed = (o.p or 1) * (o.loop and 1 or rng:NextNumber(0.96, 1.05))
	local vol = math.clamp((o.v or 0.5) * math.clamp(340 / b[3], 0.5, 2.6), 0, 2)
	s.Looped = o.loop == true
	s.Parent = parent
	return s, vol, b[2], own and parent
end
local function drop(s, part) if part then part:Destroy() else s:Destroy() end end
local function fadeOut(s, part, t)
	local tw = Tween:Create(s, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0 })
	tw:Play(); task.delay(t + 0.02, drop, s, part)
end
-- one shot. o = { v volume, p pitch, d delay, cut = stop after this long, out = fade length, fin = fade in, far }
local function play(role, where, o)
	o = o or {}
	if (o.d or 0) > 0.01 then local d = o.d; local o2 = table.clone(o); o2.d = nil; task.delay(d, play, role, where, o2); return end
	if typeof(where) == "Instance" and not where:IsDescendantOf(workspace) then return end
	local now = os.clock()
	local seen = lastAt[where] or {}
	if voices > 40 or (seen[role] and now - seen[role] < 0.03) then return end       -- the same clip twice in a frame only phases
	seen[role] = now; if typeof(where) == "Instance" then lastAt[where] = seen end
	local s, vol, start, part = make(role, where, o); if not s then return end
	voices += 1
	s.TimePosition = start
	if o.fin then s.Volume = 0; Tween:Create(s, TweenInfo.new(o.fin), { Volume = vol }):Play() else s.Volume = vol end
	s:Play()
	local done = false
	local function finish() if not done then done = true; voices -= 1; drop(s, part) end end
	s.Ended:Once(finish)
	if o.cut then task.delay(o.cut, function() if not done and s.Parent then done = true; voices -= 1; fadeOut(s, part, o.out or 0.25) end end) end
	task.delay(12, finish)
	return s
end
-- a loop. returns { s, vol, stop(fade) }
local function loop(role, where, o)
	o = o or {}; o.loop = true
	if typeof(where) == "Instance" and not where:IsDescendantOf(workspace) then return { stop = function() end } end
	local s, vol, start, part = make(role, where, o)
	if not s then return { stop = function() end } end
	s.Volume = 0; s.TimePosition = start; s:Play()
	Tween:Create(s, TweenInfo.new(o.fin or 0.08), { Volume = vol }):Play()
	local L = { s = s, vol = vol }
	function L.stop(t) if L.dead then return end; L.dead = true; if s.Parent then fadeOut(s, part, t or 0.25) end end
	if o.dur then task.delay(o.dur, L.stop, o.out) end
	return L
end
local function hrpOf(c) return c and c:FindFirstChild("HumanoidRootPart") end
local function hand(c, side) return c:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand") or hrpOf(c) end

-- ================================================================================================ move events
local E = {}
local charging, guards, dives, predAt = {}, {}, {}, {}
local function stopDive(c) if dives[c] then dives[c].stop(0.1); dives[c] = nil end end
local function stopCharge(c, t) local x = charging[c]; if x then charging[c] = nil; for _, l in ipairs(x) do l.stop(t or 0.12) end end end

-- a swing is heard as the fist MOVES: its loudest moment lands on the strike frame
local function swings(char, name)
	local ok, motion = pcall(require, ROOT:FindFirstChild("XGlovesMotion"))
	local atk = ok and motion and (motion.ATTACKS or motion.A or motion)[name]
	local awake = char:GetAttribute("XGAwake")
	for _, h in ipairs(atk and atk.hits or {}) do
		local big = h.heavy or h.fin or h.slam or h.launch
		local at = hand(char, h.side)
		play("swing", at, { v = big and 0.4 or 0.28, p = big and 0.82 or 1.08, d = h.t - 0.1 })
		if big then play("swish", at, { v = 0.3, p = 1.15, d = h.t - 0.12, cut = 0.5 }) end
		if awake then play("lick", at, { v = big and 0.3 or 0.16, p = big and 1.1 or 1.45, d = h.t - 0.08, cut = 0.4 }) end
		if h.flame then play("puff", at, { v = 0.35, p = 1.15, d = math.max(0, h.t - 0.22), cut = 0.5 }) end
	end
end
function M.predicted(char, name) predAt[char] = { name, os.clock() }; swings(char, name) end       -- your own punch: at the press
function E.Move(d)
	if not d.char then return end
	local p = predAt[d.char]
	if p and p[1] == d.name and os.clock() - p[2] < 0.6 then predAt[d.char] = nil; return end
	swings(d.char, d.name)
end
function E.Hit(d)
	local pos = d.pos; if not pos then return end
	if d.flame then play("burst", pos, { v = d.landed and 0.55 or 0.35, p = 1.2 }) end
	if not d.landed then return end
	if d.heavy or d.fin then
		play("heavy", pos, { v = 0.6 }); play("sub", pos, { v = 0.25, p = 1.5, cut = 0.3 })
		if d.awake then play("burst", pos, { v = 0.28, p = 1.45, cut = 0.6 }) end
	else
		play("hit", pos, { v = 0.45, p = rng:NextNumber(0.96, 1.1) })
		if d.awake then play("lick", pos, { v = 0.2, p = 1.5, cut = 0.35 }) end
	end
end
function E.WallSplat(d) play("slam", d.pos, { v = 0.6 }); play("rocks", d.pos, { v = 0.35, d = 0.06 }) end
function E.Bounce(d) play("slam", d.pos, { v = 0.5, p = 1.15 }); play("rocks", d.pos, { v = 0.22, d = 0.05, p = 1.1 }) end
function E.KO(d) local r = hrpOf(d.target); play("sub", r, { v = 0.5, p = 0.9 }) end
function E.Intuition(d) local r = hrpOf(d.char); play("zip", r, { v = 0.35, p = 1.3, cut = 0.5 }); play("dash", r, { v = 0.35, p = 1.2 }) end

-- modes
function E.SummonGloves(d)
	local r = hrpOf(d.char)
	play("guard", r, { v = 0.3, p = 1.3 }); play("block", r, { v = 0.22, p = 1.7, d = 0.12 }); play("ignite", r, { v = 0.35, p = 1.2, d = 0.3 })
end
function E.AwakenSeq(d)
	local r = hrpOf(d.char); if not r then return end
	-- the hands (0), the flame bullet (1.2-1.95), the hit, the fall (3.1), the fire sputtering, the thrust (4.6), landing (5.66), clench (6.1)
	play("lick", r, { v = 0.2, p = 1.1, d = 0.4 }); loop("humL", r, { v = 0.14, p = 1.2, dur = 1.2, out = 0.2, fin = 0.4 })
	play("zip", r, { v = 0.4, p = 0.6, d = 1.2 }); play("suck", r, { v = 0.45, p = 1.2, d = 1.2, cut = 0.72, out = 0.04 })
	play("bang", r, { v = 0.7, p = 0.9, d = 1.95 }); play("sub", r, { v = 0.6, p = 0.8, d = 1.95 }); play("ignite", r, { v = 0.4, p = 0.8, d = 1.97 })
	play("slam", r, { v = 0.4, p = 0.8, d = 3.06 }); play("sub", r, { v = 0.35, p = 0.7, cut = 0.3, d = 3.5 }); play("sub", r, { v = 0.45, p = 0.7, cut = 0.3, d = 4.05 })
	play("lick", r, { v = 0.3, p = 1.3, d = 3.3, cut = 0.3 }); play("douse", r, { v = 0.18, p = 1.3, d = 3.65, cut = 0.35 }); play("lick", r, { v = 0.35, p = 1.1, d = 4.0, cut = 0.4 })
	play("ignite", r, { v = 0.7, d = 4.55 }); play("boom", r, { v = 0.6, p = 0.9, d = 4.58 }); play("burst", r, { v = 0.5, p = 0.85, d = 4.58 }); play("whomp", r, { v = 0.4, p = 0.9, d = 4.65 })
	play("slam", r, { v = 0.3, p = 1.1, d = 5.64 })
	for i = 0, 3 do play("guard", r, { v = 0.12, p = 1.4 + i * 0.1, d = 6.1 + i * 0.1 }) end
	play("block", r, { v = 0.3, p = 1.5, d = 6.5 })
end
function E.CalmSeq(d) play("douse", hrpOf(d.char), { v = 0.4, p = 0.9, d = 0.28, cut = 0.8 }) end
function E.UltSeq(d)
	local r = hrpOf(d.char); if not r then return end
	-- fingers (0.5-1.8), clench one by one (1.8-2.4), the fire goes out, stillness, the spark lands (3.75), the X (4.6), the turn (5.0)
	for i = 0, 3 do play("guard", r, { v = 0.14, p = 1.2 + i * 0.08, d = 1.82 + i * 0.13 }) end
	play("block", r, { v = 0.35, p = 1.2, d = 2.4 }); play("douse", r, { v = 0.45, p = 0.8, d = 2.42, cut = 1 })
	play("sub", r, { v = 0.35, p = 0.6, d = 2.9, cut = 0.35 }); play("sub", r, { v = 0.45, p = 0.6, d = 3.5, cut = 0.35 })
	play("chime", r, { v = 0.35, p = 0.8, d = 3.75 }); play("lick", r, { v = 0.35, p = 0.8, d = 3.8 }); play("ignite", r, { v = 0.3, p = 1.2, d = 4.25, cut = 0.5 })
	play("suck", r, { v = 0.45, p = 0.85, d = 4.3, cut = 0.68, out = 0.05 })
	loop("humL", r, { v = 0.25, p = 0.8, dur = 4.95, out = 0.06, fin = 3 })
	play("boom", r, { v = 0.75, p = 0.85, d = 5 }); play("ignite", r, { v = 0.6, p = 0.8, d = 5 }); play("sub", r, { v = 0.65, p = 0.7, d = 5 })
	play("burst", r, { v = 0.4, p = 0.7, d = 5.05 }); play("chime", r, { v = 0.25, p = 0.9, d = 5.2 })
	for i = 0, 3 do play("guard", r, { v = 0.12, p = 1.3 + i * 0.1, d = 7.0 + i * 0.08 }) end
end
function E.UltCalm(d) play("douse", hrpOf(d.char), { v = 0.4, p = 0.8, cut = 1 }) end

-- charging: the hum + fire climb in pitch as the charge fills, and cut clean the moment the move fires
local ICE = { Zero = true }
function E.ChargeStart(d)
	local r = hrpOf(d.char); if not r then return end
	stopCharge(d.char, 0.05)
	local ice = ICE[d.id]
	local set = { loop("humL", r, { v = 0.16, p = ice and 1.2 or 0.75, fin = 0.25 }) }
	charging[d.char] = set
	if not ice then table.insert(set, loop("crackleL", r, { v = 0.3, p = 0.9, fin = 0.15 })) else play("icecrack", r, { v = 0.16, p = 1.3, cut = 0.9 }) end
	play(ice and "iceform" or "lick", r, { v = 0.25, p = ice and 1.4 or 0.9, cut = 0.7 })
	local max = math.max(0.3, d.max or 1.5)
	for _, l in ipairs(set) do
		if l.s then
			Tween:Create(l.s, TweenInfo.new(max, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { PlaybackSpeed = l.s.PlaybackSpeed * 1.7 }):Play()
			task.delay(0.3, function() if not l.dead then Tween:Create(l.s, TweenInfo.new(max), { Volume = l.vol * 1.7 }):Play() end end)
		end
	end
	task.delay(max + 0.6, function() if charging[d.char] == set then stopCharge(d.char) end end)
end
function E.MoveFired(d) stopCharge(d.char, 0.08) end

-- BASE
local XB_GAP = 0.05
function M.setGap(g) XB_GAP = g or XB_GAP end
function E.Beam(d)
	local r = hrpOf(d.char); if not r then return end
	play("ignite", r, { v = 0.35, p = 1.1 })                                          -- the soft bracing flame first
	local at = hand(d.char, "R")
	play("boom", at, { v = 0.5, p = 1.1, d = XB_GAP, cut = 1.2 }); play("burst", at, { v = 0.5, p = 0.9, d = XB_GAP })
	task.delay(XB_GAP, function()
		if not d.char.Parent then return end
		local a = loop("beamL", at, { v = 0.5, p = 0.85, fin = 0.06, far = 240 })
		local b = loop("jetL", at, { v = 0.28, p = 0.7, fin = 0.12, far = 240 })
		local t0 = os.clock()
		while os.clock() - t0 < d.dur - XB_GAP and d.char.Parent and (d.char:GetAttribute("XGBeam") ~= false and (d.char:GetAttribute("XGBeam") or os.clock() - t0 < 0.4)) do task.wait(0.05) end
		a.stop(0.35); b.stop(0.5); play("lick", r, { v = 0.3, p = 0.8 })
	end)
end
function E.AxleDash(d)
	local r = hrpOf(d.char); play("dash", r, { v = 0.5, p = d.big and 0.85 or 1 }); play("puff", hand(d.char, "R"), { v = 0.45, p = d.big and 0.85 or 1.05 })
	loop("beamL", r, { v = 0.22, p = 1.2, dur = d.dur or 0.4, out = 0.12 })
end
function E.AxleBlast(d) play("burst", d.pos, { v = 0.6 }); play("bang", d.pos, { v = 0.35, p = 1.1 }); if d.hit then play("heavy", d.pos, { v = 0.4 }) end end
function E.BigBang(d)
	play("boom", d.pos, { v = 0.75, p = 0.9, far = 300 }); play("sub", d.pos, { v = 0.6, p = 0.85 }); play("burst", d.pos, { v = 0.55, p = 0.8 }); play("rocks", d.pos, { v = 0.3, d = 0.15 })
end
function E.SkyStep(d) local r = hrpOf(d.char); play("dash", r, { v = 0.45, p = 1.25, cut = 0.5 }); play("lick", r, { v = 0.25, p = 1.4, cut = 0.4 }) end
function E.ZeroWindup(d) play("icecrack", hrpOf(d.char), { v = 0.25, p = 1.2, cut = d.dur or 0.6 }) end
function E.ZeroFire(d)
	local r = hrpOf(d.char)
	play("iceform", r, { v = 0.55 }); play("icecrack", r, { v = 0.45, p = 1.1, cut = 1.6 }); play("swish", r, { v = 0.25, p = 1.3 })
	local t = d.target and hrpOf(d.target)
	if t then play("iceform", t, { v = 0.4, p = 1.2, d = 0.08 }); play("shatter", t, { v = 0.5, d = d.dur or 2.5 }) end
end
function E.FrostDrop(d) play("slam", d.pos, { v = 0.4, p = 1.2 }); play("iceform", d.pos, { v = 0.55, p = 0.9 }); play("icecrack", d.pos, { v = 0.4 }) end
function E.GuardOn(d)
	local r = hrpOf(d.char); if not r then return end
	play("guard", r, { v = 0.4 }); play("lick", r, { v = 0.2, p = 1.2, cut = 0.4 })
	if guards[d.char] then guards[d.char].stop(0.05) end
	guards[d.char] = loop("humL", r, { v = 0.12, p = 1.15, fin = 0.2 })
end
function E.GuardOff(d)
	if guards[d.char] then guards[d.char].stop(0.2); guards[d.char] = nil; play("guard", hrpOf(d.char), { v = 0.18, p = 0.75, cut = 0.35 }) end
end
function E.Blocked(d) local r = hrpOf(d.char); play("block", r, { v = 0.5 }); play("lick", r, { v = 0.22, p = 1.4, cut = 0.35 }) end
function E.Parry(d) local r = hrpOf(d.char); play("parry", r, { v = 0.55, p = 1.1 }); play("burst", r, { v = 0.4, p = 1.3 }) end
function E.Pulse(d) play("whomp", d.pos, { v = 0.5, p = 0.85 }); play("chime", d.pos, { v = 0.35, d = 0.05 }); play("sub", d.pos, { v = 0.3, p = 1.1 }) end
function E.Shot(d)
	local r = hrpOf(d.char); local s = d.size or 1
	play("puff", d.from or r, { v = 0.45, p = math.clamp(1.25 - s * 0.1, 0.8, 1.3) }); play("bang", d.from or r, { v = 0.22, p = 1.3, cut = 0.5 })
end
function E.ShotHit(d) local s = d.size or 1; play("burst", d.pos, { v = 0.5, p = math.clamp(1.25 - s * 0.1, 0.8, 1.3) }); if s > 2 then play("boom", d.pos, { v = 0.35, cut = 1 }) end end
function E.Rise(d) local r = hrpOf(d.char); play("ignite", r, { v = 0.45, p = 1.1 }); play("dash", r, { v = 0.4, p = 0.9 }); loop("beamL", r, { v = 0.25, p = 1.1, dur = 0.45, out = 0.2 }) end
function E.Drill(d) local r = hrpOf(d.char); play("spin", r, { v = 0.5, p = 1.4, cut = d.dur or 0.6, out = 0.15 }); loop("beamL", r, { v = 0.3, p = 1.3, dur = d.dur or 0.6, out = 0.12 }) end
function E.DrillHit(d) play("burst", d.pos, { v = 0.55 }); play("slam", d.pos, { v = 0.45 }); play("rocks", d.pos, { v = 0.3, d = 0.06 }) end
function E.Stomp(d) local k = d.k or 0; play("slam", d.pos, { v = 0.6 + 0.2 * k, p = 1 - 0.12 * k }); play("sub", d.pos, { v = 0.4 + 0.2 * k }); play("rocks", d.pos, { v = 0.35, d = 0.08 }) end
function E.Meteor(d)
	local r = hrpOf(d.char); if not r then return end
	play("pass", r, { v = 0.5, p = 1.2, cut = 1.2 }); play("ignite", r, { v = 0.35 })
	stopDive(d.char); dives[d.char] = loop("beamL", r, { v = 0.38, p = 1.15, dur = 1.6, fin = 0.15 })
end
function E.MeteorHit(d) stopDive(d.char); play("slam", d.pos, { v = 0.65, p = 0.9 }); play("burst", d.pos, { v = 0.55, p = 0.9 }); play("rocks", d.pos, { v = 0.4, d = 0.08 }) end
function E.AbsorbOn(d) local r = hrpOf(d.char); play("suck", r, { v = 0.4, cut = d.dur or 0.9, out = 0.15 }); loop("humL", r, { v = 0.15, p = 1.3, dur = d.dur or 0.9 }) end
function E.Absorbed(d) local r = hrpOf(d.char); play("suck", r, { v = 0.45, p = 1.5, cut = 0.5 }); play("chime", r, { v = 0.3, p = 1.2, d = 0.15 }) end
function E.StoredRelease(d) play("ignite", hrpOf(d.char), { v = 0.4, p = 0.85 }) end

-- DYING WILL
function E.TwinBurner(d)
	local r = hrpOf(d.char); if not r then return end
	play("ignite", r, { v = 0.4 })
	play("boom", r, { v = 0.65, p = 0.95, d = XB_GAP, far = 300 }); play("sub", r, { v = 0.5, d = XB_GAP })
	task.delay(XB_GAP, function()
		loop("beamL", r, { v = 0.55, p = 0.75, dur = 0.85, out = 0.4, far = 300 }); loop("jetL", r, { v = 0.3, p = 0.65, dur = 0.85, out = 0.5 })
	end)
	play("boom", d.endPos, { v = 0.6, p = 0.8, d = XB_GAP + 0.22, far = 300 }); play("burst", d.endPos, { v = 0.5, p = 0.8, d = XB_GAP + 0.22 })
end
function E.CycloneStart(d)
	local r = hrpOf(d.char); local n = d.dur or 1.15
	play("spin", r, { v = 0.45, p = 1.1, cut = n, out = 0.3 }); loop("beamL", r, { v = 0.28, p = 1.05, dur = n, out = 0.3 }); loop("windL", r, { v = 0.3, p = 1.3, dur = n, out = 0.4 })
end
function E.CycloneEnd(d) play("burst", d.centre, { v = 0.6, p = 0.9 }); play("boom", d.centre, { v = 0.45, cut = 1.2 }) end
function E.NovaCharge(d) local r = hrpOf(d.char); play("ignite", r, { v = 0.45, p = 0.85 }); play("suck", r, { v = 0.25, p = 1.4, cut = math.max(0.2, d.dur or 0.2), out = 0.1 }) end
function E.NovaDash(d) local r = hrpOf(d.char); play("whomp", r, { v = 0.5, p = 0.8 }); play("dash", r, { v = 0.4, p = 0.75 }); loop("beamL", r, { v = 0.3, p = 0.8, dur = d.dur or 0.38, out = 0.12 }) end
function E.NovaBlast(d) play("boom", d.pos, { v = 0.6 }); play("heavy", d.pos, { v = 0.6, p = 0.75 }); play("burst", d.pos, { v = 0.5, p = 0.85 }); play("sub", d.pos, { v = 0.45 }) end
function E.Bolt(d) play("puff", hand(d.char, d.side), { v = 0.38, p = rng:NextNumber(1.2, 1.4), cut = 0.5 }); play("burst", d.to, { v = 0.32, p = rng:NextNumber(1.25, 1.45), d = d.travel or 0.2, cut = 0.8 }) end
function E.MantleOn(d)
	local r = hrpOf(d.char); play("cape", r, { v = 0.5, p = 0.8 }); play("cape", r, { v = 0.35, p = 0.95, d = 0.22 }); play("ignite", r, { v = 0.4, p = 0.9 })
	loop("crackleL", r, { v = 0.22, dur = d.dur or 4, out = 0.6 })
end
function E.OverdriveOn(d) local r = hrpOf(d.char); play("charge", r, { v = 0.3, p = 1.3, cut = 0.8 }); play("ignite", r, { v = 0.5, d = 0.12 }); play("whomp", r, { v = 0.35, d = 0.12 }) end
function E.OverdriveBoom(d) play("burst", d.pos, { v = 0.4, p = 1.35, cut = 0.9 }) end
function E.SunPillar(d)
	play("boom", d.pos, { v = 0.65, p = 0.9, far = 300 }); play("rumble", d.pos, { v = 0.3, cut = 1.2, out = 0.5 })
	loop("beamL", d.pos, { v = 0.45, p = 0.7, dur = 0.9, out = 0.45, far = 260 }); if d.down then play("slam", d.pos, { v = 0.4, d = 0.15 }) end
end
function E.Eruption(d)
	stopDive(d.char)
	play("rumble", d.pos, { v = 0.4, cut = 1.6, out = 0.6 }); play("boom", d.pos, { v = 0.7, p = 0.8, far = 300 }); play("slam", d.pos, { v = 0.5, p = 0.8 })
	loop("beamL", d.pos, { v = 0.4, p = 0.65, dur = 0.9, out = 0.5 }); play("rocks", d.pos, { v = 0.45, d = 0.12 }); play("rocks", d.pos, { v = 0.25, d = 0.5, p = 1.1 })
end
function E.Condensed(d)
	play("suck", hand(d.char, "R"), { v = 0.3, p = 1.8, cut = math.max(0.1, XB_GAP), out = 0.05 })
	play("zip", d.from, { v = 0.5, p = 1.6, d = XB_GAP, cut = 0.5 }); play("bang", d.from, { v = 0.4, p = 1.5, d = XB_GAP })
	play("boom", d.to, { v = 0.6, p = 1.05, d = XB_GAP + 0.22, far = 300 }); play("burst", d.to, { v = 0.45, d = XB_GAP + 0.22 })
end
function E.OathOn(d)
	local r = hrpOf(d.char); if not r then return end
	play("chime", r, { v = 0.4, p = 0.75 }); play("ignite", r, { v = 0.6, p = 0.75 }); play("boom", r, { v = 0.5, p = 0.8, cut = 1.6 })
	loop("crackleL", r, { v = 0.35, p = 0.9, dur = d.dur or 6, out = 1 })
end

-- ================================================================================================ flight
function E.FlightStart(d) local r = hrpOf(d.char); play("ignite", r, { v = 0.5, p = 1.05 }); play("whomp", r, { v = 0.3, p = 1.1 }) end
function E.FlyImpact(d)
	local k = d.k or 1
	play("slam", d.pos, { v = 0.45 + 0.3 * k, p = 1.05 - 0.2 * k, far = 300 }); play("boom", d.pos, { v = 0.25 + 0.35 * k, far = 300 }); play("sub", d.pos, { v = 0.3 + 0.3 * k })
	play("rocks", d.pos, { v = 0.35, d = 0.1 })
end
-- one engine per flyer: jet + flame + wind, each following the smoothed speed; a whoosh on boost and on hard turns
local engines = {}
local function engineOf(char, r)
	return { char = char, r = r, sp = 0, dir = nil, turnAt = 0, boost = false, air = 0,
		jet = loop("jetL", r, { v = 0.28, p = 0.7, fin = 0.3, far = 260 }), fire = loop("beamL", r, { v = 0.2, p = 0.9, fin = 0.3 }),
		wind = loop("windL", r, { v = 0.001, p = 0.7, fin = 0.1 }) }
end
local idle = {}          -- the quiet crackle of the lit gloves (Dying Will / Ultimate, not flying)
local acc = 0
local function step(dt)
	acc += dt; local slow = acc > 0.25; if slow then acc = 0 end
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character; local r = hrpOf(char)
		if r then
			local e = engines[char]
			local fly = char:GetAttribute("XGFlying")
			if fly and not e then e = engineOf(char, r); engines[char] = e end
			if fly and e then
				local v = r.AssemblyLinearVelocity
				e.sp += (v.Magnitude - e.sp) * (1 - math.exp(-dt * 6))
				local k = math.clamp(e.sp / 120, 0, 1); local over = math.clamp((e.sp - 120) / 400, 0, 1)
				local function set(l, vol, pitch) if l.s and not l.dead and l.s.Parent then l.s.Volume += (vol - l.s.Volume) * (1 - math.exp(-dt * 8)); l.s.PlaybackSpeed += (pitch - l.s.PlaybackSpeed) * (1 - math.exp(-dt * 6)) end end
				set(e.jet, 0.12 + 0.2 * k + 0.12 * over, 0.7 + 0.35 * k + 0.35 * over)
				set(e.fire, 0.1 + 0.1 * k, 0.9 + 0.25 * k)
				set(e.wind, 0.7 * k * k + 0.35 * over, 0.75 + 0.5 * k + 0.4 * over)
				local bo = char:GetAttribute("XGBoost") == true
				if bo and not e.boost then play("burst", r, { v = 0.45, p = 0.8 }); play("pass", r, { v = 0.4, p = 1.1, cut = 1.4 }) end
				if e.boost and not bo then play("lick", r, { v = 0.25, p = 0.8 }) end
				e.boost = bo
				if slow then
					if v.Magnitude > 35 then
						local u = v.Unit
						if e.dir and e.dir:Dot(u) < 0.8 and os.clock() - e.turnAt > 0.7 then e.turnAt = os.clock(); play("swish", r, { v = 0.2 + 0.2 * k, p = rng:NextNumber(0.75, 0.95) }) end
						e.dir = u
					else e.dir = nil end
				end
			elseif e then
				engines[char] = nil
				e.jet.stop(0.35); e.fire.stop(0.25); e.wind.stop(0.5); play("douse", r, { v = 0.22, p = 1.15, cut = 0.5 })
			end
			if slow then
				local want = char:GetAttribute("XGAwake") and not fly
				if want and not idle[char] then idle[char] = loop("crackleL", r, { v = 0.1, p = 1, fin = 0.8, far = 45 })
				elseif not want and idle[char] then idle[char].stop(0.5); idle[char] = nil end
			end
		end
	end
	if slow then
		for c, e in pairs(engines) do if not c.Parent then e.jet.stop(0.1); e.fire.stop(0.1); e.wind.stop(0.1); engines[c] = nil end end
		for c, l in pairs(idle) do if not c.Parent then l.stop(0.1); idle[c] = nil end end
		for c in pairs(guards) do if not c.Parent then guards[c].stop(0.1); guards[c] = nil end end
		for c in pairs(charging) do if not c.Parent then stopCharge(c) end end
	end
end
function M.on(name, d)
	local f = E[name]; if not f then return end
	local ok, err = pcall(f, d); if not ok then warn("XGSound", name, err) end
	if M.log then table.insert(M.log, { name, os.clock() }) end
end
function M.start(remote)
	remote.OnClientEvent:Connect(function(kind, a, b) if kind == "FX" and a ~= "FlyImpact" and type(b) == "table" then M.on(a, b) end end)      -- (FlyImpact also runs locally, so the client's FX.FlyImpact calls us)
	RunService.Heartbeat:Connect(step)
	task.spawn(function()
		local t = {}
		for _, l in pairs(BANK) do for _, b in ipairs(l) do local s = Instance.new("Sound"); s.SoundId = "rbxassetid://" .. b[1]; table.insert(t, s) end end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(t) end)
	end)
end
return M
