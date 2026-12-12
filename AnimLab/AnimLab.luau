-- ReplicatedStorage.AnimLab (2026-11-30): author R15 animations in code the way the study says to.
-- Key poses per part, an easing per segment, per-part lag for overlap, then the clip is BAKED on every frame
-- (as Roblox's own default clips are), registered for preview (no upload), and checked with numbers.
--
-- spec = {
--   name = "M1", fps = 60, length = 0.6, loop = false,
--   keys = { -- per part: { t, pitch, yaw, roll, [ease to next], [tx, ty, tz] } in degrees / studs, joint-local
--     RightUpperArm = { { 0, 10, 0, 5, "out" }, { 0.1, 80, 20, 10, "snap" }, ... },
--   },
--   lag = { RightLowerArm = 1, RightHand = 2 }, -- frames (at fps) this part runs behind its own keys (overlap)
--   markers = { { 0.12, "Hit" }, { 0.3, "Cancel" } },
-- }
-- Sign conventions (measured on Roblox's default clips): + pitch swings an upper arm / upper leg FORWARD,
-- - pitch on a lower leg bends the knee, + pitch on a lower arm bends the elbow, - pitch on Upper/LowerTorso leans
-- forward, + pitch on the Head tips it back, + yaw on the LowerTorso brings the right side forward.
local M = {}

local EASE = {
	lin = function(u) return u end,
	sine = function(u) return 0.5 - 0.5 * math.cos(math.pi * u) end, -- breathing, sways: shorter dwell than io
	hold = function(_) return 0 end, -- stepped: stays on this key until the next
	["in"] = function(u) return u * u * u end,
	out = function(u) return 1 - (1 - u) ^ 3 end,
	io = function(u) return if u < 0.5 then 4 * u * u * u else 1 - (-2 * u + 2) ^ 3 / 2 end,
	snap = function(u) return 1 - (1 - u) ^ 5 end, -- arrives almost at once, then creeps in: strikes
	whip = function(u) return u ^ 4 end, -- slow start, all speed at the end: wind into contact
	back = function(u) local c1, c3 = 1.9, 2.9 return 1 + c3 * (u - 1) ^ 3 + c1 * (u - 1) ^ 2 end, -- overshoot, settle
}
M.EASE = EASE

-- the rig's pose tree: part name -> parent part name (from its joints)
local function tree(rig)
	local parent = {}
	for _, j in rig:GetDescendants() do
		if j:IsA("Motor6D") then
			if j.Part0 and j.Part1 then parent[j.Part1.Name] = j.Part0.Name end
		elseif j:IsA("AnimationConstraint") then
			local a0, a1 = j.Attachment0, j.Attachment1
			if a0 and a1 and a0.Parent and a1.Parent then parent[a1.Parent.Name] = a0.Parent.Name end
		end
	end
	return parent
end

-- sample one part's channel set at time t
local function sample(keys, t, length, loop)
	local n = #keys
	if n == 0 then return nil end
	if loop then t = t % length end
	if t <= keys[1][1] and not loop then local k = keys[1] return k[2], k[3], k[4], k[6] or 0, k[7] or 0, k[8] or 0 end
	local a, b
	for i = 1, n do
		local k = keys[i]
		local nx = keys[i + 1]
		if nx and t >= k[1] and t < nx[1] then a, b = k, nx break end
	end
	if not a then
		local last = keys[n]
		if loop then
			-- wrap from the last key to the first (one cycle later)
			local first = keys[1]
			if t >= last[1] then a, b = last, { first[1] + length, first[2], first[3], first[4], first[5], first[6], first[7], first[8] }
			else a, b = { last[1] - length, last[2], last[3], last[4], last[5], last[6], last[7], last[8] }, first end
		else
			return last[2], last[3], last[4], last[6] or 0, last[7] or 0, last[8] or 0
		end
	end
	local span = b[1] - a[1]
	local u = if span > 0 then math.clamp((t - a[1]) / span, 0, 1) else 1
	local e = EASE[a[5] or "io"] or EASE.io
	local w = e(u)
	local function L(i, d) return (a[i] or d) + ((b[i] or d) - (a[i] or d)) * w end
	return L(2, 0), L(3, 0), L(4, 0), L(6, 0), L(7, 0), L(8, 0)
end

-- bake: frames[f][part] = { p, y, r, tx, ty, tz }
function M.bake(spec)
	local fps = spec.fps or 60
	local nf = math.floor(spec.length * fps + 0.5)
	local frames = {}
	for f = 0, nf do
		local t = f / fps
		local fr = {}
		for part, keys in spec.keys do
			local lag = ((spec.lag and spec.lag[part]) or 0) / fps
			local p, y, r, tx, ty, tz = sample(keys, t - lag, spec.length, spec.loop)
			fr[part] = { p, y, r, tx, ty, tz }
		end
		frames[f] = fr
	end
	return frames, nf
end

-- build a KeyframeSequence on the rig's pose tree
function M.build(spec, rig)
	local frames, nf = M.bake(spec)
	local fps = spec.fps or 60
	local parent = tree(rig)
	local ks = Instance.new("KeyframeSequence")
	ks.Name, ks.Loop, ks.Priority = spec.name or "AnimLab", spec.loop == true, spec.priority or Enum.AnimationPriority.Action4
	for f = 0, nf do
		local kf = Instance.new("Keyframe")
		kf.Time = f / fps
		local poses = {}
		local function poseFor(name)
			if poses[name] then return poses[name] end
			local p = Instance.new("Pose")
			p.Name = name
			local v = frames[f][name]
			if v then
				p.CFrame = CFrame.new(v[4], v[5], v[6]) * CFrame.Angles(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))
				p.Weight = 1
			else
				p.Weight = 0
			end
			p.EasingStyle, p.EasingDirection = Enum.PoseEasingStyle.Linear, Enum.PoseEasingDirection.In
			local par = parent[name]
			p.Parent = if par then poseFor(par) else kf
			poses[name] = p
			return p
		end
		for name in spec.keys do poseFor(name) end
		kf.Parent = ks
	end
	for _, m in spec.markers or {} do
		-- a marker sits on the keyframe at (or just after) its time
		local best
		for _, kf in ks:GetChildren() do
			if kf:IsA("Keyframe") and kf.Time >= m[1] - 1e-4 and (not best or kf.Time < best.Time) then best = kf end
		end
		if best then local mk = Instance.new("KeyframeMarker") mk.Name = m[2] mk.Value = m[3] or "" best:AddMarker(mk) end
	end
	return ks, frames, nf
end

-- the numbers before the eyes (study: "author in code, then let numbers judge")
function M.analyze(spec, frames, nf)
	local fps = spec.fps or 60
	local out = {}
	local function ang(v) return Vector3.new(v[1], v[2], v[3]) end
	-- ranges and pops (angular jerk spikes) per part
	for part in spec.keys do
		local lo, hi = { 1e9, 1e9, 1e9 }, { -1e9, -1e9, -1e9 }
		local vel, jerks = {}, {}
		for f = 0, nf do
			local a = frames[f][part]
			for i = 1, 3 do lo[i] = math.min(lo[i], a[i]) hi[i] = math.max(hi[i], a[i]) end
			if f > 0 then vel[f] = (ang(a) - ang(frames[f - 1][part])).Magnitude * fps end
		end
		for f = 3, nf do
			local acc1 = vel[f] - vel[f - 1]
			local acc0 = vel[f - 1] - vel[f - 2]
			jerks[#jerks + 1] = math.abs(acc1 - acc0)
		end
		table.sort(jerks)
		local med = jerks[math.max(1, math.floor(#jerks / 2))] or 0
		local peak = jerks[#jerks] or 0
		local maxV = 0
		for _, v in vel do maxV = math.max(maxV, v) end
		local tag = if med > 0 and peak > 6 * med and peak > 2000 then "  POP?" else ""
		table.insert(out, string.format("%-14s p[%d,%d] y[%d,%d] r[%d,%d] maxV %d deg/s%s", part, lo[1], hi[1], lo[2], hi[2], lo[3], hi[3], maxV, tag))
	end
	table.sort(out)
	-- dead holds: every keyed joint nearly still for more than 6 frames
	local still, worst = 0, 0
	for f = 1, nf do
		local moving = false
		for part in spec.keys do
			if (ang(frames[f][part]) - ang(frames[f - 1][part])).Magnitude * fps > 8 then moving = true break end
		end
		still = if moving then 0 else still + 1
		worst = math.max(worst, still)
	end
	table.insert(out, string.format("longest dead hold: %d frames%s", worst, if worst > 6 * fps / 30 then "  (over 6 frames @30)" else ""))
	-- twinning: left vs right pitch, mirrored in time, correlation at lag 0
	for _, pair in { { "LeftUpperArm", "RightUpperArm" }, { "LeftUpperLeg", "RightUpperLeg" } } do
		if spec.keys[pair[1]] and spec.keys[pair[2]] then
			local a, b = {}, {}
			for f = 0, nf do a[#a + 1] = frames[f][pair[1]][1] b[#b + 1] = frames[f][pair[2]][1] end
			local function mean(x) local s = 0 for _, v in x do s += v end return s / #x end
			local ma, mb = mean(a), mean(b)
			local sab, saa, sbb = 0, 0, 0
			for i = 1, #a do sab += (a[i] - ma) * (b[i] - mb) saa += (a[i] - ma) ^ 2 sbb += (b[i] - mb) ^ 2 end
			local c = if saa > 0 and sbb > 0 then sab / math.sqrt(saa * sbb) else 0
			table.insert(out, string.format("twin %s/%s corr %.2f%s", pair[1], pair[2], c, if c > 0.95 then "  TWINNING" else ""))
		end
	end
	-- loop seam
	if spec.loop then
		local d = 0
		for part in spec.keys do d = math.max(d, (ang(frames[0][part]) - ang(frames[nf][part])).Magnitude) end
		table.insert(out, string.format("loop seam max %.2f deg%s", d, if d > 1 then "  SEAM" else ""))
	end
	return table.concat(out, "\n")
end

-- ===================================================================== foot planting (Loop 3 lesson)
-- Lowering the hips without re-solving the legs floats or sinks the feet. plant() poses the rig at every key of
-- each leg, raycasts the real floor, bisects the knee until the sole touches it, and sets the ankle so the sole is
-- flat (world foot pitch ~ 0). opts.sides = { "Left", "Right" }, opts.skip = { [time] = true } for airborne keys.
local JCACHE = setmetatable({}, { __mode = "k" }) -- rig -> { partName -> {joint, part0, c0, c1} } (Loop 6: scanning every call was too slow for per-frame solving)
local function jointOf(rig, partName)
	local rc = JCACHE[rig]
	if not rc then rc = {} JCACHE[rig] = rc end
	local hit = rc[partName]
	if hit and hit[1].Parent then return hit[1], hit[2], hit[3], hit[4] end
	for _, j in rig:GetDescendants() do
		if j:IsA("Motor6D") and j.Part1 and j.Part1.Name == partName then rc[partName] = { j, j.Part0, j.C0, j.C1 } return j, j.Part0, j.C0, j.C1 end
		if j:IsA("AnimationConstraint") and j.Attachment1 and j.Attachment1.Parent and j.Attachment1.Parent.Name == partName then
			rc[partName] = { j, j.Attachment0.Parent, j.Attachment0.CFrame, j.Attachment1.CFrame }
			return j, j.Attachment0.Parent, j.Attachment0.CFrame, j.Attachment1.CFrame
		end
	end
end
-- forward kinematics: a part's world CFrame for the spec at time t (Part1 = Part0 * C0 * Transform * C1:Inverse())
local function fk(spec, rig, partName, t, override)
	local j, p0, c0, c1 = jointOf(rig, partName)
	if not j then local p = rig:FindFirstChild(partName) return p and p.CFrame end
	local parentCF = fk(spec, rig, p0.Name, t, override)
	local keys = spec.keys[partName]
	local tr = CFrame.identity
	if keys then
		local lag = ((spec.lag and spec.lag[partName]) or 0) / (spec.fps or 60)
		local p, y, r, tx, ty, tz = sample(keys, t - lag, spec.length, spec.loop)
		if override and override[partName] then p = override[partName] end
		tr = CFrame.new(tx, ty, tz) * CFrame.Angles(math.rad(p), math.rad(y), math.rad(r))
	end
	return parentCF * c0 * tr * c1:Inverse()
end
M.fk = fk
function M.plant(spec, rig, opts)
	opts = opts or {}
	local hrp = rig:FindFirstChild("HumanoidRootPart")
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { rig }
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -20, 0), rp)
	local floor = if hit then hit.Position.Y else hrp.Position.Y - 3
	local log = {}
	for _, side in opts.sides or { "Left", "Right" } do
		local knees, foots = spec.keys[side .. "LowerLeg"], spec.keys[side .. "Foot"]
		local foot = rig:FindFirstChild(side .. "Foot")
		if knees and foot then
			for _, k in knees do
				if not (opts.skip and opts.skip[k[1]]) then for _pass = 1, 2 do -- solve, flatten the sole, solve again
					local lag = ((spec.lag and spec.lag[side .. "LowerLeg"]) or 0) / (spec.fps or 60)
					local function err(kneeP)
						local old = k[2]
						k[2] = kneeP
						local fcf = fk(spec, rig, side .. "Foot", k[1] + lag)
						k[2] = old
						-- the sole's lowest corner (with the ankle flat, so the heel/toe do not decide it)
						local lowest = math.huge
						for _, sx in { -0.5, 0.5 } do for _, sz in { -0.5, 0.5 } do
							local w = fcf:PointToWorldSpace(Vector3.new(sx * foot.Size.X, -0.5 * foot.Size.Y, sz * foot.Size.Z))
							lowest = math.min(lowest, w.Y)
						end end
						return lowest - floor
					end
					-- more knee bend (more negative) lifts the foot: bisect between straight-ish and folded
					local lo, hi = -150, -2
					local elo, ehi = err(lo), err(hi)
					if elo * ehi > 0 then
						table.insert(log, string.format("%s knee @%.2f: no solution (%.2f..%.2f), kept", side, k[1], ehi, elo))
					else
						for _ = 1, 18 do
							local mid = (lo + hi) / 2
							local e = err(mid)
							if (e > 0) == (elo > 0) then lo, elo = mid, e else hi, ehi = mid, e end
						end
						local before = k[2]
						k[2] = (lo + hi) / 2
						table.insert(log, string.format("%s knee @%.2f: %d -> %d", side, k[1], before, k[2]))
					end
					-- flat sole: the ankle cancels the leg chain's world pitch (approx: root + hip + knee + foot = 0)
					if foots then
						local root = select(1, sample(spec.keys.LowerTorso or { { 0, 0, 0, 0 } }, k[1], spec.length, spec.loop)) or 0
						local hip = select(1, sample(spec.keys[side .. "UpperLeg"], k[1], spec.length, spec.loop)) or 0
						local want = -(root + hip + k[2])
						for _, fkey in foots do if math.abs(fkey[1] - k[1]) < 1e-3 then fkey[2] = want end end
					end
				end end
			end
		end
	end
	return table.concat(log, "\n")
end

-- ===================================================================== general solver (2026-12-01)
-- Coordinate descent over chosen key channels with joint limits. params = { {key, index, lo, hi}, ... }
-- (index 2 = pitch, 3 = yaw, 4 = roll). cost() reads the rig through M.fk. Returns the final cost.
-- Lessons: always give limits (no anatomically impossible solutions), solve each distinct pose ONCE,
-- seed from the previous pose, and smooth afterwards if solving per frame.
M.LIMITS = {
	UpperArm = { p = { -60, 180 }, y = { -90, 90 }, r = { -90, 120 } }, -- right side; mirror y/r for the left
	LowerArm = { p = { 0, 150 } },
	Hand = { p = { -80, 80 }, r = { -60, 60 } },
	UpperLeg = { p = { -40, 120 }, y = { -45, 45 }, r = { -30, 45 } },
	LowerLeg = { p = { -150, 0 } },
	Foot = { p = { -45, 60 } },
}
function M.solve(params, cost, step0, minStep)
	local best = cost()
	local step = step0 or 12
	while step > (minStep or 0.15) do
		local improved = false
		for _, p in params do
			for _, sg in { 1, -1 } do
				local k, i = p[1], p[2]
				local old = k[i]
				k[i] = math.clamp(old + sg * step, p[3] or -1e9, p[4] or 1e9)
				local c = cost()
				if c < best - 1e-9 then best = c improved = true else k[i] = old end
			end
		end
		if not improved then step = step / 2 end
	end
	return best
end
-- find (or insert) the key of a part at time t (an inserted key takes the curve value at t)
function M.keyAt(spec, part, t, ease)
	local ks = spec.keys[part]
	for _, k in ks do if math.abs(k[1] - t) < 1e-4 then if ease then k[5] = ease end return k end end
	-- the new key takes the CURVE's value at t (not the previous key's), so inserting keys never changes the motion
	local prev = ks[1]
	for _, k in ks do if k[1] < t then prev = k end end
	local p, y, r, tx, ty, tz = sample(ks, t, spec.length, spec.loop)
	local k = { t, p, y, r, ease or prev[5] or "lin", tx, ty, tz }
	table.insert(ks, k)
	table.sort(ks, function(a, b) return a[1] < b[1] end)
	return k
end
-- moving-average smoothing of one channel over a time window (removes solver branch jumps between frames)
function M.smooth(spec, part, idx, t0, t1, radius)
	local ks = spec.keys[part]
	local vals = {}
	for i, k in ks do vals[i] = k[idx] end
	for i, k in ks do
		if k[1] >= t0 and k[1] <= t1 then
			local s, n = 0, 0
			for j = math.max(1, i - radius), math.min(#ks, i + radius) do s += vals[j] n += 1 end
			k[idx] = s / n
		end
	end
end

-- ===================================================================== variants (2026-12-01)
-- mirror(spec): a left/right mirror: swap Left*/Right* channels, negate yaw and roll everywhere (and x translation)
function M.mirror(spec, name)
	local out = { name = name or (spec.name .. "_M"), fps = spec.fps, length = spec.length, loop = spec.loop, keys = {}, lag = {}, markers = spec.markers }
	local function swap(n) if n:sub(1, 4) == "Left" then return "Right" .. n:sub(5) elseif n:sub(1, 5) == "Right" then return "Left" .. n:sub(6) end return n end
	for part, keys in spec.keys do
		local ks = {}
		for _, k in keys do table.insert(ks, { k[1], k[2], -k[3], -k[4], k[5], -(k[6] or 0), k[7] or 0, k[8] or 0 }) end
		out.keys[swap(part)] = ks
	end
	for part, v in spec.lag or {} do out.lag[swap(part)] = v end
	return out
end
-- redirect(spec, mode): turn a reaction authored for a hit from the FRONT into another direction by remapping the
-- spine channels (pelvis, chest, head): "back" negates pitch and z; "right" (hit from the right) turns pitch into roll.
function M.redirect(spec, mode, name)
	local out = { name = name or (spec.name .. "_" .. mode), fps = spec.fps, length = spec.length, loop = spec.loop, keys = {}, lag = spec.lag, markers = spec.markers }
	local SPINE = { LowerTorso = true, UpperTorso = true, Head = true }
	for part, keys in spec.keys do
		local ks = {}
		for _, k in keys do
			local p, y, r, tx, ty, tz = k[2], k[3], k[4], k[6] or 0, k[7] or 0, k[8] or 0
			if SPINE[part] then
				if mode == "back" then p, tz = -p * 0.8, -tz
				elseif mode == "right" then r, p, tx, tz = p, p * 0.2, -tz, 0 -- tip away to the left (+roll on the spine leans left), slide left
				end
			end
			table.insert(ks, { k[1], p, y, r, k[5], tx, ty, tz })
		end
		out.keys[part] = ks
	end
	return out
end

-- springBake(spec, part, idx, f, zeta, r): automatic follow-through. Runs the keyed curve of one channel through
-- t3ssel8r's second-order dynamics (f = natural frequency Hz, zeta = damping, r = initial response) and writes the
-- result back as a key on every frame. zeta < 1 overshoots and settles; r < 0 anticipates; r > 1 leads.
function M.springBake(spec, part, idx, f, zeta, r, lo, hi) -- lo/hi: joint limits (a spring does not know about joints)
	local fps = spec.fps or 60
	local nf = math.floor(spec.length * fps + 0.5)
	local keys = spec.keys[part]
	local k1 = zeta / (math.pi * f)
	local k2 = 1 / ((2 * math.pi * f) ^ 2)
	local k3 = r * zeta / (2 * math.pi * f)
	local function val(t) local v = { sample(keys, t, spec.length, spec.loop) } return v[idx - 1] end
	local dt = 1 / fps
	local x0 = val(0)
	local y, yd, xp = x0, 0, x0
	local out = {}
	for i = 0, nf do
		local t = i * dt
		local x = val(t)
		local xd = (x - xp) / dt
		xp = x
		local k2s = math.max(k2, dt * dt / 2 + dt * k1 / 2, dt * k1)
		y += dt * yd
		yd += dt * (x + k3 * xd - y - k1 * yd) / k2s
		local base = { sample(keys, t, spec.length, spec.loop) }
		local k = { t, base[1], base[2], base[3], "lin", base[4], base[5], base[6] }
		k[idx] = math.clamp(y, lo or -1e9, hi or 1e9)
		out[#out + 1] = k
	end
	spec.keys[part] = out
end

-- preview: register (no upload) and play on a rig; returns the track
function M.play(spec, rig, opts)
	opts = opts or {}
	local ks, frames, nf = M.build(spec, rig)
	local id = game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(ks)
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action4
	track.Looped = opts.looped == true or spec.loop == true
	track:Play(opts.fade or 0, 1, opts.speed or 1)
	return track, M.analyze(spec, frames, nf)
end

-- ===================================================================== loop 11-27 tools (2026-12-02)
-- Part CFrame in the rig root's space (the frame every check below works in).
function M.rootCF(spec, rig, part, t)
	return rig.HumanoidRootPart.CFrame:ToObjectSpace(fk(spec, rig, part, t))
end
-- The 8 box corners of a part at time t, in root space (R15 limbs are thick boxes: test corners, never centres).
function M.corners(spec, rig, part, t)
	local cf, h, out = M.rootCF(spec, rig, part, t), rig[part].Size / 2, {}
	for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do
		out[#out + 1] = cf * Vector3.new(x * h.X, y * h.Y, z * h.Z)
	end end end
	return out
end
-- Height of a part's lowest corner above a floor plane (root-space y). Negative = through the floor.
function M.lowest(spec, rig, part, t, floorY)
	local lo = math.huge
	for _, q in M.corners(spec, rig, part, t) do lo = math.min(lo, q.Y) end
	return lo - (floorY or -2.92)
end
-- Penetration of a part into a box obstacle {min = Vector3, max = Vector3} in root space: sum of squared corner depths.
function M.penetration(spec, rig, part, t, box)
	local s = 0
	for _, q in M.corners(spec, rig, part, t) do
		if q.X > box.min.X and q.X < box.max.X and q.Y > box.min.Y and q.Y < box.max.Y and q.Z > box.min.Z and q.Z < box.max.Z then
			local d = math.min(q.X - box.min.X, box.max.X - q.X, q.Y - box.min.Y, box.max.Y - q.Y, q.Z - box.min.Z, box.max.Z - q.Z)
			s += d * d
		end
	end
	return s
end
-- Continuity solver (Loops 14-27): per frame f0..f1, seed = previous frame only, plus lam * (change)^2.
-- params(t) returns the usual { {key, idx, lo, hi}, ... } for frame t (use keyAt(..., "lin")); cost(t) the goal.
-- prescribe(t, u), optional, sets channels that ARE the motion (elbow in a thrust, knee in a kick) before the solve.
function M.solveCont(spec, f0, f1, params, cost, opts)
	opts = opts or {}
	local fps, lam, prev, worst = spec.fps or 60, opts.lam or 3e-5, opts.seed, 0
	for f = f0, f1 do
		local t = f / fps
		if opts.prescribe then opts.prescribe(t, (f - f0) / math.max(1, f1 - f0)) end
		local ps = params(t)
		if prev then for j, p in ps do p[1][p[2]] = math.clamp(prev[j], p[3] or -1e9, p[4] or 1e9) end end
		local p0 = {}
		for j, p in ps do p0[j] = p[1][p[2]] end
		local e = M.solve(ps, function()
			local r = 0
			for j, p in ps do r += (p[1][p[2]] - p0[j]) ^ 2 end
			return cost(t) + lam * r
		end, opts.step or 8, opts.minStep or 0.2)
		worst = math.max(worst, e)
		prev = {}
		for j, p in ps do prev[j] = p[1][p[2]] end
	end
	return worst, prev
end
-- Speed of a point along time (studs/s) and the frame where it peaks: check strikes peak ON the contact frame.
function M.speedPeak(spec, rig, pointFn, f0, f1)
	local fps, pv, pk, pf, list = spec.fps or 60, nil, 0, f0, {}
	for f = f0, f1 do
		local p = pointFn(f / fps)
		if pv then
			local s = (p - pv).Magnitude * fps
			list[#list + 1] = math.floor(s)
			if s > pk then pk, pf = s, f end
		end
		pv = p
	end
	return pk, pf, list
end
-- Largest per-frame angle change over all parts and channels (pop finder): returns deg/frame, frame, part.
function M.maxStep(spec)
	local F, nf = M.bake(spec)
	local big, at, who = 0, 0, ""
	for f = 1, nf do
		for n in spec.keys do
			for i = 1, 3 do
				local d = math.abs((F[f][n][i] or 0) - (F[f - 1][n][i] or 0))
				if d > big then big, at, who = d, f, n end
			end
		end
	end
	return big, at, who
end
-- Project a root-space point through a camera CFrame (root space) with vertical FOV, 16:9. Returns screen x,y in -1..1.
function M.project(camCF, fov, pt, aspect)
	local q = camCF:PointToObjectSpace(pt)
	if q.Z >= 0 then return Vector2.new(9, 9) end
	local th = math.tan(math.rad(fov) / 2)
	return Vector2.new(q.X / (-q.Z * th * (aspect or 16 / 9)), q.Y / (-q.Z * th))
end
-- Pattern search (Hooke-Jeeves, round 3): coordinate moves like M.solve, PLUS a pattern move along the direction the
-- last sweep travelled. Coordinate descent alone stalls in diagonal valleys (stand up with the feet pinned: hips,
-- thighs and knees must change TOGETHER; any single change makes it worse). Same params/cost contract as M.solve.
function M.solvePattern(params, cost, step0, minStep)
	local function get() local v = {} for i, p in params do v[i] = p[1][p[2]] end return v end
	local function set(v) for i, p in params do p[1][p[2]] = math.clamp(v[i], p[3] or -1e9, p[4] or 1e9) end end
	local step, best = step0 or 12, cost()
	local base = get()
	while step > (minStep or 0.15) do
		-- exploratory sweep around the current point
		for _, p in params do
			for _, sg in { 1, -1 } do
				local k, i = p[1], p[2]
				local old = k[i]
				k[i] = math.clamp(old + sg * step, p[3] or -1e9, p[4] or 1e9)
				local c = cost()
				if c < best - 1e-9 then best = c break else k[i] = old end
			end
		end
		local now = get()
		local moved = false
		for i = 1, #now do if math.abs(now[i] - base[i]) > 1e-9 then moved = true break end end
		if moved then
			-- pattern moves: keep jumping along (now - base) while it keeps paying
			while true do
				local jump = {}
				for i = 1, #now do jump[i] = now[i] + (now[i] - base[i]) end
				set(jump)
				local c = cost()
				if c < best - 1e-9 then best, base, now = c, now, get() else set(now) break end
			end
			base = get()
		else
			step = step / 2
		end
	end
	return best
end
-- Cyclic solve with a WRAPPED seam (round 3, A16): for looping clips. Solves frames 0, step, 2*step ... < N with
-- pattern search, seeded from the previous frame and penalised for change, going round the loop `passes` times so the
-- first frame is finally seeded from the last one. The key at t = length is then written from the solved frame 0
-- (copying the ORIGINAL frame-0 key, as before, left a pop between the last solved frame and the seam).
-- Contact fill (A24): after a sparse solve (step > 1), the in-between frames interpolate joint angles, so contacts
-- sag between good keys. check(t) returns the worst violation (negative = broken, e.g. min of L.lowest calls);
-- every frame below -tol gets its own key, solved alone from its interpolated pose. Returns keys added.
-- Measured on the run: step 2 + fill = 5.5 s vs step 1 = 9 s, same floor (-0.001), steadier contacts.
function M.fillContacts(spec, params, cost, check, opts)
	opts = opts or {}
	local fps, tol, lam = spec.fps or 60, opts.tol or 0.005, opts.lam or 5e-6
	local n, added = math.floor(spec.length * fps + 0.5), 0
	for f = 0, n - 1 do
		local t = f / fps
		if check(t) < -tol then
			added += 1
			local ps = params(t)
			local p0 = {}
			for j, p in ps do p0[j] = p[1][p[2]] end
			M.solvePattern(ps, function()
				local r = 0
				for j, p in ps do r += (p[1][p[2]] - p0[j]) ^ 2 end
				return cost(t) + lam * r
			end, opts.step0 or 4, opts.minStep or 0.15)
		end
	end
	return added
end

function M.solveCycle(spec, params, cost, opts)
	opts = opts or {}
	local fps, step, passes, lam = spec.fps or 60, opts.step or 2, opts.passes or 3, opts.lam or 5e-6 -- 5e-6: measured best (A17)
	local n = math.floor(spec.length * fps + 0.5)
	-- opts.keepSeed: on pass 1, start each frame from its current keys (warm start) instead of the previous frame.
	-- opts.guard (default on): if a frame's cost jumps (> guardK x the previous frame's + guardAdd), re-solve it from
	-- its own current keys and from the middle of every param's range, and keep the best (A22: frame chaining can
	-- drag a whole cycle into a wrong knee basin after one bad frame).
	local guard, gK, gAdd = opts.guard ~= false, opts.guardK or 4, opts.guardAdd or 0.02
	local prev, prevC
	M.guardHits = 0
	for pass = 1, passes do
		for f = 0, n - 1, step do
			local t = f / fps
			local ps = params(t)
			local own = {}
			for j, p in ps do own[j] = p[1][p[2]] end
			if prev and not (opts.keepSeed and pass == 1) then for j, p in ps do p[1][p[2]] = math.clamp(prev[j], p[3] or -1e9, p[4] or 1e9) end end
			local p0 = {}
			for j, p in ps do p0[j] = p[1][p[2]] end
			local function obj()
				local r = 0
				for j, p in ps do r += (p[1][p[2]] - p0[j]) ^ 2 end
				return cost(t) + lam * r
			end
			M.solvePattern(ps, obj, opts.step0 or 8, opts.minStep or 0.15)
			local c = cost(t)
			if guard and prevC and c > gK * prevC + gAdd then
				M.guardHits += 1
				local best, bestV = obj(), {}
				for j, p in ps do bestV[j] = p[1][p[2]] end
				local mid = {}
				for j, p in ps do mid[j] = ((p[3] or -90) + (p[4] or 90)) / 2 end
				for _, seed in { own, mid } do
					for j, p in ps do p[1][p[2]] = math.clamp(seed[j], p[3] or -1e9, p[4] or 1e9) end
					M.solvePattern(ps, obj, 24, opts.minStep or 0.15)
					local o = obj()
					if o < best then best = o for j, p in ps do bestV[j] = p[1][p[2]] end end
				end
				for j, p in ps do p[1][p[2]] = bestV[j] end
				c = cost(t)
			end
			prev, prevC = {}, c
			for j, p in ps do prev[j] = p[1][p[2]] end
		end
	end
	-- the seam key mirrors the solved frame 0 for every keyed part touched by params
	local first = params(0)
	for _, p in first do
		local part
		for name, ks in spec.keys do for _, k in ks do if k == p[1] then part = name end end end
		if part then
			local endk = M.keyAt(spec, part, spec.length, "lin")
			endk[p[2]] = p[1][p[2]]
		end
	end
end
-- Prop handoff (Loop 26): the receiving hand's grip is captured AT the transfer frame, so the prop cannot pop.
function M.captureGrip(handCF, propCF)
	return handCF:Inverse() * propCF -- prop = hand * grip
end

return M
