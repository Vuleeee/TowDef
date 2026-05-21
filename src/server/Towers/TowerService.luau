--!strict
local TowerService = {}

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
	if mainTower then
		local visualBar = mainTower:FindFirstChild("Bar", true) :: Frame?
		if visualBar and visualBar:IsA("Frame") then
			local healthRatio = math.clamp(CurrentHealth / stats.MaxHealth, 0, 1)
			visualBar.Size = UDim2.new(healthRatio, 0, 1, 0)
		end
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
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local GameOverEvent = ReplicatedStorage:WaitForChild("GameOverEvent") :: RemoteEvent
		GameOverEvent:FireAllClients()
		
		local enemyFolder = workspace:FindFirstChild("Enemies")
		if enemyFolder then
			enemyFolder:ClearAllChildren()
		end
	end
end

local function CreateLaser(from: Vector3, to: Vector3, isRapid: boolean)
	local laser = Instance.new("Part")
	laser.Name = "TowerLaser"
	laser.Anchored = true
	laser.CanCollide = false
	laser.Material = Enum.Material.SmoothPlastic
	laser.Color = isRapid and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(255, 0, 0)

	local dist = (from - to).Magnitude
	laser.Size = Vector3.new(0.3, 0.3, dist)
	laser.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -dist/2)
	laser.Parent = workspace
	game:GetService("Debris"):AddItem(laser, 0.05)
end

local function FindTarget(range: number)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end
	local closest, dist = nil, range
	for _, enemy in ipairs(folder:GetChildren()) do
		if enemy.Name == "MainTower" then continue end
		local root = enemy:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = enemy:FindFirstChild("Humanoid") :: Humanoid?
		if root and hum and hum.Health > 0 then
			local d = (root.Position - Vector3.new(0, 0, 0)).Magnitude
			if d < dist then dist = d; closest = enemy end
		end
	end
	return closest
end

function TowerService.Initialize()
	local currentStats = TowerService.GetStats()
	CurrentHealth = currentStats.MaxHealth
	
	task.spawn(function()
		task.wait(1.5)
		UpdateVisualHealthHUD(currentStats)
	end)

	task.spawn(function()
		while true do
			task.wait(1.0)
			if not gameIsOver then
				local stats = TowerService.GetStats()
				if stats.HealthRegen > 0 and CurrentHealth < stats.MaxHealth then
					CurrentHealth = math.min(stats.MaxHealth, CurrentHealth + stats.HealthRegen)
					UpdateVisualHealthHUD(stats)
				end 
			else
				break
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
				local hum = target:FindFirstChild("Humanoid") :: Humanoid?
				local root = target:FindFirstChild("HumanoidRootPart") :: BasePart?

				if hum and root and hum.Health > 0 then
					local isCrit = math.random() < stats.CritChance
					local baseDamage = stats.Damage
					local finalDmg = isCrit and (baseDamage * stats.CritMultiplier) or baseDamage

					hum.Health = hum.Health - finalDmg
					CreateLaser(Vector3.new(0, 5, 0), root.Position, isRapidActive)

					if stats.LifeSteal > 0 then
						CurrentHealth = math.min(stats.MaxHealth, CurrentHealth + (finalDmg * stats.LifeSteal))
						UpdateVisualHealthHUD(stats)
					end

					if not isRapidActive and math.random() < stats.RapidChance then
						rapidFireEndTime = tick() + stats.RapidDuration
					end

					if hum.Health <= 0 then
						local enemyMaxHealth = hum.MaxHealth
						target:Destroy()
						TowerService.RewardKill(enemyMaxHealth) 
					end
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