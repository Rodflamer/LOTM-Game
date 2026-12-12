-- ReplicatedStorage.EmberGauntlets.XGLanding (2026-11-23): hitting the ground (or a wall) in fast flight.
-- User: "use the blender rocks similar to the charge explosion, make the impact relative to the speed of the player, have
-- rocks rise from the ground to create a crater temporarily, for both states, adjusted to each one's speed".
-- The user's own Blender rocks (PowerChargeVFX.Rocks) rise out of the surface as a broken crater rim (outside: big rocks
-- heaved outward; inside: slabs), more are thrown on arcs, then it all sinks back. Radius, rock size, count, fire, shake and
-- how long it stays all come from the speed: ~120 studs/s base, ~160-325 Dying Will, 300-600 Ultimate.
local RS, RunService, Players = game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Players")
local Flame = require(script.Parent:WaitForChild("XGFlameFX"))
local folder = workspace:FindFirstChild("XGlovesFX") or workspace
local M = {}
local function rnd(a, b) return a + math.random() * (b - a) end
function M.radius(k) return 3.5 + 11 * k end            -- k = speed / 300
local function rocks()
	local f = RS:FindFirstChild("PowerChargeVFX") and RS.PowerChargeVFX:FindFirstChild("Rocks")
	local big, slab = {}, {}
	if f then for _, r in ipairs(f:GetChildren()) do if r:IsA("BasePart") then table.insert(r.Name:find("Slab") and slab or big, r) end end end
	return big, #slab > 0 and slab or big
end
local function rockFrom(list, size, color, mat)
	local src = list[math.random(#list)]
	local p = src:Clone()
	p:ClearAllChildren()
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true
	p.Size = src.Size * (size / math.max(src.Size.X, src.Size.Y, src.Size.Z)) * Vector3.new(rnd(0.85, 1.15), rnd(0.9, 1.25), rnd(0.85, 1.15))
	p.Color = color:Lerp(Color3.new(0, 0, 0), rnd(0, 0.28)); p.Material = mat; p.Transparency = 0
	pcall(function() p.TextureID = "" end)
	p.CastShadow = size > 2
	return p
end
local busy = {}          -- craters alive, oldest first (at most 3 at once)
-- d = { pos, normal, k (speed / 300), ground, char }
function M.play(d)
	local big, slabs = rocks(); if #big == 0 then return end
	local pos, n, k = d.pos, d.normal.Unit, d.k
	local R = M.radius(k)
	local ult = d.char ~= nil and d.char:GetAttribute("XGUlt") == true
	local boosted = ult or k > 0.75
	if not d.ground then R *= 0.6 end                     -- a wall breaks in a smaller bite
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { folder }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex, p.Character) end end
	local dm = workspace:FindFirstChild("Test Dummy"); if dm then table.insert(ex, dm) end
	rp.FilterDescendantsInstances = ex; rp.RespectCanCollide = true
	local function surface(p)
		local h = workspace:Raycast(p + n * 5, n * -12, rp)
		return h and h.Position, h
	end
	local _, h0 = surface(pos)
	local color, mat = Color3.fromRGB(91, 88, 85), Enum.Material.Slate
	if h0 then
		color = (h0.Instance:IsA("Terrain") and workspace.Terrain:GetMaterialColor(h0.Material) or h0.Instance.Color):Lerp(Color3.fromRGB(91, 88, 85), 0.35)
	end
	local u = n:Cross(math.abs(n.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
	local v = n:Cross(u)
	local model = Instance.new("Model"); model.Name = "XGCrater"; model.Parent = folder
	local items = {}
	local hold = 2.6 + 1.6 * math.min(k, 2)
	-- one rock heaved out of the surface: starts sunk, pops up past its place, settles, later sinks back
	local function rim(a, r, size, tilt, list, up, delay)
		local rad = u * math.cos(a) + v * math.sin(a)
		local at = surface(pos + rad * r); if not at then return end
		local p = rockFrom(list, size, color, mat)
		local tan = n:Cross(rad)
		local rest = CFrame.fromMatrix(at + n * size * up, tan, n) * CFrame.Angles(rnd(-0.15, 0.15), rnd(0, 6.28), 0)
		rest = CFrame.new(rest.Position) * CFrame.fromAxisAngle(tan, tilt) * rest.Rotation          -- tilt about the tangent = lean out
		p.CFrame = rest - n * (size * 1.4); p.Parent = model
		table.insert(items, { p = p, rest = rest, sink = size * 1.5, t = delay, dur = rnd(0.16, 0.24) + size * 0.015 })
	end
	local N = math.clamp(math.floor(9 + 9 * k), 10, 26)
	for i = 1, N do          -- the broken rim
		local s = (0.9 + 2.5 * k) * rnd(0.75, 1.35)
		rim(i / N * 6.283 + rnd(-0.12, 0.12), R * rnd(0.66, 0.8), s, math.rad(rnd(22, 46)), big, 0.12, 0.03 + rnd(0, 0.05))
	end
	if k > 0.45 then          -- a second, smaller broken line outside it
		local N2 = math.floor(N * 0.7)
		for i = 1, N2 do rim(i / N2 * 6.283 + rnd(-0.2, 0.2), R * rnd(0.95, 1.1), (0.6 + 1.3 * k) * rnd(0.6, 1.2), math.rad(rnd(10, 40)), big, 0.05, 0.1 + rnd(0, 0.07)) end
	end
	local N3 = math.floor(N * 0.55)
	for i = 1, N3 do rim(i / N3 * 6.283 + 0.3, R * rnd(0.34, 0.5), (1.2 + 2.2 * k) * rnd(0.8, 1.2), math.rad(rnd(8, 18)), slabs, 0.02, 0.02) end
	-- thrown rocks on arcs: out from the centre, land, rest, sink
	local nf = math.clamp(math.floor((5 + 8 * k) * (Flame.quality and Flame.quality() or 1)), 4, 20)
	for i = 1, nf do
		local a = i / nf * 6.283 + rnd(-0.3, 0.3)
		local rad = u * math.cos(a) + v * math.sin(a)
		local s = (0.35 + 0.8 * k) * rnd(0.5, 1.2)
		local p = rockFrom(big, s, color, mat)
		p.CFrame = CFrame.new(pos); p.Parent = model
		local vel = rad * (R * rnd(0.9, 1.7)) + n * rnd(16, 26) * (0.8 + 0.5 * k)
		local axis = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1))
		table.insert(items, { p = p, fly = true, from = pos + n * 0.5, vel = vel, spin = axis.Magnitude > 0.1 and axis.Unit or Vector3.xAxis, rate = rnd(5, 12), size = s, t = 0.02, sink = s * 1.5 })
	end
	if #busy >= 3 then local o = table.remove(busy, 1); o.cut = true end
	local me = {}; table.insert(busy, me)
	-- fire: one flower at the centre + a ring of flame rolling over the rim; Ultimate leaves blue flames standing on the rim
	Flame.cur = d.char or Flame.cur
	Flame.burst(pos + n * 0.6, 1.4 + 1.9 * k, 12, 0.7)
	Flame.ring(pos + n * 0.15, n, 1, R * 1.05, 0.5 + 0.12 * k, { blue = ult, h = 2 + 2.6 * k })
	if boosted and d.ground then task.delay(0.09, function() Flame.ring(pos + n * 0.15, n, R * 0.4, R * 0.78, 0.9 + 0.35 * k, { blue = ult, h = 1.6 + 2 * k }) end) end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if me.cut and t < hold then t0 = os.clock() - hold; t = hold end
		if t > hold + 1.1 then
			conn:Disconnect(); model:Destroy()
			local i = table.find(busy, me); if i then table.remove(busy, i) end
			return
		end
		local sunk = t > hold and ((t - hold) / 1.1) ^ 2 or 0
		for _, it in ipairs(items) do
			if it.fly then
				if not it.landed then
					local e = math.max(0, t - it.t)
					local p = it.from + it.vel * e - Vector3.yAxis * 55 * e * e
					local rot = CFrame.fromAxisAngle(it.spin, e * it.rate)
					if e > 0.12 then
						local last = it.p.Position
						local hit = workspace:Raycast(last, (p - last) + Vector3.new(0, -0.05, 0), rp)
						if hit then it.landed = true; it.rest = CFrame.new(hit.Position + hit.Normal * it.size * 0.18) * rot; p = it.rest.Position elseif e > 3 then it.landed = true; it.rest = CFrame.new(p) end
					end
					it.p.CFrame = CFrame.new(p) * rot
				elseif sunk > 0 then it.p.CFrame = it.rest - Vector3.yAxis * it.sink * sunk end
			elseif sunk > 0 then it.p.CFrame = it.rest - n * it.sink * sunk
			elseif not it.done and t >= it.t then
				local x = math.min(1, (t - it.t) / it.dur)
				local c = 2.2
				local b = 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2          -- Back out: heaved a little too far, then settles
				it.p.CFrame = it.rest - n * it.sink * (1 - b)
				if x >= 1 then it.done = true end
			end
		end
	end)
end
return M
