local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local W=require(R.World)
local P=require(R.Profile)
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
return function(S)
function S:element(a,kind,p,r,life,dmg,k,dir)
 local z=self:zone(a,kind,p,r,life,dmg)
 z.k=k z.dir=dir or a.dir
 self:fx(a,kind,p,p+z.dir,kind=="fire" and "ff783a" or "6ae3ff",r,life,k)
 return z
end
function S:conduct(a,p,ignore)
 local wet=W.wet(p) and p.Y<1.6
 for _,z in ipairs(self.zones) do
  if z.room==a.room and z.kind=="pool" and (z.p-p).Magnitude<z.r then wet=true break end
 end
 if not wet then return end
 self:fx(a,"conduct",p,p+U*.4,"c6b8ff",6,.61)
 for _,b in pairs(self.units) do
  if b~=ignore and self:valid(a,b) and (b.p-p).Magnitude<6 and W.clear(p,b.p,self:blocks(a)) then self:hit(a,b,13,206,W.dir(p,b.p),p) end
 end
end
function S:raise(a,p,size,life)
 local block=W.box(p+U*size.Y*.5,size,"wall")
 block.expires=self.time+life
 table.insert(self:blocks(a),block)
 self:fx(a,"wall",block.p,size,"9a7152",1,life)
 for _,b in pairs(self.units) do
  if b.room==a.room and math.abs(b.p.X-p.X)<size.X*.5+.28 and math.abs(b.p.Z-p.Z)<size.Z*.5+.28 and b.p.Y>=p.Y-.2 and b.p.Y<block.hi.Y then
   b.p=V(b.p.X,block.hi.Y,b.p.Z)
  end
 end
end
function S:delayHit(a,p,r,k,dmg,delay)
 local z=self:zone(a,"delay",p,r,delay+.09,dmg,delay)
 z.k=k return z
end
function S:invoke(a,atk,m)
 local k,dir,p=atk.k,atk.dir,a.p
 local distance,dmg=m[7],m[6]
 local extra=self:blocks(a)
 local id=math.floor(k/10)
 local eye=a.eye>0 and P.eye(a.d)==id
 local form=a.form>=0 and a.form==id
 if k==10 then distance+=a.thread end
 local enemy=self:target(a,distance,.42,dir,true)
 local q=enemy and enemy.p or W.ray(p+U,p+U+dir*distance,extra,.11)-U
 q=V(q.X,self:floor(a,q),q.Z)
 local tint=B.colors[id] or B.art_colors[k-210] or "ffe0b9"
 local function effect(tag,rad,life,at,dest)
  self:fx(a,tag,at or p,dest or q,tint,rad,life,k)
 end
 if k<0 and k~=-9 and k~=-7 then
  if k==-8 then
   local weapon=atk.weapon or a.d.gear[2]
   tint=P.weaponArts[weapon].color
   if weapon==0 then
    effect("fan",2.65,.32)
    if self:blast(a,p,distance,k,dmg,.03)>0 then
     a.sp=math.min(100,a.sp+18)
     effect("ring",1.3,.32,p,p)
    end
   elseif weapon==1 then
    local clear=W.ray(p+U*.97,p+U*.97+dir*distance,extra,.32)-U*.97
    W.move(a,clear-p,extra)
    effect("dash",1.1,.24,p,a.p)
    effect("cut",2.1,.28,a.p,a.p+dir)
    for _,b in pairs(self.units) do
     if self:valid(a,b) and (b.p-W.closest(b.p,p,a.p)).Magnitude<(b.kind=="bird" and 3.5 or 1.65)
      and W.clear(p,b.p,extra) then self:hit(a,b,dmg,k,dir,p) end
    end
   elseif weapon==2 then
    effect("dual",2.7,.34)
    local seen={} local from=p
    for hop=1,3 do
     if not enemy then break end
     local point=enemy.p
     local bolt=W.unit(W.dir(from,point),dir)
     effect("lightning",.62,.35,from+U,point+U)
     if not self:hit(a,enemy,math.round(dmg*.73^(hop-1)),k,bolt,from) then break end
     seen[enemy]=true from=point enemy=nil
     local nearest=5.5
     if hop<3 then
      for _,b in pairs(self.units) do
       if not seen[b] and self:valid(a,b) then
        local gap=(b.p-from).Magnitude
        if gap<nearest and W.clear(from,b.p,extra) then nearest=gap enemy=b end
       end
      end
     end
    end
   else
    effect("tide",1,.34,p,q)
    effect("warn",3.5,.5,q,q)
    self:blast(a,q,4,k,dmg,nil,true)
    self:delayHit(a,q,3.5,k,29,.5)
   end
  else
   local reach=distance
   if a.sword and k>=-4 and k<=-1 then
    reach+=({.65,.74,.5,1.15})[a.d.gear[2]+1]
    tint=a.d.charm==1 and "ff9842" or P.weaponArts[a.d.gear[2]].color
   end
   effect(a.sword and a.d.gear[2]==2 and "dual" or "cut",reach*.56,.23)
   local hits=self:blast(a,p,reach,k,dmg,.28)
   if hits>0 and a.sword and k>=-4 and k<=-1 then
    effect("edgeflash",k==-4 and 1.65 or .95,.27,p+U,(enemy and enemy.p or p+dir*1.6)+U)
   end
  end
  if a.form==3 and a.trace>0 and a.trail then
   self:delayHit(a,a.trail+dir*1.64,2.36,206,dmg*.5,.11)
   self:fx(a,"shade",a.trail,a.trail+dir*1.4,"bf92ee",1,.4,k)
  end
 elseif k==-9 or k==50 or k==70 or k==90 then
  self:shot(a,atk.aim,k,dmg,k==90 and 57 or k==-9 and 48 or 37)
 elseif k==-7 or k==22 then
  if not a.ground then a.slam={r=distance,k=k,dmg=dmg} a.v=-U*28
  else a.slam={r=distance,k=k,dmg=dmg} self:slam(a) end
 elseif k==0 or k==2 or k==20 or k==21 or k==60 or k==61 or k==91 then
  self:blast(a,p,distance,k,dmg,(k==0 or k==21) and .25 or (k==60 and .11 or nil))
  if k==61 then a.v=U*11.4 a.ground=false end
  if k==60 or k==61 then
   for _,z in ipairs(self.zones) do
    if z.room==a.room and z.kind=="fire" and (p-z.p).Magnitude<distance+z.r then
     z.p=W.ray(z.p+U,z.p+U+dir*5,extra,.2)-U
     self:fx(a,"fire",z.p,z.p+dir,"ff7731",z.r,z.life-z.t,z.k)
    end
   end
  end
  if k==91 then self:conduct(a,p,nil) end
  effect(k==91 and "conduct" or (k==20 or k==21) and "water" or k==0 and "palm" or "gust",distance,.46)
 elseif k==1 then a.reflect=.53 effect("parry",1.77,.53) self:master(a,k)
 elseif k==10 then
  local anchor=W.ray(p+U,p+U+atk.aim*distance,extra,.15)
  effect("thread",.08,.32,p+U,anchor)
  W.move(a,W.unit(W.flat(anchor-p))*math.min(distance,(anchor-p).Magnitude*.86),extra)
  a.v=U*(form and 13.2 or math.clamp(anchor.Y-p.Y,3,9)) a.ground=false self:master(a,k)
 elseif k==11 and enemy then
  effect("thread",.11,.34,p+U,q+U)
  if self:hit(a,enemy,dmg,k,dir) and enemy.kind~="bird" and enemy.lock<=0 then
   W.move(enemy,W.flat(p+dir*1.63-enemy.p),extra) enemy.v=Z
  end
 elseif k==12 then
  local center=W.ray(p+U,p+dir*4.8+U,extra)-U
  local z=self:zone(a,"wire",center,3.8,7.3,dmg) z.k=k
  local side=dir:Cross(U)
  effect("thread",.049,z.life,center+U*.51-side*3.8,center+U*.51+side*3.8)
 elseif k==30 and a.trail then
  local old=a.trail
  if W.clear(p,old,extra,.3) then a.p=old end
  a.trail=p a.trace=0 a.safe=.27 self:master(a,k)
  effect("swap",1.33,.58,p,a.p)
 elseif k==31 then a.cloak=2.24 effect("smoke",3.42,2.24) self:master(a,k)
 elseif k==32 then
  local where=W.ray(p+U,p+dir*4+U,extra)-U
  self:delayHit(a,where,3.36,k,dmg,.54)
  effect("shade",2.8,.85,p,where)
 elseif k==40 then
  local at=W.ray(p+U,p+U*3.4+atk.aim*distance,extra,.38)
  at=V(at.X,math.max(at.Y,self:floor(a,at)+1.4),at.Z)
  if #a.nodes>=4 then table.remove(a.nodes,1) end
  table.insert(a.nodes,{p=at,life=12})
  effect("node",.46,12,at,at+U) self:master(a,k)
 elseif k==41 then
  local node=a.nodes[#a.nodes]
  if not node then return end
  if W.clear(p,node.p,extra,.29) then a.p=node.p a.v=U*2.9 a.ground=false end
  self:blast(a,a.p,3.5,k,dmg)
  effect("thread",.25,.36,p,a.p)
 elseif k==42 then
  for i=2,#a.nodes do
   local c,d=a.nodes[i-1].p,a.nodes[i].p
   effect("plane",2.76,.46,c,d)
  end
  for _,b in pairs(self.units) do
   if self:valid(a,b) then
    for i=2,#a.nodes do
     local point=W.closest(b.p+U,a.nodes[i-1].p,a.nodes[i].p)
     if (point-b.p-U).Magnitude<3.66 and W.clear(point,b.p,extra) then self:hit(a,b,dmg,k,dir) break end
    end
   end
  end
  if form and a.planeReset then a.planeReset=false a.cool["42"]=nil else a.nodes={} end
 elseif k==51 then
  for i=1,5 do
   local pos,frac=W.ray(p+U,p+U+dir*i*1.98,extra,.13)
   if frac<1 then break end
   self:element(a,"fire",pos-U,1.66,4.2,dmg,k,dir)
  end
 elseif k==71 then
  self:element(a,"pool",p+dir*3.2,6,6.1,0,k) self:master(a,k)
 elseif k==80 then
  local at=W.ray(p+U,p+dir*3.2+U,extra,.19)-U
  local size=math.abs(dir.Z)>math.abs(dir.X) and V(5.2,3.87,.82) or V(.82,3.87,5.2)
  self:raise(a,at,size,7) self:master(a,k)
 elseif k==81 then
  self:blast(a,p,5.5,k,dmg)
  self:raise(a,p,V(2.42,3.55,2.42),5.4)
  a.v=U*10.61 a.ground=false
 elseif k==100 then
  effect("flock",1.1,.68)
  self:blast(a,p,distance,k,dmg,.73)
 elseif k==101 and enemy then
  if self:hit(a,enemy,dmg,k,dir) then
   local life=eye and 1.98 or 1.45
   if enemy.kind~="bird" and enemy.lock<=0 then enemy.stun=life enemy.v=Z else enemy.cd=math.max(enemy.cd,.85) end
   effect("prison",1.23,life,q,q+U*2)
  end
 elseif k==102 and enemy then
  if self:hit(a,enemy,dmg,k,dir) then
   local z=self:zone(a,"burn",q,1.27,form and 3.55 or 2.45,8,.53)
   z.target=enemy
   effect("blackfire",z.r,z.life,q,q+U*2)
  end
 elseif k==110 then
  a.safe=eye and 1.18 or .79
  W.move(a,W.unit(a.move,dir)*6,extra)
  a.inertia=Z effect("phase",.85,a.safe,p,a.p) self:master(a,k)
 elseif k==111 then
  local radius=form and 6.6 or 4.8
  self:delayHit(a,q,radius,k,dmg,.39)
  effect("vortex",radius,.94,q,q+U*2)
 elseif k==112 and enemy then
  local dest=enemy.p-enemy.dir*1.42
  if W.clear(p,dest,extra,.32) then
   a.p=dest a.v=Z a.dir=W.dir(dest,enemy.p) a.safe=.28
   self:hit(a,enemy,dmg,k,a.dir)
   effect("rift",1.8,.45,p,dest)
  end
 elseif k==120 then
  W.move(a,dir*9,extra) a.inertia=Z
  for _,b in pairs(self.units) do
   if self:valid(a,b) and (b.p-W.closest(b.p,p,a.p)).Magnitude<(b.kind=="bird" and 3 or 1.59)
    and W.clear(p,b.p,extra) then self:hit(a,b,dmg+(eye and 8 or 0),k,dir,p) end
  end
  effect("lightning",.94,.48,p,a.p)
 elseif k==121 and enemy then
  if enemy.kind=="dummy" or enemy.kind=="bird" or enemy.lock>0 then
   enemy.grit=math.max(0,enemy.grit-28)
   self:hit(a,enemy,dmg,k,dir)
  elseif W.clear(p,enemy.p,extra,.32) then
   a.p,enemy.p=enemy.p,p a.v=Z enemy.v=Z a.dir=-dir
   self:hit(a,enemy,dmg,k,-dir)
  end
  effect("exchange",1.4,.58,p,q)
 elseif k==122 then
  local radius=form and 5.5 or 3.8
  self:delayHit(a,q,radius,k,dmg,.55)
  effect("thunder",radius,1.08,q,q+U*19)
 elseif k==130 then
  a.fan=.55
  self:blast(a,p,6.25,k,dmg+(eye and 8 or 0),.12)
  effect("fan",6.2,.56,p,p+dir*6.2)
 elseif k==131 then
  self:delayHit(a,q,3.2,k,dmg,.43)
  effect("shade",1.65,.91,q+dir*2.47,q)
  if form then self:delayHit(a,q,3.2,231,18,.89) effect("shade",1.45,1.33,q-dir*2.47,q) end
 elseif k==132 then
  self:delayHit(a,q,5.65,k,dmg,1.1)
  effect("meteor",5.65,1.82,q,q+U*17)
 elseif k==210 then
  W.move(a,dir*7.7,extra)
  for _,b in pairs(self.units) do
   if self:valid(a,b) and (b.p-W.closest(b.p,p,a.p)).Magnitude<2.22 and W.clear(p,b.p,extra) then self:hit(a,b,dmg,k,dir,p) end
  end
  effect("tide",1.68,.74,p,a.p)
 elseif k==211 then
  for i=-1,1 do self:shot(a,W.turn(atk.aim,i*.157),211,dmg,34) end
  effect("firebird",2.42,.51,p,p+dir*4)
 elseif k==212 then
  for _,j in ipairs({-1,1}) do
   local start=p+dir:Cross(U)*j*1.55
   local dest=W.ray(start+U,start+dir*6.5+U,extra,.22)-U
   if enemy and (enemy.p-p).Magnitude<10 then dest=enemy.p+dir:Cross(U)*j*.53 end
   self:delayHit(a,dest,2.5,k,dmg,.26+(j+1)*.12)
   effect("shade",1.21,.64,start,dest)
  end
 end
end
function S:objects(dt)
 for i=#self.projectiles,1,-1 do
  local shot=self.projectiles[i]
  local a=shot.a
  local room=self.rooms[shot.room]
  if not room or not a.playing or a.room~=shot.room or a.hp<=0 or shot.life<=0 then table.remove(self.projectiles,i) continue end
  shot.life-=dt
  local from=shot.p
  local at,fraction=W.ray(from,from+shot.v*dt,room.blocks,.088)
  local struck=nil
  local blocked=fraction<1
  local near=1e6
  for _,b in pairs(self.units) do
   if self:valid(a,b) then
    local center=b.p+U*(b.kind=="bird" and 3.14 or 1.01)
    local test=W.closest(center,from,at)
    local radius=b.kind=="bird" and 3.44 or .805
    local distance=(test-from).Magnitude
    if b.fan>0 and W.dir(b.p,from):Dot(b.dir)>.09 then radius=5.9 end
    if distance<near and (center-test).Magnitude<radius and W.clear(from-U,center-U,room.blocks) then
     near=distance struck=b
    end
    for j=#b.nodes,1,-1 do
     local point=b.nodes[j].p
     if (point-W.closest(point,from,at)).Magnitude<.54 then
      table.remove(b.nodes,j) self:fx(b,"break",point,nil,"fbe3ab",1,.31)
      blocked=true
     end
    end
   end
  end
  if struck and (struck.reflect>0 or struck.fan>0) and W.dir(struck.p,from):Dot(struck.dir)>-.04 then
   shot.a=struck shot.p=at shot.v=-shot.v shot.k=205 shot.life=1.84
   self:fx(struck,"parry",at,nil,"adfeff",1.3,.46)
   self:fx(struck,"missile",at,at+shot.v,"b9fcff",.16,1.84,205)
   continue
  end
  if struck or blocked or at.Y<=W.base(at,room.phase==2) then
   if struck then self:hit(a,struck,shot.damage,shot.k,W.unit(W.flat(shot.v)),from-U) end
   local ground=V(at.X,W.floor(at,room.blocks,room.phase==2),at.Z)
   if shot.k==50 then self:element(a,"fire",ground,1.83,3.54,6,50)
   elseif shot.k==70 then self:element(a,"pool",ground,3.66,5.13,0,70)
   elseif shot.k==90 then self:conduct(a,ground,struck) end
   self:fx(a,"burst",at,nil,"f4e3ba",.71,.21)
   table.remove(self.projectiles,i)
  else shot.p=at end
 end
 for i=#self.zones,1,-1 do
  local z=self.zones[i]
  local a=z.owner
  if a.room~=z.room or not a.playing or a.hp<=0 or not self.rooms[z.room] then table.remove(self.zones,i) continue end
  z.t+=dt
  if z.kind=="delay" or z.kind=="resonance" then
   if z.t>=z.delay and not z.done then
    z.done=true
    self:blast(a,z.p,z.r,z.k,z.dmg,nil,z.k==111)
    if z.k==-8 then self:fx(a,"water",z.p,nil,"58e6df",z.r,.57,z.k) end
    if z.k==122 then self:conduct(a,z.p,nil) end
    self:fx(a,"burst",z.p+U*.75,nil,z.k==132 and "ffae44" or "acc4ff",z.r*.74,.44,z.k)
   end
  elseif z.kind=="burn" then
   if z.target.hp<=0 or z.target.room~=a.room then z.life=0
   elseif z.t>=z.delay then
    z.delay+=.53
    self:hit(a,z.target,z.dmg,206,Z,z.target.p)
    self:fx(a,"blackfire",z.target.p,z.target.p+U*2,"841954",1.3,.57)
   end
  elseif z.kind=="ring" then
   local radius=z.t*B.world.ring_speed
   for _,b in pairs(self.players) do
    if self:valid(a,b) and not z.hit[b.id] and b.p.Y<=z.p.Y+1.1 and math.abs(W.flat(b.p-z.p).Magnitude-radius)<.66 then
     z.hit[b.id]=true self:hit(a,b,z.dmg,204,W.dir(z.p,b.p),z.p)
    end
   end
  elseif z.kind=="pool" or z.kind=="fire" or z.kind=="wire" then
   for _,b in pairs(self.units) do
    if not self:valid(a,b) and b~=a then continue end
    local dist=(b.p-z.p).Magnitude
    if z.kind=="wire" then
     local axis=z.dir:Cross(U)
     if a~=b and (b.p-W.closest(b.p,z.p-axis*z.r,z.p+axis*z.r)).Magnitude<.82 and W.clear(z.p,b.p,self:blocks(b)) then
      self:hit(a,b,z.dmg,z.k,z.dir) z.life=0 break
     end
    elseif dist<=z.r then
     if z.kind=="pool" then b.wet=2.2
     elseif a~=b and (z.hit[b.id] or 0)<=z.t and (b.fireTicks or 0)<=self.time and W.clear(z.p,b.p,self:blocks(b)) then
      self:hit(a,b,z.dmg,z.k,z.dir,z.p)
      b.fireTicks=self.time+.37 z.hit[b.id]=z.t+.63
     end
    end
   end
  end
  if z.t>=z.life then table.remove(self.zones,i) end
 end
end
end
