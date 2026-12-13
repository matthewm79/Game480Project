local amount = script.Parent:WaitForChild("Amount")
local touchPart = script.Parent:WaitForChild("GemGuyPodiumPart")
local db = false

amount.Changed:Connect(function()
	touchPart:WaitForChild("gui"):WaitForChild("name").Text = "Stone: " .. amount.Value
end)

touchPart.Touched:Connect(function(hit)
	if hit.Parent:FindFirstChild("Humanoid") and db == false then
		db = true
		local player = game.Players:GetPlayerFromCharacter(hit.Parent)
		if player then
			local stone = player:FindFirstChild("Stone")
			if stone then
				stone.Value += amount.Value
				amount.Value = 0
			end
		end
		db = false
	end
end)