local Players = game:GetService("Players")

local creatureModel = script.Parent
local activeMarker: NumberValue? = nil
local isCollecting = false

local function getUpgradeStats(markerValue: number): (number, number)
	if markerValue <= 0 then
		return 2, 4
	elseif markerValue == 1 then
		return 4, 3
	else
		return 8, 2
	end
end

local function waitForIntervalOrUpgrade(duration: number, expectedLevel: number): boolean
	if not activeMarker then
		return false
	end

	local elapsed = 0
	local step = 0.1

	while elapsed < duration do
		if not activeMarker or not activeMarker.Parent then
			return false
		end
		if activeMarker.Value ~= expectedLevel then
			return true
		end

		local dt = task.wait(math.min(step, duration - elapsed))
		elapsed += dt
	end

	return true
end

local function findBeaverPodium(): Instance?
	local untamed = workspace:FindFirstChild("UntamedCreatures")
	if untamed then
		local podium = untamed:FindFirstChild("BeaverPodium")
		if podium then
			return podium
		end
	end

	local tamed = workspace:FindFirstChild("TamedCreatures")
	if tamed then
		local podium = tamed:FindFirstChild("BeaverPodium")
		if podium then
			return podium
		end
	end

	return nil
end

local function startCollecting()
	if isCollecting or not activeMarker then
		return
	end

	local tamedFolder = workspace:FindFirstChild("TamedCreatures")
	local beaverPodium = tamedFolder and tamedFolder:FindFirstChild("BeaverPodium")
	local amountValue = beaverPodium and beaverPodium:FindFirstChild("Amount")

	if not (amountValue and amountValue:IsA("ValueBase")) then
		return
	end

	isCollecting = true

	while activeMarker and activeMarker.Parent do
		local currentLevel = activeMarker.Value
		local gain, delayTime = getUpgradeStats(currentLevel)

		amountValue.Value += gain

		local continueLoop = waitForIntervalOrUpgrade(delayTime, currentLevel)
		if not continueLoop then
			break
		end
	end

	isCollecting = false
end

local beaverPart = creatureModel:WaitForChild("beaverOne")
beaverPart.Touched:Connect(function(hit: BasePart)
	local character = hit.Parent
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local player = Players:GetPlayerFromCharacter(character)

	if humanoid and humanoid.Health > 0 and player then
		if player:FindFirstChild("Beaver") then
			return
		end
		
		local tool = character:FindFirstChild("BeaverBerry")
		if not tool then return end

		local marker = Instance.new("NumberValue")
		marker.Name = "Beaver"
		marker.Value = 0
		marker.Parent = player
		activeMarker = marker

		marker.Changed:Connect(function()
			if not isCollecting then
				startCollecting()
			end
		end)

		local podium = findBeaverPodium()
		if podium then
			local podiumBeaver = podium:FindFirstChild("beaverOne")
			if podiumBeaver and podiumBeaver:IsA("BasePart") then
				podiumBeaver.Transparency = 0
			end

			local tamedFolder = workspace:FindFirstChild("TamedCreatures")
			if tamedFolder then
				podium.Parent = tamedFolder
			end
			
			local ui = podium:FindFirstChild("BeaverPodiumPart"):FindFirstChild("gui")
			local ui1 = podium:FindFirstChild("BeaverPodiumPart"):FindFirstChild("gui2")
			ui.Enabled = true
			ui1.Enabled = true
			tool:Destroy()
		end

		creatureModel:Destroy()
		startCollecting()
		
	end
end)