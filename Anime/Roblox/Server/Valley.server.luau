-- Roblox entry point. Gameplay runs as a fixed-step custom simulation in metres.
-- Only intent is accepted from clients. Remote snapshots are read-only views.
local players=game:GetService("Players")
local run=game:GetService("RunService")
local R=game:GetService("ReplicatedStorage"):WaitForChild("Shinobi")
local P=require(R:WaitForChild("Profile"))
local W=require(R.World)
local Simulation=require(script.Parent.Simulation)
local Ledger=require(script.Parent.Ledger)
local C=require(script.Parent.Commands)
local cmd,sync,state,fx=R.Command,R.Sync,R.State,R.Effects
players.CharacterAutoLoads=false
local ledger=Ledger.new()
local clients={}
local sim
local function message(a,kind,data)
 local client=clients[a.player]
 if client and client.ready and client.player.Parent then
  sync:FireClient(client.player,kind,data,a.d,a.id,ledger.localKey and "disk" or ledger.localOnly)
 end
end
local function event(room,e)
 for id,client in pairs(clients) do
  local a=sim.players[id]
  if a and a.room==room and a.playing and client.ready and (e[2]-a.p).Magnitude<76 then fx:FireClient(client.player,e) end
 end
end
sim=Simulation.new({send=message,fx=event})
local function welcome(c)
 local a=sim.players[c.player.UserId]
 if a and c.ready then message(a,"hello",true)
 elseif c.failed then sync:FireClient(c.player,"failed",ledger.localKey and "Не удалось прочитать профиль. Перезапусти через Story.cmd." or "Профиль занят или хранилище недоступно. Зайди ещё раз через минуту.") end
end
local function add(p)
 local id=p.UserId
 if clients[id] then return end
 local c={player=p,ready=false,budget=70,last=sim.time}
 clients[id]=c
 local d=ledger:load(id)
 if not p.Parent or clients[id]~=c then if d then ledger:commit(id,d,true) end return end
 if not d then c.failed=true welcome(c) return end
 local a=sim:add(id,p.DisplayName,d)
 a.lastSaved=sim.time
 welcome(c)
end
local function remove(p)
 local id=p.UserId
 local c=clients[id]
 if not c or c.closing then return end
 c.closing=true
 local a=sim.players[id]
 if a then
  a.online=false
  while a.busy or ledger.pending[id] do task.wait(.05) end
  sim:remove(a)
  local ok=false
  for _=1,3 do
   if ledger:commit(id,a.story,true) then ok=true break end
   task.wait(.48)
  end
  if not ok then warn("[Valley] Profile save unavailable on leave") end
 end
 clients[id]=nil
end
players.PlayerAdded:Connect(add)
players.PlayerRemoving:Connect(remove)
for _,p in ipairs(players:GetPlayers()) do task.spawn(add,p) end
game:BindToClose(function()
 for _,p in ipairs(players:GetPlayers()) do task.spawn(remove,p) end
 local limit=os.clock()+19
 while next(clients) and os.clock()<limit do task.wait(.05) end
end)
local buttons={run=true,charge=true,jump=true,block=true,dash=true,attack=true,heavy=true,use=true,eye=true,form=true,swap=true,potion=true,sword=true}
local function sane(v)
 return typeof(v)=="Vector3" and v.Magnitude<1.01
end
cmd.OnServerEvent:Connect(function(player,op,i,j,h,g)
 local id=player.UserId
 local c=clients[id]
 if not c or c.closing or type(op)~="string" or #op>18 then return end
 local now=sim.time
 c.budget=math.min(70,c.budget+(now-c.last)*48) c.last=now
 local price=(op=="input" or op=="key") and 1 or 5
 if c.budget<price then return end
 c.budget-=price
 if op=="ready" then c.ready=true welcome(c) return end
 local a=sim.players[id]
 if not a or not c.ready or a.busy then return end
 if op=="input" then
  if sane(i) and sane(j) and j.Magnitude>.98 then sim:control(a,W.flat(i),j.Unit) end
 elseif op=="key" then
  if (buttons[i] or (type(i)=="number" and i%1==0 and i>=1 and i<=11)) and type(j)=="boolean" then
   if sane(h) and h.Magnitude>.98 and sane(g) then sim:control(a,W.flat(g),h.Unit) end
   sim:press(a,i,j)
  end
 elseif op=="idle" then sim:zeroInput(a)
 elseif not ledger.pending[id] then
  C.handle(sim,a,ledger,op,i,j,h,g)
 else
  message(a,"retry",op)
 end
end)
local function row(b)
 local speed=b.move.Magnitude>0 and (b.inputs.run and 2 or 1) or 0
 local dur=b.atk and b.atk.t/b.atk.duration or -1
 local style=b.appearance or b.npcLook
 local kind=b.eye>0 and b.d and P.eye(b.d) or -1
 local flags=(b.charge and 1 or 0)+(b.block and 2 or 0)+(b.ground and 0 or 4)+(b.dash>0 and 8 or 0)
  +(b.wall and 16 or 0)+(b.launch and 32 or 0)+(b.swim and 64 or 0)+(b.mark and 128 or 0)
  +(b.cloak>0 and 256 or 0)+(b.med>0 and 512 or 0)+(b.flash>0 and 1024 or 0)
 return {b.id,b.kind,b.p,b.dir,math.floor(b.hp+.5),b.maxhp,b.title,speed,flags,b.last,dur,b.wind,b.stun,b.hurt,
  style,b.form,kind,b.hold,b.pose,b.player or 0,b.grit,b.safe,b.aimPoint or b.p,b.echo,b.v,b.sword==true,b.elite or 0,b.d and b.d.gear[2] or 0}
end
local function packets()
 local rows={}
 for _,b in pairs(sim.units) do if b.playing and (b.hp>0 or b.player or b.dead<.83) then rows[b.id]=row(b) end end
 for id,c in pairs(clients) do
  local a=sim.players[id]
  if not a or not c.ready or c.closing then continue end
  if a.dirty then
   message(a,"profile",true) a.dirty=false
   if ledger.localKey and a.d==a.story and a.story.created then a.saveSoon=true end
  end
  if not a.playing then continue end
  local list,others={},{}
  for key,data in pairs(rows) do
   local b=sim.units[key]
   if b.room~=a.room then continue end
   if b.player and b~=a then table.insert(others,{b.id,b.title,a.team~=nil and a.team[b.id]==true}) end
   if (b.p-a.p).Magnitude<=68 or b.player or b.kind=="bird" then table.insert(list,data) end
  end
  local room=sim:room(a)
  local line,point=sim:objective(a)
  local d=a.duel
  local walls={}
  for _,block in ipairs(room.blocks) do table.insert(walls,{block.p,block.size,block.kind}) end
  local shots={}
  for _,shot in ipairs(sim.projectiles) do if shot.room==room.id then table.insert(shots,{shot.p,shot.v,shot.k}) end end
  state:FireClient(c.player,{
   t=sim.time,id=a.id,actors=list,players=others,training=a.d.training,room=a.room,
   hp=a.hp,maxhp=a.maxhp,mp=a.mp,maxmp=a.maxmp,sp=a.sp,guard=a.grit,
   awake=a.awake,form=a.form,eye=a.eye,cool=a.cool,combo=a.combo,hits=a.hits,total=a.total,streak=a.streak,escape=room.dummy and room.dummy.stun or 0,
   raid=room.raid and {room.raid.name,room.raid.point,math.ceil(room.raid.finish-sim.time),room.raid.left},
   merchant=room.trader and (room.trader.p-a.p).Magnitude<2.6,
   scores=room.score,day=math.floor(os.time()/86400),
   notice=line,goal=point,job=a.job,exam=a.exam,lap=a.lap,pad=a.pad,nextPad=a.nextPad,
   spot=W.nearest(a.p),test=a.test,combat=a.combat,swim=a.swim,duel=d and {d.first==a and d.second.id or d.first.id,d.start,d.left,d.result or -1} or nil,
   rings=room.rings,phase=room.phase,bossTime=room.respawn and (room.respawn-sim.time) or 0,cut=room.cut,
   walls=walls,shots=shots,chase=a.chaseTime,ready=a.rollDelay,dead=a.dead
  })
 end
end
local acc=0
local interval=0
local lastFlush=0
run.Heartbeat:Connect(function(dt)
 acc+=math.min(.21,dt)
 while acc>=1/60 do sim:step(1/60) acc-=1/60 end
 interval+=dt
 if interval>=1/20 then interval%=.05 packets() end
 if sim.time-lastFlush>(ledger.localKey and 1 or 4) then
  lastFlush=sim.time
  for id,a in pairs(sim.players) do
   if a.online and not a.busy and not ledger.pending[id] and (ledger.localKey and a.saveSoon or not ledger.localKey and sim.time-a.lastSaved>=45) then
    a.saveSoon=false
    a.lastSaved=sim.time
    task.spawn(function()
     if not ledger:commit(id,a.story,false) then a.saveSoon=true a.lastSaved=sim.time-33 sim:tell(a,"Сохранение задерживается") end
    end)
   end
  end
 end
end)
print("[Valley] Server ready. Local profile",ledger.localOnly)
