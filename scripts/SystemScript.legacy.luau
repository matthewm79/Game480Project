local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local DAY_TIME = 12
local NIGHT_TIME = 0
local dayTimeSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("DayTimeTransitionSound")
local windSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("DayTimeWindSound")
local nightSound = game:GetService("SoundService").Sounds:WaitForChild("night transition")
local hordeMusic = game:GetService("SoundService").Sounds:WaitForChild("night time horde music")
local dayMusic = game:GetService("SoundService").Sounds:WaitForChild("High Chords")
local numNight = 0
local guiEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("UpdateGui")
local upgradeCreatureFunction = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("UpgradeCreatureFunction")

local updateClockEvent = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("ClockUpdateEvent")

local upgradeSwordFunction = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("UpgradeSwordFunction")
local getSwordValue = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GetSwordValue")

local getCreatureValue = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GetCreatureValue")
local debris = game:GetService("Debris")

local isDay = Instance.new("BoolValue")
isDay.Name = "isDay"
isDay.Value = true
isDay.Parent = workspace

game:GetService("Players").PlayerAdded:Connect(function(player)
	local swordLevel = Instance.new("NumberValue")
	swordLevel.Name = "SwordLevel"
	swordLevel.Value = 1
	swordLevel.Parent = player
	
	local coins = Instance.new("NumberValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = player
	
	local wood = Instance.new("NumberValue")
	wood.Name = "Wood"
	wood.Value = 0
	wood.Parent = player
	
	local stone = Instance.new("NumberValue")
	stone.Name = "Stone"
	stone.Value = 0
	stone.Parent = player
	
	local metal = Instance.new("NumberValue")
	metal.Name = "Metal"
	metal.Value = 0
	metal.Parent = player
	
	while true do
		main(player)
	end
	
end)

getSwordValue.OnServerInvoke = function(player)
	return player:WaitForChild("SwordLevel").Value
end

getCreatureValue.OnServerInvoke = function(player, creatureName)
	local creatureVal = player:FindFirstChild(creatureName)
	if creatureVal then
		return creatureVal.Value
	else
		return 7
	end
end

upgradeCreatureFunction.OnServerInvoke = function(player, creatureName, meshName)
	local coins = player:FindFirstChild("Coins")
	local creatureVal = player:FindFirstChild(creatureName)
	local crystal = player.Backpack:FindFirstChild(creatureName .. "Crystal") or player.Character:FindFirstChild(creatureName .. "Crystal")

	if not coins or not creatureVal or not crystal then
		return false, "Make sure you have an upgrade crystal and enough coins."
	end

	if creatureVal.Value == 0 and coins.Value >= 100 then
		coins.Value -= 100

		if creatureName ~= "Ghost" then
			local podiumFolder = workspace:FindFirstChild("TamedCreatures")
				and workspace.TamedCreatures:FindFirstChild(creatureName .. "Podium")
			if podiumFolder then
				local oldCreature = podiumFolder:FindFirstChild(meshName .. "One")
				local newCreature = podiumFolder:FindFirstChild(meshName .. "Two")
				if oldCreature and oldCreature:IsA("BasePart") then oldCreature.Transparency = 1 end
				if newCreature and newCreature:IsA("BasePart") then newCreature.Transparency = 0 end
				local ui = podiumFolder:FindFirstChild(creatureName.. "PodiumPart"):FindFirstChild("gui2"):FindFirstChild("name")
				ui.Text = "Level 2"
			end
		end

		creatureVal.Value += 1
		
		if creatureName == "Ghost" then
			local char = player.Character
			if char then
				local humanoid = char:FindFirstChild("Humanoid")
				humanoid.WalkSpeed += 4
				humanoid.JumpPower += 25
			end
		end
		crystal:Destroy()
		game:GetService("SoundService").Sounds.Upgradee:Play()
		return true, "Creature upgraded successfully!"

	elseif creatureVal.Value == 1 and coins.Value >= 250 then
		coins.Value -= 250

		if creatureName ~= "Ghost" then
			local podiumFolder = workspace:FindFirstChild("TamedCreatures")
				and workspace.TamedCreatures:FindFirstChild(creatureName .. "Podium")
			if podiumFolder then
				local oldCreature = podiumFolder:FindFirstChild(meshName .. "Two")
				local newCreature = podiumFolder:FindFirstChild(meshName .. "Three")
				if oldCreature and oldCreature:IsA("BasePart") then oldCreature.Transparency = 1 end
				if newCreature and newCreature:IsA("BasePart") then newCreature.Transparency = 0 end
				local ui = podiumFolder:FindFirstChild(creatureName.. "PodiumPart"):FindFirstChild("gui2"):FindFirstChild("name")
				ui.Text = "Level 3"
			end
		end

		creatureVal.Value += 1
		
		if creatureName == "Ghost" then
			local char = player.Character
			if char then
				local humanoid = char:FindFirstChild("Humanoid")
				humanoid.MaxHealth = 200
				humanoid.Health = 200
			end
		end
		crystal:Destroy()
		game:GetService("SoundService").Sounds.Upgradee:Play()
		return true, "Creature upgraded successfully!"
	else
		game:GetService("SoundService").Sounds.ErrorBuzz:Play()
		return false, "Not enough coins or max level reached!"
	end
end

upgradeSwordFunction.OnServerInvoke = function(player)
	local coins = player:FindFirstChild("Coins")
	local swordLevelVal = player:FindFirstChild("SwordLevel") -- adjust to wherever your sword level value is stored

	if not coins or not swordLevelVal then 
		game:GetService("SoundService").Sounds.ErrorBuzz:Play()
		return false, "Error processing data." 
	end

	-- Check if player has enough money (e.g., 100 coins)
	if swordLevelVal.Value == 1 and coins.Value >= 100 then
		coins.Value = coins.Value - 100

		player:FindFirstChild("Backpack").ClassicSword1:Destroy()
		local newSword = ReplicatedStorage:WaitForChild("ClassicSword2"):Clone()
		newSword.Parent = player:FindFirstChild("Backpack")
		
		swordLevelVal.Value = swordLevelVal.Value + 1
		--print("RAn")
		game:GetService("SoundService").Sounds.Upgradee:Play()
		return true, "Weapon upgraded successfully!"
	
	elseif swordLevelVal.Value == 2 and coins.Value >= 250 then
		coins.Value = coins.Value - 250

		player:FindFirstChild("Backpack").ClassicSword2:Destroy()
		local newSword = ReplicatedStorage:WaitForChild("ClassicSword3"):Clone()
		newSword.Parent = player:FindFirstChild("Backpack")
		
		swordLevelVal.Value = swordLevelVal.Value + 1
		game:GetService("SoundService").Sounds.Upgradee:Play()
		return true, "Weapon upgraded successfully!"
	else
		game:GetService("SoundService").Sounds.ErrorBuzz:Play()
		return false, "Not enough coins!"
	end
end

function spawnHorde(numWaves, numEnemiesPerWave)
	--[[while num waves left is not 0 then spawn a wave at a time and wait until
	a limited number of enemies are left in each wave before spawning another wave of enemies
	]]
	local spawnFolder = workspace:WaitForChild("HordeSpawn")
	local enemiesFolder = workspace:WaitForChild("Enemies")
	while numWaves > 0 do
		for i = 1, numEnemiesPerWave do
			local zombie = game:GetService("ReplicatedStorage"):WaitForChild("Wolf"):Clone()
			zombie:PivotTo(spawnFolder:GetChildren()[math.random(1, #spawnFolder:GetChildren())].CFrame + Vector3.new(0, 5, 0))
			zombie.Parent = enemiesFolder
			debris:AddItem(zombie, 90)
		end
		numWaves = numWaves - 1
		while #enemiesFolder:GetChildren() > 0 do
			task.wait(1)
		end
	end
	
	
end


function startDay(plr)
	isDay.Value = true
	hordeMusic:Stop()

	local transitionDuration = 5

	local tweenInfo = TweenInfo.new(
		transitionDuration, 
		Enum.EasingStyle.Linear, 
		Enum.EasingDirection.Out
	)

	local dayTween = TweenService:Create(lighting, tweenInfo, {ClockTime = DAY_TIME})

	dayTween:Play()
	dayTimeSound:Play()
	dayTween.Completed:Wait()
	windSound:Play()
	hordeMusic:Stop()
	dayMusic:Play()
	
	spawnDayTimeCreatures(plr)
	
	local ss = game:GetService("SoundService"):WaitForChild("Sounds")
	for i = 1, 10 do
		updateClockEvent:FireAllClients(i)
		ss:FindFirstChild("ClockTickSound"):Play()
		task.wait(30)
	end
end


function startNight()
	isDay.Value = false
	updateClockEvent:FireAllClients("NightTime")
	if #workspace:FindFirstChild("FriendlyCreatures"):GetChildren() > 0 then
		for _, child in pairs(workspace:FindFirstChild("FriendlyCreatures"):GetChildren()) do
			child:Destroy()
		end
	end
	
	guiEvent:FireAllClients("night")
	if windSound.IsPlaying then
		windSound:Stop()
	end

	local transitionDuration = 5

	local tweenInfo = TweenInfo.new(
		transitionDuration, 
		Enum.EasingStyle.Linear, 
		Enum.EasingDirection.Out
	)

	local nightTween = TweenService:Create(lighting, tweenInfo, {ClockTime = NIGHT_TIME})

	nightTween:Play()
	nightSound:Play()
	nightTween.Completed:Wait()
	hordeMusic:Play()
	dayMusic:Stop()
end


function spawnDayTimeCreatures(plr)
	local spawnFolder = workspace:WaitForChild("FriendlySpawn")
	local creatureFolder = workspace:WaitForChild("FriendlyCreatures")
	local ghostSpawn = spawnFolder:WaitForChild("GhostSpawnFolder")
	local beaverSpawn = spawnFolder:WaitForChild("BeaverSpawnFolder")
	local gemGuySpawn = spawnFolder:WaitForChild("GemSpawnFolder")
	local frogSpawn = spawnFolder:WaitForChild("FrogSpawnFolder")
	
	for _, part in pairs(ghostSpawn:GetChildren()) do
		local ghost = game:GetService("ReplicatedStorage"):WaitForChild("Creatures"):WaitForChild("Ghost1"):Clone()
		ghost:PivotTo(part.CFrame + Vector3.new(0, 5, 0))
		ghost.Parent = creatureFolder
	end
	
	for _, part in pairs(beaverSpawn:GetChildren()) do
		local beaver = game:GetService("ReplicatedStorage"):WaitForChild("Creatures"):WaitForChild("Beaver1"):Clone()
		beaver:PivotTo(part.CFrame + Vector3.new(0, 5, 0))
		beaver.Parent = creatureFolder
	end
	
	for _, part in pairs(gemGuySpawn:GetChildren()) do
		local gemGuy = game:GetService("ReplicatedStorage"):WaitForChild("Creatures"):WaitForChild("GemGuy1"):Clone()
		gemGuy:PivotTo(part.CFrame + Vector3.new(0, 5, 0))
		gemGuy.Parent = creatureFolder
	end
	
	
	for _, part in pairs(frogSpawn:GetChildren()) do
		local frog = game:GetService("ReplicatedStorage"):WaitForChild("Creatures"):WaitForChild("Frog1"):Clone()
		frog:PivotTo(part.CFrame + Vector3.new(0, 5, 0))
		frog.Parent = creatureFolder
	end
end

function main(plr)
	
	local numWave = math.min(5, math.floor((numNight + 1) / 2))
	local numEnemy = math.max(2, math.floor(1.5 + numNight * 0.75 + numWave * 0.5))
	task.wait(3)
	startDay(plr)
	
	--guiEvent:FireAllClients("wait")
	print("ran")
	startNight()
	spawnHorde(numWave, numEnemy)
	hordeMusic:Stop()
	game:GetService("SoundService").Sounds.NightSurvived:Play()
	numNight += 1
	print("END")
	guiEvent:FireAllClients("day")
	
end

