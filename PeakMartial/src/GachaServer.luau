-- GachaServer.lua
-- Handles: Free roll redemptions, Reincarnation confirmations.
-- NOTE: MarketplaceService.ProcessReceipt is handled EXCLUSIVELY in XianServer
-- to avoid the "last assignment wins" overwrite bug. GachaServer must NOT set it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local XianSystems = require(ReplicatedStorage:WaitForChild("XianSystems"))
local Guard = require(game:GetService("ServerScriptService"):WaitForChild("XianGuard"))

-- XianRemotes folder is created by XianServer at its very first line (before requires).
-- Use a 10s timeout so this script never hangs if something goes wrong.
local remotes = ReplicatedStorage:WaitForChild("XianRemotes", 10)
if not remotes then
	warn("GachaServer: XianRemotes folder not found after 10s  -  free roll and reinc handlers inactive.")
	return
end

local function getOrCreate(parent, className, name)
	return parent:FindFirstChild(name) or (function()
		local obj = Instance.new(className)
		obj.Name = name
		obj.Parent = parent
		return obj
	end)()
end

local freeRollEvent = getOrCreate(remotes, "RemoteEvent", "FreeGachaRoll")
local reincEvent    = getOrCreate(remotes, "RemoteEvent", "ReincarnationResult")

-- Listen for free roll redemption requests from client
local freeRollRequest = getOrCreate(remotes, "RemoteEvent", "RequestFreeRoll")
freeRollRequest.OnServerEvent:Connect(function(player)
	-- Client validates G.pendingFreeRolls > 0 before firing, server trusts for now
	-- (In production, validate server-side with DataStore)
	if not Guard.may(player, "roll", 5, 10) then return end
	local element = XianSystems.rollElement()
	freeRollEvent:FireClient(player, element)
end)

-- Reincarnation request handler
local reincRequest = getOrCreate(remotes, "RemoteEvent", "RequestReincarnation")
reincRequest.OnServerEvent:Connect(function(player, pathChoice)
	-- Server fires back confirmation; client applies state changes
	-- (In production: validate realm requirements server-side via DataStore)
	if type(pathChoice) ~= "string" or #pathChoice > 40 or not Guard.may(player, "reinc", 3, 10) then return end
	reincEvent:FireClient(player, pathChoice, true)
end)

print("GachaServer loaded. Free rolls and reincarnation handlers active.")
print("Gacha Robux purchases are handled by XianServer.ProcessReceipt. Product ID:", XianSystems.ROLL_PRODUCT_ID)
