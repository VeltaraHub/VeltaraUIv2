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
	local d=if small then 34 else 48
	local tw=w-d-(if small then 50 else 76)
	local title=o.Title or page.Options.Title
	local subtitle=o.Subtitle or ""
	local eyebrow=if o.Badge and o.Badge~="" then math.max(18,measure(o.Badge,tw,11)) else 0
	local th=math.max(28,measure(title,tw,21))
	local sh=if subtitle~="" then measure(subtitle,tw,13)+3 else 0
	local h=math.max(84,eyebrow+th+sh+30)
	local banner=box(win.Scroll,1,2,w,h,panel,10)
	banner.Name="Banner"
	banner.ClipsDescendants=true
	local cx=w-(if small then 36 else 56)
	-- Carry the diagonal of the V into the edge of the header.
	for i=1,2 do
		local facet=box(banner,cx-d*.8+(i-1)*d*.72,-h/2,d*.62,2*h,a)
		facet.Rotation=27
		facet.BackgroundTransparency=if i==1 then .95 else .88
	end
	local y=math.floor((h-eyebrow-th-sh)/2)
	if eyebrow>0 then label(banner,o.Badge,16,y,tw,eyebrow,dim,11,true,false,true) end
	label(banner,title,16,y+eyebrow,tw,th,ink,20,true,false,true)
	if sh>0 then label(banner,subtitle,16,y+eyebrow+th+3,tw,sh-3,dim,13,false,false,true) end
	local x,top=cx-d/2,math.floor((h-d)/2)
	if o.Image then picture(banner,o.Image,x,top,d,d) else logo(banner,win.Options.Logo,x,top,d) end
	y=h+8
	local stats=o.Stats
	if o.LiveStats then
		stats={{Title="FPS",Value="—"},{Title="Ping",Value="—"},{Title="Session",Value="00:00:00"},
			{Title="Version",Value=o.Version or win.Options.Version or Veltara.Version or "2.8.0"}}
	elseif stats==nil then
		local count=0
		for _,p in win.Children do count+=#p.Children end
		stats={{Title="Pages",Value=#win.Children},{Title="Tabs",Value=count},{Title="Gem",Value=win.GemSize},{Title="Layout",Value=l.Cols.." col"}}
	end
	if stats and #stats>0 then
		local cols=math.min(if w<210 then 1 elseif w<465 then 2 else 4,#stats)
		local n=math.ceil(#stats/cols)*54
		local bar=box(win.Scroll,1,y,w,n,nil)
		bar.Name="Stats"
		box(bar,0,n-1,w,1,line)
		local labels={}
		for i,v in stats do
			local width=math.floor(w/cols)
			local x,sy=(i-1)%cols*width,math.floor((i-1)/cols)*54
			if x>0 then box(bar,x,sy+12,1,30,line) end
			label(bar,v.Title,x+12,sy+5,width-20,19,dim,12)
			labels[i]=label(bar,tostring(v.Value),x+12,sy+24,width-20,24,v.Color or ink,15,true)
		end
		if o.LiveStats then liveStats(win,labels) end
		y+=n+10
	end
	if o.QuickJump~=false and #win.Children>1 then
		local jumps=box(win.Scroll,1,y,w,1,panel,10)
		jumps.Name="QuickJump"
		label(jumps,"Quick Jump",14,4,w-28,34,ink,14,true)
		local cols=if w<354 then 1 else 2
		local width=math.floor((w-24-8*(cols-1))/cols)
		local n,offset=0,36
		local height=if Input.TouchEnabled then 44 else 38
		for _,p in win.Children do
			if p==page then continue end
			local x=12+(n%cols)*(width+8)
			local b=box(jumps,x,offset,width,height,nil,6,function() p:Select() end)
			feedback(win,b)
			icon(b,p.Options.Icon or "Star",4,0,22,height,dim)
			label(b,p.Options.Title,32,0,width-58,height,ink,13)
			icon(b,"Right",width-22,0,18,height,dim)
			n+=1
			if n%cols==0 then offset+=height+1 end
		end
		if n%cols~=0 then offset+=height+1 end
		jumps.Size=px(w,offset+6)
		y+=offset+18
	end
	local function detail(name,content)
		if type(content)=="table" then content=table.concat(content,"\n") end
		if not content or content=="" then return end
		local height=measure(content,w-28,13)
		local card=box(win.Scroll,1,y,w,height+44,nil)
		card.Name=name
		label(card,name,14,4,w-28,32,ink,14,true)
		label(card,content,14,36,w-28,height,dim,13,false,false,true)
		y+=height+50
	end
	detail("Changelog",o.Changelog)
	detail("Credits",o.Credits)
	local invite=o.DiscordInvite
	if type(invite)=="string" and invite~="" then
		if invite:match("^[%w_%-]+$") then invite="https://discord.gg/"..invite end
		local card=box(win.Scroll,1,y,w,82,panel,10)
		card.Name="Discord"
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
