-- Luau | tests/Persistence.luau | Roblox Studio client | Simulated reconnects
return function(lib)
	local files,writes={},0
	local storage={Name="Test",Read=function(id) task.wait(.04) return files[id] end,
		Write=function(id,json) files[id]=json writes+=1 end}
	local function join(id,enabled)
		local w=lib:CreateWindow({ConfigId=id,ConfigStorage=storage,AutoSave=enabled})
		local s=w:CreatePage({Title="A"}):CreateTab({Title="HUD"}):CreateSection({Title="Style"})
		local toggle=s:CreateToggle({Title="Hints",Default=true})
		local slider=s:CreateSlider({Title="Scale",Min=0,Max=100})
		local hidden=s:CreateToggle({Title="Excluded",Save=false})
		task.wait(.22)
		assert(w.Main.AbsoluteSize.X>50,"window missing after async read")
		return w,toggle,slider,hidden
	end
	local a,t,v,h=join("one")
	assert(writes==0,"initial state overwritten")
	t:Set(false)
	h:Set(true)
	for i=1,60 do v:Set(i) end
	a:SetTheme("Ember")
	task.wait(.48)
	assert(writes==1,"slider burst not coalesced")
	v:Set(88)
	a:Destroy()
	local b,t2,v2,h2=join("one")
	assert(not t2:Get() and v2:Get()==88 and not h2:Get() and b.Theme=="Ember","restore failed")
	b:Destroy()
	local c,t3=join("two")
	assert(t3:Get() and files.two==nil,"wrong profile")
	c:Destroy()
	local d,t4=join("one",false)
	assert(t4:Get() and d:GetConfigStatus()=="Off")
	d:Destroy()
	files.bad="{"
	local e,t5=join("bad")
	t5:Set(false)
	task.wait(.4)
	assert(files.bad=="{" and e:GetConfigStatus()=="Load failed","damaged file overwritten")
	e:Destroy()
	return "PASS: rejoin, slider coalescing, exclusions, profile isolation, opt-out and bad file protection"
end
