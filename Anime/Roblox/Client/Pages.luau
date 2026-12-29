local R=game:GetService("ReplicatedStorage").Shinobi
local P=require(R.Profile)
local W=require(R.World)
local B=require(R.Balance)
local Q=require(script.Parent.Brush)
local names={"Бой","Оружие","Защита","Чакра","Техники"}
local Dress=require(R.Appearance)
local labels={
 {"Персик","Бронза","Каштан","Мёд","Корица","Эбен"},{"Сокол","Пучок","Клён","Вихрь","Солнце","Полночь","Коршун"},
 {"Синяя","Алая","Золото"},{"Ронин","Курьер","Страж","Разведчик","Пламя","Журавль","Худи","Кимоно"},
 {"Алый","Морской","Золотой","Сирень"},{"Крем","Нефрит","Медь"},{"Бирюза","Янтарь","Зелень","Аметист","Рубин","Небо","Орех","Серебро","Сакура","Обсидиан"},
 {"Спокойствие","Улыбка","Решимость"},{"Прямой","Мягкий","Острый"},{"Средний","Низкий","Высокий","Очень высокий"},
 {"Среднее","Тонкое","Крепкое","Мощное"},{"Базовая","Кармин","Хвоя","Снег","Ирис","Уголь","Василёк","Янтарь","Роза","Олива","Терракота","Лёд"},{"Базовые","Вишня","Сталь","Снег","Ночь","Уголь","Индиго","Какао","Вино","Сосна","Слива","Пепел"},
 {"Базовая","Кожа","Охра","Светлая","Волна","Уголь","Вино","Индиго","Хвоя","Слива"},{"Катана","Сабля","Парные","Копьё"},{"Нет","Свиток","Серьги","Бусы"},
 {"На лбу","Наклон","На руке","Без повязки"},{"Нет","Короткая","Полная","Усы"},{"Сапоги","Сандалии","Поножи"},
 {"Авто","Уголь","Снег","Вишня","Медь","Золото","Лазурь","Лаванда","Сакура","Каштан","Мята","Сапфир"},
 {"Классика","Узкие","Шаровары","Карго"},{"По причёске","Острый","Узкий","Открытый"},
 {"Из инвентаря","Мой дизайн"},{"По умолчанию","Без украшений","Серьги","Полосы"}
}
return function(UI)
function UI:page_home(p)
 local d=self.d
 local look=P.visual(d)
 Q.shade(p,-225,0,1050,900,"0c101f",.36,1)
 Q.streak(p,125,70,409,46,"862536",-3)
 Q.text(p,137,64,379,51,"ЛИКИ ДОЛИНЫ",23,"ffdf89","center",true,Q.bold).Rotation=-3
 Q.streak(p,33,136,702,127,"171a2a",-4)
 Q.streak(p,54,231,638,48,"ba2b18",-3)
 local logo=Q.text(p,70,95,609,178,"СИНОБИ",123,"ffb43e","center",true,Q.bold)
 logo.Rotation=-4
 local sub=Q.text(p,82,224,583,58,"ДОЛИНА ТЫСЯЧИ ПЕЧАТЕЙ",29,Q.cream,"center",true,Q.bold)
 sub.Rotation=-3
 Q.frame(p,96,308,46,3,Q.gold)
 Q.text(p,154,290,487,40,d.created and ("УРОВЕНЬ  "..P.level(d).."    /    "..d.xp.." ОПЫТА") or "ГЛАВА I     /     КОЛОКОЛ ДОЛИНЫ",19,Q.gold,nil,true)
 local function start()
  if not d.created then self.draft=table.clone(look) self:show("create")
  else self:send("enter") end
 end
 Q.button(p,95,351,477,79,d.created and "ВОЙТИ В ДОЛИНУ" or "СОЗДАТЬ ГЕРОЯ",start,"gold",32)
 Q.button(p,95,448,477,65,"БЫСТРЫЙ БОЙ",function() self:show("arena") end,"fire",26)
 Q.button(p,95,529,477,65,"ЗАЛ НАСЛЕДИЯ",function() self.slot=1 self:show("hall") end,"dark",25)
 Q.button(p,95,610,231,59,"ТРЕНИРОВКА",function() self:show("training") end,"dark",20)
 Q.button(p,340,610,232,59,"НАСТРОЙКИ",function() self:show("settings") end,"dark",20)
 if d.created then Q.button(p,95,684,477,48,"ИЗМЕНИТЬ ОБЛИК",function() self.draft=table.clone(d.look) self:show("create") end,"dark",19) end
 Q.text(p,95,786,850,33,self.localOnly=="disk" and "СЮЖЕТ   /   Для загрузки запускай через Story.cmd" or self.localOnly and "ЛОКАЛЬНАЯ ИГРА   /   Прогресс хранится до остановки Play" or "СЕРВЕР ДОЛИНЫ   /   Автосохранение",18,"cad4e2",nil,true)
 self:stage(749,25,748,770,look,-1,10.99,2.77,-.27)
 Q.streak(p,836,753,552,74,"121426",-2)
 Q.streak(p,880,816,446,10,"cb3b1a",-2)
 Q.text(p,865,760,496,57,"МОЙ СИНОБИ",32,Q.cream,"center",true,Q.bold)
 self:spinStage(849,168,524)
end
local groups={{1,22,7,8,9,18,24},{2,20,17,3},{4,12,5,6},{21,13,19,14},{10,11,15,16,23}}
local tabs={"ЛИЦО","ВОЛОСЫ","ВЕРХ","НИЗ","ДЕТАЛИ"}
local colors={[1]="skin",[3]="band",[5]="accent",[6]="trim",[7]="iris",[12]="cloth",[13]="trouser",[14]="shoe",[20]="hair"}
local notes={
 "Цвет глаз виден без активной глазной техники.",
 "«Авто» подбирает цвет под причёску. Любой другой оттенок сохраняется при смене укладки.",
 "Фасон меняет крой, рукава и воротник.",
 "Брюки и обувь можно сочетать с любым верхом.",
 "«Мой дизайн» сохраняет вид одежды и оружия при смене экипировки."
}
function UI:page_create(p)
 local d=self.d
 local l=self.draft or P.look(d.look)
 self.draft=l
 local function apply(nextLook)
  self.undoLook=table.clone(l)
  self.draft=nextLook
  self:refresh()
 end
 local function change(index,value)
  if l[index]==value then return end
  local t=table.clone(l)
  t[index]=value
  if index==4 or index==5 or index==6 or index==12 or index==15 then t[23]=1 end
  apply(t)
 end
 Q.shade(p,-225,0,1050,900,"0b0c1a",.09,1)
 Q.streak(p,54,34,467,68,"932432",-2)
 Q.text(p,75,27,437,73,d.created and "МОЙ ОБЛИК" or "МОЙ СИНОБИ",42,Q.cream,nil,true,Q.bold).Rotation=-2
 Q.text(p,556,43,222,48,string.format("0%d    /    05",self.edit),21,Q.gold,"right",true)
 if d.created then self:exit(p,"ОТМЕНА   ×") end
 local n=Q.panel(p,53,128,718,644,"101426","aa7946",.035)
 for i,str in ipairs(tabs) do
  Q.button(n,16+(i-1)*139,16,130,54,str,function()
   self.edit=i self.portrait=i<=2 self.turn=0 self:refresh()
  end,i==self.edit and "gold" or "dark",19)
 end
 local rows=groups[self.edit]
 local dy=#rows>5 and 68 or #rows==5 and 91 or 111
 for j,index in ipairs(rows) do
  if index==2 then
   for k=0,P.lookSizes[2]-1 do
    local active=k==l[2]
    local card=Q.hit(n,19+k*98,87,90,119,function() change(2,k) end)
    card.Name="Причёска · "..labels[2][k+1]
    card.BackgroundColor3=Q.C(active and "7d3b20" or "1e283e")
    card.BackgroundTransparency=0
    Q.sprite(card,2,2,86,86,"hair"..k)
    Q.fit(Q.text(card,2,89,86,28,labels[2][k+1],16,active and Q.gold or Q.cream,"center"))
    Q.edge(card,active and Q.gold or "475570",active and 3 or 1)
   end
   continue
  end
  local y=90+dy*(j-1)+(self.edit==2 and 21 or 0)
  local h=dy-7
  local value=l[index]
  local total=P.lookSizes[index]
  local palette=colors[index]
  local row=Q.frame(n,17,y,684,h,j%2==1 and "1d243a" or "161b30",.1)
  Q.frame(row,0,6,3,h-12,palette and "d8a056" or "4b546b")
  Q.fit(Q.text(row,16,0,198,palette and h*.55 or h,P.lookNames[index],21,"f1e7d5"))
  if palette then
   Q.fit(Q.text(row,16,h*.49,198,h*.43,labels[index][value+1],17,Q.gold))
   local step=math.min(47,442/total)
   local size=math.min(34,step-7)
   for k=0,total-1 do
    local t=table.clone(l) t[index]=k
    local hex=Dress.palette(t,-1)[palette]
    local active=k==value
    local box=Q.hit(row,225+k*step,(h-48)/2,step,48,function() change(index,k) end)
    box.Name=P.lookNames[index].." · "..labels[index][k+1]
    Q.disk(box,(step-size)/2,24-size/2,size,hex,active and Q.gold or "68748d",active and 3 or 1)
    if active then Q.diamond(box,step/2,24,5,"ffffff") end
   end
  else
   Q.frame(row,279,h/2-23,328,46,"080c1a",.16)
   Q.fit(Q.text(row,288,h/2-23,307,46,labels[index][value+1],23,Q.gold,"center",false,Q.bold))
   for _,dir in ipairs({-1,1}) do
    Q.button(row,dir<0 and 222 or 611,h/2-24,55,48,dir<0 and "‹" or "›",function()
     change(index,(value+dir)%total)
    end,"dark",32)
   end
   if h>78 then Q.text(row,292,h/2+23,300,24,(value+1).."  /  "..total,15,Q.muted,"center") end
  end
 end
 Q.rule(n,20,570,678)
 Q.wrap(n,25,578,670,56,notes[self.edit],18,"c5cce0")
 Q.button(p,54,790,284,60,"СЛУЧАЙНЫЙ ОБЛИК",function()
  local t=table.clone(l)
  for i,count in ipairs(P.lookSizes) do t[i]=math.random(0,count-1) end
  t[23]=1 apply(t)
 end,"fire",20)
 Q.button(p,349,790,213,60,self.undoLook and "ВЕРНУТЬ" or "НАЗАД НА ШАГ",function()
  if self.undoLook then apply(self.undoLook) else self:notify("Пока нечего отменять") end
 end,"dark",18)
 Q.button(p,573,790,198,60,"СБРОСИТЬ",function() apply(P.look(d.look)) end,"dark",19)
 local preview=table.clone(d) preview.look=l
 self:stage(799,69,746,690,P.visual(preview),-1,12.2,2.7,-.12)
 local drag=Q.hit(p,867,105,601,560)
 drag.Name="Вращение героя"
 drag.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then self.drag=input.Position.X end
 end)
 for _,sign in ipairs({-1,1}) do
  Q.button(p,sign<0 and 822 or 1452,427,66,54,sign<0 and "‹" or "›",function() self.turn+=sign*.52 end,"dark",35)
 end
 Q.button(p,805,695,174,49,self.portrait and "ВЕСЬ РОСТ" or "ПОРТРЕТ",function() self.portrait=not self.portrait self:refresh() end,"dark",18)
 Q.button(p,1364,695,192,49,"РАЗВОРОТ",function() self.turn+=math.pi end,"dark",18)
 Q.button(p,909,787,532,70,d.created and "СОХРАНИТЬ ОБЛИК" or "СОЗДАТЬ ПЕРСОНАЖА",function()
  if self.mode=="create" then self:send("look",l) end
 end,"gold",26)
end
function UI:page_arena(p)
 self:caption(p,"АРЕНА КЛЁНОВ","Твой герой против мастеров долины")
 for i=1,2 do
  local left=i==1
  local pick=left and self.pick or self.rival
  local x=left and 66 or 883
  Q.streak(p,x,580,656,69,left and "941e17" or "214c78",-2)
  Q.text(p,x+35,578,576,65,left and "ТВОЙ ГЕРОЙ" or B.fighters[pick],36,Q.cream,"center",true,Q.bold)
  self:stage(x+5,91,633,502,left and P.visual(self.d) or B.looks[pick],left and -1 or 10+(pick-1)%4,8.52,3.54,left and .5 or -.5)
  if left and not self.open then
   Q.text(p,x,654,623,36,"НАБОР ТЕХНИК   /   БЫСТРЫЙ БОЙ",18,Q.gold,"center",true)
   for _,dir in ipairs({-1,1}) do
    Q.button(p,x+(dir<0 and 47 or 522),695,57,48,dir<0 and "‹" or "›",function()
     self.pick=(self.pick-1+dir)%6+1 self:refresh()
    end,"dark",30)
   end
   Q.text(p,x+107,695,408,48,B.fighters[self.pick],24,Q.cream,"center",true)
  elseif left then
   Q.text(p,x,677,623,48,"Ур. "..P.level(self.d).."    •    "..P.title(self.d.slots[1]),24,Q.cream,"center",true)
  else
   for j=1,6 do
    local f=Q.hit(p,x+15+(j-1)*105,663,91,91,function()
     self.rival=j self:refresh()
    end)
    Q.sprite(f,0,0,91,91,"p"..(j-1)).ScaleType=Enum.ScaleType.Crop
    Q.edge(f,j==pick and Q.gold or "514553",j==pick and 4 or 1)
   end
  end
 end
 Q.text(p,705,326,190,126,"VS",76,Q.gold,"center",true,Q.bold).Rotation=-8
 Q.button(p,568,791,464,74,"В БОЙ",function() self:send("duel",self.rival,not self.open and self.pick or nil) end,"gold",30)
 if self.open and not self.d.training then Q.button(p,1054,794,430,68,"ИГРОКИ И ДУЭЛИ",function() self:show("party") end,"dark",24) end
end
function UI:page_result(p)
 local n=Q.panel(p,405,232,790,432,"141728","d19d54",.02)
 Q.text(n,32,55,726,112,self.result[1],69,Q.gold,"center",true,Q.bold)
 Q.text(n,28,185,734,60,self.result[2]~="" and self.result[2] or "Поединок завершён",25,Q.cream,"center")
 Q.button(n,40,300,342,69,"РЕВАНШ",function() self:send("again") end,"gold",24)
 Q.button(n,405,300,342,69,"ВЕРНУТЬСЯ",function() self:send("leave") end,"dark",24)
end
function UI:page_training(p)
 self:caption(p,"ПОЛИГОН","Все силы доступны. Результаты остаются в тренировочном профиле.")
 local n=Q.panel(p,70,183,854,617,"0f1524","bb8449")
 for i,name in ipairs(B.drill_names) do
  local y=27+(i-1)*109
  Q.icon(n,24,y,79,({19,31,34,46,17})[i],"cf9662")
  Q.button(n,126,y,689,49,name,function() self:send("training",i) end,i==1 and "gold" or "dark",23)
  Q.fit(Q.text(n,136,y+54,686,36,B.drill_tips[i],19,Q.muted))
 end
 Q.text(n,36,560,780,36,"M → Главное меню вернёт тебя к основному герою.",20,Q.gold,"center")
 self:stage(920,121,626,672,P.visual(self.d),-1,10.94,2.8,-.4)
end
function UI:page_settings(p)
 self:caption(p,"НАСТРОЙКИ","Параметры камеры, звука и графики")
 local n=Q.panel(p,246,155,1108,656)
 for i,name in ipairs({"Чувствительность мыши","Громкость звука","Детали окружения","Тряска камеры","Яркость эффектов"}) do
  local value=self.d.options[i]
  local y=30+(i-1)*87
  Q.text(n,37,y,400,55,name,25,Q.cream)
  Q.bar(n,505,y+20,348,17,"ffc261","d6571d")(value/(i==1 and 2 or 1))
  Q.text(n,956,y,119,53,math.floor(value*100+.5).."%",24,Q.gold,"right")
  for _,delta in ipairs({-1,1}) do
   Q.button(n,delta<0 and 421 or 880,y,58,51,delta<0 and "−" or "+",function() self:send("settings",i,value+delta*.1) end,"dark",29)
  end
 end
 Q.rule(n,35,464,1038)
 Q.text(n,37,478,745,34,"ПРОСЛУШАТЬ ЭФФЕКТЫ",20,Q.gold,nil,true)
 local tracks={
  {"БОЙ",{{0,"dash"},{.32,"punch"},{.4,"hit"},{.62,"slash"},{.71,"parry"},{1.19,"dual"},{1.34,"hit",30}}},
  {"ЧАКРА",{{0,"charge"},{.56,"charge"},{1.11,"form"}}},
  {"СТИХИИ",{{0,"fire"},{.79,"water"},{1.62,"wind"},{2.26,"bolt"},{2.54,"thunder"}}},
  {"ГЛАЗА",{{0,"eye",10},{.88,"eye",11},{1.76,"eye",12},{2.64,"eye",13}}},
  {"СТОП",{}}
 }
 for i,item in ipairs(tracks) do
  Q.button(n,37+(i-1)*209,523,195,53,item[1],function()
   if Q.listen then Q.listen(item[2]) end
  end,i==5 and "red" or "dark",19)
 end
 Q.text(n,28,586,1052,46,"WASD — движение    •    Q — рывок    •    C — заряд    •    F — блок    •    X — подмена",20,Q.muted,"center")
end

function UI:page_traveler(p)
 local box=Q.panel(p,460,310,680,280,"111728","ac8854",.04)
 Q.text(box,24,30,632,60,"СТРАННИК  /  "..self.d.coins.." монет",29,Q.gold,"center",true)
 Q.button(box,65,123,550,72,"Купить настой за 15 монет",function() self:send("bargain") end,"teal",24)
 self:exit(p)
end
function UI:page_frontier(p)
 local d=self.d
 local s=self.snapshot or {}
 local box=Q.panel(p,220,128,1160,658,"111728","aa8053",.05)
 local today=s.day==d.day
 Q.text(box,55,33,1050,54,"ДОЗОР ДОЛИНЫ     /     Слава: "..d.glory,36,Q.gold,nil,true,Q.bold)
 Q.text(box,55,112,1050,40,("Враги  %d / 5      •      Контракты  %d / 2"):format(today and d.hunts or 0,today and d.orders or 0),28,Q.cream)
 Q.text(box,55,162,1050,40,"За каждую цель +60 монет и +3 печати. Обновление в 00:00 UTC.",22,Q.gold)
 Q.text(box,55,240,1050,42,d.clan==0 and "Выбери клан навсегда в деревне. Нажми дважды для подтверждения." or "Победы в налётах на этом сервере",23,Q.cream)
 for i,name in ipairs({"Янтарь","Иней","Пепел"}) do
  local label=name.."   /   "..((s.scores or {})[i] or 0)
  local button,caption
  button,caption=Q.button(box,55+(i-1)*358,305,330,75,label,function()
   if d.clan~=0 then return end
   if caption.Text=="Подтвердить: "..name then self:send("clan",i)
   else caption.Text="Подтвердить: "..name end
  end,d.clan==i and "teal" or "dark",23)
 end
 Q.text(box,55,432,1050,40,"Налёт • +90 монет, +2 материала. Шанс получить 5 печатей — 10%.",23,Q.gold)
 if s.raid then
  Q.button(box,55,511,1050,69,"Отметить налёт на карте • "..s.raid[1],function()
   self.waypoint={name=s.raid[1],p=s.raid[2]} self.guide=true self:show("play")
  end,"teal",23)
 else
  Q.text(box,55,511,1050,69,"Сейчас в долине тихо. Следи за сообщениями дозора.",24,Q.cream)
 end
 self:exit(p)
end
function UI:page_profile(p)
 local d=self.d
 local n=Q.frame(p,-130,-48,438,1000,"100f1c",.035)
 n.Rotation=2
 Q.frame(n,435,0,3,1000,"ea762b")
 Q.shade(n,296,0,138,1000,"a9481c",1,.77)
 Q.text(p,43,79,244,72,"МЕНЮ",52,Q.cream,nil,true,Q.bold)
 local tabs={{"Профиль","profile"},{"Техники","build"},{"Шаринганы","eyes"},{"Наследие","hall"},{"Инвентарь","inventory"},{"Карта","map"},{"Задания","jobs"},{"Арена","arena"},{"Отряд","party"},{"Кланы и налёты","frontier"},{"Настройки","settings"}}
 for i,item in ipairs(tabs) do
  local y=159+(i-1)*50
  if i==1 then Q.diamond(p,36,y+22,15,Q.orange) end
  Q.button(p,55,y,218,43,item[1],function() self:show(item[2]) end,i==1 and "fire" or "dark",21)
 end
 Q.button(p,43,735,224,45,"В школу",function() self:send("return") end,"teal",20)
 Q.button(p,43,797,224,46,"Главное меню",function() self:send("home") end,"red",20)
 self:exit(p)
 local stats=Q.panel(p,333,158,400,635,"111728","505674",.1)
 Q.fit(Q.text(stats,19,18,362,59,"ХАРАКТЕРИСТИКИ",30,Q.cream,nil,true,Q.bold))
 Q.text(stats,22,82,333,38,d.points.."  свободных очков",24,Q.gold)
 for i,str in ipairs(names) do
  local y=139+(i-1)*87
  Q.icon(stats,16,y,59,({0,5,4,11,45})[i],"ab7445",nil,true)
  Q.text(stats,90,y-4,164,39,str,21,"e0dfe0")
  Q.text(stats,238,y-4,59,40,d.stats[i],26,"ffffff","right",true,Q.bold)
  Q.bar(stats,90,y+41,208,13,"ffcc77","f05919")(d.stats[i]/math.max(10,d.stats[i]))
  Q.button(stats,321,y+2,57,51,"+",function() self:send("stat",i,false) end,d.points>0 and "fire" or "dim",32)
 end
 Q.button(stats,21,573,357,44,"Открыть таланты",function() self:show("talents") end,"dark",19)
 local inv=Q.panel(p,751,158,464,635,"101324","636985",.04)
 Q.text(inv,24,16,410,50,"ИНВЕНТАРЬ",29,Q.cream,nil,true,Q.bold)
 Q.rule(inv,20,76,424)
 self:grid(inv,23,99,76,5)
 Q.button(inv,22,550,201,57,"Снаряжение",function() self:show("inventory") end,"dark",20)
 Q.button(inv,241,550,201,57,"В лавку",function() self:show("shop") end,"gold",20)
 self:stage(1197,183,455,635,P.visual(d),-1,10.75,2.77,-.44)
 Q.fit(Q.text(p,1229,129,330,49,"УРОВЕНЬ   "..P.level(d),27,Q.gold,"center",true,Q.bold))
 Q.button(p,1252,758,301,52,"Изменить облик",function() self.draft=table.clone(d.look) self:show("create") end,"dark",21)
 Q.fit(Q.text(p,333,85,855,39,("%d опыта      •      %d монет      •      %d осколков      •      %d печатей"):format(d.xp,d.coins,d.dust,d.seals),24,Q.gold,nil,true))
end
function UI:grid(n,x,y,size,columns)
 local d=self.d
 local values={"","","","","","","","",d.flasks,#d.scrolls,d.dust,d.seals,d.coins,d.materials,d.wins,#d.owned,d.boss and 1 or 0,d.exam and 1 or 0,d.bell and 1 or 0,P.rank(d)}
 for i=1,20 do
  local ix=i
  local row=i<=4 and 1 or 2
  local item=(i-1)%4
  local available=i>8 or P.available(d,row,item)
  local color=(i<=8 and d.gear[row]==item) and Q.gold or (available and ({"8596ad","538bbe","b477f2","ff9535","eb5959"})[(i-1)%5+1] or "494b61")
  local icon=Q.icon(n,x+((i-1)%columns)*(size+10),y+math.floor((i-1)/columns)*(size+11),size,({1,2,3,4,5,6,7,8,11,10,12,13,14,15,16,17,18,20,22,50})[i],color,function()
   self.inventory=ix
   if self.mode=="inventory" then self:refresh() else self:show("inventory") end
  end)
  if not available then Q.frame(icon,1,1,size-2,size-2,"111327",.26) end
  if self.mode=="inventory" and self.inventory==i then Q.edge(icon,Q.cream,3) end
  if i<=8 and d.gear[row]==item then Q.tag(icon,0,size-26,size,"Надето",Q.gold)
  elseif i>8 then Q.text(icon,1,size-32,size-6,32,values[i],20,Q.cream,"right",true,Q.bold) end
 end
end
function UI:page_inventory(p)
 local i=self.inventory local d=self.d
 local row=i<=4 and 1 or 2 local item=(i-1)%4
 local namesExtra={"Снадобье","Тайные свитки","Осколки","Печати","Монеты","Бронза цапли","Победы на арене","Открытые силы","Воздушный толчок","Диплом школы","Колокол Ивы","Ранг Шарингана"}
 local extra={"Восстанавливает 60 здоровья. Нажми 7 вне дуэли.","Ищи на колокольне, под мостом и в водопаде.","Обменивай в свитке на новые бладлайны.","Печати открывают приёмы в зале наследия.","Нужны для покупки снадобий и изучения техник.","Собери 6 единиц бронзы, чтобы выковать редкое оперение.","За первую победу над каждым мастером выдают печать.","Включает все стихии и школы из твоей коллекции.","Бронзовая цапля оставляет свиток дополнительного толчка.","После экзамена доступны вторая стихия и пробуждение.","Открывает вторую линию наследия и битву с цаплей.","Растёт с уровнем героя или победами на арене."}
 self:caption(p,"ИНВЕНТАРЬ","Выбери предмет для подробностей")
 local n=Q.panel(p,64,173,593,635)
 self:grid(n,24,33,101,5)
 Q.text(n,25,472,532,29,"АМУЛЕТЫ   /   ОДИН АКТИВНЫЙ СЛОТ",17,Q.gold,"center",true)
 for j,rec in ipairs(P.charms) do
  local icon=Q.icon(n,33+(j-1)*106,509,82,({5,12,4,47})[j],d.charm==j and Q.gold or P.has(d.charms,j) and "9cf4ed" or "776c82",function() self.inventory=20+j self:refresh() end)
  if i==20+j then Q.edge(icon,Q.cream,3) end
  if d.charm==j then Q.tag(icon,0,57,82,"Надето",Q.gold) end
 end
 Q.button(n,451,515,118,65,"ЛАВКА",function() self:show("shop") end,"gold",23)
 local r=Q.scroll(p,690,168,473,640)
 if i>20 then
  local j=i-20 local rec=P.charms[j]
  local owned=P.has(d.charms,j)
  Q.fit(Q.text(r,46,74,383,66,rec[1],32,"502724","center",false,Q.bold))
  Q.rule(r,71,149,332)
  Q.icon(r,184,177,106,({5,12,4,47})[j],"ae7435",nil,true)
  Q.wrap(r,58,298,362,70,rec[2],25,"503735","center")
  Q.wrap(r,52,365,376,84,owned and "Меняй амулеты в деревне вне боя" or rec[4]>0 and ("У тебя монет: "..d.coins) or rec[3],21,"813527","center")
  if owned or rec[4]>0 then
   Q.button(r,58,465,358,60,owned and (d.charm==j and "Снять" or "Надеть") or ("Купить и надеть • "..rec[4]),function() self:send("charm",j) end,"fire",21)
  else Q.button(r,58,465,358,60,"Карта боссов",function() self.filter=2 self:show("map") end,"dark",21) end
  self:stage(1116,161,500,688,P.visual(d),-1,10.7,2.77,-.57)
  return
 end
 local title=i>8 and namesExtra[i-8] or (row==1 and B.outfits[item] or B.blades[item])
 Q.fit(Q.text(r,46,74,383,66,title,34,"502724","center",false,Q.bold))
 Q.rule(r,71,149,332)
 local info=i>8 and extra[i-8] or B.perks[row][item+1]
 if i>=5 and i<=8 then
  local art=P.weaponArts[item]
  Q.fit(Q.text(r,43,153,387,43,"V   /   "..art.name,25,"862e21","center",false,Q.bold))
  Q.wrap(r,44,197,385,88,art.text,20,"503735","center")
  Q.fit(Q.text(r,38,285,397,32,("Выносливость %d    •    Откат %d с"):format(art.move[4],art.move[5]),18,"813527","center"))
  Q.fit(Q.text(r,38,319,397,34,("ЛКМ +%d   •   "):format(({4,6,5,8})[item+1])..(item==0 and "N — достать меч" or info),19,"503735","center"))
 else Q.wrap(r,58,197,362,162,info,23,"503735","center") end
 if i<=8 then
  local open=P.available(d,row,item)
  Q.wrap(r,60,361,353,100,open and "Измени экипировку в деревне." or ({"","Верни колокол Иве","Пройди экзамен","Победи Бронзовую цаплю"})[item+1],22,"813527","center")
  if open then Q.button(r,69,463,338,59,d.gear[row]==item and "Надето" or "Надеть",function() self:send("gear",row,item) end,"fire",23)
  elseif item==3 and row==1 then Q.button(r,66,463,340,59,"Ковка  •  6 бронзы",function() self:send("forge") end,"fire",22) end
 elseif i==14 then Q.button(r,66,463,340,59,"Ковка  •  6 бронзы",function() self:send("forge") end,"fire",22)
 else Q.button(r,66,463,340,59,"Вернуться",function() self:back() end,"dark",22) end
 if i>=5 and i<=8 then
  self.turn=0
  self:stage(1168,162,414,637,P.visual(d),-1,10.7,2.77,-.57,item)
  self:spinStage(1168,162,414)
  Q.fit(Q.text(p,1172,809,406,34,"Вращай оружие мышью",19,Q.cream,"center",true))
 else self:stage(1116,161,500,688,P.visual(d),-1,10.7,2.77,-.57) end
end
function UI:page_talents(p)
 self:caption(p,"ТАЛАНТЫ","Для таланта вложи 2 очка в его ветвь. Свободно  "..self.d.points)
 local n=Q.panel(p,142,181,1308,616)
 for i,rec in ipairs(B.talent_info) do
  local y=29+(i-1)*111
  local learned=P.has(self.d.talents,i)
  Q.icon(n,23,y,78,({0,5,4,11,45})[i],Q.orange,nil,true)
  Q.text(n,124,y,250,42,rec[1].."  "..self.d.stats[i],26,Q.cream)
  Q.text(n,124,y+38,252,36,rec[2],18,Q.muted)
  Q.button(n,351,y+11,65,56,"+",function() self:send("stat",i,false) end,"gold",32)
  Q.rule(n,454,y+40,148)
  Q.text(n,640,y,368,39,rec[3],25,Q.gold)
  Q.text(n,640,y+38,367,36,rec[4],19,Q.muted)
  Q.button(n,1040,y+11,230,54,learned and "Изучено" or "Открыть  •  1",function() self:send("stat",i,true) end,learned and "teal" or "fire",22)
 end
end
function UI:page_shop(p)
 self:caption(p,"ЛАВКА",self.d.coins.." монет    /    Снадобья  "..self.d.flasks)
 local b=Q.scroll(p,301,170,998,621)
 Q.icon(b,144,133,244,11,"a45632")
 Q.text(b,451,114,464,68,"Настой травницы",39,"552824",nil,false,Q.bold)
 Q.wrap(b,454,211,451,203,"Восстанавливает 60 здоровья. Во время боя нажми 7. Повторный приём доступен через 24 секунды.",25,"633631")
 Q.button(b,120,445,354,68,"1 настой  •  25 монет",function() self:send("potion",1) end,"fire",23)
 Q.button(b,527,445,354,68,"5 настоев  •  125 монет",function() self:send("potion",5) end,"dark",23)
end
function UI:page_jobs(p)
 self:caption(p,"КОНТРАКТЫ","Участники отряда получают личные награды")
 local n=Q.panel(p,76,172,1447,638)
 for i,job in ipairs(W.jobs) do
  local y=18+(i-1)*100
  local rank=Q.diamond(n,67,y+41,52,({"72684a","235577","5d4185","af6425","982332","316550"})[i])
  Q.edge(rank,"ffd083",2)
  Q.text(n,41,y+14,52,53,job[1],28,Q.cream,"center",true,Q.bold)
  Q.text(n,130,y,573,40,job[2],25,Q.cream)
  Q.text(n,130,y+38,593,35,job[4],19,Q.muted)
  Q.text(n,706,y,413,73,job[5].." опыта  ·  "..job[6].." монет  ·  +"..job[7].." печ.",21,Q.gold)
  local active=self.snapshot and self.snapshot.job==i
  Q.button(n,1130,y+12,277,55,active and "Отменить" or "Взять задание",function() self:send(active and "cancel" or "contract",i) end,active and "red" or "gold",22)
 end
end
function UI:page_party(p)
 self:caption(p,"ОТРЯД","До 4 игроков  •  Дуэли только по взаимному согласию")
 local n=Q.panel(p,159,192,1282,590)
 local list=self.snapshot and self.snapshot.players or {}
 if #list==0 then
  Q.text(n,65,126,1152,64,"Пока в этом мире только ты",40,Q.gold,"center",true,Q.bold)
  Q.wrap(n,225,230,832,151,"В общем мире здесь появятся другие игроки. В одиночку можно сражаться с шестью мастерами арены.",25,Q.muted,"center")
  Q.button(n,403,391,475,65,"Мастера арены",function() self:show("arena") end,"fire",24)
 end
 local scroll=Q.new("ScrollingFrame",n,20,16,1242,465)
 scroll.Visible=#list>0 scroll.ScrollBarThickness=6 scroll.CanvasSize=UDim2.fromOffset(0,#list*83)
 for i,item in ipairs(list) do
  local y=(i-1)*83
  Q.fit(Q.text(scroll,20,y+4,514,65,item[2]..(item[3] and "  •  В отряде" or ""),27,item[3] and "88ffc6" or Q.cream))
  Q.button(scroll,576,y+9,351,55,item[3] and "Покинуть отряд" or "Позвать в отряд",function() self:send(item[3] and "unparty" or "invite",item[1],"team") end,"teal",21)
  Q.button(scroll,947,y+9,256,55,"Дуэль 1 на 1",function() self:send("invite",item[1],"duel") end,"fire",21)
 end
 Q.button(n,413,499,454,56,"Обновить список",function() self:refresh() end,"dark",22)
end
function UI:page_boss(p)
 self:caption(p,"СТРАЖ","Бронзовая цапля   /   Водохранилище")
 local n=Q.scroll(p,285,175,1020,600)
 Q.text(n,92,78,842,61,"Бронзовая цапля",43,"572927","center",false,Q.bold)
 Q.wrap(n,128,169,771,178,"Перепрыгивай кольца и выходи из красной зоны. Когда поднимется вода, ударь по колоколам с высоты или отрази перья точным блоком на F.",25,"54302c","center")
 Q.rule(n,96,349,828)
 Q.wrap(n,121,377,774,145,"Первая победа даёт 300 опыта, 200 монет, 5 печатей и свиток воздушного толчка. За повторные победы дают бронзу и шанс получить редкий облик.",22,"713226","center")
end
end
