--!strict
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Pronalazimo Ready dugme kroz PlayerGui putanju
local mainHUD = PlayerGui:WaitForChild("MainHUD")
local controlPanel = mainHUD:WaitForChild("ControlPanel")
local readyButton = controlPanel:WaitForChild("Ready") :: TextButton

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReadyEvent = ReplicatedStorage:WaitForChild("ReadyEvent") :: RemoteEvent

-- Povezujemo klik
readyButton.MouseButton1Click:Connect(function()
	ReadyEvent:FireServer()
	print("🖱️ Kliknuto Ready dugme! Signal poslat serveru.")
end)