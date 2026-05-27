--!strict
local GameOverHandler = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

function GameOverHandler.Start()
	local gameOverEvent = ReplicatedStorage:WaitForChild("GameOverEvent", 10) :: RemoteEvent?
	
	if not gameOverEvent then
		warn(" [GameOverHandler Error]: GameOverEvent not found in ReplicatedStorage!")
		return
	end

	gameOverEvent.OnClientEvent:Connect(function()
		
		local player = Players.LocalPlayer
		local playerGui = player:WaitForChild("PlayerGui")
		local mainHUD = playerGui:FindFirstChild("MainHUD") :: ScreenGui?

		if mainHUD then
			local readyButton = mainHUD:FindFirstChild("ReadyButton", true) :: TextButton?
			if readyButton then
				readyButton.Visible = false
			end

			local gameOverLabel = Instance.new("TextLabel")
			gameOverLabel.Name = "GameOverLabel"
			gameOverLabel.Size = UDim2.new(1, 0, 1, 0)
			gameOverLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			gameOverLabel.BackgroundTransparency = 0.5 -- Blago zamračena pozadina
			gameOverLabel.Text = "GAME OVER"
			gameOverLabel.Font = Enum.Font.GothamBold
			gameOverLabel.TextSize = 60
			gameOverLabel.TextColor3 = Color3.fromRGB(231, 76, 60) -- Jarko crvena boja
			gameOverLabel.Parent = mainHUD
			
		else
			warn(" [GameOverHandler Error]: MainHUD not found in PlayerGui-ju!")
		end
	end)
end

function GameOverHandler.Initialize()
	GameOverHandler.Start()
end

return GameOverHandler