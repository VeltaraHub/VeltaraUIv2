-- Luau | tests/Refinement.luau | Roblox Studio client | Prism Refinement regressions
return function(lib)
	local w=lib:CreateWindow({DisplayOrder=31,AutoSave=false,ReduceMotion=true,GemSnap=true})
	local ok,reason=pcall(function()
		local page=w:CreatePage({Title="Display"})
		local first=page:CreateTab({Title="HUD"})
		local second=page:CreateTab({Title="Camera"})
		local nextPage=w:CreatePage({Title="Input"})
		nextPage:CreateTab({Title="Bindings"})
		local primary=first:CreateSection({Title="Profile",Style="Default"})
		local flat=first:CreateSection({Title="Visibility",Style="Flat"})
		local subtle=first:CreateSection({Title="Details",Style="Subtle"})
		local name=primary:CreateTextbox({Title="Name",Default="User"})
		local choice=primary:CreateDropdown({Title="Mode",Items={"A","B"}})
		local toggle=flat:CreateToggle({Title="Visible"})
		local hint=subtle:CreateLabel({Title="Ready"})
		task.wait(.15)
		assert(primary.Card:FindFirstChildOfClass("UIStroke"),"missing default border")
		assert(flat.Card.BackgroundTransparency==1,"flat surface")
		assert(not subtle.Card:FindFirstChildOfClass("UIStroke") and subtle.Card.BackgroundTransparency<1,"subtle surface")
		local field=assert(name.Slot:FindFirstChildWhichIsA("TextBox",true))
		local initialAnchor=assert(choice.Anchor)
		local card=primary.Card
		local tabs
		for _,child in w.Chrome:GetChildren() do
			if child.Name=="TabStrip" and (not tabs or child.Position.Y.Offset>tabs.Position.Y.Offset) then tabs=child end
		end
		local marker=assert(tabs:FindFirstChild("Indicator"))
		local original=marker.Position
		local edge=w.Side:FindFirstChild("PrismIndicator",true)
		if edge then assert(not edge:FindFirstChildWhichIsA("Frame",true),"sidebar selection has an extra stripe") end
		local edgeStart=edge and edge.Position
		if w.Side.Visible then assert(edge,"missing desktop selection") end
		toggle:SetVisible(false)
		toggle:SetVisible(true)
		task.wait()
		local scroll=math.min(30,math.max(0,w.Scroll.AbsoluteCanvasSize.Y-w.Scroll.AbsoluteSize.Y))
		w.Scroll.CanvasPosition=Vector2.new(0,scroll)
		field.Text="draft"
		choice:Set("B")
		toggle:Set(true)
		hint:SetText("Changed")
		task.wait(.1)
		assert(primary.Card==card and field:IsDescendantOf(name.Slot) and field.Text=="draft","draft lost on sibling changes")
		assert(choice.Anchor==initialAnchor,"dropdown anchor rebuilt")
		assert(math.abs(w.Scroll.CanvasPosition.Y-scroll)<=1,"scroll jumped")
		second:Select()
		task.wait(.1)
		assert(tabs.Parent==w.Chrome and marker.Parent==tabs and marker.Position~=original,"tab selection replaced")
		first:Select()
		task.wait(.1)
		assert(marker.Position==original,"tab indicator failed to return")
		nextPage:Select()
		task.wait(.1)
		if edge then assert(edge:IsDescendantOf(w.Side) and edge.Position~=edgeStart,"sidebar marker replaced or stuck") end
		w:Minimize()
		assert(w.Gem.Visible and not w.Main.Visible and not w.Flying,"immediate minimize")
		w.GemPos=Vector2.new(2,math.floor(w.Root.AbsoluteSize.Y/2))
		w:_saveGem()
		assert(w.GemPos.X==8 and w.Gem.Position.X.Offset==8,"magnetic edge")
		local saved=w.GemFraction
		local json=w:ExportConfig()
		local http=game:GetService("HttpService")
		local data=http:JSONDecode(json)
		assert(data.GemPosition and math.abs(data.GemPosition[1]-saved.X)<.0001,"relative position omitted")
		data.GemPosition[1]=2
		assert(not w:ImportConfig(http:JSONEncode(data),true) and w.GemFraction==saved,"invalid normalized position")
		w.GemFraction=Vector2.zero
		assert(w:ImportConfig(json,true))
		task.wait(.1)
		assert((saved-w.GemFraction).Magnitude<.0001,"Gem placement not restored")
		w.Options.RememberGemPosition=false
		assert(not http:JSONDecode(w:ExportConfig()).GemPosition,"Gem position opt-out")
		w:Restore()
		assert(w.Main.Visible and not w.Gem.Visible and w.Main.Interactable,"immediate restore")
	end)
	w:Destroy()
	assert(ok,reason)
	return "PASS: retained inputs, section styles, navigation markers, reduced motion and Gem positioning"
end
