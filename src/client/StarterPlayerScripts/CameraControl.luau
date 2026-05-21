--!strict
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local CameraControl = {}

local targetModel: Model? = nil
local centerPosition = Vector3.new(0, 0, 0)

local yawAngle = 0      
local pitchAngle = 45    -- Constant 45-degree overhead look angle
local zoomDistance = 75  -- Straight line zoom distance

local MIN_ZOOM = 25
local MAX_ZOOM = 160

local ROTATION_SPEED = 0.4 -- Adjust this to make right-click rotation faster or slower
local KEYBOARD_ROTATION_SPEED = 1.5
local ZOOM_SPEED = 6

local isDragging = false

local renderConnection: RBXScriptConnection? = nil
local inputConnections = {} :: {RBXScriptConnection}

local function UpdateCameraPosition()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	
	if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
		currentCamera.CameraType = Enum.CameraType.Scriptable
	end
	
	if isDragging then
		local mouseDelta = UserInputService:GetMouseDelta()
		if mouseDelta.X ~= 0 then
			yawAngle = (yawAngle - (mouseDelta.X * ROTATION_SPEED)) % 360
		end
	end
	
	local lookDirection = CFrame.Angles(0, math.rad(yawAngle), 0) 
		* CFrame.Angles(math.rad(-pitchAngle), 0, 0)
	
	local straightOffset = lookDirection.LookVector * -zoomDistance
	local finalCameraPosition = centerPosition + straightOffset
	
	if finalCameraPosition.Y < 15 then
		finalCameraPosition = Vector3.new(finalCameraPosition.X, 15, finalCameraPosition.Z)
	end
		
	currentCamera.CFrame = CFrame.lookAt(finalCameraPosition, centerPosition)
end

function CameraControl.LockOnTower(towerModel: Model)
	targetModel = towerModel
	centerPosition = Vector3.new(0, 2, 0)
	
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		currentCamera.CameraType = Enum.CameraType.Scriptable
	end
	
	CameraControl.Unlock()
	
	local zoomHook = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			zoomDistance = math.clamp(zoomDistance - (input.Position.Z * ZOOM_SPEED), MIN_ZOOM, MAX_ZOOM)
		end
	end)
	table.insert(inputConnections, zoomHook)
	
	local mouseButtonDownHook = UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			isDragging = true
			-- Lock mouse so it safely reads delta movement updates
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		end
	end)
	table.insert(inputConnections, mouseButtonDownHook)
	
	local mouseButtonUpHook = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			isDragging = false
			-- Free the mouse cursor when right click is released
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end)
	table.insert(inputConnections, mouseButtonUpHook)
	
	local keyboardHook = RunService.RenderStepped:Connect(function()
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			yawAngle = (yawAngle + KEYBOARD_ROTATION_SPEED) % 360
		elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
			yawAngle = (yawAngle - KEYBOARD_ROTATION_SPEED) % 360
		end
		
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then
			zoomDistance = math.clamp(zoomDistance - 1.5, MIN_ZOOM, MAX_ZOOM)
		elseif UserInputService:IsKeyDown(Enum.KeyCode.E) then
			zoomDistance = math.clamp(zoomDistance + 1.5, MIN_ZOOM, MAX_ZOOM)
		end
	end)
	table.insert(inputConnections, keyboardHook)
	
	renderConnection = RunService.RenderStepped:Connect(UpdateCameraPosition)
	print(" Delta-Speed Mouse Rotation Engine fully online!")
end

function CameraControl.Unlock()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	for _, connection in inputConnections do
		connection:Disconnect()
	end
	table.clear(inputConnections)
	
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		currentCamera.CameraType = Enum.CameraType.Custom
	end
	targetModel = nil
	isDragging = false
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

return CameraControl