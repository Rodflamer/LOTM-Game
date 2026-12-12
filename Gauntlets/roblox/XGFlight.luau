-- ReplicatedStorage.EmberGauntlets.XGFlight (2026-11-23): flight BOOST (Space while flying fast, with a usage bar) and the
-- METEOR ENTRY pressure (Ultimate). User: "add a flight boost button that doubles fast flight speed on space that will have
-- a usage bar for both modes" + "add more pressure to the ultimate mode similar to a meteor burning up in the atmosphere".
local UIS, RunService, Tween = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS, game:GetService("RunService"), game:GetService("TweenService")
local Players = game:GetService("Players")
local M = { held = false, energy = 1, touch = false }
local DRAIN, REGEN, WAIT, MIN = 1 / 5, 1 / 7, 0.7, 0.12          -- 5 s of boost, 7 s to refill, 0.7 s pause, must hold 12% to start
local lastUse = 0
-- ---------------------------------------------------------------- the bar
local gui
local function build()
	local g = Instance.new("ScreenGui"); g.Name = "XGBoostGui"; g.ResetOnSpawn = false; g.DisplayOrder = 12; g.IgnoreGuiInset = true
	local f = Instance.new("CanvasGroup"); f.Name = "Bar"; f.AnchorPoint = Vector2.new(0.5, 1); f.Position = UDim2.new(0.5, 0, 1, -132); f.Size = UDim2.fromOffset(280, 34)
	f.BackgroundTransparency = 1; f.GroupTransparency = 1; f.Parent = g
	local label = Instance.new("TextLabel"); label.BackgroundTransparency = 1; label.Size = UDim2.new(1, 0, 0, 15); label.Font = Enum.Font.GothamBold; label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left; label.TextColor3 = Color3.fromRGB(255, 235, 210); label.Text = "BOOST"; label.Parent = f
	local key = label:Clone(); key.TextXAlignment = Enum.TextXAlignment.Right; key.Text = "HOLD SPACE"; key.TextTransparency = 0.25; key.Parent = f
	local back = Instance.new("Frame"); back.Position = UDim2.fromOffset(0, 18); back.Size = UDim2.new(1, 0, 0, 12); back.BackgroundColor3 = Color3.fromRGB(16, 12, 14); back.BackgroundTransparency = 0.25; back.BorderSizePixel = 0; back.Parent = f
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = back
	local st = Instance.new("UIStroke"); st.Thickness = 1.5; st.Color = Color3.fromRGB(255, 140, 50); st.Transparency = 0.35; st.Parent = back
	local fill = Instance.new("Frame"); fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = Color3.new(1, 1, 1); fill.BorderSizePixel = 0; fill.Parent = back
	local fc = bc:Clone(); fc.Parent = fill
	local gr = Instance.new("UIGradient"); gr.Color = ColorSequence.new(Color3.fromRGB(255, 110, 40), Color3.fromRGB(255, 215, 110)); gr.Parent = fill
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = { g = g, f = f, fill = fill, st = st, gr = gr, key = key, label = label }
end
local GOLD = ColorSequence.new(Color3.fromRGB(255, 110, 40), Color3.fromRGB(255, 215, 110))
local BLUE = ColorSequence.new(Color3.fromRGB(45, 110, 255), Color3.fromRGB(170, 225, 255))
local vis, wasUlt = 0, nil
-- called every flight frame; returns true while boosting. fast = flying forward fast, modeOn = Dying Will or Ultimate
function M.update(dt, fast, modeOn, ult)
	if not gui then build() end
	local want = fast and modeOn and (UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonL3) or M.touch or workspace:GetAttribute("XGTestBoost") == true)
	if not want then M.lock = false end
	if M.held then if not want or M.energy <= 0 then M.held = false; M.lock = want end          -- emptied: release Space before it can start again
	elseif want and not M.lock and M.energy >= MIN then M.held = true end
	if M.held then M.energy = math.max(0, M.energy - dt * DRAIN); lastUse = os.clock()
	elseif os.clock() - lastUse > WAIT then M.energy = math.min(1, M.energy + dt * REGEN) end
	local show = modeOn and 1 or 0
	vis += (show - vis) * math.min(1, dt * 8)
	gui.f.GroupTransparency = 1 - vis; gui.f.Visible = vis > 0.02
	gui.fill.Size = UDim2.fromScale(math.max(0.001, M.energy), 1)
	if ult ~= wasUlt then wasUlt = ult; gui.gr.Color = ult and BLUE or GOLD; gui.st.Color = ult and Color3.fromRGB(90, 160, 255) or Color3.fromRGB(255, 140, 50) end
	gui.st.Transparency = M.held and 0 or 0.35
	gui.label.Text = (M.energy < MIN and not M.held) and "RECHARGING" or "BOOST"
	gui.key.TextTransparency = M.held and 1 or 0.25
	return M.held
end
function M.stop() M.held = false; if gui then vis = 0; gui.f.GroupTransparency = 1; gui.f.Visible = false end end
RunService.Heartbeat:Connect(function(dt)          -- it keeps refilling on the ground
	if not M.held and os.clock() - lastUse > WAIT then M.energy = math.min(1, M.energy + dt * REGEN * 0.25) end
end)

-- ---------------------------------------------------------------- meteor entry (Ultimate)
-- A bow shock wrapped round the FRONT of the body: ribbons of plasma leaving the nose and bending back round the shoulders
-- (curved Beams that do NOT face the camera, so the shell keeps its shape from every side), pressure rings lying across the
-- flight path, and short ablation sparks. Everything rides the body: nothing is left hanging behind (user rule).
local folder = workspace:FindFirstChild("XGlovesFX") or workspace
local function NS(...) local k = {} local t = { ... } for i = 1, #t, 2 do k[#k + 1] = NumberSequenceKeypoint.new(t[i], math.clamp(t[i + 1], 0, 100)) end return NumberSequence.new(k) end
local function part() local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = folder; return p end
function M.meteor(char, scale)
	local m = { on = 0, k = scale or 1, rib = {} }
	local h = part()
	for i = 1, 8 do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment"); a0.Parent = h; a1.Parent = h
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = false; b.Segments = 14
		b.Texture = "rbxassetid://93771141522849"; b.TextureMode = Enum.TextureMode.Stretch; b.TextureLength = 1; b.TextureSpeed = 3.2 + (i % 3) * 0.5
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 4.5; b.Transparency = NumberSequence.new(1); b.Parent = h
		m.rib[i] = { a0 = a0, a1 = a1, b = b, ang = i / 8 * math.pi * 2, inner = i % 2 == 0 }
		b.Color = m.rib[i].inner and ColorSequence.new(Color3.fromRGB(240, 250, 255), Color3.fromRGB(90, 170, 255)) or ColorSequence.new(Color3.fromRGB(150, 210, 255), Color3.fromRGB(30, 90, 255))
	end
	local function em(set) local e = Instance.new("ParticleEmitter"); e.LightEmission = 1; e.LightInfluence = 0; e.LockedToPart = true; e.Rate = 0; e.EmissionDirection = Enum.NormalId.Back; for k, v in pairs(set) do e[k] = v end; e.Parent = h; return e end
	m.rings = em({ Texture = "rbxassetid://112886548269748", Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = NumberRange.new(9, 12), Lifetime = NumberRange.new(0.32, 0.4),
		Size = NS(0, 0.5, 0.5, 2.1, 1, 2.9), Transparency = NS(0, 1, 0.2, 0.5, 1, 1), Color = ColorSequence.new(Color3.fromRGB(225, 244, 255), Color3.fromRGB(60, 130, 255)), RotSpeed = NumberRange.new(-200, 200), Brightness = 1.5 })
	m.sparks = em({ Texture = "rbxassetid://82895092147127", Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), SpreadAngle = Vector2.new(38, 38), Speed = NumberRange.new(22, 34), Lifetime = NumberRange.new(0.12, 0.2),
		Size = NS(0, 0.35, 1, 0), Squash = NS(0, 1, 1, 1), Color = ColorSequence.new(Color3.fromRGB(240, 250, 255), Color3.fromRGB(80, 150, 255)), Brightness = 2.5 })
	m.nose = em({ Texture = "rbxassetid://118734239312179", Speed = NumberRange.new(0), Lifetime = NumberRange.new(0.12, 0.18), Size = NS(0, 1.9, 1, 2.4), Transparency = NS(0, 0.6, 1, 1), Color = ColorSequence.new(Color3.fromRGB(150, 205, 255)) })
	function m:step(hrp, vd, amt, over)
		self.on += (amt - self.on) * 0.15
		local on = self.on
		if on < 0.03 then
			if self.lit then self.lit = false; self.rings.Rate, self.sparks.Rate, self.nose.Rate = 0, 0, 0; for _, r in ipairs(self.rib) do r.b.Enabled = false end end
			return
		end
		if not self.lit then self.lit = true; for _, r in ipairs(self.rib) do r.b.Enabled = true end end
		local k = self.k * (1 + 0.25 * over)
		local t = os.clock()
		local nose = hrp.Position + vd * (4.1 + 0.15 * math.sin(t * 41)) * k
		local u = vd:Cross(math.abs(vd.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
		local v = vd:Cross(u)
		h.CFrame = CFrame.lookAt(nose, nose + vd, math.abs(vd.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis)
		for i, r in ipairs(self.rib) do
			local a = r.ang + t * 0.9
			local rad = u * math.cos(a) + v * math.sin(a)
			local R = (r.inner and 1.9 or 2.6) * k * (1 + 0.06 * math.sin(t * 23 + i * 2))
			local L = (r.inner and 4.4 or 6.2) * k * (0.85 + 0.15 * over)
			r.a0.WorldCFrame = CFrame.fromMatrix(nose - vd * (r.inner and 0.5 or 0), rad, vd)             -- leaves the nose outward
			r.a1.WorldCFrame = CFrame.fromMatrix(nose - vd * L + rad * R, -vd, rad)                      -- and bends back along the body
			r.b.CurveSize0 = R * 1.1; r.b.CurveSize1 = L * 0.55
			r.b.Width0 = 0.9 * k; r.b.Width1 = (r.inner and 1.9 or 2.8) * k
			local th = 1 - on * (r.inner and 0.92 or 0.8)
			r.b.Transparency = NS(0, math.min(1, th + 0.15), 0.25, th, 0.6, th + (1 - th) * 0.55, 1, 1)
		end
		self.rings.Rate = 9 * on * (1 + over); self.sparks.Rate = 60 * on * (1 + over); self.nose.Rate = 16 * on
	end
	function m:destroy() h:Destroy() end
	return m
end
return M
