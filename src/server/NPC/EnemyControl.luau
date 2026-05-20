--!strict
local EnemyController = {}

-- Requires
local TowerService = require(script.Parent.Parent.Towers:WaitForChild("TowerService"))

function EnemyController.Move(npc: Model, speed: number)
	local root = npc.PrimaryPart
	if not root then return end

	local alignPos = root:WaitForChild("PhysicsDrive") :: AlignPosition
	local alignOri = root:WaitForChild("PhysicsTurn") :: AlignOrientation

	task.spawn(function()
		local _lastAttackTime = 0

		local myRange = npc:GetAttribute("AttackRange") or 15
		local attackCooldown = npc:GetAttribute("AttackCooldown") or 1.5

		while npc and npc.Parent and root and root.Parent do
			task.wait(0.1)

			local towerPos = Vector3.new(0, root.Position.Y, 0)
			local distanceToTower = (root.Position - towerPos).Magnitude

			if distanceToTower <= myRange then
				alignPos.Position = root.Position
				alignOri.CFrame = CFrame.lookAt(root.Position, towerPos)

				if tick() - _lastAttackTime >= attackCooldown then
					_lastAttackTime = tick()

					TowerService.TakeDamage(3, npc) 
					print(npc.Name .. " struck the tower from a range of " .. math.floor(distanceToTower))
				end

				continue 
			end

			local enemiesFolder = workspace:FindFirstChild("Enemies")
			local queueIndex = 0

			if enemiesFolder then
				for _, other in ipairs(enemiesFolder:GetChildren()) do
					if other:IsA("Model") and other ~= npc and other.PrimaryPart then
						local myDist = (root.Position - Vector3.new(0,0,0)).Magnitude
						local otherDist = (other.PrimaryPart.Position - Vector3.new(0,0,0)).Magnitude

						if otherDist < myDist then
							queueIndex += 1
						end
					end
				end
			end

			local stoppingDistance = 7 + (queueIndex * 4.5) 

			if distanceToTower > stoppingDistance then
				alignPos.Position = towerPos
				alignOri.CFrame = CFrame.lookAt(root.Position, towerPos)
			else
				alignPos.Position = root.Position
			end
		end
	end)
end

return EnemyController