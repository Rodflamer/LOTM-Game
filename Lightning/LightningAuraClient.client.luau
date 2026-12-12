-- Lightning Aura (client): press H to toggle. The server owns on/off (character attribute "LightningAura");
-- EVERY client draws it for every player who has it on.
--
-- Built the way the "Lightning/Shock Aura Effect" tutorial (ArmanDoesStuff, Unity ShaderGraph + VFX Graph) builds it,
-- with the bolt texture made the way the "Unity VFX Tutorial - Lightning effects" makes lightning, translated to Roblox:
--   Unity                                         -> Roblox
--   curved strip mesh (a slice of a sphere band)  -> a curved Beam (CurveSize0/1 bow it out around the body)
--   tileable bolt texture, scrolled in X           -> the same tileable texture, Beam TextureSpeed + random offset
--   shader step(strength, tex) for hard edges     -> the step pre-baked at 6 thresholds (Lightning/make_shock_tex.py),
--     strength animated over life 0.05->0.31->     swapped over each arc's life: pops in, swells, fizzles to the core
--   additive, HDR colour ~4                       -> LightEmission 1, Brightness ~3-5 (+ the place's bloom)
--   spawn: low constant rate + periodic bursts    -> CONST_RATE + BURST_EVERY / BURST_COUNT
--   on a small sphere, oriented to the centre     -> arcs placed just off the body, bowing away from the centre
--   size 0.15-2, size over life x1 -> x1.4        -> SIZE + GROW
--   colour flashing up and down over life         -> Brightness flicker
--   local space                                   -> arcs stored relative to the root part, so they follow the player
-- Nothing else: no screen grading, no strike, nothing on the ground. A light on the player flickers with the arcs.
local Players = game:GetService("Players")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")

local Remote = RS:WaitForChild("LightningAuraRemote")
local VFX = RS:WaitForChild("LightningAuraVFX")
local localPlayer = Players.LocalPlayer
local KEY = Enum.KeyCode.H

-- ===== tunables =====
-- the bolt texture at 6 step thresholds (0.05 = full bolt with its glow ... 0.7 = only the white-hot core)
local FRAMES = {
	"rbxassetid://121148394562345", "rbxassetid://101237644428509", "rbxassetid://101843102863041",
	"rbxassetid://97228370085593", "rbxassetid://85075267819821", "rbxassetid://134496491807233",
}
-- "strength over lifetime": {age 0..1 up to, frame}: pops in thin, swells to full, fizzles to the core, gone
local STRENGTH = { { 0.08, 4 }, { 0.22, 2 }, { 0.42, 1 }, { 0.56, 2 }, { 0.7, 3 }, { 0.82, 5 }, { 1.0, 6 } }
local CONST_RATE = 4                 -- arcs per second, always
local BURST_EVERY = { 0.25, 0.6 }    -- plus a periodic burst every this many seconds ...
local BURST_COUNT = { 2, 4 }         -- ... of this many arcs
local LIFE = { 0.18, 0.35 }
local SIZE = { 0.6, 3.0 }            -- arc chord length (studs), biased small
local GROW = 1.4                     -- size over life x1 -> x1.4
local RADIUS = { 0.25, 0.7 }         -- how far off the body surface the arcs sit
local BOW = 0.45                     -- how much an arc bows out (x its length)
local TEX_STUDS = 17                 -- studs of beam per texture tile (sets the zig-zag density) ...
local TEX_WIDTH = 2.1                -- ... and the matching beam width so the bolt keeps its proportions
local SCROLL = { 0.06, 0.14 }        -- texture tiles per second (the scrolling shimmer), random direction
local BRIGHT = { 3, 5 }              -- "HDR" brightness, flashing between these
local POOL = 70

local localFx = Instance.new("Folder"); localFx.Name = "LightningAuraLocalFX"; localFx.Parent = workspace
task.spawn(function()
	local decals = {}
	for _, id in ipairs(FRAMES) do local d = Instance.new("Decal"); d.Texture = id; table.insert(decals, d) end
	pcall(function() ContentProvider:PreloadAsync(decals) end)
end)

local function rnd(r) return r[1] + math.random() * (r[2] - r[1]) end

-- ===== arc pool: Beams between two attachments on one anchored holder =====
local holder = Instance.new("Part")
holder.Name = "ArcHolder"; holder.Anchored = true; holder.CanCollide = false; holder.CanQuery = false; holder.CanTouch = false
holder.Transparency = 1; holder.Size = Vector3.one; holder.CFrame = CFrame.new(); holder.Parent = localFx
local free = {}
for i = 1, POOL do
	local a0 = Instance.new("Attachment"); a0.Parent = holder
	local a1 = Instance.new("Attachment"); a1.Parent = holder
	local b = Instance.new("Beam")
	b.Attachment0 = a0; b.Attachment1 = a1
	b.Texture = FRAMES[1]; b.TextureMode = Enum.TextureMode.Wrap
	b.LightEmission = 1; b.LightInfluence = 0; b.FaceCamera = true; b.Segments = 14
	b.Color = ColorSequence.new(Color3.new(1, 1, 1)); b.Transparency = NumberSequence.new(0)
	b.Enabled = false; b.Parent = holder
	free[i] = { a0 = a0, a1 = a1, beam = b }
end

local live = {}
local function frameAt(age)
	for _, s in ipairs(STRENGTH) do if age <= s[1] then return s[2] end end
	return #FRAMES
end

-- one arc on a player: positions kept in the root part's space so it rides along with them
local function spawnArc(a)
	local s = table.remove(free)
	if not s then return end
	local hrp = a.hrp
	local part = a.parts[math.random(#a.parts)]
	local p = part.CFrame:PointToWorldSpace(Vector3.new((math.random() - 0.5) * part.Size.X, (math.random() - 0.5) * part.Size.Y,
		(math.random() - 0.5) * part.Size.Z))
	local centre = hrp.Position + Vector3.new(0, 0.3, 0)
	local out = (p - centre) * Vector3.new(1, 0.45, 1)
	if out.Magnitude < 0.05 then out = hrp.CFrame.LookVector end
	out = out.Unit
	-- a random direction around the outward axis for the arc to span (so arcs wrap the body at every angle)
	local any = math.abs(out.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis
	local u = out:Cross(any).Unit
	local v = out:Cross(u).Unit
	local ang = math.random() * math.pi * 2
	local tangent = u * math.cos(ang) + v * math.sin(ang)
	local L = SIZE[1] + (SIZE[2] - SIZE[1]) * math.random() ^ 1.6
	local mid = p + out * rnd(RADIUS)
	local cf = hrp.CFrame
	local arc = {
		s = s, root = hrp, born = os.clock(), life = rnd(LIFE), L = L, scale = 0.6 + 0.4 * math.random(),
		midL = cf:PointToObjectSpace(mid), outL = cf:VectorToObjectSpace(out), tanL = cf:VectorToObjectSpace(tangent),
		bright = rnd(BRIGHT), flick = 10 + math.random() * 8,
	}
	local b = s.beam
	b.TextureSpeed = rnd(SCROLL) * (math.random() < 0.5 and -1 or 1)
	b:SetTextureOffset(math.random())
	b.Texture = FRAMES[frameAt(0)]
	b.Enabled = true
	table.insert(live, arc)
	return arc
end

local function updateArc(arc, age)
	local hrp = arc.root
	local g = 1 + (GROW - 1) * age                              -- size over life
	local cf = hrp.CFrame
	local out = cf:VectorToWorldSpace(arc.outL)
	local tan = cf:VectorToWorldSpace(arc.tanL)
	local mid = cf:PointToWorldSpace(arc.midL) + out * (0.25 * arc.L * (g - 1))
	local half = arc.L * g * 0.5
	local p0, p1 = mid - tan * half, mid + tan * half
	local up = out:Cross(tan).Unit
	-- each attachment's Axis (X) points away from the body: the curve bows outward like a slice of a sphere
	arc.s.a0.WorldCFrame = CFrame.fromMatrix(p0, out, up)
	arc.s.a1.WorldCFrame = CFrame.fromMatrix(p1, out, up)
	local b = arc.s.beam
	b.CurveSize0 = arc.L * g * BOW
	b.CurveSize1 = -arc.L * g * BOW
	local w = TEX_WIDTH * arc.scale * g
	b.Width0 = w; b.Width1 = w
	b.TextureLength = TEX_STUDS * arc.scale * g
	b.Texture = FRAMES[frameAt(age)]
	b.Brightness = arc.bright * (0.7 + 0.3 * math.sin((os.clock() - arc.born) * arc.flick * math.pi * 2))   -- colour flashing
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for i = #live, 1, -1 do
		local arc = live[i]
		local age = (now - arc.born) / arc.life
		if age >= 1 or not arc.root.Parent then
			arc.s.beam.Enabled = false
			table.insert(free, arc.s)
			table.remove(live, i)
		else
			updateArc(arc, age)
		end
	end
end)

-- ===== auras =====
local auras = {}
local function startAura(plr, char)
	if auras[plr] then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local parts = {}
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p ~= hrp and p.Transparency < 1 then table.insert(parts, p) end
	end
	if #parts == 0 then return end
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(160, 225, 255); light.Range = 12; light.Brightness = 0
	light.Shadows = false; light.Parent = hrp
	auras[plr] = { char = char, hrp = hrp, parts = parts, light = light, acc = 0, nextBurst = os.clock() + rnd(BURST_EVERY) }
end
local function stopAura(plr)
	local a = auras[plr]
	if not a then return end
	auras[plr] = nil
	TweenService:Create(a.light, TweenInfo.new(0.25), { Brightness = 0 }):Play()
	Debris:AddItem(a.light, 0.3)
end
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	for plr, a in pairs(auras) do
		if not (a.char.Parent and a.hrp.Parent) then stopAura(plr); continue end
		a.acc += dt * CONST_RATE                                  -- low constant rate ...
		while a.acc >= 1 do a.acc -= 1; spawnArc(a) end
		if now >= a.nextBurst then                                -- ... plus periodic bursts
			for _ = 1, math.random(BURST_COUNT[1], BURST_COUNT[2]) do spawnArc(a) end
			a.nextBurst = now + rnd(BURST_EVERY)
		end
		local n = 0
		for _, arc in ipairs(live) do if arc.root == a.hrp then n += 1 end end
		local target = n > 0 and (0.8 + math.min(n, 5) * 0.5) * (0.7 + math.random() * 0.6) or 0
		a.light.Brightness += (target - a.light.Brightness) * math.min(1, dt * 30)
	end
end)

-- ===== power-up animation for your own character =====
local powerTrack
local function loadTrack(char)
	powerTrack = nil
	local id = VFX:GetAttribute("PowerUpAnimId")
	local hum = char:WaitForChild("Humanoid", 10)
	local animator = hum and hum:WaitForChild("Animator", 10)
	if not (animator and id and id ~= 0) then return end
	local anim = Instance.new("Animation"); anim.AnimationId = "rbxassetid://" .. tostring(id)
	powerTrack = animator:LoadAnimation(anim); powerTrack.Priority = Enum.AnimationPriority.Action4
end

-- ===== who has it on =====
local function watch(plr)
	local function onChar(char)
		if plr == localPlayer then task.spawn(loadTrack, char) end
		char:GetAttributeChangedSignal("LightningAura"):Connect(function()
			if char:GetAttribute("LightningAura") then
				if plr == localPlayer and powerTrack then powerTrack:Play(0.05) end
				startAura(plr, char)
			else
				stopAura(plr)
			end
		end)
		char:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.2)
		if char:GetAttribute("LightningAura") then startAura(plr, char) end
	end
	plr.CharacterAdded:Connect(function(char) stopAura(plr); onChar(char) end)
	if plr.Character then task.spawn(onChar, plr.Character) end
end
for _, p in ipairs(Players:GetPlayers()) do watch(p) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(stopAura)
-- safety net: start/stop any aura whose attribute changed while this script was still loading
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, p in ipairs(Players:GetPlayers()) do
			local ch = p.Character
			if ch and ch:GetAttribute("LightningAura") and not auras[p] then startAura(p, ch)
			elseif ch and not ch:GetAttribute("LightningAura") and auras[p] then stopAura(p) end
		end
	end
end)

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.KeyCode ~= KEY then return end
	Remote:FireServer("toggle")
end)
