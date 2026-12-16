local crystalFolder = workspace:WaitForChild("UpgradeCrystals")
local sound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("CrystalSound")
local toolFolder = game:GetService("ReplicatedStorage"):WaitForChild("CrystalTools")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local activeTweens = {}
local TweenService = game:GetService("TweenService")
local fadeInInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeOutInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function animateGuiState(player, part, visible, val)
	local surfaceGui = part:FindFirstChild("CollectGui")
	local mainFrame = surfaceGui:FindFirstChild("MainFrame")
	local uiScale = mainFrame:FindFirstChild("UIScale")
	mainFrame.TextLabel.TextColor3 = Color3.new(0.917647, 0.00784314, 1)
	mainFrame:FindFirstChild("TextLabel").Text = val
	surfaceGui.StudsOffset = Vector3.new(0, math.random(-1.5, 1.5) * 0.5, 0)

	if not mainFrame or not uiScale then return end

	if activeTweens[uiScale] then
		activeTweens[uiScale]:Cancel()
	end

	local targetScale = visible and 1 or 0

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

local tweenInfo = TweenInfo.new(
	2.5, -- Duration in seconds
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local function respawnCrystal(crystal)
	for _, c in pairs(crystal:GetChildren()) do
		if c.Name ~= "Collision" and c.Name ~= "Base" then
			local fadeOutTween = TweenService:Create(c, tweenInfo, { Transparency = 0 })
			fadeOutTween:Play()
			c.CanCollide = true
		end
	end
	crystal.Collision.CanTouch = true
end

for _, crystal in pairs(crystalFolder:GetChildren()) do
	crystal:WaitForChild("Collision").Touched:Connect(function(hit)
		if hit.Parent:IsA("Tool") and hit.Parent.Name == "Pickaxe" then
			local pickaxe = hit.Parent
			local plr = Players:GetPlayerFromCharacter(pickaxe.Parent)
			local isHit = pickaxe:FindFirstChild("isHit")
			if isHit and isHit.Value == true then
				sound:Play()
				local item = toolFolder:GetChildren()[math.random(1, #toolFolder:GetChildren())]:Clone()
				item.Parent = plr.Backpack
				for _, c in pairs(crystal:GetChildren()) do
					if c.Name == "Base" or c.Name == "Collision" then continue end
					local fadeOutTween = TweenService:Create(c, tweenInfo, { Transparency = 1 })
					fadeOutTween:Play()
					c.CanCollide = false
				end
				crystal.Collision.CanTouch = false
				local part = ReplicatedStorage:WaitForChild("BillboardPart"):Clone()
				animateGuiState(plr, part, 1, "+1 ".. item.Name)
				task.wait(180)
				respawnCrystal(crystal)
			end
		end
	end)
end