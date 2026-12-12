-- GameFeel (StarterPlayerScripts, 2026-11-20): hit feedback for EVERY weapon, from the game-feel research
-- (Nintendo / Sakurai):
--   * HITSTOP on the target: a very short freeze-and-shake, scaled by how hard the hit was. It shakes side to side on
--     the ground and up and down in the air, the way Smash sells the weight of a hit.
--   * HIT FLASH: the target flashes white for a few frames, so you know at a glance that the hit connected.
--   * When the hit is YOURS: a tiny camera kick and a soft low "thump" layer under the weapon's own hit sound,
--     pitch-varied so repeated hits never sound identical.
-- Watches every Humanoid; a drop in Health is a hit. No new visuals beyond these: quality, not quantity.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local THUMP = RS:WaitForChild("EmberGauntlets", 10) and RS.EmberGauntlets:FindFirstChild("Sounds") and RS.EmberGauntlets.Sounds:FindFirstChild("Hit")

local function isMine(hum, model)
	local tag = hum:FindFirstChild("creator")
	if tag then return tag.Value == player end
	-- weapons that don't tag: count it if I'm right next to the target with a weapon out
	local me = player.Character
	local hrp, troot = me and me:FindFirstChild("HumanoidRootPart"), model:FindFirstChild("HumanoidRootPart")
	return hrp and troot and me:FindFirstChildOfClass("Tool") and (hrp.Position - troot.Position).Magnitude < 14
end

local function flash(model, dur)
	local h = Instance.new("Highlight")
	h.FillColor = Color3.new(1, 1, 1); h.FillTransparency = 0.25; h.OutlineTransparency = 1
	h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Parent = model
	TweenService:Create(h, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { FillTransparency = 1 }):Play()
	task.delay(dur + 0.05, function() h:Destroy() end)
end

local function hitstopShake(model, hum, dur, amp)
	local lt = model:FindFirstChild("LowerTorso")
	local root = lt and lt:FindFirstChild("Root")
	if not (root and root:IsA("Motor6D")) then return end
	local airborne = hum.FloorMaterial == Enum.Material.Air
	local t0 = os.clock()
	local written, base
	local conn
	conn = RunService.PreSimulation:Connect(function()
		local t = os.clock() - t0
		if not root.Parent or t > dur then
			conn:Disconnect()
			if root.Parent and written and root.Transform == written then root.Transform = base end
			return
		end
		local cur = root.Transform
		if written and cur == written then cur = base end
		base = cur
		local k = amp * (1 - t / dur) * math.sin(t * 95)
		local off = airborne and CFrame.new(0, k, 0) or CFrame.new(k, 0, 0)
		written = base * off
		root.Transform = written
	end)
end

local kickBound = false
local function cameraKick(power)
	if kickBound then return end
	kickBound = true
	local t0 = os.clock()
	local name = "GameFeelKick"
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 2, function()
		local t = os.clock() - t0
		if t > 0.12 then RunService:UnbindFromRenderStep(name); kickBound = false; return end
		local k = (1 - t / 0.12) ^ 2 * (0.05 + 0.1 * power)
		cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0)
	end)
end

local function thump(model, power)
	if not THUMP then return end
	local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not part then return end
	local s = THUMP:Clone()
	s.Volume = 0.25 + 0.25 * power
	s.PlaybackSpeed = 0.62 + math.random() * 0.12            -- low and slightly different every time
	s.Parent = part; s:Play()
	s.Ended:Once(function() s:Destroy() end)
end

local watched = setmetatable({}, { __mode = "k" })
local function watch(hum)
	if watched[hum] then return end
	watched[hum] = true
	local model = hum.Parent
	local last = hum.Health
	hum.HealthChanged:Connect(function(hp)
		local dmg = last - hp
		last = hp
		if dmg <= 0.5 or not model or model == player.Character then return end
		local power = math.clamp(dmg / 25, 0.15, 1)                -- a jab ~0.2, a flame punch ~0.6, a blast = 1
		local stop = 0.05 + 0.09 * power                            -- Sakurai: stronger hit, longer freeze
		flash(model, stop + 0.06)
		hitstopShake(model, hum, stop, 0.08 + 0.14 * power)
		task.defer(function()
			if isMine(hum, model) then cameraKick(power); thump(model, power) end
		end)
	end)
end
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("Humanoid") then watch(d) end end
workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") then watch(d) end end)
