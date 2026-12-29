-- Client rendering. All replicated positions are from server snapshots.
local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local Rig=require(R.Rig)
local Animation=require(script.Parent.Animation)
local Q=require(script.Parent.Brush)
local Garden=require(script.Parent:WaitForChild('Garden'))
local Scene={}
Scene.__index=Scene
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
local C=Color3.fromHex
local S=3
local function part(parent,name,sz,at,c,m)
 local p=Instance.new("Part")
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Size=sz*S p.Position=at*S p.Color=C(c) p.Material=m or Enum.Material.SmoothPlastic p.Name=name p.Parent=parent return p
end
local petalColors={"f47546","ffad3f","ff9fa4","ffc7b8","dc3839"}
local mobile=game:GetService("UserInputService").TouchEnabled
local function petals(self,at,t)
 if self.quality==0 then return end
 local count=math.floor(54*self.quality)
 for i=1,count do
  local leaf=self.petals[i]
  if not leaf then
   local size=.078+.055*math.abs(math.sin(i*7))
   leaf=part(self.folder,"Лепесток",V(size,.019,size*.56),at,petalColors[i%5+1])
   local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=leaf
   self.petals[i]=leaf
  end
  local phase=t+i*31.681
  local x=(phase*1.41+14-at.X)%28-14
  local z=(i*17.73+math.sin(phase*.6)*.8+14-at.Z)%28-14
  local y=(i*19.13-t*(.76+.08*(i%5))-at.Y+1)%10-1
  local p=at+V(x+.33*math.sin(phase*1.8),y,z)
  leaf.CFrame=CFrame.new(p*3)*CFrame.Angles(phase*2.7,.89*phase,math.cos(phase))
  leaf.Transparency=math.clamp((math.max(math.abs(x),math.abs(z))-10)*.25,.04,1)
 end
end
local function badge(parent,x,title,color,actor)
 local p=part(parent,title,V(.01,.01,.01),x,"ffffff") p.Transparency=1
 local ui=Instance.new("BillboardGui") ui.Name="Caption" ui.Adornee=p ui.AlwaysOnTop=false
 ui.Size=UDim2.fromOffset(184,52) ui.MaxDistance=actor and 99 or 67 ui.Parent=p
 local name=Q.fit(Q.text(ui,0,9,184,23,title,15,color,"center",true,Q.bold))
 local hp
 if actor then hp=Q.bar(ui,37,35,110,5,"fc8b41","d32d24") end
 return p,hp,name
end
local function lookKey(look,eye,bird)
 return (bird and "B" or "H")..table.concat(look,"/").."_"..tostring(eye)
end
-- Only hide the original stone after the detailed replacement is ready.
local function ridge(scene)
 local asset=game:GetService("AssetService")
 local raw=require(R.Ink).bytes("Sandstone")
 local vc,fc=buffer.readu32(raw,0),buffer.readu32(raw,4)
 assert(fc<=20000 and buffer.len(raw)==8+vc*7+fc*6)
 local mesh=assert(asset:CreateEditableMesh(),"Ridge memory budget")
 local ok,result=pcall(function()
  local verts,colors,shade={},{},{}
  for i=0,31 do
   colors[i]=mesh:AddColor(Color3.fromRGB(116+134*i/31,47+133*i/31,31+86*i/31),1)
  end
  local origin=V(0,27,-82)*3
  local p=8
  for i=0,vc-1 do
   local v=V(buffer.readi16(raw,p),buffer.readi16(raw,p+2),buffer.readi16(raw,p+4))*.03
   verts[i]=mesh:AddVertex(v-origin)
   shade[i]=colors[buffer.readu8(raw,p+6)]
   p+=7
  end
  for i=1,fc do
   local a,b,c=buffer.readu16(raw,p),buffer.readu16(raw,p+2),buffer.readu16(raw,p+4)
   p+=6
   local face=mesh:AddTriangle(verts[a],verts[b],verts[c])
   mesh:SetFaceColors(face,{shade[a],shade[b],shade[c]})
   if i%1200==0 then task.wait() end
  end
  local part=asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  part.Name="Пять хранителей"
  part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
  part.Color=Color3.new(1,1,1)
  part.Material=Enum.Material.Sandstone
  part.DoubleSided=true part.CFrame=CFrame.new(origin)
  part.Parent=scene.folder
  return part
 end)
 if not ok then mesh:Destroy() error(result) end
 scene.sculpt=mesh
 for _,node in ipairs(scene.river:GetDescendants()) do
  if node:IsA("BasePart") and node.Name:sub(1,10)=="RidgeBase_" then node.LocalTransparencyModifier=1 end
 end
end
function Scene.new(ui)
 local self=setmetatable({ui=ui,models={},t=0,labels={},walls={},tabs={},allies={},decor={},spinning={},candidates={},petals={}},Scene)
 self.folder=Instance.new("Folder") self.folder.Name="Мир синоби" self.folder.Parent=workspace
 self.set=Instance.new("Folder") self.set.Name="Жители" self.set.Parent=self.folder
 self.river=workspace:WaitForChild("Valley",12)
 self.garden=Garden.new()
 self.lastRoom=false
 self.gate=part(self.set,"Засов",V(6,6,2),V(28,3,-75),"874731",Enum.Material.WoodPlanks)
 for i,rec in ipairs(W.spots) do
  if i>=23 or i<17 and i~=9 and i~=12 and i~=14 and i~=15 and i~=16 then
   local c=i==4 and "ffb560" or i==1 and "eee7db" or "ffe0a2"
   local badgePart=badge(self.set,rec[2]+U*2.7,rec[1],c)
   self.labels[i]=badgePart
  end
 end
 for i,pos in ipairs(W.secrets) do
  local p=part(self.set,"Свиток",V(.26,.64,.27),pos+U*.81,"ffa940",Enum.Material.Neon)
  self.spinning[i]=p
 end
 for _,i in ipairs({3,4,11,23,24,25,26,27}) do
  local npc=Animation.stand()
  npc[1]=-i npc[2]="citizen" npc[3]=W.spots[i][2] npc[4]=Vector3.zAxis
  npc[15]=({[3]=3,[4]=6,[11]=4})[i] or P.look({[2]=i%7,[4]=i%8,[7]=i%9,[12]=i%12,[20]=i%11,[17]=i%3})
  table.insert(self.allies,npc)
 end
 if self.river then
  task.delay(4,function()
   local ok,err=pcall(ridge,self)
   if not ok then warn("Ridge fallback",err) end
  end)
  for _,node in ipairs(self.river:GetDescendants()) do
   if node:IsA("BasePart") then
    self.garden:add(node)
    if node.Name=="Листва" or node.Name=="Крона" or node.Name=="Свет на листьях" then
     table.insert(self.candidates,node)
    elseif node.Name=="Водохранилище" then self.lake=node
    elseif node.Name=="Лепесток" or node.Name=="Рябь" or node.Name=="Трава" or node.Name=="Утоптанная земля" or node.Name=="Ребро" then table.insert(self.decor,node) end
   end
  end
 end
 return self
end
function Scene:detail(level)
 if self.quality==level then return end
 self.quality=level
 self.garden:quality(level)
 for i=#self.petals,math.floor(54*level)+1,-1 do self.petals[i]:Destroy() self.petals[i]=nil end
 for i,n in ipairs(self.decor) do n.LocalTransparencyModifier=(i-1)%10>=level*10 and 1 or 0 end
end
function Scene:dispose(entry)
 if entry.rig then entry.rig:dispose() end
 if entry.shadow then entry.shadow:Destroy() end
 if entry.badge then entry.badge:Destroy() end
 entry.gone=true
end
function Scene:clear()
 self.lastRoom=false
 for _,leaf in ipairs(self.petals) do leaf:Destroy() end self.petals={}
 for id,x in pairs(self.models) do self:dispose(x) self.models[id]=nil end
 for id,wall in pairs(self.walls) do wall:Destroy() self.walls[id]=nil end
 self.set.Parent=nil
 if self.vfx then self.vfx:clear() end
 Rig.collect(true)
end
function Scene:actor(row)
 local id=row[1] local x=self.models[id]
 local bird=row[2]=="bird"
 local look=type(row[15])=="table" and row[15] or B.looks[row[15]] or B.looks[1]
 local tier=(row[20]~=0 and row[20]~=nil or row[26]) and row[28] or nil
 local key=lookKey(look,row[17],bird).."/"..tostring(tier)
 if not x then
  x={id=id,p=row[3],dir=row[4],row=row}
  self.models[id]=x
  local size=bird and 5.2 or .96
  x.shadow=part(self.folder,"Тень",V(size,.028,size*.68),row[3],"301e38")
  Instance.new("CylinderMesh").Parent=x.shadow x.shadow.Transparency=.63
  if row[2]~="citizen" and not bird and row[2]~="dummy" and id~=self.ui.playerId then
   x.badge,x.gauge=badge(self.folder,row[3]+U*2.22,row[7],row[20]~=0 and "99ffe7" or "ffe5cb",true)
  end
 end
 x.row=row x.seen=self.t
 if x.key~=key and not x.waiting and x.badKey~=key then
  x.waiting=true
  task.defer(function()
   if x.gone then return end
   local ok,data=pcall(Rig.new,nil,look,row[17],bird,nil,id~=self.ui.playerId,tier)
   if ok and x.gone then data:dispose() return end
   if ok then
    if x.rig then x.rig:dispose() end
    x.rig=data x.key=key x.rig.parent=self.folder
    x.rig:draw(CFrame.lookAt(x.p*S,x.p*S+x.dir))
    local ink=Instance.new("Highlight")
    ink.Name="Контур" ink.DepthMode=Enum.HighlightDepthMode.Occluded
    ink.FillTransparency=1 ink.OutlineColor=C("191529") ink.OutlineTransparency=.25
    ink.Adornee=x.rig.model ink.Parent=x.rig.model
    x.rig:setVisible(true)
   else
    x.badKey=key
    warn("[Valley] Rig error",data)
   end
   x.waiting=false
  end)
 end
 return x
end
function Scene:snapshot(packet)
 self.lastReceived=os.clock()
 self.t=packet.t
 local ui=self.ui
 ui.rows={} ui.bird=nil ui.snapshot=packet
 if self.lastRoom~=packet.room then
  self.lastRoom=packet.room
  for k,x in pairs(self.models) do self:dispose(x) self.models[k]=nil end
  if self.vfx then self.vfx:clear() end
 end
 self:detail(math.min(ui.d.options[3],mobile and .52 or 1))
 self.set.Parent=not packet.duel and self.folder or nil
 local gate=false local found={}
 for _,rec in ipairs(packet.walls) do
  local id=tostring(rec[1])
  if rec[3]=="gate" then gate=true else
   found[id]=true
   if not self.walls[id] then self.walls[id]=part(self.folder,"Преграда",rec[2],rec[1],"ac7d58",Enum.Material.Slate) end
  end
 end
 self.gate.Transparency=gate and 0 or 1
 for id,obj in pairs(self.walls) do if not found[id] then obj:Destroy() self.walls[id]=nil end end
 for _,row in ipairs(packet.actors) do
  ui.rows[row[1]]=row
  if row[1]==packet.id then ui.me=row self:actor(row) end
 end
 for _,row in ipairs(packet.actors) do
  if row[2]=="bird" then ui.bird=row end
  if row[2]~="dummy" and row[1]~=packet.id and ui.me then
   local dist=(ui.me[3]-row[3]).Magnitude
   if dist<(row[2]=="bird" and 43 or 27)+(self.models[row[1]] and 6 or 0) then self:actor(row) end
  end
 end
 if not packet.duel and not packet.training then
  local closest,range=nil,15
  if ui.me then
   for _,ally in ipairs(self.allies) do
    local dist=(ui.me[3]-W.spots[-ally[1]][2]).Magnitude
    if dist<range then closest=ally range=dist end
   end
  end
  for _,row in ipairs(self.allies) do
   local i=-row[1]
   local p=W.spots[i][2]
   local t=packet.t*.61+i
   row[3]=p+V(math.sin(t)*.67,.09,math.cos(t)*.22)
   if ui.me and (ui.me[3]-p).Magnitude<5 then row[4]=W.unit(W.dir(p,ui.me[3]),Vector3.zAxis)
   else row[4]=W.unit(V(math.cos(t),0,.41),Vector3.zAxis) end
   row[8]=math.abs(math.cos(t))>.34 and 1 or 0
   self.labels[i].Position=(row[3]+U*2.32)*S
   if row==closest then self:actor(row) end
  end
 end
 for id,x in pairs(self.models) do
  if x.seen~=self.t then self:dispose(x) self.models[id]=nil end
 end
 for i,p in ipairs(self.spinning) do p.Transparency=P.has(ui.d.scrolls,i) and 1 or 0 end
 if self.lake then self.lake.Position=V(0,(packet.phase==2 and .681 or -1.119)*3,-158*3) end
 if not self.nextSweep or packet.t>=self.nextSweep then
  self.nextSweep=packet.t+4
  Rig.collect(false)
 end
end
function Scene:frame(dt,t)
 local ui=self.ui
 if not ui.snapshot or not ui.me then return end
 self.garden:update(t,ui.me[3]*S,ui.snapshot.phase==2)
 for i,p in ipairs(self.spinning) do p.CFrame=CFrame.new((W.secrets[i]+U*(.86+.069*math.sin(3*t)))*S)*CFrame.Angles(.25,t*2,.4) end
 for id,x in pairs(self.models) do
  local row=x.row
  local tar=row[3]
  local dist=(tar-x.p).Magnitude
  local here=id==ui.playerId
  local extra=math.clamp(os.clock()-self.lastReceived,0,.048)
  if row[8]>0 and not bit32.btest(row[9],32) then tar+=row[4]*extra*(row[8]==2 and 11.6 or 3.2) end
  x.p=dist>4 and tar or x.p:Lerp(tar,1-math.exp(-dt*(here and 36 or 21)))
  x.dir=W.unit(x.dir:Lerp(row[4],1-math.exp(-dt*23)),row[4])
  if x.rig then
   local p=x.p
   if bit32.btest(row[9],64) then p-=U*.56 end
   local world=CFrame.lookAt(p*S,p*S+x.dir)
   local range=(ui.me[3]-p).Magnitude
   if here or range<(mobile and 17 or 45) or t>=(x.nextDraw or 0) then
    local elapsed=x.lastDraw and math.min(t-x.lastDraw,.16) or dt
    x.lastDraw=t
    x.nextDraw=t+(mobile and (range>36 and .125 or .05) or .086)
    Animation.pose(x.rig,world,row,t+id*.53,false,elapsed)
   end
   if x.lastFlags~=row[9] or x.lastRings~=ui.snapshot.rings then
    x.lastFlags=row[9] x.lastRings=ui.snapshot.rings
    for _,piece in ipairs(x.rig.parts) do
     local hideBell=(piece.joint=="BellL" and x.lastRings<2 or piece.joint=="BellR" and x.lastRings<1) and ui.snapshot.phase==2
     piece.node.LocalTransparencyModifier=hideBell and 1 or bit32.btest(row[9],256) and .65 or 0
    end
   end
  end
  local floor=W.floor(x.p,nil,ui.snapshot.phase==2)
  local lift=math.clamp((x.p.Y-floor)/6,0,1)
  x.shadow.Transparency=.56+.4*lift
  x.shadow.Position=V(x.p.X,floor+.054,x.p.Z)*S
  if x.badge then
   x.badge.Position=(x.p+U*2.24)*S x.gauge(row[5]/row[6])
   x.badge.Caption.Enabled=not ui.snapshot.duel
  end
 end
 if ui.mode=="play" then petals(self,ui.me[3],t) end
 if self.vfx then self.vfx:frame(dt,t) end
end
function Scene:clearLeaves(from,to)
 local dir=to-from
 local dist=dir.Magnitude
 if dist<.1 then return end
 local normal=dir.Unit
 for _,tree in ipairs(self.candidates) do
  local delta=tree.Position-from
  local size=tree.Size.Magnitude*.36
  local depth=delta:Dot(normal)
  local fade=depth>=-size and depth<=dist+size and (delta-normal*depth).Magnitude<size
  local target=fade and .91 or 0
  if tree.LocalTransparencyModifier~=target then tree.LocalTransparencyModifier=target end
 end
end
return Scene
