-- Luau | tests/Smoke.luau | Roblox Studio client | Pass the VeltaraUI module
return function(lib)
	local w=lib:CreateWindow({DisplayOrder=15,AutoSave=false})
	assert(w.Theme=="Obsidian" and w.Accent==Color3.fromRGB(190,190,200))
	assert(w.Blur and w.Effect and not w.ReduceMotion and w.AnimationSpeed==1)
	assert(w.Density=="Comfortable" and w.RowHeight==40 and w.SliderStyle=="Ticks")
	assert(w.Font=="SourceSans" and w.CornerStyle=="Soft")
	assert(w.MinimizeMode=="Widget" and w.Options.GemSnap==false and w.GemSize=="Small")
	w:SetAnimationPreset("Instant")
	local page=w:CreatePage({Title="Event",Icon="Star"})
	local t=page:CreateTab({Title="Winter"})
	local second=page:CreateTab({Title="Rewards"})
	local a=t:CreateSection({Title="Forge Warmth"})
	local b=t:CreateSection({Title="Armor"})
	local togg=a:CreateToggle({Title="Pemberitahuan hadiah musiman yang tersedia"})
	local slider=a:CreateSlider({Title="Adjust",Min=0,Max=1,Step=.25})
	local list=a:CreateDropdown({Title="Choose",Items={"One","Two","Three"}})
	local multi=b:CreateMultiDropdown({Title="Items",Items={"A","B"}})
	b:CreateTextbox({Title="Name"})
	b:CreateColorPicker({Title="Accent"})
	b:CreateKeybind({Title="Bind"})
	local c=t:CreateSection({Title="Other"})
	c:CreateLabel({Title="Example"})
	c:CreateDivider()
	c:CreateImage({Image="",Height=40})
	c:CreateButton({Title="Test"})
	c:CreateParagraph({Title="Contoh tulisan yang panjang agar bisa menguji ukuran tinggi secara otomatis."})
	local ok,err=pcall(function()
		task.wait()
		togg:Set(true)
		slider:Set(1.4)
		multi:Set({"B"})
		list:Set("Two")
		assert(togg:Get() and slider:Get()==1 and multi:Get()[1]=="B" and list:Get()=="Two")
		for _,res in {{1366,768},{1024,690},{749,330},{667,300},{390,780},{320,500}} do
			w.Root.Size=UDim2.fromOffset(res[1],res[2])
			task.wait()
			w:_draw()
			task.wait()
			local canvas=w.Scroll
			local first=canvas["Forge Warmth"]
			local right=canvas.Armor
			local last=canvas.Other
			local function bottom(obj) return obj.AbsolutePosition.Y+obj.AbsoluteSize.Y end
			assert(first.AbsolutePosition.Y>=canvas.AbsolutePosition.Y,"header overlap")
			assert(last.AbsolutePosition.Y>bottom(first),"section overlap")
			if res[1]>=667 then
				assert(right.AbsolutePosition.X>first.AbsolutePosition.X+first.AbsoluteSize.X,"column overlap")
			else
				assert(right.AbsolutePosition.Y>bottom(first),"narrow overlap")
			end
			for _,obj in canvas:GetDescendants() do
				if obj:IsA("GuiObject") then
					assert(obj.AbsolutePosition.X>=canvas.AbsolutePosition.X-1 and obj.AbsolutePosition.X+obj.AbsoluteSize.X<=canvas.AbsolutePosition.X+canvas.AbsoluteSize.X+1,obj:GetFullName())
				end
			end
			assert(bottom(last)<=canvas.AbsolutePosition.Y+canvas.CanvasSize.Y.Offset+1,"canvas too short")
			local size,position=first.Size,last.Position
			for _,control in {list,multi} do
				w:_dropdown(control,control.Anchor)
				task.wait()
				local pane=w.Floating.Panel
				local offset=pane.AbsolutePosition-w.Root.AbsolutePosition
				local edge=offset+pane.AbsoluteSize
				assert(offset.X>=0 and offset.Y>=0 and edge.X<=res[1] and edge.Y<=res[2],"dropdown outside viewport")
				assert(first.Size==size and last.Position==position,"dropdown reflow")
			end
			w.Floating.Panel.Filter.Text="a"
			task.wait()
			local options=w.Floating.Panel.Options
			assert(options:FindFirstChild("A") and not options:FindFirstChild("B") and multi:Get()[1]=="B","multi filter changed selection")
			canvas.CanvasPosition=Vector2.new(0,100)
			second:Select()
			task.wait()
			assert(not w.Floating and not w.Open,"tab left dropdown open")
			assert(canvas.CanvasPosition.Y==0)
			t:Select()
			task.wait()
		end
		a:SetCollapsed(true)
		task.wait()
		assert(w.Scroll["Forge Warmth"].AbsoluteSize.Y==44)
		w:Minimize()
		assert(w.Gem:FindFirstChild("FPS",true))
		w:Restore()
		w:SetMinimizeMode("Gem")
		w:Minimize()
		task.wait()
		assert(w.Gem.Visible and not w.Main.Visible and w.Gem.Size.X.Offset==56)
		assert(w.Gem:GetChildren()[1].Size.X.Offset<56)
		w:Restore()
		assert(w.Main.Visible and not w.Gem.Visible)
		local home=w:CreatePage({Title="Dashboard",Icon="Home",Banner={Title="Welcome",Subtitle="Prism Blue"}})
		home:CreateTab({Title="Overview"})
		home:CreateTab({Title="Information"})
		home:Select()
		for _,res in {{1366,768},{749,330},{390,780},{320,500}} do
			w.Root.Size=UDim2.fromOffset(res[1],res[2])
			task.wait()
			w:_draw()
			task.wait()
			local title=w.Chrome:FindFirstChild("PageTitle")
			if res[1]>=749 then assert(title and title.TextFits,"Dashboard title clipped") end
			local tabs=w.Chrome:FindFirstChild("TabStrip")
			if res[1]>=749 then
				assert(math.abs(tabs.AbsolutePosition.X+tabs.AbsoluteSize.X/2-w.Scroll.AbsolutePosition.X-w.Scroll.AbsoluteSize.X/2)<=1)
			end
			for _,name in {"Banner","Stats","QuickJump"} do
				local part=w.Scroll[name]
				assert(part.AbsoluteSize.X<=w.Scroll.AbsoluteSize.X)
				for _,child in part:GetDescendants() do
					if child:IsA("TextLabel") then assert(child.TextFits,child.Text) end
				end
			end
		end
		w.Root.Size=UDim2.fromOffset(1366,768)
		task.wait()
		w:_draw()
		local input=w.Chrome:FindFirstChild("Search",true)
		input.Text="winter"
		task.wait()
		assert(w.Side:FindFirstChild("Event") and not w.Side:FindFirstChild("Dashboard"))
		w.Collapsed=true
		w:Notify("Test","Hello")
		w.Modal="Inbox"
		w:_draw()
		assert(w.Side.Size.X.Offset==56 and w.Inbox[1].Text=="Hello")
		w.Modal=nil
		w.CustomSize=Vector2.new(700,420)
		w:_draw()
		assert(w.Main.Size.X.Offset==700)
		w.Full=true
		w:_draw()
		assert(w.Main.Size.X.Offset==1350)
		local gallery=page:CreateTab({Title="Icons"})
		local icons=gallery:CreateSection({Title="Glyphs"})
		local names=lib.GetIcons()
		assert(#names>=38)
		for _,name in names do icons:CreateLabel({Title=name,Icon=name}) end
		for _,name in {"♫","✓","⚙","i","settings"} do icons:CreateLabel({Title=name,Icon=name}) end
		gallery:Select()
		task.wait()
		local count=0
		for _,obj in w.Scroll.Glyphs:GetDescendants() do
			if obj.Name=="Icon" then
				local path=obj:FindFirstChildOfClass("Path2D")
				assert(path and #path:GetControlPoints()>=2)
				count+=1
			end
		end
		assert(count==#names+7,"Missing label, section, or disclosure icon")
	end)
	w:Destroy()
	assert(ok,err)
	return "PASS: 6 viewports, 12 controls, scroll, collapse, Gem, Dashboard, centered tabs, search, notifications and sizing"
end
