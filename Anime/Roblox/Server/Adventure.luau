local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
return function(S)
function S:wakeBird(room)
 if room.bird and room.bird.hp>0 or room.respawn and self.time<room.respawn then return end
 if room.bird then self.units[room.bird.id]=nil end
 room.bird=self:spawn(room.id,W.spots[9][2],"bird","boss")
 room.bird.cd=2 room.phase=1 room.rings=2 room.bellWait=0 room.respawn=nil
end
function S:bellStrike(a,room,returned)
 if room.phase~=2 or self.time<room.bellWait then return end
 room.bellWait=self.time+.77 room.rings-=1
 local bird=room.bird
 bird.damage[a.id]=(bird.damage[a.id] or 0)+1
 self:fx(bird,"break",bird.p+V(room.rings==1 and -3 or 3,3,0),nil,"fff07a",3.38,.65)
 self:tell(a,(returned and "Перо отражено" or "Колокол расколот")..(room.rings>0 and "  •  Остался один" or "  •  Ядро открыто!"))
 if room.rings==0 then
  room.phase=3 bird.p=V(bird.p.X,-1,bird.p.Z) bird.cd=3.12 bird.wind=0
  self:fx(bird,"water",bird.p,nil,"b4f7ff",6,.81)
 end
end
function S:openGate(room)
 room.gate=false
 for i=#room.blocks,1,-1 do if room.blocks[i].kind=="gate" then table.remove(room.blocks,i) end end
end
function S:setupDrill(a,id)
 a.drill=id
 local room=self:room(a)
 local positions={W.spawn,V(-24,-1,-50),V(0,0,-6),V(7,0,-37),V(0,-1,-144)}
 self:place(a,positions[id] or W.spawn)
 if id==2 then
  a.d.slots={2,0,8,9} a.d.bar={80,90,81,20,21,22,-8,-9,210,211,212}
  for _,x in pairs(self.units) do
   if x.room==room.id and x.kind=="rival" then x.p=a.p+V(0,0,-10) x.home=x.p x.cd=2 end
  end
 elseif id==3 then self:spawn(room.id,a.p+V(0,0,-2.36),"master","spar")
 elseif id>=4 then
  a.d.slots={0,2,8,9} a.d.bar={80,90,81,0,1,2,-8,-9,210,211,212}
  if id==4 then
   for _,x in pairs(self.units) do
    if x.room==room.id and x.kind=="shield" then x.p=V(6,0,-43) x.home=x.p end
   end
  end
 end
 self:tell(a,B.drill_tips[id] or B.drill_tips[1])
end
function S:worldStep(room,dt)
 if room.id==0 then self:frontier(room) end
 if room.respawn and self.time>=room.respawn then self:wakeBird(room) end
 if room.cut and room.cutUntil<=self.time then room.cut=false end
 if room.escort and room.escort.hp>0 then
  local e=room.escort
  local near=false
  for _,a in pairs(self.players) do
   if a.job==6 and a.room==room.id and (a.p-e.p).Magnitude<12 and a.hp>0 then near=true break end
  end
  local dest=W.escort[e.path]
  if near and dest then
   e.dir=W.dir(e.p,dest)
   e.move=e.dir
   e.p+=e.dir*dt*4.4
   if (e.p-dest).Magnitude<.55 then
    e.path+=1
    if e.path==4 or e.path==7 or e.path==9 then
     for i=-1,1,2 do self:spawn(room.id,e.p+V(i*4,0,-4),"patrol","ambush") end
    end
   end
  else e.move=Z end
  if e.path>#W.escort then
   for _,a in pairs(self.players) do
    if a.room==room.id and a.job==6 and (a.p-e.p).Magnitude<22 then self:complete(a) end
   end
   self.units[e.id]=nil room.escort=nil
  end
 end
end
function S:teamMates(a)
 local party={a}
 if a.team then
  for key in pairs(a.team) do
   local b=self.units[key]
   if b and b~=a and b.room==a.room and b.playing then table.insert(party,b) end
  end
 end
 return party
end
function S:unteam(a)
 if not a.team then return end
 local party=a.team
 party[a.id]=nil a.team=nil
 for id in pairs(party) do
  local b=self.units[id]
  if b and #self:teamMates(b)<2 then b.team=nil end
 end
end
function S:joinTeam(a,b)
 if a.team or not b or b.d.training or a.room~=0 or b.room~=0 or a==b then return false end
 local team=b.team or {[b.id]=true}
 local count=0 for _ in pairs(team) do count+=1 end
 if count>=4 then return false end
 team[a.id]=true a.team=team b.team=team
 self:tell(a,"В отряде с "..b.title) self:tell(b,a.title.." присоединился к отряду")
 if b.job~=0 and a.job==0 then a.job=b.job a.progress=b.progress end
 return true
end
function S:startContract(a,id)
 if not W.jobs[id] or a.duel or a.exam>0 or not W.safe(a.p) then return false,"Возьми контракт у доски в деревне" end
 if a.job~=0 then return false,"Заверши или отмени текущий контракт" end
 if id==5 and not a.d.bell then return false,"Верни украденный колокол" end
 local room=self:room(a)
 for _,ally in ipairs(self:teamMates(a)) do
  if ally.job==0 and ally.exam==0 and (id~=5 or ally.d.bell) then
   ally.job=id ally.progress=0
   self:tell(ally,"Контракт  •  "..W.jobs[id][2])
  end
 end
 local p=W.jobs[id][3]
 if id>=2 and id<=4 then
  local group="job"..id
  local exists=false
  for _,b in pairs(self.units) do if b.room==a.room and b.group==group and b.hp>0 then exists=true end end
  if not exists then
   for i,kind in ipairs(({{},{"shield","patrol","archer"},{"patrol","shield"},{"master"}})[id]) do
    self:spawn(a.room,p+V((i-2)*2.1,0,2.4*(i%2)),kind,group)
   end
  end
 elseif id==5 then self:wakeBird(room)
 elseif id==6 and not room.escort then
  local e=self:spawn(a.room,W.escort[1],"escort","escort")
  e.path=2 room.escort=e
 end
 return true
end
function S:complete(a)
 local job=W.jobs[a.job]
 if not job then return end
 a.job=0 a.progress=0
 self:daily(a,"orders")
 self:tell(a,job[2].."  •  "..P.reward(a.d,job[5],job[6],job[7]))
 self:changed(a)
end
function S:startExam(a)
 if a.exam>0 or a.job>0 or a.duel or not W.safe(a.p) then self:tell(a,"Заверши контракт и вернись к наставнику") return end
 if a.d.exam then self:tell(a,"Экзамен пройден  •  Пробуждение на Z") return end
 if not a.d.bell then self:tell(a,"Сначала верни колокол курьеру Иве") return end
 a.exam=1 a.timer=B.world.exam a.gates=1
 self:tell(a,"Доберись до крыши школы и первых двух крон за 45 секунд")
end
function S:cancel(a)
 a.exam=0 a.timer=0 a.job=0 a.progress=0
 for id,b in pairs(self.units) do if b.examinee==a.id then self.units[id]=nil end end
 self:tell(a,"Задание отменено")
end
function S:use(a)
 if a.duel then return end
 local room=self:room(a)
 if room.trader and (room.trader.p-a.p).Magnitude<2.6 and W.nearest(a.p)==0 then
  self:send(a,"page","traveler") return
 end
 for i,p in ipairs(W.secrets) do
  if not P.has(a.d.scrolls,i) and (p-a.p).Magnitude<=2.86 then
   table.insert(a.d.scrolls,i)
   a.d.dust+=12 self:tell(a,"Тайный свиток  •  +12 осколков") self:changed(a) return
  end
 end
 if a.job==3 and a.progress>=2 and (W.jobs[3][3]-a.p).Magnitude<4 then self:complete(a) return end
 local spot=W.nearest(a.p)
 if spot==1 then self:send(a,"page","training")
 elseif spot==2 then self:send(a,"page","hall")
 elseif spot==3 then self:startExam(a)
 elseif spot==4 then
  if a.d.bell then self:send(a,"page","jobs")
  elseif a.stolen then
   a.d.bell=true P.syncArts(a.d) a.mission=false a.stolen=false
   local msg=P.reward(a.d,150,100,3)
   self:wakeBird(room) self:changed(a)
   self:tell(a,"Колокол возвращён!  "..msg) self:send(a,"page","second")
  else
   a.mission=true
   self:tell(a,"Ива  •  Страж у моста унёс колокол. Обойди его по воде или заберись на крышу.")
  end
 elseif spot==5 then self:send(a,"page","jobs")
 elseif spot==6 then self:send(a,"page","inventory")
 elseif spot==7 then room.cut=true room.cutUntil=self.time+52 self:tell(a,"Растяжки срезаны  •  Подкрепления не будет")
 elseif spot==8 and a.p.Z< -78 then self:openGate(room) a.d.shortcut=true self:changed(a) self:tell(a,"Короткий путь открыт")
 elseif spot==9 then self:send(a,"page","boss")
 elseif spot==10 then self:send(a,"page","arena")
 elseif spot==11 or spot==24 then self:send(a,"page","shop")
 elseif spot==23 then self:send(a,"page","jobs")
 elseif spot==25 then self:send(a,"page","inventory")
 elseif spot==26 then self:tell(a,"За рекой • Саё бьёт веером, а Дзин раскалывает землю по прямой")
 elseif spot==27 then self:tell(a,"За рекой • Рэн атакует рывком. У Аки держись за краем вихря")
 else self:tell(a,"Подойди ближе к отмеченному месту") end
end
function S:progressStep(a,dt)
 if a.duel then return end
 if a.d.lesson==4 and a.charge then a.d.lesson=5 self:changed(a) end
 if a.test and (a.p-W.spots[1][2]).Magnitude>10 then a.test=nil self:tell(a,"Проба завершена") end
 if a.exam==1 then
  a.timer-=dt
  if a.timer<=0 then a.exam=0 self:tell(a,"Время вышло  •  Снова поговори с наставником")
  elseif (a.p-W.route[a.gates]).Magnitude<4 then
   a.gates+=1
   if a.gates>3 then
    a.exam=2 a.timer=0
    self:place(a,V(0,0,12))
    local rival=self:spawn(a.room,V(0,0,8.5),"master","exam")
    rival.examinee=a.id rival.cd=.9 rival.title="Наставник" rival.npcLook=2
    self:tell(a,"Смотри на замах. Нажми F перед касанием")
   end
  end
 end
 if a.job==1 and (a.p-W.runner[a.progress+1]).Magnitude<2.8 then
  a.progress+=1 self:fx(a,"form",a.p,nil,"ffdc7f",1.3,.5)
  if a.progress==3 then self:complete(a) end
 end
end
function S:objective(a)
 if a.duel then return "Поединок",W.arena end
 if a.exam==1 then return "Экзамен  •  "..math.ceil(a.timer).." с",W.route[a.gates] end
 if a.exam>=2 then return a.exam==2 and "Парируй замах на F" or "Победи наставника",V(0,0,9) end
 if a.job>0 then
  local job=W.jobs[a.job]
  if a.job==1 then return "Печати  "..a.progress.." / 3",W.runner[a.progress+1] end
  if a.job==6 and self:room(a).escort then return "Сопровождай Иву",self:room(a).escort.p end
  if a.job==3 and a.progress>=2 then return "Освободи пленника  •  E",job[3] end
  return job[2]..((a.job==2 or a.job==3) and "  •  "..a.progress.."/"..(a.job==2 and 3 or 2) or ""),job[3]
 end
 if not a.d.created then return "Открой облик",W.spawn end
 if a.d.lesson==5 then
  for i,key in ipairs({"R","T","Y"}) do
   if a.d.bar[3+i]>=0 then return "Примени технику • "..key,W.spots[1][2] end
  end
  if a.d.slots[1]<0 and a.d.slots[2]<0 then return "Открой бладлайн у алтаря • E",W.spots[2][2] end
  return "Назначь технику бладлайна • Tab",W.spots[1][2]
 end
 if a.stolen then return "Верни колокол Иве",W.spots[4][2] end
 if a.mission then return "Отыщи колокол у щитоносца",W.spots[12][2] end
 if a.d.lesson<5 then return ({"Дважды нажми ЛКМ","После двух ударов — пробел + ЛКМ","Q и удар в воздухе","Зажми C для заряда"})[a.d.lesson],W.spots[1][2] end
 if not a.d.bell then return "Поговори с Ивой у ворот",W.spots[4][2] end
 if not a.d.exam then return "Испытание наставника",W.spots[3][2] end
 if not a.d.boss then return "Бронзовая цапля",W.spots[9][2] end
 return "Контракты деревни",W.spots[5][2]
end

function S:kill(killer,b)
 if b.duel then return end
 if b.player then
  b.inputs={} b.atk=nil b.block=false b.charge=false b.launch=nil
  self:fx(b,"smoke",b.p,nil,"b9bdcc",1.3,1.22)
  return
 end
 local room=self:room(b)
 if b.group=="raid" then self:raidKill(room,b) end
 if b.kind=="escort" then
  room.escort=nil
  for _,a in pairs(self.players) do
   if a.room==b.room and a.job==6 then a.job=0 self:tell(a,"Ива ранена  •  Повтори сопровождение у доски") end
  end
  return
 end
 if b.kind=="bird" then room.phase=0 room.respawn=self.time+28 end
 if b.examinee then
  local a=self.units[b.examinee]
  if a and a.exam==3 and not a.d.exam then
   a.exam=0 a.d.exam=true a.awake=100 self:changed(a)
   self:tell(a,"Экзамен пройден  •  "..P.reward(a.d,200,150,10))
  elseif a then a.exam=0 self:tell(a,"Нужно парировать хотя бы один удар наставника") end
  return
 end
 for _,a in pairs(self.players) do
  if b.room~=a.room or not a.playing or a.hp<=0 then continue end
  local participated=b.damage[a.id]~=nil or (a.team and a.team[killer.id] and (a.p-b.p).Magnitude<38)
  local here=(a.p-b.p).Magnitude<35
  if participated and here and b.kind~="dummy" then self:daily(a,"hunts") end
  if b.kind=="bird" then
   if participated and (a.p-b.p).Magnitude<62 then
    local first=not a.d.boss
    a.d.boss=true a.d.materials+=3
    if not first and self:rng()<B.world.relic_chance then a.d.skin=true end
    local msg=P.reward(a.d,first and 300 or 80,first and 200 or 60,first and 5 or 0)
    if a.job==5 then self:complete(a) end
    self:tell(a,(first and "Свиток воздушного толчка  •  " or "Материалы цапли +3  •  ")..msg)
    self:changed(a)
   end
  elseif b.elite then
   if participated and here then
    local first=b.elite<=2 and not P.has(a.d.charms,b.elite)
    if first then table.insert(a.d.charms,b.elite) end
    local reward=if b.elite>2 then P.reward(a.d,65+10*b.elite,38+5*b.elite,1) else P.reward(a.d,first and 180 or 55,first and 110 or 35,first and 2 or 0)
    self:tell(a,(first and P.charms[b.elite][1] or b.title).."  •  "..reward)
    self:changed(a)
   end
  elseif participated or here and a.job>0 and b.group=="job"..a.job then
   if a.mission and b.kind=="shield" and b.group=="bridge" then
    a.stolen=true self:tell(a,"Колокол найден! Вернись к Иве")
   end
   if a.job>0 and b.group=="job"..a.job then
    a.progress+=1
    local remain=0
    for _,other in pairs(self.units) do if other.group==b.group and other.room==b.room and other.hp>0 then remain+=1 end end
    if remain==0 then
     if a.job==3 then a.progress=2 self:tell(a,"Нажми E у пленника") else self:complete(a) end
    end
   end
   if participated then P.reward(a.d,16,9,0) self:changed(a) end
  end
 end
 if b.group=="bridge" and b.kind=="patrol" and not room.cut and self.time>=(room.reinforce or 0) then
  room.reinforce=self.time+45
  self:spawn(room.id,V(3,2.5,-59),"patrol","backup")
 end
end
function S:deathStep(a)
 if a.duel then return end
 if a.player then
  if a.dead>=2.3 then
   if a.exam>0 then self:cancel(a) end
   a.killed=false self:refresh(a,true) self:place(a,W.spawn)
   self:tell(a,"Ты снова во дворе школы")
  end
 elseif a.kind~="bird" and a.dead>1.3 then
  if a.elite or a.group=="bridge" or a.group=="river" then
   if a.dead>=(a.elite and 45 or 20) then
    a.cycles=0 a.wind=0 a.lock=0 a.evade=0
    self:place(a,a.home) a.hp=a.maxhp a.damage={} a.lastAlly=nil a.grit=80 a.swapped=false a.alert=false a.killed=false a.dead=0 a.cd=2
   end
  else self.units[a.id]=nil end
 end
end
function S:ai(a,dt)
 if a.kind=="dummy" then
  if a.combat<=0 and (a.p-a.home).Magnitude>.05 then self:place(a,a.home) end
  return
 end
 if a.group=="merchant" then
  local dest=a.guardRoute[a.activePoint]
  if (a.p-dest).Magnitude<.4 then
   a.move=Z
   a.pause=(a.pause or 0)+dt
   if a.pause>8 then a.pause=0 a.activePoint=3-a.activePoint end
  else
   a.dir=W.dir(a.p,dest) a.move=a.dir
   W.move(a,a.dir*dt*1.6,self:blocks(a))
  end
  return
 end
 if a.kind=="escort" or a.stun>0 then return end
 local room=self:room(a)
 local bird=a.kind=="bird"
 local target=nil
 local distance=bird and 34 or (a.duel and 65 or a.kind=="archer" and 24 or 14)
 if a.examinee then target=self.units[a.examinee]
 else
  for _,b in pairs(self.players) do
   if not self:valid(a,b) or b.cloak>0 or b.busy then continue end
   local dist=(b.p-a.p).Magnitude
   if dist<distance and (not a.elite or (b.p-a.home).Magnitude<19) and (bird or W.clear(a.p,b.p,room.blocks)) then target=b distance=dist end
  end
  if a.group=="ambush" and room.escort and (room.escort.p-a.p).Magnitude<distance then target=room.escort end
 end
 if not target or target.room~=a.room or not target.playing then
  a.alert=false a.wind=0 a.block=false a.move=Z
  local dest=a.home
  if a.guardRoute and not a.duel then
   if (a.p-dest).Magnitude<.25 then a.activePoint=(a.activePoint or 1)%2+1 a.home=a.guardRoute[a.activePoint] end
  end
  if not bird and W.flat(dest-a.p).Magnitude>.36 then
   a.dir=W.dir(a.p,dest) a.move=a.dir W.move(a,a.dir*dt*2.83,room.blocks)
  end
  if a.examinee and (not target or target.exam==0) then self.units[a.id]=nil end
  return
 end
 local dist=(target.p-a.p).Magnitude
 local dir=W.unit(W.dir(a.p,target.p),a.dir)
 if a.wind<=0 then a.dir=dir end
 a.alert=true a.move=Z
 local stats=B.enemy[a.kind] or B.enemy.patrol
 if a.wind>0 then
  a.wind=math.max(0,a.wind-dt)
  if a.wind<=0 then
   local aim=a.attackDir
   a.cd=stats[4] a.pose=.33
   local p=a.aimPoint
   local k=a.pattern
   if bird then
    if k==1 then
     local where=V(a.p.X,-.98,a.p.Z)
     self:zone(a,"ring",where,32,2.48,B.world.ring)
     self:fx(a,"ring",where,nil,"ffc164",32,2.48)
    elseif k==2 then
     self:fx(a,"burst",p,nil,"ffad4c",3.1,.36)
     self:blast(a,p,3.8,201,stats[2])
    else
     self:shot(a,p+U-(a.p+U*3.1),202,B.world.feather,20)
     a.cd=1.84
    end
   elseif k==6 then
    self:fx(a,"ring",a.p,nil,"ff8d38",4.1,.42)
    self:fx(a,"cut",a.p+U,a.p+aim*4,"ff7131",4,.3)
    self:blast(a,a.p,4.1,201,26)
   elseif k==7 then
    self:fx(a,"water",p,nil,"51eaff",3.25,.78)
    self:blast(a,p,3.25,201,24,nil,true)
    for _,angle in ipairs({-.34,0,.34}) do self:shot(a,W.turn(aim,angle),70,9,15) end
   elseif k==8 then
    local old=a.p
    W.move(a,aim*math.min(12,(p-old).Magnitude+1),room.blocks)
    self:fx(a,"lightning",old,a.p,"a87cff",1.3,.52)
    if (W.closest(target.p,old,a.p)-target.p).Magnitude<1.6 and W.clear(old,target.p,room.blocks) then self:hit(a,target,30,201,aim,old) end
   elseif k==9 then
    for j=-3,3 do
     local ray=W.turn(aim,j*.19)
     self:fx(a,"cut",a.p+U,a.p+U+ray*5,"ffb453",2,.33)
     self:shot(a,ray,201,11,19)
    end
   elseif k==10 then
    self:fx(a,"ring",a.p,nil,"5cffe2",5.5,.57)
    self:blast(a,a.p,5.5,201,29)
    for j=0,7 do self:shot(a,W.turn(aim,j*math.pi/4),70,8,13) end
   elseif k==11 then
    for j=-1,1 do
     local q=p+aim*(j*3.9)
     self:fx(a,"ring",q,nil,"ff5476",1.9,.45)
     self:blast(a,q,1.9,201,34,nil,true)
    end
   elseif k==4 then self:shot(a,p-a.p,201,stats[2],24)
   elseif k==5 then
    self:fx(a,"lightning",a.p,p,"af8eff",.76,.41)
    local old=a.p W.move(a,aim*math.min(7,dist),room.blocks)
    if (W.closest(target.p,old,a.p)-target.p).Magnitude<1.6 and W.clear(old,target.p,room.blocks) then self:hit(a,target,22,201,aim,old) end
   else
    self:fx(a,"cut",a.p,a.p+aim*2,"ff9575",1.79,.23)
    local trick=false
    for _,z in ipairs(self.zones) do
     if z.kind=="decoy" and z.owner==target and (z.p-p).Magnitude<1.42 then trick=true break end
    end
    if not trick and W.flat(p-target.p).Magnitude<2.17 and (a.p-target.p).Magnitude<3.6 and aim:Dot(dir)>.06 and W.clear(a.p,target.p,room.blocks) then
     self:hit(a,target,stats[2],-12,aim)
    end
   end
  end
  return
 end
 local archer=a.kind=="archer"
 if not bird then
  if a.examinee and target.exam==2 then a.block=false
  else a.block=(a.grit>10 and a.cd>.29 and a.kind=="shield" and dist<6.2) or a.guard>0 end
  if (a.kind=="rival" or a.kind=="master" or a.duel) and not a.examinee then
   if not a.swapped and target.combo>=3 and dist<3.8 and target.atk and target.atk.k==-4 then
    a.swapped=true a.safe=.28 a.block=false a.stun=0 a.cd=.6
    self:fx(a,"swap",a.p,a.p+dir:Cross(U)*5.35,"f7ebb2",.9,.76)
    W.move(a,dir:Cross(U)*5.35,room.blocks) return
   end
   if a.evade<=0 then
    for _,s in ipairs(self.projectiles) do
     if s.a==target and (s.p-a.p).Magnitude<7.2 and s.v:Dot(a.p-s.p)>0 then
      a.evade=4.8 a.v=dir:Cross(U)*18 self:fx(a,"dash",a.p,a.p+a.v*.19,"ffce94",.78,.22) break
     end
    end
   end
  end
  if not archer and dist>2.36 then
   local offset=(not a.examinee and a.kind~="duel" and dist<8 and a.id%2==0) and .39 or 0
   a.move=W.turn(dir,offset)
   local speed=a.duel and 6.1 or a.kind=="shield" and 3.2 or 4.1
   W.move(a,a.move*dt*speed,room.blocks)
   if a.elite and a.cd<=0 and dist<(a.elite==1 and 4 or a.elite==5 and 5.2 or 12) then
    a.move=Z
   elseif a.duel and dist>8 and a.cd<=0 then a.pattern=5 else return end
  end
 end
 if a.cd>0 or target.hp<=0 then return end
 if not bird and not archer and not a.duel then
  local count=0
  for _,x in pairs(self.units) do if x.room==a.room and x.wind>0 and x.victim==target.id then count+=1 end end
  if count>=2 then a.cd=.23 return end
 end
 a.cycles=(a.cycles or 0)+1
 a.block=false a.victim=target.id a.aimPoint=target.p a.attackDir=dir
 a.pattern=bird and (room.phase==2 and 3 or (a.cycles%2==0 and 1 or 2)) or archer and 4 or a.duel and (dist>5 or a.cycles%3==0) and 5 or 0
 if a.elite and (a.cycles%2==1 or dist>2.36) then
  a.pattern=5+a.elite
  a.wind=a.elite==1 and .8 or 1.12
  if a.hp<a.maxhp*.5 then a.wind*=.78 end
  a.windFull=a.wind a.lock=a.wind
  local tint=({"ff6335","52cbff","a87cff","ffb453","5cffe2","ff5476"})[a.elite]
  if a.elite==6 then
   for j=-1,1 do self:fx(a,"warn",a.p,a.aimPoint+dir*(j*3.9),tint,1.9,a.wind,7) end
  else
   local center=(a.elite==1 or a.elite==5) and a.p or a.aimPoint
   self:fx(a,"warn",a.p,center,tint,({4.1,3.25,1.6,3,5.5})[a.elite],a.wind,center==a.p and 6 or 7)
  end
  return
 end
 a.wind=stats[3] a.windFull=a.wind
 local aimPoint=a.pattern==1 and a.p or a.aimPoint
 self:fx(a,"warn",a.p,aimPoint,"ff5d43",bird and 3.79 or archer and .66 or 1.69,a.wind,a.pattern)
end
end
