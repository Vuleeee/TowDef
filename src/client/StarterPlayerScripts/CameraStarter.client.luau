--!strict
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local LocalPlayer = Players.LocalPlayer
local ClientScriptsFolder = script.Parent

local CameraControlFile = ClientScriptsFolder:WaitForChild("CameraControl", 5)
if not CameraControlFile then 
	warn(" CameraStarter: CameraControl module could not be found!")
	return 
end
local CameraControl = require(CameraControlFile) :: any

print(" CameraStarter: Synchronizing view pipelines...")

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if PlayerGui then
	local existingHUD = PlayerGui:FindFirstChild("MainHUD")
	if not existingHUD then
		local studioHUD = StarterGui:FindFirstChild("MainHUD")
		if studioHUD then
			local clonedHUD = studioHUD:Clone()
			clonedHUD.Parent = PlayerGui
		end
	end
end

-- Cloak Character presence updates
local function HideCharacter(character: Model)
	task.wait(0.3)
	character:PivotTo(CFrame.new(0, -100, 0))
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = 1
			part.CanCollide = false
		end
	end
end

if LocalPlayer.Character then HideCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(HideCharacter)

local targetTower = nil
for i = 1, 30 do
	targetTower = Workspace:FindFirstChild("MainTower")
	if targetTower and targetTower:FindFirstChild("TowerCore") then
		break
	end
	task.wait(0.1)
end

if targetTower then
	print(" Camera successfully attached onto server model core.")
	CameraControl.LockOnTower(targetTower :: any)
else
	warn(" MainTower not found. Aligning to Baseplate frame.")
	local baseplate = Workspace:WaitForChild("Baseplate", 5) or Workspace:FindFirstChildWhichIsA("Part")
	if baseplate then
		CameraControl.LockOnTower(baseplate)
	end
end