--!strict
local upgradeFrame = game.Players.LocalPlayer.PlayerGui:WaitForChild("MainHUD").ControlPanel.Upgrade
local upgradeFrame = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UpgradeEvent = ReplicatedStorage:WaitForChild("UpgradeEvent") :: RemoteEvent


local function SetupButton(buttonName: string, statName: string)
	local btn = upgradeFrame:FindFirstChild(buttonName)
	if btn and btn:IsA("TextButton") then
		btn.MouseButton1Click:Connect(function()
			UpgradeEvent:FireServer(statName)
		end)
	else
		print(" Button not created yet: " .. buttonName .. " (Skipping hook)")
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