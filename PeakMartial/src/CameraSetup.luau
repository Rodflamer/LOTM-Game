
-- Lock camera and hide character for clean IF experience
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Lock camera
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.new(0, 500, 0) * CFrame.Angles(math.rad(-90), 0, 0)

-- Hide character once it loads
local function hideCharacter(char)
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("Decal") then
			part.Transparency = 1
		end
		if part:IsA("BillboardGui") or part:IsA("SurfaceGui") then
			part.Enabled = false
		end
	end
	-- Disable jumping and walking sounds
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 0
		hum.JumpPower = 0
	end
end

if player.Character then hideCharacter(player.Character) end
player.CharacterAdded:Connect(hideCharacter)

-- Keep camera locked
RunService.RenderStepped:Connect(function()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.new(0, 500, 0) * CFrame.Angles(math.rad(-90),0,0)
end)
