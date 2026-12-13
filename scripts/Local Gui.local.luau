local Tool = script.Parent;

function onKeyDown(key)
	Tool.Key.Value = Tool.Key.Value .. key
end

go = false
function onEquippedLocal(mouse)
	if mouse == nil then
		print("Mouse not found")
		return 
	end

	mouse.Icon = "rbxasset://textures\\GunCursor.png"

	Tool.Handle.BrickColor = game.Players:FindFirstChild(Tool.Parent.Name).TeamColor

	Tool.Key.Value = ""
	mouse.KeyDown:connect(onKeyDown)

	go = true
	while go do
		wait(0.02)
		Tool.Target.Value = mouse.Target
		Tool.Origin.Value = mouse.Origin.p
	end
end

function onUnequippedLocal(mouse)
	go = false
	wait(0.05)
	Tool.Target.Value = nil
	Tool.Origin.Value = Vector3.new(0, 0, 0)
end

Tool.Equipped:connect(onEquippedLocal)
Tool.Unequipped:connect(onUnequippedLocal)
