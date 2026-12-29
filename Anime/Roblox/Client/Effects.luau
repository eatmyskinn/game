-- Client display for server-confirmed impacts, warnings and persistent techniques.
local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local Q=require(script.Parent.Brush)
local Geometry=require(script.Parent.Spells)
local Audio=require(script.Parent.Audio)
local E={}
E.__index=E
local V,C,A,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local Z,U=Vector3.zero,Vector3.yAxis
local pi,sin,cos,min,max=math.pi,math.sin,math.cos,math.min,math.max
local TAU=pi*2
local ink,cold,sky,hot,cream,red,gold,plum=H("170f29"),H("cefcff"),H("24baf9"),H("ff5026"),H("fff3cd"),H("fd2844"),H("ffad30"),H("af55ff")
local solid=Enum.Material.SmoothPlastic
local function radial(t,r) return V(cos(t)*r,0,sin(t)*r) end
local function tint(c) return c and H(c) or gold end
local function actor(self,id)
 local x=self.scene.models[id]
 return x and x.p or nil
end
local function flier(g,p,d,t,wing,tail,speed)
 local side=W.unit(d:Cross(U),Vector3.xAxis)
 g:line(p-d*.32,p+d*.34,.19,tail,1,true,solid)
 for _,k in ipairs({-1,1}) do
  local tip=p+side*k*.59+U*(.46*cos(t*speed))-.11*d
  local edge=p+side*k*.26+U*(.15*cos(t*speed+.5))
  g:line(p,edge,.161,wing,.96,true,solid)
  for j=0,2 do g:line(edge-d*j*.027,tip-j*(d*.109+side*k*.061),.112,wing,.97,true,solid) end
 end
end
function E.new(scene,ui)
 local self=setmetatable({scene=scene,ui=ui,g=Geometry.new(scene.folder),audio=Audio.new(ui),events={},shake=0,float={}},E)
 self.tokens=Q.frame(ui.hud.Parent,0,0,1600,900)
 self.tokens.ZIndex=0
 return self
end
function E:clear()
 self.events={} self.shake=0 self.audio:reset()
 self.g:begin(1,1) self.g:finish()
 self.float={} self.tokens:ClearAllChildren()
 if self.cut then self.cut.root:Destroy() self.cut=nil end
end
function E:reveal(id)
 if self.ui.mode~="play" then return end
 if self.cut then self.cut.root:Destroy() end
 local root=Q.frame(self.ui.float,-670,393,553,182)
 local bg=Q.streak(root,0,0,554,146,"250f27",-4)
 Q.streak(root,15,111,530,36,"ad1b30",-4)
 Q.streak(root,6,9,518,4,"ea2444",-4)
 local icon=Q.sprite(root,52,5,131,131,P.crest(id))
 Q.round(icon,999) Q.edge(icon,"ef314b",2)
 Q.text(root,202,15,324,44,"ШАРИНГАН",19,"ffbd7d",nil,true,Q.bold).Rotation=-4
 Q.text(root,202,43,317,67,B.names[id],42,Q.cream,nil,true,Q.bold).Rotation=-4
 self.cut={root=root,icon=icon,start=os.clock()}
end
function E:play(e)
 if not self.ui.open or not self.ui.me then return end
 local kind,p,q,hex,r,life,k,owner,seq=table.unpack(e)
 if kind=="missile" then self.audio:cue(k==50 and "fire" or k==70 and "water" or k==90 and "bolt" or "slash",p) return end
 local close=(p-self.ui.me[3]).Magnitude
 if close>52 and (q-self.ui.me[3]).Magnitude>46 and kind~="ring" then return end
 self.audio:cue(kind,p,k)
 if kind=="hit" and close<20 and (owner==self.ui.playerId or close<2.6) then
  local txt=Q.text(self.tokens,0,0,114,52,k,k>=26 and 36 or 26,owner==self.ui.playerId and "ffe790" or "ff7561","center",true,Q.bold)
  txt.Rotation=seq%2==0 and 5 or -6
  table.insert(self.float,{txt,p+V(.34*sin(seq),.46,.06),os.clock(),seq})
 end
 if kind=="eye" and owner==self.ui.playerId then self:reveal(k) end
 if kind=="hit" or kind=="parry" or kind=="burst" or kind=="break" or kind=="form" then
  self.shake=max(self.shake,(kind=="hit" and .16 or .34)*math.clamp(1-close/13,0,1))
 end
 if kind=="wall" then p-=U*q.Y*.49 life=.48 end
 if #self.events>=35 then table.remove(self.events,1) end
 local d=W.unit(W.flat(q-p),self.scene.models[owner] and self.scene.models[owner].dir or -Vector3.zAxis)
 table.insert(self.events,{kind=kind,p=p,q=q,col=tint(hex),r=r,life=max(.05,life),k=k,owner=owner,seed=seq*.75,start=os.clock(),d=d})
end
function E:draw(e,f,t)
 local g=self.g
 local p,q,r,col,k,d=e.p,e.q,e.r,e.col,e.k,e.d
 local kind=e.kind
 local side=d:Cross(U)
 local w=1-f local pulse=sin(f*pi)
 local s=e.seed
 local frame=CFrame.lookAt(p,p+d)
 local body=p+U*1.03
 local floor=p+U*.088
 local spark=max(.18,r)
 if kind=="edgeflash" then
  local tilt=k==-3 and 1.35 or k==-4 and .08 or k%2==0 and -.58 or .58
  local axis=side*cos(tilt)+U*sin(tilt)
  local length=r*(.45+f*1.55)
  g:line(q-axis*length,q+axis*length,.09*w,col,w,true)
  g:line(q-axis*length*.8,q+axis*length*.8,.045*w,cream,w,true)
  g:sparks(q,r,col,f,k==-4 and 18 or 9,s,true)
  if k==-4 then g:loop(floor,r*(.5+f*1.45),col,w) end
 elseif kind=="warn" then
  local at=q+U*.095
  g:loop(at,r,col,.87)
  g:loop(at,r*max(.04,w),gold,.74)
  g:disc(at,r,.5>f and red or hot,.094+f*.092)
  if (q-p).Magnitude>2.3 then g:line(p+U*.63,q+U*.49,.04,col,.62) end
  g:orb(p+U*1.75,.081+.15*f,gold,.78)
 elseif kind=="ring" then
  local rr=max(.12,r*f)
  g:loop(floor,rr,col,.98) g:loop(floor+U*.19,rr*.982,cream,.86)
  g:loop(floor+U*.44,rr*.962,cold,.55)
  for i=1,16 do
   local where=floor+radial(i*TAU/16,rr)
   g:line(where,where+U*(.48+.38*sin(t*16+i)),.082,cold,.6,true)
  end
 elseif kind=="hit" or kind=="break" or kind=="burst" or kind=="parry" or kind=="block" then
  local power=min(r,2.4)
  g:orb(p,power*(.049+w^3*.38),col,w*.86)
  g:sparks(p,r,col,f,kind=="hit" and 8 or 13,s,true)
  local tilt=A(1.35,0,s)
  g:loop(p,.73*power*(1-w*w),col,w*.86,tilt)
  if kind=="parry" or kind=="block" then
   local normal=CFrame.lookAt(Z,d)*A(pi/2,0,0)
   g:loop(p+d*.31,.89*power*(.52+pulse*.29),cold,w+.18,normal)
   g:orb(p,power*.51,col,w*.21)
  end
 elseif kind=="cut" or kind=="dual" or kind=="fan" then
  local owner=actor(self,e.owner) or p
  local angle=k%2==0 and 1 or -1
  local rot=CFrame.lookAt(owner+U,d+owner+U)*A(0,pi,0)*A(k==-6 and f*2.7-1.42 or .2,angle*(f-.5)*2.71,angle*(kind=="fan" and .08 or .52))
  local reach=kind=="fan" and .36+r*f or (.55+.45*pulse)*r
  g:swipe(rot,reach,col,pulse*.88)
  g:swipe(rot*A(.076,0,0),reach*.89,cream,pulse*.76)
  if kind=="dual" then g:swipe(rot*A(0,0,-1.15),reach,sky,pulse) end
  if kind=="fan" then
   for i=-3,3 do
    local v=W.turn(d,i*.255)
    g:line(body+v*f*r*.52,body+v*f*r,.11,gold,w+.09,true)
   end
  end
 elseif kind=="dash" or kind=="swap" or kind=="tide" or kind=="phase" or kind=="exchange" or kind=="rift" then
  local through=kind=="phase" or kind=="rift" or kind=="exchange"
  local start=body local dest=q+U*.98
  local base=through and plum or col
  for i=1,7 do
   local angle=i*TAU/7+s+f*2.1
   local edge=side*sin(angle)*.58+U*cos(angle)*.71
   g:line(start:Lerp(dest,.63*f)+edge,dest+edge*w,.033+.076*w,i%3==0 and cream or base,w*.79,true)
  end
  if through then
   local turn=CFrame.lookAt(Z,d)*A(pi/2,0,0)
   for _,at in ipairs({body,dest}) do
    g:loop(at,1.14*pulse,base,pulse,turn)
    g:orb(at,V(1.23,2.1,1.19)*pulse,ink,pulse*.56,solid)
    g:swipe(C(at)*turn*A(0,TAU*f,0),pulse,col,pulse)
   end
  elseif kind=="swap" then
   g:shape("box",C(body-U*(f*f))*A(.47,f*1.42,.3),V(.3,.96,.29),H("8c5239"),w+.21,Enum.Material.Wood)
   for i=1,8 do g:orb(body+radial(i,.75*f)+U*(sin(i*4.9)*.58+f*.45),.23+f*.46,H("dfebf7"),.63*w,solid) end
  elseif kind=="tide" then
   for i=1,3 do
    local at=body:Lerp(dest,math.clamp(2*f-i*.19,0,1))
    g:loop(at,r*(.31+.4*f),i%2==0 and cold or sky,pulse,CFrame.lookAt(Z,d)*A(pi/2,0,0))
   end
  end
 elseif kind=="flock" or kind=="firebird" then
  local fire=kind=="firebird"
  for i=-2,2 do
   local aim=W.turn(d,i*.18)
   local at=body+aim*f*(fire and 6.1 or B.moves[100][7])+U*(sin(i*7+f*3)*.52+f*.92)
   flier(g,at,aim,t+i,fire and hot or ink,fire and gold or H("421343"),19)
   g:line(at-aim*1.85,at,.068,fire and gold or red,pulse*.86,true)
   if not fire then g:orb(at+aim*.19,.052,red,.97) end
  end
 elseif kind=="prison" then
  for i=1,10 do
   local a=floor+radial(s+i*TAU/10+t*.73,r*(.93+.065*sin(t*4)))
   g:line(a,a+U*2.41,.054,i%2==0 and red or col,min(.8,8*w,8*f))
   g:line(a,a+U*2.62,.21,ink,min(.78,8*w,8*f),true,solid)
  end
  for i=0,2 do g:loop(floor+U*(i*1.15),r,red,min(1,6*w,8*f)) end
  g:orb(body,r,red,.19*pulse)
 elseif kind=="fire" or kind=="blackfire" then
  local black=kind=="blackfire"
  local opacity=min(1,w*6)
  g:loop(floor,r,col,.62*opacity)
  for i=1,black and 7 or 5 do
   local at=floor+radial(s+i*2.4+t*.81,r*(.18+i%3*.24))
   local amount=1.3+.44*sin(13*t+i*14)
   g:flame(at,amount*(black and 1.28 or 1.05),.52,black and ink or hot,black and col or gold,.89*opacity,i*2.6+f)
   if black then g:orb(at+U*.44,V(.45,.97,.45),ink,opacity*.76,solid) end
   g:orb(at+U*((t*2+i*.49)%2.35),.052,col,.78*opacity)
  end
 elseif kind=="vortex" then
  local core=body+U*.14
  g:orb(core,r*.33*pulse,ink,.96,solid)
  g:loop(floor,r,col,w+.15)
  for i=1,5 do
   local a=t*7+i*1.26
   g:swipe(C(core)*A(.16*i,a,.23*sin(a)),r*(1-.64*f)*(.47+.11*i),i%2==1 and col or plum,pulse*.83)
   g:line(core+radial(a,r*w),core+radial(a+.87,r*w*.28),.103,cream,pulse*.64,true)
  end
 elseif kind=="lightning" or kind=="conduct" or kind=="thunder" then
  if kind=="thunder" then
   g:loop(floor,r,plum,w+.29) g:loop(floor,.8*r*pulse,cold,w+.12)
   if f>.36 and f<.89 then
    g:bolt(q,floor,.24,plum,t,s)
    g:bolt(q+radial(s,2.64),body,.12,cold,t,s+15)
    g:orb(floor,V(r,.44,r),cream,.48*pulse)
   end
  elseif kind=="conduct" then
   g:loop(floor,r*pulse,col,w)
   for i=1,4 do g:bolt(floor,floor+radial(s+i*1.59,r),.076,plum,t,s+i) end
  else
   g:bolt(body,q+U,.12,plum,t,s)
   g:line(body,q+U,.21,cold,w*.69)
   g:sparks(q+U,1.71,cold,f,9,s)
  end
 elseif kind=="meteor" then
  local impact=min(1,f*1.655)
  local center=q:Lerp(p,impact^1.66)
  local size=2.21*min(1,w*2.6)
  g:loop(floor,r,hot,.87)
  if impact<1 then
   g:loop(floor,r*(1-impact),gold,.87)
   g:orb(center,size*1.17,hot,.63)
   for j=1,7 do
    local at=center+radial(j*2.77,size*.77)
    g:flame(at,size*3,size*.82,hot,gold,.88,t+j)
   end
  else
   g:sparks(body,r*1.41,hot,(impact==1 and (f-.604)*2.5 or f),11,s,true)
  end
  g:orb(center,size,H("533442"),min(1,w*5),Enum.Material.Slate)
  for i=1,5 do g:loop(center,size,gold,w+.24,A(t+i*.5,s+i,0)) end
 elseif kind=="shade" then
  local at=p:Lerp(q,min(1,f*1.94))+U
  g:loop(q+U*.06,r,col,pulse*.85)
  local o=pulse*.8
  g:orb(at+U*.57,.208,ink,o,solid)
  g:orb(at,V(.56,.81,.41),ink,o,solid)
  for _,sign in ipairs({-1,1}) do
   g:line(at-U*.26,at+side*.37*sign-U*.94+d*sign*.31,.25,ink,o,true,solid)
   g:line(at+U*.23,at+side*.31*sign+d*(.41+sign*.44),.17,col,o,true)
  end
  g:swipe(C(at)*A(.31,f*TAU,.21),r,col,o)
 elseif kind=="thread" or kind=="plane" then
  local life=min(1,w*9)
  g:line(p,q,kind=="plane" and .22 or r,col,life*.97)
  if kind=="plane" then
   for i=-2,2 do g:line(p+U*i*pulse,q+U*i*pulse,.085,cream,pulse*.74) end
  else
   g:orb(p:Lerp(q,(t*3)%1),.082,cold,life)
  end
 elseif kind=="node" then
  g:loop(p,.43,col,.78,A(.5,t*1.31,1.26)) g:orb(p,.18,col,.86)
 elseif kind=="smoke" then
  for j=1,9 do
   local at=body+radial(s+j*2.4+t*.42,r*min(1,f*4)*(.37+j%4*.17))
   g:orb(at+U*(.4*sin(j*9)+f*.94),.82+pulse*.53,H("b19abe"),w*.49,solid)
  end
 elseif kind=="pool" then
  g:disc(floor,r,sky,.31*min(1,w*6))
  g:loop(floor,r,cold,.42+.14*sin(t*4)) g:loop(floor,r*((t*.53)%1),cold,.38)
 elseif kind=="eye" then
  g:line(p-side*1.53,p+side*1.53,.084*pulse,red,w,true)
  g:orb(p,.23*w,red,w*.81)
 elseif kind=="windup" then
  local a=(actor(self,e.owner) or p)+d*.59+U
  g:orb(a,f*.34,col,pulse*.88)
  g:loop(a,.74*w,cold,pulse,A(1.37,s,0))
 else
  local radius=min(r,7.3)
  local color=kind=="water" and sky or col
  g:loop(floor,radius*(1-w*w),color,w+.12)
  if kind~="land" and kind~="wall" then
   g:swipe(C(body)*A(.39,t*9,.29),radius*(.37+.6*f),color,pulse*.74)
   g:swipe(C(body)*A(-.28,t*9+2.9,.09),radius*(.14+.7*f),cream,pulse*.73)
  end
  if kind=="wall" then g:sparks(floor,2.31,col,f,9,s,true)
  else g:sparks(floor,radius*1.1,color,f,8,s,true) end
 end
end
function E:aura(x,t)
 local g=self.g
 local row=x.row local flags=row[9]
 if row[5]<=0 then return end
 local charge=bit32.btest(flags,1)
 local form=row[16]
 local eye=row[17]
 local p=x.p
 if eye and eye>=10 and x.rig and x.rig.poses and x.rig.poses.Lids then
  local head=x.rig.poses.Lids
  for _,j in ipairs({-1,1}) do
   local at=(head*(V(.047*j,0,-.116)*x.rig.scale))/3
   g:orb(at,.025,red,.52)
   g:line(at,at-x.dir*.25+U*.049,.022,red,.82,true)
  end
 end
 if bit32.btest(flags,2) then
  g:loop(p+U*1.12+x.dir*.5,.62,cold,.54,CFrame.lookAt(Z,x.dir)*A(pi/2,0,0))
 end
 if bit32.btest(flags,128) then
  g:loop(p+U*.16,.49,sky,.9)
  g:loop(p+U*1.26,.39,cold,.54,A(.15,0,-.24))
 end
 if bit32.btest(flags,8) then
  for j=-1,1 do
   local at=p+U*(.81+j*.22)
   g:line(at-x.dir*1.7,at,.072,cold,.61,true)
  end
 end
 if not charge and (not form or form<0) then return end
 local col=charge and sky or tint(B.colors[form])
 local tw=charge and cold or cream
 g:loop(p+U*.07,.89+sin(t*9)*.11,col,.81)
 local scale=charge and 1 or .69
 for i=1,8 do
  local a=i*TAU/8+t*1.67
  local v=p+radial(a,.48+.065*cos(a*3))+U*.09
  local h=(1.74+.61*sin(i*8+t*19))*scale
  g:flame(v,h,.47,col,tw,.33,t*2+i)
  local mote=v+U*((i*.213+t*1.7)%2.6)
  g:line(mote,mote+U*.19,.045,col,.86,true)
 end
 if charge then
  for i=1,2 do
   g:swipe(C(p+U*(i*.56))*A(.25,i*pi+t*6,.42),.93,sky,.5)
  end
 end
end
function E:guidance(s,t)
 if s.duel then return end
 local g=self.g local ui=self.ui
 local here=ui.me[3]
 local dest=ui.waypoint and ui.waypoint.p or s.goal
 local nextPad=W.route[s.nextPad]
 if nextPad then
  g:loop(nextPad+U*.23,2.1,sky,1) g:loop(nextPad+U*.2,1.9,cold,.76)
  local point=here+U
  for j=1,10 do
   local f=j/10
   local p=here:Lerp(nextPad,f)+U*(1-f+sin(f*pi)*6.66)
   g:line(point,p,.047,cold,.74) point=p
  end
 elseif ui.guide and dest and (dest-here).Magnitude>2.66 then
  local face=W.dir(here,dest)
  local side=face:Cross(U)
  local length=W.flat(dest-here).Magnitude
  for j=1,10 do
   local dist=(j+(t*1.56)%1)*1.31
   if dist>=length then break end
   local along=here+face*dist
   local y=W.floor(along,nil,s.phase==2,1.11)
   local p=V(along.X,y+.15,along.Z)
   for _,sign in ipairs({-1,1}) do
    g:line(p,p-face*.37+side*.31*sign,.068,gold,.95,true)
   end
  end
  g:loop(dest+U*.16,1.26+.17*sin(t*4.2),gold,.82)
  g:line(dest,dest+U*7.26,.15,gold,.46)
 end
 if s.job==1 and s.goal then
  g:loop(s.goal+U*1.5,1.15,red,.94,A(pi/2,t,0))
  g:orb(s.goal+U*1.5,.18,gold,.86)
 end
end
function E:frame(dt,t)
 local ui,g=self.ui,self.g
 local s=ui.snapshot
 if not s or not ui.me then return end
 self.shake*=math.exp(-dt*13)
 g:begin(ui.d.options[5],ui.d.options[3])
 local p=ui.me[3]
 local me=self.scene.models[ui.playerId]
 local visible=ui.mode=="play"
 self.tokens.Visible=visible
 if self.cut then
  local f=(t-self.cut.start)/.93
  if not visible or f>=1 then self.cut.root:Destroy() self.cut=nil
  else
   local x=math.clamp(f*6,0,1)*math.clamp((1-f)*6,0,1)
   self.cut.root.Position=UDim2.fromOffset(-585+566*(1-(1-x)^2),388)
   self.cut.icon.Rotation=142*(1-(1-f)^3)-142
  end
 end
 for i=#self.float,1,-1 do
  local v=self.float[i] local age=(t-v[3])/.69
  if age>1 then v[1]:Destroy() table.remove(self.float,i)
  else
   local a,on=workspace.CurrentCamera:WorldToViewportPoint((v[2]+U*(.34+age*1.12))*3)
   v[1].Visible=on
   local pos=ui:localPoint(a.X,a.Y)
   v[1].Position=UDim2.fromOffset(pos.X-57+sin(v[4])*age*39,pos.Y-26)
   v[1].TextTransparency=age^4
  end
 end
 for _,shot in ipairs(s.shots) do
  local at,v,k=shot[1],shot[2],shot[3]
  if (at-p).Magnitude>44 then continue end
  at+=v*math.clamp(t-self.scene.lastReceived,0,.043)
  local dir=W.unit(v)
  local c=k==90 and plum or (k==50 or k==211) and hot or k==70 and sky or gold
  local size=(k==-9 or k==205) and .081 or .236
  g:orb(at,size,c,.91) g:orb(at,size*.62,cream,.97)
  g:line(at-dir*2.15,at,size*.96,c,.78,true)
  g:line(at-dir*1.59,at,size*.37,cream,.87)
  if k==90 then g:bolt(at-dir*1.84,at,.06,plum,t,7)
  elseif k==211 or k==50 or k==70 then
   for j=1,3 do
    local v2=at+dir:Cross(U)*(.22*sin(j*2+t*19))+U*(.22*cos(j*2+t*19))
    g:line(v2,v2-dir*(.83+j*.15),.14,c,.77,true)
   end
  elseif k~=205 then g:line(at-dir*.33,at+dir*.25,.19,ink,.96,true,solid) end
 end
 for i=#self.events,1,-1 do
  local e=self.events[i]
  local f=(t-e.start)/e.life
  if f>=1 then table.remove(self.events,i) elseif f>=0 and g.count<g.max then self:draw(e,f,t) end
 end
 if me then self:aura(me,t) end
 for id,x in pairs(self.scene.models) do
  if id~=ui.playerId and (x.p-p).Magnitude<26 then self:aura(x,t) end
 end
 self:guidance(s,t)
 g:finish()
end
return E
