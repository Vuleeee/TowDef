--!strict
local TowerService = {}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local laserModule = ReplicatedStorage:FindFirstChild("LaserBeam", true) :: ModuleScript?

if not laserModule then

	task.wait(3.0)
	laserModule = ReplicatedStorage:FindFirstChild("LaserBeam", true) :: ModuleScript?
end

if not laserModule then
	error("❌ [Kritična Greška]: Modul 'LaserBeam' uopšte ne postoji u ReplicatedStorage! Proveri gde ti stoji fajl u VS Code-u.")
end

local LaserBeam = require(laserModule)

local currentHealth = 1000
local maxHealth = 1000
local credits = 200 
local gameIsOver = false

local Upgrades = {

	Damage = 0,
	FireRate = 0,
	Range = 0,
	CritChance = 0,
	CritMultiplier = 0,
	RapidFireChance = 0,
	RapidFireDuration = 0,
	

	MaxHealth = 0,
	HealthRegen = 0,
	PercentageDefense = 0,
	AbsoluteDefense = 0,
	ThornDamage = 0,
	LifeSteal = 0
}


local laserHitEvent: BindableEvent
local gameOverEvent: RemoteEvent


function TowerService.GetStats()
	return {
		-- Napad
		Damage = 20 + (Upgrades.Damage * 8),
		FireRate = math.max(0.15, 1.0 - (Upgrades.FireRate * 0.05)),
		Range = 50 + (Upgrades.Range * 5),
		CritChance = 5 + (Upgrades.CritChance * 2), 
		CritMultiplier = 1.5 + (Upgrades.CritMultiplier * 0.1), 
		RapidFireChance = 0 + (Upgrades.RapidFireChance * 1.5),
		RapidFireDuration = 3 + (Upgrades.RapidFireDuration * 0.5),
		
	
		MaxHealth = 1000 + (Upgrades.MaxHealth * 150),
		HealthRegen = 0 + (Upgrades.HealthRegen * 2),
		PercentageDefense = math.min(80, 0 + (Upgrades.PercentageDefense * 1.5)), 
		AbsoluteDefense = 0 + (Upgrades.AbsoluteDefense * 1),
		ThornDamage = 0 + (Upgrades.ThornDamage * 5),
		LifeSteal = 0 + (Upgrades.LifeSteal * 1.0),
		

		Credits = credits,
		GameIsOver = gameIsOver
	}
end

function TowerService.Upgrade(statName: string)
	if gameIsOver then return end
	if Upgrades[statName] == nil then
		warn(" [TowerService]: Stat pod nazivom '" .. tostring(statName) .. "' ne postoji u bazi!")
		return
	end
	
	local currentLevel = Upgrades[statName]
	local cost = 50 * (currentLevel + 1)
	
	if credits >= cost then
		credits -= cost
		Upgrades[statName] += 1
		
		if statName == "MaxHealth" then
			local stats = TowerService.GetStats()
			local oldMax = maxHealth
			maxHealth = stats.MaxHealth
			currentHealth += (maxHealth - oldMax)
		end
		
		TowerService.SyncAttributesWithClient()
	else
	end
end


function TowerService.SyncAttributesWithClient()
	local towerModel = workspace:FindFirstChild("MainTower")
	if towerModel then
		towerModel:SetAttribute("Health", currentHealth)
		towerModel:SetAttribute("MaxHealth", maxHealth)
	end
end

function TowerService.RewardKill(npcMaxHealth: number)
	if gameIsOver then return end
	local reward = 10 + math.floor(npcMaxHealth * 0.05)
	credits += reward
	TowerService.SyncAttributesWithClient()
end

function TowerService.RewardWaveClear(waveNumber: number)
	if gameIsOver then return end
	local bonus = 50 + (waveNumber * 25)
	credits += bonus
	TowerService.SyncAttributesWithClient()
end

function TowerService.TakeDamage(amount: number)
	if gameIsOver then return end
	
	local stats = TowerService.GetStats()
	
	local damageAfterAbs = math.max(0, amount - stats.AbsoluteDefense)
	
	local reductionMultiplier = 1 - (stats.PercentageDefense / 100)
	local finalDamage = math.floor(damageAfterAbs * reductionMultiplier)
	
	if amount > 0 and finalDamage <= 0 then
		finalDamage = 1
	end
	
	currentHealth = math.max(0, currentHealth - finalDamage)

	
	TowerService.SyncAttributesWithClient()
	
	if currentHealth <= 0 then
		gameIsOver = true
		print("💀 [TowerService]: KULA JE UNIŠTENA! KRAJ IGRE.")
		
		if gameOverEvent then
			gameOverEvent:FireAllClients()
		end
		
		local folder = workspace:FindFirstChild("Enemies")
		if folder then folder:ClearAllChildren() end
	end
end

local function FindTarget(towerPos: Vector3, range: number): Instance?
	local enemiesFolder = workspace:FindFirstChild("Enemies")
	if not enemiesFolder then return nil end
	
	local closestEnemy: Instance? = nil
	local shortestDistance = range
	
	for _, child in ipairs(enemiesFolder:GetChildren()) do
		if child:IsA("BasePart") then
			local hp = (child:GetAttribute("Health") :: number) or 0
			if hp > 0 then
				local distance = (towerPos - child.Position).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestEnemy = child
				end
			end
		end
	end
	
	return closestEnemy
end

function TowerService.Initialize()
	
	gameIsOver = false
	local stats = TowerService.GetStats()
	maxHealth = stats.MaxHealth
	currentHealth = maxHealth
	
	laserHitEvent = ServerScriptService:FindFirstChild("LaserHitEvent") or Instance.new("BindableEvent", ServerScriptService)
	laserHitEvent.Name = "LaserHitEvent"
	
	gameOverEvent = ReplicatedStorage:FindFirstChild("GameOverEvent") or Instance.new("RemoteEvent", ReplicatedStorage)
	gameOverEvent.Name = "GameOverEvent"
	
	TowerService.SyncAttributesWithClient()
	
	laserHitEvent.Event:Connect(function(target: Instance, damageAmount: number)
		if gameIsOver or not target or not target.Parent then return end
		
		local EnemyFactory = require(ServerScriptService.Server.Services.EnemyFactory)
		local enemyObject = EnemyFactory.GetFromPart(target)
		
		if enemyObject then
			local currentStats = TowerService.GetStats()
			local finalDamage = damageAmount
			local isCrit = false
			
			if math.random(1, 100) <= currentStats.CritChance then
				isCrit = true
				finalDamage = math.floor(finalDamage * currentStats.CritMultiplier)
			end
			
			
			local npcMaxHp = enemyObject.MaxHealth
			local isKilled = enemyObject:TakeDamage(finalDamage)
			
			if currentStats.LifeSteal > 0 then
				local hpRegen = math.floor(finalDamage * (currentStats.LifeSteal / 100))
				if hpRegen > 0 then
					currentHealth = math.min(maxHealth, currentHealth + hpRegen)
					TowerService.SyncAttributesWithClient()
				end
			end
			
			if isKilled then
				TowerService.RewardKill(npcMaxHp)
			end
		end
	end)
	
	task.spawn(function()
		while not gameIsOver do
			task.wait(1.0)
			local currentStats = TowerService.GetStats()
			if currentStats.HealthRegen > 0 and currentHealth < maxHealth then
				currentHealth = math.min(maxHealth, currentHealth + currentStats.HealthRegen)
				TowerService.SyncAttributesWithClient()
			end
		end
	end)
	
	task.spawn(function()
		local towerModel = workspace:WaitForChild("MainTower", 10)
		local firePoint = towerModel and towerModel:FindFirstChild("PrimaryPart") or nil
		
		while not gameIsOver do
			local currentStats = TowerService.GetStats()
			local spawnPos = firePoint and firePoint.Position or Vector3.new(0, 10, 0)
			
			local target = FindTarget(spawnPos, currentStats.Range)
			if target then
				LaserBeam.new(spawnPos, target, currentStats.Damage, currentStats.Range)
			end
			
			task.wait(currentStats.FireRate)
		end
	end)
end

function TowerService.IsGameOver(): boolean
	return gameIsOver
end

return TowerService