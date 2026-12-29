local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
local t=B.world
return function(S)
function S:fall(a,dt)
 local extra=self:blocks(a)
 local v=a.v
 if W.flat(v).Magnitude>.01 then
  local contact=W.move(a,W.flat(v)*dt,extra)
  v=W.flat(v)*(contact and 0 or math.exp(-dt*5.4))+U*v.Y
 end
 local floor=self:floor(a)
 local delta=v.Y*dt-t.gravity*.5*dt*dt
 local vy=v.Y-t.gravity*dt
 if a.p.Y+delta<=floor and vy<=0 then
  if not a.ground then
   if vy< -10 then self:fx(a,"land",a.p,nil,"eddab1",1.3,.28) end
   a.jump2=true a.airDash=true a.skillAir=false a.airHits=0
   a.extraJump=a.player and a.d.boss
   if a.slam then self:slam(a) end
  end
  a.p=V(a.p.X,floor,a.p.Z) a.ground=true
  a.v=W.flat(v)
 else
  if delta>0 then
   local hit,k=W.ray(a.p+U*1.63,a.p+U*(1.63+delta),extra,.075)
   if k<1 then delta=math.max(0,hit.Y-a.p.Y-1.66) vy=0 end
  end
  a.p+=U*delta a.ground=false a.v=W.flat(v)+U*vy
 end
 if W.wet(a.p) and a.p.Y<=W.base(a.p,self:room(a).phase==2)+.18 then a.wet=2.2 end
end
function S:jump(a)
 if a.launch or a.stun>0 or a.hold>0 then return end
 if a.atk and a.ground then a.jumpDelay=.115 return end
 if a.ground then
  a.pad=W.pad(a.p)
  if a.pad>0 then a.hold=.001 return end
  -- Short delay permits the Space + attack chord without an unwanted ground jump.
  a.jumpDelay=.079
 elseif a.jump2 or a.extraJump then
  if a.sp<10 then return end
  if a.jump2 then a.jump2=false else a.extraJump=false end
  a.sp-=10
  a.v=U*10.4 a.inertia=W.unit(a.move,a.yaw)*6.4
  self:fx(a,"gust",a.p,a.p+U,"a9ebed",1.12,.4)
 end
end
function S:releaseJump(a)
 if a.hold>0 and a.ground then
  local power=a.hold a.hold=0
  local target=W.nextPad(a.p,a.yaw,a.pad)
  if power>.21 and target>0 then
   local dest=W.route[target]
   local distance=(dest-a.p).Magnitude
   a.launch={from=a.p,to=dest,time=0,life=math.clamp(distance/t.branch_speed,1.15,6),peak=t.branch_height*(.7+power*.4),target=target}
   a.dir=W.dir(a.p,dest) a.inertia=Z a.ground=false a.v=Z
   if a.pad==1 then a.lap=.001 a.track=1 end
   self:fx(a,"gust",a.p,a.p+a.dir,"8af4d1",1.7,.58)
  else
   a.v=U*(t.jump+power*4) a.inertia=a.yaw*(power*14) a.ground=false
  end
 elseif a.wall then
  a.v=U*t.jump*.99 a.inertia=a.yaw*7-a.wall*5 a.wall=false a.ground=false
  self:fx(a,"gust",a.p,nil,"ffe2a4",.7,.34)
 end
end
function S:dash(a)
 if a.stun>0 or a.launch then return end
 if a.chaseTime>0 and a.chase and a.chase.hp>0 and self:valid(a,a.chase) then
  local dest=a.chase.p-W.dir(a.p,a.chase.p)*1.24+U*.16
  if not W.clear(a.p,dest,self:blocks(a),.2) then return end
  a.p=dest a.v=U*5.1 a.ground=false a.chaseTime=0 a.atk=nil a.airHits=0 a.safe=.12 a.chase=nil
  self:fx(a,"dash",a.p-a.dir*2,a.p,"ffcb90",1.46,.29)
  return
 end
 if a.sp<t.dash_cost or a.cool.dash or (not a.ground and not a.airDash) then return end
 if a.atk and (not a.atk.didHit or a.atk.t<a.atk.wind) then return end
 if not a.ground then a.airDash=false end
 local dir=W.unit(a.move,a.yaw)
 a.sp-=t.dash_cost a.dash=.18 a.dashDir=dir a.atk=nil a.safe=math.max(a.safe,.12) a.cool.dash=.56 a.charge=false
 a.hold=0 a.block=false a.v=Z a.inertia=dir*5.4
 if a.d.slots[1]==3 or table.find(a.d.slots,3) then a.trail=a.p a.trace=1.05 end
 self:fx(a,"dash",a.p,a.p+dir*6.8,"7adfff",.8,.29)
end
function S:substitute(a)
 if not a.d.training and P.level(a.d)<2 then self:tell(a,"Подмена откроется на уровне 2") return end
 if a.cool.swap or a.mp<30 or a.launch or a.hp<=0 then return end
 local p=a.p a.mp-=30 a.cool.swap=18 a.stun=0 a.daze=0 a.lock=.42 a.safe=.25
 a.atk=nil a.v=Z a.block=false a.parry=0 a.guard=0 a.charge=false a.hold=0
 W.move(a,W.unit(a.move,-a.yaw)*6,self:blocks(a))
 self:fx(a,"swap",p,a.p,"ffe4ac",.73,.79)
 self:zone(a,"decoy",p,.69,.66,0)
end
function S:form(a,slot)
 if a.form>=0 then a.form=-1 self:tell(a,"Пробуждение завершено") return end
 local id=a.d.slots[slot]
 if not a.d.exam then self:tell(a,"Пройди экзамен наставника для пробуждения") return end
 if id<0 or a.awake<50 then self:tell(a,"Для формы накопи 50 энергии в бою") return end
 a.form=id a.planeReset=true a.flash=.66
 self:fx(a,"form",a.p,a.p+U*2,B.colors[id],2.43,.88)
 self:tell(a,"Пробуждение  •  "..B.names[id])
end
function S:eyePower(a)
 local id=P.eye(a.d)
 if id<0 then self:send(a,"page","eyes") return end
 if a.eye<=0 then
  if a.cool.eye or a.mp<18 then self:tell(a,a.cool.eye and "Взгляд восстанавливается" or "Нужно 18 чакры") return end
  a.mp-=18 a.eye=9 a.cool.eye=19 a.flash=.72
  self:fx(a,"eye",a.p+U*1.53,a.p+a.dir+U*1.53,B.colors[id],.8,.67,id)
  self:tell(a,P.title(id)..(P.rank(a.d)>1 and "  •  J ещё раз для иллюзии" or "  •  Окно парирования увеличено"))
 else
  if P.rank(a.d)<2 then self:tell(a,"Иллюзия откроется на уровне 2 или после победы на арене") return end
  if a.cool.illusion or a.mp<15 then return end
  local target=self:target(a,18,.53,a.yaw,true)
  if not target then self:tell(a,"Наведи прицел на врага в пределах 18 м") return end
  if target.kind=="bird" and self:room(a).phase==2 then self:tell(a,"Сначала разбей колокола") return end
  a.mp-=15 a.cool.illusion=6 target.block=false target.wind=0 target.v=Z
  if self:hit(a,target,17,220,a.yaw) and target.lock<=0 and target.kind~="bird" then target.stun=1.45 target.echo=1.45 end
  self:fx(a,"prison",target.p,target.p+U*2,"ff314c",1.14,1.45)
 end
end
function S:drink(a)
 if a.duel then return end
 if a.d.flasks<=0 then self:tell(a,"Снадобья кончились  •  P открывает лавку") return end
 if a.cool.heal or a.hp>=a.maxhp then return end
 a.hp=math.min(a.hp+60,a.maxhp) a.d.flasks-=1 a.cool.heal=24 a.med=1
 self:fx(a,"heal",a.p,a.p+U*1.8,"6ef9a0",1.42,.78)
 self:changed(a)
end
function S:heroMotion(a,dt)
 if a.lap>0 then a.lap+=dt end
 if a.form>=0 then
  a.awake=math.max(0,a.awake-t.awaken_drain*dt)
  if a.awake<=0 then a.form=-1 end
 end
 if a.streak<=0 then a.hits=0 a.total=0 end
 if a.comboTime<=0 then a.combo=0 end
 if a.stun>0 then a.launch=nil a.hold=0 a.jumpDelay=nil a.charge=false a.block=false self:fall(a,dt) return end
 if a.launch then
  local l=a.launch l.time+=dt
  local f=math.min(1,l.time/l.life)
  a.p=l.from:Lerp(l.to,f)+U*4*f*(1-f)*l.peak
  if f>=1 then
   a.p=l.to a.launch=nil a.v=Z a.ground=true a.jump2=true a.airDash=true
   if l.target==(a.track or 0)+1 then a.track=l.target end
   if l.target==#W.route and a.track==#W.route and a.lap>0 then
    if a.d.record==0 or a.lap<a.d.record then a.d.record=a.lap self:changed(a) end
    self:tell(a,string.format("Маршрут пройден за %.2f с  •  Рекорд %.2f с",a.lap,a.d.record))
    a.lap=0 a.track=0
   end
  end
  return
 end
 if a.jumpDelay then
  a.jumpDelay-=dt
  if a.jumpDelay<=0 then
   a.jumpDelay=nil
   if a.ground and a.sp>=4 then
    a.sp-=4 a.ground=false a.v=U*t.jump
    self:fx(a,"land",a.p,nil,"f2d89e",.82,.22)
   end
  end
 end
 a.pad=W.pad(a.p)
 if a.hold>0 then
  a.hold=math.min(1,a.hold+dt*1.26) a.nextPad=W.nextPad(a.p,a.yaw,a.pad)
 else a.nextPad=0 end
 if a.dash>0 then
  local step=math.min(dt,a.dash)
  W.move(a,a.dashDir*7*(step/.18),self:blocks(a))
  a.dash=math.max(0,a.dash-dt) a.dir=a.dashDir
  return
 end
 local wasCharging=a.charge
 a.block=a.inputs.block==true and not a.atk and a.hold==0
 a.charge=a.inputs.charge==true and not a.block and not a.atk and a.hold==0
 if a.charge then
  a.mp=math.min(a.maxmp,a.mp+t.regen*dt*(table.find(a.d.talents,4) and 1.5 or 1))
  if not wasCharging then self:fx(a,"charge",a.p,nil,"7ccbff",.71,.49) end
 elseif a.combat<=0 then a.mp=math.min(a.maxmp,a.mp+dt*2.7) end
 if a.combat<=0 and not a.duel and a.hp<a.maxhp then a.hp=math.min(a.maxhp,a.hp+dt*3.1) end
 if not a.block then a.grit=math.min(100,a.grit+dt*15.3) end
 if not a.cool.dash then a.sp=math.min(100,a.sp+dt*17.2) end
 local water=W.wet(a.p) and a.p.Y<=W.base(a.p,self:room(a).phase==2)+.16
 a.swim=water and a.mp<.75
 if water and not a.charge then a.mp=math.max(0,a.mp-dt*3.9) end
 local speed=a.swim and t.swim or a.inputs.run and t.run or t.walk
 if a.atk then speed*=.32 elseif a.charge or a.block then speed*=.26 end
 if a.hold>0 then speed=0 end
 if a.face>0 or a.block or a.atk or a.duel then a.dir=a.atk and a.atk.dir or a.yaw
 elseif a.move.Magnitude>0 then a.dir=a.move end
 local planar=(a.move*speed+a.inertia)*dt
 a.inertia*=math.exp(-dt*(a.ground and 6.15 or 3.45))
 local contact=W.move(a,planar,self:blocks(a))
 local oldWall=a.wall
 a.wall=false
 if contact and a.inputs.jump and a.sp>.5 and a.hold==0 and not a.swim and a.move.Magnitude>0 then
  a.wall=a.move a.sp=math.max(0,a.sp-11*dt) a.v=U*t.wall a.ground=false a.jumpDelay=nil
 elseif oldWall and a.v.Y>0 then
  a.inertia=oldWall*6 a.v=U*4
 end
 self:fall(a,dt)
 if a.ground and a.lap>0 and W.pad(a.p)==0 then a.lap=0 a.track=0 end
 if a.duel then
  local rel=W.flat(a.p-W.arena)
  if rel.Magnitude>22.6 then a.p=W.arena+rel.Unit*22.6+U*a.p.Y end
 elseif a.p.Z>54 or a.p.Z< -224 or math.abs(a.p.X)>164 then
  self:place(a,W.spawn) self:tell(a,"За пределами долины  •  Возвращение в школу")
 end
end
end
