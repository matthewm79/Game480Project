local Sounds = game:GetService("SoundService"):WaitForChild("Sounds")
local deathSound = Sounds:WaitForChild("player Death sound")
local heartbeat = Sounds:WaitForChild("low health heartbeat")
local hurtSound = Sounds:WaitForChild("Undertale hurt sound")
local humanoid = script.Parent:WaitForChild("Humanoid")
local lastHealth = humanoid.Health

humanoid.HealthChanged:Connect(function(health)
	if health < lastHealth and health > 0 then hurtSound:Play() end
	lastHealth = health
	if health > 0 and health <= humanoid.MaxHealth * 0.25 then
		if not heartbeat.IsPlaying then heartbeat:Play() end
	else
		heartbeat:Stop()
	end
end)

humanoid.Died:Connect(function()
	heartbeat:Stop()
	deathSound:Play()
end)