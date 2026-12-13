
wait(1)
------------------------
axelvl = 5
resettime = 25
------------------------
local activeTweens = {}
local TweenService = game:GetService("TweenService")
local fadeInInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeOutInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local hitSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("AxeHit")
local treeFallSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("TreeFall")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local debounce = {}

local function animateGuiState(player, part, visible, val) -- make it so color changes
	local surfaceGui = part:FindFirstChild("CollectGui")
	local mainFrame = surfaceGui:FindFirstChild("MainFrame")
	local uiScale = mainFrame:FindFirstChild("UIScale")
	mainFrame:FindFirstChild("TextLabel").Text = "+".. val.. " Wood"
	surfaceGui.StudsOffset = Vector3.new(0, math.random(-1.5, 1.5) * 0.5, 0)

	if not mainFrame or not uiScale then return end

	-- Stop any active running tween on this specific UI Scale object
	if activeTweens[uiScale] then
		activeTweens[uiScale]:Cancel()
	end

	-- Target scales
	local targetScale = visible and 1 or 0

	-- We use Enum.EasingStyle.Back to give it a beautiful spring/pop effect!
	local scaleTween = TweenService:Create(uiScale, visible and fadeInInfo or fadeOutInfo, {
		Scale = targetScale
	})

	activeTweens[uiScale] = scaleTween
	part.Position = player.Character.HumanoidRootPart.Position
	part.Parent = workspace
	scaleTween:Play()
	scaleTween.Completed:Wait()
	part:Destroy()
end

Tool = script.Parent
ting = 0 --this is my debounce

function hit()
	print("hitting")
	local anim = Instance.new("StringValue")
	anim.Name = "toolanim"
	anim.Value = "Slash"
	anim.Parent = Tool
end

function onActivated() 
	if not Tool.Enabled then
		return
	end
	
	Tool.Enabled = false
	hit()
	Tool.Enabled = true

end 

function breakTree(plr, tree)
	if tree.Name == "Tree" or tree.Name == "BerryBush" then
		local tweenInfo = TweenInfo.new(
			2.5, -- Duration in seconds
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)
		for _, part in pairs(tree:GetChildren()) do
			if part:IsA("BasePart") or part:IsA("MeshPart") then
				part.CanCollide = false
				local fadeOutTween = TweenService:Create(part, tweenInfo, { Transparency = 1 })
				fadeOutTween:Play()
			end
		end
	end
end

function respawnTree(tree)
	if tree.Name == "Tree" or tree.Name == "BerryBush" then
		local tweenInfo = TweenInfo.new(
			1, -- Duration in seconds
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)
		for _, part in pairs(tree:GetChildren()) do
			if part:IsA("BasePart") or part:IsA("MeshPart") then
				part.CanCollide = true
				local fadeOutTween = TweenService:Create(part, tweenInfo, { Transparency = 0 })
				fadeOutTween:Play()
			end
		end
		if tree.Name == "BerryBush" then
			for _, berry in pairs(tree:GetChildren()) do
				if berry.Name == "Berry" then
					berry.Transparency = 0
				end
			end
		else
			local ui = tree:FindFirstChild("Part"):FindFirstChild("gui")
			ui.name.Text = "10"
			ui.Enabled = true
		end
	end
end


local function onTouched(hitt)
	--[[if hitt.Name ~= "Mid" or hitt.Name ~= "Hedge1" then
		return
	end]]
	local model = hitt.Parent
	if not model then return end

	if (model.Name ~= "Tree" and model.Name ~= "BerryBush") then return end
	local isActive = model:FindFirstChild("isActive")
	local hitValue = model:FindFirstChild("hit")
	if not (isActive and isActive:IsA("BoolValue") and isActive.Value == true) then return end
	if not (hitValue and hitValue:IsA("NumberValue")) then return end

	-- Resolve character/player safely from Tool
	local character = Tool.Parent
	local player = character and Players:GetPlayerFromCharacter(character)
	if not player then return end

	if debounce[player] then return end
	debounce[player] = true

	hitValue.Value -= axelvl
	if model.Name == "Tree" then
		local ui = model:FindFirstChild("Part"):FindFirstChild("gui")
		if hitValue.Value <= 0 then
			ui.Enabled = false
		else
			ui.name.Text = hitValue.Value
		end
	end

	local hit = hitSound:Clone()
	hit.Parent = hitt
	hit:Play()
	--print("hit play")
	Debris:AddItem(hit, 2)

	if hitValue.Value <= 0 then
		local val = math.random(10, 15)
		local woodStat = player:FindFirstChild("Wood")
		if woodStat and woodStat:IsA("NumberValue") then
			woodStat.Value += val
		end

		local part = ReplicatedStorage:WaitForChild("BillboardPart"):Clone()
		animateGuiState(player, part, 1, val)
		isActive.Value = false

		local fall = treeFallSound:Clone()
		fall.Parent = hitt
		fall:Play()
		--print("Fall play")
		Debris:AddItem(fall, 3.5)

		breakTree(player, model)

		-- Release swing debounce after short cooldown so player isn't locked out during respawn
		task.delay(1.5, function()
			debounce[player] = nil
		end)

		task.wait(resettime)
		respawnTree(model)
		hitValue.Value = if model.Name == "BerryBush" then 5 else 10
		isActive.Value = true
	else
		task.wait(1.5)
		debounce[player] = nil
	end
end



Tool.Activated:connect(onActivated)
connection = Tool.Handle.Touched:connect(onTouched)
