--!strict
local TowersFolder = script.Parent:WaitForChild("Towers")
local NPCFolder = script.Parent:WaitForChild("NPC")
local ReplicatedStorage = game:GetService("ReplicatedStorage")


local ReadyEvent = ReplicatedStorage:FindFirstChild("ReadyEvent") or Instance.new("RemoteEvent", ReplicatedStorage)
ReadyEvent.Name = "ReadyEvent"

local UpgradeEvent = ReplicatedStorage:FindFirstChild("UpgradeEvent") or Instance.new("RemoteEvent", ReplicatedStorage)
UpgradeEvent.Name = "UpgradeEvent"

local GameOverEvent = ReplicatedStorage:FindFirstChild("GameOverEvent") or Instance.new("RemoteEvent", ReplicatedStorage)
GameOverEvent.Name = "GameOverEvent"


local TowerModel = require(TowersFolder:WaitForChild("TowerModel"))
local TowerService = require(TowersFolder:WaitForChild("TowerService"))
local EnemyFactory = require(NPCFolder:WaitForChild("EnemyFactory"))
local EnemyController = require(NPCFolder:WaitForChild("EnemyControl"))


local currentWave = 0
local waveActive = false
local isReady = false 
local gameIsRunning = true 


ReadyEvent.OnServerEvent:Connect(function(player)
	isReady = true
end)

UpgradeEvent.OnServerEvent:Connect(function(player, statName: string)
	TowerService.Upgrade(statName)
end)

GameOverEvent.OnServerEvent:Connect(function()
	gameIsRunning = false
end)

local function RollComponent(pool: { { Weight: number, Value: any } }): any
	local totalWeight = 0
	for _, item in pool do totalWeight += item.Weight end

	local roll = math.random(1, totalWeight)
	local counter = 0

	for _, item in pool do
		counter += item.Weight
		if roll <= counter then
			return item.Value
		end
	end
end


local function SpawnWave()
	if not gameIsRunning then return end
	currentWave += 1
	waveActive = true
	print("--- STARTING WAVE " .. currentWave .. " ---")

	local folder = workspace:FindFirstChild("Enemies") or Instance.new("Folder", workspace)
	folder.Name = "Enemies"

	local spawnCount = math.min(15, 5 + (currentWave * 2))


	local HealthPool = {
		{Weight = 60, Value = {Type = "Normal", HP = 100, Color = Color3.fromRGB(200, 50, 50), Size = Vector3.new(4, 4, 4)}},
		{Weight = 25, Value = {Type = "Fragile", HP = 40, Color = Color3.fromRGB(200, 150, 50), Size = Vector3.new(2.5, 2.5, 2.5)}},
		{Weight = 15, Value = {Type = "Tanky", HP = 350, Color = Color3.fromRGB(100, 20, 20), Size = Vector3.new(6, 6, 6)}}
	}

	local MovementPool = {
		{Weight = 50, Value = {Type = "Walking", Speed = 12, Height = 2}},
		{Weight = 30, Value = {Type = "Running", Speed = 24, Height = 2}},
		{Weight = 20, Value = {Type = "Flying", Speed = 14, Height = 15}}
	}

	local AttackRangePool = {
		{Weight = 50, Value = {Type = "ShortRange", Range = 12}},
		{Weight = 35, Value = {Type = "MidRange", Range = 30}},
		{Weight = 15, Value = {Type = "LongRange", Range = 60}}
	}

	local AttackSpeedPool = {
		{Weight = 50, Value = {Type = "NormalSpeed", Cooldown = 1.5}},
		{Weight = 30, Value = {Type = "SlowSpeed", Cooldown = 2.5}},
		{Weight = 20, Value = {Type = "RapidSpeed", Cooldown = 0.4}}
	}


	for i = 1, spawnCount do
		if not gameIsRunning then break end 

		local hpComp = RollComponent(HealthPool)
		local moveComp = RollComponent(MovementPool)
		local rangeComp = RollComponent(AttackRangePool)
		local speedComp = RollComponent(AttackSpeedPool)

		local enemyConfig = {
			Name = hpComp.Type .. "_" .. moveComp.Type .. "_" .. rangeComp.Type,
			Color = hpComp.Color,
			Size = hpComp.Size,
			MaxHealth = hpComp.HP + (currentWave * 12),
			Speed = moveComp.Speed,
			AttackRange = rangeComp.Range,
			AttackCooldown = speedComp.Cooldown
		}

		local angle = math.rad(math.random(0, 360))
		local spawnPos = Vector3.new(math.cos(angle) * 100, moveComp.Height, math.sin(angle) * 100)

		local enemy = EnemyFactory.CreateModularBase(enemyConfig)
		enemy.Parent = folder
		enemy:SetPrimaryPartCFrame(CFrame.new(spawnPos))

		EnemyController.Move(enemy, enemyConfig.Speed)
		task.wait(0.7)
	end

	if currentWave % 5 == 0 and gameIsRunning then
		print(" WARNING: BOSS WAVE DETECTED! A MEGA BOSS HAS SPAWNED! ")
		task.wait(2) 

		local bossConfig = {
			Name = "OMEGA_BOSS_W" .. currentWave,
			Color = Color3.fromRGB(30, 30, 30), 
			Size = Vector3.new(12, 12, 12),      
			MaxHealth = 1500 + (currentWave * 300), 
			Speed = 6,                          
			AttackRange = 25,                   
			AttackCooldown = 2.0                
		}

		local bossAngle = math.rad(math.random(0, 360))
		local bossSpawnPos = Vector3.new(math.cos(bossAngle) * 110, 6, math.sin(bossAngle) * 110)

		local bossEnemy = EnemyFactory.CreateModularBase(bossConfig)
		bossEnemy.Parent = folder
		bossEnemy:SetPrimaryPartCFrame(CFrame.new(bossSpawnPos))

		EnemyController.Move(bossEnemy, bossConfig.Speed)
	end


	while #folder:GetChildren() > 0 and gameIsRunning do
		task.wait(1)
	end

	waveActive = false


	if gameIsRunning then
		print("Wave " .. currentWave .. " Completely Cleared!")
		TowerService.RewardWaveClear(currentWave) 
		ReadyEvent:FireAllClients()
	else

		for _, enemy in folder:GetChildren() do
			if enemy:IsA("Model") and enemy.PrimaryPart then
				local drive = enemy:FindFirstChild("PhysicsDrive", true) :: AlignPosition
				if drive then drive.Position = enemy.PrimaryPart.Position end
			end
		end
	end
end


local function InitializeGame()
	print("Initializing Game Matrix...")


	local PhysicsService = game:GetService("PhysicsService")
	if not PhysicsService:IsCollisionGroupRegistered("Enemies") then
		PhysicsService:RegisterCollisionGroup("Enemies")
	end
	PhysicsService:CollisionGroupSetCollidable("Enemies", "Enemies", true)
	PhysicsService:CollisionGroupSetCollidable("Enemies", "Default", true)

	TowerModel.Build() 
	TowerService.Initialize()


	task.spawn(function()
		while gameIsRunning do
			if not waveActive and gameIsRunning then
				repeat task.wait(0.5) until isReady == true or not gameIsRunning
				if not gameIsRunning then break end
				isReady = false 
				SpawnWave()
			end
			task.wait(1)
		end
	end)
end

InitializeGame()