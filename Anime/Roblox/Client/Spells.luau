-- Transient geometry shared by all clients. Pool counts are bounded even during a raid.
local A=game:GetService("AssetService")
local V=Vector3.new
local C=CFrame.new
local U=Vector3.yAxis
local Z=Vector3.zero
local pi,sin,cos=math.pi,math.sin,math.cos
local TAU=pi*2
local neon=Enum.Material.Neon
local paint=Enum.Material.SmoothPlastic
local function decorate(n)
 n.Anchored=true n.CanCollide=false n.CanQuery=false n.CanTouch=false n.CastShadow=false
 return n
end
local function template(key)
 local m=A:CreateEditableMesh()
 if not m then return end
 local verts={}
 local function pt(x,y,z) table.insert(verts,m:AddVertex(V(x,y,z))) end
 local function tri(a,b,c) m:AddTriangle(verts[a],verts[b],verts[c]) end
 if key=="circle" or key=="slice" then
  local open=key=="slice"
  local total=open and 17 or 46
  for i=0,total do
   local f=i/total
   local a=open and (f-.5)*3.25 or f*TAU
   local r=open and (1-.34*sin(f*pi)^1.2) or .953
   pt(sin(a),0,cos(a))
   pt(sin(a)*r,0,cos(a)*r)
   if i>0 then local b=i*2 tri(b-1,b,b+1) tri(b,b+2,b+1) end
  end
 elseif key=="ray" then
  pt(0,0,-.5) pt(0,0,.5)
  for i=0,3 do pt(cos(i*pi/2)*.5,sin(i*pi/2)*.5,.23) end
  for i=0,3 do local a,b=3+i,3+(i+1)%4 tri(1,a,b) tri(2,b,a) end
 elseif key=="tongue" then
  for i=0,10 do
   local f=i/10
   local x=sin(f*6.28+.1)*.18*f
   local y=f-.5
   local r=.48*sin((.13+.87*f)*pi)^.86
   pt(x-r,y,-.1*cos(f*6)) pt(x+r,y,-.1*cos(f*6))
   if i>0 then local b=i*2 tri(b-1,b,b+1) tri(b,b+2,b+1) end
  end
 end
 local part=A:CreateMeshPartAsync(Content.fromObject(m),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.DoubleSided=true
 part.Name=key decorate(part)
 return {part,m}
end
local G={}
G.__index=G
function G.new(parent)
 local self=setmetatable({templates={},pool={},totals={},mult=1,count=0},G)
 self.folder=Instance.new("Folder") self.folder.Name="Следы техник" self.folder.Parent=parent
 task.spawn(function()
  for _,kind in ipairs({"circle","slice","ray","tongue"}) do
   local ok,result=pcall(template,kind)
   if ok and result then self.templates[kind]=result end
  end
 end)
 return self
end
function G:shape(kind,frame,size,color,opacity,mat)
 if opacity<=.012 or self.count>=self.max then return end
 local temp=self.templates[kind]
 if not temp and kind~="disc" and kind~="box" then kind="orb" end
 if not self.pool[kind] then self.pool[kind]={} self.totals[kind]=0 end
 local i=self.totals[kind]+1
 self.totals[kind]=i self.count+=1
 local n=self.pool[kind][i]
 if not n then
  if temp then n=temp[1]:Clone() else
   n=decorate(Instance.new("Part")) n.Name=kind
   if kind=="orb" then
    local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=n
   elseif kind=="disc" then Instance.new("CylinderMesh").Parent=n end
  end
  n.Parent=self.folder self.pool[kind][i]=n
 end
 n.Size=(size*3):Max(Vector3.one*.003)
 n.CFrame=frame+(frame.Position*2)
 n.Color=color
 n.Material=mat or neon
 n.Transparency=1-math.min(1,opacity*self.mult)
end
function G:begin(level,details)
 self.mult=.24+.76*level self.count=0
 self.max=math.floor(162+details*170)
 for k in pairs(self.totals) do self.totals[k]=0 end
end
function G:finish()
 for key,pool in pairs(self.pool) do
  for i=self.totals[key]+1,#pool do
   local p=pool[i] if p.Transparency<1 then p.Transparency=1 else break end
  end
 end
end
function G:orb(p,r,color,o,mat)
 self:shape("orb",C(p),typeof(r)=="number" and Vector3.one*(2*r) or r,color,o,mat)
end
function G:disc(p,r,color,o)
 self:shape("disc",C(p),V(2*r,.025,2*r),color,o)
end
function G:line(from,to,w,color,o,round,mat)
 local d=to-from
 local len=d.Magnitude
 if len<.005 then return end
 self:shape(round and "ray" or "box",CFrame.lookAt((from+to)/2,to,math.abs(d.Y)>len*.99 and Vector3.xAxis or U),V(w,w,len+(round and 0 or w*.55)),color,o,mat)
end
function G:loop(p,r,color,o,tilt)
 if r<.02 or o<=.01 then return end
 local cf=C(p)*(tilt or CFrame.identity)
 if self.templates.circle then self:shape("circle",cf,V(r*2,.004,r*2),color,o)
 else
  local a=cf*V(r,0,0)
  for j=1,16 do
   local x=TAU*j/16
   local b=cf*V(r*cos(x),0,r*sin(x))
   self:line(a,b,.044*r,color,o) a=b
  end
 end
end
function G:swipe(frame,r,tint,o,height)
 if self.templates.slice then
  self:shape("slice",frame,V(2*r,.012,(height or r)*1.04),tint,o)
 else
  local a=frame*V(-r,0,0)
  for j=1,11 do
   local f=j/11 local b=frame*V(-cos(f*pi)*r,0,sin(f*pi)*r)
   self:line(a,b,(.06+sin(f*pi)*.17)*r,tint,o) a=b
  end
 end
end
function G:flame(p,h,w,c1,c2,o,spin)
 local f=C(p+U*(h*.47))*CFrame.Angles(0,spin or 0,sin(spin or 0)*.24)
 self:shape("tongue",f,V(w,h,w*.14),c1,o)
 self:shape("tongue",f*C(0,-h*.12,0)*CFrame.Angles(0,1.58,0),V(w*.72,h*.8,w*.17),c2,o)
 self:orb(p+U*(h*.24),V(w*.54,h*.42,w*.54),c2,o*.62)
end
function G:bolt(a,b,width,color,t,seed)
 local prev=a
 local n=math.clamp(math.floor((b-a).Magnitude*1.25),5,12)
 for j=1,n do
  local f=j/n
  local h=j*8+seed+math.floor(t*23)*17
  local pt=a:Lerp(b,f)+V(sin(h*17),cos(h*.84),sin(h*4.4))*sin(f*pi)*math.min(.55,width*4.4)
  self:line(prev,pt,width,color,.93)
  self:line(prev+U*.02,pt+U*.02,width*.39,Color3.new(1,1,1),.98)
  prev=pt
 end
end
function G:sparks(p,r,col,age,count,seed,heat)
 for j=1,count do
  local j1=j*4.71+seed
  local axis=V(sin(j1*5),sin(j1*2)*.91+(heat and .48 or 0),cos(j1*.85))
  local d=axis.Unit*r*(1-(1-age)^2)*(.73+.24*cos(j*61))
  local drop=U*age^2*r*.39
  local pt=p+d-drop
  self:line(pt-d*.27+drop*.28,pt,math.min(.18,r*.083)*(1-age*.74),j%3==0 and Color3.new(1,1,.91) or col,1-age*.91,true)
 end
end
return G
