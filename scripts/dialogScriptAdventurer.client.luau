-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local upgradeFunction = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("UpgradeCreatureFunction")
local getCreatureValue = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("GetCreatureValue")
--modules
local DialogModule = require(ReplicatedStorage.DialogModule1)

--references
local player = game.Players.LocalPlayer
local npc = script.Parent -- Reference to the NPC model
local npcGui = npc:WaitForChild("Head"):WaitForChild("gui")
local prompt = npc:WaitForChild("modelAdventurer"):WaitForChild("ProximityPrompt")

local dialogObject = DialogModule.new("Adventurer", npc, prompt)
dialogObject:addDialog("Hello!", {"Hi!", "Bye."})
dialogObject:addDialog("Would you like to upgrade a creature?", {"Yes!", "No."})
dialogObject:addDialog("Which pet would you like to upgrade?", {"Beaver.", "Gem.", "Frog.", "Ghost.", "Nevermind."})

dialogObject:addDialog("The Beaver upgrade will cost 100 coins and a BeaverCrystal.", {"Ok.", "Nevermind."})
dialogObject:addDialog("The Beaver upgrade will cost 250 coins and a BeaverCrystal.", {"Ok.", "Nevermind."})

dialogObject:addDialog("The GemGuy upgrade will cost 100 coins and a GemGuyCrystal.", {"Ok.", "Nevermind."})
dialogObject:addDialog("The GemGuy upgrade will cost 250 coins and a GemGuyCrystal.", {"Ok.", "Nevermind."})

dialogObject:addDialog("The Frog upgrade will cost 100 coins and a FrogCrystal.", {"Ok.", "Nevermind."})
dialogObject:addDialog("The Frog upgrade will cost 250 coins and a FrogCrystal.", {"Ok.", "Nevermind."})

dialogObject:addDialog("The Ghost upgrade will cost 100 coins and a GhostCrystal.", {"Ok.", "Nevermind."})
dialogObject:addDialog("The Ghost upgrade will cost 250 coins and a GhostCrystal.", {"Ok.", "Nevermind."})


--
local creatureVal = nil


-- what happens when triggered
prompt.Triggered:Connect(function(player)
	dialogObject:triggerDialog(player, 1)
end)

-- logic to go through dialogs
dialogObject.responded:Connect(function(responseNum, dialogNum)
	if dialogNum == 1 then
		if responseNum == 1 then
			dialogObject:triggerDialog(player, 2)
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 2 then
		if responseNum == 1 then
			dialogObject:triggerDialog(player, 3)
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 3 then
		if responseNum == 1 then
			creatureVal = getCreatureValue:InvokeServer("Beaver")
			if creatureVal == 0 then
				dialogObject:triggerDialog(player, 4)
			elseif creatureVal == 1 then
				dialogObject:triggerDialog(player, 5)
			elseif creatureVal == 2 then
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			else
				dialogObject:hideGui("You may not own a Beaver creature yet...")
			end
		end
		if responseNum == 2 then
			creatureVal = getCreatureValue:InvokeServer("GemGuy")
			if creatureVal == 0 then
				dialogObject:triggerDialog(player, 6)
			elseif creatureVal == 1 then
				dialogObject:triggerDialog(player, 7)
			elseif creatureVal == 2 then
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			else
				dialogObject:hideGui("You may not own a Gem creature yet...")
			end
		end
		if responseNum == 3 then
			creatureVal = getCreatureValue:InvokeServer("Frog")
			if creatureVal == 0 then
				dialogObject:triggerDialog(player, 8)
			elseif creatureVal == 1 then
				dialogObject:triggerDialog(player, 9)
			elseif creatureVal == 2 then
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			else
				dialogObject:hideGui("You may not own a Frog creature yet...")
			end
		end
		if responseNum == 4 then
			creatureVal = getCreatureValue:InvokeServer("Ghost")
			if creatureVal == 0 then
				dialogObject:triggerDialog(player, 10)
			elseif creatureVal == 1 then
				dialogObject:triggerDialog(player, 11)
			elseif creatureVal == 2 then
				dialogObject:hideGui("You have the max upgrade. Goodbye!")
			else
				dialogObject:hideGui("You may not own a Ghost creature yet...")
			end
		end
		if responseNum == 5 then
			dialogObject:hideGui("Oh ok.")
		end
		
	end
	if dialogNum == 4 then
		if responseNum == 1 then
			local success, message = upgradeFunction:InvokeServer("Beaver", "beaver")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 5 then
		if responseNum == 1 then
			local success, message = upgradeFunction:InvokeServer("Beaver", "beaver")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 6 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("GemGuy")
			local success, message = upgradeFunction:InvokeServer("GemGuy", "gemGuy")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 7 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("GemGuy")
			local success, message = upgradeFunction:InvokeServer("GemGuy", "gemGuy")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 8 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("Frog")
			local success, message = upgradeFunction:InvokeServer("Frog", "frog")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 9 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("Frog")
			local success, message = upgradeFunction:InvokeServer("Frog", "frog")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 10 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("Ghost")
			local success, message = upgradeFunction:InvokeServer("Ghost", "ghost")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
	if dialogNum == 11 then
		if responseNum == 1 then
			getCreatureValue:InvokeServer("Ghost")
			local success, message = upgradeFunction:InvokeServer("Ghost", "ghost")
			if success then
				dialogObject:hideGui(message or "Upgrade successful!")
			else
				dialogObject:hideGui(message or "You don't have enough coins!")
			end
		end
		if responseNum == 2 then
			dialogObject:hideGui("Oh ok.")
		end
	end
end)