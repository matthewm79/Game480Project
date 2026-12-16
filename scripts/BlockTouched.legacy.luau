local block = script.Parent
local breakSound = game:GetService("SoundService"):WaitForChild("Sounds"):WaitForChild("BlockBreak")
local debris = game:GetService("Debris")

local MAX_HEALTH_BY_MATERIAL: { [Enum.Material]: number } = {
	[Enum.Material.WoodPlanks] = 1,
	[Enum.Material.Slate] = 3,
	[Enum.Material.Metal] = 5,
}

local DEFAULT_HEALTH = 1
local TICK_INTERVAL = 2

local health = MAX_HEALTH_BY_MATERIAL[block.Material] or DEFAULT_HEALTH
local isDestroyed = false

local touchingPartsByWolf: { [Model]: { [BasePart]: boolean } } = {}

local activeLoops: { [Model]: boolean } = {}

local function getWolfModel(hit: BasePart): Model?
	if not hit.Parent then
		return nil
	end

	local ancestor = hit:FindFirstAncestor("Wolf")
	if ancestor and ancestor:IsA("Model") then
		return ancestor
	end

	if hit.Parent:IsA("Model") and hit.Parent.Name == "Wolf" then
		return hit.Parent
	end

	return nil
end

local function hasTouchingParts(wolf: Model): boolean
	local partsMap = touchingPartsByWolf[wolf]
	if not partsMap then
		return false
	end

	for part in pairs(partsMap) do
		if part.Parent and block.Parent then
			return true
		else
			partsMap[part] = nil
		end
	end

	return false
end

local function playBreakSound()
	local sound = breakSound:Clone()
	sound.Parent = block.Parent and block or workspace
	sound:Play()
	debris:AddItem(sound, 2)
end

local function applyDamage(amount: number)
	if isDestroyed then
		return
	end

	health -= amount
	playBreakSound()

	if health <= 0 then
		isDestroyed = true
		table.clear(touchingPartsByWolf)
		table.clear(activeLoops)
		block:Destroy()
	end
end

local function startWolfDamageLoop(wolf: Model)
	if activeLoops[wolf] or isDestroyed then
		return
	end

	activeLoops[wolf] = true

	task.spawn(function()
		while not isDestroyed and activeLoops[wolf] and hasTouchingParts(wolf) do
			applyDamage(1)
			if isDestroyed then
				break
			end

			task.wait(TICK_INTERVAL)
		end

		activeLoops[wolf] = nil
	end)
end

block.Touched:Connect(function(hit: BasePart)
	if isDestroyed or not hit:IsA("BasePart") then
		return
	end

	local wolf = getWolfModel(hit)
	if not wolf then
		return
	end

	local partsMap = touchingPartsByWolf[wolf]
	if not partsMap then
		partsMap = {}
		touchingPartsByWolf[wolf] = partsMap
	end

	partsMap[hit] = true
	startWolfDamageLoop(wolf)
end)

block.TouchEnded:Connect(function(hit: BasePart)
	if isDestroyed or not hit:IsA("BasePart") then
		return
	end

	local wolf = getWolfModel(hit)
	if not wolf then
		return
	end

	local partsMap = touchingPartsByWolf[wolf]
	if partsMap then
		partsMap[hit] = nil
		if not hasTouchingParts(wolf) then
			touchingPartsByWolf[wolf] = nil
			activeLoops[wolf] = nil
		end
	end
end)

block.Destroying:Connect(function()
	isDestroyed = true
	table.clear(touchingPartsByWolf)
	table.clear(activeLoops)
end)