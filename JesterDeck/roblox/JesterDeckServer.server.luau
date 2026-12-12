-- JesterDeckServer: the Jester's Deck card tool (2026-11-20).
-- The server owns every player's deck and hand, validates throws, resolves hits, damage, bleed, heal, stun and
-- knock-up, then broadcasts an "FX" message so every client draws the cards, the animation and the VFX.
--   Deck: 9 cards (two each of H, D, S, C + one Joker). Hand: 3. M1 throws the selected slot; a new card is drawn
--   0.6 s later; an empty deck reshuffles the discard pile. R reshuffles the hand (5 s cooldown).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")

local TOOL = "JesterDeck"
local SPEED = 140                      -- card flight speed (studs/s), shared with the client for timing
local THROW_GAP, DRAW_DELAY, SHUFFLE_CD = 0.4, 0.6, 5
local Remote = RS:FindFirstChild("JesterDeckRemote") or Instance.new("RemoteEvent")
Remote.Name = "JesterDeckRemote"; Remote.Parent = RS

local states = {}                      -- [player] = { deck, hand, discard, lastThrow, shuffleReady, encore }
local rng = Random.new()

local function shuffle(t) for i = #t, 2, -1 do local j = rng:NextInteger(1, i); t[i], t[j] = t[j], t[i] end; return t end
local function freshDeck() return shuffle({ "H", "H", "D", "D", "S", "S", "C", "C", "J" }) end

local function sendState(plr)
	local st = states[plr]; if not st then return end
	Remote:FireClient(plr, "State", { st.hand[1] or false, st.hand[2] or false, st.hand[3] or false }, #st.deck, st.shuffleReady, st.encore)
end
local function draw(plr, slot)
	local st = states[plr]; if not st or st.hand[slot] then return end
	if #st.deck == 0 then
		st.deck = shuffle(st.discard); st.discard = {}
		local char = plr.Character
		if char then Remote:FireAllClients("FX", { kind = "Reshuffle", char = char }) end
	end
	st.hand[slot] = table.remove(st.deck)
	sendState(plr)
end
local function getState(plr)
	local st = states[plr]
	if not st then
		st = { deck = freshDeck(), hand = {}, discard = {}, lastThrow = 0, shuffleReady = 0, encore = 0 }
		states[plr] = st
		for i = 1, 3 do st.hand[i] = table.remove(st.deck) end
	end
	return st
end

-------------------------------------------------- combat helpers
local function charOf(inst)
	local m = inst and inst:FindFirstAncestorOfClass("Model")
	while m and not m:FindFirstChildOfClass("Humanoid") do m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model") end
	return m
end
local function alive(m) local h = m and m:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and h end
local function params(exclude)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = exclude; p.IgnoreWater = true
	return p
end
local function hurt(attacker, victim, amount, st)
	local h = alive(victim); if not h then return 0 end
	local mult = (st and st.encore > 0) and 2 or 1
	local before = h.Health
	h:TakeDamage(amount * mult)
	return before - h.Health
end
local function heal(char, amount)
	local h = alive(char); if h then h.Health = math.min(h.MaxHealth, h.Health + amount) end
end
local function stun(char, dur)
	local h = alive(char); if not h then return end
	local token = (char:GetAttribute("JDStunToken") or 0) + 1
	char:SetAttribute("JDStunToken", token)
	if char:GetAttribute("JDWalk") == nil then
		char:SetAttribute("JDWalk", h.WalkSpeed); char:SetAttribute("JDJump", h.JumpPower); char:SetAttribute("JDJumpH", h.JumpHeight)
	end
	h.WalkSpeed = 0; h.JumpPower = 0; h.JumpHeight = 0
	char:SetAttribute("JDStunUntil", workspace:GetServerTimeNow() + dur)
	task.delay(dur, function()
		if char:GetAttribute("JDStunToken") ~= token or not h.Parent then return end
		h.WalkSpeed = char:GetAttribute("JDWalk") or 16; h.JumpPower = char:GetAttribute("JDJump") or 50; h.JumpHeight = char:GetAttribute("JDJumpH") or 7.2
		char:SetAttribute("JDWalk", nil); char:SetAttribute("JDJump", nil); char:SetAttribute("JDJumpH", nil)
	end)
end
local function knockUp(char, v)
	local plr = Players:GetPlayerFromCharacter(char)
	local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
	if plr then Remote:FireClient(plr, "Knock", v)            -- the server cannot push a player's body; their client does
	else root.AssemblyLinearVelocity = v end
end
local function around(pos, radius, exclude)
	local out = {}
	local function check(m)
		local h = m:FindFirstChildOfClass("Humanoid"); local r = m:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 and not exclude[m] and (r.Position - pos).Magnitude <= radius then table.insert(out, m) end
	end
	for _, m in ipairs(workspace:GetChildren()) do                 -- characters and NPCs at top level or one folder deep
		if m:IsA("Model") then check(m)
		elseif m:IsA("Folder") then for _, n in ipairs(m:GetChildren()) do if n:IsA("Model") then check(n) end end end
	end
	return out
end

-------------------------------------------------- the cards
local CARD = {}
CARD.H = function(plr, char, st, origin, dir)          -- Bleeding Heart: 12 + bleed 3/s x3, heal half
	local res = workspace:Spherecast(origin, 1, dir * 120, params({ char }))
	local hitPos = res and res.Position or origin + dir * 120
	local victim = res and alive(charOf(res.Instance)) and charOf(res.Instance) or nil
	local t = (hitPos - origin).Magnitude / SPEED
	task.delay(t, function()
		if not victim then return end
		local dealt = hurt(char, victim, 12, st); heal(char, dealt / 2)
		for i = 1, 3 do task.delay(i, function() heal(char, hurt(char, victim, 3) / 2) end) end
	end)
	return { hitPos = hitPos, normal = res and res.Normal or -dir, victim = victim, t = t }
end
CARD.D = function(plr, char, st, origin, dir)          -- Diamond Fan: 5 cards, 8 each, 4 splash
	local shots = {}
	for i = -2, 2 do
		local d = (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(i * 10)) * dir)
		local res = workspace:Spherecast(origin, 0.8, d * 80, params({ char }))
		local hitPos = res and res.Position or origin + d * 80
		local victim = res and alive(charOf(res.Instance)) and charOf(res.Instance) or nil
		local t = (hitPos - origin).Magnitude / SPEED
		table.insert(shots, { hitPos = hitPos, normal = res and res.Normal or -d, victim = victim, t = t })
		task.delay(t, function()
			if victim then hurt(char, victim, 8, st) end
			if res then for _, m in ipairs(around(hitPos, 5, { [char] = true, [victim or 0] = true })) do hurt(char, m, 4, st) end end
		end)
	end
	return { shots = shots }
end
CARD.S = function(plr, char, st, origin, dir)          -- Executioner: pierce, 22, +50% under 30%
	local exclude, victims, from, left = { char }, {}, origin, 150
	local endPos = origin + dir * 150
	for _ = 1, 8 do
		local res = workspace:Spherecast(from, 2, dir * left, params(exclude))
		if not res then break end
		local m = charOf(res.Instance)
		if m and alive(m) then
			table.insert(victims, { char = m, pos = res.Position, t = (res.Position - origin).Magnitude / SPEED })
			table.insert(exclude, m)
		else
			endPos = res.Position; break
		end
	end
	for _, v in ipairs(victims) do
		task.delay(v.t, function()
			local h = alive(v.char); if not h then return end
			hurt(char, v.char, (h.Health / h.MaxHealth < 0.3) and 33 or 22, st)
		end)
	end
	return { endPos = endPos, victims = victims, t = (endPos - origin).Magnitude / SPEED }
end
CARD.C = function(plr, char, st, origin, dir, target)  -- Club Slam: planted card erupts after 0.4 s
	local flat = Vector3.new(target.X - origin.X, 0, target.Z - origin.Z)
	if flat.Magnitude > 60 then target = Vector3.new(origin.X, target.Y, origin.Z) + flat.Unit * 60 end
	local res = workspace:Raycast(target + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), params({ char }))
	local point = res and res.Position or target
	local t = math.max(0.25, (point - origin).Magnitude / SPEED * 1.3)
	task.delay(t + 0.4, function()
		for _, m in ipairs(around(point, 10, { [char] = true })) do
			hurt(char, m, 15, st); stun(m, 1); knockUp(m, Vector3.new(0, 48, 0))
		end
	end)
	return { point = point, t = t, fuse = 0.4 }
end
CARD.J = function(plr, char, st, origin, dir, target)  -- Jester's Gambit
	local r = rng:NextNumber()
	local outcome = r < 0.35 and "Encore" or r < 0.70 and "Storm" or r < 0.90 and "Swap" or "BadJoke"
	local forced = workspace:GetAttribute("JesterDeckForceJoker")  -- dev: Encore / Storm / Swap / BadJoke
	if typeof(forced) == "string" then outcome = forced end
	local data = { outcome = outcome }
	if outcome == "Swap" then
		local res = workspace:Spherecast(origin, 3, dir * 100, params({ char }))
		local m = res and charOf(res.Instance)
		if not (m and alive(m)) then
			local near = around(target, 30, { [char] = true }); m = near[1]
		end
		local myRoot, theirRoot = char:FindFirstChild("HumanoidRootPart"), m and m:FindFirstChild("HumanoidRootPart")
		if myRoot and theirRoot then
			local a, b = myRoot.CFrame, theirRoot.CFrame
			data.from, data.to, data.other = a.Position, b.Position, m
			task.delay(0.35, function() char:PivotTo(b); m:PivotTo(a) end)
		else
			outcome = "Storm"; data.outcome = "Storm"
		end
	end
	if outcome == "Encore" then st.encore = 3
	elseif outcome == "Storm" then
		data.dur = 4
		local hitAt = {}
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 4 and char.Parent and alive(char) do
				local root = char:FindFirstChild("HumanoidRootPart")
				if root then
					for _, m in ipairs(around(root.Position, 7, { [char] = true })) do
						if (hitAt[m] or 0) + 0.5 <= os.clock() then hitAt[m] = os.clock(); hurt(char, m, 5) end
					end
				end
				task.wait(0.15)
			end
		end)
	elseif outcome == "BadJoke" then
		stun(char, 0.6)
	end
	return data
end

Remote.OnServerEvent:Connect(function(plr, kind, a, b, c)
	local char = plr.Character
	local hum = alive(char)
	if not (hum and char:FindFirstChild(TOOL)) then return end
	local st = getState(plr)
	if kind == "Hello" then sendState(plr); return end
	local now = os.clock()
	if kind == "Shuffle" then
		if workspace:GetServerTimeNow() < st.shuffleReady then return end
		for i = 1, 3 do if st.hand[i] then table.insert(st.deck, st.hand[i]); st.hand[i] = nil end end
		shuffle(st.deck)
		for i = 1, 3 do draw(plr, i) end
		st.shuffleReady = workspace:GetServerTimeNow() + SHUFFLE_CD
		if plr.Character then plr.Character:SetAttribute("JDCD_Shuffle", st.shuffleReady) end   -- the universal HUD cooldown bar
		sendState(plr)
		Remote:FireAllClients("FX", { kind = "Shuffle", char = char })
		return
	end
	if kind ~= "Throw" then return end
	local slot, origin, target = a, b, c
	if typeof(slot) ~= "number" or typeof(origin) ~= "Vector3" or typeof(target) ~= "Vector3" then return end
	slot = math.clamp(math.floor(slot), 1, 3)
	local card = st.hand[slot]
	if not card or now - st.lastThrow < THROW_GAP then return end
	local force = workspace:GetAttribute("JesterDeckForce")       -- dev: throw this card kind instead (H/D/S/C/J)
	if typeof(force) == "string" and CARD[force] then card = force end
	if (char:GetAttribute("JDStunUntil") or 0) > workspace:GetServerTimeNow() then return end
	local head = char:FindFirstChild("Head")
	if not head or (origin - head.Position).Magnitude > 8 then return end
	local dir = target - origin
	if dir.Magnitude < 0.1 then return end
	dir = dir.Unit
	st.lastThrow = now
	st.hand[slot] = nil
	table.insert(st.discard, card)
	-- Encore is decided at throw time, so a hit that lands later still counts double
	local boost = { encore = (card ~= "J" and st.encore > 0) and 1 or 0 }
	local data = CARD[card](plr, char, card == "J" and st or boost, origin, dir, target)
	data.kind = card; data.char = char; data.origin = origin; data.dir = dir; data.encore = boost.encore > 0
	if card ~= "J" and st.encore > 0 then st.encore -= 1 end
	Remote:FireAllClients("FX", data)
	sendState(plr)
	task.delay(DRAW_DELAY, function() if states[plr] == st then draw(plr, slot) end end)
end)

-------------------------------------------------- players who picked the deck (Loadout "Weapon" attribute) carry the card case on the back of the belt
local function setup(char)
	local plr = Players:GetPlayerFromCharacter(char)
	local hum = char:WaitForChild("Humanoid", 10)
	local hip = char:WaitForChild("LowerTorso", 3) or char:FindFirstChild("Torso")
	if not (hum and hip) then return end
	task.wait()
	local old = char:FindFirstChild("JesterCase"); if old then old:Destroy() end
	if not (plr and plr:GetAttribute("Weapon") == "JesterDeck") then return end
	local case = RS.JesterDeck.Case:Clone(); case.Name = "JesterCase"
	local k = math.clamp((hum.HipHeight > 0.5 and hum.HipHeight or 2) / 2, 0.6, 1.2)
	case:ScaleTo(k)
	for _, p in case:GetDescendants() do if p:IsA("BasePart") then p.Anchored = false; p.CanCollide = false; p.Massless = true end end
	local w = Instance.new("Weld"); w.Name = "CaseWeld"; w.Part0 = hip; w.Part1 = case.Body
	w.C0 = CFrame.new(0, 0, hip.Size.Z / 2 + case.Body.Size.Z / 2 + 0.02) * CFrame.Angles(0, 0, 0)
	w.Parent = case.Body
	case.Parent = char
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(function(c) states[plr] = nil; setup(c) end)
	plr:GetAttributeChangedSignal("Weapon"):Connect(function()
		if plr.Character then task.spawn(setup, plr.Character) end
	end)
	if plr.Character then task.spawn(setup, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end
Players.PlayerRemoving:Connect(function(p) states[p] = nil end)
