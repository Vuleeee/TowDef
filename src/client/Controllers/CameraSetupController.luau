--!strict
local CameraSetupController = {}
local RunService = game:GetService("RunService")

local CAMERA_HEIGHT = 140 -- Visina iznad mape
local MAP_CENTER = Vector3.new(0, 0, 0)

function CameraSetupController.Start()
	local camera = workspace.CurrentCamera

	RunService.RenderStepped:Connect(function()
		if not camera then camera = workspace.CurrentCamera end
		
		if camera then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfView = 70
			
			camera.CFrame = CFrame.new(MAP_CENTER.X, CAMERA_HEIGHT, MAP_CENTER.Z) * CFrame.Angles(math.rad(-90), 0, 0)
		end
	end)
end

function CameraSetupController.Initialize()
	CameraSetupController.Start()
end

return CameraSetupController