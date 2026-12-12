--[[
	GRAVEWROUGHT - settings

	====================================================================================
	=====  HOW TO SWAP THE SWORD MODEL  ================================================
	====================================================================================
	1. Your sword must be ONE part: a MeshPart (or a union) named exactly  Sword
	   (join the pieces in Blender before importing).
	2. Open  ReplicatedStorage > Gravewrought > Set  and delete the old "Sword".
	   Put yours there instead. Turn off Anchored, CanCollide, CanQuery, CanTouch and turn on Massless.
	3. Add an Attachment named exactly  Grip  inside your Sword:
	     - its POSITION = the middle of the handle (where the fist closes)
	     - its FRONT (the Front / -Z side) = pointing along the blade, towards the tip
	   Easiest way: copy the Grip from the old sword before you delete it, paste it into yours,
	   then move and turn it.
	4. Give your Sword a number attribute named  Length  = studs from the Grip to the tip.
	   (The old sword is 5.7.) The summoning uses it so the tip stays on the pages.
	5. Optional: a SurfaceAppearance with a glow mask inside Sword pulses by itself (SWORD_GLOW below),
	   and a PointLight inside Sword switches on when it rises.
	6. The black aura is made for the old blade. It is resized to your Length, but if it does not
	   fit your shape set  SHOW_AURA = false  below.
	That is all: the animation, the hand and the summoning read everything from the Grip.
	====================================================================================
]]
local V = Vector3.new
local M = {}

-- >>>>>>>>>>  SWORD SETTINGS (change these)  <<<<<<<<<<
M.SHOW_AURA = true -- false = no black aura round the blade
M.SWORD_GLOW = 5 -- brightness of the sword's glow mask (the old sword's surface is tinted dark, so it needs a high number)
M.SWORD_GLOW_PULSE = 0.9 -- how much the glow breathes
M.DEFAULT_LENGTH = 5.7 -- used if the Sword has no Length attribute
-- how the hand holds it: position from the LeftHand, and which way the blade points when the arm hangs down
M.HOLD_POSITION = V(0, -0.09, 0)
M.HOLD_DIRECTION = V(-0.3006, -0.3106, -0.9018)
-- when things happen in the summoning (seconds): change the poses themselves in GravewroughtClient, table KEYS
M.SUMMON = 4.1 -- the whole sequence; you are rooted until then
M.RISE_FROM, M.RISE_TO = 1.7, 2.5 -- the sword grows out of the pages
M.REACH_FROM, M.GRAB = 2.62, 2.95 -- it tips over into the hand
-- >>>>>>>>>>  end of the sword settings  <<<<<<<<<<

M.GRIP = CFrame.new(M.HOLD_POSITION) * CFrame.lookAlong(Vector3.zero, M.HOLD_DIRECTION)
local TURN = CFrame.Angles(0, math.pi, 0) -- the importer turns meshes 180 degrees about Y
M.BLADE = { "Sword", "Aura", "AuraCore" }
local oldGrip = CFrame.lookAlong(V(-1.5, -0.94, 0), V(-0.3006, -0.3106, -0.9018))
local AURA = {
	Aura = oldGrip:Inverse() * CFrame.new(-2.4638, -1.6168, -2.8852) * TURN,
	AuraCore = oldGrip:Inverse() * CFrame.lookAlong(V(-2.471, -1.943, -2.913), V(-0.3006, -0.3106, -0.9018)),
}
function M.swordLength(set)
	local s = set:FindFirstChild("Sword")
	return s and s:GetAttribute("Length") or M.DEFAULT_LENGTH
end
-- where a sword piece sits relative to the grip, and how much it is resized
function M.bladeRel(name, set)
	if name == "Sword" then
		local g = set.Sword:FindFirstChild("Grip")
		if not g then warn("Gravewrought: the Sword has no Attachment named Grip") end
		return if g then g.CFrame:Inverse() else CFrame.identity, 1
	end
	local k = M.swordLength(set) / M.DEFAULT_LENGTH
	return CFrame.new(AURA[name].Position * k) * AURA[name].Rotation, k
end

-- the other pieces: at = the centre in R15 rest space
M.PIECES = {
	Upper = { part = "LeftUpperArm", at = V(-1.515, 0.555, 0) },
	Fore = { part = "LeftLowerArm", at = V(-1.6575, -0.185, 0) },
	Hand = { part = "LeftHand", at = V(-1.465, -0.965, -0.1) },
	WingBones = { part = "UpperTorso", at = V(3.1058, 1.8548, 1.737) },
	WingSkin = { part = "UpperTorso", at = V(3.1849, 1.8328, 1.753) },
	WispWing = { part = "UpperTorso", at = V(4.2943, 1.9839, 2.4001) },
}
M.REST = { LeftUpperArm = V(-1.5, 0.36868, 0), LeftLowerArm = V(-1.5, -0.22407, 0), LeftHand = V(-1.5, -0.85005, 0), UpperTorso = V(0, 0.2, 0) }
M.HIDE = { "LeftUpperArm", "LeftLowerArm", "LeftHand" }

-- the tome: the book's own frame has the spine along Y and the pages facing -Z
M.TOME = CFrame.new(0, 0, -0.3175) * TURN
M.HOLSTER = CFrame.new(-0.03, -0.085, -0.13) * TURN
function M.hip(torso) -- right hip, wrapped a little to the back
	return CFrame.new(torso.Size.X / 2 + 0.06, -0.2, torso.Size.Z / 2 + 0.1) * CFrame.Angles(0, math.rad(58), math.rad(6))
end
return M
