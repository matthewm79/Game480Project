local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local creatureMeshes = ReplicatedStorage:WaitForChild("CreatureMeshes")
local spawnPetEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("SpawnGhostPetEvent")

local activeConnection: RBXScriptConnection? = nil
local activeGhostMesh: BasePart? = nil

local function getGhostMeshTemplate(level: number): BasePart?
	local meshName = "Ghost1Mesh"
	if level == 1 then
		meshName = "Ghost2Mesh"
	elseif level >= 2 then
		meshName = "Ghost3Mesh"
	end

	local template = creatureMeshes:FindFirstChild(meshName)
	if template and template:IsA("BasePart") then
		return template
	end
	return creatureMeshes:FindFirstChild("Ghost1Mesh") :: BasePart?
end

local function applyGhostStage(level: number, currentCFrame: CFrame?)
	local template = getGhostMeshTemplate(level)
	if not template then
		return
	end

	local previousCFrame = currentCFrame or (activeGhostMesh and activeGhostMesh.CFrame) or CFrame.identity

	if activeGhostMesh then
		activeGhostMesh:Destroy()
		activeGhostMesh = nil
	end

	local newMesh = template:Clone()
	newMesh.Anchored = true
	newMesh.CanCollide = false
	newMesh.CFrame = previousCFrame
	newMesh.Parent = workspace
	activeGhostMesh = newMesh
end

local function cleanupPet()
	if activeConnection then
		activeConnection:Disconnect()
		activeConnection = nil
	end
	if activeGhostMesh then
		activeGhostMesh:Destroy()
		activeGhostMesh = nil
	end
end

local function setupGhostPet(character: Model)
	cleanupPet()

	local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5) :: BasePart?
	local humanoid = character:WaitForChild("Humanoid", 5) :: Humanoid?
	if not humanoidRootPart or not humanoid then
		return
	end

	local ghostMarker = player:FindFirstChild("Ghost")
	local level = (ghostMarker and ghostMarker:IsA("ValueBase")) and ghostMarker.Value or 0

	applyGhostStage(level, humanoidRootPart.CFrame * CFrame.new(-2, 2, 3))

	activeConnection = RunService.RenderStepped:Connect(function(dt: number)
		if not character.Parent or not humanoidRootPart.Parent or humanoid.Health <= 0 or not activeGhostMesh then
			cleanupPet()
			return
		end

		local t = tick()
		local bounce = math.sin(t * 5) * 0.4
		local sway = math.cos(t * 3) * 0.2

		local baseTarget = humanoidRootPart.CFrame * CFrame.new(-2, 2 + bounce, 3 + sway)
		local rotatedTarget = baseTarget * CFrame.Angles(0, math.rad(180), 0)

		activeGhostMesh.CFrame = activeGhostMesh.CFrame:Lerp(rotatedTarget, math.clamp(dt * 15, 0, 1))
	end)

	humanoid.Died:Connect(function()
		cleanupPet()
	end)
end

player.ChildAdded:Connect(function(child: Instance)
	if child.Name == "Ghost" and child:IsA("ValueBase") then
		child.Changed:Connect(function(newValue)
			if activeGhostMesh then
				applyGhostStage(newValue, activeGhostMesh.CFrame)
			end
		end)
	end
end)

local existingGhost = player:FindFirstChild("Ghost")
if existingGhost and existingGhost:IsA("ValueBase") then
	existingGhost.Changed:Connect(function(newValue)
		if activeGhostMesh then
			applyGhostStage(newValue, activeGhostMesh.CFrame)
		end
	end)
end

spawnPetEvent.OnClientEvent:Connect(function()
	if player.Character then
		setupGhostPet(player.Character)
	end
end)

player.CharacterAdded:Connect(function(newCharacter: Model)
	if player:FindFirstChild("Ghost") then
		task.wait(0.4)
		setupGhostPet(newCharacter)
	end
end)