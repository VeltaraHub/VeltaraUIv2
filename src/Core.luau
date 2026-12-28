local userIcons,themeRegistry={},{}
local function createContext()
local regular,boldFace=Enum.Font.GothamMedium,Enum.Font.GothamBold
local function safeCall(fn,...)
	if not fn then return end
	local ok,err=pcall(fn,...)
	if not ok then warn("[VeltaraUI] Callback failed",err) end
end
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Text = game:GetService("TextService")
local Tween = game:GetService("TweenService")
local Veltara = {}
local Window, Page, Tab, Section, Control = {}, {}, {}, {}, {}
for _, t in {Window, Page, Tab, Section, Control} do t.__index = t end

local rgb, px = Color3.fromRGB, UDim2.fromOffset
local blue = rgb(96,180,255)
local ink, dim, bg, panel, line = rgb(241,244,250), rgb(161,169,184), rgb(16,17,22), rgb(25,28,36), rgb(43,48,59)
local surface,sidebar=rgb(32,36,46),rgb(19,21,27)
local sizes = {Small=56, Medium=68, Large=80}
local palette = {blue,rgb(110,225,185),rgb(255,186,115),rgb(193,160,255),rgb(255,140,172)}
-- One animation per target. Reversals start at the current value.
local active=setmetatable({},{__mode="kv"})
local function move(win,obj,seconds,goal,delay,done)
	local prior=active[obj]
	if prior then
		active[obj]=nil
		prior:Cancel()
	end
	if win.ReduceMotion or seconds<=0 then
		for key,value in goal do obj[key]=value end
		if done then done() end
		return
	end
	local flying=(obj==win.Main or obj==win.Scale) and win.Flying
	local style=if flying then Enum.EasingStyle.Sine else Enum.EasingStyle.Cubic
	local direction=if flying and win.Minimized then Enum.EasingDirection.InOut else Enum.EasingDirection.Out
	local tween=Tween:Create(obj,TweenInfo.new(seconds/(win.AnimationSpeed or 1),style,direction,0,false,(delay or 0)/(win.AnimationSpeed or 1)),goal)
	active[obj]=tween
	tween.Completed:Once(function(state)
		if active[obj]~=tween then return end
		active[obj]=nil
		if state==Enum.PlaybackState.Completed and not win.Dead and done then done() end
	end)
	tween:Play()
end
local function feedback(win,b,accent)
	local marks=nil
	local press
	local function compress(held)
		if win.ReduceMotion then return end
		if not press then
			if not held or b.AnchorPoint~=Vector2.zero then return end
			b.AnchorPoint=Vector2.new(.5,.5)
			local sz=b.Size
			b.Position+=UDim2.new(sz.X.Scale*.5,sz.X.Offset*.5,sz.Y.Scale*.5,sz.Y.Offset*.5)
			press=Instance.new("UIScale")
			press.Parent=b
		end
		move(win,press,if held then .08 else .16,{Scale=if held then .97 else 1})
	end
	local base,opacity=b.BackgroundColor3,b.BackgroundTransparency
	local inside,down=false,false
	local function update()
		compress(down)
		local t=if down then .19 elseif inside then .09 else 0
		if not marks then
			marks={}
			for _,child in b:GetChildren() do
				if child.Name=="Icon" and child:IsA("Frame") then
					for _,part in child:GetChildren() do
						if part:IsA("Path2D") then
							table.insert(marks,{Path=part,Base=part.Color3,Weight=part.Thickness})
						end
					end
				end
			end
		end
		for _,mark in marks do
			local tint=if down then ink elseif inside then accent or win.Accent else mark.Base
			move(win,mark.Path,if down then .08 else .13,{
				Color3=tint,Thickness=mark.Weight+(if down then .25 elseif inside then .12 else 0),
			})
		end
		if b.Name=="Settings" and b:FindFirstChild("Icon") then
			move(win,b.Icon,.23,{Rotation=if down then 38 elseif inside then 22.5 else 0})
		end
		move(win,b,if down then .08 else .13,{
			BackgroundColor3=base:Lerp(accent or win.Accent,t),
			BackgroundTransparency=if t>0 then math.min(opacity,.6) else opacity,
		})
	end
	b.MouseEnter:Connect(function() if Input.MouseEnabled then inside=true update() end end)
	b.MouseLeave:Connect(function() inside=false down=false update() end)
	b.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			down=true update()
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			down=false
			if i.UserInputType==Enum.UserInputType.Touch then inside=false end
			update()
		end
	end)
end
local function finish(win)
	if not win.Flying and not win.Intro then return end
	win.Intro=nil
	win.Flying=nil
	move(win,win.Scale,0,{Scale=win.AppliedScale or 1})
	move(win,win.Main,0,{Position=win.Rest,GroupTransparency=0})
	win.Main.Visible=not win.Minimized
	win.Gem.Visible=win.Minimized==true
	if win._finishGem then win:_finishGem() end
	win.Main.Interactable=true
end
local function make(class,parent,props)
	local obj = Instance.new(class)
	for k,v in props do
		if k=="Font" then v=if v==Enum.Font.GothamBold then boldFace else regular end
		obj[k]=v
	end
	obj.Parent=parent
	return obj
end
local function place(o,x,y,w,h)
	o.Position=px(math.round(x),math.round(y))
	o.Size=px(math.max(0,math.floor(w)),math.max(0,math.floor(h)))
	return o
end
local themeWindow,themeAccent
local function box(p,x,y,w,h,c,r,click)
	local o=make(if click then "TextButton" else "Frame",p,{
		BorderSizePixel=0,BackgroundTransparency=if c then 0 else 1,BackgroundColor3=c or bg})
	if click then
		o.Text=""
		o.AutoButtonColor=false
		o.Activated:Connect(click)
	end
	if r then
		local corner=themeWindow and themeWindow.CornerStyle
		if r>=5 and r<=14 and math.min(w,h)>2*r and math.max(w,h)>42 then
			if corner=="Sharp" then r=2 elseif corner=="Rounded" then r=math.min(r+4,16) end
		end
		make("UICorner",o,{CornerRadius=UDim.new(0,r)})
	end
	return place(o,x,y,w,h)
end
local function outline(o,c)
	return make("UIStroke",o,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=c or line,Thickness=1})
end
local function ringFor(field,target)
	local stroke=outline(target or field,themeAccent or blue)
	stroke.Transparency=1
	local function paint(focus)
		stroke.Color=themeAccent or blue
		if themeWindow then move(themeWindow,stroke,.13,{Transparency=if focus then .15 else 1}) end
	end
	field.Focused:Connect(function() paint(true) end)
	field.FocusLost:Connect(function() if field.Parent then paint(false) end end)
end
local function label(p,s,x,y,w,h,c,size,bold,center,wrap)
	local o=make("TextLabel",p,{BackgroundTransparency=1,Text=s,TextColor3=c or ink,
		TextSize=size or 13,Font=if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium,
		TextXAlignment=if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		TextWrapped=wrap or false,TextTruncate=if wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd})
	return place(o,x,y,w,h)
end
local function measure(s,width,size)
	return Text:GetTextSize(s,size or 13,regular,Vector2.new(math.max(1,width-4),10000)).Y+6
end
local function picture(p,id,x,y,w,h)
	return place(make("ImageLabel",p,{BackgroundTransparency=1,Image=id,ScaleType=Enum.ScaleType.Fit}),x,y,w,h)
end
-- Prism icons use a shared 24-unit grid. A curve stores two handles and its end.
