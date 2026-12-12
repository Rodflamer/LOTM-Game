-- XianSects v15: player-owned sects. CLOSED: OPEN = false turns every request away and touches no data store. Set it to true (and
-- XianTabs.SECTS_OPEN) when they are ready to be tested with real players.
local OPEN = false
local RS, DSS, Text, Players = game:GetService("ReplicatedStorage"), game:GetService("DataStoreService"), game:GetService("TextService"), game:GetService("Players")
local fn = RS:FindFirstChild("XianSects") or Instance.new("RemoteFunction"); fn.Name = "XianSects"; fn.Parent = RS
local R = {}          -- rules, kept apart from Roblox so they can be tested
R.MAX, R.COST, R.NAME = 30, 1000000, { 3, 24 }
function R.new(id, name, owner, now) return { id = id, name = name, owner = owner, made = now, members = { [tostring(owner)] = { role = "Patriarch", at = now } }, n = 1, bank = 0, xp = 0, level = 1, open = true, motto = "" } end
function R.level(xp) return 1 + math.floor((xp / 1000) ^ 0.6) end
function R.join(s, uid, now) if s.members[tostring(uid)] then return false, "Already a member" end; if not s.open then return false, "The gate is shut" end; if s.n >= R.MAX then return false, "Full" end; s.members[tostring(uid)] = { role = "Disciple", at = now }; s.n += 1; return true end
function R.leave(s, uid)
	local k = tostring(uid); if not s.members[k] then return false, "Not a member" end
	s.members[k] = nil; s.n -= 1
	if s.owner == uid then local heir, t; for m, d in pairs(s.members) do local w = (d.role == "Elder" and 0 or 1e12) + d.at; if not t or w < t then heir, t = m, w end end; if heir then s.owner = tonumber(heir); s.members[heir].role = "Patriarch" else s.dead = true end end
	return true
end
function R.role(s, by, uid, role) if s.owner ~= by or by == uid or not s.members[tostring(uid)] or (role ~= "Elder" and role ~= "Disciple") then return false, "You may not" end; s.members[tostring(uid)].role = role; return true end
function R.kick(s, by, uid) local me, it = s.members[tostring(by)], s.members[tostring(uid)]; if not me or not it or it.role == "Patriarch" or me.role == "Disciple" or (me.role == "Elder" and it.role == "Elder") then return false, "You may not" end; s.members[tostring(uid)] = nil; s.n -= 1; return true end
function R.give(s, uid, n) if not s.members[tostring(uid)] or type(n) ~= "number" or n ~= n or n < 1 or n > 1e15 then return false, "No" end; s.bank += math.floor(n); s.xp += math.floor(math.log10(n + 1) * 10); s.level = R.level(s.xp); return true end
local last = {}
fn.OnServerInvoke = function(plr, action, a, b)
	if not OPEN then return { ok = false, closed = true, why = "Player sects are not open yet." } end
	if os.clock() - (last[plr] or 0) < 1 then return { ok = false, why = "A little slower." } end
	last[plr] = os.clock()
	local store, of = DSS:GetDataStore("XianPlayerSects_v1"), DSS:GetDataStore("XianPlayerSectOf_v1")
	local uid = plr.UserId
	local function mine() local ok, id = pcall(of.GetAsync, of, tostring(uid)); return ok and id or nil end
	local function edit(id, f) local why; local ok, s = pcall(store.UpdateAsync, store, id, function(o) if not o or o.dead then why = "No such sect"; return nil end; local good, w = f(o); if not good then why = w; return nil end; return o end); if not ok then return nil, "The records are busy" end; return s, why end
	if action == "mine" then local id = mine(); if not id then return { ok = true } end; local ok, s = pcall(store.GetAsync, store, id); return { ok = ok, sect = s }
	elseif action == "found" and type(a) == "string" then
		if mine() then return { ok = false, why = "You already have a sect" } end
		local name = a:gsub("[^%w ']", ""):sub(1, R.NAME[2]); if #name < R.NAME[1] then return { ok = false, why = "That name is too short" } end
		local ok, clean = pcall(function() return Text:FilterStringAsync(name, uid):GetNonChatStringForBroadcastAsync() end); if not ok or clean ~= name then return { ok = false, why = "That name is not allowed" } end
		local id, taken = name:lower():gsub(" ", "_"), false
		local ok2, s = pcall(store.UpdateAsync, store, id, function(o) if o and not o.dead then taken = true; return nil end; return R.new(id, name, uid, os.time()) end)
		if not ok2 or taken then return { ok = false, why = taken and "That name is taken" or "The records are busy" } end
		pcall(of.SetAsync, of, tostring(uid), id); return { ok = true, sect = s }
	elseif action == "join" and type(a) == "string" and #a < 40 then if mine() then return { ok = false, why = "You already have a sect" } end; local s, why = edit(a:lower():gsub(" ", "_"), function(o) return R.join(o, uid, os.time()) end); if s then pcall(of.SetAsync, of, tostring(uid), s.id) end; return { ok = s ~= nil, why = why, sect = s }
	end
	local id = mine(); if not id then return { ok = false, why = "You have no sect" } end
	local s, why
	if action == "leave" then s, why = edit(id, function(o) return R.leave(o, uid) end); if s then pcall(of.RemoveAsync, of, tostring(uid)) end
	elseif action == "role" and type(a) == "number" then s, why = edit(id, function(o) return R.role(o, uid, a, b) end)
	elseif action == "kick" and type(a) == "number" then s, why = edit(id, function(o) return R.kick(o, uid, a) end); if s then pcall(of.RemoveAsync, of, tostring(a)) end
	elseif action == "give" then s, why = edit(id, function(o) return R.give(o, uid, a) end) end
	return { ok = s ~= nil, why = why, sect = s }
end
Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
