-- Collection, four protected channels, batch results and individual bindings.
local R=game:GetService("ReplicatedStorage").Shinobi
local P=require(R.Profile)
local B=require(R.Balance)
local Q=require(script.Parent.Brush)
local Ink=require(R.Ink)
local brown="4d2a27"
local rust="962d22"
local dark="242033"
local tiers={"aead96","53aaff","c16ee4","ffa644","ff405e","56dac6"}
local edge={"735a47","246399","713887","914720","a52633","2b6c66"}
local function series(self,n)
 if self.pending and os.clock()-self.pending<5 then return end
 if self.spin then self.spin=nil self:refresh() return end
 self.pending=os.clock()
 self:send("roll",self.slot,n,self.stop,self.exact)
end
local function slotName(i)
 return (i<=2 and "Бладлайн " or "Стихия ")..(i%2==1 and "I" or "II")
end
local function inkButton(parent,x,y,w,h,txt,fn,yes,fs)
 return Q.button(parent,x,y,w,h,txt,fn,yes and "fire" or "dark",fs or 21)
end
return function(UI)
function UI:page_hall(p)
 local d=self.d local slot=self.slot local blood=slot<3 local free=P.free(d,slot)
 local function setSlot(i)
  if self.spin then return end
  self.slot=i self.rolls=nil self.stop=-1 self.exact=-1 self:refresh()
 end
 local current=d.slots[slot]
 local showId=self.rolls and self.selected or current
 Q.title(p,505,51,588,"ЗАЛ НАСЛЕДИЯ",45)
 Q.tag(p,624,141,358,"Печати  "..d.seals.."     /     Осколки  "..d.dust)
 self:exit(p)
 local left=Q.scroll(p,24,112,504,749)
 local right=Q.scroll(p,1072,112,504,749)
 local l=Q.frame(left,44,55,416,651)
 local r=Q.frame(right,44,55,416,651)
 self:stage(479,152,650,537,P.visual(d),showId>=10 and showId or P.eye(d),10.85,2.77,-.21)
 self:spinStage(540,148,520)
 for i,str in ipairs({"БЛАДЛАЙНЫ","СТИХИИ"}) do
  inkButton(l,(i-1)*212,0,202,48,str,function() setSlot(i==1 and 1 or 3) end,blood==(i==1),20)
 end
 for j=1,2 do
  local index=(blood and 0 or 2)+j
  local id=d.slots[index] local y=71+(j-1)*121
  local selected=index==slot
  local slotBox=Q.hit(l,0,y,416,108,function() setSlot(index) end)
  slotBox.BackgroundColor3=Q.C(selected and "e39850" or "815431")
  slotBox.BackgroundTransparency=selected and .51 or .86
  Q.round(slotBox,4) Q.edge(slotBox,selected and "c1551e" or "916745",selected and 2.5 or 1)
  if id>=0 then Q.icon(slotBox,12,17,73,P.crest(id),edge[B.ranks[id]+1],nil,true)
  else
   Q.disk(slotBox,13,16,75,"572e29","c48747",2)
   Q.text(slotBox,12,15,77,77,j==1 and "I" or "II",34,Q.gold,"center",true)
  end
  Q.text(slotBox,99,5,220,31,slotName(index),17,"89502d")
  Q.fit(Q.text(slotBox,98,33,217,40,id>=0 and B.names[id] or P.allowed(d,index) and "Свободно" or "Закрыто",24,brown,nil,false,Q.bold))
  local sub=id>=0 and (B.rarity[B.ranks[id]].." · М"..d.master[id+1]) or (P.allowed(d,index) and "Выбери силу" or (index==2 and "Верни колокол Иве" or "Сдай экзамен"))
  Q.fit(Q.text(slotBox,98,73,262,24,sub,17,id>=0 and edge[B.ranks[id]+1] or rust))
  if id>=0 then
   Q.button(slotBox,321,25,84,48,d.locked[index] and "Снять" or "Замок",function() self:send("lock",index) end,d.locked[index] and "red" or "dark",16)
  end
 end
 Q.rule(l,1,326,411)
 Q.text(l,0,339,411,36,"ПОСЛЕДНИЕ ОТКРЫТИЯ",22,brown,nil,false,Q.bold)
 if #d.history==0 then Q.wrap(l,2,392,389,121,"Первое открытие стихии и бладлайна бесплатно. Можно вернуться в долину в любой момент.",21,brown) end
 for i=1,math.min(4,#d.history) do
  local row=d.history[i] local id=row[2] local y=388+(i-1)*43
  Q.icon(l,0,y,35,P.crest(id),edge[B.ranks[id]+1],nil,true)
  Q.fit(Q.text(l,49,y,236,35,B.names[id],19,edge[B.ranks[id]+1]))
  Q.fit(Q.text(l,281,y,130,35,slotName(row[1]),16,brown,"right"))
 end
 Q.button(l,0,574,415,56,d.gift and "КОЛЛЕКЦИЯ И НАБОРЫ" or "ШАРИНГАН В ПОДАРОК",function() self:show(d.gift and "build" or "eyes") end,"dark",20)
 Q.text(r,3,1,408,41,blood and "ШАНС БЛАДЛАЙНА" or "ШАНС СТИХИИ",26,brown,"center",false,Q.bold)
 Q.rule(r,8,50,400)
 local odds=P.odds(d,slot)
 local pool=P.pool(slot)
 for i,id in ipairs(pool) do
  local y=63+(i-1)*(blood and 43 or 64)
  local color=edge[B.ranks[id]+1]
  local pick=Q.hit(r,0,y,414,40,function()
   self.exact=self.exact==id and -1 or id self.stop=-1 self:refresh()
  end)
  if self.exact==id then pick.BackgroundColor3=Q.C("ec944c") pick.BackgroundTransparency=.45 Q.edge(pick,"aa552d") end
  Q.icon(pick,4,0,37,P.crest(id),color,nil,true)
  Q.fit(Q.text(pick,52,2,260,36,(id>=10 and "Ш. " or "")..B.names[id],20,color))
  Q.text(pick,301,0,110,38,string.format("%.2f%%",odds[i]*100),19,brown,"right",false,Q.bold)
 end
 local nextText=blood and ("Э   %d       Л   %d       М   %d"):format(20-d.pity[1],80-d.pity[2],200-d.pity[3]) or "Новая стихия через  "..(10-d.element)
 Q.rule(r,6,456,398)
 Q.text(r,4,467,403,28,"ДО ГАРАНТА",16,rust,"center")
 Q.text(r,4,494,403,36,nextText,22,brown,"center",false,Q.bold)
 local stopText=self.exact>=0 and B.names[self.exact] or self.stop>=0 and B.rarity[self.stop].."+" or "Без остановки"
 Q.button(r,3,541,407,45,"Стоп  •  "..stopText,function()
  self.exact=-1
  if blood then self.stop=({[-1]=1,[1]=2,[2]=3,[3]=4,[4]=-1})[self.stop] or -1 end
  self:refresh()
 end,"paper",18)
 Q.fit(Q.text(r,1,593,414,45,"Нажми на силу, чтобы остановиться на ней",16,brown,"center"))
 if self.spin then
  local n=Q.panel(p,558,613,484,204,"101529","f6ac54")
  self.lastSpin=-1
  self.rollingView=Q.sprite(n,189,12,106,106,P.crest(pool[1]))
  self.rollingLabel=Q.text(n,12,121,460,35,"",25,Q.gold,"center")
  Q.button(n,118,161,248,33,"Пропустить",function() self.spin=nil self:refresh() end,"dark",17)
 elseif self.rolls then
  local n=Q.panel(p,536,593,528,249,"151425","ffb34e")
  local id=self.selected
  if #self.rolls>1 then
   for i,x in ipairs(self.rolls) do
    Q.icon(n,15+(i-1)*50,8,44,P.crest(x),id==x and Q.cream or tiers[B.ranks[x]+1],function() self.selected=x self:refresh() end,true)
   end
  end
  local y=#self.rolls>1 and 62 or 22
  Q.icon(n,24,y,71,P.crest(id),tiers[B.ranks[id]+1],nil,true)
  Q.fit(Q.text(n,113,y,391,40,P.title(id),27,tiers[B.ranks[id]+1],nil,false,Q.bold))
  Q.fit(Q.text(n,114,y+40,385,29,B.rarity[B.ranks[id]].."   /   "..P.skill(id*10),18,Q.cream))
  local equipped=d.slots[slot]==id
  Q.button(n,17,145,493,48,equipped and "ПРОДОЛЖИТЬ" or "ПОСТАВИТЬ В СЛОТ",function()
   if not equipped then self:send("equip",slot,id)
   elseif not d.created then self.draft=table.clone(d.look) self:show("create")
   elseif self.open then self:show("play") else self:send("enter") end
  end,"gold",22)
  Q.button(n,17,201,245,36,equipped and "Остаться в зале" or "Оставить прежнюю",function() self.rolls=nil self:refresh() end,"dark",16)
  Q.button(n,272,201,238,36,"Ещё раз",function() series(self,1) end,"fire",18)
 else
  local n=Q.panel(p,540,650,520,194,"151629","db9950",.04)
  local available=P.allowed(d,slot) and not d.locked[slot]
  local title=not P.allowed(d,slot) and (slot==2 and "Сначала верни колокол" or "Сначала сдай экзамен") or d.locked[slot] and "Слот защищён" or free and "Бесплатное открытие" or "Одна крутка — одна печать"
  Q.fit(Q.text(n,20,11,480,42,title,23,Q.gold,"center",false,Q.bold))
  if available then
   Q.button(n,15,62,free and 490 or 284,58,free and "ОТКРЫТЬ" or "КРУТИТЬ  ×1",function() series(self,1) end,"gold",25)
   if not free then Q.button(n,310,62,195,58,"Серия ×10",function() series(self,10) end,"fire",20) end
  else Q.button(n,18,63,483,55,d.locked[slot] and "Снять замок" or "Другая ячейка",function() if d.locked[slot] then self:send("lock",slot) else setSlot(slot-1) end end,"dark",23) end
  Q.button(n,16,131,488,47,self.open and "Вернуться к игре" or "Войти в долину",function()
   if self.open then self:show("play") else self:send("enter") end
  end,"dark",20)
 end
end
local pages={lines={0,1,2,3,4},elements={5,6,7,8,9},eyes=B.eyes}
function UI:page_eyes(p)
 self.chapter="eyes"
 if self.school<10 then self.school=10 self.tech=0 end
 self:page_build(p)
end
function UI:page_build(p)
 local d=self.d
 local id=self.school local k=id*10+self.tech local m=B.moves[k]
 local owned=P.has(d.owned,id)
 local known=P.has(d.unlocked,k)
 local blood=P.line(id)
 local equipped=P.has(d.slots,id)
 local eye=id>=10
 self:caption(p,"СВИТОК ТЕХНИК","Ур. "..P.level(d).."     /     "..d.coins.." монет     /     "..d.dust.." осколков     /     "..d.seals.." печатей")
 local side=Q.panel(p,43,170,345,662,"101323","905033",.025)
 for i,typ in ipairs({"lines","elements","eyes"}) do
  inkButton(side,12,16+(i-1)*51,320,43,({"БЛАДЛАЙНЫ","СТИХИИ","ШАРИНГАНЫ"})[i],function()
   self.chapter=typ self.school=pages[typ][1] self.tech=0
   if self.mode=="eyes" then self.mode="build" end
   self:refresh()
  end,typ==self.chapter,21)
 end
 for i,choice in ipairs(pages[self.chapter]) do
  local y=187+(i-1)*75
  local slot=table.find(d.slots,choice)
  local color=B.colors[choice]
  local pick=Q.hit(side,13,y,319,66,function() self.school=choice self.tech=0 self:refresh() end)
  pick.BackgroundTransparency=.04 pick.BackgroundColor3=Q.C(id==choice and "813425" or "1e2339")
  Q.round(pick,4) Q.edge(pick,id==choice and Q.gold or "343a55",1.58)
  Q.icon(pick,9,7,52,P.crest(choice),color,nil,true)
  Q.fit(Q.text(pick,76,3,232,34,B.names[choice],22,id==choice and Q.cream or color))
  local short=slot and (slot%2==1 and "I" or "II").."    /    " or ""
  Q.text(pick,77,34,230,25,short..(P.has(d.owned,choice) and "Мастерство "..d.master[choice+1] or "Не открыто"),16,Q.muted)
 end
 Q.button(side,14,587,317,53,"Зал наследия",function() self.slot=blood and 1 or 3 self.rolls=nil self:show("hall") end,"gold",20)
 local book=Q.scroll(p,402,146,737,718)
 local q=Q.frame(book,63,59,612,606)
 Q.icon(q,0,9,87,P.crest(id),edge[B.ranks[id]+1],nil,true)
 Q.fit(Q.text(q,104,4,498,53,P.title(id),32,brown,nil,false,Q.bold))
 Q.text(q,107,55,487,33,B.rarity[B.ranks[id]].."    •    Мастерство  "..d.master[id+1],19,edge[B.ranks[id]+1])
 Q.wrap(q,1,114,608,61,B.traits[id],19,brown)
 for i,name in ipairs(B.skills[id]) do
  local j=i-1 local move=id*10+j local y=179+j*87
  local selected=k==move
  local choice=Q.hit(q,0,y,610,78,function() self.tech=j self:refresh() end)
  choice.BackgroundColor3=Q.C(selected and "94331d" or "a27143") choice.BackgroundTransparency=selected and .12 or .84
  Q.round(choice,4) Q.edge(choice,selected and rust or "ad805a",1)
  Q.icon(choice,8,7,64,P.icon(move),selected and Q.gold or edge[B.ranks[id]+1])
  Q.fit(Q.text(choice,84,6,310,34,name,23,selected and Q.cream or brown,nil,false,Q.bold))
  local stat=B.moves[move]
  Q.text(choice,85,42,480,26,("Чакра %d    /    Откат %.1f с    /    Урон %d"):format(stat[4],stat[5],stat[6]),17,selected and "ffe8bd" or brown)
  local at=table.find(d.bar,move)
  Q.fit(Q.text(choice,405,8,190,31,at and "Кнопка  "..P.keys[at] or P.has(d.unlocked,move) and "Изучено" or "М"..B.need[j].."  •  "..B.cost[j].." мон.",18,selected and Q.gold or rust,"right"))
 end
 Q.wrap(q,1,451,611,80,B.detail[k] or P.skill(k),20,brown)
 local label,fn
 if eye and not d.gift and not owned then label="Взять Шаринган бесплатно" fn=function() self:send("claim",id) end
 elseif not owned and B.prices[id]>0 then label="Открыть  •  "..B.prices[id].." оск." fn=function() self:send("buy",id) end
 elseif not owned then label="Перейти к круткам" fn=function() self.slot=blood and 1 or 3 self:show("hall") end
 elseif not known then label="Изучить  •  "..B.cost[self.tech].." мон." fn=function() self:send("learn",k) end
 elseif not equipped then label="Поставить в слот I" fn=function() self:send("equip",blood and 1 or 3,id) end
 else label="На панель  •  выбери кнопку" end
 if fn then Q.button(q,0,552,380,54,label,fn,"fire",20)
 else Q.fit(Q.text(q,1,554,378,46,label,21,rust,"center",false,Q.bold)) end
 if self.open then Q.button(q,393,552,216,54,"Проба во дворе",function() self:send("trial",k) end,"dark",18)
 else Q.button(q,393,552,216,54,"Тренировка",function() self:send("training",1) end,"dark",18) end
 local right=Q.panel(p,1156,165,401,676,"101528","8d593f",.055)
 Q.text(right,17,14,366,40,"СЛОТЫ И ПРИЁМЫ",24,Q.cream,"center",true,Q.bold)
 for j=1,2 do
  local slot=blood and j or j+2
  local target=d.slots[slot]
  local txt=(j==1 and "I" or "II").."   "..(d.locked[slot] and "Замок" or not P.allowed(d,slot) and "Закрыто" or target<0 and "Свободно" or B.names[target])
  Q.button(right,17,68+(j-1)*57,364,48,txt,function()
   if target==id then
    if j==2 then self:send("swap",slot) else self:notify("Эта школа уже основная") end
   else self:send("equip",slot,id) end
  end,id==target and "fire" or "dark",19)
 end
 Q.fit(Q.text(right,19,183,362,31,"Выбери линию, затем ячейку I или II",17,Q.muted,"center"))
 Q.rule(right,20,229,360)
 for j=1,6 do
  local x=37+((j-1)%3)*118 local y=255+math.floor((j-1)/3)*107
  local old=d.bar[j]
  local active=blood==(j>3)
  local btn=Q.icon(right,x,y,83,P.icon(old),active and Q.orange or "454968",function()
   if not known then self:notify("Сначала изучи этот приём")
   elseif not equipped then self:notify("Поставь школу в слот I или II")
   elseif not active then self:notify("Стихии — 1, 2, 3. Бладлайны — R, T, Y.")
   else self:send("bind",k,j) end
  end)
  if old==-99 then Q.frame(btn,0,0,83,83,"121629",.12) Q.text(btn,0,0,83,70,"+",31,"baa993","center") end
  Q.tag(btn,20,62,44,P.keys[j],active and Q.gold or Q.muted)
 end
 Q.rule(right,18,475,363)
 Q.text(right,19,485,363,33,"НАБОРЫ ЭКИПИРОВКИ",20,Q.gold,"center")
 for i=1,3 do
  local x=18+(i-1)*123
  Q.button(right,x,532,115,43,"Запись "..i,function() self:send("preset",i,true) end,"dark",16)
  Q.button(right,x,585,115,43,"Набор "..i,function() self:send("preset",i,false) end,d.sets[i] and "teal" or "dim",16)
 end
 if eye then
  Q.fit(Q.text(right,9,634,381,36,d.gift and "J  •  Взгляд экипированной линии" or "Бесплатный выбор один на героя",16,"ffd7ac","center"))
 end
end
end
