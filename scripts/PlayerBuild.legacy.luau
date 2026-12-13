local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local placeBlockSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("PlaceBlockSound")

local placeBlockEvent = remoteEvents:WaitForChild("PlaceBlock")
local deleteBlockEvent = remoteEvents:WaitForChild("DeleteBlock")

local baseplate = workspace:WaitForChild("PlayerBaseplate")

placeBlockEvent.OnServerEvent:Connect(function(player, targetCFrame, blockTemplate, material, color)
	if typeof(targetCFrame) ~= "CFrame" then return end
	local COST = 4

	if material == "WoodPlanks" then
		if player.Wood.Value < COST then
			return
		end
		player.Wood.Value -= COST

	elseif material == "Slate" then
		if player.Stone.Value < COST then
			return
		end
		player.Stone.Value -= COST

	elseif material == "Metal" then
		if player.Metal.Value < COST then
			return
		end
		player.Metal.Value -= COST

	else
		return
	end
	print(material)
	
	local localPos = baseplate.CFrame:PointToObjectSpace(targetCFrame.Position)
	local bSize = baseplate.Size

	-- 2. Check if the block sits within the 100x100 bounds (accounting for half-sizes)
	-- Allowing a tiny buffer (like 0.5 or 1 stud) prevents edge-snapping from failing due to floating point math
	local halfX = bSize.X / 2
	local halfZ = bSize.Z / 2

	if math.abs(localPos.X) > halfX or math.abs(localPos.Z) > halfZ then
		-- Out of bounds! Reject placement.
		return
	end
	
	placeBlockSound:Play()
	local newBlock = blockTemplate:Clone()
	newBlock.Material = Enum.Material[material]
	newBlock.Color = color
	newBlock.CFrame = targetCFrame
	newBlock.CanCollide = true
	newBlock.Transparency = 0
	newBlock.Parent = workspace
end)

deleteBlockEvent.OnServerEvent:Connect(function(player, targetPart)
	if typeof(targetPart) == "Instance" and targetPart:IsA("BasePart") then
		if targetPart.Name == "Block" or targetPart.Name == "Rectangle" then
			local character = player.Character
			if character and character:FindFirstChild("HumanoidRootPart") then
				local distance = (targetPart.Position - character.HumanoidRootPart.Position).Magnitude
				if distance <= 100 then -- 100 studs reach limit
					targetPart:Destroy()
				end
			end
		end
	end
end)