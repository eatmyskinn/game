-- Save data stays JSON-safe. School IDs begin at 0, array positions at 1.
local B = require(script.Parent.Balance)
local P = {}
local function has(a,v) return table.find(a,v)~=nil end
P.has=has
function P.copy(value)
 if type(value)~="table" then return value end
 local t={}
 for k,v in pairs(value) do t[k]=P.copy(v) end
 return t
end
P.keys={"1","2","3","R","T","Y","V","B","4","5","6","J","7"}
P.lookSizes={6,7,3,8,4,3,10,3,3,4,4,12,12,10,4,4,4,4,3,12,4,4,2,4}
P.lookNames={"Тон кожи","Причёска","Повязка","Фасон верха","Пояс и шарф","Отделка","Цвет глаз","Выражение","Нос","Рост","Телосложение","Цвет верха","Цвет брюк","Цвет обуви","Оружие","Талисман","Как носить","Борода","Фасон обуви","Цвет волос","Фасон брюк","Разрез глаз","Вид экипировки","Украшения лица"}
function P.look(source)
 local look={}
 for i,count in ipairs(P.lookSizes) do
  local n=type(source)=="table" and source[i] or 0
  look[i]=if type(n)=="number" and n%1==0 and n>=0 and n<count then n else 0
 end
 return look
end
function P.new(training)
 local d={version=1,created=false,bell=false,exam=false,boss=false,gift=false,shortcut=false,skin=false,
  clan=0,glory=0,day=-1,hunts=0,orders=0,
  xp=0,points=0,coins=0,seals=20,dust=0,flasks=2,materials=0,wins=0,victories={},lesson=1,
  slots={-1,-1,-1,-1},locked={false,false,false,false},bar=table.create(11,-99),
  owned={},unlocked={},master=table.create(14,0),stats={0,0,0,0,0},talents={},gear={0,0},charms={},charm=0,sets={false,false,false},
  history={},pity={0,0,0},element=0,look=P.look({0,6,0,6,0,0,0,0,0,0,0,2,4,1,0,0,0,0,0,1,0,1,0,1}),scrolls={},record=0,
  options={1,.55,1,.6,.9},training=training==true}
 if training then
  d.created=true d.bell=true d.exam=true d.boss=true d.skin=true d.gift=true
  d.lesson=7 d.seals=500 d.coins=5000 d.wins=3 d.flasks=30 d.points=20
  for i=0,13 do
   P.grant(d,i) d.master[i+1]=99
   for j=2,#B.skills[i] do table.insert(d.unlocked,i*10+j-1) end
  end
  d.slots={12,2,7,9}
  d.bar={70,71,90,120,121,122,-8,-9,210,211,212}
 end
 return d
end
function P.line(id) return has(B.line_pool,id) end
function P.eye(d)
 for i=1,2 do if has(B.eyes,d.slots[i]) then return d.slots[i] end end
 return -1
end
function P.rank(d)
 if P.eye(d)<0 then return 0 end
 if d.wins>=3 or d.xp>=300 then return 3 end
 return (d.wins>=1 or d.xp>=100) and 2 or 1
end
function P.level(d) return 1+math.floor(d.xp/100) end
P.charms={
 {"Уголь рассвета","+3 урона мечом","Победи Пепельного ронина",0},
 {"Жемчуг глубин","+32 к запасу чакры","Победи Хранительницу прилива",0},
 {"Оберег кедра","+26 к здоровью","",140},
 {"Печать грозы","+12% к урону техник","",220},
}
P.weaponArts={
 [0]={name="Второе дыхание",text="Широкий удар. При попадании вернёт 18 выносливости.",color="95deff",move={.17,.13,.24,12,4,27,4}},
 [1]={name="Шаг ивы",text="Рывок на 6 м. Рассекает врагов на пути.",color="ffc568",move={.14,.11,.25,17,6,32,6}},
 [2]={name="Грозовая цепь",text="Разряд перескакивает с цели на двух соседних врагов.",color="c09aff",move={.23,.12,.29,20,7,34,5}},
 [3]={name="Глаз прилива",text="Стягивает врагов к острию. Через полсекунды бьёт волна.",color="58e6df",move={.31,.16,.34,24,9,16,6}},
}
function P.edge(d)
 return ({4,6,5,8})[d.gear[2]+1]+(d.charm==1 and 3 or 0)
end
function P.charmAction(d,i)
 local item=P.charms[i]
 if not item then return false,"Нет предмета" end
 if not has(d.charms,i) then
  if item[4]==0 then return false,item[3] end
  if d.coins<item[4] then return false,"Не хватает монет" end
  d.coins-=item[4] table.insert(d.charms,i)
 end
 d.charm=d.charm==i and 0 or i
 return true,d.charm==0 and "Амулет снят" or item[1].."  •  "..item[2]
end
function P.maxHP(d) return 160+(d.charm==3 and 26 or 0)+d.stats[3]*18+((d.gear[1]==1 or d.gear[1]==3) and 18 or 0)+(has(d.talents,3) and 36 or 0) end
function P.maxMP(d) return 100+(d.charm==2 and 32 or 0)+d.stats[4]*12+({0,0,24,12})[d.gear[1]+1] end
function P.bonus(d,stat)
 local w=d.gear[2]
 local special=stat==2 and (w==1 and .1 or w==3 and .16 or 0) or (stat==5 and w==2 and .08 or 0)
 return 1+(stat==5 and d.charm==4 and .12 or 0)+d.stats[stat]*.045+special+(has(d.talents,stat) and ({.09,.12,0,0,.09})[stat] or 0)
end
P.artLevels={2,4,6}
function P.syncArts(d)
 d.bar[7]=(d.training or d.bell or P.level(d)>=2) and -8 or -99
 d.bar[8]=(d.training or P.level(d)>=2) and -9 or -99
 for i,level in ipairs(P.artLevels) do
  d.bar[8+i]=(d.training or P.level(d)>=level) and 209+i or -99
 end
end
function P.reward(d,xp,coins,seals)
 local before=P.level(d)
 d.xp+=xp d.coins+=coins d.seals+=seals
 d.points+=P.level(d)-before
 P.syncArts(d)
 return string.format("+%d опыта  •  +%d монет  •  +%d печатей",xp,coins,seals)
end
function P.arenaReward(d,rival)
 d.wins+=1
 if has(d.victories,rival) then return P.reward(d,20,12,0) end
 table.insert(d.victories,rival)
 return P.reward(d,60,40,1)
end
function P.title(id)
 if id<0 then return "Свободно" end
 return (id>=10 and "Шаринган • " or "")..B.names[id]
end
function P.skill(k)
 if k==-8 then return "Оружие" elseif k==-9 then return "Кунай" end
 if k>=210 and k<=212 then return B.art_names[k-210] end
 if k<0 or not B.moves[k] then return "—" end
 return B.skills[math.floor(k/10)][k%10+1]
end
function P.icon(k)
 if k==-8 then return 5 elseif k==-9 then return 9 elseif k<0 then return 19 end
 if k>=210 then return 16+k-210 end
 local id=math.floor(k/10)
 if id>=10 then return 54+(id-10)*3+k%10 end
 return 25+(id<5 and id*3 or 15+(id-5)*2)+k%10
end
function P.crest(id) return id>=10 and 50+id-10 or P.icon(id*10) end
function P.pool(i) return i<=2 and B.line_pool or B.element_pool end
function P.allowed(d,i)
 return i==1 or i==3 or (i==2 and d.bell) or (i==4 and d.exam)
end
function P.free(d,i)
 if d.slots[i]~=-1 then return false end
 if i==2 then
  local n=0 for _,id in ipairs(d.owned) do if P.line(id) then n+=1 end end
  return n==1 and d.slots[1]>=0
 end
 return i==1 or i==3
end
function P.odds(d,i,forceFree)
 local weights,total,minRank={},0,0
 local free=forceFree or P.free(d,i)
 if not free and i<=2 then
  for j,limit in ipairs(B.limits) do
   if d.pity[j]>=limit-1 then minRank=j+1 end
  end
 end
 local missing=false
 if i>2 and not free and d.element==9 then
  for _,id in ipairs(B.element_pool) do if not has(d.owned,id) then missing=true break end end
 end
 for j,id in ipairs(P.pool(i)) do
  local rank=B.ranks[id]
  local w=20
  if i<=2 then
   local count=0
   for _,line in ipairs(B.line_pool) do if B.ranks[line]==rank then count+=1 end end
   w=B.weights[rank]/count
  end
  if rank<minRank or (missing and has(d.owned,id)) or (i==2 and free and id==d.slots[1]) then w=0 end
  weights[j]=w total+=w
 end
 for j,w in ipairs(weights) do weights[j]=w/total end
 return weights
end
function P.grant(d,id)
 if has(d.owned,id) then
  d.dust+=B.shards[B.ranks[id]]
 else
  table.insert(d.owned,id)
  table.insert(d.unlocked,id*10)
 end
end
local adjacent={2,1,4,3}
function P.equip(d,i,id)
 if not P.allowed(d,i) or d.locked[i] or not has(d.owned,id) or not has(P.pool(i),id) or d.slots[adjacent[i]]==id then return false end
 d.slots[i]=id
 for j=1,6 do
  if d.bar[j]>=0 and not has(d.slots,math.floor(d.bar[j]/10)) then d.bar[j]=-99 end
 end
 if not has(d.bar,id*10) then
  local start=if i<=2 then 4 else 1
  local open=start+1
  for j=start,start+2 do if d.bar[j]==-99 then open=j break end end
  d.bar[open]=id*10
 end
 return true
end
-- Single-source odds are shared by the preview and the authoritative server.
function P.roll(d,i,n,stop,exact,rng)
 local results={}
 if not P.allowed(d,i) or d.locked[i] or n<1 then return results end
 local free=P.free(d,i)
 for _=1,math.min(10,n) do
  if not free and d.seals<1 then break end
  local weights=P.odds(d,i)
  local r=math.clamp(rng(),0,.999999999)
  local pick=1
  for j,w in ipairs(weights) do
   if w>0 then pick=j end
   if r<w then break end
   r-=w
  end
  local id=P.pool(i)[pick]
  if not free then
   d.seals-=1
   if i>2 then d.element=(d.element+1)%10
   else
    for j=1,3 do d.pity[j]=if B.ranks[id]>=j+1 then 0 else d.pity[j]+1 end
   end
  end
  P.grant(d,id)
  table.insert(results,id)
  table.insert(d.history,1,{i,id,free})
  if #d.history>48 then table.remove(d.history) end
  if free then P.equip(d,i,id) break end
  if id==exact or (i<=2 and stop>=0 and B.ranks[id]>=stop) then break end
 end
 return results
end
function P.buy(d,id)
 local cost=B.prices[id]
 if not cost or cost<=0 or has(d.owned,id) or d.dust<cost then return false end
 d.dust-=cost P.grant(d,id) return true
end
function P.gift(d,id)
 if d.gift or not has(B.eyes,id) or has(d.owned,id) then return false end
 d.gift=true P.grant(d,id)
 return true
end
function P.learn(d,k)
 local id,t=math.floor(k/10),k%10
 if not B.moves[k] or not has(d.owned,id) or has(d.unlocked,k) then return false end
 if d.master[id+1]<B.need[t] or d.coins<B.cost[t] then return false end
 d.coins-=B.cost[t] table.insert(d.unlocked,k)
 return true
end
function P.bind(d,k,j)
 local id=math.floor(k/10)
 if j<1 or j>6 or not has(d.unlocked,k) or not has(d.slots,id) or (j>3)~=P.line(id) then return false end
 local old=table.find(d.bar,k)
 if old then d.bar[old]=d.bar[j] end
 d.bar[j]=k return true
end
function P.swap(d,i)
 local j=adjacent[i]
 if not j or d.slots[i]<0 or d.slots[j]<0 or d.locked[i] or d.locked[j] then return false end
 d.slots[i],d.slots[j]=d.slots[j],d.slots[i]
 return true
end
function P.preset(d,index,write)
 if index<1 or index>3 then return false end
 if write then d.sets[index]=P.copy({d.slots,d.bar,d.gear}) return true end
 local p=d.sets[index]
 if not p then return false end
 for i=1,4 do
  if d.locked[i] and d.slots[i]~=p[1][i] then return false end
  if p[1][i]>=0 and (not has(d.owned,p[1][i]) or not P.allowed(d,i)) then return false end
  if d.slots[i]>=0 and p[1][i]<0 then return false end
 end
 d.slots=P.copy(p[1]) d.bar=P.copy(p[2]) P.syncArts(d) d.gear=P.copy(p[3]) return true
end
function P.stat(d,j,special)
 if j<1 or j>5 or d.points<1 then return false end
 if special then
  if d.stats[j]<2 or has(d.talents,j) then return false end
  table.insert(d.talents,j)
 else d.stats[j]+=1 end
 d.points-=1 return true
end
function P.available(d,row,i)
 return (row==1 or row==2) and (i==0 or (i==1 and d.bell) or (i==2 and d.exam) or (i==3 and ((row==1 and d.skin) or (row==2 and d.boss))))
end
function P.visual(d)
 local l=table.clone(d.look)
 local outfit=d.gear[1]
 if outfit~=0 and l[23]~=1 then
  l[4]=({1,2,2})[outfit] l[5]=({0,3,2})[outfit] l[6]=({0,1,2})[outfit] l[12]=({2,4,3})[outfit]
 end
 if d.gear[2]~=0 and l[23]~=1 then l[15]=d.gear[2] end
 return l
end
return P
