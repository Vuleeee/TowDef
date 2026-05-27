--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local packages = ReplicatedStorage:WaitForChild("Packages", 5)
local reactModule = packages:FindFirstChild("React") or packages:FindFirstChild("jsdotlua_react")
assert(reactModule, "[ReadyButton Fault]: React paket nije pronađen unutar Packages foldera!")

local React = require(reactModule) :: any
local readyEvent = ReplicatedStorage:WaitForChild("ReadyEvent", 5) :: RemoteEvent?

local function ReadyButton(props: any)
	return React.createElement("TextButton", {
		Name = "ReadyButton",
		Position = UDim2.new(0.85, 0, 0.85, 0),
		Size = UDim2.new(0.12, 0, 0.06, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(46, 204, 113),
		Text = "READY",
		Font = Enum.Font.GothamBold,
		TextSize = 22,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 10, -- Osiguravamo da dugme iskoči ispred svih ostalih grafičkih slojeva
		
		[React.Event.MouseButton1Click] = function()
			if readyEvent then
				readyEvent:FireServer()
			else
				warn(" [React UI Error]: ReadyEvent is missing in ReplicatedStorage!")
			end
		end
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 8)
		})
	})
end

return ReadyButton