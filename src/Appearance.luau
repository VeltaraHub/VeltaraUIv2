function Window:_splash()
	if self.ReduceMotion or not (self.Options.Loading or self.Options.Skeleton) or self.Minimized then return end
	local s=self.Main.Size
	local w,h=s.X.Offset,s.Y.Offset
	local plate=box(self.Main,0,0,w,h,bg,14,nil)
	plate.Active=true
	plate.Name="Loading"
	plate.ZIndex=18
	if self.Options.Skeleton then
		plate.ClipsDescendants=true
		local side=if w>=600 then math.floor(w*.22) else 0
		if side>0 then
			logo(plate,self.Options.Logo,16,13,32)
			for n=1,math.floor((h-66)/43) do box(plate,16,26+n*43,side-32,21,panel,6) end
		end
		local count=if w-side>=452 then 2 else 1
		local cw=math.floor((w-side-14)/count)-14
		box(plate,side+14,18,math.min(160,cw),22,line,7)
		for col=1,count do
			local x=side+14+(col-1)*(cw+14)
			for n=0,math.ceil(h/176)-1 do
				local card=box(plate,x,58+176*n,cw,161,panel,12)
				for j=0,3 do
					local bar=box(card,15,14+39*j,math.floor((cw-30)*(if j==0 then .45 else .92)),14,line,6)
					move(self,bar,.44,{BackgroundColor3=line:Lerp(self.Accent,.23)},.045*(j+col+n))
				end
			end
		end
		move(self,plate,.24,{Size=px(w,0)},.67,function() plate:Destroy() end)
		return
	end
	local y=math.floor(h/2)
	logo(plate,self.Options.Logo,w/2-25,y-54,50)
	label(plate,self.Options.Title or "VELTARA",0,y+4,w,31,ink,17,true,true)
	local track=box(plate,w/2-73,y+46,146,3,line,2)
	local progress=box(track,0,0,0,3,self.Accent,2)
	move(self,progress,.62,{Size=px(146,3)},0,function()
		if not plate.Parent then return end
		plate.ClipsDescendants=true
		move(self,plate,.22,{Size=px(w,0)},0,function() plate:Destroy() end)
	end)
end

function Window:SetBlur(enabled)
	if self.Blur~=(enabled==true) then self:_changed() end
	self.Blur=enabled==true
	if self.Blur and not self.Effect then
		self.Effect=make("BlurEffect",game:GetService("Lighting"),{Name="VeltaraBlur",Size=0})
	end
	if self.Effect then
		move(self,self.Effect,.18,{Size=if self.Blur and not self.Minimized then 12 else 0})
	end
end
function Window:SetTransparency(value)
	self.Transparency=math.clamp(value,0,.45)
	self:_changed()
	self.Main.BackgroundTransparency=self.Transparency
	self.Side.BackgroundTransparency=self.Transparency
	if self.SideTop and self.SideTop.Parent then
		self.SideTop.BackgroundTransparency=self.Transparency
		self.SideBottom.BackgroundTransparency=self.Transparency
	end
end
local themes=themeRegistry
if not themes.Prism then
for name,t in {
	Prism={blue,bg,panel},Midnight={rgb(175,150,255),rgb(17,13,32),rgb(37,29,57)},
	Lagoon={rgb(82,228,201),rgb(9,23,29),rgb(19,42,48)},Ember={rgb(255,172,106),rgb(30,19,20),rgb(51,34,34)},
	Arctic={rgb(24,99,190),rgb(239,244,251),rgb(255,255,255),rgb(21,32,51),rgb(68,83,106),rgb(198,211,229)},
	Amethyst={rgb(167,139,250),rgb(20,16,32),rgb(38,30,58)},
	Sakura={rgb(249,168,212),rgb(32,19,31),rgb(52,33,50)},
	Obsidian={rgb(190,190,200),rgb(12,12,14),rgb(28,28,32)},
	Aurora={rgb(45,212,191),rgb(8,20,26),rgb(16,40,45)},
	Crimson={rgb(251,113,133),rgb(28,13,20),rgb(53,25,34)},
} do themes[name]=t end
end
function Veltara:RegisterTheme(name,t)
	assert(type(name)=="string" and #name>0 and type(t)=="table","Expected theme name and colors")
	local v={t.Accent,t.Background or t.Window,t.Panel or t.Card,t.Text,t.Muted,t.Border}
	for i=1,6 do assert((i>3 and v[i]==nil) or typeof(v[i])=="Color3","Invalid theme color") end
	themes[name]=v
end
function Veltara.GetThemes()
	local list={}
	for name in themes do table.insert(list,name) end
	table.sort(list)
	return list
end
local defaults={ink,dim,line}
local fonts={Gotham={Enum.Font.GothamMedium,Enum.Font.GothamBold},SourceSans={Enum.Font.SourceSans,Enum.Font.SourceSansBold},Roboto={Enum.Font.Roboto,Enum.Font.Roboto},Code={Enum.Font.Code,Enum.Font.Code}}
local function paletteFor(win)
	local t=themes[win.Theme]
	bg,panel=t[2],t[3]
	themeWindow,themeAccent=win,win.Accent
	surface=if win.Theme=='Prism' then rgb(32,36,46) else panel:Lerp(bg,.35)
	sidebar=if win.Theme=='Prism' then rgb(19,21,27) else bg:Lerp(panel,.25)
	if not t[4] and bg.R*.3+bg.G*.59+bg.B*.11>.6 then t={t[1],bg,panel,themes.Arctic[4],themes.Arctic[5],themes.Arctic[6]} end
	ink,dim,line=t[4] or defaults[1],t[5] or defaults[2],t[6] or defaults[3]
	regular,boldFace=table.unpack(fonts[win.Font])
end
local function change(win,key,value)
	win[key]=value
	win:_changed()
	win:_queue()
end
function Window:SetScale(v) self.Pos=nil change(self,"UIScale",math.clamp(v,.75,1.4)) end
function Window:SetSidebarWidth(v) change(self,"SidebarWidth",if v then math.clamp(v,128,280) else nil) end
function Window:SetAnimationSpeed(v) change(self,"AnimationSpeed",math.clamp(v,.5,2)) end
function Window:SetFont(name) assert(fonts[name],"Unsupported font") change(self,"Font",name) end
function Window:SetTitle(title) self.Options.Title=title self:_queue() end
function Window:SetSidebarCollapsed(v) self.Collapsed=v self:_queue() end
function Window:SetToggleKey(key)
	if key~=nil and (typeof(key)~="EnumItem" or key.EnumType~=Enum.KeyCode or key==Enum.KeyCode.Unknown) then return false end
	for _,c in self.Shortcuts do
		if key and (c.Key==key or c.Value==key) then return false end
	end
	self.Options.ToggleKey=key
	self:_changed()
	self:_queue()
	return true
end
function Window:SetTheme(name)
	assert(themes[name],"Unknown theme")
	self.Theme=name
	self:SetAccent(themes[name][1])
end
local Http=game:GetService("HttpService")
