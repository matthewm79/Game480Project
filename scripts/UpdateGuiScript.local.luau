local guiEvent = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvents"):WaitForChild("UpdateGui")
local text = script.Parent:WaitForChild("Frame"):WaitForChild("TextLabel")

guiEvent.OnClientEvent:Connect(function(guiType)
	if guiType == "day" then
		text.Visible = true
		text.Text = "You survived the night!"
		task.wait(7)
		text.Visible = false
	elseif guiType == "night" then
		text.Visible = true
		text.Text = "Beware! Monsters are coming!"
		task.wait(7)
		text.Visible = false
	elseif guiType == "wait" then
		text.Visible = true
		for i = 1, 60 do
			text.Text = "Seconds until nighttime: " .. 60 - i
			task.wait(1)
		end
		
		text.Visible = false
	end
end)