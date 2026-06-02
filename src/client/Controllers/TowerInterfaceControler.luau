--!strict
local Workspace = game:GetService("Workspace")
local TowerInterfaceController = {}

local function CreateHealthBarForTower(towerModel: Instance)
	-- Kreiramo BillboardGui iznad glavnog modela kule na klijentu
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TowerHealthGui"
	billboard.Size = UDim2.new(0, 200, 0, 25)
	billboard.AlwaysOnTop = true
	
	billboard.StudsOffset = Vector3.new(0, 15, 0) 
	
	local targetPart = (towerModel:IsA("Model") and towerModel.PrimaryPart) or towerModel:FindFirstChildWhichIsA("BasePart")
	billboard.Parent = targetPart or towerModel
	
	local bgFrame = Instance.new("Frame")
	bgFrame.Size = UDim2.new(1, 0, 1, 0)
	bgFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	bgFrame.BorderSizePixel = 2
	bgFrame.Parent = billboard
	
	local barFrame = Instance.new("Frame")
	barFrame.Size = UDim2.new(1, 0, 1, 0)
	barFrame.BackgroundColor3 = Color3.fromRGB(39, 174, 96) -- Bazična zelena
	barFrame.BorderSizePixel = 0
	barFrame.Parent = bgFrame
	
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 12
	textLabel.Parent = bgFrame


	local function updateTowerUI()
		local currentHealth = (towerModel:GetAttribute("Health") :: number) or 1000
		local maxHealth = (towerModel:GetAttribute("MaxHealth") :: number) or 1000
		local ratio = math.clamp(currentHealth / maxHealth, 0, 1)
		
		barFrame.Size = UDim2.new(ratio, 0, 1, 0)
		textLabel.Text = string.format("TOWER HP: %d / %d", currentHealth, maxHealth)
		
		barFrame.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 0)
	end

	updateTowerUI()
	towerModel:GetAttributeChangedSignal("Health"):Connect(updateTowerUI)
	towerModel:GetAttributeChangedSignal("MaxHealth"):Connect(updateTowerUI)
end

function TowerInterfaceController.Start()
	local towerModel = Workspace:WaitForChild("MainTower", 15)
	if towerModel then
		task.defer(CreateHealthBarForTower, towerModel)
	else
		warn("⚠️ [TowerInterfaceController]: Model kule 'MainTower' nije pronađen u Workspace-u!")
	end
end

return TowerInterfaceController