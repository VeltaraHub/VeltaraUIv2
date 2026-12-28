local sessionStart=os.clock()
local function liveStats(win,labels)
	local frames,elapsed=0,0
	local function update()
		local seconds=math.floor(os.clock()-sessionStart)
		labels[3].Text=string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
		local ok,latency=pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
		labels[2].Text=if ok and latency then math.round(latency*1000).." ms" else "—"
	end
	update()
	win:Track(game:GetService("RunService").PreRender:Connect(function(dt)
		if win.Dead or not win.Main.Visible or not labels[1].Parent then return end
		frames+=1
		elapsed+=dt
		if elapsed>=1 then
			labels[1].Text=tostring(math.round(frames/elapsed))
			frames,elapsed=0,0
			update()
		end
	end),true)
end

local function dashboard(win,l,page)
	local o=page.Options.Banner
	local w,a=l.Body-8,win.Accent
	local small=w<360
	local tw=w-(if small then 90 else 142)
	local title=o.Title or page.Options.Title
	local subtitle=o.Subtitle or ""
	local th=math.max(30,measure(title,tw,22))
	local sh=measure(subtitle,tw,13)
	local h=math.max(130,th+sh+68)
	local banner=box(win.Scroll,1,2,w,h,Color3.new(1,1,1),12)
	banner.Name="Banner"
	outline(banner,line)
	make("UIGradient",banner,{Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,if bg.R>.5 then panel else rgb(14,24,45)),
		ColorSequenceKeypoint.new(.6,bg:Lerp(a,.18)),
		ColorSequenceKeypoint.new(1,bg:Lerp(a,.38)),
	}),Rotation=16})
	banner.ClipsDescendants=true
	local d=if small then 46 else 64
	local cx,cy=w-(if small then 40 else 78),math.floor(h/2)
	for i=1,3 do
		local r=d/2+i*18
		local ring=box(banner,cx-r,cy-r,r*2,r*2,nil,r)
		outline(ring,a).Transparency=.65+i*.08
	end
	for i=1,20 do
		local n=if i%6==0 then 3 else 1
		local star=box(banner,w-10-(i*47)%math.floor(w*.43),8+(i*71)%(h-16),n,n,ink,2)
		star.BackgroundTransparency=.32+.11*(i%5)
	end
	local badge=box(banner,16,16,math.min(133,w-32),22,bg:Lerp(a,.14),11)
	outline(badge,a).Transparency=.58
	label(badge,o.Badge or "VELTARA  /  PRISM",4,0,math.min(125,w-40),22,a,11,true,true)
	label(banner,title,16,45,tw,th,ink,20,true,false,true)
	label(banner,subtitle,16,51+th,tw,sh,dim,13,false,false,true)
	local tile=box(banner,cx-d/2,cy-d/2,d,d,if bg.R>.5 then bg else rgb(17,24,39),16)
	outline(tile,panel:Lerp(a,.56))
	if o.Image then picture(tile,o.Image,4,4,d-8,d-8) else logo(tile,win.Options.Logo,d*.19,d*.19,math.floor(d*.62)) end
	if win.Enter and not win.ReduceMotion then
		local dest=tile.Position
		tile.Position=dest+px(10,0)
		move(win,tile,.36,{Position=dest})
	end
	local y=h+14
	local stats=o.Stats
	if o.LiveStats then
		stats={{Title="FPS",Value="—"},{Title="Ping",Value="—"},{Title="Session",Value="00:00:00"},
			{Title="Version",Value=o.Version or win.Options.Version or Veltara.Version or "2.7.0"}}
	elseif stats==nil then
		local count=0
		for _,p in win.Children do count+=#p.Children end
		stats={{Title="Pages",Value=#win.Children},{Title="Tabs",Value=count},{Title="Gem",Value=win.GemSize},{Title="Layout",Value=l.Cols.." col"}}
	end
	if stats and #stats>0 then
		local cols=math.min(if w<210 then 1 elseif w<465 then 2 else 4,#stats)
		local n=math.ceil(#stats/cols)*62
		local bar=box(win.Scroll,1,y,w,n,panel,10)
		bar.Name="Stats"
		outline(bar)
		local labels={}
		for i,v in stats do
			local width=math.floor(w/cols)
			local x,sy=(i-1)%cols*width,math.floor((i-1)/cols)*62
			if x>0 then box(bar,x,sy+14,1,34,line) end
			label(bar,string.upper(v.Title),x+12,sy+8,width-20,19,dim,11,true)
			labels[i]=label(bar,tostring(v.Value),x+12,sy+27,width-20,24,v.Color or (if i%2==1 then a else ink),15,true)
		end
		if o.LiveStats then liveStats(win,labels) end
		y+=n+12
	end
	if o.QuickJump~=false and #win.Children>1 then
		local jumps=box(win.Scroll,1,y,w,1,panel,10)
		jumps.Name="QuickJump"
		outline(jumps)
		label(jumps,"Quick Jump",14,4,w-28,34,ink,15,true)
		local cols=if w<344 then 1 else 2
		local width=math.floor((w-24-8*(cols-1))/cols)
		local n,offset=0,40
		local height=42
		for _,p in win.Children do
			if p==page then continue end
			local x=12+(n%cols)*(width+8)
			local b=box(jumps,x,offset,width,height,bg,7,function() p:Select() end)
			outline(b)
			feedback(win,b)
			icon(b,p.Options.Icon or "Star",8,0,22,height,a)
			label(b,p.Options.Title,36,0,width-66,height,ink,13,true)
			icon(b,"Right",width-27,0,18,height,dim)
			n+=1
			if n%cols==0 then offset+=height+7 end
		end
		if n%cols~=0 then offset+=height+7 end
		jumps.Size=px(w,offset+6)
		y+=offset+18
	end
	local function detail(name,content)
		if type(content)=="table" then content=table.concat(content,"\n") end
		if not content or content=="" then return end
		local height=measure(content,w-28,13)
		local card=box(win.Scroll,1,y,w,height+50,panel,10)
		card.Name=name
		outline(card)
		label(card,name,14,4,w-28,32,ink,14,true)
		label(card,content,14,36,w-28,height,dim,13,false,false,true)
		y+=height+62
	end
	detail("Changelog",o.Changelog)
	detail("Credits",o.Credits)
	local invite=o.DiscordInvite
	if type(invite)=="string" and invite~="" then
		if invite:match("^[%w_%-]+$") then invite="https://discord.gg/"..invite end
		local card=box(win.Scroll,1,y,w,82,panel,10)
		card.Name="Discord"
		outline(card)
		label(card,"Discord invite",14,4,w-28,28,ink,14,true)
		local field=inputBox(card,"Invite","",12,35,w-24,35)
		field.Text=invite
		field.Focused:Connect(function()
			task.defer(function()
				if not field.Parent or not field:IsFocused() then return end
				field.CursorPosition=#invite+1
				field.SelectionStart=1
			end)
		end)
		field.FocusLost:Connect(function() field.Text=invite end)
		y+=94
	end
	return y
end
