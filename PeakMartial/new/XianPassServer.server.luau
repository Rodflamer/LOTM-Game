-- XianPassServer (v22): game pass ownership. The server asks Roblox who owns what, tells the client,
-- sets a PassTitle attribute for donors, and credits each donation pass once on the donor board.
local MPS = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local P = require(RS:WaitForChild("XianPasses"))
local remotes = RS:WaitForChild("XianRemotes", 30)
local re = remotes:FindFirstChild("XianPassOwned") or Instance.new("RemoteEvent")
re.Name = "XianPassOwned"; re.Parent = remotes
local sorted = DSS:GetOrderedDataStore("XianDonatorsSorted_v1")          -- the same board XianServer reads
local donStore = DSS:GetDataStore("XianDonators_v1")
local owned, lastAsk, checking = {}, {}, {}
local Guard = require(game:GetService("ServerScriptService"):WaitForChild("XianGuard"))          -- part 64: a save can't claim passes Roblox hasn't sold
-- the creator owns every pass automatically: their passes work, but nothing counts as a donation
local function isCreator(pl) return game.CreatorType == Enum.CreatorType.User and pl.UserId == game.CreatorId end

local function send(pl)
	local set = owned[pl] or {}
	pl:SetAttribute("PassTitle", P.titleOf(set))
	re:FireClient(pl, set)
end
local function credit(pl, p)          -- once per player per donation pass, ever
	if isCreator(pl) then return end
	local key, fresh = "dp_" .. pl.UserId .. "_" .. p.id, false
	local ok = pcall(function() donStore:UpdateAsync(key, function(old) if old then fresh = false; return nil end; fresh = true; return true end) end)          -- atomic: two servers can't both credit
	if not ok or not fresh then return end
	pcall(function() sorted:UpdateAsync(tostring(pl.UserId), function(v) return math.floor((tonumber(v) or 0) + p.amount) end) end)
	pcall(function()
		donStore:UpdateAsync(tostring(pl.UserId), function(old)
			local t = type(old) == "table" and old or { userId = pl.UserId, total = 0 }
			t.name = pl.Name; t.total = (tonumber(t.total) or 0) + p.amount
			return t
		end)
	end)
end
local function check(pl)
	if checking[pl] then return end
	checking[pl] = true
	local set, gifts, sure = owned[pl] or {}, {}, true
	for _, p in ipairs(P.LIST) do
		if p.id ~= 0 and not set[p.key] then
			local ok, has = pcall(function() return MPS:UserOwnsGamePassAsync(pl.UserId, p.id) end)
			if not ok then sure = false end
			if ok and has then set[p.key] = true; if p.kind == "donate" then table.insert(gifts, p) end end
		end
	end
	for k in pairs(owned[pl] or {}) do set[k] = true end          -- bought while we were asking
	owned[pl] = set; checking[pl] = nil
	Guard.owned[pl] = sure and set or nil          -- if Roblox didn't answer, the last save's passes stand
	if pl.Parent then send(pl) end
	for _, p in ipairs(gifts) do pcall(credit, pl, p) end          -- one at a time, after the client already has its passes
end

Players.PlayerAdded:Connect(check)
for _, pl in ipairs(Players:GetPlayers()) do task.spawn(check, pl) end
Players.PlayerRemoving:Connect(function(pl) owned[pl] = nil; lastAsk[pl] = nil; checking[pl] = nil end)
MPS.PromptGamePassPurchaseFinished:Connect(function(pl, id, bought)
	if not bought then return end
	local p = P.byId(id); if not p then return end
	owned[pl] = owned[pl] or {}; owned[pl][p.key] = true
	if p.kind == "donate" then task.spawn(credit, pl, p) end
	send(pl)
end)
re.OnServerEvent:Connect(function(pl)          -- the client asks again (after its save loads)
	if os.clock() - (lastAsk[pl] or 0) < 5 then return end
	lastAsk[pl] = os.clock()
	if owned[pl] then send(pl) elseif not checking[pl] then check(pl) end
end)
