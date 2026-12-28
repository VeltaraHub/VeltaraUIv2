local function tooltip(win,target,text)
	if not text or text=="" then return end
	local function hide()
		if win.TipTarget~=target then return end
		win.TipTarget=nil
		if win.Tip then win.Tip:Destroy() win.Tip=nil end
	end
	local function show()
		if win.Tip then win.Tip:Destroy() win.Tip=nil end
		win.TipTarget=target
		task.delay(win.Options.TooltipDelay or .48,function()
			if win.Dead or win.TipTarget~=target or not target.Parent or win.Minimized or win.Floating then return end
			local root=win.Root
			local pos=target.AbsolutePosition-root.AbsolutePosition
			local limit=root.AbsoluteSize
			local w=math.min(250,limit.X-12,Text:GetTextSize(text,12,Enum.Font.GothamMedium,Vector2.new(10000,100)).X+26)
			local h=measure(text,w-16,12)+10
			local y=if pos.Y>h+12 then pos.Y-h-7 else pos.Y+target.AbsoluteSize.Y+6
			local tip=box(root,math.clamp(pos.X,5,limit.X-w-5),math.clamp(y,4,math.max(4,limit.Y-h-4)),w,h,panel,8)
			tip.Name="Tooltip"
			tip.ZIndex=25
			win.Tip=tip
			outline(tip,line)
			label(tip,text,8,0,w-16,h,ink,12,false,true,true)
		end)
	end
	target.MouseEnter:Connect(show)
	target.MouseLeave:Connect(hide)
	target.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.Touch then show() elseif pointer(i) then hide() end
	end)
	target.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then hide() end end)
	target.Destroying:Connect(hide)
end

local function restack(win)
	local size=win.Root.AbsoluteSize
	local bottom=size.Y-12
	for _,toast in win.Toasts do
		local card=toast.Card
		toast.Resize(size.X)
		bottom-=card.Size.Y.Offset
		card.Visible=bottom>=4
		move(win,card,.22,{Position=px(size.X-card.Size.X.Offset-12,bottom)})
		bottom-=8
	end
end

local toastStyles={
	info={"Info","Info",rgb(96,180,255)},
	success={"Success","Check",rgb(52,211,153)},
	warning={"Warning","Shield",rgb(251,191,36)},
	error={"Error","Close",rgb(251,113,133)},
	accent={"Accent","Bell"},
}
toastStyles.danger=toastStyles.error
toastStyles.custom=toastStyles.accent

function Window:Notify(title,message,duration)
	if self.Dead then return end
	local o={}
	if type(title)=="table" then
		o=title
		title,message,duration=o.Title or o.Name,o.Message or o.Content or o.Description,o.Duration
	end
	local style=toastStyles[string.lower(tostring(o.Type))] or toastStyles.accent
	local symbol=o.Icon or style[2]
	local tint=o.Color or style[3] or self.Accent
	title,message=tostring(title or "Veltara"),tostring(message or "")
	duration=math.clamp(tonumber(duration) or 4,.5,60)
	table.insert(self.Inbox,1,{Title=title,Text=message,Type=style[1],Icon=symbol,Color=tint})
	if #self.Inbox>12 then table.remove(self.Inbox) end
	self.Unread=self.Modal~="Inbox"
	if self.BellDot then self.BellDot.Visible=self.Unread end
	if not self.Unread and not self.Floating then self:_queue() end
	local size=self.Root.AbsoluteSize
	local w=math.clamp(size.X-24,112,320)
	local h=math.min(126,math.max(76,measure(message,w-64,12)+43))
	local card=box(self.Root,size.X+4,size.Y-h-12,w,h,panel,12)
	card.Name="Toast"
	card.ZIndex=15
	outline(card,tint:Lerp(panel,.54))
	icon(card,symbol,10,8,24,24,tint)
	local heading=label(card,title,42,5,w-85,27,ink,14,true)
	local content=label(card,message,42,30,w-56,h-41,dim,12,false,false,true)
	local bar=box(card,12,h-7,w-24,3,line,2)
	local progress=box(bar,0,0,w-24,3,tint,2)
	progress.Name="Progress"
	progress.Size=UDim2.fromScale(1,1)
	local item={Card=card}
	local function dismiss()
		local idx=table.find(self.Toasts,item)
		if not idx or self.Dead then return end
		table.remove(self.Toasts,idx)
		restack(self)
		move(self,card,.16,{Position=px(self.Root.AbsoluteSize.X+8,card.Position.Y.Offset)},0,function() card:Destroy() end)
	end
	item.Dismiss=dismiss
	local close=chip(card,"×",w-37,6,29,27,false,tint,dismiss)
	item.Resize=function(width)
		local nextWidth=math.clamp(width-24,112,320)
		if nextWidth==w then return end
		w=nextWidth
		h=math.clamp(measure(message,w-64,12)+43,76,126)
		card.Size=px(w,h)
		heading.Size=px(w-85,27)
		content.Size=px(w-56,h-41)
		place(bar,12,h-7,w-24,3)
		close.Position=px(w-37,6)
	end
	table.insert(self.Toasts,1,item)
	while #self.Toasts>3 do self.Toasts[#self.Toasts].Dismiss() end
	restack(self)
	if not self.ReduceMotion then
		Tween:Create(progress,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(0,1)}):Play()
	else
		bar.Visible=false
	end
	task.delay(duration,dismiss)
	return item
end

function Window:Dialog(o)
	if self.Dead then return end
	o=o or {}
	local buttons=o.Buttons
	if not buttons or #buttons==0 then buttons={{Title="OK"}} end
	local message=tostring(o.Description or o.Content or o.Message or "")
	local width=math.min(384,self.Root.AbsoluteSize.X-16)
	local inner=math.max(1,width-32)
	local textHeight=if message=="" then 0 else measure(message,inner,13)+12
	local pair=#buttons==2 and inner>=228
	local bw=if pair then math.floor((inner-8)/2) else inner
	local actions={}
	local y=textHeight
	for i,button in ipairs(buttons) do
		local b=if type(button)=="string" then {Title=button} else button
		local name=tostring(b.Title or b.Name or b.Text or "OK")
		local height=math.max(38,measure(name,bw-16,13)+12)
		actions[i]={Options=b,Title=name,Height=height,Y=if pair then textHeight else y}
		y=if pair then math.max(y,textHeight+height+8) else y+height+8
	end
	local pane,w,h=self:_float(nil,width,math.min(428,y+52),o.Title or o.Name or "Veltara")
	local veil=self.Floating
	local body=scroll(pane)
	body.Name="DialogBody"
	place(body,12,40,w-21,h-45)
	body.CanvasSize=px(0,y+4)
	if textHeight>0 then label(body,message,2,0,inner,textHeight-8,dim,13,false,false,true) end
	local function dismiss()
		if self.Floating~=veil or self.Dead then return false end
		self:_dismiss()
		return true
	end
	for i,action in ipairs(actions) do
		local opt=action.Options
		local primary=if opt.Primary==nil then i==#actions else opt.Primary
		local color=opt.Color or self.Accent
		local height=if pair then y-textHeight-8 else action.Height
		local btn=box(body,if pair then 2+(i-1)*(bw+8) else 2,action.Y,bw,height,
			if primary then panel:Lerp(color,.2) else panel:Lerp(line,.55),8,function()
				if dismiss() then safeCall(opt.Callback) end
			end)
		btn.Name="Action"..i
		label(btn,action.Title,6,0,bw-12,height,if primary then color else ink,13,true,true,true)
		feedback(self,btn,color)
	end
	return {Dismiss=dismiss,Panel=pane}
end
