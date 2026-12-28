function Window:_draw()
	finish(self)
	paletteFor(self)
	local size=self.Root.AbsoluteSize
	if size.X<1 or size.Y<1 then return end
	local scale=math.min(self.UIScale,math.max(.75,size.X/320),math.max(.75,size.Y/260))
	self.AppliedScale=scale
	self.Scale.Scale=scale
	local logical=size/scale
	local current=self.Page and self.Page.Tab
	local l=Veltara.Layout(logical.X,logical.Y,if self.Full then logical else self.CustomSize,self.Collapsed,self.SidebarWidth,current and current.Options.Columns)
	local w,h,bar=l.W,l.H,l.Header
	local a=self.Accent
	if self.Floating then self:_dismiss() end
	if self.Tip then self.Tip:Destroy() self.Tip=nil end
	self.TipTarget=nil
	self.Main.BackgroundColor3=themes[self.Theme][2]
	self.Main.BackgroundTransparency=self.Transparency
	if self.BellDot and not self.BellDot.Parent then self.BellDot=nil end
	self:_gem()
	-- Geometry changes rebuild the shell. Page and tab state have narrower lifetimes.
	local signature=table.concat({size.X,size.Y,w,h,scale,l.Side,self.Theme,self.Font,a:ToHex(),self.Revision or 0,tostring(self.Full),self.Options.Title or ""},"|")
	local rebuild=self.ShellKey~=signature
	self.ShellKey=signature
	local page=self.Page
	local pageChanged=rebuild or self.LastPage~=page
	local contentChanged=pageChanged or self.Displayed~=current
	local old=self.Scroll.CanvasPosition.Y
	local sideOld=self.Side.CanvasPosition.Y
	if contentChanged then
		self:_clean(true)
		if self.Displayed then
			for _,section in self.Displayed.Children do
				section.Card=nil
				for _,c in section.Children do c.UpdateTitle=nil c.Paint=nil c.Anchor=nil c.Slot=nil c.RefreshRow=nil c.Chevron=nil end
			end
		end
		self.Displayed=nil
		self.Reflow=nil
		self.Scroll:ClearAllChildren()
	end
	if self.Cover then self.Cover:Destroy() self.Cover=nil end
	if rebuild then
		self.BellDot=nil
		self.Chrome:ClearAllChildren()
		self.SyncSidebar=nil
		self.Side:ClearAllChildren()
	elseif pageChanged and self.PageNodes then
		for _,node in self.PageNodes do node:Destroy() end
	end
	self.LastPage=page
	local pw,ph=w*scale,h*scale
	local pos=self.Pos or (size-Vector2.new(pw,ph))/2
	place(self.Main,math.clamp(pos.X,0,math.max(0,size.X-pw)),math.clamp(pos.Y,0,math.max(0,size.Y-ph)),w,h)
	self.Rest=self.Main.Position
	if not self.Started then self:_splash() end
	if not self.Started and not self.ReduceMotion and not self.Minimized then
		self.Intro=true
		self.Scale.Scale=.965*scale
		self.Main.Position=self.Rest+px(w*.0175,h*.0175+8)
		move(self,self.Main,.28,{Position=self.Rest})
		move(self,self.Scale,.28,{Scale=scale},0,function() finish(self) end)
	end
	self.Started=true
	local chrome=self.Chrome
	chrome.Size=px(w,h)
	if rebuild then
		local head=box(chrome,0,0,w,bar,Color3.new(1,1,1),14)
		make("UIGradient",head,{Color=ColorSequence.new(bg:Lerp(a,.09),bg:Lerp(panel,.26))})
		local origin
		local right=w-9
		local function tool(name,action,mark)
			right-=35
			local b=box(head,right,(bar-34)/2,33,34,nil,7,action)
			b.Name=name
			feedback(self,b,if name=="Close" then rgb(255,108,134) else a)
			icon(b,name,0,0,33,34,if mark then a else dim)
			tooltip(self,b,if name=="Minus" then "Minimize" elseif name=="Bell" then "Notifications" else name)
			if name=="Bell" then
				self.BellDot=box(b,23,6,6,6,a,4)
				self.BellDot.Visible=self.Unread==true
			end
		end
		tool("Close",function() self.Binding=nil self.Modal="Close" self.Settings=false self:_queue() end)
		if w>=420 then tool("Expand",function() self.Full=not self.Full self.Pos=nil self:_queue() end,self.Full) end
		tool("Minus",function() self:Minimize() end)
		tool("Settings",function() self.Modal=nil self.Binding=nil self.Settings=not self.Settings self:_queue() end,self.Settings)
		if w>=360 then tool("Bell",function() self.Binding=nil self.Modal="Inbox" self.Unread=false self.Settings=false self:_queue() end,self.Unread) end
		if l.Side<100 or h<390 then tool("Search",function() self:OpenSearch() end) end
		if l.Side>0 then tool("Sidebar",function() self.Collapsed=not self.Collapsed self:_queue() end,self.Collapsed) end
		local drag=box(head,0,0,right,bar,nil,nil,function() end)
		self:_drag(drag,function(_,delta)
			if self.Intro then finish(self) end
			origin=origin or self.Main.AbsolutePosition-self.Root.AbsolutePosition
			self.Pos=Vector2.new(math.clamp(origin.X+delta.X,0,math.max(0,size.X-pw)),math.clamp(origin.Y+delta.Y,0,math.max(0,size.Y-ph)))
			self.Main.Position=px(self.Pos.X,self.Pos.Y)
			self.Rest=self.Main.Position
		end,function() origin=nil end)
		logo(drag,self.Options.Logo,16,(bar-26)/2,26)
		local title=self.Options.Title or "VELTARA  02"
		local tw=math.min(right-53,textWidth(title,16)+6)
		label(drag,title,52,0,tw,bar,ink,15,true)
		if right-tw>166 then label(drag,self.Options.Subtitle or "Prism Blue  ·  v2.8",tw+60,0,right-tw-68,bar,dim,13) end
		box(chrome,0,bar-1,w,1,line)
		drawSidebar(self,l,chrome,sideOld)
		if not self.Full and size.X>=620 and size.Y>=410 then
			local grip=box(chrome,w-20,h-19,20,19,nil,nil,function() end)
			grip.Name="Resize"
			for i=1,3 do
				for j=1,i do box(grip,15-(j-1)*4,3+i*4,2,2,dim) end
			end
			local frame
			self:_drag(grip,function(_,delta)
				if not frame then
					self.Pos=self.Main.AbsolutePosition-self.Root.AbsolutePosition
					frame=box(self.Root,self.Pos.X,self.Pos.Y,pw,ph,a,14)
					frame.BackgroundTransparency=.92
					outline(frame,a)
				end
				frame.Size=px(math.clamp(pw+delta.X,math.min(pw,600*scale),math.max(pw,size.X-self.Pos.X-8)),
					math.clamp(ph+delta.Y,math.min(ph,380*scale),math.max(ph,size.Y-self.Pos.Y-8)))
			end,function()
				if frame then
					self.CustomSize=Vector2.new(frame.Size.X.Offset,frame.Size.Y.Offset)/scale
					frame:Destroy()
					frame=nil
					self:_queue()
				end
			end)
		end
	elseif self.SyncSidebar then self.SyncSidebar() end
	if self.BellDot then self.BellDot.Visible=self.Unread==true end
	if self.LastBinding~=self.Binding then
		if self.LastBinding and self.LastBinding.RefreshRow then self.LastBinding:RefreshRow() end
		if self.Binding and self.Binding.RefreshRow then self.Binding:RefreshRow() end
		self.LastBinding=self.Binding
	end
	if not page then return end
	local left=l.Side+l.Pad
	local tab=page.Tab
	local margin=if l.Side>0 then math.max(86,textWidth(page.Options.Title,18)+16) else 0
	local separate=l.Body-margin*2<math.min(255,80*#page.Children)
	if separate and l.H>=425 and margin>0 then
		l.Top+=36
		l.View-=36
	elseif separate then margin=0 end
	if pageChanged then
		local retained={}
		for _,node in chrome:GetChildren() do retained[node]=true end
		if margin>0 then
			local ty=if separate then bar+1 else l.Top-45
			local titleLabel=label(chrome,page.Options.Title,left,ty,if separate then l.Body-80 else margin-6,36,ink,19,true)
			if separate and margin>l.Body-80 then
				titleLabel.TextScaled=true
				make("UITextSizeConstraint",titleLabel,{MinTextSize=11,MaxTextSize=19})
			end
			titleLabel.Name="PageTitle"
			local reset=chip(chrome,"Reset",left+l.Body-66,ty+2,65,32,false,a,function()
				if page.Tab then
					for _,section in page.Tab.Children do
						for _,c in section.Children do
							if c.Kind~="Progress" and c.Kind~="Badge" and (c.Initial~=nil or c.Options.AllowNull) then c:Set(c.Initial,nil,c.InitialAlpha) end
						end
					end
				end
				self:_navigate()
			end)
			reset.Name="Reset"
			feedback(self,reset)
		end
		local inset=if separate then 0 else margin
		self.SyncTabs=strip(chrome,page.Children,tab,left+inset,l.Top-44,l.Body-2*inset,38,a)
		self.PageNodes={}
		for _,node in chrome:GetChildren() do if not retained[node] then table.insert(self.PageNodes,node) end end
	elseif self.SyncTabs then self.SyncTabs(tab) end
	if contentChanged then
		place(self.Scroll,left,l.Top,l.Body,l.View)
		local base=if page.Options.Banner then dashboard(self,l,page) else 2
		local height=sections(self,tab,l,base)
		if not self.ReduceMotion and self.PrevSide and self.PrevSide~=l.Side and self.PrevWidth==w then
			local target=self.Scroll.Position
			self.Scroll.Position=target+px(math.sign(self.PrevSide-l.Side)*24,0)
			move(self,self.Scroll,.21,{Position=target,CanvasSize=px(0,height)})
		end
		self.PrevSide,self.PrevWidth=l.Side,w
		resizeCanvas(self.Scroll,l.Body,height,l.View,old)
	elseif self.FocusResult and self.Reflow then self.Reflow(true) end
	if self.FocusResult then
		focusMatch(self,self.FocusResult)
		self.FocusResult=nil
	elseif self.Enter and contentChanged and not self.ReduceMotion then
		for i,card in self.Scroll:GetChildren() do
			if card:IsA("Frame") and card.Position.Y.Offset<l.View then
				local dest=card.Position
				card.Position=dest+px(0,5)
				move(self,card,.18,{Position=dest})
			end
		end
	end
	self.Enter=false
	if self.Settings then self:_settings(l) elseif self.Modal then overlay(self,l) end
end
