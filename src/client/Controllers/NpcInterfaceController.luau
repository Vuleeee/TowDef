--!strict
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NpcInterfaceController = {}

local function CreateHealthBarForNpc(part: BasePart)
	local oldGui = part:FindFirstChild("NpcHealthGui")
	if oldGui then oldGui:Destroy() end

	local maxHealth = (part:GetAttribute("MaxHealth") :: number) or 100

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NpcHealthGui"
	billboard.Size = UDim2.new(part.Size.X * 1.2, 0, 0.4, 0)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1.5, 0)
	billboard.Parent = part
	
	local bgFrame = Instance.new("Frame")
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

	local connection
	connection = part:GetAttributeChangedSignal("Health"):Connect(function()
		if not part or not part.Parent then
			if connection then connection:Disconnect() end
			return
		end
		
		-- Ispravljen Luau Type Assertion
		local currentHealth = (part:GetAttribute("Health") :: number) or 0
		local ratio = math.clamp(currentHealth / maxHealth, 0, 1)
		
		barFrame.Size = UDim2.new(ratio, 0, 1, 0)
		barFrame.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 0)
	end)
end

function NpcInterfaceController.Start()
	local enemiesFolder = Workspace:WaitForChild("Enemies", 10)
	if not enemiesFolder then return end

	enemiesFolder.ChildAdded:Connect(function(child)
		if child:IsA("BasePart") then
			task.defer(CreateHealthBarForNpc, child)
		end
	end)
end

return NpcInterfaceController