--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")


local controllersFolder = script:FindFirstChild("Controllers") or script.Parent:FindFirstChild("Controllers")
local uiFolder = script:FindFirstChild("UI") or script.Parent:FindFirstChild("UI")

if not controllersFolder or not uiFolder then
	controllersFolder = script:WaitForChild("Controllers", 3) :: Folder? or script.Parent:WaitForChild("Controllers", 3) :: Folder?
	uiFolder = script:WaitForChild("UI", 3) :: Folder? or script.Parent:WaitForChild("UI", 3) :: Folder?
end

assert(controllersFolder and uiFolder, "[Bootstrap Fault]: Folders missing from replication tree!")

local cameraModule = controllersFolder:FindFirstChild("CameraSetupController") :: ModuleScript?
if cameraModule then
	local success, cameraController = pcall(require, cameraModule)
	if success and cameraController then
		task.spawn(function()
			if cameraController.Start then
				cameraController:Start()
			elseif cameraController.Initialize then
				cameraController:Initialize()
			end
		end)
	end
end

local gameOverModule = controllersFolder:FindFirstChild("GameOverHandler") :: ModuleScript?
if gameOverModule then
	local success, handler = pcall(function()
		return require(gameOverModule)
	end)
	
	if success and handler then
		task.spawn(function()
			if handler.Start then
				handler:Start()
			elseif handler.Initialize then
				handler:Initialize()
			end
		end)
	else
		warn("[Client Boot Error]: broke require for GameOverHandler: " .. tostring(handler))
	end
else
	warn("[Client Boot Error]: File 'GameOverHandler' dont exist in Controllers folder!")
end

local function BootReactUI()
	local packages = ReplicatedStorage:WaitForChild("Packages", 5)
	assert(packages, " [UI Error]: Folder 'Packages' missing in ReplicatedStorage!")

	local reactModule = packages:FindFirstChild("React") or packages:FindFirstChild("jsdotlua_react")
	local reactRobloxModule = packages:FindFirstChild("ReactRoblox") or packages:FindFirstChild("jsdotlua_react-roblox")

	assert(reactModule and reactRobloxModule, " [UI Error]: React packages missing ")

	local React = require(reactModule) :: any
	local ReactRoblox = require(reactRobloxModule) :: any

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	
	local mainHUD = Instance.new("ScreenGui")
	mainHUD.Name = "MainHUD"
	mainHUD.ResetOnSpawn = false
	mainHUD.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	mainHUD.Parent = playerGui

	local readyButtonModule = uiFolder:FindFirstChild("ReadyButton") :: ModuleScript?
	if readyButtonModule then
		local ReadyButton = require(readyButtonModule)
		
		local root = ReactRoblox.createRoot(mainHUD)
		
		root:render(React.createElement(ReadyButton))
	else
		warn(" [UI Error]: ReadyButton modul not found in UI folder!")
	end
end

task.spawn(BootReactUI)