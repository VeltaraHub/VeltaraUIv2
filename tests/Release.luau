-- Luau | tests/Release.luau | Roblox Studio client | Prism Blue v3 integration
return function(lib)
	local saved={}
	local w=lib:CreateWindow({Title="Release",ReduceMotion=true,ConfigStorage={
		Name="Fixture",Read=function(k) return saved[k] end,Write=function(k,v) saved[k]=v end,
	}})
	local ok,err=pcall(function()
		local page=w:CreatePage({Title="Lab"})
		local tab=page:CreateTab({Title="Controls"})
		local left=tab:CreateSection({Title="Inputs"})
		local right=tab:CreateSection({Title="Options"})
		local styles={}
		for _,style in {"Classic","Fill","Ticks","Center","Minimal"} do
			styles[style]=left:CreateSlider({Title=style,Style=style,Min=-10,Max=10,Step=.5,Default=1})
		end
		local range=left:CreateRangeSlider({Title="Span",Min=0,Max=10,Step=.5,Default={2,6},Flag="range"})
		local check=right:CreateCheckbox({Title="Extra",Flag="extra"})
		local step=right:CreateNumberStepper({Title="Amount",Min=0,Max=10,Step=2,Flag="amount"})
		local choice=right:CreateRadioGroup({Title="Mode",Items={"A","B"},Flag="mode"})
		local toggle=right:CreateToggle({Title="Unique beacon",Flag="beacon"})
		local bind=right:CreateKeybind({Title="Press",Default=Enum.KeyCode.G})
		local items={}
		for i=1,1000 do
			items[i]={Title="Resource "..i,Value="item"..i,Group="Ores",Disabled=i==3}
		end
		local multi=right:CreateMultiDropdown({Title="Options",Items=items,MaxSelection=2,MaxVisible=4})
		local vis=step:VisibleWhen(check,true)
		task.wait(.25)
		for style,c in styles do
			assert(c.Slot:FindFirstChild("SliderTrack",true) and c.Slot:FindFirstChild("SliderValue",true),style)
			c:Set(3.23)
			assert(c:Get()==3,"step rounding "..style)
		end
		assert(range.Slot:FindFirstChild("SliderLow",true) and range.Slot:FindFirstChild("SliderHigh",true),"range inputs")
		range:Set({12,-5})
		local pair=range:Get()
		assert(pair[1]==0 and pair[2]==10,"range limits")
		pair[1]=8
		assert(range:Get()[1]==0,"range leaked reference")
		assert(step.Hidden and w:GetControl("amount")==step,"conditional visibility")
		w:SetValues({extra=true,amount=6,mode="B"},true)
		assert(not step.Hidden and step.Slot.Visible and step:Get()==6 and choice:Get()=="B","batch")
		assert(w:GetValues().amount==6,"value map")
		vis:Disconnect()
		check:Set(false)
		assert(not step.Hidden and w:Undo() and check:Get(),"undo or stale dependency")
		w:_dropdown(multi,multi.Anchor)
		local pane=w.Floating.Panel
		local list=pane.Options
		assert(#list:GetChildren()<50 and list.CanvasSize.Y.Offset>10000,"virtualization")
		for _,action in {"SelectAll","Clear","Invert","Done"} do assert(pane:FindFirstChild(action,true),action) end
		list.CanvasPosition=Vector2.new(0,list.CanvasSize.Y.Offset-list.AbsoluteSize.Y)
		task.wait(.1)
		assert(list:FindFirstChild("item1000") and #list:GetChildren()<50,"windowed scroll")
		pane.Filter.Text="Resource 952"
		task.wait(.1)
		assert(list:FindFirstChild("item952") and not list:FindFirstChild("item1000"),"rich item filter")
		w:_dismiss()
		multi:Set({"item1","item2"})
		assert(not multi:Set({"item1","item2","item4"}) and #multi:Get()==2,"selection cap")
		w:OpenPalette()
		w.PaletteInput.Text="Unique beacon"
		task.wait(.1)
		assert(w.Floating:FindFirstChild("Action",true),"palette action")
		w.PaletteKey(Enum.KeyCode.Return)
		task.wait(.1)
		assert(toggle:Get() and not w.Floating,"palette execution")
		assert(w:SetBinding(toggle,"Ctrl+G"))
		assert(not w:SetBinding(bind,"Ctrl+G"),"accepted duplicate shortcut")
		assert(w:SetBinding(bind,"MouseButton3"))
		assert(w:GetBindingLabel(toggle)=="Ctrl+G" and #w:GetBindingConflicts()==0,"combo binding")
		w:OpenKeybinds()
		assert(w.Floating:FindFirstChild("Shortcuts",true),"shortcut manager")
		w:_dismiss()
		w:ResetBindings()
		assert(bind:Get()==Enum.KeyCode.G and not toggle:GetKeybind(),"shortcut reset")
		assert(w:SaveConfig("Base"))
		step:Set(8)
		assert(w:SaveConfig("Base"))
		assert(w:SaveConfig("New"))
		local history=w:GetConfigHistory("Base")
		assert(#history==1 and history[1].SavedAt,"profile history")
		assert(w:RestoreVersion("Base",1,true) and step:Get()==6,"restore previous revision")
		assert(#w:CompareConfigs("Base","New")>0,"profile comparison")
		w:Batch(function() choice:Set("A") step:Set(2) end)
		assert(step:Get()==2 and choice:Get()=="A","explicit transaction")
		step:Destroy()
		task.wait(.15)
		assert(not w:GetControl("amount") and not step:Set(4),"destroyed control")
		w:SetMinimizeMode("Widget")
		task.wait(.15)
		w:Minimize()
		task.wait(.15)
		local labels=0
		for _,item in w.Gem:GetDescendants() do
			if item:IsA("TextLabel") then
				labels+=1
				assert(item.Text=="Veltara" or item.Name=="FPS" and item.Text:match(" FPS$"),"unexpected widget content")
			end
		end
		assert(labels==2 and w.Gem.Visible and not w.Main.Visible,"widget")
		w:Restore()
		w:SetMinimizeMode("Gem")
		task.wait(.12)
		assert(not w.Gem:FindFirstChild("FPS",true) and not w.WidgetCleanup,"widget cleanup")
	end)
	w:Destroy()
	assert(ok,err)
	return "PASS: sliders, controls, virtualization, palette, shortcuts, history, lifecycle and FPS widget"
end
