--!strict
local EnemyFactory = {}

function EnemyFactory.AddHealthBar(npc: Model)
	local root = npc:WaitForChild("HumanoidRootPart") :: BasePart
	local humanoid = npc:WaitForChild("Humanoid") :: Humanoid

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthGui"
	billboard.Size = UDim2.new(4, 0, 1, 0)
	billboard.AlwaysOnTop = true
	billboard.ExtentsOffset = Vector3.new(0, 3, 0)
	billboard.Parent = root

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0.2, 0)
	frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	frame.BorderSizePixel = 0
	frame.Parent = billboard

	local healthFill = Instance.new("Frame")
	healthFill.Name = "Fill"
	healthFill.Size = UDim2.new(1, 0, 1, 0) 
	healthFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	healthFill.BorderSizePixel = 0
	healthFill.Parent = frame

	humanoid.HealthChanged:Connect(function(currentHealth: number)
		local healthPercent = math.clamp(currentHealth / humanoid.MaxHealth, 0, 1)
		healthFill.Size = UDim2.new(healthPercent, 0, 1, 0)
		healthFill.BackgroundColor3 = Color3.fromHSV(healthPercent * 0.3, 1, 1)
	end)
end

function EnemyFactory.CreateModularBase(config: {
	Name: string,
	Color: Color3,
	Size: Vector3,
	MaxHealth: number,
	Speed: number,
	AttackRange: number,
	AttackCooldown: number
	}): Model
	local npc = Instance.new("Model")
	npc.Name = config.Name

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = config.Size
	root.Color = config.Color
	root.Material = Enum.Material.SmoothPlastic

	root.Anchored = false 
	root.CanCollide = true
	root.CanTouch = true
	root.CanQuery = true
	root.CollisionGroup = "Enemies"
	root.Parent = npc

	local humanoid = Instance.new("Humanoid")
	humanoid.RequiresNeck = false 
	humanoid.MaxHealth = config.MaxHealth
	humanoid.Health = config.MaxHealth
	humanoid.Parent = npc

	npc.PrimaryPart = root

	local attachment = Instance.new("Attachment")
	attachment.Name = "MovementAttachment"
	attachment.Parent = root

	local alignPos = Instance.new("AlignPosition")
	alignPos.Name = "PhysicsDrive"
	alignPos.Mode = Enum.PositionAlignmentMode.OneAttachment
	alignPos.Attachment0 = attachment

	alignPos.MaxVelocity = config.Speed 
	alignPos.MaxForce = 200000 
	alignPos.Responsiveness = 10

	alignPos.Position = root.Position 
	alignPos.Parent = root

	local alignOri = Instance.new("AlignOrientation")
	alignOri.Name = "PhysicsTurn"
	alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
	alignOri.Attachment0 = attachment
	alignOri.MaxTorque = 400000
	alignOri.Responsiveness = 15
	alignOri.CFrame = root.CFrame
	alignOri.Parent = root

	npc:SetAttribute("Speed", config.Speed)
	npc:SetAttribute("AttackRange", config.AttackRange)
	npc:SetAttribute("AttackCooldown", config.AttackCooldown)

	EnemyFactory.AddHealthBar(npc)

	return npc
end

return EnemyFactory