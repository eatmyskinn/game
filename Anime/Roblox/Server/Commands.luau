-- Every loadout, shop and roll request is resolved on the server.
local R=game:GetService("ReplicatedStorage").Shinobi
local B=require(R.Balance)
local P=require(R.Profile)
local W=require(R.World)
local C={}
local function int(x,lo,hi) return type(x)=="number" and x%1==0 and x>=lo and x<=hi end
local function safe(a) return not a.duel and (not a.playing or a.d.training or W.safe(a.p) and a.combat<=0) end
function C.change(s,a,d,op,i,j,h,g)
 if op=="clan" and int(i,1,3) and a.room==0 and a.playing and not d.training then
  if d.clan~=0 then return false,"Ты уже выбрал клан" end
  d.clan=i
  return true,"Клан выбран"
 end
 if op=="bargain" and a.playing and a.room==0 then
  local m=s:room(a).trader
  if not m or (m.p-a.p).Magnitude>4 then return false,"Странник уже ушёл" end
  if d.coins<15 then return false,"Нужно 15 монет" end
  d.coins-=15 d.flasks+=1
  return true,"Настой +1"
 end
 if op=="settings" and int(i,1,5) and type(j)=="number" and j==j then
  d.options[i]=math.clamp(j,i==1 and .18 or 0,i==1 and 2 or 1)
  return true
 end
 if op=="skip" then d.lesson=6 return true end
 if op=="claim" and int(i,10,13) then
  if not P.gift(d,i) then return false,"Бесплатный выбор уже использован или линия открыта" end
  local target=(d.bell and d.slots[2]<0 and not d.locked[2] and d.slots[1]>=0) and 2 or 1
  local equipped=P.equip(d,target,i)
  return true,P.title(i)..(equipped and "  •  В слоте "..(target==1 and "I" or "II") or "  •  В коллекции")
 end
 if op=="lock" and int(i,1,4) and P.allowed(d,i) and d.slots[i]>=0 then
  d.locked[i]=not d.locked[i] return true
 end
 if op=="equip" and int(i,1,4) and int(j,0,13) then
  if d.locked[i] then return false,"Сначала открой замок" end
  if not P.allowed(d,i) then return false,i==2 and "Сначала верни колокол" or "Пройди экзамен" end
  if not P.equip(d,i,j) then return false,"Эта сила уже занята или ещё не открыта" end
  return true,B.names[j].."  •  Экипировано"
 end
 if op=="roll" and int(i,1,4) and int(j,1,10) and int(h,-1,4) and int(g,-1,13) then
  if not P.allowed(d,i) then return false,"Слот ещё не открыт" end
  if d.locked[i] then return false,"Сначала открой замок" end
  if a.rollDelay>0 then return false,"Предыдущая крутка ещё идёт" end
  local rolls=P.roll(d,i,j,h,g,function() return s:rng() end)
  if #rolls==0 then return false,"За контракты выдают новые печати" end
  return true,nil,{i,rolls}
 end
 if op=="learn" and int(i,0,132) then return P.learn(d,i),"Проверь мастерство и монеты" end
 if op=="buy" and int(i,0,13) then return P.buy(d,i),"Недостаточно осколков" end
 if op=="bind" and int(i,0,132) and int(j,1,6) then return P.bind(d,i,j),"Выбери открытую технику подходящей школы" end
 if op=="swap" and int(i,1,4) then return P.swap(d,i),"Оба слота должны быть открыты" end
 if op=="preset" and int(i,1,3) and type(j)=="boolean" then
  if not P.preset(d,i,j) then return false,"Набор пуст или защищён замком" end
  return true,j and "Набор сохранён" or "Набор применён"
 end
 if op=="stat" and int(i,1,5) and type(j)=="boolean" then return P.stat(d,i,j),"Нужны свободные очки и базовые навыки" end
 if op=="potion" and int(i,1,5) then
  local price=25*i
  if d.coins<price then return false,"Не хватает монет" end
  d.coins-=price d.flasks+=i return true,"Снадобья  +"..i
 end
 if op=="forge" then
  if d.skin or d.materials<6 then return false,d.skin and "Оперение уже получено" or "Нужно 6 единиц бронзы" end
  d.materials-=6 d.skin=true d.gear[1]=3 return true,"Оперение цапли выковано"
 end
 if op=="charm" and int(i,1,4) then return P.charmAction(d,i) end
 if op=="gear" and int(i,1,2) and int(j,0,3) and P.available(d,i,j) then d.gear[i]=j return true end
 if op=="look" and type(i)=="table" then d.look=P.look(i) d.created=true return true end
 return false,"Действие пока недоступно"
end
function C.handle(s,a,ledger,op,i,j,h,g)
 if a.busy or not a.online or a.hp<=0 and not a.duel then return end
 if op=="reconnect" then s:send(a,"home",true) return end
 if op=="enter" and not a.playing and a.d.created then
  s:enter(a,false) return
 end
 if op=="training" and int(i,1,5) and not a.duel and (not a.playing or safe(a)) then s:enter(a,true,i) return end
 if op=="home" then s:logout(a) return end
 if op=="duel" and not a.duel and int(i,1,6) then
  if a.playing then s:startDuel(a,nil,i)
  elseif int(j,1,6) then s:startDuel(a,nil,i,j) end
  return
 end
 if op=="leave" and a.duel then s:leaveArena(a) return end
 if op=="again" then s:again(a) return end
 if op=="invite" and int(i,1,1000000000) then s:invite(a,i,j) return end
 if op=="answer" and int(i,1,1000000000) then s:answer(a,i,j==true) return end
 if op=="unparty" then s:unteam(a) return end
 if a.duel then return end
 if op=="contract" and a.playing and int(i,1,#W.jobs) then
  local ok,msg=s:startContract(a,i)
  if ok then s:send(a,"page","play") else s:tell(a,msg) end
  return
 end
 if op=="cancel" and a.playing then s:cancel(a) return end
 if op=="trial" and int(i,0,132) and B.moves[i] and a.playing and safe(a) then
  a.test=i a.cool[tostring(i)]=nil a.mp=a.maxmp s:place(a,W.spots[1][2]+Vector3.zAxis*3.13)
  a.dir=-Vector3.zAxis s:send(a,"page","play") s:tell(a,"Полигон  •  R — "..P.skill(i).."  •  Проба без мастерства")
  return
 end
 if op=="return" and a.playing and not a.duel and a.combat<=0 and a.exam==0 then
  s:place(a,W.spawn) s:send(a,"page","play") return
 end
 if op~="settings" and op~="skip" and not safe(a) then s:tell(a,"Меняй сборку в деревне вне боя") s:send(a,"retry",op) return end
 local nextData=P.copy(a.d)
 local ok,reason,results=C.change(s,a,nextData,op,i,j,h,g)
 if not ok then s:tell(a,reason or "Сейчас недоступно") s:send(a,"retry",op) return end
 -- Commit paid rolls and other economy changes before showing their outcome.
 a.busy=true
 if not nextData.training and not ledger:commit(a.player,nextData,false) then
  a.busy=false s:tell(a,"Запись не удалась. Баланс и сборка не изменены") s:send(a,"retry",op) return
 end
 if not nextData.training then a.story=nextData end
 a.d=nextData a.busy=false a.lastSaved=s.time
 s:refresh(a,false) s:changed(a)
 if results then a.rollDelay=1.05 s:send(a,"roll",results)
 elseif op=="look" then s:send(a,"created",true)
 elseif op=="learn" or op=="buy" or op=="bind" or op=="stat" then reason=nil
 elseif reason then s:tell(a,reason) end
 s:send(a,"refresh",op)
end
return C
