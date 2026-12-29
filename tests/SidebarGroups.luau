-- Luau | tests/SidebarGroups.luau | Roblox Studio client
return function(lib)
	local http=game:GetService("HttpService")
	local saved
	local storage={Name="Test",Read=function() return saved end,Write=function(_,v) saved=v end}
	local w
	local function join()
		w=lib:CreateWindow({ConfigId="Groups",ConfigStorage=storage,DisplayOrder=45})
		w.Root.Size=UDim2.fromOffset(1080,720)
		local farm=w:CreatePage({Title="Farm",Group="The Forge",GroupIcon="Star"})
		farm:CreateTab("Mining")
		local sell=w:CreatePage({Title="Sell",Group="The Forge"})
		sell:CreateTab("Items")
		w:CreatePage({Title="Extras",Group="Tools"}):CreateTab("Other")
		w:CreatePage("Standalone"):CreateTab("HUD")
		task.wait(.3)
		return farm,sell
	end
	local ok,err=pcall(function()
		local farm=join()
		local side=w.Side
		local body=side["Pages_The Forge"]
		local arrow=side["Group_The Forge"]:FindFirstChild("Chevron",true)
		local top=side.Group_Tools.Position.Y.Offset
		local h=body.Size.Y.Offset
		assert(h>0 and arrow.Rotation==0)
		w:SetGroupCollapsed("The Forge",true)
		task.wait(.05)
		w:SetGroupCollapsed("The Forge",false)
		task.wait(.05)
		w:SetGroupCollapsed("The Forge",true)
		task.wait(.45)
		assert(not body.Visible and not body.Interactable and body.Size.Y.Offset==0 and arrow.Rotation==-90)
		assert(side.Group_Tools.Position.Y.Offset==top-h and w.Page==farm and side:FindFirstChild("Standalone",true))
		assert(saved,"autosave missing")
		w:Destroy()
		local _,sell=join()
		assert(w:IsGroupCollapsed("The Forge") and not w.Side["Pages_The Forge"].Visible)
		local field=w.Chrome:FindFirstChild("Search",true)
		field.Text="sell"
		task.wait(.08)
		assert(w.Side:FindFirstChild("Sell"))
		sell:Select()
		task.wait(.3)
		assert(w.Page==sell and not w:IsGroupCollapsed("The Forge") and w.Side["Pages_The Forge"].Visible)
		w:SetAnimationPreset("Instant")
		w:SetGroupCollapsed("Tools",true)
		assert(not w.Side.Pages_Tools.Visible)
		local data=http:JSONDecode(w:ExportConfig())
		data.SidebarGroups={Tools="invalid"}
		assert(not w:ImportConfig(http:JSONEncode(data)) and w:IsGroupCollapsed("Tools"))
		data.SidebarGroups=nil
		assert(w:ImportConfig(http:JSONEncode(data)) and not w:IsGroupCollapsed("Tools"))
		w:SetGroupCollapsed("Tools",true)
		w:SetSidebarCollapsed(true)
		task.wait(.12)
		assert(w.Side:FindFirstChild("Extras",true) and not w.Side:FindFirstChild("Group_Tools"))
		w:SetSidebarCollapsed(false)
		task.wait(.12)
		assert(not w.Side.Pages_Tools.Visible)
	end)
	if w then w:Destroy() end
	assert(ok,err)
	return "PASS: group animation reversal, rejoin, search, compact sidebar and config compatibility"
end
