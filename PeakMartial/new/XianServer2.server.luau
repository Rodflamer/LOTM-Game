-- XianServer2 v11: admin commands (checked here, applied by the target's client, which owns its game state) and events.
local RS, Players = game:GetService("ReplicatedStorage"), game:GetService("Players")
local function ev(n) local r = RS:FindFirstChild(n) or Instance.new("RemoteEvent"); r.Name = n; r.Parent = RS; return r end
local cmd, apply, show, hide = ev("XianAdminCmd"), ev("XianAdminApply"), ev("AdminShow"), ev("AdminHide")
local Guard = require(game:GetService("ServerScriptService"):WaitForChild("XianGuard"))
local OWNER, admins = Guard.OWNER, Guard.admins          -- part 64: by UserId, shared with the anti-cheat
local asked = {}          -- [admin] = the player they're about to erase, until they press it a second time
local last = {}
local OK = {}
for w in ("stones realm stage karma talent insight path rerolls house facilities meridians work mastery refine harmony contribution reincarnations nirvanas story heal qi paths arcs tutorial storyreset essence vigour pets constitutions storyorig storyhard resetorig resethard"):gmatch("%S+") do OK[w] = true end
cmd.OnServerEvent:Connect(function(plr, action, target, value)
	if type(action) ~= "string" then return end
	if action == "@hello" then if admins[plr.UserId] then show:FireClient(plr) end return end
	if not admins[plr.UserId] then warn("[ADMIN] refused", plr.Name, action) return end
	if os.clock() - (last[plr] or 0) < 0.15 then return end
	last[plr] = os.clock()
	if type(value) == "string" and #value > 200 then return end
	print("[ADMIN]", plr.Name, action, target and tostring(target), value)
	if action == "@say" and type(value) == "string" then
		local ok, r = pcall(function() return game:GetService("TextService"):FilterStringAsync(value, plr.UserId):GetNonChatStringForBroadcastAsync() end)
		if ok then apply:FireAllClients("say", r) end
	elseif action == "@luck" or action == "@qi" or action == "@both" then apply:FireAllClients("event", action:sub(2), math.clamp(tonumber(value) or 2, 1, 5))
	elseif action == "@endevent" then apply:FireAllClients("event", "end")
	elseif action == "@allheal" then apply:FireAllClients("set", "heal")
	elseif action == "@eraseask" or action == "@erase" then          -- part 64: the owner only, one player at a time, and never in one press
		if plr.UserId ~= OWNER then return apply:FireClient(plr, "say", "Only the owner can erase data.") end
		if action == "@erase" then
			local a = asked[plr]; asked[plr] = nil
			if not a or a.id ~= value or os.clock() - a.at > 60 then return apply:FireClient(plr, "say", "Pick the player again: that took too long.") end
			local ok, err = Guard.erase(a.id)
			print("[ADMIN] erase", a.name, a.id, ok, err)
			return apply:FireClient(plr, "erased", a.name, ok and (err or true) or false)
		end
		asked[plr] = nil
		local id, name
		if type(value) == "string" and value:match("%S") then
			value = value:match("^%s*@?(.-)%s*$")
			if value:match("^%d+$") then id = tonumber(value) else local ok, v = pcall(function() return Players:GetUserIdFromNameAsync(value) end); id = ok and v or nil end
			local ok, v = pcall(function() return Players:GetNameFromUserIdAsync(id) end); name = ok and v or nil
		elseif typeof(target) == "Instance" and target:IsA("Player") then id, name = target.UserId, target.Name end
		if not id or not name then return apply:FireClient(plr, "say", "No player found with that name or id.") end
		local ok, d = Guard.look(id)
		if not ok then return apply:FireClient(plr, "say", "The data store can't be reached. Try again in a minute.") end
		asked[plr] = { id = id, name = name, at = os.clock() }
		apply:FireClient(plr, "eraseask", { id = id, name = name, has = type(d) == "table", realm = type(d) == "table" and tonumber(d.majorRealm) or 0, lives = type(d) == "table" and tonumber(d.reincarnations) or 0 })
	elseif target == "ALL" then          -- v28 part 21: give to every player in this server
		if OK[action] and (value == nil or type(value) == "number" and value == value or type(value) == "string") then for _, p in ipairs(Players:GetPlayers()) do Guard.gift(p) end; apply:FireAllClients("set", action, value) end
	elseif typeof(target) == "Instance" and target:IsA("Player") then
		if action == "@kick" then if target.UserId ~= OWNER then target:Kick("Removed by an admin: " .. tostring(value)) end
		elseif action == "@grant" or action == "@revoke" then
			if plr.UserId ~= OWNER or target.UserId == OWNER then return end
			admins[target.UserId] = action == "@grant" or nil; (action == "@grant" and show or hide):FireClient(target)
		elseif OK[action] and (value == nil or type(value) == "number" and value == value or type(value) == "string") then Guard.gift(target); apply:FireClient(target, "set", action, value) end
	end
end)
Players.PlayerRemoving:Connect(function(p) last[p] = nil; asked[p] = nil end)

-- ───────────────────────────── global chat: filtered here, shared between servers, never stored
do
	local Text, Msg, Http = game:GetService("TextService"), game:GetService("MessagingService"), game:GetService("HttpService")
	local TCS = game:GetService("TextChatService")
	local chat = ev("XianChatEv")
	local hist, at, mark = {}, {}, Http:GenerateGUID(false)
	local function canRead(p) local ok, v = pcall(function() return TCS:CanUserChatAsync(p.UserId) end); return not ok or v end
	local reads = {}
	local function out(m)
		table.insert(hist, m); while #hist > 25 do table.remove(hist, 1) end
		for _, p in ipairs(Players:GetPlayers()) do if reads[p] ~= false then chat:FireClient(p, m) end end
	end
	pcall(function() Msg:SubscribeAsync("XianChat1", function(x) local d = x.Data; if type(d) == "table" and d.s ~= mark and type(d.m) == "table" and type(d.m.text) == "string" and #d.m.text < 400 then out({ name = tostring(d.m.name):sub(1, 24), text = d.m.text, realm = tostring(d.m.realm or ""):sub(1, 30) }) end end) end)
	chat.OnServerEvent:Connect(function(plr, t, realm)
		if type(t) ~= "string" then return end
		if t == "@hello" then reads[plr] = canRead(plr); if reads[plr] and #hist > 0 then chat:FireClient(plr, hist) end return end
		if #t < 1 or #t > 200 or not utf8.len(t) or os.clock() - (at[plr] or 0) < 2 then return end
		at[plr] = os.clock()
		if not canRead(plr) then chat:FireClient(plr, { sys = true, text = "Chat is off for your account." }) return end
		local ok, clean = pcall(function() return Text:FilterStringAsync(t, plr.UserId):GetNonChatStringForBroadcastAsync() end)
		if not ok or clean == "" then chat:FireClient(plr, { sys = true, text = "That could not be sent." }) return end
		local m = { name = plr.Name, text = clean, realm = type(realm) == "string" and realm:gsub("[^%a %-]", ""):sub(1, 30) or "" }
		out(m)
		task.spawn(function() pcall(function() Msg:PublishAsync("XianChat1", { s = mark, m = m }) end) end)
	end)
	Players.PlayerRemoving:Connect(function(p) at[p], reads[p] = nil, nil end)
end
