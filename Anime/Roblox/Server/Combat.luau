local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
return function(S)
function S:master(a,k)
 if not a.player or k==a.test or k<0 or k>=140 or not B.moves[k] then return end
 local id=math.floor(k/10)
 if a.d.training then return end
 a.d.master[id+1]+=1
 if a.d.lesson==5 and P.line(id) then a.d.lesson=6 end
 self:changed(a)
end
function S:hit(a,b,base,k,dir,point)
 if not self:valid(a,b) or b.safe>0 or a.hp<=0 then return false end
 local source=point or a.p
 local room=self:room(a)
 local bird=b.kind=="bird"
 local head=b.p+U*(bird and 3.2 or 1)
 b.combat=5 a.combat=5
 if b.block and W.dir(b.p,source):Dot(b.dir)>.15 then
  if b.parry>0 then
   b.parry=0 b.parries+=1 b.awake=math.min(100,b.awake+13)
   self:fx(b,"parry",head,b.p+b.dir+U,"a9fcff",1.69,.49)
   if a.kind~="bird" and a.kind~="dummy" then a.stun=.65 a.atk=nil a.wind=0 end
   if b.player then
    if b.d.slots[1]==0 then
     b.resonance=math.min(b.resonance+1,3)
     if b.form==0 then self:zone(b,"resonance",b.p,6,.46,22,.31) end
    end
    if a.kind=="bird" and room.phase==2 then self:bellStrike(b,room,true) end
    if b.eye>0 and P.rank(b.d)>=3 and a.kind~="bird" and (a.p-b.p).Magnitude<12 then
     a.block=false self:hit(b,a,28,221,W.dir(b.p,a.p))
    end
    if b.exam==2 and a.examinee==b.id then
     b.exam=3 a.cd=1.44 self:tell(b,"Парирование принято! Теперь победи наставника")
    end
   end
   return false
  end
  b.grit-=((k==-5 or k==0) and 56 or 16)
  if b.grit>0 then self:fx(b,"block",head,b.p+b.dir,"92caff",.81,.27) return false end
  b.block=false b.grit=70 b.stun=.65 b.inputs.block=nil
  self:fx(b,"break",head,nil,"ff5847",1.65,.43)
 end
 if bird and room.phase==2 then
  if a.p.Y>=2.2 and (b.p-a.p).Magnitude<19 and k~=201 then self:bellStrike(a,room,false) end
  return false
 end
 local dmg=base
 if a.player then
  self:master(a,k)
  local school=a.d.slots[1]
  if school==1 and (b.wet>0 or W.wet(b.p)) then a.thread=math.min(9,a.thread+2) end
  if school==2 and not a.ground and k<0 and not b.mark then b.mark={from=b.p,by=a.id,untilT=self.time+4} end
  local stat=k>=0 and 5 or ((k==-8 or k==-9) and 2 or 1)
  dmg=math.max(1,math.round(base*math.max(.42,1-a.hits*.055)*(a.form>=0 and 1.12 or 1)*P.bonus(a.d,stat)))
  if a.sword and k>=-4 and k<=-1 then dmg+=P.edge(a.d) end
  if k==0 then dmg+=a.resonance*6 a.resonance=0 end
  if a.team and (bird or b.elite or b.group=="raid") then
   local prior=b.lastAlly
   if prior and prior~=a.id and a.team[prior] and self.time-b.linkTime<=2 then
    dmg=math.round(dmg*1.15)
    if self.time>=(b.linkNotice or 0) then
     self:tell(a,"Связка отряда • +15% урона") b.linkNotice=self.time+4
    end
   end
   b.lastAlly=a.id b.linkTime=self.time
  end
  a.hits+=1 a.total+=dmg a.streak=1.35 a.awake=math.min(100,a.awake+7)
  if k>=-3 and k<=-1 and a.ground then a.combo=-k a.comboTime=.91 elseif k==-4 or k==-6 then a.combo=0 end
  if a.atk and a.atk.k==k then a.atk.didHit=true end
  if b.kind=="dummy" then
   local lesson=a.d.lesson
   if (lesson==1 and a.combo>=2) or (lesson==2 and k==-6) or (lesson==3 and not a.ground and k~=-6) then
    a.d.lesson+=1 self:changed(a)
   end
  end
  b.damage[a.id]=(b.damage[a.id] or 0)+dmg
 else
  b.awake=math.min(100,b.awake+4)
 end
 if b.kind~="dummy" then b.hp=math.max(0,b.hp-dmg) end
 b.hurt=.19 b.charge=false b.inputs.charge=nil
 self:fx(a,"hit",head,head+dir,b.player and "ff644c" or "ffe0a2",1.11,.29,dmg)
 if bird then
  if room.phase==1 and b.hp<=b.maxhp*B.world.bird_phase then
   room.phase=2 room.rings=2 b.hp=math.floor(b.maxhp*B.world.bird_phase) b.p=V(b.p.X,4,b.p.Z)
   b.wind=0 b.cd=1.45 b.recover=0
   self:fx(b,"form",b.p,nil,"ffc164",5.5,1.22)
   for _,hero in pairs(self.players) do
    if hero.room==b.room and hero.playing and (hero.p-b.p).Magnitude<52 then self:tell(hero,"Два колокола! Бей с колонн или парируй перья клавишей F") end
   end
  elseif k==-6 or k==11 or k==20 or k==111 or k==121 then
   b.grit-=26
   if b.grit<=0 then b.grit=80 b.wind=0 b.cd=3.1 self:fx(b,"break",head,nil,"ffc869",3,.51) end
  end
 elseif k~=206 then
  if b.lock<=0 then
   b.stun=math.max(b.stun,(k==-1 or k==-2 or k==-3 or k==21) and .48 or .32)
   if b.daze<=0 then b.daze=2.5 end
   b.atk=nil b.wind=0 b.wait=0 b.launch=nil b.hold=0
  end
  if k~=101 and k~=220 and k~=110 then
   b.v=dir*((k==-4 or k==-5 or k==60) and 15 or 1.4)+U*b.v.Y
  end
  if (k==-6 or k==20) and b.lock<=0 then
   b.v=U*13+b.dir*-.8 b.stun=1.08 b.ground=false
   if a.player then a.chase=b a.chaseTime=.35 end
  elseif k==21 and b.lock<=0 then
   b.mark={from=b.p,by=a.id,untilT=self.time+4} b.v=U*2.7
  elseif k==-7 or k==22 then
   b.v=-U*25
   if b.mark and b.mark.by==a.id then
    local pos=b.mark.from b.mark=nil
    if a.form==2 and W.clear(b.p,pos,self:blocks(b)) then b.p=pos end
    self:hit(a,b,B.world.seal_burst,206,Z)
    self:fx(a,"water",b.p,nil,"6be6fe",3.5,.67)
   end
  elseif a.player and not a.ground and (k==-1 or k==-2) and b.lock<=0 then
   b.v=U*3.1 a.v=U*2.6
  end
 end
 if b.hp<=0 and not b.killed then b.killed=true self:kill(a,b) end
 return true
end
function S:zone(a,kind,p,r,life,dmg,delay)
 local z={owner=a,room=a.room,kind=kind,p=p,r=r,life=life,t=0,dmg=dmg or 0,delay=delay or 0,
  tick=0,hit={},dir=a.dir,k=201}
 table.insert(self.zones,z)
 return z
end
function S:blast(a,p,r,k,dmg,cone,pull)
 local result=0
 for _,b in pairs(self.units) do
  if not self:valid(a,b) then continue end
  local radius=r+(b.kind=="bird" and 2.6 or .28)
  if (b.p-p).Magnitude>radius then continue end
  local dir=W.dir(p,b.p)
  if cone and dir:Dot(a.dir)<cone then continue end
  if not W.clear(p,b.p,self:blocks(a)) then continue end
  if self:hit(a,b,dmg,k,dir,p) then
   result+=1
   if pull and b.kind~="bird" and b.lock<=0 then W.move(b,W.flat(p-b.p)*.78,self:blocks(b)) b.v=Z end
   if k==130 and b.kind~="bird" then b.v=dir*19+U*4 end
  end
 end
 return result
end
function S:shot(a,dir,k,damage,speed)
 local p=a.p+U*(a.kind=="bird" and 3.1 or 1.14)
 local vel=W.unit(dir,a.dir)*(speed or 32)
 table.insert(self.projectiles,{p=p,v=vel,k=k,a=a,damage=damage,room=a.room,life=2.4})
 self:fx(a,"missile",p,p+vel,k==50 and "ff6921" or k==70 and "56d5ff" or k==90 and "dbb1ff" or "ffd493",.15,2.4,k)
end
function S:tryAttack(a)
 if not a.queued or a.buffer<=0 or a.stun>0 or a.dash>0 or a.hold>0 or a.block then return end
 if a.atk and (not a.atk.didHit or a.atk.t<a.atk.wind+.057 or a.atk.k==-5 or a.atk.k==-4 or a.atk.k>=100) then return end
 local requested=a.queued
 if a.launch and requested~="heavy" then return end
 a.queued=nil a.buffer=0
 local k
 if requested=="attack" then
  if not a.ground then
   if a.airHits>=2 then return end
   k=-1-a.airHits
  elseif a.inputs.jump and (a.combo==2 or a.combo==3) then k=-6 a.jumpDelay=nil
  else k=-1-a.combo end
 elseif requested=="heavy" then
  k=a.ground and -5 or -7
 else
  k=(requested==4 and a.test) or a.d.bar[requested]
  if (requested==7 or requested==8) and k==-99 then self:tell(a,"Откроется на уровне 2") return end
  if type(requested)=="number" and requested>=9 and requested<=11 and not a.d.training and P.level(a.d)<P.artLevels[requested-8] then
   self:tell(a,P.skill(requested+201).."  •  Уровень "..P.artLevels[requested-8]) return
  end
  if not k or k==-99 then self:tell(a,"Пустая ячейка  •  Tab открывает свиток техник") return end
  if k>=0 and k<140 and k~=a.test and (not P.has(a.d.unlocked,k) or not P.has(a.d.slots,math.floor(k/10))) then return end
  if k>=0 and not a.ground and a.skillAir then return end
 end
 local art=k==-8 and P.weaponArts[a.d.gear[2]]
 local m=art and art.move or B.moves[k]
 if not m then return end
 local cd=tostring(k)
 if a.cool[cd] then return end
 if k>=0 and a.mp<m[4] then self:tell(a,"Недостаточно чакры  •  Удерживай C") return end
 if k<0 and a.sp<m[4] then self:tell(a,"Не хватает выносливости") return end
 if k==30 and a.trace<=0 then self:tell(a,"Сначала сделай рывок Q") return end
 if (k==41 or k==42) and #a.nodes<(k==41 and 1 or 2) then self:tell(a,"Поставь воздушные узлы") return end
 if (k==101 or k==102 or k==112 or k==121 or k==11) and not self:target(a,m[7],.42,a.yaw,true) then self:tell(a,"Наведи прицел на видимого врага") return end
 if not a.ground then
  if k>=0 then a.skillAir=true elseif k==-1 or k==-2 then a.airHits+=1 end
 end
 if art then
  a.sword=true
  self:fx(a,"windup",a.p,a.p+a.yaw,art.color,.75,m[1],k)
 end
 if k==-7 then a.launch=nil end
 if k<0 then a.sp-=m[4] else a.mp-=m[4] end
 if m[5]>0 then a.cool[cd]=m[5] end
 local dir=a.yaw
 if k<0 and k~=-9 then
  local near=self:target(a,m[7]+.84,.53,dir,true)
  if near then dir=W.unit(W.dir(a.p,near.p),dir) end
 end
 a.dir=dir a.charge=false a.face=.5
 a.atk={k=k,weapon=art and a.d.gear[2] or nil,t=0,wind=m[1],duration=m[1]+m[2]+m[3],dir=dir,aim=a.aim,didHit=false,used=false}
 a.last=k
 if k<0 and k~=-9 and k~=-8 and a.ground then W.move(a,dir*.41,self:blocks(a)) end
 if k==120 or k==132 or k>=210 then self:fx(a,"windup",a.p,a.p+dir,"b7eaff",.66,m[1],k) end
end
function S:slam(a)
 local attack=a.slam a.slam=nil
 self:blast(a,a.p,attack.r,attack.k,attack.dmg)
 self:fx(a,"water",a.p,nil,"96defd",attack.r,.52,attack.k)
end
function S:attackStep(a,dt)
 local atk=a.atk
 if atk then
  atk.t+=dt
  local m=atk.weapon and P.weaponArts[atk.weapon].move or B.moves[atk.k]
  if atk.t>=atk.wind and not atk.used then
   atk.used=true
   self:invoke(a,atk,m)
  end
  if atk.t>=atk.duration then a.atk=nil end
 end
 if a.buffer>0 then self:tryAttack(a) end
end
end
