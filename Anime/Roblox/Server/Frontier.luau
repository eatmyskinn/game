local R=game:GetService("ReplicatedStorage").Shinobi
local W=require(R.World)
local V=Vector3.new
local camps={V(-17,-1,-64),W.spots[15][2]}
local road={V(-3,0,9),V(3,0,9)}
local function announce(s,text)
 for _,a in pairs(s.players) do
  if a.playing and a.room==0 then s:tell(a,text) end
 end
end

return function(S)
 function S:frontier(room)
  local now=self.time
  if not room.trader then
   local m=self:spawn(0,road[1],"escort","merchant")
   m.title="Странник • настой за 15" m.npcLook=2
   m.guardRoute=road m.activePoint=1
   room.trader=m
   room.nextRaid=now+90
   room.score={0,0,0}
  end
  local raid=room.raid
  if raid then
   if now>=raid.finish or raid.left==0 then
    for _,unit in ipairs(raid.units) do self.units[unit.id]=nil end
    room.raid=nil
    room.nextRaid=now+210
    if raid.left>0 then announce(self,"Налётчики отступили") end
   end
   return
  end
  if now<room.nextRaid then return end
  local count=0
  for _,a in pairs(self.players) do
   if a.playing and a.room==0 then count+=1 end
  end
  if count==0 then room.nextRaid=now+15 return end
  local index=self:rng()<.5 and 1 or 2
  local center=camps[index]
  raid={finish=now+150,units={},left=3,point=center,
   name=index==1 and "За мостом" or "Лагерь",members={}}
  room.raid=raid
  local wave={"patrol","archer","master"}
  for i=2,math.min(4,count) do
   table.insert(wave,"patrol")
   table.insert(wave,i%2==0 and "shield" or "archer")
  end
  raid.left=#wave
  for i,kind in ipairs(wave) do
   local p=center+V(((i-1)%3-1)*3,0,3-math.floor((i-1)/3)*4)
   local b=self:spawn(0,p,kind,"raid")
   b.guardRoute={p,p+V(0,0,4)} b.activePoint=1
   if i==3 then
    b.title="Вожак налёта"
    b.maxhp=math.floor(b.maxhp*(1.6+.45*math.min(count-1,5)))
    b.hp=b.maxhp
   end
   table.insert(raid.units,b)
  end
  announce(self,"Налёт • "..raid.name.." • Врагов: "..raid.left.." • 150 с")
 end

 function S:raidKill(room,b)
  local raid=room.raid
  if not raid or b.counted then return end
  b.counted=true
  raid.left-=1
  for id in pairs(b.damage) do raid.members[id]=true end
  if raid.left>0 then return end
  local scored={}
  for _,a in pairs(self.players) do
   if a.room~=0 or not a.playing or a.busy or a.hp<=0 or (a.p-raid.point).Magnitude>42 then continue end
   local credit=raid.members[a.id]
   for _,ally in ipairs(self:teamMates(a)) do
    if raid.members[ally.id] and (ally.p-a.p).Magnitude<35 then credit=true end
   end
   if not credit then continue end
   local d=a.d
   d.coins+=90 d.materials+=2
   local rare=self:rng()<.1
   if rare then d.seals+=5 end
   if d.clan>0 then
    d.glory+=1
    if not scored[d.clan] then room.score[d.clan]+=1 scored[d.clan]=true end
   end
   self:changed(a)
   self:tell(a,"Налёт отражён • +90 монет, +2 материала"..(rare and " • +5 печатей!" or ""))
  end
 end

 function S:daily(a,kind)
  local d=a.d
  if a.room~=0 or d.training then return end
  local day=math.floor(os.time()/86400)
  if d.day~=day then d.day=day d.hunts=0 d.orders=0 end
  local goal=kind=="hunts" and 5 or 2
  if d[kind]>=goal then return end
  d[kind]+=1
  if d[kind]==goal then
   d.seals+=3 d.coins+=60
   self:tell(a,"Задание дня • +3 печати и +60 монет")
  end
  self:changed(a)
 end
end
