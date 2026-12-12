-- 道途 THE PATH OF XIAN  -  Intro Screen v3
-- Blackhole cultivator, no boxes, circle starts at top and descends

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local RNG       = Random.new()

-- ── ScreenGui ─────────────────────────────────────────────────────────────────
local sg = Instance.new("ScreenGui")
sg.Name            = "XianIntroScreen"
sg.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder    = 999
sg.ResetOnSpawn    = false
sg.IgnoreGuiInset  = true
sg.Parent          = playerGui

local coverBg = Instance.new("Frame")
coverBg.Size             = UDim2.new(1,0,1,0)
coverBg.BackgroundColor3 = Color3.fromRGB(2,2,10)
coverBg.BorderSizePixel  = 0
coverBg.ZIndex           = 0
coverBg.Parent           = sg

local bg = Instance.new("Frame")
bg.Size             = UDim2.new(1,0,1,0)
bg.BackgroundColor3 = Color3.fromRGB(2,2,10)
bg.BorderSizePixel  = 0
bg.ZIndex           = 1
bg.Parent           = sg

-- ── Stars  -  three depth layers ────────────────────────────────────────────────
local function makeStarLayer(count, minSz, maxSz, minB, maxB, zIdx, drift)
	for _ = 1, count do
		local s  = Instance.new("Frame")
		local sz = RNG:NextInteger(minSz, maxSz)
		s.Size   = UDim2.new(0,sz,0,sz)
		s.Position = UDim2.new(RNG:NextNumber(),0,RNG:NextNumber(),0)
		local b  = RNG:NextInteger(minB, maxB)
		local tint = RNG:NextInteger(1,3)
		s.BackgroundColor3 = tint==1 and Color3.fromRGB(b,b,b)
			or tint==2 and Color3.fromRGB(math.max(0,b-20),math.max(0,b-10),b)
			or Color3.fromRGB(b,math.max(0,b-10),math.max(0,b-30))
		s.BorderSizePixel       = 0
		s.BackgroundTransparency= RNG:NextNumber(0.1,0.55)
		s.ZIndex = zIdx; s.Parent = bg
		local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=s
		TweenService:Create(s,TweenInfo.new(RNG:NextNumber(1.2,3.8),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
			{BackgroundTransparency=RNG:NextNumber(0.5,0.95)}):Play()
		if drift>0 then
			local cx,cy = s.Position.X.Scale, s.Position.Y.Scale
			local t0 = tick()+RNG:NextNumber(0,100)
			RunService.Heartbeat:Connect(function()
				if not s.Parent then return end
				local t=tick()-t0
				s.Position=UDim2.new((cx+math.sin(t*drift)*0.004)%1,0,(cy+math.cos(t*drift*0.7)*0.002)%1,0)
			end)
		end
	end
end
makeStarLayer(180,1,2,140,220,2,0)
makeStarLayer(60,2,3,180,255,3,0.015)
makeStarLayer(20,3,4,220,255,4,0.04)

-- ── Planets ───────────────────────────────────────────────────────────────────
local function makePlanet(cx,cy,r,r1,g1,b1,r2,g2,b2,zidx,speed,orbitR)
	local cont=Instance.new("Frame"); cont.Size=UDim2.new(0,r*2+24,0,r*2+24)
	cont.AnchorPoint=Vector2.new(0.5,0.5); cont.Position=UDim2.new(cx,0,cy,0)
	cont.BackgroundTransparency=1; cont.ZIndex=zidx; cont.Parent=bg
	local aura=Instance.new("Frame"); aura.Size=UDim2.new(0,r*2+26,0,r*2+26)
	aura.AnchorPoint=Vector2.new(0.5,0.5); aura.Position=UDim2.new(0.5,0,0.5,0)
	aura.BackgroundColor3=Color3.fromRGB(r1,g1,b1); aura.BackgroundTransparency=0.80
	aura.BorderSizePixel=0; aura.ZIndex=zidx; aura.Parent=cont
	local ac=Instance.new("UICorner"); ac.CornerRadius=UDim.new(1,0); ac.Parent=aura
	local planet=Instance.new("Frame"); planet.Size=UDim2.new(0,r*2,0,r*2)
	planet.AnchorPoint=Vector2.new(0.5,0.5); planet.Position=UDim2.new(0.5,0,0.5,0)
	planet.BackgroundColor3=Color3.fromRGB(r1,g1,b1); planet.BorderSizePixel=0
	planet.ZIndex=zidx+1; planet.Parent=cont
	local pc=Instance.new("UICorner"); pc.CornerRadius=UDim.new(1,0); pc.Parent=planet
	local grad=Instance.new("UIGradient")
	grad.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(r2,g2,b2)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(math.max(0,r1-55),math.max(0,g1-55),math.max(0,b1-55))),
	}); grad.Rotation=42; grad.Parent=planet
	TweenService:Create(aura,TweenInfo.new(2.2+RNG:NextNumber(0,1.2),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
		{BackgroundTransparency=0.68,Size=UDim2.new(0,r*2+34,0,r*2+34)}):Play()
	if speed~=0 then
		local t0=tick()+RNG:NextNumber(0,math.pi*2)
		RunService.Heartbeat:Connect(function()
			if not cont.Parent then return end
			local t=tick()-t0
			cont.Position=UDim2.new(cx,math.sin(t*speed)*orbitR,cy,math.cos(t*speed*0.55)*orbitR*0.3)
		end)
	end
end
makePlanet(0.07,0.16,52,70,120,200,110,170,255,5,0.11,16)
makePlanet(0.88,0.11,36,200,95,35,255,155,55,5,0.17,11)
makePlanet(0.83,0.76,66,130,55,175,195,95,250,5,0.08,20)
makePlanet(0.11,0.83,42,55,175,115,90,235,155,5,0.13,13)
makePlanet(0.50,0.07,26,250,75,95,255,135,135,5,0.21,9)
makePlanet(0.93,0.49,22,175,195,255,215,235,255,5,0.29,7)

-- ── BLACKHOLE  -  central gravitational singularity ─────────────────────────────
-- Accretion disk (outer ring, warm orange-gold)
local diskOuter=Instance.new("Frame"); diskOuter.Size=UDim2.new(0,220,0,220)
diskOuter.AnchorPoint=Vector2.new(0.5,0.5); diskOuter.Position=UDim2.new(0.5,0,0.5,0)
diskOuter.BackgroundTransparency=1; diskOuter.BorderSizePixel=0; diskOuter.ZIndex=6; diskOuter.Parent=bg
local doC=Instance.new("UICorner"); doC.CornerRadius=UDim.new(1,0); doC.Parent=diskOuter
local doS=Instance.new("UIStroke"); doS.Color=Color3.fromRGB(255,170,40); doS.Thickness=6; doS.Transparency=0.35; doS.Parent=diskOuter
TweenService:Create(doS,TweenInfo.new(2.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.72}):Play()
TweenService:Create(diskOuter,TweenInfo.new(3.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=UDim2.new(0,238,0,238)}):Play()

-- Inner disk ring (hot blue-white)
local diskInner=Instance.new("Frame"); diskInner.Size=UDim2.new(0,160,0,160)
diskInner.AnchorPoint=Vector2.new(0.5,0.5); diskInner.Position=UDim2.new(0.5,0,0.5,0)
diskInner.BackgroundTransparency=1; diskInner.BorderSizePixel=0; diskInner.ZIndex=7; diskInner.Parent=bg
local diC=Instance.new("UICorner"); diC.CornerRadius=UDim.new(1,0); diC.Parent=diskInner
local diS=Instance.new("UIStroke"); diS.Color=Color3.fromRGB(180,220,255); diS.Thickness=3; diS.Transparency=0.4; diS.Parent=diskInner
TweenService:Create(diS,TweenInfo.new(1.9,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.75}):Play()

-- Singularity: pure black circle
local blackhole=Instance.new("Frame"); blackhole.Size=UDim2.new(0,90,0,90)
blackhole.AnchorPoint=Vector2.new(0.5,0.5); blackhole.Position=UDim2.new(0.5,0,0.5,0)
blackhole.BackgroundColor3=Color3.fromRGB(0,0,0); blackhole.BorderSizePixel=0; blackhole.ZIndex=8; blackhole.Parent=bg
local bhC=Instance.new("UICorner"); bhC.CornerRadius=UDim.new(1,0); bhC.Parent=blackhole

-- Photon ring (thin bright ring just outside singularity)
local photon=Instance.new("Frame"); photon.Size=UDim2.new(0,102,0,102)
photon.AnchorPoint=Vector2.new(0.5,0.5); photon.Position=UDim2.new(0.5,0,0.5,0)
photon.BackgroundTransparency=1; photon.BorderSizePixel=0; photon.ZIndex=7; photon.Parent=bg
local phC=Instance.new("UICorner"); phC.CornerRadius=UDim.new(1,0); phC.Parent=photon
local phS=Instance.new("UIStroke"); phS.Color=Color3.fromRGB(255,240,160); phS.Thickness=2; phS.Transparency=0.1; phS.Parent=photon
TweenService:Create(phS,TweenInfo.new(0.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.55}):Play()

-- Gravitational lensing glow (large faint purple-blue aura behind everything)
local gravGlow=Instance.new("Frame"); gravGlow.Size=UDim2.new(0,320,0,320)
gravGlow.AnchorPoint=Vector2.new(0.5,0.5); gravGlow.Position=UDim2.new(0.5,0,0.5,0)
gravGlow.BackgroundColor3=Color3.fromRGB(40,20,80); gravGlow.BackgroundTransparency=0.85
gravGlow.BorderSizePixel=0; gravGlow.ZIndex=5; gravGlow.Parent=bg
local ggC=Instance.new("UICorner"); ggC.CornerRadius=UDim.new(1,0); ggC.Parent=gravGlow
TweenService:Create(gravGlow,TweenInfo.new(3.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
	{BackgroundTransparency=0.75,Size=UDim2.new(0,360,0,360)}):Play()

-- ── Cultivator: the CIRCLE starts at TOP, floats down to center ───────────────
-- The blackhole IS the cultivator's core  -  circle of Qi energy at the top
-- The figure appears below the blackhole

local figCont=Instance.new("Frame"); figCont.Size=UDim2.new(0,140,0,80)
figCont.AnchorPoint=Vector2.new(0.5,0.5); figCont.Position=UDim2.new(0.5,0,0.78,0)
figCont.BackgroundTransparency=1; figCont.ZIndex=8; figCont.Parent=bg

-- Cultivator body (no boxes  -  pure text symbols, transparent background)
local bodyRows={
	{y=0,  text="I    I", size=18, col=Color3.fromRGB(150,200,255)},
	{y=22, text="~~~~",   size=10, col=Color3.fromRGB(90,140,220)},
}
for _,r in ipairs(bodyRows) do
	local lbl2=Instance.new("TextLabel"); lbl2.BackgroundTransparency=1
	lbl2.Size=UDim2.new(1,0,0,r.size+4); lbl2.Position=UDim2.new(0,0,0,r.y)
	lbl2.Text=r.text; lbl2.Font=Enum.Font.GothamBold; lbl2.TextSize=r.size
	lbl2.TextColor3=r.col; lbl2.TextXAlignment=Enum.TextXAlignment.Center
	lbl2.TextTransparency=1; lbl2.ZIndex=9; lbl2.Parent=figCont
end

-- ── Title ─────────────────────────────────────────────────────────────────────
local title=Instance.new("TextLabel"); title.Size=UDim2.new(0.7,0,0,58)
title.AnchorPoint=Vector2.new(0.5,1); title.Position=UDim2.new(0.5,0,0.28,0)
title.BackgroundTransparency=1; title.Text="XIAN"; title.Font=Enum.Font.GothamBold
title.TextSize=72; title.TextColor3=Color3.fromRGB(210,235,255)
title.TextXAlignment=Enum.TextXAlignment.Center; title.ZIndex=10; title.Parent=bg
title.TextXAlignment=Enum.TextXAlignment.Center; title.ZIndex=10; title.Parent=bg


local subtitle=Instance.new("TextLabel"); subtitle.Size=UDim2.new(0.65,0,0,22)
subtitle.AnchorPoint=Vector2.new(0.5,1); subtitle.Position=UDim2.new(0.5,0,0.335,0)
subtitle.BackgroundTransparency=1; subtitle.Text="PATH OF CULTIVATION"
subtitle.Font=Enum.Font.GothamBold; subtitle.TextSize=16
subtitle.TextColor3=Color3.fromRGB(140,195,255); subtitle.TextXAlignment=Enum.TextXAlignment.Center
subtitle.ZIndex=10; subtitle.Parent=bg


local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(0.55,0,0,18)
hint.AnchorPoint = Vector2.new(0.5,1)
hint.Position = UDim2.new(0.5,0,0.94,0)
hint.BackgroundTransparency = 1
hint.Text = "Click anywhere to begin your cultivation"
hint.Font = Enum.Font.Gotham
hint.TextSize = 13
hint.TextColor3 = Color3.fromRGB(110,155,200)
hint.TextXAlignment = Enum.TextXAlignment.Center
hint.ZIndex = 10
hint.Parent = bg

-- ── Blank everything to transparent for fade-in ───────────────────────────────
bg.BackgroundTransparency=1
for _,d in ipairs(bg:GetDescendants()) do
	if d:IsA("TextLabel") then d.TextTransparency=1
	elseif d:IsA("Frame") and d~=bg then d.BackgroundTransparency=1 end
end

-- ── Fade-in sequence ──────────────────────────────────────────────────────────
TweenService:Create(bg,TweenInfo.new(0.9,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
	{BackgroundTransparency=0}):Play()
task.wait(0.3)

-- Restore gravitational glow
TweenService:Create(gravGlow,TweenInfo.new(1.4,Enum.EasingStyle.Sine),{BackgroundTransparency=0.85}):Play()
task.wait(0.1)
-- Restore disks
TweenService:Create(diskOuter,TweenInfo.new(1.2,Enum.EasingStyle.Sine),{BackgroundTransparency=1}):Play()
TweenService:Create(diskInner,TweenInfo.new(1.0,Enum.EasingStyle.Sine),{BackgroundTransparency=1}):Play()
task.wait(0.1)
-- Restore blackhole
TweenService:Create(blackhole,TweenInfo.new(0.8,Enum.EasingStyle.Quad),{BackgroundTransparency=0}):Play()
task.wait(0.15)
-- Titles
TweenService:Create(title,   TweenInfo.new(1.1,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()
task.wait(0.18)
TweenService:Create(subtitle,TweenInfo.new(1.1,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()
task.wait(0.20)
TweenService:Create(hint,TweenInfo.new(1.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0.2}):Play()
TweenService:Create(hint,TweenInfo.new(1.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{TextTransparency=0.7}):Play()
TweenService:Create(hint,TweenInfo.new(1.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{TextTransparency=0.7}):Play()

-- Figure body text fades in
for _,d in ipairs(figCont:GetDescendants()) do
	if d:IsA("TextLabel") then
		TweenService:Create(d,TweenInfo.new(1.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()
		task.wait(0.06)
	end
end

-- Planets fade in
task.spawn(function()
	for _,d in ipairs(bg:GetDescendants()) do
		if d:IsA("Frame") and d~=bg and d~=gravGlow and d~=blackhole and d~=diskOuter and d~=diskInner and d~=photon and d~=figCont then
			if d.BackgroundTransparency<0.98 then
				TweenService:Create(d,TweenInfo.new(0.9,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
					{BackgroundTransparency=d.BackgroundTransparency}):Play()
			end
		end
	end
end)

-- ── Hold, then fade out completely into main menu ───────────────────────────
task.wait(4.2)

-- Stop all looping tweens on bg descendants before fade (prevents visual glitches)
for _, d in ipairs(bg:GetDescendants()) do
	if d:IsA("TweenBase") then pcall(function() d:Cancel() end) end
end

-- Fade all text out
local fadeOut = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
for _, d in ipairs(bg:GetDescendants()) do
	if d:IsA("TextLabel") then
		TweenService:Create(d, fadeOut, {TextTransparency=1}):Play()
	end
end
-- Fade all visible frames and strokes
for _, d in ipairs(bg:GetDescendants()) do
	if d:IsA("Frame") and d.BackgroundTransparency < 0.99 then
		TweenService:Create(d, fadeOut, {BackgroundTransparency=1}):Play()
	end
	if d:IsA("UIStroke") then
		TweenService:Create(d, fadeOut, {Transparency=1}):Play()
	end
end
-- Fade the bg frame itself
TweenService:Create(bg, fadeOut, {BackgroundTransparency=1}):Play()
task.wait(1.25)

-- coverBg goes fully opaque — hides everything cleanly
coverBg.BackgroundColor3 = Color3.fromRGB(2,2,10)
coverBg.BackgroundTransparency = 0

-- Destroy bg NOW — kills all planet/star children and their Heartbeat connections
bg:Destroy()

-- Fade coverBg out → main menu revealed from black
TweenService:Create(coverBg, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	{BackgroundTransparency=1}):Play()
task.wait(0.90)

-- Destroy the whole ScreenGui
sg:Destroy()
