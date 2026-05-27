--!strict
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerService = require(ServerScriptService.Server.Services.TowerService)
local EnemyFactory = require(ServerScriptService.Server.Services.EnemyFactory)

local currentWave = 1
local waveInProgress = false


local function StartNextWave()
	if waveInProgress or TowerService.IsGameOver() then return end
	waveInProgress = true

	EnemyFactory.SetWave(currentWave)

	local enemiesToSpawn = 5 + (currentWave * 5)
	
	task.spawn(function()
		for i = 1, enemiesToSpawn do
			if TowerService.IsGameOver() then break end
			
			local spawnPos = Vector3.new(100, 3, math.random(-50, 50))
			local enemyObject = EnemyFactory.new(spawnPos)
			
			task.wait(1.2)
		end
		
		if currentWave % 10 == 0 and not TowerService.IsGameOver() then
			task.wait(2.0) -- Kratka dramatična pauza pre dolaska gazde)
			
			local spawnPos = Vector3.new(100, 3, 0) -- Boss ide pravo po sredini mape
			local bossObject = EnemyFactory.new(spawnPos)
			
			if bossObject.Type ~= "Boss" then
				bossObject.Type = "Boss"
				if bossObject.Instance then
					bossObject.Instance.Color = Color3.fromRGB(142, 68, 173)
					bossObject.Instance.Size = Vector3.new(6, 6, 6)
					bossObject.Instance:SetAttribute("Type", "Boss")
				end
			end
		end
		
		while EnemyFactory.GetActiveCount() > 0 and not TowerService.IsGameOver() do
			task.wait(1.0)
		end
		
		if not TowerService.IsGameOver() then
			TowerService.RewardWaveClear(currentWave)
			currentWave += 1
			waveInProgress = false
		end
	end)
end

local function BootSystem()
	TowerService.Initialize()
	
	local readyEvent = ReplicatedStorage:WaitForChild("ReadyEvent", 5) :: RemoteEvent?
	if readyEvent then
		readyEvent.OnServerEvent:Connect(function(player)
			if waveInProgress then
				return
			end
			
			StartNextWave()
		end)
	else
		warn(" [MainServer]: ReadyEvent notfound ReplicatedStorage!")
	end
end

task.spawn(BootSystem)