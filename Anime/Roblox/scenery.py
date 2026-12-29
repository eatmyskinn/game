"""Deterministic Valley scenery. Positions are metres, 3 studs per metre."""
from math import sin,cos,pi,sqrt,atan2,asin,hypot
import random,json
from import_data import write,lua
GOLD='eba648'
RED='c83e25'
WOOD='823e2e'
OAK='a96039'
BEAM='522e2b'
COAL='303045'
PLASTER='f1d6a5'
PAPER='fff1c1'
ROOF='344961'
IRON='475366'
LAMP='ffbe63'
LEAN=pi*.5
# Material ids from Roblox material enum
PLASTIC=272
NEON=288
WOODGRAIN=512
PLANKS=528
SLATE=800
ROCK=896
PAVING=816
GRASS=1280
SAND=1296
LEAVES=1284
houses=[(-11,6,0),(-12,6,-14),(12,13,-13),(15,6,6),(27,6,-10),(-29,6,12),(22,6,21),(-12,6,24),(10,6,30),(41,6,-93),(-44,6,-122),(9,6,-49),
(-24,7,-4),(-26,8,-17),(24,7,5),(-40,6,2),(39,7,3),(8,6,19),(38,6,-15),(-40,9,-14),(49,7,-106),(55,6,-94)]
route=[(-11,6,0),(-30,8,-27),(-53,9,-59),(-54,10,-97),(-27,11,-126),(-13,6,-155)]
arena=(0,0,90)
def make(world,part,obj):
 rng=random.Random(736)
 rr=rng.uniform
 pick=rng.choice
 blocks=[]
 trees=[]
 def area(name):
  nonlocal folder
  folder=obj(world,'Folder',name)
 folder=world
 def box(name,p,size,c,m=PLASTIC,**kw):
  part(folder,name,p,size,c,m,**kw)
 def addblock(pos,size,kind,mat=None,col=None):
  blocks.append([*pos,*size,kind])
  if mat:box(kind,pos,size,col,mat,collide=True)
 def ball(name,p,size,c,m=PLASTIC,**kw):
  box(name,p,size,c,m,shape=0,**kw)
 def stem(name,a,b,d,c,m=WOODGRAIN,**kw):
  x,y,z=(k-h for h,k in zip(a,b))
  l=sqrt(x*x+y*y+z*z)
  if l<.001:return
  box(name,tuple((k+h)*.5 for k,h in zip(a,b)),(l,d,d),c,m,yaw=atan2(-z,x),roll=asin(y/l),shape=2,**kw)
 def post(name,x,y,z,h,d,c,m=WOODGRAIN,**kw):
  box(name,(x,y,z),(h,d,d),c,m,roll=LEAN,shape=2,**kw)
 def rock(x,y,z,w,h,d,c):
  r=rr(-.26,.26)
  yaw=rr(-.48,.48)
  roll=rr(-.19,.19)
  if h>16:
   # Layered peaks. The shoulders overlap the lower silhouette, never the playable cliffs.
   ball('Хребет',(x,y-h*.18,z),(w*1.52,h*1.23,d*1.31),c,SLATE,yaw=yaw,pitch=r,roll=roll)
   ball('Уступ',(x-w*.28,y-h*.09,z),(w*.76,h*1.22,d*.72),'657491',SLATE,roll=-.33)
   if h>49:
    ball('Снег',(x-w*.38,y+h*.435,z),(w*.45,h*.186,d*.51),'ede9f7',roll=-.21)
  else:ball('Утёс',(x,y,z),(w,h,d),c,ROCK,yaw=yaw,pitch=r,roll=roll)
 def lantern(x,y,z,sz=1,night=False):
  c='ed623a' if night else 'ffaf5e'
  ball('Фонарь',(x,y,z),(.47*sz,.59*sz,.47*sz),c,NEON,shadow=False)
  for sign in (-1,1):
   post('Обруч',x,y+sign*.252*sz,z,.063*sz,.32*sz,COAL)
  post('Кисть',x,y-.39*sz,z,.25*sz,.043*sz,'ed5633')
 def torii(x,y,z,w=1):
  for j in [-1,1]:
   u=x+j*w*3.92
   post('Столб',u,y+3.1*w,z,6.2*w,.57*w,RED)
   post('Камень',u,y+.5*w,z,w,.73*w,COAL,SLATE)
   for h in (1,4.78,5.63):post('Скоба',u,y+h*w,z,.092*w,.65*w,GOLD)
   lantern(x+j*2.83*w,y+4.03*w,z,w*1.1,True)
   box('Стропило',(x+j*5.25*w,y+6.32*w,z),(2*w,.39*w,1.08*w),COAL,SLATE,roll=.15*j)
  for h,b,t,c in [(4.93,10,.29,RED),(5.85,11.44,.38,RED),(6.16,9,.38,COAL)]:
   box('Поперечина',(x,y+h*w,z),(b*w,t*w,(1.08 if c==COAL else .47)*w),c,WOODGRAIN)
  box('Табличка',(x,y+5.38*w,z),(1.02*w,1.38*w,.65*w),GOLD)
  box('Лак',(x,y+5.38*w,z),(.91*w,1.26*w,.68*w),COAL)
  box('Родовой знак',(x,y+5.39*w,z),(.46*w,.46*w,.71*w),GOLD,roll=.785)
  for j in (-1,1):
   stem('Верёвка',(x,y+4.16*w,z),(x+j*w*3.9,y+4.76*w,z),.075*w,BEAM)
   for i in range(3):
    box('Молитва',(x+j*w*(.56+.9*i),y+(4.0+.14*i)*w,z+.05),(.17*w,.46*w,.055*w),PAPER,PLASTIC,roll=.15*j)
 def tree(x,y,z,sz,tone=0,hero=False):
  trees.append([x,y,z,sz])
  trunk=pick([BEAM,'56352f','63312b','734632'])
  palettes=[('902438','d83429','fc6631','ffb947'),('982f63','dd5584','ff93af','ffdacb'),('143e38','235633','39763c','74a73e'),('755435','b5542c','ed8a32','ffd67c')]
  if z>-46 and z<55 and abs(x)>6:tone=2
  pal=palettes[tone]
  bend=rr(-.16,.16)
  y1=y+.44*sz
  stem('Ствол',(x,y-.08,z),(x+bend*sz*.4,y1,z),sz*.116,trunk)
  stem('Ствол',(x+bend*sz*.4,y1-.16,z),(x+bend*sz,y+.88*sz,z),sz*.084,trunk)
  count=9 if hero else 5
  for i in range(count):
   ang=i*2.4+rr(-.5,.5)
   dist=sz*(.34 if i<count-1 else .025)
   h=sz*(.66+i*.28/count+rr(-.08,.04))
   u=x+sin(ang)*dist+bend*sz
   v=z+cos(ang)*dist
   stem('Ветвь',(x+bend*sz*.55,y1+sz*i*.03,z),(u,y+h,v),sz*.054,trunk)
   w=sz*rr(.48,.81)
   ball('Листва',(u,y+h,v),(w,.327*sz,w*rr(.74,1.16)),pal[1 if i<count*.55 else 2],LEAVES,yaw=ang,roll=rr(-.23,.23),pitch=rr(-.14,.11))
   if hero or i%2==0:
    ball('Свет на листьях',(u-.05*sz,y+h+.088*sz,v),(w*.81,sz*.239,w*.87),pal[3 if i%2 else 2],LEAVES,yaw=ang,roll=rr(-.24,.23))
   if hero:
    for side in (-1,1):
     ball('Крона',(u+side*.28*w,y+h-.056*sz,v+.13*w),(w*.58,sz*.185,w*.65),pal[1 if side<0 else 2],LEAVES,yaw=ang+.23,pitch=.24*side)
 def roof(x,y,z,w,color,detail=True):
  for j in (-1,1):
   box('Карниз',(x,y-.14,z+j*w*.414),(w,.31,w*.18),BEAM,WOODGRAIN)
   box('Черепица',(x,y+.164,z+j*w*.405),(w*1.04,.34,w*.211),color,SLATE,pitch=j*.186)
   box('Скат',(x,y+.716,z+j*w*.164),(w*.968,.42,w*.343),color,SLATE,pitch=j*.356)
   box('Золотой край',(x,y-.025,z+j*w*.51),(w*1.03,.095,.075),'cea266',WOODGRAIN)
   if detail:
    for n in range(-4,5):
     u=x+n*w*.115
     stem('Ребро',(u,y+1.54,z),(u,y+.328,z+j*w*.505),.092,'536379',SLATE)
    for k in (-1,1):
     box('Угол кровли',(x+k*w*.506,y+.26,z+j*.405*w),(w*.137,.38,w*.21),color,SLATE,pitch=j*.18,roll=k*.25)
     ball('Наконечник',(x+k*w*.572,y+.44,z+j*.49*w),(.24,.24,.24),GOLD)
  stem('Конёк',(x-w*.54,y+1.52,z),(x+w*.54,y+1.52,z),.38,color,SLATE)
  for j in (-1,1):stem('Наконечник',(x+w*.49*j,y+1.5,z),(x+w*.572*j,y+1.7,z),.295,GOLD)
 def home(index,x,h,z):
  close=abs(x)<21
  detail=close or index in (4,9,10,11)
  body=pick([PLASTER,'f2d89e','ddac86','fff0c9','dcb673','e2c3ad'])
  tile=pick(['2761a4','358464','ce882e','b04130','386ab1'])
  if index==2:tile='8a3225'
  addblock((x,h*.5,z),(9,h,9),'house')
  box('Дом',(x,(h-1.42)*.5,z),(8.44,h-1.42,8.44),body,PAVING,collide=True)
  box('Фундамент',(x,.41,z),(8.8,.82,8.8),'716459',SLATE)
  roof(x,h-1.52,z,10.05,tile,detail)
  for i in (-1,1):
   for j in (-1,1):
    box('Угловая балка',(x+i*4.18,(h-1.51)*.5,z+j*4.18),(.31,h-1.51,.31),BEAM,WOODGRAIN)
  for level in range(1,1+int(h//3.3)):
   for y0,color in [(h-level*3.4,OAK),(h-1.71,BEAM)]:
    if level>1 and y0==h-1.71:continue
    box('Перекрытие',(x,y0,z),(8.76,.18,8.76),color,WOODGRAIN)
  for side in (-1,1):
   for orient in (0,1):
    def facade(name,dx,y,off,w,ht,dep,c,m=WOODGRAIN,**kw):
     if orient:u,v=x+side*(4.22+off),z+dx
     else:u,v=x+dx,z+side*(4.22+off)
     box(name,(u,y,v),(w,ht,dep),c,m,yaw=orient*LEAN,**kw)
    street=(orient and x*side<0) or (not orient and (z-13)*side<0)
    if street:
     facade('Отлив',0,.78,.14,8.35,.13,.29,BEAM)
     if h>=7:
      facade('Балкон',0,h-3.03,.54,7.53,.22,1.29,BEAM)
      facade('Поручень',0,h-2.14,1.08,7.62,.12,.14,OAK)
      facade('Пояс',0,h-2.75,1.08,7.58,.12,.14,OAK)
      for k in range(-4,5):facade('Балясины',k*.91,h-2.54,1.08,.084,.81,.099,BEAM)
     if detail:
      for j in [-1,1]:
       facade('Подоконник',j*2.53,1.12,.22,2.38,.13,.43,OAK)
       facade('Козырёк',j*2.53,2.77,.34,2.54,.12,.75,tile,SLATE)
       for k in (-1,1):facade('Сёдзи',j*2.53+k*.52,1.88,.159,.048,1.23,.045,BEAM)
      facade('Вывеска',-1.42,3.54,.57,.17,.13,1.37,BEAM)
      facade('Подвес',-1.42,2.74,1.12,.56,1.47,.15,BEAM)
      facade('Бумага',-1.42,2.74,1.21,.44,1.32,.04,PAPER)
      for k in (-1,0,1):
       facade('Роспись',-1.42,2.74+k*.35,1.24,.26 if k==0 else .19,.18,.035,RED if k==0 else COAL,PLASTIC,pitch=.78 if orient else 0,roll=.78 if not orient else 0)
    facade('Порог',0,.22,.33,2.4,.36,.78,'897765',SLATE)
    facade('Косяк',0,1.5,.04,2.08,3,.12,BEAM)
    facade('Вход',0,1.38,.13,1.72,2.66,.08,OAK)
    if detail:
     for step in (-1,1):
      facade('Занавеска',step*.46,2.48,.22,.875,.84,.065,('225273','902e24','306048','8d374c')[index%4],PLASTIC)
      facade('Печать',step*.46,2.46,.259,.266,.266,.035,PAPER,PLASTIC,pitch=.78 if orient else 0,roll=.78 if not orient else 0)
     facade('Навес',0,3.04,.37,2.65,.18,1.,tile,SLATE)
     if not orient:lantern(x+1.39,2.47,z+side*4.82,.94,True)
    for j in (-1,1):
     facade('Рама',j*2.53,1.89,.044,2.11,1.43,.107,BEAM)
     facade('Окно',j*2.53,1.89,.086,1.89,1.18,.1,pick(['324352','38505b','36404f','eab666']),PLASTIC)
     facade('Решётка',j*2.53,1.92,.17,.091,1.29,.082,OAK)
     if detail:
      facade('Решётка',j*2.53,1.86,.17,1.97,.085,.057,OAK)
      facade('Ставни',j*3.8,1.89,.062,.36,1.48,.143,OAK)
     if h>=7:facade('Мансарда',j*1.87,h-2.32,.05,2.95,.95,.15,'293f4d')
  if index%3==1:
   for b in (-1,1):
    post('Труба',x+3.46,h+.26,z+b*2,2.45,.41,'746d64',SLATE)
    post('Колпак',x+3.46,h+1.53,z+b*2,.18,.64,IRON)
  if index==2:
   for layer in (5,8):roof(x,layer,z,10.5,'863121',False)
   post('Колокол',x,h+.55,z,1.11,1.07,GOLD)
   post('Стрела',x,h+1.96,z,2.9,.12,BEAM)
   ball('Позолота',(x,h+3.23,z),(.42,.66,.42),GOLD)

 # Banks and districts
 area('01 • Долина')
 courts=[(-70,-95,'a87cff'),(76,-95,'ffb453'),(-62,-140,'5cffe2'),(62,-140,'ff5476')]
 streets=[(s*x,h,z) for s in (-1,1) for x,z,h in [(52,-31,8),(65,-31,6),(52,-16,10),(65,-16,7),(52,2,7),(65,2,9),(52,23,9),(65,23,6),(39,23,8),(39,36,6),(52,36,7),(65,36,8)]]
 streets.extend([(16,9,-35),(39,7,-35),(-12,7,37),(-23,7,42)])
 def land(x1,x2,z1,z2,color='839d57'):
  box('Берег',((x1+x2)*.5,-1.48,(z1+z2)*.5),(x2-x1,2.96,z2-z1),color,GRASS,collide=True)
 land(-258,258,-46,61)
 for sign in (-1,1):
  a,b=(9,258) if sign>0 else (-258,-9)
  land(a,b,-118,-74)
  a,b=(41,258) if sign>0 else (-258,-41)
  land(a,b,-198,-118)
 land(-258,258,-266,-198)
 box('Речное дно',(0,-3.22,-60),(520,.5,28),'286373',SAND)
 box('Дно протоки',(0,-3.22,-96),(18,.5,44),'267786',SAND)
 box('Дно озера',(0,-3.22,-158),(82,.5,80),'387387',SAND)
 for name,x,z,w,d in [('Река',0,-60,517,28.07),('Рукав',0,-96,18,44.08),('Водохранилище',0,-158,82,80)]:
  box(name,(x,-1.119,z),(w,.22,d),{'Река':'319eab','Рукав':'359d94','Водохранилище':'287e93'}[name],PLASTIC,opacity=.76,shadow=False)
  for i in range(44):
   box('Рябь',(x+rr(-w*.45,w*.45),-.989,z+rr(-d*.49,d*.49)),(rr(.2,2.75),.03,rr(.04,.18)),'d8f6df',PLASTIC,yaw=rr(-.21,.2),shadow=False,opacity=.39)
 for n in range(102):
  a=n*2.4
  dist=rr(127,221)
  x=cos(a)*dist
  z=sin(a)*dist-69
  if z>54 and abs(x)<69:continue
  if abs(x)<109 and -174<z<77:continue
  ht=rr(23,69)
  w=rr(20,54)
  c=pick(['52677b','557479','5e737a','6a7886','688689'])
  rock(x,ht*.37,z,w,ht,w*.87,c)
  rock(x-w*.21,ht*.22,z+w*.15,w*.7,ht*.65,w*.64,c)
  if n%3==0:ball('Лес вдали',(x,ht*.81,z),(w*1.1,ht*.25,w),'577662',GRASS)
 for x,z,w,h in [(0,2,34,41),(0,14,59,12),(0,-31,10,30),(0,-12,68,9),(28,-27,6,40),(40,-94,15,37),(-44,-104,12,30)]:
  box('Мощение',(x,-.041+w*.00006,z),(w,.11,h),'c6a37a',912)
 for i in range(105):
  x=rr(-16,16)
  z=rr(-24,17)
  ball('Утоптанная земля',(x,.014,z),(rr(.42,2),.014,rr(.18,.7)),pick(['d4b586','dca975','bf9d6c','e1b478']),SAND,opacity=.67,shadow=False)
 for i in range(50):
  if i%7 not in (0,1):continue
  for j in (-1,1):box('Плита',(j*2.32,.036,10-i),(2.03,.047,.89),'b89777',836,yaw=rr(-.037,.04))
 area('02 • Школа и деревня')
 for index,p in enumerate(houses):home(index,*p)
 for j in (-1,1):
  for z in (-22,-28,-36):
   x=7.6*j
   post('Опора',x,2.15,z,4.3,.24,BEAM)
   lantern(x,3.8,z,.8,True)
   if z==-22:continue
   stem('Верёвка',(x,4.1,z),(x,4.1,z+6),.046,BEAM)
   for i in range(5):box('Полотнище',(x,3.25+rr(-.12,.15),z+i+1),(.027,1.71,.89),pick(['f4c18c','b43a2e','f4e3bf','305575']),PLASTIC,roll=rr(.02,.24))
 for z,w in [(-20,1),(-34,.85),(-41,.72),(39,1),(54,.85),(-80,.94)]:
  torii(0,0,z,w)
 for x,z in [(-6,6),(6,5),(10,10),(7,-5),(2,-19),(0,3)]:
  post('Сланец',x,.04,z,.085,2.49,IRON,SLATE)
  post('Охра',x,.088,z,.03,2.34,GOLD)
  post('Камень',x,.11,z,.025,2.21,'574046',SLATE)
 for i in range(3): post('Алтарь',-6,.27+i*.287,6,.29,1.95-i*.35,BEAM if i!=1 else GOLD)
 post('Колокол',-6,1.44,6,.62,.78,GOLD)
 for k in (-1,1):box('Палисад',(7+1.47*k,1.1,-5),(.17,2.29,.17),BEAM,WOODGRAIN)
 box('Контракты',(7,1.54,-5),(3.18,1.64,.18),OAK,WOODGRAIN)
 box('Кровля',(7,2.44,-5),(3.6,.19,.59),ROOF,SLATE)
 for i in range(5):
  box('Объявление',(5.89+i*.55,1.57,-4.88),(.48,.92,.035),PAPER,PLASTIC,roll=rr(-.13,.14))
  box('Печать',(5.89+i*.55,1.38,-4.85),(.17,.17,.025),RED,PLASTIC,roll=.78)
 # Worn paving, drainage, sockets and stone lanterns along the avenue
 local=random.Random(137)
 for side in (-1,1):
  for j in range(24):
   z=17-j*2.36
   box('Борт', (side*3.94,.054,z),(.32,.107,2.29),local.choice(['a58a72','ac9682','927860']),PAVING,shadow=False)
   if j%4==0:
    box('Водосток',(side*3.57,.049,z),(.38,.04,.86),IRON,SLATE)
    for k in range(4):box('Решётка стока',(side*3.57,.082,z-.3+k*.2),(.37,.043,.075),'95897c',SLATE)
  for z in [-17,-10,1,16]:
   x=side*4.85
   for y,d,b,c in [(.14,.28,.74,'726559'),(.61,.76,.32,'998772'),(1.05,.17,.71,'756457'),(1.34,.42,.49,'ffcc78'),(1.64,.18,.85,'4b5360'),(1.78,.16,.51,'434856')]:
    box('Торо',(x,y,z),(b,d,b),c,NEON if y==1.34 else SLATE)
   ball('Бусина',(x,1.95,z),(.21,.26,.21),GOLD)
 # Training dummy
 post('Манекен',0,1.16,3,2.08,.56,OAK)
 stem('Плечи',(-.91,1.47,3),(.91,1.47,3),.25,OAK)
 for h,d,c in [(.29,.83,BEAM),(.83,.58,RED),(1.58,.58,RED),(2.,.6,COAL)]:
  post('Обруч',0,h,3,.18,d,c)
 for i in range(3):stem('Цель',(0,1.21,3.21),(0,1.21,3.28+.014*i),.52-.143*i,[PAPER,RED,GOLD][i])
 for x,z in [(-6,-9),(-5,12),(6,-13),(5,13),(-22,8),(23,-18),(-6,-33),(6,-40),(-29,21),(-39,12),(-43,-32),(41,-25)]:
  tree(x,0,z,rr(4,8),pick([0,1,3]),True)
 area('03 • Путь по кронам')
 for i,(x,h,z) in enumerate(route):
  if i in (0,5):continue
  if i<4:
   tree(x-2,-1 if i==2 else 0,z,h,1 if i==2 else 0,True)
   addblock((x,h-.2,z),(8,.4,7),'branch')
   addblock((x-2,h*.5-.4,z),(1.3,h,1.3),'tree')
   stem('Опора',(x-2,h-1.6,z),(x+3.1,h-.24,z),.64,OAK)
   for side in (-1,1):stem('Ветвь',(x-2,h-1.23,z),(x+1.6,h-.23,z+side*2.84),.42,WOOD)
  else:
   addblock((x,h-6,z),(12,12,12),'rock',ROCK,'73645e')
   for k in range(9):rock(x+rr(-6,6),2,z+rr(-6,6),5,rr(8,12),4,'817465')
   tree(x-2,h,z-1,5,0)
  post('Крона',x,h-.13,z,.25,3.21,'c69442',WOODGRAIN)
  post('Опора',x,h+.01,z,.04,2.95,'81502f',PLANKS)
 area('04 • Речной мост')
 addblock((0,2.1,-60),(8,.8,31),'bridge',PLANKS,WOOD)
 for j in (-1,1):
  for i in range(5):addblock((0,.25+i*.25,(-40 if j>0 else -80)-i*j),(8,.5+i*.5,1.08),'step',PLANKS,OAK)
  for i in range(9):
   z=-44.6-i*3.86
   post('Перила',j*3.89,1.19,z,5.25,.25,RED)
   post('Верхушка',j*3.89,3.83,z,.14,.28,GOLD)
   if i%2==0:lantern(j*3.89,4.21,z,.91)
  box('Перила',(j*3.89,3.55,-60),(.22,.22,31),RED,WOODGRAIN)
  box('Лак',(j*3.89,3.69,-60),(.28,.067,31),BEAM,WOODGRAIN)
 for j in (-1,1):
  addblock((28+j*7.5,2,-75),(9,6,3),'stone',SLATE,'857973')
  addblock((28+j*2.8,-.4,-59),(.4,1.3,25),'rail',WOODGRAIN,WOOD)
 addblock((28,-.35,-60),(5.2,.7,30),'walkway',PLANKS,OAK)
 torii(28,0,-75,.8)
 for i in range(14):
  x=-42+1.37*i
  rock(x,2.72,-185,4.9,rr(9.5,12.5),4.8,'726869')
  box('Водопад',(x,3.64,-181.9),(1.42,9.3,1.21),pick(['b6e4e6','8fcfda','74c2d8']),PLASTIC,pitch=.038,opacity=.84)
  ball('Пена',(x,-.93,-181.6),(3.1,rr(.56,1.72),3.1),'cff5ef',PLASTIC)
 for sign in (-1,1):
  for z in (-143,-155,-167):
   x=13*sign
   addblock((x,1.5,z),(4,9,4),'post')
   post('Столб',x,1.7,z,8.2,4.45,WOOD)
   post('Оковка',x,5.7,z,.43,4.56,GOLD)
   post('Платформа',x,5.94,z,.15,4.64,COAL,SLATE)
 torii(0,-1,-180,1.9)
 area('05 • Поля')
 for i in range(89):
  x=pick([-1,1])*rr(16,123)
  z=rr(-194,42)
  if (abs(x)<81 and z>-45) or any(hypot(x-a,z-b)<19 for a,b,c in courts):continue
  if any(abs(x-a)<8 and abs(z-c)<8 for a,b,c in houses) or abs(z+60)<17 or (abs(x)<47 and z<-115) or abs(x-28)<6:continue
  if i%3:tree(x,0,z,rr(5.5,13.2),pick([0,0,1,2,3]))
  else:rock(x,1,z,rr(4,7),rr(5,11),rr(4,9),'70675f')
 for i in range(201):
  x=rr(-55,55)
  z=rr(-39,33)
  if abs(x)<5 or any(abs(x-a)<5 and abs(z-c)<5 for a,b,c in houses):continue
  if i%2:ball('Трава',(x,.18,z),(rr(.38,1.9),rr(.36,1.22),rr(.38,1.8)),pick(['4c6f3a','638d45','83a047','ac5c38']),LEAVES)
  else:rock(x,.06,z,rr(.32,1.12),rr(.25,.65),.74,'8b806b')
 area('06 • Арена алых клёнов')
 post('Основание',0,-2.16,90,4.21,59,'735548',ROCK)
 for i,(d,c) in enumerate([(55,COAL),(53.6,GOLD),(53,OAK),(50,'624036'),(47,'bb7848'),(46.7,'cd996e'),(28,'825239'),(27.5,'cd996e'),(11,'835137'),(10.47,'d39b6c'),(3.21,'8f4934')]):
  post('Круг',0,-.074+.006*i,90,.075,d,c,PLANKS if i in [3,5,7,9] else PLASTIC)
 for i in range(24):
  a=i*pi/12
  x,z=sin(a)*25,90+cos(a)*25
  post('Ограждение',x,1.11,z,2.23,.53,RED)
  post('Навершие',x,2.21,z,.25,.58,COAL)
  if i%2==0:lantern(x,2.74,z,1.19,True)
  if i%4==0:tree(x*1.57,-1,90+(z-90)*1.57,10.31,2,True)
  for h in (.77,1.66):stem('Балка',(x,h,z),(sin(a+pi/12)*25,h,90+cos(a+pi/12)*25),.172,RED)
 for side in (-1,1):torii(0,0,90+23*side,1.17)
 # Lantern festival. All decorative objects are outside the collision data.
 area('07 • Праздник фонарей')
 rng=random.Random(93841)
 rr=rng.uniform
 pick=rng.choice
 def garland(z,h,w,n):
  def pt(u):return (w*u,h+1.67*u*u,z+.49*sin(pi*u))
  for i in range(n):
   a=-1+2*i/n
   stem('Шнур',pt(a),pt(a+2/n),.036,'43283b')
   u,v,b=pt(a+1/n)
   if i%2==0:
    stem('Нить',(u,v,b),(u,v-.32,b),.024,'3b2537')
    lantern(u,v-.57,b,.83,i%4==0)
   else:box('Желание',(u,v-.22,b),(.172,.47,.026),pick(['fce2a2','cc302f','f5ebd7']),roll=rr(-.23,.23))
 for p in [(-3,4.52,7,16),(-11,5.05,9,16),(-27,4.5,8,14),(17,4.95,9,16),(-69,6.6,6,12)]:garland(*p)
 for side in (-1,1):
  x=side*4.85
  for z in (-2,-9,10):
   post('Садовый фонарь',x,.55,z,1.1,.24,IRON,SLATE)
   post('Подставка',x,1.06,z,.15,.57,COAL)
   box('Огонёк',(x,1.33,z),(.39,.52,.39),'ffd481',NEON)
   post('Шляпка',x,1.64,z,.17,.7,ROOF)
   ball('Камень',(x,1.8,z),(.24,.26,.24),GOLD)
  for z in (-5.8,1,7.8):
   x=side*5.8
   box('Клумба',(x,.16,z),(1.2,.35,2.44),OAK,PLANKS)
   for i in range(7):
    a=x+rr(-.39,.39)
    b=z+rr(-1,1)
    ball('Трава',(a,.39,b),(.93,.71,.83),pick(['387163','728944','7eac59']))
    for j in range(3):ball('Цветок',(a+rr(-.24,.24),rr(.62,.79),b+rr(-.27,.27)),(.195,.145,.198),pick(['ffcd63','ff9db1','fff3dc']))
  for z in (-14,-7,3,14):
   x=side*5.07
   post('Древко',x,1.89,z,3.8,.062,BEAM)
   stem('Планка',(x-.5,3.53,z),(x+.5,3.53,z),.065,GOLD)
   box('Шёлк',(x,2.39,z),(.87,2.26,.051),'972835' if side>0 else '23425a')
   for j in (-1,1):
    box('Кайма',(x+.366*j,2.39,z),(.028,2.26,.061),GOLD)
   for j in range(3):box('Мон',(x,2.84,z),(.41-.137*j,.41-.137*j,.062+.01*j),[GOLD,COAL,PAPER][j],roll=.785)
 # Stepped temple above the river, visible through the torii and from rooftop routes.
 for x,z,h in [(-21,-89,17),(46,99,15),(-41,72,15)]:
  for i in range(4):
   w=12-i*1.94
   y=h-12+i*4
   box('Святилище',(x,y*.5,z),(w,y,w),'a9372b',WOODGRAIN)
   box('Сёдзи',(x,y-.97,z),(w+.12,1.21,w+.12),'ffc367')
   for j in (-1,1):
    for k in (-1,1):post('Стойка',x+j*w*.5,y-1.42,z+k*w*.5,2.9,.26,BEAM)
   roof(x,y,z,w*1.38,'293755',False)
  post('Шпиль',x,h+3.45,z,5,.23,GOLD)
  for j in range(5):post('Ярус',x,h+2.18+.58*j,z,.19,1.5-.22*j,GOLD)
 for i in range(245):
  x,z=rr(-5,5),rr(-17,13)
  if abs(x)<1.9 and i%3:continue
  ball('Опавший лист',(x,.074,z),(.159,.019,.082),pick(['d54c2c','ffb236','ffe4c6','f18a5c']),yaw=rr(0,6),shadow=False)
 for i in range(36):
  a=i*pi/18
  def seal(r,h,w,d,c):box('Печать арены',(sin(a)*r,h,90+cos(a)*r),(w,.014,d),c,yaw=a,shadow=False)
  seal(13.14,.033,.08,.59,'f5cb70')
  if i%3==0:
   seal(5.95,.035,.15,.86,'803433')
   seal(6.34,.04,.41,.13,'803433')
 for i in range(8):
  a=i*pi/4
  ball('Лепесток',(sin(a)*.95,.048,90+cos(a)*.95),(.54,.034,1.05),'e2b55a',yaw=a,shadow=False)
 area('08 • Деревня алого ветра')
 for i,p in enumerate(streets):home(30+i,*p)
 def road(x,z,w,d):
  box('Улица',(x,.013+(.004 if w>d else 0),z),(w,.029,d),'d3af80',SAND,shadow=False)
 road(0,14,150,6)
 road(0,-24,145,4)
 for s in (-1,1):
  road(s*59,4,3.8,79)
  road(s*46,4,3,77)
  for z in (-36,-21,-10,8,19,30,41):
   post('Светильник',s*72,1.9,z,3.8,.22,BEAM)
   lantern(s*72,3.65,z,.9,True)
   tree(s*76,0,z,rr(6,9),1 if z%2 else 0)
  for z,d in [(-18,50),(32,30)]:
   addblock((s*81,3,z),(1,6,d),'wall',PLANKS,WOOD)
   box('Гребень стены',(s*81,6,z),(1.6,.47,d),ROOF,SLATE)
  for z in (7,17):
   addblock((s*81,4,z),(3,8,3),'tower',PAVING,PLASTER)
   roof(s*81,8,z,4.6,ROOF,False)
  box('Врата',(s*81,6.6,12),(1.5,1.25,10),RED,WOODGRAIN)
  # Night market, open fronts facing the main avenue
  for i in range(3):
   x=s*(31+5*i)
   tone=[RED,'26717a','d88932'][i]
   addblock((x,.49,9),(4,.98,1.2),'stall')
   box('Прилавок',(x,.49,9),(4,.98,1.2),OAK,PLANKS)
   for k in (-1,1):
    post('Стойка',x+1.93*k,1.55,9,3.1,.14,BEAM)
    lantern(x+k*1.72,2.52,10,.63)
   box('Навес',(x,3.1,9),(4.6,.28,3.2),tone,pitch=.13)
   for j in range(5):
    box('Норэн',(x+(j-2)*.79,2.59,10.48),(.75,.68,.054),tone if j%2==0 else PAPER)
    ball('Товар',(x+(j-2)*.61,1.12,9),(.51,.32,.5),[PAPER,'a4c24c','ef7950'][i])
 # Council tower with radial windows, projecting galleries and a gilded crown
 x,z=-16,-35
 for level in range(4):
  y=level*4.5
  r=8-level*1.08
  addblock((x,y+2.25,z),(1.78*r,4.5,1.78*r),'tower')
  post('Резиденция',x,y+2.25,z,4.5,2*r,RED if level%2==0 else 'df995d',PAVING)
  for h,lip,c in [(.2,.2,BEAM),(3.8,.4,GOLD),(4.12,1.1,ROOF),(4.48,.65,'457178')]:
   post('Галерея',x,y+h,z,.34,2*(r+lip),c)
  for n in range(20):
   a=n*pi/10
   for d,w,h,c in [(0,r*.26,1.96,BEAM),(.12,r*.21,1.56,'ffcf81' if n%4 else '344456')]:
    box('Окно',(x+sin(a)*(r+d),y+2.27,z+cos(a)*(r+d)),(w,h,.17),c,yaw=a)
 post('Шпиль',x,20,z,2,.24,GOLD)
 for k in range(5):post('Купол',x,18.3+k*.48,z,.55,10-1.9*k,'388087')
 ball('Золочёный шпиль',(x,21,z),(.68,.86,.68),GOLD)
 box('Вход',(x,1.67,-26.91),(3.4,3.34,.4),BEAM)
 for j in (-1,1):lantern(x+2.3*j,3,-26.6,1.4,True)
 # Sandstone escarpment. Raised spans leave the mission paths at ground level.
 area('10 • Утёс пяти хранителей')
 rng=random.Random(274)
 stone=['bc6b45','c87951','d68954','e39960','cf8152']
 def crown(x,y,z,r,c,n):
  for i in range(n):
   h=y+3.45*i
   post('Башня',x,h+1.6,z,3.3,2*r,'ead9bc',PAVING)
   post('Пояс',x,h+.24,z,.46,r*2+.24,'5d4637')
   for j in range(12):
    a=j*pi/6
    box('Бойница',(x+r*sin(a),h+1.81,z+r*cos(a)),(r*.29,1.34,.16),'273948',yaw=a)
   post('Карниз',x,h+3.22,z,.44,2*r+1.4,c,SLATE)
  h=y+3.45*n
  for i in range(8):
   d=(r+.68)*(1-i/8)
   post('Шатёр',x,h+i*.69,z,.77,d*2,c,SLATE)
   if i%2==0:post('Фальц',x,h+i*.69-.33,z,.13,d*2+.22,COAL)
  ball('Шар',(x,h+5.68,z),(1.18,1.28,1.18),'dbdcd7')
 for i in range(-14,15):
  x=i*8
  z=-87+abs(i)*.27
  h=56-abs(i)*1.76+rr(-3,3)
  low=-2 if abs(x)>82 else 8
  box('Пласт',(x,(h+low)/2,z),(9,h-low,15),pick(stone),ROCK)
  addblock((x,(h+low)/2,z),(8,h-low,15),'cliff')
  for j in range(3):
   u=x+rr(-4,4)
   t=h+rr(-4,2)
   ball('Склон',(u,(t+low)/2,z+5),(rr(8,15),t-low,rr(8,14)),pick(stone),ROCK,roll=rr(-.12,.12))
   for k in range(3):
    ball('Ступень породы',(u,rr(low+2,t-2),z+8),(rr(5,12),rr(3,9),rr(3,9)),pick(stone),ROCK,roll=rr(-.25,.25))
  ball('Дёрн',(x,h,z),(13,2.4,14),'708344',GRASS)
  if i%4==0:crown(x,h-.35,z,4.2,'ad402f' if i!=4 else 'd39237',1)
  else:tree(x,h-.6,z,rr(3.2,6),2)
 # Continuous foot of the ridge. Openings follow the river, gate, escort and crown path.
 for left,right in [(-92,-59),(-49,-39),(-31,-7),(7,22),(34,46),(60,92)]:
  w=right-left
  x=(left+right)*.5
  box('Корень утёса',(x,5,-83),(w,15,12),'b56942',ROCK)
  addblock((x,5,-83),(w,15,12),'cliff')
  for j in range(int(w/3)):
   u=left+2+j*3
   ball('Осыпь',(u,3,-78),(6,rr(12,21),6),pick(stone),ROCK)
   if j%2==0:tree(u,-.2,-75,rr(4,8),2)
 for x,w in [(-54,10),(-35,8),(0,14),(28,12),(53,14)]:
  box('Свод прохода',(x,9,-83),(w+.6,4,12),'a96142',ROCK)
  for side in (-1,1):
   box('Плечо арки',(x+side*w*.43,6.45,-83),(w*.42,3.8,12.4),'b66b40',ROCK,roll=-side*.76)
   ball('Склон',(x+side*w*.49,9.3,-77),(w*.69,10,7),'c87d4b',ROCK)
 # Embed each carving in a continuous buttress extending from the cliff core.
 detail=random.Random(511)
 for j in range(-19,20):
  x=j*3.4
  y=40-abs(j)*.58+detail.uniform(-4,5)
  ball('Песчаник',(x,(y+9)/2,-78),(9.9,y-2,12),detail.choice(stone),ROCK,roll=detail.uniform(-.07,.07))
  box('Массив',(x,(y+7)/2,-77.6),(5.5,y-7,8.35+.19*sin(j)),stone[j%5],ROCK,roll=.03*cos(j))
  if not any(abs(x-u)<d for u,d in [(0,7),(28,7),(-54,6),(-35,5),(53,8)]):
   ball('Уступ берега',(x,7,-75.5),(9,23+5*cos(j),11),stone[(j+2)%5],ROCK,roll=.08*sin(j))
   ball('Валун',(x,1,-72),(9,9,8),stone[j%5],ROCK)
   if j%2==0:ball('Заросли',(x,4,-69),(9,4,7),'356938',LEAVES)
  for k in range(6):
   ball('Слой',(x,detail.uniform(10,y),-74),(detail.uniform(5,11),detail.uniform(2,5),detail.uniform(3,6)),detail.choice(stone),ROCK,roll=detail.uniform(-.24,.24),yaw=detail.uniform(-.18,.18))
 for i,(x,y) in enumerate([(-38,34),(-20,25),(0,39),(19,24),(36,33)]):
  z=-74
  ball('Материнская порода',(x,y-2,-79),(23,29,17),'ca8050',ROCK)
  box('Стержень барельефа',(x,(y+15)/2,-80),(15,y-3,12.6),'cd8251',ROCK)
  for side in [-1,1]:
   ball('Плечо барельефа',(x+side*7,y-6,-76),(6,20,7),'d88a55',ROCK,roll=.16*side)
  face='e8a267'
  dark='a75939'
  ball('Основа',(x,y,z-4),(18,23,15),'c57b4e',ROCK)
  ball('Свод',(x,y+1,z),(14.6,17,11.7),face,ROCK)
  ball('Подбородок',(x,y-4,z+.9),(11.3,10.6,8.7),face,ROCK)
  for side in (-1,1):
   def cutstone(name,d,b,a,w,h,t,c,angle=0):
    ball(name,(x+side*d,y+b,z+a),(w,h,t),c,ROCK,roll=angle*side)
   cutstone('Скула',3.3,-1.7,4.15,5,4.2,2.3,'dd945f',.28)
   cutstone('Висок',5.75,-.24,2.53,2.4,6,3,'cf8052',-.16)
   cutstone('Глазница',2.73,.14,5.25,4.08,1.48,1.14,dark,.12)
   cutstone('Веко',2.76,.05,5.6,3.44,.68,.78,'eeb274',.12)
   cutstone('Надбровье',2.83,1.18,5.26,5.7,1.79,1.84,face,.24)
   cutstone('Крыло носа',.86,-2.16,5.68,1.35,1.02,1.27,'d88953')
   if i in (1,4):cutstone('Прядь',6,-1,3.1,2.7,16,5,'b86c44',.08)
   if i==3:
    for j in range(4):cutstone('Луч',6+j*.94,4-j*2,1.4,7,2.8,4,'cf8051',.84-j*.35)
  ball('Переносица',(x,y-.33,z+5.83),(1.89,6,2.49),face,ROCK,pitch=.23)
  ball('Губы',(x,y-4.39,z+5.19),(4.4,.51,.5),dark,ROCK)
  ball('Губы',(x,y-4.8,z+5.13),(3.8,.61,.59),face,ROCK)
  if i in (0,1):
   ball('Шлем',(x,y+6,z),(17,11,15),'dd9055',ROCK)
   ball('Обод',(x,y+3.65,z),(18,2,16),'b76c3e',ROCK)
   if i==1:
    for k in [-1,0,1]:ball('Гребень',(x+k*3,y+10,z+3),(2.2,8,4),face,ROCK,roll=-k*.22)
  else:
   for j in range(-4,5):
    ball('Локон',(x+1.55*j,y+7-.22*j*j,z+2),(3.9,rr(6,10),6),'cb7e4c',ROCK,roll=j*.23-.4)
 # Cliff galleries and signal houses
 for j in range(3):
  a,b=(-64,-48) if j%2==0 else (-48,-64)
  h=12+j*7
  for u,v in [(a,h),(b,h+7)]:stem('Консоль',(u,v,-71),(u,v-2,-80),.75,BEAM)
  stem('Переход',(a,h,-71),(b,h+7,-71),.58,BEAM)
  stem('Перила',(a,h+1,-71),(b,h+8,-71),.12,COAL)
  for k in range(14):post('Стойка',a+(b-a)*k/14,h+.5+k*.5,-71,1,.13,BEAM)
 for x,y in [(-48,13),(-42,10),(11,12),(49,18)]:
  box('Основание станции',(x,y-2.6,-77),(5.5,1.3,10),'9c573a',ROCK)
  box('Станция',(x,y,-73),(5,5,5),PLASTER,PAVING)
  roof(x,y+2.5,-73,5.7,'b5492f',False)
  for j in (-1,0,1):box('Окно',(x+j*1.3,y,-70.46),(.68,1.6,.12),COAL)
 area('11 • Цветные башни')
 for x,z,c,n in [(-33,-39,'b43931',4),(51,-41,'21744e',4),(-25,29,'21548d',4),(29,33,'bb6b29',3)]:
  crown(x,0,z,4,c,n)
  addblock((x,n*1.725,z),(7,n*3.45,7),'tower')
 for i,(x,h,z) in enumerate(houses+streets):
  if i%3==0 and i>4:
   post('Резервуар',x,h+.56,z,1.5,1.55,'aba598',SLATE)
   for t in (0,1.21):post('Обруч',x,h+t,z,.14,1.69,IRON)
  if i%2:tree(x+4.9,0,z-4.7,rr(5,8),2)
 for side in [-1,1]:
  for j in range(5):
   z=-36+j*16
   x=side*18
   post('Опора',x,5.4,z,10.8,.22,BEAM)
   box('Траверса',(x,10,z),(2,.18,.18),BEAM)
   if j==4:continue
   for k in (-.7,.7):
    for t in range(6):
     def cable(q):return (x+k,10-1.6*sin(pi*q/6),z+16*q/6)
     stem('Провод',cable(t),cable(t+1),.049,COAL)
 area('12 • Зрительские трибуны')
 for i in range(32):
  a=pi*i/16
  if i%16 in (0,1,15):continue
  def section(name,r,y,w,h,d,c,mat=PLANKS,pitch=0):
   box(name,(r*sin(a),y,90+r*cos(a)),(w,h,d),c,mat,yaw=a,pitch=pitch)
  section('Стена',27.5,3.4,5.6,8,1.7,'d5bb8b',PAVING)
  section('Парапет',27.3,7.44,5.65,.53,2.5,'665441')
  if i%16 in (5,6,7,8,9,10,11):
   for j in range(5):section('Скамьи',28+j,7.5+j*.53,5.76+j*.21,.64,1.1,'d4bd96')
   for r in (26.8,32):post('Колонна',r*sin(a),10.85,90+r*cos(a),7,.54,'fff1d2',PAVING)
   section('Навес',28,14,6,.37,5.5,'d5892c',SLATE,-.31)
   section('Навес',32.5,14.4,6.9,.37,4.5,'e6a536',SLATE,.25)
   section('Конёк',30.5,14.96,6.3,.46,.49,BEAM)
 area('09 • Святилища четырёх стражей')
 for i,(x,z,c) in enumerate(courts):
  post('Круг стража',x,.006,z,.04,26,'776765',SLATE)
  post('Каменная чаша',x,.03,z,.026,22,'494659',PAVING)
  for j in range(24):
   a=j*pi/12
   for r in (5,10):
    box('Свет руны',(x+r*sin(a),.06,z+r*cos(a)),(r*.24,.03,.095),c,NEON,yaw=a,shadow=False)
   if j%6==3:
    u,v=x+sin(a)*14,z+cos(a)*14
    post('Обелиск',u,2,v,4,1.6,COAL,SLATE)
    ball('Огонь', (u,4.6,v),(1,1.7,1),c,NEON)
  torii(x,0,z+13,1.2)
 # Decorative geometry uses a separate seed to preserve routes and colliders.
 area('10A • Сад школы')
 garden=random.Random(822)
 for side in (-1,1):
  for z in (-5.8,1,7.8):
   for j in range(5):
    x=side*5.8+garden.uniform(-.42,.42)
    v=z+garden.uniform(-1,1)
    h=garden.uniform(.63,.98)
    stem('Стебель',(x,.27,v),(x,h,v),.032,'436448',shadow=False)
    ball('Цветок',(x,h,v),(.24,.16,.22),garden.choice(['fff1bf','ef8754','ffb0ac']),shadow=False)
    ball('Сердцевина',(x,h+.07,v),(.095,.076,.095),'f6bf46',shadow=False)
  for z in (-2,-9,10):
   x=side*4.85
   for dx in (-.185,.185):
    for dz in (-.185,.185):
     post('Рама фонаря',x+dx,1.33,z+dz,.54,.04,BEAM,shadow=False)
   post('Золотой кант',x,1.56,z,.055,.62,GOLD,shadow=False)
  for j in range(14):
   x=side*garden.uniform(3.2,5.1)
   z=garden.uniform(-12,13)
   ball('Лепесток',(x,.038,z),(.21,.036,.105),garden.choice(['c66a37','d99440','de7351']),yaw=j*2.39,shadow=False)
 area('11 • Камыши у берега')
 for sign in (-1,1):
  for i in range(9):
   x=sign*(7+i*3.4)
   z=-46.7-garden.random()
   for k in range(4):
    u=x+garden.uniform(-.55,.55)
    h=garden.uniform(.4,1.25)
    stem('Камыш',(u,-1.13,z),(u+.2,h-.8,z+.13*k),.052,'91a154',shadow=False)
    if k==1:post('Метёлка',u+.2,h-.64,z+.13*k,.34,.12,'b77737',shadow=False)
 write('Shared/Layout.luau','-- Static collision volumes correspond to the scenery in the place.\nreturn {blocks='+lua(blocks)+',route='+lua(route)+',trees='+lua(trees)+'}\n')

