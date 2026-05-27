--!strict
local EnemyControl = {}

local TowerService = require(script.Parent:WaitForChild("TowerService")) :: any

local TICK_RATE = 0.03

function EnemyControl.Move(enemy: Model, speed: number, attackRange: number, attackDamage: number, attackCooldown: number)
	local root = enemy.PrimaryPart
	if not root then 
		warn("[EnemyControl] Missing PrimaryPart for: " .. enemy.Name)
		return 
	end

	root.Anchored = true 
	local physicsDrive = root:FindFirstChild("PhysicsDrive")
	if physicsDrive then physicsDrive:Destroy() end

	local lastAttackTime = 0
	local currentCooldown = attackCooldown or 1.0 

	task.spawn(function()

		while enemy and enemy.Parent and root and root.Parent do
			local currentCFrame = enemy:GetPivot()
			local currentPos = currentCFrame.Position
			

			local towerPosition = Vector3.new(0, currentPos.Y, 0)
			local mainTower = workspace:FindFirstChild("MainTower")
			if mainTower and mainTower.PrimaryPart then
				local towerPartPos = mainTower.PrimaryPart.Position
				towerPosition = Vector3.new(towerPartPos.X, currentPos.Y, towerPartPos.Z)
			end

			local distanceVector = towerPosition - currentPos
			local flatDistance = Vector3.new(distanceVector.X, 0, distanceVector.Z).Magnitude


			if flatDistance <= attackRange then
				if distanceVector.Magnitude > 0.1 then
					enemy:PivotTo(CFrame.lookAt(currentPos, towerPosition))
				end

				if tick() - lastAttackTime >= currentCooldown then
					lastAttackTime = tick()
					print("[NPC ATTACK] " .. enemy.Name .. " dealing damage: " .. attackDamage)

					TowerService.TakeDamage(attackDamage, enemy)
				end
			else
				if distanceVector.Magnitude > 0.1 then
					local direction = distanceVector.Unit
					local nextPosition = currentPos + (direction * (speed * TICK_RATE))
					enemy:PivotTo(CFrame.lookAt(nextPosition, towerPosition))
				end
			end
			
			task.wait(TICK_RATE)
		end

		enemy = nil :: any
		root = nil :: any
	end)
end

return EnemyControl