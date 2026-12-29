local R=game:GetService("ReplicatedStorage").Shinobi
local W=require(R.World)
local Q=require(script.Parent.Brush)
local V=Vector2.new
local function projection(p)
 local x=p.X<40 and .374+p.X*.00455 or .556+(p.X-40)*.00327
 local y=p.Z>0 and .767+p.Z*.00189 or .554+(p.Z+60)*.00355
 return V(x,y)
end
local function ground(uv)
 local x=uv.X<.556 and (uv.X-.374)/.00455 or 40+(uv.X-.556)/.00327
 local z=uv.Y<.767 and (uv.Y-.554)/.00355-60 or (uv.Y-.767)/.00189
 local p=Vector3.new(x,0,z)
 return Vector3.new(x,W.base(p),z)
end
local caps=utf8
local function lower(text)
 return string.lower((text:gsub("[\208\209][\128-\191]",function(c)
  local n=caps.codepoint(c)
  if n>=1040 and n<=1071 then return caps.char(n+32) end
  if n==1025 then return "ё" end
  return c
 end)))
end
local colors={["Боссы"]="ff5744",["Миссии"]="ffba40",["Место"]="eff1fb",["Жители"]="72f5b5",["Полигон"]="b999ff"}
local icons={19,12,16,17,10,5,9,7,18,21,11,26,32,31,8,47,5,12,47,5,12,19,10,11,5,16,16}
return function(UI)
function UI:page_map(p)
 Q.frame(p,-1200,-660,4000,2300,"101928",.055)
 Q.shade(p,-180,0,1800,900,"332047",.45,1,16)
 Q.streak(p,31,65,461,75,"9c3025",-2)
 self:exit(p)
 local here=self.me and self.me[3] or W.spawn
 local side=Q.panel(p,42,99,433,754,"141b2d","b18554",.02)
 Q.streak(side,-11,-20,459,76,"b23a23",-2)
 Q.text(side,22,-14,390,59,"КАРТА ДОЛИНЫ",34,Q.cream,"center",true,Q.bold).Rotation=-2
 Q.rule(side,19,64,395,"dca766")
 local field=Q.new("TextBox",side,18,84,397,49)
 field.BackgroundColor3=Q.C("28334b") field.BackgroundTransparency=.04 field.PlaceholderText="   Поиск места"
 field.TextSize=21 field.Font=Q.font field.TextColor3=Q.C("fff1ce") field.PlaceholderColor3=Q.C("b8bcc9")
 field.ClearTextOnFocus=false field.Text=self.query or ""
 Q.edge(field,"5b6481",1) Q.round(field,4) self.mapSearch=field
 for i,name in ipairs({"Все","Боссы","Миссии","Жители"}) do
  Q.button(side,18+(i-1)*100,146,94,39,name,function() self.filter=i self:refresh() end,i==self.filter and "fire" or "dark",16)
 end
 local scroll=Q.new("ScrollingFrame",side,18,200,401,470)
 scroll.ScrollBarThickness=4 scroll.ScrollBarImageColor3=Q.C("ffac56")
 Q.button(side,18,686,395,46,self.waypoint and "Снять свою метку" or "К текущей цели",function() self.waypoint=nil self.guide=true self:show("play") end,"dark",19)
 local back=Q.panel(p,537,49,840,810,"0d1524","cc9e66",.03)
 for _,x in ipairs({-4,832}) do
  for _,y in ipairs({-4,802}) do Q.diamond(back,x+6,y+6,15,"e3ac56") end
 end
 local heading=Q.frame(p,1411,166,124,152)
 Q.disk(heading,10,26,102,"21283a","b9986b",2)
 Q.disk(heading,20,36,82,"171b2d","665743",1)
 for i=0,15 do
  local a=i*math.pi/8
  local n=Q.frame(heading,60+46*math.sin(a),75-46*math.cos(a),2,5,"f9cc7c") n.Rotation=i*22.5
 end
 Q.text(heading,43,-12,36,37,"С",23,Q.gold,"center",true,Q.bold)
 Q.diamond(heading,61,62,20,"ef5427") Q.diamond(heading,61,91,20,"f3dec2")
 Q.frame(heading,58,56,6,40,"ffcd6d")
 Q.disk(heading,55,71,12,"221c32","e6ba71",2)
 local scaleLabel=Q.text(p,1407,554,123,46,"",21,Q.gold,"center",true,Q.bold)
 local chart=Q.frame(p,534,51,846,806) chart.ClipsDescendants=true
 local origin=V(423,400)
 local options={"Все","Боссы","Миссии","Жители"}
 self.mapOffset=self.mapOffset or V(0,0)
 local function set(name,pin)
  self.waypoint={name=name,p=pin} self.guide=true
  self:notify("Метка  •  "..name) self:show("play")
 end
 local function draw()
  chart:ClearAllChildren() scroll:ClearAllChildren()
  local z=self.zoom local scale=797*z
  scaleLabel.Text=("%.1f ×"):format(z)
  local window=math.max(0,(z-1)*398)
  local offset=V(math.clamp(self.mapOffset.X,-window,window),math.clamp(self.mapOffset.Y,-window,window))
  self.mapOffset=offset
  local start=origin-V(scale/2,scale/2)+offset
  local map=Q.sprite(chart,start.X,start.Y,scale,scale,"valley_map")
  -- Keep the district plan in the same world projection as the waypoint pins.
  local function footprint(x,y,w,h,tint,alpha)
   local lo=start+projection(Vector3.new(x-w/2,0,y-h/2))*scale
   local hi=start+projection(Vector3.new(x+w/2,0,y+h/2))*scale
   Q.frame(chart,lo.X,lo.Y,hi.X-lo.X,hi.Y-lo.Y,tint,alpha)
  end
  footprint(0,14,150,6,"f5cd91",.25)
  footprint(0,-24,145,4,"f5cd91",.25)
  for _,side in ipairs({-1,1}) do
   footprint(side*59,4,3.8,79,"f5cd91",.2)
   footprint(side*46,4,3,77,"f5cd91",.2)
  end
  for _,b in ipairs(W.boxes) do
   if b.kind=="house" and b.p.Z>-44 and math.abs(b.p.X)>32 then
    footprint(b.p.X,b.p.Z,9,9,"422531",.13)
    footprint(b.p.X,b.p.Z-.6,8,7,b.size.Y>=8 and "3c6874" or "ae5035",.05)
    footprint(b.p.X,b.p.Z-.6,7,1,"f7c784",.17)
   end
  end
  local council=start+projection(Vector3.new(-16,0,-35))*scale
  Q.disk(chart,council.X-22*z,council.Y-22*z,44*z,"bb432b","ffe3ae",2)
  Q.disk(chart,council.X-14*z,council.Y-14*z,28*z,"266276","f4bf62",2)
  local track=Q.hit(chart,0,0,846,806) track.Name="Поставить метку"
  track.InputBegan:Connect(function(input)
   if input.UserInputType==Enum.UserInputType.MouseButton1 then self.mapPress=V(input.Position.X,input.Position.Y) end
  end)
  track.InputEnded:Connect(function(input)
   if input.UserInputType~=Enum.UserInputType.MouseButton1 or not self.mapPress then return end
   local delta=V(input.Position.X,input.Position.Y)-self.mapPress self.mapPress=nil
   if delta.Magnitude>7 then self.mapOffset+=delta/self.fit.Scale self.mapDraw() return end
   local uv=((V(input.Position.X,input.Position.Y)-chart.AbsolutePosition)/self.fit.Scale-start)/scale
   local pos=ground(uv)
   if math.abs(pos.X)<=145 and pos.Z>=-221 and pos.Z<=52 then set("Своя метка",pos)
   else self:notify("Выбери точку внутри долины") end
  end)
  local home=start+projection(here)*scale
  local goal=self.waypoint and self.waypoint.p or self.snapshot and self.snapshot.goal
  if goal then
   local where=start+projection(goal)*scale
   local length=(where-home).Magnitude
   if length>35 then
    for i=15,length-14,11 do
     local point=home:Lerp(where,i/length)
     Q.disk(chart,point.X-2.8,point.Y-2.8,5.6,"ffd477","562e1c",1)
    end
   end
   Q.diamond(chart,where.X,where.Y,18,"ffa625")
  end
  if z<1.6 then
   for _,region in ipairs({{.26,.105,"ОЗЕРО ЦАПЛИ"},{.74,.34,"ВОСТОЧНЫЙ ЛАГЕРЬ"},{.14,.48,"ХРАМ"},{.684,.743,"АЛЫЙ ВЕТЕР"},{.58,.933,"АРЕНА"}}) do
    local mid=start+V(region[1],region[2])*scale
    Q.fit(Q.text(chart,mid.X-99,mid.Y-13,198,26,region[3],16,"ffebc1","center",true,Q.bold))
   end
  end
  local list={}
  for i,s in ipairs(W.spots) do
   if (self.filter==1 or s[3]==options[self.filter]) and string.find(lower(s[1]),lower(field.Text),1,true) then
    table.insert(list,{i,s,(s[2]-here).Magnitude})
   end
  end
  table.sort(list,function(a,b) return a[3]<b[3] end)
  local occupied={home,home+V(0,30)}
  for j,rec in ipairs(list) do
   local i,s,dist=rec[1],rec[2],rec[3] local tint=colors[s[3]] or Q.gold
   local y=(j-1)*75
   local button=Q.hit(scroll,2,y+2,386,65,function() set(s[1],s[2]) end)
   button.BackgroundColor3=Q.C("ffffff") button.BackgroundTransparency=.06
   Q.fade(button,"283249","161c31",82) Q.edge(button,"414967") Q.round(button,3)
   Q.icon(button,8,7,51,icons[i],tint,nil,true)
   Q.fit(Q.text(button,72,5,233,31,s[1],21,Q.cream))
   Q.fit(Q.text(button,72,34,236,26,s[3],16,tint))
   Q.text(button,296,11,78,43,math.floor(dist+.5).." м",18,Q.muted,"right")
   local at=start+projection(s[2])*scale
   local target=at
   for attempt=1,48 do
    local collision=z==1 and (target.X<20 or target.X>826 or target.Y<20 or target.Y>786)
    for _,other in ipairs(occupied) do if (other-target).Magnitude<41 then collision=true break end end
    if not collision then break end
    local theta=attempt*2.39996
    target=at+V(math.cos(theta),math.sin(theta))*math.sqrt(attempt)*19
   end
   table.insert(occupied,target)
   if (target-at).Magnitude>1 then
    local center=(target+at)*.5
    local line=Q.frame(chart,center.X-(target-at).Magnitude*.5,center.Y,(target-at).Magnitude,1.8,"261e34")
    line.Rotation=math.deg(math.atan2(target.Y-at.Y,target.X-at.X))
   end
   local pin=Q.icon(chart,target.X-19,target.Y-19,38,icons[i],tint,function() set(s[1],s[2]) end,true)
   local label=Q.tag(pin,-65,-37,177,s[1],tint) label.Visible=false
   pin.MouseEnter:Connect(function() label.Visible=true pin.ZIndex=4 end)
   pin.MouseLeave:Connect(function() label.Visible=false pin.ZIndex=1 end)
  end
  scroll.CanvasSize=UDim2.fromOffset(0,#list*75)
  if #list==0 then Q.text(scroll,0,96,378,43,"Ничего не найдено",22,Q.muted,"center") end
  local v=start+projection(here)*scale
  Q.disk(chart,v.X-12,v.Y-12,24,"162c49","f6ffff",3)
  Q.diamond(chart,v.X,v.Y,10,"4ff9fc")
  Q.tag(chart,v.X-26,v.Y+17,52,"ТЫ","86f7ff")
  local dir=workspace.CurrentCamera.CFrame.LookVector
  local tip=V(dir.X,dir.Z)
  if tip.Magnitude>.01 then
   local tipPos=v+tip.Unit*19
   Q.diamond(chart,tipPos.X,tipPos.Y,8,"88ffff")
  end
  if self.waypoint then
   local pt=start+projection(self.waypoint.p)*scale
   Q.diamond(chart,pt.X,pt.Y,16,"fc5434")
  end
 end
 self.mapDraw=draw
 field:GetPropertyChangedSignal("Text"):Connect(function() self.query=field.Text draw() end)
 for i,dir in ipairs({1,-1}) do
  Q.button(p,1433,610+(i-1)*78,70,64,dir==1 and "+" or "−",function()
   self.zoom=math.clamp(self.zoom+.5*dir,1,4) draw()
  end,"dark",34)
 end
 Q.fit(Q.text(p,582,859,776,28,"Нажми на карту для метки   /   Колесо — масштаб   /   Перетащи карту мышью",18,Q.cream,"center",true))
 draw()
end
end
