-- Russian menus and HUD. The preview is a real articulated 3D figure.
local R=game:GetService("ReplicatedStorage").Shinobi
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Q=require(script.Parent.Brush)
local Ink=require(R.Ink)
local Rig=require(R.Rig)
local P=require(R.Profile)
local W=require(R.World)
local B=require(R.Balance)
local Anim=require(script.Parent.Animation)
local UI={}
UI.__index=UI
local C=Q.C
local pos=UDim2.fromOffset
function UI.new()
 local self=setmetatable({mode="loading",selected=1,slot=1,school=10,tech=0,page=1,
  pick=1,rival=2,part=1,filter=1,inventory=1,edit=1,backTo=nil,open=false,playerId=0,
  history={},turn=0,stages={},bannerTime=0,serial=0,chapter="eyes",
  stop=-1,exact=-1,sendTime=0,zoom=1,drill=1,guide=false},UI)
 local gui=Instance.new("ScreenGui")
 gui.Name="Синоби" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true
 gui.ScreenInsets=Enum.ScreenInsets.None gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=12
 gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
 self.gui=gui
 local cover=Q.frame(gui,0,0,1,1,"101629") cover.Size=UDim2.fromScale(1,1)
 self.cover=cover
 self.bg=Q.new("ImageLabel",cover,0,0,1,1) self.bg.Size=cover.Size self.bg.ScaleType=Enum.ScaleType.Crop
 self.vignette=Q.shade(cover,0,0,1,1,"09132a",.13,.91,4) self.vignette.Size=cover.Size
 local shade=Q.frame(gui,0,0,1,1,"0a0d1e",.38) shade.Size=UDim2.fromScale(1,1) self.shade=shade
 local root=Q.frame(gui,0,0,1600,900)
 root.AnchorPoint=Vector2.new(.5,.5) root.Position=UDim2.fromScale(.5,.5)
 self.root=root
 local fit=Instance.new("UIScale") fit.Parent=root self.fit=fit
 local function layout()
  local s=gui.AbsoluteSize
  fit.Scale=math.max(.12,math.min(s.X/1600,s.Y/900))
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout) layout()
 self.hud=Q.frame(root,0,0,1600,900) self.hud.Visible=false
 self.preview=Q.frame(root,0,0,1600,900)
 self.panel=Q.frame(root,0,0,1600,900)
 self.float=Q.frame(root,0,0,1600,900)
 self.banner=Q.panel(self.float,365,86,870,48,"121423","eca54a",.08)
 self.bannerLabel=Q.fit(Q.text(self.banner,16,2,838,43,"",22,"fff2ce","center",false,Q.bold))
 self.banner.Visible=false
 self.loadLabel=Q.text(self.panel,260,400,1080,80,"Открываем долину…",36,Q.gold,"center",true,Q.bold)
 self.invites=Q.frame(self.float,1020,150,555,108)
 self.heldDisplay=false
 return self
end
function UI:localPoint(x,y)
 return (Vector2.new(x,y)-self.root.AbsolutePosition)/self.fit.Scale
end
function UI:notify(str,life)
 if not str or str=="" then return end
 self.banner.Position=pos(406,self.mode=="play" and 199 or 90) self.banner.Size=pos(788,44)
 self.bannerLabel.Size=pos(756,39) self.bannerLabel.Text=str self.banner.Visible=true self.bannerTime=os.clock()+(life or 3.1)
end
function UI:send(op,...)
 R.Command:FireServer(op,...)
end
function UI:refresh()
 self:show(self.mode,true)
end
function UI:show(page,refresh)
 if not self.d and page~="loading" then return end
 local was=self.mode
 if page=="home" and not self.d.created then page="create" end
 if page=="create" and was~=page then
  self.draft=P.look(self.d.look) self.edit=1 self.undoLook=nil self.turn=0 self.portrait=true
 end
 if page=="play" and not self.open then page="home" end
 if not refresh and page~=was then
  if page=="play" or page=="home" then self.history={}
  elseif was~="loading" and was~="play" and was~="result" and was~="home" then
   if self.history[#self.history]~=was then table.insert(self.history,was) end
  end
  if was=="play" then self:send("idle") end
  self.turn=0
 end
 if page~="hall" then self.spin=nil end
 self.mode=page self.serial+=1
 if was~=page then self.portrait=page=="home" or page=="create" end
 self.mapDraw=nil self.mapSearch=nil self.rollingView=nil self.rollingLabel=nil
 self.panel:ClearAllChildren()
 local old=self.stages[1]
 if page=="create" and was=="create" and old and old.figure then
  self.waitingPreview=old
 else
  for _,s in ipairs(self.stages) do if s.figure then s.figure:dispose() end end
  if page~="create" or was~="create" then
   if self.waitingPreview then self.waitingPreview.figure:dispose() self.waitingPreview=nil end
   self.preview:ClearAllChildren()
  elseif old then old.viewport:Destroy() end
 end
 self.stages={}
 self.hud.Visible=page=="play"
 self.cover.Visible=page~="play" and page~="map" and (not self.open or page=="hall" or page=="create" or page=="arena" or page=="home" or page=="training")
 self.shade.Visible=not self.cover.Visible and page~="play"
 self.shade.BackgroundTransparency=(page=="map" and .06 or page=="profile" and .26 or .32)
 self.vignette.Visible=page~="hall"
 self.gui:SetAttribute("Page",page)
 if page=="play" then self:buildHud() return end
 if self.cover.Visible and not self.loadedBackdrop then
  self.loadedBackdrop=Ink.draw(self.bg,"autumn")
 end
 local draw=self["page_"..page]
 if draw then draw(self,self.panel) else self:notify("Раздел не найден") self:back() end
end
function UI:back()
 if self.mode=="play" then if self.snapshot and self.snapshot.duel then return end self:show("profile") return end
 if self.mode=="create" and not self.d.created then self:notify("Сначала создай своего синоби") return end
 if self.mode=="home" or self.mode=="loading" then return end
 if self.mode=="result" then self:send("leave") return end
 if self.spin then self.spin=nil end
 local prev=table.remove(self.history)
 self:show(prev or (self.open and "play" or "home"),true)
end
function UI:exit(parent,text)
 Q.button(parent,1386,39,174,49,text or "НАЗАД   ×",function() self:back() end,"red",20)
end
function UI:caption(parent,title,sub)
 Q.title(parent,12,65,461,title,44)
 if sub then Q.text(parent,474,86,850,42,sub,22,Q.cream,nil,true) end
 self:exit(parent)
end
function UI:stage(x,y,w,h,look,eye,dist,height,yaw,blade)
 local holder=Q.new("ViewportFrame",self.preview,x,y,w,h)
 holder.BackgroundTransparency=1
 holder.Ambient=C("dfd6e5")
 holder.LightDirection=Vector3.new(-.6,-.62,-.82)
 holder.LightColor=C("a8907a")
 local model=Instance.new("WorldModel") model.Parent=holder
 local cam=Instance.new("Camera") cam.FieldOfView=31 cam.Parent=holder
 local portrait=self.portrait and (self.mode=="home" or self.mode=="create")
 local mid=height or 2.73
 if portrait then
  local hScale=({1,.94,1.065,1.11})[(look[10] or 0)+1]
  mid=4.46*hScale-.12
  local tall=look[2]==0 or look[2]==4 or look[2]==3 or look[2]==1
  mid+=tall and .16*hScale or .07*hScale
  dist=(tall and 4.46 or 4.04)*hScale
  yaw=-.19
 elseif self.mode=="home" or self.mode=="create" then
  dist=12.2*({1,.94,1.065,1.11})[(look[10] or 0)+1]
  mid=dist*.218
 end
 cam.CFrame=CFrame.lookAt(Vector3.new(0,mid+.06,dist or 11.6),Vector3.new(0,mid,0))
 holder.CurrentCamera=cam
 local identity=self.serial
 local slot={blade=blade,model=model,viewport=holder,yaw=yaw or -.14,info=Anim.stand()}
 table.insert(self.stages,slot)
 task.defer(function()
  if identity~=self.serial then return end
  if self.mode=="create" then
   task.wait(.07)
   while self.buildingAvatar and identity==self.serial do task.wait() end
   if identity~=self.serial then return end
  end
  local editor=self.mode=="create"
  if editor then self.buildingAvatar=true end
  local ok,figure
  if blade then
   cam.CFrame=CFrame.new(0,0,({3.37,3.54,3.13,5.48})[blade+1])
   ok,figure=pcall(Rig.exhibit,blade)
  else ok,figure=pcall(Rig.new,nil,look,eye or -1,false) end
  if editor then self.buildingAvatar=false end
  if identity~=self.serial or not holder.Parent then if ok then figure:dispose() end return end
  if self.waitingPreview then
   local prior=self.waitingPreview self.waitingPreview=nil
   prior.figure:dispose() prior.viewport:Destroy()
  end
  if not ok then
   warn("[Valley] Preview: ",figure)
   if self.mode=="create" then
    Q.text(self.panel,x+50,y+240,w-100,90,"3D-просмотр недоступен",24,Q.cream,"center",true)
   else Q.sprite(self.preview,x+w*.16,y+h*.24,w*.68,w*.68,"p"..((self.pick-1)%6)) end
   return
  end
  slot.figure=figure figure.parent=model
  figure.model.Parent=model
  if blade then figure:displayBlade(.24) return end
  Anim.pose(figure,CFrame.Angles(0,math.pi+slot.yaw,0),slot.info,0,true)
 end)
 return slot
end
function UI:spinStage(x,y,w)
 local f=Q.hit(self.panel,x,y,w,535)
 f.Name="Вращение героя"
 f.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then self.drag=input.Position.X end
 end)
 if self.mode=="home" or self.mode=="create" then
  Q.button(self.panel,x+w-108,y+492,192,44,self.portrait and "В ПОЛНЫЙ РОСТ" or "ЛИЦО КРУПНО",function()
   self.portrait=not self.portrait self:refresh()
  end,"dark",18)
 else
  Q.button(self.panel,x+18,y+404,53,43,"‹",function() self.turn-=.56 end,"dark",36)
  Q.button(self.panel,x+w-71,y+404,53,43,"›",function() self.turn+=.56 end,"dark",36)
  return
 end
 Q.button(self.panel,x-60,y+404,138,43,"‹  ВЛЕВО",function() self.turn-=.56 end,"dark",18)
 Q.button(self.panel,x+w-78,y+404,138,43,"ВПРАВО  ›",function() self.turn+=.56 end,"dark",18)
end
function UI:invite(data)
 local p=self.invites p:ClearAllChildren()
 local box=Q.panel(p,0,0,550,103,Q.ink,Q.orange)
 Q.fit(Q.text(box,15,7,520,37,data[2]..(data[3]=="team" and " приглашает в отряд" or " вызывает на дуэль"),22,Q.cream))
 for i,yes in ipairs({true,false}) do
  Q.button(box,16+(i-1)*265,52,248,39,yes and "Принять" or "Отклонить",function() self:send("answer",data[1],yes) p:ClearAllChildren() end,yes and "gold" or "dark",19)
 end
 task.delay(18,function() if box.Parent then box:Destroy() end end)
 self:notify("Удерживай Alt, чтобы выбрать ответ")
end
function UI:receive(kind,data,profile,id,localOnly)
 if kind=="failed" then self.loadLabel.Text=data return end
 local firstCreation=kind=="created" and self.d and not self.d.created
 if profile then self.d=profile self.playerId=id self.localOnly=localOnly end
 if kind=="hello" then
  self.open=false self:show(self.d.created and "home" or "create")
 elseif kind=="home" then self.open=false self.snapshot=nil self.spin=nil self:show("home")
 elseif kind=="created" then
  if self.open then self:show("play")
  elseif firstCreation then self:send("enter")
  else self:show("home") end
 elseif kind=="enter" or kind=="arena" then
  self.open=true self.snapshot=nil self.me=nil self.waypoint=nil self.rolls=nil self.spin=nil self.intro=kind=="arena" and data[3] or 1
  if self.onEnter then self.onEnter(self.intro) end
  self:show("play")
 elseif kind=="profile" then
  if self.mode=="play" and self.d and self.bindCode~=table.concat(self.d.bar,",") then self:buildHud() end
 elseif kind=="toast" then self:notify(data)
 elseif kind=="invite" then self:invite(data)
 elseif kind=="retry" then self.pending=nil
 elseif kind=="result" then self.result=data self:show("result")
 elseif kind=="page" then
  if data=="second" then self.slot=2 self:show("hall") else self:show(data) end
 elseif kind=="roll" then
  self.pending=nil
  self.slot=data[1] self.rolls=data[2] self.selected=self.rolls[#self.rolls]
  self.spin=os.clock() self:show("hall",true)
 elseif kind=="refresh" then
  if data=="equip" or data=="preset" or data=="claim" then self.rolls=nil end
  if self.mode~="play" and self.mode~="loading" and data~="look" and data~="roll" then self:refresh() end
 end
end
function UI:update(dt)
 local now=os.clock()
 if self.banner.Visible and now>self.bannerTime then self.banner.Visible=false end
 if self.drag and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and UIS.PreferredInput~=Enum.PreferredInput.Touch then self.drag=nil end
 for i,s in ipairs(self.stages) do
  if s.figure then
   local angle=math.pi+s.yaw+self.turn+.054*math.sin(now*.81+i)+(self.spin and (now-self.spin)*5.23 or 0)
   if s.blade then s.figure:displayBlade(.22+self.turn+.45*math.sin(now*.95))
   else Anim.pose(s.figure,CFrame.Angles(0,angle,0),s.info,now,true,dt) end
  end
 end
 if self.spin and self.mode=="hall" then
  local t=(now-self.spin)/1.2
  if t>=1 then self.spin=nil if Q.audio then Q.audio("bell") end self:refresh()
  elseif self.rollingView then
   local pool=P.pool(self.slot)
   local index=math.floor((1-(1-t)^2)*19.8)%#pool+1
   if index~=self.lastSpin then
    self.lastSpin=index Ink.icon(self.rollingView,P.crest(pool[index]))
    self.rollingLabel.Text=B.names[pool[index]]
    if Q.audio then Q.audio("spin") end
   end
  end
 end
 if self.mode=="play" and self.snapshot then self:updateHud(dt) end
end
for _,name in ipairs({"Pages","Journal","Map","Hud"}) do require(script.Parent:WaitForChild(name))(UI) end
return UI
