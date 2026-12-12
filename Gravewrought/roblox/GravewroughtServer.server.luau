-- GravewroughtServer: the demon arm, wing, sword and cracks are worn while the Gravewrought tool is equipped.
-- The server welds the pieces; every client moves the wing, the hand and the pulse (GravewroughtClient, tag "Gravewrought").
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local KIT = RS:WaitForChild("Gravewrought")
local D = require(KIT:WaitForChild("GraveData"))
local TOOL = "Gravewrought"

-- the tome hangs in its holster on the right hip for as long as the set is the chosen weapon (player attribute Weapon)
local function dropTome(char)
	local m = char:FindFirstChild("GraveTome")
	if m then m:Destroy() end
end
local function putTome(char)
	dropTome(char)
	local torso = char:WaitForChild("LowerTorso", 5)
	if not torso then return end
	local m = Instance.new("Model")
	m.Name = "GraveTome"
	for n, rel in { Tome = D.TOME, Holster = D.HOLSTER } do
		local p = KIT[n]:Clone()
		local c0 = D.hip(torso) * rel
		p.CFrame = torso.CFrame * c0
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = torso, p, c0, p
		p.Parent = m
	end
	m.Parent = char
	CS:AddTag(m, "GraveTome")
end
local function freeze(char, on) -- rooted while the summoning plays
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if on and char:GetAttribute("GraveWalk") == nil then
		char:SetAttribute("GraveWalk", hum.WalkSpeed)
		char:SetAttribute("GraveJump", hum.JumpHeight)
		hum.WalkSpeed, hum.JumpHeight = 0, 0
	elseif not on and char:GetAttribute("GraveWalk") ~= nil then
		hum.WalkSpeed, hum.JumpHeight = char:GetAttribute("GraveWalk"), char:GetAttribute("GraveJump")
		char:SetAttribute("GraveWalk", nil)
		char:SetAttribute("GraveJump", nil)
	end
end

local function takeOff(char)
	freeze(char, false)
	local m = char:FindFirstChild("GraveSet")
	if m then m:Destroy() end
	for _, n in D.HIDE do
		local p = char:FindFirstChild(n)
		local was = p and p:GetAttribute("GraveWas")
		if was then
			p.Transparency = was
			p:SetAttribute("GraveWas", nil)
		end
	end
end
local function putOn(char)
	takeOff(char)
	local torso = char:FindFirstChild("UpperTorso")
	if not (torso and char:FindFirstChild("LeftHand")) then return end -- R15 only
	local m = KIT.Set:Clone()
	m.Name = "GraveSet"
	for n, d in D.PIECES do
		local p, body = m:FindFirstChild(n), char:FindFirstChild(d.part)
		local off = d.at - D.REST[d.part]
		if d.part == "UpperTorso" then
			off += Vector3.new(0, 0, torso.Size.Z / 2 - 0.5)
		end
		local rel = CFrame.new(off) * CFrame.Angles(0, math.pi, 0)
		p.CFrame = body.CFrame * rel
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = body, p, rel, p
	end
	-- the sword and its aura, held by the Grip (see GraveData: HOW TO SWAP THE SWORD MODEL)
	local hand = char.LeftHand
	for _, n in D.BLADE do
		local p = m:FindFirstChild(n)
		if p and n ~= "Sword" and not D.SHOW_AURA then
			p:Destroy()
		elseif p then
			local rel, k = D.bladeRel(n, m)
			p.Anchored, p.CanCollide, p.Massless = false, false, true
			p.Size = p.Size * k
			p.CFrame = hand.CFrame * D.GRIP * rel
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0, w.Parent = hand, p, D.GRIP * rel, p
		end
	end
	for _, n in D.HIDE do
		local p = char:FindFirstChild(n)
		p:SetAttribute("GraveWas", p.Transparency)
		p.Transparency = 1
	end
	m:SetAttribute("OnAt", workspace:GetServerTimeNow())
	m.Parent = char
	CS:AddTag(m, "Gravewrought")
	freeze(char, true)
	task.delay(D.SUMMON - 0.1, function()
		if m.Parent == char then freeze(char, false) end
	end)
end
local function onCharacter(char)
	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") and c.Name == TOOL then putOn(char) end
	end)
	char.ChildRemoved:Connect(function(c)
		if c:IsA("Tool") and c.Name == TOOL and not char:FindFirstChild(TOOL) then takeOff(char) end
	end)
	if char:FindFirstChild(TOOL) then putOn(char) end
end
local function onPlayer(plr)
	local function holster()
		local char = plr.Character
		if not char then return end
		-- with a loadout system: the player attribute "Weapon". Without one: whoever owns the tool wears the holster
		local chosen = plr:GetAttribute("Weapon")
		local bag = plr:FindFirstChildOfClass("Backpack")
		local has = if chosen ~= nil then chosen == TOOL else (char:FindFirstChild(TOOL) or (bag and bag:FindFirstChild(TOOL))) ~= nil
		if has and not char:FindFirstChild("GraveTome") then putTome(char) elseif not has then dropTome(char) end
	end
	plr:GetAttributeChangedSignal("Weapon"):Connect(holster)
	plr.CharacterAdded:Connect(function()
		task.wait(0.3)
		holster()
		local bag = plr:FindFirstChildOfClass("Backpack")
		if bag then -- a tool picked up or given later
			bag.ChildAdded:Connect(function(c) if c.Name == TOOL then holster() end end)
		end
	end)
	task.spawn(holster)
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then task.spawn(onCharacter, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end
