--!nonstrict
-- Shock-Ram Gauntlet rig. Joins the imported MeshParts with Motor6Ds / Welds and poses them.
--   local rig = ShockRamRig.build(model, character, "R")      -- model = a clone of ShockRam_R, parts named R_<piece>
--   rig.pose.fist = 1; rig.pose.ram = 0.5; rig:apply()        -- call apply() each frame in RunService.PreSimulation
-- pose: fist, index, middle, ring, little, thumb (-1 flat, 0 rest, 1 closed), ram, ram1-3 (0-1), spin (degrees),
--       charge (0-8 coils lit), open (0-1: latches first, then shells), wrist (a CFrame rotation, nil = copy the character's own wrist)
local Data = require(script.Parent.ShockRamRigData)

local Rig = {}
Rig.__index = Rig
local FINGERS = { "Index", "Middle", "Ring", "Little", "Thumb" }
local RIGID = { root = true, weld = true }

local function vec(t, side, pseudo)
	if side == "R" then
		return Vector3.new(t[1], t[2], t[3])
	elseif pseudo then -- a mirrored rotation axis
		return Vector3.new(t[1], -t[2], -t[3])
	end
	return Vector3.new(-t[1], t[2], t[3])
end

-- joint frame in rest (character) space: local X is the hinge / slide axis
local function frame(joint, side)
	local x = vec(joint.axis, side, joint.kind ~= "slide").Unit
	local ref = if math.abs(x.Z) < 0.9 then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
	return CFrame.fromMatrix(vec(joint.pivot, side), x, ref:Cross(x).Unit)
end

local clamp = math.clamp

function Rig.transforms(pose)
	local out = {}
	local fist = pose.fist or 0
	local index = clamp(fist + (pose.index or 0), -1, 1)
	for _, f in FINGERS do
		local t = clamp(fist + (pose[string.lower(f)] or 0), -1, 1)
		if f == "Thumb" and index > 0 then
			t = math.max(t, index) -- the thumb moves aside for a curling index finger
		end
		local set = if t > 0 then Data.fist[f] else Data.open[f]
		for k = 1, 3 do
			out[f .. "_" .. k] = CFrame.Angles(-math.rad(set[k]) * t, 0, 0)
		end
	end
	local open = pose.open or 0
	local shell = clamp((open - 0.35) / 0.65, 0, 1)
	local latch = clamp(open / 0.35, 0, 1)
	local ram = pose.ram or 0
	for name, j in Data.joints do
		if string.sub(name, 1, 5) == "Shell" then
			out[name] = CFrame.Angles(math.rad(j.hi) * shell, 0, 0)
		elseif string.sub(name, 1, 5) == "Latch" then
			out[name] = CFrame.Angles(math.rad(j.hi) * latch, 0, 0)
		elseif name == "Drum" then
			out[name] = CFrame.Angles(math.rad(ram * 60 + (pose.spin or 0)), 0, 0)
		elseif string.sub(name, 1, 3) == "Ram" then
			out[name] = CFrame.new(j.hi * clamp(ram + (pose[string.lower(name)] or 0), 0, 1), 0, 0)
		end
	end
	return out
end

-- rest CFrame of a piece (position = bounding centre; the importer turns every mesh 180 degrees about Y)
function Rig.rest(piece, side)
	return CFrame.new(vec(Data.centres[piece], side)) * CFrame.Angles(0, math.pi, 0)
end

-- C0 / C1 of a joint: parent's lead piece -> this joint's lead piece
function Rig.joint(name, side)
	local j = Data.joints[name]
	local lead = j.pieces[1]
	local parent = Data.joints[j.parent].pieces[1]
	local fr = frame(j, side)
	return parent, lead, Rig.rest(parent, side):Inverse() * fr, Rig.rest(lead, side):Inverse() * fr
end

-- the sleeve's place relative to the lower arm
function Rig.mount(side)
	return CFrame.new(vec(Data.lower_arm, side)):Inverse() * Rig.rest("Sleeve", side)
end

function Rig.build(model, character, side)
	local arm = character:FindFirstChild(if side == "R" then "RightLowerArm" else "LeftLowerArm")
	local function part(piece)
		return assert(model:FindFirstChild(side .. "_" .. piece, true), "missing piece " .. piece)
	end
	for name, j in Data.joints do
		local lead = part(j.pieces[1])
		for _, p in j.pieces do
			local q = part(p)
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, false, true
			if q ~= lead then
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = lead, q
				w.C0 = Rig.rest(j.pieces[1], side):Inverse() * Rig.rest(p, side)
				w.Parent = q
			end
		end
		if j.parent == nil then
			local w = Instance.new("Weld")
			w.Name = "GauntletRoot"
			w.Part0, w.Part1 = arm, lead
			w.C0 = CFrame.new(vec(Data.lower_arm, side)):Inverse() * Rig.rest(j.pieces[1], side)
			w.Parent = lead
		else
			local p0, _, c0, c1 = Rig.joint(name, side)
			local m = Instance.new(if RIGID[j.kind] then "Weld" else "Motor6D")
			m.Name = name
			m.Part0, m.Part1, m.C0, m.C1 = part(p0), lead, c0, c1
			m.Parent = lead
		end
	end
	return Rig.wrap(model, character, side)
end

-- pose a gauntlet somebody else built (the server builds, every client poses)
function Rig.wrap(model, character, side)
	local function part(piece)
		return assert(model:FindFirstChild(side .. "_" .. piece, true), "missing piece " .. piece)
	end
	local motors = {}
	for name, j in Data.joints do
		if j.parent and not RIGID[j.kind] then
			motors[name] = assert(part(j.pieces[1]):FindFirstChild(name), "missing motor " .. name)
		end
	end
	local wrist = character:FindFirstChild(if side == "R" then "RightWrist" else "LeftWrist", true)
	local coils = {}
	for k = 1, 8 do
		coils[k] = part("Coil" .. k):FindFirstChildOfClass("SurfaceAppearance")
	end
	return setmetatable({ side = side, motors = motors, pose = {}, wrist = wrist, model = model, coils = coils, lit = 8 }, Rig)
end

-- still = true: the pose has not changed since the last call, so reuse the joint transforms
function Rig:apply(still)
	if not still or not self.tf then
		self.tf = Rig.transforms(self.pose)
	end
	for name, cf in self.tf do
		self.motors[name].Transform = cf
	end
	local charge = self.pose.charge or 8
	if charge ~= self.lit then -- coils light one by one
		self.lit = charge
		for k, s in self.coils do
			pcall(function()
				s.EmissiveStrength = if charge >= k then Data.glow else 0
			end)
		end
	end
	local rot = self.pose.wrist
	if rot == nil and self.wrist then
		rot = self.wrist.Transform.Rotation
	end
	if rot then -- into the wrist joint's own frame, inside the tested limits
		local fr = frame(Data.joints.Wrist, self.side).Rotation
		local x, y, z = (fr:Inverse() * rot * fr):ToOrientation()
		local l = math.rad(Data.wrist_limit)
		self.motors.Wrist.Transform = CFrame.fromOrientation(
			clamp(x, -l, l),
			if self.side == "R" then clamp(y, -l, 0) else clamp(y, 0, l), -- no bend towards the thumb: it hits the cuff
			clamp(z, -l, l)
		)
	end
end

return Rig
