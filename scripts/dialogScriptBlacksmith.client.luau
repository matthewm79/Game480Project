-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local upgradeSwordFunction = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("UpgradeSwordFunction")
local getSwordValue = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GetSwordValue")

--modules
local DialogModule = require(ReplicatedStorage.DialogModule)

--references
local player = game.Players.LocalPlayer
local npc = script.Parent -- Reference to the NPC model
local npcGui = npc:WaitForChild("Head"):WaitForChild("gui")
local prompt = npc:WaitForChild("modelBlacksmith"):WaitForChild("ProximityPrompt")

local dialogObject = DialogModule.new("Blacksmith", npc, prompt)
dialogObject:addDialog("Hey there!", {"Hello!", "Bye."})
dialogObject:addDialog("Would you like a weapon upgrade?", {"Yes!", "No."})
dialogObject:addDialog("That will be 100 coins.", {"Ok.", "Nevermind."})
dialogObject:addDialog("That will be 250 coins.", {"Ok.", "Nevermind."})

local swordLevel = getSwordValue:InvokeServer()

--

-- what happens when triggered
prompt.Triggered:Connect(function(player)
	dialogObject:triggerDialog(player, 1)
end)

-- logic to go through dialogs
dialogObject.responded:Connect(function(responseNum, dialogNum)
	swordLevel = getSwordValue:InvokeServer()
	if dialogNum == 1 then
		if responseNum == 1 then
			if swordLevel == 3 then
				dialogObject:hideGui("I cannot upgrade your weapon any further.")
			else
				dialogObject:triggerDialog(player, 2)
			end
			
		end
		if responseNum == 2 then
			dialogObject:hideGui("Goodbye...")
		end
	end
	if dialogNum == 2 then
		if responseNum == 1 then
			if swordLevel == 1 then
				dialogObject:triggerDialog(player, 3)
			end
			if swordLevel == 2 then
				dialogObject:triggerDialog(player, 4)
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Goodbye...")
		end
	end
	if dialogNum == 3 then
		if responseNum == 1 then
			swordLevel = getSwordValue:InvokeServer()
			
			if swordLevel == 1 then
				-- Invoke the server and wait for the success boolean and message
				local success, message = upgradeSwordFunction:InvokeServer()
				if success then
					dialogObject:hideGui(message or "Upgrade successful!")
				else
					dialogObject:hideGui(message or "You don't have enough coins!")
				end
			
			elseif swordLevel == 2 then
				-- Invoke the server and wait for the success boolean and message
				local success, message = upgradeSwordFunction:InvokeServer()

				if success then
					dialogObject:hideGui(message or "Upgrade successful!")
				else
					dialogObject:hideGui(message or "You don't have enough coins!")
				end
			else
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 4 then
		if responseNum == 1 then
			swordLevel = getSwordValue:InvokeServer()

			if swordLevel == 1 then
				-- Invoke the server and wait for the success boolean and message
				local success, message = upgradeSwordFunction:InvokeServer()
				if success then
					dialogObject:hideGui(message or "Upgrade successful!")
				else
					dialogObject:hideGui(message or "You don't have enough coins!")
				end

			elseif swordLevel == 2 then
				-- Invoke the server and wait for the success boolean and message
				local success, message = upgradeSwordFunction:InvokeServer()

				if success then
					dialogObject:hideGui(message or "Upgrade successful!")
				else
					dialogObject:hideGui(message or "You don't have enough coins!")
				end
			else
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
end)