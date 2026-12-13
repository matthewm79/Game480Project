local crystal = script.Parent
local health = crystal:WaitForChild("Health")
local crackDecal = game:GetService("ReplicatedStorage"):WaitForChild("CrystalCrackDecal")
local explosion = game:GetService("ReplicatedStorage"):WaitForChild("Explosion")
local explosionSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("ExplosionSound")
local debrisService = game:GetService("Debris")

local ui = crystal:WaitForChild("gui")

crystal.Touched:Connect(function(hit)
	if hit.Parent:FindFirstChild("Humanoid") and hit.Parent.Name == "Wolf" then
		local wolf = hit.Parent
		local humanoid = wolf:FindFirstChild("Humanoid")
		if humanoid and humanoid.Health > 0 then
			print("Sound")
			local ex = explosion:Clone()
			ex.Parent = wolf
			ex.Position = wolf.HumanoidRootPart.Position
			local sound = explosionSound:Clone()
			sound.Parent = crystal
			sound:Play()
			humanoid.Health = 0
			debrisService:AddItem(sound, 2)
			debrisService:AddItem(explosion, 2)
			health.Value -= 1
		end
	end
end)

health.Changed:Connect(function()
	if health.Value == 50 then
		local decal = crackDecal:Clone()
		decal.Parent = crystal
		decal.Face = "Left"
		local decal1 = crackDecal:Clone()
		decal1.Parent = crystal
		decal1.Face = "Right"
		local decal2 = crackDecal:Clone()
		decal2.Parent = crystal
		decal2.Face = "Front"
		local decal3 = crackDecal:Clone()
		decal3.Parent = crystal
		decal3.Face = "Back"
	
	elseif health.Value <= 0 then
		local ex = explosion:Clone()
		ex.BlastRadius = 10
		ex.Parent = crystal
		ex.Position = crystal.Position
		crystal.Anchored = false
		crystal:ApplyImpulse(Vector3.new(0, 10000, 0))
		local ex = explosion:Clone()
		ex.BlastRadius = 10
		ex.Parent = crystal
		ex.Position = crystal.Position
		task.wait(2)
		crystal:ApplyImpulse(Vector3.new(0, 25000, 0))
		local ex = explosion:Clone()
		ex.BlastRadius = 10
		ex.Parent = crystal
		ex.Position = crystal.Position
		task.wait(2)
		crystal:ApplyImpulse(Vector3.new(0, 50000, 0))
		local ex = explosion:Clone()
		ex.BlastRadius = 10
		ex.Parent = crystal
		ex.Position = crystal.Position
		task.wait(1)
		crystal.Transparency = 1
		
		local player = game:GetService("Players"):GetChildren()[1]
		player:Kick("You lost...")
	end

	ui:WaitForChild("name").Text = health.Value

end)

