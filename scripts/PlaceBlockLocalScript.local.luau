local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local clickSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("ClickSound")
local hoverSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("HoverSound")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local placeBlockEvent = remoteEvents:WaitForChild("PlaceBlock")
local deleteBlockEvent = remoteEvents:WaitForChild("DeleteBlock")
local blockTemplate = ReplicatedStorage:WaitForChild("Buildings"):WaitForChild("Block")
local scrollFrame = script.Parent:WaitForChild("SelectorFrame"):WaitForChild("ScrollingFrame")
local colorFrame = script.Parent:WaitForChild("ColorFrame")

local button = script.Parent:WaitForChild("Frame"):WaitForChild("TextButton")
local deleteFrame = script.Parent:WaitForChild("DeleteFrame")
local deleteButton = deleteFrame:WaitForChild("TextButton")

deleteFrame.Visible = false

local isBuilding = false
local deleteMode = false
local canPlaceHere = false
local previewBlock = nil
local renderConnection = nil
local clickConnection = nil
local currentRotationY = 0
local currentRotationX = 0
local curMaterial = "WoodPlanks"
local curColor = Color3.new(1, 1, 1)

local GRID_SIZE = 4

local selectionBox = workspace:WaitForChild("SelectionBox")

local ALLOWED_TARGETS = {
	Block = true,
	PlayerBaseplate = true,
}

local function canPlaceOnTarget(hitInstance: Instance?): boolean
	if not hitInstance then
		return false
	end

	local current: Instance? = hitInstance
	while current and current ~= workspace do
		if ALLOWED_TARGETS[current.Name] then
			return true
		end
		current = current.Parent
	end

	return false
end

local function stopBuilding()
	isBuilding = false
	canPlaceHere = false
	deleteFrame.Visible = false

	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end

	if clickConnection then
		clickConnection:Disconnect()
		clickConnection = nil
	end

	if previewBlock then
		previewBlock:Destroy()
		previewBlock = nil
	end
end

local function stopDeleteMode()
	deleteMode = false
	deleteFrame.Visible = false
	selectionBox.Adornee = nil

	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end

	if clickConnection then
		clickConnection:Disconnect()
		clickConnection = nil
	end
end

local function startDeleteMode()
	-- Keep deleteFrame visible while in delete mode; only tear down active build preview/connections
	isBuilding = false
	canPlaceHere = false
	if previewBlock then
		previewBlock:Destroy()
		previewBlock = nil
	end
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if clickConnection then
		clickConnection:Disconnect()
		clickConnection = nil
	end

	deleteMode = true
	deleteFrame.Visible = true

	renderConnection = RunService.RenderStepped:Connect(function()
		if deleteMode and mouse.Target and mouse.Target:IsA("BasePart") then
			if mouse.Target.Name == "Block" then
				selectionBox.Adornee = mouse.Target
			else
				selectionBox.Adornee = nil
			end
		else
			selectionBox.Adornee = nil
		end
	end)

	clickConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		if input.UserInputType == Enum.UserInputType.MouseButton1 and deleteMode then
			if mouse.Target and mouse.Target:IsA("BasePart") then
				if mouse.Target.Name == "Block" then
					deleteBlockEvent:FireServer(mouse.Target)
					game:GetService("SoundService").Sounds.Roblox_UI_Delete:Play()
					selectionBox.Adornee = nil
				end
			end
		end
	end)
end

local function updatePreview()
	if not previewBlock then
		canPlaceHere = false
		return
	end

	local validTarget = mouse.Target and mouse.Target:IsA("BasePart") and canPlaceOnTarget(mouse.Target)
	if not validTarget then
		canPlaceHere = false
		previewBlock.Transparency = 1
		return
	end

	canPlaceHere = true
	previewBlock.Transparency = 0.5

	local targetPart = mouse.Target
	local normalId = mouse.TargetSurface or Enum.NormalId.Top

	local localNormal = Vector3.fromNormalId(normalId)
	local surfaceNormal = targetPart.CFrame:VectorToWorldSpace(localNormal)

	local sz = previewBlock.Size
	local rotCF = CFrame.Angles(math.rad(currentRotationX), math.rad(currentRotationY), 0)

	local halfSizeWorld = math.abs(rotCF.XVector:Dot(surfaceNormal)) * (sz.X / 2) 
		+ math.abs(rotCF.YVector:Dot(surfaceNormal)) * (sz.Y / 2) 
		+ math.abs(rotCF.ZVector:Dot(surfaceNormal)) * (sz.Z / 2)

	local localHit = targetPart.CFrame:PointToObjectSpace(mouse.Hit.Position)
	local snappedLocalX, snappedLocalY, snappedLocalZ = localHit.X, localHit.Y, localHit.Z

	local tSz = targetPart.Size
	local tHalfX, tHalfY, tHalfZ = tSz.X / 2, tSz.Y / 2, tSz.Z / 2

	local relRot = targetPart.CFrame.Rotation:Inverse() * rotCF
	local halfX = math.abs(relRot.XVector.X) * (sz.X / 2) + math.abs(relRot.YVector.X) * (sz.Y / 2) + math.abs(relRot.ZVector.X) * (sz.Z / 2)
	local halfY = math.abs(relRot.XVector.Y) * (sz.X / 2) + math.abs(relRot.YVector.Y) * (sz.Y / 2) + math.abs(relRot.ZVector.Y) * (sz.Z / 2)
	local halfZ = math.abs(relRot.XVector.Z) * (sz.X / 2) + math.abs(relRot.YVector.Z) * (sz.Y / 2) + math.abs(relRot.ZVector.Z) * (sz.Z / 2)

	if normalId == Enum.NormalId.Top or normalId == Enum.NormalId.Bottom then
		snappedLocalX = math.floor(localHit.X / GRID_SIZE + 0.5) * GRID_SIZE
		snappedLocalZ = math.floor(localHit.Z / GRID_SIZE + 0.5) * GRID_SIZE

		local minX, maxX = -tHalfX + halfX, tHalfX - halfX
		snappedLocalX = (minX <= maxX) and math.clamp(snappedLocalX, minX, maxX) or 0

		local minZ, maxZ = -tHalfZ + halfZ, tHalfZ - halfZ
		snappedLocalZ = (minZ <= maxZ) and math.clamp(snappedLocalZ, minZ, maxZ) or 0

	elseif normalId == Enum.NormalId.Front or normalId == Enum.NormalId.Back then
		snappedLocalX = math.floor(localHit.X / GRID_SIZE + 0.5) * GRID_SIZE
		snappedLocalY = math.floor(localHit.Y / GRID_SIZE + 0.5) * GRID_SIZE

		local minX, maxX = -tHalfX + halfX, tHalfX - halfX
		snappedLocalX = (minX <= maxX) and math.clamp(snappedLocalX, minX, maxX) or 0

		local minY, maxY = -tHalfY + halfY, tHalfY - halfY
		snappedLocalY = (minY <= maxY) and math.clamp(snappedLocalY, minY, maxY) or 0

	elseif normalId == Enum.NormalId.Left or normalId == Enum.NormalId.Right then
		snappedLocalY = math.floor(localHit.Y / GRID_SIZE + 0.5) * GRID_SIZE
		snappedLocalZ = math.floor(localHit.Z / GRID_SIZE + 0.5) * GRID_SIZE

		local minY, maxY = -tHalfY + halfY, tHalfY - halfY
		snappedLocalY = (minY <= maxY) and math.clamp(snappedLocalY, minY, maxY) or 0

		local minZ, maxZ = -tHalfZ + halfZ, tHalfZ - halfZ
		snappedLocalZ = (minZ <= maxZ) and math.clamp(snappedLocalZ, minZ, maxZ) or 0
	end

	local snappedContact = targetPart.CFrame:PointToWorldSpace(Vector3.new(snappedLocalX, snappedLocalY, snappedLocalZ))
	local finalPosition = snappedContact + (surfaceNormal * halfSizeWorld)

	previewBlock.CFrame = CFrame.new(finalPosition) * rotCF
end

local function startBuilding()
	stopDeleteMode()
	stopBuilding()

	isBuilding = true
	deleteFrame.Visible = true
	canPlaceHere = false
	previewBlock = blockTemplate:Clone()
	previewBlock.Transparency = 1
	previewBlock.CanCollide = false
	previewBlock.Parent = workspace

	mouse.TargetFilter = previewBlock

	renderConnection = RunService.RenderStepped:Connect(function()
		updatePreview()
	end)

	clickConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		if isBuilding and input.KeyCode == Enum.KeyCode.R then
			currentRotationY = (currentRotationY + 90) % 360
			updatePreview()

		elseif isBuilding and input.KeyCode == Enum.KeyCode.T then
			currentRotationX = (currentRotationX + 90) % 360
			updatePreview()

		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and isBuilding and previewBlock then
			updatePreview()
			if canPlaceHere and canPlaceOnTarget(mouse.Target) then
				placeBlockEvent:FireServer(previewBlock.CFrame, blockTemplate, curMaterial, curColor)
			end
		end
	end)
end

button.MouseEnter:Connect(function()
	hoverSound:Play()
end)

button.MouseButton1Click:Connect(function()
	clickSound:Play()
	if isBuilding then
		stopDeleteMode()
		stopBuilding()
		scrollFrame.Visible = false
		colorFrame.Visible = false
	else
		stopDeleteMode()
		scrollFrame.Visible = true
		colorFrame.Visible = true
		startBuilding()
	end
end)

for i = 1, #scrollFrame:GetChildren() do
	if scrollFrame:GetChildren()[i]:IsA("TextButton") then
		scrollFrame:GetChildren()[i].MouseEnter:Connect(function()
			hoverSound:Play()
		end)

		scrollFrame:GetChildren()[i].MouseButton1Click:Connect(function()
			clickSound:Play()
			if previewBlock then
				previewBlock.Material = Enum.Material[scrollFrame:GetChildren()[i].Name]
			end
			curMaterial = scrollFrame:GetChildren()[i].Name
		end)
	end
end

for i = 1, #colorFrame:GetChildren() do
	if colorFrame:GetChildren()[i]:IsA("ImageButton") then
		colorFrame:GetChildren()[i].MouseEnter:Connect(function()
			hoverSound:Play()
		end)

		colorFrame:GetChildren()[i].MouseButton1Click:Connect(function()
			clickSound:Play()
			if previewBlock then
				previewBlock.Color = colorFrame:GetChildren()[i].BackgroundColor3
			end
			curColor = colorFrame:GetChildren()[i].BackgroundColor3
		end)
	end
end

deleteButton.MouseEnter:Connect(function()
	hoverSound:Play()
end)

deleteButton.MouseButton1Click:Connect(function()
	clickSound:Play()
	if deleteMode then
		stopDeleteMode()
		scrollFrame.Visible = false
		colorFrame.Visible = false
	else
		scrollFrame.Visible = false
		colorFrame.Visible = false
		startDeleteMode()
	end
end)