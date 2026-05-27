--!strict
local TowerService = {}
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyFactory = require(script.Parent.EnemyFactory)
local LaserBeam = require(ServerScriptService.Server.Objects.LaserBeam)

local Credits = 100 
local CurrentHealth = 1000
local gameIsOver = false

local Upgrades = {
	Damage = 1,
	Range = 1,              
	FireRate = 1,
	CritChance = 0,
	CritMultiplier = 1,
	RapidFireChance = 0,
	RapidFireDuration = 0,
	MaxHealth = 1,
	HealthRegen = 0,
	PercentageDefense = 0,
	AbsoluteDefense = 0,
	ThornDamage = 0,
	LifeSteal = 0
}

local UPGRADE_BASE_COST = 50

function TowerService.GetStats()
	return {
		Damage = 20 + (Upgrades.Damage * 10),
		FireRate = 1 / (1 + (Upgrades.FireRate * 0.15)),
		CritChance = Upgrades.CritChance * 0.05,
		CritMultiplier = 2.0 + (Upgrades.CritMultiplier * 0.25),
		RapidChance = Upgrades.RapidFireChance * 0.02,
		RapidDuration = Upgrades.RapidFireDuration * 0.5,
		MaxHealth = 1000 + (Upgrades.MaxHealth * 250),
		HealthRegen = Upgrades.HealthRegen * 2,
		PercentDefense = math.min(0.75, Upgrades.PercentageDefense * 0.03),
		AbsoluteDefense = Upgrades.AbsoluteDefense * 1.5,
		ThornDamage = Upgrades.ThornDamage * 3,
		LifeSteal = Upgrades.LifeSteal * 0.02,
		Credits = Credits
	}
end

local function UpdateVisualHealthHUD(stats: any)
	local mainTower = workspace:FindFirstChild("MainTower")
	if not mainTower then return end 
	
	local visualBar = mainTower:FindFirstChild("Bar", true) :: Frame?
	
	if not visualBar then
		local corePart = mainTower:FindFirstChild("HumanoidRootPart") :: BasePart? or mainTower:FindFirstChildWhichIsA("BasePart")
		if corePart then
			local billboard = Instance.new("BillboardGui")
			billboard.Name = "TowerHealthGui"
			billboard.Size = UDim2.new(10, 0, 1.2, 0) -- Masivan bar jer je kula velika
			billboard.AlwaysOnTop = true
			billboard.StudsOffset = Vector3.new(0, corePart.Size.Y / 2 + 4, 0) -- Stavlja ga tačno na krov kule
			billboard.Parent = corePart
			
			local bgFrame = Instance.new("Frame")
			bgFrame.Name = "Background"
			bgFrame.Size = UDim2.new(1, 0, 1, 0)
			bgFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
			bgFrame.BorderSizePixel = 0
			bgFrame.Parent = billboard
			
			local barFrame = Instance.new("Frame")
			barFrame.Name = "Bar"
			barFrame.Size = UDim2.new(1, 0, 1, 0)
			barFrame.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
			barFrame.BorderSizePixel = 0
			barFrame.Parent = bgFrame
			
			visualBar = barFrame
		end
	end
	
	if visualBar and visualBar:IsA("Frame") then
		local healthRatio = math.clamp(CurrentHealth / stats.MaxHealth, 0, 1)
		visualBar.Size = UDim2.new(healthRatio, 0, 1, 0)
		visualBar.BackgroundColor3 = Color3.fromRGB(255 * (1 - healthRatio), 255 * healthRatio, 0)
	end
end

function TowerService.TakeDamage(amount: number, attackerNpc: Model?)
	if gameIsOver then return end
	local stats = TowerService.GetStats()

	local incomingDamage = amount
	incomingDamage = incomingDamage - stats.AbsoluteDefense
	incomingDamage = incomingDamage * (1 - stats.PercentDefense)
	incomingDamage = math.max(1, math.floor(incomingDamage)) 

	CurrentHealth = math.max(0, CurrentHealth - incomingDamage)

	UpdateVisualHealthHUD(stats)

	if CurrentHealth <= 0 then
		gameIsOver = true
		
		local GameOverEvent = ReplicatedStorage:WaitForChild("GameOverEvent", 5) :: RemoteEvent?
		if GameOverEvent then
			GameOverEvent:FireAllClients()
		else
			warn("[TowerService Warning]: GameOverEvent missing from ReplicatedStorage tree!")
		end

		local enemyFolder = workspace:FindFirstChild("Enemies")
		if enemyFolder then
			enemyFolder:ClearAllChildren()
		end
	end
end

local function FindTarget(range: number): (Instance?)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end
	
	local closest: Instance?, dist = nil, range
	for _, enemy in ipairs(folder:GetChildren()) do
		if enemy.Name == "MainTower" then continue end
		
		local targetPosition: Vector3? = nil
		local isAlive = false
		
		if enemy:IsA("BasePart") then
			local currentHp = enemy:GetAttribute("Health") :: number? or 0
			if currentHp > 0 then
				targetPosition = enemy.Position
				isAlive = true
			end
			
		elseif enemy:IsA("Model") then
			local root = enemy:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = enemy:FindFirstChild("Humanoid") :: Humanoid?
			if root and hum and hum.Health > 0 then
				targetPosition = root.Position
				isAlive = true
			end
		end
		
		if isAlive and targetPosition then
			local d = (targetPosition - Vector3.new(0, 0, 0)).Magnitude
			if d < dist then 
				dist = d
				closest = enemy
			end
		end
	end
	return closest
end

function TowerService.Initialize()
	assert(workspace:FindFirstChild("MainTower"), "[TowerService Critical Fault]: Workspace is missing the 'MainTower' object model.")

	local currentStats = TowerService.GetStats()
	CurrentHealth = currentStats.MaxHealth
	
	local laserHitEvent = ServerScriptService:FindFirstChild("LaserHitEvent") :: BindableEvent?
	if not laserHitEvent then
		laserHitEvent = Instance.new("BindableEvent")
		laserHitEvent.Name = "LaserHitEvent"
		laserHitEvent.Parent = ServerScriptService
	end

	laserHitEvent.Event:Connect(function(hitEnemy: Instance, rawDamage: number)
		if gameIsOver or not hitEnemy or not hitEnemy.Parent then return end
		
		local stats = TowerService.GetStats()
		
		local isCrit = math.random() < stats.CritChance
		local finalDmg = isCrit and (rawDamage * stats.CritMultiplier) or rawDamage
		
		local isDead = false
		local maxHpForReward = 100
		
		if hitEnemy:IsA("BasePart") then
			local enemyPart = hitEnemy :: BasePart


			local enemyObject = EnemyFactory.GetFromPart(enemyPart)
			
			if enemyObject then
				local isDead = enemyObject:TakeDamage(finalDmg)
				maxHpForReward = enemyObject.MaxHealth
				if isDead then
					isDead = true
				end
			else
				local currentHealth = enemyPart:GetAttribute("Health") :: number? or 100
				local newHealth = math.max(0, currentHealth - finalDmg)
				enemyPart:SetAttribute("Health", newHealth)
				maxHpForReward = enemyPart:GetAttribute("MaxHealth") :: number? or 100
				
				if newHealth <= 0 then
					isDead = true
					enemyPart.Parent = nil
				end
			end
			
		elseif hitEnemy:IsA("Model") or (hitEnemy.Parent and hitEnemy.Parent:IsA("Model")) then
			local model = if hitEnemy:IsA("Model") then hitEnemy else hitEnemy.Parent
			local targetModel = model :: Model
			
			local hum = targetModel:FindFirstChild("Humanoid") :: Humanoid?
			if hum then
				hum.Health = math.max(0, hum.Health - finalDmg)
				maxHpForReward = hum.MaxHealth
				if hum.Health <= 0 then
					isDead = true
					targetModel:Destroy()
				end
			end
		end
		
		if stats.LifeSteal > 0 then
			CurrentHealth = math.min(stats.MaxHealth, CurrentHealth + (finalDmg * stats.LifeSteal))
			UpdateVisualHealthHUD(stats)
		end
		
		if isDead then
			TowerService.RewardKill(maxHpForReward)
		end
	end)
	task.spawn(function()
		task.wait(1.5)
		UpdateVisualHealthHUD(currentStats)
	end)

	task.spawn(function()
		while not gameIsOver do
			task.wait(1.0)
			local stats = TowerService.GetStats()
			if stats.HealthRegen > 0 and CurrentHealth < stats.MaxHealth then
				CurrentHealth = math.min(stats.MaxHealth, CurrentHealth + stats.HealthRegen)
				UpdateVisualHealthHUD(stats)
			end 
		end 
	end) 

	task.spawn(function()
		local rapidFireEndTime = 0

		while not gameIsOver do
			local stats = TowerService.GetStats()
			local target = FindTarget(60 + (Upgrades.Range * 15))

			local isRapidActive = tick() < rapidFireEndTime
			local activeCooldown = isRapidActive and (stats.FireRate * 0.25) or stats.FireRate

			if target then
				local mainTower = workspace:FindFirstChild("MainTower")
				local spawnPosition = Vector3.new(0, 15, 0)
				
				if mainTower then
					local towerPart = mainTower:FindFirstChild("HumanoidRootPart") :: BasePart? or mainTower:FindFirstChildWhichIsA("BasePart")
					if towerPart then
						spawnPosition = towerPart.Position + Vector3.new(0, towerPart.Size.Y / 2, 0)
					end
				end

				LaserBeam.new(spawnPosition, target, stats.Damage)

				if not isRapidActive and math.random() < stats.RapidChance then
					rapidFireEndTime = tick() + stats.RapidDuration
				end
			end 
			task.wait(activeCooldown)
		end 
	end) 
end

function TowerService.AddCredits(amount: number)
	if gameIsOver then return end
	Credits += amount
end

function TowerService.RewardKill(maxHealth: number)
	local dynamicReward = 10 + math.floor(maxHealth * 0.05)
	TowerService.AddCredits(dynamicReward)
end

function TowerService.RewardWaveClear(waveNumber: number)
	local clearBonus = 50 + (waveNumber * 25) 
	TowerService.AddCredits(clearBonus)
end

function TowerService.Upgrade(statName: string)
	if gameIsOver then return end

	local cleanStatName = string.gsub(statName, "^Upgrade", "")
	
	if Upgrades[cleanStatName] ~= nil then
		local currentLevel = Upgrades[cleanStatName]
		local cost = UPGRADE_BASE_COST * currentLevel
		
		if Credits >= cost then
			Credits -= cost
			Upgrades[cleanStatName] += 1
			
			if cleanStatName == "MaxHealth" then
				local stats = TowerService.GetStats()
				UpdateVisualHealthHUD(stats)
			end
		end
	end
end

function TowerService.IsGameOver(): boolean
	return gameIsOver
end

return TowerService