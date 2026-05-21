--!strict
local EnemyControl = {}

function EnemyControl.Move(enemy: Model, speed: number, attackRange: number, attackDamage: number, attackCooldown: number)
	local root = enemy.PrimaryPart
	if not root then 
		warn("EnemyControl: Missing PrimaryPart for " .. enemy.Name)
		return 
	end


	for _, part in ipairs(enemy:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
	root.Anchored = true -- Keep root anchored so Roblox physics engine doesn't drop it through the floor

	local physicsDrive = root:FindFirstChild("PhysicsDrive")
	if physicsDrive then physicsDrive:Destroy() end

	local lastAttackTime = 0
	local currentCooldown = attackCooldown or 1.0 

	task.spawn(function()
		while enemy.Parent and root and root.Parent do
			-- Get the current real-time world CFrame position of the enemy model pivot
			local currentCFrame = enemy:GetPivot()
			local currentPos = currentCFrame.Position
			
			local towerPosition = Vector3.new(0, currentPos.Y, 0)
			local mainTower = workspace:FindFirstChild("MainTower")
			if mainTower and mainTower.PrimaryPart then
				towerPosition = Vector3.new(mainTower.PrimaryPart.Position.X, currentPos.Y, mainTower.PrimaryPart.Position.Z)
			end

			local distanceVector = towerPosition - currentPos
			local flatDistance = Vector3.new(distanceVector.X, 0, distanceVector.Z).Magnitude

			if flatDistance <= attackRange then
				if distanceVector.Magnitude > 0.1 then
					local targetCFrame = CFrame.lookAt(currentPos, towerPosition)
					enemy:PivotTo(targetCFrame)
				end

				
				if tick() - lastAttackTime >= currentCooldown then
					lastAttackTime = tick()
					print("[NPC ATTACK] " .. enemy.Name .. " attacking at distance: " .. math.floor(flatDistance))
					
					local parentFolder = script.Parent
					local serverFolder = parentFolder and parentFolder.Parent
					local towersFolder = serverFolder and serverFolder:FindFirstChild("Towers")
					local towerServiceModule = towersFolder and towersFolder:FindFirstChild("TowerService")
					
					if towerServiceModule then
						local TowerService = require(towerServiceModule) :: any
						TowerService.TakeDamage(attackDamage, enemy)
					end
				end
			else
				if distanceVector.Magnitude > 0.1 then
					local direction = distanceVector.Unit
					local nextPosition = currentPos + (direction * (speed * 0.03))
					
					local moveCFrame = CFrame.lookAt(nextPosition, towerPosition)
					
					enemy:PivotTo(moveCFrame)
				end
			end
			
			task.wait(0.03)
		end
	end)
end

return EnemyControl