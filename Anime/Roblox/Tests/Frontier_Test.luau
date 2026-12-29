local P=require(game.ReplicatedStorage.Shinobi.Profile)
local S=require(game.ServerScriptService.Simulation)
local C=require(game.ServerScriptService.Commands)
local function start()
 local s=S.new({random=function() return .71 end})
 local a=s:add(1,"A",P.new(false))
 a.d.created=true
 s:enter(a,false)
 local room=s.rooms[0]
 s:frontier(room)
 return s,a,room
end
return function(t)
 local e=t.expect
 t.test("Daily limits, rollover and training isolation",function()
  local s,a=start()
  for i=1,7 do s:daily(a,"hunts") s:daily(a,"orders") end
  e.equal(a.d.coins,120) e.equal(a.d.seals,26)
  a.d.day-=1 s:daily(a,"hunts")
  e.equal(a.d.hunts,1) e.equal(a.d.orders,0)
  a.d.training=true s:daily(a,"hunts") e.equal(a.d.hunts,1)
 end)
 t.test("Clan selection and merchant distance",function()
  local s,a,r=start()
  e.truthy(C.change(s,a,a.d,"clan",2))
  e.falsy(C.change(s,a,a.d,"clan",3))
  a.d.coins=15 a.p=r.trader.p
  s:use(a)
  e.truthy(C.change(s,a,a.d,"bargain"))
  e.equal(a.d.flasks,3) e.equal(a.d.coins,0)
  a.p=Vector3.zero a.d.coins=15
  e.falsy(C.change(s,a,a.d,"bargain"))
  e.falsy(s:valid(a,r.trader))
 end)
 t.test("Party raid grants one score per clan and no duplicate payout",function()
  local s,a,r=start()
  local b=s:add(2,"B",P.new(false))
  s:enter(b,false) s:joinTeam(b,a)
  a.d.clan=2 b.d.clan=2
  s.time=91 s:frontier(r)
  local raid=r.raid
  e.equal(raid.left,5)
  a.p=raid.point b.p=raid.point
  for _,unit in ipairs(raid.units) do
   unit.damage[a.id]=5 s:raidKill(r,unit) s:raidKill(r,unit)
  end
  e.equal(a.d.coins,90) e.equal(b.d.coins,90) e.equal(r.score[2],1)
  s:frontier(r) e.falsy(r.raid)
 end)
 t.test("Expired raids despawn without rewards",function()
  local s,a,r=start()
  s.time=91 s:frontier(r)
  local units=r.raid.units
  s.time=242 s:frontier(r)
  for _,b in ipairs(units) do e.falsy(s.units[b.id]) end
  e.equal(a.d.coins,0)
 end)
end
