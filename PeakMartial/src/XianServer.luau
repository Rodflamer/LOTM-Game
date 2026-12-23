-- XianServer v10.0 (+ v16 save protection: see CHANGELOG.md in the LOTM-Game repo)
-- Handles: Leaderboards (donators, reinc, realm), Gamepass ownership, Auto-refresh
-- Also handles ALL MarketplaceService.ProcessReceipt (merged from GachaServer to avoid overwrite).
-- All single-line strings. No raw newlines inside string literals.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ============================================================
-- CREATE XIANREMOTES FOLDER FIRST  -  before any require() calls
-- GachaServer WaitForChild("XianRemotes") depends on this existing ASAP.
-- ============================================================
local remotes = ReplicatedStorage:FindFirstChild("XianRemotes") or Instance.new("Folder")
remotes.Name = "XianRemotes"
remotes.Parent = ReplicatedStorage
print("XianServer v10.0 loaded. XianRemotes folder created first. Unified ProcessReceipt active.")

local function getOrCreate(parent, className, name)
	return parent:FindFirstChild(name) or (function()
		local obj = Instance.new(className)
		obj.Name = name
		obj.Parent = parent
		return obj
	end)()
end

-- Create GachaRollGranted remote now so ProcessReceipt can fire it immediately
local rollGranted = getOrCreate(remotes, "RemoteEvent", "GachaRollGranted")

-- Now require modules (these can take time  -  folder already exists above)
local XianData = require(ReplicatedStorage.XianData)
local XianSystems = require(ReplicatedStorage:WaitForChild("XianSystems"))
local Core = require(ReplicatedStorage:WaitForChild("XianCore"))
local Guard = require(game:GetService("ServerScriptService"):WaitForChild("XianGuard"))          -- part 64: the anti-cheat
local LeaderboardUpdate = ReplicatedStorage.LeaderboardUpdate
local GetLeaderboard = ReplicatedStorage.GetLeaderboard

-- DataStores
local donatorStore   = DataStoreService:GetDataStore("XianDonators_v1")
local reincStore     = DataStoreService:GetDataStore("XianReinc_v1")
local realmStore     = DataStoreService:GetDataStore("XianRealm_v1")
local gamepassStore  = DataStoreService:GetDataStore("XianGamepasses_v1")

-- ============================================================
-- LEADERBOARD HELPERS
-- ============================================================
local function getTopEntries(store, count)
	local ok, pages = pcall(function()
		return store:GetSortedAsync(false, count)
	end)
	if not ok then return {} end
	local ok2, data = pcall(function() return pages:GetCurrentPage() end)
	if not ok2 then return {} end
	local result = {}
	for _, entry in ipairs(data) do
		local name = "[unknown]"
		local ok3, n = pcall(function()
			return Players:GetNameFromUserIdAsync(entry.key)
		end)
		if ok3 then name = n end
		table.insert(result, {name=name, value=entry.value, userId=entry.key})
	end
	return result
end

-- Cached leaderboard data
local cachedLeaderboards = {
	donators = {},
	reinc = {},
	realm = {},
	nirvana = {},
}

local function refreshLeaderboards()
	local donatorSorted = DataStoreService:GetOrderedDataStore("XianDonatorsSorted_v1")
	local reincSorted   = DataStoreService:GetOrderedDataStore("XianReincSorted_v1")
	local realmSorted   = DataStoreService:GetOrderedDataStore("XianRealmSorted_v1")
	local nirvanaSorted = DataStoreService:GetOrderedDataStore("XianNirvanaSorted_v1")

	cachedLeaderboards.donators = getTopEntries(donatorSorted, 20)
	cachedLeaderboards.reinc    = getTopEntries(reincSorted, 20)
	cachedLeaderboards.realm    = getTopEntries(realmSorted, 20)
	cachedLeaderboards.nirvana  = getTopEntries(nirvanaSorted, 20)
	for _, player in ipairs(Players:GetPlayers()) do
		LeaderboardUpdate:FireClient(player, cachedLeaderboards)
	end
	print("XianServer: Leaderboards refreshed and broadcast to "..#Players:GetPlayers().." players.")
end

-- Auto-refresh every 10 minutes
task.spawn(function()
	while true do
		local ok, err = pcall(refreshLeaderboards)
		if not ok then warn("XianServer: Leaderboard refresh error: "..tostring(err)) end
		task.wait(600)
	end
end)

-- ============================================================
-- UNIFIED PURCHASE HANDLER
-- Handles: gacha roll developer products AND donation gamepasses.
-- Only ONE ProcessReceipt may exist per server  -  this is it.
-- ============================================================
MarketplaceService.ProcessReceipt = function(receiptInfo)
	local userId = receiptInfo.PlayerId
	local productId = receiptInfo.ProductId
	local player = Players:GetPlayerByUserId(userId)

	-- ── Gacha roll developer product ─────────────────────────
	if productId == XianSystems.ROLL_PRODUCT_ID and XianSystems.ROLL_PRODUCT_ID ~= 0 then
		if player then
			local element = XianSystems.rollElement()
			rollGranted:FireClient(player, element)
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	-- ── Donation gamepass check ───────────────────────────────
	local isDonation = false
	local donateAmt = 0
	for _, gp in pairs(XianData.GAMEPASSES) do
		if gp.id == productId and gp.donate then
			isDonation = true
			donateAmt = gp.donateAmt or 0
			break
		end
	end

	if isDonation and donateAmt > 0 then
		local donatorSorted = DataStoreService:GetOrderedDataStore("XianDonatorsSorted_v1")
		local ok, current = pcall(function() return donatorSorted:GetAsync(tostring(userId)) end)
		local prev = (ok and type(current) == "number") and current or 0
		pcall(function() donatorSorted:SetAsync(tostring(userId), prev + donateAmt) end)
		pcall(function()
			donatorStore:SetAsync(tostring(userId), {
				userId = userId,
				name = player and player.Name or "unknown",
				total = prev + donateAmt,
			})
		end)
		print("XianServer: Donation recorded for "..tostring(userId).." amt="..donateAmt)
	end

	-- Record gamepass ownership
	pcall(function()
		local key = "gp_"..tostring(userId).."_"..tostring(productId)
		gamepassStore:SetAsync(key, true)
	end)

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- ============================================================
-- PLAYER JOIN: SEND CURRENT LEADERBOARD
-- ============================================================
Players.PlayerAdded:Connect(function(player)
	task.wait(1)
	LeaderboardUpdate:FireClient(player, cachedLeaderboards)
end)

-- ============================================================
-- GET LEADERBOARD REMOTE FUNCTION (on-demand request)
-- ============================================================
GetLeaderboard.OnServerInvoke = function(player, category)
	return cachedLeaderboards[category] or {}
end

-- ============================================================
-- PLAYER STAT TRACKING (called by client via RemoteEvent)
-- ============================================================
local TrackStat = getOrCreate(ReplicatedStorage, "RemoteEvent", "TrackStat")

-- part 64: the Ranks no longer believe what a client says. They're written from saves the guard has accepted (postRanks below);
-- the remote stays only because clients still fire it.
TrackStat.OnServerEvent:Connect(function() end)
local BOARDS = { reinc = "XianReincSorted_v1", realm = "XianRealmSorted_v1", nirvana = "XianNirvanaSorted_v1" }
local posted = {}          -- [player] = what they last had written, and when
local function postRanks(player, g)
	local p = posted[player]; if not p then p = { at = -60 }; posted[player] = p end
	if os.clock() - p.at < 20 then return end
	local v = { reinc = math.floor(g.reincarnations or 0), nirvana = math.floor(g.nirvanas or 0), realm = math.floor(g.majorRealm or 0) * 15 + math.floor(g.minorRealm or 0) }
	for k, store in pairs(BOARDS) do
		if v[k] > (p[k] or 0) then
			p[k], p.at = v[k], os.clock()
			task.spawn(function() pcall(function() DataStoreService:GetOrderedDataStore(store):UpdateAsync(tostring(player.UserId), function(old) old = tonumber(old) or 0; return v[k] > old and v[k] or nil end) end) end)
		end
	end
end

-- ============================================================
-- ADMIN PANEL REMOTE SYSTEM
-- part 64: admins live in XianServer2 (by UserId). The old remotes here went by NAME, and nothing used them any more, so they're gone.
-- ============================================================
getOrCreate(ReplicatedStorage, "RemoteEvent", "AdminReceiveElement")          -- XianGame still listens for it


-- ============================================================
-- PLAYER DATA STORE  -  XianSave_v1
-- Saves/loads the full G table for each player.
-- Client fires XianSaveData:FireServer(serialisedG) to save.
-- Server fires XianLoadData:FireClient(player, data) on join.
-- Auto-save every 60s. Save on PlayerRemoving.
-- ============================================================
local playerDataStore = DataStoreService:GetDataStore("XianPlayerData_v1")
local XianSaveData    = getOrCreate(remotes, "RemoteEvent", "XianSaveData")
local XianLoadData    = getOrCreate(remotes, "RemoteEvent", "XianLoadData")

-- Which G fields to persist (whitelist avoids bloating with UI-only state)
local SAVE_KEYS = {
	"qi","qiMax","hp","hpMax","insight","insightMax","karma",
	"spiritStones","majorRealm","minorRealm","qiMultiplier",
	"path","talent","talentMult","reincarnations","nirvanas",
	"upgradeMultBonus","artifactMultBonus","questMultBonus","reincMultBonus",
	"qiMultFromIncome","abodeLevel","abodeQiBonus",
	"elements","bloodline","clan","sect","gamepasses","weapon",
	"body","incomeUpgrades","abodeUpgrades","workUpgrades",
	"reincTreeLevels","reincTreeNodes","reincRP","totalRP",
	"flags","redeemedCodes","elementRerolls","bloodlineRerolls",
	"clanRerolls","elementPityCount","questsDone",
	"hybridPath","hybridPathData",
	"ancestorMaxInsight","nirvanaMinTalentBonus","nirvanaQiBonus",
	"taintBreakthroughs","taintDebuffMult","atk","atkMult",
	"alchemy","sectWork","insightLearned","friendBonus",
	"constitution",  -- granted body refinements, persist through reincarnation
	"elementAffinity",
	"inventory",     -- items from quests/story
	"quests",        -- active/completed/notifications/sectCooldowns
	"storyFlow",     -- visited/revealed nodes for the Story Flow tab
	"abode","jobs","upgradeLevels","artifacts","weaponRerolls","gardenIngredients","pathsExperienced","reincPoints","pendingFreeRolls","weaponData","workData","meridians","artEq","artBag","forged","pity","sectDuties","contribution","counters","storyProg","deeds","arcSeen","arcClock","echoSeen","tree","techs","secrets","sectMissions","sectLeaveAt","achAtk","essence","miles","bestRealm","stageV","forest","conData","storyQi","hybridData","hybridLevel","breakPity","breakPill","awakenReady","lastSeen","trialUsed","achievements","achHp","autoWork","activeBoosts","npcs","world","_dragonBreakthroughMult",
}

-- Safe recursive copy (avoids instances/functions which can't be DataStore-saved)
local function safeSerialise(val, depth)
	depth = depth or 0
	if depth > 8 then return nil end
	local t = type(val)
	if t == "number" then return val == val and math.clamp(val, -1e300, 1e300) or nil end          -- part 64: a data store refuses a whole save over one bad number
	if t == "string" or t == "boolean" then return val end
	if t == "table" then
		local out = {}
		for k, v in pairs(val) do
			if type(k) == "string" or type(k) == "number" then
				local sv = safeSerialise(v, depth+1)
				if sv ~= nil then out[k] = sv end
			end
		end
		return out
	end
	return nil  -- drop instances, functions, etc.
end

local playerDataCache = {}  -- userId -> last saved data table
local loadedOk, lastWrite, lastSaveReq = {}, {}, {}

-- v16: save protection, daily backup, onboarding funnel
local backupStore = DataStoreService:GetDataStore("XianPlayerBackup_v1")
local Analytics = game:GetService("AnalyticsService")
local hadProgress, isNewPlayer, funnelAt = {}, {}, {}
local function progress(d)
	if type(d) ~= "table" then return 0 end
	return (tonumber(d.majorRealm) or 0) * 100 + (tonumber(d.minorRealm) or 0) + (tonumber(d.reincarnations) or 0) * 10000 + (tonumber(d.nirvanas) or 0) * 1e7
end
-- Onboarding steps for brand-new players (Creator Dashboard > Analytics > Funnels). Step numbers must never change.
local FUNNEL = {
	{ 2, "Finished tutorial", function(g) return type(g.flags) == "table" and (g.flags.tutorialDone or g.flags.tutorial11) end },
	{ 3, "First minor stage", function(g) return (tonumber(g.minorRealm) or 0) >= 1 or (tonumber(g.majorRealm) or 0) >= 1 end },
	{ 4, "First major realm", function(g) return (tonumber(g.majorRealm) or 0) >= 1 end },
	{ 5, "Third major realm", function(g) return (tonumber(g.majorRealm) or 0) >= 3 end },
	{ 6, "First rebirth", function(g) return (tonumber(g.reincarnations) or 0) >= 1 end },
}
local function funnel(player, g)
	if not isNewPlayer[player] then return end
	funnelAt[player] = funnelAt[player] or 1
	for _, s in ipairs(FUNNEL) do
		if s[1] > funnelAt[player] then
			local ok, hit = pcall(s[3], g)
			if not (ok and hit) then break end
			funnelAt[player] = s[1]
			pcall(function() Analytics:LogOnboardingFunnelStepEvent(player, s[1], s[2]) end)
		end
	end
end
local function finite(n, lo, hi) return type(n) == "number" and n == n and math.clamp(n, lo, hi) or nil end
local resetting = {}          -- v22: players erasing their progress; nothing of theirs is saved again this session
-- part 64: every write of a save goes through here. If the save was there and now isn't, somebody erased it (from this server, another one,
-- or all of them at once): then it is NOT put back, and the player is sent out to start afresh.
local exists = {}          -- [player] = their save is known to be in the store
local ERASED = "Your data has been erased by the developers. Rejoin to start again from the very beginning."
local function shut(player) resetting[player] = true; loadedOk[player] = nil; playerDataCache[tostring(player.UserId)] = nil end          -- nothing of theirs is written again
local function sendOut(player)
	shut(player)
	player:Kick(ERASED)
end
local function writeSave(player, data)
	local gone = false
	local ok, err = pcall(function()
		playerDataStore:UpdateAsync("player_" .. player.UserId, function(old)
			gone = old == nil and exists[player] == true or resetting[player] == true
			if gone then return nil end
			return data
		end)
	end)
	if ok and gone then if not resetting[player] then sendOut(player) end elseif ok then exists[player] = true end
	return ok, err
end
local RULES = { reinc = function(n) return XianSystems.getReincReq(n) end, nirvana = function(n) return XianSystems.getNirvanaReincReq(n) end }
local Http = game:GetService("HttpService")
local function tellAdmins(text)
	local say = ReplicatedStorage:FindFirstChild("XianAdminApply"); if not say then return end
	for _, p in ipairs(Players:GetPlayers()) do if Guard.admins[p.UserId] then say:FireClient(p, "say", text) end end
end
-- is this save possible, after the last one we believed? (XianGuard has the rules)
local function believable(player, g)
	local s = Guard.state[player]; if not s then return false end          -- their save hasn't loaded yet
	local now = os.clock()
	if Guard.admins[player.UserId] then s.free = now + 1 end
	local before = playerDataCache[tostring(player.UserId)]
	local ok, income = pcall(Core.incomeMult, before or g)
	local fine, why, out = Guard.judge(s, g, now, ok and income or 1, RULES)
	if fine then return true end
	warn(("XianServer [GUARD] refused a save from %s (%d): %s (%d in a row)"):format(player.Name, player.UserId, why, s.strikes))
	if out and not resetting[player] then
		tellAdmins("Anti-cheat sent " .. player.Name .. " home: " .. why)
		player:Kick("Your game and the server no longer agree about your progress (" .. why .. "). Rejoin to go on from your last good save.")
	end
	return false
end
local function savePlayerData(player, rawG)
	if type(rawG) ~= "table" or resetting[player] then return end
	if os.clock() - (lastSaveReq[player] or 0) < 2 then return end
	lastSaveReq[player] = os.clock()
	Guard.clean(rawG)
	if hadProgress[player] and progress(rawG) == 0 then
		warn("XianServer [DATA] Refused a blank save over real progress for " .. player.Name)
		return
	end
	if not believable(player, rawG) then return end
	funnel(player, rawG)
	local userId = tostring(player.UserId)
	local save = {}
	for _, key in ipairs(SAVE_KEYS) do
		if rawG[key] ~= nil then
			save[key] = safeSerialise(rawG[key])
		end
	end
	Guard.passes(player, save, playerDataCache[userId])
	local okS, size = pcall(function() return #Http:JSONEncode(save) end)
	if okS and size > 2e6 then warn("XianServer [GUARD] refused a save of " .. size .. " bytes from " .. player.Name) return end
	playerDataCache[userId] = save
	if not loadedOk[player] then return end                    -- v11: never overwrite a save that failed to load
	if playerDataStore.Name == "XianPlayerData_v1" then postRanks(player, save) end          -- a playtest on a test key never touches the real Ranks
	if os.clock() - (lastWrite[player] or 0) < 20 then return end      -- cached; the 60 s loop, leaving and shutdown write it
	lastWrite[player] = os.clock()
	local ok, err = writeSave(player, save)
	if not ok then warn("XianServer [DATA] Save error for "..player.Name..": "..tostring(err)) end
end

local function loadPlayerData(player)
	local userId = tostring(player.UserId)
	local data
	local ok, err
	for try = 1, 4 do
		ok, err = pcall(function() data = playerDataStore:GetAsync("player_"..userId) end)
		if ok then break end
		task.wait(1.5 * try)
	end
	loadedOk[player] = ok or nil
	if not ok then
		warn("XianServer [DATA] Load error for "..player.Name..": "..tostring(err))
		data = nil
	end
	playerDataCache[userId] = data
	if ok then
		exists[player] = data ~= nil or nil
		if type(data) == "table" then Guard.clean(data) end
		Guard.state[player] = Guard.open(data, os.clock())
		hadProgress[player] = progress(data) > 0 or nil
		isNewPlayer[player] = data == nil or nil
		if isNewPlayer[player] then
			funnelAt[player] = 1
			pcall(function() Analytics:LogOnboardingFunnelStepEvent(player, 1, "Joined") end)
		end
		if type(data) == "table" and playerDataStore.Name == "XianPlayerData_v1" then          -- v28: a playtest on a test key must never write the real backup
			task.spawn(function()
				local today = os.date("!%Y-%m-%d")
				pcall(function()
					backupStore:UpdateAsync("player_" .. userId, function(old)
						if type(old) == "table" and old.day == today then return nil end
						return { day = today, data = data }
					end)
				end)
			end)
		end
	end
	XianLoadData:FireClient(player, data, ok)
end

-- Client sends G table to save
XianSaveData.OnServerEvent:Connect(function(player, rawG)
	savePlayerData(player, rawG)
end)

-- v22: Settings > Reset all progress. The save is removed and the player rejoins to a fresh start.
-- The daily backup copy is kept, so a reset made by mistake can still be recovered by a developer.
local XianResetData = getOrCreate(remotes, "RemoteEvent", "XianResetData")
XianResetData.OnServerEvent:Connect(function(player, word)
	if word ~= "ERASE" or resetting[player] then return end
	resetting[player] = true
	local userId = tostring(player.UserId)
	local was = loadedOk[player]
	loadedOk[player] = nil
	playerDataCache[userId] = nil
	local ok, err = pcall(function() playerDataStore:RemoveAsync("player_" .. userId) end)
	if ok then
		print("XianServer: progress erased for " .. userId)
		player:Kick("Your progress has been erased. Rejoin to start again from the very beginning.")
	else
		warn("XianServer: reset failed for " .. userId .. ": " .. tostring(err))
		resetting[player] = nil; loadedOk[player] = was
	end
end)
-- v28: Settings > Restore an earlier save. The daily backup (kept at the first join of each UTC day) goes back in, and the player rejoins.
-- Asked with no word, it only says which day the backup is from. While restoring, nothing of this session is saved again.
local XianRestoreBackup = getOrCreate(remotes, "RemoteFunction", "XianRestoreBackup")
XianRestoreBackup.OnServerInvoke = function(player, word)
	if not Guard.may(player, "restore", 8, 60) then return false, "Try again in a minute." end
	local userId = tostring(player.UserId)
	local okB, b = pcall(function() return backupStore:GetAsync("player_" .. userId) end)
	if not okB then return false, "Could not reach the backup. Try again later." end
	if type(b) ~= "table" or type(b.data) ~= "table" then return false, "No earlier save yet. One is kept each day you play." end
	if word ~= "RESTORE" then return true, tostring(b.day) end
	if resetting[player] then return false, "Already working on it." end
	resetting[player] = true
	local was = loadedOk[player]; loadedOk[player] = nil; playerDataCache[userId] = nil
	local ok, err = pcall(function() playerDataStore:UpdateAsync("player_" .. userId, function() return b.data end) end)
	if ok then
		print("XianServer: restored the " .. tostring(b.day) .. " backup for " .. userId)
		task.delay(1, function() player:Kick("Your save from " .. tostring(b.day) .. " is back. Rejoin to carry on from there.") end)
		return true, b.day
	end
	resetting[player] = nil; loadedOk[player] = was
	return false, "Restore failed: " .. tostring(err)
end
Players.PlayerRemoving:Connect(function(player) task.delay(5, function() resetting[player] = nil end) end)

-- part 64: Admin > Erase data. The save, its daily backup and the player's places in the Ranks go. What they paid for stays: passes are Roblox's own
-- record, and the donor board is a record of real Robux. If they're playing, here or in another server, they're sent out and nothing is written back.
local Msg = game:GetService("MessagingService")
local function outNow(uid) local p = Players:GetPlayerByUserId(uid); if p and not resetting[p] then sendOut(p) end end
pcall(function() Msg:SubscribeAsync("XianErase1", function(m) if type(m.Data) == "table" and m.Data.store == playerDataStore.Name and type(m.Data.id) == "number" and erasing == 0 then outNow(m.Data.id) end end) end)
function Guard.look(uid)          -- what is there to erase
	local p = Players:GetPlayerByUserId(uid); local d = p and playerDataCache[tostring(uid)]
	if d then return true, d end
	return pcall(function() return (playerDataStore:GetAsync("player_" .. uid)) end)
end
local erasing = 0
game:BindToClose(function() local t = os.clock(); while erasing > 0 and os.clock() - t < 25 do task.wait() end end)
local function eraseNow(uid)
	local key = "player_" .. uid
	pcall(function() Msg:PublishAsync("XianErase1", { id = uid, store = playerDataStore.Name }) end)
	task.wait(2)          -- the other server's last write, if there is one, comes first
	local ok, err = pcall(function() playerDataStore:RemoveAsync(key) end)
	if not ok then return false, tostring(err) end
	err = nil
	if playerDataStore.Name == "XianPlayerData_v1" then
		for _, f in ipairs({ function() backupStore:RemoveAsync(key) end, function() DataStoreService:GetOrderedDataStore(BOARDS.reinc):RemoveAsync(tostring(uid)) end, function() DataStoreService:GetOrderedDataStore(BOARDS.realm):RemoveAsync(tostring(uid)) end, function() DataStoreService:GetOrderedDataStore(BOARDS.nirvana):RemoveAsync(tostring(uid)) end }) do
			local ok2, e2 = pcall(f); if not ok2 then err = tostring(e2) end
		end
	end
	task.spawn(function() pcall(refreshLeaderboards) end)
	return true, err and ("The save is gone, but a part of it could not be reached: " .. err .. ". Press Erase again.") or nil
end
function Guard.erase(uid)          -- delete first, send out last: when the last player leaves, the server closes, and a delete still waiting would be lost with it
	local p = Players:GetPlayerByUserId(uid); if p then shut(p) end
	erasing += 1
	local ran, ok, err = pcall(eraseNow, uid)
	erasing -= 1
	if not ran then ok, err = false, tostring(ok) end
	if p and p.Parent then p:Kick(ok and ERASED or "Your data could not be erased just now. Rejoin to go on.") end
	return ok, err
end

-- Load on join
Players.PlayerAdded:Connect(function(player)
	task.spawn(loadPlayerData, player)
end)

-- Save on leave
Players.PlayerRemoving:Connect(function(player)
	local userId = tostring(player.UserId)
	local cached = playerDataCache[userId]
	if cached and loadedOk[player] then
		writeSave(player, cached)
	end
	if not Players:GetPlayerByUserId(player.UserId) then playerDataCache[userId] = nil end
end)

-- v16: the old 60 s SetAsync loop was removed. It ignored loadedOk, so after a failed load it could write a blank save over a real one.
-- The v11 UpdateAsync loop below does the same job safely.

-- Also load data for any players already in-game when script starts
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayerData, player)
end

-- v11: periodic + shutdown saves
task.spawn(function()
	while task.wait(60) do
		for _, p in ipairs(Players:GetPlayers()) do
			local c = playerDataCache[tostring(p.UserId)]
			if c and loadedOk[p] then writeSave(p, c) end
		end
	end
end)
game:BindToClose(function()
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local c = playerDataCache[tostring(p.UserId)]
		if c and loadedOk[p] then n += 1; task.spawn(function() pcall(writeSave, p, c); n -= 1 end) end
	end
	local t = os.clock(); while n > 0 and os.clock() - t < 20 do task.wait() end
end)
Players.PlayerRemoving:Connect(function(p) task.wait(5); loadedOk[p], lastWrite[p], lastSaveReq[p] = nil, nil, nil; hadProgress[p], isNewPlayer[p], funnelAt[p] = nil, nil, nil; exists[p], posted[p] = nil, nil; Guard.forget(p) end)
