--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer


task.wait(1.5)


local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if not PlayerGui then
	warn(" UpgradeMenu: PlayerGui timed out!")
	return
end

local mainHUD = PlayerGui:WaitForChild("MainHUD", 10)
if not mainHUD then
	warn(" UpgradeMenu: MainHUD timed out! Check your StarterGui setup.")
	return
end


local controlPanel = mainHUD:WaitForChild("ControlPanel", 5)
if not controlPanel then
	warn(" UpgradeMenu: ControlPanel missing inside MainHUD!")
	return
end

local upgradeFrame = controlPanel:WaitForChild("Upgrade", 5)
if not upgradeFrame then
	warn(" UpgradeMenu: Could not find 'Upgrade' frame inside ControlPanel!")
	return
end


local UpgradeEvent = ReplicatedStorage:WaitForChild("UpgradeEvent", 5) :: RemoteEvent
if not UpgradeEvent then
	warn(" UpgradeMenu: UpgradeEvent missing from ReplicatedStorage!")
	return
end


local function SetupButton(buttonName: string, statName: string)
	local btn = upgradeFrame:FindFirstChild(buttonName)
	if btn and btn:IsA("TextButton") then
		btn.MouseButton1Click:Connect(function()
			UpgradeEvent:FireServer(statName)
			print(" Upgrade request sent for stat: " .. statName)
		end)
	else
		warn(" UpgradeMenu: Button not found or is not a TextButton: " .. buttonName .. " (Skipping hook)")
	end
end


SetupButton("UpgradeDamage", "Damage")
SetupButton("UpgradeRange", "Range")
SetupButton("UpgradeCritChance", "CritChance")
SetupButton("UpgradeCritMult", "CritMultiplier")
SetupButton("UpgradeRapidChance", "RapidFireChance")
SetupButton("UpgradeRapidDur", "RapidFireDuration")


SetupButton("UpgradeMaxHealth", "MaxHealth")
SetupButton("UpgradeRegen", "HealthRegen")
SetupButton("UpgradePercentDef", "PercentageDefense")
SetupButton("UpgradeAbsDef", "AbsoluteDefense")
SetupButton("UpgradeThorns", "ThornDamage")
SetupButton("UpgradeLifeSteal", "LifeSteal")