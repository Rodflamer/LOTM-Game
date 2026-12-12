-- ReplicatedStorage.MobileKeys (2026-11-26): on-screen buttons for touch players.
-- Weapon scripts get their UserInputService through this module (`require(MobileKeys).UIS`).
-- It is the real service, plus "virtual" key and mouse presses fired by the MobileControls buttons.
-- On PC nothing changes. Set workspace attribute MobileControlsTest = true to see the buttons in Studio.
local UIS = game:GetService("UserInputService")

local M = {}
local held = {} -- [Enum.KeyCode or Enum.UserInputType] = true while a button holds it
local lists = { InputBegan = {}, InputEnded = {} }

function M.active()
	return workspace:GetAttribute("MobileControlsTest") == true or (UIS.TouchEnabled and not UIS.MouseEnabled)
end

-- touch players aim where the camera looks: the middle of the screen (a crosshair is drawn there)
function M.aimPoint()
	local vp = workspace.CurrentCamera.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

-- the world point being aimed at: under the mouse on PC, under the crosshair on touch (for scripts that used mouse.Hit)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
function M.hit(mouse)
	if not M.active() and mouse then return mouse.Hit.Position end
	local cam = workspace.CurrentCamera
	local p = M.aimPoint()
	local ray = cam:ViewportPointToRay(p.X, p.Y)
	local char = game:GetService("Players").LocalPlayer.Character
	rp.FilterDescendantsInstances = if char then { char } else {}
	local r = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
	local head = char and char:FindFirstChild("Head")
	-- the camera looks down at the player, so the middle of the screen often lands on the floor at their feet:
	-- then aim straight ahead, where the camera faces, at head height
	if head and r and r.Position.Y < head.Position.Y - 2 and (r.Position - head.Position).Magnitude < 90 then
		local flat = (r.Position - head.Position) * Vector3.new(1, 0, 1)
		if flat.Magnitude < 0.5 then flat = cam.CFrame.LookVector * Vector3.new(1, 0, 1) end
		if flat.Magnitude > 0.05 then return head.Position + flat.Unit * 120 end
	end
	return if r then r.Position else ray.Origin + ray.Direction * 1000
end

-- where that point is on the screen (the crosshair is drawn here)
function M.aimScreen()
	local v = workspace.CurrentCamera:WorldToViewportPoint(M.hit(nil))
	return Vector2.new(v.X, v.Y)
end

local function make(code, state)
	local mouse = code.EnumType == Enum.UserInputType
	local p = M.aimPoint()
	return {
		KeyCode = if mouse then Enum.KeyCode.Unknown else code,
		UserInputType = if mouse then code else Enum.UserInputType.Keyboard,
		UserInputState = state,
		Position = Vector3.new(p.X, p.Y, 0),
		Delta = Vector3.zero,
		Virtual = true,
	}
end

local function fire(name, obj)
	for _, f in table.clone(lists[name]) do
		task.spawn(f, obj, false)
	end
end

-- ContextActionService: weapons that bind keys with CAS (X-Gloves) get it through `require(MobileKeys).CAS`.
-- The real binding is made as usual (PC works the same), the handler is also kept here so a button press reaches it,
-- and on touch the CAS's own on-screen buttons are not made (our pad replaces them).
local CAS = game:GetService("ContextActionService")
local binds = {} -- [actionName] = { fn, priority, inputs = { [code] = true }, order }
local bindN = 0
local casDown = {} -- [code] = { actionName, ... } that took the Begin
local function bind(name, fn, touch, priority, ...)
	bindN += 1
	local inputs = {}
	for _, c in { ... } do inputs[c] = true end
	binds[name] = { fn = fn, priority = priority or 2000, inputs = inputs, order = bindN }
	CAS:BindActionAtPriority(name, fn, touch and not M.active(), priority or 2000, ...)
end
local function casFire(code, state)
	local obj = make(code, state)
	if state == Enum.UserInputState.Begin then
		local list = {}
		for name, b in binds do if b.inputs[code] then table.insert(list, name) end end
		-- highest priority first; at the same priority, the latest bind first (as CAS does)
		table.sort(list, function(x, y)
			local a, b = binds[x], binds[y]
			if a.priority ~= b.priority then return a.priority > b.priority end
			return a.order > b.order
		end)
		local took = {}
		for _, name in list do
			local b = binds[name]
			table.insert(took, name)
			local ok, res = pcall(b.fn, name, state, obj)
			if not ok then warn("MobileKeys CAS:", res) end
			if not ok or res == nil or res == Enum.ContextActionResult.Sink then break end
		end
		casDown[code] = took
	else
		for _, name in casDown[code] or {} do
			local b = binds[name]
			if b then local ok, err = pcall(b.fn, name, state, obj) if not ok then warn("MobileKeys CAS:", err) end end
		end
		casDown[code] = nil
	end
end
M.CAS = setmetatable({
	BindAction = function(_, name, fn, touch, ...) bind(name, fn, touch, 2000, ...) end,
	BindActionAtPriority = function(_, name, fn, touch, priority, ...) bind(name, fn, touch, priority, ...) end,
	UnbindAction = function(_, name) binds[name] = nil CAS:UnbindAction(name) end,
}, {
	__index = function(_, k)
		local v = CAS[k]
		if type(v) == "function" then return function(_, ...) return v(CAS, ...) end end
		return v
	end,
})

function M.press(code)
	if held[code] then return end
	held[code] = true
	casFire(code, Enum.UserInputState.Begin)
	fire("InputBegan", make(code, Enum.UserInputState.Begin))
end

function M.release(code)
	if not held[code] then return end
	held[code] = nil
	casFire(code, Enum.UserInputState.End)
	fire("InputEnded", make(code, Enum.UserInputState.End))
end

function M.releaseAll()
	for code in pairs(held) do M.release(code) end
end

-- InputBegan / InputEnded: the real signal plus the virtual presses
local function signal(name)
	local real = UIS[name]
	local sig = {}
	function sig:Connect(f)
		local c = real:Connect(f)
		local l = lists[name]
		table.insert(l, f)
		local conn = { Connected = true }
		function conn:Disconnect()
			c:Disconnect()
			local i = table.find(l, f)
			if i then table.remove(l, i) end
			self.Connected = false
		end
		return conn
	end
	function sig:Once(f)
		local conn
		conn = sig:Connect(function(...)
			conn:Disconnect()
			f(...)
		end)
		return conn
	end
	function sig:Wait()
		local th = coroutine.running()
		local conn
		conn = sig:Connect(function(...)
			conn:Disconnect()
			task.spawn(th, ...)
		end)
		return coroutine.yield()
	end
	return sig
end
local SIGS = { InputBegan = signal("InputBegan"), InputEnded = signal("InputEnded") }

local OVERRIDE = {
	IsKeyDown = function(_, kc) return held[kc] == true or UIS:IsKeyDown(kc) end,
	IsMouseButtonPressed = function(_, t) return held[t] == true or UIS:IsMouseButtonPressed(t) end,
	GetMouseLocation = function() if M.active() then return M.aimScreen() end return UIS:GetMouseLocation() end,
}

M.UIS = setmetatable({}, {
	__index = function(_, k)
		local s = SIGS[k] or OVERRIDE[k]
		if s then return s end
		local v = UIS[k]
		if type(v) == "function" then
			return function(_, ...) return v(UIS, ...) end
		end
		return v
	end,
	__newindex = function(_, k, v) UIS[k] = v end,
})

return M
