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

local gameOverModule = controllersFolder:FindFirstChild("GameOverController") :: ModuleScript?
if gameOverModule then
	local success, controller = pcall(function()
		return require(gameOverModule)
	end)
	
	if success and controller then
		task.spawn(function()
			if controller.Start then
				controller:Start()
			elseif controller.Initialize then
				controller:Initialize()
			end
		end)
	else
		warn("[Client Boot Error]: broke require for GameOverController: " .. tostring(controller))
	end
else
	warn("[Client Boot Error]: File 'GameOverController' dont exist in Controllers folder!")
end

local npcInterfaceModule = controllersFolder:FindFirstChild("NpcInterfaceController") :: ModuleScript?
if npcInterfaceModule then
	local success, npcController = pcall(require, npcInterfaceModule)
	if success and npcController then
		task.spawn(function()
			if npcController.Start then
				npcController:Start()
			elseif npcController.Initialize then
				npcController:Initialize()
			end
		end)
	end
else
	warn("[Client Boot Error]: File 'NpcInterfaceController' dont exist in Controllers folder!")
end


local towerInterfaceModule = controllersFolder:FindFirstChild("TowerInterfaceController") 
	or controllersFolder:FindFirstChild("TowerInterfaceControler") :: ModuleScript?

if towerInterfaceModule then
	local success, towerController = pcall(require, towerInterfaceModule)
	if success and towerController then
		task.spawn(function()
			if towerController.Start then
				towerController:Start()
			elseif towerController.Initialize then
				towerController:Initialize()
			end
		end)
	end
else
	warn("⚠️ [Client Boot Warning]: 'TowerInterfaceController' nije pronađen u src/client/Controllers! Proveri ime fajla.")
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