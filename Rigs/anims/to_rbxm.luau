-- Builds a KeyframeSequence .rbxm from an export_r15_anim.py JSON, for uploading as an Animation asset.
--   lune run to_rbxm.luau <name> <loop:true|false> <easing:Linear|Cubic>
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local Instance, CFrame, Enum = roblox.Instance, roblox.CFrame, roblox.Enum

local name, loop, easing = process.args[1], process.args[2] == "true", process.args[3] or "Linear"
local data = serde.decode("json", fs.readFile(name .. ".json"))
local TREE = {
	HumanoidRootPart = { "LowerTorso" }, LowerTorso = { "UpperTorso", "LeftUpperLeg", "RightUpperLeg" },
	UpperTorso = { "Head", "LeftUpperArm", "RightUpperArm" }, LeftUpperArm = { "LeftLowerArm" }, LeftLowerArm = { "LeftHand" },
	RightUpperArm = { "RightLowerArm" }, RightLowerArm = { "RightHand" }, LeftUpperLeg = { "LeftLowerLeg" },
	LeftLowerLeg = { "LeftFoot" }, RightUpperLeg = { "RightLowerLeg" }, RightLowerLeg = { "RightFoot" },
}
local kfs = Instance.new("KeyframeSequence")
kfs.Name = name
kfs.Loop = loop
kfs.Priority = Enum.AnimationPriority.Action
for _, key in data.keys do
	local kf = Instance.new("Keyframe")
	kf.Time = key.time
	local function build(parent, part)
		local p = Instance.new("Pose")
		p.Name = part
		p.Weight = 1
		p.EasingStyle = Enum.PoseEasingStyle[easing]
		p.EasingDirection = Enum.PoseEasingDirection.InOut
		local c = key.poses[part]
		if c then p.CFrame = CFrame.new(table.unpack(c)) end
		p.Parent = parent
		for _, child in TREE[part] or {} do build(p, child) end
	end
	build(kf, "HumanoidRootPart")
	kf.Parent = kfs
end
fs.writeFile(name .. ".rbxm", roblox.serializeModel({ kfs }))
print("wrote " .. name .. ".rbxm with " .. #data.keys .. " keyframes")
