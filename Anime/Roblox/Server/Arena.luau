local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V,F=Vector3.new,-Vector3.zAxis
return function(S)
function S:invite(a,id,kind)
 local b=self.units[id]
 if (kind~="duel" and kind~="team") or not b or b==a or not b.player or b.room~=0 or a.room~=0 or not b.playing or not a.playing or b.hp<=0 or b.busy then return end
 if self.time<(a.inviteAt or 0) then self:tell(a,"Подожди немного перед новым приглашением") return end
 if kind=="duel" and (a.job~=0 or a.exam>0 or a.combat>0 or not W.safe(a.p)) then self:tell(a,"Для дуэли вернись в деревню и заверши контракт") return end
 a.inviteAt=self.time+6
 self.requests[b.id]={from=a.id,kind=kind,expires=self.time+18}
 self:send(b,"invite",{a.id,a.title,kind})
 self:tell(a,"Приглашение отправлено игроку "..b.title)
end
function S:answer(a,id,yes)
 local request=self.requests[a.id]
 if not request or request.from~=id or self.time>request.expires then self:tell(a,"Срок приглашения истёк") return end
 local b=self.units[id] self.requests[a.id]=nil
 if not b or a.room~=0 or b.room~=0 or not b.playing or not a.playing or a.hp<=0 or b.hp<=0 or b.busy then return end
 if not yes then self:tell(b,"Приглашение отклонено") return end
 if request.kind=="team" then
  if not self:joinTeam(a,b) then self:tell(a,"Нельзя присоединиться к этому отряду") end
 else self:startDuel(a,b,0) end
end
local function permitted(a)
 return a and a.hp>0 and a.playing and a.room==0 and a.exam==0 and a.job==0 and a.combat<=0 and W.safe(a.p)
end
function S:startDuel(a,b,index,preset)
 if a.duel or a.hp<=0 then return end
 if b and (not permitted(a) or not permitted(b)) then
  self:tell(a,"Оба соперника должны быть в деревне вне боя и задания")
  self:tell(b,"Оба соперника должны быть в деревне вне боя и задания")
  return
 end
 if not b and not B.fighters[index] then return end
 if not b and not preset and (a.exam>0 or a.combat>0 and not a.d.training) then self:tell(a,"Сначала выйди из боя или заверши экзамен") return end
 local room=self:allocate("arena")
 if not b then
  b=self:spawn(room.id,W.arena+F*5.5,"duel","arena")
  b.npcLook=index b.title=B.fighters[index] b.maxhp=180+index*12 b.hp=b.maxhp
 end
 local duel={id=room.id,first=a,second=b,opponent=index,quick=preset~=nil,start=2.8,left=99,again={},result=nil}
 room.duel=duel
 for i,x in ipairs({a,b}) do
  if x.player then
   x.returnTo={p=x.p,room=x.room,dir=x.dir,hp=x.hp,mp=x.mp,sp=x.sp,awake=x.awake,playing=x.playing,
    d=x.d,cool=x.cool,lap=x.lap,track=x.track}
   if preset then
    x.d=P.new(true) x.d.options=table.clone(x.story.options)
    local kit=B.kits[preset]
    local uid=10+((preset-1)%4)
    x.d.look=P.visual(x.story)
    x.d.slots={kit[1],uid,kit[2],-1}
    x.d.bar={kit[2]*10,kit[2]*10+1,-99,uid*10,uid*10+1,uid*10+2,-8,-9,210,211,212}
   end
  end
  x.duel=duel x.room=room.id x.playing=true x.lap=0 x.test=nil x.jumpDelay=nil
 end
 self:resetDuel(duel)
end
function S:resetDuel(d)
 d.start=2.8 d.left=99 d.result=nil d.again={}
 for i,x in ipairs({d.first,d.second}) do
  local dir=i==1 and F or -F
  x.dir=dir x.yaw=dir x.aim=dir x.killed=false x.stun=0 x.wind=0 x.damage={} x.dead=0 x.swapped=false
  self:place(x,W.arena-dir*5.5)
  if x.player then
   self:refresh(x,true) x.safe=0
   self:send(x,"arena",{i==1 and d.second.id or d.first.id,d.quick,i})
  else x.hp=x.maxhp x.cd=.7 x.grit=91 x.safe=0 x.hurt=0 x.block=false end
 end
end
function S:duelStep(room,dt)
 local d=room.duel
 if not d or d.result then return end
 if d.start>0 then d.start=math.max(0,d.start-dt) return end
 d.left=math.max(0,d.left-dt)
 if d.left<=0 or d.first.hp<=0 or d.second.hp<=0 then
  local delta=d.first.hp/d.first.maxhp-d.second.hp/d.second.maxhp
  d.result=math.abs(delta)<.00001 and 0 or delta>0 and d.first.id or d.second.id
  for _,x in ipairs({d.first,d.second}) do
   if x.player then
    local result=d.result==0 and "Ничья" or d.result==x.id and "Победа" or "Поражение"
    local reward=""
    if d.result==x.id and not x.d.training and not d.second.player and not d.quick then
     reward=P.arenaReward(x.d,d.opponent) self:changed(x)
    end
    self:zeroInput(x)
    self:send(x,"result",{result,reward})
   end
  end
 end
end
function S:again(a)
 local d=a.duel
 if not d or not d.result then return end
 d.again[a.id]=true
 if d.second.player and not (d.again[d.first.id] and d.again[d.second.id]) then self:tell(a,"Ждём согласия соперника") return end
 for i=#self.zones,1,-1 do if self.zones[i].room==d.id then table.remove(self.zones,i) end end
 for i=#self.projectiles,1,-1 do if self.projectiles[i].room==d.id then table.remove(self.projectiles,i) end end
 self.rooms[d.id].blocks={}
 self:resetDuel(d)
end
function S:leaveArena(a)
 local d=a.duel
 if not d then return end
 for _,x in ipairs({d.first,d.second}) do
  if x.player then
   local saved=x.returnTo
   x.duel=nil x.d=saved.d x.playing=saved.playing x.room=saved.room x.killed=false
   self:refresh(x,true)
   self:place(x,saved.p)
   x.dir=saved.dir x.yaw=saved.dir x.aim=saved.dir x.lap=saved.lap x.track=saved.track
   x.hp=saved.hp x.mp=saved.mp x.sp=saved.sp x.awake=saved.awake x.cool=saved.cool x.returnTo=nil
   self:send(x,x.playing and "enter" or "home",x.d.training)
   if x~=a then self:tell(x,"Соперник покинул арену") end
  end
 end
 self:purge(d.id)
end
end
