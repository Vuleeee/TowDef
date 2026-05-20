--!strict
local TowerModel = {}

function TowerModel.Build()
	if workspace:FindFirstChild("MainTower") then
		workspace.MainTower:Destroy()
	end

	local towerModel = Instance.new("Model")
	towerModel.Name = "MainTower"
	towerModel.Parent = workspace


	local base = Instance.new("Part")
	base.Name = "BasePart"
	base.Size = Vector3.new(12, 4, 12) 
	base.CFrame = CFrame.new(0, 2, 0) 
	base.Material = Enum.Material.SmoothPlastic
	base.Color = Color3.fromRGB(60, 60, 60)
	base.Anchored = true
	base.Parent = towerModel
	towerModel.PrimaryPart = base


	local top = Instance.new("Part")
	top.Name = "TurretTop"
	top.Shape = Enum.PartType.Cylinder
	top.Size = Vector3.new(4, 6, 6)
	top.CFrame = CFrame.new(0, 7, 0) * CFrame.Angles(0, 0, math.rad(90))
	top.Material = Enum.Material.SmoothPlastic
	top.Color = Color3.fromRGB(163, 162, 165)
	top.Anchored = true
	top.Parent = towerModel


	local barrel = Instance.new("Part")
	barrel.Name = "Barrel"
	barrel.Size = Vector3.new(1, 1, 6)
	barrel.CFrame = CFrame.new(0, 7, -4) 
	barrel.Material = Enum.Material.SmoothPlastic
	barrel.Color = Color3.fromRGB(30, 30, 30)
	barrel.Anchored = true
	barrel.Parent = towerModel


	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TowerUI"
	billboard.Size = UDim2.new(8, 0, 2, 0)
	billboard.AlwaysOnTop = true
	billboard.Adornee = top
	billboard.ExtentsOffset = Vector3.new(0, 6, 0)
	billboard.Parent = top

	local healthText = Instance.new("TextLabel")
	healthText.Name = "HealthLabel"
	healthText.Size = UDim2.new(1, 0, 1, 0)
	healthText.BackgroundTransparency = 1
	healthText.TextColor3 = Color3.fromRGB(255, 50, 50)
	healthText.TextStrokeTransparency = 0
	healthText.TextScaled = true
	healthText.Text = "1000 / 1000" 
	healthText.Parent = billboard

	return towerModel
end

return TowerModel