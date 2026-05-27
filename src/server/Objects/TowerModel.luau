--!strict
local TowerModel = {}

function TowerModel.Build()
	local oldTower = workspace:FindFirstChild("MainTower")
	if oldTower then oldTower:Destroy() end

	local mainTower = Instance.new("Model")
	mainTower.Name = "MainTower"
	mainTower.Parent = workspace
	
	local core = Instance.new("Part")
	core.Name = "TowerCore"
	core.Size = Vector3.new(6, 6, 6) 
	core.Position = Vector3.new(0, 3, 0) 
	core.Anchored = true
	core.Material = Enum.Material.SmoothPlastic
	core.Color = Color3.fromRGB(140, 145, 150)
	core.Parent = mainTower
	mainTower.PrimaryPart = core

	local oldDetector = workspace:FindFirstChild("TowerDamageDetector")
	if oldDetector then oldDetector:Destroy() end
	
	local bgui = Instance.new("BillboardGui")
	bgui.Name = "TowerHealthVisuals"
	bgui.Size = UDim2.new(0, 60, 0, 9) 
	bgui.AlwaysOnTop = true
	bgui.MaxDistance = 150 
	bgui.ExtentsOffset = Vector3.new(0, 4.5, 0) 
	bgui.Adornee = core 
	bgui.Parent = core
	
	local barBg = Instance.new("Frame")
	barBg.Name = "Background"
	barBg.Size = UDim2.new(1, 0, 1, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(35, 35, 35) 
	barBg.BorderSizePixel = 1
	barBg.BorderColor3 = Color3.fromRGB(0, 0, 0) 
	barBg.Parent = bgui
	
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.new(1, 0, 1, 0) 
	bar.BackgroundColor3 = Color3.fromRGB(0, 255, 110) 
	bar.BorderSizePixel = 0
	bar.Parent = barBg
end

return TowerModel