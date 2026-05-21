--!strict
local TowersFolder = script.Parent:WaitForChild("Towers")
local NPCFolder = script.Parent:WaitForChild("NPC")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local oldReady = ReplicatedStorage:FindFirstChild("ReadyEvent")
if oldReady then oldReady:Destroy() end

local ReadyEvent = Instance.new("RemoteEvent")
ReadyEvent.Name = "ReadyEvent"
ReadyEvent.Parent = ReplicatedStorage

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
local gameIsRunning = true 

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
	if not gameIsRunning or waveActive then return end
	waveActive = true
	currentWave += 1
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
		{Weight = 20, Value = {Type = "Flying", Speed = 14, Height = 5}}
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

		local enemyType = hpComp and hpComp.Type or "Normal"
		local enemyHP = hpComp and hpComp.HP or 100
		local enemyColor = hpComp and hpComp.Color or Color3.fromRGB(200, 50, 50)
		local enemySize = hpComp and hpComp.Size or Vector3.new(4, 4, 4)
		
		local enemySpeed = moveComp and moveComp.Speed or 12
		local enemyRange = rangeComp and rangeComp.Range or 12
		local enemyCooldown = speedComp and speedComp.Cooldown or 1.5

		local damageStat = 15
		if enemyType == "Tanky" then
			damageStat = 40
		elseif enemyType == "Fragile" then
			damageStat = 8
		end

		local enemyConfig = {
			Name = enemyType .. "_" .. (moveComp and moveComp.Type or "Walking") .. "_" .. (rangeComp and rangeComp.Type or "ShortRange"),
			Color = enemyColor,
			Size = enemySize,
			MaxHealth = enemyHP + (currentWave * 12),
			Speed = enemySpeed,
			AttackRange = enemyRange,
			AttackCooldown = enemyCooldown,
			Damage = damageStat
		}

		local SPAWN_RADIUS = 150 
		local angle = math.rad(math.random(0, 360))
		local spawnPos = Vector3.new(math.cos(angle) * SPAWN_RADIUS, 2, math.sin(angle) * SPAWN_RADIUS)

		local enemy = EnemyFactory.CreateModularBase(enemyConfig)
		if enemy then
			enemy.Parent = folder
			enemy:SetPrimaryPartCFrame(CFrame.new(spawnPos))

			EnemyController.Move(
				enemy, 
				enemyConfig.Speed, 
				enemyConfig.AttackRange, 
				enemyConfig.Damage, 
				enemyConfig.AttackCooldown
			)
		end
		
		task.wait(0.5)
	end

	while #folder:GetChildren() > 0 and gameIsRunning do
		if TowerService.IsGameOver() then
			gameIsRunning = false
			break
		end
		task.wait(1)
	end

	waveActive = false
	TowerService.RewardWaveClear(currentWave) 
	ReadyEvent:FireAllClients()
end

ReadyEvent.OnServerEvent:Connect(function(player)
	if not waveActive then
		task.spawn(SpawnWave)
	end
end)

local function InitializeGame()
	local PhysicsService = game:GetService("PhysicsService")
	if not PhysicsService:IsCollisionGroupRegistered("Enemies") then
		PhysicsService:RegisterCollisionGroup("Enemies")
	end
	PhysicsService:CollisionGroupSetCollidable("Enemies", "Enemies", true)
	PhysicsService:CollisionGroupSetCollidable("Enemies", "Default", true)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		local replica = Instance.new("Part")
		replica.Name = player.Name .. "_NetworkAnchor"
		replica.Size = Vector3.new(1, 1, 1)
		replica.Position = Vector3.new(0, 2, 0)
		replica.Transparency = 1
		replica.Anchored = true
		replica.CanCollide = false
		replica.Parent = workspace
		player.ReplicationFocus = replica
	end)

	TowerModel.Build() 
	TowerService.Initialize()
end

InitializeGame()