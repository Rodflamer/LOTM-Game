-- LoadoutServer (2026-11-20): weapon selection. Players pick ONE weapon on the selection screen (LoadoutClient);
-- only that weapon's tool is given to them - every other weapon is out of reach until they go back to the menu and
-- pick it. The choice is the player attribute "Weapon" (other scripts read it, e.g. HandCannonServer only hangs the
-- cannons on the hips of players who chose them) and it survives respawns.
--   tools live in ServerStorage.Weapons (moved out of StarterPack, so nobody gets them automatically)
--   ReplicatedStorage.Loadout: WeaponCatalog (names, descriptions, abilities), Displays (menu previews), Remote
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local LOADOUT = RS:WaitForChild("Loadout")
local Catalog = require(LOADOUT:WaitForChild("WeaponCatalog"))
local remote = LOADOUT:FindFirstChild("LoadoutRemote") or Instance.new("RemoteEvent")
remote.Name = "LoadoutRemote"; remote.Parent = LOADOUT

local WEAPONS = SS:FindFirstChild("Weapons") or Instance.new("Folder")
WEAPONS.Name = "Weapons"; WEAPONS.Parent = SS
local VALID = {}
for _, w in ipairs(Catalog) do
	VALID[w.id] = true
	local t = game.StarterPack:FindFirstChild(w.id)
	if t then t.Parent = WEAPONS end             -- nobody gets a weapon just by spawning
end

local function stripWeapons(plr)
	for _, holder in ipairs({ plr:FindFirstChildOfClass("Backpack"), plr.Character }) do
		if holder then
			for _, c in ipairs(holder:GetChildren()) do
				if c:IsA("Tool") and VALID[c.Name] then c:Destroy() end
			end
		end
	end
end

local function give(plr)
	stripWeapons(plr)
	local id = plr:GetAttribute("Weapon")
	local src = id and WEAPONS:FindFirstChild(id)
	local bp = plr:FindFirstChildOfClass("Backpack")
	if src and bp then src:Clone().Parent = bp end
end

remote.OnServerEvent:Connect(function(plr, action, id)
	if action == "Select" and type(id) == "string" and VALID[id] then
		if plr:GetAttribute("Weapon") == id and plr.Character then
			-- re-picking the same weapon just makes sure it's there
			local has = (plr.Backpack:FindFirstChild(id) or plr.Character:FindFirstChild(id)) ~= nil
			if has then return end
		end
		plr:SetAttribute("Weapon", id)
		give(plr)
	end
end)

local function onPlayer(plr)
	plr.CharacterAdded:Connect(function()
		task.wait(0.1)                            -- the Backpack is rebuilt on spawn
		give(plr)
	end)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
