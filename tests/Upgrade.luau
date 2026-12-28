-- Luau | tests/Upgrade.luau | Roblox Studio client | Prism Blue v2.5–2.7 integration
return function(lib)
	local current,backup={},{}
	local storage={
		Name="Mock",
		Read=function(key) return current[key] end,
		Write=function(key,json) current[key]=json end,
		ReadBackup=function(key) return backup[key] end,
		SaveBackup=function(key,json) backup[key]=json end,
	}
	local win
	local function join()
		win=lib:CreateWindow({Title="Upgrade",ConfigStorage=storage,SilentLoad=true,ReduceMotion=true})
		local tab=win:CreatePage({Title="Demo"}):CreateTab({Title="Style"})
		local left=tab:CreateSection({Title="Left",Column=1})
		local right=tab:CreateSection({Title="Right",Column=2})
		local full=tab:CreateSection({Title="Both",FullWidth=true})
		local t=left:AddToggle({Name="Enabled",CurrentValue=false,Flag="enabled"})
		local v=left:AddSlider({Name="Volume",Range={0,20},Increment=.5,CurrentValue=2})
		local picker=right:AddColorPicker({Title="Tint",AllowAlpha=true,Alpha=.75})
		local seg=full:CreateSegmentedControl({Title="Mode",Items={"A","B"}})
		task.wait(.2)
		assert(full.Card.Size.X.Offset>=left.Card.Size.X.Offset,"full width")
		if right.Card.Position.X.Offset>left.Card.Position.X.Offset then
			assert(full.Card.Size.X.Offset>left.Card.Size.X.Offset*2,"column span")
		end
		for _,card in {left.Card,right.Card} do
			assert(full.Card.Position.Y.Offset>=card.Position.Y.Offset+card.Size.Y.Offset,"overlapping section")
		end
		return t,v,picker,seg,full
	end
	local ok,err=pcall(function()
		local t,v,picker,seg,s=join()
		local count=0
		local conn=t:OnChanged(function() count+=1 end)
		t:SetLocked(true)
		assert(not t:Toggle() and not t:GetValue(),"locked toggle")
		t:SetLocked(false)
		t:Toggle()
		task.wait()
		conn:Disconnect()
		t:SetValue(false)
		task.wait()
		assert(count==1,"listener lifecycle")
		local input=s:AddInput({Title="Number",Numeric=true})
		input:Set("42")
		input:Set("abc")
		assert(input:Get()=="42","numeric input")
		local bind=s:AddKeybind({Name="Hold",CurrentBind=Enum.KeyCode.H,Mode="Hold",Save=false})
		bind:_press(true)
		assert(bind:GetState(),"hold down")
		bind:_press(false)
		assert(not bind:GetState(),"hold release")
		local list=s:AddDropdown({Name="Type",Values={"x","y"},Default="x",AllowNull=true,Save=false})
		list:Refresh({"z"})
		assert(list:Get()==nil,"stale dropdown choice")
		list:Set("z")
		local badge=s:CreateStatusBadge({Title="Status",Text="Idle"})
		local progress=s:CreateProgressBar({Title="Completion",Max=10})
		task.wait(.15)
		badge:SetText("Ready")
		progress:Set(15)
		seg:Set("B")
		assert(progress:Get()==10 and badge:Get()=="Ready","dynamic status")
		v:Set(8.24)
		assert(v:Get()==8,"manual step")
		picker:SetAlpha(.25)
		win:SetTheme("Arctic")
		task.wait(.15)
		assert(win.Theme=="Arctic","theme switch")
		local dialog=win:Dialog({Title="Test",Description="Continue?",Buttons={"Cancel","OK"}})
		assert(dialog.Panel:FindFirstChild("Action2",true),"dialog actions")
		assert(dialog.Dismiss() and not dialog.Dismiss(),"dialog dismiss")
		local toast=win:Notify({Title="Ready",Type="Success",Icon="Star"})
		assert(win.Inbox[1].Icon=="Star","custom toast")
		toast.Dismiss()
		assert(win:SaveConfig("Base"))
		assert(win:DuplicateConfig("Base","Copy"))
		assert(win:SetAutoLoad("Copy"))
		assert(win:RenameConfig("Copy","Start"))
		assert(win:GetAutoLoad()=="Start" and #win:ListConfigs()==2,"rename autoload")
		assert(not win:DuplicateConfig("Start","Base"),"overwrote existing preset")
		assert(win:BackupConfig("Base"))
		v:Set(15)
		assert(win:SaveConfig("Base"))
		assert(win:RestoreBackup("Base",true) and v:Get()==8,"profile restore")
		v:Set(16)
		assert(win:FlushConfig())
		win:Destroy()
		local _,restored,color,mode=join()
		assert(restored:Get()==8 and mode:Get()=="B" and color:GetAlpha()==.25,"named autoload")
		assert(win:DeleteConfig("Start") and win:GetAutoLoad()==nil,"deleted autoload")
		restored:Set(12)
		assert(win:FlushConfig())
		restored:Set(14)
		assert(win:FlushConfig())
		win:Destroy()
		current.Upgrade="{"
		local _,recovered=join()
		assert(win:GetConfigStatus()=="Load failed","corrupt input accepted")
		assert(win:RecoverConfig(true) and recovered:Get()==12,"previous snapshot recovery")
	end)
	if win then win:Destroy() end
	assert(ok,err)
	return "PASS: controls, events, spanning sections, themes, dialogs, persistent profiles and recovery"
end
