local rockFolder = workspace:WaitForChild("Rocks")
local metalRockFolder = workspace:WaitForChild("MetalRocks")
local sound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("HitRockSound")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local activeTweens = {}
local fadeInInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeOutInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local tweenInfo = TweenInfo.new(
	2.5, -- Duration in seconds
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local function animateGuiState(player, part, visible, val)
	if not player or not player.Character then return end
	local hrp = player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local surfaceGui = part:FindFirstChild("CollectGui")
	local mainFrame = surfaceGui and surfaceGui:FindFirstChild("MainFrame")
	local uiScale = mainFrame and mainFrame:FindFirstChild("UIScale")
	if not surfaceGui or not mainFrame or not uiScale then
		part:Destroy()
		return
	end

	local textLabel = mainFrame:FindFirstChild("TextLabel")
	if textLabel then
		textLabel.TextColor3 = Color3.new(0, 0.568627, 1)
		textLabel.Text = val
	end
	surfaceGui.StudsOffset = Vector3.new(0, math.random(-1.5, 1.5) * 0.5, 0)

	if activeTweens[uiScale] then
		activeTweens[uiScale]:Cancel()
	end

	local targetScale = visible and 1 or 0
	local scaleTween = TweenService:Create(uiScale, visible and fadeInInfo or fadeOutInfo, {
		Scale = targetScale
	})

	activeTweens[uiScale] = scaleTween
	part.Position = hrp.Position
	part.Parent = workspace
	scaleTween:Play()
	scaleTween.Completed:Wait()
	part:Destroy()
end

local function respawnRock(rock)
	rock.CanCollide = true
	rock.CanTouch = true
	rock.gui.Enabled = true
	rock.Health.Value = 15

	local fadeInTween = TweenService:Create(rock, tweenInfo, { Transparency = 0 })
	fadeInTween:Play()
end

local function respawnMetalRock(rock)
	for _, v in pairs(rock:GetChildren()) do
		if v:IsA("BasePart") then
			v.CanCollide = true
			local fadeInTween = TweenService:Create(v, tweenInfo, { Transparency = 0 })
			fadeInTween:Play()
		end
	end
	rock.Rock.CanTouch = true
	rock.Rock.gui.Enabled = true
	rock.Rock.Health.Value = 30
end

for _, rock in pairs(rockFolder:GetChildren()) do
	rock.Touched:Connect(function(hit)
		if hit.Parent:IsA("Tool") and hit.Parent.Name == "Pickaxe" then
			local pickaxe = hit.Parent
			local plr = Players:GetPlayerFromCharacter(pickaxe.Parent)
			local isHit = pickaxe:FindFirstChild("isHit")

			if isHit and isHit.Value == true then
				sound:Play()
				rock:WaitForChild("Health").Value -= 5
				if rock:WaitForChild("Health").Value <= 0 then
					local stoneGain = math.random(8, 20)
					plr:WaitForChild("Stone").Value += stoneGain

					rock.CanCollide = false
					rock.CanTouch = false
					local fadeOutTween = TweenService:Create(rock, tweenInfo, { Transparency = 1 })
					fadeOutTween:Play()

					local part = ReplicatedStorage:WaitForChild("BillboardPart"):Clone()
					animateGuiState(plr, part, 1, "+" .. stoneGain .. " Stone")

					task.wait(25)
					respawnRock(rock)
				end
			end
		end
	end)

	rock:WaitForChild("Health").Changed:Connect(function()
		local ui = rock:FindFirstChild("gui")
		local health = rock.Health
		if health.Value <= 0 then
			ui.Enabled = false
		else
			ui.name.Text = health.Value
		end
	end)
end

for _, rock in pairs(metalRockFolder:GetChildren()) do
	rock:WaitForChild("Rock").Touched:Connect(function(hit)
		if hit.Parent:IsA("Tool") and hit.Parent.Name == "Pickaxe" then
			local pickaxe = hit.Parent
			local plr = Players:GetPlayerFromCharacter(pickaxe.Parent)
			local isHit = pickaxe:FindFirstChild("isHit")

			if isHit and isHit.Value == true then
				sound:Play()
				rock:WaitForChild("Rock"):WaitForChild("Health").Value -= 5
				if rock:WaitForChild("Rock"):WaitForChild("Health").Value <= 0 then
					local metalGain = math.random(8, 16)
					plr:WaitForChild("Metal").Value += metalGain

					for _, p in pairs(rock:GetChildren()) do
						if p:IsA("BasePart") then
							p.CanCollide = false
							local fadeOutTween = TweenService:Create(p, tweenInfo, { Transparency = 1 })
							fadeOutTween:Play()
						end
					end
					rock:FindFirstChild("Rock").CanTouch = false

					local part = ReplicatedStorage:WaitForChild("BillboardPart"):Clone()
					animateGuiState(plr, part, 1, "+" .. metalGain .. " Metal")

					task.wait(45)
					respawnMetalRock(rock)
				end
			end
		end
	end)

	rock:WaitForChild("Rock"):WaitForChild("Health").Changed:Connect(function()
		local ui = rock:WaitForChild("Rock"):FindFirstChild("gui")
		local health = rock:WaitForChild("Rock").Health
		if health.Value <= 0 then
			ui.Enabled = false
		else
			ui.name.Text = health.Value
		end
	end)
end