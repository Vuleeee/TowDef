--!strict
local EnemyFactory = {}
EnemyFactory.__index = EnemyFactory

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trove = require(ReplicatedStorage.Packages.Trove)

local enemyPool: {BasePart} = {}
local activeObjects: { [BasePart]: any } = {}

local ENEMY_TYPES = {
	Basic = { Color = Color3.fromRGB(170, 0, 0), Size = Vector3.new(2.5, 2.5, 2.5), BaseHealth = 100, BaseSpeed = 12, Chance = 50 },
	Fast = { Color = Color3.fromRGB(255, 255, 0), Size = Vector3.new(2, 2, 2), BaseHealth = 60, BaseSpeed = 22, Chance = 25 },
	Tank = { Color = Color3.fromRGB(41, 128, 185), Size = Vector3.new(4, 4, 4), BaseHealth = 250, BaseSpeed = 7, Chance = 15 },
	Ranged = { Color = Color3.fromRGB(39, 174, 96), Size = Vector3.new(2.5, 2.5, 2.5), BaseHealth = 80, BaseSpeed = 11, Chance = 10 },
	Boss = { Color = Color3.fromRGB(142, 68, 173), Size = Vector3.new(6, 6, 6), BaseHealth = 600, BaseSpeed = 6, Chance = 0 }
}

local currentWave = 1

function EnemyFactory.SetWave(waveNumber: number)
	currentWave = waveNumber
end

local function GetScaledStats(enemyType: string)
	local config = ENEMY_TYPES[enemyType]
	local multiplier = math.floor((currentWave - 1) / 5)
	
	local scaleHP = 1 + (multiplier * 0.40)
	local scaleSpeed = 1 + (multiplier * 0.10)
	
	return {
		Health = math.floor(config.BaseHealth * scaleHP),
		Speed = math.floor(config.BaseSpeed * scaleSpeed),
		Color = config.Color,
		Size = config.Size
	}
end

local function GetRandomEnemyType(): string
	local isBossWave = (currentWave % 10 == 0)
	local poolChances = {}
	local totalWeight = 0
	
	for typeName, config in pairs(ENEMY_TYPES) do
		local activeChance = config.Chance
		
		if typeName == "Boss" then
			if isBossWave then
				activeChance = 15
			else
				activeChance = 0
			end
		elseif typeName == "Basic" and isBossWave then
			activeChance = 35
		end
		
		poolChances[typeName] = activeChance
		totalWeight += activeChance
	end
	
	local roll = math.random(1, totalWeight)
	local counter = 0
	
	for typeName, activeChance in pairs(poolChances) do
		counter += activeChance
		if roll <= counter then 
			return typeName 
		end
	end
	
	return "Basic"
end

function EnemyFactory.new(spawnPosition: Vector3)
	local self = setmetatable({}, EnemyFactory)
	
	self._trove = Trove.new()
	
	-- Pozivi više nisu 'nil' jer su funkcije definisane iznad!
	local enemyType = GetRandomEnemyType()
	local stats = GetScaledStats(enemyType)
	
	self.Type = enemyType
	self.MaxHealth = stats.Health
	self.Health = stats.Health
	self.Speed = stats.Speed
	
	local part: BasePart
	if #enemyPool > 0 then
		part = table.remove(enemyPool, #enemyPool) :: BasePart
		part.CFrame = CFrame.new(spawnPosition)
	else
		part = Instance.new("Part")
		part.Name = "Enemy"
		part.Material = Enum.Material.Neon
		part.CanCollide = true
		part.Anchored = true
	end
	
	part.Size = stats.Size
	part.Color = stats.Color
	part.Transparency = 0
	
	part:SetAttribute("Health", self.Health)
	part:SetAttribute("MaxHealth", self.MaxHealth)
	part:SetAttribute("Type", self.Type)
	part:SetAttribute("Speed", self.Speed)
	
	local folder = workspace:FindFirstChild("Enemies") or Instance.new("Folder", workspace)
	folder.Name = "Enemies"
	part.Parent = folder
	
	self.Instance = part

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NpcHealthGui"
	billboard.Size = UDim2.new(part.Size.X * 1.2, 0, 0.4, 0)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1.5, 0)
	billboard.Parent = part
	
	local bgFrame = Instance.new("Frame")
	bgFrame.Name = "Background"
	bgFrame.Size = UDim2.new(1, 0, 1, 0)
	bgFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	bgFrame.BorderSizePixel = 0
	bgFrame.Parent = billboard
	
	local barFrame = Instance.new("Frame")
	barFrame.Name = "Bar"
	barFrame.Size = UDim2.new(1, 0, 1, 0)
	barFrame.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	barFrame.BorderSizePixel = 0
	barFrame.Parent = bgFrame
	
	self.VisualBar = barFrame
	
	task.spawn(function()
		self:StartMoving()
	end)
	
	activeObjects[part] = self
	return self
end

function EnemyFactory:StartMoving()
	while self.Instance and self.Instance.Parent and self.Health > 0 do
		local targetPos = Vector3.new(0, self.Instance.Position.Y, 0)
		local distance = (targetPos - self.Instance.Position).Magnitude
		
		if distance < 6 then
			local baseDamage = 10
			if self.Type == "Tank" then baseDamage = 25
			elseif self.Type == "Boss" then baseDamage = 100 end
			
			local TowerService = require(game:GetService("ServerScriptService").Server.Services.TowerService)
			TowerService.TakeDamage(baseDamage)
			self:Destroy()
			break
		end
		
		local direction = (targetPos - self.Instance.Position).Unit
		self.Instance.CFrame = self.Instance.CFrame + (direction * (self.Speed * task.wait()))
	end
end

function EnemyFactory:TakeDamage(amount: number): boolean
	self.Health = math.max(0, self.Health - amount)
	
	if self.Instance then
		self.Instance:SetAttribute("Health", self.Health)
		
		if self.VisualBar then
			local ratio = math.clamp(self.Health / self.MaxHealth, 0, 1)
			self.VisualBar.Size = UDim2.new(ratio, 0, 1, 0)
			self.VisualBar.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 0)
		end
	end
	
	
	if self.Health <= 0 then
		self:Destroy()
		return true
	end
	return false
end

function EnemyFactory:Destroy()
	if not self.Instance then return end
	
	local part = self.Instance
	activeObjects[part] = nil
	self.Instance = nil
	
	local oldGui = part:FindFirstChild("NpcHealthGui")
	if oldGui then oldGui:Destroy() end
	
	part.Parent = nil
	table.insert(enemyPool, part)
	
	self._trove:Clean()
end

function EnemyFactory.GetFromPart(part: BasePart): any
	return activeObjects[part]
end

function EnemyFactory.GetActiveCount(): number
	local count = 0
	for _ in pairs(activeObjects) do count += 1 end
	return count
end

return EnemyFactory