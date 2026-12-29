local r=game.ReplicatedStorage.Shinobi
local B=require(r.Balance)
local P=require(r.Profile)
local W=require(r.World)
local S=require(game.ServerScriptService.Simulation)
local V,F,U=Vector3.new,-Vector3.zAxis,Vector3.yAxis
local function run(s,frames)
 for _=1,frames do s:step(1/60) end
end
local function make()
 local s=S.new({random=function() return .71 end})
 local a=s:add(1,"A",P.new(false))
 a.d.created=true a.d.lesson=6 P.grant(a.d,0) P.equip(a.d,1,0) P.grant(a.d,5) P.equip(a.d,3,5)
 s:enter(a,false) a.safe=0
 return s,a
end
local function fixture(k,range)
 local s,a=make()
 s:place(a,V(0,0,24))
 local b=s:spawn(0,a.p+F*(range or 4),"master","target")
 b.cd=999 b.stun=8 b.hp=500 b.maxhp=500
 local id=math.floor(k/10)
 P.grant(a.d,id) P.equip(a.d,1,id)
 a.d.master[id+1]=12 a.d.coins=250
 if k%10>0 then P.learn(a.d,k) end
 P.bind(a.d,k,4)
 return s,a,b
end
return function(t)
 local e=t.expect
 -- Cast all twelve through the actual button/attack pipeline.
 for _,k in ipairs({100,101,102,110,111,112,120,121,122,130,131,132}) do
  t.test(P.skill(k).." has its own effect",function()
   local s,a,b=fixture(k)
   local oldA,oldB=a.p,b.p
   if k==111 then
    b.p+=F*2
    local second=s:spawn(0,b.p+V(1.7,0,0),"patrol","target")
    second.stun=3
   end
   if k==112 then b.dir=-F end
   s:press(a,4,true)
   e.equal(a.mp,100-B.moves[k][4])
   run(s,math.ceil(B.moves[k][1]*60)+2)
   if k==100 then e.equal(b.hp,479)
   elseif k==101 then e.truthy(b.stun>1 and b.stun<=1.46)
   elseif k==102 then local before=b.hp run(s,146) e.truthy(b.hp<before-19)
   elseif k==110 then e.near((a.p-oldA).Magnitude,6,.05) e.truthy(a.safe>.64) e.equal(b.hp,500)
   elseif k==111 then e.equal(b.hp,500) run(s,28) e.truthy(b.hp<500)
   elseif k==112 then e.truthy(a.p.Z<b.p.Z) e.truthy(b.hp<500)
   elseif k==120 then e.near((a.p-oldA).Magnitude,9,.05) e.truthy(b.hp<500)
   elseif k==121 then e.near((a.p-oldB).Magnitude,0,.03) e.near((b.p-oldA).Magnitude,0,.16)
   elseif k==122 then e.equal(b.hp,500) run(s,36) e.equal(b.hp,452)
   elseif k==130 then e.truthy(b.v.Magnitude>11 and a.fan>0)
   elseif k==131 then e.equal(b.hp,500) run(s,30) e.equal(b.hp,474)
   elseif k==132 then run(s,51) e.equal(b.hp,500) run(s,24) e.equal(b.hp,438) end
   e.truthy(a.cool[tostring(k)]~=nil)
  end)
 end
 -- Real input window for aerial follow-up and finish.
 t.test("Water launch, chase and air seal detonate on landing",function()
  local s,a,b=fixture(100)
  s:place(a,V(-22,-1,-50)) s:place(b,V(-22,-1,-52.25)) b.stun=1 b.cd=8
  P.grant(a.d,2) P.equip(a.d,1,2) a.d.master[3]=3 P.learn(a.d,21) P.bind(a.d,21,5)
  s:press(a,"attack",true) run(s,13)
  s:press(a,"attack",true) run(s,12)
  e.equal(a.combo,2)
  s:press(a,"jump",true) s:press(a,"attack",true) run(s,8)
  e.truthy(a.chaseTime>0) s:press(a,"dash",true)
  s:press(a,5,true) run(s,14)
  e.truthy(b.mark) local hp=b.hp
  s:press(a,"heavy",true) run(s,28)
  e.truthy(b.hp<hp-32) e.falsy(b.mark)
 end)
 -- The green guard window is directional, brief, and consumes the parry.
 t.test("Parry stops a frontal strike but not one from behind",function()
  local s,a,b=fixture(100,2)
  s:press(a,"block",true)
  e.falsy(s:hit(b,a,35,201,-F)) e.equal(a.hp,160) e.equal(a.parries,1)
  b.p=a.p-F*2
  e.truthy(s:hit(b,a,15,201,F)) e.equal(a.hp,145)
 end)
 -- No self-teleport across a solid wall.
 t.test("A wall intercepts a fast arrow, dash and target acquisition",function()
  local s,a,b=fixture(121,6)
  s:raise(a,a.p+F*3,V(5,3.8,.72),7)
  s:shot(b,-F,201,30,91)
  run(s,10)
  e.equal(a.hp,160) e.equal(#s.projectiles,0)
  s:press(a,4,true) e.falsy(a.atk)
  s:press(a,"dash",true) run(s,12)
  e.truthy(a.p.Z>b.p.Z+3)
 end)
 -- A substitution interrupts stun and prevents repeating before cooldown.
 t.test("Substitution breaks control loss for 30 chakra",function()
  local s,a=make() a.stun=1.5 a.move=Vector3.xAxis
  s:press(a,"swap",true) e.equal(a.mp,100) e.equal(a.stun,1.5)
  a.d.xp=100
  s:press(a,"swap",true) s:press(a,"swap",true)
  e.near(a.p.X,6,.05) e.equal(a.mp,70) e.equal(a.stun,0) e.truthy(a.safe>0)
 end)
 -- All five arcs remain above the floor, without extra energy or teleports.
 t.test("School to lake timed run in the target range",function()
  local s,a=make() s:place(a,W.route[1])
  for i=2,#W.route do
   a.yaw=W.dir(a.p,W.route[i])
   s:press(a,"jump",true) run(s,30) s:press(a,"jump",false)
   local elapsed=0
   while a.launch and elapsed<425 do run(s,1) elapsed+=1 end
   e.near((a.p-W.route[i]).Magnitude,0,.1)
  end
  e.truthy(a.d.record>=25 and a.d.record<=40)
 end)
 -- Arena has separate actors. A reward cannot be applied twice.
 t.test("Arena returns exact position and grants first win once",function()
  local s,a=make() local p=a.p
  s:startDuel(a,nil,1)
  a.duel.start=0 a.duel.second.hp=0 run(s,4)
  e.equal(a.d.xp,60) e.equal(a.d.seals,21)
  s:leaveArena(a)
  e.equal(a.room,0) e.equal(a.p,p)
  s:startDuel(a,nil,1)
  a.duel.start=0 a.duel.second.hp=0 run(s,2)
  e.equal(a.d.xp,80) e.equal(a.d.seals,21)
 end)
 -- No surprise PvP in the village. Consent is necessary.
 t.test("Village players cannot damage each other until a duel is accepted",function()
  local s,a=make() local b=s:add(2,"B",P.new(false)) s:enter(b,false)
  e.falsy(s:valid(a,b)) s:invite(a,b.id,"duel")
  e.falsy(a.duel) s:answer(b,a.id,true)
  e.truthy(a.duel and s:valid(a,b)) s:leaveArena(b)
  e.falsy(a.duel) e.equal(a.room,0)
 end)
 -- A player without a special bloodline can still finish the two bells.
 t.test("Bird becomes invulnerable, two reflected feathers expose its core, first reward once",function()
  local s,a=make() local room=s:room(a) s:wakeBird(room)
  local bird=room.bird
  s:place(a,V(0,-1,-146))
  s:hit(a,bird,490,0,F) e.equal(room.phase,2)
  local hp=bird.hp s:hit(a,bird,300,0,F) e.equal(hp,bird.hp)
  for _=1,2 do
   s:press(a,"block",true) s:hit(bird,a,25,202,-F)
   s:press(a,"block",false) run(s,48)
  end
  e.equal(room.phase,3)
  s:hit(a,bird,800,0,F) e.truthy(a.d.boss) e.equal(a.d.seals,25)
  s:hit(a,bird,1000,0,F) e.equal(a.d.seals,25)
 end)
 -- Downed characters respawn with their progression.
 t.test("Defeat returns to school with the same collection",function()
  local s,a=make() a.p=V(0,0,-12) a.hp=0
  run(s,154) e.equal(a.p,W.spawn) e.equal(a.hp,160) e.equal(a.d.slots[1],0)
 end)
end
