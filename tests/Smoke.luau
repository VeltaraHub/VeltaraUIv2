-- Luau | tests/Smoke.luau | Roblox Studio client | Pass the VeltaraUI module
return function(lib)
	local w=lib:CreateWindow({DisplayOrder=15})
	assert(w.GemSize=="Small" and w.Accent==Color3.fromRGB(96,180,255))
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
			w.Open=list
			w:_draw()
			task.wait()
			assert(canvas.Other.AbsolutePosition.Y>bottom(canvas["Forge Warmth"]))
			canvas.CanvasPosition=Vector2.new(0,100)
			second:Select()
			task.wait()
			assert(canvas.CanvasPosition.Y==0)
			t:Select()
			task.wait()
		end
		a:SetCollapsed(true)
		task.wait()
		assert(w.Scroll["Forge Warmth"].AbsoluteSize.Y==44)
		w:Minimize()
		task.wait()
		assert(w.Gem.Visible and not w.Main.Visible and w.Gem:GetChildren()[1].Size.X.Offset==56)
		w:Restore()
		assert(w.Main.Visible and not w.Gem.Visible)
	end)
	w:Destroy()
	assert(ok,err)
	return "PASS: 6 viewports, 12 controls, scroll, collapse, Gem and restore"
end
