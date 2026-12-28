-- Luau | Context.luau | Roblox client | Per-control secondary actions
local function attachContext(win,slot,c)
	if c.Kind=="Divider" or c.Options.ContextMenu==false or win.Options.ContextMenu==false then return end
	local function available()
		return not (win.Dead or win.Minimized or win.Flying or win.Floating or win.Modal or win.Settings or win.Binding
			or c.Destroyed or c.Hidden or c.Parent.Collapsed or c.Parent.Hidden)
			and slot.Parent and c.Slot==slot and slot.Visible
	end
	local function menu()
		if not available() then return end
		local o=c.Options
		local section=c.Parent
		local page=section.Parent.Parent
		local actions={}
		local function addAction(title,glyph,run)
			table.insert(actions,{Title=title,Icon=glyph,Run=run})
		end
		if not (c.Locked or c.Disabled or c.Loading) then
			if c.Kind=="Keybind" or (c.Kind=="Toggle" and o.Keybind~=false) then
				addAction("Assign keybind","Keyboard",function() c:CaptureKey() end)
			end
			if c.Initial~=nil or o.AllowNull then
				addAction("Reset to default","Reset",function() c:Reset() end)
			end
		end
		local description=o.Description or o.Tooltip or o.LockReason
		local subject=if o.Title and o.Title~="" then o.Title else c.Kind
		if description and description~="" then
			addAction("View description","Info",function() win:Dialog({Title=subject,Description=description}) end)
		end
		if type(setclipboard)=="function" and c.Value~=nil and o.Copyable~=false and not c.Locked then
			addAction("Copy value","Layers",function()
				local value=c:Get()
				local ok,result=pcall(function()
					if typeof(value)=="Color3" then value="#"..value:ToHex():upper()
					elseif type(value)=="table" then value=Http:JSONEncode(value) end
					return setclipboard(tostring(value))
				end)
				local copied=ok and result~=false
				win:Notify({Title=if copied then "Value copied" else "Clipboard unavailable",
					Type=if copied then "Success" else "Warning",Duration=2})
			end)
		end
		local function confirm(target,name)
			win:Dialog({Title="Reset "..name.."?",Description="Restore defaults for "..target.Options.Title.."?",
				Buttons={{Title="Cancel"},{Title="Reset",Callback=function() target:Reset() end}}})
		end
		addAction("Reset section","Controls",function() confirm(section,"section") end)
		addAction("Reset page","Dashboard",function() confirm(page,"page") end)
		local stride=if Input.TouchEnabled then 44 else 36
		local pane,w,h=win:_float(slot,258,48+stride*#actions,subject)
		local body=scroll(pane)
		body.Name="ContextActions"
		place(body,8,39,w-16,h-45)
		body.CanvasSize=px(0,stride*#actions)
		for i,action in actions do
			local button=box(body,0,(i-1)*stride,w-21,stride-2,nil,6,function()
				if win.Floating~=pane.Parent or not pane.Parent or c.Destroyed then return end
				win:_dismiss()
				safeCall(action.Run)
			end)
			button.Name=action.Title
			icon(button,action.Icon,7,0,22,stride-2,dim)
			label(button,action.Title,37,0,w-63,stride-2,ink,13)
			feedback(win,button)
		end
	end
	local changed,release
	local function cancel()
		if changed then changed:Disconnect() changed=nil end
	end
	slot.Destroying:Connect(function()
		cancel()
		if release then release:Disconnect() release=nil end
	end)
	slot.InputBegan:Connect(function(input)
		if release or not available() then return end
		if input.UserInputType==Enum.UserInputType.MouseButton2 then menu() return end
		if input.UserInputType~=Enum.UserInputType.Touch then return end
		if changed then cancel() return end
		local origin=input.Position
		local start=slot.AbsolutePosition
		local function moved()
			return (input.Position-origin).Magnitude>9 or (slot.AbsolutePosition-start).Magnitude>5
		end
		changed=input.Changed:Connect(function()
			if moved() or input.UserInputState==Enum.UserInputState.End or input.UserInputState==Enum.UserInputState.Cancel then cancel() end
		end)
		local owner=changed
		task.delay(.52,function()
			if owner~=changed then return end
			cancel()
			if moved() or not available() or Input:GetFocusedTextBox() or win.Drag then return end
			-- Suppress Activated on the held button until this gesture has ended.
			local enabled=slot.Interactable
			slot.Interactable=false
			release=input.Changed:Connect(function()
				if not release then return end
				if input.UserInputState~=Enum.UserInputState.End and input.UserInputState~=Enum.UserInputState.Cancel then return end
				release:Disconnect()
				release=nil
				task.defer(function() if slot.Parent then slot.Interactable=enabled end end)
			end)
			menu()
		end)
	end)
end
