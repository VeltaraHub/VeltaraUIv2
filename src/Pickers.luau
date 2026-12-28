-- Floating picker. Rows live only while visible, plus two rows of overscan.
function Window:_dropdown(c,anchor)
	local o=c.Options
	local multi=c.Kind=="MultiDropdown"
	local meta=o.ItemMeta or {}
	local cap=math.max(1,math.floor(tonumber(o.MaxSelection) or math.huge))
	local bulk=multi and o.BulkActions~=false
	local top=if o.Searchable==false then 40 else 80
	local footer=if multi or o.AllowNull then 48 else 8
	local rowH=if Input.TouchEnabled then 44 else 38
	local count=math.min(math.max(1,#o.Items),math.max(1,math.floor(tonumber(o.MaxVisible) or 7)))
	local rich=next(meta)~=nil
	local desired=count*rowH
	for i=1,math.min(count,#o.Items) do
		local m=meta[o.Items[i]]
		if m and m.Description and m.Description~="" then desired+=18 end
		if m and m.Group and i==1 then desired+=26 end
	end
	if bulk then top+=38 end
	local pane,w,h=self:_float(anchor,if rich or multi then 332 else 288,top+desired+footer,o.Title or "Select")
	self.Open=c
	if c.Chevron then move(self,c.Chevron,.18,{Rotation=180}) end
	local search=if o.Searchable~=false then inputBox(pane,"Filter","Search options…",12,40,w-24,32) else nil
	local list=scroll(pane)
	list.Name="Options"
	place(list,10,top,w-20,h-top-footer)
	local done,refresh
	local chosen,eligible,rows,live={},{},{},{}
	local function submit(values)
		if #values==0 and o.AllowNull==false then return end
		c:Set(values)
		if self.Floating==pane.Parent and self.Open==c then refresh(false) end
	end
	local function toggle(value)
		if not multi then
			self:_dismiss()
			c:Set(if value==c.Value and o.AllowNull then nil else value)
			return
		end
		local values=c:Get()
		local i=table.find(values,value)
		if i then table.remove(values,i)
		elseif #values<cap then table.insert(values,value)
		else return end
		submit(values)
	end
	-- Bulk commands preserve filtered-out and disabled values, including their order.
	local function batch(action)
		local values={}
		for _,v in c.Value do
			if action=="SelectAll" or not eligible[v] then table.insert(values,v) end
		end
		if action~="Clear" then
			for _,v in o.Items do
				if #values>=cap then break end
				if eligible[v] and not chosen[v] then table.insert(values,v) end
			end
		end
		submit(values)
	end
	if bulk then
		local bw=math.floor((w-36)/3)
		for i,action in {"SelectAll","Clear","Invert"} do
			local b=chip(pane,if i==1 then "Select all" else action,12+(bw+6)*(i-1),top-38,bw,31,false,self.Accent,function() batch(action) end)
			b.Name=action
		end
	end
	if multi then
		done=chip(pane,"Done",12,h-43,w-24,33,true,self.Accent,function() self:_dismiss() end)
		done.Name="Done"
	elseif o.AllowNull then
		local clear=chip(pane,"Clear",12,h-43,w-24,33,false,self.Accent,function()
			self:_dismiss()
			c:Set(nil)
		end)
		clear.Name="Clear"
	end
	local function draw(r)
		if r.Header then
			local heading=label(list,r.Header,9,r.Y,w-40,r.Height,dim,12,true)
			heading.Name="GroupHeader"
			return heading
		end
		local v=r.Value
		local m=meta[v] or {}
		local selected=chosen[v]
		local blocked=m.Disabled or (multi and not selected and #c.Value>=cap)
		local tint=if blocked then dim elseif selected then self.Accent else ink
		local n=r.Height-3
		local b=box(list,1,r.Y,w-27,n,if selected then panel:Lerp(self.Accent,.16) else bg,7,function() toggle(v) end)
		b.Name=tostring(v)
		if blocked then b.Interactable=false else feedback(self,b) end
		local x=if m.Icon then 37 else 10
		if m.Icon then icon(b,m.Icon,9,0,21,n,tint) end
		local room=w-61-x
		local titleH=if r.Detail then n-20 else n
		local title=label(b,r.Title,x,0,room,titleH,tint,13,false,false,r.Wrap)
		if blocked then title.TextTransparency=.22 end
		if r.Detail then label(b,m.Description,x,titleH-3,room,19,dim,12) end
		if selected then icon(b,"Check",w-56,0,22,n,tint)
		elseif m.Disabled then icon(b,"Shield",w-56,0,22,n,dim) end
		return b
	end
	local function paintVisible()
		if self.Open~=c or self.Floating~=pane.Parent or not list.Parent then return end
		local y=list.CanvasPosition.Y
		local low,high=y-rowH*2,y+list.Size.Y.Offset+rowH*2
		local i,last=1,#rows+1
		while i<last do
			local mid=math.floor((i+last)/2)
			if rows[mid].Y+rows[mid].Height<low then i=mid+1 else last=mid end
		end
		for index,node in live do
			if index<i or rows[index].Y>high then node:Destroy() live[index]=nil end
		end
		while rows[i] and rows[i].Y<=high do
			if not live[i] then live[i]=draw(rows[i]) end
			i+=1
		end
	end
	refresh=function(reset)
		if self.Open~=c or self.Floating~=pane.Parent then return end
		local old=if reset then 0 else list.CanvasPosition.Y
		local query=if search then string.lower(search.Text) else ""
		table.clear(chosen)
		table.clear(eligible)
		if multi then for _,v in c.Value do chosen[v]=true end
		elseif c.Value~=nil then chosen[c.Value]=true end
		local groups,order,pinned={},{},{}
		for _,v in o.Items do
			local m=meta[v]
			local title=if m and m.Title then tostring(m.Title) else tostring(v)
			local group=if m and m.Group then tostring(m.Group) else ""
			local desc=if m then m.Description or "" else ""
			if query~="" and not string.find(string.lower(title.." "..group.." "..desc.." "..tostring(v)),query,1,true) then continue end
			if not (m and m.Disabled) then eligible[v]=true end
			local record={Value=v,Title=title,Detail=desc~=""}
			if o.SelectedFirst and chosen[v] then table.insert(pinned,record)
			else
				if not groups[group] then groups[group]={} table.insert(order,group) end
				table.insert(groups[group],record)
			end
		end
		list:ClearAllChildren()
		table.clear(rows)
		table.clear(live)
		local y=0
		local function addGroup(name,group)
			if name~="" then
				table.insert(rows,{Header=name,Y=y,Height=26})
				y+=26
			end
			for _,r in group do
				local m=meta[r.Value]
				local n=rowH
				-- Keep long lists cheap. Wrapped titles on short lists retain legacy sizing.
				if #o.Items<=80 then
					r.Wrap=true
					n=math.max(n,measure(r.Title,w-(if m and m.Icon then 98 else 71))+12)
				end
				r.Height=n+(if r.Detail then 18 else 0)
				r.Y=y
				y+=r.Height
				table.insert(rows,r)
			end
		end
		if #pinned>0 then addGroup("Selected",pinned) end
		for _,group in order do addGroup(group,groups[group]) end
		if done then
			local suffix=if cap<math.huge then " / "..cap else ""
			done.TextLabel.Text="Done  ·  "..#c.Value..suffix.." selected"
		end
		if y==0 then label(list,"No matches",0,0,w-24,36,dim,13,false,true) end
		resizeCanvas(list,w-20,y,list.Size.Y.Offset,old)
		paintVisible()
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(paintVisible)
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
