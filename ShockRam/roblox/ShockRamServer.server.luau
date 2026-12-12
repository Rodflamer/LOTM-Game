-- ShockRamServer: wears the Shock-Ram gauntlets while the ShockRam tool is equipped (LoadoutServer gives the tool).
-- The server only builds the parts and joints; every client poses them (ShockRamClient, tag "ShockRam").
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local KIT = RS:WaitForChild("ShockRam")
local Rig = require(KIT:WaitForChild("ShockRamRig"))
local TOOL = "ShockRam"
local HIDE = { "LeftLowerArm", "LeftHand", "RightLowerArm", "RightHand" }

local function takeOff(char)
	for _, side in { "R", "L" } do
		local g = char:FindFirstChild("ShockRam_" .. side)
		if g then
			g:Destroy()
		end
	end
	for _, n in HIDE do
		local p = char:FindFirstChild(n)
		local was = p and p:GetAttribute("ShockRamWas")
		if was then
			p.Transparency = was
			p:SetAttribute("ShockRamWas", nil)
		end
	end
end

local function putOn(char)
	takeOff(char)
	if not (char:FindFirstChild("RightLowerArm") and char:FindFirstChild("LeftLowerArm")) then
		return -- R15 only
	end
	for _, side in { "R", "L" } do
		local g = KIT["ShockRam_" .. side]:Clone()
		for _, d in g:GetDescendants() do
			if d:IsA("PackageLink") then
				d:Destroy()
			end
		end
		g:SetAttribute("Side", side)
		g:SetAttribute("EquipAt", workspace:GetServerTimeNow())
		local ref = g:FindFirstChild(side .. "_Sleeve", true)
		local arm = char[if side == "R" then "RightLowerArm" else "LeftLowerArm"]
		local offset = arm.CFrame * Rig.mount(side) * ref.CFrame:Inverse()
		for _, p in g:GetDescendants() do
			if p:IsA("BasePart") then
				p.CFrame = offset * p.CFrame -- start on the arm, so nothing snaps across the map
			end
		end
		Rig.build(g, char, side)
		g.Parent = char
		CS:AddTag(g, "ShockRam")
	end
	for _, n in HIDE do
		local p = char:FindFirstChild(n)
		if p and p:GetAttribute("ShockRamWas") == nil then
			p:SetAttribute("ShockRamWas", p.Transparency)
			p.Transparency = 1
		end
	end
end

local function onCharacter(char)
	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") and c.Name == TOOL then
			putOn(char)
		end
	end)
	char.ChildRemoved:Connect(function(c)
		if c:IsA("Tool") and c.Name == TOOL and not char:FindFirstChild(TOOL) then
			takeOff(char)
		end
	end)
	if char:FindFirstChild(TOOL) then
		putOn(char)
	end
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then
		task.spawn(onCharacter, plr.Character)
	end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	onPlayer(p)
end

-- ===================================================================== STAGE 1: coils and the Ram String
-- Character attributes: SRCoils (0-8). Remote: client -> "M1"; server -> "Swing" (char, n), "Hit" (char, n, list of { model, point })
local Motion = require(KIT:WaitForChild("ShockRamMotion"))
local Remote = KIT:FindFirstChild("Remote") or Instance.new("RemoteEvent")
Remote.Name = "Remote"
Remote.Parent = KIT
local BOX, AHEAD = Vector3.new(5, 5.5, 5.5), 3.1
local state = {}

local function ready(plr)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 and char:FindFirstChild(TOOL) and char:FindFirstChild("ShockRam_R") then
		return char, hum, root
	end
	return nil
end
local function setCoils(char, n)
	char:SetAttribute("SRCoils", math.clamp(n, 0, Motion.MAX))
end
local function strike(plr, char, root, n, atk)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { char }
	local hits, seen = {}, {}
	for _, p in workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 0, -AHEAD), BOX, op) do
		local m = p:FindFirstAncestorOfClass("Model")
		local h = m and m:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 and not seen[m] then
			seen[m] = true
			local tr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("UpperTorso") or p
			local old = h:FindFirstChild("creator")
			if old then old:Destroy() end
			local tag = Instance.new("ObjectValue")
			tag.Name, tag.Value, tag.Parent = "creator", plr, h
			game:GetService("Debris"):AddItem(tag, 2)
			h:TakeDamage(atk.dmg)
			if atk.heavy and not tr.Anchored then -- knock back, only on the last punch
				local dir = (tr.Position - root.Position) * Vector3.new(1, 0, 1)
				dir = if dir.Magnitude > 0.1 then dir.Unit else root.CFrame.LookVector
				local at = Instance.new("Attachment")
				at.Parent = tr
				local lv = Instance.new("LinearVelocity")
				lv.Attachment0, lv.MaxForce, lv.VectorVelocity = at, 60000, dir * 46 + Vector3.new(0, 16, 0)
				lv.Parent = tr
				task.delay(0.16, function()
					lv:Destroy()
					at:Destroy()
				end)
			end
			local back = (root.Position - tr.Position) * Vector3.new(1, 0, 1)
			local point = tr.Position + Vector3.new(0, 0.6, 0) + (if back.Magnitude > 0.1 then back.Unit * 0.9 else Vector3.zero)
			table.insert(hits, { m, point })
		end
	end
	if #hits > 0 then
		setCoils(char, (char:GetAttribute("SRCoils") or 0) + 1)
		state[plr].lastHit = os.clock()
		Remote:FireAllClients("Hit", char, n, hits)
	end
end
Remote.OnServerEvent:Connect(function(plr, kind)
	if kind ~= "M1" then return end
	local char, _, root = ready(plr)
	if not char then return end
	local s = state[plr] or { n = 0, next = 0, last = 0, lastHit = 0, drain = 0 }
	state[plr] = s
	local now = os.clock()
	if now < s.next - 0.06 then return end -- a little slack for the network
	local n = if now - s.last > Motion.COMBO_RESET or s.n >= #Motion.STRING then 1 else s.n + 1
	local atk = Motion.STRING[n]
	s.n, s.next, s.last = n, now + atk.next, now + atk.next
	Remote:FireAllClients("Swing", char, n)
	task.delay(atk.hit, function()
		if ready(plr) == char and plr.Character == char then
			strike(plr, char, root, n, atk)
		end
	end)
end)
Players.PlayerRemoving:Connect(function(p)
	state[p] = nil
end)
-- coils drain: one every 2 s once 6 s have passed without a hit
task.spawn(function()
	while true do
		task.wait(0.25)
		local now = os.clock()
		for plr, s in state do
			local char = plr.Character
			local c = char and char:GetAttribute("SRCoils") or 0
			if c > 0 and now - s.lastHit > 6 and now - s.drain > 2 then
				s.drain = now
				setCoils(char, c - 1)
			end
		end
	end
end)
