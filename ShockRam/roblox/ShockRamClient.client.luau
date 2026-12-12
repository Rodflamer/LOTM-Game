-- ShockRamClient: poses every worn Shock-Ram (tag "ShockRam") and draws the Ram String on this client; also the local
-- player's input and coil meter.
-- Equip: the open shells clamp shut on the arm, the latches flip over, the coils light one by one, the rams pump once.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local KIT = RS:WaitForChild("ShockRam")
local Rig = require(KIT:WaitForChild("ShockRamRig"))
local Motion = require(KIT:WaitForChild("ShockRamMotion"))
local FX = require(KIT:WaitForChild("ShockRamFX"))
local Remote = KIT:WaitForChild("Remote")
local player = Players.LocalPlayer
local IDLE, DUR, FAR = 0.85, 1.35, 160
local TOOL = "ShockRam"

local worn = {} -- gauntlet model -> record
local bodies = {} -- character -> { joints, swing, w }
local function smooth(t, a, b)
	t = math.clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function equipPose(t)
	local open = 1 - smooth(t, 0.1, 0.42) * 0.65 - smooth(t, 0.45, 0.62) * 0.35 -- shells, then latches
	local pump = smooth(t, 0.95, 1.03) * (1 - smooth(t, 1.08, 1.32))
	return {
		open = open,
		charge = math.floor(smooth(t, 0.5, 0.95) * 8 + 0.01),
		ram = pump * 0.35,
		fist = -0.8 * (1 - smooth(t, 0.15, 0.5)) + IDLE * smooth(t, 0.55, 0.85),
	}
end

-- ===================================================================== gauntlets
local function add(g)
	if worn[g] then
		return
	end
	local char = g.Parent
	if not (char and char:IsDescendantOf(workspace)) then
		return
	end
	for _ = 1, 40 do -- the joints can arrive a moment after the tag
		local ok, rig = pcall(Rig.wrap, g, char, g:GetAttribute("Side"))
		if ok then
			worn[g] = { rig = rig, char = char, side = g:GetAttribute("Side"), at = g:GetAttribute("EquipAt") or 0, spin = 0 }
			bodies[char] = bodies[char] or { w = 0, joints = {}, rams = {} }
			bodies[char].rams[worn[g].side] = g
			return
		end
		task.wait(0.05)
		if not g.Parent then
			return
		end
	end
	warn("ShockRam: could not find the joints of", g:GetFullName())
end
CS:GetInstanceAddedSignal("ShockRam"):Connect(add)
CS:GetInstanceRemovedSignal("ShockRam"):Connect(function(g)
	worn[g] = nil
end)
for _, g in CS:GetTagged("ShockRam") do
	task.spawn(add, g)
end

-- ===================================================================== body layer (Motor6D or AnimationConstraint joints)
local JOINTS = { "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "Waist", "Neck" }
local function joint(b, char, name)
	local j = b.joints[name]
	if j and j.obj.Parent then
		return j
	end
	local obj = char:FindFirstChild(name, true)
	if not (obj and (obj:IsA("Motor6D") or obj:IsA("AnimationConstraint"))) then
		return nil
	end
	local fr = if obj:IsA("Motor6D") then obj.C0.Rotation else obj.Attachment0.CFrame.Rotation
	j = { obj = obj, fr = fr, inv = fr:Inverse() }
	b.joints[name] = j
	return j
end
local function baseOf(j)
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then
		cur = j.base -- nothing animated it since our last write
	end
	j.base = cur
	return cur
end
local function write(j, cf)
	j.obj.Transform = cf
	j.wrote = j.obj.Transform
end
local rad = math.rad
local function arm(p, y, t, side, wy)
	local s = if side == "R" then 1 else -1
	return CFrame.Angles(0, rad(y * s - wy), 0) * CFrame.Angles(rad(p), 0, 0) * CFrame.Angles(0, rad(t * s), 0)
end
local function pose(char, b, dt)
	local sw, want = b.swing, 0
	local q
	if sw then
		if b.stop and b.stop > 0 then
			b.stop -= dt
		else
			sw.t += dt
		end
		local atk = Motion.STRING[sw.n]
		q = Motion.sample(atk, sw.t)
		want, b.hold = 1, 0.28
		b.last = q
		if sw.t >= atk.dur then
			b.swing = nil
		end
	end
	if not sw and b.hold and b.hold > 0 then -- keep the guard up for a moment, so a string does not drop the arms
		b.hold -= dt
		want = 1
	end
	b.w += (want - b.w) * math.min(1, dt * (want > b.w and 40 or 11))
	local w = b.w
	q = q or b.last
	-- arms held a little away from the body while worn, so the fists clear the legs
	for _, side in { "R", "L" } do
		local full = if side == "R" then "Right" else "Left"
		local sh, el = joint(b, char, full .. "Shoulder"), joint(b, char, full .. "Elbow")
		if sh and el then
			local base = baseOf(sh)
			local idle = (sh.inv * CFrame.Angles(0, 0, rad(side == "R" and 9 or -9)) * sh.fr) * base
			local be = baseOf(el)
			if w > 0.01 and q then
				local target = sh.inv * arm(q[side .. "p"], q[side .. "y"], q[side .. "t"], side, q.wy) * sh.fr
				write(sh, idle:Lerp(target, w))
				write(el, be:Lerp(el.inv * CFrame.Angles(rad(q[side .. "e"]), 0, 0) * el.fr, w))
			else
				write(sh, idle)
				write(el, be)
			end
		end
	end
	if w > 0.01 and q then
		local wa, ne = joint(b, char, "Waist"), joint(b, char, "Neck")
		if wa then
			write(wa, (wa.inv * CFrame.Angles(0, rad(q.wy * w), 0) * CFrame.Angles(rad(q.wp * w), 0, 0) * wa.fr) * baseOf(wa))
		end
		if ne then
			write(ne, (ne.inv * CFrame.Angles(0, rad(-q.wy * 0.8 * w), 0) * ne.fr) * baseOf(ne))
		end
	end
end

local function piece(b, side, name)
	local g = b.rams[side]
	return g and g:FindFirstChild(side .. "_" .. name, true)
end
local function startSwing(char, n)
	local b = bodies[char]
	if not b then return end
	b.swing, b.stop = { n = n, t = 0 }, 0
	local atk = Motion.STRING[n]
	local hand = piece(b, atk.side, "Hand") or char:FindFirstChild("HumanoidRootPart")
	task.delay(math.max(0, atk.hit - 0.08), function()
		if hand and hand.Parent then
			FX.sound(atk.heavy and "heavySwing" or "swing", hand)
		end
	end)
	task.delay(atk.hit, function()
		local s = b.swing
		if not (s and s.n == n and hand and hand.Parent) then return end
		FX.sound("clunk", hand, atk.heavy and 0.6 or 0.85)
		if atk.heavy then -- arcs jump between the three ram heads
			local function head(k)
				return function()
					local r = piece(b, atk.side, "Ram" .. k)
					return r and (r.CFrame * CFrame.new(0, -r.Size.Y * 0.46, 0)).Position
				end
			end
			for k = 1, 3 do
				FX.arc(head(k), head(k % 3 + 1), { n = 3, w = 0.06, life = 0.3, jag = 0.12 })
			end
		end
	end)
end

RunService.PreSimulation:Connect(function(dt)
	local now, cam = workspace:GetServerTimeNow(), workspace.CurrentCamera.CFrame.Position
	for char, b in bodies do
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not (char.Parent and root and (b.rams.R and b.rams.R.Parent or b.rams.L and b.rams.L.Parent)) then
			bodies[char] = nil
		elseif (root.Position - cam).Magnitude < FAR and hum and hum.Health > 0 then
			pose(char, b, dt)
		end
	end
	for g, w in worn do
		if not g.Parent then
			worn[g] = nil
			continue
		end
		local root = w.char:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - cam).Magnitude > FAR then
			continue
		end
		local t = now - w.at
		local coils = w.char:GetAttribute("SRCoils") or 0
		local b = bodies[w.char]
		local sw = b and b.swing
		if t < DUR then
			w.done = false
			w.rig.pose = equipPose(t)
			w.rig:apply()
		elseif sw then
			local atk = Motion.STRING[sw.n]
			local ram = if atk.side == w.side then Motion.ram(atk, sw.t) else 0
			w.done = false
			w.rig.pose = { fist = 1, ram = ram, charge = coils }
			w.rig:apply()
		elseif not w.done or w.coils ~= coils then
			w.done, w.coils = true, coils
			w.rig.pose = { fist = IDLE, charge = coils }
			w.rig:apply()
		else
			w.rig:apply(true)
		end
	end
end)

-- ===================================================================== events
Remote.OnClientEvent:Connect(function(kind, char, n, hits)
	if kind == "Swing" then
		if char ~= player.Character then
			startSwing(char, n) -- our own swing already started on the press
		end
	elseif kind == "Hit" then
		local b = bodies[char]
		local atk = Motion.STRING[n]
		local root = char:FindFirstChild("HumanoidRootPart")
		if not (b and atk and root) then return end
		if b.swing and b.swing.n == n then
			b.stop = atk.stop
		end
		local dir = root.CFrame.LookVector
		for _, h in hits do
			local model, point = h[1], h[2]
			local hand = piece(b, atk.side, "Hand")
			if hand then -- on the fist that is really out on this screen, pushed to the target's surface
				local f = hand.Position + dir * 0.9
				point = if (f - point).Magnitude < 4 then f:Lerp(point, 0.35) else point
			end
			FX.impact(point, dir, atk.heavy, char:GetAttribute("SRCoils") or 0)
		end
	end
end)

-- ===================================================================== local player: input, lunge
local combo = { n = 0, next = 0, last = 0, queued = 0 }
local function press()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local b = char and bodies[char]
	if not (b and hum and hum.Health > 0 and char:FindFirstChild(TOOL)) then return end
	local g = b.rams.R
	if not g or workspace:GetServerTimeNow() - (worn[g] and worn[g].at or 0) < DUR then return end -- still clamping on
	local now = os.clock()
	if now < combo.next then
		combo.queued = now
		return
	end
	local n = if now - combo.last > Motion.COMBO_RESET or combo.n >= #Motion.STRING then 1 else combo.n + 1
	local atk = Motion.STRING[n]
	combo.n, combo.next, combo.last, combo.queued = n, now + atk.next, now + atk.next, 0
	Remote:FireServer("M1")
	startSwing(char, n)
	local root = char:FindFirstChild("HumanoidRootPart")
	task.delay(math.max(0, atk.hit - 0.06), function()
		if root and root.Parent and hum.FloorMaterial ~= Enum.Material.Air then
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0) + root.CFrame.LookVector * atk.push
		end
	end)
end
RunService.Heartbeat:Connect(function()
	if combo.queued > 0 and os.clock() >= combo.next then -- input buffer: a press in the last 0.25 s still counts
		if combo.next - combo.queued <= 0.25 then press() else combo.queued = 0 end
	end
end)
local function hook(tool)
	if tool:IsA("Tool") and tool.Name == TOOL and not tool:GetAttribute("SRHooked") then
		tool:SetAttribute("SRHooked", true)
		tool.Activated:Connect(press)
	end
end
local function onCharacter(char)
	for _, c in char:GetChildren() do hook(c) end
	char.ChildAdded:Connect(hook)
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then onCharacter(player.Character) end

-- ===================================================================== coil meter
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.Enabled = "ShockRamHud", false, true, false
local row = Instance.new("Frame")
row.Name, row.AnchorPoint, row.Position, row.Size = "Coils", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -112), UDim2.fromOffset(260, 14)
row.BackgroundTransparency, row.Parent = 1, gui
local lay = Instance.new("UIListLayout")
lay.FillDirection, lay.Padding, lay.HorizontalAlignment, lay.SortOrder = Enum.FillDirection.Horizontal, UDim.new(0, 5), Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder
lay.Parent = row
local cells = {}
for i = 1, Motion.MAX do
	local c = Instance.new("Frame")
	c.LayoutOrder, c.Size, c.BackgroundColor3, c.BorderSizePixel = i, UDim2.fromOffset(27, 12), Color3.fromRGB(46, 28, 18), 0
	local u = Instance.new("UICorner")
	u.CornerRadius, u.Parent = UDim.new(0, 3), c
	local st = Instance.new("UIStroke")
	st.Color, st.Thickness, st.Transparency, st.Parent = Color3.fromRGB(176, 92, 44), 1.5, 0.2, c
	local sc = Instance.new("UIScale")
	sc.Parent = c
	c.Parent = row
	cells[i] = { f = c, s = sc }
end
gui.Parent = player:WaitForChild("PlayerGui")
local TS = game:GetService("TweenService")
local shown = 0
RunService.Heartbeat:Connect(function()
	local char = player.Character
	local on = char ~= nil and char:FindFirstChild(TOOL) ~= nil
	if gui.Enabled ~= on then gui.Enabled = on end
	local n = char and char:GetAttribute("SRCoils") or 0
	if n ~= shown then
		for i, c in cells do
			c.f.BackgroundColor3 = if i <= n then Color3.fromRGB(150, 84, 255) else Color3.fromRGB(46, 28, 18)
		end
		if n > shown then
			local c = cells[n]
			c.s.Scale = 1.45
			TS:Create(c.s, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			FX.sound("coil", gui, 0.9 + n * 0.08)
		end
		shown = n
	end
end)
-- test hook: workspace attribute SRTest = "M1|<any>" presses M1 (Studio only)
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("SRTest"):Connect(press)
end
