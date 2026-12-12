local roblox, fs = require("@lune/roblox"), require("@lune/fs")
local root = roblox.Instance.new("Folder"); root.Name = "PM_v11"
local function add(cls, name, path) local s = roblox.Instance.new(cls); s.Name = name; s.Source = fs.readFile(path); s.Parent = root end
for _, n in { "XianCore", "XianPanels", "XianStoryX", "XianArcs", "XianArcs2", "XianArcs3", "XianTabs", "XianNav", "XianFlow", "XianBattle", "XianPools", "XianMiles", "XianRealmArt", "XianBridges", "XianLife", "XianVoice", "XianHome", "XianForest", "XianChat" } do add("ModuleScript", n, "new/" .. n .. ".luau") end
add("LocalScript", "XianGame3", "new/XianGame3.client.luau"); add("Script", "XianServer2", "new/XianServer2.server.luau"); add("Script", "XianSects", "new/XianSects.server.luau")
for _, n in { "XianSystems", "XianCombat", "XianData" } do add("ModuleScript", n, "out/" .. n .. ".luau") end
add("LocalScript", "XianGame", "out/XianGame.luau"); add("Script", "XianServer", "out/XianServer.luau")
fs.writeFile("PM_v11.rbxm", roblox.serializeModel({ root }))
print("packed", #root:GetChildren())
