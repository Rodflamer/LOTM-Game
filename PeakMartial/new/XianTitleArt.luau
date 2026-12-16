-- XianTitleArt (2026-12-15): the scenery behind the intro AND the title screen, so one dissolves into the other.
-- Ink mountains in three ranges, mist, a low moon, stars, rising Qi motes. Layout is seeded and the drift runs on the
-- shared clock, so two copies built a moment apart look the same.
local TS, Run = game:GetService("TweenService"), game:GetService("RunService")
local M = {}
local C3, U, V2 = Color3.fromRGB, UDim2.new, Vector2.new
local function mk(c, p, props) local o = Instance.new(c); for k, v in pairs(props) do o[k] = v end; o.Parent = p; return o end
local function circ(o) mk("UICorner", o, { CornerRadius = UDim.new(1, 0) }); return o end
function M.build(parent, z)
	z = z or 1
	local R, alive = Random.new(7), true
	local root = mk("Frame", parent, { Name = "TitleArt", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0, ZIndex = z, ClipsDescendants = true })
	mk("UIGradient", root, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(12, 10, 24)), ColorSequenceKeypoint.new(0.45, C3(40, 26, 58)), ColorSequenceKeypoint.new(0.68, C3(84, 46, 62)), ColorSequenceKeypoint.new(1, C3(10, 8, 16)) }) })
	for _ = 1, 46 do
		local s = R:NextInteger(1, 3)
		local st = circ(mk("Frame", root, { Size = U(0, s, 0, s), Position = U(R:NextNumber(), 0, R:NextNumber() * 0.42, 0), BackgroundColor3 = C3(235, 225, 255), BackgroundTransparency = R:NextNumber(0.2, 0.6), BorderSizePixel = 0, ZIndex = z + 1 }))
		TS:Create(st, TweenInfo.new(R:NextNumber(1.5, 4), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.92 }):Play()
	end
	for i = 1, 7 do          -- soft halo: faint discs stacked, so the glow falls off smoothly toward the edge
		local d = 0.13 + i * 0.05
		circ(mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.77, 0, 0.27, 0), Size = U(d, 0, d, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundColor3 = C3(255, 190, 130), BackgroundTransparency = 0.955, BorderSizePixel = 0, ZIndex = z + 2 }))
	end
	circ(mk("Frame", root, { AnchorPoint = V2(0.5, 0.5), Position = U(0.77, 0, 0.27, 0), Size = U(0.12, 0, 0.12, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundColor3 = C3(255, 228, 180), BorderSizePixel = 0, ZIndex = z + 3 }))
	local ranges = {}
	local spec = { { 0.62, C3(62, 40, 84), 7, 0.2, 0.36, 0.006 }, { 0.73, C3(36, 24, 54), 8, 0.17, 0.3, 0.012 }, { 0.85, C3(17, 13, 27), 9, 0.15, 0.27, 0.02 } }
	for L, sp in ipairs(spec) do
		local zz = z + 2 + L * 2
		local lay = mk("Frame", root, { Size = U(1.3, 0, 1, 0), Position = U(-0.15, 0, 0, 0), BackgroundTransparency = 1, ZIndex = zz })
		for i = 1, sp[3] do
			local sz = R:NextNumber(sp[4], sp[5])
			mk("Frame", lay, { AnchorPoint = V2(0.5, 0.5), Position = U((i - 0.5) / sp[3] + R:NextNumber(-0.04, 0.04), 0, sp[1], 0), Size = U(sz, 0, sz, 0), SizeConstraint = Enum.SizeConstraint.RelativeYY, Rotation = 45, BackgroundColor3 = sp[2], BorderSizePixel = 0, ZIndex = zz })
		end
		mk("Frame", lay, { Position = U(0, 0, sp[1], 0), Size = U(1, 0, 1.2 - sp[1], 0), BackgroundColor3 = sp[2], BorderSizePixel = 0, ZIndex = zz })
		local mist = mk("Frame", root, { Position = U(-0.2, 0, sp[1] - 0.06, 0), Size = U(1.4, 0, 0.12, 0), BackgroundColor3 = C3(210, 180, 225), BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = zz + 1 })
		mk("UIGradient", mist, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(1, 1) }) })
		table.insert(ranges, { lay, sp[6], mist, sp[1] - 0.06 })
	end
	local motes = mk("Frame", root, { Size = U(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = z + 10 })
	for _ = 1, 22 do
		task.spawn(function()
			task.wait(math.random() * 6)
			while alive and motes.Parent do
				local s = math.random(2, 5)
				local ok, m = pcall(function() return circ(mk("Frame", motes, { Size = U(0, s, 0, s), Position = U(math.random(), 0, 1.02, 0), BackgroundColor3 = C3(255, 205, 120), BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = z + 10 })) end)
				if not ok then break end
				local dur = math.random(60, 110) / 10
				TS:Create(m, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Position = U(m.Position.X.Scale + (math.random() - 0.5) * 0.08, 0, math.random(25, 60) / 100, 0), BackgroundTransparency = 1 }):Play()
				task.wait(dur); m:Destroy()
			end
		end)
	end
	local con = Run.RenderStepped:Connect(function()
		local t = os.clock()
		for L, r in ipairs(ranges) do
			r[1].Position = U(-0.15 + math.sin(t * 0.07 + L) * r[2], 0, 0, 0)
			r[3].Position = U(-0.2 + math.sin(t * 0.11 + L * 2) * r[2] * 3, 0, r[4], 0)
		end
	end)
	return { root = root, stop = function() alive = false; con:Disconnect(); if root.Parent then root:Destroy() end end }
end
return M
