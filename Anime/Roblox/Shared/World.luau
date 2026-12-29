-- Map and swept collider queries. All simulation coordinates are in metres.
local layout=require(script.Parent.Layout)
local W={}
local V,U,Z=Vector3.new,Vector3.yAxis,Vector3.zero
W.spawn=V(0,0,9)
W.arena=V(0,0,90)
W.route={}
W.boxes={}
W.spots={
 {"Манекен",V(0,0,3),"Полигон","Тренировка"},
 {"Зал наследия",V(-6,0,6),"Место","Крутки и замки"},
 {"Наставник",V(6,0,5),"Жители","Сдать экзамен"},
 {"Курьер Ива",V(2,0,-19),"Жители","Пропавший колокол"},
 {"Доска заданий",V(7,0,-5),"Миссии","Выбрать контракт"},
 {"Кузница",V(10,0,10),"Жители","Оружие и снаряжение"},
 {"Растяжки",V(0,-1,-60),"Миссии","Перерезать растяжки"},
 {"Засов",V(28,0,-86),"Место","Открыть короткий путь"},
 {"Бронзовая цапля",V(0,-1,-157),"Боссы","Награды стража"},
 {"Арена клёнов",V(0,0,38),"Место","Выбрать соперника"},
 {"Травница",V(-5.3,0,-4.8),"Жители","Посмотреть лавку"},
 {"Мост",V(0,2.5,-57),"Миссии","Лагерь у моста"},
 {"Крыша школы",V(-11,6,0),"Место","Начать забег"},
 {"Затопленный храм",V(-44,0,-114),"Место","Врата храма"},
 {"Лагерь",V(40,0,-101),"Место","Засада"},
 {"Печать на воде",V(-18,-1,-58),"Полигон","Соперник у реки"},
 {"Пепельный ронин",V(23,0,-106),"Боссы","Уголь рассвета"},
 {"Хранительница прилива",V(-24,0,-93),"Боссы","Жемчуг глубин"},
 {"Рэн • Громовой шаг",V(-70,0,-95),"Боссы","Уйди с линии рывка"},
 {"Саё • Солнечный веер",V(76,0,-95),"Боссы","Уклонись от веера клинков"},
 {"Аки • Изумрудный вихрь",V(-62,0,-140),"Боссы","Выйди из круга вихря"},
 {"Дзин • Багровый раскол",V(62,0,-140),"Боссы","Уйди в сторону от трёх разломов"},
 {"Советница Мио",V(-16,0,-24),"Жители","Выбрать контракт"},
 {"Торговец Юто",V(36,0,11),"Жители","Открыть лавку"},
 {"Мастер Хана",V(-36,0,11),"Жители","Снаряжение"},
 {"Дозорный Рику",V(59,0,-23),"Жители","Разведка востока"},
 {"Следопытка Нами",V(-59,0,-23),"Жители","Разведка запада"},
}
W.jobs={
 {"F","Погоня по крышам",V(27,6,-10),"Коснись трёх печатей на крышах",60,40,1},
 {"D","Засада в лагере",V(40,0,-101),"Одолей троих дозорных",60,40,1},
 {"B","Пленный храма",V(-44,0,-114),"Срази охрану и освободи пленника",150,100,3},
 {"A","Беглый мастер",V(4,-1,-97),"Победи мастера на воде",150,100,3},
 {"S","Бронзовая цапля",V(0,-1,-157),"Победи стража водохранилища",150,100,3},
 {"C","Сопровождение Ивы",V(2,0,-26),"Доведи Иву до ворот долины",60,40,1},
}
W.runner={V(27,6,-10),V(24,7,5),V(15,6,6)}
W.escort={V(2,0,-26),V(28,0,-31),V(28,0,-44),V(28,0,-69),V(43,0,-70),V(53,0,-83),V(57,0,-111),V(37,0,-115),V(21,0,-105),V(24,0,-84),V(28,0,-86)}
W.secrets={V(12,13,-13),V(2,-1,-60),V(-34,-1,-179)}
for _,b in ipairs(layout.route) do table.insert(W.route,V(b[1],b[2],b[3])) end
function W.box(p,size,name)
 return {p=p,size=size,lo=p-size*.5,hi=p+size*.5,kind=name}
end
for _,b in ipairs(layout.blocks) do table.insert(W.boxes,W.box(V(b[1],b[2],b[3]),V(b[4],b[5],b[6]),b[7])) end
function W.flat(v) return V(v.X,0,v.Z) end
function W.unit(v,fallback) return v.Magnitude>.0001 and v.Unit or fallback or Z end
function W.dir(a,b) return W.unit(W.flat(b-a)) end
function W.turn(d,theta)
 local s,c=math.sin(theta),math.cos(theta)
 return V(c*d.X+s*d.Z,d.Y,-s*d.X+c*d.Z)
end
function W.closest(p,a,b)
 local d=b-a
 local l=d:Dot(d)
 if l<.00001 then return a end
 return a+d*math.clamp((p-a):Dot(d)/l,0,1)
end
function W.wet(p)
 return math.abs(p.Z+60)<14 or (math.abs(p.X)<41 and p.Z<=-118 and p.Z>=-198) or (math.abs(p.X)<9 and p.Z< -60 and p.Z> -157)
end
function W.base(p,high)
 return W.wet(p) and ((high and p.Z< -116) and .8 or -1) or 0
end
local function top(p,y,blocks,margin)
 if not blocks then return y end
 local x,z,maxY=p.X,p.Z,p.Y+margin
 for _,b in ipairs(blocks) do
  if b.hi.Y<=maxY and b.hi.Y>y and x>=b.lo.X-.24 and x<=b.hi.X+.24 and z>=b.lo.Z-.24 and z<=b.hi.Z+.24 then y=b.hi.Y end
 end
 return y
end
function W.floor(p,extra,high,margin)
 local m=margin or .61
 return top(p,top(p,W.base(p,high),W.boxes,m),extra,m)
end
-- Segment vs a box, returning its first contact. The start may be inside a support.
local function sweep(a,d,b,r,best)
 local l,h=b.lo,b.hi
 local x,y,z=a.X,a.Y,a.Z
 local lx,hx=l.X-r,h.X+r
 if x<lx and x+d.X*best<lx or x>hx and x+d.X*best>hx then return best end
 local lz,hz=l.Z-r,h.Z+r
 if z<lz and z+d.Z*best<lz or z>hz and z+d.Z*best>hz then return best end
 local ly,hy=l.Y-r,h.Y+r
 if y<ly and y+d.Y*best<ly or y>hy and y+d.Y*best>hy then return best end
 if x>lx and x<hx and y>ly and y<hy and z>lz and z<hz then return best end
 local t0,t1=-1e9,best
 if math.abs(d.X)>.000001 then
  local u,v=(lx-x)/d.X,(hx-x)/d.X
  t0=math.max(t0,math.min(u,v)) t1=math.min(t1,math.max(u,v))
 end
 if math.abs(d.Z)>.000001 then
  local u,v=(lz-z)/d.Z,(hz-z)/d.Z
  t0=math.max(t0,math.min(u,v)) t1=math.min(t1,math.max(u,v))
 end
 if t0>t1 then return best end
 if math.abs(d.Y)>.000001 then
  local u,v=(ly-y)/d.Y,(hy-y)/d.Y
  t0=math.max(t0,math.min(u,v)) t1=math.min(t1,math.max(u,v))
 end
 if t0>=0 and t0<=t1 then return t0 end
 return best
end
function W.ray(a,b,extra,margin)
 local d=b-a
 local best=1
 local r=margin or 0
 for _,box in ipairs(W.boxes) do best=sweep(a,d,box,r,best) end
 if extra then for _,box in ipairs(extra) do best=sweep(a,d,box,r,best) end end
 return a+d*best,best
end
function W.clear(a,b,extra,margin)
 local _,t=W.ray(a+U,b+U,extra,margin)
 return t>.997
end
function W.move(a,v,extra)
 if v.Magnitude<.0001 then return false end
 local p=a.p+U*.97
 local q,t=W.ray(p,p+v,extra,.303)
 if t<1 then
  q-=v.Unit*.013
  local rest=p+v-q
  local axis=V(rest.X,0,0)
  local _,x=W.ray(q,q+axis,extra,.302)
  if x==1 then q+=axis end
  axis=V(0,0,rest.Z)
  local _,z=W.ray(q,q+axis,extra,.302)
  if z==1 then q+=axis end
 end
 a.p=q-U*.97
 return t<1
end
function W.safe(p)
 return math.abs(p.X)<81 and p.Z> -40 and p.Z<44
end
function W.pad(p)
 for i,v in ipairs(W.route) do
  if math.abs(v.Y-p.Y)<1.1 and W.flat(v-p).Magnitude<(i==1 and 5.2 or 4.2) then return i end
 end
 return 0
end
function W.nextPad(p,aim,from)
 local best,id=.31,0
 for i,v in ipairs(W.route) do
  if from~=i and (p-v).Magnitude<46 then
   local weight=W.dir(p,v):Dot(aim)+(i==from+1 and .18 or 0)
   if weight>best then id=i best=weight end
  end
 end
 return id
end
function W.nearest(p)
 local dist,pick=3.0,0
 for i,spot in ipairs(W.spots) do
  if i>11 and i<23 then continue end
  local d=(spot[2]-p).Magnitude
  if d<dist then pick=i dist=d end
 end
 return pick
end
return W
