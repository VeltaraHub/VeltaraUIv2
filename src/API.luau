-- Compatibility adapters share the same objects and state as the compact API.
Veltara.Version="3.0.0"
Window.AddPage=Window.CreatePage
Page.AddTab=Page.CreateTab
Tab.AddSection=Tab.CreateSection
function Section:SetOpened(open) self:SetCollapsed(not open) end
function Window:CreateTab(o,iconId)
	o=named(o)
	o.Icon=o.Icon or iconId
	return self:CreatePage(o):CreateTab({Title=o.TabTitle or o.Title,Columns=o.Columns})
end
Window.AddTab=Window.CreateTab
function Window:CreateHomeTab(o)
	o=named(o or "Home")
	o.Banner=o.Banner or table.clone(o)
	return self:CreateTab(o)
end
for method,fn in Section do
	if type(fn)=="function" and (method:match("^Add") or method:match("^Create")) then
		Tab[method]=function(self,o,...)
			if not self.DefaultSection then self.DefaultSection=self:CreateSection({Title=self.Options.Title}) end
			return fn(self.DefaultSection,o,...)
		end
	end
end
function Window:SelectTab(tab)
	if type(tab)=="number" then tab=self.Children[tab] end
	if type(tab)=="string" then
		for _,page in self.Children do if page.Options.Title==tab then page:Select() return true end end
		return false
	end
	if tab and tab.Window==self then tab:Select() return true end
	return false
end
function Window:Toggle() self:Minimize(not self.Minimized) end
function Window:SetVisible(value) self:Minimize(not value) end
Window.SetMinimized=Window.Minimize
function Window:SaveConfiguration(name) return self:SaveConfig(name or "Default") end
function Window:LoadConfiguration(name,silent) return self:LoadConfig(name or "Default",silent) end
return Veltara
end

-- Isolate the palette, font and animation state of each window.
local library=createContext()
function library:CreateWindow(options)
	local window=createContext():CreateWindow(options)
	self.ActiveWindow=window
	return window
end
for _,method in {"Notify","Dialog","SetTheme","SetAccent","SaveConfiguration","LoadConfiguration","Destroy"} do
	library[method]=function(self,...)
		local win=self.ActiveWindow
		if win and not win.Dead then return win[method](win,...) end
	end
end
return library
