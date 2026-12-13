local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local bushes = workspace:WaitForChild("BerryBushes")
local berries = ReplicatedStorage:WaitForChild("Berries")

for _, bush in ipairs(bushes:GetChildren()) do
	local active = bush:WaitForChild("isActive")
	local prox = bush:WaitForChild("Mid"):WaitForChild("ProximityPrompt")

	prox.Enabled = active.Value

	active.Changed:Connect(function(newVal)
		prox.Enabled = newVal
	end)

	prox.Triggered:Connect(function(plr)
		local berryList = berries:GetChildren()
		if #berryList == 0 then return end

		local backpack = plr:FindFirstChildOfClass("Backpack")
		if not backpack then return end

		local berry = berryList[math.random(1, #berryList)]:Clone()
		berry.Parent = backpack
		local s = game:GetService("SoundService").Sounds["Pick Up"]:Clone()
		s.Parent = bush.Mid
		s:Play()
		game:GetService("Debris"):AddItem(s, 3)
		for _, berry in pairs(bush:GetChildren()) do
			if berry.Name == "Berry" then
				berry.Transparency = 1
			end
		end
		prox.Enabled = false
		
	end)
end

	
