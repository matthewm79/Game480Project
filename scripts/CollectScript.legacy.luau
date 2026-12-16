local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local creatureModel = script.Parent
local activeMarker: NumberValue? = nil
local isCollecting = false

local fadeInInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeOutInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local creatureFadeInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local activeTweens: { [Instance]: Tween } = {}

local function fadeOutCreature(model: Instance)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanTouch = false
			local tween = TweenService:Create(descendant, creatureFadeInfo, {
				Transparency = 1,
			})
			tween:Play()
		end
	end

	if model:IsA("BasePart") then
		model.CanCollide = false
		model.CanTouch = false
		local tween = TweenService:Create(model, creatureFadeInfo, {
			Transparency = 1,
		})
		tween:Play()
	end

	task.wait(creatureFadeInfo.Time)
	if model and model.Parent then
		model:Destroy()
	end
end

local function animateGuiState(player: Player, part: BasePart, visible: boolean, val: string)
	if not player or not player.Character then
		part:Destroy()
		return
	end

	local hrp = player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		part:Destroy()
		return
	end

	local surfaceGui = part:FindFirstChild("CollectGui")
	local mainFrame = surfaceGui and surfaceGui:FindFirstChild("MainFrame")
	local uiScale = mainFrame and mainFrame:FindFirstChild("UIScale")
	if not surfaceGui or not mainFrame or not uiScale or not uiScale:IsA("UIScale") then
		part:Destroy()
		return
	end

	local textLabel = mainFrame:FindFirstChild("TextLabel")
	if textLabel and textLabel:IsA("TextLabel") then
		textLabel.TextColor3 = Color3.new(1, 0.427451, 0.0941176)
		textLabel.Text = val
	end

	if surfaceGui:IsA("BillboardGui") or surfaceGui:IsA("SurfaceGui") then
		surfaceGui.StudsOffset = Vector3.new(0, math.random(-1.5, 1.5) * 0.5, 0)
	end

	if activeTweens[uiScale] then
		activeTweens[uiScale]:Cancel()
	end

	local targetScale = visible and 1 or 0
	local scaleTween = TweenService:Create(uiScale, visible and fadeInInfo or fadeOutInfo, {
		Scale = targetScale,
	})

	activeTweens[uiScale] = scaleTween
	part.Position = hrp.Position
	part.Parent = workspace
	scaleTween:Play()
	scaleTween.Completed:Wait()
	part:Destroy()
end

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
local hasBeenFed = false

beaverPart.Touched:Connect(function(hit: BasePart)
	if hasBeenFed then
		return
	end

	local character = hit.Parent
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local player = Players:GetPlayerFromCharacter(character)

	if humanoid and humanoid.Health > 0 and player then
		local tool = character:FindFirstChild("BeaverBerry")
		if not tool then
			return
		end

		hasBeenFed = true
		tool:Destroy()
		task.spawn(fadeOutCreature, creatureModel)

		if player:FindFirstChild("Beaver") then
			local woodGain = math.random(10, 20)
			local woodStat = player:FindFirstChild("Wood")
			if woodStat and woodStat:IsA("ValueBase") then
				woodStat.Value += woodGain
			end

			local template = ReplicatedStorage:FindFirstChild("BillboardPart")
			if template and template:IsA("BasePart") then
				local part = template:Clone()
				task.spawn(animateGuiState, player, part, true, "+" .. woodGain .. " Wood")
			end
			return
		end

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

			local podiumPart = podium:FindFirstChild("BeaverPodiumPart")
			if podiumPart then
				local ui = podiumPart:FindFirstChild("gui")
				local ui1 = podiumPart:FindFirstChild("gui2")
				if ui then
					ui.Enabled = true
				end
				if ui1 then
					ui1.Enabled = true
				end
			end
		end

		startCollecting()
	end
end)