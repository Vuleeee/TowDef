--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local GameOverEvent = ReplicatedStorage:WaitForChild("GameOverEvent") :: RemoteEvent

GameOverEvent.OnClientEvent:Connect(function()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "GameOverScreen"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = PlayerGui

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.new(1, 0, 1, 0)
	background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	background.BackgroundTransparency = 1
	background.Parent = screenGui

	local label = Instance.new("TextLabel")
	label.Name = "Title"
	label.Size = UDim2.new(1, 0, 0.2, 0)
	label.Position = UDim2.new(0, 0, 0.4, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 50, 50)
	label.TextSize = 60
	label.Font = Enum.Font.SourceSansBold
	label.TextStrokeTransparency = 0
	label.TextTransparency = 1
	label.Text = "GAME OVER"
	label.Parent = background

	local TweenService = game:GetService("TweenService")
	local info = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	
	TweenService:Create(background, info, {BackgroundTransparency = 0.4}):Play()
	TweenService:Create(label, info, {TextTransparency = 0}):Play()
end)