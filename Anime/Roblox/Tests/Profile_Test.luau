local r=game.ReplicatedStorage.Shinobi
local B=require(r.Balance)
local P=require(r.Profile)
local function paid()
 local d=P.new(false)
 P.roll(d,1,1,-1,-1,function() return 0 end)
 return d
end
local function tape(list)
 local cursor=0
 return function() cursor+=1 return list[cursor] or 0 end
end
return function(t)
 local e=t.expect
 -- Both school categories normalise separately.
 t.test("Each pool totals one",function()
  local d=P.new(false)
  for _,slot in ipairs({1,3}) do
   local sum=0
   for _,w in ipairs(P.odds(d,slot)) do sum+=w if slot==3 then e.near(w,.20) end end
   e.near(sum,1)
  end
 end)
 -- Adding eye lineages must keep the original rarity curve intact.
 t.test("Five rarity buckets keep 55/28/12/4/1 percent",function()
  local odds=P.odds(paid(),1)
  local grouped={0,0,0,0,0}
  for i,w in ipairs(odds) do grouped[B.ranks[B.line_pool[i]]+1]+=w end
  for i,w in ipairs({.55,.28,.12,.04,.01}) do e.near(grouped[i],w) end
 end)
 -- The introductory attempts equip without charge or pity.
 t.test("The two introductory powers are free and usable immediately",function()
  local d=paid()
  P.roll(d,3,10,-1,-1,tape({.99}))
  e.equal(d.seals,20) e.equal(d.bar[1],90) e.equal(d.bar[4],0)
  e.deepEqual(d.pity,{0,0,0}) e.equal(d.element,0)
 end)
 -- The same ID may not be worn in two slots.
 t.test("A second tutorial roll excludes the first school",function()
  local d=paid() d.bell=true
  P.roll(d,2,1,-1,-1,tape({0}))
  e.truthy(d.slots[2]~=0) e.equal(d.seals,20)
  e.falsy(P.equip(d,2,0))
 end)
 -- Protection is per-slot, including presets.
 t.test("Locked slot blocks roll, equip, swap and restoring another build",function()
  local d=paid() d.bell=true
  P.grant(d,1) P.grant(d,2)
  P.equip(d,2,1) P.preset(d,1,true) P.equip(d,1,2) d.locked[1]=true
  e.falsy(P.equip(d,1,0)) e.falsy(P.swap(d,1)) e.falsy(P.preset(d,1,false))
  e.equal(#P.roll(d,1,10,-1,-1,tape({.99})),0)
  e.equal(d.seals,20) e.equal(d.slots[2],1)
 end)
 -- A dry counter increments on a lower result and resets on the relevant grade.
 for j,limit in ipairs({20,80,200}) do
  t.test("Pity on pull "..limit,function()
   local d=paid() d.seals=220
   for i=1,limit-1 do
    local out=P.roll(d,1,1,-1,-1,tape({0}))
    e.truthy(B.ranks[out[1]]<j+1)
   end
   local out=P.roll(d,1,1,-1,-1,tape({0}))
   e.equal(B.ranks[out[1]],j+1) e.equal(d.pity[j],0)
  end)
 end
 -- Only the highest overlapping guarantee is applied.
 t.test("Overlapping guarantees give mythic and clear all counters",function()
  local d=paid() d.pity={19,79,199}
  local result=P.roll(d,1,1,-1,-1,tape({.92}))
  e.equal(B.ranks[result[1]],4) e.deepEqual(d.pity,{0,0,0})
 end)
 -- Stopping consumes only spent rolls and leaves the equipped slot untouched.
 t.test("Stops on third and keeps the selected item in the collection",function()
  local d=paid()
  local out=P.roll(d,1,10,2,-1,tape({0,.6,.91,.98}))
  e.equal(#out,3) e.equal(d.seals,17) e.equal(d.slots[1],0) e.truthy(P.has(d.owned,out[3]))
 end)
 -- No currency means no history or pity mutation.
 t.test("Zero balance cannot roll",function()
  local d=paid() d.seals=0 local copy=P.copy(d)
  e.equal(#P.roll(d,1,10,-1,-1,tape({0})),0) e.deepEqual(d,copy)
 end)
 -- Element guarantee is category-local.
 t.test("Tenth element fills the only gap",function()
  local d=paid() d.slots[3]=5 d.pity={5,4,3} d.element=9
  for i=5,8 do P.grant(d,i) end
  e.equal(P.roll(d,3,1,-1,-1,tape({0}))[1],9) e.deepEqual(d.pity,{5,4,3})
 end)
 -- One freely chosen eye per normal save.
 t.test("Eye gift can be claimed once and becomes a real bloodline",function()
  local d=paid() e.truthy(P.gift(d,13)) e.falsy(P.gift(d,10))
  e.equal(P.rank(d),0) e.truthy(P.equip(d,1,13)) e.equal(P.eye(d),13) e.equal(d.bar[4],130)
 end)
 -- A spent coin balance and mastery survive changes of school.
 t.test("Learning and assigning preserves mastery and charges exactly once",function()
  local d=paid() d.coins=25 d.master[1]=3
  e.truthy(P.learn(d,1)) e.falsy(P.learn(d,1)) e.equal(d.coins,0)
  e.falsy(P.bind(d,1,1)) e.truthy(P.bind(d,1,5))
  e.truthy(P.preset(d,1,true)) P.gift(d,10) P.equip(d,1,10)
  e.truthy(P.preset(d,1,false)) e.equal(d.bar[5],1) e.equal(d.master[1],3)
 end)
 -- The training inventory contains all 37 moves in a separate data tree.
 t.test("The dojo profile is isolated",function()
  local a=P.new(false) local b=P.new(true)
  e.equal(#b.unlocked,37) e.equal(#a.unlocked,0) e.equal(a.seals,20)
 end)
end
