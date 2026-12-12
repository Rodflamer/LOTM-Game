-- JesterDeckClient: draws the Jester's Deck for every character and runs the local player's hand UI and input.
--   Every R15 character with the JesterDeck tool equipped: a fan of 3 cards in the left hand (two-bone arm IK),
--   an equip flourish (cards arc from the right hand to the left), a throw animation per suit, and every card's
--   flight, spin and VFX from the server's "FX" broadcast. The local player also gets the on-screen hand, input,
--   knock-up and camera shake.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RS = game:GetService("ReplicatedStorage")

local ROOT = RS:WaitForChild("JesterDeck")
local ART, VFX, SND = ROOT:WaitForChild("Art"), ROOT:WaitForChild("VFX"), ROOT:WaitForChild("Sounds")
local Remote = RS:WaitForChild("JesterDeckRemote")
local LP = Players.LocalPlayer
local TOOL, SPEED = "JesterDeck", 140
local RED, PINK, WHITE = Color3.fromRGB(230, 25, 35), Color3.fromRGB(255, 120, 130), Color3.new(1, 1, 1)
local function cardArt(k) return ART:GetAttribute("Card" .. k) end
task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(ROOT:GetDescendants()) end) end)

local fx = workspace:FindFirstChild("JesterDeckFX") or Instance.new("Folder")
fx.Name = "JesterDeckFX"; fx.Parent = workspace

-- ===================================================================== two-bone arm IK (same as ScytheClient / HandCannonClient)
local function jointFrames(j)
	if j:IsA("Motor6D") then return j.C0, j.C1 end
	if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then return j.Attachment0.CFrame, j.Attachment1.CFrame end
end
local function buildArm(char, side)
	local sh, el, wr = char:FindFirstChild(side .. "Shoulder", true), char:FindFirstChild(side .. "Elbow", true), char:FindFirstChild(side .. "Wrist", true)
	local hand = char:FindFirstChild(side .. "Hand")
	local ga = hand and hand:FindFirstChild(side .. "GripAttachment")
	if not (sh and el and wr and ga) then return nil end
	local S0, S1 = jointFrames(sh); local E0, E1 = jointFrames(el); local W0, W1 = jointFrames(wr)
	if not (S0 and E0 and W0) then return nil end
	return { sh = sh, el = el, wr = wr, S0 = S0, Erel = S1:Inverse() * E0, Gel = E1:Inverse() * W0 * W1:Inverse() * ga.CFrame,
		axis = E0.Rotation:VectorToObjectSpace(Vector3.xAxis) }
end
local function ikSolve(arm, targetT, poleT)
	local tA = arm.S0:PointToObjectSpace(targetT)
	local Dt = tA.Magnitude
	local function reach(th) return (arm.Erel * (CFrame.fromAxisAngle(arm.axis, th) * arm.Gel)).Position end
	local MAXB = 2.6
	local th
	if Dt >= reach(0).Magnitude then th = 0
	elseif Dt <= reach(MAXB).Magnitude then th = MAXB
	else
		local lo, hi = 0, MAXB
		for _ = 1, 16 do local mid = (lo + hi) / 2; if reach(mid).Magnitude > Dt then lo = mid else hi = mid end end
		th = (lo + hi) / 2
	end
	local Re = CFrame.fromAxisAngle(arm.axis, th)
	local vu, tu = reach(th).Unit, tA.Unit
	local ax = vu:Cross(tu)
	local Ralign = ax.Magnitude > 1e-5 and CFrame.fromAxisAngle(ax.Unit, math.acos(math.clamp(vu:Dot(tu), -1, 1))) or CFrame.identity
	local e1 = Ralign * arm.Erel.Position
	local poleA = arm.S0:VectorToObjectSpace(poleT)
	local pe, pp = e1 - tu * e1:Dot(tu), poleA - tu * poleA:Dot(tu)
	local Rs = Ralign
	if pe.Magnitude > 1e-4 and pp.Magnitude > 1e-4 then
		pe, pp = pe.Unit, pp.Unit
		Rs = CFrame.fromAxisAngle(tu, math.atan2(tu:Dot(pe:Cross(pp)), pe:Dot(pp))) * Ralign
	end
	return Rs, Re
end
local POLE = { Right = Vector3.new(0.7, -1, 0.35), Left = Vector3.new(-0.7, -1, 0.35) }
local function writeJoint(rec, j, target, w)
	local jr = rec.jr[j]; if not jr then jr = {}; rec.jr[j] = jr end
	local cur = j.Transform
	if jr.written and cur:FuzzyEq(jr.written, 1e-5) then cur = jr.base else jr.base = cur end
	local new = cur:Lerp(target, w)
	j.Transform = new; jr.written = new
end
local function releaseJoints(rec)
	for j, jr in pairs(rec.jr) do
		if j.Parent and jr.written and j.Transform:FuzzyEq(jr.written, 1e-5) then j.Transform = jr.base or CFrame.identity end
	end
	table.clear(rec.jr)
end
local function armIK(rec, side, targetT, w)
	if w <= 0.001 then return end
	if rec.arms[side] == nil then rec.arms[side] = buildArm(rec.char, side) or false end
	local arm = rec.arms[side]
	if not arm then return end
	local Rs, Re = ikSolve(arm, targetT, POLE[side])
	writeJoint(rec, arm.sh, Rs, w); writeJoint(rec, arm.el, Re, w); writeJoint(rec, arm.wr, CFrame.identity, w)
end

-- ===================================================================== poses (UpperTorso space for a 1.55-tall UpperTorso)
local LH = Vector3.new(-0.55, -0.05, -1.1)         -- left hand holding the fan (chest height, left of centre)
local RH = Vector3.new(0.7, -0.5, -0.8)            -- right hand at rest, low and out of the fan's way
local V = Vector3.new
local ANIM = {                                     -- right-hand keys {t, pos}; optional left keys
	H = { dur = 0.45, r = { {0, RH}, {0.08, V(-0.25, 0.05, -0.85)}, {0.16, V(0.1, 0.35, -0.7)}, {0.22, V(0.95, 0.25, -1.5)}, {0.45, RH} } },
	D = { dur = 0.55, r = { {0, RH}, {0.1, V(-0.45, 0, -1.0)}, {0.2, V(-0.2, 0.15, -1.3)}, {0.28, V(1.05, 0.05, -1.25)}, {0.55, RH} } },
	S = { dur = 0.6, r = { {0, RH}, {0.1, V(-0.3, 0.1, -0.8)}, {0.2, V(0.6, 0.85, -0.3)}, {0.28, V(0.6, 0, -1.6)}, {0.6, RH} } },
	C = { dur = 0.65, r = { {0, RH}, {0.1, V(-0.25, 0.05, -0.85)}, {0.22, V(0.45, 1.0, -0.4)}, {0.32, V(0.4, -0.5, -1.4)}, {0.65, RH} } },
	J = { dur = 1.0, r = { {0, RH}, {0.1, V(-0.25, 0.05, -0.85)}, {0.3, V(0.35, 1.15, -0.6)}, {0.8, V(0.35, 1.15, -0.6)}, {1.0, RH} } },
	Shuffle = { dur = 0.6, r = { {0, RH}, {0.12, V(-0.3, -0.15, -1.05)}, {0.22, V(0.3, 0.05, -1.0)}, {0.34, V(-0.3, -0.15, -1.05)}, {0.44, V(0.3, 0.05, -1.0)}, {0.6, RH} } },
}
local EQUIP_T, UNEQUIP_T = 0.75, 0.3
local function smooth(a) a = math.clamp(a, 0, 1); return a * a * (3 - 2 * a) end
local function keyAt(keys, t)
	if t <= keys[1][1] then return keys[1][2] end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t <= b[1] then return a[2]:Lerp(b[2], smooth((t - a[1]) / (b[1] - a[1]))) end
	end
	return keys[#keys][2]
end

-- ===================================================================== per character
local recs = {}
-- Cards are Blender meshes (ReplicatedStorage.JesterDeck.Cards: H, D, S, C, J, Back) with baked PBR maps on a
-- SurfaceAppearance. A SurfaceAppearance can't be retextured at runtime, so a card that changes kind is swapped for a
-- clone of the other template. The mesh's face is on its local +Z; this script places cards with the face on -Z, so
-- every placement goes through setCF (a 180 degree turn about Y).
local CARDS = ROOT:WaitForChild("Cards")
local FLIP = CFrame.Angles(0, math.pi, 0)
local CARD_SIZE = CARDS:WaitForChild("Back").Size
local function newCardPart(scale, kind)
	local tpl = CARDS:FindFirstChild(kind) or CARDS.Back
	local p = tpl:Clone()
	p.Size = CARD_SIZE * scale
	p:SetAttribute("Kind", kind); p:SetAttribute("Scale", scale)
	p.Parent = fx
	return p
end
local function setCF(c, cf) c.CFrame = cf * FLIP end
local function getRec(char)
	local rec = recs[char]
	if rec then return rec end
	local ut = char:FindFirstChild("UpperTorso")
	if not ut then return nil end
	rec = { char = char, ut = ut, arms = {}, jr = {}, mode = "off", t0 = 0, fan = {}, anim = nil }
	recs[char] = rec
	char.AncestryChanged:Connect(function(_, p)
		if not p then for _, c in ipairs(rec.fan) do c:Destroy() end; recs[char] = nil end
	end)
	return rec
end
local function equipped(char) local t = char:FindFirstChild(TOOL); return t ~= nil and t:IsA("Tool") end

-- local hand state (from the server)
local hand, deckCount, shuffleReady, encore = { false, false, false }, 0, 0, 0
local selected = 1

local function fanFaces(rec)
	local mine = rec.char == LP.Character
	for i = 1, 3 do
		local c = rec.fan[i]
		if c then
			local want = (mine and hand[i]) or "Back"
			if c:GetAttribute("Kind") ~= want then
				local n = newCardPart(c:GetAttribute("Scale") or 1, want)
				n.CFrame = c.CFrame
				c:Destroy(); rec.fan[i] = n; c = n
			end
			c.Transparency = (mine and not hand[i]) and 1 or 0
		end
	end
end
local function ensureFan(rec, k)
	if #rec.fan == 3 then return end
	for i = 1, 3 do rec.fan[i] = newCardPart(0.85 * k, "Back") end
	fanFaces(rec)
end
local function clearFan(rec) for _, c in ipairs(rec.fan) do c:Destroy() end; table.clear(rec.fan) end

local function step(rec, now)
	local eq = equipped(rec.char)
	if eq and (rec.mode == "off" or rec.mode == "unequip") then
		rec.mode = "equip"; rec.t0 = now
		if rec.onEquip then rec.onEquip(rec) end
	elseif not eq and (rec.mode == "equip" or rec.mode == "ready") then
		rec.mode = "unequip"; rec.t0 = now
	end
	if rec.mode == "off" then return end
	local t = now - rec.t0
	if rec.mode == "unequip" and t >= UNEQUIP_T then
		rec.mode = "off"; clearFan(rec); releaseJoints(rec); rec.anim = nil
		return
	end
	if rec.mode == "equip" and t >= EQUIP_T then rec.mode = "ready" end
	local k = rec.ut.Size.Y / 1.551
	local lh, rh, w = LH, RH, 1
	if rec.mode == "equip" then
		local a = t / EQUIP_T
		if a < 0.8 then lh, rh = V(-0.75, -0.1, -1.0), V(0.75, -0.1, -1.0)
		else local b = smooth((a - 0.8) / 0.2); lh, rh = V(-0.75, -0.1, -1.0):Lerp(LH, b), V(0.75, -0.1, -1.0):Lerp(RH, b) end
		w = smooth(t / 0.15)
	elseif rec.mode == "unequip" then
		w = 1 - smooth(t / UNEQUIP_T)
	end
	if rec.anim then
		local A = ANIM[rec.anim.kind]
		local at = now - rec.anim.t0
		if A and at < A.dur then
			rh = keyAt(A.r, at)
			if rec.anim.kind == "Shuffle" then lh = LH + V(0.05 * math.sin(at * 30), 0, 0) end
		else rec.anim = nil end
	end
	local breathe = V(0, 0.02 * math.sin(now * 2), 0)
	armIK(rec, "Left", (lh + breathe) * k, w)
	armIK(rec, "Right", rh * k, w)
	-- the fan of three cards in the left hand (hidden while the flourish is running)
	if rec.mode == "ready" or (rec.mode == "equip" and t > EQUIP_T * 0.8) then
		ensureFan(rec, k)
		local pivot = rec.ut.CFrame * CFrame.new((lh + breathe + V(0, 0.08, 0)) * k)
		for i = 1, 3 do
			local c = rec.fan[i]
			local hidden = rec.hide and rec.hide.slot == i and now < rec.hide.untilT
			c.LocalTransparencyModifier = hidden and 1 or 0
			setCF(c, pivot * CFrame.Angles(math.rad(20), 0, 0) * CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(0, 0, math.rad((i - 2) * -18)) * CFrame.new(0, 0.4 * k, (i - 2) * 0.012))
		end
	elseif rec.mode == "unequip" then
		for _, c in ipairs(rec.fan) do
			c.Transparency = smooth(t / UNEQUIP_T)
		end
	end
end

local function characters()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	return list
end
RunService.PreSimulation:Connect(function()
	local now = os.clock()
	for _, char in ipairs(characters()) do
		local rec = getRec(char)
		if rec and char.Parent then
			local ok, err = pcall(step, rec, now)
			if not ok then warn("JesterDeckClient:", err) end
		end
	end
end)

-- ===================================================================== VFX helpers
local function holder(cf)
	local p = Instance.new("Part")
	p.Size = Vector3.one * 0.2; p.CFrame = cf; p.Transparency = 1; p.Anchored = true
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = fx
	return p
end
local function scaleNS(ns, k)
	local kp = {}
	for _, p in ipairs(ns.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
	return NumberSequence.new(kp)
end
local function burst(name, cf, k, life, lightRange)
	local tpl = VFX:FindFirstChild(name); if not tpl then return end
	local h = holder(cf)
	local a = tpl:Clone(); a.Parent = h
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") then
			if k ~= 1 then e.Size = scaleNS(e.Size, k) end
			e:Emit(e:GetAttribute("EmitCount") or 1)
		end
	end
	local light = Instance.new("PointLight"); light.Color = RED; light.Brightness = 6; light.Range = lightRange or 12; light.Parent = h
	TweenService:Create(light, TweenInfo.new(0.2), { Brightness = 0 }):Play()
	Debris:AddItem(h, life or 1.5)
	return h
end
local function sound(name, parent, lo, hi)
	local tpl = SND:FindFirstChild(name)
	if not (tpl and parent and parent.Parent) then return end
	local s = tpl:Clone(); s.PlaybackSpeed = (lo or 1) + math.random() * ((hi or lo or 1) - (lo or 1))
	s.Parent = parent; s:Play(); Debris:AddItem(s, 6)
end
local function soundAt(name, pos, lo, hi)
	local h = holder(CFrame.new(pos)); sound(name, h, lo, hi); Debris:AddItem(h, 6)
end
local function flash(model)
	if not model then return end
	local hl = Instance.new("Highlight")
	hl.FillColor = RED; hl.OutlineColor = WHITE; hl.FillTransparency = 0.35; hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = model
	TweenService:Create(hl, TweenInfo.new(0.2), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
	Debris:AddItem(hl, 0.25)
end
local function popText(char, text)
	local head = char and char:FindFirstChild("Head"); if not head then return end
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(260, 60); bb.StudsOffset = Vector3.new(0, 3.2, 0)
	bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = head; bb.Parent = fx
	local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1); l.Text = text
	l.Font = Enum.Font.Bodoni; l.TextScaled = true; l.TextColor3 = RED; l.TextStrokeColor3 = Color3.new(0, 0, 0); l.TextStrokeTransparency = 0; l.Parent = bb
	TweenService:Create(bb, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 4.6, 0) }):Play()
	task.delay(0.9, function() TweenService:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play() end)
	Debris:AddItem(bb, 1.5)
end
local trauma = 0
RunService:BindToRenderStep("JesterDeckShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if trauma <= 0 then return end
	local s2 = trauma * trauma
	local cam = workspace.CurrentCamera
	cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * 0.5 * s2, (math.random() - 0.5) * 0.5 * s2, 0) * CFrame.Angles(0, 0, (math.random() - 0.5) * 0.04 * s2)
	trauma = math.max(0, trauma - dt * 2.5)
end)
local function shakeNear(pos, amount, range)
	local cam = workspace.CurrentCamera
	local d = (cam.CFrame.Position - pos).Magnitude
	if d < range then trauma = math.min(1, trauma + amount * (1 - d / range)) end
end

-- a thrown card: style "flat" (frisbee), "wheel" (edge-on blade spin), "tumble" (end over end, arcs)
local function flyCard(kind, from, to, dur, opts)
	opts = opts or {}
	local scale = opts.scale or 1
	local c = newCardPart(scale, kind)
	-- (no Trail: the user's rule, 2026-11-20 - trails are never used in VFX)
	local dir = (to - from); local L = dir.Magnitude; dir = L > 0.01 and dir / L or Vector3.zAxis
	local t0 = os.clock()
	local spinRate = opts.spinRate or 28
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		local a = math.clamp(t / math.max(dur, 0.01), 0, 1)
		local pos = from:Lerp(to, a) + Vector3.new(0, (opts.arc or 0) * 4 * a * (1 - a), 0)
		local base = CFrame.lookAt(pos, pos + dir)
		local spin = t * spinRate
		local cf
		if opts.style == "wheel" then cf = base * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, spin)
		elseif opts.style == "tumble" then cf = base * CFrame.Angles(-spin, 0, 0)
		else cf = base * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, 0, spin) end
		if opts.grow then local g = 1 + opts.grow * a; c.Size = CARD_SIZE * scale * g end
		setCF(c, cf)
		if opts.onStep then opts.onStep(a, pos) end
		if a >= 1 then
			conn:Disconnect()
			if opts.onArrive then pcall(opts.onArrive, c) end
			if not opts.keep then c:Destroy() end
		end
	end)
	sound("Throw", c, 1.35, 1.6)
	return c
end

-- ===================================================================== FX from the server
local function charRoot(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function ribbons(fromModel, toModel)
	local a, b = charRoot(fromModel), charRoot(toModel)
	if not (a and b) then return end
	local h = holder(CFrame.new())
	local beams = {}
	for i = 1, 3 do
		local at0, at1 = Instance.new("Attachment"), Instance.new("Attachment")
		at0.Parent = a; at1.Parent = b
		local bm = Instance.new("Beam"); bm.Attachment0 = at0; bm.Attachment1 = at1; bm.Width0 = 0.25; bm.Width1 = 0.08
		bm.CurveSize0 = math.random(-6, 6); bm.CurveSize1 = math.random(-6, 6); bm.Segments = 20
		bm.LightEmission = 1; bm.Color = ColorSequence.new(RED, PINK); bm.Texture = ""; bm.FaceCamera = true; bm.Parent = h
		table.insert(beams, { bm, at0, at1 })
	end
	local t0 = os.clock()
	local conn; conn = RunService.Heartbeat:Connect(function()
		local f = (os.clock() - t0) / 0.7
		for _, x in ipairs(beams) do x[1].Transparency = NumberSequence.new(math.clamp(f, 0, 1)) end
		if f >= 1 then conn:Disconnect(); for _, x in ipairs(beams) do x[2]:Destroy(); x[3]:Destroy() end; h:Destroy() end
	end)
end

local storms = {}
local function cardStorm(char, dur)
	local root = charRoot(char); if not root then return end
	local cards, kinds = {}, { "H", "D", "S", "C" }
	for i = 1, 12 do cards[i] = newCardPart(0.9, kinds[(i - 1) % 4 + 1]) end
	local t0 = os.clock()
	local conn; conn = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		if t > dur or not root.Parent then conn:Disconnect(); for _, c in ipairs(cards) do c:Destroy() end; return end
		local fade = t > dur - 0.3 and (t - (dur - 0.3)) / 0.3 or 0
		for i, c in ipairs(cards) do
			local ang = t * 4.5 + i * math.pi * 2 / 12
			local r = 4.6 + 0.4 * math.sin(t * 3 + i)
			local pos = root.Position + Vector3.new(math.cos(ang) * r, 0.6 * math.sin(t * 4 + i * 1.7), math.sin(ang) * r)
			setCF(c, CFrame.lookAt(pos, root.Position) * CFrame.Angles(0, 0, t * 9 + i))
			c.Transparency = fade
		end
	end)
end

local function playAnim(char, kind)
	local rec = getRec(char); if not rec then return end
	rec.anim = { kind = kind, t0 = os.clock() }
end

local HANDLERS = {}
HANDLERS.H = function(d)
	flyCard("H", d.origin, d.hitPos, d.t, { onArrive = function()
		burst("HitH", CFrame.lookAt(d.hitPos, d.hitPos + d.normal), 1, 1.2)
		soundAt(d.victim and "Hit" or "Place", d.hitPos, 0.95, 1.1)
		if d.victim then
			flash(d.victim); ribbons(d.victim, d.char)
			local r = charRoot(d.char)
			if r then burst("Heal", r.CFrame, 1, 1.2, 8); sound("Heal", r, 1, 1.1) end
		end
	end })
end
HANDLERS.D = function(d)
	local played = false
	for _, s in ipairs(d.shots) do
		flyCard("D", d.origin, s.hitPos, s.t, { scale = 0.8, spinRate = 34, onArrive = function()
			burst("HitD", CFrame.lookAt(s.hitPos, s.hitPos + s.normal), 0.85, 1)
			if s.victim then flash(s.victim) end
			if not played then played = true; soundAt("Shatter", s.hitPos, 1.1, 1.3) end
		end })
	end
end
HANDLERS.S = function(d)
	local lastDrop = 0
	local hitDone = {}
	flyCard("S", d.origin, d.endPos, d.t, { scale = 1.8, grow = 0.45, style = "wheel", spinRate = 22,
		onStep = function(a, pos)
			local dist = a * (d.endPos - d.origin).Magnitude
			if dist - lastDrop > 4 then lastDrop = dist; burst("Wake", CFrame.lookAt(pos, pos + d.dir), 1, 0.6, 0) end
			for i, v in ipairs(d.victims) do
				if not hitDone[i] and a * d.t >= v.t then
					hitDone[i] = true
					burst("HitS", CFrame.lookAt(v.pos, v.pos - d.dir), 1, 1.2); flash(v.char); soundAt("Slice", v.pos, 0.9, 1.05)
				end
			end
		end,
		onArrive = function() burst("HitD", CFrame.lookAt(d.endPos, d.endPos - d.dir), 0.7, 1); soundAt("Place", d.endPos, 0.8, 0.9) end })
end
HANDLERS.C = function(d)
	flyCard("C", d.origin, d.point, d.t, { scale = 1.3, style = "tumble", spinRate = 16, arc = 5, keep = true, onArrive = function(c)
		local yaw = math.atan2(-d.dir.X, -d.dir.Z)
		setCF(c, CFrame.new(d.point + Vector3.new(0, c.Size.Y * 0.38, 0)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(-12), 0, 0))
		soundAt("Place", d.point, 0.7, 0.8)
		local light = Instance.new("PointLight"); light.Color = RED; light.Range = 10; light.Brightness = 0; light.Parent = c
		TweenService:Create(light, TweenInfo.new(d.fuse), { Brightness = 8 }):Play()
		task.delay(d.fuse, function()
			c:Destroy()
			burst("Erupt", CFrame.lookAt(d.point, d.point + Vector3.yAxis), 1, 2, 24)
			soundAt("Slam", d.point, 0.95, 1.05)
			shakeNear(d.point, 0.8, 45)
		end)
	end })
end
HANDLERS.J = function(d)
	local head = d.char and d.char:FindFirstChild("Head")
	if head then
		burst("Joker", CFrame.new(head.Position + Vector3.new(0, 3.6, 0)), 1, 1.6, 16)
		sound("Laugh", head, d.outcome == "BadJoke" and 0.8 or 1, d.outcome == "BadJoke" and 0.85 or 1.05)
	end
	local text = ({ Encore = "ENCORE ×3", Storm = "CARD STORM", Swap = "SWITCHEROO", BadJoke = "BAD JOKE…" })[d.outcome]
	popText(d.char, text)
	if d.outcome == "Storm" then cardStorm(d.char, d.dur or 4)
	elseif d.outcome == "Swap" and d.from and d.to then
		task.delay(0.3, function()
			burst("Swap", CFrame.new(d.from), 1, 1.2, 10); burst("Swap", CFrame.new(d.to), 1, 1.2, 10)
			soundAt("Place", d.from, 0.6, 0.7)
		end)
	end
end
HANDLERS.Shuffle = function(d)
	local r = charRoot(d.char); if r then sound("Shuffle", r, 0.95, 1.05) end
	if d.char ~= LP.Character then playAnim(d.char, "Shuffle") end
end
HANDLERS.Reshuffle = function(d)
	local r = charRoot(d.char); if r then sound("Shuffle", r, 0.85, 0.95) end
	popText(d.char, "RESHUFFLE")
end

-- ===================================================================== local player: hand UI + input
local gui = Instance.new("ScreenGui"); gui.Name = "JesterDeckGui"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.Enabled = false
gui.Parent = LP:WaitForChild("PlayerGui")
local holderFrame = Instance.new("Frame"); holderFrame.BackgroundTransparency = 1; holderFrame.AnchorPoint = Vector2.new(0.5, 1)
holderFrame.Position = UDim2.new(0.5, 0, 1, -130); holderFrame.Size = UDim2.fromOffset(420, 230); holderFrame.Parent = gui
local slots = {}
for i = 1, 3 do
	local img = Instance.new("ImageLabel"); img.Name = "Slot" .. i; img.BackgroundTransparency = 1; img.Size = UDim2.fromOffset(96, 154)
	img.AnchorPoint = Vector2.new(0.5, 1); img.ScaleType = Enum.ScaleType.Fit; img.Parent = holderFrame
	local stroke = Instance.new("UIStroke"); stroke.Color = RED; stroke.Thickness = 3; stroke.Transparency = 1; stroke.Parent = img
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = img
	local key = Instance.new("TextLabel"); key.BackgroundTransparency = 1; key.Size = UDim2.new(1, 0, 0, 18); key.Position = UDim2.new(0, 0, 1, 2)
	key.Text = tostring(i); key.Font = Enum.Font.GothamBold; key.TextSize = 14; key.TextColor3 = Color3.fromRGB(200, 190, 195); key.Parent = img
	slots[i] = { img = img, stroke = stroke }
end
local info = Instance.new("TextLabel"); info.BackgroundTransparency = 1; info.AnchorPoint = Vector2.new(0.5, 1)
info.Position = UDim2.new(0.5, 0, 1, -330); info.Size = UDim2.fromOffset(520, 22); info.Font = Enum.Font.Gotham; info.TextSize = 14
info.TextColor3 = Color3.fromRGB(205, 195, 200); info.TextStrokeTransparency = 0.6; info.Parent = gui

local function refreshUI()
	for i = 1, 3 do
		local s = slots[i]
		local x = (i - 2) * 100
		local up = (i == selected and hand[i]) and -26 or 0
		s.img.Position = UDim2.new(0.5, x, 1, up + math.abs(i - 2) * 10)
		s.img.Rotation = (i - 2) * 12
		s.img.Image = hand[i] and cardArt(hand[i]) or cardArt("Back")
		s.img.ImageTransparency = hand[i] and 0 or 0.65
		s.stroke.Transparency = (i == selected and hand[i]) and 0 or 1
	end
end
RunService.RenderStepped:Connect(function()
	if not gui.Enabled then return end
	local cd = shuffleReady - workspace:GetServerTimeNow()
	info.Text = string.format("Deck %d   ·   %s%s   ·   M1 throw · 1-3 / scroll pick · R shuffle", deckCount,
		cd > 0 and string.format("Shuffle %.1fs", cd) or "Shuffle (R) ready", encore > 0 and string.format("   ·   ENCORE ×%d", encore) or "")
end)

local function pickNext(from)
	for d = 0, 2 do local i = (from - 1 + d) % 3 + 1; if hand[i] then return i end end
	return from
end

local lastThrow = 0
local function mouseTarget(char)
	local test = workspace:GetAttribute("JesterDeckTestTarget")          -- dev: aim here instead of the mouse
	if typeof(test) == "Vector3" then return test end
	local cam = workspace.CurrentCamera
	local m = UIS:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = { char, fx }
	local res = workspace:Raycast(ray.Origin, ray.Direction * 500, p)
	return res and res.Position or ray.Origin + ray.Direction * 500
end
local function throw(slot)
	local char = LP.Character
	local rec = char and recs[char]
	if not (rec and rec.mode == "ready" and equipped(char)) then return end
	slot = slot or selected
	if not hand[slot] or os.clock() - lastThrow < 0.42 then return end
	if (char:GetAttribute("JDStunUntil") or 0) > workspace:GetServerTimeNow() then return end
	lastThrow = os.clock()
	local kind = hand[slot]
	local target = mouseTarget(char)
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if root and hum and not hum.Sit then
		local flat = Vector3.new(target.X, root.Position.Y, target.Z)
		if (flat - root.Position).Magnitude > 0.5 then root.CFrame = CFrame.lookAt(root.Position, flat) end
	end
	playAnim(char, kind)
	rec.hide = { slot = slot, untilT = os.clock() + 0.7 }
	local rhand = char:FindFirstChild("RightHand")
	local origin = (rhand and rhand.Position or char.Head.Position) + Vector3.new(0, 0.2, 0)
	Remote:FireServer("Throw", slot, origin, target)
	hand[slot] = false
	selected = pickNext(slot)
	refreshUI(); fanFaces(rec)
end
local function doShuffle()
	local char = LP.Character
	local rec = char and recs[char]
	if not (rec and rec.mode == "ready") then return end
	if shuffleReady > workspace:GetServerTimeNow() then return end
	playAnim(char, "Shuffle")
	Remote:FireServer("Shuffle")
end

UIS.InputBegan:Connect(function(input, processed)
	if not gui.Enabled then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if not processed then throw() end
	elseif processed then return
	elseif input.KeyCode == Enum.KeyCode.One then selected = 1; refreshUI()
	elseif input.KeyCode == Enum.KeyCode.Two then selected = 2; refreshUI()
	elseif input.KeyCode == Enum.KeyCode.Three then selected = 3; refreshUI()
	elseif input.KeyCode == Enum.KeyCode.R then doShuffle() end
end)
UIS.InputChanged:Connect(function(input, processed)
	if gui.Enabled and input.UserInputType == Enum.UserInputType.MouseWheel then
		selected = (selected - 1 + (input.Position.Z > 0 and -1 or 1)) % 3 + 1
		refreshUI()
	end
end)
-- dev: workspace attribute JesterDeckTestThrow = slot number throws that slot once
workspace:GetAttributeChangedSignal("JesterDeckTestThrow"):Connect(function()
	local s = workspace:GetAttribute("JesterDeckTestThrow")
	if s then throw(s) end
end)

-- equip / unequip of the local player toggles the UI and asks the server for the hand
RunService.Heartbeat:Connect(function()
	local char = LP.Character
	local on = char ~= nil and equipped(char)
	if on ~= gui.Enabled then
		gui.Enabled = on
		if on then Remote:FireServer("Hello") end
	end
end)

Remote.OnClientEvent:Connect(function(kind, a, b, c, d)
	if kind == "State" then
		hand, deckCount, shuffleReady, encore = a, b, c, d
		if not hand[selected] then selected = pickNext(selected) end
		refreshUI()
		local rec = LP.Character and recs[LP.Character]
		if rec then fanFaces(rec) end
	elseif kind == "Knock" then
		local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if root then root.AssemblyLinearVelocity = a end
	elseif kind == "FX" then
		local data = a
		if data.char and data.char ~= LP.Character and ANIM[data.kind] then playAnim(data.char, data.kind) end
		if data.char and data.char ~= LP.Character and data.kind and #data.kind == 1 then
			local rec = getRec(data.char); if rec then rec.hide = { slot = 2, untilT = os.clock() + 0.6 } end
		end
		local h = HANDLERS[data.kind]
		if h then local ok, err = pcall(h, data); if not ok then warn("JesterDeck FX:", err) end end
	end
end)

-- the equip flourish: 8 cards arc from the right hand to the left, then the fan appears
local function flourish(rec)
	local k = rec.ut.Size.Y / 1.551
	for i = 1, 8 do
		task.delay((i - 1) * 0.06, function()
			if rec.mode ~= "equip" then return end
			local c = newCardPart(0.7 * k, "Back")
			local t0 = os.clock()
			local conn; conn = RunService.Heartbeat:Connect(function()
				local a = math.clamp((os.clock() - t0) / 0.24, 0, 1)
				local from = rec.ut.CFrame * (V(0.75, -0.1, -1.0) * k)
				local to = rec.ut.CFrame * (V(-0.75, -0.1, -1.0) * k)
				local pos = from:Lerp(to, a) + rec.ut.CFrame.UpVector * (1.4 * k * 4 * a * (1 - a))
				setCF(c, CFrame.lookAt(pos, to) * CFrame.Angles(0, 0, a * 6))
				if a >= 1 then conn:Disconnect(); c:Destroy() end
			end)
		end)
	end
	local r = rec.char:FindFirstChild("RightHand")
	if r then burst("Swap", r.CFrame, 0.35, 1, 6); sound("Shuffle", r, 1.1, 1.2) end
end
for _, r in pairs(recs) do r.onEquip = flourish end
local _getRec = getRec
getRec = function(char)
	local rec = _getRec(char)
	if rec and not rec.onEquip then rec.onEquip = flourish end
	return rec
end
