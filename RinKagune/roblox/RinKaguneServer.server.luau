-- RinKaguneServer: the kagune is out while a kagune tool (KaguneMotion.STAGES) is equipped. The server welds the meshes to the
-- lower torso, sets the run speed, shares the moves and does the blocking; every client moves the bones (RinKaguneClient).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local KIT = RS:WaitForChild("RinKagune")
local Motion = require(KIT:WaitForChild("KaguneMotion"))
local REMOTE = KIT:FindFirstChild("Remote") or Instance.new("RemoteEvent")
REMOTE.Name, REMOTE.Parent = "Remote", KIT

local function stageOf(char)
	for name, st in Motion.STAGES do
		if char:FindFirstChild(name) and char[name]:IsA("Tool") then return name, st end
	end
	return nil
end
local function setSpeed(char, hum, st, blocking)
	local m = char:FindFirstChild("Kagune")
	hum.WalkSpeed = if blocking then st.blockSpeed elseif m and m:GetAttribute("Run") then st.speed else st.walk
end
local function takeOff(char, now)
	for _, m in char:GetChildren() do
		if m.Name == "Kagune" and m:IsA("Model") then
			m.Name = "KaguneIn"
			m:SetAttribute("Block", nil)
			m:SetAttribute("InAt", workspace:GetServerTimeNow())
			task.delay(if now then 0 else 0.32, m.Destroy, m)
		end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local was = char:GetAttribute("KaguneWalkWas")
	if was then
		if hum then
			hum.WalkSpeed, hum.JumpHeight, hum.JumpPower, hum.AutoRotate = was, char:GetAttribute("KaguneJumpWas") or 7.2, char:GetAttribute("KagunePowerWas") or 50, true
		end
		char:SetAttribute("KaguneWalkWas", nil)
	end
end
local function putOn(char, st)
	takeOff(char, true)
	local torso, hum = char:FindFirstChild("LowerTorso"), char:FindFirstChildOfClass("Humanoid")
	if not (torso and hum) then return end -- R15 only
	local m = KIT[st.template]:Clone()
	m.Name = "Kagune"
	local back = CFrame.new(0, Motion.UP, torso.Size.Z / 2)
	for _, p in m:GetChildren() do
		local rel
		if p.Name == "Root" then
			rel = back * CFrame.new(Motion.ROOT) * CFrame.Angles(0, math.pi, 0)
		else -- root bone in its socket, bind direction backwards
			local aim = CFrame.lookAlong(Vector3.zero, Vector3.new(p.Name:sub(2, 2) == "R" and 0.3 or -0.3, 0, 1)) * CFrame.Angles(-math.pi / 2, 0, 0)
			rel = back * CFrame.new(Motion.SOCKET[p.Name]) * aim * p.B00.CFrame:Inverse()
		end
		p.CFrame = torso.CFrame * rel
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = torso, p, rel, p
	end
	local head, mask = char:FindFirstChild("Head"), KIT:FindFirstChild("Mask")
	if head and mask then -- worn while the kagune is out (the cutscene's hands put it on: KaguneIntro)
		local p = mask:Clone()
		local size, at = Motion.maskOn(head)
		p.Size, p.CFrame = size, head.CFrame * at
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = head, p, at, p
		p.Parent = m
	end
	m:SetAttribute("OutAt", workspace:GetServerTimeNow())
	local intro = Motion.CUTSCENE == "always" or (Motion.CUTSCENE == "first" and not char:GetAttribute("KaguneSeen"))
	if intro then
		m:SetAttribute("Intro", true)
		char:SetAttribute("KaguneSeen", true)
	end
	m.Parent = char
	CS:AddTag(m, "RinKagune")
	char:SetAttribute("KaguneWalkWas", hum.WalkSpeed)
	char:SetAttribute("KaguneJumpWas", hum.JumpHeight)
	char:SetAttribute("KagunePowerWas", hum.JumpPower)
	if intro then -- rooted until the cutscene is over
		hum.WalkSpeed, hum.JumpHeight, hum.JumpPower, hum.AutoRotate = 0, 0, 0, false
		task.delay(Motion.INTRO - 0.2, function()
			if m.Parent ~= char or m.Name ~= "Kagune" then return end
			hum.JumpHeight, hum.JumpPower, hum.AutoRotate = char:GetAttribute("KaguneJumpWas"), char:GetAttribute("KagunePowerWas"), true
			setSpeed(char, hum, st, m:GetAttribute("Block"))
			m:SetAttribute("Intro", nil)
		end)
	else
		setSpeed(char, hum, st, false)
	end
end

-- blocking: damage from the front is given straight back. The attacker is read from the usual "creator" ObjectValue; damage
-- without one counts as from the front, unless it kills outright (kill parts).
local function guard(char, hum)
	local last = hum.Health
	hum.HealthChanged:Connect(function(h)
		local was = last
		last = h
		if h >= was then return end
		local m = char:FindFirstChild("Kagune")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not (m and root and m:GetAttribute("Block")) then return end
		local tag = hum:FindFirstChild("creator")
		local who = tag and tag:IsA("ObjectValue") and tag.Value
		local from = who and (if who:IsA("Player") then who.Character else who)
		local fr = from and from:FindFirstChild("HumanoidRootPart")
		local dir
		if fr and from ~= char then
			dir = (fr.Position - root.Position) * Vector3.new(1, 0, 1)
			if dir.Magnitude > 0.1 and dir.Unit:Dot(root.CFrame.LookVector) < Motion.BLOCK.front then return end -- from behind
		elseif h <= 0 then
			return
		end
		last = was - (was - h) * Motion.BLOCK.take
		hum.Health = last
		m:SetAttribute("BlockHit", (m:GetAttribute("BlockHit") or 0) + 1)
	end)
end
local function strike(plr, char, name)
	local h = Motion.HITS[name]
	local root, m = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Kagune")
	local me = char:FindFirstChildOfClass("Humanoid")
	if not (h and root and m and me and me.Health > 0) then return end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { char }
	local seen, n = {}, 0
	for _, p in workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(h.at), h.box, op) do
		local v = p:FindFirstAncestorOfClass("Model")
		local hum = v and v:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and not seen[v] then
			seen[v] = true
			n += 1
			local tr = v:FindFirstChild("HumanoidRootPart") or p
			local old = hum:FindFirstChild("creator")
			if old then old:Destroy() end
			local tag = Instance.new("ObjectValue")
			tag.Name, tag.Value, tag.Parent = "creator", plr, hum
			game:GetService("Debris"):AddItem(tag, 2)
			hum:TakeDamage(h.dmg)
			if h.heavy and not tr.Anchored then
				local dir = (tr.Position - root.Position) * Vector3.new(1, 0, 1)
				dir = if dir.Magnitude > 0.1 then dir.Unit else root.CFrame.LookVector
				local at = Instance.new("Attachment")
				at.Parent = tr
				local lv = Instance.new("LinearVelocity")
				lv.Attachment0, lv.MaxForce, lv.VectorVelocity, lv.Parent = at, 60000, dir * 40 + Vector3.new(0, 18, 0), tr
				task.delay(0.16, function()
					lv:Destroy()
					at:Destroy()
				end)
			end
		end
	end
	if n > 0 then m:SetAttribute("Hit", (m:GetAttribute("Hit") or 0) + 1) end -- every client freezes the strike for a moment
end
local busy = {}
REMOTE.OnServerEvent:Connect(function(plr, what, arg)
	local char = plr.Character
	local m = char and char:FindFirstChild("Kagune")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (m and hum and hum.Health > 0) then return end
	local _, st = stageOf(char)
	if not st or m:GetAttribute("Intro") then return end
	if what == "Block" then
		local on = arg == true or nil
		if m:GetAttribute("Block") == on then return end
		m:SetAttribute("Block", on)
		m:SetAttribute("Run", nil)
		setSpeed(char, hum, st, on)
	elseif what == "Run" then -- walking is the normal pace; a double tap of W starts a run
		local on = arg == true and not m:GetAttribute("Block") or nil
		if m:GetAttribute("Run") == on then return end
		m:SetAttribute("Run", on)
		if on then
			m:SetAttribute("Act", "Launch|" .. workspace:GetServerTimeNow())
			task.delay(Motion.DASH.push, function()
				if m.Parent == char and m.Name == "Kagune" and m:GetAttribute("Run") then setSpeed(char, hum, st, false) end
			end)
		else
			setSpeed(char, hum, st, m:GetAttribute("Block"))
		end
	elseif what == "Act" and type(arg) == "string" and Motion.ACTS[arg] and not m:GetAttribute("Block") then
		local now = os.clock()
		if now - (busy[plr] or 0) < 0.25 then return end
		busy[plr] = now
		m:SetAttribute("Act", arg .. "|" .. workspace:GetServerTimeNow())
		task.delay(Motion.HITS[arg].t, strike, plr, char, arg)
	end
end)
local function onCharacter(char)
	local function check(c)
		local st = c:IsA("Tool") and Motion.STAGES[c.Name]
		if st then putOn(char, st) end
	end
	char.ChildAdded:Connect(check)
	char.ChildRemoved:Connect(function(c)
		if c:IsA("Tool") and Motion.STAGES[c.Name] and not stageOf(char) then takeOff(char) end
	end)
	for _, c in char:GetChildren() do check(c) end
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then guard(char, hum) end
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then task.spawn(onCharacter, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(plr) busy[plr] = nil end)
for _, p in Players:GetPlayers() do onPlayer(p) end
