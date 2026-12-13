local text = script.Parent:WaitForChild("Frame"):WaitForChild("Coins")
local text2 = script.Parent:WaitForChild("Frame"):WaitForChild("Wood")
local text3 = script.Parent:WaitForChild("Frame"):WaitForChild("Metal")
local text4 = script.Parent:WaitForChild("Frame"):WaitForChild("Stone")

local coins = game:GetService("Players").LocalPlayer:WaitForChild("Coins")
local wood = game:GetService("Players").LocalPlayer:WaitForChild("Wood")
local metal = game:GetService("Players").LocalPlayer:WaitForChild("Metal")
local stone = game:GetService("Players").LocalPlayer:WaitForChild("Stone")

local coinSound = game:GetService("SoundService").Sounds:WaitForChild("coin2")
local lastCoins = coins.Value
coins.Changed:Connect(function()
	text.Text = "Coins: " .. coins.Value
	if coins.Value > lastCoins then coinSound:Play() end
	lastCoins = coins.Value
end)

wood.Changed:Connect(function()
	text2.Text = "Wood: " .. wood.Value
end)

metal.Changed:Connect(function()
	text3.Text = "Metal: " .. metal.Value
end)

stone.Changed:Connect(function()
	text4.Text = "Stone: " .. stone.Value
end)