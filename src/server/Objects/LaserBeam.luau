--!strict
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")

local LaserBeam = {}
LaserBeam.__index = LaserBeam

function LaserBeam.new(startPosition: Vector3, targetEnemy: Instance, damageAmount: number)
	local self = setmetatable({}, LaserBeam)
	
	self.Damage = damageAmount or 25
	self.Target = targetEnemy
	self.StartPosition = startPosition
	self.LaserHitEvent = ServerScriptService:WaitForChild("LaserHitEvent") :: BindableEvent
	
	local laserPart = Instance.new("Part")
	laserPart.Name = "LaserBeam"
	laserPart.Material = Enum.Material.Neon
	laserPart.Color = Color3.fromRGB(0, 255, 255)
	laserPart.CanCollide = false
	laserPart.Anchored = true
	laserPart.Transparency = 0 -- Potpuno vidljiv zrak
	laserPart.Parent = workspace
	
	self.Instance = laserPart
	
	self:UpdateBeam()
	
	task.spawn(function()
		self:Fire()
	end)
	
	return self
end

function LaserBeam:UpdateBeam()
	if not self.Instance or not self.Target or not self.Target.Parent then return end
	
	local targetPos = self.StartPosition
	if self.Target:IsA("BasePart") then
		targetPos = self.Target.Position
	elseif self.Target:IsA("Model") then
		local root = self.Target:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then targetPos = root.Position end
	end
	
	local distance = (self.StartPosition - targetPos).Magnitude
	self.Instance.Size = Vector3.new(0.4, 0.4, distance)
	
	self.Instance.CFrame = CFrame.lookAt(self.StartPosition, targetPos) * CFrame.new(0, 0, -distance / 2)
end

function LaserBeam:Fire()
	if not self.Instance or not self.Target or not self.Target.Parent then 
		self:Destroy()
		return 
	end

	local startTime = tick()
	local duration = 0.12 -- Koliko dugo zrak svetli na ekranu
	
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local tween = TweenService:Create(self.Instance, tweenInfo, {
		Transparency = 1,
		Size = Vector3.new(0.05, 0.05, self.Instance.Size.Z) -- Sužava se, ali ne gubi dužinu!
	})
	tween:Play()

	while tick() - startTime < duration and self.Instance and self.Target and self.Target.Parent do
		self:UpdateBeam()
		task.wait() -- Čekamo sledeći frejm
	end
	
	if self.Target and self.Target.Parent and self.LaserHitEvent then
		self.LaserHitEvent:Fire(self.Target, self.Damage)
	end
	
	self:Destroy()
end

function LaserBeam:Destroy()
	if self.Instance then
		self.Instance:Destroy()
		self.Instance = nil
	end
end

return LaserBeam