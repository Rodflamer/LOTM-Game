local fs, luau, roblox = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local function load(p, env) return luau.load(luau.compile(fs.readFile(p)), { debugName = p, environment = env or {} })() end
local Data = load("ShockRamRigData.luau")
local src = string.gsub(fs.readFile("ShockRamRig.luau"), "require%(script.Parent.ShockRamRigData%)", "DATA")
local Rig = luau.load(luau.compile(src), { environment = { DATA = Data, CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Instance = roblox.Instance } })()
local S = load("samples.luau")
for nm, s in S do
	for _, side in { "R", "L" } do
		local T, cf, worst, count = Rig.transforms(s.args), {}, 0, 0
		local function solve(j)
			if cf[j] then return cf[j] end
			local d = Data.joints[j]
			if not d.parent then cf[j] = Rig.rest(d.pieces[1], side) return cf[j] end
			local _, _, c0, c1 = Rig.joint(j, side)
			cf[j] = solve(d.parent) * c0 * (T[j] or roblox.CFrame.new()) * c1:Inverse()
			return cf[j]
		end
		for j, d in Data.joints do
			local lead = solve(j)
			for _, p in d.pieces do
				local w = lead * Rig.rest(d.pieces[1], side):Inverse() * Rig.rest(p, side)
				local e = s[side][p]
				worst = math.max(worst, (w.Position - roblox.Vector3.new(e[1], e[2], e[3])).Magnitude); count += 1
			end
		end
		print("FK", nm, side, count, string.format("%.5f", worst))
	end
end
