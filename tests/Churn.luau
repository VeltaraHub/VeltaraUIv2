-- Luau | tests/Churn.luau | Studio client | Count hierarchy changes during live label updates
return function(lib)
	local w=lib:CreateWindow({AutoSave=false,ReduceMotion=true})
	local tab=w:CreatePage({Title="Test"}):CreateTab({Title="Sample"})
	local target
	for j=1,4 do
	 local sec=tab:CreateSection({Title="Section "..j})
	 if j==1 then target=sec:CreateLabel({Title="Loading"}) end
	 for i=1,4 do sec:CreateToggle({Title="Option "..i}) end
	end
	task.wait(.3)
	local added,removed=0,0
	w.Gui.DescendantAdded:Connect(function() added+=1 end)
	w.Gui.DescendantRemoving:Connect(function() removed+=1 end)
	for i=1,20 do target:SetText("Count "..i) task.wait() end
	task.wait(.08)
	local result={Added=added,Removed=removed,Current=#w.Gui:GetDescendants()}
	w:Destroy()
	assert(result.Added==0 and result.Removed==0,"Unexpected GUI churn on fixed-height label updates")
	return result
end
