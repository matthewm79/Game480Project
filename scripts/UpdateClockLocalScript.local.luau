local event = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvents"):WaitForChild("ClockUpdateEvent")
local gui = script.Parent
local frame = gui:WaitForChild("Frame")


event.OnClientEvent:Connect(function(index)
	if index == "NightTime" then
		local clockImg = frame:WaitForChild("NightTime")
		clockImg.Visible = true
		frame:FindFirstChild("Time10").Visible = false
	else
		if frame:FindFirstChild("NightTime").Visible == true then
			frame:WaitForChild("NightTime").Visible = false
		end
		
		local str = "Time"..index
		local clockImg = frame:WaitForChild(str)
		clockImg.Visible = true
		if index ~= 1 then
			frame:FindFirstChild("Time"..(index-1)).Visible = false
		end
	end
end)