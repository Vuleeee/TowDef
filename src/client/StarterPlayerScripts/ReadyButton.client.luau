--!strict
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

task.wait(1.5)

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if not PlayerGui then
	warn(" ReadyButton: PlayerGui timed out!")
	return
end

local mainHUD = PlayerGui:WaitForChild("MainHUD", 10)
if not mainHUD then
	warn(" ReadyButton: Still could not find MainHUD inside PlayerGui!")
	return
end

local controlPanel = mainHUD:WaitForChild("ControlPanel", 5)
if not controlPanel then
	warn(" ReadyButton: ControlPanel missing inside MainHUD!")
	return
end

local readyButton = controlPanel:WaitForChild("Ready", 5) :: TextButton
if not readyButton then
	warn(" ReadyButton: Ready button missing inside ControlPanel!")
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReadyEvent = ReplicatedStorage:WaitForChild("ReadyEvent", 5) :: RemoteEvent


readyButton.MouseButton1Click:Connect(function()
	ReadyEvent:FireServer()
	print(" Ready button clicked! Signal sent to the server.")
end)