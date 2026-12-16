local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local sound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("BerrySquishSound")

local tool = script.Parent
local db = false

local fadeInInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function showHealPopup(player: Player, val: string)
	if not player or not player.Character then
		return
	end

	local hrp = player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local template = ReplicatedStorage:FindFirstChild("BillboardPart")
	if not template or not template:IsA("BasePart") then
		return
	end

	local part = template:Clone()
	Debris:AddItem(part, 1.2)
	sound:Play()

	local surfaceGui = part:FindFirstChild("CollectGui")
	local mainFrame = surfaceGui and surfaceGui:FindFirstChild("MainFrame")
	local uiScale = mainFrame and mainFrame:FindFirstChild("UIScale")
	if not surfaceGui or not mainFrame or not uiScale or not uiScale:IsA("UIScale") then
		part:Destroy()
		return
	end

	local textLabel = mainFrame:FindFirstChild("TextLabel")
	if textLabel and textLabel:IsA("TextLabel") then
		textLabel.TextColor3 = Color3.fromRGB(255, 60, 60)
		textLabel.Text = val
	end

	if surfaceGui:IsA("BillboardGui") or surfaceGui:IsA("SurfaceGui") then
		surfaceGui.StudsOffset = Vector3.new(0, math.random(-1.5, 1.5) * 0.5, 0)
	end

	part.Position = hrp.Position
	part.Parent = workspace

	local scaleTween = TweenService:Create(uiScale, fadeInInfo, {
		Scale = 1,
	})
	scaleTween:Play()
	scaleTween.Completed:Wait()
	part:Destroy()
end

tool.Activated:Connect(function()
	if db then
		return
	end

	local character = tool.Parent
	if not character then
		return
	end

	local hum = character:FindFirstChildOfClass("Humanoid")
	local player = Players:GetPlayerFromCharacter(character)

	if hum and hum.Health > 0 and player then
		db = true
		hum.Health += 10

		for _, descendant in ipairs(tool:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Transparency = 1
			end
		end

		showHealPopup(player, "+10 HP")
		tool:Destroy()
	end
end)