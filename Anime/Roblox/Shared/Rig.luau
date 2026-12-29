-- Client-local articulated meshes reconstructed from the Blender GLB.
-- MeshParts sharing the same wardrobe component also share its EditableMesh.
local A=game:GetService("AssetService")
local Ink=require(script.Parent.Ink)
local Dress=require(script.Parent.Appearance)
local Profile=require(script.Parent.Profile)
local human=require(script.Parent.ShinobiRig)
local bird=require(script.Parent.HeronRig)
local Armory=require(script.Parent.Armory)
local Rig={}
local vec,cf=Vector3.new,CFrame.new
local entries={}
local pending={}
local sources={}
local function source(name)
 if not sources[name] then sources[name]=Ink.bytes(name) end
 return sources[name]
end
local function decorate(p)
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Material=Enum.Material.SmoothPlastic
 p.CastShadow=true
end
local function groupParts(spec,look,eye,lite)
 local styled=spec==human
 local colors=styled and Dress.parts(look,eye,spec) or {}
 local index,order={},{}
 for i,r in ipairs(spec.parts) do
  if styled and not colors[i] then continue end
  if styled and lite then
   local role=r[2]
   if role=="LidShut" or role=="ReedBraid" or role=="ReedTide" or role=="ReedInlay" or role=="ReedRivet" or role=="BracerBand" or role=="FlapStud" or role=="PeakLine" or role=="ReedHem" or role=="ReedSeam" or role=="Laces" or role=="Mala"
    or role=="RavenLight" or role:find("^IrisDot") or role=="TrailCaseBand" or role=="RoadScroll" or role=="BeardLine"
    or role=="ReedEdge" or role=="PeakZipTooth" or role=="FrostRim" or role=="ReedFeathers" then continue end
  end
  local iris=styled and r[3]=="iris" and eye>=10
  local ix=lite and r[10] and 3 or 0
  local key=r[2]=="LidShut" and "shut" or iris and "eyes" or r[1]
  if styled and (r[2]=="SwordGrip" or r[2]:find("^Crossed") or r[2]:find("^Glaive")) then key="sheathed" end
  local group=index[key]
  if not group or group.tris+r[7+ix]>17700 then
   group={sheathed=key=="sheathed",joint=r[1],closed=key=="shut",iris=iris,indices={},tints={},tris=0,ix=ix,key=ix..(styled and "h" or "b")..key..(iris and tostring(eye) or "")}
   index[key]=group table.insert(order,group)
  end
  local tint=colors[i] or r[4]
  table.insert(group.indices,i)
  table.insert(group.tints,tint)
  group.tris+=r[7+ix]
  group.key..=":"..i..tint
 end
 return order
end
local function bake(group,spec,raw,eye)
 local mesh=assert(A:CreateEditableMesh(),"EditableMesh memory limit")
 local cmap={}
 local verts,colors,normals,uvs={},{},{},{}
 local read=buffer.readi16
 local sn=buffer.readi8
 local idx=buffer.readu16
 local denom=spec.scale
 local positions,normalIds={},{}
 local function colorId(tint,band)
  local key=tint..band
  if cmap[key] then return cmap[key] end
  local c=Color3.fromHex(tint)
  if band==0 then c=Color3.new(c.R*.56,c.G*.61,c.B*.79)
  elseif band==3 then c=Color3.new(c.R*.89,c.G*.71,c.B*.69)
  elseif band==4 then c=Color3.new(c.R*.58,c.G*.51,c.B*.71)
  elseif band==2 then c=c:Lerp(Color3.new(1,.92,.78),.145) end
  local id=mesh:AddColor(c,1)
  cmap[key]=id
  return id
 end
 for j,partId in ipairs(group.indices) do
  local r=spec.parts[partId]
  local ix=group.ix
  local offset,vc,fc=r[5+ix],r[6+ix],r[7+ix]
  local tint=group.tints[j]
  local shade=colorId(tint,r[3]=="skin" and 3 or r[3]=="iris" and 4 or 0)
  local normal=colorId(tint,1)
  local light=colorId(tint,2)
  local unlit=r[3]=="line" or r[3]=="rim" or group.joint=="Lids" or r[3]=="pupil" or r[3]=="lash" or r[3]=="glint" or r[3]=="irisLow" or r[3]=="ivory"
  for i=0,vc-1 do
   local p=offset+9*i
   local x,y,z=read(raw,p)/denom,read(raw,p+2)/denom,read(raw,p+4)/denom
   local nx,ny,nz=sn(raw,p+6)/127,sn(raw,p+7)/127,sn(raw,p+8)/127
   local pos=vec(x,y,z)
   local vertex=positions[pos]
   if not vertex then vertex=mesh:AddVertex(pos) positions[pos]=vertex end
   verts[i]=vertex
   local face=group.joint=="Head" and r[3]=="skin"
   local hair=r[3]=="hair"
   local n=vec(nx,ny,nz)
   local lambert=nx*.58+ny*.44-nz*.69
   if spec==human then
    -- Flatten fine specular noise and keep a clean shadow boundary on the cheek.
    if face then
     lambert=.61+6.6*x+ny*.12-nz*.21
     n=vec(.04,.18,-1)
    elseif unlit or group.closed then n=vec(0,.15,-1)
    elseif hair then n=vec(nx*.2,.36+ny*.29,nz*.31-.62)
    else n=n*.65+vec(0,.33,-.24) end
   end
   local normalKey=n.Magnitude>.01 and n.Unit or Vector3.yAxis
   if not normalIds[normalKey] then normalIds[normalKey]=mesh:AddNormal(normalKey) end
   normals[i]=normalIds[normalKey]
   colors[i]=unlit and normal or lambert<(face and .29 or .035) and shade or lambert>(hair and .69 or .84) and not face and light or normal
   if r[3]=="iris" and not group.iris then colors[i]=y>.005 and shade or y<-.007 and light or normal end
   if group.iris then
    local rise=r[2]:find("Quiet") and .756 or r[2]:find("Flare") and 1.115 or 1
    local slope=r[2]:find("Quiet") and .041 or r[2]:find("Flare") and -.058 or 0
    y=(y-slope*(math.abs(x)-.047))/rise
    uvs[i]=mesh:AddUV(Vector2.new((eye-10+.5+(math.abs(x)-.047)*29.3)*.25,(.5-y*31.7)*.25))
   end
  end
  offset+=vc*9
  for i=0,fc-1 do
   local p=offset+6*i
   local a,b,c=idx(raw,p),idx(raw,p+2),idx(raw,p+4)
   local f=mesh:AddTriangle(verts[a],verts[b],verts[c])
   mesh:SetFaceColors(f,{colors[a],colors[b],colors[c]})
   mesh:SetFaceNormals(f,{normals[a],normals[b],normals[c]})
   if group.iris then mesh:SetFaceUVs(f,{uvs[a],uvs[b],uvs[c]}) end
  end
  if fc>5700 then task.wait() end
 end
 local ok,fixed=pcall(function()
  return A:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true})
 end)
 if ok and fixed then mesh:Destroy() mesh=fixed end
 local made,m=pcall(function()
  return A:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 end)
 if not made then mesh:Destroy() error(m) end
 decorate(m)
 m.Name=group.joint
 m.Color=Color3.new(1,1,1)
 m.DoubleSided=true
 if group.iris then
  local sheet=Ink.get("vision")
  if sheet then m.TextureContent=Content.fromObject(sheet) else m.Color=Color3.fromHex("dc253f") end
 end
 return {base=m,mesh=mesh,offset=mesh:GetCenter(),size=mesh:GetSize(),refs=0,stamp=os.clock()}
end
local baking=false
local function template(group,spec,raw,eye)
 local key=group.key
 while baking or pending[key] do task.wait() end
 local entry=entries[key]
 if not entry then
  baking=true pending[key]=true
  local ok,data=pcall(bake,group,spec,raw,eye)
  baking=false pending[key]=nil
  if not ok then error(group.joint..' : '..data) end
  entry=data entries[key]=entry
 end
 entry.stamp=os.clock() entry.refs+=1
 return entry
end
function Rig.collect(force,keep)
 local now=os.clock()
 for key,entry in pairs(entries) do
  if entry.refs==0 and not (keep and keep[key]) and (force or now-entry.stamp>8) then
   entry.base:Destroy() entry.mesh:Destroy() entries[key]=nil
  end
 end
end
local methods={}
-- Each blade is one shared, vertex-coloured mesh exported by forge_blades.py.
local function mount(rig,tier)
 local indices=Armory.tiers[tier+1]
 local group={joint="HandR",key="armory/"..tier,ix=0,indices=indices,tints={}}
 for i,n in ipairs(indices) do group.tints[i]=Armory.parts[n][4] end
 local entry=template(group,Armory,source("Blades"),-1)
 rig.weaponEntry=entry rig.blades={} rig.tier=tier
 local scale=rig.scale.Y
 for i=1,(tier==2 and 2 or 1) do
  local m=entry.base:Clone()
  m.Size=entry.size*scale m.Name="Blade"..i m.Transparency=1 m.Parent=rig.model
  local trail=Instance.new("Trail")
  local start=Instance.new("Attachment",m)
  local tip=Instance.new("Attachment",m)
  start.Position=vec(0,0,tier==3 and -.82 or -.15)*scale
  tip.Position=({vec(0,.083,-1.13),vec(0,.186,-1.162),vec(0,0,-.86),vec(0,0,-1.6)})[tier+1]*scale
  trail.Attachment0=start trail.Attachment1=tip
  trail.Lifetime=.19 trail.LightEmission=.82 trail.FaceCamera=true
  trail.Transparency=NumberSequence.new(.17,1)
  trail.Color=ColorSequence.new(Color3.fromHex("fff9e2"),Color3.fromHex(Profile.weaponArts[tier].color))
  trail.Enabled=false trail.Parent=m
  table.insert(rig.blades,{node=m,trail=trail,joint=i==1 and "HandR" or "HandL"})
 end
end
function methods:weapon(active,tier,swing)
 if not self.blades then return end
 active=active and self.tier==tier
 if self.drawn~=active then
  self.drawn=active
  for _,piece in ipairs(self.parts) do if piece.sheathed then piece.node.Transparency=active and 1 or 0 end end
  for _,piece in ipairs(self.blades) do piece.node.Transparency=active and 0 or 1 end
 end
 if not active and not self.swing then return end
 self.swing=active and swing==true
 for _,piece in ipairs(self.blades) do
  piece.trail.Enabled=self.swing
  if active then piece.node.CFrame=self.poses[piece.joint]*cf(0,-.315*self.scale.Y,0) end
 end
end
function methods:displayBlade(angle)
 local middle=({.39,.4,.31,.37})[self.tier+1]
 for i,piece in ipairs(self.blades) do
  local side=self.tier==2 and (i==1 and 1 or -1) or 0
  piece.node.Transparency=0
  piece.node.CFrame=CFrame.Angles(0,0,1.18)*cf(.1*side,.167*side,0)
   *CFrame.Angles(angle,0,0)*cf(-middle,0,0)*CFrame.Angles(0,-math.pi/2,0)
 end
end
function methods:draw(origin,rot,blink,headTurn)
 local poses=self.poses
 for _,joint in ipairs(self.spec.joints) do
  local name=joint[1]
  local frame=poses[joint[2]] or origin
  local at=self.localpos[name]
  local spin=rot and rot[name] or CFrame.identity
  if name=="Hachimaki" and self.style[17]==1 then spin*=CFrame.Angles(0,0,.13) end
  if name=="Head" and headTurn then spin*=headTurn end
  poses[name]=frame*at*spin
 end
 for _,piece in ipairs(self.parts) do
  local p=piece.node
  p.CFrame=poses[piece.joint]*piece.offset
  if piece.closed then p.Transparency=blink and 0 or 1 elseif piece.joint=="Lids" then p.Transparency=blink and 1 or 0 end
 end
end
function methods:dispose()
 if self.weaponEntry then
  local entry=self.weaponEntry entry.refs-=1 entry.stamp=os.clock() self.weaponEntry=nil
 end
 for _,piece in ipairs(self.parts) do
  if piece.shared then piece.shared.refs-=1 piece.shared.stamp=os.clock() end
 end
 self.model:Destroy() self.parts={}
end
function methods:setVisible(yes)
 if yes then self.model.Parent=self.parent else self.model.Parent=nil end
end
local function blank(parent,look,isBird,mult)
 local spec=isBird and bird or human
 local width=isBird and 1 or ({1,.91,1.12,1.21})[look[11]+1]
 local height=isBird and 1 or ({1,.94,1.065,1.11})[look[10]+1]
 local scale=vec(width,height,width)*(mult or 3)
 local model=Instance.new("Model")
 model.Name=isBird and "Бронзовая цапля" or "Синоби"
 local result=setmetatable({parts={},localpos={},poses={},parent=parent,spec=spec,style=look,model=model,scale=scale},{__index=methods})
 for _,j in ipairs(spec.joints) do result.localpos[j[1]]=cf(vec(j[3],j[4],j[5])*scale) end
 return result
end
local function build(rig,eye,lite)
 local raw=source(rig.spec==bird and "Heron" or "Shinobi")
 local groups=groupParts(rig.spec,rig.style,eye,lite)
 local required={}
 for _,group in ipairs(groups) do required[group.key]=true end
 Rig.collect(true,required)
 for _,group in ipairs(groups) do
  local entry=template(group,rig.spec,raw,eye)
  local p=entry.base:Clone()
  p.Size=(entry.size*rig.scale):Max(Vector3.one*.001)
  p.Parent=rig.model
  table.insert(rig.parts,{joint=group.joint,sheathed=group.sheathed,closed=group.closed,node=p,offset=CFrame.identity,shared=entry})
 end
end
function Rig.exhibit(tier)
 local rig=blank(nil,Profile.look({}),false,1)
 local ok,err=pcall(mount,rig,tier)
 if not ok then rig:dispose() error(err) end
 return rig
end
function Rig.new(parent,values,eye,isBird,mult,lite,tier)
 local look=Profile.look(values)
 local rig=blank(parent,look,isBird,mult)
 local ok,err=pcall(build,rig,eye or -1,lite)
 if not ok then
  rig:dispose() Rig.collect(true)
  error(err)
 end
 if tier~=nil and not isBird then
  local ready,reason=pcall(mount,rig,tier)
  if not ready then warn("Armory: ",reason) end
 end
 rig.blinkable=not lite and not isBird
 rig.model.Parent=parent
 return rig
end
return Rig
