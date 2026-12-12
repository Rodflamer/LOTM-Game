-- Fireball v3 reference (2026-11-22): the light under each stationary fireball breathes / flickers like the videos'
-- "colour over lifetime with a bunch of keys" light. Client-side so it is smooth (never animate visuals on the server).
local RunService = game:GetService("RunService")
local lights = {}
local function scan()
	lights = {}
	local f = workspace:FindFirstChild("FireballRef")
	if not f then return end
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("PointLight") then table.insert(lights, { l = d, ph = math.random() * 10 }) end
	end
end
scan()
workspace.ChildAdded:Connect(function(c) if c.Name == "FireballRef" then task.wait(1); scan() end end)
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for _, x in ipairs(lights) do
		if x.l.Parent then
			local k = 0.78 + 0.14 * math.sin(t * 9.3 + x.ph) + 0.08 * math.sin(t * 23.7 + x.ph * 2) + 0.05 * math.sin(t * 41 + x.ph * 3)
			x.l.Brightness = 1.6 * k
			x.l.Range = 13 + 1.5 * k
		end
	end
end)
