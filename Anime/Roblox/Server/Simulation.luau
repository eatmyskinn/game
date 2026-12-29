-- Single source of combat and progression state. No Roblox avatars or character
-- replication are trusted for damage, movement, odds or rewards. Time is injected.
local R=game:GetService("ReplicatedStorage"):WaitForChild("Shinobi")
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local V,U,Z,F=Vector3.new,Vector3.yAxis,Vector3.zero,-Vector3.zAxis
local S={}
S.__index=S
function S.new(hooks)
 local self=setmetatable({time=0,units={},players={},rooms={},matches={},requests={},nextId=0,
  nextRoom=0,sequence=0,projectiles={},zones={},hooks=hooks or {}},S)
 self:createRoom(0,"valley")
 return self
end
function S:rng() return self.hooks.random and self.hooks.random() or math.random() end
function S:send(a,kind,data)
 if a and a.player and self.hooks.send then self.hooks.send(a,kind,data) end
end
function S:tell(a,text)
 self:send(a,"toast",text)
end
function S:changed(a)
 if not a.player then return end
 a.dirty=true
 a.revision+=1
end
function S:fx(a,kind,p,q,tint,r,life,k)
 if not self.hooks.fx then return end
 self.sequence+=1
 self.hooks.fx(a.room,{kind,p,q or p,tint or "fff1bc",r or 1,life or .37,k or 0,a.id,self.sequence})
end
function S:room(a) return self.rooms[a.room] end
function S:blocks(a) return self.rooms[a.room].blocks end
function S:floor(a,p,margin)
 local room=self:room(a)
 return W.floor(p or a.p,room.blocks,room.phase==2,margin)
end
function S:place(a,p)
 a.p=p a.v=Z a.inertia=Z a.dash=0 a.launch=nil a.hold=0 a.chase=nil a.wall=false a.stun=0 a.atk=nil
 a.move=Z a.inputs={} a.airDash=true a.jump2=true a.ground=true a.combo=0 a.streak=0 a.block=false a.charge=false
 a.p=V(p.X,self:floor(a),p.Z)
end
function S:actor(room,p,kind,hp,group)
 self.nextId+=1
 local a={id=self.nextId,room=room,p=p,home=p,kind=kind,hp=hp,maxhp=hp,group=group or "",
  v=Z,dir=F,move=Z,inertia=Z,aim=F,yaw=F,inputs={},mp=100,sp=100,maxmp=100,grit=100,chaseTime=0,
  dash=0,hold=0,airDash=true,jump2=true,ground=true,hits=0,total=0,streak=0,combo=0,comboTime=0,
  stun=0,safe=0,hurt=0,lock=0,daze=0,wind=0,wait=0,cd=1,guard=0,parry=0,wet=0,dead=0,awake=0,evade=0,
  charge=false,block=false,alert=false,form=-1,eye=0,echo=0,flash=0,med=0,fan=0,reflect=0,cloak=0,
  resonance=0,thread=0,skillAir=false,airHits=0,cool={},nodes={},planeReset=false,buffer=0,sky=0,
  last=-1,job=0,progress=0,exam=0,timer=0,parries=0,lap=0,pad=0,nextPad=0,quiet=0,trace=0,rollDelay=0,
  damage={},revive=0,playing=true,drill=0,npcLook=1,blink=0,revision=0,pose=0,face=0,confirm=0,combat=0}
 self.units[a.id]=a
 return a
end
function S:spawn(room,p,kind,group)
 local a=self:actor(room,p,kind,B.enemy[kind] and B.enemy[kind][1] or 100,group)
 a.title=({patrol="Дозорный",archer="Лучник",rival="Ночной охотник",shield="Щитоносец",master="Беглый мастер",bird="Бронзовая цапля",escort="Ива",runner="Вестник"})[kind] or "Противник"
 a.npcLook=({patrol=3,archer=4,rival=5,master=2,shield=6,escort=6})[kind] or 1
 return a
end
function S:createRoom(id,kind)
 local room={id=id,kind=kind,blocks={},phase=0,rings=0,cut=false,flags={},
  jobs={},time=0,gate=true,participants={}}
 self.rooms[id]=room
 if kind=="arena" then return room end
 local dummy=self:actor(id,W.spots[1][2],"dummy",99999,"school")
 dummy.title="Учебный манекен" room.dummy=dummy
 local actor=self:spawn(id,V(5,0,-33),"patrol","bridge")
 actor.guardRoute={V(5,0,-33),V(-3,0,-33)}
 self:spawn(id,V(9,6,-49),"archer","bridge")
 self:spawn(id,V(0,2.5,-57),"shield","bridge")
 self:spawn(id,V(-17,-1,-64),"rival","river")
 for i,kind in ipairs({"master","rival","master","rival","rival","master"}) do
  local spot=W.spots[16+i]
  local boss=self:spawn(id,spot[2],kind,"sentinel")
  boss.elite=i boss.title=spot[1] boss.maxhp=({520,640,700,765,845,940})[i] boss.hp=boss.maxhp
  boss.sword=i==1 or i==3 or i==6
  boss.appearance=P.look(i>=3 and {[2]=({6,1,5,3})[i-2],[4]=i,[7]=({3,1,2,4})[i-2],[12]=({4,7,2,1})[i-2],[20]=({2,4,6,1})[i-2],[17]=i%3,[10]=2}
   or i==1 and {[2]=6,[3]=2,[4]=3,[5]=1,[10]=3,[11]=2,[20]=4,[17]=2}
   or {[2]=5,[3]=3,[4]=6,[5]=3,[10]=2,[20]=2,[17]=3})
 end
 table.insert(room.blocks,W.box(V(28,3,-75),V(6,6,2),"gate"))
 return room
end
function S:allocate(kind)
 self.nextRoom+=1
 return self:createRoom(self.nextRoom,kind)
end
function S:purge(room)
 if room==0 then return end
 for id,a in pairs(self.units) do if a.room==room and not a.player then self.units[id]=nil end end
 for i=#self.projectiles,1,-1 do if self.projectiles[i].room==room then table.remove(self.projectiles,i) end end
 for i=#self.zones,1,-1 do if self.zones[i].room==room then table.remove(self.zones,i) end end
 self.rooms[room]=nil
end
function S:refresh(a,refill)
 a.maxhp=P.maxHP(a.d) a.maxmp=P.maxMP(a.d)
 a.hp=refill and a.maxhp or math.min(a.maxhp,a.hp)
 a.mp=refill and a.maxmp or math.min(a.maxmp,a.mp)
 if refill then
  a.sp=100 a.grit=100 a.safe=1.2 a.form=-1 a.eye=0 a.echo=0 a.cool={} a.awake=a.d.training and 100 or 0
  a.dead=0 a.lock=0 a.daze=0 a.pose=0 a.charge=false a.fan=0 a.reflect=0 a.cloak=0 a.combat=0
  a.nodes={} a.trail=nil a.test=nil a.streak=0 a.hits=0 a.total=0 a.wet=0 a.mark=nil a.hurt=0
 end
 a.appearance=P.visual(a.d)
end
function S:add(uid,name,d)
 local a=self:actor(0,W.spawn,"hero",160)
 a.player=uid a.title=name a.d=d a.story=d a.playing=false a.online=true
 self.players[uid]=a self:refresh(a,true)
 return a
end
function S:enter(a,training,drill)
 if a.duel then self:leaveArena(a) end
 local old=a.room
 if old~=0 then a.room=0 self:purge(old) end
 a.d=training and P.new(true) or a.story
 if training then a.d.look=P.visual(a.story) end
 a.room=training and self:allocate("practice").id or 0
 a.sword=true a.job=0 a.progress=0 a.exam=0 a.timer=0 a.lap=0 a.dir=F a.aim=F a.yaw=F a.playing=true a.mission=false a.trial=nil
 self:refresh(a,true) self:place(a,W.spawn)
 local room=self:room(a)
 if a.d.shortcut then self:openGate(room) end
 if a.d.bell then self:wakeBird(room) end
 if training then a.d.options=table.clone(a.story.options) self:setupDrill(a,drill or 1) end
 self:send(a,"enter",training)
 self:changed(a)
end
function S:logout(a)
 if a.duel then self:leaveArena(a) end
 if a.room~=0 then self:purge(a.room) end
 if a.team then self:unteam(a) end
 a.d=a.story a.room=0 a.playing=false a.inputs={} a.move=Z a.job=0 a.exam=0 a.dir=F
 self:refresh(a,true) self:place(a,W.spawn)
 self:send(a,"home",true)
end
function S:remove(a)
 self:logout(a)
 self.units[a.id]=nil self.players[a.player]=nil
 self.requests[a.id]=nil
end
function S:valid(a,b)
 if b and b.group=="merchant" then return false end
 if a==b or not a or not b or a.room~=b.room or not a.playing or not b.playing or b.hp<=0 or b.kind=="escort" and a.player then return false end
 if b.player and a.player then return a.duel~=nil and a.duel==b.duel and not a.duel.result end
 if b.kind=="dummy" and not a.player then return false end
 return a.player~=nil or b.player~=nil or b.kind=="escort"
end
function S:target(a,r,cone,dir,checkLine)
 local best=nil
 for _,b in pairs(self.units) do
  if self:valid(a,b) then
   local delta=b.p-a.p
   local dist=delta.Magnitude
   if dist<=r and (cone==nil or W.dir(a.p,b.p):Dot(dir or a.yaw)>=cone)
    and (not checkLine or W.clear(a.p,b.p,self:blocks(a))) then best=b r=dist end
  end
 end
 return best
end
function S:control(a,move,aim)
 if not a.playing or a.busy then return end
 a.move=move a.aim=aim a.yaw=W.unit(W.flat(aim),a.yaw)
 a.lastControl=self.time
end
function S:press(a,action,down)
 if not a.playing or a.busy or a.hp<=0 then return end
 if a.duel and (a.duel.result or a.duel.start>0) then return end
 if not down then
  a.inputs[action]=nil
  if action=="jump" then self:releaseJump(a) end
  if action=="block" then a.block=false end
  if action=="charge" then a.charge=false end
  return
 end
 if action=="swap" then self:substitute(a) return end
 if a.stun>0 then return end
 if action=="run" or action=="charge" or action=="jump" or action=="block" then
  if a.inputs[action] then return end
  a.inputs[action]=true
  if action=="jump" then self:jump(a)
  elseif action=="block" and not a.atk then a.parry=a.eye>0 and .29 or .14 a.block=true end
  return
 end
 if action=="sword" then
  if a.atk or a.block or a.hold>0 or a.dash>0 or self.time<(a.drawReady or 0) then return end
  a.drawReady=self.time+.37 a.sword=not a.sword
  self:fx(a,"cut",a.p+U,a.p+U+a.dir,"94eaff",.81,.16)
  self:tell(a,a.sword and ("Меч в руке  •  ЛКМ +"..P.edge(a.d)) or "Рукопашный бой")
 elseif action=="dash" then self:dash(a)
 elseif action=="eye" then self:eyePower(a)
 elseif action=="form" then self:form(a,1)
 elseif action=="potion" then self:drink(a)
 elseif action=="use" then self:use(a)
 elseif action=="attack" or action=="heavy" or type(action)=="number" then
  if type(action)=="number" and action<=2 and a.inputs.charge then self:form(a,action) return end
  a.buffer=.12 a.queued=action
  self:tryAttack(a)
 end
end
function S:zeroInput(a)
 a.move=Z a.inputs={} a.charge=false a.block=false a.hold=0 a.queued=nil a.buffer=0
end
function S:step(dt)
 self.time+=dt
 -- The hall can be opened before spawning or between two visits.
 for _,user in pairs(self.players) do
  if user.rollDelay>0 then user.rollDelay=math.max(0,user.rollDelay-dt) end
 end
 for _,room in pairs(self.rooms) do
  room.time+=dt
  for i=#room.blocks,1,-1 do
   local b=room.blocks[i]
   if b.expires and self.time>b.expires then table.remove(room.blocks,i) end
  end
  if room.kind=="arena" then self:duelStep(room,dt) else self:worldStep(room,dt) end
 end
 for _,a in pairs(self.units) do
  if not a.playing or a.busy or a.duel and (a.duel.start>0 or a.duel.result) then continue end
  if a.hp<=0 then
   a.dead+=dt
   self:deathStep(a)
   continue
  end
  if a.daze>0 and a.daze<=dt and a.stun>0 then a.lock=.74 a.stun=0 end
  for i=#a.nodes,1,-1 do
   a.nodes[i].life-=dt
   if a.nodes[i].life<=0 then table.remove(a.nodes,i) end
  end
  for _,field in ipairs(self.timers) do if a[field]>0 then a[field]=math.max(0,a[field]-dt) end end
  if a.mark and a.mark.untilT<=self.time then a.mark=nil end
  for k,v in pairs(a.cool) do if v<=dt then a.cool[k]=nil else a.cool[k]=v-dt end end
  if a.kind=="dummy" then a.hp=a.maxhp end
  if a.player then
   if a.lastControl and self.time-a.lastControl>.58 then self:zeroInput(a) end
   self:heroMotion(a,dt)
   self:attackStep(a,dt)
   self:progressStep(a,dt)
  else
   self:ai(a,dt)
   if a.kind~="bird" and a.kind~="escort" then self:fall(a,dt) end
  end
 end
 self:objects(dt)
end
S.timers={"stun","safe","hurt","lock","daze","wait","cd","guard","parry","wet","chaseTime","evade","eye","echo","flash","med","fan","reflect","cloak","thread","buffer","comboTime","streak","trace","blink","pose","face","confirm","combat"}
-- Each system installs methods on the simulation without cyclic requires.
for _,name in ipairs({"Movement","Combat","Techniques","Adventure","Arena","Frontier"}) do require(script.Parent:WaitForChild(name))(S) end
return S
