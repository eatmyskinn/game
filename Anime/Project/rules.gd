extends RefCounted
const names=["Медный звон","Ливневые нити","Печать прибоя","Зеркальный пепел","Небесный ткач","Огонь","Ветер","Вода","Земля","Молния","Итачи","Обито","Саске","Мадара"]
const rarity=["Обычная","Редкая","Эпическая","Легендарная","Мифическая","Стихия"]
const colors=["b9d1c7","69c2ff","cf9aff","ffbf57","ff7184","ff713e","9effdf","53ccff","d3a05e","dbacff","fa3b59","ff7e3f","9975ff","e32c35"]
const signs=["◎","≋","◇","◈","✦","△","彡","≈","▰","ϟ"]
const traits=["Парирование копит резонанс • в форме звучит эхо","Мокрые цели удлиняют нить • в форме зацеп даёт высоту","Метка в воздухе • в форме волна возвращает цель","След рывка • в форме он повторяет удар","Видны опоры • в форме плоскость можно перестроить","Ветер переносит огонь","Сдвигает горящую полосу","Проводит молнию","Стена служит опорой","Бьёт по воде","Взгляд продлевает плен • в форме пламя горит дольше","Взгляд продлевает фазу • в форме сильнее притяжение","Взгляд усиливает Чидори • в форме молния бьёт шире","Взгляд усиливает веер • в форме появляется вторая тень"]
const skills=[["Ладонь","Отражение","Раскат"],["Зацеп","Притянуть","Растяжка"],["Всплеск","Печать","Отлив"],["Обмен","Завеса","Разрез"],["Узел","Перелёт","Плоскость"],["Искра","Пламя"],["Порыв","Вихрь"],["Поток","Лужа"],["Стена","Утёс"],["Разряд","Гром"],["Стая ворон","Лунный плен","Чёрное пламя"],["Фаза","Камуи","Разлом"],["Чидори","Обмен местами","Кирин"],["Боевой веер","Лимбо","Метеор"]]
const actions=["Вперёд","Назад","Влево","Вправо","Бег","Прыжок","Рывок","Блок","Подмена","Заряд","Форма","Техника 1","Техника 2","Техника 3","Линия 1","Линия 2","Линия 3","Оружие","Кунай","Действие","Сборка","Профиль","Путь","Удар","Тяжёлый","Фокус","Добыча босса","Бирюзовый прилив","Жар-птицы","Два отражения","Шаринган","Карта","Снадобье","Лавка"]
const keys=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SHIFT,KEY_SPACE,KEY_Q,KEY_F,KEY_X,KEY_C,KEY_Z,KEY_1,KEY_2,KEY_3,KEY_R,KEY_T,KEY_Y,KEY_V,KEY_B,KEY_E,KEY_TAB,KEY_M,KEY_G,-1,-2,-3,KEY_H,KEY_4,KEY_5,KEY_6,KEY_J,KEY_K,KEY_7,KEY_P]
const drill_names=["Двор школы","Печать на воде","Охота на тень","Лучник и щит","Бронзовая цапля"]
const drill_tips=["Выберите любую силу в сборке","B • Q • два ЛКМ • Пробел + ЛКМ • Q • T • ПКМ","Дождитесь подмены. Перенаведите прицел и ударьте","Поставьте преграду клавишей 1 и поднимитесь на крышу","Перепрыгивайте кольцо. Парируйте перья перед ударом"]
const enemy={"patrol":[74,15,.44,1.35],"archer":[72,17,.57,1.35],"rival":[139,15,.44,1.35],"master":[173,19,.49,1.15],"shield":[124,18,.59,1.5],"bird":[620,28,.9,2.45],"duel":[130,15,.53,1.45],"runner":[80,14,.41,1.37],"escort":[92,16,.47,1.36]}
const world={run=14.,walk=6.4,swim=3.,jump=11.6,gravity=26.,wall=9.,branch_speed=7.1,branch_height=8.,boost=7.,dash_cost=13.,idle_hp=2.,regen=32.,awaken_drain=7.,bird_phase=.6,feather=24,ring=27,ring_speed=13.,relic_chance=.15,seal_burst=34,exam=45.,edge=.61}
const weights=[55.,28.,12.,4.,1.]
const limits=[20,80,200]
const shards=[1,3,8,20,50,2]
const prices=[0,0,60,150,300,0,0,0,0,0,30,60,150,300]
const line_pool=[0,1,10,2,11,3,12,4,13]
const element_pool=[5,6,7,8,9]
const eyes=[10,11,12,13]
const ranks=[0,1,2,3,4,5,5,5,5,5,1,2,3,4]
static func bloodline(id):
 return id in line_pool
static func is_eye_move(k):
 return k>=100 and k<=132 and k%10<=2
static func pool(slot):
 return line_pool if slot<2 else element_pool
static func long_name(p):
 return ("Шаринган • " if p in eyes else "")+names[p]
static func chapter(p):
 return 2 if p in eyes else (0 if p<5 else 1)
func eye_school():
 for ix in [0,1]:
  if d.slots[ix] in eyes:return d.slots[ix]
 return -1
func claim_eye(p):
 if d.eye_gift or p not in eyes:return false
 var old=d.duplicate(true)
 d.eye_gift=true
 grant(p)
 if save():return true
 d=old
 return false
const rewards=[[60,40,1],[150,100,3],[300,200,5],[200,150,10]]
const cost=[0,25,60]
const need=[0,3,8]
const dash=[7.,.18]
const swap=[30,6,.25,18]
const timing=[.12,.14,.65,2.5,.35,.05]
# подготовка, активное окно, восстановление, цена, откат, урон, дальность
const art_names=["Прилив","Жар-птицы","Отражения"]
const art_colors=["33efff","ff923e","d38aff"]
const moves={
 100:[.17,.12,.19,11,3,21,19],
 101:[.24,.14,.21,16,6,11,17],
 102:[.4,.15,.25,25,9,10,22],
 110:[.06,.12,.21,14,5,0,6],
 111:[.33,.16,.22,19,7,23,17],
 112:[.24,.14,.27,20,7,35,15],
 120:[.23,.14,.23,15,4,27,9],
 121:[.15,.1,.17,18,6,12,14],
 122:[.44,.15,.33,28,10,48,21],
 130:[.22,.19,.23,12,4,21,6],
 131:[.28,.13,.25,19,7,26,14],
 132:[.57,.14,.37,35,12,62,18],
 210:[.32,.16,.32,23,6,36,8.5],
 211:[.39,.14,.27,20,7,17,32],
 212:[.36,.18,.39,25,9,22,10],
 -1:[.075,.11,.13,0,0,11,2.8],-2:[.1,.12,.12,0,0,12,2.9],-3:[.1,.12,.15,0,0,14,3],-4:[.21,.13,.4,0,0,23,3.2],
 -5:[.32,.16,.51,14,.7,36,3.5],-6:[.09,.12,.2,7,.35,12,3.3],-7:[.08,.18,.24,5,.3,25,4.7],
 -8:[.19,.15,.28,12,4,30,4],-9:[.09,.08,.19,4,1.4,14,35],
 0:[.13,.14,.23,10,3,18,3.4],1:[.03,.5,.13,12,5,0,0],2:[.29,.21,.33,23,7,30,6],
 10:[.08,.13,.15,12,3,0,22],11:[.15,.12,.26,16,5,13,16],12:[.23,.14,.34,21,6,25,9],
 20:[.14,.16,.25,14,4,17,5],21:[.05,.1,.11,9,3,8,5],22:[.12,.18,.34,17,6,32,6],
 30:[.05,.09,.16,8,3,0,0],31:[.17,.23,.23,17,6,0,6],32:[.18,.12,.35,22,6,38,7],
 40:[.09,.1,.12,6,1,0,12],41:[.08,.1,.16,8,2,20,3],42:[.31,.2,.4,22,5,39,12],
 50:[.15,.1,.17,12,2,24,44],51:[.24,.15,.35,18,6,9,10],
 60:[.12,.13,.16,11,3,21,8],61:[.12,.18,.29,15,5,17,5],
 70:[.15,.11,.22,12,2,23,39],71:[.14,.16,.23,13,4,0,6],
 80:[.12,.12,.23,13,5,0,4],81:[.24,.13,.31,18,5,26,6],
 90:[.18,.11,.29,16,4,25,38],91:[.28,.14,.42,22,6,33,7]}
var d={}
var trial_bar=[]
var file=""
func start(id):
 trial_bar=[]
 file="user://"+id+".dat"
 d=dict_new()
 if FileAccess.file_exists(file):
  var f=FileAccess.open(file,FileAccess.READ)
  if f:
   var saved=f.get_var()
   if saved is Dictionary: d.merge(saved,true)
 if d.keys.size()==26:d.keys.append(KEY_H if !d.keys.has(KEY_H) else KEY_F8)
 while d.keys.size()<keys.size():
  var extra=keys[d.keys.size()]
  if d.keys.has(extra):
   for alt in [KEY_7,KEY_8,KEY_9,KEY_0,KEY_F6,KEY_F7,KEY_F9,KEY_F10,KEY_F11,KEY_F12,KEY_L,KEY_N,KEY_U,KEY_I]:
    if !d.keys.has(alt):
     extra=alt
     break
  d.keys.append(extra)
 while d.look.size()<14:d.look.append(0)
 while d.master.size()<names.size():d.master.append(0)
 if id=="dojo":
  d.locks=[false,false,false,false]
  d.created=true
  d.owned=range(names.size())
  d.eye_gift=true
  d.slots=[2,0,8,9]
  d.bar=[80,90,81,20,21,22,-8,-9]
  d.bell=true
  d.exam=true
  d.coins=5000
  d.seals=500
  d.lesson=6
  d.arena_wins=3
  for i in names.size():
   d.master[i]=99
   for j in skills[i].size(): d.unlocked[i*10+j]=true
func dict_new():
 return {created=false,eye_gift=false,hair_tint=0,arena_wins=0,arena_rivals=[],accessory=0,band_fit=0,beard=0,boots=0,flasks=2,look=[0,0,0,0,0,0,0,0,0,0,0,0,0,0],gear=[0,0,0,0],talents=[],slots=[-1,-1,-1,-1],locks=[false,false,false,false],owned=[],pity=[0,0,0],element=0,history=[],seals=20,dust=0,coins=0,master=[0,0,0,0,0,0,0,0,0,0,0,0,0,0],bar=[-99,-99,-99,-99,-99,-99,-8,-9],unlocked={},sets=[null,null,null],bell=false,exam=false,boss=false,lesson=0,stats=[0,0,0,0,0],xp=0,points=0,scrolls=[],shortcut=false,keys=keys.duplicate(),options=[1.,.55,1.,.6,.9],mats=0,skin=false,rank=0}
func hero_level():
 return 1+int(d.xp/100)
func potential_rank():
 if hero_level()>=4 or d.arena_wins>=3:return 3
 if hero_level()>=2 or d.arena_wins>=1:return 2
 return 1
func eye_rank():
 return potential_rank() if eye_school()>=0 else 0
func arena_result(rival):
 var previous=d.duplicate(true)
 var first=!d.arena_rivals.has(rival)
 if first:d.arena_rivals.append(rival)
 d.arena_wins+=1
 var gain=60 if first else 20
 var money=40 if first else 12
 d.points+=int((d.xp+gain)/100)-int(d.xp/100)
 d.xp+=gain
 d.coins+=money
 if first:d.seals+=1
 if !save():
  d=previous
  return "Не удалось записать награду"
 return "+%d опыта     +%d монет"%[gain,money]+("     +1 печать" if first else "")
func save():
 if file=="": return true
 var f=FileAccess.open(file+".tmp",FileAccess.WRITE)
 if !f:return false
 var state=d.duplicate(false)
 if !trial_bar.is_empty():state.bar=trial_bar
 f.store_var(state)
 f.flush()
 var ok=f.get_error()==OK
 f.close()
 return ok and DirAccess.rename_absolute(file+".tmp",file)==OK
func allowed(s):
 return s in [0,2] or (s==1 and d.bell) or (s==3 and d.exam)
func free_slot(s):
 if d.slots[s]>=0:return false
 if s==1:return d.owned.filter(func(x):return bloodline(x)).size()==1
 return s in [0,2]
func swap_slots(i):
 var j=i^1
 if d.locks[j] or d.locks[i] or d.slots[j]<0 or d.slots[i]<0:return false
 var tmp=d.slots[j]
 d.slots[j]=d.slots[i]
 d.slots[i]=tmp
 return true
func odds(s,free=false,exclude=-1):
 var a=[]
 var sum=0.
 var floor_id=0
 if !free and s<2:
  for i in 3:
   if d.pity[i]>=limits[i]-1:floor_id=i+2
 var missing=s>=2 and !free and d.element==9 and d.owned.filter(func(x):return x in element_pool).size()<5
 for school in pool(s):
  var tier=ranks[school]
  var w=weights[tier]/float(ranks.count(tier)) if s<2 else 20.
  if tier<floor_id or (missing and d.owned.has(school)) or school==exclude:w=0.
  sum+=w
  a.append(w)
 return a.map(func(v):return v/sum)
func grant(p):
 if d.owned.has(p):d.dust+=shards[ranks[p]]
 else:d.owned.append(p)
 d.unlocked[p*10]=true
func equip(s,p):
 if !allowed(s) or d.locks[s] or !d.owned.has(p) or (s<2)!=bloodline(p) or d.slots[s^1]==p:return false
 d.slots[s]=p
 for i in 6:
  if d.bar[i]>=0 and !d.slots.has(int(d.bar[i]/10)):d.bar[i]=-99
 var k=3 if bloodline(p) else 0
 if !d.bar.has(p*10):
  var idx=d.bar.find(-99,k)
  d.bar[idx if idx>=k and idx<k+3 else k+1]=p*10
 return true
func roll(s,n,stop=-1,exact=-1,tape=[]):
 var old=d.duplicate(true)
 var result=[]
 if !allowed(s) or d.locks[s]:return result
 var free=free_slot(s)
 for i in mini(10,n):
  if !free and d.seals<=0:break
  var w=odds(s,free,d.slots[0] if s==1 and free else -1)
  var u=tape[i] if i<tape.size() else randf()*.9999999
  var p=0
  while p<w.size()-1 and u>=w[p]:
   u-=w[p]
   p+=1
  p=pool(s)[p]
  if !free:
   d.seals-=1
   if s>=2:d.element=(d.element+1)%10
   else:
    for j in 3:d.pity[j]=0 if ranks[p]>=2+j else d.pity[j]+1
  grant(p)
  result.append(p)
  d.history.append([s,p,free])
  if free:
   equip(s,p)
   break
  if p==exact or (stop>=0 and bloodline(p) and ranks[p]>=stop):break
 if !save():
  d=old
  return []
 return result
func reward(t):
 var a=rewards[t]
 d.points+=int((d.xp+a[0])/100)-int(d.xp/100)
 d.xp+=a[0]
 d.coins+=a[1]
 d.seals+=a[2]
 save()
func skill(k):
 return "—" if k==-99 else ("Клинок" if k==-8 else ("Кунай" if k==-9 else skills[int(k/10)][k%10]))
func key(i):
 var k=d.keys[i]
 return ["","ЛКМ","ПКМ","СКМ"][-k] if k<0 else OS.get_keycode_string(k)

const detail={
 100:"Вороны летят веером. Один противник получает урон один раз.",
 101:"Плен останавливает цель на 1,45 с. Активный взгляд продлевает его.",
 102:"Чёрное пламя преследует цель и обжигает её ещё четыре раза.",
 110:"На мгновение станьте неуязвимым и проскользните в направлении движения.",
 111:"Воронка Камуи стягивает ближайших врагов к цели и сбивает замах.",
 112:"Выйдите за спиной видимого врага и ударьте. Сквозь стены не проходит.",
 120:"Пронзите противников молнией на рывке. Взгляд повышает урон.",
 121:"Поменяйтесь местами с видимой целью. На боссе подрывает стойкость.",
 122:"Кирин бьёт в отмеченную точку через 0,55 с. Вода проводит разряд.",
 130:"Веер отбрасывает врагов перед вами и отражает летящие навстречу снаряды.",
 131:"Тень наносит запоздалый удар в отмеченной точке. В форме атакует дважды.",
 132:"В отмеченный круг падает метеор. Задержка до удара — 1,1 секунды.",
 0:"Ладонь разбивает стойку. Идеальный блок усиливает следующий удар.",
 1:"Отразите летящий в вас снаряд до конца активного окна.",
 2:"Круговая волна задевает и тех, кто оказался за спиной.",
 10:"Нить тянет вас к точке прицела. Попадания по мокрым целям удлиняют нить.",
 11:"Притяните лёгкую цель. У цапли вместо этого снижается стойкость.",
 12:"Поставьте нить поперёк прохода. При пересечении она рвётся.",
 20:"Поднимите цель водой, затем нажмите рывок для погони.",
 21:"Оставьте метку в воздухе. Сбейте цель вниз для взрыва.",
 22:"Ударьте вниз и вызовите волну, которая активирует метку.",
 30:"Сделайте рывок и вернитесь к своему следу в течение секунды.",
 31:"Внутри завесы враги теряют вас из виду.",
 32:"Отложенный разрез впереди. Угадайте место выхода из подмены.",
 40:"Отметьте точку в воздухе по прицелу. Доступно четыре узла.",
 41:"Переместитесь к последнему узлу, поражая врагов у него.",
 42:"Соедините узлы режущей плоскостью. В форме можно повторить.",
 50:"Запустите огненный снаряд. На месте попадания останется пламя.",
 51:"Оставьте полосу огня. Ветер сдвигает её по направлению взгляда.",
 60:"Оттолкните цель и сдвиньте огонь по направлению удара.",
 61:"Взлетите над противниками, отбрасывая их вихрем.",
 70:"Водяной снаряд намочит врага и оставит лужу.",
 71:"Создайте лужу для разряда молнии. Радиус 6 м.",
 80:"Поднимите стену на 7 с. Она блокирует стрелы и служит опорой.",
 81:"Каменная колонна подбрасывает вас для атаки сверху.",
 90:"Попадите молнией в воду, чтобы задеть остальных в радиусе разряда.",
 91:"Вызовите грозу вокруг себя. Лужа проводит разряд."
}

const outfits=["Свой костюм","Походный жилет","Мантия грозы","Оперение цапли"]
const blades=["Ученический","Сабля Ивы","Клинок грозы","Клюв цапли"]
const perks=[["Без бонуса","+18 здоровья","+24 чакры","+18 здоровья и +12 чакры"],["Без бонуса","+10% к оружию","+8% к техникам","+16% к оружию"]]
const talent_info=[["Бой","Удары +4,5%","Натиск","Удары ещё +9%"],["Оружие","Урон +4,5%","Острие","Оружие ещё +12%"],["Защита","Здоровье +18","Оплот","Здоровье ещё +36"],["Чакра","Запас +12","Источник","Заряд на 50% быстрее"],["Техники","Урон +4,5%","Поток","Техники ещё +9%"]]
func available(row,item):
 return [true,d.bell,d.exam,d.skin if row==0 else d.boss][item] or file.ends_with("dojo.dat")
func visual():
 var l=d.look.duplicate()
 while l.size()<14:l.append(0)
 var skin=d.gear[0]
 if skin>0:
  l[3]=[0,1,2,2][skin]
  l[4]=[0,0,3,2][skin]
  l[5]=[0,0,1,2][skin]
  l[11]=[0,2,4,3][skin]
 l.append(d.gear[2])
 l.append_array([d.accessory,d.band_fit,d.beard,d.boots,d.hair_tint])
 return l
func max_hp():
 return 160+d.stats[2]*18+(18 if d.gear[1] in [1,3] else 0)+(36 if d.talents.has(2) else 0)
func max_mp():
 return 100+d.stats[3]*12+[0,0,24,12][d.gear[1]]
func bonus(j):
 var weapon=d.gear[3]
 var extra=[0.,.10,0.,.16][weapon] if j==1 else (.08 if j==4 and weapon==2 else 0.)
 return 1.+d.stats[j]*.045+extra+([.09,.12,0.,0.,.09][j] if d.talents.has(j) else 0.)
func upgrade(j,special=false):
 if d.points<=0:return false
 if special:
  if d.stats[j]<2 or d.talents.has(j):return false
  d.talents.append(j)
 else:d.stats[j]+=1
 d.points-=1
 save()
 return true

func learn_move(k):
 if !moves.has(k) or k<0 or k>=140 or d.unlocked.has(k):return false
 var school=int(k/10)
 var tier=k%10
 if !d.owned.has(school) or d.master[school]<need[tier] or d.coins<cost[tier]:return false
 d.unlocked[k]=true
 d.coins-=cost[tier]
 if save():return true
 d.unlocked.erase(k)
 d.coins+=cost[tier]
 return false
func exchange(school):
 if school not in [2,3,4,10,11,12,13] or d.owned.has(school) or d.dust<prices[school]:return false
 d.dust-=prices[school]
 grant(school)
 if save():return true
 d.dust+=prices[school]
 d.owned.erase(school)
 d.unlocked.erase(school*10)
 return false
func bind_move(k,index):
 var school=int(k/10)
 if index<0 or index>=6 or !d.unlocked.has(k) or !d.slots.has(school) or (index<3)!=(school in element_pool):return false
 var old=d.bar.duplicate()
 var at=d.bar.find(k)
 if at>=0:d.bar[at]=d.bar[index]
 d.bar[index]=k
 if save():return true
 d.bar=old
 return false
func resume_set(which):
 var record=d.sets[which]
 if record==null:return false
 for j in 4:
  if d.locks[j] and d.slots[j]!=record[0][j]:return false
 var old=[d.slots,d.bar,d.gear]
 d.slots=record[0].duplicate()
 d.bar=record[1].duplicate()
 if record.size()>2:d.gear=record[2].duplicate()
 if save():return true
 d.slots=old[0]
 d.bar=old[1]
 d.gear=old[2]
 return false
