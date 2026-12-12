-- HandCannonRig: shared numbers for the twin hand cannons (server + clients).
-- Gun space: +X = muzzle, +Y = top of the slide, Z = side. Frame.GripPoint = where the hand holds it.
local M = {}

-- holster: hanging on the outside of each hip, muzzle down and a little forward, grip up with the backstrap to the rear
function M.holsterCF(hipPart, side, grip)
	local s = side == "Right" and 1 or -1
	local half = hipPart.Size.X / 2
	local gripPos = Vector3.new(s * (half + 0.45), -0.05, 0.15)         -- hipPart space
	local muzzle = Vector3.new(s * 0.08, -1, -0.35).Unit               -- down, ~19 deg forward, a touch out
	local top = Vector3.new(0, 0, 1)                                     -- top of the slide faces backward
	top = (top - muzzle * top:Dot(muzzle)).Unit
	local rot = CFrame.fromMatrix(Vector3.zero, muzzle, top)
	return CFrame.new(gripPos - rot:VectorToWorldSpace(grip)) * rot
end
return M
