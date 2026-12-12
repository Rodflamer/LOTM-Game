-- HandCannonServer: every character carries the twin hand cannons on its hips (left and right).
-- The server only creates the guns and their hip welds; every client animates the draw / spin / aim locally
-- (HandCannonClient) for every character, when the TwinHandCannons tool is equipped.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Shared = require(RS:WaitForChild("HandCannonRig"))

local function setup(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	local hipPart = char:WaitForChild("LowerTorso", 2) or char:FindFirstChild("Torso")
	if not hipPart then return end
	task.wait() -- let the rig finish building
	for _, side in ipairs({ "Left", "Right" }) do
		local name = "HandCannon" .. side
		local old = char:FindFirstChild(name); if old then old:Destroy() end
		local gun = RS.HandCannon:Clone()
		gun.Name = name
		-- size the cannons to the body: about 0.9 x the leg length, so they hang clear of the floor from the hip
		local leg = hum.HipHeight > 0.5 and hum.HipHeight or 2
		gun:ScaleTo(math.clamp(0.9 * leg / 2.551, 0.4, 1))
		for _, p in gun:GetDescendants() do
			if p:IsA("BasePart") then p.Anchored = false; p.CanCollide = false; p.Massless = true; p.CanQuery = false; p.CanTouch = false end
		end
		local w = Instance.new("Weld")
		w.Name = "HolsterWeld"
		w.Part0 = hipPart
		w.Part1 = gun.Frame
		w.C0 = Shared.holsterCF(hipPart, side, gun.Frame.GripPoint.Position)
		w.C1 = CFrame.identity
		w.Parent = gun.Frame
		gun.Parent = char
	end
end

-- Loadout (2026-11-20): the cannons only hang on the hips of players whose selected weapon is TwinHandCannons
-- (player attribute "Weapon", set by LoadoutServer); picking another weapon takes them away.
local function removeGuns(char)
	for _, side in ipairs({ "Left", "Right" }) do
		local g = char and char:FindFirstChild("HandCannon" .. side)
		if g then g:Destroy() end
	end
end
local function onPlayer(plr)
	local function apply(char)
		if not char then return end
		if plr:GetAttribute("Weapon") == "TwinHandCannons" then setup(char) else removeGuns(char) end
	end
	plr.CharacterAdded:Connect(apply)
	plr:GetAttributeChangedSignal("Weapon"):Connect(function() apply(plr.Character) end)
	if plr.Character then task.spawn(apply, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end
-- NPC rigs tagged "HandCannonRig" get them too (for testing)
local CS = game:GetService("CollectionService")
CS:GetInstanceAddedSignal("HandCannonRig"):Connect(setup)
for _, m in CS:GetTagged("HandCannonRig") do task.spawn(setup, m) end

-- ===================================================================== shooting
-- Client: Remote:FireServer("Fire", side, muzzleWorldPos, targetPos). Server checks the rate and that the muzzle is
-- near the shooter, raycasts, deals damage, then tells every client to draw the shot (Remote:FireAllClients("Shot", ...)).
local TOOL = "TwinHandCannons"
local RANGE, DAMAGE, HEAD_MULT, MIN_GAP = 350, 14, 1.5, 0.1
local Remote = RS:FindFirstChild("HandCannonRemote") or Instance.new("RemoteEvent")
Remote.Name = "HandCannonRemote"; Remote.Parent = RS
local lastShot = {}

local function shooterParams(char)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = { char }
	p.IgnoreWater = true
	return p
end

Remote.OnServerEvent:Connect(function(plr, kind, side, origin, target)
	if kind ~= "Fire" then return end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local head = char and char:FindFirstChild("Head")
	if not (hum and head and hum.Health > 0 and char:FindFirstChild(TOOL)) then return end
	if typeof(origin) ~= "Vector3" or typeof(target) ~= "Vector3" or (side ~= "Left" and side ~= "Right") then return end
	local now = os.clock()
	if lastShot[plr] and now - lastShot[plr] < MIN_GAP * 0.8 then return end
	lastShot[plr] = now
	if (origin - head.Position).Magnitude > 9 then return end                 -- muzzle must be near the shooter
	local dir = target - origin
	if dir.Magnitude < 0.01 then return end
	dir = dir.Unit * RANGE
	local res = workspace:Raycast(origin, dir, shooterParams(char))
	local hitPos = res and res.Position or (origin + dir)
	local hitNormal = res and res.Normal or -dir.Unit
	local victim
	if res then
		local m = res.Instance:FindFirstAncestorOfClass("Model")
		local vh = m and m:FindFirstChildOfClass("Humanoid")
		if vh and vh.Health > 0 and m ~= char then
			victim = m
			local dmg = DAMAGE * (res.Instance.Name == "Head" and HEAD_MULT or 1)
			vh:TakeDamage(dmg)
		end
	end
	Remote:FireAllClients("Shot", char, side, origin, hitPos, hitNormal, victim, res and res.Material or nil)
end)
Players.PlayerRemoving:Connect(function(p) lastShot[p] = nil end)
