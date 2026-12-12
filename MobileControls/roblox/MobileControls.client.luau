-- StarterPlayerScripts.MobileControls (2026-11-26): on-screen buttons for touch players, one set per weapon.
-- Each button presses the weapon's own key through ReplicatedStorage.MobileKeys, so the weapon scripts are unchanged.
-- Shown while a weapon is held, on touch devices (or with workspace attribute MobileControlsTest = true).
-- Equip / unequip: tap the weapon tile in the HUD. The middle of the screen is the aim point (crosshair).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local MK = require(RS:WaitForChild("MobileKeys"))
local Catalog = require(RS:WaitForChild("Loadout"):WaitForChild("WeaponCatalog"))
local me = Players.LocalPlayer

local K, MB = Enum.KeyCode, Enum.UserInputType
-- { label, input, name, kind }  kind: nil = press/hold like the key, "double" = double tap and hold (Rin's rush),
-- "activate" = also fires the Tool's Activated (weapons that attack on Activated)
local LAYOUT = {
	["X-Gloves"] = "dynamic", -- built from the current mode by xglovesLayout() below
	CrimsonReaperScythe = { { "M1", MB.MouseButton1, "Reaper" }, { "M2", MB.MouseButton2, "Grim" } },
	TwinHandCannons = { { "M1", MB.MouseButton1, "Fire" } },
	JesterDeck = {
		{ "M1", MB.MouseButton1, "Throw" }, { "1", K.One, "Card 1" }, { "2", K.Two, "Card 2" }, { "3", K.Three, "Card 3" },
		{ "R", K.R, "Shuffle" },
	},
	Magic = {
		{ "E", K.E, "Beam" }, { "Q", K.Q, "Beam on" }, { "C", K.C, "Charge" }, { "R", K.R, "Wind" },
		{ "T", K.T, "Void" }, { "G", K.G, "Ice" }, { "H", K.H, "Aura" }, { "Y", K.Y, "Fireball" },
	},
	ShockRam = { { "M1", MB.MouseButton1, "Ram", "activate" } },
	RinKagune1 = { { "M1", MB.MouseButton1, "Lash" }, { "F", K.F, "Shield" }, { "WW", K.W, "Rush", "double" } },
	["3bullet Revolver"] = { { "M1", MB.MouseButton1, "Fire", "activate" }, { "R", K.R, "Reload" }, { "RUN", K.LeftShift, "Run" } },
	Yeouibong = {
		{ "M1", MB.MouseButton1, "String" }, { "M2", MB.MouseButton2, "Wheel" }, { "Z", K.Z, "Shrink" }, { "X", K.X, "Extend" },
		{ "C", K.C, "Thicken" }, { "V", K.V, "Thin" }, { "SH", K.LeftShift, "Faster" }, { "R", K.R, "Reset" },
	},
	KairosSpine = { { "E", K.E, "Burst" } },
}
-- X-Gloves (2026-11-26, user: "too many things blocking the screen"): only the buttons the current mode can use.
-- Base: punches, fly, awaken + the base moves. Awakened: + Ultimate. Flying: + up / down (+ boost in Ultimate).
-- Each move button shows its own cooldown, so the move list is hidden on touch.
local XGMOVES
local SHORT = {
	XBurner = "X-Burner", Axle = "Axle", SkyStep = "Dash", Zero = "ZPB", SkyGuard = "Guard", Pulse = "Harmony", FPunch = "F-Punch",
	Rise = "Upper", XStream = "X-Stream", Absorb = "Absorb", TwinBurner = "XX-Burn", BigBang = "Big Bang", HyperStream = "H-Stream",
	Nova = "Mitena", Mantle = "Mantello", Overdrive = "Attack", XCannon = "X-Cannon", ZeroDW = "ZPB", AbsorbDW = "Absorb",
	Condensed = "Condense", Oath = "Oath", UBurner = "X-Burner", UAxle = "Axle", Rush = "Rush", UZero = "ZPB", URevised = "Absorb",
	Intuition = "Intuit", UPunch = "F-Punch", UTwin = "XX-Burn", UStream = "H-Stream", UCondensed = "Condense",
}
local function xglovesLayout(char)
	if not XGMOVES then
		local root = RS:FindFirstChild("EmberGauntlets")
		local m = root and root:FindFirstChild("XGMoves")
		if m then XGMOVES = require(m) end
	end
	local awake, ult, flying = char:GetAttribute("XGAwake") == true, char:GetAttribute("XGUlt") == true, char:GetAttribute("XGFlying") == true
	local mode = if ult then "udw" elseif awake then "dw" else "base"
	local list = {
		{ "M1", MB.MouseButton1, "Punch" }, { "M2", MB.MouseButton2, "Flame" },
		{ "F", K.F, if flying then "Land" else "Fly" }, { "B", K.B, if awake then "Calm" else "Awaken" },
	}
	if awake then table.insert(list, { "N", K.N, "Ultimate" }) end
	if flying then
		table.insert(list, { "UP", K.Space, "Up" })
		table.insert(list, { "DN", K.LeftControl, "Down" })
		if awake then table.insert(list, { "BST", K.ButtonL3, "Boost" }) end
	end
	for _, d in (XGMOVES and XGMOVES.LIST[mode]) or {} do
		table.insert(list, { d.key, K[d.key], SHORT[d.id] or d.name:sub(1, 8), nil, cd = "XGMV_" .. d.id, cdLen = d.cd })
	end
	return list, mode .. (if flying then "F" else "")
end

local ACCENT = {}
for _, w in Catalog do ACCENT[w.id] = w.accent end

local function new(class, props, kids)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	for _, c in kids or {} do c.Parent = o end
	return o
end

local gui = new("ScreenGui", { Name = "MobileControls", ResetOnSpawn = false, DisplayOrder = 6, IgnoreGuiInset = true, Enabled = false })
local pad = new("Frame", {
	Name = "Pad", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -150), Size = UDim2.fromOffset(5 * 52, 4 * 52),
	BackgroundTransparency = 1, Parent = gui,
}, {
	new("UIGridLayout", {
		CellSize = UDim2.fromOffset(48, 48), CellPadding = UDim2.fromOffset(4, 4), StartCorner = Enum.StartCorner.BottomRight,
		FillDirection = Enum.FillDirection.Horizontal, FillDirectionMaxCells = 5, SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}),
})
local cross = new("Frame", {
	Name = "Crosshair", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.15, Parent = gui,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), new("UIStroke", { Thickness = 1.5, Transparency = 0.3 }) })
-- (the HUD's own WEAPONS chip is already a button, so there is no menu button here)

local function heldTool()
	local c = me.Character
	return c and c:FindFirstChildOfClass("Tool")
end

-- one button: pressing it presses the key, letting go (or sliding off the screen) lets go of the key
local function hookPress(btn, onDown, onUp)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType ~= MB.Touch and input.UserInputType ~= MB.MouseButton1 then return end
		onDown()
		local conn
		conn = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				conn:Disconnect()
				onUp()
			end
		end)
	end)
end

local current
local cdButtons = {}
local function build(id, list, weapon)
	for _, c in pad:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
	MK.releaseAll()
	current = id
	cdButtons = {}
	local accent = ACCENT[weapon or id] or Color3.fromRGB(120, 200, 255)
	for i, b in list or {} do
		local label, code, name, kind = b[1], b[2], b[3], b[4]
		local btn = new("TextButton", {
			Name = name, LayoutOrder = i, Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(14, 16, 18),
			BackgroundTransparency = 0.45, Parent = pad,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			new("UIStroke", { Color = accent, Thickness = 2, Transparency = 0.2 }),
			new("TextLabel", { Name = "Key", Text = label, Size = UDim2.new(1, 0, 0.62, 0), Position = UDim2.fromScale(0, 0.06),
				BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = Color3.new(1, 1, 1) }),
			new("TextLabel", { Name = "Name", Text = name, Size = UDim2.new(1, -6, 0.3, 0), Position = UDim2.new(0, 3, 0.6, 0),
				BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextScaled = true, TextColor3 = accent }),
		})
		if b.cd then
			local cdT = new("TextLabel", { Name = "Cd", Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3,
				Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3, Parent = btn })
			table.insert(cdButtons, { btn = btn, cdT = cdT, attr = b.cd })
		end
		local function look(down)
			btn.BackgroundColor3 = if down then accent else Color3.fromRGB(14, 16, 18)
			btn.Key.TextColor3 = if down then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
		end
		hookPress(btn, function()
			look(true)
			if kind == "double" then
				MK.press(code) MK.release(code)
				task.wait(0.06)
				MK.press(code)
			else
				MK.press(code)
			end
			if kind == "activate" then local t = heldTool() if t then t:Activate() end end
		end, function()
			look(false)
			MK.release(code)
			if kind == "activate" then local t = heldTool() if t then t:Deactivate() end end
		end)
	end
end

RunService.Heartbeat:Connect(function()
	local pg = me:FindFirstChild("PlayerGui")
	local hud, sel = pg and pg:FindFirstChild("XHud"), pg and pg:FindFirstChild("XWeaponSelect")
	local menuOpen = sel and sel.Enabled
	local on = MK.active() and gui.Parent ~= nil
	gui.Enabled = on and (not hud or hud.Enabled or menuOpen)
	local id = me:GetAttribute("Weapon")
	local show = on and heldTool() ~= nil and not menuOpen and (not hud or hud.Enabled)
	pad.Visible, cross.Visible = show, show
	if show then
		local a = MK.aimScreen()
		cross.Position = UDim2.fromOffset(a.X, a.Y)
	end
	if show then
		local list, key = LAYOUT[id], id
		if list == "dynamic" then
			list, key = xglovesLayout(me.Character)
			key = id .. ":" .. key
		end
		if key ~= current then build(key, list, id) end
		local char, now = me.Character, workspace:GetServerTimeNow()
		for _, c in cdButtons do
			local left = (char and char:GetAttribute(c.attr) or 0) - now
			c.cdT.Text = if left > 0 then string.format("%.1f", left) else ""
			c.btn.Key.TextTransparency = if left > 0 then 0.7 else 0
			local nl = c.btn:FindFirstChild("Name") -- (btn.Name is the button's own name, not this label)
			if nl then nl.TextTransparency = if left > 0 then 0.7 else 0 end
		end
	end
	if not show and current then MK.releaseAll() current = nil for _, c in pad:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end end
end)
gui.Parent = me:WaitForChild("PlayerGui")
