local Debris = game:GetService("Debris")
local SimplePath = require(script.SimplePath)

local Character = script.Parent
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local growl = game:GetService("SoundService").Sounds["Dinosaur growl"]:Clone()
growl.Parent = HumanoidRootPart
task.delay(math.random() * 2, function() growl:Play() end)

local AgentParameters = {	
	Costs = {		
		Water = 50,  -- We don't like water!
	}
}
local Path = SimplePath.new(Character, AgentParameters)
Path.Visualize = false

local hDB = false
Humanoid.Died:Connect(function()
	local s = game:GetService("SoundService").Sounds["animal death"]:Clone()
	s.Parent = HumanoidRootPart
	s:Play()
	Debris:AddItem(s, 3)
	print("Coins")
	if Humanoid.Health <= 0 and hDB == false then
		hDB = true
		print("inside")
		local plr = game:GetService("Players"):GetChildren()[1]
		plr.Coins.Value += 15
	end
	hDB = false
end)

local DISTANCE = 350
local DAMAGE = 15
local SCAN_RADIUS_MIN = 50
local SCAN_RADIUS_MAX = 200
local AGRO_DISTANCE = 150
local DELAY_MIN = 10
local DELAY_MAX = 30

local CurrentTarget = nil
local LastPosition = nil
local IsWandering = false

function GetRandomOffset()
	local ScanRadius = math.random(SCAN_RADIUS_MIN, SCAN_RADIUS_MAX)
	return Vector3.new(ScanRadius * math.random(-1,1), 0, ScanRadius * math.random(-1,1))
end

function GetRandomPoint()
	local Position = Vector3.new(HumanoidRootPart.Position.X, 300, HumanoidRootPart.Position.Z) + GetRandomOffset()
	local Direction = CFrame.new(Position).UpVector * -500 

	local Params = RaycastParams.new()
	Params.IgnoreWater = false

	local Result = workspace:Raycast(Position, Direction, Params)

	if Result and Result.Instance and Result.Material ~= Enum.Material.Water then
		return Result
	end

	return false
end

local function EvaluateTargetCandidate(candidateModel, currentBestDist, currentTarget, currentTargetHum)
	if not candidateModel or candidateModel == Character then
		return currentBestDist, currentTarget, currentTargetHum
	end

	local targetHum = candidateModel:FindFirstChildOfClass("Humanoid")
	local targetHRP = candidateModel:FindFirstChild("HumanoidRootPart")

	if targetHum and targetHum.Health > 0 and targetHRP then
		local d = (targetHRP.Position - HumanoidRootPart.Position).Magnitude
		if d <= currentBestDist then
			return d, targetHRP, targetHum
		end
	end

	return currentBestDist, currentTarget, currentTargetHum
end

function GetNearestTarget()
	local bestDist = AGRO_DISTANCE
	local bestTarget = nil
	local bestTargetHum = nil

	-- 1. Check all players in the game
	for _, player in ipairs(game.Players:GetPlayers()) do
		if player.Character then
			bestDist, bestTarget, bestTargetHum = EvaluateTargetCandidate(
				player.Character,
				bestDist,
				bestTarget,
				bestTargetHum
			)
		end
	end

	-- 2. Check the BaseCrystal's "target" character
	local baseCrystal = workspace:FindFirstChild("BaseCrystal")
	local crystalTarget = baseCrystal and baseCrystal:FindFirstChild("target")
	if crystalTarget then
		bestDist, bestTarget, bestTargetHum = EvaluateTargetCandidate(
			crystalTarget,
			bestDist,
			bestTarget,
			bestTargetHum
		)
	end

	return bestTarget, bestTargetHum, bestDist
end

function StateChanged(oldState, newState)
	if newState == Enum.HumanoidStateType.Seated then
		local Seat = Humanoid.SeatPart
		if Seat then
			local SeatWeld = Seat:FindFirstChild("SeatWeld")
			if SeatWeld then Debris:AddItem(SeatWeld, 0) end			
		end
		Humanoid.Sit = false
		Humanoid.Jump = true
	elseif newState == Enum.HumanoidStateType.Swimming then
		Humanoid.Jump = true
	end
end

Humanoid.StateChanged:Connect(StateChanged)

local SameRequests = 0
local LastRequest = nil

function RunTo(goal, waitForStop)
	if LastRequest == goal then		
		if SameRequests >= 5 then
			return false
		else
			SameRequests += 1
		end		
	else
		LastRequest = goal
		SameRequests = 0
	end		

	Path.Blocked:Connect(function()
		Path:Run(goal)				
	end)

	Path:Run(goal)

	if waitForStop then
		repeat game["Run Service"].Heartbeat:Wait() until Path._status == SimplePath.StatusType.Idle		
	end

	return true	
end

local db = false

function onTouch(hit)
	local char = hit.Parent
	if char and char ~= script.Parent and Humanoid.Health > 0 and not string.find(string.lower(char.Name),"zombie") then
		local hum = char:FindFirstChild("Humanoid")
		if hum and not db then
			db = true
			hum:TakeDamage(DAMAGE)
			wait(0.8)
			db = false
		end		
	end
end

while Humanoid and Humanoid.Health > 0 do	
	local NewTarget, TargetHumanoid, Distance = GetNearestTarget()	

	if CurrentTarget ~= NewTarget then
		if NewTarget == nil then
			if Path._status ~= SimplePath.StatusType.Idle then Path:Stop() end					
		end	
		CurrentTarget = NewTarget
		LastPosition = nil
	end	

	if CurrentTarget then	
		if CurrentTarget.Position ~= LastPosition or Path._status == SimplePath.StatusType.Idle then
			LastPosition = CurrentTarget.Position				
			RunTo(LastPosition)
		end
	elseif not IsWandering then		
		IsWandering = true			

		local RaycastResult	repeat RaycastResult = GetRandomPoint() task.wait() until RaycastResult
		local Goal = RaycastResult.Position
		
		task.spawn(function()
			RunTo(Goal, true)
			task.wait(math.random(DELAY_MIN, DELAY_MAX))
			IsWandering = false
		end)
	end

	task.wait()
end

Path:Destroy()
Debris:AddItem(Character, 2)