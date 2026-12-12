-- YeouibongServer: the server owns the staff's size (tool attributes L and W), the moves and the hits.
-- Clients draw the staff and the body from attributes: tool L / W, character YeouiAct = "Move|serverTime|speed".
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local KIT = RS:WaitForChild("Yeouibong")
local D = require(KIT:WaitForChild("Data"))
local REMOTE = KIT:WaitForChild("Remote")
local NAME = "Yeouibong"

local state = {} -- [player] = { last = clock of the last size update, act = move, actEnd, chainTill, cd = {} }
local function toolOf(char)
	local t = char and char:FindFirstChild(NAME)
	return if t and t:IsA("Tool") then t else nil
end
local function sizeOf(tool) return tool:GetAttribute("L") or D.REST.L, tool:GetAttribute("W") or D.REST.W end

-- the hit check, at the moment of the hit
local function strike(plr, char, name, speed)
	local mv = D.MOVES[name]
	local root, tool, me = char:FindFirstChild("HumanoidRootPart"), toolOf(char), char:FindFirstChildOfClass("Humanoid")
	if not (root and tool and me and me.Health > 0) then return end
	local L, W = sizeOf(tool)
	local reach = D.reachOf(mv, L) + 1.2
	local th = D.thick(W) + 0.9
	local cf = root.CFrame
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { char }
	local seen, n = {}, 0
	for _, p in workspace:GetPartBoundsInRadius(cf.Position, reach + 3, op) do
		local v = p:FindFirstAncestorOfClass("Model")
		local hum = v and v:FindFirstChildOfClass("Humanoid")
		local tr = hum and (v:FindFirstChild("HumanoidRootPart") or p)
		if hum and hum.Health > 0 and not seen[v] then
			local rel = cf:PointToObjectSpace(tr.Position) -- x right, y up, -z forward
			local fwd, side, up = -rel.Z, rel.X, rel.Y
			local ok
			if mv.shape == "all" then
				ok = math.sqrt(fwd * fwd + side * side) <= reach and math.abs(up) <= 3 + th
			elseif mv.shape == "arc" then
				local d = math.sqrt(fwd * fwd + side * side)
				ok = d <= reach and math.abs(up) <= 3 + th and (d < 2 or math.deg(math.atan2(math.abs(side), fwd)) <= mv.half)
			elseif mv.shape == "slam" then
				ok = fwd > -1 and fwd <= reach and math.abs(side) <= (mv.width or 2) / 2 + th and math.abs(up) <= 4
			else -- line
				ok = fwd > -1 and fwd <= reach and math.abs(side) <= th + 0.6 and math.abs(up) <= 2.4 + th
			end
			if ok then
				seen[v] = true
				n += 1
				local old = hum:FindFirstChild("creator")
				if old then old:Destroy() end
				local tag = Instance.new("ObjectValue")
				tag.Name, tag.Value, tag.Parent = "creator", plr, hum
				Debris:AddItem(tag, 2)
				hum:TakeDamage(D.damageOf(mv.dmg, L, W))
				if mv.heavy and not tr.Anchored then
					local dir = (tr.Position - root.Position) * Vector3.new(1, 0, 1)
					dir = if dir.Magnitude > 0.1 then dir.Unit else cf.LookVector
					local at = Instance.new("Attachment")
					at.Parent = tr
					local lv = Instance.new("LinearVelocity")
					local vel = if mv.launch then dir * 8 + Vector3.new(0, 52, 0) else dir * (30 + 4 * W) + Vector3.new(0, 14, 0)
					lv.Attachment0, lv.MaxForce, lv.VectorVelocity, lv.Parent = at, 60000, vel, tr
					task.delay(0.16, function() lv:Destroy() at:Destroy() end)
				end
			end
		end
	end
	if n > 0 then char:SetAttribute("YeouiHit", (char:GetAttribute("YeouiHit") or 0) + 1) end -- clients freeze the swing for a moment
end

REMOTE.OnServerEvent:Connect(function(plr, what, a, b)
	local char = plr.Character
	local tool = toolOf(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (tool and hum and hum.Health > 0) then return end
	local s = state[plr]
	if not s then s = { last = os.clock(), cd = {} } state[plr] = s end
	local now = os.clock()
	if what == "Size" and type(a) == "number" and type(b) == "number" and a == a and b == b then
		-- the owner changes it smoothly while a button is held; accept no more than the hold rate allows (plus slack for lag)
		local L, W = sizeOf(tool)
		local dt = math.min(now - s.last, 0.5) + 0.12
		s.last = now
		local step = (D.RATE.L + L * D.GROW) * 30 * dt + 2 -- holds speed up a lot (Data ACCEL / BOOST), so the step is wide
		local nL = math.clamp(a, L - step, L + step)
		local k = (D.RATE.W ^ 30) ^ dt
		local nW = math.clamp(b, W / k, W * k)
		tool:SetAttribute("L", math.clamp(nL, D.LIMIT.L[1], D.LIMIT.L[2]))
		tool:SetAttribute("W", math.clamp(nW, D.LIMIT.W[1], D.LIMIT.W[2]))
	elseif what == "Atk" and (a == "M1" or a == "M2") then
		local name
		if a == "M2" then
			if (s.cd.M2 or 0) > now then return end
			name = "M2"
		else
			name = if s.act and s.chainTill and now <= s.chainTill and D.MOVES[s.act].next then D.MOVES[s.act].next else D.FIRST
		end
		if s.actEnd and now < s.actEnd - D.BUFFER then return end -- still swinging
		local mv = D.MOVES[name]
		local L, W = sizeOf(tool)
		local speed = D.speedOf(L, W)
		local dur = mv.dur / speed
		local startAt = math.max(now, s.actEnd or now)
		s.act, s.actEnd = name, startAt + dur + (mv.rest or 0) / speed
		s.chainTill = if mv.next then startAt + dur + D.CHAIN else nil
		if mv.cd then
			s.cd[name] = startAt + mv.cd
			char:SetAttribute("YBCD_" .. name, workspace:GetServerTimeNow() + (startAt - now) + mv.cd) -- the HUD's cooldown chip
		end
		task.delay(startAt - now, function()
			if toolOf(char) ~= tool then return end
			char:SetAttribute("YeouiAct", string.format("%s|%.3f|%.3f", name, workspace:GetServerTimeNow(), speed))
			task.delay(dur * mv.hit, strike, plr, char, name, speed)
		end)
	end
end)

local function setup(tool)
	if tool:GetAttribute("L") == nil then tool:SetAttribute("L", D.REST.L) end
	if tool:GetAttribute("W") == nil then tool:SetAttribute("W", D.REST.W) end
end
local function onCharacter(plr, char)
	state[plr] = nil
	char.ChildAdded:Connect(function(c)
		if c.Name == NAME and c:IsA("Tool") then setup(c) end
	end)
end
local function onPlayer(plr)
	plr.CharacterAdded:Connect(function(c) onCharacter(plr, c) end)
	if plr.Character then onCharacter(plr, plr.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(plr) state[plr] = nil end)
for _, p in Players:GetPlayers() do onPlayer(p) end
