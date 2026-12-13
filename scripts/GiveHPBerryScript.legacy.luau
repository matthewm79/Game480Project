local Players = game:GetService("Players")

local tool = script.Parent

local db = false

tool.Activated:Connect(function()
	local character = tool.Parent
	local hum = character:FindFirstChild("Humanoid")
	if hum and db == false then
		db = true
		hum.Health += 10
		tool:Destroy()
	end
end)