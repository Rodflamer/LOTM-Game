-- MarrowLashesServer: the tendrils are out while the MarrowLashes tool is equipped. The server welds the meshes to the
-- lower torso and sets the run speed; every client moves the bones (MarrowLashesClient, tag "MarrowLashes").
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local KIT = RS:WaitForChild("MarrowLashes")
local Motion = require(KIT:WaitForChild("LashMotion"))
local TOOL, SPEED = "MarrowLashes", 44

local function takeOff(char)
	local m = char:FindFirstChild("Lashes")
	if m then m:Destroy() end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local was = char:GetAttribute("LashWalkWas")
	if was then
		if hum then hum.WalkSpeed = was end
		char:SetAttribute("LashWalkWas", nil)
	end
end
local function putOn(char)
	takeOff(char)
	local torso, hum = char:FindFirstChild("LowerTorso"), char:FindFirstChildOfClass("Humanoid")
	if not (torso and hum) then return end -- R15 only
	local m = KIT.Lashes:Clone()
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
	m:SetAttribute("OutAt", workspace:GetServerTimeNow())
	m.Parent = char
	CS:AddTag(m, "MarrowLashes")
	char:SetAttribute("LashWalkWas", hum.WalkSpeed)
	hum.WalkSpeed = SPEED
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
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then task.spawn(onCharacter, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end
