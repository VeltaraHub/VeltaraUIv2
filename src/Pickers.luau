function Window:_dropdown(c,anchor)
	local o=c.Options
	local multi=c.Kind=="MultiDropdown"
	local top=if o.Searchable==false then 40 else 80
	local footer=if multi or o.AllowNull then 48 else 8
	local count=math.min(math.max(1,#o.Items),math.max(1,math.floor(tonumber(o.MaxVisible) or 7)))
	local pane,w,h=self:_float(anchor,288,top+count*38+footer,o.Title or "Select")
	self.Open=c
	if c.Chevron then move(self,c.Chevron,.18,{Rotation=180}) end
	local search=if o.Searchable~=false then inputBox(pane,"Filter","Search options…",12,40,w-24,32) else nil
	local list=scroll(pane)
	list.Name="Options"
	place(list,10,top,w-20,h-top-footer)
	local done
	local dx=if o.AllowNull then 86 else 12
	if multi then done=chip(pane,"Done",dx,h-43,w-dx-12,33,true,self.Accent,function() self:_dismiss() end) end
	if o.AllowNull then
		local clear=chip(pane,"Clear",12,h-43,if multi then 68 else w-24,33,false,self.Accent,function()
			self:_dismiss()
			c:Set(if multi then {} else nil)
		end)
		clear.Name="Clear"
	end
	local function refresh(reset)
		if not pane.Parent then return end
		local old=if reset then 0 else list.CanvasPosition.Y
		local query=if search then string.lower(search.Text) else ""
		list:ClearAllChildren()
		local y=0
		for _,item in o.Items do
			if not string.find(string.lower(tostring(item)),query,1,true) then continue end
			local selected=if multi then table.find(c.Value,item)~=nil else item==c.Value
			local n=math.max(38,measure(tostring(item),w-70)+12)
			local b=box(list,1,y,w-27,n-3,if selected then panel:Lerp(self.Accent,.16) else bg,7,function()
				if multi then
					local values=c:Get()
					local i=table.find(values,item)
					if i then
						if #values==1 and o.AllowNull==false then return end
						table.remove(values,i)
					else table.insert(values,item) end
					c:Set(values)
					refresh(false)
				else
					self:_dismiss()
					c:Set(if selected and o.AllowNull then nil else item)
				end
			end)
			b.Name=tostring(item)
			feedback(self,b)
			label(b,tostring(item),10,0,w-70,n-3,if selected then self.Accent else ink,13,false,false,true)
			if selected then icon(b,"Check",w-56,0,22,n-3,self.Accent) end
			y+=n
		end
		if done then done.TextLabel.Text="Done  ·  "..#c.Value.." selected" end
		if y==0 then label(list,"No matches",0,0,w-24,36,dim,13,false,true) end
		resizeCanvas(list,w-20,y,list.Size.Y.Offset,old)
	end
	if search then search:GetPropertyChangedSignal("Text"):Connect(function() refresh(true) end) end
	refresh(true)
end

local function parseHex(s)
	local hex=type(s)=="string" and s:match("^%s*#?(%x%x%x%x%x%x)%s*$")
	return if hex then Color3.fromHex(hex) else nil
end
function Window:_color(c,anchor)
	local allowAlpha=c.Options.AllowAlpha==true
	local alpha=if allowAlpha then c.Alpha or 1 else 1
	local recent=self.RecentColors or {}
	self.RecentColors=recent
	local extra=(if allowAlpha then 35 else 0)+(if #recent>0 then 36 else 0)
	local pane,w,h=self:_float(anchor,300,384+extra,c.Options.Title or "Color")
	self.Open=c
	local body=scroll(pane)
	place(body,0,38,w,h-88)
	local white=rgb(255,255,255)
	local hue,sat,val=c.Value:ToHSV()
	local sw=w-28
	local sh=math.clamp(h-245-extra,78,139)
	local sv=box(body,12,8,sw,sh,white,6)
	local light=box(sv,0,0,sw,sh,white,6)
	make("UIGradient",light,{Transparency=NumberSequence.new(0,1)})
	local shade=box(sv,0,0,sw,sh,rgb(0,0,0),6)
	make("UIGradient",shade,{Transparency=NumberSequence.new(1,0),Rotation=90})
	local thumb=box(sv,0,0,11,11,nil,6)
	thumb.AnchorPoint=Vector2.new(.5,.5)
	outline(thumb,white).Thickness=2
	local track=box(body,12,sh+16,sw,17,white,6)
	local keys={}
	for i=0,6 do table.insert(keys,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
	make("UIGradient",track,{Color=ColorSequence.new(keys)})
	local handle=box(track,0,-2,6,21,white,3)
	handle.AnchorPoint=Vector2.new(.5,0)
	outline(handle,bg)
	local sample=box(body,12,sh+46,34,32,c.Value,7)
	local hex=inputBox(body,"Hex","#RRGGBB",54,sh+46,104,32)
	local stats=label(body,"",164,sh+42,w-180,40,dim,11,false,true,true)
	local channels={}
	local cw=sw/3
	for i,name in {"R","G","B"} do
		local x=12+(i-1)*cw
		label(body,name,x,sh+87,20,30,dim,12,true,true)
		channels[i]=inputBox(body,name,"0",x+21,sh+87,cw-24,30)
	end
	local fade,opacity,marker
	local paletteY=sh+127
	local aw=sw-88
	if allowAlpha then
		opacity=label(body,"",12,paletteY,86,25,dim,12,true)
		fade=box(body,100,paletteY+5,aw,15,white,5)
		make("UIGradient",fade,{Transparency=NumberSequence.new(1,0)})
		marker=box(fade,0,-3,6,21,white,3)
		marker.AnchorPoint=Vector2.new(.5,0)
		outline(marker,bg)
		paletteY+=35
	end
	local function paint(exact)
		sv.BackgroundColor3=Color3.fromHSV(hue,1,1)
		thumb.Position=UDim2.fromScale(sat,1-val)
		handle.Position=UDim2.new(hue,0,0,-2)
		sample.BackgroundColor3=exact or Color3.fromHSV(hue,sat,val)
		local color=sample.BackgroundColor3
		hex.Text="#"..color:ToHex():upper()
		hex.TextColor3=ink
		for i,v in {color.R,color.G,color.B} do
			channels[i].Text=tostring(math.round(v*255))
			channels[i].TextColor3=ink
		end
		if fade then
			sample.BackgroundTransparency=1-alpha
			fade.BackgroundColor3=color
			marker.Position=UDim2.new(alpha,0,0,-3)
			opacity.Text="Alpha "..math.round(alpha*100).."%"
		end
		stats.Text=string.format("H %d°\nS %d  V %d",math.round(hue*360),math.round(sat*100),math.round(val*100))
	end
	local function choose(color,newAlpha)
		if allowAlpha and newAlpha~=nil then alpha=math.clamp(newAlpha,0,1) end
		hue,sat,val=color:ToHSV()
		paint(color)
	end
	local function applyHex()
		local color=parseHex(hex.Text)
		if not color then hex.TextColor3=rgb(255,128,143) return false end
		hex.TextColor3=ink
		if color:ToHex()~=sample.BackgroundColor3:ToHex() then choose(color) end
		return true
	end
	local function applyRGB()
		local values={}
		local current=sample.BackgroundColor3
		local original={current.R,current.G,current.B}
		local changed=false
		for i,field in channels do
			local n=tonumber(field.Text)
			if not n or n<0 or n>255 or n%1~=0 then
				field.TextColor3=rgb(255,128,143)
				return false
			end
			field.TextColor3=ink
			values[i]=n
			if math.round(original[i]*255)~=n then changed=true end
		end
		if changed then choose(rgb(values[1],values[2],values[3])) end
		return true
	end
	for _,field in channels do field.FocusLost:Connect(applyRGB) end
	hex.FocusLost:Connect(applyHex)
	local function bind(target,name)
		local hit=box(target,0,0,target.Size.X.Offset,target.Size.Y.Offset,nil,nil,function() end)
		hit.Name=name
		if name~="SV" then
			hit.Size=px(target.Size.X.Offset,29)
			hit.Position=px(0,-6)
		end
		local function update(pos)
			local origin=hit.AbsolutePosition
			local x=math.clamp((pos.X-origin.X)/math.max(1,hit.AbsoluteSize.X),0,1)
			if name=="Alpha" then
				alpha=x
				paint(sample.BackgroundColor3)
				return
			elseif name=="Hue" then hue=x
			else sat=x val=1-math.clamp((pos.Y-origin.Y)/math.max(1,hit.AbsoluteSize.Y),0,1) end
			paint()
		end
		hit.InputBegan:Connect(function(i)
			if pointer(i) then body.ScrollingEnabled=false update(i.Position) end
		end)
		self:_drag(hit,update,function() body.ScrollingEnabled=true end)
	end
	bind(sv,"SV")
	bind(track,"Hue")
	if fade then bind(fade,"Alpha") end
	local per=math.max(1,math.floor(sw/31))
	local colors=c.Options.Colors or palette
	for i,col in colors do
		local b=box(body,14+(i-1)%per*31,paletteY+math.floor((i-1)/per)*32,24,24,col,12,function() choose(col) end)
		outline(b,line)
	end
	local bottom=paletteY+math.ceil(#colors/per)*32
	if #recent>0 then
		label(body,"Recent",12,bottom,54,24,dim,12,true)
		local count=math.max(1,math.floor((sw-58)/31))
		for i,col in recent do
			local b=box(body,70+(i-1)%count*31,bottom+math.floor((i-1)/count)*32,24,24,col,12,function() choose(col) end)
			b.Name="Recent"..i
			outline(b,line)
		end
		bottom+=math.ceil(#recent/count)*32
	end
	local function apply()
		if not applyHex() or not applyRGB() then return end
		local color=sample.BackgroundColor3
		for i,old in recent do
			if old:ToHex()==color:ToHex() then table.remove(recent,i) break end
		end
		table.insert(recent,1,color)
		if #recent>6 then table.remove(recent) end
		self:_dismiss()
		c:Set(color,false,if allowAlpha then alpha else nil)
	end
	self.Picker={Apply=apply,Choose=choose}
	chip(pane,"Cancel",12,h-42,(sw-8)/2,32,false,self.Accent,function() self:_dismiss() end)
	chip(pane,"Apply",16+sw/2,h-42,(sw-8)/2,32,true,self.Accent,apply)
	body.CanvasSize=px(0,bottom+4)
	paint(c.Value)
end
